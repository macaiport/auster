package main

// The engine behind the front door, on 127.0.0.1 (section 11): what is passed to it, rebuilt where a device's ids
// are kept apart, and what comes back rewritten. A request in progress is cut off within a second of its device
// being revoked, and a kept answer is then deleted at the engine (section 9a).

import (
	"bytes"
	"compress/gzip"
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

// pagePolicy: the chat page's scripts load from the Mac alone (docs/plans/photos.md, section 7), so that no third
// party's code runs in the page that holds the conversations; the page's import of a HEIC converter from a CDN is
// refused. The rest is what the page at b12359 needs, measured by PH3a in Chromium and in WebKit (2026-12-14): its
// start script is inline and changes with each build of the engine, and pdf.js starts its worker from a blob, without
// which a PDF reaches the model with no text. No eval of either kind: a photo, a PDF's text and a PDF's pages as
// pictures all worked without, the page gives pdf.js no WebAssembly to load, and what evaluates code in the page
// (its tools) is off, since the engine job's customJson sends no tools. No host is named. And the page's requests reach
// the Mac alone (docs/plans/history.md, section 5), so that a script that got into the page cannot send a person's
// history anywhere else; a photo and a PDF, as text and as pictures, still work under the three, measured in Chromium
// and in WebKit on 2026-12-21 (scripts/photos/ph3a.py connect).
// Nothing an answer names is fetched from another address either (docs/plans/photos.md, section 7): a picture or a
// diagram in an answer made the browser ask the address it named, words of the chat in it, and the page's preview of an
// answer's HTML let that HTML ask for anything. So whatever the policy does not name is refused, and a picture, a font
// or a sound comes from the Mac or from the page itself. Measured in both on 2026-12-27: of eighteen ways to name another
// address, four were fetched as the answer came and three more at a press of Preview; now none is
// (scripts/photos/outside.py), and a photo and a PDF work as before (scripts/photos/ph3a.py --stand-in closed). When the
// engine's page changes, both are run again.
const pagePolicy = "default-src 'self'; script-src 'self' 'unsafe-inline'; worker-src 'self' blob:; connect-src 'self'; " +
	"style-src 'self' 'unsafe-inline'; font-src 'self' data:; img-src 'self' data: blob:; media-src 'self' data: blob:; " +
	"object-src 'none'; base-uri 'none'; form-action 'self'; frame-ancestors 'none'"

// pageMax: the most of `/` the front door reads, and unpacks, to judge it (docs/plans/history.md, section 5).
const pageMax = 32 << 20

type ctxKey struct{}

// pageKey: the request came with the page's cookie, so the names in its answer are for people to read (forPeople).
type pageKey struct{}

func forPeople(r *http.Request) bool { on, _ := r.Context().Value(pageKey{}).(bool); return on }

// rootKey: `/` asked by a device on the HTTPS listener with history not switched off, which the front door judges
// (asRoot, root); its value is whether the device takes gzip.
type rootKey struct{}

// reqInfo: what the proxy's hooks need to know of the request they serve.
type reqInfo struct {
	prefix string // the device's id and a `.`, in front of every conversation id it passes
	local  bool
	from   int64 // a replay's `from`, in the front door's cleaned bytes (docs/plans/reuse-window.md, RW5)
}

type engine struct {
	target *url.URL
	key    string
	recipe string
	st     store
	start  string // the engine job's start record, builds/<recipe>/start
	boot   string // this boot's session, or "" when the door job gave none
	logf   func(string, ...any)
	proxy  *httputil.ReverseProxy
	client *http.Client
	judge  func(page string) bool // the history's (history.judge): whether `/` as unpacked is listed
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
			if _, ok := pr.Out.Context().Value(rootKey{}).(bool); ok {
				pr.Out.Method = http.MethodGet // a HEAD of `/` too: its headers are those of the page the door sends
			}
			h := pr.Out.Header
			for _, k := range []string{"Cookie", "Authorization", "Origin", "Proxy-Authorization", "Forwarded",
				"X-Forwarded-For", "X-Forwarded-Host", "X-Forwarded-Proto", "Referer"} {
				h.Del(k)
			}
			h.Set("Authorization", "Bearer "+e.key)
		},
		ModifyResponse: func(resp *http.Response) error {
			if err := e.rewrite(resp); err != nil {
				return &rewriteError{err}
			}
			return nil
		},
		ErrorHandler: func(w http.ResponseWriter, r *http.Request, err error) {
			info, _ := r.Context().Value(ctxKey{}).(*reqInfo)
			if r.Context().Err() != nil {
				refuse(w, r, info != nil && info.local)
				return
			}
			var re *rewriteError
			if errors.As(err, &re) {
				e.logf("an answer of the engine's was refused: %v", err)
				apiError(w, http.StatusBadGateway, "engine_unavailable", "The engine isn't answering. Try again soon.")
				return
			}
			e.logf("engine unreachable: %v", err)
			if e.noRoom() {
				w.Header().Set("Auster-Reason", "no_room")
				apiError(w, http.StatusServiceUnavailable, "no_room", wordsNoRoom)
				return
			}
			apiError(w, http.StatusBadGateway, "engine_unavailable", "The engine isn't answering. Try again soon.")
		},
	}
	return e
}

// noRoom: whether the engine is away because another program holds the GPU memory it needs (docs/plans/give-way.md,
// section 6): the engine job's start record says no-room, of this boot. Looked at only when the engine gave no answer.
func (e *engine) noRoom() bool {
	rec := readRecord(e.start)
	return e.boot != "" && rec["boot"] == e.boot && rec["code"] == "no-room"
}

// pass: the request to the engine. For a device's request, its record and its account's are looked at once a
// second and before every chunk written back; a miss cancels the request, and a kept answer (conv, prefixed) is
// then deleted at the engine, so that no id reaches it again. from: a replay's, 0 for every other request.
func (e *engine) pass(w http.ResponseWriter, r *http.Request, d *device, local bool, conv string, from int64) {
	ctx, cancel := context.WithCancel(r.Context())
	defer cancel()
	info := &reqInfo{local: local, from: from}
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

// streamQuery: the query of GET and DELETE /v1/stream made anew from conv_id, prefixed, alone. A replay's `from` is
// the front door's own (replayFrom): the engine is always asked from 0, since its offsets count bytes the front door
// cleans (docs/plans/reuse-window.md, RW5).
func streamQuery(r *http.Request, prefix string) string {
	q := r.URL.Query()
	conv := prefix + q.Get("conv_id")
	nq := "conv_id=" + url.QueryEscape(conv)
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

const wordsNotObject = "The body is not one JSON object."

// chatBody: a new body for POST /v1/chat/completions from the one it parsed and judged (docs/plans/photos.md, section
// 7), so that the engine reads what the front door judged, a key given twice included; or the words of its refusal.
// It must be one JSON object, and each message's content a string, absent, null, or a list of parts each of which is
// text or a picture carried in the request: the engine fetches an image's http(s) address itself, and takes video
// and audio. The keys that steer the engine's slot or ask it to tell of its reuse are taken off (forgetReuse). A request
// that opens with a system message gets dateLine at that message's end; one with none goes on with none, since the
// model's own template then gives it one.
func chatBody(body []byte, now time.Time) ([]byte, string) {
	d := json.NewDecoder(bytes.NewReader(body))
	d.UseNumber()
	var v any
	if d.Decode(&v) != nil {
		return nil, wordsNotObject
	}
	if _, err := d.Token(); err != io.EOF {
		return nil, wordsNotObject
	}
	top, ok := v.(map[string]any)
	if !ok {
		return nil, wordsNotObject
	}
	forgetReuse(top)
	if msgs, ok := top["messages"].([]any); ok {
		for _, m := range msgs {
			if o, ok := m.(map[string]any); ok && !contentOK(o["content"]) {
				return nil, "Only text and pictures sent inside the request are taken."
			}
		}
		if len(msgs) > 0 {
			addDate(msgs[0], now)
		}
	}
	out, err := encodeAny(top)
	if err != nil {
		return nil, wordsNotObject
	}
	return out, ""
}

// dateLine: what a model cannot know by itself, the day and how old its knowledge is. Without it both of the recipe's
// models take it to be 2023 or 2024 and give what has changed since as if it were so; with it they count from the right
// day and say what may have changed, and phase 1's household questions come out no worse (measured 2026-12-15,
// recipes/household-assistant/findings.md, with these very words). The year is Mistral Small 4's, from its own template;
// nothing Auster has of Magistral Small states one, and its answers reach into 2024. A model added to registry.tsv that
// knows more needs another year here, and T263 asks for it. The day is the Mac's own.
func dateLine(now time.Time) string {
	return "\n\nToday is " + now.Format("Monday, 2 January 2006") + ". Your knowledge stops in 2024 at the latest. " +
		"When an answer may have changed since then, say so in a few words. " +
		"Say nothing about this when the answer does not change with time."
}

func addDate(first any, now time.Time) {
	m, ok := first.(map[string]any)
	if !ok || m["role"] != "system" {
		return
	}
	switch c := m["content"].(type) {
	case string:
		m["content"] = c + dateLine(now)
	case []any:
		m["content"] = append(c, map[string]any{"type": "text", "text": dateLine(now)})
	}
}

func contentOK(c any) bool {
	switch t := c.(type) {
	case nil, string:
		return true
	case []any:
		for _, part := range t {
			if !partOK(part) {
				return false
			}
		}
		return true
	}
	return false
}

func partOK(x any) bool {
	p, ok := x.(map[string]any)
	if !ok {
		return false
	}
	switch p["type"] {
	case "text":
		return true
	case "image_url":
		img, ok := p["image_url"].(map[string]any)
		if !ok {
			return false
		}
		u, ok := img["url"].(string)
		return ok && strings.HasPrefix(u, "data:image/")
	}
	return false
}

// setBody: a body the front door made, whole, with its length; a request that came chunked goes on with a length.
func setBody(r *http.Request, b []byte) {
	r.Body = io.NopCloser(bytes.NewReader(b))
	r.ContentLength = int64(len(b))
	r.TransferEncoding = nil
	r.Header.Set("Content-Length", strconv.Itoa(len(b)))
}

// rewrite: the answers the front door rewrites: a chat's answer and a replay, cleaned of what tells of the engine's
// reuse (cleanAnswer); and, each read whole, GET /props for a device, /v1/models by the recipe's public id, and the
// lookup with each device's prefix taken off and anything without it left out. The chat page's files get the page's
// policy, whatever their status, and `/` asked to be judged is judged (root). The engine's own two headers that choose a
// page's process come off, since the front door has set them on every answer (alike, routes.go).
func (e *engine) rewrite(resp *http.Response) error {
	resp.Header.Del("Cross-Origin-Opener-Policy")
	resp.Header.Del("Cross-Origin-Embedder-Policy")
	path := resp.Request.URL.Path
	if pageFile(path) {
		resp.Header.Set("Content-Security-Policy", pagePolicy)
		if gz, ok := resp.Request.Context().Value(rootKey{}).(bool); ok && resp.StatusCode == http.StatusOK {
			return e.root(resp, gz)
		}
		return nil
	}
	if resp.StatusCode == http.StatusOK && cleaned(resp.Request) {
		var from int64
		if info, _ := resp.Request.Context().Value(ctxKey{}).(*reqInfo); info != nil {
			from = info.from
		}
		return e.cleanAnswer(resp, from)
	}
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
		out, err = propsForDevice(body)
	case "/v1/models":
		if forPeople(resp.Request) {
			out, err = byRecipe(body, "") // the chat page's list of models shows the engine's name, `Assistant`
		} else {
			out, err = byRecipe(body, e.recipe)
		}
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

// asRoot: `/` as the front door asks the engine for it, to judge it (docs/plans/history.md, section 5, "How the front
// door serves / and sw.js"): with gzip, the only way the engine serves it, and without the device's If-None-Match and
// If-Modified-Since, so that the whole page always comes; a HEAD is asked as a GET (newEngine's Rewrite). Whether the
// device takes gzip is kept for the answer.
func asRoot(r *http.Request) *http.Request {
	gz := takesGzip(strings.Join(r.Header.Values("Accept-Encoding"), ","))
	r.Header.Del("If-None-Match")
	r.Header.Del("If-Modified-Since")
	r.Header.Set("Accept-Encoding", "gzip")
	return r.WithContext(context.WithValue(r.Context(), rootKey{}, gz))
}

// takesGzip: whether an Accept-Encoding names gzip, with no q of 0.
func takesGzip(v string) bool {
	for _, part := range strings.Split(v, ",") {
		name, params, _ := strings.Cut(part, ";")
		if !strings.EqualFold(strings.TrimSpace(name), "gzip") {
			continue
		}
		if k, q, ok := strings.Cut(params, "="); ok && strings.EqualFold(strings.TrimSpace(k), "q") {
			if f, err := strconv.ParseFloat(strings.TrimSpace(q), 64); err == nil && f == 0 {
				continue
			}
		}
		return true
	}
	return false
}

// root: `/` judged by the sha256 of its bytes unpacked, under pageMax, gzipped or not as the engine sent it (section 5).
// A page not listed goes on as the engine sent it, byte for byte. A listed page gets the script's line straight after
// its <head> (withLine), and goes with no ETag, with its own Content-Length, gzipped again for a device that takes it,
// and Cache-Control no-cache, so that every load asks the Mac and no device is told "not changed" and goes on with a
// page that names an older script. A page that cannot be read or unpacked is refused as any rewritten answer is.
func (e *engine) root(resp *http.Response, gz bool) error {
	raw, err := io.ReadAll(io.LimitReader(resp.Body, pageMax+1))
	resp.Body.Close()
	if err != nil || len(raw) > pageMax {
		return errors.New("the chat page could not be read")
	}
	page := raw
	switch resp.Header.Get("Content-Encoding") {
	case "gzip":
		zr, err := gzip.NewReader(bytes.NewReader(raw))
		if err == nil {
			page, err = io.ReadAll(io.LimitReader(zr, pageMax+1))
		}
		if err != nil || len(page) > pageMax {
			return errors.New("the chat page could not be unpacked")
		}
	case "":
	default:
		return errors.New("the chat page came in an encoding the front door does not unpack")
	}
	sum := hashHex(string(page))
	out := raw
	if e.judge != nil && e.judge(sum) {
		out = withLine(page, sum)
		h := resp.Header
		h.Del("ETag")
		h.Del("Content-Encoding")
		h.Set("Cache-Control", "no-cache")
		if gz {
			var b bytes.Buffer
			zw := gzip.NewWriter(&b)
			zw.Write(out)
			zw.Close()
			out = b.Bytes()
			h.Set("Content-Encoding", "gzip")
		}
	}
	resp.Body = io.NopCloser(bytes.NewReader(out))
	resp.ContentLength = int64(len(out))
	resp.Header.Set("Content-Length", strconv.Itoa(len(out)))
	return nil
}

// withLine: the page with the script's line straight after its first <head>, so that the script runs before any of the
// page's own code and names the page it came with; the page as it is when it has no <head>.
func withLine(page []byte, sum string) []byte {
	i := bytes.Index(page, []byte("<head>"))
	if i < 0 {
		return page
	}
	i += len("<head>")
	line := "\n<script src=\"/auster/v1/history.js?p=" + sum + "\"></script>"
	out := make([]byte, 0, len(page)+len(line))
	out = append(out, page[:i]...)
	out = append(out, line...)
	return append(out, page[i:]...)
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

// propsForDevice: /props as a device gets it. model_path, the model file's full path, which names the Mac user's
// account (M6), is taken out wherever it is; and modalities.video, where the key is there, is set false, since the
// front door takes no video in a chat (docs/plans/photos.md, section 7), so that the page refuses one with its own
// words. vision is left as the engine says it.
func propsForDevice(body []byte) ([]byte, error) {
	v, err := decodeAny(body)
	if err != nil {
		return nil, err
	}
	var walk func(any)
	walk = func(x any) {
		switch t := x.(type) {
		case map[string]any:
			delete(t, "model_path")
			if m, ok := t["modalities"].(map[string]any); ok {
				if _, ok := m["video"]; ok {
					m["video"] = false
				}
			}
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

// byRecipe: the engine names its model by its --alias, `Assistant`; a program that asks with a key sees the recipe's public id
// instead, which does not change, and the chat page, with recipe "", the engine's name, since it shows its list to people
// (owner, 2026-12-19, of the page's list on a phone: "The model names are not user friendly").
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
			if recipe != "" && names[t] {
				return recipe
			}
		}
		return x
	}
	return encodeAny(walk(top))
}

// ownAnswers: the lookup's answer with the asking device's prefix taken off each conversation_id, leaving out any
// entry that does not carry it, and without total_bytes, the length of the engine's own bytes, which differs with its
// reuse (docs/plans/reuse-window.md, section 3).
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
		delete(entry, "total_bytes")
		out = append(out, entry)
	}
	return json.Marshal(out)
}
