package main

// T206 (docs/plans/history.md, section 8): the store, in Go, where the suite's tests would have to win a race by luck:
// the file's name and its second line, the number's comparison, two writes at once with a hook that holds one between
// reading the number and the rename, a device's second PUT while its first is read, a revoke while a write is under
// way, and the counter rebuilt with an interrupted write swept. And T194's races: a revoke between the read of a
// device's record and the write of its number, and the same at its move. Run by tests/t206-history-go.sh.

import (
	"bytes"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"os"
	"path/filepath"
	"strconv"
	"strings"
	"sync"
	"testing"
	"time"
)

type fixture struct {
	root string
	st   store
	h    *history
	dev  *device
}

const testAccount = "asamsamsamsam"

// testPage: the page the fixture's writes name, put on the list with the script this program holds for each test.
var testPage = strings.Repeat("ab", 32)

// withList: door/history-pages as a test needs it, put back when the test ends.
func withList(t *testing.T, list string) {
	t.Helper()
	was := historyPages
	historyPages = list
	t.Cleanup(func() { historyPages = was })
}

func newFixture(t *testing.T) *fixture {
	t.Helper()
	root := t.TempDir()
	door := filepath.Join(root, "door")
	for _, d := range []string{"accounts", "devices", "names", "confirmed", "declined", "moves", "moved", "pins"} {
		must(t, os.MkdirAll(filepath.Join(door, d), 0o700))
	}
	for _, d := range []string{"c", "g", "x", "k", "seen"} {
		must(t, os.MkdirAll(filepath.Join(root, "history", testAccount, d), 0o700))
	}
	must(t, writeRecord(filepath.Join(root, "history", "id"), "id", "hidididididid"))
	must(t, writeRecord(filepath.Join(door, "accounts", testAccount), "kind", "person"))
	withList(t, testPage+"  "+hashHex(historyJS)+"\n")
	st := store{door: door}
	f := &fixture{root: root, st: st}
	f.dev = f.device(t, "dsamphoneone2")
	f.h = newHistory(filepath.Join(root, "history"), st, defaultLimits, time.Now, func(string, ...any) {})
	return f
}

func must(t *testing.T, err error) {
	t.Helper()
	if err != nil {
		t.Fatal(err)
	}
}

// device: a paired device's record, as pairing writes it, confirmed for the account.
func (f *fixture) device(t *testing.T, id string) *device {
	t.Helper()
	h := hashHex(id)
	must(t, writeRecord(f.st.path("devices", h), "id", id, "account", testAccount, "kind", "browser", "paired",
		"2026-12-20", "probe", "0", "reach", "network"))
	must(t, writeRecord(f.st.path("confirmed", id), "account", testAccount))
	return &device{hash: h, id: id, account: testAccount, kind: "browser", network: true}
}

func (f *fixture) do(d *device, method, path string, base string, body []byte) (int, map[string]any) {
	r := httptest.NewRequest(method, "/auster/v1/history/"+path, bytes.NewReader(body))
	if method == http.MethodPut {
		r.Header.Set("Content-Type", "application/json")
		r.Header.Set("Auster-History-Base", base)
		r.Header.Set("Auster-History-Page", testPage)
		r.Header.Set("Auster-History-Db", "20")
	}
	w := httptest.NewRecorder()
	f.h.serve(w, r, d)
	var out map[string]any
	json.Unmarshal(w.Body.Bytes(), &out)
	return w.Code, out
}

func conv(id, words string) []byte {
	return []byte(`{"conv":{"id":"` + id + `","name":"x"},"messages":[{"id":"m1","convId":"` + id + `","content":"` +
		words + `"}]}`)
}

func number(out map[string]any) int {
	if n, ok := out["number"].(float64); ok {
		return int(n)
	}
	if e, ok := out["error"].(map[string]any); ok {
		if n, ok := e["number"].(float64); ok {
			return int(n)
		}
	}
	return -1
}

func TestHistoryFile(t *testing.T) {
	f := newFixture(t)
	body := conv("conv-1", `hello\nthere`)
	if code, out := f.do(f.dev, http.MethodPut, "c/conv-1", "0", body); code != 200 || number(out) != 1 {
		t.Fatalf("PUT: %d %v", code, out)
	}
	// the sha256 of "conv-1", as shasum -a 256 gives it
	p := filepath.Join(f.root, "history", testAccount, "c",
		"36524fd8f6747fc2712506d01fee0e18b48cd6261295e2f7e79106460a79899f")
	b, err := os.ReadFile(p)
	if err != nil {
		t.Fatalf("the file is not named by its id's sha256: %v", err)
	}
	lines := strings.SplitN(string(b), "\n", 3)
	if len(lines) != 3 || lines[0] != "auster-history 1" {
		t.Fatalf("its first line: %q", lines[0])
	}
	f2 := strings.Split(lines[1], "\t")
	want := map[string]string{"id": "conv-1", "number": "1", "device": "dsamphoneone2",
		"page": strings.Repeat("ab", 32), "dbversion": "20"}
	got := map[string]string{}
	for i := 0; i+1 < len(f2); i += 2 {
		got[f2[i]] = f2[i+1]
	}
	if len(f2) != 12 {
		t.Errorf("its second line has %d fields, not 12: %q", len(f2), lines[1])
	}
	for k, v := range want {
		if got[k] != v {
			t.Errorf("its second line's %s: %q, not %q (%q)", k, got[k], v, lines[1])
		}
	}
	if lines[2] != string(body) {
		t.Errorf("its body is not the one sent, byte for byte: %q", lines[2])
	}
	if fi, _ := os.Stat(p); fi.Mode().Perm() != 0o600 {
		t.Errorf("its mode: %v", fi.Mode().Perm())
	}
}

func TestHistoryNumber(t *testing.T) {
	f := newFixture(t)
	for i, c := range []struct {
		base string
		want int
	}{{"0", 200}, {"0", 409}, {"2", 409}, {"1", 200}, {"1", 409}, {"3", 409}, {"2", 200}} {
		code, out := f.do(f.dev, http.MethodPut, "c/conv-1", c.base, conv("conv-1", "w"))
		if code != c.want {
			t.Fatalf("write %d on %s: %d, not %d (%v)", i, c.base, code, c.want, out)
		}
	}
	if code, out := f.do(f.dev, http.MethodPut, "c/conv-1", "01", conv("conv-1", "w")); code != 400 {
		t.Errorf("a base of 01: %d (%v)", code, out)
	}
}

// TestHistoryIdentity: keys matched exactly, as the page reads them, so that a key in another case does not stand in
// for the one the page reads.
func TestHistoryIdentity(t *testing.T) {
	f := newFixture(t)
	for _, b := range []string{
		`{"conv":{"ID":"conv-1"},"messages":[]}`,
		`{"Conv":{"id":"conv-1"},"messages":[]}`,
		`{"conv":{"id":"conv-1"},"messages":[{"convid":"conv-1"}]}`,
		`{"conv":{"id":"other","ID":"conv-1"},"messages":[]}`,
		`{"conv":{"id":"conv-1"},"messages":null}`,
		`{"conv":{"id":"conv-1"},"messages":[null]}`,
		`{"conv":{"id":"conv-1"},"messages":{}}`,
		`[{"conv":{"id":"conv-1"},"messages":[]}]`,
	} {
		if code, out := f.do(f.dev, http.MethodPut, "c/conv-1", "0", []byte(b)); code != 422 {
			t.Errorf("%s: %d (%v), not 422", b, code, out)
		}
	}
	empty := []byte(`{"conv":{"id":"conv-1"},"messages":[]}`)
	if code, out := f.do(f.dev, http.MethodPut, "c/conv-1", "0", empty); code != 200 {
		t.Errorf("a conversation with no message: %d (%v)", code, out)
	}
	if code, out := f.do(f.dev, http.MethodPut, "g/grp-1", "0", []byte(`{"ID":"grp-1"}`)); code != 422 {
		t.Errorf("a group whose id is under another case: %d (%v)", code, out)
	}
}

// TestHistoryRace: two writes at once on one number. The hook holds the first between reading the number and the
// rename, and lets the second through, for a while, if it gets there too; with the account's lock it never does.
func TestHistoryRace(t *testing.T) {
	f := newFixture(t)
	if code, _ := f.do(f.dev, http.MethodPut, "c/conv-1", "0", conv("conv-1", "first")); code != 200 {
		t.Fatal("the first write")
	}
	other := f.device(t, "dsamphonetwo2")
	var mu sync.Mutex
	arrived := 0
	both := make(chan struct{})
	f.h.hook = func(point string) {
		if point != "number" {
			return
		}
		mu.Lock()
		arrived++
		if arrived == 2 {
			close(both)
		}
		mu.Unlock()
		select {
		case <-both:
		case <-time.After(300 * time.Millisecond):
		}
	}
	codes := make([]int, 2)
	var wg sync.WaitGroup
	for i, d := range []*device{f.dev, other} {
		wg.Add(1)
		go func(i int, d *device) {
			defer wg.Done()
			codes[i], _ = f.do(d, http.MethodPut, "c/conv-1", "1", conv("conv-1", "second"))
		}(i, d)
	}
	wg.Wait()
	if !(codes[0] == 200 && codes[1] == 409 || codes[0] == 409 && codes[1] == 200) {
		t.Fatalf("two writes at once on number 1: %v; one is taken and one refused", codes)
	}
}

// TestHistoryBusy: a device's second PUT while its first is read gets busy; another device's does not.
func TestHistoryBusy(t *testing.T) {
	f := newFixture(t)
	held, release := make(chan struct{}), make(chan struct{})
	var once sync.Once
	f.h.hook = func(point string) {
		if point == "body" {
			first := false
			once.Do(func() { first = true })
			if first {
				close(held)
				<-release
			}
		}
	}
	done := make(chan int)
	go func() {
		code, _ := f.do(f.dev, http.MethodPut, "c/conv-1", "0", conv("conv-1", "first"))
		done <- code
	}()
	select {
	case <-held:
	case <-time.After(10 * time.Second):
		t.Fatal("the first PUT never reached its body")
	}
	code, out := f.do(f.dev, http.MethodPut, "c/conv-2", "0", conv("conv-2", "second"))
	other := f.device(t, "dsamphonetwo2")
	code2, _ := f.do(other, http.MethodPut, "c/conv-3", "0", conv("conv-3", "x"))
	close(release)
	if code != 429 || out["error"].(map[string]any)["type"] != "busy" {
		t.Errorf("the second PUT while the first is read: %d (%v), not 429 busy", code, out)
	}
	if code2 != 200 {
		t.Errorf("another device's PUT meanwhile: %d", code2)
	}
	if c := <-done; c != 200 {
		t.Errorf("the first PUT: %d", c)
	}
	if code, _ := f.do(f.dev, http.MethodPut, "c/conv-2", "0", conv("conv-2", "again")); code != 200 {
		t.Errorf("the device's next PUT, once the first is read: %d", code)
	}
}

// TestHistoryRevokedMeanwhile: a device revoked while its write is under way (between the number and the rename) is
// refused like any revoked device, and no file of the write is left (section 5, "A write looks for its device once
// more"; T194's clause, built with the store).
func TestHistoryRevokedMeanwhile(t *testing.T) {
	f := newFixture(t)
	f.h.hook = func(point string) {
		if point == "number" {
			os.Remove(f.st.path("devices", f.dev.hash))
		}
	}
	code, out := f.do(f.dev, http.MethodPut, "c/conv-1", "0", conv("conv-1", "w"))
	if code != 401 {
		t.Errorf("a PUT whose device was revoked meanwhile: %d (%v), not 401", code, out)
	}
	ents, _ := os.ReadDir(filepath.Join(f.root, "history", testAccount, "c"))
	if len(ents) != 0 {
		t.Errorf("a file is left: %v", ents[0].Name())
	}
	f.h.hook = nil
	other := f.device(t, "dsamphonetwo2")
	if code, out := f.do(other, http.MethodPut, "c/conv-1", "0", conv("conv-1", "w")); code != 200 || number(out) != 1 {
		t.Errorf("the next write, by a device still paired: %d %v; number 1, as nothing was taken", code, out)
	}
}

// TestHistoryRebuild: the counter rebuilt from the files at the first request after a start, and an interrupted
// write's unfinished file swept then.
func TestHistoryRebuild(t *testing.T) {
	f := newFixture(t)
	for i, id := range []string{"conv-1", "conv-2", "conv-3"} {
		if code, _ := f.do(f.dev, http.MethodPut, "c/"+id, "0", conv(id, "w")); code != 200 {
			t.Fatalf("write %d", i)
		}
	}
	if code, _ := f.do(f.dev, http.MethodDelete, "c/conv-2", "", nil); code != 200 {
		t.Fatal("the delete")
	}
	c := filepath.Join(f.root, "history", testAccount, "c")
	unfinished := filepath.Join(c, "."+hashHex("conv-9")+".new.4242")
	must(t, os.WriteFile(unfinished, []byte("auster-history 1\nid\tconv-9\tnumber\t99\n{"), 0o600))
	f.h = newHistory(filepath.Join(f.root, "history"), f.st, defaultLimits, time.Now, func(string, ...any) {})
	code, out := f.do(f.dev, http.MethodGet, "state", "", nil)
	if code != 200 || out["counter"] != float64(4) {
		t.Fatalf("the state after a start: %d %v; counter 4, the delete's", code, out)
	}
	if _, err := os.Lstat(unfinished); err == nil {
		t.Error("the unfinished file is still there")
	}
	if code, out := f.do(f.dev, http.MethodPut, "c/conv-4", "0", conv("conv-4", "w")); code != 200 || number(out) != 5 {
		t.Errorf("the next write: %d %v; number 5", code, out)
	}
	if code, out := f.do(f.dev, http.MethodGet, "c/conv-2", "", nil); code != 410 || number(out) != 4 {
		t.Errorf("the deleted one after a start: %d %v; 410 with the mark's number 4", code, out)
	}
}

// TestHistoryPinRevoked: a revoke between the program's read of a device's record and its write of the device's
// number leaves the device revoked and no pins file of its (T194's race; section 6).
func TestHistoryPinRevoked(t *testing.T) {
	f := newFixture(t)
	d := f.device(t, "dsamphonethre")
	os.Remove(f.st.path("confirmed", d.id))
	f.h.hook = func(point string) {
		if point == "pin" {
			os.Remove(f.st.path("devices", d.hash))
		}
	}
	if pin := f.h.pin(d); pin != "" {
		t.Errorf("a number given to a device revoked meanwhile: %s", pin)
	}
	if isFile(f.st.path("pins", d.id)) {
		t.Error("its pins file is left")
	}
	f.h.hook = nil
	other := f.device(t, "dsamphonefour")
	os.Remove(f.st.path("confirmed", other.id))
	if pin := f.h.pin(other); !rePin.MatchString(pin) || !isFile(f.st.path("pins", other.id)) {
		t.Errorf("a device still paired: number [%s]", pin)
	}
}

// TestHistoryMoveRevoked: a revoke at a device's move, between the program's checks and its rename of the moves file,
// leaves the device revoked and no file of its: whether the revoke took the moves file too (the rename fails) or
// only the record so far (the rename is done, and undone).
func TestHistoryMoveRevoked(t *testing.T) {
	const household = "ahouseholdhhh"
	for _, took := range []string{"the record and the moves file", "the record alone"} {
		f := newFixture(t)
		must(t, writeRecord(f.st.path("accounts", household), "kind", "household"))
		id := "dhallmacmacmm"
		d := &device{hash: hashHex(id), id: id, account: household, kind: "Mac", network: true}
		must(t, writeRecord(f.st.path("devices", d.hash), "id", id, "account", household, "kind", "Mac", "paired",
			"2026-12-20", "probe", "0", "reach", "network"))
		must(t, writeRecord(f.st.path("moves", id), "account", testAccount, "end",
			strconv.FormatInt(time.Now().Unix()+600, 10)))
		f.h.hook = func(point string) {
			if point == "move" {
				os.Remove(f.st.path("devices", d.hash))
				if took != "the record alone" {
					os.Remove(f.st.path("moves", id))
				}
			}
		}
		if moved := f.h.move(d); moved != nil {
			t.Errorf("revoked at its move (%s): a device came back, of account %s", took, moved.account)
		}
		for _, dir := range []string{"moves", "moved", "pins"} {
			if isFile(f.st.path(dir, id)) {
				t.Errorf("revoked at its move (%s): its %s file is left", took, dir)
			}
		}
	}
}
