package main

// What the suite's tests of the program (tests/t17*.sh) would have to wait seconds for, or cannot reach as cheaply:
// the limiter's refill with a clock of its own, the page's paths, a device's kind, the lookup's rewrites (total_bytes
// taken off), the day a model is told late in an evening, and which names of a Mac are shown (reuse_test.go: the
// cleaning of what tells of the engine's reuse). Run by
// the release gate as `go test -C door ./...`.

import (
	"strings"
	"testing"
	"time"
)

func TestLimiter(t *testing.T) {
	l := newLimiter(10, 6*time.Second)
	t0 := time.Unix(1796500000, 0)
	for i := 1; i <= 10; i++ {
		if !l.allow("a", t0) {
			t.Fatalf("attempt %d refused", i)
		}
	}
	if l.allow("a", t0) {
		t.Fatal("an 11th attempt at once was allowed")
	}
	if !l.allow("b", t0) {
		t.Fatal("another address was refused")
	}
	if l.allow("a", t0.Add(5*time.Second)) {
		t.Fatal("allowed before a token refilled")
	}
	if !l.allow("a", t0.Add(6*time.Second)) {
		t.Fatal("refused once a token refilled")
	}
	if l.allow("a", t0.Add(6*time.Second)) {
		t.Fatal("two attempts from one token")
	}
	n := 0
	for l.allow("a", t0.Add(time.Hour)) {
		n++
	}
	if n != 10 {
		t.Fatalf("an hour later the bucket held %d, not 10", n)
	}
}

func TestPageFile(t *testing.T) {
	for _, p := range []string{"/", "/_app/x.js", "/_app/immutable/a/b.css", "/recommended-mcp/x", "/sw.js",
		"/manifest.webmanifest", "/favicon.svg", "/favicon.ico", "/apple-splash-1.png", "/x.json"} {
		if !pageFile(p) {
			t.Errorf("%s is the page's, and was refused", p)
		}
	}
	for _, p := range []string{"/props", "/v1/models", "/completion", "/slots", "/metrics", "/a/b.js", "/.js",
		"/_app/../props", "/x.js/", "/v1/chat/completions", "//x.js", "/x.jsx"} {
		if pageFile(p) {
			t.Errorf("%s is not the page's, and was passed", p)
		}
	}
}

func TestKindOf(t *testing.T) {
	cases := []struct {
		ua    string
		touch bool
		kind  string
	}{
		{"Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) Version/27.2 Mobile Safari/604.1", true, "iPhone"},
		{"Mozilla/5.0 (iPad; CPU OS 27_2 like Mac OS X) Version/27.2 Mobile Safari/604.1", true, "iPad"},
		{"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Version/27.2 Safari/605.1.15", true, "iPad"},
		{"Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Version/27.2 Safari/605.1.15", false, "Mac"},
		{"Mozilla/5.0 (Linux; Android 16) Chrome/150.0 Mobile Safari/537.36", true, "Android"},
		{"curl/8.7.1", false, "browser"},
		{"", false, "browser"},
	}
	for _, c := range cases {
		if k := kindOf(c.ua, c.touch); k != c.kind {
			t.Errorf("kindOf(%q, %v) = %s, not %s", c.ua, c.touch, k, c.kind)
		}
	}
}

func TestLookup(t *testing.T) {
	body, ok := lookupBody([]byte(`{"conversation_ids":["talk","a.b",7,null,""]}`), "dabcdefghijkl.")
	if !ok || string(body) != `{"conversation_ids":["dabcdefghijkl.talk","dabcdefghijkl.a.b"]}` {
		t.Fatalf("lookupBody gave %s, %v", body, ok)
	}
	for _, bad := range []string{`not json`, `{}`, `{"conversation_ids":"talk"}`, `[]`} {
		if _, ok := lookupBody([]byte(bad), "d."); ok {
			t.Errorf("lookupBody took %s", bad)
		}
	}
	out, err := ownAnswers([]byte(`[{"conversation_id":"dA.talk","is_done":false,"total_bytes":4096},{"conversation_id":"dB.talk"},`+
		`{"conversation_id":"X"},{"conversation_id":7}]`), "dA.")
	if err != nil || string(out) != `[{"conversation_id":"talk","is_done":false}]` {
		t.Fatalf("ownAnswers gave %s, %v", out, err)
	}
}

// The day is the Mac's, not Greenwich's: at 23:30 on New Year's Eve in New York it is already the next year there.
func TestDateLine(t *testing.T) {
	at := time.Date(2026, 12, 31, 23, 30, 0, 0, time.FixedZone("", -5*3600))
	out, refused := chatBody([]byte(`{"messages":[{"role":"system","content":"Be brief."},{"role":"user","content":"Hi."}]}`), at)
	if refused != "" || !strings.Contains(string(out), `"Be brief.\n\nToday is Thursday, 31 December 2026. `) {
		t.Fatalf("got %s %s", out, refused)
	}
}

func TestMacName(t *testing.T) {
	forty := strings.Repeat("é", 40)
	for in, want := range map[string]string{
		"Kitchen iMac": "Kitchen iMac", "  Kitchen iMac\n": "Kitchen iMac", "Someone’s Mac": "Someone’s Mac",
		"my_mac": "my_mac", "キッチン": "キッチン", forty: forty,
		"": "", " \t ": "", forty + "é": "", "two\nlines": "", "a\tb": "", "bell\x07s": "", "\xff\xfe": "",
		"left\u202eright": "", "joined\u200dup": "", "line\u2028break": "", "para\u2029graph": "",
	} {
		if got := macName(in); got != want {
			t.Errorf("macName(%q) = %q, not %q", in, got, want)
		}
	}
}
