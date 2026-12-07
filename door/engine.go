package main

// The engine behind the front door, on 127.0.0.1 (section 11): what is passed to it, rebuilt where a device's ids
// are kept apart, and what comes back rewritten. A request in progress is cut off within a second of its device
// being revoked, and a kept answer is then deleted at the engine (section 9a).

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"io"
	"net/http"
	"net/http/httputil"
	"net/url"
	"strconv"
	"strings"
	"sync/atomic"
	"time"
)

const (
	bodyMax   = 16 << 20 // a chat request, its history included
	lookupMax = 64 << 10
	answerMax = 4 << 20 // an answer the front door rewrites
)

type ctxKey struct{}

// reqInfo: what the proxy's hooks need to know of the request they serve.
type reqInfo struct {
	prefix string // the device's id and a `.`, in front of every conversation id it passes
	local  bool
}

type engine struct {
	target *url.URL
	key    string
	recipe string
	st     store
	logf   func(string, ...any)
	proxy  *httputil.ReverseProxy
	client *http.Client
}

func newEngine(addr, key, recipe string, st store, logf func(string, ...any)) *engine {
	// The engine is on 127.0.0.1, never behind a proxy, and gets the client's Accept-Encoding or none: Go's transport
	// would otherwise ask for gzip itself and undo it out of sight.
	tr := http.DefaultTransport.(*http.Transport).Clone()
	tr.Proxy = nil
	tr.DisableCompression = true
	e := &engine{target: &url.URL{Scheme: "http", Host: addr}, key: key, recipe: recipe, st: st, logf: logf,
		client: &http.Client{Timeout: 5 * time.Second, Transport: tr}}
	e.proxy = &httputil.ReverseProxy{
		Transport: tr,
		Rewrite: func(pr *httputil.ProxyRequest) {
			pr.SetURL(e.target)
			h := pr.Out.Header
			for _, k := range []string{"Cookie", "Authorization", "Origin", "Proxy-Authorization", "Forwarded",
				"X-Forwarded-For", "X-Forwarded-Host", "X-Forwarded-Proto", "Referer"} {
				h.Del(k)
			}
			h.Set("Authorization", "Bearer "+e.key)
		},
		ModifyResponse: e.rewrite,
		ErrorHandler: func(w http.ResponseWriter, r *http.Request, err error) {
			info, _ := r.Context().Value(ctxKey{}).(*reqInfo)
			if r.Context().Err() != nil {
				refuse(w, r, info != nil && info.local)
				return
			}
			e.logf("engine unreachable: %v", err)
			apiError(w, http.StatusBadGateway, "engine_unavailable", "The engine isn't answering. Try again soon.")
		},
	}
	return e
}

// pass: the request to the engine. For a device's request, its record and its account's are looked at once a
// second and before every chunk written back; a miss cancels the request, and a kept answer (conv, prefixed) is
// then deleted at the engine, so that no id reaches it again.
func (e *engine) pass(w http.ResponseWriter, r *http.Request, d *device, local bool, conv string) {
	ctx, cancel := context.WithCancel(r.Context())
	defer cancel()
	info := &reqInfo{local: local}
	if d != nil {
		info.prefix = d.id + "."
	}
	r = r.WithContext(context.WithValue(ctx, ctxKey{}, info))
	if d == nil {
		e.proxy.ServeHTTP(w, r)
		return
	}
	var revoked atomic.Bool
	gone := func() bool {
		if revoked.Load() {
			return true
		}
		if !e.st.good(d) {
			revoked.Store(true)
			cancel()
			return true
		}
		return false
	}
	done := make(chan struct{})
	defer func() {
		close(done)
		if revoked.Load() {
			e.logf("revoked device %s cut off", d.id)
			if conv != "" {
				go e.deleteStream(conv)
			}
		}
	}()
	go func() {
		t := time.NewTicker(500 * time.Millisecond)
		defer t.Stop()
		for {
			select {
			case <-done:
				return
			case <-t.C:
				if gone() {
					return
				}
			}
		}
	}()
	e.proxy.ServeHTTP(&guarded{ResponseWriter: w, gone: gone}, r)
}

// guarded: a response writer that refuses to write once the device is gone, which ends the copy of the engine's
// answer.
type guarded struct {
	http.ResponseWriter
	gone func() bool
}

var errRevoked = errors.New("device revoked")

func (g *guarded) Write(b []byte) (int, error) {
	if g.gone() {
		return 0, errRevoked
	}
	return g.ResponseWriter.Write(b)
}

func (g *guarded) Unwrap() http.ResponseWriter { return g.ResponseWriter }

func (e *engine) deleteStream(conv string) {
	req, err := http.NewRequest(http.MethodDelete, e.target.String()+"/v1/stream?conv_id="+url.QueryEscape(conv), nil)
	if err != nil {
		return
	}
	req.Header.Set("Authorization", "Bearer "+e.key)
	resp, err := e.client.Do(req)
	if err != nil {
		e.logf("delete of a kept answer failed: %v", err)
		return
	}
	io.Copy(io.Discard, io.LimitReader(resp.Body, 1<<16))
	resp.Body.Close()
}

// conversation: X-Conversation-Id set to the device's prefixed id, replacing every value the request carried under
// any case of its name, and dropped when empty (section 11). Go's server gives each header its canonical name.
func conversation(r *http.Request, prefix string) string {
	id := ""
	for k, v := range r.Header {
		if strings.EqualFold(k, "X-Conversation-Id") {
			if id == "" && len(v) > 0 {
				id = v[0]
			}
			delete(r.Header, k)
		}
	}
	if id == "" {
		return ""
	}
	r.Header.Set("X-Conversation-Id", prefix+id)
	return prefix + id
}

// streamQuery: the query of GET and DELETE /v1/stream made anew from conv_id, prefixed, and from.
func streamQuery(r *http.Request, prefix string) string {
	q := r.URL.Query()
	conv := prefix + q.Get("conv_id")
	nq := "conv_id=" + url.QueryEscape(conv)
	if f, ok := q["from"]; ok && len(f) > 0 {
		nq += "&from=" + url.QueryEscape(f[0])
	}
	r.URL.RawQuery = nq
	r.RequestURI = ""
	return conv
}

// lookupBody: a new body for POST /v1/streams/lookup from the ids of the one it parsed that are strings not empty,
// each prefixed; false when it does not parse.
func lookupBody(body []byte, prefix string) ([]byte, bool) {
	var in struct {
		IDs []json.RawMessage `json:"conversation_ids"`
	}
	if json.Unmarshal(body, &in) != nil || in.IDs == nil {
		return nil, false
	}
	ids := []string{}
	for _, raw := range in.IDs {
		var s *string // null gives nil, where a string would take it as ""
		if json.Unmarshal(raw, &s) == nil && s != nil && *s != "" {
			ids = append(ids, prefix+*s)
		}
	}
	out, _ := json.Marshal(map[string][]string{"conversation_ids": ids})
	return out, true
}

func setBody(r *http.Request, b []byte) {
	r.Body = io.NopCloser(bytes.NewReader(b))
	r.ContentLength = int64(len(b))
	r.Header.Set("Content-Length", strconv.Itoa(len(b)))
}

// rewrite: the answers the front door rewrites, each read whole: GET /props without model_path, /v1/models by the
// recipe's public id, and the lookup with each device's prefix taken off and anything without it left out.
func (e *engine) rewrite(resp *http.Response) error {
	path := resp.Request.URL.Path
	if resp.StatusCode != http.StatusOK || !(path == "/props" || path == "/v1/models" || path == "/v1/streams/lookup") {
		return nil
	}
	if resp.Header.Get("Content-Encoding") != "" {
		return errors.New("a rewritten answer came compressed")
	}
	body, err := io.ReadAll(io.LimitReader(resp.Body, answerMax+1))
	resp.Body.Close()
	if err != nil || len(body) > answerMax {
		return errors.New("a rewritten answer could not be read")
	}
	var out []byte
	switch path {
	case "/props":
		out, err = withoutModelPath(body)
	case "/v1/models":
		out, err = byRecipe(body, e.recipe)
	default:
		info, _ := resp.Request.Context().Value(ctxKey{}).(*reqInfo)
		if info == nil || info.prefix == "" {
			return errors.New("a lookup without a device")
		}
		out, err = ownAnswers(body, info.prefix)
	}
	if err != nil {
		return err
	}
	resp.Body = io.NopCloser(bytes.NewReader(out))
	resp.ContentLength = int64(len(out))
	resp.Header.Set("Content-Length", strconv.Itoa(len(out)))
	resp.Header.Set("Content-Type", "application/json; charset=utf-8")
	return nil
}

func decodeAny(b []byte) (any, error) {
	d := json.NewDecoder(bytes.NewReader(b))
	d.UseNumber()
	var v any
	if err := d.Decode(&v); err != nil {
		return nil, err
	}
	return v, nil
}

func encodeAny(v any) ([]byte, error) {
	var b bytes.Buffer
	enc := json.NewEncoder(&b)
	enc.SetEscapeHTML(false)
	if err := enc.Encode(v); err != nil {
		return nil, err
	}
	return b.Bytes(), nil
}

// withoutModelPath: model_path, the model file's full path, which names the Mac user's account (M6), taken out
// wherever it is.
func withoutModelPath(body []byte) ([]byte, error) {
	v, err := decodeAny(body)
	if err != nil {
		return nil, err
	}
	var walk func(any)
	walk = func(x any) {
		switch t := x.(type) {
		case map[string]any:
			delete(t, "model_path")
			for _, c := range t {
				walk(c)
			}
		case []any:
			for _, c := range t {
				walk(c)
			}
		}
	}
	walk(v)
	return encodeAny(v)
}

// byRecipe: the engine names its model by the build (its --alias); a client sees the recipe's public id instead.
func byRecipe(body []byte, recipe string) ([]byte, error) {
	v, err := decodeAny(body)
	if err != nil {
		return nil, err
	}
	top, ok := v.(map[string]any)
	if !ok {
		return nil, errors.New("/v1/models is not an object")
	}
	names := map[string]bool{}
	if data, ok := top["data"].([]any); ok {
		for _, m := range data {
			if o, ok := m.(map[string]any); ok {
				if id, ok := o["id"].(string); ok {
					names[id] = true
				}
			}
		}
	}
	var walk func(any) any
	walk = func(x any) any {
		switch t := x.(type) {
		case map[string]any:
			delete(t, "model_path")
			delete(t, "path")
			for k, c := range t {
				t[k] = walk(c)
			}
		case []any:
			for i, c := range t {
				t[i] = walk(c)
			}
		case string:
			if names[t] {
				return recipe
			}
		}
		return x
	}
	return encodeAny(walk(top))
}

// ownAnswers: the lookup's answer with the asking device's prefix taken off each conversation_id, leaving out any
// entry that does not carry it.
func ownAnswers(body []byte, prefix string) ([]byte, error) {
	var in []map[string]json.RawMessage
	if err := json.Unmarshal(body, &in); err != nil {
		return nil, err
	}
	out := []map[string]json.RawMessage{}
	for _, entry := range in {
		var id string
		if json.Unmarshal(entry["conversation_id"], &id) != nil || !strings.HasPrefix(id, prefix) {
			continue
		}
		own, _ := json.Marshal(strings.TrimPrefix(id, prefix))
		entry["conversation_id"] = own
		out = append(out, entry)
	}
	return json.Marshal(out)
}
