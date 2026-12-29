package main

// The three listeners and what each answers (docs/plans/front-door.md, sections 7, 11 and 12).

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"mime"
	"net/http"
	"path"
	"strings"
	"time"
	"unicode"
	"unicode/utf8"
)

const (
	maxAge     = 34560000 // 400 days, the most a browser keeps a cookie (FD5)
	apiVersion = "1"      // Auster's own routes are under /auster/v1/, and each answer says so in Auster-API-Version
)

type kind int

const (
	kindHTTPS kind = iota
	kindTrust
	kindLoopback
)

type door struct {
	st                  store
	name                string // the Mac's .local name, in lower case
	mac                 string // the name its household gave it, or "": shown to paired devices, never used to find it
	httpsPort, trustPrt int
	eng                 *engine
	hist                *history // the data root's history/ (docs/plans/history.md)
	rootDER             []byte
	pairLimit           *limiter
	trustedLimit        *limiter
	logf                func(string, ...any)
	now                 func() time.Time
}

type listener struct {
	d       *door
	kind    kind
	hosts   []string // the Host values it answers to
	origins []string // its own origins
	cookie  string
}

func (l *listener) local() bool { return l.kind == kindLoopback }

func (l *listener) ServeHTTP(w http.ResponseWriter, r *http.Request) {
	w.Header().Set("Auster-API-Version", apiVersion)
	if !l.hostOK(r.Host) {
		http.Error(w, "Refused.", http.StatusMisdirectedRequest)
		return
	}
	if l.kind == kindTrust {
		l.trust(w, r)
		return
	}
	alike(w.Header())
	l.serve(w, r)
}

// alike: the two headers that choose a page's process, the same on every answer of these listeners to one of the Mac's
// names, and in place of the engine's own (rewrite), so that the chat page, the pairing page and those that refuse are always in one. A page kept
// for the way back in a process of its own, which an iPad suspends, never answers the pairing page's deletions
// (docs/plans/history.md, section 10a, "F1's cause").
func alike(h http.Header) {
	h.Set("Cross-Origin-Opener-Policy", "same-origin")
	h.Set("Cross-Origin-Embedder-Policy", "require-corp")
}

// hostOK: every listener answers only to a Host that is one of its own names, which defeats DNS rebinding onto
// 127.0.0.1 included (section 12).
func (l *listener) hostOK(host string) bool {
	for _, h := range l.hosts {
		if strings.EqualFold(host, h) {
			return true
		}
	}
	return false
}

// originOK: section 12's rule. An Origin that is null or not this listener's own is refused; a request other than
// GET or HEAD that carries the cookie must carry this listener's Origin; a GET or HEAD carrying the cookie from
// another site must be a top-level navigation. Bearer without a cookie needs no Origin.
func (l *listener) originOK(r *http.Request, withCookie bool) bool {
	if vs, ok := r.Header["Origin"]; ok {
		if len(vs) != 1 {
			return false
		}
		for _, o := range l.origins {
			if strings.EqualFold(vs[0], o) {
				return true
			}
		}
		return false
	}
	if !withCookie {
		return true
	}
	if r.Method != http.MethodGet && r.Method != http.MethodHead {
		return false
	}
	switch r.Header.Get("Sec-Fetch-Site") {
	case "cross-site", "same-site":
		return r.Header.Get("Sec-Fetch-Mode") == "navigate" && r.Header.Get("Sec-Fetch-Dest") == "document"
	}
	return true
}

func forbid(w http.ResponseWriter, r *http.Request) {
	words := "This request came from another site, so it is refused."
	if document(r) {
		page(w, http.StatusForbidden, "<p>"+words+"</p>")
		return
	}
	apiError(w, http.StatusForbidden, "another_site", words)
}

// trust: the trust listener, plain HTTP on the old port: the trust step and nothing of the API (section 11).
func (l *listener) trust(w http.ResponseWriter, r *http.Request) {
	if r.URL.Path != "/ping" && !l.originOK(r, false) {
		forbid(w, r)
		return
	}
	if r.Method != http.MethodGet && r.Method != http.MethodHead {
		http.Error(w, "Refused.", http.StatusMethodNotAllowed)
		return
	}
	switch r.URL.Path {
	case "/", "/start":
		trustPage(w, l.d.name, l.d.trustPrt, l.d.httpsPort)
	case "/ping":
		image(w)
	case "/auster.mobileconfig":
		w.Header().Set("Content-Type", "application/x-apple-aspen-config")
		w.Header().Set("Cache-Control", "no-store")
		w.Write(profile(l.d.rootDER, l.d.name))
	case "/auster.crt":
		w.Header().Set("Content-Type", "application/x-x509-ca-cert")
		w.Header().Set("Content-Disposition", `attachment; filename="auster.crt"`)
		w.Header().Set("Cache-Control", "no-store")
		w.Write(l.d.rootDER)
	default:
		http.Error(w, "Not found.", http.StatusNotFound)
	}
}

// credential: the listener's cookie, or else Authorization: Bearer.
func (l *listener) credential(r *http.Request) (cred string, viaCookie bool) {
	if c, err := r.Cookie(l.cookie); err == nil {
		return c.Value, true
	}
	if a := r.Header.Get("Authorization"); len(a) > 7 && strings.EqualFold(a[:7], "Bearer ") {
		return strings.TrimSpace(a[7:]), false
	}
	return "", false
}

func setCookie(w http.ResponseWriter, value string, local bool) {
	if local {
		w.Header().Add("Set-Cookie", fmt.Sprintf("auster-local=%s; Path=/; Max-Age=%d; HttpOnly; SameSite=Lax",
			value, maxAge))
		return
	}
	w.Header().Add("Set-Cookie", fmt.Sprintf("__Host-auster=%s; Path=/; Max-Age=%d; Secure; HttpOnly; SameSite=Lax",
		value, maxAge))
}

// pageFile: the chat page's own files, which no route of the engine's API matches (section 11): /, anything under
// /_app/ or /recommended-mcp/, and a path of one segment with one of the page's endings.
func pageFile(p string) bool {
	if p == "/" {
		return true
	}
	if path.Clean(p) != p {
		return false
	}
	if strings.HasPrefix(p, "/_app/") || strings.HasPrefix(p, "/recommended-mcp/") {
		return true
	}
	seg := p[1:]
	if strings.Contains(seg, "/") {
		return false
	}
	for _, ext := range []string{".js", ".json", ".webmanifest", ".png", ".svg", ".ico"} {
		if strings.HasSuffix(seg, ext) && len(seg) > len(ext) {
			return true
		}
	}
	return false
}

// serve: the HTTPS listener and the loopback listener.
func (l *listener) serve(w http.ResponseWriter, r *http.Request) {
	p, m := r.URL.Path, r.Method
	get := m == http.MethodGet || m == http.MethodHead
	switch {
	case p == "/trusted" && l.kind == kindHTTPS && get:
		l.trusted(w, r)
		return
	case p == "/health" && get:
		l.d.eng.pass(w, r, nil, l.local(), "", 0)
		return
	case p == "/pair" && get:
		pairPage(w)
		return
	}
	cred, viaCookie := l.credential(r)
	_, withCookie := r.Header["Cookie"]
	if withCookie {
		_, err := r.Cookie(l.cookie)
		withCookie = err == nil
	}
	if !l.originOK(r, withCookie) {
		forbid(w, r)
		return
	}
	if p == "/pair" && m == http.MethodPost {
		curCookie := ""
		if viaCookie {
			curCookie = cred
		}
		l.pair(w, r, curCookie)
		return
	}
	d := l.device(cred)
	if d == nil || r.URL.RawPath != "" {
		refuse(w, r, l.local())
		return
	}
	if l.d.st.seen(d, l.d.now()) && viaCookie {
		setCookie(w, cred, l.local())
	}
	prefix := d.id + "."
	switch {
	case strings.HasPrefix(p, "/auster/v1/history/") && l.kind == kindHTTPS:
		l.d.hist.serve(w, r, d) // the door's own, so it answers while the engine is away (docs/plans/history.md, section 5)
	case p == "/auster/v1/history.js" && get && l.kind == kindHTTPS:
		l.d.hist.script(w, r) // for any paired device, whatever its state (docs/plans/history.md, section 5)
	case p == "/sw.js" && get && l.kind == kindHTTPS:
		worker(w) // Auster's own, and the engine is not asked (docs/plans/history.md, HD16)
	case p == "/auster/v1/whoami" && get:
		if d = l.d.hist.move(d); d == nil { // revoked while it moved (docs/plans/history.md, section 6)
			refuse(w, r, l.local())
			return
		}
		who := map[string]any{
			"account": map[string]string{"id": d.account, "label": l.d.st.label(d.account)},
			"device":  map[string]string{"id": d.id, "label": l.d.st.label(d.id), "kind": d.kind},
		}
		if l.d.mac != "" {
			who["mac"] = l.d.mac
		}
		writeJSON(w, http.StatusOK, who)
	case p == "/tools" && (m == http.MethodGet || m == http.MethodPost):
		// as the engine answers with its tools off (its res_403, server.cpp, at b12359)
		writeJSON(w, http.StatusForbidden, map[string]any{
			"error": map[string]string{"message": "this feature is disabled", "type": "feature_disabled"}})
	case (p == "/props" || p == "/v1/models") && get:
		r.Header.Del("Accept-Encoding")
		r = r.WithContext(context.WithValue(r.Context(), pageKey{}, viaCookie))
		l.d.eng.pass(w, r, d, l.local(), "", 0)
	case p == "/v1/chat/completions" && m == http.MethodPost:
		if r.ContentLength > bodyMax {
			apiError(w, http.StatusRequestEntityTooLarge, "too_large", "The request is too large.")
			return
		}
		body, err := io.ReadAll(http.MaxBytesReader(w, r.Body, bodyMax))
		if _, over := err.(*http.MaxBytesError); over {
			apiError(w, http.StatusRequestEntityTooLarge, "too_large", "The request is too large.")
			return
		}
		out, refused := chatBody(body, l.d.now())
		if err != nil {
			refused = wordsNotObject
		}
		if refused != "" {
			apiError(w, http.StatusBadRequest, "invalid_request", refused)
			return
		}
		setBody(r, out)
		r.Header.Del("Accept-Encoding") // its answer is cleaned (docs/plans/reuse-window.md), so it must come plain
		l.d.eng.pass(w, r, d, l.local(), conversation(r, prefix), 0)
	case p == "/v1/stream" && (m == http.MethodGet || m == http.MethodDelete):
		var from int64
		if m == http.MethodGet {
			f, ok := replayFrom(r)
			if !ok {
				apiError(w, http.StatusBadRequest, "invalid_request", "from is not a number of bytes.")
				return
			}
			from = f
			r.Header.Del("Accept-Encoding")
		}
		conv := streamQuery(r, prefix)
		if m == http.MethodDelete {
			conv = ""
		}
		l.d.eng.pass(w, r, d, l.local(), conv, from)
	case p == "/v1/streams/lookup" && m == http.MethodPost:
		body, err := io.ReadAll(http.MaxBytesReader(w, r.Body, lookupMax))
		nb, ok := lookupBody(body, prefix)
		if err != nil || !ok {
			apiError(w, http.StatusBadRequest, "invalid_request", "The body is not a list of conversation ids.")
			return
		}
		setBody(r, nb)
		r.Header.Del("Accept-Encoding")
		l.d.eng.pass(w, r, d, l.local(), "", 0)
	case pageFile(p) && get:
		if p == "/" && l.kind == kindHTTPS && !l.d.hist.off() {
			r = asRoot(r) // judged against the pages the script was tested with (docs/plans/history.md, section 5)
		}
		l.d.eng.pass(w, r, d, l.local(), "", 0)
	default:
		refuse(w, r, l.local())
	}
}

// macName: the name in the Mac's System Settings as a device may be shown it: 1 to 40 characters once trimmed, none of
// them a control or format character or a line break of Unicode's own (docs/plans/give-way.md, section 6); "" otherwise.
// Wider than a label (section 8), since macOS itself names a Mac with a curly apostrophe.
func macName(s string) string {
	s = strings.TrimSpace(s)
	if n := utf8.RuneCountInString(s); !utf8.ValidString(s) || n < 1 || n > 40 {
		return ""
	}
	for _, r := range s {
		if unicode.In(r, unicode.Cc, unicode.Cf, unicode.Zl, unicode.Zp) {
			return ""
		}
	}
	return s
}

// trusted: /trusted?s=<session>&n=<counter>, the image that loads only on a device that trusts the Mac. It marks a
// session that `auster pair` made, takes s only as 11 base64url characters, and answers the image for any s.
func (l *listener) trusted(w http.ResponseWriter, r *http.Request) {
	if !l.d.trustedLimit.allow(remoteIP(r), l.d.now()) {
		http.Error(w, "Too many requests.", http.StatusTooManyRequests)
		return
	}
	if s := r.URL.Query().Get("s"); reSession.MatchString(s) {
		l.d.st.mark(s, "trusted", "time", fmt.Sprint(l.d.now().Unix()))
	}
	image(w)
}

// kindOf: a device's kind from the fixed list (section 8), matched against the browser's user agent and whether
// the pairing page found a touch screen (an iPad's Safari presents itself as a Mac). Never the client's text.
func kindOf(ua string, touch bool) string {
	switch {
	case strings.Contains(ua, "iPhone"):
		return "iPhone"
	case strings.Contains(ua, "iPad"):
		return "iPad"
	case strings.Contains(ua, "Android"):
		return "Android"
	case strings.Contains(ua, "Macintosh") && touch:
		return "iPad"
	case strings.Contains(ua, "Macintosh"):
		return "Mac"
	}
	return "browser"
}

// defaultLabel: the kind and the time, "iPhone, paired 4 December 14:02".
func defaultLabel(kind string, now time.Time) string {
	word := kind
	if kind == "browser" {
		word = "A browser"
	}
	label := word + ", paired " + now.Local().Format("2 January 15:04")
	if !reLabel.MatchString(label) {
		return "A device"
	}
	return label
}

// device: the device a credential names, if it may be used on this listener. A device paired on the loopback
// listener holds a cookie that every server on 127.0.0.1 receives, whoever runs it (RFC 6265, section 8.5): another
// account on the Mac, or a sandboxed app, which cannot run `auster pair`. So its credential is good there alone.
func (l *listener) device(cred string) *device {
	d := l.d.st.lookup(cred)
	if d == nil || (!d.network && !l.local()) {
		return nil
	}
	return d
}

// pair: POST /pair, JSON {"code", "touch", "was", "replace", "check"}: the code for a credential (section 7). `was` is the
// account the device was last paired for, as it remembers it: once its record here is gone, by `auster device revoke`,
// only the device can say that what it keeps is another person's (docs/plans/app-store.md, AS15). `check` runs every
// test the pairing runs and answers before anything that spends the code: the pairing page asks it before it clears the
// device, so that a device is cleared only for a pairing the Mac would make (docs/plans/history.md, section 10a, F1).
func (l *listener) pair(w http.ResponseWriter, r *http.Request, curCookie string) {
	now := l.d.now()
	if !l.d.pairLimit.allow(remoteIP(r), now) {
		writeJSON(w, http.StatusTooManyRequests, map[string]string{"error": "busy"})
		return
	}
	if mt, _, err := mime.ParseMediaType(r.Header.Get("Content-Type")); err != nil || mt != "application/json" {
		writeJSON(w, http.StatusUnsupportedMediaType, map[string]string{"error": "json"})
		return
	}
	var in struct {
		Code    string `json:"code"`
		Touch   bool   `json:"touch"`
		Was     string `json:"was"`
		Replace bool   `json:"replace"`
		Check   bool   `json:"check"`
	}
	if json.NewDecoder(http.MaxBytesReader(w, r.Body, 4096)).Decode(&in) != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "body"})
		return
	}
	unknown := func() {
		l.d.logf("pairing refused: an unknown code")
		writeJSON(w, http.StatusForbidden, map[string]string{"error": "unknown"})
	}
	used := func() {
		l.d.logf("pairing refused: a code used a second time")
		writeJSON(w, http.StatusConflict, map[string]string{"error": "used"})
	}
	if !reHex32.MatchString(in.Code) {
		unknown()
		return
	}
	h := hashHex(in.Code)
	c, err := l.d.st.peekCode(h, now)
	if err == errUsed {
		used()
		return
	}
	// a code of `auster open` (no session) is good on the loopback listener alone, and a code of `auster pair` on
	// the HTTPS listener alone
	if err != nil || (c.session == "-") != l.local() || !isFile(l.d.st.path("accounts", c.account)) {
		unknown()
		return
	}
	var cur *device
	if curCookie != "" {
		cur = l.device(curCookie)
	}
	if cur != nil && cur.account == c.account {
		if in.Check { // nothing to remove, and the code kept for the pairing that follows
			writeJSON(w, http.StatusOK, map[string]bool{"already": true})
			return
		}
		l.d.st.dropCode(h)
		l.d.st.mark(c.session, "paired", "device", cur.id, "already", "1")
		l.d.logf("pairing: device %s was already paired to account %s; the code died unused", cur.id, c.account)
		writeJSON(w, http.StatusOK, map[string]any{"paired": true, "already": true, "account": c.account})
		return
	}
	if (cur != nil || in.Was != "" && in.Was != c.account) && !in.Replace {
		// whose the device was and whose the code is, which choose the pairing page's words and whether it clears
		// (docs/plans/history.md, HD18): `from` as the Mac knows the device, by its account (a moved file's when there
		// is one), or gone when only the device's `was` speaks
		from := "gone"
		if cur != nil {
			from = l.d.st.kindWord(cur.account)
		}
		writeJSON(w, http.StatusConflict, map[string]string{"error": "other-account", "from": from,
			"to": l.d.st.kindWord(c.account)})
		return
	}
	if in.Check {
		// every test passed: the pairing would go ahead. Nothing is taken, made, marked or logged
		writeJSON(w, http.StatusOK, map[string]bool{"ok": true})
		return
	}
	if c, err = l.d.st.takeCode(h, now); err == errUsed {
		used()
		return
	} else if err != nil {
		unknown()
		return
	}
	kind := kindOf(r.UserAgent(), in.Touch)
	label := c.label
	if label == "-" {
		label = defaultLabel(kind, now)
	}
	cred, d, err := l.d.st.newDevice(c.account, kind, label, !l.local(), now)
	if err != nil {
		l.d.logf("pairing failed: %v", err)
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "failed"})
		return
	}
	if cur != nil {
		l.d.st.forget(cur)
		l.d.logf("pairing: device %s replaced by %s", cur.id, d.id)
	}
	pin := "" // a person's device's number, written before the mark `auster pair` waits on (history.md, section 6)
	if !l.local() {
		pin = l.d.hist.pin(d)
	}
	l.d.st.mark(c.session, "paired", "device", d.id)
	l.d.st.seen(d, now)
	setCookie(w, cred, l.local())
	l.d.logf("paired: device %s, account %s", d.id, c.account)
	answer := map[string]any{"paired": true, "account": c.account}
	if pin != "" {
		answer["pin"] = pin
	}
	writeJSON(w, http.StatusOK, answer)
}
