# The front door, first part: pairing, encryption and accounts

> **Status: a draft, 2026-12-04; check-it'd 2026-12-04 — needs-rework (pass 1).** Phase 4 (`SPEC.md`: "Auster's own
> front door, first part: pairing in place of pasted keys, encryption on the home network, accounts with an admin").
> Asked for by the owner on 2026-12-01 ("get to phase 4 asap"); written on 2026-12-04, while phase 3 waits for its
> context range. **FD3 decided the same day (owner): "let's build now with CA step and plan for app in the near
> term"** (section 6), so the front door is built next, ahead of phase 3's build, whose one answer the front door
> needed (BD14) is already decided (CD1). **The check found that the trust step cannot pass the ease check as
> written, that the pairing link is not safe, and that the move, rollback, records, release and tests need design**
> (Review corrections, at the foot). Nothing is built from this plan before that rework is folded, a re-check
> passes, and the owner has answered R1 and the rest of section 14. Its last gate is the ease check (section 1).
> Code is cited by function name as it stands at `d715993` (`main`, after v0.1.3). Its tests are numbered at the
> build. Facts measured for this draft are dated; the rest are marked as still to measure, and section 4 measures
> them first.

## 1. Why

**Adding a device to v0.1 takes about ten actions and has two traps** (`docs/phase-2.md`, section 16): a command
in Terminal, the Camera's round button rather than its banner (whose only offer, Search, sends the key to a search
engine), Copy, an address and port typed into a browser, the key pasted into the chat page's settings. A changed
key leaves the page with nowhere in sight to put the new one. The owner's verdict on the night: too confusing and
tedious to hand to anyone without the owner there, so no tester comes before the front door (`SPEC.md`). **The
target is one scan, with nothing typed.**

**Nothing on the home network is encrypted.** The engine answers on `http://` at the Mac's address
(`common/auster-engine`, its `--host "127.0.0.1,$ADDR"` line), so each request carries its device's key and the
conversation in the clear, readable by anyone on the same Wi-Fi who sets out to. An office would require
encryption (`SPEC.md`, small businesses), and v0.1.2's `auster network --any` already warns of exactly this.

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
check** (section 16, criterion 5): on devices that have never seen Auster, someone in the owner's household other
than the owner adds a device from what the screens say alone, every action and every warning counted. It passes
only if pairing is one scan with nothing typed and no choice that leads somewhere wrong, and if a device's first
time, the trust step included, takes fewer actions than v0.1's ten and needs no help. A fail is not released; its
cause is written down and the plan reworked, the app (section 6a) sooner among the remedies.

## 2. What it is

A program of Auster's own, the front door, stands between the household's devices and the engine:

```
iPhone, iPad, a Mac's browser, a client          the Mac
        |  HTTPS on the home network      +----------------------+   HTTP on 127.0.0.1   +---------------+
        +-------------------------------> |  the front door      | --------------------> |  llama-server |
                                          |  pairing, accounts,  |   the engine's key    |  (one recipe) |
                                          |  credentials, TLS    |                       +---------------+
                                          +----------------------+
```

- **The engine listens on `127.0.0.1` only.** Its key file holds the front door's key and Auster's own (the check
  job's, `common/auster-check`); no device ever holds an engine key again.
- **The front door listens on the network,** where the rule of section 9 allows, with TLS, and on `127.0.0.1` for the
  Mac's own browser.
- **A device holds a credential of its own,** given by pairing, which the front door checks on every request and
  replaces with the engine's key before passing the request on. Revoking a credential takes effect at the next
  request, with no restart.
- **Each credential belongs to an account** (a person, or the household for a shared device), and the front door
  routes by the recipe an account may use: one recipe in phase 4, several later (phase 3's CD1).
- **The chat page is the engine's own,** passed through unchanged. Until phase 7 a household's client is a browser
  (`SPEC.md`).

## 3. What phase 4 does, and what it leaves

**Does:** the front door program, built, published and installed like the engine; TLS with a certificate the
household's devices trust (section 6); pairing by one scan (section 7); accounts, devices and an admin (section 8);
the engine moved behind it; a written interface and a test client that uses it (section 11); the move of an
installed v0.1 Mac (section 13).

**Leaves:** limits for each person, MLX builds and the escalation hook (phase 5, the second part); memory and usage
figures (after the front door, `docs/plans/local-layer.md`); reaching the Mac from outside the home; a web page for
the admin; the clients (phase 7); several Austers on one network (unscheduled).

## 4. Measured first, by hand

Phase 1 measured by hand before phase 2 built (`docs/phase-1.md`). This plan does the same, in `docs/phase-4.md`,
because its biggest choices rest on how iOS, Safari and macOS behave, which is theirs to change and is not settled
by reading. Each run is on the development Mac and the owner's own devices, with nothing of the installed Auster
changed: a scratch folder under `~/Library/Developer/Auster/`, a test port, and a certificate removed afterwards.

| | What | Why it decides something |
|---|---|---|
| M1 | A certificate authority made with the shipped `openssl` (LibreSSL 3.3.6, read 2026-12-04), name-constrained to `.local` and the private address ranges, and a server certificate under it for the Mac's `.local` name and address | FD3: whether iOS and macOS honor the constraint, which bounds the harm of its key leaking |
| M2 | That authority installed on an iPhone and an iPad as a configuration profile, then turned on for full trust; every tap counted, with each warning's words | FD3: the one cost the household pays once a device; compared with the baseline's ten actions |
| M3 | Safari, then Chrome, at `https://<name>.local:<port>/` and at the address: trusted, with no warning; a cookie marked `Secure`, `HttpOnly`, `SameSite=Strict` kept and sent; the chat page's own storage working | FD5: the credential's form in a browser |
| M4 | The Camera reading a code that holds an `https://` link to a `.local` name, and one to an address: which it offers to open, and in what | Section 7's one scan |
| M5 | `llama-server` `b12359` with `--ssl-key-file` and `--ssl-cert-file`, which its `--help` lists (read 2026-12-04): whether it serves TLS | FD1: whether TLS could ever sit in the engine instead; and a fallback |
| M6 | A 50-line front door prototype in the language FD1 picks, passing a streamed answer through: tokens arrive as the engine writes them, not at the end | FD1, and the one behavior a proxy most often gets wrong |
| M7 | A Mac and an Android phone, if at hand, through M2 and M3 | FD3's cost on devices other than Apple's |
| M8 | The Shortcuts app on the iPhone sending a chat request with a credential over HTTPS | FD9: an app-like client on iOS without building an app |
| M9 | A throwaway app on the owner's iPhone, built in Xcode: it reads a code that names the Mac's certificate, accepts that certificate and no other, loads the chat page in a web view and streams an answer; every prompt counted, the Local Network one among them | FD3's way D: whether an app does away with the trust step, on the iOS of the day |

## 5. The program (FD1, FD2)

**It is a program of Auster's own.** Bash cannot serve TLS (`SPEC.md`). macOS does ship a web server, Apache
(`/usr/sbin/httpd`, 2.4.67 on the development Mac, read 2026-12-04), which can serve TLS and pass requests on; but
pairing, accounts and the check of every credential would then be scripts run by Apache, written in bash, on the one
surface that faces the network, and Apple has taken runtimes out of macOS before (PHP in macOS 12, Python 2 in
12.3), so a part Auster leaned on could go in a macOS update. So the front door is compiled: a single file, fetched
by the installer and the update like the engine: from a fixed address, checked against a sha256 the registry pins
(A3, D3.10), kept beside the engine under the data root, and started by a launch agent of its own.

**FD1, the language. Recommended: Go, with its standard library only.** An HTTPS server, a reverse proxy that
streams, TLS and a strong random source are all in Go's standard library (`net/http`, `net/http/httputil`,
`crypto/tls`, `crypto/rand`), so no third party's code runs in the one program that faces the network, and there is
nothing to vet beyond the toolchain. Go builds can be made reproducible (`-trimpath`, a pinned toolchain, no
`cgo`), so the release gate can build the tag again and compare the sha256 with the registry's, and anyone can.
It builds for Windows and Linux too, which `SPEC.md` keeps in view. The alternative is Swift: Apple's own language,
with the Keychain at hand and MLX's Swift API for the "engine inside one native app" of the long run (`SPEC.md`,
fewest parts); but Swift has no HTTP server of its own, so the front door would rest on SwiftNIO, a package of
Apple's that the project would pin and vet, and its builds are harder to make byte for byte the same. Go is on the
development Mac only, never the household's.

**FD2, signing. Recommended: none beyond what the linker gives, for now.** `SPEC.md` assumed the front door needs
the owner's Apple Developer account. It does not need it to run: the engine Auster installs today (`b12359`, in the
data root's `engines/`) is signed only ad hoc by its linker (`codesign -dv`: `Signature=adhoc`,
`flags=0x20002(adhoc,linker-signed)`), carries no quarantine attribute because `curl` fetched it, and runs under
launchd every day (read 2026-12-04). Go's linker is expected to sign the same way for Apple silicon (to confirm in
M6). What a Developer ID signature would add is a name on the program; the registry's sha256, the tag and a
reproducible build already say where it came from. Signing and notarizing come when something is downloaded by a
browser and double-clicked: phase 7's apps. M6 confirms the front door starts under launchd like the engine; if it
does not, FD2 is reopened.

## 6. Encryption: how a device comes to trust the Mac (FD3, FD4)

A browser encrypts only to a certificate it trusts, and an iPhone trusts nothing a Mac makes up until a person says
so (`SPEC.md`). That holds for a browser. An app is different: it can be told which certificate to accept. Four
ways, of which the owner picks one:

| | Way | What the household does | What it costs |
|---|---|---|---|
| A | **The Mac's own certificate authority,** made at install, limited by name constraints to `.local` names and private addresses (M1). It signs the front door's certificate, and signs a new one whenever the Mac's name or address changes | Once a device: a profile installed, then trusted in Settings (M2 counts it) | A step in Settings with warnings meant to frighten, once a device. The authority's key is on the Mac (0600, beside the other keys), and if it leaked, it could impersonate any `.local` name or private address to devices that trust it, which the constraint bounds and M1 measures |
| B | **A publicly trusted certificate** for a name per Mac under a domain of the project's, with DNS answering that name with the Mac's private address, as some media servers do | Nothing: browsers trust it | The project runs a DNS and certificate service that every household's Mac depends on to renew (every few months); every Mac's name is published in the public certificate logs; the Mac talks to the project's service, against principle 1 of the local layer; and routers that block private addresses in public DNS (rebinding protection) break it |
| D | **An Auster app on the device accepts the Mac's own certificate,** whose fingerprint the pairing code carries: the app scans, keeps the fingerprint with the credential, and shows the chat page in a web view that trusts that certificate alone. No authority, nothing in Settings. An app's web view can be handed such a certificate by its delegate (Apple's developer forums; M9 measures it on the iOS of the day) | The app installed once, then one scan; iOS asks once to allow the local network | A client in phase 4, against the order of 2026-12-01, though a thin one: a scanner and a web view. The Apple Developer Program, and Apple's review, for anything beyond the owner's own devices. A device without the app (Android, a guest's laptop) still needs A or C. Signing the Mac's own program does nothing here: that tells macOS who made a program, not a phone which server to trust |
| C | **No browser encryption in phase 4:** pairing over plain HTTP on the home network, TLS only for clients that pin the Mac's certificate from the pairing code (the test client, phase 7's apps); A offered later as an option an admin may require | Nothing beyond pairing | The household's conversations stay readable on the network until phase 7, which phase 4 was meant to end |

**Decided (owner, 2026-12-04): A now, D in the near term.** The owner first found A as written "a bit kludgy"; in a
browser there is no way round its step but B, which breaks "nothing leaves the Mac" and makes every household depend
on a service the project must keep running, and C leaves the conversations readable. D is the clean one, and what A
stands in for. So phase 4 builds A, with its once-a-device step folded into the pairing scan (section 7) and counted
by M2 before the step's words and pictures are written; and the app comes next (section 6a), built on the same
pairing code, so that it replaces the step without a change to the server. An App Clip, which opens from a code with
nothing installed, looks closed to this: local networking in one is reported as restricted (Apple's developer
forums; not measured).

**FD4, the certificate's names.** The front door's certificate names the Mac's `.local` name and each address it
listens on (section 9), with a lifetime within Apple's limit for a certificate under a private authority (825 days,
by Apple's published requirements; to confirm in M1), and is made again by the front door's job when either
changes. Recommended: the pairing link uses the address, which the Camera and every browser reach without mDNS, and
the certificate carries both.

## 6a. The app, next (near term, its own plan)

**What it is:** a thin app for iPhone and iPad, and nothing more than it needs: it scans the pairing code, keeps the
credential and the fingerprint of the front door's key in the device's Keychain, and shows the engine's chat page
in a web view that trusts that one key (way D). No authority, nothing in Settings, no warning; iOS asks once to allow
the local network. A device without the app (Android, a guest's laptop) keeps A's step.

**When:** its own plan, written once phase 4's build is under way and M9 has measured it; built right after phase 4
is released, ahead of phase 7's clients. That moves one thin client ahead of the order of 2026-12-01, on the owner's
word of 2026-12-04; the launcher window, auster.chat and the rest stay in phase 7.

**What phase 4 does for it now,** so that the app needs no change to the server:
- the pairing code's link carries the certificate's fingerprint from the first release (`#<code>.<fingerprint>`),
  which a browser ignores and the app keeps;
- the credential works as a bearer token (section 11), and `docs/api.md` says everything the app uses;
- a renewed certificate keeps the front door's key, so the fingerprint in an app's Keychain, which is the key's, is
  not broken by a new address;
- M9 runs during phase 4, so the app's plan starts from a measurement.

**What it needs that phase 4 does not:** the Apple Developer Program for anything beyond the owner's own devices, and
Apple's review; a privacy statement for the App Store; its own update path.

## 7. Pairing: one scan (FD5)

**At the Mac,** the admin runs `auster pair ACCOUNT` (or the Auster app's equivalent, later). It draws a code, as
`auster key show` does today, that holds a link:

`https://<address>:<port>/pair#<code>.<fingerprint>`

- **The code** is 128 random bits (as v0.1's keys: `au_key_new`, `openssl rand -hex 16`), good for one use and ten
  minutes, kept on the Mac only as its hash. It travels after `#`, so the browser never sends it in a request line,
  a log or a `Referer`; the pairing page's own script reads it and posts it. The fingerprint after it is the front
  door's public key's, which a browser ignores and the app of section 6a keeps.
- **The device** opens the link from the Camera's banner, which now does the right thing: opening a link is what the
  Camera offers on every device (section 16's finding). The front door checks the code, makes the device's
  credential, sets it (FD5) and sends the browser to the chat page. Nothing is typed.
- **The Mac's screen** says which device paired, by the name the device gives (its browser's, until the admin renames
  it), so a code read by the wrong phone is seen at once and revoked.
- **A device that does not yet trust the Mac** (FD3 A) cannot open an `https://` link to it. So the code's link goes
  first to a plain-HTTP page on a second port that serves nothing but this step: it tests the HTTPS address with a
  request; if trusted, it moves on to `/pair` with the code; if not, it offers the profile and the steps, then moves
  on. The profile served over plain HTTP could be swapped by someone on the network, so the page and the Mac's
  screen both show the authority's short fingerprint, and the plan's check decides whether that is enough (section
  12).
- **The Mac's own browser** needs no scan: `auster open` (and the Auster app) makes a code and opens the link at
  `127.0.0.1`, where the front door also listens without TLS (a loopback address is a secure origin to browsers).

**FD5, the credential in a browser. Recommended: a cookie,** `Secure`, `HttpOnly`, `SameSite=Strict`, holding a
256-bit credential, with no expiry until revoked. The chat page never sees it, so the page's own key setting stays
empty, nothing about the page's insides is assumed, and the code the model writes and the page runs in its sandbox
(`docs/phase-2.md`, section 16) cannot read it. The other way, writing the credential into the page's own stored key,
ties the front door to how one version of the engine's page stores it. A client that is not a browser sends the same
credential as `Authorization: Bearer` (section 11).

## 8. Accounts, devices and the admin (FD6, FD7)

- **An account is a person,** or the household, for a device several people share (LD2). An account has devices;
  each device has its own credential, so a lost phone is revoked alone, and removing an account revokes all of its
  devices at once.
- **Ids are opaque and minted; names are labels** (as `keys/<id>` and `keys/<id>.name` already are). Renaming an
  account or a device changes one label file and nothing else. Credentials are kept on the Mac only as hashes, so a
  copy of the data root opens nothing.
- **The admin is whoever is at the Mac,** as today: every command that changes an account runs in Terminal on the
  Mac, or over SSH, which already needs the Mac's own account. No admin page faces the network in phase 4.
- **Commands** (names to settle at the build, FD7): `auster account add NAME`, `auster account remove NAME`,
  `auster pair ACCOUNT`, `auster device rename OLD NEW`, `auster device revoke NAME`, and `auster status` listing
  accounts and their devices. Not `auster person`, so as not to be confused with `auster people N`, the number of
  people at once (`au_cmd_people`). `auster key add`, `revoke`, `show` and `copy` go.

**FD6, a shared device.** Recommended: paired to the household account. What a shared device asks is nobody's in
particular, so when memory comes, it sees only what the household shares. Telling people apart on one shared iPad
(a picker on the page, a short PIN) is left to memory's plan, which is the first thing that needs it.

## 9. Where it listens (FD8)

`SPEC.md` leaves this to this plan: once Auster's own program faces the network with pairing and encryption, where
it listens can become the admin's preference. **Recommended for phase 4: the rule as it is,** applied by the front
door instead of the engine: the home network whose router was recorded (BD9), found by its port
(`docs/plans/home-network.md`), or any network with v0.1.2's `auster network --any`. With credentials that pairing
alone gives, and TLS, `--any` loses most of its warning (the keys and the conversation are no longer readable on a
café's Wi-Fi), so its words change. A range of addresses, several networks and an office's needs wait for the
office profile; nothing in this plan makes them harder.

## 10. What changes in v0.1's parts

| Part | Today (`d715993`) | With the front door |
|---|---|---|
| The engine job (`common/auster-engine`) | `--host "127.0.0.1,$ADDR"`, `--api-key-file ../keys/engine.keys` with every device's key, `--cors-origins` | `--host 127.0.0.1`; the key file holds the front door's key and Auster's own; the home-network rule moves to the front door's job |
| A new job, the front door's | | Starts the front door when the rule allows, as the engine job starts the engine today; renews its certificate when the name or address changes |
| The check job (`common/auster-check`) | Probes the engine at `127.0.0.1` with Auster's own key | The same, and one request through the front door, so a front door that is down is noticed and named |
| Keys (`au_key_*`, `au_cmd_key_*`) | A key per device, pasted or copied | Accounts and devices (section 8); credentials kept as hashes |
| The installer (`common/driver.sh`) | The port chosen from 8484 (`au_port`); the address shown as `http://` | The front door fetched and checked; the authority and certificate made; the account of the admin made; the first device paired at the end, by its code |
| The guide | Phones and iPads: the Camera, the key, the page's settings | One scan; under FD3 A, the once-a-device trust step with its pictures |
| The registry | `engine` and `build` lines | A line for the front door, its version, address and sha256 (format decided at the build, A3's rules) |

## 11. The interface a client talks to, and the test client (FD9)

Phase 7 starts once "what a client talks to, which is pairing, credentials, the API and how it is versioned, is
written down as one document and has held through a release" (`SPEC.md`). This phase writes it, `docs/api.md`:

- `GET /pair` and `POST /pair`, the code for a credential;
- the OpenAI-style API passed through (`/v1/chat/completions`, streamed or not; `/v1/models`, listing the recipes the
  credential may use, by their public ids);
- `GET /auster/v1/whoami`, the account and device a credential names, by their labels;
- the version: a path prefix for Auster's own routes, and a header with the front door's version; a change that
  would break a client is a new prefix, and the old one is kept for a stated time.

**The test client** is a bash script in the suite, using the `curl` macOS ships, with the Mac's certificate (or its
authority's, FD3) as its only trust: it pairs, keeps its credential, chats over TLS with an answer streamed, and is
refused once its device is revoked (`SPEC.md`, the guard agreed 2026-12-01).

**FD9, an app on a real iPhone or iPad before phase 7.** Recommended: the Shortcuts app as the probe (M8), which
sends requests with headers as an app would and honors the device's trust settings, so iOS's rules for a client
that is not a browser are met without building an app; a real app waits for phase 7.

## 12. Security

What the front door must hold, each with a test in section 15:

- **Only a paired credential gets an answer.** No credential, an unknown one, a revoked one: refused, with the same
  words, before anything reaches the engine. `/health` stays open, as the engine's is.
- **The engine is not on the network.** Its port answers on `127.0.0.1` only; its key never leaves the Mac.
- **Codes are short-lived and one-use;** wrong codes are refused alike, and a burst of them slows the pairing page.
  No code or credential is written to a log or a record except as a hash (`docs/conventions.md`, logs).
- **Requests from another site are refused:** the cookie is `SameSite=Strict`, the front door sends no permissive
  CORS header, and it answers only to a `Host` that is one of its own names or addresses, which defeats DNS
  rebinding.
- **The authority's key** never leaves the Mac and is never in a log, a report or a backup Auster makes; name
  constraints bound it (M1).
- **The profile served over plain HTTP** is the one weak link of FD3 A: someone on the network during a pairing
  could offer their own. The fingerprint on both screens is the guard proposed; the check weighs it against
  delivering the profile another way (AirDrop from the Mac, or the Mac's own screen).
- **What the front door logs** is what the engine's log holds today and no more; never a question, an answer, a
  code or a credential.

## 13. Moving a v0.1 Mac to the front door (FD10)

The update that brings the front door changes how every device reaches the Mac: a new scheme (`https`), so the
browser sees a new origin. **Conversations live in the browser, by origin** (`docs/phase-2.md`, section 16): each
device's conversations stay with the old `http://` address and are not shown at the new one. The update's question
says so before the yes. Recommended (FD10): a clean move. The update fetches the front door, makes its certificate
(and the authority, under FD3 A), moves the engine to `127.0.0.1`, keeps `keys/` aside untouched for a rollback, and
ends by drawing a pairing code for the admin's account; each device pairs once. The release is **v0.2.0**: the first
version that is not a drop-in update.

## 14. Decisions for the owner

| | Question | Recommended |
|---|---|---|
| FD1 | The front door's language | Go, standard library only, built reproducibly (section 5); not Swift with SwiftNIO, not the Apache macOS ships with bash behind it |
| FD2 | Signing with the Apple Developer account in phase 4 | No: ad hoc, as the engine is today, measured to run; signing with phase 7's apps |
| FD3 | How a device comes to trust the Mac | **Decided (owner, 2026-12-04):** A now, the Mac's own authority trusted once a device; D, the app, in the near term (section 6a) |
| FD4 | The certificate's names, and what the pairing link uses | Both the `.local` name and the address; the link uses the address |
| FD5 | The credential in a browser | A `Secure`, `HttpOnly`, `SameSite=Strict` cookie |
| FD6 | A device several people share | Paired to the household account; telling people apart on it waits for memory |
| FD7 | The admin's commands | Section 8's: `account`, `pair`, `device`; the `key` commands go |
| FD8 | Where it listens | The rule as it is (BD9 and v0.1.2's setting), applied by the front door; ranges and offices later |
| FD9 | An app on a real device before phase 7 | Settled by FD3: the app of section 6a, right after phase 4; M8 and M9 measure first |
| FD10 | Moving an installed Mac | A clean move in v0.2.0: every device pairs once; old conversations stay at the old address |
| FD11 | When section 4's measurements run | First, before the build: they change nothing installed, and M2's count shapes the trust step's words |

## 15. Tests

Outcome-based, as in v0.1: each test fails for the reason given when its mutant is applied, and passes again
without it. The front door's own tests run its binary against a stub engine (a script on `127.0.0.1` that answers
as `llama-server` does, streamed), under the suite's bare PATH (T98); the program's unit tests run with its
toolchain on the development Mac, not in `tests/run.sh`.

| Test | What it shows | Mutants |
|---|---|---|
| Pairing, happy path | The test client posts a fresh code, gets a credential, and a streamed answer arrives over TLS, chunk by chunk | (a) the credential not checked; (b) the stream buffered to the end |
| A code, used twice or late | A second use, and a use after ten minutes, are refused alike; the first device still works | (a) codes not marked used; (b) the expiry not compared |
| Revoke, at once | A revoked device is refused on its next request with no engine restart; another device's streamed answer, under way, finishes | (a) revoke restarts the engine; (b) the revoked hash still accepted |
| Remove an account | Every device of that account is refused; the household's are not | (a) only the first device revoked |
| Nothing kept in the clear | After pairing and chatting, no code or credential appears in any record or log under the data root; credentials are there as hashes | (a) the credential written as is |
| The engine off the network | With the front door installed, the engine answers on `127.0.0.1` only; a request to its port at the Mac's address is refused | (a) the engine job's `--host` left as v0.1's |
| Another site, another name | A request with a foreign `Origin` gets no CORS permission; a `Host` that is not the front door's own is refused | (a) the `Host` check removed; (b) `Access-Control-Allow-Origin: *` |
| The certificate | It chains to the Mac's authority, names the `.local` name and the address, and is made again when the address changes | (a) the address left out; (b) no renewal on a change |
| The plain-HTTP port | It serves the trust step and the profile, and nothing of the API | (a) the API reachable there |
| The update from v0.1.3 | Fixture Mac: the update moves the engine to `127.0.0.1`, keeps `keys/` aside, and ends with a code; `auster rollback` puts v0.1's engine and keys back | (a) `keys/` deleted; (b) rollback leaves the engine on `127.0.0.1` |
| The check job | A front door that is down is named in `auster status` and the check's notification, while the engine is up | (a) the probe through the front door skipped |
| Reproducible | Built twice from the tag on the development Mac, the binary's sha256 is the registry's (the release gate's question) | (a) a build stamp with the time |

## 16. Exit criteria

1. FD1 to FD11 answered by the owner (FD3: 2026-12-04); section 4 measured and written up in `docs/phase-4.md`, M2's
   count beside the baseline's, before the trust step's words are written.
2. This plan checked (`check it`), with its fixes folded, before the first commit of the build.
3. Every test in section 15 passes, each mutant seen red, and the whole suite green.
4. `docs/api.md` written, and the test client using only what it says.
5. **The ease check, the last gate (section 1).** On the development Mac, on the owner's word, with an iPhone and an
   iPad that have never seen Auster: someone in the owner's household other than the owner adds each from what the
   screens say alone, every action and warning counted and written in `docs/phase-4.md`. It passes only if pairing
   is one scan with nothing typed and no trap, a device's first time (the trust step included) takes fewer actions
   than v0.1's ten with no help, both devices answer over HTTPS at once, and one revoked leaves the other's answer
   finishing. A fail stops the release (section 1).
6. The guide's Phones and iPads page rewritten for one scan, built and looked at; the design gate.
7. Released as v0.2.0 through the update, `auster status` naming it, and its header turned as-built.

## 17. Phase, release and rollback

Phase 4, built next, ahead of phase 3's build (owner, 2026-12-04; the status line). Section 4 runs first, by hand
(FD11). Released as v0.2.0, through the
built-in update, with the update's question saying that each device pairs once. **Rollback:** `auster rollback`
gives back v0.1's programs; the update kept `keys/` and `keys/engine.keys` aside, so the engine listens on the network
again with the devices' old keys, and the front door's records stay unread until the next update. A household that
rolls back loses nothing it had before the update.

## 18. Not in this plan

Limits for each person, MLX builds behind the front door, and the escalation hook (phase 5). Memory, and usage
figures by person (after the front door). Reaching the Mac from outside the home. An admin page. Telling people
apart on a shared device. The clients (phase 7). An office's profile. Several Austers on one network.

## Review corrections (check it, 2026-12-04, pass 1): needs rework

Five independent reviews read this plan against `8d2684b`: architecture and rollout; security; platform facts, with
LibreSSL and macOS's own trust check run on a throwaway authority, deleted after; builder and test plan, with the
baseline run (the 16 test files around the engine job, the keys and `open` green, T70's five mutants red); and ease
for a household. Each blocker was read again in the code or its source before it was accepted. Four found that the
plan needs rework, one that it is build-ready with fixes. Most of section 14's decisions stand; what fails is the
trust step against the ease check, the pairing link's safety, and the mechanics a builder needs. Nothing is built
until the rework below is folded into the sections it names and a fitted re-check passes.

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

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-04 | 1, full | architecture and rollout; security; platform facts; builder and test plan; ease for a household | five agents, read only, and every blocker read again inline | Opus 5.5, five | `8d2684b` | needs-rework |

Key paths: `common/auster-engine`, `common/auster-check`, `common/auster` (`au_key_*`, `au_cmd_key_*`,
`au_cmd_people`), `common/driver.sh` (`au_port`), `registry.tsv`, `docs/plans/home-network.md`,
`docs/plans/local-layer.md`, `docs/phase-2.md` section 16.
