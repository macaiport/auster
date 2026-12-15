# household-assistant: findings

Measured on the development Mac (M5 Max, 64 GB, macOS 27.2.1) with llama.cpp `b12359`, on `127.0.0.1`
unless a log says otherwise. The logs are [`docs/phase-1.md`](../../docs/phase-1.md),
[`docs/phase-2.md`](../../docs/phase-2.md) and, for photos, [`docs/plans/photos.md`](../../docs/plans/photos.md),
section 2; each line below points to its section.

## The chat templates: where they come from

Every build pins its template as a file in `assets/`, so that the Jinja the engine runs on every request
has been read (plan A4).

**Order 1, `assets/unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja`** (9,732 bytes, sha256
`f29aa0803a2d0346a20a384690cf1eb8eef71cdffd90b178751592bfa3e291f4`): the model file's own template with
its date block (lines 2 to 143) replaced by Auster's (lines 2 to 38), and every other byte as it was
(T56 checks this). The original is kept as `tests/fixtures/templates/unsloth-Mistral-Small-4-119B-2603.jinja`
(14,121 bytes, sha256 `d579fedfe0a78b11376089da957bbd4299ffb3f95cf827ab00c9cdc77298f954`): the `tokenizer.chat_template` that
`Mistral-Small-4-119B-2603-UD-IQ3_S.gguf` carries, from `unsloth/Mistral-Small-4-119B-2603-GGUF` at
commit `bd93c721735aa32c035c0f19e738cb3371fd56ff`, taken out byte for byte on 2026-11-26 by
`scripts/phase-2/gguf-template.py`, which reads only the file's metadata. Its own comments mark
Unsloth's changes ("Unsloth template fixes", "Edits made by Unsloth"), and it comes with the model
under Apache-2.0. Credit: Unsloth, and Mistral AI, whose model it is made for.

**Order 2, `assets/mistralai-Ministral-3-14B-Reasoning-2512.jinja`** (6,206 bytes, sha256
`39f03c383413f531fd302c06c7e982ad98c83f0657a8339ae25478ccb81fdcda`, git blob
`beb4d612c75af9d10bb0865b20422c8778fa7ea4`). Copied from the llama.cpp repository at tag `b12359`
(commit `b1b770d90`, as the engine reports itself), and checked against GitHub's hash. Magistral's model
file carries no template, and Mistral publishes none for it. Credit: the llama.cpp authors, MIT
license. ([phase 1, step 3](../../docs/phase-1.md))

## What the templates do

- **Order 2's** renders the same text as llama.cpp's built-in `mistral-v7-tekken` when a system prompt is
  given; with none, it inserts Magistral's own reasoning prompt. The recipe always sends its own, and the
  chat page gets it from the server. ([phase 1, step 3](../../docs/phase-1.md))
- **Order 1's** inserts its own default system prompt when none is given, and asks for no reasoning
  (`reasoning_effort` "none") unless a request says "high".
- **The model file's own order-1 template fails on two days of some years, so Auster's replaces its date
  block** (plan BD20). The original reads the Mac's date to work out yesterday's for its default system
  prompt, and its arithmetic knows only some years: on **1 March of a year other than 2024, 2028 or
  2032**, and on **1 January of a year after 2032**, it raises an error. Through the engine (b12359) the
  engine then **does not start at all**: its start-up check of the template fails
  (`common_chat_verify_template: failed to apply template`). Measured at 2026-11-26 and 2028-03-01 (it
  starts) and 2027-03-01 and 2033-01-01 (it does not). Auster's block uses the leap-year rule and the year
  before, and raises nothing: through the engine it gave the right today and yesterday at 21 dates,
  including 2027-03-01, 2028-03-01, 2000-03-01, 2100-03-01, 2033-01-01 and the first of every month, and
  its rendering on 2026-11-26 was byte for byte the original's, with and without a system prompt
  ([phase 2, section 11](../../docs/phase-2.md)).

## The day, and how old the models' knowledge is

Neither model knows the day, and Mistral's own default instruction for order 1 says its knowledge "was last updated on
Friday, November 1, 2024" (`assets/unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja`). The recipe sends its own
instruction, so until 2026-12-15 neither was told either. The front door now adds both to each chat request that opens
with a system message (`dateLine` in `door/engine.go`; T263): "Today is Tuesday, 15 December 2026. Your knowledge stops in
2024 at the latest. When an answer may have changed since then, say so in a few words. Say nothing about this when the
answer does not change with time."

Measured on 2026-12-15 on the development Mac by `scripts/phase-1/date-line.py`, one run each at temperature 0, the
replies read by hand (order 2 without its vision part):

| | Order 1 without | Order 1 with | Order 2 without | Order 2 with |
|---|---|---|---|---|
| Six questions on the day, ages and days to Christmas | 0 right (it gave three different days of June 2024) | 6 | 0 right | 5 (it counted 16 days to Christmas for 10) |
| Eight on what changes (a president, the newest iPhone, Neptune's moons): given as of a past year, or said to have perhaps changed | 3 | 8 | 1 | 7 (not the moons) |
| Ten on what does not change: a needless word about it | 0 | 1 (newer carpet cleaners, of a wine stain) | 0 | 0 |
| Phase 1's 56 questions | 53 | 54 | 52 | 53 |

2024 is order 1's year, from its template. Nothing Auster has of order 2 states one; it knew the Super Bowl of February
2024. The line makes no model know more: both still name the president of 2024. The same line without a year did worse:
order 1 then made up the winner of a Super Bowl of 2026. **A model added to the registry whose knowledge stops later
needs another year in that line;** T263 fails until it is looked up.

## Memory, at the recipe's largest setting (four people at 32,768 each)

From the engine's own report, `-lv 4` ([phase 1, steps 13 and 14](../../docs/phase-1.md); order 2 with its
vision part, PH1 of [`docs/plans/photos.md`](../../docs/plans/photos.md), section 2, 2026-12-12):

| | Order 1 | Order 2 | Order 2 with its vision part |
|---|---|---|---|
| Weights on the GPU | 41,923 MiB | 13,302 MiB | 12,777.34 + 525.02 + 837.36 = 14,140 MiB |
| Working buffers on the GPU | 333 MiB | 665 MiB | 665.11 + 62.62 = 728 MiB |
| Cache per token | 23,040 bytes | 163,840 bytes | 163,840 bytes |
| Outside the GPU | 420 + 64 = 484 MiB | 360 + 72 = 432 MiB | 360 + 72.02 + 2.30 = 434 MiB |
| On the GPU in all | 45,136 MiB | 34,447 MiB | 35,348 MiB |

- The working buffers grow with the total context, so these are the largest the recipe uses.
- The file's own context limit: 1,048,576 tokens for order 1, **40,960 for order 2** (Mistral's card says
  128K). ([phase 1, steps 2 and 4](../../docs/phase-1.md))
- **With the engine's fitting off, a setting that does not fit fails loudly**, HTTP 500 after a `/health`
  of 200, and so did one about 210 MiB inside the GPU limit: the 1,024 MiB margin is needed.
  ([phase 1, steps 11 and 14](../../docs/phase-1.md))
- **An engine cannot see another engine's memory.** Two side by side over the limit broke both, the one
  already serving until it was restarted. ([phase 2, section 6](../../docs/phase-2.md))

## Answers and speed

- **The recipe's test** (`assets/household-test.json`): both builds 12 of 12, twice, at temperature 0.
  With four slots, temperature 0 is not repeatable byte for byte, so the test grades answers.
  ([phase 2, section 1](../../docs/phase-2.md))
- **The speed question**, at four people × 32K: order 1 79.5 to 80.1 tok/s, order 2 35.1 to 36.8 tok/s,
  each within 5 % over three runs. ([phase 2, section 4](../../docs/phase-2.md))
- **Order 1's temperature is 0:** 53 of phase 1's 56 household questions, against 51 to 53 at 0.3 and 50
  to 51 at 0.7. Its effect on long conversations is not measured. Order 2 uses Mistral's advice, 0.7 and
  top-p 0.95. ([phase 2, section 3](../../docs/phase-2.md))
- **Tool calls:** both builds return a well-formed call through the engine with these templates; the
  test asks none in v0.1. ([phase 2, section 2](../../docs/phase-2.md))
- **The chat page sends no sampling values of its own,** so the engine's `--temp` and `--top-p` reach the
  household's chats. ([phase 2, section 5](../../docs/phase-2.md))
- **With thinking on "High", order 1 now and then leaves no answer** (2026-12-15, b12359, temperature 0): in 1 of 48
  replies over twelve made-up conversations it wrote the answer inside its thinking and stopped there, so the chat page
  shows "Reasoning, Cancelled" and nothing under it. Without "High", which is the recipe's way, 0 of 48. "High" wrote 187
  tokens a reply at the median, against 70. Seen first on a phone. The answer is usually under "Reasoning"; at temperature
  0 the same question asked again may stop at the same place.
- Phase 1's quizzes, read by hand: order 1 made 2 mistakes in 56, order 2 made 4.
  ([phase 1, step 9](../../docs/phase-1.md))

## Photos

Order 2 sees photos with its model's vision part, as the second build of the recipe's order since 2026-12-14; order 2
without it stays third ([README](README.md)). Measured 2026-12-12 and 2026-12-13 ([`docs/plans/photos.md`, section
2](../../docs/plans/photos.md)).

**The vision part, `mmproj-F16.gguf`** (878,054,208 bytes, sha256
`88a9f83ab64365849114ccf13d1b9d61d6d4c7ae2003020025dbc444b2090eb2`), from `unsloth/Magistral-Small-2509-GGUF` at
commit `77fe877ee8e44eadf97235a1ad77471678eed310`, Apache-2.0. Mistral's own card for `mistralai/Magistral-Small-2509`
links to Unsloth's files, so the part stands on the tier `endorsed`, as order 1's model does, while order 2's model
file stays Mistral's own (`publisher`). The registry's figures were read on 2026-12-14 from the development Mac's copy
of the file and from Hugging Face's own record of it at that commit. Credit: Unsloth, and Mistral AI, whose model it
is made for.

- **The engine loads the part named by its sha256** with no `.gguf` ending, as Auster names every file in `store/`.
  `/props` then gives `modalities` `vision: true`, `video: true` and `audio: false`, and no path but the model's sha256.
- **The recipe's test with the part:** 12 of 12, twice.
- **A photo costs about 1,100 to 1,200 tokens of a person's context, whatever its shape.** The engine caps a photo at
  about 1,024 image tokens, and every shape measured cost the same at 1 megapixel as whole, so the chat page is told to
  shrink each photo to 1 megapixel before it sends it (`maxImageMPixels` 1): 0.25 to 0.64 MB as a JPEG. Below the cap
  answers got vaguer. An answer took about 2 s, and 1.5 to 25 s with four asked at once.
- **On sixteen photos of the kind a household asks about** (a receipt, a medicine label, a child's notes, bottles,
  food, spiders, a dog, a bird, a duct under a cabinet), each as the page sends it, with the household's system
  prompt: order 2 named 10 rightly, 3 nearly and 3 wrongly, and in a second run 8, 3 and 5, at its temperature 0.7.
  Order 1, with its own vision part (`unsloth/Mistral-Small-4-119B-2603-GGUF`, `mmproj-F16.gguf`, 857,078,496
  bytes), named 5 rightly, 1 nearly and 10 wrongly, and said a wrong name as plainly as a right one. Both read printed
  words and a child's handwriting; neither read a note in a handwriting font, and both made up the times it held. **So
  order 1 has no vision part,** and a Mac that serves it has no photos (owner, 2026-12-13).
- Whether fine print such as a letter can be read at the engine's cap is not measured.
- **Malformed images:** a PNG that declares 20,000 × 20,000, whole or cut short, was answered 400, "Failed to load
  image or audio file", and the engine stayed up with its memory unchanged; a JPEG cut at a third was read as far as
  it went.
- **The engine's log,** at its default level, held no image bytes and no question text after a dozen photos.

## The engine

- `b12359`'s programs need macOS 13.3 or later. ([phase 1, step 13](../../docs/phase-1.md))
- **A key file with no key in it leaves the server open,** and `/health` says nothing; revoking a key
  needs a restart. ([phase 1, steps 3 and 12](../../docs/phase-1.md))
- The slot monitor tells one key holder when another is busy, so the recipe runs with `--no-slots`;
  cross-site requests are allowed from anywhere by default, so it sets `--cors-origins`.
  ([phase 1, step 3](../../docs/phase-1.md))
