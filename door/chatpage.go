package main

// The engine's chat page as the front door serves it for a person's history (docs/plans/history.md, section 5, "How the
// front door serves / and sw.js" and "Only a page it knows"): the list of pages the script was tested with, the script or
// the idle one in its place, Auster's own worker for /sw.js, and the page the door last passed, judged against the list.

import (
	_ "embed"
	"net/http"
	"strconv"
	"strings"
)

//go:embed history.js
var historyJS string

// historyPages: door/history-pages, a line for each page the script was tested with: the sha256 of the page's `/`
// unpacked, two spaces, and the sha256 of door/history.js as it was tested, made by a green run of phone/test.
//
//go:embed history-pages
var historyPages string

//go:embed sw.js
var workerJS string

// listed: whether the list has a line that pairs the page with the script this program holds. A line whose script is
// another is not this page's, so the page is then not listed: its devices get no line and the state says `page`.
func listed(page string) bool {
	if !reHex64.MatchString(page) {
		return false
	}
	script := hashHex(historyJS)
	for _, l := range strings.Split(historyPages, "\n") {
		if f := strings.Fields(l); len(f) == 2 && f[0] == page && f[1] == script {
			return true
		}
	}
	return false
}

// idleScript: what a page that is not listed is given in place of the script: it touches nothing, and tells the Mac why.
const idleScript = `// Auster: this page is not one the history script was tested with, so it carries nothing.
fetch("/auster/v1/history/unfit", {method: "POST", headers: {"Content-Type": "application/json"},
  body: JSON.stringify({code: "page"})}).catch(() => {});
`

// script: GET /auster/v1/history.js?p=P, for any paired device whatever its state: the script when the list pairs P with
// it, the idle one for any other P, or none.
func (h *history) script(w http.ResponseWriter, r *http.Request) {
	body := idleScript
	if p := r.URL.Query()["p"]; len(p) == 1 && listed(p[0]) {
		body = historyJS
	}
	hd := w.Header()
	hd.Set("Content-Type", "application/javascript; charset=utf-8")
	hd.Set("Cache-Control", "no-store")
	hd.Set("X-Content-Type-Options", "nosniff")
	hd.Set("Content-Length", strconv.Itoa(len(body)))
	w.WriteHeader(http.StatusOK)
	w.Write([]byte(body))
}

// worker: GET /sw.js on the HTTPS listener (HD16): Auster's own worker, door/sw.js, whatever page the engine serves and
// whether history is on or off, and the engine is not asked. Its install deletes every copy the page's worker kept,
// unregisters, and fails, so that it never takes over and the page sees no new version.
func worker(w http.ResponseWriter) {
	hd := w.Header()
	hd.Set("Content-Type", "application/javascript")
	hd.Set("Cache-Control", "no-cache")
	hd.Set("Content-Security-Policy", pagePolicy)
	hd.Set("Content-Length", strconv.Itoa(len(workerJS)))
	w.WriteHeader(http.StatusOK)
	w.Write([]byte(workerJS))
}

// off: history/off is there (section 10): `/` then goes on as the engine sends it, unjudged.
func (h *history) off() bool { return isFile(h.path("off")) }

// judge: `/` as the door passed it, by the sha256 of its bytes unpacked: whether it is listed, kept as the last page
// passed for the state's `page`, and written to history/page, for `auster status`, when it differs from the last.
func (h *history) judge(page string) bool {
	on := listed(page)
	h.mu.Lock()
	defer h.mu.Unlock()
	if h.page != nil && h.page.sum == page && h.page.listed == on {
		return on
	}
	h.page = &judged{sum: page, listed: on}
	l := "0"
	if on {
		l = "1"
	}
	if writeRecord(h.path("page"), "page", page, "listed", l) != nil {
		h.logf("history/page could not be written")
	}
	return on
}

// pageOff: the last `/` the door passed since it started was not listed; false before the first.
func (h *history) pageOff() bool {
	h.mu.Lock()
	defer h.mu.Unlock()
	return h.page != nil && !h.page.listed
}

// judged: the page the door last passed.
type judged struct {
	sum    string
	listed bool
}
