# Phase 4: the front door, measured by hand

Findings for `docs/plans/front-door.md`, section 4, which are measured before the build (FD11). The scripts are in
`scripts/phase-4/`. The runs' folders are in `~/Library/Developer/Auster/phase-4/`, outside the repo and excluded
from Time Machine (`CLAUDE.md`, "Places outside the repo"). Nothing of the installed Auster is changed. The test
engines and the prototype use test ports on the loopback address. The engines run on the CPU alone
(`--device none`), so they run beside the household's engine without touching the GPU, and no test needs it
stopped.

| | Status |
|---|---|
| M1 | On macOS, measured 2026-12-04 (the plan's row M1 holds the figures). In the browsers: not pursued (below) |
| M2, M3, M4 | **Measured in part 2026-12-05** with the owner's iPhone, below; the rest not pursued |
| M5 | **Measured 2026-12-04**, below |
| M6 | **Measured 2026-12-04**, below; the firewall's half 2026-12-05 |
| M7, M8 | Not pursued (below) |
| M9 | **Measured 2026-12-09**, below, on the Mac and the owner's iPhone: an app does away with the trust step, and iOS asks only for the camera |
| Section 11's two, by tool | **Measured 2026-12-05**, below: a delete frees the slot; `.svg` joins the page's patterns |
| ML1 (`docs/plans/mac-download.md`) | **Measured 2026-12-14**, below, by tool: the launcher, signed ad hoc with the hardened runtime, runs `open.sh` under its fixed environment, its build names an SDK, and opened with `open` its dialog is in front and a `.command` file reaches Terminal |
| GM1 to GM3 (`docs/plans/give-way.md`) | **Measured 2026-12-15 and 16**, below and in the plan's section 8: the engine is gone one to three seconds after another program takes the memory, and back by itself a minute after it is free |
| GM6 (the same plan) | **Measured 2026-12-16**, below: the engine's store of earlier conversations grows to 8 GB by itself, a limit holds, and 2,048 MiB is the least that still works |
| ML3 (`docs/plans/mac-download.md`) | **Measured 2026-12-15**, below: accepted, under the key's Developer role. The second image is stapled and pinned; the first, lost, was never decided on while asked |
| Item 4, step 1 (`SPEC.md`) | **Done 2026-12-19**, below: the second Mac installed from nothing, from `651ffd3`; the new build fits, the server check passes against the real engine, a photo is read in a real chat (PH5) |
| ML4, ML5 (the same plan) | **Measured 2026-12-19**, below, on the second Mac: one question from macOS in all, the install starts from the image's window too, Terminal asks nothing; the installer's list breaks mid-word in an 80-column window |

**Not pursued, on the owner's direction of 2026-12-05,** after the session with the iPhone below: *"continue along
the same dev path but just not get sidetracked on browser rabbit holes. keep the eye on the prize so to speak"*. The
browser's way to trust the Mac (way A) has given its answer, and the app (way D) is the prize. So M1 in the browsers,
the rest of M2 to M4 (AirDrop, Stolen Device Protection, the iPad, a Home Screen web app, Private Browsing, Chrome,
Safari's seven-day rule, HTTPS-first), M7 (Android) and M8 (Shortcuts) stop here. And from the same day: *"any
testing can be done with an automated tool, should be done with an automated tool"*: the owner's hands are for
what no tool reaches, a real device's camera and a phone on the home network.

**For the session with the devices,** `scripts/phase-4/devices.sh` (written 2026-12-04, tried on the loopback
address only, with curl in place of a device):
- **Two authorities,** made by `m1-authority.sh`. A is the plan's: a root over one name-constrained intermediate,
  with a second server certificate that also names something outside the constraint. B is a root carrying the
  constraint itself. macOS's own verifier refuses A's outside certificate for violating the constraint, and so does
  curl.
- **A test front door in Go** (`devices/`), under launchd on the Mac's home address, in front of a test engine on
  the CPU. It follows section 7:
  - the trust code, and the trust page with its two probes;
  - the profiles (with the Web Clip and the icon, without, and B's) and the root alone; the AirDrop copy is the same
    file the page serves;
  - the pairing code, taken from the link's fragment and posted from the page's own origin, one use only;
  - `__Host-auster`, with section 7's attributes, set again on each use; `auster-local`, without `Secure`, on the
    loopback listener.
- **The steps:** `codes` draws the two codes and times each one; `local` pairs this Mac's Safari; `rebuild` gives
  the firewall a new binary under the same job; `stop` deletes every key, waits for both jobs to go, and lists the
  events, the handshakes each listener's clients refused, and the paths.
- **The firewall** is turned on by the owner beforehand. The script never reads its state.
- **Changed during the session (2026-12-05):** `start` finds the home address when the default route's interface
  has none; a plain HTTP request on an HTTPS port gets a 308 to the same path over HTTPS; the trust page links to
  the chat page.

## M5: the engine serves TLS itself (2026-12-04)

`scripts/phase-4/m5-engine-tls.sh` makes a test authority for a made-up `.local` name
(`scripts/phase-4/test-authority.sh`: an EC root that lives a day, a server certificate under it, every signing with
`-sha256`, and the root's key deleted once it has signed). It then starts `llama-server` `b12359` with
`--ssl-key-file` and `--ssl-cert-file` on the CPU, with Devstral Small 2 (phase 3's file), and asks it as below. The
test root is the only trust each client is given. Run folder: `runs/m5-20261204-175842`.

| Asked | Answer |
|---|---|
| `/health` over HTTPS (curl 8.7.1, LibreSSL 3.3.6) | 200, TLS 1.3 (`AEAD-CHACHA20-POLY1305-SHA256`) |
| A streamed answer over HTTPS (Python 3.9's LibreSSL 2.8.3, which has no TLS 1.3) | 200, TLS 1.2 (`ECDHE-ECDSA-CHACHA20-POLY1305`), `text/event-stream`, 71 chunks, gaps median 76 ms, largest 80 ms, 1 of 70 within 5 ms |
| Plain HTTP on the same port | Refused: curl's exit 52, an empty reply |
| HTTPS trusting another root | Refused: curl's exit 60, the certificate not trusted |
| `/v1/models` with no key, over HTTPS | 401 |
| The chat page, `GET /`, gzip accepted (as every browser asks) | 200, `text/html` |
| The chat page with no `Accept-Encoding` | 415, "Error: gzip is not supported by this browser" |

The engine's log says `listening on https://127.0.0.1:<port>`. `otool -L` lists no TLS library beside it, so the TLS
code is inside the binary itself.

**What it says.** M5's question is answered yes: the TLS could sit in the engine. b12359 serves TLS 1.3 and 1.2
with the certificate the Mac's authority would sign, keeps its key check, and streams over TLS at its usual pace.
This changes no decision. Section 5's reasons for a program of Auster's own are pairing, accounts, the check of
every credential and the allowlist of section 11, and TLS in the engine gives none of them. One finding for the
suite: **the engine's chat page is served gzipped only** (and `/build.json`, asked the same way in M6). A client
that does not accept gzip gets 415. So section 13a's stub engine should answer the page the same way, and the test client should ask for the page
with `--compressed`.

## M6: a front door of seventy lines, under launchd (2026-12-04)

**The prototype** is in `scripts/phase-4/proto/`: 72 lines of Go with their comments, standard library only.
- It uses `httputil.ReverseProxy` with a `Rewrite` that sets the engine's address and adds the engine's key.
- It logs each request's listener, method, path, status, bytes and time. It never logs a header or a query.
- It listens over HTTPS with the test authority's certificate, and in plain HTTP on the loopback address.

`scripts/phase-4/m6-proto.sh start` builds it with go1.27.4 at M6, go1.27.5 since 2026-12-19 (`CGO_ENABLED=0`, `-trimpath -buildvcs=false
-ldflags='-s -w'`, as section 13a builds the front door; 6.5 MB). It runs the prototype as a launch agent,
`local.auster.test-m6`, in front of a test engine, itself a launch agent, on the CPU with Devstral Small 2.
`m6-proto.sh stop` boots both out and deletes the keys. Run folder: `runs/m6-20261204-180042`.

1. **The signature** is what FD2 read in Go's source, the same as the engine's: `flags=0x20002(adhoc,linker-signed)`,
   `Signature=adhoc`, with no quarantine attribute.
2. **Under launchd** the job was `running` at its first `launchctl bootstrap` and answered at once. Nothing waited
   on a question. No one watched the screen, so whether anything appeared there is for the firewall's half below.
3. **A streamed answer passes through as the engine writes it.** One answer at temperature 0, timed chunk by chunk
   (`scripts/phase-4/stream-times.py`):

   | Path | Chunks | Gap, median | Gap, largest | Gaps within 5 ms |
   |---|---|---|---|---|
   | Straight from the engine | 71 | 81 ms | 86 ms | 1 of 70 |
   | Through the prototype, plain HTTP | 87 | 85 ms | 92 ms | 1 of 86 |
   | Through the prototype, HTTPS | 87 | 87 ms | 104 ms | 1 of 86 |

   A proxy that held the stream back would bunch the chunks, with many gaps near nothing; there are none. The two
   answers through the prototype were longer than the first, and that difference was the engine's cache, not the
   path. Run again back to back, with the cache in the same state, the engine and the prototype each gave 71 chunks
   (median gap 84 ms both), and their first chunk came after 0.11 s and 0.09 s.
4. **A client that goes away stops the answer.** The engine has one slot, so a next answer waits while the engine
   is still writing an earlier one. Each test asked for a long answer (up to 600 tokens, about 50 s at this pace),
   closed the connection after 2 s, and at once asked the engine straight for a short one. Its first chunk came
   after 0.56 s with no proxy (the control) and after 0.54 s when the client had left the prototype. Go's proxy
   passes the client's going on to the engine, and the engine stops. **That holds for a request with no
   `X-Conversation-Id` header, as the script's were.** The chat page sends one with every streamed answer, and then
   the engine goes on writing after the client has left (read in the engine's source, below).
5. **The paths the chat page calls,** from the prototype's log, for section 11's allowlist. The page was driven by
   hand through the plain HTTP listener: loaded, one question asked and answered, its Models screen opened, and
   reloaded. The counts are the page's own; the scripts' requests through the prototype are left out.

   | Path | Calls | What it is, and what it means for the allowlist |
   |---|---|---|
   | `GET /`, `/_app/immutable/…`, `/_app/version.json`, `/build.json`, `/favicon.ico`, `/favicon-dark.ico` | 1 to 2 each, one `/` a 304 | The page's own files, gzip only (M5) |
   | `GET /props` | 9 | The engine's settings for the page. Its `model_path` is the model file's full path, which names the Mac user's account; it is there with `--alias` too, as Auster's engine job runs it. So the front door passes `GET /props` with `model_path` removed |
   | `GET /v1/models` | 2 | The model list. With `--alias` it holds no path; without, every name in it is the path. The plan already rewrites it (section 11) |
   | `POST /v1/chat/completions` | 1 | The answer, streamed |
   | `POST /v1/streams/lookup` | 3 | **Not in section 11's list.** Resumable streaming, read in the engine's source below: for each conversation id the page asks about, whether its answer is still running and its length, never its text. The page also uses `GET /v1/stream` and `DELETE /v1/stream`, which this run did not reach |
   | `GET /tools`, `POST /tools` | 2 each | 403 from the engine, whose built-in tools are off; the page asks anyway. The front door can refuse them as the engine does |
   
   Checked beside it, on a test engine started with `--alias` and a key: with no key, `/props`, `/v1/models`,
   `/models` and `/slots` each answer 401. With the key each answers 200, and only `/props` holds a home-folder
   path. **This reaches v0.1 today:** a device holding a household key can read the Mac user's account name in
   `/props`. That is small inside a household, but it should be gone before an office uses Auster. The front door
   removes it. `/slots`, which the page did not call in this run (its source calls it to see whether the engine is
   idle, and takes a refusal as idle), answered here because this test engine was started without `--no-slots`;
   Auster's engine job passes `--no-slots`, so on a household's Mac it answers 501 (`docs/phase-1.md`). What it
   shows is read below. The allowlist leaves it out.

**Read in the engine's source (2026-12-04):** llama.cpp at the tag `b12359`, read on GitHub
(`tools/server/server.cpp`, `server-stream.h` and `.cpp`, `server-context.cpp`, `README-dev.md`), with the chat
page's own code at the same tag (`tools/ui/src/lib/services/chat.service.ts`, `utils/uuid.ts`).
- **`POST /v1/streams/lookup` belongs to resumable streaming,** with `GET /v1/stream?conv_id=<id>&from=<offset>`,
  which replays an answer from any offset and then follows it live, and `DELETE /v1/stream?conv_id=<id>`, the
  page's Stop. The lookup answers, for each conversation id in its body, whether that answer is still running, its
  length in bytes and its times: never its text, and never an id it was not asked about. There is no listing route;
  the engine's notes say an earlier one was removed so that live answers cannot be listed.
- **The page opts every streamed answer in** with an `X-Conversation-Id` header (`chat.service.ts`, line 1260).
  With it the engine no longer stops when the client goes away: the answer runs to its end unless Stop is pressed or
  the same conversation asks again, and it is kept, up to 4 MB, for 300 seconds after it ends, so that a page that
  comes back (a phone woken, a tab reloaded) picks it up. So item 4 holds only for clients that send no such header.
  For the page, a phone locked mid-answer keeps one of the engine's slots (Auster's job gives one a person, `-np`)
  busy until the answer ends.
- **The conversation id is all that ties a stream to anyone.** Nothing ties it to the key or the device: whoever
  passes the engine's key check and holds an id can read that answer, stop it, or replace it. Behind the front door
  every device reaches the engine with the engine's one key, so a device's ids are all that keeps another device out
  of its answers.
- **The page makes the id itself:** `crypto.randomUUID()` where the browser offers it, otherwise a `Math.random()`
  number in base 36 (`uuid.ts`). Browsers offer `randomUUID` only to secure pages, those over HTTPS or from
  `127.0.0.1`. Behind the front door's HTTPS the ids are random UUIDs. In v0.1 today a device on plain HTTP at the
  Mac's address gets the `Math.random()` fallback, which is not made to be unguessable: small inside a household,
  beside the `/props` exposure above.
- **`/slots` shows,** for each slot, whether it is working, its token counts and its sampling settings. It shows the
  prompt and the answer only when the engine's environment sets `LLAMA_SERVER_SLOTS_DEBUG`, which Auster's job does
  not (it starts the engine with `env -i`).

**The choice this left for the plan's next check. Decided (owner, 2026-12-05): "Keep resume, per device",** the first:
- **Pass the three stream paths, each device's ids kept apart.** The front door puts the device's own identity in
  front of the id, in the header, in `conv_id` and in the lookup's body, and takes it off the lookup's answers, so
  one device cannot reach another's answer even holding its id. The page keeps its resume.
- **Or take resuming away.** The front door drops `X-Conversation-Id` and refuses the three paths, so an answer
  stops when its device goes away, as item 4 measured, and frees its slot; an answer is lost when a phone sleeps
  mid-answer. How the page takes the refusals is to be seen.

**The firewall's half (2026-12-05),** with `devices.sh` on the Mac's home address: the owner saw no prompt from
macOS at `start` or after `rebuild` (a different binary, its `CDHash` new, under the same job), and the iPhone
reached the program throughout. The script does not read the firewall's state, and whether macOS put the program
on the firewall's list without asking was not looked at.

**What it says so far.**
- FD2 holds: the prototype runs under launchd with only the linker's signature, as the engine does.
- Go's proxy streams as FD1 read in its source, and it passes a client's going on to the engine, which stops
  unless the request asked for its answer to be kept (the chat page's always do).
- Two changes for the plan's next check (exit criterion 2), for the list in section 11:
  - `GET /props` passed with `model_path` removed;
  - resumable streaming (`POST /v1/streams/lookup`, `GET` and `DELETE /v1/stream`): passed with each device's ids
    kept apart (owner, 2026-12-05).

## The session with the iPhone (2026-12-05)

The owner's iPhone on iOS 27.2 (Safari's user agent), its default browser Firefox Focus, later switched to Safari.
`devices.sh` on the Mac's home address; run folder `runs/devices-20261205-133046`, whose `summary.txt` holds each
step with its time. Two runs of `codes`.

**The trust step (M2), in Focus, the default browser.** The Camera opened the trust code in Focus (its user agent
carries `FxiOS`, as the run's log shows), and the page loaded. Focus cannot take the step at all:
- the profile, served as `application/x-apple-aspen-config`, showed as its XML, as text on the page;
- the root alone, served as an attachment, gave "Frame load interrupted".

**The trust step in Safari,** reached from Focus with the page's session kept. iOS's screens, in order:
1. *"“<the Mac's address>” is trying to download a configuration profile. Do you want to allow this?"*, Ignore or Allow.
   It names the trust page's host, so a household reads a bare address.
2. *"Profile Downloaded. Review the profile in the Settings app if you want to install it."*, with Close alone; it
   does not open Settings.
3. In Settings, a "Profile Downloaded" row under the account. Install Profile: the profile's name, *"Signed by: Not
   Signed"* in red, *"Contains: Web Clip, Certificate"*, Install.
4. Warning: *"Unmanaged Root Certificate"* (added to the trusted list, but *"not trusted for websites until you enable
   it in Certificate Trust Settings"*) and *"Unsigned Profile"*. Install again, then Profile Installed.
5. The owner looked under VPN & Device Management for the switch; it is under General, About, Certificate Trust
   Settings, *"Enable Full Trust for Root certificates"*.
6. Turning it on: *"Warning: enabling this certificate for websites will allow third parties to view any private
   data sent to websites."*, Cancel or Continue. The same words whatever the name constraint allows.
7. Back in Safari the page said the device trusts the Mac with no tap from the owner, but Safari had reloaded the
   page itself on return. That the page's own probe notices was not shown.

**M2's count, from these screens,** for the step itself, the scans and the detour left out: Allow (1); Close (2);
open Settings (3); the "Profile Downloaded" row (4); Install (5); the passcode, where the device has one (6; not on
the screenshots); Install on the warning (7), and again (8); Done on Profile Installed (9, not on the screenshots);
General (10); About (11); Certificate Trust Settings (12); the switch (13); Continue (14); back to Safari (15).
**Fifteen,** against v0.1's about ten for a whole first time, the Camera's scans included (`docs/phase-2.md`,
section 16).

From the trust code to trusted: 657.5 s, the detour through Focus included. The owner, during it: *"Kludge city"*,
then *"Kludge County Seat"*, and after: *"This is the state of kludge"*.

**The codes (M4).** The Camera read both from Terminal and opened each in the default browser: the `http://` link to
the Mac's address, and the `https://` link to its `.local` name, which once the root was trusted loaded with no
warning, in Focus as in Safari (the trust is the system's). A second trust code opened in Safari's tab already on
the trust page: only the fragment changed, so Safari did not reload, the page kept its old session and the Mac
waited until the owner reloaded. A page that keeps its session in the fragment must read it again on
`hashchange`. And when reloading changes nothing on screen, it looks as if it did nothing.

| Run | Trusted after the trust code | Paired after the pairing code | Browser |
|---|---|---|---|
| 1 | 657.5 s, the Focus detour included | 57 s | Trust in Safari, pairing in Focus |
| 2 | 45.2 s, the stuck tab included | 103 s | Safari |

**The credential (M3).**
- **Focus paired,** loaded the chat page, and streamed an answer through the front door (10,005 bytes in 9.9 s, on
  the CPU). Closed and reopened, it sent no credential (401; `/cookie`: *"No credential came with this request"*).
  Focus cannot hold a pairing.
- **Safari kept it** through being closed and reopened. `/cookie` showed it set again 104 times in three minutes,
  once on every request the page makes; once a day would do.
- **With a default browser other than Safari, one device uses two browsers:** the trust step only works in Safari,
  and the pairing code opens in the default browser. Safari's trust page then offered no way on (the test page
  now links to the chat page), and Safari was not paired anyway.
- **The `.local` name typed without `https://`** reached the HTTPS port as plain HTTP, and Go answered "Client sent
  an HTTP request to an HTTPS server". The test front door now answers with a 308 to the same path over HTTPS.
- **The chat page on iOS also fetched** its web-app files: `manifest.webmanifest`, `sw.js` and `workbox-*.js`, 48
  `apple-splash-*.png`, `apple-touch-icon-180x180.png`, `pwa-*.png`, `maskable-icon-512x512.png`, the favicons and
  `/recommended-mcp/*` (the page's own files, as in M6's table).

**What it says.** Way A works in Safari, fails in Focus at every step, and in Safari is far from the ease check's
full bar: eleven minutes (657.5 s, the detour included) and fifteen actions of iOS's own past warnings meant to
frighten, in the owner's words a kludge. That is the case for way D, the app, which trusts the Mac by the
fingerprint the same codes carry (section 6a); M9 measured it on 2026-12-09, below. Folded into the plan on
2026-12-05 (its "Section 4's findings folded"): the trust page reads its session again on `hashchange` and links onward; an HTTPS port answers
plain HTTP with a redirect; the credential is renewed less often than on every request.

## M9: the throwaway app (2026-12-09)

**What it is.** `scripts/phase-4/app/`, 334 lines of Swift, and `scripts/phase-4/m9.sh`, which gives it the
committed front door and the real `auster pair` on a data root of their own, in front of a test engine on the CPU. The
app has no network code: it loads each code's link in its own web view, and the trust page and the pairing page do the
rest, as in a browser. What the app adds is its answer to the certificate: the key whose fingerprint the code carries,
and no other. The server needed no change for it. It builds for iOS 17 and later with Xcode 27.2. The half that holds the
codes, the key and the web view also builds as a Mac app (M9Mac), so that a tool could try it first.

**On the Mac (2026-12-09, macOS 27.2), `m9.sh mac`, every case as it should be:**

| Case | What happened |
|---|---|
| Both codes, through the real `auster pair` | Paired. The first run waited about 4 s for the owner's answer below, then went from the pairing code to the chat page in 0.24 s; in a second run, already paired, the trust code to the chat page took 0.82 s. No profile, no certificate warning |
| A streamed answer in the web view (the first run) | 41 reads for 42 events, the first at 1.4 s and the last at 4.9 s: passed on as it was written |
| Opened again, a new process | The chat page in 0.23 s, still paired |
| Another key's fingerprint | Refused, nothing shown |
| No pin | Refused by the system for its certificate (-1202): the pin is what lets the app in |
| Another key's fingerprint, the chat page stored from before | The page's own service worker showed its stored copy; all 8 connections were refused and nothing was answered |

- **Local Network permission.** macOS asked whether the app may reach the local network, though Apple's TN3179, which
  the plan's section 6a rests on, says that traffic from a web view does not need that access. Answered no, the Mac's
  `.local` name is refused to the web view (`NSURLErrorDomain` -1006; `DNS Error: PolicyDenied` in the system log) and
  stays refused; answered yes, everything above works, the first load waiting for the answer. The app tries a page
  again each second meanwhile. iOS did not ask (below).
- **For the app's plan:** a stored page hides that the Mac is not the one it paired with, or cannot be reached, so the
  app has to say so itself.
- **A fault of the harness, fixed:** its first "refused" cases passed because the name was not found, which proves
  nothing. It now counts only a refusal for the certificate, in a web view that has stored nothing.

**On the iPhone (2026-12-09, iOS 27.2.1), the owner scanning:**

| Case | What happened |
|---|---|
| The first code | The Mac's key accepted and the trust page satisfied 0.65 s after the code was read: no profile, nothing in Settings, no warning |
| Both codes, in the run that paired (the app had read another trust code three minutes before, above) | 1.7 s from the trust code to the chat page, the second scan included |
| What iOS asked | **One question, the camera** (owner: "Only the camera"). Not the local network, as TN3179 says |
| A question typed in the chat page ("whats in souffle") | Answered to the end, after the chat page asked "Allow use of get_datetime from Browser Tools?" (below) |
| Opened again, a new process | The chat page in 0.34 s, still paired; a streamed answer in 41 reads for 42 events, the first at 0.6 s and the last at 4.1 s |
| The Mac given another key under the same name | Refused, and no page shown: unlike the Mac, the iPhone showed no stored copy |
| The first key put back | The chat page in 0.30 s, still paired |

**What it says.** An app does away with the trust step: fifteen actions of iOS's own in Safari become none, and what is
left is the app's install, one question about the camera, and two scans. So way D holds on the iOS of the day, and the
app's plan (section 6a) can start from it. The server needed no change.

**The question about `get_datetime` was the chat page's, not iOS's,** and came from the test: its engine ran without
Auster's UI config, which turns the page's tools off in a browser that opens the page for the first time, as an app's
web view does (`docs/phase-2.md`, sections 16 and 17). `m9.sh` now passes that setting too.

**Not part of what a household would meet:** a build signed with a personal team needed an Apple account in Xcode,
Developer Mode on the iPhone and its restart, and the developer trusted under VPN & Device Management. TestFlight and
the App Store ask for none of these. `m9.sh install` builds for the connected iPhone by name; without one, Xcode does
not register the iPhone with the team and makes no profile.

**Two faults found in how `auster pair` draws its codes,** both with the owner stuck at them, and fixed the same day (below):

- **A window narrower than the code.** The pairing code was 53 columns wide with its margin. In a window of 51, each
  row wrapped and the code was nothing a camera could read. `auster pair` did not look at the window's width.
- **Line spacing.** In Terminal with a profile whose line spacing is 1.2 (Terminal's own profiles have 1), a white bar
  ran between the rows, since a drawn character fills its line only at a spacing of 1; the app did not read even the
  first code. On 2026-12-05 the Camera read the codes from Terminal (M4); the spacing then was not recorded.

The same codes as pictures, opened in Preview, were read at once, and the session went on from them.

**What fixed them** (2026-12-09; the plan, section 7, "How both codes are shown"). At the Mac the codes come in a window of
Auster's own, as pictures; as text, over SSH, they are drawn so that line spacing does not break them, and only in a
window that holds them. Measured on the development Mac, macOS 27.2, with made-up links, each window read from a picture
of it by Core Image's reader and by Vision's:

| | Core Image | Vision |
|---|---|---|
| Both codes in the window | read | read |
| The window over a full-screen app, from a picture of the whole screen | read | read |
| The pairing code as text at a line spacing of 1.2, half blocks as before | not read | not read |
| The same, upper half blocks on the lower module's color | not read | not read |
| The same, lower half blocks on the upper module's color | read | read |
| Both codes as text, as built, in the same Terminal profile | read | read |

The window was up 0.3 s after it was asked for, left the app in front in front, and was gone within 1.2 s of its process
being killed. Its program is not told when its input ends (`NSFileHandle` gave no notice of it), so it watches its parent.
`scripts/phase-4/codes.sh` takes these again. **Not measured:** a phone's camera on the new codes, which the ease check does
(exit criterion 5).

## Section 11's two measurements by tool (2026-12-05)

Asked for by the plan's fourth check (`docs/plans/front-door.md`, section 11, and exit criterion 2), and taken with
no one's hands: `scripts/phase-4/section-11.sh` starts `llama-server` `b12359` on the CPU with Devstral Small 2,
one slot (`-np 1`) and `--no-slots`, as a launch agent on a test port of the loopback address, measures, then boots
it out and deletes its key. Run folder: `runs/s11-20261205-152341`.

**1. Deleting a kept answer frees the engine's slot.** Each long answer's client left after 2 s; then a short
answer was asked, and the time to its first chunk says whether the slot was still busy (`stream-times.py`, which
now sends `X-Conversation-Id` when `CONV` is set).

| The long answer | Then | The next answer's first chunk |
|---|---|---|
| No `X-Conversation-Id` (the control) | nothing | 0.55 s |
| Kept (`X-Conversation-Id`) | nothing; the lookup said it was running (`is_done` false) | 54.52 s |
| Kept | `DELETE /v1/stream`, 204 | 0.53 s |

The lookup of the deleted id answered `[]`. So the engine's comment beside its delete ("does not interrupt the
underlying generation itself", `server-stream.cpp`) does not hold at `b12359`: its code stops the generation on the
cancel, as the fourth check read, and the slot is free at once.

**2. The page's files.** The script listed every path the page names: its index, its manifest, and the 67 entries of
the precache list in `sw.js`, which also loads `workbox-b3c04f83.js`. That came to 67 paths, every one answering 200.
Section 11's patterns covered 65 of them. The two they missed were `/favicon.svg` and `/favicon-dark.svg`, so `.svg`
joins them. The page's other requests seen on the iPhone and in M6 (`/sw.js`, `workbox-*.js`,
`/_app/version.json`, `/build.json`) match as they were.

## ML1: the downloaded app's launcher, by tool (2026-12-14)

Asked for by `docs/plans/mac-download.md`, section 11, before its step 2: does the hardened runtime let the launcher run
`open.sh`, and does the launcher's build name an SDK? Taken by tool, with no certificate: the signer is not involved. In a
scratch folder in `$TMPDIR`, a probe bundle made the plan's way: `download/Info.plist`, the script app's `PkgInfo` and icon,
the launcher built from `download/launcher/` as `tools/build-download` builds it (Go 1.27.4, `CGO_ENABLED=0`,
`GOOS=darwin GOARCH=arm64`, `-trimpath -buildvcs=false -ldflags='-s -w'`), and in place of the real `open.sh` a probe that
writes down its environment, its parent, its standard input and its own path, and exits 5. The real `open.sh` was not used,
since on this Mac it would run the household's `bin/auster`. The bundle was signed ad hoc with the hardened runtime,
`codesign -f -o runtime -s -`, never with an identity.

| | Found |
|---|---|
| The launcher | Mach-O 64-bit arm64, 1,641,106 bytes; no `/Users/` string in it. Go's linker signs it ad hoc itself (`linker-signed`), as with the front door |
| `vtool -show-build` | `LC_BUILD_VERSION`: platform MACOS, minos 13.0, **sdk 26.2**. The SDK field is there and later than 10.9, which Apple asks of a notarized program |
| The bundle's signature | `codesign -dv`: identifier `local.auster.app`, flags `adhoc,runtime`; `codesign --verify --strict` passes and the designated requirement is met; `Contents/_CodeSignature/CodeResources` is a regular file, the one `au_app_downloaded` looks for; no extended attribute on any file |
| Run directly, signed, from an empty environment holding `BASH_ENV` (a file that would leave a mark), `AU_CURL`, `AU_OPEN`, `DYLD_INSERT_LIBRARIES` and a `PATH` of folders that do not exist, with its input from `/dev/zero` | The probe's exit code, 5, is the launcher's. The probe's parent is the launcher in the bundle, and it runs as `/bin/bash` with `$0` the bundle's `Contents/Resources/open.sh`. Its environment holds only `HOME`, `USER`, `LOGNAME`, `TMPDIR`, `LANG`, `PATH=/usr/bin:/bin:/usr/sbin:/sbin` and the three bash sets itself (`PWD`, `SHLVL`, `_`). Its input is `/dev/null`. `BASH_ENV`'s mark was not made. The runtime stopped neither the launcher nor its child, and the `DYLD_` variable was ignored |

**So section 3 stands:** no entitlement, no linker flag and no launcher in C.

**Opened with `open`, at an unlocked Mac, the same day.** A bundle made by `tools/build-download`, its identifier changed to
`local.auster.probe` so that LaunchServices does not take it for the household's own app, and its `open.sh` a probe: never
the real one, which would run this Mac's `bin/auster` or its installer. The probe shows a dialog made as `open.sh` makes its
own, with `giving up after 7`, then hands Terminal a `.command` that writes a marker file and removes itself. Signed ad hoc
with the hardened runtime.

| | Found |
|---|---|
| The dialog | On the screen at the first look, right after `open` returned, its window owned by `Auster` at layer 8, with no ordinary window above it at any look, every half second for 5.5 s; `lsappinfo front` named it. It gave up by itself. `osascript` writes a line about a sandbox extension on standard error, which `open.sh` discards, and still exits 0 |
| `open.sh` | Its parent is the launcher in the bundle. Its environment holds `HOME`, `USER`, `LOGNAME`, `TMPDIR` and the fixed `PATH`, with bash's own three, and no `LANG`: launchd gave the launcher none. Every sentence of `open.sh` is plain ASCII, so nothing depends on it |
| The `.command` file | `open -a Terminal` exits 0, and the file ran in a Terminal window (`TERM_PROGRAM` `Apple_Terminal`, a tty of its own) |

## ML3: the first images sent to Apple's notary (2026-12-14 and 15)

Asked for by `docs/plans/mac-download.md`, section 11: does the notary accept the image, under the key's role? The first real
run of `tools/sign-download`, on the owner's yes, from commit `15286f3`.

| What | Found |
|---|---|
| The signing | The app and the image signed with the owner's LLC's certificate, at the first try |
| The key's role | **Developer may submit:** the notary took the image and gave it a submission (2026-12-15, 04:16 UTC) |
| The notary's time | Not "some minutes": "In Progress" 56 minutes after it was sent, and still after 15 hours and 15 minutes (19:31 UTC) |
| The second image | Signed on 2026-12-15, the owner's yes at the development Mac ("Sign now"), from `22a99f4`, by the tool as changed. Sent 19:05 UTC, **`Accepted`** by 19:29, when it was next asked: 24 minutes at most. Between the two the Mac was turned off by its power button, and `--resume` went on with the kept image |
| What macOS says of it | Stapled, and `stapler validate` passes; `spctl -a -t open` accepts it, "Notarized Developer ID". Its pin is `download/pin.tsv` |
| The run's end | Hours later, one of `notarytool --wait`'s own questions to Apple timed out (`NSURLErrorDomain` -1001), and it exited 1 with no status. The tool took that for a refusal and deleted the signed image, as it was built to |
| The credential and a locked screen | With the screen locked, `notarytool` finds no keychain item for the profile and exits 69; `--wait`, started before, went on asking |

So the identifier `local.auster.app`, the Go launcher and the script as a resource all pass, and section 11's "Accepted: go on"
stands. The first image could not be stapled, whatever its answer, so another was signed. The tool was changed the same
day: it keeps the signed image until it is pinned or refused, asks again when a question gets no answer, and `--resume` goes
on with it (section 9; T262's mutants (k) to (n)).

## The second Mac installed from nothing (2026-12-19)

Item 4's first step (`SPEC.md`), moved from 2026-12-18. The commit `651ffd3`, fetched as GitHub's archive of it, installed with
`common/driver.sh install <recipe id> --commit <it> --line tag --version v0.1.4` in the owner's account, the line pasted in
Terminal (`photos.md`, VD7). The whole suite was green on its parent the day before, the engine job's tests on it, and the app's
tests on the simulated iPhone and iPad that morning. The owner at the Mac, with what the window said typed or photographed.

| What | Found |
|---|---|
| The question | 15.2 GB in all, the model and its vision part; the engine to hold 19.9 GB of the Mac's 32.0 GB, 19.5 of it on the GPU; 4 people at 8,192 tokens each. So the new build fits, and `photos.md` stands as decided |
| The list | In a window wider than 80 columns, the Download and Address lines still break mid-word (ML4, below, for 80 columns) |
| The download | The window said how far it was, about every 1.4 GB, with the minutes left. At 6.3 GB of 14.3 GB it stopped: "it answered 200, then it was too slow, or did not answer in time", which is less than 10 KB a second for 120 seconds (`--speed-limit`, `--speed-time`). Before that, about 1.4 GB a minute. It stopped while the owner was in another account on that Mac; whether that was the cause is not known |
| Its advice | "To go on from here, open Auster again": wrong for an install begun by pasting the line. `au_again` saw ML4's downloaded app in `/Applications`, which every account shares, and took it for the way this install was begun. With that app in the Trash, it says to paste the line again |
| The second run | The line pasted again asked the three questions again, wrote nothing to `~/.zshrc` the second time, and went on from 6.3 GB; the model was in about seven minutes later, and the vision part (878.1 MB) after it |
| The build's test | "Photos: the engine takes them"; 12 of 12, all 8 of the mandatory, 38 seconds of 180; 10.2 tokens a second |
| The server check | "The server answered through its front door, at 9.818 tokens a second, and refused a request with no credential": no reuse field in the real engine's answer through the front door (`reuse-window.md`, its fourth exit criterion, seen here on an install) |
| The pairing | The iPhone's Camera opened the code in the phone's default browser, which is not Safari, and the pairing page asked for Safari as the default: right for the browser's way, but a household that has the app is not told to scan in it. The app on the iPhone, a build from before 2026-12-17 with no Settings sheet, paired from the Home Screen's "Scan a code" |
| A photo (PH5) | In a new chat on the iPhone, a photo of a game's scoreboard on a screen, asked what it shows: the answer named the four players with their totals and the leader, begun within about a minute |

## ML4 and ML5: the downloaded app on the second Mac (2026-12-19)

Asked for by `docs/plans/mac-download.md`, section 11. The pinned image (`download/pin.tsv`), on no release yet, was served
to the second Mac by a local web server on the development Mac for a few minutes, and downloaded with Safari in a second
account, an administrator's, where Auster had never been installed. The owner's account on the same Mac was installing
Auster from `651ffd3` at the time. The owner at the Mac, with photos; no tool reached that account.

| What | Found |
|---|---|
| The first open, from the image's window (ML5) | macOS asked one question: "“Auster” is an app downloaded from the Internet. Are you sure you want to open it?", over "Safari downloaded this file today at [the time]. Apple checked it for malicious software and none was detected.", with Cancel and Open. Then Auster's own dialog, "Auster is not installed on this Mac yet.", with Not now and Install |
| The install from there | Install opened `Install Auster.command` in Terminal, which ran it with no prompt; `release`'s installer, v0.1.4, reached its first question. So an app opened from the image installs the same, and DL6 stands |
| The drag | To `/Applications`, with no password asked: both accounts on that Mac are administrators. A standard account is still not seen |
| The open from Applications | **No question from macOS:** it asked once in all, unlike 1launcher's, which asked again there. Auster's dialog again, beside the installer still waiting: a second open offers a second install. The install's lock (step 3) refuses a second run, and the guide is to say not to open Auster again meanwhile |
| The installer's window | Terminal's default, 80 by 24. Every line longer than 80 columns breaks mid-word ("de / vices'", "sa / ndbox"), the installer's own breaks for a wider window included, and the top of the list (the download, the memory) has scrolled out of sight; the question stays in sight at the bottom. The install from `651ffd3`, in a wider window, breaks its Download and Address lines mid-word too |
| Closing the window | Terminal asked whether to terminate the running process; the owner chose to, and the installer ended at its question |
| Not seen | The Memory line with another account's engine on the Mac (scrolled off); whether the command file carried a quarantine mark (Terminal ran it with no prompt, which is what a household meets); whether its folder is left after Terminal ends it; a standard account; a first open with the network off |

So section 4 stands: no mark asked about, no prompt. DL6 stands. The guide's reason for opening Auster from Applications
rather than from the image, a second question, did not happen here; it is rewritten with item 5. The list's breaks are the
installer's: what is done about them is the owner's decision.

## The engine steps aside (2026-12-15 and 16)

Asked for by [`docs/plans/give-way.md`](plans/give-way.md), section 8, which holds GM1's and GM2's figures. The script is
`scripts/give-way/gm3.sh`, with `hold.swift`, which sets GPU memory aside as a game does.

**GM3, 2026-12-16:** the built job under launchd by a name of its own, on a data root of clones, with the real engine and order 2
(Magistral Small) at 1 x 8,192; `main`'s front door in front of it; the household's engine stopped. The build needs 16,148 MiB
by the sum, the limit was set 8,000 above that, and nothing brought the whole above 25,700. Three runs.

| What | Found |
|---|---|
| What the engine holds | 15,625 to 15,925 MiB, 223 to 523 under the sum |
| A little under the line, an answer under way | The engine stays (23,943 and 24,017 of 24,148). In one run other programs grew meanwhile, the whole passed the line by 38, and it stepped aside, as it should |
| Over the line, an answer under way, with five seconds given to end | Gone after 2.2, 6.4, 6.3, 6.3 and 1.2 s: in three of the five it went on answering after SIGTERM, held its memory, and had to be killed |
| The same, with one second given | Gone after 3.3 (250 over), and 1.3, 2.3 and 2.2 s (1,500 over in one step) |
| The device | The answer is cut (an HTTP/2 stream error after 60 to 100 pieces). Then 503, type `no_room`, `Auster-Reason: no_room`, for `/health` and for a question, with the plan's words |
| The memory given back | `/health` gives 200 again after 62 to 66 s, with nothing typed |
| The line of a Mac whose build just fits | Not tried: such an engine starts when other programs hold 3,072 or less, and that morning they held 4,550 to 5,103 |

**A fault in the instrument, found before it was used:** the first `hold.swift` gave nothing back until it ended, so its bound
was none. It was tried once, at 1 GiB, beside the household's engine, with 52,296 of the limit's 53,084 MiB in use at the time.
Nothing failed, and it should not have been: since then it runs only with that engine stopped, and the script refuses otherwise.

**In ordinary use, 2026-12-17,** the installed engine (order 1) on the development Mac, read from its log: it stepped aside seven times between
10:10 and 13:56, each time while the iPhone and iPad app was being built and tried in Apple's simulator. The whole was 53,193 to 53,378 MiB at each,
over the line of 53,084 by 109 to 294. The first six times it came back by itself, after 4 to 44 minutes, 107 in all. Nothing on the Mac stopped or
slowed. So a game is not the only thing that passes the line, as GM2 had it: where ordinary programs already hold 5,000 to 6,000, some
1,500 more do.

**GM5, 2026-12-19,** the owner at the development Mac with their work saved, a game, and the iPad paired with this Mac; the installed engine
(order 1) as a household has it, with no guard but its own. A recorder took the whole once a second (numbers only), and the engine's log its
times.

| What | Found |
|---|---|
| Before the game, the engine running | 50,905 to 52,447 MiB in all |
| The game opens | Its process started at 12:57:34. macOS's memory pressure went to warning from 12:57:14 (its launcher) to 12:57:46. The whole reached 55,090 by the recorder, 55,848 by the engine's watcher |
| The engine steps aside | At 12:57:47, 13 s after the game started, at the watcher's first look over the line. Two seconds later the job said that other programs held 12,191 and that it starts at 6,022 or less |
| The game running | The whole at 11,672 to 12,949 for five minutes, so the game kept some 6,200 MiB: with the engine beside it the whole would have been over the line all along. The owner: "game was smooth" |
| The iPad, a question asked meanwhile | The engine's page showed the plan's words, under that page's own title, "Server Error". The question stayed in the conversation. The app's banner said "Auster is starting on your Mac": the iPad has a build from before `835f799`, whose banner says that the Mac is busy |
| The game closed | At 13:02:50 the whole fell from 12,427 to 6,569, and to 5,909 in five seconds |
| The engine back | It started at 13:07:50, 5 min after the game closed, with nobody typing anything; the iPad's next question was answered and the banner was gone |

**Why five minutes and not one, as in GM3:** after `no-room` the engine starts at two looks in a row, 60 s apart, that find other programs
at 6,022 or less, and on this Mac, with the game closed, they held 5,469 to 7,299 (under 6,022 in 171 of 272 seconds). Its looks found 5,682,
then more, then 6,348, then 5,571 and 5,951, and it started at the second of those. Ordinary programs here sit at the room the engine starts in,
which is what `give-way.md`, section 14, says of the second Mac; on 2026-12-17 the same made the waits 4 to 44 minutes.

## The engine's store of earlier conversations (GM6, 2026-12-16)

Asked for by [`docs/plans/give-way.md`](plans/give-way.md), section 8, before a Mac of 32 GB is installed. The script is
`scripts/give-way/gm6.sh`. The real engine, b12359, with order 2 and its vision part at 4 x 8,192, as that Mac would run it; on the
development Mac, the household's engine stopped three times for two to five minutes. Twelve made-up conversations of about 5,500
tokens, one after another, so four are open and eight are not; then back to the last, to the eighth and to the first. "Memory" is
the engine's footprint, which counts its part of the GPU's memory too: 6,277 MiB before the first question.

| The options | In the store | Memory at the most | Back to the eighth |
|---|---|---|---|
| `--cache-ram 8192`, the engine's own default | 9 conversations, 7,765 MiB | 15 GB | 1 token read, 0.04 s |
| 2,048 | 2, 1,718 MiB | 11 GB | 5,340 read, 6.1 s |
| 2,048 and `--no-cache-idle-slots` | 2, 1,709 MiB | 10 GB | 1 read, 0.03 s |
| 1,536 and `--no-cache-idle-slots` | 1, 855 MiB | 8,915 MiB | 5,340 read, 6.2 s |
| 1,408 and 1,200 | 1, 858 MiB | 7,963 MiB | 5,340 read, 6.4 and 6.3 s |

- **The limit holds, and the store must have room for two.** The engine's source says why: it stores the conversation it leaves
  before it takes the other one out, making room first, so a store of one throws out the very one that was asked for. One larger than
  the limit is never stored. A token of order 2 takes 160 KiB, so 2,048 MiB do for two conversations of some 6,500 tokens.
- **By its default the engine also stores a copy of each open conversation** at every new question, though that one keeps its
  place. A small store then holds nothing but copies, which is why 2,048 alone found nothing.
- **The engine's memory grew by more than the store holds,** by about 2 GB with the limit of 2,048. Not looked into; memory that
  was freed and not yet taken back by macOS would look the same.
- **Of the GPU's memory it holds less than its sum, after use too** (two more runs the same evening, `gm6.sh 2048 2048`): 19,686 and
  19,728 MiB before the first question, and 19,721 both times after fourteen, read as it went; C2's sum is 19,988. No photo was asked;
  its working buffer is in the sum. So a start asks for less room with this model (`give-way.md`, GW13).
- Six seconds are the development Mac's, an M5 Max. An M6 reads more slowly; how much is not measured.

**A mistake put right:** earlier that day 3,034 MB of "ordinary memory" in the household's engine were taken for this store. That
figure counts the engine's part of the GPU's memory, which is more than that by itself.

## Removals (section 4 asks for each)

- **Keys.**
  - Each test root's key was deleted as soon as it had signed.
  - Each run deleted its server key and the engine's test key when it ended: M5's two runs, M6's run, and the
    `--alias` check.
  - The run folders hold certificates, logs and summaries, and no key.
- **Launchd jobs.** `local.auster.test-m6` and `local.auster.test-m6-engine` were booted out, and on 2026-12-05
  `local.auster.test-p4-devices` and `local.auster.test-p4-engine` (`devices.sh stop`, which also deleted the run's
  server keys and the engine's key), then `local.auster.test-s11-engine` (`section-11.sh`, which deleted its key on
  exit), and on 2026-12-09 `local.auster.test-p4-m9-door` and `local.auster.test-p4-m9-engine`, in both runs (`m9.sh
  stop`, which deleted the test data root with its keys). None is loaded, and no test engine is running.
- **M9Mac,** the harness, was deleted with what its web view stored. Its two entries under Local Network in the Mac's
  System Settings are the owner's to remove, or to leave.
- **The app on the iPhone,** Auster test, was taken off by `m9.sh stop`, and its provisioning profile and build files
  deleted from the Mac. Developer Mode on the iPhone, the Apple account in Xcode and the development certificate Xcode
  made are the owner's to keep or remove.
- **Profiles and trust.** M5 and M6 trust the test root only in each client's own command. On 2026-12-05 the
  iPhone installed authority A's profile, with its Web Clip, and trusted its root fully. **Removed** by the owner the
  same day, as soon as it was asked for (the owner: "i removed the CA from my phone the first time you mentioned
  it"). Setting the default browser back is the owner's choice.
- **ML4's app** was moved from `/Applications` to the Trash by the owner, and its image ejected (2026-12-19); the local web
  server that served the image ran a few minutes and was stopped.
- **The scratch folder** stays until `auster pair`'s codes are fixed and tried with an iPhone, then is removed
  (`CLAUDE.md`).
