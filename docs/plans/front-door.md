# The front door, first part: pairing, encryption and accounts

> **🔧 As-built (2026-12-05):** built on the branch `front-door`; `main` was merged into it after v0.1.4, and it was
> merged into `main` on 2026-12-07 (owner: "Merge."), not yet released. **Exit criteria 3 and 4 met:** every section
> 15 test passes, each mutant seen red (`tests/run.sh --mutants`), the whole suite green; the release gate's questions
> 9 to 12 passed on a clean archive of the branch (on the tag at the release); `docs/api.md` written, and the test
> client (`tests/door-client.sh`) uses only what it says. Criteria 5 (the ease check, **the app's since 2026-12-09, and
> made with the App Store's app after v0.2.0 since 2026-12-17:** section 1), 6 (the guide, rewritten before
> the release and published after it) and 7 (the release) are to come. M9 was measured on 2026-12-09 (section 6a).
> **Found by it, and built the same day:** a narrow window or a line spacing above 1 broke the codes `auster pair` drew,
> so at the Mac they come in a window of their own, and as text only where they fit (section 7, "How both codes are
> shown"; `AU_WIN_JS`, `au_code_show` and `au_text_fit` in `common/auster`; T189, T190, T83e). Read back from the
> real screen, over a full-screen app too (`scripts/phase-4/codes.sh`). Still to see: a phone's camera on them
> (the app's first build).
> **Built:** the program in
> `door/` (Go 1.27.4, standard library only, with `door/door_test.go`); `common/frontdoor` and `common/frontdoor.src`
> from `tools/build-frontdoor`; the door job, `common/auster-door`; `auster pair`, `device rename|revoke`, `account
> add|remove` and `open` (`common/auster`); the engine on 127.0.0.1 alone behind it (`common/auster-engine`); the
> server check and the check job through it (`common/auster`, `common/auster-check`); the installer's step and the
> update's move for it (`common/driver.sh`); the release gate's questions 9 to 12 (`tools/release-gate`); the stub
> engine that listens (`tests/stub-engine.pl`) and the stub front door (`tests/stubs/frontdoor`); T170 to T188 (no
> T183 or T186) with their mutants; and the older tests rewritten for the front door. Commits `12ac644` to `f5c55b8`
> and those after it on the branch. **Deviations:** (1) LibreSSL 3.3.6 `genpkey` writes an EC key with explicit curve
> parameters, which Go refuses ("x509: invalid ECDSA parameters") and RFC 5480 forbids in certificates, so every
> `genpkey` adds `-pkeyopt ec_param_enc:named_curve` (FD13); (2) `go build` links as `a.out`, so the ad hoc
> signature's identifier is `a.out` whatever `-o` names, and the build stays reproducible; (3) the program takes
> `--recipe`, which the door job finds as the engine job does, to name the model in `/v1/models`; (4) a device paired
> on the loopback listener is recorded `reach loopback` and its credential is good there alone, narrowing section 7's
> acceptance: every server on 127.0.0.1 receives `auster-local` (RFC 6265, section 8.5), including another account's
> on the Mac and a sandboxed app's, neither of which can run `auster pair`; devices paired over HTTPS are `reach
> network`, and so is Auster's own probe since 2026-12-09 (the trial, section 13); (5) the HTTPS listener's connection cap holds before plain HTTP is sorted from TLS, so a connection that
> sends nothing still takes a slot (both from an automated security review of `12ac644`); (6) the proxy has its own
> transport, with no proxy and compression off, since Go's default asks the engine for gzip itself and undoes it out
> of sight, which T174 caught on `/props`; (7) `clipboard.js` stays in `AU_PROGRAMS`, unused, so that a rollback to
> v0.1.3's programs finds it, and a rollback to programs with no front door unloads the door job, deletes its file and
> its two programs, keeps `door/`, and says every device's old key works again; (8) `door/start` carries the trust
> step's address (`trust`) and the Mac's name (`name`) beside section 9a's fields, and is written mode 0600; (9)
> `auster pair` waits at most 30 minutes for a device (`AU_PAIR_LIMIT`; `AU_PAIR_SECS` for tests), since it keeps the
> display awake (since 2026-12-17 an install waits for Return before it starts that half hour: `mac-download.md`, section 8); (10) the check job's probe has a result of its own, `door`, for a front door that is down or a
> `door/probe` it cannot read; (11) the install and the move refuse a Mac with no local hostname, saying where to set
> it; (12) `tools/mint-id` gains the kinds `a` (account) and `d` (device); (13) the front door's commands refuse
> beside a record of a newer format (`au_door_ready`), `door/`'s records being among those `au_newer_records` reads;
> (14) `au_server_check` takes a second start time, for `door/start`, and `au_engine_stop` stops both jobs, the
> engine's first; (15) `door/engine.keys` has two lines, the front door's key and the check job's probe's; (16) a
> first install whose `tmutil` cannot leave `door/` out stops at that step, exit 5, with no key written, and the move
> stops before anything in use changes, exit 3 (`docs/plans/backup.md`, section 4, now names that exception); the
> install's stop comes after the question's yes and the download, and it stays there (owner, 2026-12-06: "Keep as
> built"): what was downloaded is kept, so pasting the line again goes on from there; (17) T148 failed on `main` too,
> on a line of section 7 about Add to Home Screen; the line now points at criterion 6; (18) `auster pair` refuses
> while the server is stopped, as `update` does, since the front door stops with the engine and its door/start is left
> saying serving (T87, mutant T87f); (19) `main` was merged in after v0.1.4 (2026-12-07): `auster remove` takes the
> line out of `~/.zshrc` and `~/.zprofile` beside the door's keys, and the update's questions show the front door's
> words, then the Terminal line; the front door's T85c and T85d are now T85f and T85g, since v0.1.4 released its own,
> and T162b names `au_terminal_lines` in the programs-only question, since the line it deleted by position became the
> front door's words; then the whole suite green (220 test files) and every mutant red (687). Verify against:
> `door/*.go`, `tools/build-frontdoor`, `tools/release-gate`, `common/auster-door`, `common/auster`
> (`au_server_check`, `au_engine_stop`, `au_door_ready`, `au_cmd_pair`), `common/auster-engine`,
> `common/auster-check`, `common/driver.sh` (`au_door_prepare`, `au_step11_door`, `AU_PROGRAMS`), `docs/api.md`,
> `tests/door-helpers.sh`, `tests/t17*.sh`, `tests/t18*.sh`.

> **Status: a draft, 2026-12-04; check-it'd 2026-12-04 — needs-rework (pass 1); reworked the same day; check-it'd
> 2026-12-04 — build-ready-with-fixes (pass 2), its fixes folded the same day; check-it'd 2026-12-04 —
> build-ready-with-fixes (pass 3, a fitted check of that fold), folded the same day. Section 4 measured 2026-12-05, as
> far as the owner took it, and its findings folded the same day; check-it'd 2026-12-05 — build-ready-with-fixes (pass
> 4, a fitted check of that fold), folded the same day; its two measurements by tool taken and folded the same day
> (exit criterion 2).** Phase 4 (`SPEC.md`: "Auster's own front door, first part: pairing in place of pasted keys,
> encryption on the home network, accounts with an admin"). Asked for by the owner on 2026-12-01 ("get to phase 4
> asap"); written on 2026-12-04, while phase 3 waits for its context range. **FD3 decided the same day (owner): "let's
> build now with CA step and plan for app in the near term"** (section 6), so the front door is built next, ahead of
> phase 3's build, whose one answer the front door needed (BD14) is already decided (CD1). The first check found that
> the trust step could not pass the ease check as written, that the pairing link was not safe, and that the move,
> rollback, records, release and tests needed design; **the owner restated the ease check (R1, answer (a),
> 2026-12-04)**, and the rework folds the rest into the sections below (Review corrections, at the foot, keeps each
> pass's findings). The owner accepted section 14's recommendations the same day ("Accept all"); nothing is built
> before section 4 has been measured (section 16, criterion 1). Its last gate is the ease check (section 1). Code is
> cited by function name as it stands at `8d2684b` (`main`; only documents changed after `d715993`, v0.1.3). Its tests
> are numbered at the build. Facts measured for this draft are dated; the rest are marked as still to measure, and
> section 4 measures them first.
## 1. Why

**Adding a device to v0.1 takes about ten actions and has two traps** (`docs/phase-2.md`, section 16): a command in
Terminal, the Camera's round button rather than its banner (whose only offer, Search, sends the key to a search
engine), Copy, an address and port typed into a browser, the key pasted into the chat page's settings. A changed key
leaves the page with nowhere in sight to put the new one. The owner's verdict on the night: too confusing and
tedious to hand to anyone without the owner there, so no tester comes before the front door (`SPEC.md`). **The
target: a device added by scanning, with nothing typed and no trap.**

**Nothing on the home network is encrypted.** The engine answers on `http://` at the Mac's address
(`common/auster-engine`, its `--host "127.0.0.1,$ADDR"` line), so each request carries its device's key and the
conversation in the clear, readable by anyone on the same Wi-Fi who sets out to. An office would require encryption
(`SPEC.md`, small businesses), and v0.1.2's `auster network --any` already warns of exactly this.

**v0.1 knows devices, not people.** A key belongs to a device (`keys/<id>` with its name in `keys/<id>.name`,
`au_key_mint`). Memory, per-person limits and usage figures all need to know who is asking
(`docs/plans/local-layer.md`, "The base: Auster in the request path", and LD2). An office needs a person removed in
one step, every device of theirs with them.

**Revoking cuts answers.** The engine reads its key file only when it starts, so `auster key revoke` restarts it
(`au_cmd_key_revoke`): 3.9 s on the development Mac, cutting any answer in progress (`docs/phase-2.md`, sections 15
and 16).

**The check that decides (owner, 2026-12-04):** "We need to keep progress going on the server, but we need to
remember the goal is to make this easy for users. If we fail the last check, the project will not be adopted and
will just be wasted tokens." So the front door is not released on its tests alone. Its last gate is **the ease
check** (section 16, criterion 5), done by someone in the owner's household other than the owner, from what the
screens say alone, every action and warning counted. **Restated after the first check (owner, 2026-12-04, R1 (a)):**
iOS's own steps to install a profile and trust it are about fifteen actions and five warnings (Apple's support
articles 102390 and 102400), so under way A no device's first time can come in under v0.1's ten. Under A the check
therefore measures what Auster controls: Auster asks for nothing beyond its two scans and the profile, every iOS
screen is shown beforehand with its words, nothing leads to a dead end, and nobody needs help. **The full bar, a
device's first time in fewer than ten actions with nothing typed and no trap, is the app's** (section 6a), and no
one but the owner adds a device by way A alone before the app has passed it. A's first time costs about twice
v0.1's; every later pairing of that device costs a few actions. A fail is not released; its cause is written down
and the plan reworked.

**Moved to the app (owner, 2026-12-09).** Asked to run the check on a child's iPad, the owner: "do we really need this
though if we are going to a dedicated app from the app store? i feel like this could be a rabbit hole", then "Yes, go to
the app". Under way A it would have held the release for a way in that only the owner uses before the app, over steps of
iOS's own that Auster cannot shorten. So the ease check is the app's alone, at its full bar; **v0.2.0 is held until the
app passes it** (changed 2026-12-17: it is made with the App Store's app, after v0.2.0, and no other household is invited before it
passes; `phone-app.md`, section 12, criterion 5), since v0.2.0 without the app makes adding a phone harder than v0.1 does; the app is built against the
development Mac, which has the front door already (section 13, "The trial"); and way A stays for devices that cannot run
the app.

## 2. What it is

A program of Auster's own, the front door, stands between the household's devices and the engine:

```
iPhone, iPad, a browser,                      the Mac
another client
     |  HTTPS at <name>.local, the HTTPS port   +----------------------+  HTTP, 127.0.0.1,    +---------------+
     +----------------------------------------> |  the front door      |  the engine's port   |  llama-server |
     |  HTTP at the old port: the trust page    |  pairing, accounts,  | -------------------> |  (one recipe) |
     +----------------------------------------> |  credentials, TLS    |  the engine's key    +---------------+
the Mac's own browser                           +----------------------+
     |  HTTP at 127.0.0.1, the old port                  ^
     +---------------------------------------------------+
```

- **The engine listens on `127.0.0.1` only,** on a port of its own. Its key file holds the front door's key and
  Auster's own probe key; no device ever holds an engine key again.
- **The front door has three listeners:** HTTPS on the network, at a port of its own, where section 9's rule allows;
  the trust page over plain HTTP at the port households used until now, which serves the trust step and nothing of
  the API; and plain HTTP at `127.0.0.1`, the same old port, for the Mac's own browser, whose address and
  conversations therefore stay where they are.
- **A device holds a credential of its own,** given by pairing, which the front door checks on every request and
  replaces with the engine's key before passing the request on. Revoking a credential takes effect at the next
  request, with no restart, and ends that device's answer in progress.
- **Each credential belongs to an account** (a person, or the household, made at install), and the front door routes
  by the recipe an account may use: one recipe in phase 4, several later (phase 3's CD1).
- **The chat page is the engine's own,** passed through unchanged; the front door passes only the paths the page and
  the API use (section 11). Until phase 7 a household's client is a browser (`SPEC.md`), and the thin app of section
  6a comes right after phase 4.

## 3. What phase 4 does, and what it leaves

**Does:** the front door program, built in this repo and delivered with Auster's own programs (section 13a); TLS
with a certificate the household's devices trust (section 6); pairing by a trust code and a pairing code (section
7); accounts, devices and an admin (section 8); its records (section 9a); the engine moved behind it; a written
interface and a test client that uses it (section 11); the move of an installed v0.1 Mac (section 13).

**Leaves:** limits for each person, MLX builds and the escalation hook (phase 5, the second part); memory and usage
figures (after the front door, `docs/plans/local-layer.md`); reaching the Mac from outside the home; a web page for
the admin; the app (section 6a, its own plan) and the other clients (phase 7); several Austers on one network
(unscheduled).

## 4. Measured first, by hand

Phase 1 measured by hand before phase 2 built (`docs/phase-1.md`). This plan does the same, in `docs/phase-4.md`,
because its biggest choices rest on how iOS, Safari and macOS behave, which is theirs to change and is not settled by
reading. Each run is on the development Mac and the owner's own devices, with nothing of the installed Auster changed:
a scratch folder under `~/Library/Developer/Auster/`, excluded from Time Machine, test ports, and test authorities
that are name-constrained, whose keys are deleted afterwards and whose profiles are removed from every device
afterwards; `docs/phase-4.md` records each removal. **Measured 2026-12-05, and stopped there:** after the session with
the iPhone, the owner: "continue along the same dev path but just not get sidetracked on browser rabbit holes. keep
the eye on the prize so to speak". M1 in the browsers, the rest of M2 to M4, M7 and M8 are not pursued; M9, the app's,
was measured on 2026-12-09. The findings are in `docs/phase-4.md`; what they change here is folded into the sections
they touch, and listed under "Section 4's findings folded (2026-12-05)" below.

| | What | Why it decides something |
|---|---|---|
| M1 | An authority made with the shipped `openssl` (LibreSSL 3.3.6): a root that signs one name-constrained intermediate, the root's key then deleted, and a server certificate under it for the Mac's `.local` name; checked in Safari on iOS and macOS, Chrome, Firefox and Android's Chrome if at hand, with a certificate for a name outside the constraint, which each must refuse, and against a root carrying the constraint itself | FD13: that every verifier honors the intermediate's constraint. Already measured on macOS (2026-12-04, `security verify-cert` with the authority as its only anchor): the constraint honored, a certificate with one name outside it refused for all its names, 825 days accepted and 826 refused; a certificate for a public address accepted while the constraint only permitted DNS `local`, and refused once every IPv4 and IPv6 address was excluded (LibreSSL's own `verify` refused it either way, so the suite reads the constraint's text); and certificates LibreSSL signed without `-sha256` refused (`CSSMERR_CSP_ALGID_MISMATCH`): with an EC key its `x509 -req` signs with SHA-1 unless told otherwise (measured again 2026-12-04; `req -x509` used SHA-256, and RSA keys SHA-256 either way) |
| M2 | That authority's profile on an iPhone and an iPad, from the trust page and by AirDrop from the Mac (to a contact, to someone who is not, under Everyone for 10 Minutes and, from iOS 26.2, with the code typed at the Mac, and to the same Apple Account; opened by `auster pair` from Terminal, and what happens over SSH, where no window can open), then turned on for full trust: every tap and every screen's words, with the iOS version; Stolen Device Protection on, at home and away from a familiar place; Chrome as the default browser; a Web Clip payload in the profile; whether the trust page notices trust without a reload; two timed runs | Section 7's trust step and FD14: its words and pictures, the trust step's time (the pairing code's life is M4's), and whether AirDrop takes a profile in no more actions than the download |
| M3 | Safari, then Chrome, at `https://<name>.local:<port>/`: trusted with no warning; the `__Host-` cookie kept and sent, and renewed; Safari on the Mac at `http://127.0.0.1:<port>/` with a cookie without `Secure`; a Home Screen web app, and whether it shares Safari's cookie; a Private Browsing tab; whether a certificate warning clicked through earlier makes `/trusted` answer with no profile installed; the chat page's own storage working, and whether Safari deletes it after seven days of use without a visit (a rule of Safari's that, if it applies, reaches v0.1's conversations today) | FD5: the credential's form in a browser; what the guide must say about conversations |
| M4 | The Camera reading a code that holds an `http://` link to the Mac's address and one that holds an `https://` link to its `.local` name: which it offers to open, and in what; the full-length codes drawn in Terminal, read by the iPad; the trust page under Safari's HTTPS-first try and with its Not Secure Connection Warning on; the time from trust to the second scan, timed twice | Section 7's two scans and the pairing code's life; FD4 |
| M5 | `llama-server` `b12359` with `--ssl-key-file` and `--ssl-cert-file`, which its `--help` lists and whose files link BoringSSL (read 2026-12-04): whether it serves TLS | Whether TLS could ever sit in the engine instead |
| M6 | A 50-line front door prototype in Go, under launchd: a streamed answer passed through as the engine writes it; the paths the engine's chat page calls, listed for section 11's allowlist; whether macOS's firewall, when on, asks about the program when it listens, and again after it is rebuilt | FD1, FD2, section 11, and the one behavior a proxy most often gets wrong |
| M7 | A Mac and an Android phone, if at hand, through M2 to M4: whether the `.local` name resolves, whether Android's Chrome warns on the plain-HTTP trust page; and Android's own steps for `/auster.crt` (Settings, Security, a CA certificate), counted | FD4 and FD13 on devices other than Apple's; whether v0.2.0's guide offers Android a way or says it waits |
| M8 | The Shortcuts app on the iPhone sending a chat request with a test device's credential, revoked afterwards | An app-like client on iOS without building an app |
| M9 | A throwaway app on the owner's iPhone, built in Xcode: it reads the codes, accepts the front door's certificate by the fingerprint they carry and no other, loads the chat page in a web view and streams an answer; every prompt counted | Section 6a: whether an app does away with the trust step, on the iOS of the day |

## 5. The program (FD1, FD2)

**It is a program of Auster's own.** Bash cannot serve TLS (`SPEC.md`). macOS does ship a web server, Apache
(`/usr/sbin/httpd`, 2.4.67 on the development Mac, read 2026-12-04), which can serve TLS and pass requests on; but
pairing, accounts and the check of every credential would then be scripts run by Apache, written in bash, on the one
surface that faces the network, and Apple has taken runtimes out of macOS before, so a part Auster leaned on could
go in a macOS update. So the front door is compiled: one file, built in this repo and delivered with Auster's own
programs (section 13a), run by a job of its own like the engine.

**FD1, the language. Decided (owner, 2026-12-04): Go, with its standard library only.** An HTTPS server, a reverse
proxy that streams, TLS and a strong random source are all in Go's standard library (`net/http`,
`net/http/httputil`, `crypto/tls`, `crypto/rand`), so no third party's code runs in the one program that faces the
network, and there is nothing to vet beyond the toolchain. Go's reverse proxy flushes a streamed answer at every
write (its `flushInterval` returns -1 for `text/event-stream`, read in Go's source 2026-12-04). Go builds are
reproducible without cgo ("as simple as compiling with `CGO_ENABLED=0 go build -trimpath`", go.dev/blog/rebuild), so
the release gate builds the tag again and compares, and anyone can. It builds for Windows and Linux too, which
`SPEC.md` keeps in view. The alternative is Swift: Apple's own language, with the Keychain at hand and MLX's Swift
API for the "engine inside one native app" of the long run (`SPEC.md`, fewest parts); but Swift has no HTTP server
of its own, so the front door would rest on SwiftNIO, a package the project would pin and vet, or on HTTP parsed by
hand over Network.framework's listener, and its builds are harder to make byte for byte the same. Go is on the
development Mac only, never the household's (section 13a).

**FD2, signing. Decided (owner, 2026-12-04): none beyond what the linker gives, for now.** `SPEC.md` assumed the
front door needs the owner's Apple Developer account. It does not need it to run: the engine Auster installs today
(`b12359`, in the data root's `engines/`) is signed only ad hoc by its linker (`codesign -dv`: `Signature=adhoc`,
`flags=0x20002(adhoc,linker-signed)`), carries no quarantine attribute because `curl` fetched it, and runs under
launchd every day (read 2026-12-04). Go's linker signs darwin/arm64 binaries with the same flags (`adhoc |
linkerSigned`, read in Go's source, `cmd/internal/codesign`), and the front door reaches the Mac inside the tree
that `curl` fetches, so it carries no quarantine either. What a Developer ID signature would add is a name on the
program; the tag and a reproducible build already say where it came from. **The front door makes no outgoing
connection on the local network** (no Bonjour and no `.local` lookups of its own; since 2026-12-16 its address is announced by
macOS's own `dns-sd`, run as its child, for which macOS asked nothing: [`own-address.md`](own-address.md), OM9): macOS asks a
launch agent's permission for those (Apple's TN3179: "The exception for launchd daemons doesn't apply to launchd agents"), and an
ad hoc identity is tracked unreliably; listening and answering need no permission. **Measured (M6):** the
prototype started under launchd with the linker's signature alone (2026-12-04), and macOS's firewall, turned on
for the test by the owner, asked nothing when the test front door started on the home address or after it was
rebuilt, a new binary under the same job, and an iPhone reached it throughout (2026-12-05; `docs/phase-4.md`, M6;
the script did not read the firewall's state). So FD2 holds. Signing and notarizing come with the app.

## 6. Encryption: how a device comes to trust the Mac (FD3, FD4, FD13)

A browser encrypts only to a certificate it trusts, and an iPhone trusts nothing a Mac makes up until a person says
so (`SPEC.md`). That holds for a browser. An app is different: it can be told which certificate to accept. Four
ways:

| | Way | What the household does | What it costs |
|---|---|---|---|
| A | **The Mac's own certificate authority,** made at install, its reach bounded by a name constraint (FD13). It signs the front door's certificate | Once a device: a profile installed, then trusted in Settings, in Safari only: about fifteen actions of iOS's own, and eleven minutes the one time it was measured, a detour through another browser included (M2, iOS 27.2, 2026-12-05; `docs/phase-4.md`) | Steps in Settings with warnings meant to frighten, once a device ("Kludge city", the owner, during it); a device whose default browser is not Safari takes the step in Safari and opens its pairing code in the other browser (section 7); a profile that someone on the network could swap during the trust step (section 7, FD14) |
| B | **A publicly trusted certificate** for a name per Mac under a domain of the project's, with DNS answering that name with the Mac's private address, as some media servers do | Nothing: browsers trust it | The project runs a DNS and certificate service that every household's Mac depends on to renew; every Mac's name is published in the public certificate logs; the Mac talks to the project's service, against principle 1 of the local layer; routers that block private addresses in public DNS break it |
| D | **An Auster app on the device accepts the front door's certificate by the fingerprint its codes carry,** and shows the chat page in a web view that trusts that key alone. No authority, nothing in Settings. An app's web view can be handed such a certificate by its navigation delegate (Apple's documentation for `webView(_:didReceive:completionHandler:)`; measured on an iPhone, M9) | The app installed once, then the scans | The Apple Developer Program and Apple's review for anything beyond the owner's own devices. A device without the app still needs A |
| C | **No browser encryption in phase 4:** pairing over plain HTTP, TLS only for clients that pin the Mac's certificate | Nothing beyond pairing | The household's conversations stay readable on the network |

**Decided (owner, 2026-12-04): A now, D in the near term.** In a browser there is no way round A's step but B, which
breaks "nothing leaves the Mac" and makes every household depend on a service the project must keep running, and C
leaves the conversations readable. D is the clean one, and what A stands in for: phase 4 builds A, and the app comes
next (section 6a), on the same codes, so that it replaces the step without a change to the server. An App Clip,
which opens from a code with nothing installed, is closed to this: "App Clips can't perform local network
operations" (TN3179).

**FD13, the authority's reach. Decided (owner, 2026-12-04): an intermediate constrained to `.local` names, under a
root whose key is deleted.** At install, in a folder made by `mktemp` inside `door/`'s temporary folder, which is
already left out of Time Machine (section 13, step 1), and deleted on any exit, Auster makes a root and has it sign
one intermediate, then deletes the root's key. The intermediate carries the constraint (critical: permitted DNS
`local`, every IPv4 and IPv6 address excluded; path length 0; `serverAuth` alone), in OpenSSL's words
`nameConstraints=critical,permitted;DNS:local,excluded;IP:0.0.0.0/0.0.0.0,excluded;IP:0:0:0:0:0:0:0:0/0:0:0:0:0:0:0:0`,
and signs the front door's certificate; every key is EC P-256 (`genpkey -algorithm EC -pkeyopt
ec_paramgen_curve:P-256`), and every signing command passes `-sha256`, without which LibreSSL's `x509 -req` signs
with SHA-1. So no key that exists can sign for any name outside `.local`, nor for any address, and a verifier that
ignores a root's own constraints, as RFC 6818 allows, still meets the intermediate's, which every verifier honors
(M1 checks each). The intermediate's key and the certificate's key are 0600 in the front door's folder, which Time
Machine leaves out (section 9a). **No address is permitted:** the lasting origin is the `.local` name (FD4), so the
certificate needs no address, and the authority cannot vouch for a router's page, a printer, or a company's address
over a VPN. A constraint that only permits DNS names leaves addresses free (RFC 5280 constrains only the forms it
names), and macOS accepted a certificate for a public address under it until every address was excluded (section 4,
M1). Android has resolved `.local` names since November 2021, though not over a VPN (AOSP's DNS resolver). The
iPhone reached the `.local` name (M4, 2026-12-05); M7 was not pursued. If a device is found that cannot reach it,
the fallback is the recorded home subnet alone (BD9), not every private range; that costs a new authority, and the
trust step again on every device, when the household changes router. A Mac restored from a backup has no authority
and makes a new one, and every device takes the trust step again, as the rewritten guide is to tell (section 16,
criterion 6).

**FD4, the certificate's names.** The front door's certificate names Auster's own `.local` address alone
(`subjectAltName=DNS:<name>.local`; the Mac's network name until 2026-12-16, which changed whenever the Mac was renamed:
[`own-address.md`](own-address.md), OA1), for `serverAuth`, with a lifetime of 397 days, inside Apple's limit of 825 for
a certificate under an authority a person added (Apple's support article 103769; measured on macOS, section 4, M1);
`server.crt` holds it followed by the intermediate, since iOS fetches no missing intermediate of a private
authority; its key stays the same across renewals, so the fingerprint an app keeps is not broken (section 6a). The
door job makes a new certificate at its start when `door/name` holds another name or 30 days remain (section 9).

## 6a. The app, next (near term, its own plan)

**What it is:** a thin app for iPhone and iPad, and nothing more than it needs: it reads Auster's codes, keeps the
credential and the fingerprint of the front door's key (where, is its own plan's PD3), and shows the engine's chat page in a
web view that trusts that one key (way D). No authority, nothing in Settings, no warning. Pages loaded in a web view
need no Local Network permission ("Traffic originating from WKWebView ... doesn't require local network access",
TN3179), and iOS 27.2.1 did not ask for it, though macOS 27.2 did (M9, `docs/phase-4.md`); the app asks for it only if
its own code reaches the Mac, and it sets `NSAllowsLocalNetworking`, which iOS 17 and later need to reach an address.
A device without the app (Android, a guest's laptop) keeps A's step.

**Its exit criterion is the ease check's full bar:** a device's first time, the app's install and its permissions
included, in fewer than v0.1's ten actions, with nothing typed and no trap, by someone other than the owner from the
screens alone. Until it passes, no one but the owner adds a device by way A alone (section 1).

**Measured (M9, 2026-12-09, iOS 27.2.1, `docs/phase-4.md`):** a throwaway app on the owner's iPhone went from the
first code to the chat page in 1.7 s, the second scan included, with no profile and nothing in Settings; iOS asked one
question, for the camera. It streamed an answer, opened again still paired, and refused another key. The server needed
no change.

**When:** now, in its own plan, [`phone-app.md`](phone-app.md), and before phase 4 is released: v0.2.0 waits for it (owner,
2026-12-09, section 1; until then it was to follow the release). Ahead of phase 7's clients, on the owner's word of
2026-12-04; the launcher window, auster.chat and the rest stay in phase 7.

**What phase 4 does for it now,** so that the app needs no change to the server:
- both codes carry the fingerprint of the front door's key (section 7), which a browser ignores and the app keeps;
- the trust page's `/trusted` request, which the page makes inside the app's web view over TLS the app pins, so the Mac
  moves on to the pairing code at once;
- the credential works as a bearer token (section 11), and `docs/api.md` says everything the app uses;
- a renewed certificate keeps the front door's key;
- M9 ran during phase 4, so the app's plan starts from a measurement.

**What it needs that phase 4 does not:** the Apple Developer Program for anything beyond the owner's own devices,
and Apple's review; a privacy statement for the App Store; its own update path. While Auster is a beta, people
the owner knows get it on registered devices, not through TestFlight (owner, 2026-12-09; `phone-app.md`, section 10), and
the App Store follows with a finished app ("Demos, betas, and trial versions of your app don't belong on the App
Store", Apple's guideline 2.2, read 2026-12-04).

## 7. Pairing: a trust code, then a pairing code (FD5, FD14)

**No secret travels on the network where a plain-HTTP page can read it.** A page that comes over plain HTTP can be
replaced by anyone on the network, along with its script, and a fragment is readable by the page's script. And an
`https://` link opened by a device that does not yet trust the Mac meets Safari's certificate warning, whose "visit
this website" leads somewhere wrong. So pairing is two codes, shown one after the other on the Mac's screen:

- **At the Mac,** the admin runs `auster pair` (FD7). It keeps the display awake while it runs (`caffeinate -d -w`
  on its own process: a display that sleeps and locks during the trust step would send the person back for the
  owner's password), says to keep the window open until the device has paired, makes its session's record (section
  9a) and shows **the trust code**, a link with no secret in it: `http://<address>:<old
  port>/start#<session>.<fingerprint>`. The session is 64 random bits, 11 base64url characters, naming this run of
  `auster pair`; the fingerprint is the base64url sha256 of the front door's public key, for the app. The address,
  not the name, so that a device reaches the page before anything else works. `auster pair` takes no lock, so two
  can run at once.
  **How both codes are shown** (owner, 2026-12-09: "Sure. Ok to fix now", to a picture in a window at the Mac and, over
  SSH, text that warns when the window is too narrow; "And the line count check?", so its height too). Drawn only as
  text, they could not be scanned in M9's session (`docs/phase-4.md`): a window narrower than the code wrapped it, and a
  Terminal profile with a line spacing of 1.2 put a white bar between its rows.
  - **At the Mac, in a window of Auster's own.** Unless the command came over SSH (`au_ssh`), `auster pair` starts one
    program, `AU_WIN_JS` under `osascript -l JavaScript`, which shows the words, the code as a picture (eight points a
    module, fewer, but never under four, where the screen is too short for the window) and the link as text. It is
    titled Auster, floats above other windows, on every Space and over a full-screen app, has a close button, and does
    not take the keyboard from Terminal, so Control-C still ends the run. The pairing code, and each one that replaces
    it, comes in the same window. Terminal says, once the first code is on the screen: "The code is in a window of its
    own on this Mac's screen. Keep both windows open until the device has paired."
  - **What passes between them.** Each code's words and link go through a pipe, never the program's arguments, its source
    or a file: a FIFO in a folder of `au_tmp`'s, opened by `auster pair` **for reading and writing both** and its name
    deleted at once, before the program starts with it as its standard input. Opened for writing alone, a code sent
    after the program had ended killed bash without a word (exit 141) or, with SIGPIPE ignored, came out on standard
    output with the next line printed (both measured 2026-12-09); opened for both, neither happens. The program writes
    the line `up` to a file in the same folder, which holds nothing else, once a code is on the screen; its standard
    error goes to `/dev/null`.
  - **It closes** once the device has paired, when `auster pair` gives up, and on any exit (`au_qr_leave`, in the EXIT
    trap of `common/auster`; the install and the update run `auster pair` as a program of its own, so theirs have no
    window to close). It also looks twice a second whether the process that started it is still its parent, and ends if
    not, so that a killed `auster pair` leaves no code on the screen; so `auster pair`'s own shell starts it, never a
    subshell. (The end of the pipe's input cannot be used for this: `NSFileHandle` never reported it, measured
    2026-12-09.) **Once a code has been on the screen, the program's end is the window closed by hand,** whatever ended
    it, and ends the pairing as a closed Terminal window does: "The window with the code was closed, so its codes no
    longer work. `auster pair` starts again.", exit 1, its session and code deleted.
  - **As text** over SSH, and at the Mac when the window's program ends before its first `up` or has not answered within
    10 seconds (it is then ended), on the terminal's alternate screen as before, with two changes. **Each character is
    the lower half block,** its background the upper module's colour and its own colour the lower's: Terminal puts the
    space a line spacing adds above the character and paints it with the background, so the upper module grows and no
    bar appears. (Measured 2026-12-09 in a Terminal window with a line spacing of 1.2, from a picture of the window, with
    Core Image's reader and Vision's: the old drawing unread by both, the upper half block unread by both, the lower
    read by both.) **And the window must hold it all:** `stty size`, read from the screen the code is drawn on
    (`AU_SCREEN`, or `/dev/tty`) and never from standard input, gives its columns and lines, and the words, the code and
    the link, each line wrapped at that width, must fit, with a line for the cursor. When they do not, no code is drawn,
    and the screen says: "This window is too small for the code. It has <c> columns and <l> lines; <C> columns and <L>
    lines are enough." and "Make the window larger, or its text smaller, and the code appears by itself."; over SSH also
    "At the Mac itself, `auster pair` shows the code in a window of its own." C is the window's own width, or the code's
    where that is larger, and L the lines needed at C columns. The size is read again at each half second, and a change
    draws the screen anew. Terminal's own 80 by 24 is too small for either code. Where no size can be read, the code is
    drawn.
- **On the device,** the Camera's banner opens the trust page (M4). Its script makes two probes, each an image,
  which needs no CORS and fails silently: `http://<name>.local:<old port>/ping`, which says whether the device finds
  the Mac by its name, and `https://<name>.local:<https port>/trusted?s=<session>&n=<counter>`, which reaches the
  front door only if the device trusts the Mac; `/trusted` answers a 1×1 image with `Cache-Control: no-store` and
  marks the session trusted. The page reads the session from `location.hash` at every probe, and probes at once on
  `hashchange`: a second trust code opened in a tab already on the page changes only the fragment, and Safari does
  not reload it (measured, M4: the Mac waited until the page was reloaded by hand); whether Safari fires
  `hashchange` then is not measured, so the read at every probe is what is relied on. While it waits, the page says
  that it is checking and when it last did, so that a reload that changes nothing does not look like nothing (M4).
  The page's script is a file of its own, `door/trust.js`, and the pairing page's is `door/pair.js`; the program
  embeds each (Go's `embed`) and puts it in its page as it is, so that section 15 can run the same file. Then:
  - **Trusted:** the page says to scan the new code on the Mac's screen, and beside it a link to the chat page,
    worded for a device already paired (the page cannot tell: the probe is cross-site, and the `Lax` cookie is not
    sent on it).
  - **Not trusted:** the page walks the trust step: one sentence on what comes and why; each iOS screen with its
    words and a picture, before it appears, as M2 recorded them on iOS 27.2 (`docs/phase-4.md`): the first names the
    page's host, the Mac's bare address, and the page's picture shows it so; the profile; after iOS's Close, "Open
    Settings now: the profile waits 8 minutes"; the full-trust switch, under General, About, Certificate Trust
    Settings, which is not where the profile was installed (M2: the owner looked under VPN & Device Management
    first); noticing trust by itself when the person comes back (on `visibilitychange` and every few seconds; Safari
    also reloaded the page itself on the way back, M2); "get it again" if the profile was deleted; and for Android
    and computers, the certificate as a file (`/auster.crt`) with their own steps, or word that such devices wait for
    a later release (M7 was not pursued; the owner's choice, below).
  - **A browser on iOS that is not Safari,** told by its user agent (one that names itself as another, `CriOS`,
    `FxiOS`, `EdgiOS` and the like): the step cannot be taken there (M2: Firefox Focus showed the profile as text,
    and the certificate alone as "Frame load interrupted"), and the Camera opens both codes in the default browser,
    so the device would pair in a browser that may not keep it (M3: Focus forgot the credential when closed). The
    page says that this device needs Safari as its default browser, or the Auster app once there is one (section
    6a), and walks nothing. A browser that passes as Safari gets Safari's steps. (Focus's user agent carried `FxiOS`,
    M2.) The pairing page does the same: in a browser that names itself as another it posts nothing, so the code is
    not spent there, and says the same words; once Safari is the default, the code on the Mac's screen still works.
  - **The name not found:** "This device can't find the Mac by its name. If a VPN app is on, turn it off while at
    home." (Android does not resolve `.local` names over a VPN.)
  - **No session,** as from an old bookmark or icon (section 13): to a device that trusts the Mac, a button to the
    chat page and word to replace the old bookmark; to any other, "Ask whoever runs the Mac to run `auster pair`."
  - **In a Home Screen web app** (`navigator.standalone`), which keeps its cookies apart from Safari's: "This icon
    can't use Auster. Delete it, and ask whoever runs the Mac to run `auster pair`." The guide rewritten for v0.2.0
    (section 16, criterion 6, which adds its obligations to T148) does not suggest Add to Home Screen. Until 2026-12-10
    the profile carried a Web Clip to the chat page; that its page shares Safari's cookie was never measured, and
    nothing will measure it, so it was taken out (section 16, criterion 5).
- **When the session is marked trusted,** `auster pair` swaps the trust code for **the pairing code**,
  `https://<name>.local:<https port>/pair#<code>.<fingerprint>`, with beside it: "Scan this with the device whose
  page asked for it. If it shows a warning about the connection, tap Go Back." The code is 128 random bits (as
  v0.1's keys: `au_key_new`, `openssl rand -hex 16`), made only now, kept on the Mac only as its hash, and travels
  only in this `https://` link, after `#`, so it is never in a request line, a log or a `Referer`. The pairing
  page's script reads it, clears it from the address (`history.replaceState`), and posts it to `POST /pair` as JSON.
  The front door takes the code by renaming its record (section 9a), so that exactly one device can; makes the
  device's credential and its label; sets the cookie (FD5); and the page goes to the chat page with
  `location.replace('/')`. Nothing is typed.
- **The pairing code's life is five minutes,** set from M4's timed second scan, since it is drawn only once the
  device trusts the Mac: from the code on screen to the device paired took 57 s and 103 s (2026-12-05), and five
  minutes is about three times the slower. While `auster pair` runs, a code that expires is replaced on screen by a
  fresh one, and every code dies when `auster pair` exits (Control-C, a closed window, a dropped SSH session). A
  code used a second time gets its own words on the device ("This code was already used by another device. Tell
  whoever runs the Mac.") and in `auster pair`, which names the device that took it and how to revoke it. A wrong
  code gets the words of an unknown one.
- **A browser that already holds a good credential and posts a code:** when the code is for the same account, no
  device is made, the code dies unused, and the page goes to the chat page; when it is for another account, the
  first `POST /pair` takes nothing and says so, the page asks, and a second, with `replace: true`, takes the code,
  replaces the cookie and deletes the old device's record in the same step, so that no device is left behind.
- **The Mac's screen then says which device paired,** by its label (section 8), and `auster pair` ends by itself,
  with no key to press.
- **The Mac's own browser** needs no scan. `auster open` (and the Auster app) make a code for the household account,
  good for one use and a minute, and open `http://127.0.0.1:<old port>/pair#<code>`, the front door's loopback
  listener, at the address they open today, the code never in a path, a query or a log. A browser with a good cookie
  goes straight on, by the rule above, and the code dies unused. The Mac's own conversations stay where they are.

**FD5, the credential in a browser. Decided (owner, 2026-12-04): a cookie,** named `__Host-auster`, `Secure`,
`HttpOnly`, `SameSite=Lax`, `Path=/`, with a `Max-Age` of 400 days, set again on a request that carries it when the
program writes that device's `door/seen` (section 9a), which it does when the file's modification time is an hour
old or more, so that a device in use never loses it,
and a revoked one is refused at once by the check of every request: browsers cap a cookie at 400 days (RFC 6265bis;
Chrome since version 104), and one with no expiry is dropped when the browser closes. (Set again on every use, it was
sent 104 times in three minutes, once on every request the page makes: M3, 2026-12-05. Safari kept it through being
closed and reopened.) `Lax`, not `Strict`: a `Strict`
cookie is not sent on a navigation from another site, such as the trust page or a link in Messages, so a paired
device would meet a refusal on its first load; what keeps other sites out is section 12's `Origin` rule, which every
request that changes anything must pass. It holds a 256-bit credential. The chat page never sees it, so the page's
own key setting stays empty, and the code the model writes and the page runs in its sandbox (`docs/phase-2.md`,
section 16) cannot read it. A request for the chat page with no good credential gets a page of Auster's own, never
the engine's: "This device isn't paired with this Mac. Ask whoever runs the Mac to run `auster pair`." On the
loopback listener, where `auster pair` would draw a code the Mac cannot scan, it says instead: "Open Auster from the
Auster app, or run `auster open` in Terminal." On the loopback listener the cookie is `auster-local`, `HttpOnly`,
`SameSite=Lax`, `Path=/`, without `Secure`: Safari drops a `Secure` cookie set over plain HTTP on `127.0.0.1`
(WebKit bug 232088, open), and that traffic never leaves the Mac. Cookies are not kept apart by port (RFC 6265,
section 8.5), so another server on `127.0.0.1` that the Mac's browser visits receives it; that is accepted, since
any program of that user can already run `auster pair`. A client that is not a browser sends the same credential as
`Authorization: Bearer` (section 11). An origin is per host, so the `.local` name keeps the cookie and the
conversations through a new address from the router (FD4).

**FD14, delivering the profile. Decided (owner, 2026-12-04): from the trust page, and by AirDrop from the Mac where
M2 finds it costs no more actions.** A profile fetched over plain HTTP could be swapped by someone on the network
during the trust step, and a swapped root, once trusted, is trusted for every website on that device, a bank's
included, since a root of the attacker's own carries no constraint. A fingerprint on the trust page guards nothing,
since the page comes over the same plain HTTP, so the page shows none; `auster pair` shows the authority's full
sha256 in groups of four, to compare, for whoever wants to, with what the device's own Settings show for the
downloaded profile, and the household is asked nothing. AirDrop takes the network out of it: the admin aims the
profile at the device from the Mac. But Apple documents profiles arriving from a website or by email, not by AirDrop
(support article 102400); a device whose owner does not have the Mac's Apple Account among their contacts must first
choose Everyone for 10 Minutes, and from iOS 26.2 shows a code to type at the Mac (support article 119857); and over
SSH no window can open. So M2 was to measure it, and it was to be chosen only where it costs no more actions than
the download. **M2 did not reach AirDrop (section 4), so by that decision phase 4 delivers the profile from the
trust page alone, and no AirDrop route is built;** the app needs no profile at all (section 6a). Section 12 states
what remains.

## 8. Accounts, devices and the admin (FD6, FD7)

- **An account is a person,** or the household, for a device several people share (LD2). The installer makes the
  household account, and a household of one never meets another. An account has devices; each device has its own
  credential, so a lost phone is revoked alone, and removing an account revokes all of its devices at once.
- **Ids are opaque and minted; names are labels** (as `keys/<id>` and `keys/<id>.name` already are), with two new id
  letters in `tools/mint-id` (which takes `r|b|e|m|k` today): `a` for an account and `d` for a device. Renaming an
  account or a device changes one label file and nothing else. Credentials and codes are kept on the Mac only as
  hashes, but for one: `door/probe`, Auster's own credential for its probes, kept as it is (0600, left out of Time
  Machine), as v0.1's `keys/probe` is.
- **A device's label** is the one the admin gives to `auster pair`, or else its kind and the time ("iPhone, paired 4
  December 14:02"), the kind from a fixed list (iPhone, iPad, Mac, Android, a browser) matched against what the
  browser sends and what the trust page reports (an iPad's Safari presents itself as a Mac). Never a client's own
  text: whoever sends it chooses it, and Terminal would print it. Every label written or printed matches
  `AU_RE_LABEL`, defined in `common/auster`: `^[A-Za-z0-9][A-Za-z0-9 ,:'.-]{0,39}$`, printable ASCII only (v0.1's
  `AU_RE_DEVICE` is for ids, and would refuse "iPhone, paired 4 December 14:02").
- **The admin is whoever is at the Mac,** as today: every command that changes an account runs in Terminal on the
  Mac, or over SSH, which already needs the Mac's own account. No admin page faces the network in phase 4.
- **Commands** (FD7): `auster pair [ACCOUNT] [LABEL]`, pairing to the household account when no account is named;
  `auster device rename` and `auster device revoke`, which list the devices by number when none is named, so nobody
  types a label; `auster account add NAME` and `auster account remove`, which refuses the household account; and
  `auster status` listing each account's devices with their label, kind, the day they paired and the day they were
  last used. Not `auster person`, so as not to be confused with `auster people N`, the number of people at once
  (`au_cmd_people`). `auster key add`, `revoke`, `show` and `copy` go.

**FD6, a shared device.** Decided (owner, 2026-12-04): paired to the household account. What a shared device asks is
nobody's in particular, so when memory comes, it sees only what the household shares. Telling people apart on one
shared iPad (a picker on the page, a short PIN) is left to memory's plan, which is the first thing that needs it.

## 9. Where it listens (FD8)

`SPEC.md` leaves this to this plan. **Decided for phase 4 (owner, 2026-12-04): the rule as it is,** applied by the
front door's job as the engine job applies it today (its step 5 and its `start` codes, `common/auster-engine`): the
home network whose router was recorded (BD9), found by its port (`docs/plans/home-network.md`), or any network with
v0.1.2's `auster network --any`. Away from it, neither the front door nor the engine runs, as the engine does not
run today, so a MacBook does not hold the model in memory away from home; `auster open` says so, as it does today.

- **The door job** is a script like the engine job (`common/auster-door`, run by launchd as `local.auster.door`). At
  its start it reads the address under the rule and writes `door/start` (section 9a), makes a new certificate when
  the name has changed or 30 days remain (section 6, with `openssl`, before the program starts, so the program never
  holds the intermediate's key), and starts the program with its listeners: HTTPS on the address the rule gives
  (under `--any`, the address the engine job would take), the trust page on the recorded home address only, and the
  loopback listener always. A running front door follows the Mac from cable to Wi-Fi and to a new IP address since
  2026-12-16: its program ends when its address has left the Mac and another is there, and launchd starts the job again, which
  finds the new one by the rule ([`own-address.md`](own-address.md), section 3).
- **Under `--any`,** the front door serves paired devices only on a network that is not the recorded home: no trust
  page and no pairing there, and `auster pair` refuses, saying why. With credentials that pairing alone gives, and
  TLS, the warning of `--any` changes: devices already paired work there, and nobody there can read what they send;
  anyone there can see that Auster runs on this Mac, since its address is announced there too, and pairing waits for home.
- A range of addresses, several networks and an office's needs wait for the office profile; nothing in this plan
  makes them harder.

## 9a. Records and layout

**The front door's records live in a folder of its own at the top of the data root, `door/`,** not in `engines/`
(`au_root_check` takes only folders there, and `au_holdings` counts as free, and so removes, a sha256 folder no
descriptor names). `door/` is 0700, made under another name, left out of Time Machine before any key is written into
it (section 13, step 1), and renamed into place. v0.1's root check passes over a top-level folder it does not know
(`au_root_check`), so a v0.1 that comes back by rollback is not refused; v0.2's `au_root_check` adds `door` to its
list. Every record that is Auster's own opens with `auster-record 1` (D3.1), is written by rename, and falls under
the ownership rule and the newer-format rule. As D3.1 exempts what the engine reads and the logs,
`door/engine.keys`, the PEM files of `door/tls/`, `door/probe` and `logs/door.log` carry no such line.

| Path | What | Written by |
|---|---|---|
| `door/tls/root.crt` | The authority's root, the profile's payload; its key deleted when it was made | The installer, or the move |
| `door/tls/ca.crt`, `ca.key` (0600) | The intermediate: permitted DNS `local`, every address excluded, path length 0, `serverAuth` (FD13) | The installer, or the move |
| `door/tls/server.crt`, `server.key` (0600) | The front door's certificate, followed by `ca.crt`; 397 days; its key kept across renewals | The installer; the door job when `door/name` changes or 30 days remain |
| `door/engine.keys` (0600) | The engine's key file, in the format the engine job checks today: line 1 the front door's key, line 2 Auster's own probe key | The installer, or the move |
| `door/probe` (0600) | Auster's own credential through the front door, for the update's and the check job's probes: a device of the household account, marked as Auster's own in its record, and good on the network as well as on the loopback listener (`reach network`), since the server check asks over HTTPS. `auster status`, `auster device` and the report pass over it, and the household account cannot be removed | The installer, or the move |
| `door/ports` | The HTTPS port; the old port, serving's (the trust page and the loopback listener); the engine's port on `127.0.0.1` | The installer, or the move |
| `door/name` (0600) | Auster's own address on the network, `auster-` and six characters, without `.local`: made once at the install and kept, whatever the Mac is called ([`own-address.md`](own-address.md)). Without it neither the door job nor the installer goes on, since the paired devices know no other | The installer |
| `door/start` | At each start of the door job: a code (`serving`, `not-home`, `other-router`, `no-network`, `cert`, `ports`, `name`), the address, the boot session, the time. Read by `au_server_check`, `auster status` and the check job, to say why the front door is not serving | The door job |
| `door/bound` | The ports the program bound (port 0 in the tests), its process, and `announced`: what came of its address's announcement (`no`, `yes`, `in-use`, `failed`) | The program |
| `door/accounts/a<id>` | An account: household or person | `auster account`, the installer |
| `door/names/<id>` | The label of an account or a device | `auster account`, `auster device rename`; the program at pairing, from the code's label or the kind and the time |
| `door/devices/<sha256 of the credential>` | A device: its id, its account, its kind, the day it paired, and whether it is Auster's own probe | The program at pairing; the installer and the move, for the probe; deleted by `auster device revoke`, `auster account remove`, and a pairing that replaces it (section 7) |
| `door/codes/<sha256 of the code>` | A pairing code: its account, its label, its session, its end | `auster pair` and `auster open`; taken by the program by rename; deleted by the program once a minute when past their end, and by `auster pair` on exit |
| `door/sessions/<session>` | A run of `auster pair`, made when it draws the trust code; beside it `<session>.trusted`, then `<session>.paired` holding the device's id | `auster pair` makes the session, and deletes it and its marks on exit; the program makes the marks beside a session that exists |
| `door/seen/<device id>` | The day a device was last used, written when its modification time is an hour old or more (or it is missing), and then the cookie is set again (FD5) | The program |
| `logs/door.log` | As the engine's log, never a question, an answer, a code or a credential; capped | The program |

**Two writers, no shared list.** Bash and the program each make or delete whole files, by rename or by unlinking,
and never read, change and write back a file the other writes. **The program never makes a file that a request
names:** it makes a device's records at pairing and the marks beside a session that `auster pair` made, and it takes
`s` only as 11 base64url characters. `/trusted` answers its 1×1 `no-store` image for any `s`, or none, so that the
trust page can tell trust in every branch, and marks only a session whose file exists; it is limited by address as
pairing is. A credential is good while its device's file and its account's file both exist. The program looks at
both on every request, and at least once a second and between streamed chunks for each request in progress; on a
miss it cancels that request, which closes its connection to the engine, and when the request carried
`X-Conversation-Id`, or was a `GET /v1/stream` following a kept answer, it also sends the engine `DELETE /v1/stream`
with that device's prefixed id, since the engine keeps such an answer running after its client leaves (section 11).
The delete evicts the answer, so no id reaches it again, and it frees the engine's slot at once (measured, section
11: the next answer's first chunk after 0.53 s, against 54.52 s with nothing deleted). So a revoke or an account
removed takes effect at the next request and ends an answer under way within a few seconds (section 15 allows 3 s).
An answer whose client had already gone when the device was revoked runs to its end, bounded by the engine's
limits, and no one can read it: the device's credential is refused, and no other device's prefix reaches it. A
pairing that races an account's removal is refused at its first request. Taking a code is a rename of its record,
which only one of two racing devices can win. `auster pair` learns of the trust and the pairing from the marks
beside its session, which it reads every half second.

**Ports.** Serving's port stays the old port (`au_port`'s, 8484 unless taken), now the front door's: `auster open`,
`auster status` and a v0.1 that comes back by rollback read it. Every reader that means the engine at `127.0.0.1`
reads the engine's port from `door/ports` instead: the engine job, the check job's engine probe
(`common/auster-check`, its `f="http://127.0.0.1:$SV_PORT"`), and an update's wait for the engine to stop before a
test in turn (`common/driver.sh`, its `nc -z` loop on `AU_SV_PORT`). The front door takes the next free port above
the old one for HTTPS, and the engine the first free port above that, on `127.0.0.1`. The program binds each
listener to its address, never to every address. The engine keeps `--cors-origins` for its own loopback origin only:
it refuses any other `Origin` before it reads the key (`docs/plans/app.md`), and the front door strips `Origin`
before passing a request on.

**The program's arguments,** from the door job: the data root; the HTTPS address and port; the trust page's address
and port, or none away from the recorded home; the loopback port; the engine's address and port; the `.local` name;
and `--bound FILE`. Since 2026-12-16 also `--boot`, this boot's session, by which it believes the engine job's `no-room` and
answers 503 with the reason in place of 502, and `--mac`, the name the household gave the Mac, for `whoami`
([`give-way.md`](give-way.md), section 6; T181, T267).

## 10. What changes in v0.1's parts

| Part | Today (`8d2684b`) | With the front door |
|---|---|---|
| The engine job (`common/auster-engine`) | `--host "127.0.0.1,$ADDR"`, `--api-key-file ../keys/engine.keys` with every device's key, `--cors-origins` for the household's origins | `--host 127.0.0.1` at the engine's port from `door/ports`; `--api-key-file ../door/engine.keys`; `--cors-origins` for its own loopback origin; the rule of section 9 unchanged |
| A new job, the front door's (`common/auster-door`, `local.auster.door`) | | Section 9: the rule, `door/start`, the certificate's renewal, the program and its listeners |
| The program (`door/` in the repo, `common/frontdoor` built) | | Sections 7, 9a, 11 and 12 |
| The check job (`common/auster-check`) | Probes `http://127.0.0.1:$SV_PORT` with the key in `keys/probe` | Probes the engine at `127.0.0.1` at the engine's port from `door/ports`, with the probe's key (line 2 of `door/engine.keys`); then the front door through its loopback listener, `127.0.0.1` at the old port, with `door/probe`, not through `.local`, since a launch agent's outgoing local-network connections need a permission (section 5); a front door that is down is named, with `door/start`'s reason, in its notification and in `auster status` |
| The server check (`au_server_check`) | The speed question to the home address with a household key from `keys/`, then a request with no key refused | Through the front door: `https://<name>.local:<https port>`, the name pinned to `door/start`'s address (`curl --resolve`), trusting the Mac's authority only, with `door/probe`; then a request with no credential refused; then the engine's port at the home address refused. Its passed branch deletes `keys/` beside `jobs/previous/` (section 13). Its words when the front door did not start come from `door/start` |
| Waiting for the engine to stop (`common/driver.sh`, its `nc -z` loop on `AU_SV_PORT`, before a test in turn) | Waits on serving's port, which is the engine's | Waits on the engine's port from `door/ports`, since the front door keeps serving's |
| Keys (`au_key_*`, `au_cmd_key_*`) | A key per device, pasted or copied | Accounts and devices (section 8); `keys/` deleted once the move's check passes (section 13) |
| The installer (`common/driver.sh`) | The port from 8484 (`au_port`); `store/` and `engines/` left out of Time Machine (`au_step3_root`); two job files (`au_jobs_write`); the address printed as `http://` | `door/` made as in section 13's step 1, left out of Time Machine before any key is written into it, with the household account and `door/probe`; three job files; the address printed as `https://<name>.local:<port>`; the first device paired at the end by `auster pair`, run in the same window (section 7); `keys` dropped from `au_step3_root`'s list of folders, so that a deleted `keys/` does not come back empty |
| The update (`au_update_programs`, `AU_PROGRAMS`) | Programs from the tagged tree; no job file written | `common/auster-door:jobs/auster-door:644` and `common/frontdoor:jobs/frontdoor:755` join `AU_PROGRAMS`; the move of section 13, which writes the door job's file last |
| Rollback (`au_rollback_programs`) | Puts back `jobs/previous/` | Also unloads the door job and deletes its file when the programs it puts back know none |
| `auster remove` (`au_remove`) | Unloads two jobs | Unloads three; deletes `door/` with the data root, and `door/tls/`'s keys even when the files are kept; says each device trusts the authority until its profile is removed (Settings, General, VPN & Device Management) |
| `auster stop`, `start`, `restart` | The engine job | Both jobs, the door job after the engine |
| `auster network` | Its words on `--any` | Section 9's words |
| `auster open` (`au_cmd_open`) and the app | `http://127.0.0.1:<serving's port>/` | A one-use code, and `http://127.0.0.1:<old port>/pair#<code>`, on the loopback listener (section 7) |
| `auster status` | The key count | Accounts and devices (section 8), passing over the probe; the front door's state, from `door/start` |
| `auster report` | Devices as a range | The same, from `door/devices/`, the probe not counted; nothing else of `door/` |
| `au_root_check` | Its list of top-level folders | `door` added |
| `tools/mint-id` | `r|b|e|m|k` | Also `a` and `d` |
| The firewall | Its global state read (`AU_FIREWALL`) | Unchanged: macOS's firewall, turned on for the test, asked nothing of the front door at its start or after a rebuild (M6, 2026-12-05; section 5), so the installer has no question to explain |
| The update's question | Its download figures | Says that each device pairs once and that its conversations stay at the old address |
| The guide | Phones and iPads: the Camera, the key, the page's settings | The two codes and the trust step, with pictures verified against an iOS version (section 16, criterion 6) |
| `docs/conventions.md` | Its labels that never change | `local.auster.door` added |
| The registry | Lines for models, engines, builds, recipes, orders and withdrawals | Unchanged: the front door travels with Auster's programs (section 13a) |

## 11. The interface a client talks to, and the test client (FD9)

Phase 7 starts once "what a client talks to, which is pairing, credentials, the API and how it is versioned, is
written down as one document and has held through a release" (`SPEC.md`). This phase writes it, `docs/api.md`:

- **The trust listener,** over plain HTTP at the old port, answering to `<address>:<old port>` and
  `<name>.local:<old port>`: `GET /` and `GET /start` (the trust page, `/` with no session, as v0.1's bookmarks
  ask), `GET /ping` (an image, for the name's probe), `GET /auster.mobileconfig` (the profile, made by the program
  from `door/tls/root.crt` and the name), `GET /auster.crt` (the root alone, DER, for
  Android and computers), and nothing of the API;
- **the HTTPS listener,** at `<name>.local:<https port>`: `GET /trusted?s=<session>&n=<counter>` (a 1×1 image,
  `no-store`); `GET /pair` (the pairing page) and `POST /pair` (JSON), the code for a credential; the API, the chat
  page and `/health` below; `GET /auster/v1/whoami`, the account and device a credential names, by their labels. A
  request in plain HTTP on this port (the `.local` name typed without `https://`, measured in M3) is answered, when
  its `Host` is one of the listener's names and its method is GET or HEAD, with a 308 to
  `https://<name>.local:<https port>` and the same path and query, the name and port the listener's own, never the
  request's; anything else in plain HTTP is refused, a request carrying `Authorization` among it, with words that
  say to use `https://` (its credential has crossed the network in the clear, and a client following a redirect
  would drop it anyway), and nothing in plain HTTP reaches the API;
- **the loopback listener,** at `127.0.0.1:<old port>`: `GET /pair` and `POST /pair`, the API, the chat page and
  `/health`; not `/start` or `/trusted`;
- the OpenAI-style API passed through: `/v1/chat/completions`, streamed or not; `/v1/models`, rewritten to list the
  recipes the credential may use by their public ids (the engine's own answer names the build);
- the engine's chat page and the paths it calls, as M6 and M3 found them (`docs/phase-4.md`), behind the credential
  like the rest:
  - the page's own files, GET and HEAD only: `/`, any path under `/_app/` or `/recommended-mcp/`, and a path of one
    segment ending `.js`, `.json`, `.webmanifest`, `.png`, `.svg` or `.ico` (among them `/build.json`, the favicons,
    `manifest.webmanifest`, `sw.js`, `workbox-*.js`, and the icons and splash pictures iOS asks for), which no route
    of the engine's API matches;
  - `GET /props`, passed with `model_path` taken out of its answer, since it is the model file's full path, which
    names the Mac user's account (M6);
  - `GET` and `POST /tools`, answered by the front door itself as the engine answers with its tools off: 403, `{"error":
    {"message": "this feature is disabled", "type": "feature_disabled"}}` (its `res_403`, `server.cpp`, at
    `b12359`), so that the page behaves as it does today and no tool runs whatever the engine's flags;
  - **resumable answers, each device's kept apart (owner, 2026-12-05: "Keep resume, per device"):** the engine
    keeps an answer whose request carries `X-Conversation-Id` running after its client leaves, and replays it to
    whoever names that id (`docs/phase-4.md`, M6), so the front door puts the device's own id and a `.` in front of
    every id it passes, the device id being of one fixed length and the `.` never in one, so that no device's
    prefix begins another's: in the `X-Conversation-Id` of `POST /v1/chat/completions`; in the `conv_id` of `GET
    /v1/stream` and `DELETE /v1/stream`; and in each string of `conversation_ids` in `POST /v1/streams/lookup`,
    whose answer it passes back with the prefix taken off each `conversation_id`, leaving out any that does not
    carry it. The engine's lookup also matches `<id>::<model>` (read in its source, `server-stream.cpp`, at `b12359`),
    which stays inside the device's prefix, and the page splits the answer's id at its first `::` and sends it back
    as it came, so the separator is `.`, never `::`. **The front door rebuilds these requests, it does not edit
    them:** `X-Conversation-Id` is set to the prefixed id, replacing every value the request carried under any case
    of its name, and dropped when empty; the query of `GET` and `DELETE /v1/stream` is made anew from `conv_id`,
    prefixed and encoded, and `from`, and nothing else; the lookup's body is new JSON made from the string ids of the
    body it parsed, and a body that does not parse is refused. What resume costs: an answer the page asked to keep
    holds one of the engine's slots until it ends, a locked phone's included (`docs/phase-4.md`, M6);
- on a request whose answer it rewrites (`GET /props`, `/v1/models`, the lookup), the front door drops
  `Accept-Encoding`, so the answer comes plain;
- **every other path of the engine is refused** with the words of a refused credential, the API's paths matched
  whole, never by prefix: among them `/completion`, `/infill`, `/tokenize`, `/detokenize`, `/apply-template`,
  `/slots`, `/metrics`, `POST /props` and `POST /lora-adapters`, which bypass the chat template, show other devices'
  work or change state for every account; and `POST /v1/chat/completions/control` and `POST
  /v1/chat/completions/input_tokens`, the first of which the page calls to end a model's reasoning early: it carries
  a completion's id, which no device's prefix can hold, so the page's end-reasoning action fails quietly, which is
  accepted (read in the page's source, `api-endpoints.constants.ts`, at `b12359`);
- `GET /health`, open, as the engine's is;
- the version: a path prefix for Auster's own routes, and a header with the front door's version; a change that
  would break a client is a new prefix, and the old one is kept for a stated time.

**The test client** is a bash script in the suite, using `/usr/bin/curl` by its path (the suite's stub `curl` comes
first on its PATH), with the Mac's root as its only trust: it opens the trust step, pairs, keeps its credential,
chats over TLS with an answer streamed, and is refused once its device is revoked (`SPEC.md`, the guard agreed
2026-12-01). It asks for the chat page with `--compressed`, since the engine serves the page gzipped only (M5).

**Two measurements by tool before the build's first commit** (exit criterion 2), with the engine `b12359` on the
CPU on a test port, as M6 was taken. **Taken 2026-12-05** (`scripts/phase-4/section-11.sh`; `docs/phase-4.md`):
(1) a kept answer, then `DELETE /v1/stream` for its id, then the time to the first chunk of a next answer: 0.53 s,
against 54.52 s with nothing deleted and 0.55 s for an answer never kept, and the lookup empty after it, so the delete
frees the engine's slot at once, whatever the engine's comment says; (2) the page's files, listed from the engine's
own page (its index, its manifest, and the 67 entries of the precache list in `sw.js`): 67 paths, all answering 200,
65 matched by the patterns above, and the other two, `/favicon.svg` and `/favicon-dark.svg`, brought `.svg` in.

**FD9, an app on a real iPhone or iPad before phase 7.** Settled by FD3: the app of section 6a, right after phase 4.
M9 measured it first (2026-12-09); M8 was not pursued (section 4).

## 12. Security

What the front door must hold, each with its test in section 15:

- **Only a paired credential gets an answer,** checked on every request, never once for a connection. No credential,
  an unknown one, a revoked one: refused, with the same words, before anything reaches the engine. A document
  request gets Auster's own page (section 7), never the engine's. `/health` stays open.
- **The engine is not on the network.** Its port answers on `127.0.0.1` only; its key never leaves the Mac. Only the
  paths of section 11 are passed to it, with `Cookie`, `Authorization`, `Origin` and hop-by-hop headers stripped
  before its key is set; request bodies are capped.
- **No secret travels on the network where a plain-HTTP page can read it** (section 7). The trust listener serves
  the trust step and nothing of the API. The one code in a plain-HTTP address, `auster open`'s, goes to `127.0.0.1`
  and never leaves the Mac.
- **Codes are one-use and short-lived,** taken by rename; they die when `auster pair` exits. Credentials and codes
  are never in a log or a record except as hashes (`docs/conventions.md`, logs), `door/probe` alone excepted
  (section 8). A 256-bit random credential is hashed with sha256, looked up by its hash: it has no dictionary to
  resist, and a slow hash would hand the network a cost to multiply.
- **Requests from another site are refused,** including a page on another port of the same host, which a cookie does
  not tell apart. Any request whose `Origin` is `null` or not the listener's own scheme, host and port is refused. A
  request other than GET or HEAD that carries the cookie (`__Host-auster` or `auster-local`), and a `POST /pair`
  that carries one, must carry that `Origin`: with none it is refused. A GET or HEAD that carries the cookie is
  refused when its `Sec-Fetch-Site` is `cross-site` or `same-site` and it is not a top-level navigation
  (`Sec-Fetch-Mode: navigate` and `Sec-Fetch-Dest: document`); `none` (a bookmark, a typed address, `open`, the
  Camera) and `same-origin` pass, since browsers send no `Origin` on a same-origin GET or a navigation. GET and HEAD
  change nothing but the cookie's renewal. `/trusted`, `/ping`, `/health` and `GET /pair` need no credential and are
  outside this rule. A request authenticated by `Authorization: Bearer` with no cookie, and a `POST /pair` with no
  cookie, need no `Origin`: a page elsewhere cannot send either without a preflight, which gets no permission, and
  Auster's own probes, the test client and the app send none. `POST /pair` takes JSON only, so a request from
  elsewhere needs a preflight, which gets no permission; no permissive CORS header is sent; and every listener
  answers only to a `Host` that is one of its own names (section 11), which defeats DNS rebinding, onto `127.0.0.1`
  included.
- **No response carries `Strict-Transport-Security`:** it would turn v0.1's `http://<name>.local:<old port>/`
  bookmarks into `https://` at a port that speaks plain HTTP.
- **The authority** cannot sign for any name outside `.local`, nor for any address (FD13); its root's key does not
  exist; the keys that do are 0600, left out of Time Machine before they are written, and never in a log or a
  report. A copy of the data root, from a backup, holds no key Auster uses and no credential.
- **What remains of the trust step** (FD14): someone who controls the plain-HTTP trust page during it can offer a
  profile of their own, which a person who trusts it trusts for every website; `auster pair`'s fingerprint, to
  compare in Settings, is the one guard, and no AirDrop route takes the network out of it (FD14). And someone who
  learns a session, by seeing the Mac's screen or by
  swapping the trust page, can mark it trusted and make `auster pair` show the pairing code early; the code itself
  still appears only on the Mac's screen, and the words beside it say to tap Go Back at any warning about the
  connection, which is the one way that code could reach a Mac that is not this one.
- **Device labels are never a client's text** (section 8).
- **Revoking ends that device's own answer in progress** within a few seconds (section 9a), closing its request to
  the engine and, for a kept answer, evicting it with `DELETE /v1/stream`, after which no id reaches it.
- **A device's kept answers are its own** (section 11): the engine ties a kept answer to nothing but its id, and
  behind the front door every device reaches the engine with the one key, so the device's prefix on every id is what
  keeps one device from reading, stopping or replacing another's answer, even knowing its id; the lookup never
  answers an id outside the asking device's prefix.
- **Plain HTTP on the HTTPS port** gets a 308 to the listener's own name and port, never one taken from the request,
  for GET and HEAD alone and never with `Authorization` (section 11).
- **Under `--any`,** no trust page and no pairing away from the recorded home network (section 9).
- **Limits:** header and idle timeouts, a header size cap and a connection cap; pairing attempts and `/trusted`
  limited per address, not for everyone at once; the log capped in size.
- **The toolchain:** the release gate refuses a Go older than the latest security release of its line (section 13a).

## 13. Moving a v0.1 Mac to the front door (FD10)

The update that brings the front door changes how every device reaches the Mac: a new scheme and port (`https`), so
the browser sees a new origin. **Conversations live in the browser, by origin** (`docs/phase-2.md`, section 16):
each device's conversations stay at the old `http://` address and are not shown at the new one; the Mac's own
browser keeps its address and its conversations (section 7). The update's question says so before the yes, and that
each device pairs once. The old address on the network, by the Mac's address or its `.local` name (v0.1's installer
printed both), answers with the trust page, whose no-session branch (section 7) sends a device that already trusts
the Mac to the chat page and any other to `auster pair`; so a bookmark or a v0.1 icon leads somewhere, never to a
dead end. The release is **v0.2.0**, the first version that is not a drop-in update.

**Decided (FD10, owner, 2026-12-04): one move, checked through the front door, in this order,** each step after the
update's yes:

1. **Prepared, nothing in use changed:** `door/` made as `.door.new.<pid>`, which is left out of Time Machine
   (`tmutil addexclusion`) before any key is written into it, the exclusion following the folder through its rename;
   then the authority, the certificate, `door/engine.keys`, `door/probe`, `door/ports` and the household account,
   and the folder renamed into place (section 9a). A `door/` that a failed move or a stopped step 1 left behind is
   reused when it holds every file this step makes, since no device can trust its authority yet (`auster pair`
   refuses while `keys/` exists, which is until the move's check has passed); one that does not is deleted first; a
   rename never targets a folder that exists. `au_step3_root`, which runs before the yes, asks for `door/`'s
   exclusion in a call of its own and only when it exists, so a missing `door/` never fails `store/` and `engines/`.
   A failure in this step deletes what it made and leaves v0.1 as it was, exit 3.
2. **Programs in place** (B3 step 6, `au_update_programs`): v0.1's kept in `jobs/previous/` as today, with
   `common/auster-door` and `common/frontdoor` among the new ones (section 10); then, last, the door job's file
   written into `~/Library/LaunchAgents` (new update code: today only a first install writes job files,
   `au_jobs_write`), so that only a v0.2 `bin/auster` ever meets it.
3. **Started and checked:** the engine restarted on `127.0.0.1` at its own port, the door job loaded, and the server
   check through the front door (section 10). An engine that answers on the home address fails it.
4. **Passed:** `au_server_check`'s passed branch deletes `jobs/previous/`, as today, and with it `keys/`: v0.1's
   device keys, which nothing reads any more and which would otherwise sit in the clear and in backups; a later
   `auster start` that passes after a failed move deletes them the same way. After the pass, and after the update's
   own result is printed, the update runs `auster pair` for the household account in the same window (section 7),
   which keeps the display awake and ends when a device pairs or on Control-C. **Failed:** exit 4 as today; `auster
   rollback`, v0.2's own, unloads the door job and deletes its file, puts v0.1's programs back, and v0.1's engine
   starts on the network with `keys/engine.keys` as before; its words say that every device's old key works again,
   so a phone lost since the update is revoked again with `auster key revoke`. `door/` stays, unread by v0.1, and is
   reused by the next try.

After a passed check there is no way back to v0.1 by `auster rollback`, as after any update whose check passed: a
fault is fixed by the next release. The release's step 5 (`docs/release.md`) runs this move on the development Mac
before the release reaches any other, unless the trial below has made it there already. **The alternative** is two
steps: v0.2.0 adds the front door with the engine still on the network, and v0.2.1 moves the engine once devices
have paired; it keeps v0.1's way in alive while the new one is tried, at the cost of two releases and a time with
two ways in, the old one unencrypted.

**The trial, before the release** (owner, 2026-12-09, on where the ease check runs: "it is ok to test on this setup
rather than a second copy, no one is relying on this working at the moment"). The development Mac's own install moves to
the front door from a pushed commit of `main`, the way the release's step 5 runs a tag's driver (`docs/release.md`), with
`--commit` that commit's and `--version v0.1.4`, the version `main` still names. It is the move's first real run, and the
app is built against it (section 6a; the ease check that was to follow on it is the app's, section 1).

- **Rehearsed 2026-12-09:** that Mac's programs are v0.1.4's byte for byte, where T184 and T185 start from v0.1.3's. Both
  passed in a scratch copy whose fixture held v0.1.4's files instead.
- **The first try, 2026-12-09, from `605422a`: the check failed** (exit 4, after its 180 s), with nothing lost. The engine
  and the front door ran, and the program answered 401 to Auster's own credential: the installer recorded it as good on
  the loopback listener alone (deviation 4), and the server check sends it over HTTPS (section 10). Every install of this
  code would have failed the same way. The tests passed because the stand-in for the program did not hold a credential to
  its listener. Fixed: the probe's record says `reach network`; a `door/` left by such a try is made anew (T185d); the
  stand-in holds to the rule, and with it the install's and the move's tests failed as the Mac had until the fix; and T191
  runs the program itself on what the installer makes. `auster rollback` put v0.1.4 back in 7 s, its first real run after
  a move, and the old keys worked again.
- **The second try, 2026-12-09, from `d490797`: passed,** in 49 s from start to end, the model's sha256 included. The server
  check was answered through the front door at 76.3 tokens a second and refused with no credential; `keys/` and
  `jobs/previous/` were deleted. Then, on that install, by tool (`tests/door-client.sh`, the links read from `auster
  pair`'s text): the trust page, the trust step over HTTPS by the `.local` name as the network resolves it, a pairing, a
  streamed answer, and `auster device revoke`, after which the same credential got 401. The check job, run once by hand,
  gave ok.
- **Found there, not fixed:** on the Mac itself the old address by its name, `http://<name>.local:<old port>/`, answers a
  bare `421 Refused.`, since the Mac resolves its own name to the loopback listener, which takes 127.0.0.1 alone. At the
  home address, where every other device finds it, the same name gives the trust page. So a v0.1 bookmark by name in the
  Mac's own browser is the one dead end (this section's opening says there is none); `auster open` and the app are not
  affected.
- **What does not come back:** once the move's check passes, `keys/` is deleted and `auster rollback` does not return to
  v0.1. A fault found after that is fixed on `main` and put on that Mac the same way.
- **Until v0.2.0 is out, on that Mac:** `auster update` finds nothing waiting, since the version's number is the same. The
  installer line and `auster people` are not to be used there: both run the release's driver, v0.1.4's, which knows no
  front door.
- **Then v0.2.0 reaches it as an ordinary update,** so the release's step 5 no longer makes the move there. A change to
  the move after the trial has only its tests until another v0.1 Mac takes it.

## 13a. The program's build, its delivery and the suite

- **Source and binary in the tree.** The program's source is `door/`, a Go module of its own (`door/go.mod`,
  standard library only, its `go` line pinned). Its binary is committed at `common/frontdoor`, with
  `common/frontdoor.src` holding the sha256 of the sources it was built from: the sha256 of `(cd door && find .
  -type f | LC_ALL=C sort | xargs shasum -a 256)`, `go.mod` included, the one calculation that
  `tools/build-frontdoor`, `tests/run.sh` and the release gate share. `tools/build-frontdoor` builds it from a clean
  tree: `CGO_ENABLED=0 GOOS=darwin GOARCH=arm64 GOTOOLCHAIN=local go build -C door -trimpath -buildvcs=false
  -ldflags='-s -w' -o ../common/frontdoor .` (`GOTOOLCHAIN=local`, so that `go` never fetches another toolchain by
  itself).
- **Delivered with Auster's own programs.** `common/frontdoor` is one of `AU_PROGRAMS` (into `jobs/frontdoor`, mode
  755), and so is the door job's script, `common/auster-door` (into `jobs/auster-door`, 644); the install and the
  update fetch them in the tagged tree (`git archive` of `main` is 1.7 MB today, against the installer's cap of 32
  MiB, `AUSTER_TREE_MAX`), `au_update_programs` puts them in place and keeps the ones before in `jobs/previous/`
  (`cp -p`, so the mode survives), and rollback puts those back (`mv -f`, by rename, so a running front door is
  never overwritten in place). The registry is not touched: no new kind, no judgement, no withdrawal; a bad front
  door is fixed by a release, as Auster's other programs are. Its trust is theirs: the tagged tree (D3.10).
- **The release gate** (`tools/release-gate`) adds four questions: the binary built again from a clean checkout of
  the tag with the Go version that `tools/build-frontdoor` names (it refuses any other), to a file also named
  `frontdoor` (the ad hoc signature's identifier is the file's name), has the committed binary's sha256;
  `common/frontdoor.src` matches the sources; `go vet -C door ./...` and `go test -C door ./...` pass; and the
  toolchain is the latest security release of its line (from go.dev's list). T39's stubs carry each.
- **The suite runs the committed binary,** with no Go. `tests/run.sh` first compares `door/`'s sources with
  `common/frontdoor.src` and stops when they differ, so a test never runs a stale binary. A mutant whose file is
  under `door/` makes `tests/run.sh --mutants` build a binary from the mutated copy, with the Go that `CLAUDE.md`
  names, and fail when Go is missing; the copy list gains `door`. T98 passes over `common/frontdoor` by name.
- **Real certificates in the tests.** The suite's stub `openssl` refuses all but `rand`, `dgst` and `sha256` today;
  it passes `req`, `x509`, `genpkey`, `pkey`, `verify` and `s_client` through to `/usr/bin/openssl`, logging each
  call, and `rand` stays stubbed. The stub `curl` learns `--resolve` and `--cacert`, which the rewritten
  `au_server_check` uses. The real `security` is never run by a test.
- **The move's fixtures.** `tests/fixtures/v0.1.3/` holds v0.1.3's `AU_PROGRAMS` files, its `install.sh` and
  `common/driver.sh`, and whatever else its installer reads, byte for byte from the tag, so that the move's tests
  install a v0.1.3 Mac and have a v0.1 to roll back to, with no `git` on the suite's PATH.
- **A stub engine that listens,** in perl (`/usr/bin/perl` ships, read 2026-12-04; bash cannot listen and `nc` is
  stubbed): on `127.0.0.1` at a free port, it answers as `llama-server` does, streamed, and records the arguments it
  was started with and the path, query, headers and body of each request it received. It answers the routes
  section 15 asks of it as `b12359` does: `GET /props` with a `model_path`; `POST /v1/streams/lookup` with an entry
  for each running answer whose id equals a requested one or begins with it and `::`, and, when a test asks it to, an
  extra entry whose id carries no device's prefix, which the front door must leave out; `GET` and `DELETE
  /v1/stream`; and the page's files gzipped only (M5). The
  existing stubs, which listen nowhere, stay for Auster's own
  commands.
- **Go on the development Mac:** downloaded from go.dev and checked against the sha256 go.dev publishes, unpacked
  under `~/Library/Developer/Auster/go/`, recorded in `CLAUDE.md`'s places outside the repo before it is made; a
  download, the owner's to allow.

## 14. The owner's decisions

**The owner accepted every recommendation on 2026-12-04** ("Accept all", after the third check); FD3 and R1 were
decided earlier the same day. Each is the owner's to reopen, and a measurement in section 4 that contradicts one
comes back here before the build.

| | Question | Decided (owner, 2026-12-04) |
|---|---|---|
| FD1 | The front door's language | Go, standard library only, built reproducibly (section 5); not Swift with SwiftNIO, not the Apache macOS ships with bash behind it |
| FD2 | Signing with the Apple Developer account in phase 4 | No: ad hoc by Go's linker, as the engine is; signing with the app |
| FD3 | How a device comes to trust the Mac | **Decided (owner, 2026-12-04):** A now, the Mac's own authority trusted once a device; D, the app, in the near term (section 6a) |
| R1 | The ease check under A | **Decided (owner, 2026-12-04): (a),** restated (section 1); the full bar is the app's. **Since 2026-12-09 there is none under A:** the check is the app's, made since 2026-12-17 with the App Store's app, after v0.2.0 |
| FD4 | The certificate's names; the lasting origin | Auster's own `.local` address alone, which keeps cookies and conversations through a new IP address and, since 2026-12-16, a new name for the Mac ([`own-address.md`](own-address.md)); the trust code uses the IP address |
| FD5 | The credential in a browser | The cookie of section 7: `__Host-auster`, `SameSite=Lax` (changed from `Strict` at the second check, which is not sent on a navigation from another site), 400 days, renewed at most once an hour (changed 2026-12-05 from every use, after M3); `auster-local` on the loopback listener |
| FD6 | A device several people share | Paired to the household account; telling people apart on it waits for memory |
| FD7 | The admin's commands | Section 8's: `pair` to the household account by default, `device` with numbered lists, `account` for later; the `key` commands go |
| FD8 | Where it listens | The rule as it is, applied by the door job; under `--any`, paired devices only away from home |
| FD9 | An app on a real device before phase 7 | Settled by FD3: the app of section 6a, right after phase 4; M9 measured it 2026-12-09 (M8 not pursued) |
| FD10 | Moving an installed Mac | One move in v0.2.0, checked through the front door; `keys/` deleted once it passes (section 13); not two steps |
| FD11 | When section 4's measurements run | First, before the build: they change nothing installed, and M2's count shapes the trust step's words |
| FD12 | Where the program comes from | Built in this repo and committed, delivered with Auster's programs in the tagged tree; not a registry line (section 13a) |
| FD13 | The authority's reach | An intermediate constrained to `.local` names with every address excluded, under a root whose key is deleted; the home subnet only if a device is found that cannot reach the name (section 6) |
| FD14 | Delivering the profile | The trust page, with the full fingerprint at the Mac; AirDrop only where M2 finds it costs no more actions (changed at the second check). M2 did not reach AirDrop, so the trust page alone (2026-12-05) |

## 15. Tests

Outcome-based, as in v0.1: each test fails for the reason given when its mutant is applied, and passes again without
it. Front-door tests run the committed binary against the stub engine that listens, with the test client (section
13a); Auster's own commands meet the front door through the stub `curl`'s routes, as they meet the engine today. A
mutant names one file and its edit; a mutant in `door/` is built (section 13a). Existing tests that assume the
engine on the network or the `key` commands are rewritten with the build (31 files found by grep on 2026-12-04,
among them T70, T72, T73, T81 to T84, T131 and T134, whose 37 mutants target code that changes).

| Test | What it shows | Mutants |
|---|---|---|
| Pairing, happy path | The test client opens the trust step, is marked trusted, posts the pairing code, gets a credential, and a streamed answer arrives over TLS chunk by chunk | (a) `door/`: the credential check returns true; (b) `door/`: the response written through a buffer flushed at the end |
| Sessions | `auster pair` makes its session's record; `/trusted` with a session that has no record, with an `s` that is not 11 base64url characters, or with none, answers the image with `Cache-Control: no-store`, makes no file and marks nothing; a known session is marked trusted, and `auster pair` then shows the pairing code | (a) `door/`: the session's file made from the request; (b) `common/auster`: the pairing code drawn before the session is marked; (c) `door/`: an unknown session refused |
| A code, used twice, late, or after `auster pair` ends | A code's record ends five minutes after it is drawn; a second use gets the "already used" words and is named by `auster pair`; a use after its life, and after `auster pair` exits, is refused as unknown; while `auster pair` runs, an expired code is replaced on screen; the first device still works | (a) `door/`: the code read, not taken by rename; (b) `door/`: its end not compared; (c) `common/auster`: the exit trap leaves the code's record |
| Two pairings at once | Two runs of `auster pair`, two sessions, two codes, two devices, each named | (a) `common/auster`: one session file for every run |
| Re-pairing | A browser with a good cookie that posts a code for the same account makes no device and the code dies unused; one that posts a code for another account is asked first, and after its yes its old device's record is gone and it has one device | (a) `door/`: a new device for every code, cookie or not; (b) `door/`: the old device's record kept |
| The same refusal | No credential, an unknown one and a revoked one get the same words, and the stub engine sees none of them; a document request with none gets Auster's unpaired page, which on the loopback listener points to the Auster app and `auster open`; `/health` answers with none | (a) `door/`: a revoked credential gets its own words; (b) `door/`: `/health` behind the check; (c) `door/`: the network's words on the loopback listener |
| Revoke, at once | A revoked device is refused at its next request with no engine restart; its own streamed answer ends within 3 s, the stub engine seeing the connection closed and, for an answer asked with `X-Conversation-Id` and for one followed by `GET /v1/stream`, a `DELETE /v1/stream` with that device's prefixed id; another device's answer finishes | (a) `common/auster`: revoke restarts the engine; (b) `door/`: the device's file looked at once a connection; (c) `door/`: no cancel on revoke; (d) `door/`: no `DELETE` for a kept answer |
| Kept answers, each device's own | Device A streams with `X-Conversation-Id: X` and again with `X::m`; the stub engine records `<A's id>.X` and `<A's id>.X::m`; device B's lookup of `X`, and of `<A's id>.X`, answers nothing; B's `GET /v1/stream?conv_id=<A's id>.X` reaches the engine as `<B's id>.<A's id>.X`; B's `DELETE` of `<A's id>.X` leaves A's answer running, and A's own `DELETE` of `X` reaches the engine as `<A's id>.X` and stops it; A's lookup of `X` answers `X` and `X::m`, with no prefix; a lookup answer the stub gives without A's prefix is left out; a request with two `X-Conversation-Id` headers, or one named in lower case, reaches the stub with exactly one, prefixed; a lookup body that does not parse is refused and the stub sees nothing | (a) `door/`: the header passed as is; (b) `door/`: the lookup's answer passed with the prefix; (c) `door/`: `conv_id` passed as is on `DELETE`; (d) `door/`: answers outside the prefix passed; (e) `door/`: the lookup's body passed as is; (f) `door/`: the header added, not set |
| Revoke racing pairings | Fifty pairings in a loop while one device is revoked: it stays revoked every time, and each of the fifty works | (a) `common/auster`: revoke rebuilds `door/devices/` from a listing less the device and renames it over |
| Remove an account | Every device of that account is refused; the household's are not; a pairing that races the removal is refused at its first request; the household account cannot be removed | (a) `common/auster`: only the first device deleted; (b) `door/`: the account's file not looked at |
| The probe | `door/probe` is answered, as a device of the household account; `auster status`, `auster device` and `auster report` pass over it | (a) `common/auster`: the probe's record written with no account; (b) `common/auster`: the probe listed by `auster device` |
| The program on the installer's `door/` (T191) | After an install, `common/frontdoor` itself, not its stand-in, runs on the `door/` the installer made: the server check's question over HTTPS and the check job's on the loopback listener are both answered with `door/probe`, and refused with no credential | (a) `common/driver.sh`: the probe recorded as good on the loopback listener alone |
| Nothing kept in the clear | After pairing and chatting, no code or credential appears in any record or log under the data root but `door/probe`, which holds Auster's own; credentials are there as hashes | (a) `door/`: the credential written as is |
| The engine off the network | The stub engine's recorded arguments are `--host 127.0.0.1` and the engine's port from `door/ports` | (a) `common/auster-engine`: `--host` left as v0.1's |
| The engine's port | The check job probes the engine at the engine's port and the front door at the old port; an update's wait for the engine to stop watches the engine's port, and ends while the front door still listens | (a) `common/auster-check`: the engine probed at serving's port; (b) `common/driver.sh`: the wait on `AU_SV_PORT` |
| Only the page's paths | `/completion`, `/tokenize`, `/slots`, `/metrics`, `POST /props`, `POST /lora-adapters`, `POST /v1/chat/completions/control` and `POST /v1/chat/completions/input_tokens` are refused; `/`, `/_app/x.js`, `/manifest.webmanifest`, `/sw.js`, `/favicon.svg` and `/apple-splash-1.png` pass, with a credential; `GET /props` passes with no `model_path` in its answer, the stub engine having sent one; `GET` and `POST /tools` get the engine's 403 words and the stub engine sees neither; the stub engine receives no `Cookie`, `Authorization` or `Origin`, and no `Accept-Encoding` on `/props` | (a) `door/`: every path passed; (b) `door/`: `Cookie` passed on; (c) `door/`: `/props` passed as is; (d) `door/`: `/tools` passed to the engine; (e) `door/`: the API's paths matched by prefix |
| Plain HTTP on the HTTPS port | A plain HTTP GET to the HTTPS port, with a `Host` of the listener's, gets a 308 to `https://<name>.local:<https port>` with the same path and query; with a foreign `Host`, a refusal; a plain HTTP POST, and a GET carrying `Authorization`, a refusal whose words say to use `https://`, and the stub engine sees nothing; no response carries `Strict-Transport-Security` | (a) `door/`: the `Location` built from the request's `Host`; (b) `door/`: a POST redirected; (c) `door/`: a GET with `Authorization` redirected |
| Another site, another name | A foreign `Host` is refused on each of the three listeners; a request from another origin (another port of the same host included) or with `null` is refused; a request other than GET or HEAD that carries the cookie, and a `POST /pair` that carries one, is refused with no `Origin`; a Bearer POST of `/v1/chat/completions` with no `Origin` and no cookie is answered; a navigation with `Sec-Fetch-Site: none` and no `Origin`, carrying the cookie, gets the chat page; a same-origin GET of `/v1/models` with no `Origin` passes; a GET carrying the cookie with `Sec-Fetch-Site: cross-site` that is not a navigation is refused; no permissive CORS header | (a) `door/`: the `Host` check removed; (b) `door/`: the `Origin` check removed; (c) `door/`: `Access-Control-Allow-Origin: *`; (d) `door/`: `Origin` required on GET; (e) `door/`: `Origin` required with Bearer |
| No HSTS | No response on any listener carries `Strict-Transport-Security` | (a) `door/`: the header sent on HTTPS |
| The trust listener | It serves `/`, `/start`, `/ping`, the profile and `/auster.crt` and nothing of the API; the profile holds the root and nothing else; the trust code holds no pairing code, and no request to that listener ever carries one | (a) `door/`: the API reachable there; (b) `common/auster`: the code added to the trust link; (c) `door/`: a Web Clip in the profile |
| The cookie | `__Host-auster` with `Secure`, `HttpOnly`, `SameSite=Lax`, `Path=/` and a `Max-Age` of 34560000, set again on a request when the device's `door/seen` is missing or its modification time is set back an hour, and not on the next request; `auster-local` on the loopback listener with `HttpOnly`, `SameSite=Lax` and `Path=/`, without `Secure` | (a) `door/`: no `Max-Age`; (b) `door/`: `Secure` on the loopback cookie; (c) `door/`: `SameSite=Strict`; (d) `door/`: the cookie set on every request |
| The trust page's script | The scripts in the pages the program serves at `/start` and `/pair` are `door/trust.js` and `door/pair.js` byte for byte; the first, run under `osascript -l JavaScript` with stand-ins for `location`, `window`, `document`, `navigator`, `Image`, `setTimeout` and `setInterval`: loaded with session S it probes `/trusted?s=S`; with the hash changed to T and no `hashchange` fired, its next timed probe carries T, and with `hashchange` fired, a probe with T comes at once; while waiting it shows the time of its last check; with a user agent holding `FxiOS` or `CriOS` it shows the not-Safari words and makes no link to the profile; when trusted, it shows the link to the chat page; `door/pair.js`, under the same stand-ins and `fetch`, with `FxiOS` posts nothing and with Safari's user agent posts the code | (a) `door/`: the session cached at load; (b) `door/`: the not-Safari branch left out; (c) `door/`: the pairing page posting whatever the browser |
| Labels | A `User-Agent` holding escape sequences gives a label from the fixed list and the time; an admin's label is kept; every label written or printed matches `AU_RE_LABEL` (section 8) | (a) `door/`: the `User-Agent` stored as the label |
| Pair, rename and revoke by number | `auster pair` with no account pairs to the household; `device revoke` and `rename` with no argument act on the device whose number was chosen | (a) `common/auster`: the account required; (b) `common/auster`: the list off by one |
| `auster pair` at the Mac | It runs `caffeinate -d -w` on its own process and says to keep the window open; it takes no lock | (a) `common/auster`: `caffeinate` left out |
| The codes' window (T189) | The stub `osascript` never passes `AU_WIN_JS` on. By default it ends at once, so every other test gets the text; asked for by a variable, it stands for the window's program: it records what it is sent, outside the home folder, answers `up` after each link, and, as the real one, outlives the end of its input. Then `auster pair` at the Mac sends one program the words and the trust link, once trusted the words and the pairing link, and a fresh code when one expires; the terminal's screen gets nothing, and Terminal's words say where the code is; the pairing code is in no argument, source, output, log or file under the home folder, and no FIFO is left; the program has ended once the device paired, after a give-up, and after INT, HUP and TERM; closed by hand, exit 1 with its words, the session and the code deleted; ended just before the pairing code is sent, the same, and the link is in no output; over SSH (`SSH_CONNECTION`, then `SSH_TTY`) no such program runs and the code is drawn as text; so it is when the program ends at once, and when it never answers, which is then ended. `AU_WIN_JS`'s own picture of each link, drawn off screen at eight and at four points a module, is read back by `CIDetector`; a link that is not Auster's gives no picture; and the points a module are eight on a tall screen, fewer on a short one and never under four | `common/auster`: (a) the link in the program's source; (b) the program left running when the run ends; (c) the window opened over SSH; (d) a closed window not noticed; (e) no text when the window cannot open; (f) a program started for each code; (g) every other row of the picture left out; (h) the pipe opened for writing alone |
| The codes as text (T83, T190) | `tests/qr-read.js` makes the picture a terminal would, at a line spacing of 1 and of 1.3 with the added space above each character in its background's colour, and gives a code's text only if it reads at both. With the stub `stty`, over SSH: at 80 by 24 no code is drawn and the words name both sizes and the window at the Mac; made exactly the size they name, the code appears by itself and reads back; one line fewer, and one column fewer than the code, are each too small; made small again, the words come back; with no size, the code is drawn. At the Mac, with no window to be had, the words do not point to one | `common/auster`: (T83e) the half blocks as before, black on white; (T190a) the width not compared; (T190b) the height not compared; (T190c) the size read once; (T190d) the words on the window at the Mac said there too |
| The codes' window, by hand (`scripts/phase-4/codes.sh`) | What no test may do, open a real window, done with made-up links and a picture of the screen: both codes read back from the real window; it closes when its parent is killed, and ends when closed by its own button; the app in front stays in front; it shows over a full-screen app; and the text reads back from a real Terminal window | none: run when `AU_WIN_JS` changes |
| The authority | After install the root's key is absent; the intermediate carries a critical constraint (permitted DNS `local`, every IPv4 and IPv6 address excluded), path length 0 and `serverAuth`; the certificate is signed with sha256, names only the `.local` name with `serverAuth`, lasts 397 days and is followed by the intermediate in `server.crt`; `openssl verify` with the root as its only trust accepts it and refuses a certificate for a name outside `.local`; the constraint's text, read with `openssl x509 -text`, names the excluded addresses | (a) `common/driver.sh`: the root's key kept; (b) `common/driver.sh`: the constraint left off the intermediate; (c) `common/driver.sh`: the excluded addresses left off; (d) `common/driver.sh`: `-sha256` left off its `x509 -req` lines |
| Renewal | A new name, or 30 days left, gives a new certificate with the same key | (a) `common/auster-door`: no renewal; (b) `common/auster-door`: a new key at renewal |
| Backups | The `tmutil` stub's log shows `door/`'s exclusion before the `openssl` stub's log shows its first `genpkey`, at install and in the move; `au_step3_root` with no `door/` still excludes `store/` and `engines/` and warns of nothing | (a) `common/driver.sh`: the exclusion asked after the keys; (b) `common/driver.sh`: `door/` added to `store/` and `engines/`'s call |
| The report | `auster report` holds the devices' range and nothing else of `door/` | (a) `common/auster`: a label in the report |
| Records | The ownership and newer-format rules hold over `door/` (as T6, T18 and T95 over the rest), and the files that section 9a exempts carry no record line | (a) `common/auster`: the format number not compared |
| Away from home, and `--any` | Away from home without `--any` neither job serves, and `door/start` says why; under `--any` away from home, paired devices are served, `auster pair` refuses and the trust listener is closed | (a) `common/auster-door`: the network check skipped |
| The check job | A front door that is down is named, with `door/start`'s reason, in `auster status` and the check's notification, while the engine is up | (a) `common/auster-check`: the probe through the front door skipped |
| `auster open` | The address handed to the stub `open` is `http://127.0.0.1:<old port>/pair#<code>`, the code only after `#`, and in no log; a browser with a good cookie makes no new device | (a) `common/auster`: the code put in the query |
| The old address | After the move, `http://<address>:<old port>/` and `http://<name>.local:<old port>/` serve the trust page, with no session its no-session branch, and none of the API | (a) `common/auster-door`: the old port left closed |
| The move from v0.1.3 | Fixture Mac from `tests/fixtures/v0.1.3/`: `door/` made before anything changes; the door job's file written after every program; the server check runs through the front door; passed deletes `jobs/previous/` and `keys/` and ends by running `auster pair`; a copy of one program that fails leaves no `local.auster.door.plist` | (a) `common/driver.sh`: the engine job changed before `door/` is made; (b) `common/auster`: `keys/` kept after a passed check; (c) `common/driver.sh`: the door job's file written before the programs |
| The move failing, and again | A front door that fails the check: exit 4, and `auster rollback` unloads the door job, deletes its file, puts v0.1.3's programs back and starts the engine on the network with the old keys; a front door that cannot be prepared leaves v0.1 untouched; the next try reuses the `door/` left behind and does not nest a folder inside it; `auster pair` refuses while `keys/` exists | (a) `common/auster`: the door job left loaded; (b) `common/driver.sh`: `keys/` deleted before the check; (c) `common/driver.sh`: the rename made onto an existing `door/` |
| Remove | `auster remove` unloads the three jobs, deletes `door/`, deletes `door/tls/`'s keys even when the files are kept, and says that each device trusts the authority until its profile is removed | (a) `common/auster`: the door job not unloaded; (b) `common/auster`: the keys kept with the files |
| Words | The update's question, `--any`'s words and `auster status`'s list (T142) say what sections 8, 9 and 13 say | (a) `common/auster`: the question's line on conversations left out |
| Limits | A burst of pairing attempts, or of `/trusted`, from one address slows that address and not another; the log stops at its cap | (a) `door/`: one limit for everyone |
| The binary is current | In a scratch tree with an edited `door/`, `tests/run.sh` stops because the sources differ from `common/frontdoor.src` | (a) `tests/run.sh`: the comparison skipped |
| Reproducible (the release gate, T39) | Built again from the tag, the binary's sha256 is the committed one's; an old toolchain is refused | (a) `tools/build-frontdoor`: a build stamp with the time; (b) `tools/release-gate`: the toolchain not compared |

## 16. Exit criteria

1. FD1 to FD14 answered by the owner (done 2026-12-04: FD3 and R1 first, the rest as recommended); section 4
   measured and written up in `docs/phase-4.md`, M2's count beside the baseline's, before the trust step's words are
   written, and every test authority's key and profile removed. **Done 2026-12-05 as far as the owner took it**
   (section 4: M1 on macOS, M2 to M4 in part, M5 and M6; M2's count, fifteen actions of iOS's own counted from the
   recorded screens, two of them not shown, beside the baseline's ten, `docs/phase-4.md`); every test key deleted,
   and the test authority removed from the owner's iPhone by the owner the same day (`docs/phase-4.md`, removals).
   M9 is the app's (section 6a) and did not hold this criterion; measured 2026-12-09.
2. This plan checked again (`check it`), with its fixes folded, before the first commit of the build; and the two
   measurements by tool of section 11 taken (the delete's effect on the engine's slot, the page's files against the
   patterns), with whatever they change folded first (taken and folded 2026-12-05).
3. Every test in section 15 passes, each mutant seen red, and the whole suite green; the release gate's new
   questions pass on the tag.
4. `docs/api.md` written, and the test client using only what it says.
5. **The ease check, the last gate, is the app's** (owner, 2026-12-09, section 1): its full bar, run and counted as the
   app's own plan says (`phone-app.md`, section 12). v0.2.0 was not to be released before it; since
   2026-12-17 it is, and the check follows with the App Store's app (the same criterion 5). **No one is
   asked to add an iPhone or iPad through the browser as a check.** What that check was to find out about way A is
   settled so: its screens and words stand as built and as M2 recorded them; the Web Clip, which was to be opened on a
   device and to come out of the profile if it was not already paired, has been opened on none, so it came out
   (2026-12-10), with "The trust listener" test's Web Clip assertions and the trust page's words for it. (d), two devices
   answering at once and one revoked leaving the other's answer to finish, moves to the app's check.
6. The guide's Phones and iPads page rewritten for the two codes and the trust step, its pictures headed with the
   iOS version and date they were checked against; the obligations of `docs/plans/site.md`, section 9, and T148
   updated; built and looked at, and not published before v0.2.0 is out; the design gate.
7. Released as v0.2.0 through the update, the move's first real run being the trial (section 13) or the release's step
   5, `auster status` naming it, and this plan's header turned as-built.

## 17. Phase and release

Phase 4, built next, ahead of phase 3's build (owner, 2026-12-04; the status line). Section 4 runs first, by hand
(FD11), and Go is installed on the development Mac on the owner's word (section 13a). Released as v0.2.0, through
the built-in update, with the update's question saying that each device pairs once. Rollback is section 13's: back
to v0.1 while the move's check has not passed, forward by a release after it.

## 18. Not in this plan

Limits for each person, MLX builds behind the front door, and the escalation hook (phase 5). Memory, and usage
figures by person (after the front door). Reaching the Mac from outside the home. An admin page. Telling people
apart on a shared device. The app (its own plan, section 6a) and the other clients (phase 7). An office's profile.
Several Austers on one network. A page at the old address that hands a device's old conversations across to the new
one (an idea, noted 2026-12-04).

## Review corrections (check it, 2026-12-04, pass 1): needs rework

Five independent reviews read this plan against `8d2684b`: architecture and rollout; security; platform facts, with
LibreSSL and macOS's own trust check run on a throwaway authority, deleted after; builder and test plan, with the
baseline run (the 16 test files around the engine job, the keys and `open` green, T70's five mutants red); and ease
for a household. Each blocker was read again in the code or its source before it was accepted. Four found that the
plan needs rework, one that it is build-ready with fixes. Most of section 14's decisions stand; what fails is the
trust step against the ease check, the pairing link's safety, and the mechanics a builder needs. Nothing is built
until the rework below is folded into the sections it names and a fitted re-check passes.

**Folded 2026-12-04, the same day (the rework):** the owner answered R1 with (a), now section 1 and criterion 5; R2
to R6 became FD14, section 7, FD4, FD13 and FD7; the rest landed in the sections named, with section 9a (records and
layout) and section 13a (the program's build, its delivery and the suite) added. Delivering the program in the
tagged tree with Auster's own programs (FD12) replaced the registry line, its kind, judgement and withdrawal, and
the release-order question. One finding was corrected on reading the code: the update's server check asks the home
address with a household key (`au_server_check`), not the engine at `127.0.0.1`, so under v0.2 it must be rewritten
either way; section 10 rewrites it through the front door. Section numbers below are pass 1's, which the rework
kept. The second pass changed three of pass 1's corrections again (its section below): the cookie is `SameSite=Lax`,
the `Origin` rule spares GET and navigations, and the profile comes from the trust page by default.

### For the owner: what the check found against FD3 A

- **R1. The ease check cannot pass under A as written.** iOS's own steps for a profile and its full trust are about
  fifteen actions and five warnings (Apple's support articles 102390 and 102400): Allow, Close, Settings, Profile
  Downloaded, Install, the passcode, Install, Install, Done, General, About, Certificate Trust Settings at the foot
  of the page, the switch, Continue, back to Safari. A first time comes to about twenty, against v0.1's ten. A
  downloaded profile is deleted after 8 minutes, nothing on screen sends the person to Settings, no web page can
  open Settings at the profile, and Stolen Device Protection, reported on by default since iOS 26.4, may refuse the
  install away from a familiar place. Every later pairing is about three actions. So criterion 5 fails by design.
  Two ways out: (a) restate it: under A, Auster adds no action beyond iOS's, shows each iOS screen beforehand with
  its words, leaves no dead end, and both people finish without help; "fewer than ten" becomes the app's exit
  criterion, and no one but the owner adds a device by A alone before the app has passed it; or (b) the app becomes
  part of phase 4, and v0.2.0 waits for it.
- **R2. A profile fetched over plain HTTP can be swapped, and the fingerprint on two screens does not catch it.**
  The page that shows the fingerprint comes over the same plain HTTP, so whoever swaps the profile shows the real
  fingerprint beside their own profile, and a short fingerprint can be matched by brute force. A swapped root
  carries no name constraint: given full trust, it is trusted for every website on that phone, the bank's included.
  The one fingerprint an attacker cannot fake is the one iOS shows for the downloaded profile, several taps deep and
  64 characters long. Proposed: AirDrop from the Mac for Apple devices, the admin picking the device (M2 measures
  it, and whether iOS takes a profile that way); for other devices the plain-HTTP page, with the full fingerprint
  compared against what the device's own system shows, as a step for someone comfortable with it.
- **R3. The pairing code is never in a link a plain-HTTP page can read.** As written, the code rides in the fragment
  of a link whose page comes over plain HTTP, where a swapped page reads it and pairs first. And an `https://` link
  opened by a device that does not yet trust the Mac meets Safari's certificate warning, whose "visit this website"
  is a choice that leads somewhere wrong. Proposed: a device's first time is a trust code, a link with no secret in
  it, then the pairing code, an `https://` link; a device that trusts the Mac scans the pairing code alone.
- **R4. The lasting origin is the `.local` name, not the address (FD4).** The cookie, the conversations and any
  bookmark belong to the host, so with the address a new address from the router unpairs every device and hides its
  conversations. v0.1 already shows the `.local` name. The address serves only to reach the trust page.
- **R5. The authority's reach, a new decision.** All of `.local` and all private ranges also cover the router's own
  page, printers, a NAS, and on a work laptop a company's addresses over its VPN. Limiting the addresses to the
  recorded home subnet costs a new authority, and the trust step again, when the household changes router.
- **R6. Accounts on day one.** The installer makes the household account, `auster pair` with no argument pairs to
  it, and a household of one never meets `auster account add`.

### What the rework adds, with no new decision

The mechanics:

- **The move's order and its failures (section 13).** The front door fetched and checked, the authority and
  certificate made, its job written and loaded, and a server check passed through the front door, all before the
  engine job that listens on `127.0.0.1` is put in place; a failure at any of these leaves v0.1's engine as it was.
  Today an update writes no job file (`au_jobs_write` runs at a first install only), so this is new update code.
- **Rollback (section 17) is false as written.** `jobs/previous/` lasts only until a server check passes
  (`common/driver.sh`, its header; `au_update_programs`), and that check probes the engine, which passes on
  `127.0.0.1` with the front door broken; after it, `auster rollback` lists `kept/` builds. v0.1 also knows nothing
  of a third launch agent, so after a rollback or `auster remove` the front door would keep running. Either a way
  back that outlives the check (v0.1's programs and `keys/` kept byte for byte until a later update, and v0.2's own
  rollback unloading the front door's job), or the move in two steps: v0.2.0 adds the front door with the engine
  still on the network, and v0.2.1 moves the engine once devices have paired. The rollback's words say the old keys
  come back, so a phone lost since is revoked again; `auster remove` deletes the authority's keys and says each
  device trusts it until its profile is removed.
- **A section on records and layout.** A top-level folder of the front door's own, not `engines/` (`au_root_check`
  takes only folders there, and `au_holdings` frees a sha256 folder no descriptor names); its records with
  `auster-record` format numbers (D3.1); one file a credential, named by its hash, made by rename at pairing and
  deleted on revoke, and read on every request, so bash and the program never rewrite a shared list and no revoke is
  lost; the engine's key file outside `keys/`, so `keys/` is left untouched; the job's label (`local.auster.door`),
  which never changes once installed; the id letters in `tools/mint-id`; the program's arguments; the ports: the old
  port serving the trust page, so old bookmarks lead to pairing, HTTPS on the next free one, and the engine on
  `127.0.0.1` with `--cors-origins` for its own origin only (the engine refuses any other `Origin` before it reads
  the key).
- **Release and registry.** A3 forbids a URL or path field, so the binary's address is a constant in the driver, as
  the engine's host is; the new kind's fields are fixed before the first release, since a fact line is never edited;
  a judgement selects which front door a version runs, and a bad one needs a way to be withdrawn (`withdraw` names
  builds only). The gate runs before the tag is pushed and the release page is made last, so the binary lives in the
  tree or under an earlier tag of its own, and `docs/release.md` says which. The build: Go pinned in `go.mod`,
  `CGO_ENABLED=0 go build -trimpath -buildvcs=false` with a fixed output name, from a clean checkout of the tag; the
  gate builds it again and compares, and refuses a toolchain behind its line's latest security release. Installing
  Go on the development Mac is a download, the owner's to allow.
- **The suite.** Its bare PATH has no Go and its mutant copy list no Go folder: `tests/run.sh` builds the binary
  once outside the bare PATH, fails when Go is missing, copies the Go folder, and builds again for a mutant in a
  `.go` file. A stub engine that really listens (bash cannot; `/usr/bin/perl` survives the bare PATH), the test
  client calling `/usr/bin/curl` by path, and free ports that the program reports. Go's proxy flushes a stream by
  itself, so the "stream buffered" mutant needs an explicit edit; every mutant gets its file and its edit.

The front door's own surface:

- Only the engine paths the page and the API use are passed through (listed by M6), never `/completion`, `/tokenize`
  or `POST /lora-adapters`; `Cookie`, `Authorization`, `Origin` and hop-by-hop headers are stripped before the
  engine's key is set; bodies are capped; timeouts and a connection cap are set; the `Host` check holds on every
  listener; every request the cookie authenticates, and `POST /pair` (JSON only), carries an `Origin` equal to the
  front door's own, and `null` is refused.
- The cookie is named with `__Host-`, `Secure`, `HttpOnly`, `SameSite=Strict`, with a `Max-Age` of 400 days renewed
  on use: browsers cap a cookie at 400 days, and one with no expiry is dropped when the browser closes. On
  `127.0.0.1` it goes without `Secure`, since Safari drops a `Secure` cookie on plain loopback (WebKit bug 232088,
  open). `auster open` makes no code when the browser already holds a good cookie.
- The authority: a root that signs one name-constrained intermediate, then has its key deleted, so only constraints
  every verifier honors stand between a leaked key and the web (RFC 6818 lets a verifier ignore a root's own
  constraints; macOS honors them, measured); the remaining keys excluded from Time Machine, as `store/` and
  `engines/` are; a server certificate naming only names inside the constraint (one name outside fails it for every
  name, measured), for about 397 days, inside Apple's 825 (826 refused, measured on macOS).
- A code lives until it is used, until `auster pair` exits, or for a time set from M2's slowest run (ten minutes is
  shorter than a first trust step); a reused code has its own words; the page clears the fragment once read. `auster
  pair` waits, then says which device paired, with no key to press.
- A device's label comes from the admin, or is its kind and the time ("iPhone, paired 14:02"); never the client's
  own text, which whoever sends it chooses and Terminal would print. `auster device revoke` and `rename` offer a
  numbered list.
- Revoking ends that device's own answer in progress too; the credential is checked on every request.
- Under `--any` the front door serves paired devices only: no pairing and no trust page away from the home network.

Text to correct:

- Section 11's FD9 ("a real app waits for phase 7") contradicts section 6a and the decisions table.
- Section 7 gives two forms of the pairing link; R3 settles it.
- Section 6a: a web view's loads need no Local Network permission (TN3179); the app asks only if its own code
  reaches the Mac, and sets `NSAllowsLocalNetworking`, which iOS 17 and later need for an address.
- Section 6: App Clips are closed, not reported restricted: "App Clips can't perform local network operations"
  (TN3179).
- Section 5: Go's linker signs with the engine's flags (`adhoc, linker-signed`), read in its source. Launch agents
  are not exempt from Local Network privacy, so the front door makes no outgoing connection on the local network.
- Section 8: "a copy of the data root opens nothing" is false while the authority's key and the old `keys/` are in
  it.
- Section 10 leaves out parts a build changes: the server check, rollback, remove, stop and start, `network`,
  `open`, status, the report, `AU_PROGRAMS`, the update's question and figures, the printed address, Time Machine,
  the app, and the firewall (a new program that listens may be asked about, and again after each update; M6 measures
  it).
- `/v1/models` by public ids rewrites the engine's answer; it is not passed through.
- `SPEC.md`'s front door bullet said credentials in a device's Keychain wait for auster.chat; corrected with this
  pass.

Section 4 adds:

- M1: a constraint on the root alone against one on an intermediate, in Safari on iOS and macOS, Chrome, Firefox,
  and Android's Chrome if at hand. The test authorities' keys are excluded from Time Machine and deleted after, and
  each test profile is removed from every device.
- M2: the iOS version and every screen's words; Stolen Device Protection on, at home and away; Chrome as the default
  browser; AirDrop; a Web Clip payload; whether the page notices trust without a reload; two timed runs.
- M3: Safari on the Mac at `127.0.0.1`; a Home Screen web app, and whether it shares Safari's cookie; a Private
  Browsing tab; and Safari's deletion of a site's stored data after seven days of use without a visit, which, if it
  applies, reaches the chat page's conversations today as well.
- M4: a `.local` link from the Camera; the full-length code drawn in Terminal, read by the iPad.

Tests the rework adds, each with its mutant: the same words for no, unknown and revoked credentials; `/health` open;
the old port serving only the trust page; no code ever on the trust port; another port's origin refused; a revoked
device's own stream ended; paths outside the list refused, and no `Cookie` reaching the engine; a client's text
never a label; a revoke racing pairings stays revoked; the root's key gone and the keys excluded from Time Machine;
`auster pair` refused under `--any` away from home; a code dying when `auster pair` exits; pairing with no account
named; revoking by number; the move failing part-way; a rollback after a passed check; `auster remove` unloading the
third job; the authority's key absent from `auster report`; the certificate's key kept across a renewal. Exit
criterion 6 adds the guide's obligations (`docs/plans/site.md`, section 9, and T148), and the guide does not
describe v0.2.0 before its release.

### Second-pass re-check (2026-12-04): build-ready with fixes

Two fitted reviews read the reworked plan against `445fe07`: one for pairing, trust, platform facts and ease, which
made a throwaway authority with LibreSSL, checked it with macOS's `security verify-cert`, and deleted it; and one
that built the plan in its head against the code (the update, rollback, the check job, the suite's stubs and
runner). Both found the rework's structure sound: step 1 before the programs, rollback by v0.2's own `bin/auster`,
`jobs/frontdoor` kept in `jobs/previous/`, a top-level `door/` that v0.1 passes over, and the tree under its cap.
Both said build-ready with fixes, and a fitted check of the fold before the build. Every blocker was read again in
the code or measured before it was accepted.

**Folded the same day,** into the sections named:

- **The `Origin` rule refused the chat page itself** (section 12): browsers send no `Origin` on a same-origin GET or
  a navigation, and a bookmark sends `Sec-Fetch-Site: none`. Now non-GET requests need a same-origin `Origin`, and a
  GET is refused only for a foreign `Origin` or a cross-site request that is not a top-level navigation; section
  15's "Another site" test gains the passing cases and mutant (d).
- **The constraint left addresses free** (FD13, section 4 M1): measured on macOS, a certificate for a public address
  was accepted under an intermediate that only permitted DNS `local`, and refused once every IPv4 and IPv6 address
  was excluded; LibreSSL's own `verify` refused it either way, so the suite reads the constraint's text. Every
  signing command passes `-sha256`, without which macOS refused LibreSSL's certificates; the leaf carries
  `serverAuth`, and `server.crt` the intermediate after it (FD4).
- **Serving's port was read as the engine's** by the check job and by the update's wait for the engine to stop
  (section 9a, Ports; section 10's rows): both now read the engine's port from `door/ports`, and the check job
  reaches the front door through its loopback listener.
- **The probe credential had no account** and so was refused by the plan's own rule: it is now a device of the
  household account, marked as Auster's own and passed over by `auster status`, `auster device` and the report; the
  household account cannot be removed.
- **The authority's keys reached Time Machine**: `au_step3_root` runs before `door/` exists. `door/` is excluded
  under its temporary name before any key is written (section 13, step 1); the Backups test checks the order.
- **FD5 moves to `SameSite=Lax`:** a `Strict` cookie is not sent on a navigation from another site, the trust page
  and Messages included, so a paired device met a refusal on its first load. A request with no credential now gets
  Auster's own unpaired page. **FD14 moves to the trust page by default:** Apple documents profiles from a website
  or email, not AirDrop, which for a device outside the Mac's contacts costs a setting and, from iOS 26.2, a code
  typed at the Mac, and cannot open over SSH; AirDrop stays where M2 finds it costs no more actions.
- **Section 7:** `auster pair` keeps the display awake and makes the session's record, which the program only marks;
  the pairing code is made when trust is seen, its life set by M4's timed second scan, and replaced while `auster
  pair` runs; the trust page probes the name and the trust separately, and has branches for a VPN, an old bookmark
  and a Home Screen web app (the profile carries a Web Clip); re-pairing a paired browser leaves no orphan; `auster
  open` opens `/pair#<code>` on loopback, which section 15 now tests instead of forbidding.
- **Records** (section 9a): the files exempt from `auster-record 1` named, `door/start` and `door/bound` added, the
  program's arguments listed, the revoke recheck bounded at a second (the test allows 3 s), the labels' pattern
  `AU_RE_LABEL` (section 8).
- **The move** (section 13): a `door/` left by a failed try is reused or deleted, never renamed into; the door job's
  file is written last; `keys/` is deleted in `au_server_check`'s passed branch.
- **The build** (section 13a): `go build -C door` with `GOTOOLCHAIN=local`, one calculation for `frontdoor.src`, the
  stub `openssl` passing certificate commands through, v0.1.3's programs as fixtures. Section 15 gains rows for
  sessions, re-pairing, the probe, the engine's port, no HSTS and `auster pair` at the Mac, and its mutants each
  name one file.
- **Criterion 5** counts the actions at the Mac, and a dead end is one that needs more than one action on Auster's
  page to get back to the right next step; iOS's way back to Settings is counted, not excused.

### Third pass, a fitted check of the fold (2026-12-04): build-ready with fixes

One review read the fold (`445fe07..88b3b04`) against both pass-2 reports and the code: every pass-2 finding had
landed in the numbered sections. It found what the fold itself had introduced, each read again in the code or
measured before it was accepted, and folded the same day:

- **The `Origin` rule had grown to cover Bearer requests** (section 12): `curl` sends no `Origin`, so
  `au_server_check`'s and the check job's POSTs, the test client and the app would all have been refused. The rule
  now binds requests that carry the cookie; a Bearer request without one needs no `Origin`, and section 15 gains the
  passing case and mutant (e).
- **LibreSSL's `x509 -req` signs an EC certificate with SHA-1** unless told `-sha256` (measured again; `req -x509`
  and RSA keys use SHA-256 either way), so a mutant that dropped `-sha256` survived with RSA keys. FD13 names EC
  P-256 keys and the mutant names the `x509 -req` lines.
- `door/probe` is named as the one credential kept as it is; the update and the installer end by running `auster
  pair` in the same window, since a code drawn by a command that exits is dead; `/trusted` answers its image for any
  session, so the no-session branch can tell trust; the trust listener serves `/` for v0.1's bookmarks; the loopback
  listener's unpaired page points to the Auster app and `auster open`; the Web Clip has a test; the v0.1.3 fixture
  holds the installer too.
- Smaller: the probe's device record written by the installer and the move; `keys` left out of the folders
  `au_step3_root` makes; re-pairing across accounts as two posts, the second with `replace: true`; `auster pair`
  deleting its marks; `go vet -C door`; what a reusable `door/` holds, and `auster pair` refusing while `keys/`
  exists; the stub `curl`'s new options; the order of the door job's file made observable; criterion 5 (c) worded
  for one person.

### Section 4's findings folded (2026-12-05)

Section 4 was measured on 2026-12-05 as far as the owner took it (`docs/phase-4.md`; the owner then stopped the
browser measurements, section 4). What it changes, and where each landed:

- **Way A works in Safari alone, and is far from the full bar of fewer than ten actions (section 6a)** (M2, iOS
  27.2): fifteen actions of iOS's own and eleven minutes, warnings meant to frighten, and the full-trust switch
  somewhere the owner did not look first. The plan already gave the full bar to the app (section 6a); section 6's
  table and section 7's walk now carry the measured screens, the bare address in iOS's first dialog, and where the
  switch is.
- **A browser that is not Safari cannot take the step,** and the Camera opens both codes in the default browser, so
  such a device pairs in a browser that may not keep it (Firefox Focus did not): section 7 gains a branch that says
  the device needs Safari as its default browser, or the app, and section 15 a test of the page's script.
- **The trust page reads its session again on `hashchange`** (M4: a second code into the same tab changed only the
  fragment, and the Mac waited), and links to the chat page once trusted (section 7; section 15).
- **The pairing code lives five minutes,** from 57 s and 103 s measured (section 7; section 15).
- **The cookie is renewed at most once an hour,** when `door/seen` is written: on every use it was sent 104 times in
  three minutes (FD5, section 14; section 15).
- **Plain HTTP on the HTTPS port gets a 308** to the listener's own name for GET and HEAD, anything else refused (M3:
  the `.local` name typed without `https://`) (sections 11 and 12; section 15).
- **Section 11's list spelled out** from M6 and M3: the page's own files by pattern, iOS's web-app files among them;
  `GET /props` without `model_path`; `/tools` answered with the engine's 403 by the front door; `/slots`, `/metrics`
  and `POST /props` named among the refused.
- **Resumable answers kept, each device's apart** (owner, 2026-12-05: "Keep resume, per device"): every id the
  front door passes carries the device's id and a `.` in front, in the header, `conv_id` and the lookup's body, and
  the lookup's answers lose it on the way back; the engine's lookup also matches `<id>::<model>` (read in its source
  at `b12359`), which stays inside the prefix. Revoking also sends `DELETE /v1/stream` for a kept answer in
  progress, since the engine keeps such an answer running after its client leaves (sections 9a, 11 and 12; section
  15, two rows).
- **The firewall asked nothing** (M6), so FD2 holds and section 10's row is unchanged from v0.1 (section 5).
- **No AirDrop route:** FD14 chose it only where M2 found it no dearer, and M2 did not reach it (FD14; sections 12,
  14 and 16).
- FD9 rests on M9 alone; exit criterion 1 stands done, the test profile on the owner's iPhone removed the same day.

**Choices made in this fold, each the owner's to reopen:** the five minutes; the hourly renewal; the 308 for GET and
HEAD alone; a non-Safari browser told it needs Safari instead of walked through the step; `/tools` answered by the
front door instead of passed on.

**Open for the owner** (not measured, and not pursued on the owner's direction):
- **Android and computers** (M7): the plan keeps both answers, the root as `/auster.crt` with their own steps, or
  word that they wait for a later release. **Decided for the guide, 2026-12-19:** they wait (owner, asked whether the
  guide keeps them as not tried yet or says they wait: "Later release"). The trust page's line for them and
  `/auster.crt` stay, unchanged, for the owner's own use. Until the app passes the ease check only the owner adds a device by way
  A, which favours keeping `/auster.crt` and its steps for the owner's own use.
- **The Web Clip and Safari's cookie** (M3): the ease check opens Auster from the Web Clip, and the Web Clip comes
  out of the profile if it does not share the cookie (section 7).

### Fourth pass, a fitted check of section 4's fold (2026-12-05): build-ready with fixes

One review read the fold (uncommitted on `2ffc3d3`, committed as `7c1984d`) against `docs/phase-4.md` and the
engine's and the page's source at `b12359`. It confirmed the measured figures, the prefix's isolation (device ids
are a letter and twelve base32 characters, never a `.`; the lookup's `::` match stays inside the prefix; the page
splits at the first `::` and sends back what it got, so the prefix taken off returns its own id), and that no route
of the engine's matches the page-file patterns. The two claims about the engine were read again inline. What it
found, folded the same day:

- **The tests of kept answers missed:** B's unprefixed `DELETE` of `X` could never hit A's answer, so its mutant
  stayed green, and A's lookup of `X::m` matched nothing A had sent. The row now has B name A's prefixed id, A send
  `X::m`, duplicate and lower-case headers, a body that does not parse, and two more mutants; section 11 says the
  front door rebuilds these requests rather than edits them.
- **The page calls `POST /v1/chat/completions/control`** to end a model's reasoning early, with a completion's id
  no prefix can hold: refused with `/input_tokens`, the page's action failing quietly, accepted; the API's paths
  matched whole.
- **Revoke:** a device following its kept answer through `GET /v1/stream` gets the `DELETE` too; the engine's comment
  says a delete leaves the generation running while its code stops the stream on the cancel, so section 12 rests on
  the eviction, and the slot's release is measured by tool before the build (section 11; exit criterion 2), with the
  page's files checked against the patterns the same way. **Both taken the same day** (`docs/phase-4.md`): the delete
  frees the slot at once, and `.svg` joined the patterns.
- **Words stronger than the measurement:** "fails the ease check" (criterion 5 has not run) and M2's count, which
  `docs/phase-4.md` now holds action by action (fifteen, two of them not shown on the recorded screens).
- **The Web Clip** joins criterion 5 as (e); the trust page reads `location.hash` at every probe, since whether
  Safari fires `hashchange` then is not measured, says when it last checked, and its script and the pairing page's
  are files of their own that the test runs, with timers among the stand-ins; the pairing page posts nothing in a
  browser that is not Safari, so the code is not spent there.
- Smaller: the chat-page link worded for a device already paired, which the page cannot tell; the renewal's hour
  from `door/seen`'s modification time; `Authorization` over plain HTTP refused, not redirected; `Accept-Encoding`
  dropped on answers the front door rewrites; the test client's `--compressed`; what resume costs in slots; the
  firewall turned on for the test; the M2 and FD13 rows.

### Fifth pass, a fitted check of how the codes are shown (2026-12-09): build-ready with fixes

Section 7's "How both codes are shown" and its rows in section 15, checked before they were built. Folded: the pipe
opened for reading and writing both, after the check measured a code sent to a window that had gone coming out on
standard output (its own cure, each send in a subshell, also holds; this one needs no care at each send); what the stub
`osascript` does for every other test, which would otherwise have opened real windows; a stub that outlives its input,
without which mutant (b) stays green; the words about the window at the Mac said only over SSH; which size the words
name; where `stty` reads; how `up` is read; the program's end after a code was shown always taken as the window closed;
and a script for what no test can do, the full screen and the killed parent among it.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-04 | 1, full | architecture and rollout; security; platform facts; builder and test plan; ease for a household | five agents, read only, and every blocker read again inline | Opus 5.5, five | `8d2684b` | needs-rework |
| 2026-12-04 | 2, fitted | pairing, trust, platform facts and ease; builder simulation and the rework's mechanics | two agents, read only, one throwaway authority measured and deleted, and every blocker read again inline | Opus 5.5, two | `445fe07` | build-ready-with-fixes |
| 2026-12-04 | 3, fitted, of the fold | the fold against both pass-2 reports and the code | one agent, read only, one throwaway authority measured and deleted, and the blocker and the measurement read again inline | Opus 5.5, one | `88b3b04` | build-ready-with-fixes |
| 2026-12-05 | 4, fitted, of section 4's fold | the fold against `docs/phase-4.md` and the engine's and page's source at `b12359` | one agent, read only, and the engine claims read again inline | Opus 5.5, one | `2ffc3d3`, the fold on top | build-ready-with-fixes |
| 2026-12-09 | 5, fitted, of how the codes are shown | the design against `common/auster`, its tests and stubs, the secret, and the household's words | one agent, read only, with the pipe measured by it and again inline | Fable 5.2, one | `4562fed`, the design on top | build-ready-with-fixes |

Key paths: `common/auster-engine`, `common/auster-check`, `common/auster` (`au_key_*`, `au_cmd_key_*`,
`au_cmd_people`), `common/driver.sh` (`au_port`), `registry.tsv`, `docs/plans/home-network.md`,
`docs/plans/local-layer.md`, `docs/phase-2.md` section 16; from pass 2, `common/auster` (`au_server_check`,
`au_rollback_programs`, `au_remove`, `au_root_check`), `common/driver.sh` (`AU_PROGRAMS`, `au_step3_root`,
`au_update_programs`, the engine's wait), `tests/run.sh`, `tests/stubs/openssl`.
