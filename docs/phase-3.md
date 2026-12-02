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
