# Phase 4: the front door, measured by hand

Findings for `docs/plans/front-door.md`, section 4, which are measured before the build (FD11). The scripts are in
`scripts/phase-4/`. The runs' folders are in `~/Library/Developer/Auster/phase-4/`, outside the repo and excluded
from Time Machine (`CLAUDE.md`, "Places outside the repo"). Nothing of the installed Auster is changed. The test
engines and the prototype use test ports on the loopback address. The engines run on the CPU alone
(`--device none`), so they run beside the household's engine without touching the GPU, and no test needs it
stopped.

| | Status |
|---|---|
| M1 | On macOS, measured 2026-12-04 (the plan's row M1 holds the figures). In the browsers: with the owner, since it needs the test root trusted on the Mac |
| M2, M3, M4, M8, M9 | With the owner's iPhone and iPad (owner, 2026-12-04: "I'll plan the other ones for tomorrow") |
| M5 | **Measured 2026-12-04**, below |
| M6 | **Measured 2026-12-04**, below, except the firewall's half, which needs a listener on the home network and someone at the screen |
| M7 | If an Android phone is at hand |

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

`scripts/phase-4/m6-proto.sh start` builds it with go1.27.4 (`CGO_ENABLED=0`, `-trimpath -buildvcs=false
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
   removes it. `/slots`, which the page does not call, answered here because this test engine was started without
   `--no-slots`; Auster's engine job passes `--no-slots`, so on a household's Mac it answers 501 (`docs/phase-1.md`).
   What it shows is read below. The allowlist leaves it out.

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

**The choice this leaves for the plan's next check** (not decided here):
- **Pass the three stream paths, each device's ids kept apart.** The front door puts the device's own identity in
  front of the id, in the header, in `conv_id` and in the lookup's body, and takes it off the lookup's answers, so
  one device cannot reach another's answer even holding its id. The page keeps its resume.
- **Or take resuming away.** The front door drops `X-Conversation-Id` and refuses the three paths, so an answer
  stops when its device goes away, as item 4 measured, and frees its slot; an answer is lost when a phone sleeps
  mid-answer. How the page takes the refusals is to be seen.

**Still to measure in M6, with the owner:**
- **The firewall.** Turn macOS's firewall on (the owner's setting), then run the prototype listening on the
  Mac's home-network address, not loopback (`devices.sh start`, then `devices.sh rebuild`). Does macOS ask about
  it, and does it ask again after the prototype is rebuilt?
- **What the screen shows** while the job starts.

**What it says so far.**
- FD2 holds: the prototype runs under launchd with only the linker's signature, as the engine does.
- Go's proxy streams as FD1 read in its source, and it passes a client's going on to the engine, which stops
  unless the request asked for its answer to be kept (the chat page's always do).
- Two changes for the plan's next check (exit criterion 2), for the list in section 11:
  - `GET /props` passed with `model_path` removed;
  - resumable streaming (`POST /v1/streams/lookup`, `GET` and `DELETE /v1/stream`): passed with each device's ids
    kept apart, or taken away (read in the engine's source, above).

## Removals (section 4 asks for each)

- **Keys.**
  - Each test root's key was deleted as soon as it had signed.
  - Each run deleted its server key and the engine's test key when it ended: M5's two runs, M6's run, and the
    `--alias` check.
  - The run folders hold certificates, logs and summaries, and no key.
- **Launchd jobs.** `local.auster.test-m6` and `local.auster.test-m6-engine` were booted out. Neither is loaded,
  and no test engine is running.
- **Profiles and trust.** No profile was installed and no root trusted anywhere. M5 and M6 trust the test root only
  in each client's own command.
- **The scratch folder** stays until section 4 is measured, then is removed (`CLAUDE.md`).
