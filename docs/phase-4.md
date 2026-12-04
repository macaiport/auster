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
   passes the client's going on to the engine, and the engine stops.
5. **The paths the chat page calls,** from the prototype's log, for section 11's allowlist. The page was driven by
   hand through the plain HTTP listener: loaded, one question asked and answered, its Models screen opened, and
   reloaded. The counts are the page's own; the scripts' requests through the prototype are left out.

   | Path | Calls | What it is, and what it means for the allowlist |
   |---|---|---|
   | `GET /`, `/_app/immutable/…`, `/_app/version.json`, `/build.json`, `/favicon.ico`, `/favicon-dark.ico` | 1 to 2 each, one `/` a 304 | The page's own files, gzip only (M5) |
   | `GET /props` | 9 | The engine's settings for the page. Its `model_path` is the model file's full path, which names the Mac user's account; it is there with `--alias` too, as Auster's engine job runs it. So the front door passes `GET /props` with `model_path` removed |
   | `GET /v1/models` | 2 | The model list. With `--alias` it holds no path; without, every name in it is the path. The plan already rewrites it (section 11) |
   | `POST /v1/chat/completions` | 1 | The answer, streamed |
   | `POST /v1/streams/lookup` | 3 | **Not in section 11's list.** What it returns, and whether one device could reach another's stream through it, is to be read in the engine's source before it is allowed |
   | `GET /tools`, `POST /tools` | 2 each | 403 from the engine, whose built-in tools are off; the page asks anyway. The front door can refuse them as the engine does |
   
   Checked beside it, on a test engine started with `--alias` and a key: with no key, `/props`, `/v1/models`,
   `/models` and `/slots` each answer 401. With the key each answers 200, and only `/props` holds a home-folder
   path. **This reaches v0.1 today:** a device holding a household key can read the Mac user's account name in
   `/props`. That is small inside a household, but it should be gone before an office uses Auster. The front door
   removes it. `/slots`, which the page does not call, answers any key; what it shows was not read. The allowlist
   leaves it out.

**Still to measure in M6, with the owner:**
- **The firewall.** Turn macOS's firewall on (the owner's setting), then run the prototype listening on the
  Mac's home-network address, not loopback. Does macOS ask about it, and does it ask again after the prototype is
  rebuilt?
- **What the screen shows** while the job starts.

**What it says so far.**
- FD2 holds: the prototype runs under launchd with only the linker's signature, as the engine does.
- Go's proxy streams as FD1 read in its source, and it passes a client's going on to the engine.
- Two changes for the plan's next check (exit criterion 2), for the list in section 11:
  - `GET /props` passed with `model_path` removed;
  - `POST /v1/streams/lookup` read in the engine's source before it is allowed or refused.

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
