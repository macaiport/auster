# `coders-companion`: a second recipe, as a test of the server's design

> **Status: draft, 2026-12-02. Not yet checked: run `check it` before any code.** Phase 3 (`SPEC.md`, "Phase 3 stays
> before the front door"). Kept small on purpose: the owner wants the front door soon (2026-12-01), and this phase
> exists for what it settles before the front door is designed, not as a finished coding product. Code is cited by
> function name, as it stands at commit `2bdb292`. Its tests are numbered at the build, after T150.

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
| Context per person | 8,192 to 32,768 | long: coding agents send whole files; the range is measured (section 5) |
| The client | the engine's chat page | an editor's coding agent, through the OpenAI-style API with tool calls |
| A device's key | a QR code (B7) | `auster key copy`, this Mac's clipboard only (built for the app) |
| Its test | household questions | code questions with fixed answers, and a tool call (section 4) |

**Candidates,** each read again on its publisher's page at the time (version, license, the GGUF's source, the
advised temperature):
- **Mistral's Devstral Small,** the concept's choice, at its current version: a 24B model of Mistral's Small line,
  from Mistral's own repository if it publishes a GGUF (tier `publisher`), otherwise a third party's build linked
  from Mistral's page (`endorsed`).
- **The household's own order 1, Mistral Small 4,** run on the same test as a control. If it codes well enough, a
  Mac that serves a household may need no second model for coding (BD14's option 5, below).

No other family is proposed: the concept's trust question about some publishers is not reopened here (CD3).

## 3. BD14: one recipe on a Mac, or several

**What is known.** On the development Mac (64 GB) the GPU limit is about 53 GiB (C3's figures: order 1 needs 44.1 GiB
at four people × 32K, leaving 7.8 GiB before the 1,024 MiB margin). A 24B model with Magistral Small's shape takes
about 13 GiB of weights and 160 KiB of cache a token (A6), so about 18 GiB for one person at 32K and 24 GiB at 64K: an
estimate, measured in section 5. So on a 64 GB Mac the coding model does not fit beside either household build at the
household's setting (order 1, 45,136 MiB; order 2, 34,447 MiB). On a 128 GB Mac it would fit beside order 1 by C3's
arithmetic, which is not measured. An engine cannot see another engine's memory, and a pair over the limit broke both
(`docs/phase-2.md`, section 6), so section C's sum is the only guard. And the front door will have several engines
behind it anyway once MLX builds come in phase 5, since MLX's server is a different program.

| | Option | What it costs | Proposed |
|---|---|---|---|
| 1 | One recipe per Mac, as v0.1 | nothing; the coding recipe is for a Mac that serves no household | **for phase 3** |
| 2 | Several installed, one served at a time | a household loses its assistant whenever someone codes | no |
| 3 | Several served at once when section C says they fit together; a second that does not fit is refused, saying what it would take | an engine job and a port for each recipe, and `auster` commands that name the recipe | **the long-run answer, built in phase 5** |
| 4 | One engine loading models on demand (router mode, `docs/phase-2.md` section 8) | a household's question can wait for a model to load (3.9 s for order 1 in memory, much longer from disk), and the two uses contend | no |
| 5 | The coding use served by the household's own build, when it codes well enough | a key and the editor's settings only; no second model in memory | **if section 5 shows it** |

**Proposed (CD1):** a Mac may serve several recipes when section C says they fit together (option 3). The front
door's plan therefore routes each request by its model to an engine from the start, with one route in phase 4. The
plumbing, an engine job and a port for each recipe, is built in phase 5 with MLX, which needs the same. Phase 3
keeps one recipe per Mac (option 1) and builds the second recipe only; if section 5 shows the household's build
codes well enough (option 5), households are told so, if it is released, and the coding recipe is for a Mac that serves no household.

## 4. What changes in Auster

Only what the second recipe needs, with one recipe per Mac:

- **Where a recipe serves.** The registry's `recipe` record gains a field: the home network, or this Mac only. A3
  grows format 1 by fields after the last, which a Mac that does not know them keeps and does not read, and says a
  restriction is expressed only by `withdraw`. Serving on this Mac only is a restriction, so a Mac that skipped the
  field would serve the coding recipe on the home network. The plan must show that no Mac can read the coding
  recipe's line with programs older than the field: a first install runs the programs of its own release, and an
  update installs Auster's programs before it moves a build (D3.6). To verify at the check, with `hold` and a
  failed program update in mind.
- **The engine job** (`common/auster-engine`, B4): for a recipe that serves this Mac only, `--host 127.0.0.1` alone,
  `--cors-origins` with `127.0.0.1` only, and no home-network check, so no `not-home` or `no-network` start.
- **The recipe's test** (`common/recipe-test.js`, A7): code questions graded by the rules it already has (an exact
  answer, one word, JSON), such as what a short function returns or which line holds a bug; nothing the model
  writes is run. One new kind: a tool call, which passes when the answer is a well-formed call of the function the
  question offers, with arguments that parse. Whether this needs `auster-test` format 2 or a kind a Mac passes over
  is settled at the check.
- **Keys:** `auster key add` for a recipe that serves this Mac only shows no QR code and says to use
  `auster key copy`.
- **Words:** the installer's question, `auster status` and the server check say "for one person on this Mac" where
  they now say a number of people on the home network.
- **Unchanged:** section C's rules (only the figures are new), the update, the disk rule, the release gate. Recording
  that they needed no change is part of the result.

## 5. Measured before the order is set

By hand, with scripts in `scripts/phase-3/` and results in `docs/phase-3.md`, as phases 1 and 2 did. **The
household's engine is stopped for these runs** (`auster stop`, the owner's), or they run on the iMac: two engines
over the limit break both (`docs/phase-2.md`, section 6).

For each candidate, at one person:
1. Section C's figures from the engine's own report: weights on the GPU, working buffers, memory outside the GPU,
   cache per token, at 32K, 64K and 128K or the file's own limit.
2. Speeds: a prompt of about 8K and of about 32K read, and 128 tokens written after each, as phase 1 measured.
3. Tool calls: well-formed, as `docs/phase-2.md` section 2 checked them, over several calls in a row.
4. The coding test twice at temperature 0, for repeatability (the household's test gave the same verdicts twice).
5. Mistral Small 4, the household's build, on the same test: option 5.

On the iMac (M6, 32 GB), when it arrives: the same, for section C's 32 GB case, which is also the concept's target
for this recipe.

**Entry rule for a coding build** (CD2), the smallest part of the local layer's curation policy
(`docs/plans/local-layer.md`, C2): its figures measured as above, the coding test passed twice with the same
verdicts, and tool calls well-formed every time.

## 6. What the local-layer plan proposed for phase 3, weighed

- **The evaluation tool (C1):** phase 3 needs its measurements, not the tool. Measured by hand (section 5); the
  tool waits.
- **The curation policy (C2):** only the entry rule above. The rest waits.
- **The three agnostic replacements:** they are for a second engine. Phase 3 has none, so they wait for phase 5.

## 7. Not in phase 3

Editor integrations (phase 7). Several recipes served at once (phase 5, if CD1 is option 3). Limits for a coding
agent that shares a Mac with a household (phase 5). MLX (phase 5). Whether the coding recipe is released, and to
whom, is decided when the phase closes (`SPEC.md`).

## 8. Decisions for the owner

| | Question |
|---|---|
| CD1 | BD14: a Mac serves several recipes when they fit, built in phase 5, with one recipe per Mac in phase 3 (proposed); or one recipe per Mac for good |
| CD2 | The entry rule for a coding build (section 5) |
| CD3 | Candidates: Devstral Small and the household's build as a control only (proposed), or a second family |
| CD4 | Where section 5 runs: the Studio with the household's engine stopped for each run, or the iMac |

## 9. Tests

Outcome-based, as in v0.1, each with a mutant applied and seen red:

| Test | What it shows | Mutant |
|---|---|---|
| Arguments | For a recipe that serves this Mac only, the engine's `--host` is `127.0.0.1` alone and its CORS origins `127.0.0.1` only; the household's arguments are unchanged (T70 still passes) | the home address added |
| No network check | Its engine job starts with no home-network record, and its install asks nothing about the network | the check kept |
| Keys | `auster key add` for it shows no QR code and points to `auster key copy` | the code shown |
| The coding test | Graded against saved answers, as T59: a well-formed tool call passes; a malformed one, one of another function, or none fails | the tool-call kind always passes |
| The registry | The gate takes the new field; a `recipe` line without it means the home network, as every line today | the field ignored |
| One recipe per Mac | Installing the coding recipe beside the household's still refuses, and changes nothing (T101) | install it beside |
| Section C | With the measured figures, a 32 GB Mac and the development Mac each get the build and context the arithmetic gives | the figures of the household's order 2 |

## 10. Exit criteria

1. CD1 decided, and written into `SPEC.md` and beside BD14 in the v0.1 plan.
2. The candidates measured (section 5), with the findings in `docs/phase-3.md`.
3. The recipe in `registry.tsv`, its files in `assets/`, and `recipes/<label>/` with its README and findings; the
   gate passes.
4. An install from zero of the coding recipe, on a Mac that serves no household, passes its test; a request with a
   tool call from `127.0.0.1` is answered, and nothing answers at the Mac's home address on its port.
5. Every test in section 9 passes with its mutant red, and the whole suite passes.
6. The front door's plan has the answer it needs on routing (CD1).

## 11. Phase, release and rollback

Phase 3, begun after v0.1.0 is cut. The changes to `common/` reach the household's Macs through the update like any
other, so each is shown inert for the household recipe by its tests (T70 among them). Rollback: the coding recipe's
builds are withdrawn by `withdraw` lines (a released fact is never removed, A3); a Mac serving it keeps it until it
is removed; the code that knows the new field stays, harmless for a recipe without it.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|

Key paths: `common/auster`, `common/auster-engine`, `common/recipe-test.js`, `common/grade-lib.js`,
`common/registry-lib.js`, `common/driver.sh`, `registry.tsv`, `tools/check-registry.js`, `docs/plans/v0.1.md` (A, B4,
B7, C, D3.6).
