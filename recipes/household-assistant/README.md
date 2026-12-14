# household-assistant

A chat assistant for a household. One Mac serves it on the home network with llama.cpp's
`llama-server`, and each device uses the engine's own chat page with a key of its own. The plan it is
built from is [`docs/plans/v0.1.md`](../../docs/plans/v0.1.md) (A6 and A7). Released in v0.1.0 (2026-12-02).

For Auster the recipe is the id `rmmsi4vdvxsr4` in [`registry.tsv`](../../registry.tsv). This folder is
for people; nothing on a Mac is found by its name.

## Builds, preferred first

The latest order (since 2026-12-14, `docs/plans/photos.md`, section 4) names three builds:

| Order | Model | File | Engine |
|---|---|---|---|
| 1 | Mistral Small 4 119B (2603), Apache-2.0 | `Mistral-Small-4-119B-2603-UD-IQ3_S.gguf`, 44.4 GB, from `unsloth/Mistral-Small-4-119B-2603-GGUF` (the build Mistral's own card links to) | llama.cpp `b12359` |
| 2 | Magistral Small 2509, Apache-2.0, **with its vision part, so that it sees photos** | `Magistral-Small-2509-Q4_K_M.gguf`, 14.3 GB, from `mistralai/Magistral-Small-2509-GGUF` (Mistral's own), and its vision part `mmproj-F16.gguf`, 878 MB, Apache-2.0, from `unsloth/Magistral-Small-2509-GGUF` at commit `77fe877ee8e44eadf97235a1ad77471678eed310` (the files Mistral's own card links to) | llama.cpp `b12359` |
| 3 | Magistral Small 2509, Apache-2.0, without its vision part | `Magistral-Small-2509-Q4_K_M.gguf`, 14.3 GB, as above | llama.cpp `b12359` |

Each file is fetched from its publisher and checked against the size and sha256 in `registry.tsv`.
Auster works out on each Mac which build fits and at what context (section C of the plan): on the
development Mac (M5 Max, 64 GB) that is order 1 for four people at 32,768 tokens each. A Mac with 36 GB
would get order 2 by the plan's arithmetic; that has not been measured. By the same arithmetic, read with
the released reader, a 32 GB Mac whose GPU limit is 26,000 MiB gets order 2 at 8,192 tokens a person, and one
whose limit is 21,011 MiB or less gets order 3, without photos.

**Order 1 sees no photos, for now.** Its own vision part loads, but on sixteen household photos it named 5 rightly
and 10 wrongly, where order 2 named 10 and 8 rightly in two runs ([findings](findings.md#photos)). A Mac that
serves order 1, the 64 GB development Mac among them, keeps it, without photos, until a model that sees well fits
it. Order 3 is order 2 as it was before photos: kept for a Mac where order 2's vision part does not fit, and for a
household that goes back from order 2 with `auster rollback`.

## What the builds use from `assets/`

| File | What | Used by |
|---|---|---|
| `household-system.txt` | the system prompt, 73 bytes | all three |
| `unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja` | the chat template the model file carries, taken out, with its date arithmetic fixed | order 1 |
| `mistralai-Ministral-3-14B-Reasoning-2512.jinja` | a chat template from llama.cpp | orders 2 and 3 |
| `household-test.json` | the recipe's test: twelve household questions and the speed question | all three |

Where each template and the vision part come from, and what was measured, is in [findings.md](findings.md).
