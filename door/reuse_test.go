package main

// The cleaning of what tells of the engine's reuse (docs/plans/reuse-window.md, section 3) at the level the suite's T285
// does not reach cheaply: every line's form, a line in pieces, the replay's offset at every byte, and `from` exactly.

import (
	"bytes"
	"io"
	"net/http"
	"strings"
	"testing"
	"time"
)

const telling = `{"choices":[{"delta":{"content":"a <b> & \u2028 é"},"index":0}],"id_slot":0,"__verbose":{"x":1},` +
	`"prompt_progress":{"total":9,"cache":4},"timings":{"cache_n":4,"prompt_n":5,"prompt_ms":1.50,"predicted_n":3,` +
	`"predicted_per_second":36.90,"draft_n":1,"draft_n_accepted":1,"later":7},"usage":{"prompt_tokens":9,` +
	`"prompt_tokens_details":{"cached_tokens":4}},"more":[{"tokens_cached":4,"keep":true}]}`

const cleanedTelling = `{"choices":[{"delta":{"content":"a <b> & \u2028 é"},"index":0}],"more":[{"keep":true}],` +
	`"timings":{"draft_n":1,"draft_n_accepted":1,"predicted_n":3,"predicted_per_second":36.90},"usage":{"prompt_tokens":9}}`

func TestCleanJSON(t *testing.T) {
	out, err := cleanJSON([]byte(telling))
	if err != nil || string(out) != cleanedTelling {
		t.Fatalf("cleanJSON gave\n%s\n%v", out, err)
	}
	out, err = cleanJSON([]byte(`{"usage":{"prompt_tokens_details":{"cached_tokens":1,"audio_tokens":0}}}`))
	if err != nil || string(out) != `{"usage":{"prompt_tokens_details":{"audio_tokens":0}}}` {
		t.Errorf("a prompt_tokens_details with more in it: %s %v", out, err)
	}
	for _, bad := range []string{``, `{`, `{}{}`, `{} x`, `nope`} {
		if _, err := cleanJSON([]byte(bad)); err == nil {
			t.Errorf("cleanJSON took %q", bad)
		}
	}
}

func TestCleanLine(t *testing.T) {
	for in, want := range map[string]string{
		"\n": "\n", "\r\n": "\r\n", ":\n": ":\n", ": progress 4\n": ":\n", "data: [DONE]\n": "data: [DONE]\n",
		`data: {"id_slot":1,"b":2,"a":1}` + "\n":            `data: {"a":1,"b":2}` + "\n",
		`data: {"error":{"id_slot":0,"code":500}}` + "\r\n": `data: {"error":{"code":500}}` + "\r\n",
		`data: {"a":1}`: `data: {"a":1}`,
	} {
		got, ok := cleanLine([]byte(in))
		if !ok || string(got) != want {
			t.Errorf("cleanLine(%q) = %q, %v; not %q", in, got, ok, want)
		}
	}
	for _, in := range []string{"event: x\n", "data:{\"a\":1}\n", "data: [1]\n", "data: 1\n", "data: {\"a\":1} {}\n",
		"data: {\"a\"\n", "id: 7\n", "data: [DONE] \n", ":\rdata: {\"cache_n\":1}\n", "data: {\"a\":1}\r\r\n", "x\n"} {
		if got, ok := cleanLine([]byte(in)); ok {
			t.Errorf("cleanLine(%q) passed %q", in, got)
		}
	}
}

// read: what a cleaner gives, Read by Read.
func read(c *cleaner) ([]string, error) {
	var reads []string
	buf := make([]byte, 1<<16)
	for {
		n, err := c.Read(buf)
		if n > 0 {
			reads = append(reads, string(buf[:n]))
		}
		if err == io.EOF {
			return reads, nil
		}
		if err != nil {
			return reads, err
		}
	}
}

func nolog(string, ...any) {}

func TestCleaner(t *testing.T) {
	raw := "data: " + telling + "\n\n:\n\ndata: {\"b\":1,\"a\":2}\n\ndata: [DONE]\n\n"
	whole := "data: " + cleanedTelling + "\n\n:\n\ndata: {\"a\":2,\"b\":1}\n\ndata: [DONE]\n\n"
	reads, err := read(newCleaner(io.NopCloser(strings.NewReader(raw)), 0, nolog))
	if err != nil || strings.Join(reads, "") != whole {
		t.Fatalf("the cleaner gave %q, %v", reads, err)
	}
	for _, r := range reads {
		if strings.Count(r, "\n") != 1 {
			t.Errorf("a Read gave other than one line: %q", r)
		}
	}
	for from := 0; from <= len(whole)+3; from++ {
		reads, err := read(newCleaner(io.NopCloser(strings.NewReader(raw)), int64(from), nolog))
		if want := whole[min(from, len(whole)):]; err != nil || strings.Join(reads, "") != want {
			t.Fatalf("from %d: %q, %v; not %q", from, strings.Join(reads, ""), err, want)
		}
	}
	reads, err = read(newCleaner(io.NopCloser(strings.NewReader("data: {\"a\":1}\n\nevent: x\ndata: {}\n\n")), 0, nolog))
	if err != errLine || strings.Join(reads, "") != "data: {\"a\":1}\n\n" {
		t.Errorf("a line it does not know: %q, %v", reads, err)
	}
	long := "data: {\"a\":\"" + strings.Repeat("x", answerMax) + "\"}\n"
	if reads, err = read(newCleaner(io.NopCloser(strings.NewReader(long)), 0, nolog)); err != errLongLine || len(reads) != 0 {
		t.Errorf("a line longer than answerMax: %d reads, %v", len(reads), err)
	}
}

// A line that comes in two writes, a moment apart, goes on once whole, and the line before it goes on without waiting.
func TestCleanerPieces(t *testing.T) {
	pr, pw := io.Pipe()
	go func() {
		pw.Write([]byte("data: {\"id_slot\":0,\"a\":1}\n\ndata: {\"prompt_n\":3,"))
		time.Sleep(100 * time.Millisecond)
		pw.Write([]byte("\"b\":2}\n\n"))
		pw.Close()
	}()
	c := newCleaner(pr, 0, nolog)
	buf := make([]byte, 1<<16)
	t0 := time.Now()
	n, err := c.Read(buf)
	if err != nil || string(buf[:n]) != "data: {\"a\":1}\n" || time.Since(t0) > 50*time.Millisecond {
		t.Fatalf("the first line: %q, %v, after %v", buf[:n], err, time.Since(t0))
	}
	reads, err := read(c)
	if err != nil || strings.Join(reads, "") != "\ndata: {\"b\":2}\n\n" {
		t.Errorf("the rest: %q, %v", reads, err)
	}
}

func TestReplayFrom(t *testing.T) {
	for q, want := range map[string]int64{"conv_id=a": 0, "conv_id=a&from=": 0, "from=0": 0, "from=12": 12,
		"from=007": 7, "from=999999999999999999": 999999999999999999, "from=5&from=x": 5} {
		r, _ := http.NewRequest(http.MethodGet, "http://x/v1/stream?"+q, nil)
		if n, ok := replayFrom(r); !ok || n != want {
			t.Errorf("%s: %d, %v; not %d", q, n, ok, want)
		}
	}
	for _, q := range []string{"from=-1", "from=12abc", "from=1234567890123456789", "from=+1", "from=%201", "from=1.5", "from=x&from=5"} {
		r, _ := http.NewRequest(http.MethodGet, "http://x/v1/stream?"+q, nil)
		if n, ok := replayFrom(r); ok {
			t.Errorf("%s was taken, as %d", q, n)
		}
	}
}

func TestForgetReuse(t *testing.T) {
	out, refused := chatBody([]byte(`{"id_slot":0,"cache_prompt":false,"n_cache_reuse":1,"return_progress":true,`+
		`"verbose":true,"response_fields":["x"],"timings_per_token":true,"temperature":0.2,"stream":true,`+
		`"messages":[{"role":"user","content":"Hi.","id_slot":3}]}`), time.Now())
	if refused != "" || string(bytes.TrimSpace(out)) !=
		`{"messages":[{"content":"Hi.","id_slot":3,"role":"user"}],"stream":true,"temperature":0.2}` {
		t.Fatalf("chatBody gave %s %s", out, refused)
	}
}
