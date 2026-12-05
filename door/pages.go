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

const (
	wordsUnpaired      = "This device isn't paired with this Mac. Ask whoever runs the Mac to run `auster pair`."
	wordsUnpairedLocal = "Open Auster from the Auster app, or run `auster open` in Terminal."
	wordsUseHTTPS      = "This port speaks HTTPS only. Use the address that starts with https://."
)

const style = `<style>body{font:17px/1.45 -apple-system,system-ui,sans-serif;margin:1.2em auto;max-width:36em;
padding:0 1em;color:#111;background:#fff}h1{font-size:1.5em}code{font:15px ui-monospace,monospace}
.ios{border:1px solid #bbb;border-radius:14px;padding:.8em 1em;margin:.6em 0 1em;background:#f4f4f4}
.ios b{color:#0a59c4}li{margin:.5em 0}#when{color:#555;font-size:15px}button{font:inherit;padding:.4em 1em}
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
// iOS 27.2 (docs/phase-4.md).
func trustPage(w http.ResponseWriter, name string, trustPort, httpsPort int) {
	cfg, _ := json.Marshal(map[string]any{"name": name, "trustPort": trustPort, "httpsPort": httpsPort})
	page(w, http.StatusOK, `<p id="s-checking">Checking whether this device trusts this Mac…</p>
<section id="s-trusted" hidden><p><b>This device trusts this Mac.</b> Scan the new code on the Mac's screen.</p>
<p>If this device is already paired, <a id="chat-trusted">open Auster</a>.</p></section>
<section id="s-nosession-trusted" hidden><p><b>This device trusts this Mac.</b>
<a id="chat-nosession-trusted">Open Auster</a>, and replace any old bookmark with the page it opens.</p></section>
<section id="s-nosession" hidden><p>Ask whoever runs the Mac to run <code>auster pair</code>.</p></section>
<section id="s-noname" hidden><p>This device can't find the Mac by its name. If a VPN app is on, turn it off
while at home.</p></section>
<section id="s-notsafari" hidden><p>This browser can't take the step that lets this device trust the Mac. Make
Safari this device's default browser in Settings, then scan the code on the Mac's screen again.</p></section>
<section id="s-standalone" hidden><p>This icon can't use Auster. Delete it, and use the Auster icon the profile
added.</p></section>
<section id="s-untrusted" hidden>
<p><b>This device needs to trust this Mac once,</b> so that nobody else on the network can read what it sends to
Auster. iOS shows these screens; tap what is in blue.</p>
<ol>
<li><a id="profile">Get Auster's profile</a>. iOS asks:
<div class="ios">“<i>the Mac's address</i>” is trying to download a configuration profile. Do you want to allow
this?<br>Ignore · <b>Allow</b></div>
<div class="ios">Profile Downloaded. Review the profile in the Settings app if you want to install it.<br>
<b>Close</b></div></li>
<li>Open Settings now: the profile waits 8 minutes. Tap <b>Profile Downloaded</b>, near the top.
<div class="ios">Install Profile · Signed by: Not Signed · Contains: Web Clip, Certificate<br><b>Install</b></div>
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
device's settings.</p></section>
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

// profile: the configuration profile, the root and a Web Clip to the HTTPS listener that opens in Safari (section 7).
func profile(rootDER []byte, name string, httpsPort int) []byte {
	id := "local.auster.door." + strings.ReplaceAll(strings.TrimSuffix(name, ".local"), ".", "-")
	clip := fmt.Sprintf("https://%s:%d/", name, httpsPort)
	return []byte(`<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>PayloadContent</key><array>
<dict><key>PayloadType</key><string>com.apple.security.root</string><key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + html.EscapeString(id) + `.root</string>
<key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>Auster on ` + html.EscapeString(name) + `</string>
<key>PayloadCertificateFileName</key><string>auster.cer</string>
<key>PayloadContent</key><data>` + base64.StdEncoding.EncodeToString(rootDER) + `</data></dict>
<dict><key>PayloadType</key><string>com.apple.webClip.managed</string><key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + html.EscapeString(id) + `.clip</string>
<key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>Auster</string><key>Label</key><string>Auster</string>
<key>URL</key><string>` + html.EscapeString(clip) + `</string>
<key>FullScreen</key><false/><key>IsRemovable</key><true/></dict>
</array><key>PayloadType</key><string>Configuration</string><key>PayloadVersion</key><integer>1</integer>
<key>PayloadIdentifier</key><string>` + html.EscapeString(id) + `</string>
<key>PayloadUUID</key><string>` + uuid() + `</string>
<key>PayloadDisplayName</key><string>Auster</string>
<key>PayloadDescription</key><string>Lets this device trust the Mac that runs Auster, for names ending in .local only.</string>
<key>PayloadRemovalDisallowed</key><false/></dict></plist>
`)
}
