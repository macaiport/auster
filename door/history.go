package main

// A person's history, kept on the Mac (docs/plans/history.md, sections 5 and 6): the store under the data root's
// history/, its paths under /auster/v1/history/ on the HTTPS listener, and the state that decides whether a device may
// use them. Bash makes every folder; this program only writes a new file beside its place and renames it, so a write
// for an account whose folder is gone fails and makes nothing. It opens a document only to serve it or to check that
// it is JSON and whose it is, and logs no id, name, text or path of one.

import (
	"bytes"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"io/fs"
	"mime"
	"net/http"
	"os"
	"path/filepath"
	"regexp"
	"sort"
	"strconv"
	"strings"
	"sync"
	"syscall"
	"time"
)

var (
	reHistID = regexp.MustCompile(`^h[a-z2-7]{12}$`) // AU_RE_HISTID in common/auster
	reDocID  = regexp.MustCompile(`^[A-Za-z0-9-]{1,64}$`)
	reDigits = regexp.MustCompile(`^(0|[1-9][0-9]{0,17})$`)
)

// limits: section 5's, HD10: a conversation's and a group's bytes, an account's bytes (kept documents counted) and
// documents (conversations and groups together), its marks, and the disk's floor; with the time a deleted document is
// kept (HD6) and how often the sweep looks.
type limits struct {
	conv, group, account, docs, marks, floor int64
	days, tick                               time.Duration
}

var defaultLimits = limits{conv: 32 << 20, group: 64 << 10, account: 2_000_000_000, docs: 20000, marks: 100000,
	floor: 2_000_000_000, days: 30 * 24 * time.Hour, tick: time.Minute}

// parseLimits: --history-test-limits, which only tests pass (section 8, "The limits' test way"): one word of
// key=value pairs with commas between, any of them left out: conv=, group=, account= and floor= in bytes, docs= and
// marks= as counts, days= and tick= in seconds. A key it does not know is an error, which stops the program at its
// start.
func parseLimits(s string) (limits, error) {
	lim := defaultLimits
	if s == "" {
		return lim, nil
	}
	for _, kv := range strings.Split(s, ",") {
		k, v, ok := strings.Cut(kv, "=")
		n, err := strconv.ParseInt(v, 10, 64)
		if !ok || err != nil || n < 1 {
			return lim, fmt.Errorf("not a key and a number above 0: %q", kv)
		}
		switch k {
		case "conv":
			lim.conv = n
		case "group":
			lim.group = n
		case "account":
			lim.account = n
		case "docs":
			lim.docs = n
		case "marks":
			lim.marks = n
		case "floor":
			lim.floor = n
		case "days":
			lim.days = time.Duration(n) * time.Second
		case "tick":
			lim.tick = time.Duration(n) * time.Second
		default:
			return lim, fmt.Errorf("a key it does not know: %q", k)
		}
	}
	return lim, nil
}

// entry: a document in c/ or g/, or a mark in x/, as the account's list holds it.
type entry struct {
	kind   string // "c" or "g"
	name   string // the sha256 of the id
	id     string // "" for a mark
	number int64
	newer  bool // a file of a newer format: never written over, left out of the change list
	time   int64
	kept   bool  // a mark whose document is still in k/
	size   int64 // the bytes of its file, in c/, g/ or k/
}

// acct: one account's counter and list, held in memory and rebuilt from its files at its first use.
type acct struct {
	mu      sync.Mutex
	loaded  bool
	counter int64
	live    map[string]*entry // kind/name
	marks   map[string]*entry // kind/name
}

type history struct {
	root  string // the data root's history/
	st    store
	lim   limits
	now   func() time.Time
	logf  func(string, ...any)
	mu    sync.Mutex
	accts map[string]*acct
	busy  map[string]bool // devices that have a PUT being read
	hook  func(point string)
	page  *judged // the page the door last passed (judge), nil before the first
}

func newHistory(root string, st store, lim limits, now func() time.Time, logf func(string, ...any)) *history {
	return &history{root: root, st: st, lim: lim, now: now, logf: logf, accts: map[string]*acct{},
		busy: map[string]bool{}}
}

// at: the tests' hook (door/history_test.go), called at named points of a write.
func (h *history) at(point string) {
	if h.hook != nil {
		h.hook(point)
	}
}

func (h *history) path(parts ...string) string {
	return filepath.Join(append([]string{h.root}, parts...)...)
}

// storeID: history/id, the store's minted id, which bash writes; "" when it does not read.
func (h *history) storeID() string {
	if rec := readRecord(h.path("id")); rec != nil && reHistID.MatchString(rec["id"]) {
		return rec["id"]
	}
	return ""
}

// stateOf: the first that holds (section 5, "The state's order"): off with switched-off (history/off is there); off
// with page (the last `/` the door passed since it started is not listed); off with household (the device's account
// is not a person's, by its record's kind); off with declined (a declined file, which wins over a confirmed file); on
// (a confirmed file that names the device's account), and its number, done with, removed (section 6); else waiting.
// The account is the moved file's when there is one (accountOf).
func (h *history) stateOf(d *device) (state, code string) {
	if isFile(h.path("off")) {
		return "off", "switched-off"
	}
	if h.pageOff() {
		return "off", "page"
	}
	if rec := readRecord(h.st.path("accounts", d.account)); rec == nil || rec["kind"] != "person" {
		return "off", "household"
	}
	if isFile(h.st.path("declined", d.id)) {
		return "off", "declined"
	}
	if rec := readRecord(h.st.path("confirmed", d.id)); rec != nil && rec["account"] == d.account {
		os.Remove(h.st.path("pins", d.id))
		return "on", ""
	}
	return "waiting", "waiting"
}

// histError: a refusal in apiError's shape, with what the code needs added (the Mac's number).
func histError(w http.ResponseWriter, status int, typ string, extra map[string]any) {
	body := map[string]any{"code": status, "type": typ, "message": histWords[typ]}
	for k, v := range extra {
		body[k] = v
	}
	histJSON(w, status, map[string]any{"error": body})
}

var histWords = map[string]string{
	"invalid_request": "The request is not one the history paths take.",
	"waiting":         "This device waits for its number to be typed at the Mac.",
	"declined":        "This device was paired without its person's conversations.",
	"household":       "Devices paired for the household carry no conversations.",
	"switched-off":    "Conversations are not being carried now.",
	"page":            "This engine's chat page is not one Auster has been tested with.",
	"unknown":         "No such document.",
	"stale":           "The Mac has another version of this document.",
	"deleted":         "This document was deleted.",
	"newer":           "This document was written by a newer version of Auster.",
	"too_large":       "The document is too large to carry.",
	"not_json":        "The document is not JSON.",
	"not_this_id":     "The document is not the one its path names.",
	"not_this_page":   "The page that sent this document is not one Auster has been tested with.",
	"busy":            "This device is already sending a document.",
	"failed":          "The document could not be written.",
	"account_full":    "This person's conversations kept on the Mac are at their limit.",
	"disk_low":        "The Mac's disk is nearly full.",
}

// histJSON: every history answer carries nosniff, with writeJSON's Content-Type and Cache-Control.
func histJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("X-Content-Type-Options", "nosniff")
	writeJSON(w, status, v)
}

// serve: /auster/v1/history/..., for a paired device on the HTTPS listener. The state is checked before anything of
// a body is read; the account is the credential's, never the request's.
func (h *history) serve(w http.ResponseWriter, r *http.Request, d *device) {
	p, m := strings.TrimPrefix(r.URL.Path, "/auster/v1/history/"), r.Method
	if p == "unfit" && m == http.MethodPost { // any paired device, whatever its state (section 5)
		h.unfit(w, r, d)
		return
	}
	if p == "state" && m == http.MethodGet {
		if d = h.move(d); d == nil { // revoked while it moved
			refuse(w, r, false)
			return
		}
	}
	state, code := h.stateOf(d)
	if p == "state" && m == http.MethodGet {
		out := map[string]any{"state": state}
		switch {
		case state == "on":
			a, err := h.account(d.account)
			if err != nil {
				histError(w, http.StatusInternalServerError, "failed", nil)
				return
			}
			a.mu.Lock()
			out["counter"] = a.counter
			a.mu.Unlock()
			out["account"] = d.account
			if id := h.storeID(); id != "" {
				out["id"] = id
			}
		case state == "off":
			out["code"] = code
			if id := h.storeID(); code == "household" && id != "" {
				out["id"] = id
			}
		case state == "waiting":
			if pin := h.pin(d); pin != "" {
				out["pin"] = pin
			}
		}
		histJSON(w, http.StatusOK, out)
		return
	}
	if state != "on" {
		histError(w, http.StatusForbidden, code, nil)
		return
	}
	if p == "changes" && m == http.MethodGet {
		h.changes(w, r, d)
		return
	}
	kind, id, ok := strings.Cut(p, "/")
	if !ok || (kind != "c" && kind != "g") || (m != http.MethodGet && m != http.MethodPut && m != http.MethodDelete) {
		refuse(w, r, false)
		return
	}
	if !reDocID.MatchString(id) {
		histError(w, http.StatusBadRequest, "invalid_request", nil)
		return
	}
	switch m {
	case http.MethodGet:
		h.get(w, d, kind, id)
	case http.MethodPut:
		h.put(w, r, d, kind, id)
	default:
		h.del(w, d, kind, id)
	}
}

// account: the account's counter and list, rebuilt at its first use under its lock (section 5, "One counter for
// each account"). An account whose folder is gone gets an error, and is rebuilt when a folder is there again.
func (h *history) account(id string) (*acct, error) {
	h.mu.Lock()
	a := h.accts[id]
	if a == nil {
		a = &acct{}
		h.accts[id] = a
	}
	h.mu.Unlock()
	a.mu.Lock()
	defer a.mu.Unlock()
	if fi, err := os.Lstat(h.path(id)); err != nil || !fi.IsDir() {
		a.loaded = false
		return nil, errors.New("no folder for the account")
	}
	if !a.loaded {
		h.rebuild(id, a)
		a.loaded = true
	}
	return a, nil
}

// fileSize: a folder entry's bytes, 0 when it cannot be read.
func fileSize(e os.DirEntry) int64 {
	if fi, err := e.Info(); err == nil {
		return fi.Size()
	}
	return 0
}

// held: what counts against the account's limits (section 5, "Limits"): the bytes of its documents in c/ and g/ and of
// the kept ones in k/, and how many they are. Kept documents count among the documents, or a PUT and a DELETE repeated
// would fill k/ and the marks without end; a deletion moves one from c/ or g/ to k/, and `back` the other way, so
// neither changes the count, and a deletion is never refused.
func (a *acct) held() (n, docs int64) {
	for _, e := range a.live {
		n += e.size
	}
	docs = int64(len(a.live))
	for _, m := range a.marks {
		if m.kept {
			n += m.size
			docs++
		}
	}
	return n, docs
}

// diskLow: the disk that holds history/ has less free than the floor. When it cannot be asked, the write is tried.
func (h *history) diskLow() bool {
	var s syscall.Statfs_t
	if syscall.Statfs(h.root, &s) != nil {
		return false
	}
	return int64(s.Bavail)*int64(s.Bsize) < h.lim.floor
}

// readHead: a document's second line as its keys and values, or newer when its first line is auster-history N with
// N above 1; an error when it is neither.
func readHead(path string) (rec map[string]string, newer bool, err error) {
	f, err := os.Open(path)
	if err != nil {
		return nil, false, err
	}
	defer f.Close()
	fi, err := f.Stat()
	if err != nil || !fi.Mode().IsRegular() {
		return nil, false, errors.New("not a file")
	}
	b := make([]byte, 1024)
	n, _ := io.ReadFull(f, b)
	l1, rest, ok := bytes.Cut(b[:n], []byte("\n"))
	format, v, _ := strings.Cut(string(l1), " ")
	if !ok || format != "auster-history" {
		return nil, false, errors.New("not a document")
	}
	if v != "1" {
		if k, err := strconv.Atoi(v); err == nil && k > 1 {
			return nil, true, nil
		}
		return nil, false, errors.New("not a document")
	}
	l2, _, ok := bytes.Cut(rest, []byte("\n"))
	f2 := strings.Split(string(l2), "\t")
	if !ok || len(f2)%2 != 0 {
		return nil, false, errors.New("no second line of keys and values")
	}
	rec = map[string]string{}
	for i := 0; i < len(f2); i += 2 {
		rec[f2[i]] = f2[i+1]
	}
	return rec, false, nil
}

// rebuild: the account's counter and list from its files' second lines and its marks, the unfinished files an
// interrupted write left (`.<name>.new.<pid>`) removed. Folders other than the five, and files that do not read,
// are passed over.
func (h *history) rebuild(account string, a *acct) {
	a.live, a.marks, a.counter = map[string]*entry{}, map[string]*entry{}, 0
	list := func(dir string) []os.DirEntry {
		ents, _ := os.ReadDir(h.path(account, dir))
		var out []os.DirEntry
		for _, e := range ents {
			if strings.HasPrefix(e.Name(), ".") && strings.Contains(e.Name(), ".new.") {
				os.Remove(h.path(account, dir, e.Name()))
				continue
			}
			out = append(out, e)
		}
		return out
	}
	for _, kind := range []string{"c", "g"} {
		for _, e := range list(kind) {
			if !reHex64.MatchString(e.Name()) {
				continue
			}
			rec, newer, err := readHead(h.path(account, kind, e.Name()))
			if err != nil {
				continue
			}
			en := &entry{kind: kind, name: e.Name(), newer: newer, size: fileSize(e)}
			if !newer {
				n, err := strconv.ParseInt(rec["number"], 10, 64)
				if err != nil || n < 1 || hashHex(rec["id"]) != e.Name() {
					continue
				}
				en.id, en.number = rec["id"], n
			}
			a.live[kind+"/"+e.Name()] = en
			a.counter = max(a.counter, en.number)
		}
	}
	for _, e := range list("x") {
		rec := readRecord(h.path(account, "x", e.Name()))
		if rec == nil || (rec["kind"] != "c" && rec["kind"] != "g") || !reHex64.MatchString(rec["name"]) ||
			e.Name() != rec["kind"]+"-"+rec["name"] {
			continue
		}
		n, err1 := strconv.ParseInt(rec["number"], 10, 64)
		t, err2 := strconv.ParseInt(rec["time"], 10, 64)
		if err1 != nil || err2 != nil {
			continue
		}
		a.marks[rec["kind"]+"/"+rec["name"]] = &entry{kind: rec["kind"], name: rec["name"], number: n, time: t}
		a.counter = max(a.counter, n)
	}
	for _, e := range list("k") {
		kind, name, _ := strings.Cut(e.Name(), "-")
		if m := a.marks[kind+"/"+name]; m != nil {
			m.kept = true
			m.size = fileSize(e)
		}
	}
}

func (h *history) changes(w http.ResponseWriter, r *http.Request, d *device) {
	since, ok := r.URL.Query()["since"]
	if !ok || len(since) != 1 || !reDigits.MatchString(since[0]) {
		histError(w, http.StatusBadRequest, "invalid_request", nil)
		return
	}
	n, _ := strconv.ParseInt(since[0], 10, 64)
	a, err := h.account(d.account)
	if err != nil {
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	type change struct {
		Kind    string `json:"kind"`
		Name    string `json:"name"`
		ID      string `json:"id,omitempty"`
		Number  int64  `json:"number"`
		Deleted bool   `json:"deleted"`
	}
	list := []change{}
	a.mu.Lock()
	for _, e := range a.live {
		if e.number > n && !e.newer {
			list = append(list, change{Kind: e.kind, Name: e.name, ID: e.id, Number: e.number})
		}
	}
	for _, e := range a.marks {
		if e.number > n {
			list = append(list, change{Kind: e.kind, Name: e.name, Number: e.number, Deleted: true})
		}
	}
	counter := a.counter
	a.mu.Unlock()
	sort.Slice(list, func(i, j int) bool { return list[i].Number < list[j].Number })
	h.seen(d)
	histJSON(w, http.StatusOK, map[string]any{"counter": counter, "changes": list})
}

func (h *history) get(w http.ResponseWriter, d *device, kind, id string) {
	name := hashHex(id)
	a, err := h.account(d.account)
	if err != nil {
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	a.mu.Lock()
	e, m := a.live[kind+"/"+name], a.marks[kind+"/"+name]
	var b []byte
	if e != nil && !e.newer {
		b, err = os.ReadFile(h.path(d.account, kind, name))
	}
	a.mu.Unlock()
	switch {
	case e != nil && e.newer:
		histError(w, http.StatusConflict, "newer", nil)
		return
	case e == nil && m != nil:
		histError(w, http.StatusGone, "deleted", map[string]any{"number": m.number})
		return
	case e == nil:
		histError(w, http.StatusNotFound, "unknown", nil)
		return
	case err != nil:
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	_, rest, _ := bytes.Cut(b, []byte("\n"))
	_, body, _ := bytes.Cut(rest, []byte("\n"))
	h.seen(d)
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("X-Content-Type-Options", "nosniff")
	w.Header().Set("Cache-Control", "no-store")
	w.Header().Set("Auster-History-Number", strconv.FormatInt(e.number, 10))
	w.Header().Set("Content-Length", strconv.Itoa(len(body)))
	w.WriteHeader(http.StatusOK)
	w.Write(body)
}

// identity: section 5's check, which reads no text, name or attachment. A conversation's document is an object with
// `conv`, whose `id` is the path's, and `messages`, a list of objects each with a `convId` that is the path's; a
// group's is an object whose `id` is the path's. Keys are matched exactly, as the page reads them.
func identity(kind, id string, body []byte) bool {
	var top map[string]json.RawMessage
	if json.Unmarshal(body, &top) != nil || top == nil {
		return false
	}
	is := func(obj map[string]json.RawMessage, key string) bool {
		var s *string
		return json.Unmarshal(obj[key], &s) == nil && s != nil && *s == id
	}
	if kind == "g" {
		return is(top, "id")
	}
	var conv map[string]json.RawMessage
	var messages []map[string]json.RawMessage
	if json.Unmarshal(top["conv"], &conv) != nil || conv == nil || !is(conv, "id") ||
		json.Unmarshal(top["messages"], &messages) != nil || messages == nil {
		return false
	}
	for _, msg := range messages {
		if msg == nil || !is(msg, "convId") {
			return false
		}
	}
	return true
}

// put: a document taken whole. Its headers and its size are checked first, one PUT of a device is read at a time,
// and its body is read under a cap and checked for JSON and its identity, all before the account's lock. Under the
// lock: the Mac's number compared with the base, the file written beside its place, the device looked for once more,
// and the rename.
func (h *history) put(w http.ResponseWriter, r *http.Request, d *device, kind, id string) {
	if mt, _, err := mime.ParseMediaType(r.Header.Get("Content-Type")); err != nil || mt != "application/json" {
		histError(w, http.StatusUnsupportedMediaType, "not_json", nil)
		return
	}
	base, page, db := r.Header.Get("Auster-History-Base"), r.Header.Get("Auster-History-Page"),
		r.Header.Get("Auster-History-Db")
	if !reDigits.MatchString(base) || !reDigits.MatchString(db) || !reHex64.MatchString(page) {
		histError(w, http.StatusBadRequest, "invalid_request", nil)
		return
	}
	if !listed(page) {
		histError(w, http.StatusUnprocessableEntity, "not_this_page", nil)
		return
	}
	baseN, _ := strconv.ParseInt(base, 10, 64)
	h.mu.Lock()
	if h.busy[d.id] {
		h.mu.Unlock()
		histError(w, http.StatusTooManyRequests, "busy", nil)
		return
	}
	h.busy[d.id] = true
	h.mu.Unlock()
	defer func() {
		h.mu.Lock()
		delete(h.busy, d.id)
		h.mu.Unlock()
	}()
	limit := h.lim.conv
	if kind == "g" {
		limit = h.lim.group
	}
	if r.ContentLength > limit {
		histError(w, http.StatusRequestEntityTooLarge, "too_large", nil)
		return
	}
	h.at("body")
	body, err := io.ReadAll(http.MaxBytesReader(w, r.Body, limit))
	if _, over := err.(*http.MaxBytesError); over {
		histError(w, http.StatusRequestEntityTooLarge, "too_large", nil)
		return
	}
	if err != nil || !json.Valid(body) {
		histError(w, http.StatusUnsupportedMediaType, "not_json", nil)
		return
	}
	if !identity(kind, id, body) {
		histError(w, http.StatusUnprocessableEntity, "not_this_id", nil)
		return
	}
	name, key := hashHex(id), kind+"/"+hashHex(id)
	a, err := h.account(d.account)
	if err != nil {
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	e, m := a.live[key], a.marks[key]
	switch {
	case e != nil && e.newer:
		histError(w, http.StatusConflict, "newer", nil)
		return
	case e == nil && m != nil:
		histError(w, http.StatusGone, "deleted", map[string]any{"number": m.number})
		return
	case e == nil && baseN > 0:
		histError(w, http.StatusNotFound, "unknown", nil)
		return
	case e != nil && baseN != e.number:
		histError(w, http.StatusConflict, "stale", map[string]any{"number": e.number})
		return
	}
	h.at("number")
	n := a.counter + 1
	head := fmt.Sprintf("auster-history 1\nid\t%s\tnumber\t%d\tdevice\t%s\ttime\t%d\tpage\t%s\tdbversion\t%s\n",
		id, n, d.id, h.now().Unix(), page, db)
	size, old := int64(len(head)+len(body)), int64(0)
	if e != nil {
		old = e.size
	}
	held, docs := a.held()
	switch {
	case h.diskLow():
		histError(w, http.StatusInsufficientStorage, "disk_low", nil)
		return
	case held-old+size > h.lim.account || (e == nil && docs >= h.lim.docs):
		histError(w, http.StatusInsufficientStorage, "account_full", nil)
		return
	}
	gone := false
	err = writeWhole(h.path(d.account, kind, name), func() bool {
		gone = !h.st.good(d) // a revoke while the body was read stays a revoke (section 5)
		return !gone
	}, []byte(head), body)
	switch {
	case gone:
		refuse(w, r, false)
		return
	case err != nil:
		// no error's words: a file system error carries the file's path, named by its conversation (T202)
		h.logf("a document could not be written for account %s", d.account)
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	a.counter = n
	a.live[key] = &entry{kind: kind, name: name, id: id, number: n, size: size}
	h.seen(d)
	histJSON(w, http.StatusOK, map[string]any{"number": n})
}

var errDropped = errors.New("dropped before its rename")

// writeWhole: a file beside its place, mode 0600, and a rename once ok says so, into a folder that is already there:
// a folder is never made here. The file beside is removed when anything fails.
func writeWhole(path string, ok func() bool, parts ...[]byte) error {
	tmp := filepath.Join(filepath.Dir(path), fmt.Sprintf(".%s.new.%d", filepath.Base(path), os.Getpid()))
	f, err := os.OpenFile(tmp, os.O_WRONLY|os.O_CREATE|os.O_TRUNC, 0o600)
	if err != nil {
		return err
	}
	for _, p := range parts {
		if _, err = f.Write(p); err != nil {
			break
		}
	}
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	if err == nil && ok != nil && !ok() {
		err = errDropped
	}
	if err == nil {
		err = os.Rename(tmp, path)
	}
	if err != nil {
		os.Remove(tmp)
	}
	return err
}

// del: a deletion, carried at once with no base (section 5): the document renamed from c/ or g/ into k/ as
// <kind>-<sha256>, and a mark left in x/ under the same name, with its kind, the id's sha256, its number and the time,
// and not the id.
func (h *history) del(w http.ResponseWriter, d *device, kind, id string) {
	name, key := hashHex(id), kind+"/"+hashHex(id)
	a, err := h.account(d.account)
	if err != nil {
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	e, m := a.live[key], a.marks[key]
	switch {
	case e == nil && m != nil:
		histError(w, http.StatusGone, "deleted", map[string]any{"number": m.number})
		return
	case e == nil:
		histError(w, http.StatusNotFound, "unknown", nil)
		return
	case e.newer:
		histError(w, http.StatusConflict, "newer", nil)
		return
	}
	n, t := a.counter+1, h.now().Unix()
	kept := h.path(d.account, "k", kind+"-"+name)
	if err := os.Rename(h.path(d.account, kind, name), kept); err != nil {
		h.logf("a document could not be deleted for account %s", d.account)
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	if err := writeRecord(h.path(d.account, "x", kind+"-"+name), "kind", kind, "name", name, "number",
		strconv.FormatInt(n, 10), "time", strconv.FormatInt(t, 10)); err != nil {
		os.Rename(kept, h.path(d.account, kind, name))
		h.logf("a document could not be deleted for account %s", d.account)
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	a.counter = n
	delete(a.live, key)
	a.marks[key] = &entry{kind: kind, name: name, number: n, time: t, kept: true, size: e.size}
	h.dropMarks(d.account, a)
	h.seen(d)
	histJSON(w, http.StatusOK, map[string]any{"number": n})
}

// seen: history/<account>/seen/<device>, the day a device last carried anything, written at most hourly, for
// `auster status`.
func (h *history) seen(d *device) {
	p := h.path(d.account, "seen", d.id)
	if fi, err := os.Lstat(p); err == nil && fi.Mode().IsRegular() && h.now().Sub(fi.ModTime()) < time.Hour {
		return
	}
	writeRecord(p, "day", h.now().UTC().Format("2006-01-02"))
}

// run: the sweep, once a tick (a minute), for as long as the program runs.
func (h *history) run() {
	for range time.Tick(h.lim.tick) {
		h.sweep()
	}
}

// sweep: in each account's folder, under its lock, the kept documents past their days removed, and then a request of
// `auster history restore` carried out (section 5, "Bringing deleted conversations back"). Nothing while history is
// off, when history/ is left as it is (section 10).
func (h *history) sweep() {
	if isFile(h.path("off")) {
		return
	}
	ents, _ := os.ReadDir(h.root)
	for _, e := range ents {
		if !reAccount.MatchString(e.Name()) {
			continue
		}
		a, err := h.account(e.Name())
		if err != nil {
			continue
		}
		a.mu.Lock()
		h.expire(e.Name(), a)
		if isFile(h.path(e.Name(), "back")) {
			h.back(e.Name(), a)
		}
		a.mu.Unlock()
	}
}

// expire: a kept document removed once its days have passed since its deletion, by the mark's time and never by the
// file's own, which a rename keeps from the last write. The mark stays as long as the account does.
func (h *history) expire(account string, a *acct) {
	cut := h.now().Add(-h.lim.days).Unix()
	for _, m := range a.marks {
		if !m.kept || m.time > cut {
			continue
		}
		if err := os.Remove(h.path(account, "k", m.kind+"-"+m.name)); err == nil || errors.Is(err, fs.ErrNotExist) {
			m.kept = false
		}
	}
}

// back: history/<account>/back, bash's request: each kept document back into c/ or g/, in the order of its deletion,
// with the next number in its second line and nothing else changed; its mark removed, and then its kept file. The
// request is unlinked when every one came back, and looked at again at the next tick when one could not be written.
func (h *history) back(account string, a *acct) {
	var keys []string
	for key, m := range a.marks {
		if m.kept {
			keys = append(keys, key)
		}
	}
	sort.Slice(keys, func(i, j int) bool { return a.marks[keys[i]].number < a.marks[keys[j]].number })
	failed := false
	for _, key := range keys {
		m := a.marks[key]
		kept := h.path(account, "k", m.kind+"-"+m.name)
		b, err := os.ReadFile(kept)
		l1, rest, _ := bytes.Cut(b, []byte("\n"))
		l2, body, ok := bytes.Cut(rest, []byte("\n"))
		f2 := strings.Split(string(l2), "\t")
		if err != nil || !ok || string(l1) != "auster-history 1" || len(f2)%2 != 0 {
			continue
		}
		n, id := a.counter+1, ""
		for i := 0; i < len(f2); i += 2 {
			switch f2[i] {
			case "id":
				id = f2[i+1]
			case "number":
				f2[i+1] = strconv.FormatInt(n, 10)
			}
		}
		if hashHex(id) != m.name {
			continue
		}
		head := "auster-history 1\n" + strings.Join(f2, "\t") + "\n"
		if writeWhole(h.path(account, m.kind, m.name), nil, []byte(head), body) != nil {
			h.logf("a deleted document could not be brought back for account %s", account)
			failed = true
			continue
		}
		os.Remove(h.path(account, "x", m.kind+"-"+m.name))
		os.Remove(kept)
		a.counter = n
		delete(a.marks, key)
		a.live[key] = &entry{kind: m.kind, name: m.name, id: id, number: n, size: int64(len(head) + len(body))}
	}
	if !failed {
		os.Remove(h.path(account, "back"))
	}
}

// dropMarks: past the marks' limit, the oldest marks whose kept document is gone are dropped, so that a deletion is
// never refused for it (section 5, "Limits"). What that gives up: a device away since before such a mark was made can
// bring that one conversation back.
func (h *history) dropMarks(account string, a *acct) {
	if int64(len(a.marks)) <= h.lim.marks {
		return
	}
	var old []*entry
	for _, m := range a.marks {
		if !m.kept {
			old = append(old, m)
		}
	}
	sort.Slice(old, func(i, j int) bool { return old[i].number < old[j].number })
	for _, m := range old {
		if int64(len(a.marks)) <= h.lim.marks {
			return
		}
		if os.Remove(h.path(account, "x", m.kind+"-"+m.name)) == nil {
			delete(a.marks, m.kind+"/"+m.name)
		}
	}
}

// unfitCodes: why a device's script does nothing (section 5): a fixed list, so that no free text is kept.
var unfitCodes = map[string]bool{"page": true, "db-missing": true, "db-version": true, "table": true, "key": true,
	"too-large": true, "start": true, "address": true}

// unfit: a device tells why its script is idle, whatever its state. The body is one key, `code`, from the list, in
// at most 4,096 bytes; anything else is refused and written nowhere. history/unfit keeps the latest for each device,
// with the lines of devices that have no record left out at each write.
func (h *history) unfit(w http.ResponseWriter, r *http.Request, d *device) {
	body, err := io.ReadAll(http.MaxBytesReader(w, r.Body, 4096))
	var top map[string]json.RawMessage
	var code string
	if err != nil || json.Unmarshal(body, &top) != nil || len(top) != 1 || json.Unmarshal(top["code"], &code) != nil ||
		!unfitCodes[code] {
		histError(w, http.StatusBadRequest, "invalid_request", nil)
		return
	}
	paired := map[string]bool{}
	ents, _ := os.ReadDir(h.st.path("devices"))
	for _, e := range ents {
		if rec := readRecord(h.st.path("devices", e.Name())); rec != nil {
			paired[rec["id"]] = true
		}
	}
	h.mu.Lock()
	defer h.mu.Unlock()
	var out strings.Builder
	out.WriteString("auster-unfit 1\n")
	if b, err := os.ReadFile(h.path("unfit")); err == nil {
		lines := strings.Split(string(b), "\n")
		for _, l := range lines[1:] {
			f := strings.Split(l, "\t")
			if len(f) == 3 && reDevice.MatchString(f[0]) && f[0] != d.id && paired[f[0]] && unfitCodes[f[1]] &&
				reDigits.MatchString(f[2]) {
				out.WriteString(l + "\n")
			}
		}
	}
	fmt.Fprintf(&out, "%s\t%s\t%d\n", d.id, code, h.now().Unix())
	if writeWhole(h.path("unfit"), nil, []byte(out.String())) != nil {
		h.logf("history/unfit could not be written")
		histError(w, http.StatusInternalServerError, "failed", nil)
		return
	}
	w.Header().Set("X-Content-Type-Options", "nosniff")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(http.StatusNoContent)
}

var rePin = regexp.MustCompile(`^[0-9]{4}$`)

// newPin: four digits, each of the 10,000 numbers as likely as another.
func newPin() string {
	for {
		b := randomBytes(2)
		if v := int(b[0])<<8 | int(b[1]); v < 60000 {
			return fmt.Sprintf("%04d", v%10000)
		}
	}
}

// pin: a device's number (section 6, "The number at pairing"), door/pins/<its id>, a file of this program's: read when
// it is there; made for a device of a person's account that has none, one paired before this release among them,
// and never for the probe. Once it is written the device's record is looked for again, and the file removed when the
// record is gone, so that a revoke between stays a revoke. A file there that is not a record of format 1 is left as it
// is, and no number given.
func (h *history) pin(d *device) string {
	p := h.st.path("pins", d.id)
	if _, err := os.Lstat(p); err == nil {
		if rec := readRecord(p); rec != nil && rePin.MatchString(rec["pin"]) {
			return rec["pin"]
		}
		return ""
	}
	if d.probe || h.st.kindWord(d.account) != "person" {
		return ""
	}
	pin := newPin()
	h.at("pin")
	if writeRecord(p, "pin", pin) != nil {
		return ""
	}
	if !isFile(h.st.path("devices", d.hash)) {
		os.Remove(p)
		return ""
	}
	return pin
}

// move: door/moves/<its id>, a file of bash's (section 6, "Moving a device to a person's account"), acted on when the
// device asks its state or whoami. For a device of the household account, to an account that exists and is a
// person's, before the file's end, the file is renamed to door/moved/<its id>, and the device, of that account from
// then on (accountOf), is given its number. Anything else moves nothing, and the file is removed. The device's record
// is never written; after the rename it is looked for again, and nil returned, the moved file removed, when it is
// gone. A file that is not a record of format 1 is left as it is.
func (h *history) move(d *device) *device {
	p := h.st.path("moves", d.id)
	rec := readRecord(p)
	if rec == nil {
		return d
	}
	end, err := strconv.ParseInt(rec["end"], 10, 64)
	to := rec["account"]
	if err != nil || h.now().Unix() >= end || !reAccount.MatchString(to) || h.st.kindWord(d.account) != "household" ||
		h.st.kindWord(to) != "person" || isFile(h.st.path("moved", d.id)) {
		os.Remove(p)
		return d
	}
	h.at("move")
	if os.Rename(p, h.st.path("moved", d.id)) != nil {
		if !isFile(h.st.path("devices", d.hash)) {
			return nil // revoked meanwhile, and its moves file with it
		}
		return d
	}
	if !isFile(h.st.path("devices", d.hash)) {
		os.Remove(h.st.path("moved", d.id))
		return nil
	}
	moved := *d
	moved.account = to
	h.pin(&moved)
	return &moved
}
