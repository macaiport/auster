package main

// T206's clauses on the chat page (docs/plans/history.md, section 8): the script's line put in once, and not at all with
// no <head>; /sw.js answered from the embedded file without the engine asked, the same bytes whatever the script's file
// holds. Through the HTTPS listener in front of an engine made here, and on the loopback listener for the difference.

import (
	"bytes"
	"compress/gzip"
	"io"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"sync/atomic"
	"testing"
	"time"
)

const pageCred = "cdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcdcd"

type pageFixture struct {
	*fixture
	page  []byte       // what the engine's `/` holds, unpacked
	plain bool         // the engine sends `/` as it is, not gzipped
	asked atomic.Int32 // requests the engine received
	https *listener
	lo    *listener
}

func newPageFixture(t *testing.T, page string) *pageFixture {
	t.Helper()
	pf := &pageFixture{fixture: newFixture(t), page: []byte(page)}
	srv := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		pf.asked.Add(1)
		body := []byte("the engine's own " + r.URL.Path)
		if r.URL.Path == "/" {
			body = pf.page
		}
		if !pf.plain {
			body = gz(body)
			w.Header().Set("Content-Encoding", "gzip")
		}
		w.Header().Set("ETag", `"`+hashHex(string(body))+`"`)
		w.Write(body)
	}))
	t.Cleanup(srv.Close)
	must(t, writeRecord(pf.st.path("devices", hashHex(pageCred)), "id", "dsamphonewebb", "account", testAccount,
		"kind", "browser", "paired", "2026-12-21", "probe", "0", "reach", "network"))
	eng := newEngine(strings.TrimPrefix(srv.URL, "http://"), "k", "r", pf.st, func(string, ...any) {})
	eng.judge = pf.h.judge
	d := &door{st: pf.st, eng: eng, hist: pf.h, logf: func(string, ...any) {}, now: time.Now}
	pf.https = &listener{d: d, kind: kindHTTPS, hosts: []string{"mac.local:8443"}, cookie: "__Host-auster"}
	pf.lo = &listener{d: d, kind: kindLoopback, hosts: []string{"127.0.0.1:8442"}, cookie: "auster-local"}
	return pf
}

func gz(b []byte) []byte {
	var out bytes.Buffer
	w := gzip.NewWriter(&out)
	w.Write(b)
	w.Close()
	return out.Bytes()
}

// get: a GET through a listener, with the device's credential; the status, the headers and the body unpacked.
func (pf *pageFixture) get(t *testing.T, l *listener, path string, hdr ...string) (int, http.Header, []byte) {
	t.Helper()
	r := httptest.NewRequest(http.MethodGet, path, nil)
	r.Host = l.hosts[0]
	r.Header.Set("Authorization", "Bearer "+pageCred)
	for i := 0; i+1 < len(hdr); i += 2 {
		r.Header.Set(hdr[i], hdr[i+1])
	}
	w := httptest.NewRecorder()
	l.ServeHTTP(w, r)
	body := w.Body.Bytes()
	if n := w.Header().Get("Content-Length"); n != "" && n != strconv.Itoa(len(body)) {
		t.Errorf("%s: Content-Length %s for %d bytes", path, n, len(body))
	}
	if w.Header().Get("Content-Encoding") == "gzip" {
		zr, err := gzip.NewReader(bytes.NewReader(body))
		if err != nil {
			t.Fatalf("%s: said gzip and does not unpack: %v", path, err)
		}
		body, _ = io.ReadAll(zr)
	}
	return w.Code, w.Header(), body
}

const lineStart = `<script src="/auster/v1/history.js?p=`

func TestHistoryLine(t *testing.T) {
	page := "<!doctype html><html lang=\"en\">\n\t<head>\n\t\t<meta charset=\"utf-8\" />\n\t</head>\n" +
		"\t<body><pre>&lt;head&gt; and <head> written again</pre></body>\n</html>\n"
	sum := hashHex(page)
	pf := newPageFixture(t, page)
	withList(t, testPage+"  "+hashHex(historyJS)+"\n"+sum+"  "+hashHex(historyJS)+"\n")
	want := strings.Replace(page, "<head>", "<head>\n"+lineStart+sum+`"></script>`, 1)
	for _, c := range []struct {
		what   string
		plain  bool
		accept string
	}{{"gzipped, to a device that takes gzip", false, "gzip, deflate, br"},
		{"gzipped, to a device that does not", false, ""},
		{"as it is, to a device that takes gzip", true, "gzip"}} {
		pf.plain = c.plain
		code, h, body := pf.get(t, pf.https, "/", "Accept-Encoding", c.accept, "If-None-Match", `"x"`)
		if code != 200 || string(body) != want {
			t.Errorf("%s: %d [%s], not the page with the line once", c.what, code, body)
		}
		if n := strings.Count(string(body), lineStart); n != 1 {
			t.Errorf("%s: the line is in %d times", c.what, n)
		}
		if (h.Get("Content-Encoding") == "gzip") != (c.accept != "") || h.Get("ETag") != "" ||
			h.Get("Cache-Control") != "no-cache" || h.Get("Content-Security-Policy") != pagePolicy {
			t.Errorf("%s: its headers %v", c.what, h)
		}
	}
	if pf.h.pageOff() {
		t.Error("a listed page: the state says page")
	}

	pf.plain = false
	pf.page = []byte("<!doctype html><html><body>no head</body></html>")
	withList(t, hashHex(string(pf.page))+"  "+hashHex(historyJS)+"\n")
	if code, _, body := pf.get(t, pf.https, "/", "Accept-Encoding", "gzip"); code != 200 || !bytes.Equal(body, pf.page) {
		t.Errorf("a listed page with no <head>: %d [%s], not the page as it is", code, body)
	}

	pf.page = []byte(page)
	if code, h, body := pf.get(t, pf.https, "/", "Accept-Encoding", "gzip"); code != 200 || string(body) != page ||
		h.Get("ETag") == "" || pf.h.pageOff() != true {
		t.Errorf("a page not listed: %d [%s] %v, not the engine's own, and the state not page", code, body, h)
	}
	rec := readRecord(filepath.Join(pf.root, "history", "page"))
	if rec["page"] != sum || rec["listed"] != "0" {
		t.Errorf("history/page: %v", rec)
	}

	withList(t, sum+"  "+hashHex(historyJS)+"\n")
	if _, _, body := pf.get(t, pf.lo, "/", "Accept-Encoding", "gzip"); string(body) != page {
		t.Errorf("a listed page on the loopback listener: [%s], not the engine's own", body)
	}
}

func TestHistoryWorker(t *testing.T) {
	pf := newPageFixture(t, "<html><head></head></html>")
	file, err := os.ReadFile("sw.js")
	must(t, err)
	was := historyJS
	t.Cleanup(func() { historyJS = was })
	for _, js := range []string{was, "self.addEventListener('install', () => self.skipWaiting());\n"} {
		historyJS = js
		before := pf.asked.Load()
		code, h, body := pf.get(t, pf.https, "/sw.js", "Accept-Encoding", "gzip")
		if code != 200 || !bytes.Equal(body, file) {
			t.Errorf("/sw.js: %d [%s], not door/sw.js", code, body)
		}
		if h.Get("Cache-Control") != "no-cache" || !strings.HasPrefix(h.Get("Content-Type"), "application/javascript") {
			t.Errorf("/sw.js: its headers %v", h)
		}
		if pf.asked.Load() != before {
			t.Error("/sw.js: the engine was asked")
		}
	}
	if _, _, body := pf.get(t, pf.lo, "/sw.js", "Accept-Encoding", "gzip"); string(body) != "the engine's own /sw.js" {
		t.Errorf("/sw.js on the loopback listener: [%s], not the engine's", body)
	}
}
