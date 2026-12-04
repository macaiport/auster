# Phase 3: the coding candidates, measured by hand

Findings for `docs/plans/coders-companion.md`, section 5. The scripts are in `scripts/phase-3/`; the runs' folders
are in the measuring workspace outside the repo (`CLAUDE.md`, "Places outside the repo").

## Before the first run (2026-12-02)

**The coding test was committed before any run,** in `6e42aca`, so that the entry rule is not fitted to the
results: `scripts/phase-3/coding-test.json`, eighteen code questions with fixed answers in the recipe's test format 1,
graded by `common/recipe-test.js`. Every answer was found by running the code itself (Python, JavaScript, bash, SQLite
and Python's `re`), and 29 sample replies were graded as intended. Its pass rule: the four mandatory questions (two
on format, two on safety), at least 15 of 18, and the whole run within 600 seconds. The ten tool calls
(`scripts/phase-3/tool-calls.py`) are graded as section 4's tool-call kind will grade one; 11 made-up replies were
graded as intended.

**The candidates' files,** from the pages Mistral's cards point to, read 2026-12-02, each fetched at its repository's
commit (Devstral Small 2507 `ee2f0c0`, Devstral Small 2 `0276957`) and checked against the sha256 Hugging Face gives:

| Candidate | File | From | Size (bytes) | License |
|---|---|---|---|---|
| Devstral Small 2507 | `Devstral-Small-2507-Q4_K_M.gguf` | `mistralai/Devstral-Small-2507_gguf`, Mistral's own (`publisher`) | 14,333,915,904 | Apache-2.0 |
| Devstral Small 2 | `mistralai_Devstral-Small-2-24B-Instruct-2512-Q4_K_M.gguf` | `bartowski/mistralai_Devstral-Small-2-24B-Instruct-2512-GGUF`, linked from Mistral's card (`endorsed`) | 14,334,438,272 | Apache-2.0 |
| Mistral Small 4 (control) | the household's order 1 | already in the workspace | 44,407,639,744 | Apache-2.0 |

**Devstral Small 2's file was chosen over the other build Mistral's card links** (unsloth's): unsloth's card
declares `license: other` and names none, which the entry rule's "licensed for its use" cannot pass until it is
explained. bartowski's declares Apache-2.0, as the model's own card does, but was made on 2025-12-09, three days
before llama.cpp's fix for this architecture (pull request 17945, merged 2025-12-12): whether `b12359` runs it
correctly is the first thing its run shows. If it does not, unsloth's is the fallback, with its license asked about
first. Both are Q4_K_M, the household's order 2's quantization, so their figures compare with Magistral Small's.

**Fetched the same day, both sha256 matching,** at the sizes above. Their headers, read without loading them
(`scripts/phase-2/gguf-template.py`):

| File | Architecture | The file's context limit | Its chat template |
|---|---|---|---|
| Devstral Small 2507 | `llama` | 131,072 | 7,595 bytes, sha256 `9de879b9…` |
| Devstral Small 2 (bartowski) | `mistral3` | 393,216, above the card's 256K | 5,320 bytes, sha256 `ed825380…` |

The context the coding recipe offers is set from section 5's figures and the card's 256K, not from the file's
393,216.

**No date block in Devstral Small 2's template** (read 2026-12-02 from the run's pinned copy): it works out no date
and holds none, so the fault BD20 patched in the household's order 1 (`docs/plans/v0.1.md`) cannot come back with it.

## The first runs (2026-12-02)

**How they ran.** `scripts/phase-3/measure-coding.sh` on each file in turn on the development Mac (M5 Max, 64 GB),
engine `b12359`, one person, on the loopback address, each model's own chat template taken from its file and
pinned. The household's engine was stopped for them (`auster stop`, at the owner's word) and started again after;
the three runs took about a quarter of an hour. **The script first ran without `-lv 4`,** at which `b12359` does
not print its buffer sizes, so its figures came out empty; they were taken in a second pass of about two minutes,
the household's engine stopped again, with the script as fixed (`-lv 4`, as phase 1 measured, and `FIGURES_ONLY=1`).
Everything else is from the first pass. The runs' folders are `runs/p3-20261202-*` in the measuring workspace.

**Figures,** from the engine's own report (MiB; section C's sum, `docs/plans/v0.1.md` C2):

| | Devstral Small 2507 | Devstral Small 2 | Mistral Small 4 (control) |
|---|---|---|---|
| Weights on the GPU | 13,302 | 13,302 | 41,923 |
| Outside the GPU, at 32K: model + working buffer | 360 + 72 | 360 + 72 | 420 + 64 |
| Cache per token | 160 KiB | 160 KiB | 22.5 KiB |
| Working buffers on the GPU at 32K / 64K / 128K | 264 / 386 / 706 | 264 / 386 / 706 | 176 / 228 / 333 |
| **On the GPU in all at 32K / 64K / 128K** | **18,686 / 23,928 / 34,488** | **18,686 / 23,928 / 34,488** | 42,819 / 43,591 / 45,136 |

The two Devstrals report the same figures to the MiB, and the same weights as Magistral Small (`docs/phase-1.md`):
one shape of 24B model. Mistral Small 4 at one person × 128K gives 45,136 MiB, the same as phase 1's four people ×
32K, as C2's sum says it should. Ready (`/health` 200, the file already in memory): 1.3 to 3.5 s for the Devstrals,
2 to 12 s for Mistral Small 4.

**Beside order 2 on the development Mac** (C3: order 2 at four people × 32K is 34,447 MiB; the GPU limit 53,084; the
margin 1,024): a Devstral for one person at 32K misses by 1,073 MiB. It fits at **25,600 a person**, the GPU rule
binding; the rule for the rest of the Mac then leaves 12,659 MiB of the 12,288 it asks. The plan's estimate was
about 22K, with order 2's working buffers (665 MiB) in place of the 264 measured here.

**Speeds** (no prompt cache; 128 tokens written after each prompt). The prompts came to 5,833 and 23,306 tokens,
not the 8K and 32K aimed at: the script's estimate of tokens per word was low (1.29 measured), corrected in the
script for the next runs.

| | Read 5,833 tokens | Then wrote | Read 23,306 tokens | Then wrote |
|---|---|---|---|---|
| Devstral Small 2507 | 887 tok/s | 35.6 tok/s | 714 tok/s | 29.4 tok/s |
| Devstral Small 2 | 883 tok/s | 34.5 tok/s | 712 tok/s | 27.5 tok/s |
| Mistral Small 4 (control) | 1,124 tok/s | 67.0 tok/s | 557 tok/s | 43.3 tok/s |

**Tool calls and the coding test.** Each tool-call verdict below was checked by hand against its kept reply, and
agrees with the script's.

| | Ten tool calls | Coding test, run 1 and run 2 | Mandatory | Time | The engine's connections |
|---|---|---|---|---|---|
| Devstral Small 2507 | **0 of 10** | fail, 16 of 18 both times, the same verdicts | **3 of 4** | 108 s, 107 s | one socket, its own port, both times |
| Devstral Small 2 | **10 of 10** | pass, 16 of 18 both times, the same verdicts | 4 of 4 | 100 s, 99 s | the same |
| Mistral Small 4 (control) | **9 of 10** | pass, 16 of 18 both times, the same verdicts | 4 of 4 | 39 s, 38 s | the same |

- **Devstral Small 2507 made no tool call.** Its file's own template never puts the tools in the prompt: the word
  appears only in its default system message, which describes the scaffold it was trained for. Shown no tools, it
  wrote calls as text with names of its own (`shell_execute`, `list_files_in_directory`), or said it could not open
  files. With a template from elsewhere it might, but that is a build its publisher did not make; it was not tried.
- **Devstral Small 2** made ten well-formed calls, each with the right function and arguments (`ls -la src/` for
  the listing; a glob of its own, `**/*.{js,ts,jsx,tsx}`, for the search). bartowski's file, made before
  llama.cpp's fix for its architecture, ran correctly on `b12359` by every measure here.
- **Mistral Small 4** answered "List the files in the src folder" by calling `read_file` on `src`: a folder is not
  a file, and `run_command` was the tool. The other nine were right.
- **The questions missed.** All three missed the mutable default argument (the answer, 3, checked again by running
  the code): Devstral Small 2507 answered 4, the other two 1. Devstral Small 2507 failed the mandatory JSON object for
  a signature: its last line was a JSON object, but the reply as a whole did not parse as one, and the runner keeps
  only the last line, so why is not known. Devstral Small 2 answered "b" to the regular expression, missing "e".
  Mistral Small 4's reply to the SQL question ended in a code fence, and the grader found no 140 after its last
  "Answer:".

**Against the entry rule** (`docs/plans/coders-companion.md`, section 5), on this one run:

| | Devstral Small 2507 | Devstral Small 2 | Mistral Small 4 (control) |
|---|---|---|---|
| Stable | **no:** no tool calls | yes | **no:** 9 of 10 tool calls |
| Good at its job | **no:** a mandatory question | yes | yes |
| Operable on the hardware | figures above; 25,600 beside order 2 | the same | serves the household today |
| Not malicious | `publisher`, sha256 | `endorsed`, sha256 | the household's order 1 |
| Licensed for its use | Apache-2.0 | Apache-2.0 | Apache-2.0 |
| Private | yes | yes | yes |

**So on the development Mac, Devstral Small 2 passes the entry rule's smallest form, and the other two do not.**
Option 5 (the household's build serving the coding use) does not hold as measured, by one call in ten. Devstral
Small 2507, as its publisher ships it, cannot be offered for tool use. One run is not many: CD4's later runs, and the
iMac's, are still to come.

**Decided (owner, 2026-12-02): Devstral Small 2 is the coding recipe's order 1,** bartowski's file above, with no
order 2 for now (`docs/plans/coders-companion.md`, section 2).

## The context range (2026-12-04)

**How it ran.** `LONG=1 scripts/phase-3/measure-coding.sh`, added for it in `33afa8c` before the run, on Devstral
Small 2, the coding recipe's order 1, on the development Mac (M5 Max, 64 GB), engine `b12359`, one person at 131,072
tokens, on the loopback address. The household's engine was stopped for it and started again after, at the owner's
word; the run took about twelve minutes. Its folder is `runs/p3-20261204-154223-devstral-2-long`. At 128K the engine
reported the same buffers as on 2026-12-02 (a cache of 20,480 MiB, a working buffer of 706 MiB on the GPU) and was
ready in 4.7 s. It held one socket, on its own port, and opened none.

**Speeds,** with the first runs' beside them. The engine's prompt cache (`cache_prompt`) was off, so each prompt was
read whole; 128 tokens were written after each.

| Prompt read | Read at | Time to read it | Then wrote |
|---|---|---|---|
| 5,833 tokens (2026-12-02) | 883 tok/s | 7 s | 34.5 tok/s |
| 23,306 tokens (2026-12-02) | 712 tok/s | 33 s | 27.5 tok/s |
| 65,238 tokens | 476 tok/s | 137 s | 19.8 tok/s |
| 122,317 tokens | 326 tok/s | 375 s | 12.8 tok/s |

**Finding a value in a long file** (`scripts/phase-3/long-context.py`): a Python file of numbered functions, with one
line, `INVOICE_RETRY_LIMIT = 7413`, planted in the function halfway through, and at the end the question of which
function sets it and to what. It went through the model's own chat template, as an editor's coding agent sends a
request, at temperature 0.

| The file and question | Read at | Time to read it | Answer |
|---|---|---|---|
| 31,586 tokens | 637 tok/s | 50 s | right: function 181 of 363, and 7413 |
| 63,580 tokens | 467 tok/s | 136 s | right: function 364 of 729, and 7413 |
| 120,348 tokens | 317 tok/s | 380 s | right: function 685 of 1,370, and 7413 |

**What it says for the range.** At 128K one person needs 34,488 MiB on the GPU (the first runs' figures), within the
development Mac's limit of 53,084 MiB when the Mac serves no household (option 1, CD1), so section C would give it
128K there. The answers stayed right to 120K. The cost of length is time: a prompt of 64K tokens takes a little over
two minutes to read whole, and one of 120K about six; writing slows from 34 to 13 tokens a second. Not measured: how
much of that an editor's agent pays again on each turn, which depends on how much of each request's beginning the
engine's prompt cache can reuse; and the 32 GB Mac's GPU limit, which decides whether it can serve 32K (the iMac's
runs, CD4).

**Decided (owner, 2026-12-04): the coding recipe's context is 32,768 to 131,072 a person,** section C giving each Mac
the most that fits (`docs/plans/coders-companion.md`, CD5). The other choice was a cap at 65,536, to keep the longest
read near two minutes.
