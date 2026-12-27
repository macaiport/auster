package main

// Auster's own pages and answers: the trust page, the pairing page, the unpaired page, the profile, the refusals.

import (
	_ "embed"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"html"
	"net/http"
	"strings"
)

//go:embed trust.js
var trustJS string

//go:embed pair.js
var pairJS string

var gif = []byte("GIF89a\x01\x00\x01\x00\x80\x00\x00\x00\x00\x00\xff\xff\xff!\xf9\x04\x01\x00\x00\x00\x00," +
	"\x00\x00\x00\x00\x01\x00\x01\x00\x00\x02\x02D\x01\x00;")

// appStore: the Auster app's page in the App Store, the trust page's first link on an iPhone or iPad
// (docs/plans/app-store.md, section 12, item 9)
const appStore = "https://apps.apple.com/app/id6848868374"

const (
	wordsUnpaired      = "This device isn't paired with this Mac. Ask whoever runs the Mac to run `auster pair`."
	wordsUnpairedLocal = "Open Auster from the Auster app, or run `auster open` in Terminal."
	wordsNoRoom        = "Another program on the Mac, such as a game, is using the memory Auster needs. Auster comes back by itself, a few minutes after that program is closed."
	wordsUseHTTPS      = "This port speaks HTTPS only. Use the address that starts with https://."
)

// style: on an iPhone or iPad the words are the size the device's own text size gives (-apple-system-body, 17 px at the
// setting iOS starts with). A Mac's Safari knows that font too, at 13 px, so the rule also asks for a property only iOS
// has (measured in macOS 27.3's WebKit, 2026-12-27: the first is known, the second is not, and the page stays at 17 px).
// There the page's sides stop at 20 px and a box's at 17 px, and a word wider than its row is broken, so that words
// 53 px high, iOS's largest, stay inside a phone's screen; code and the small print keep their share of the words'
// size. Elsewhere every size is as it was. The same condition is in history.js, for Auster's lines over the chat.
const style = `<style>body{font:17px/1.45 -apple-system,system-ui,sans-serif;margin:1.2em auto;max-width:36em;
padding:0 1em;color:#111;background:#fff}h1{font-size:1.5em}code{font:15px ui-monospace,monospace}
.ios{border:1px solid #bbb;border-radius:14px;padding:.8em 1em;margin:.6em 0 1em;background:#f4f4f4}
.ios b{color:#0a59c4}li{margin:.5em 0}#when{color:#555;font-size:15px}button{font:inherit;padding:.4em 1em}
@supports (font:-apple-system-body) and (-webkit-touch-callout:none){body{font:-apple-system-body;line-height:1.45;
padding:0 min(1em,20px);overflow-wrap:break-word}code,#when{font-size:.88em}.ios{padding:.8em min(1em,17px)}}
@media (prefers-color-scheme:dark){body{color:#eee;background:#111}.ios{background:#222;border-color:#555}
.ios b{color:#6fb0ff}#when{color:#aaa}a{color:#6fb0ff}}</style>`

func page(w http.ResponseWriter, status int, body string) {
	h := w.Header()
	h.Set("Content-Type", "text/html; charset=utf-8")
	h.Set("Cache-Control", "no-store")
	h.Set("X-Content-Type-Options", "nosniff")
	h.Set("Referrer-Policy", "no-referrer")
	w.WriteHeader(status)
	fmt.Fprintf(w, `<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>Auster</title>%s
<h1>Auster</h1>
%s`, style, body)
}

func writeJSON(w http.ResponseWriter, status int, v any) {
	w.Header().Set("Content-Type", "application/json")
	w.Header().Set("Cache-Control", "no-store")
	w.WriteHeader(status)
	json.NewEncoder(w).Encode(v)
}

func apiError(w http.ResponseWriter, status int, typ, message string) {
	writeJSON(w, status, map[string]any{"error": map[string]any{"code": status, "type": typ, "message": message}})
}

// document: whether a refused request is a browser asking for a page, which gets Auster's own page (section 12).
func document(r *http.Request) bool {
	return (r.Method == http.MethodGet || r.Method == http.MethodHead) &&
		(r.Header.Get("Sec-Fetch-Dest") == "document" || strings.Contains(r.Header.Get("Accept"), "text/html"))
}

// refuse: no credential, an unknown one, a revoked one and a path not passed all get these same words.
func refuse(w http.ResponseWriter, r *http.Request, local bool) {
	words := wordsUnpaired
	if local {
		words = wordsUnpairedLocal
	}
	if document(r) {
		page(w, http.StatusUnauthorized, "<p>"+html.EscapeString(words)+"</p>")
		return
	}
	apiError(w, http.StatusUnauthorized, "not_paired", words)
}

func image(w http.ResponseWriter) {
	w.Header().Set("Content-Type", "image/gif")
	w.Header().Set("Cache-Control", "no-store")
	w.Write(gif)
}

// trustPage: the trust step (section 7). Its states are shown by trust.js; iOS's screens are as M2 recorded them on
// iOS 27.2 (docs/phase-4.md). On an iPhone or iPad the app comes first, and the steps in Settings fold under "Without
// the app" (docs/plans/phone-app.md, section 8, change 1).
func trustPage(w http.ResponseWriter, name string, trustPort, httpsPort int) {
	cfg, _ := json.Marshal(map[string]any{"name": name, "trustPort": trustPort, "httpsPort": httpsPort})
	page(w, http.StatusOK, `<p id="app" hidden><b><a href="`+appStore+`">Get the Auster app</a></b>. Open it and point
it at the code on the Mac's screen.</p>
<p id="s-checking">Checking whether this device trusts this Mac…</p>
<section id="s-trusted" hidden><p><b>This device trusts this Mac.</b> Scan the new code on the Mac's screen.</p>
<p>If this device is already paired, <a id="chat-trusted">open Auster</a>.</p></section>
<section id="s-nosession-trusted" hidden><p><b>This device trusts this Mac.</b>
<a id="chat-nosession-trusted">Open Auster</a>, and replace any old bookmark with the page it opens.</p></section>
<section id="s-nosession" hidden><p>Ask whoever runs the Mac to run <code>auster pair</code>.</p></section>
<section id="s-noname" hidden><p>This device can't find the Mac by its name. If a VPN app is on, turn it off
while at home.</p></section>
<section id="s-notsafari" hidden><p>This browser can't take the step that lets this device trust the Mac.<span
id="safari"> Make Safari this device's default browser in Settings, then scan the code on the Mac's screen
again.</span></p></section>
<section id="s-standalone" hidden><p>This icon can't use Auster. Delete it, and ask whoever runs the Mac to run
<code>auster pair</code>.</p></section>
<section id="s-untrusted" hidden><details id="fold" open><summary id="without" hidden>Without the app</summary>
<p><b>This device needs to trust this Mac once,</b> so that nobody else on the network can read what it sends to
Auster. iOS shows these screens; tap what is in blue.</p>
<ol>
<li><a id="profile">Get Auster's profile</a>. iOS asks:
<div class="ios">“<i>the Mac's address</i>” is trying to download a configuration profile. Do you want to allow
this?<br>Ignore · <b>Allow</b></div>
<div class="ios">Profile Downloaded. Review the profile in the Settings app if you want to install it.<br>
<b>Close</b></div></li>
<li>Open Settings now: the profile waits 8 minutes. Tap <b>Profile Downloaded</b>, near the top.
<div class="ios">Install Profile · Signed by: Not Signed · Contains: Certificate<br><b>Install</b></div>
Then this device's passcode, and on the warnings about an unmanaged root certificate and an unsigned profile,
<b>Install</b> again, then <b>Done</b>.</li>
<li>In Settings, <b>General</b>, then <b>About</b>, then <b>Certificate Trust Settings</b> at the bottom (not VPN &amp;
Device Management), and turn on the switch for Auster.
<div class="ios">Warning: enabling this certificate for websites will allow third parties to view any private data
sent to websites.<br>Cancel · <b>Continue</b></div>
Auster's certificate can only vouch for names that end in <code>.local</code>, like this Mac's.</li>
<li>Come back to Safari. This page notices by itself.</li>
</ol>
<p>If the profile was deleted, or 8 minutes passed, get it again from step 1.</p>
<p>On Android or a computer: <a id="crt">get the certificate</a> and add it as a trusted authority in that
device's settings.</p></details></section>
<p id="when"></p>
<script>window.AUSTER = `+string(cfg)+`;</script>
<script>`+trustJS+`</script>`)
}

func pairPage(w http.ResponseWriter) {
	page(w, http.StatusOK, `<p id="msg">Pairing…</p><p><button id="replace" hidden>Pair it</button></p>
<script>`+pairJS+`</script>`)
}

func uuid() string {
	b := randomBytes(16)
	b[6], b[8] = b[6]&0x0f|0x40, b[8]&0x3f|0x80
	h := fmt.Sprintf("%X", b)
	return h[0:8] + "-" + h[8:12] + "-" + h[12:16] + "-" + h[16:20] + "-" + h[20:]
}

// profile: the configuration profile, which holds the root and nothing else (section 7).
func profile(rootDER []byte, name string) []byte {
	id := "local.auster.door." + strings.ReplaceAll(strings.TrimSuffix(name, ".local"), ".", "-")
	return []byte(`<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>PayloadContent</key><array>
<dict><key>PayloadType</key><string>com.apple.security.root</string><key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + html.EscapeString(id) + `.root</string>
<key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>Auster on ` + html.EscapeString(name) + `</string>
<key>PayloadCertificateFileName</key><string>auster.cer</string>
<key>PayloadContent</key><data>` + base64.StdEncoding.EncodeToString(rootDER) + `</data></dict>
</array><key>PayloadType</key><string>Configuration</string><key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + html.EscapeString(id) + `</string>
<key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>Auster</string>
<key>PayloadDescription</key><string>Lets this device trust the Mac that runs Auster, for names ending in .local only.</string>
<key>PayloadRemovalDisallowed</key><false/></dict></plist>
`)
}
