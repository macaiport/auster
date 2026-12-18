package main

// The engine's reuse, hidden from other accounts (docs/plans/reuse-window.md, section 3). The engine keeps each
// request's prompt in its slot and reuses the longest matching opening for the next; that stays. What goes is any way
// for a device to see it: the request keys that name a slot or ask for counts, and every field of an answer that says
// how much of a prompt was reused or how long the reading took. The writing speed stays, since Auster's own server
// check reads it (common/auster, au_rate).

import (
	"bufio"
	"bytes"
	"encoding/json"
	"errors"
	"io"
	"mime"
	"net/http"
	"strconv"
	"strings"
)

// reuseAsks: the top-level keys of a chat request that steer the engine's slot or ask it to tell of reuse
// (llama.cpp's server-schema.cpp and server-context.cpp at b12359). The engine takes its own defaults without them.
var reuseAsks = []string{"id_slot", "cache_prompt", "n_cache_reuse", "return_progress", "verbose", "response_fields",
	"timings_per_token"}

// reuseTells: the keys of an answer that tell of reuse, removed by name at any depth, since response_fields and
// __verbose move them.
var reuseTells = map[string]bool{"cache_n": true, "prompt_n": true, "prompt_ms": true, "prompt_per_token_ms": true,
	"prompt_per_second": true, "cached_tokens": true, "prompt_progress": true, "__verbose": true, "tokens_cached": true,
	"id_slot": true}

// timingKept: what may stay inside a `timings` object, the writing speed alone, so that a key a later engine adds there
// is gone without anyone reading for it.
func timingKept(k string) bool {
	return strings.HasPrefix(k, "predicted_") || k == "draft_n" || k == "draft_n_accepted"
}

// forgetReuse: a chat request's body without the keys of reuseAsks.
func forgetReuse(top map[string]any) {
	for _, k := range reuseAsks {
		delete(top, k)
	}
}

// cleanValue: x without what tells of reuse, wherever it is; a prompt_tokens_details left empty goes after its children.
func cleanValue(x any) {
	switch t := x.(type) {
	case map[string]any:
		for k := range t {
			if reuseTells[k] {
				delete(t, k)
			}
		}
		if tm, ok := t["timings"].(map[string]any); ok {
			for k := range tm {
				if !timingKept(k) {
					delete(tm, k)
				}
			}
		}
		for _, c := range t {
			cleanValue(c)
		}
		if d, ok := t["prompt_tokens_details"].(map[string]any); ok && len(d) == 0 {
			delete(t, "prompt_tokens_details")
		}
	case []any:
		for _, c := range t {
			cleanValue(c)
		}
	}
}

// cleanJSON: b, one JSON value and nothing but white space after it, cleaned and encoded again: keys sorted, numbers as
// written. Without the encoder's newline.
func cleanJSON(b []byte) ([]byte, error) {
	d := json.NewDecoder(bytes.NewReader(b))
	d.UseNumber()
	var v any
	if err := d.Decode(&v); err != nil {
		return nil, errNotJSON
	}
	if _, err := d.Token(); err != io.EOF {
		return nil, errNotJSON
	}
	cleanValue(v)
	out, err := encodeAny(v)
	if err != nil {
		return nil, err
	}
	return bytes.TrimSuffix(out, []byte("\n")), nil
}

var (
	errNotJSON  = errors.New("an answer that is not one JSON value")
	errLine     = errors.New("a line of a streamed answer that the front door does not know")
	errLongLine = errors.New("a line of a streamed answer longer than the front door reads")
)

// rewriteError: a failure of the front door's own rewriting of an answer the engine gave, which the proxy's error
// handler says as that, never as the engine unreachable.
type rewriteError struct{ err error }

func (r *rewriteError) Error() string { return r.err.Error() }
func (r *rewriteError) Unwrap() error { return r.err }

// cleanLine: one line of a streamed answer as it goes on, with its own ending, or false for a line that ends the answer.
// A blank line, a comment (`:`, the engine's ping; any text after it is not passed), `data: [DONE]`, and `data: ` with
// one JSON object, cleaned. A carriage return anywhere but in the line's ending is refused, since a browser ends a line
// there too.
func cleanLine(line []byte) ([]byte, bool) {
	body, end := line, []byte(nil)
	switch {
	case bytes.HasSuffix(line, []byte("\r\n")):
		body, end = line[:len(line)-2], line[len(line)-2:]
	case bytes.HasSuffix(line, []byte("\n")):
		body, end = line[:len(line)-1], line[len(line)-1:]
	}
	if bytes.IndexByte(body, '\r') >= 0 {
		return nil, false
	}
	switch {
	case len(body) == 0:
		return line, true
	case body[0] == ':':
		return append([]byte(":"), end...), true
	case string(body) == "data: [DONE]":
		return line, true
	case !bytes.HasPrefix(body, []byte("data: ")) || len(body) < 7 || body[6] != '{':
		return nil, false
	}
	out, err := cleanJSON(body[6:])
	if err != nil {
		return nil, false
	}
	return append(append([]byte("data: "), out...), end...), true
}

// cleaner: a streamed answer read line by line, each Read giving the bytes of one finished line, cleaned, so that it
// goes on at once. skip: the bytes of its own output still to be left out, a replay's `from`. A line it does not know,
// or one longer than answerMax, ends the answer: the read fails, and the proxy cuts the connection.
type cleaner struct {
	src  *bufio.Reader
	body io.ReadCloser
	skip int64
	out  []byte
	line []byte
	err  error
	logf func(string, ...any)
}

func newCleaner(body io.ReadCloser, skip int64, logf func(string, ...any)) *cleaner {
	return &cleaner{src: bufio.NewReader(body), body: body, skip: skip, logf: logf}
}

func (c *cleaner) Read(p []byte) (int, error) {
	for len(c.out) == 0 {
		if c.err != nil {
			return 0, c.err
		}
		raw, err := c.next()
		if err != nil {
			c.err = err
			continue
		}
		out, ok := cleanLine(raw)
		if !ok {
			c.err = errLine
			c.logf("a streamed answer was cut off: %v", c.err)
			continue
		}
		if c.skip > 0 {
			n := min(c.skip, int64(len(out)))
			out = out[n:]
			c.skip -= n
		}
		c.out = out
	}
	n := copy(p, c.out)
	c.out = c.out[n:]
	return n, nil
}

// next: the next line, up to and with its `\n`; at the end, what is left without one; however many reads that takes.
func (c *cleaner) next() ([]byte, error) {
	c.line = c.line[:0]
	for {
		b, err := c.src.ReadSlice('\n')
		if len(c.line)+len(b) > answerMax {
			c.logf("a streamed answer was cut off: %v", errLongLine)
			return nil, errLongLine
		}
		c.line = append(c.line, b...)
		switch {
		case err == nil:
			return c.line, nil
		case err == bufio.ErrBufferFull:
			continue
		case err == io.EOF && len(c.line) > 0:
			return c.line, nil
		}
		return nil, err
	}
}

func (c *cleaner) Close() error { return c.body.Close() }

// cleaned: whether the answer to req is one cleanAnswer cleans, when its status is 200: a chat's, and a replay's (its
// DELETE answers nothing).
func cleaned(req *http.Request) bool {
	p, m := req.URL.Path, req.Method
	return p == "/v1/chat/completions" && m == http.MethodPost || p == "/v1/stream" && m == http.MethodGet
}

// cleanAnswer: an answer of POST /v1/chat/completions or GET /v1/stream with status 200, cleaned (section 3, step 2).
// A stream goes on line by line, without a length, from the device's own `from`; any other is read whole and cleaned as
// one JSON value.
func (e *engine) cleanAnswer(resp *http.Response, from int64) error {
	if resp.Header.Get("Content-Encoding") != "" {
		return errors.New("an answer to clean came compressed")
	}
	if mt, _, _ := mime.ParseMediaType(resp.Header.Get("Content-Type")); mt == "text/event-stream" {
		resp.Body = newCleaner(resp.Body, from, e.logf)
		resp.Header.Del("Content-Length")
		resp.ContentLength = -1
		return nil
	}
	body, err := io.ReadAll(io.LimitReader(resp.Body, answerMax+1))
	resp.Body.Close()
	if err != nil || len(body) > answerMax {
		return errors.New("an answer to clean could not be read")
	}
	out, err := cleanJSON(body)
	if err != nil {
		return err
	}
	out = append(out, '\n')
	resp.Body = io.NopCloser(bytes.NewReader(out))
	resp.ContentLength = int64(len(out))
	resp.Header.Set("Content-Length", strconv.Itoa(len(out)))
	return nil
}

// replayFrom: a replay's `from` as the device counts it, in the front door's cleaned bytes: absent or empty is 0, and
// anything but 1 to 18 digits is refused.
func replayFrom(r *http.Request) (int64, bool) {
	f, ok := r.URL.Query()["from"]
	if !ok || len(f) == 0 || f[0] == "" {
		return 0, true
	}
	if len(f[0]) > 18 || strings.Trim(f[0], "0123456789") != "" {
		return 0, false
	}
	n, err := strconv.ParseInt(f[0], 10, 64)
	return n, err == nil
}
