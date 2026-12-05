// Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M1 to M4, and M6's firewall half): a test front
// door for a session with the devices. It follows section 7's trust step and pairing closely enough to measure them,
// and nothing more. Go's standard library only. Not Auster's front door, which is built in door/.
//   - The trust listener (plain HTTP, the home address): /start, the trust page, whose script probes /ping by the
//     Mac's name and /trusted over HTTPS, on load, every three seconds and when the page is shown again; the
//     profiles, made here from the roots, the name and the port; /auster.crt, the root alone.
//   - The HTTPS listener (authority A's server certificate): /trusted marks a session trusted; /pair takes the
//     pairing code from the link's fragment and sets __Host-auster; /cookie says what the browser sent; anything
//     else goes to the test engine, with the engine's key, for a browser that holds a good cookie, which is set
//     again on each use.
//   - Two more HTTPS listeners for M1: authority A's certificate that also names something outside the constraint,
//     which every device must refuse, and authority B's.
//   - The loopback listener (plain HTTP): /pair, /cookie and the engine with auster-local, which has no Secure.
//   - The admin listener (loopback only): sessions and codes for devices.sh.
//
// Logs each request's listener, method, path, status, bytes and time, and the User-Agent of a page; never a query,
// a fragment, a cookie, a code or a key.
//
//	devices -dir <run folder> -name <name.local> -addr <home address> -engine <URL> -key <file> [-icon <png>]
package main

import (
	"bufio"
	"crypto/rand"
	"crypto/sha256"
	"crypto/tls"
	"crypto/x509"
	"encoding/base64"
	"encoding/hex"
	"encoding/json"
	"encoding/pem"
	"flag"
	"fmt"
	"html"
	"log"
	"net"
	"net/http"
	"net/http/httputil"
	"net/url"
	"os"
	"path/filepath"
	"strings"
	"sync"
	"time"
)

var build = "dev" // set by devices.sh, so that each rebuild is a different program

const (
	trustPort, httpsPort, outsidePort, bPort, localPort, adminPort = 18951, 18952, 18953, 18954, 18955, 18956
	maxAge                                                         = 34560000 // 400 days, FD5
)

var gif = []byte("GIF89a\x01\x00\x01\x00\x80\x00\x00\x00\x00\x00\xff\xff\xff!\xf9\x04\x01\x00\x00\x00\x00," +
	"\x00\x00\x00\x00\x01\x00\x01\x00\x00\x02\x02D\x01\x00;")

type session struct{ made, trusted, paired time.Time }

type cred struct {
	device  int
	local   bool
	made    time.Time
	renewed int
}

type door struct {
	mu       sync.Mutex
	name     string
	addr     string
	fp       string
	sessions map[string]*session
	codes    map[string]string // code -> session ("-" for a loopback code), deleted when used
	used     map[string]bool
	creds    map[string]*cred
	devices  int
	profiles map[string][]byte
	rootDER  []byte
	proxy    *httputil.ReverseProxy
}

func random(n int) []byte {
	b := make([]byte, n)
	if _, err := rand.Read(b); err != nil {
		log.Fatal(err)
	}
	return b
}

func uuid() string {
	b := random(16)
	b[6], b[8] = b[6]&0x0f|0x40, b[8]&0x3f|0x80
	h := hex.EncodeToString(b)
	return strings.ToUpper(h[0:8] + "-" + h[8:12] + "-" + h[12:16] + "-" + h[16:20] + "-" + h[20:])
}

// profile: a configuration profile holding one root, and a Web Clip to the HTTPS listener when clip is true
// (section 7: FullScreen false, so that it opens in Safari and shares Safari's cookie).
func profile(rootDER []byte, label, name string, clip bool, icon []byte) []byte {
	id := "local.auster.test-p4." + strings.ToLower(uuid()[:8])
	var b strings.Builder
	b.WriteString(`<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>PayloadContent</key><array>
<dict><key>PayloadType</key><string>com.apple.security.root</string><key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + id + `.root</string><key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>` + html.EscapeString(label) + `</string>
<key>PayloadCertificateFileName</key><string>auster-test.cer</string>
<key>PayloadContent</key><data>` + base64.StdEncoding.EncodeToString(rootDER) + `</data></dict>
`)
	if clip {
		b.WriteString(`<dict><key>PayloadType</key><string>com.apple.webClip.managed</string>` +
			`<key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + id + `.clip</string><key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>Auster test icon</string><key>Label</key><string>Auster test</string>
<key>URL</key><string>https://` + html.EscapeString(name) + fmt.Sprintf(":%d/", httpsPort) + `</string>
<key>FullScreen</key><false/><key>IsRemovable</key><true/>`)
		if len(icon) > 0 {
			b.WriteString(`<key>Icon</key><data>` + base64.StdEncoding.EncodeToString(icon) + `</data>`)
		}
		b.WriteString("</dict>\n")
	}
	b.WriteString(`</array><key>PayloadType</key><string>Configuration</string><key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + id + `</string><key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>Auster test (phase 4), to remove after the test</string>
<key>PayloadOrganization</key><string>Auster phase 4 test</string>
<key>PayloadDescription</key><string>A test authority for measuring the trust step. Remove it after the test.</string>
<key>PayloadRemovalDisallowed</key><false/></dict></plist>
`)
	return []byte(b.String())
}

func readDER(path string) []byte {
	b, err := os.ReadFile(path)
	if err != nil {
		log.Fatal(err)
	}
	return b
}

// fingerprint: the base64url sha256 of the HTTPS listener's public key, as section 7's codes carry it.
func fingerprint(chain string) string {
	b, err := os.ReadFile(chain)
	if err != nil {
		log.Fatal(err)
	}
	blk, _ := pem.Decode(b)
	if blk == nil {
		log.Fatal("no certificate in " + chain)
	}
	c, err := x509.ParseCertificate(blk.Bytes)
	if err != nil {
		log.Fatal(err)
	}
	s := sha256.Sum256(c.RawSubjectPublicKeyInfo)
	return base64.RawURLEncoding.EncodeToString(s[:])
}

type recorder struct {
	http.ResponseWriter
	status, bytes int
}

func (r *recorder) WriteHeader(s int) { r.status = s; r.ResponseWriter.WriteHeader(s) }
func (r *recorder) Write(b []byte) (int, error) {
	n, err := r.ResponseWriter.Write(b)
	r.bytes += n
	return n, err
}
func (r *recorder) Unwrap() http.ResponseWriter { return r.ResponseWriter }

func logged(via string, h http.HandlerFunc) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) {
		t0 := time.Now()
		rec := &recorder{ResponseWriter: w, status: http.StatusOK}
		h(rec, r)
		ua := ""
		if r.Method == "GET" && strings.Contains(r.Header.Get("Accept"), "text/html") {
			ua = fmt.Sprintf(" ua=%q", r.UserAgent())
		}
		log.Printf("%s %s %s %d %d %.3f%s", via, r.Method, r.URL.Path, rec.status, rec.bytes,
			time.Since(t0).Seconds(), ua)
	}
}

func page(w http.ResponseWriter, status int, title, body string) {
	w.Header().Set("Content-Type", "text/html; charset=utf-8")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	fmt.Fprintf(w, `<!doctype html><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Auster test: %s</title><style>body{font:17px -apple-system,system-ui,sans-serif;margin:1.2em;max-width:36em}
li{margin:.4em 0}#log{font:13px ui-monospace,monospace;color:#555;white-space:pre-wrap}</style>
<h1>Auster test: %s</h1>%s`, title, title, body)
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(v)
}

const trustScript = `<p><b id="state">Checking…</b></p>
<div id="untrusted" hidden><ol>
<li><a href="/auster.mobileconfig">Get the test profile</a>, with its Home Screen icon</li>
<li><a href="/auster-noclip.mobileconfig">The same profile without the icon</a></li>
<li><a href="/auster-b.mobileconfig">Authority B's profile</a> (M1: a root that carries the constraint itself)</li>
<li><a href="/auster.crt">The certificate alone</a>, for Android and computers</li></ol>
<p>Then Settings, General, About, Certificate Trust Settings. This page notices the trust by itself.</p></div>
<div id="trusted" hidden><p>Scan the new code on the Mac's screen.</p>
<p>Once this browser is paired: <a id="chat">the chat page</a>.</p>
<p>For M1: <a id="out">a certificate that also names something outside the constraint</a> (must be refused);
<a id="b">authority B's server</a> (needs authority B's profile).</p></div>
<pre id="log"></pre>
<script>
const H = %q, TP = %d, SP = %d, OP = %d, BP = %d;
const s = location.hash.slice(1).split('.')[0], t0 = Date.now();
let n = 0, last = '';
document.getElementById('chat').href = 'https://' + H + ':' + SP + '/';
document.getElementById('out').href = 'https://' + H + ':' + OP + '/';
document.getElementById('b').href = 'https://' + H + ':' + BP + '/';
function note(m) { document.getElementById('log').textContent += ((Date.now() - t0) / 1000).toFixed(1) + ' s  ' + m + '\n'; }
function probe(u) { return new Promise(r => { const i = new Image(); i.onload = () => r(true); i.onerror = () => r(false); i.src = u; }); }
const words = {
  standalone: "This icon can't use Auster. Delete it, and use the Auster icon the profile added.",
  trusted: 'This device trusts the test Mac.',
  nosession: 'This device trusts the test Mac, but this page has no session: run devices.sh codes on the Mac.',
  noname: "This device can't find the Mac by its name. If a VPN app is on, turn it off while at home.",
  untrusted: "This device does not trust the test Mac yet."
};
async function check() {
  n++;
  const r = await Promise.all([probe('http://' + H + ':' + TP + '/ping?n=' + n),
    probe('https://' + H + ':' + SP + '/trusted?s=' + encodeURIComponent(s) + '&n=' + n)]);
  const st = navigator.standalone ? 'standalone' : r[1] ? (s ? 'trusted' : 'nosession') : r[0] ? 'untrusted' : 'noname';
  if (st === last) return;
  last = st;
  document.getElementById('state').textContent = words[st];
  document.getElementById('trusted').hidden = !(st === 'trusted' || st === 'nosession');
  document.getElementById('untrusted').hidden = !(st === 'untrusted' || st === 'noname');
  note(st + (n === 1 ? ' (first check)' : ''));
}
check();
setInterval(check, 3000);
document.addEventListener('visibilitychange', () => { if (!document.hidden) { note('shown again'); check(); } });
</script>`

const pairScript = `<p id="m">Pairing…</p>
<script>
const code = location.hash.slice(1).split('.')[0];
history.replaceState(null, '', location.pathname);
const m = document.getElementById('m');
if (!code) m.textContent = 'There is no code in this link.';
else fetch('/pair', {method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify({code})})
  .then(async r => {
    if (r.ok) { location.replace('/'); return; }
    const j = await r.json().catch(() => ({}));
    m.textContent = j.error === 'used' ? 'This code was already used by another device. Tell whoever runs the Mac.'
      : "This code isn't known.";
  }).catch(e => { m.textContent = 'The pairing failed: ' + e; });
</script>`

func (d *door) credential(r *http.Request, local bool) (string, *cred) {
	cookie := "__Host-auster"
	if local {
		cookie = "auster-local"
	}
	c, err := r.Cookie(cookie)
	if err != nil {
		return "", nil
	}
	d.mu.Lock()
	defer d.mu.Unlock()
	if cr := d.creds[c.Value]; cr != nil && cr.local == local {
		return c.Value, cr
	}
	return "", nil
}

func setCookie(w http.ResponseWriter, value string, local bool) {
	if local {
		w.Header().Add("Set-Cookie", fmt.Sprintf("auster-local=%s; Path=/; Max-Age=%d; HttpOnly; SameSite=Lax",
			value, maxAge))
	} else {
		w.Header().Add("Set-Cookie", fmt.Sprintf("__Host-auster=%s; Path=/; Max-Age=%d; Secure; HttpOnly; SameSite=Lax",
			value, maxAge))
	}
}

// pairPost: POST /pair with {"code": ...}, from this listener's own origin only (section 12).
func (d *door) pairPost(w http.ResponseWriter, r *http.Request, local bool, origin string) {
	if r.Header.Get("Origin") != origin {
		writeJSON(w, http.StatusForbidden, map[string]string{"error": "origin"})
		return
	}
	var in struct{ Code string }
	if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 1024)).Decode(&in); err != nil {
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": "body"})
		return
	}
	d.mu.Lock()
	sess, ok := d.codes[in.Code]
	if !ok || (sess == "-") != local {
		used := d.used[in.Code]
		d.mu.Unlock()
		if used {
			log.Printf("event pair refused: a code used a second time")
			writeJSON(w, http.StatusConflict, map[string]string{"error": "used"})
		} else {
			log.Printf("event pair refused: an unknown code")
			writeJSON(w, http.StatusForbidden, map[string]string{"error": "unknown"})
		}
		return
	}
	delete(d.codes, in.Code)
	d.used[in.Code] = true
	d.devices++
	value := hex.EncodeToString(random(32))
	d.creds[value] = &cred{device: d.devices, local: local, made: time.Now()}
	if s := d.sessions[sess]; s != nil {
		s.paired = time.Now()
		log.Printf("event paired: session %s, device %d, %.1f s after trust", sess, d.devices,
			s.paired.Sub(s.trusted).Seconds())
	} else {
		log.Printf("event paired: device %d, on the loopback listener", d.devices)
	}
	d.mu.Unlock()
	setCookie(w, value, local)
	writeJSON(w, http.StatusOK, map[string]bool{"paired": true})
}

func (d *door) cookiePage(w http.ResponseWriter, r *http.Request, local bool) {
	_, cr := d.credential(r, local)
	body := "<p>No credential came with this request.</p>"
	if cr != nil {
		d.mu.Lock()
		body = fmt.Sprintf("<p>Device %d's credential came with this request: made at %s, set again %d times.</p>",
			cr.device, cr.made.Format("15:04:05"), cr.renewed)
		d.mu.Unlock()
	}
	page(w, http.StatusOK, "cookie", body+`<p id="sa"></p><p><a href="/">The chat page</a></p>
<script>document.getElementById('sa').textContent = navigator.standalone ? 'This is a Home Screen web app.'
  : 'This is not a Home Screen web app.';</script>`)
}

// engine: the chat page and its API, for a browser with a good credential, which is set again on each use.
func (d *door) engine(w http.ResponseWriter, r *http.Request, local bool) {
	value, cr := d.credential(r, local)
	if cr == nil {
		if strings.Contains(r.Header.Get("Accept"), "text/html") {
			msg := "This device isn't paired with this Mac. Ask whoever runs the Mac to run devices.sh codes."
			if local {
				msg = "Run devices.sh local in Terminal, which opens a pairing link here."
			}
			page(w, http.StatusUnauthorized, "not paired", "<p>"+msg+"</p>")
		} else {
			writeJSON(w, http.StatusUnauthorized, map[string]string{"error": "not paired"})
		}
		return
	}
	d.mu.Lock()
	cr.renewed++
	d.mu.Unlock()
	setCookie(w, value, local)
	d.proxy.ServeHTTP(w, r)
}

func (d *door) trust(w http.ResponseWriter, r *http.Request) {
	switch r.URL.Path {
	case "/", "/start":
		page(w, http.StatusOK, "trust step", fmt.Sprintf(trustScript, d.name, trustPort, httpsPort, outsidePort, bPort))
	case "/ping":
		w.Header().Set("Content-Type", "image/gif")
		w.Header().Set("Cache-Control", "no-store")
		w.Write(gif)
	case "/auster.crt":
		w.Header().Set("Content-Type", "application/x-x509-ca-cert")
		w.Header().Set("Content-Disposition", `attachment; filename="auster-test.crt"`)
		w.Write(d.rootDER)
	default:
		p, ok := d.profiles[strings.TrimPrefix(r.URL.Path, "/")]
		if !ok {
			http.NotFound(w, r)
			return
		}
		w.Header().Set("Content-Type", "application/x-apple-aspen-config")
		w.Write(p)
	}
}

func (d *door) https(w http.ResponseWriter, r *http.Request) {
	switch {
	case r.URL.Path == "/trusted":
		s := r.URL.Query().Get("s")
		d.mu.Lock()
		if se := d.sessions[s]; se != nil && se.trusted.IsZero() {
			se.trusted = time.Now()
			log.Printf("event trusted: session %s, %.1f s after its trust code", s, se.trusted.Sub(se.made).Seconds())
		}
		d.mu.Unlock()
		w.Header().Set("Content-Type", "image/gif")
		w.Header().Set("Cache-Control", "no-store")
		w.Write(gif)
	case r.URL.Path == "/pair" && r.Method == "GET":
		page(w, http.StatusOK, "pairing", pairScript)
	case r.URL.Path == "/pair" && r.Method == "POST":
		d.pairPost(w, r, false, fmt.Sprintf("https://%s:%d", d.name, httpsPort))
	case r.URL.Path == "/cookie":
		d.cookiePage(w, r, false)
	default:
		d.engine(w, r, false)
	}
}

func (d *door) local(w http.ResponseWriter, r *http.Request) {
	switch {
	case r.URL.Path == "/pair" && r.Method == "GET":
		page(w, http.StatusOK, "pairing", pairScript)
	case r.URL.Path == "/pair" && r.Method == "POST":
		d.pairPost(w, r, true, fmt.Sprintf("http://127.0.0.1:%d", localPort))
	case r.URL.Path == "/cookie":
		d.cookiePage(w, r, true)
	default:
		d.engine(w, r, true)
	}
}

// admin, on the loopback address only, in plain text for devices.sh: POST /session gives a session and its trust
// code; GET /session?s= gives "trusted paired", each 0 or 1; POST /code?s= gives a pairing code; POST /local gives a
// pairing link for the loopback listener.
func (d *door) admin(w http.ResponseWriter, r *http.Request) {
	d.mu.Lock()
	defer d.mu.Unlock()
	w.Header().Set("Content-Type", "text/plain; charset=utf-8")
	s := r.URL.Query().Get("s")
	bit := func(t time.Time) int {
		if t.IsZero() {
			return 0
		}
		return 1
	}
	switch {
	case r.URL.Path == "/session" && r.Method == "POST":
		s = base64.RawURLEncoding.EncodeToString(random(8))
		d.sessions[s] = &session{made: time.Now()}
		fmt.Fprintf(w, "%s http://%s:%d/start#%s.%s\n", s, d.addr, trustPort, s, d.fp)
	case r.URL.Path == "/session" && d.sessions[s] != nil:
		fmt.Fprintf(w, "%d %d\n", bit(d.sessions[s].trusted), bit(d.sessions[s].paired))
	case r.URL.Path == "/code" && r.Method == "POST" && d.sessions[s] != nil:
		code := hex.EncodeToString(random(16))
		d.codes[code] = s
		fmt.Fprintf(w, "https://%s:%d/pair#%s.%s\n", d.name, httpsPort, code, d.fp)
	case r.URL.Path == "/local" && r.Method == "POST":
		code := hex.EncodeToString(random(16))
		d.codes[code] = "-"
		fmt.Fprintf(w, "http://127.0.0.1:%d/pair#%s\n", localPort, code)
	default:
		http.NotFound(w, r)
	}
}

func fixed(text string) http.HandlerFunc {
	return func(w http.ResponseWriter, r *http.Request) { page(w, http.StatusOK, "M1", "<p>"+text+"</p>") }
}

// toHTTPS: a TLS listener that answers a plain HTTP request, from a browser given the address without https://, with
// a redirect to the same path over HTTPS, in place of Go's "Client sent an HTTP request to an HTTPS server". Each
// connection's first byte decides: 0x16 begins a TLS handshake.
type toHTTPS struct {
	net.Listener
	via, base string
	conns     chan net.Conn
	err       chan error
}

type peeked struct {
	net.Conn
	r *bufio.Reader
}

func (c peeked) Read(b []byte) (int, error) { return c.r.Read(b) }

func redirecting(l net.Listener, via, base string) net.Listener {
	t := &toHTTPS{Listener: l, via: via, base: base, conns: make(chan net.Conn), err: make(chan error, 1)}
	go func() {
		for {
			c, err := l.Accept()
			if err != nil {
				t.err <- err
				return
			}
			go t.sort(c)
		}
	}()
	return t
}

func (t *toHTTPS) Accept() (net.Conn, error) {
	select {
	case c := <-t.conns:
		return c, nil
	case err := <-t.err:
		t.err <- err
		return nil, err
	}
}

func (t *toHTTPS) sort(c net.Conn) {
	r := bufio.NewReader(c)
	c.SetReadDeadline(time.Now().Add(10 * time.Second))
	first, err := r.Peek(1)
	c.SetReadDeadline(time.Time{})
	switch {
	case err != nil:
		c.Close()
	case first[0] == 0x16:
		t.conns <- peeked{c, r}
	default:
		defer c.Close()
		req, err := http.ReadRequest(r)
		if err != nil {
			return
		}
		fmt.Fprintf(c, "HTTP/1.1 308 Permanent Redirect\r\nLocation: %s%s\r\nContent-Length: 0\r\n"+
			"Connection: close\r\n\r\n", t.base, req.URL.RequestURI())
		log.Printf("%s %s %s 308 0 0.000 plain HTTP, sent to HTTPS", t.via, req.Method, req.URL.Path)
	}
}

func main() {
	dir := flag.String("dir", "", "the run folder, holding m1-authority.sh's files")
	name := flag.String("name", "", "the Mac's .local name")
	addr := flag.String("addr", "", "the address to listen at: the Mac's home address, or 127.0.0.1 for a dry run")
	engine := flag.String("engine", "", "the test engine's base URL")
	keyFile := flag.String("key", "", "a file whose first line is the test engine's key")
	iconFile := flag.String("icon", "", "a PNG for the Web Clip, optional")
	flag.Parse()
	target, err := url.Parse(*engine)
	if err != nil || *dir == "" || *name == "" || *addr == "" {
		log.Fatal("usage: devices -dir <run folder> -name <name.local> -addr <address> -engine <URL> -key <file>")
	}
	k, err := os.ReadFile(*keyFile)
	if err != nil {
		log.Fatal(err)
	}
	key := strings.TrimSpace(strings.SplitN(string(k), "\n", 2)[0])
	var icon []byte
	if *iconFile != "" {
		icon = readDER(*iconFile)
	}
	f := func(n string) string { return filepath.Join(*dir, n) }
	d := &door{name: *name, addr: *addr, fp: fingerprint(f("server-a.crt")), sessions: map[string]*session{},
		codes: map[string]string{}, used: map[string]bool{}, creds: map[string]*cred{}, rootDER: readDER(f("root-a.der"))}
	d.profiles = map[string][]byte{
		"auster.mobileconfig":        profile(d.rootDER, "Auster phase 4 test root A", *name, true, icon),
		"auster-noclip.mobileconfig": profile(d.rootDER, "Auster phase 4 test root A", *name, false, nil),
		"auster-b.mobileconfig":      profile(readDER(f("root-b.der")), "Auster phase 4 test root B", *name, false, nil),
	}
	// the copy to send by AirDrop (M2) is the same profile the trust page serves
	if err := os.WriteFile(f("auster.mobileconfig"), d.profiles["auster.mobileconfig"], 0o644); err != nil {
		log.Fatal(err)
	}
	d.proxy = &httputil.ReverseProxy{Rewrite: func(r *httputil.ProxyRequest) {
		r.SetURL(target)
		r.Out.Header.Set("Authorization", "Bearer "+key)
		r.Out.Header.Del("Cookie")
	}}
	tlsConf := &tls.Config{MinVersion: tls.VersionTLS12}
	at := func(port int) string { return fmt.Sprintf("%s:%d", *addr, port) }
	loop := func(port int) string { return fmt.Sprintf("127.0.0.1:%d", port) }
	errs := make(chan error)
	serve := func(a string, h http.HandlerFunc) { go func() { errs <- http.ListenAndServe(a, h) }() }
	// a device that refuses a certificate shows here as a handshake error, logged with its listener's name (M1)
	serveTLS := func(via string, port int, cert, k string, h http.HandlerFunc) {
		s := &http.Server{Handler: logged(via, h), TLSConfig: tlsConf,
			ErrorLog: log.New(log.Writer(), via+" ", log.LstdFlags|log.Lmsgprefix)}
		l, err := net.Listen("tcp", at(port))
		if err != nil {
			log.Fatal(err)
		}
		base := fmt.Sprintf("https://%s:%d", *name, port)
		go func() { errs <- s.ServeTLS(redirecting(l, via, base), f(cert), f(k)) }()
	}
	serve(at(trustPort), logged("trust", d.trust))
	serveTLS("https", httpsPort, "server-a.crt", "server-a.key", d.https)
	serveTLS("outside", outsidePort, "outside-a.crt", "outside-a.key", fixed(
		"This device accepted authority A's certificate that also names auster-test.example.com, outside the "+
			"constraint. That is a finding: it must be refused."))
	serveTLS("b", bPort, "server-b.crt", "server-b.key", fixed(
		"This device trusts authority B's server: a root that carries the name constraint itself."))
	if *addr != "127.0.0.1" {
		serve(loop(localPort), logged("local", d.local))
	} else {
		serve(at(localPort), logged("local", d.local))
	}
	serve(loop(adminPort), logged("admin", d.admin))
	log.Printf("devices %s listening at %s (trust %d, https %d, outside %d, b %d) and 127.0.0.1 (local %d, admin %d)",
		build, *addr, trustPort, httpsPort, outsidePort, bPort, localPort, adminPort)
	log.Fatal(<-errs)
}
