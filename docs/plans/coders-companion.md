# `coders-companion`: a second recipe, as a test of the server's design

> **Status: check-it'd 2026-12-02 — build-ready-with-fixes (pass 2), corrections folded.** Pass 1 found it needed
> rework; the rework was re-checked the same day. CD1, CD3 and CD4 decided by the owner the same day; CD2's principles
> set, its detail open (section 8). Devstral Small 2 taken as order 1 after section 5's first runs. The context range
> set by the owner on 2026-12-04 after the long-context run (CD5). Phase 3 (`SPEC.md`, "Phase 3 stays before the front
> door"). Kept small on purpose: the owner wants the front door soon (2026-12-01), and this phase exists for what it
> settles before the front door is designed, not as a finished coding product. Code is cited by function name, as it
> stands at commit `f2faa81`. Its tests are numbered at the build, after T150. The corrections of the check are folded
> into the sections below and listed at the end. Section 6a, Hermes Agent as an outside client, was added 2026-12-09
> after that check and is not yet checked.

## 1. Why

Everything in v0.1 has carried one recipe: the format, the registry, the capability rules, the recipe's test and the
update have only ever served the household's use, so what is household-only in them has never been tested. A second
recipe of a different shape shows it before the front door is built on top. Its other job is BD14, the one answer the
front door's plan waits on: whether a Mac ever serves more than one recipe, which decides whether the front door
guards one engine or routes between several.

## 2. The recipe

A coding model for one person's editor on the same Mac, the concept's `coders-companion`. Its shape differs from the
household's in every place v0.1 had only one answer:

| | Household assistant (v0.1) | Coders' companion |
|---|---|---|
| Who | up to four people, on their phones and iPads | one person, at this Mac |
| Where it serves | `127.0.0.1` and the Mac's home-network address | `127.0.0.1` only |
| A home network | needed at install, and checked at every start (BD9) | not needed: nothing asks about it |
| Context per person | 8,192 to 32,768 | 32,768 to 131,072, section C giving each Mac the most that fits (CD5) |
| The client | the engine's chat page | an editor's coding agent, through the OpenAI-style API with tool calls |
| A device's key | a QR code (B7) | `auster key copy`, this Mac's clipboard only (built for the app); never a QR code |
| Its test | household questions | code questions with fixed answers, and tool calls (section 4) |

**Candidates,** read on Mistral's pages by the check on 2026-12-02, and read again at the build (version, license,
the GGUF's source, the advised temperature):
- **Devstral Small 2** (`Devstral-Small-2-24B-Instruct-2512`), the concept's choice at its current version: 24B,
  Apache-2.0, a context of 256K by its card, temperature 0.15 in the card's examples. It is built on Ministral 3's
  architecture: 40 layers and 8 KV heads of 128, so 163,840 bytes of cache a token at f16, as Magistral Small's.
  Mistral publishes no GGUF of it, and its card links third parties' builds, so its tier is `endorsed`. llama.cpp
  needed a fix for this architecture (pull request 17945, merged 2025-12-12), which `b12359` holds: section 5 ran
  bartowski's build, made three days before the fix, and found it correct (`docs/phase-3.md`).
- **Devstral Small 2507,** the version before, for which Mistral publishes its own GGUF: tier `publisher`, a context
  of 128K. The choice between the two is CD3.
- **The household's own order 1, Mistral Small 4,** run on the same test as a control. If it passes the coding entry
  rule, a Mac that serves a household may need no second model for coding (BD14's option 5, below).

**Decided (owner, 2026-12-02, after section 5's first runs, `docs/phase-3.md`): Devstral Small 2 is the coding
recipe's order 1,** bartowski's Q4_K_M as measured there. It alone passed the entry rule's smallest form. Devstral
Small 2507 is not ordered: with its own template it made no tool calls. There is no order 2 for now.

The engine always passes a pinned chat template (`--chat-template-file`, B4). The coding build's is named and pinned
at the build; section 5 checks its tool calls, and whether BD20's date block comes back with it. No other family is
proposed: the concept's trust question about some publishers is not reopened here (CD3).

## 3. BD14: one recipe on a Mac, or several

**What is known.** On the development Mac (64 GB) the GPU limit is 53,084 MiB, 51.8 GiB (C1). Order 1 needs 45,136
MiB (44.1 GiB) at four people × 32K, leaving 7.8 GiB before the 1,024 MiB margin. A 24B model of this shape takes
about 13 GiB of weights and 160 KiB of cache a token (A6); with order 2's 665 MiB of working buffers, which a build
line carries at the recipe's largest setting (A6), that is about 18.6 GiB for one person at 32K and 23.6 GiB at 64K:
estimates, measured in section 5. So on a 64 GB Mac the coding model does not fit beside order 1. Beside order 2
(34,447 MiB) it misses by about 1.4 GiB at 32K, and C3's arithmetic fits it, by both of C3's rules, at about 22K a
person: the coding recipe's minimum context, set from section 5, decides whether option 3 helps a 64 GB Mac at all. A
128 GB Mac would hold it beside order 1 if its GPU limit is in the same proportion as the development Mac's, which is
not measured. An engine cannot see another engine's memory, and a pair over the limit broke both (`docs/phase-2.md`,
section 6), so section C's sum is the only guard. **Measured 2026-12-02** (`docs/phase-3.md`): both Devstrals need
18,686 MiB on the GPU for one person at 32K; beside order 2 they miss by 1,073 MiB at 32K and fit at 25,600 a person. **With the minimum set at 32,768 (CD5),
option 3 does not help a 64 GB Mac:** the coding recipe fits beside neither of the household's builds there.

| | Option | What it costs | Decided |
|---|---|---|---|
| 1 | One recipe per Mac, as v0.1 | nothing; the coding recipe is for a Mac that serves no household | **for phase 3** |
| 2 | Several installed, one served at a time | a household loses its assistant whenever someone codes | no |
| 3 | Several served at once when section C says they fit together; a second that does not fit is refused, saying what it would take | an engine job, a launchd label and a port for each recipe. The label `local.auster.engine` is frozen (D3.9), and the engine job and `au_ready` take the first `builds/r*/serving` they find, so both must pick by recipe id; `auster` commands that name the recipe | **the long-run answer, built when a Mac needs it** |
| 4 | One engine loading models on demand (router mode, `docs/phase-2.md` section 8) | a household's question can wait for a model to load (not measured in router mode; a launchd restart of order 1, the file in memory, took 3.9 s), and the two uses contend | no |
| 5 | The coding use served by the household's own build, when it passes the coding entry rule | a key and the editor's settings only; no second model in memory. The editor then holds a household key, valid on the home network | **if section 5 shows it** |

**Decided (CD1, owner, 2026-12-02: one recipe in phase 3, several expected later):** a Mac may serve several recipes
when section C says they fit together (option 3). The front door therefore routes each request from the start by the
recipe of its credential (a device's key is for one recipe), with one route in phase 4. It never routes by the
request's `model` field: that was the build id (`--alias`), which changes at every update or correction (A3), and since 2026-12-15
is `Assistant`, a name for people (this recipe's is to be chosen when it is built). The
plumbing of option 3 is built when a Mac needs a second recipe; it is not tied to MLX, which needs the front door's
guard (SPEC: MLX's own server has no keys), not several engines at once. Phase 3 keeps one recipe per Mac (option 1)
and builds the second recipe only. If section 5 shows the household's build passes the coding entry rule (option 5),
that is recorded for households, and the coding recipe is for a Mac that serves no household.

## 4. What changes in Auster

Only what the second recipe needs, with one recipe per Mac. **Every carrier fails closed:** a program older than this
phase that meets the coding recipe's records refuses them, and never serves the recipe on the home network. The
household's records keep their format 1, byte for byte, so a household Mac put back to v0.1.0's programs by `auster
rollback` still starts (T94).

- **The registry: a new kind, `recipe-loopback`,** with the fields of `recipe`, for a recipe that serves on
  `127.0.0.1` only. A Mac older than this phase passes over a kind it does not know, and with it every `order` that
  names the recipe (`common/registry-lib.js`: the kind check, then the `order` pass), so it never offers the recipe.
  `registry-lib.js` treats `recipe-loopback` wherever it treats `recipe` (the tiers, people and context checks, the
  recipe's state, the `order` pass, the report), and `registry.js`'s `recipe` report line gains the kind as a last
  field, which the driver reads before anything asks about the network. The gate (`tools/check-registry.js`) refuses
  one recipe id under both kinds and a `recipe-loopback` line whose people are not 1, and its rule that a new
  judgement goes below the release's lines covers the new kind. Changing where a recipe serves takes a new recipe id.
  Not chosen: a trailing field on `recipe`. A3 keeps a trailing field and does not read it, so an older Mac would
  serve the recipe on the home network, and a later line that left the field out would widen it.
- **The descriptor: `auster-descriptor 2`,** for such a recipe only: format 1's five lines, then a sixth, `serves`
  and `loopback`, tab-separated. It is written by the descriptor's one writer (`common/driver.sh`, at the install and
  the update), and read by the engine job, `auster` (and the driver, which sources it), the check job, and
  `common/updates.sh`'s own reader (`_auu_desc`), which without it reads the recipe as unknown and offers no update.
  An older engine job requires `auster-descriptor 1`, faults `engine-hash` and listens nowhere; an older `auster`
  finds a record of a newer format and refuses to write (`au_newer_records`, T95); an older check job reads no
  descriptor and probes nothing, which is safe but silent. Not chosen: a trailing field on the build, engine or
  model line, which older readers accept and ignore.
- **`builds/mac`** on such a Mac: `auster-record 2`, format 1's lines without `router`, the GPU limit and keep-awake
  read as now (the engine job's and the check job's `mac_read`, `au_mac_read`, `capability-lib.js`). An older reader
  refuses it (T95): a second guard. Its writers: `au_mac_write` at the install; `au_update_mac` at an update, which
  keeps keep-awake by its line's position today and must read it by its key; and `auster network`, which refuses on
  such a Mac. The household's `mac` stays format 1.
- **The install** (`common/driver.sh`): for such a recipe, no `au_home_network`, so no route, router or private
  address is needed and a VPN is no bar; the free port is found on `127.0.0.1` only; no people question; the server
  check on `127.0.0.1`; closing words with no home address.
- **The engine job** (`common/auster-engine`, B4): from the sixth line, `--host 127.0.0.1` alone and
  `--cors-origins http://127.0.0.1:<port>` only; its step 5, the home network, skipped, so no `not-home` or
  `no-network` start; `start`'s address `127.0.0.1`.
- **The server check** (`au_server_check`): for such a recipe it asks `127.0.0.1`, and requires that the engine
  listens on `127.0.0.1` alone, read from what listens on its port (`lsof`, which macOS ships) and not only from a
  request. An engine that listens anywhere else is stopped and recorded in `builds/stopped`, as an open server is,
  with a reason of its own, `listening`, which `au_stopped_read` and `auster status` learn (an older program reads it
  as stopped for a reason unknown).
- **The check job** (`common/auster-check`): for such a recipe, no address step and no `S_ADDRESS` notice. Its probe
  is on `127.0.0.1` already.
- **Commands:** `auster network` refuses, saying that the recipe serves this Mac only. The home-network branch of
  `auster open` never fires, since no `not-home` or `no-network` start is written. `auster people` already refuses
  more than the recipe's people, which the gate holds at 1.
- **The recipe's test** (`common/recipe-test.js`, A7): the coding test is an `auster-test` format 2 file, format 1's
  kinds and one more, a tool call, whose question carries a `tools` key. v0.1.0's reader refuses format 2, and an
  unknown kind or key, so it never passes the file by skipping a question. `auAsk` sends the question's `tools` and
  returns the reply's `tool_calls` with its text. The tool-call kind passes when the reply holds exactly one call, of
  type `function`, naming the function the question offers, whose arguments, a string, parse by `JSON.parse` to an
  object. The other questions are graded by the kinds A7 has (`exact`, `word`, `json`, `re` and the rest), such as
  what a short function returns or which line holds a bug. Nothing the model writes is run, and any tool name or
  arguments printed go through `auExcerpt`. The household's test stays format 1.
- **Keys:** nothing draws a QR code for such a recipe (`au_qr_show` is called by the first install, an update run
  that finishes an install, `auster key add` and `auster key show`); each points to `auster key copy` (this Mac's
  clipboard only, never Universal Clipboard, refused over SSH). `127.0.0.1` is not the
  barrier: any program or account on the Mac, and a web page by DNS rebinding, can reach the port. The key is, as for
  the household (its file 0600 in a 0700 root). The recipe's README says that an editor may sync its settings, key
  included; for this recipe a key off the Mac opens nothing.
- **Words:** the installer, `auster status` and the server check say "for one person on this Mac" where they now
  give a number of people on the home network. Also: the install question's address and plain-HTTP lines and its
  device prompt, `auster start` and `restart`'s "on the home network", and the check job's `S_OPEN`.
- **Unchanged:** section C's rules (its figures are new, and it reads `mac` in either format), the disk rule, the
  release gate, and the update's order: programs before builds (D3.6). Recording that they needed no other change is
  part of the result.

**Why no older program serves it on the home network:** the registry hides the recipe from it; the descriptor and
`mac` make it refuse; a first install runs its own release's programs (B3 step 2); an update installs Auster's
programs before it moves a build (D3.6); and `auster rollback` puts back one version of the programs,
`jobs/previous/`, which on a Mac serving the coding recipe already knew it, since the kind and its readers ship in
one release. Each of these is enough alone.

## 5. Measured before the order is set

By hand, with scripts in `scripts/phase-3/` and results in `docs/phase-3.md`, as phases 1 and 2 did. **The
household's engine is stopped for each run** (`auster stop`, the owner's): two engines over the limit break both
(`docs/phase-2.md`, section 6). **They run on the Studio now, on the iMac when it arrives, and many more runs follow**
(CD4, owner, 2026-12-02: "run now, run more soon, run a lot more after that"; the owner has ideas for the later
runs, which shape the local layer's evaluation tool). **The coding test file** (its questions, wants and
pass rule) is committed before the first run, and that commit is recorded in `docs/phase-3.md`, so that the entry
rule is not fitted to the results.

For each candidate, at one person:
1. Section C's figures from the engine's own report: weights on the GPU, working buffers, memory outside the GPU,
   cache per token, at 32K, 64K and 128K; and the context at which it fits beside order 2 on the development Mac.
2. Speeds: a prompt of about 8K and of about 32K read, and 128 tokens written after each, as phase 1 measured.
3. Tool calls: ten in a row, each graded by the tool-call kind. The replies are kept as the grader's fixtures, with
   verdicts made by hand.
4. The coding test twice at temperature 0, for repeatability (the household's test gave the same verdicts twice).
5. Mistral Small 4, the household's build, on the same test: option 5 holds when it passes the entry rule.
6. The engine's connections during the runs (`lsof`), for the entry rule's "private".

**Side by side** (owner, 2026-12-02): two candidates may run at once, when section C's sum fits and the household's
engine is stopped, to compare their answers on the same questions (quality, tool calls, repeatability), since one
engine's answers do not depend on the other's. Speeds and figures are taken one engine at a time, since each slows
the other (`docs/phase-2.md`, section 6). Comparing settings this way (context, quant, temperature, prompt, template)
is for the evaluation tool, later. Changing a model's weights (fine-tuning) would make a build no publisher made, and
is not in this plan.

On the iMac (M6, 32 GB), when it arrives: the same, for the smallest Mac Auster installs on (SPEC: 32 GB, 24 GB is
refused), which is also the concept's target for this recipe.

**Entry rule for a coding build** (CD2). The owner's principles (2026-12-02): a build is admitted when it is
**stable**, **operable on the hardware**, and **not malicious**, "or at least approved with emphatic awareness of
risk"; and, added the same day, **good at its job**, **licensed for its use**, **private**, and **shown, not
claimed**. The detail is open. The smallest form, which section 5 tests and which is the first part of the local
layer's curation policy (`docs/plans/local-layer.md`, C2):
- **Stable:** the coding test passed twice with the same verdicts, and ten tool calls in a row well-formed by the
  tool-call kind.
- **Good at its job:** the coding test passed by the pass rule committed before the runs. Stable says the answers
  repeat; this says they are right.
- **Operable on the hardware:** its figures measured as above, and section C giving it at least the recipe's
  minimum context on the Macs it is offered for.
- **Not malicious:** its file from the publisher, or a build the publisher's page links (tiers `publisher` and
  `endorsed`), pinned by sha256. Anything else only by the owner's approval, with the risk written beside it.
- **Licensed for its use:** its license, read on the publisher's page and carried on its `model` line, allows a
  household's use and an office's, with no clause Auster cannot keep (BD5). Both candidates are Apache-2.0.
- **Private:** it connects to nothing by itself (the reason `egress` withdraws a build, `docs/plans/withdrawn.md`):
  during the runs the engine only accepts connections on its port and opens none (`lsof`).
- **Shown, not claimed:** each line above is shown by Auster's own runs on the Macs the build is offered for, or for
  the file and the license by Auster's own reading of the publisher's page, and written in the findings
  (`docs/phase-3.md`). A publisher's benchmarks are not counted.

## 6. What the local-layer plan proposed for phase 3, weighed

- **The evaluation tool (C1):** phase 3 needs its measurements, not the tool. Measured by hand (section 5); the
  tool waits.
- **The curation policy (C2):** only the entry rule above. The rest waits.
- **The three agnostic replacements:** they are for a second engine. Phase 3 has none, so they wait for phase 5.

## 6a. Hermes Agent as an outside client (added 2026-12-09, not yet checked)

Placed in phase 3 by the owner (2026-12-09: "Yes, phase 3"), from issue 5, which says why Hermes gets no recipe and
which of its designs go to the local-layer and agents plans. The check is whether a widely used client the project did
not write works against Auster: phase 3 fits, since this recipe gives each person up to 131,072 tokens (CD5) where
Hermes, by its own documents as the issue cites them, needs at least 64,000, and its order 1 made 10 of 10 tool calls
(section 5, `docs/phase-3.md`); and phase 3 is built after the front door, so the check also asks whether such a
program can pair. What it measures, from the issue: what Hermes reads from the engine to decide its context (the whole
window or one person's share); its tool calls on this recipe's build; how much of a person's context its instructions,
tool schemas and memory take before the first question; replies that say something was saved while its memory file is
unchanged; and pairing. Hermes runs built from its source in a container, its data in a scratch folder and its web
search to outside services off, never through its own install script or compose file, and against the household's
engine only on the owner's yes. Sections 9 and 10 do not carry it yet: it is planned there, and checked, before the
build. A guide page, "Using Auster from Hermes", waits for the front door's release.

## 7. Not in phase 3

Editor integrations (phase 7). Several recipes served at once (later, when a Mac needs it, CD1), and limits for a
coding agent that shares a Mac with a household, which come with it. MLX (phase 5). Whether the coding recipe is
released, and to whom, is decided when the phase closes (`SPEC.md`). A sandbox for builds that fail the entry rule,
so that one can still be tried (owner, 2026-12-02; the concept's "trust-requires-sandbox" tier, `docs/concept.md`).

## 8. Decisions for the owner

| | Question | Decided (owner, 2026-12-02) |
|---|---|---|
| CD1 | BD14: a Mac serves several recipes when they fit, built when a Mac needs it, with the front door routing by the credential's recipe from phase 4 and one recipe per Mac in phase 3; or one recipe per Mac for good | **Agreed:** one recipe in phase 3, several expected later |
| CD2 | The entry rule for a coding build (section 5) | **Principles set:** stable, operable on the hardware, not malicious "or at least approved with emphatic awareness of risk"; then good at its job, licensed for its use, private, and shown rather than claimed. **The detail is open** |
| CD3 | Candidates: Devstral Small 2 (the newest, 256K, a third party's GGUF: `endorsed`) and Devstral Small 2507 (Mistral's own GGUF: `publisher`, 128K), both measured, with the household's build as a control only; or a second family | **Agreed.** After section 5's first runs: **Devstral Small 2 is order 1** (section 2) |
| CD4 | Where section 5 runs: the Studio with the household's engine stopped for each run, or the iMac | **Both, and more:** the Studio now, the iMac soon, a lot more runs after that |
| CD5 | The context a person (decided 2026-12-04, after the long-context run in `docs/phase-3.md`): 32,768 to 131,072, or 32,768 to 65,536 | **32,768 to 131,072,** section C giving each Mac the most that fits. Answers stayed right to 120K; a prompt of 120K takes about six minutes to read whole, which a person pays only when they send one |

## 9. Tests

Outcome-based, as in v0.1, each with its mutant applied and seen red, and each fixture's expected values written by
hand.

| Test | Conditions, and what it shows | Mutant |
|---|---|---|
| The registry kind | Fixture registries: the gate takes `recipe-loopback`, and refuses its id under both kinds and people other than 1. v0.1.0's `registry-lib.js` (a fixture copy) passes the recipe and its `order` over | (a) the both-kinds rule removed; (b) the coding recipe written as a `recipe` line with a trailing field |
| Registry to refusal | The coding recipe installed from a fixture registry, with a stand-in engine that listens on `127.0.0.1` only: `serving` is format 2 with `serves loopback`; the engine's whole argument list equals a written list, as T70; a request on `127.0.0.1` is answered, and one at the home address is refused (the stub curl exits 7) | the descriptor's writer drops the sixth line |
| The household unchanged | T70's list; the household's `serving` and `mac` in v0.1.0's form (fixtures) | format 2 written for every recipe |
| Older programs refuse | v0.1.0's `auster-engine`, `auster` and `auster-check` (fixture copies; git is not on the suite's PATH, T98) against a coding Mac's records: the engine job writes `engine-hash` and starts nothing; `auster` refuses to write (T95) | the scope written as a trailing field on the build line |
| No home network needed | The install and the engine job with no default route, a VPN (`utun0`), a foreign router and a public address (the conditions of T104 and T73): each installs and starts with `starting`, asking no people or network question | (a) `au_home_network` still called; (b) the engine job's step 5 kept |
| The server check | For the coding recipe it asks `127.0.0.1`; a stand-in that also listens on another address is stopped and recorded in `builds/stopped` with the reason `listening` | the listener check removed |
| The check job | With the home address changed: no `S_ADDRESS` notice, and the probe on `127.0.0.1` | the address comparison kept |
| Keys and words | The first install, an update run that finishes an install (T65's case), `key add` and `key show`: no QR code, no home address, `auster key copy` named. `auster status` and the install's summary say "for one person on this Mac". `auster people 2` refuses and changes nothing; `auster network` refuses and writes nothing | (a) the code drawn; (b) the household's sentence |
| A coding Mac's `mac` | Format 2 with no router: the engine job keeps the Mac awake from it (T103's case), `capability.js` takes its GPU limit, an update rewrites it in format 2 with keep-awake kept (T100's case) | (a) `au_update_mac` writes format 1; (b) `mac_read` requires the router line |
| The tool-call kind | Cases in `grader-cases.json`'s form, the reply as the whole message: one well-formed call passes; content only (a call written as text included), two calls, another function's name, arguments that do not parse or parse to a non-object (`[]`, `1`, `null`), or a type other than `function` fail; arguments given as an object, and a call with text beside it, are decided at the build and pinned. Then section 5's saved replies with hand verdicts, graded twice in one process and in two, as T59 | (a) always passes; (b) the name not compared; (c) the arguments not parsed; (d) the first of several calls taken; (e) the content parsed as a call |
| The recipe's test end to end | The stub engine extended to return `tool_calls` and to record the request's `tools`, as T58 | (a) `auAsk` drops `tool_calls`; (b) the question's `tools` not sent |
| The test file's format | v0.1.0's `recipe-test.js` (a fixture copy) refuses the format-2 file; the new reader still runs the household's format 1 (T58 unchanged) | the new reader's format check takes anything |
| One recipe per Mac | T101, with the coding fixture both ways: coding beside household, household beside coding | T101a |
| Section C | The build and context for a 32 GB Mac and for the development Mac, worked out by hand from `docs/phase-3.md` and written in the test, with T89's boundary: exactly the need passes, 1 MiB less refuses | the figures of the household's order 2 |
| Update and rollback | On a coding Mac, an update to a newer coding build and a repair keep the sixth line. On a household Mac, an update from v0.1.0 to this release passes, and `auster rollback` leaves its engine starting | (a) the update's call to the writer omits the scope; (b) format 2 for every recipe |

**Fixtures:** the coding recipe, build and model in the install fixture registry and in `tests/fixtures/registry/`;
the format-2 test file in `assets/` and its copy for the install tests; section 5's saved replies with hand verdicts;
v0.1.0's `auster-engine`, `auster`, `auster-check`, `recipe-test.js` and `registry-lib.js`; and `job_install` and
`serving_put` for a recipe other than the household's, with a stand-in engine on `127.0.0.1` only. (`job_install`'s
stand-in listens on the home address too, which would hide a server check still aimed there.) And a stub `lsof`
that reports the addresses the stand-in engine was given by `--host`: the stub engine listens nowhere, and the stub
curl answers in its place.

**Unchanged and passing:** T58, T59, T69, T70, T73, T81, T83, T94, T95, T101, T104 and T107, the household's guards.

## 10. Exit criteria

1. CD1 decided, and written into `SPEC.md` and beside BD14 in the v0.1 plan.
2. The candidates measured (section 5), with the findings in `docs/phase-3.md`.
3. The recipe in `registry.tsv` as a `recipe-loopback` line, its files in `assets/`, and `recipes/<label>/` with its
   README (the editor's settings among it) and findings; the gate passes.
4. An install from zero of the coding recipe, on a Mac that serves no household, passes its test without a home
   network being needed. A request with a tool call from `127.0.0.1` is answered; `lsof` shows the engine listening
   on `127.0.0.1` alone; a request from the Mac itself to its home address on that port is refused.
   `docs/phase-3.md` records "refused", never an address.
5. Every test in section 9 passes with its mutant red, and the whole suite passes.
6. A household Mac updated from v0.1.0 to this phase's release passes its checks, and `auster rollback` from it
   leaves its engine starting.
7. The front door's plan has the answer it needs on routing (CD1).

## 11. Phase, release and rollback

Phase 3, begun after v0.1.0 is cut. The changes to `common/` reach the household's Macs through the update like any
other, so each is shown inert for the household recipe by its tests (section 9: the household unchanged, update and
rollback; T70). **The new kind and the format 2 of the descriptor and of `mac` are permanent once released** (A3,
D3.9), so they are settled before the release: nothing rolls them back. Rollback: the coding recipe's builds are
withdrawn by `withdraw` lines (a released fact is never removed, A3), and a withdrawn build keeps serving where it is
installed until it is removed (AD9). A household Mac's way back from a bad change in `common/` is `auster rollback`,
which puts back `jobs/previous/`. The code that knows the new kind stays, harmless where no record uses it.

## Review corrections (triple-check 2026-12-02)

Pass 1: four lenses (correctness and builder simulation; architecture and rollout; security and platform facts; the
test plan), against `f2faa81`. Every blocker below was confirmed in the code before it was folded.

**Blockers:**
1. *The field had no path to the engine.* The engine job reads no registry: it starts what `serving` names, and
   `read_serving` takes exactly five lines under `auster-descriptor 1`. The obvious carrier, a trailing field on a
   build, engine or model line, is accepted and ignored by older readers, so it fails open. Folded: section 4's
   `recipe-loopback` kind, `auster-descriptor 2` and `mac` format 2; section 9's "Registry to refusal" and "Older
   programs refuse".
2. *The install, the server check and the check job assume a home network* (`au_home_network`; `au_server_check`
   asks "to its home address"; the check job's address step and `S_ADDRESS`), and the draft changed none of them.
   Folded: section 4's install, server check, check job and commands; section 9's rows for each.
3. *A tool-call kind cannot be passed over.* `recipe-test.js` refuses an unknown kind or key, and `auAsk` keeps only
   the reply's text. Folded: `auster-test` format 2, `auAsk` carrying `tools` and `tool_calls`; section 9's three
   rows on the coding test.
4. *The registry row's mutant was not caught by its own test,* since the recipe line never reaches the engine job.
   Folded: the end-to-end row and the older-reader rows.

**Should-fix, folded:** `builds/mac` requires a router (now format 2 without it); `auster rollback` named among the
paths, and the household's records kept byte for byte so that it works; the front door routes by the credential's
recipe, never by the build id; option 3's frozen label and first-found `serving`; the MLX argument for option 3
dropped; the QR code at the first install and at `key show`; the listener checked by `lsof`; `127.0.0.1` named as no
barrier, the key as the barrier; the coding test committed before the runs; ten tool calls in place of "several";
option 5 defined by the entry rule; the household guard set and the fixtures named.

**Minor, folded:** the GPU limit is 51.8 GiB, not about 53; beside order 2 the coding model misses at 32K and fits at
about 22K; the 128 GB claim rests on an assumed GPU limit; 3.9 s is a launchd restart, and router
mode's load is not measured; "section C's 32 GB case" is SPEC's smallest Mac; the candidates' facts (Devstral Small
2, its tier `endorsed`, its architecture, llama.cpp's fix; Devstral Small 2507 as `publisher`) from Mistral's pages.

**Not adopted:** requiring a scope field on every `recipe` line, with a new household line appended. A new kind does
the same without a second household line, and older Macs pass it over whole.

### Second-pass re-check (2026-12-02)

One agent verified the rework against the code at `d80152f`. Every fail-closed claim held: an older registry reader
passes the kind and its `order` over, the household's recipe unaffected; older readers of the descriptor and of `mac`
refuse format 2, the engine job listening nowhere; the recipe's test refuses format 2 and unknown kinds and keys; and
the paragraph on older programs is true step by step. Should-fix, folded into section 4 and section 9: the scope's
path from the registry to the installer (`registry-lib.js`'s branches on `recipe`, the report line's kind, the
gate's release-order rule); `updates.sh`'s own descriptor reader; the writers of `mac` (`au_mac_write`,
`au_update_mac`'s keep-awake by position, `auster network`) and a test row for a coding Mac's `mac`; a stub `lsof`.
Minor, folded: the `listening` reason in `builds/stopped`; more household-network sentences; the QR code of an
update run that finishes an install; one buffer figure throughout (665 MiB: about 1.4 GiB short at 32K, fits at
about 22K); `auster open`'s branch never fires; `auster people` is already held by the recipe's people.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-02 | 1, full | correctness and builder simulation; architecture and rollout; security and platform facts; test plan | four agents, blockers spot-checked inline, Mistral's pages read | Opus | `f2faa81` | needs-rework (two lenses), build-ready-with-fixes (two); reworked in the fold |
| 2026-12-02 | 2, fitted re-check of the fold | the rework's claims against the code | one agent, findings spot-checked inline | Opus | `d80152f` | build-ready-with-fixes; folded |

Key paths: `common/auster`, `common/auster-engine`, `common/auster-check`, `common/driver.sh`,
`common/updates.sh`, `common/recipe-test.js`, `common/grade-lib.js`, `common/registry-lib.js`,
`common/capability-lib.js`, `registry.tsv`,
`tools/check-registry.js`, `tests/stubs/`, `tests/job-helpers.sh`, `docs/plans/v0.1.md` (A3, A5, A7, B3, B4, B7, C,
D3.6, D3.9).
