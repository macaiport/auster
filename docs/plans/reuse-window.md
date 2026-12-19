# The engine's reuse, hidden from other accounts

> **🔧 As-built (2026-12-17): built, on `main`; exit criteria 1 to 3 met, 4 (the server check against the real engine)
> is read at the release's update; seen passing on 2026-12-19 already, at the second Mac's install from `651ffd3` (`docs/phase-4.md`).** Commit `24a7c76`; four older mutants
> brought up to the lines it changed in `d0774f3`. Tracked by `SPEC.md`, item 2e. Deviations: **(1)** any failure of the
> front door's rewriting of an answer, the lookup's, `/props`' and `/v1/models`' too, is logged as "an answer of the
> engine's was refused" and answered 502 without the look for no-room, not only a cleaning's (one error type,
> `rewriteError`); **(2)** a stream's comment goes on as `:` alone, its text dropped (the engine's ping is `:` alone), a
> carriage return inside a line ends the answer, `data: ` must be followed at once by `{`, and a last line without its
> ending is judged and goes on without one; **(3)** a `from` that is not digits is refused on `GET` alone, `DELETE`
> ignoring it; **(4)** T285 has two rows the plan did not: a whole answer that is not JSON (502, logged as refused, no
> `no_room`; mutant T285o), and the stub engine's own answers checked to carry the fields, so that the cleaning's rows
> are not vacuous; the stub engine gains `garble` for it, and `door-helpers.sh` `DOOR_REUSE=1` for T172's run.
> **Measured:** the stub's chunk is 62 bytes without `reuse`, and 783 (the first, with `__verbose` and
> `prompt_progress`) and 441 with it; a `b12359` chunk is about 250 bytes without `timings_per_token` and about 507 with
> it (twice, not several times), so 4 MiB is about 16,800 chunks, some 16,000 tokens, before a replay from 0 is refused.
> On that refusal the engine's page (llama.cpp's `tools/ui/src/lib/services/chat.service.ts` at `b12359`, near line 724)
> marks the connection lost, says "Stream connection lost and could not be resumed", and stops; the text received stays
> on screen. Its own `from` is always at the end of a line. `b12359`'s whole answer has no `prompt_progress`, a stream's
> first chunk has.
> **Verify against:** `door/reuse.go`, `door/engine.go` (`chatBody`, `rewrite`, the error handler, `streamQuery`,
> `ownAnswers`), `door/routes.go`, `common/auster` (`au_tells`, `au_server_check`, `au_unanswered`, `au_checked`),
> `common/driver.sh` (`au_step13_check`, the programs' and the switch's checks), `tests/stub-engine.pl`,
> `tests/stubs/curl` (`door_answer`), `tests/stubs/frontdoor`, `tests/t285-door-reuse.sh`, `tests/t286-check-reuse.sh`.

> **Status: built (as-built above). check-it'd 2026-12-17 — build-ready-with-fixes (pass 2, the fold's read; its corrections
> folded the same day; Review log).** Owner, 2026-12-17, asked whether the front door's fix comes before v0.2.0 or after it: "Before v0.2.0". It
> is item 2e of the way to v0.2.0 (`SPEC.md`). The summaries plan (`summaries.md`, section 6, SU17) and the more-Macs plan
> (`more-macs.md`, section 8) require it first; this plan is the fix itself, built on its own.

## 1. What is open today

The household's Macs run one engine, and every account's devices ask it. After a request, the engine keeps that request's
prompt in its slot, and it reuses the longest matching opening for the next request that lands there. That reuse is what
keeps a long conversation quick, and it stays. **What goes is any way for one account to see it.** Today the front door
passes the engine's answers back to a device without touching them, and they say how much of the prompt was reused. Any
paired device can therefore send a guessed opening and learn whether the engine holds it: in practice, whether someone
asked something like that a moment ago, through another account. A device can also name the slot it wants. Only a paired
device can do this; nobody on the network without a credential can.

## 2. What the engine tells, read from its source at `b12359`

All paths below are in llama.cpp's `tools/server/`, at tag `b12359` (the engine every build uses).

**A request may set, per request** (`server-schema.cpp`):

| Key | Line | What it does |
|---|---|---|
| `verbose` | 19 | adds `__verbose` to the answer, carrying `tokens_cached`, `id_slot` and `timings` (`server-task.cpp:337`, `348`, `396` to `398`) |
| `cache_prompt` | 33 | whether this request may reuse a kept opening (`server-context.cpp:4122`) |
| `return_progress` | 39 | sends progress events while the prompt is read (`server-context.cpp:4355`, `4845`); each says how many tokens were reused, and how many events come tells it too |
| `sse_ping_interval` | 42 to 44 | a ping every so many seconds of silence (at least 1); while the prompt is read, the pings count its seconds, which is RW4's hint and nothing more |
| `n_cache_reuse` | 69 | how small a reused piece may be |
| `response_fields` | 80 | picks the answer's fields, and moves nested ones to the top (`generation_settings/n_predict` becomes `n_predict`) |
| `id_slot` | `server-context.cpp:5406` | the slot the request runs in |

`t_max_prompt_ms` is not read at `b12359` (its line, 74, is commented out). `timings_per_token` (22) puts `timings` on every
chunk, which then carry nothing but the writing speed once cleaned; it goes too (section 3, step 1), since each chunk's
`timings` makes an answer's raw bytes several times longer, and the engine keeps only 4 MiB of them for a replay.

**An answer carries** (`server-common.cpp:145` to `161`; `server-task.cpp`):

| Field | Where | Tells |
|---|---|---|
| `timings.cache_n` | `server-common.cpp:147` | tokens reused |
| `timings.prompt_n`, `prompt_ms`, `prompt_per_token_ms`, `prompt_per_second` | 149 to 152 | tokens read anew, and how long that took |
| `usage.prompt_tokens_details.cached_tokens` | `server-task.cpp:362` | tokens reused |
| `prompt_progress` (`total`, `cache`, `processed`, `time_ms`) | 234 to 240, on chunks at 1068, 1108, 1162, 1322 | tokens reused, and the reading's pace |
| `__verbose` | 397, 445, 514 | all of the above, with `tokens_cached` and `id_slot` |

The writing speed, `timings.predicted_n`, `predicted_ms`, `predicted_per_token_ms` and `predicted_per_second` (154 to 157),
and `draft_n` and `draft_n_accepted` (160, 161), tell nothing of reuse, and stay: Auster's own server check reads
`predicted_per_second` through the front door with the probe's credential (`au_rate`, `common/auster:950`; its request at
`:1000`), and the update depends on it. `usage.prompt_tokens` is the prompt's whole length, which the device sent, and stays.

**A kept answer** (`server-stream.cpp`): `GET /v1/stream?from=N` replays the engine's own bytes from byte `N` (456 to 493),
from a ring of 4 MiB (18), with no care for where a line begins; the lookup gives each answer's `total_bytes` (548), the
length of those raw bytes, which differs by a digit or so between a reused prompt and one read anew. The engine writes
chat answers as `data:` lines alone; `event:` lines belong to the other APIs (`server-common.cpp:1849`, `1869`), whose
paths the front door refuses. Its ping is `:` and a blank line (`server-context.cpp:5571`). No response header, error body
or `/props` field tells of reuse or of a slot's state (`server-http.cpp:439` to `449`, `755`; `server-common.cpp:135` to
`137`; `server-context.cpp:5712`, `5732`). `/health`, which the front door passes with its query and no credential
(`door/routes.go:201`), can say whether every slot is busy (`fail_on_no_slot`, `server-context.cpp:5884`): that is not reuse,
and is seen in an answer's wait anyway.

**The chat page** (`tools/ui/src/lib/services/chat.service.ts` at `b12359`) sends `return_progress` when it streams (1153),
`sse_ping_interval` of 1 (1154) and `timings_per_token` (1241). It reads `timings` and `prompt_progress` from each chunk
(637 to 657) for the figures under an answer, which Auster's page hides already (item 2b of the way to v0.2.0), and counts
how full the conversation is from `timings.prompt_n` and `cache_n`, or from `usage.prompt_tokens` when `prompt_n` is missing
(893 to 905). After a dropped connection it resumes with `from` set to the bytes it has received (592, 593, 945). It does
not read `total_bytes`, and neither does anything of Auster's.

## 3. The fix, in the front door

1. **The request.** `chatBody` (`door/engine.go:249`) removes the top-level keys `id_slot`, `cache_prompt`,
   `n_cache_reuse`, `return_progress`, `verbose`, `response_fields` and `timings_per_token` before the date line is added, and passes the rest
   as now; its signature does not change (callers `door/routes.go:258`, `door/door_test.go:102`). The engine then takes its
   own defaults: reuse on, as today; no progress events; no `__verbose`; a slot it picks; `timings` on the last chunk only.
2. **The answers** to `POST /v1/chat/completions` and `GET /v1/stream` (a kept answer replayed, `door/routes.go:268`; not
   its DELETE), when their status is 200, are cleaned (`door/reuse.go`, a file of its own, called from `e.rewrite` after
   the page files' early return). Every JSON object in them loses the keys `cache_n`, `prompt_n`, `prompt_ms`,
   `prompt_per_token_ms`, `prompt_per_second`, `cached_tokens`, `prompt_progress`, `__verbose`, `tokens_cached` and
   `id_slot`, wherever they are; **inside any `timings` object only the keys beginning `predicted_`, and `draft_n` and
   `draft_n_accepted`, are kept**, so that a key a later engine adds there is gone without anyone reading for it; and a
   `prompt_tokens_details` left empty goes too, removed after its children. Removal is by name at any depth, as
   `propsForDevice` removes `model_path` (`door/engine.go:414`), so that a field `response_fields` or `__verbose` moves
   does not slip by. Non-200 answers go on untouched: their bodies tell of no reuse.
   - **Streamed** (`Content-Type: text/event-stream`): the body is read line by line (`bufio`, `ReadSlice` until the line
     ends, however many reads that takes), and each `Read` returns one finished line, so that it goes on at once: Go's
     reverse proxy decides to flush every write after `ModifyResponse` and from the header (`reverseproxy.go:586`, `605`,
     `681` to `695`), and copies each `Read` as it returns (`738` to `760`). The `Content-Type` stays; `Content-Length` is
     removed and `ContentLength` set to -1. **A line goes on only if it is blank, begins with `:`, is `data: [DONE]`, or
     is `data: ` and one JSON object**, which goes on cleaned, on one line, without the encoder's newline, and with the
     line's own ending. Any other line, or one longer than `answerMax` (`door/engine.go:25`, 4 MiB), ends the answer
     there: the read fails, and the proxy cuts the connection. Nothing goes on unchanged by default.
   - **Whole** (any other type): read up to `answerMax` and cleaned as one JSON value; one that is not JSON, or larger,
     ends as a refused answer does today (`e.rewrite`'s error, which the proxy's error handler turns into 502). The error
     handler logs a cleaning's failure as that, not as "engine unreachable", and does not answer `no_room` for it.
   - **A replayed answer's offset is the front door's own.** `streamQuery` (`door/engine.go:209`) no longer passes `from`
     to the engine: the door always asks the engine from 0, cleans the stream as above, and leaves out the first `from`
     bytes of its own cleaned output, so that a device's count of the bytes it received stays true. Cleaning is a
     function of each line alone and gives the same bytes each time (Go's encoder sorts keys, and numbers are kept as
     written, `json.Number`), so a live answer and its replay agree byte for byte (the engine writes each to both, pings
     included, `server-stream.cpp:651` to `668`). The device's `from` is carried to `e.rewrite` in `reqInfo`
     (`door/engine.go:369`), since the query sent on no longer has it. A `from` that is present and not digits alone (at
     most 18) is refused by the door with 400, `invalid_request`, as its other refusals are (`apiError`); absent or empty
     is 0, as at the engine. A count taken from the old front door's bytes never meets a kept answer: the update that
     changes the door restarts the engine with it (`common/auster:1138` to `1151`), and kept answers do not outlive the
     engine. **The cost:** the engine keeps the last 4 MiB of an answer (`server-stream.cpp:18`), so once an answer's raw
     bytes pass that, the engine refuses a replay from 0 (its 400, `:467` to `477`, passed as it is), and that answer can
     no longer be resumed, where today it could from the device's own count. Without `timings_per_token` a chunk is a few
     hundred bytes, so that is an answer of many thousands of words; the builder measures the stub's and the engine's chunk
     sizes, and reads what the page does on that 400, before it is built.
   - **The lookup** (`/v1/streams/lookup`, `ownAnswers`, `door/engine.go:487`) loses `total_bytes` for a device.
   - `Accept-Encoding` is taken off the chat and `GET /v1/stream` requests, as for `/props` (`door/routes.go:246`), so that
     the answers come uncompressed; a compressed one is refused as today (`door/engine.go:359`).
3. **What it does not hide: the time to the first word.** A request whose opening the engine holds starts writing
   sooner; the engine's pings while it reads count the same seconds. That is a fainter hint, measured only with a
   stopwatch, and the guide is to say so (section 5). Holding every answer back to hide it would slow every answer, and is
   not done.
4. **What the page loses:** the percentage while a long prompt, such as a photo, is read; the page waits plainly instead.
   Its count of how full the conversation is falls back to `usage.prompt_tokens`, which is the same number. Re-encoding
   sorts an object's keys and writes U+2028 and U+2029 as escapes, which any JSON reader takes as the same text.

## 4. The check on the real engine, and the engine's next version

**RW3: the server check looks.** `au_server_check` (`common/auster:962`) gains a fifth outcome, `tells`: the 200 answer
that gave the speed carries a key of section 3, step 2, at any depth (a JavaScript for Automation walk, not `grep`, since
the answer's text could hold the words). The look is a flag set in the retry loop where the answer is read (`:1002`), which
breaks the loop at once; it takes effect **after** the two checks for an open server, so that an open server is still
stopped, and **before** what a pass does (the speed written, `jobs/previous` and the test's keys removed), so that the
rollback's material stays. `au_unanswered` (`:1168`) gets a branch with its own words for it, and the function's header
comment lists five outcomes. All six callers take it as they take a check not answered: `au_checked` (`common/auster:1176`,
for start and restart) and `common/driver.sh` at 1264 (install), 2197 (an update's test of a build), 2301 (programs), 2381
(`au_switch_check`, which ends with exit 4 naming `auster rollback`, nothing switched back) and 2432 (`au_update_check`).
The words: "The server answered, but its answer still says how much of the question the engine had kept, which one
person's devices must not see of another's. The front door did not take that out." `au_unanswered` leaves the caller's
sentence out for `tells`, as it does for no-room, and `au_checked` (`common/auster:1187`) leaves out its `auster status`
line the same way, since the start went well. At install (`common/driver.sh:1273`) the line "Its jobs stay loaded, so they
keep trying" is not said for `tells`; the line naming removal stays. Where a caller names `auster rollback` (2311, through
`au_programs_failed`, and 2390), that is the next step; elsewhere the words end with: "Please report this: `auster report`."

**What it catches** is a front door that does not clean: an old or broken one. It looks for the same names the door
removes, so it cannot see a field a later engine adds under a new name; inside `timings` the door's allow-list does. The
first update that carries the fix puts the new programs in and restarts the engine and the front door before any check
(`common/driver.sh:2277` to `2295`), so the check meets the new door; `bin/auster`'s look and the new door arrive in one
programs change.

**A new engine** is read again for request keys and answer fields that tell of reuse before any build uses it: a line is
added to `docs/release.md`'s gate paragraph (around line 258), beside the comparison of a new engine's `--help`.

## 5. Words

- **The guide** (`/privacy/`, written with item 5 of the way to v0.2.0, or the page that describes accounts if that comes
  first) is to say: "Each person's conversations are their own. Auster keeps one person's devices from seeing what the
  Mac's engine holds from another person's questions. One faint hint is left: an answer can start a moment sooner when
  someone asked something with the same opening just before."
- **`docs/api.md`, section 6** (the judged body, line 160): the seven keys taken off; the answers' fields removed and
  `timings`' allow-list; that `from` counts the bytes the device received, and a kept answer past 4 MiB of the engine's
  bytes is not replayed; that the lookup has no `total_bytes`; that re-encoded objects have their keys sorted. And the two
  sentences the build makes false: line 193 (the stream's query rebuilt from `conv_id` and `from`; now `conv_id` alone) and
  line 157 (`Accept-Encoding` taken off `/props`, `/v1/models` and the lookup; now chat and `GET /v1/stream` too). The
  comment on `streamQuery` (`door/engine.go:208`) likewise.
- **`CHANGELOG`**, at the release: the fix, in one bold sentence.

## 6. Tests

**The stub engine** (`tests/stub-engine.pl`) learns, while a file named `reuse` is in its directory (a presence file, as
`extra` is, since `setting` at line 46 takes digits only), to put on every chat chunk, on its last chunk, on a whole answer
(which today has no `timings`) and on a replayed one the fields of section 2 as `b12359` writes them, `predicted_per_second`
among them, and an unknown key inside `timings`; to send a ping, exactly `:` and a blank line, between chunks; to end its
replay with `data: [DONE]`; to honour `from` as the engine does, by bytes; and to send, when other files ask, a `data:` line
in two writes 100 ms apart, an `event:` line, a `data: {"error":…}` line, and a 400 and a 404 answer whose bodies each carry
`id_slot` and keys out of order, so that cleaning one would change its bytes. Without `reuse` it answers
as today, so that no other test changes.

**The stand-in front door** (`tests/stubs/curl`, `door_answer`) cleans the same keys as the real one, so that the install's
fixtures stay true of a released Auster with `tests/stubs/llama-server`'s answer (which carries `prompt_n` today, line 175);
a behaviour of the stand-in front door, given as `open` is (`tests/stubs/frontdoor`) and written by it into its
registration (`$STUB_ENGINE_DIR/doors/<port>`, a line `tells=1`) at each start, makes `door_answer` pass an answer
uncleaned, for T286; so it holds across the restarts that `auster start` and a programs change make. The stand-in cleans its
own engine's one answer shape (`tests/stubs/llama-server:175`) with `sed`, since the tests' PATH has no `jq`.

**T285, the front door** (against the stub engine that listens, with a paired device, as T263 does):

| What | Outcome | Mutant |
|---|---|---|
| The request | A body with the seven keys, `temperature`, `stream` and messages reaches the stub without the seven and with the rest, the date line and the prefixed `X-Conversation-Id` as before, and no `Accept-Encoding` | T285a: one of the seven kept |
| A whole answer | Reaches the device with none of the ten keys at any depth, no unknown key in `timings`, no empty `prompt_tokens_details`; `timings.predicted_per_second`, `usage.prompt_tokens` and the text as the stub sent them | T285b: whole answers not cleaned; T285c: only the top level cleaned; T285d: `timings` cleaned by name only |
| A streamed answer | Every `data:` line parses and has none of the ten; the words in order; `[DONE]` and the pings unchanged; the writing speed where the stub put it; a `data: {"error":…}` line arrives cleaned | T285e: streams not cleaned |
| A line in two writes | Arrives as one cleaned line | T285f: cleaning per read, not per line |
| A line the door does not know | An `event:` line ends the answer, and nothing after it arrives | T285g: the line passed on |
| It still streams | With the stub's three chunks 4 s apart (T172's way), the device has `word1` within 3 s | T285h: the stream read whole before it is passed |
| A replayed answer | With a kept answer running (T173's way), `GET /v1/stream` is cleaned as a streamed one; with `from` at several offsets, one of them inside a line of the stub's raw bytes, it gives exactly the cleaned stream's bytes from that offset, and none of the ten keys anywhere; a `from` of `-1`, `12abc` or 19 digits is refused with 400, and an empty one is 0 | T285i: `/v1/stream` left alone; T285j: `from` passed to the engine; T285n: `from` counted in the engine's raw bytes, not the door's cleaned ones |
| Text | Content with an emoji, `<`, `&` and U+2028, streamed and whole, equal once parsed | |
| Other statuses | The stub's 400 and 404 arrive byte for byte | T285k: errors cleaned too |
| The lookup | Has no `total_bytes` | T285l: `total_bytes` kept |
| The writing speed | `au_rate` (from `common/auster`, as T107 sources it) reads the stub's `predicted_per_second` from the whole answer through the door | T285m: `predicted_*` removed too |

**T286, the server check (RW3)**, with the install's stand-ins: with the stand-in door passing an answer uncleaned,
`au_server_check` ends at once as `tells`, the open checks still run, no speed is written and `jobs/previous` stays; an
update's switch ends with exit 4, naming `auster rollback`, with RW3's words; `auster start`'s check (`au_checked`) says
the same words without its `auster status` line; the install's words for `tells` do not say the jobs keep trying. With the stand-in door cleaning, as every other fixture, all is as today. Mutants: T286a (the check not
looking), T286b (the look after what a pass does), T286c (`au_unanswered`'s old words for it).

The suite's other door tests stay green: revocation mid-stream (T172), kept answers (T173), the guard on message parts
(T254), the date line (T263). **T172 is also run once with the stub's `reuse` file in place**, so that revocation is proven
on the cleaned path.

## 7. Exit criteria

1. T285 and T286 green, each of their mutants red, `tests/run.sh` and `tests/run.sh --mutants` green, the Go tests in
   `door/` green.
2. `common/frontdoor` rebuilt by `tools/build-frontdoor` from the sources and committed with them.
3. `docs/api.md` and `docs/release.md` changed in the same commit; the guide's sentence held for `/privacy/` (item 5).
4. The real engine: at the release's update on the development Mac (`docs/release.md`, step 5), the server check passes,
   which by RW3 shows that the front door in use cleaned a real engine's answer and that its writing speed was read. No
   other look at the real engine is needed: nothing here needs the GPU.

## 8. Rollback

The commit is reverted and the front door rebuilt; the next update carries the old one, with the old `bin/auster`, whose
check does not look. No record changes shape, and nothing a household has is touched.

## 9. Decisions

| | Question | Plan's answer |
|---|---|---|
| RW1 | The page's percentage while a long prompt is read | Given up: the count of progress events alone tells how much was reused, and the figures under an answer are hidden already |
| RW2 | Fields removed at known places, or by name anywhere | By name anywhere, since `response_fields` and `__verbose` move them; inside `timings`, an allow-list |
| RW3 | The server check failing when an answer still tells of reuse | Yes, as its own outcome taken as a check not answered (the engine is not stopped, since nothing is open to the network): it is the one check on the real engine, and it catches a front door that does not clean |
| RW4 | The time to the first word | Left, and the guide is to say so; hiding it slows every answer |
| RW5 | A replayed answer's `from` | Counted in the front door's cleaned bytes, the engine always asked from 0: anything else either leaks a line half read or breaks the page's resume; an answer past the engine's 4 MiB cannot be resumed |

## Review corrections (triple-check 2026-12-17)

Two lenses: security, correctness and the test plan (Fable, read only, against llama.cpp `b12359` and the door), and a
builder, which built the plan in a scratch copy and ran it (Opus). Both found the door's mechanism sound; the builder
measured it (the stream line by line, `word1` inside 3 s against a 4 s gap, T172, T173, T254 and T263 green on the trial
door). Folded:

- **`from` on a replayed answer** (the reader's blocker): a byte offset into the engine's raw bytes, passed through, let a
  device start mid-line, which the first draft's "every other line goes on unchanged" passed uncleaned; and once cleaned,
  the page's resume would land mid-line. Now the door's own offset (RW5), and an unknown line ends the answer.
- **RW3 as drafted turned every install fixture red** (the builder's blocker): the stand-in engine's answer carries
  `prompt_n`, and the stand-in front door passed it. The stand-in now cleans as the real one does. RW3 is a fifth outcome
  with words of its own at all six callers, placed after the open checks and before a pass's work; what it catches is a door
  that does not clean, not an engine's new field, for which `timings` now has an allow-list.
- **The lookup's `total_bytes`**, a raw length that differs by a digit with reuse, is taken off; nothing reads it.
- **The tests**: T172 is revocation (T254 is the guard on parts); "it still streams" measured T172's way, not by a race;
  rows for a split line, an unknown line, text, other statuses, the lookup, the replay's offsets, and T286 for RW3 apart.
- **The fold's read (pass 2):** build-ready with fixes, every new citation of the engine and the page right. RW5 takes
  resume away from an answer past the engine's 4 MiB, now said as its cost, and `timings_per_token` goes so that this is
  far off; RW3's words at the callers made honest for an answer that came; the stand-in's `tells` a behaviour it writes at
  each start, since `auster start` restarts it; the error bodies made so that cleaning them shows; `from` exact; T285n for
  the offset's arithmetic; `docs/api.md`'s two sentences the build makes false.
- **Smaller:** neither half alone closes it (the reader): without the request's keys a device steers the slot and probes
  with `cache_prompt`, and without the answers' cleaning `timings` and `usage` come by default.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-17 | Draft | | | Opus 5.5 | `50f0bf5`, llama.cpp `b12359` | Not yet checked |
| 2026-12-17 | 1 | Security, correctness and test plan; a builder | Two agents; the builder built and ran it in a scratch copy | Fable 5.2 and Opus 5.5; folded by Opus 5.5 | `ccc1565`, llama.cpp `b12359` | Needs rework (the reader), build-ready with fixes (the builder); folded |
| 2026-12-17 | 2, the fold's read | The fold against the door, `common/`, the stand-ins and the engine | One agent, read only | Fable 5.2; folded by Opus 5.5 | `23e3c48`, llama.cpp `b12359` | Build-ready with fixes; folded |

Key paths: `door/engine.go`, `door/routes.go`, `common/auster` (`au_rate`, `au_server_check`, `au_unanswered`),
`common/driver.sh`, `tests/stub-engine.pl`, `tests/stubs/curl`, `docs/api.md`, `docs/release.md`.
