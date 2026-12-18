# The engine's reuse, hidden from other accounts

> **Status: planning only. Not yet checked; checked before anything is built.** Owner, 2026-12-17, asked whether the front
> door's fix comes before v0.2.0 or after it: "Before v0.2.0". It is item 2e of the way to v0.2.0 (`SPEC.md`). The
> summaries plan (`summaries.md`, section 6, SU17) and the more-Macs plan (`more-macs.md`, section 8) require it first; this
> plan is the fix itself, built on its own.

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
| `n_cache_reuse` | 69 | how small a reused piece may be |
| `response_fields` | 80 | picks the answer's fields, and moves nested ones to the top (`generation_settings/n_predict` becomes `n_predict`) |
| `id_slot` | `server-context.cpp:5406` | the slot the request runs in |

`t_max_prompt_ms` is not read at `b12359` (its line, 74, is commented out). `timings_per_token` (22) only puts `timings` on
every chunk, and stays.

**An answer carries** (`server-common.cpp:145` to `157`; `server-task.cpp`):

| Field | Where | Tells |
|---|---|---|
| `timings.cache_n` | `server-common.cpp:147` | tokens reused |
| `timings.prompt_n`, `prompt_ms`, `prompt_per_token_ms`, `prompt_per_second` | 149 to 152 | tokens read anew, and how long that took |
| `usage.prompt_tokens_details.cached_tokens` | `server-task.cpp:362` | tokens reused |
| `prompt_progress` (`total`, `cache`, `processed`, `time_ms`) | 234 to 240, on chunks at 1068, 1108, 1162, 1322 | tokens reused, and the reading's pace |
| `__verbose` | 396 to 398, 445, 514 | all of the above, with `tokens_cached` and `id_slot` |

The writing speed, `timings.predicted_n`, `predicted_ms`, `predicted_per_token_ms` and `predicted_per_second` (154 to 157),
tells nothing of reuse, and stays: Auster's own server check reads `predicted_per_second` through the front door with the
probe's credential (`au_rate`, `common/auster:950`; its request at `:1001`), and the update depends on it.
`usage.prompt_tokens` is the prompt's whole length, which the device sent, and stays.

**The chat page** (`tools/ui/src/lib/services/chat.service.ts` at `b12359`) sends `return_progress` when it streams (1153)
and `timings_per_token` (1241). It reads `timings` and `prompt_progress` from each chunk (637 to 657) for the figures under an
answer, which Auster's page hides already (item 2b of the way to v0.2.0), and counts how full the conversation is from
`timings.prompt_n` and `cache_n`, or from `usage.prompt_tokens` when `prompt_n` is missing (893 to 905).

## 3. The fix, in the front door

1. **The request.** `chatBody` (`door/engine.go:249`) removes the top-level keys `id_slot`, `cache_prompt`,
   `n_cache_reuse`, `return_progress`, `verbose` and `response_fields` before the date line is added, and passes the rest
   as now. The engine then takes its own defaults: reuse on, as today; no progress events; no `__verbose`; a slot it picks.
2. **The answers** to `POST /v1/chat/completions` and `GET /v1/stream` (a kept answer replayed, `door/routes.go:268`), when
   their status is 200: every JSON object in them loses the keys `cache_n`, `prompt_n`, `prompt_ms`,
   `prompt_per_token_ms`, `prompt_per_second`, `cached_tokens`, `prompt_progress`, `__verbose`, `tokens_cached` and
   `id_slot`, wherever they are, and a `prompt_tokens_details` left empty goes too. Removal is by name at any depth, as
   `propsForDevice` removes `model_path` (`door/engine.go:414`), so that a field the engine moves does not slip by.
   - **Streamed** (`Content-Type: text/event-stream`): the body is read line by line, and each line that is `data: ` and
     a JSON object goes on as that object, cleaned, on one line; every other line (`data: [DONE]`, a blank line, a
     comment such as a ping) goes on unchanged. Each line goes on the moment it is whole: Go's reverse proxy writes an
     event stream through at once, and the reader returns what it has rather than filling a buffer. A line longer than
     `answerMax` (`door/engine.go:25`, 4 MiB) ends the answer there.
   - **Whole** (any other type): read up to `answerMax` and cleaned as one JSON value; one that is not JSON, or larger,
     ends as a refused answer does today (`e.rewrite`'s error, which the proxy's error handler turns into 502).
   - `Content-Length` is set anew or removed, and `Accept-Encoding` is taken off both requests, as for `/props`
     (`door/routes.go:246`), so that the answers come uncompressed; a compressed one is refused as today
     (`door/engine.go:359`).
3. **What it does not hide: the time to the first word.** A request whose opening the engine holds starts writing
   sooner. That is a fainter hint, measured only with a stopwatch, and the guide is to say so (section 5). Holding every
   answer back to hide it would slow every answer, and is not done.
4. **What the page loses:** the percentage while a long prompt, such as a photo, is read; the page waits plainly instead.
   Its count of how full the conversation is falls back to `usage.prompt_tokens`, which is the same number.

## 4. The engine's next version

These lists are true of `b12359`. A new engine is read again for request keys and answer fields that tell of reuse before
any build uses it: a line is added to `docs/release.md`'s gate paragraph, beside the comparison of a new engine's `--help`.
And **the update checks it on the real engine (RW3):** the server check's answer (`common/auster`, `au_server_check`)
must carry none of the keys of section 3, step 2. One that does ends the check at once, not passed, saying that the answer
still tells of reuse, and the run ends as for a check not answered: exit 4, naming `auster rollback`, with nothing switched
back by itself (`au_switch_check`, `common/driver.sh:2374` to `2394`). That answer is the one real engine answer a tool reaches; it comes through the new front door on every update.

## 5. Words

- **The guide** (`/privacy/`, written with item 5 of the way to v0.2.0, or the page that describes accounts if that comes
  first) is to say: "Each person's conversations are their own. Auster keeps one person's devices from seeing what the
  Mac's engine holds from another person's questions. One faint hint is left: an answer can start a moment sooner when
  someone asked something with the same opening just before."
- **`docs/api.md`, section 6** (the judged body, line 161): the six keys taken off, and the answers' fields removed.
- **`CHANGELOG`**, at the release: the fix, in one bold sentence.

## 6. Tests

One new test file, T285 (the next free number), against the stub engine that listens (`tests/stub-engine.pl`), with a paired
device, as T263 does. The stub learns, when the test asks for it by a file in its directory (as its other settings,
`tests/stub-engine.pl:46`), to put on every chat chunk, on its last chunk, on a whole answer and on a replayed one the
fields of section 2 as `b12359` writes them, a `data: [DONE]` line, and a comment line; without the file it answers as
today, so that no other test changes.

| What | Outcome | Mutant |
|---|---|---|
| The request | A body with the six keys, `timings_per_token`, `temperature`, `stream` and messages reaches the stub without the six and with the rest, the date line as before | T285a: one of the six kept |
| A whole answer | Reaches the device with none of the ten keys at any depth and no empty `prompt_tokens_details`; `timings.predicted_per_second`, `usage.prompt_tokens` and the answer's text as the stub sent them | T285b: whole answers not cleaned; T285c: only the top level cleaned |
| A streamed answer | Every `data:` line parses and has none of the ten; the words in order; `[DONE]` and the comment line unchanged; the writing speed where the stub put it | T285d: streams not cleaned |
| It still streams | With the stub's five chunks 200 ms apart, the device has the first chunk while the stub has not yet sent the third | T285e: the stream read whole before it is passed |
| A replayed answer | `GET /v1/stream` cleaned as a streamed one | T285f: `/v1/stream` left alone |
| The writing speed | `au_rate` reads the stub's `predicted_per_second` from the whole answer through the door | T285g: `predicted_*` removed too |
| The update's check (RW3) | With the server check's stand-in answer carrying `prompt_n`, `au_server_check` ends at once, not passed, with its reason, and the update ends with exit 4 naming `auster rollback`; without it, as today | T285h: the check not looking |

The suite's other door tests stay green: revocation mid-stream (T254), kept answers (T173), the date line (T263).

## 7. Exit criteria

1. T285 green, each of its mutants red, `tests/run.sh` and `tests/run.sh --mutants` green.
2. `common/frontdoor` rebuilt by `tools/build-frontdoor` from the sources and committed with them.
3. `docs/api.md` and `docs/release.md` changed in the same commit; the guide's sentence held for `/privacy/` (item 5).
4. The real engine: at the release's update on the development Mac (`docs/release.md`, step 5), the update's server check
   passes, which by RW3 shows the real engine's answer came through cleaned and its writing speed was read. No other look at
   the real engine is needed: nothing here needs the GPU.

## 8. Rollback

The commit is reverted and the front door rebuilt; the next update carries the old one. No record changes shape, and
nothing a household has is touched.

## 9. Decisions

| | Question | Plan's answer |
|---|---|---|
| RW1 | The page's percentage while a long prompt is read | Given up: the count of progress events alone tells how much was reused, and the figures under an answer are hidden already |
| RW2 | Fields removed at known places, or by name anywhere | By name anywhere, since `response_fields` and `__verbose` move them |
| RW3 | The update's server check failing when an answer still tells of reuse | Yes, as a check not answered (exit 4, rollback named; the engine is not stopped, since nothing is open to the network): it is the one check on the real engine, and it catches an engine whose answers changed shape |
| RW4 | The time to the first word | Left, and the guide is to say so; hiding it slows every answer |

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-17 | Draft | | | Opus 5.5 | `50f0bf5`, llama.cpp `b12359` | Not yet checked |

Key paths: `door/engine.go`, `door/routes.go`, `common/auster` (`au_rate`, `au_server_check`), `tests/stub-engine.pl`,
`docs/api.md`, `docs/release.md`.
