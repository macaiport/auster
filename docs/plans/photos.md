# Photos in the chat

> **🔧 As-built (2026-12-14): partial, steps 4 to 7 of section 10 built and PH3a and PH3b passed; step 8, the devices'
> session, is not done:** step 4 in `fe8e9ac`, step 5 in `6a3c2c5`, step 6 in `c131c96`, step 7 in `8613db6`, PH3a and
> PH3b's scripts in `94baedd`. **Step 4:** the registry reads a build's vision part (fields 15 to 21, or seven `-`), the report
> prints it as fields 34 to 40, the part's tier is judged with the model's, the repo's gate takes 14 or 21 fields and writes
> `uses vision`, and the release gate asks the publisher about each part; T246, with `tests/fixtures/v0.1.4/`. **Step 5:**
> every reader of a descriptor takes the growth rule; the install question counts and fetches the part and asks the
> candidate's `/props` before the recipe's test; the engine job starts a build with `--mmproj`, stops when the model or the
> part is missing, and gives the page `maxImageMPixels` 1; the update and the repair carry the part; T247 to T251, T255,
> T256. **Step 6:** the front door judges every chat body (one JSON object, at most 16 MiB, pictures only inside it),
> sets the page's policy and rewrites `/props` (`propsForDevice`); T252 to T254; `common/frontdoor` rebuilt.
> Deviations: a seven that is partly `-` is passed over naming its **first** `-` field; T255's premise was false and the
> check job's recipe line is unchanged (section 5); T6 moved with the growth rule (section 4); the page's policy is wider
> than `script-src 'self'`, read from the page's bundle, and PH3a then measured what it needs (section 7); a body that is not one
> JSON object is refused with "The body is not one JSON object."
> **Step 7:** `registry.tsv` gains the new order 2, `b6nvnv5makm7y`: order 2's engine, model, template, system prompt,
> test and settings, PH1's 14,140, 728 and 434 MiB, and its vision part (`unsloth/Magistral-Small-2509-GGUF` at
> `77fe877ee8e44eadf97235a1ad77471678eed310`, `mmproj-F16.gguf`, 878,054,208 bytes, sha256
> `88a9f83ab64365849114ccf13d1b9d61d6d4c7ae2003020025dbc444b2090eb2`, `apache-2.0`, `endorsed`); below it the later
> order line `old1 new2 old2`, the old one kept: twelve lines. T56 amended, with v0.1.4's reader and update check on the
> shipped file and three mutants of it (T56e to T56g); `tests/fixtures/capability/household.tsv` unchanged.
> `phone/Info.plist`'s camera sentence. The recipe's README and findings, `README.md`, `CHANGELOG.md` (Unreleased),
> `docs/api.md`, and notes in `v0.1.md` (A3, A6, B4 steps 4 and 8, the UI config).
> Step 7's deviations: the part's full sha256 and commit were written nowhere before it (section 2 held short forms);
> they were measured on 2026-12-14 from the development workspace's copy of the file and from Hugging Face's API for it
> at that commit, and are now in section 2's table. T56 also holds that a 32 GB Mac serving today's order 2, holding
> nothing, is offered the new build, so that the held case's `same` cannot come from a build that does not fit. T56g,
> a field of the new line failing v0.1.4's patterns, fails this tree's gate too, since both read fields 1 to 14 by the
> same patterns. The recipe's README numbers the builds by their place in the new order: the new order 2 is 2 and
> today's order 2 is 3. Order 1's part was taken out of the development workspace the same day, and `CLAUDE.md`'s
> "Places outside the repo" says so.
> **PH3a and PH3b (2026-12-14, `scripts/photos/`), both passed** in a headless Chromium against a test engine with
> order 2 and its part: the stored setting is 1 megapixel at the first visit, a 4032×3024 photo goes out at 1154×866 and
> is answered, the CDN's converter is refused by the policy and a HEIC from Files is then sent as nothing, without a
> word; through the built front door `/props` gives video false and no model path, an MP4 is refused in the page's own
> words with no `input_video` sent, and an `https` image address gets the door's 400 with the engine never asked.
> Found: no eval of either kind is needed, `worker-src blob:` is (section 7); a QuickTime `.mov` is dropped without a
> word (section 7); with `video: true` the page sends `input_video` and the engine tries `ffprobe` of its own accord
> (sections 3 and 6). PH3a was then run in WebKit as well, with the same results, and the page's policy narrowed to no eval
> (`0c97e30`, section 7).
> Verify against: `common/registry-lib.js`, `tools/check-registry.js`, `tools/release-gate`, `common/auster`
> (`au_desc_read`), `common/auster-engine` (`read_serving`, step 4, `vis`), `common/auster-check` (`read_serving`),
> `common/updates.sh` (`_auu_desc`), `common/capability-lib.js`, `common/driver.sh` (`au_vision_ask`,
> `au_candidate_test`, the repair), `door/engine.go` (`pagePolicy`, `chatBody`, `propsForDevice`), `door/routes.go`
> (the chat route), `tests/t246`–`t256`, `registry.tsv` (lines 11 and 12), `tests/t56-registry-real.sh`,
> `tests/mutants/T56e`–`T56g`, `phone/Info.plist`.

> **Status: check-it'd 2026-12-13 — build-ready-with-fixes (fold of VD8, re-checked, corrections folded).** Before
> that: Triple-checked 2026-12-12 — build-ready-with-fixes, corrections folded. `check it` ran that day with five
> lenses, and a fitted re-check of the fold followed; both sets of corrections are folded in below ("Review
> corrections"). VD8 was answered 2026-12-13: only the new order 2 gains photos. That answer was folded in the same
> day ("Fold of VD8's answer", below), the fold was re-checked by one lens, and its corrections are folded too.
> Steps 4 to 7 can be built now. Step 8, the second Mac's install and the devices' session, waited on VD7: yes, 2026-12-14.
> The owner put it ahead of v0.2.0 on 2026-12-12, answering "Should the household's model see photos before v0.2.0?" with
> "Before v0.2.0". Tracking: `SPEC.md`, "The way to v0.2.0", item 2. Code is cited as it stands at `43232a9`.

## 1. Why, and what decides

A photo picked in the phone app reaches the engine's own chat page today, and the page refuses it: "Images require a
vision-capable model. This model supports: text files, PDFs". Both of the recipe's models can see. The engine is started
without the model's vision part (llama.cpp's `--mmproj`), so it says it cannot.

This plan adds that part to order 2 of `household-assistant`, as one new build: named in the registry, fetched and checked
like the model, and given to the engine at its start. Order 1 gets no part: on household photos it was wrong more often
than right (section 2; VD8). So a Mac where order 1 fits, the household's 64 GB Mac among them, stays without photos, and a
smaller Mac gets them. In code and in records the part is called **vision**, never "part" (section 5).
**What decides** is section 12's criterion 5: on a real iPhone, paired with the second Mac, of 32 GB,
installed by the driver from a pushed commit of `main` (section 10), a photo taken with the camera is answered, with nothing set by hand.

## 2. What is known

Measured on 2026-12-12, on the development Mac (M5 Max, 64 GB; the GPU reports 53,084 MiB), with engine `b12359`.

**The files.** Each was downloaded into the development workspace and matched its sha256.

| Order | Vision part | Bytes | sha256 | From |
|---|---|---|---|---|
| 1 | `mmproj-F16.gguf` | 857,078,496 | `8afb5309…76a4e7` | `unsloth/Mistral-Small-4-119B-2603-GGUF` at `bd93c721…`, the model's own repository and commit |
| 2 | `mmproj-F16.gguf` | 878,054,208 | `88a9f83ab64365849114ccf13d1b9d61d6d4c7ae2003020025dbc444b2090eb2` | `unsloth/Magistral-Small-2509-GGUF` at `77fe877ee8e44eadf97235a1ad77471678eed310`, Apache-2.0 |

Order 2's full sha256 and commit were measured on 2026-12-14, at step 7, for its build line: the sha256 of the
development workspace's copy, and Hugging Face's API for `mmproj-F16.gguf` in that repository at that commit, which
gave the same sha256 and size, the commit as `main`'s, and the licence `apache-2.0`. Until then only their short forms
were written here.

Order 2's model comes from `mistralai/Magistral-Small-2509-GGUF`, which has no vision part. Mistral's own card for
`mistralai/Magistral-Small-2509` (revision `a31cc96a…`) links to unsloth's files. That is the footing order 1's model
already stands on, the tier `endorsed` (`v0.1.md`, A3). Order 1's repository also holds the part as BF16 and F32; F16 is
the smallest, and the one measured for order 2. Only order 2's part goes into the registry (VD8); order 1's row stays
here as measured.

**The engine,** run with order 2's model, unsloth's part and the repo's template, `-c 16384 -np 2`:

- The pair loads ("loaded multimodal model").
- **A part named by its sha256, with no `.gguf` ending, loads.** The model and the part were both named by sha256 in a
  folder laid out like `store/`, and the log read "loaded multimodal model, '88a9f83a…'". `/props` then gave
  `model_path` as the sha256 alone.
- `/props` gains `modalities: {vision: true, video: true, audio: false}` and `media_marker`. No key gives the part's path.
  `model_path` is the only path, and the front door already takes it out wherever it is (`withoutModelPath`,
  `door/engine.go:284`).
- The part takes 837.36 MiB on the GPU, which is its file's size (878,054,208 bytes are 837.4 MiB). Its working buffer is
  62.62 MiB on the GPU and 2.30 MiB outside it.
- Both templates turn an image into `[IMG]` the same way (`assets/unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja`,
  lines 101 to 118; `assets/mistralai-Ministral-3-14B-Reasoning-2512.jinja`, lines 57 to 74). No template changes.

**Photos.** The engine caps a photo at about 1,024 image tokens. With this model's projector (pixtral, patch 14, spatial
merge 2) one token is 28 × 28 px. The cap is the engine's default, read from the model (`--image-max-tokens`), and it can
move with an engine update. Prompt tokens, with the prompt cache off (`cache_prompt: false`):

| Photo | Whole | Shrunk to 1 megapixel | Shrunk to 2 megapixels |
|---|---|---|---|
| 4:3, 4032×3024, JPEG 4.99 MB | 1,126 | 1,126 (1154×866, 0.64 MB) | 1,133, against 1,133 whole with the same longer question |
| 3:4 | 1,135 | 1,135 (0.64 MB) | equal |
| 1:1, 3024×3024 | 1,183 | 1,183 (0.61 MB) | equal |
| 2:3, 1668×2500 | 1,180 | 1,180 (816×1224, 0.36 MB) | equal |
| 3:2, 4288×2848 | 1,167 | 1,167 (1227×814, 0.25 MB) | not measured |

- **Every shape costs the same tokens at 1 megapixel as whole.** So the engine works below 1 megapixel, and a photo
  shrunk to 1 megapixel loses nothing the model would see.
- A JPEG at 1 megapixel is 0.25 to 0.64 MB, and 0.33 to 0.85 MB as sent (base64 adds a third).
- A photo costs about 1,100 to 1,200 of a person's tokens, whatever its shape.
- Below the cap answers get worse: the 3:2 photo at 1,000 px on its long side (0.66 megapixels) cost fewer tokens and got
  a vaguer answer. At 1 megapixel the answers matched the whole photo's.
- The first figures taken, without the cache off, read 125 tokens lower after the first request, because the template's
  system prompt was cached. They are not a second finding and need no measuring again.
- Whether fine print (a letter, a receipt) can be read at the engine's cap is not measured. That is the engine's cap, not
  the page's setting (section 14).

**The engine's log,** at its default level, held no image bytes and no question text after a dozen photos: timings and
counts only.

**Malformed images.**

- A PNG that declares 20,000 × 20,000, whole (1.2 MB, all zeros) and cut short (4 kB): each was answered 400, "Failed to
  load image or audio file". The engine stayed up, `/health` answered 200, and its resident memory did not rise.
- A JPEG cut at a third was decoded as far as it went, and answered.
- So the front door needs no check of the size an image declares.

**With a part loaded the engine can fetch.** b12359's help for `--media-allow-private-urls` reads "default: disabled,
only public addresses": an `image_url` that is an `http(s)` address is fetched by the engine itself. Whether it does so
under `--offline` was **decided not to be measured**: the front door's guard (section 7) is built whatever the answer, so
the answer would change nothing built.

**The page** (b12359's, read from its bundle). It decides from `/props` `modalities` whether the model takes images. It has
a setting `maxImageMPixels` ("Maximum image resolution (megapixels)", 0 by default, which is off): at send time it shrinks
each larger image with a canvas, in the image's own type, and the original stays in the device's storage. It reads its
settings' defaults from the `--ui-config-file` Auster writes, and only on a browser's first visit (`docs/phase-2.md`,
section 16). It sends the whole conversation with each question (the same section). With `video: true` it sends
`input_video`, and the engine then tries to run `ffprobe` from its own PATH, which the job's does not hold, and answers
400 (PH3b's control, 2026-12-14). With vision on it also offers "parse PDF as images" (`pdfAsImage`), off by default
(section 9). A HEIC file makes it import a converter from a CDN (section 7).

**The phone app,** in Apple's simulator. The page's "+", then "Add files", opens WebKit's own menu: Photo Library and Choose
Files. On a device a camera item is expected too. The library's picker is iOS's own, which asks no permission. **iOS's
picker converts HEIC:** the simulator's library holds a HEIC (4032×3024, the pink flowers), and picked through the app's
page it arrived as `IMG_0111.jpeg`.

**PH1, measured 2026-12-12** on the development Mac, b12359, at four people and 32,768, each part named by its sha256,
with the household's engine stopped for about five minutes:

| Order | Weights on the GPU | Working buffers | Outside the GPU | GPU need |
|---|---|---|---|---|
| 1 | 41,502.86 + 420.02 + 817.36 = 42,740 | 333.42 + 62.55 = 396 | 420 + 64.01 + 2.30 = 486 | 42,740 + 396 + 2,880 = 46,016 MiB |
| 2 | 12,777.34 + 525.02 + 837.36 = 14,140 | 665.11 + 62.62 = 728 | 360 + 72.02 + 2.30 = 434 | 14,140 + 728 + 20,480 = 35,348 MiB |

- Each loads in under ten seconds from a warm file cache. `/props` for each: `vision` true, `video` true, `audio` false;
  no path anywhere; `model_path` is the sha256 alone.
- **Photos** at 1 megapixel, with the household's system prompt, about 2 s an answer. Order 2 answered the three it was
  asked rightly: "a flowing stream of water over moss-covered rocks", "a plant with green leaves, one of which is turning
  yellow", and a beach "with a single yellow flower in the foreground". Order 1, asked five: two waterfalls rightly; the
  plant nearly ("a small, developing yellow fruit" for the yellowing leaf); the beach vaguely ("a green plant with long,
  slender leaves", no flower, no beach); and the close-up of water over mossy rocks wrongly, as "a white dog" or "a white
  polar bear's face", four times out of four, whole or shrunk, with or without the system prompt. Order 1's model is a
  3-bit build of a larger model, order 2's a 4-bit build of a smaller one. This is VD8.
- **The recipe's test with the part:** order 2 passed twice, 12 of 12. Order 1 passed six runs of seven. The one that
  failed was the first after nine photo requests: mandatory Q01 and Q03, an answer whose last line was not "No" and an
  empty one. The same nine requests replayed, then the test, passed twice; without the part it passed twice. Not
  reproduced; written here so that a later failure is recognised.

**VD8's comparison, measured 2026-12-13,** with the household's engine stopped for two minutes, the questions sent four
at a time to the engine's four slots. Sixteen photos, each sent as the page sends it (HEIC to JPEG, turned upright,
shrunk to 1 megapixel), with the household's system prompt and one question a household would ask. Three were made for
it: a receipt, a children's medicine label and a note in a handwriting font. Thirteen are the owner's iPhone photos;
only their kind is kept here. Order 1 was asked once, since its temperature is 0; order 2 was asked twice, at 0.7. An
answer took 1.5 to 25 s. Graded by Claude, which looked at each photo as sent: "near" is the right kind of thing with
a detail wrong.

| Photo | Asked | Order 1 | Order 2, run 1 | Order 2, run 2 |
|---|---|---|---|---|
| A receipt | the total; one item's price | right | right | right |
| A medicine label | the dose for a child of 4, 40 lb | right (7.5 mL) | right | right |
| A note in a handwriting font | a pickup time; the plumber's | wrong, both times made up | wrong, made up | wrong, made up |
| A child's handwritten school notes | two facts from them | right | right | right |
| A skin-care bottle | what it is and is for | right | right | right |
| A monitor and a keyboard | their brands | right | right | right |
| A wine bottle | name, vintage, what to serve | near: the year wrong | right | near: the year wrong |
| A garden orb-weaver on a wall | what kind; is it dangerous | wrong ("a wolf spider"), harmless rightly | right | right |
| Two pork roasts, skin scored | what they are; crisp skin | wrong ("chestnuts") | right ("pork belly") | wrong ("leg of lamb") |
| A curly-coated dog | the breed | wrong ("a Wire Fox Terrier", white with black and tan) | right (a poodle) | right |
| A vent's duct under a cabinet, wrapped in foil | what it is; is the foil a fix | wrong ("a power transformer") | near ("a dishwasher's exhaust pipe") | wrong ("plumbing", "a leak") |
| An orb-weaver eating a katydid | the spider; its prey | wrong ("a green lynx spider", "a moth") | near (orb-weaver; "a leaf") | near (the same) |
| An apple galette and a chocolate pear tart | what they are | wrong ("cheesecake", "chocolate cake") | near ("apple pie", "chocolate peach cobbler") | near ("apple pie", "pecan pie") |
| Paper puppets in Elizabethan dress | the period | wrong ("Victorian", with top hats that are not there) | right | right |
| A carved pumpkin at night, a dragon | what is carved | wrong ("a face") | wrong ("a jack-o'-lantern") | wrong ("a bat") |
| A woodpecker held in gloves | the bird; what to do | wrong ("a fledgling starling"), the advice sound | wrong ("an American robin"), the advice sound | wrong (the same) |
| **Right / near / wrong** | | **5 / 1 / 10** | **10 / 3 / 3** | **8 / 3 / 5** |

- Both read printed words and a child's handwriting alike. Order 1 misnames most things it has to recognise, and says
  a wrong name as plainly as a right one.
- Neither read the note in a handwriting font, and both made up times for it.

**Not known yet:**

- What the page does with a HEIC file from Files, and whether it works under the policy of section 7 (PH3a).

## 3. Does it ship? What was made smaller

Asked of this plan as `CLAUDE.md` asks it.

| Considered | Taken? | Why |
|---|---|---|
| Photos for order 1 | No | Order 1 gets none (VD8, the next row) |
| A new order 1 with its part, beside the new order 2 | No (VD8, 2026-12-13) | On sixteen household photos order 1 answered 5 right and 10 wrong (section 2). A Mac where order 1 fits keeps today's order 1, without photos |
| The household's own install updated from a pushed commit before the release | No (cut 2026-12-13) | It serves today's order 1 under the new order line too, so no photo would be answered there. It gets the new programs with v0.2.0 (section 10) |
| A reinstall of the app on the owner's devices before PH5 | No (2026-12-13) | The devices' session puts another app on each device, signed by the owner's LLC, which starts empty. Only a device that got that app before step 7's `Info.plist` needs one (section 7) |
| The time to a first photo's answer, taken by hand in PH5 | No (cut 2026-12-13) | No pass condition used it and nothing would be built differently for any answer. PH1 measured an answer by tool |
| The part's name written into the engine job, with no registry change | No | A file the engine loads would then have no pinned size and sha256 (A3, A4) |
| A new kind of registry line, or a sixth line in the descriptor | No | Seven fields at the end of the build line need no change in the four programs that read a descriptor (section 4) |
| A picture question in the recipe's test | No, after v0.2.0 | A build that cannot load its part does not start, so the test fails already. The install test asks `/props` instead (section 5) |
| Raising the front door's 16 MiB | No | The page shrinks photos before it sends them (section 7) |
| Measuring video before deciding | No | The front door says no to video twice: in what `/props` tells the page, and in the guard on chat requests, which is needed for image addresses anyway (section 7; about forty lines of Go with its words). Measuring video is more work, and video waits anyway (`SPEC.md`) |
| Measuring whether the engine fetches an `https://` image | No | The guard is built whatever the answer (section 2) |
| A check of an image's declared size at the front door | No | The engine refused the malformed images and stayed up (section 2) |
| A change to the phone app's code | No | One sentence in `phone/Info.plist` (section 8) |

## 4. The registry: a build's vision part

**A build that sees has seven more fields at the end of its `build` line,** after the Mac's label:

| Field | What | Pattern (A3's own) |
|---|---|---|
| 15 | the vision part's Hugging Face repository | repository |
| 16 | commit | commit |
| 17 | file name | model file name |
| 18 | size | size |
| 19 | sha256 | sha256 |
| 20 | license | license |
| 21 | trust tier | one tier |

One new `build` line, with a new id from `tools/mint-id`, names the same engine, model, template, system prompt and
test as today's order 2, and its vision part. Order 1 gets no new line (VD8). Today's two lines stay as they are: a
released fact line is never edited (A3). They are not withdrawn.

**The new `order` line names three builds: today's order 1, the new order 2, today's order 2** (`old1 new2 old2`). Each
Mac serves the first build in the order that fits it, and the driver has no way to choose another. Why this order:

- **Where order 1 fits, nothing changes.** Today's order 1 is first, so such a Mac is picked the build it serves and
  the check says `same`. It has no photos until a model that sees well fits it (section 14).
- **Where order 1 does not fit, the new order 2 comes before today's.** A first install there takes it, and a Mac that
  serves today's order 2 is offered it. The other two places for it are wrong. `new2 old1 old2` is VD8's (c), which the
  owner did not choose: a Mac where order 1 fits would serve the smaller model for chat too. `old1 old2 new2` never
  picks the new build where today's fits, which is everywhere the new one fits.
- **Going back has to hold.** A build counts as served and ahead of the pick only when the order line names it
  (`auRegRecipeLine`, `common/registry-lib.js:400`). Today's order 2 stays in the order, behind the new one. A household
  that ran `auster rollback` from the new order 2 (now held) is picked today's order 2, the build it serves, and the
  check says `same`.
- **A hold does not carry to a new build id.** A hold names a build. A Mac where order 1 fits that went back from
  today's order 1 to today's order 2 holds today's order 1, and is offered the new order 2: the model it serves, with
  its part. That is right: a new id is a new build, and the household is asked before anything changes.
- **A smaller Mac.** A photo's part takes room. At 32 GB with a GPU limit of 26,000 MiB, today's order 2 gives 9,216
  tokens a person, and the new one 8,192, the recipe's minimum: 19,988 MiB on the GPU and 20,422 in all, with 58 MiB to
  spare over C3. Where the new build does not fit at the minimum, the Mac keeps today's order 2, which comes next in
  the order, without photos: at 32 GB that is a GPU limit of 21,011 MiB or less.
- **The update's question says when context per person drops.** Its Now and After lines each give the context a
  person has (`common/driver.sh:1743` and 1750), so nothing is added. On that 32 GB Mac they read 9,216 and 8,192.

**Measured 2026-12-13, with the released reader.** `common/capability.js` and the two libraries it loads are v0.1.4's
byte for byte (`git diff --stat v0.1.4 HEAD` names neither them nor `common/registry.js`). They were run on a copy of
`registry.tsv` with one more build line, today's order 2 with a made-up id, the figures 14,140, 728 and 434 (below) and
seven fields for its part, and the order line `old1 new2 old2`. The Mac was given by the test variables (C1), and what
it serves and holds by `--serving` and `--held`. That reader took the line of 21 fields as a build.

| The Mac | Serves | Holds | The reader says |
|---|---|---|---|
| 64 GB, GPU limit 53,084 MiB | nothing yet | | today's order 1, 32,768 a person |
| the same | today's order 1 | | `same` |
| the same | today's order 2 | today's order 1 | `waiting`, for the new order 2 |
| the same | the new order 2 | today's order 1 | `same` |
| 32 GB, GPU limit 26,000 MiB, and the same at 24,576 | nothing yet | | order 1 does not fit; the new order 2, 8,192 a person |
| 32 GB, 26,000 MiB | today's order 2 | | `waiting`, for the new order 2 |
| the same | the new order 2 | | `same` |
| the same | today's order 2, after a rollback | the new order 2 | `same` |
| 32 GB, 21,011 MiB | today's order 2 | | `same`: the new one does not fit. At 21,012 it is `waiting` |
| 32 GB, 26,000 MiB, with a later line `old1 old2 new2` | the new order 2 | | `waiting`, for today's order 2 (section 12, the release's way back) |

This is the reader's line for the recipe, not a whole update check through `common/updates.sh`. T246, T250 and T56
hold the whole check in the suite (section 11).

**The part's tier is a restriction carried in a trailing field.** A v0.1 reader does not see it, which is harmless:
that reader also starts the build without the part, so it never loads a file whose tier it did not judge.

**Why fields, and not a `model` line or a new kind.**

- A descriptor is five lines, counted exactly, in four programs: the engine job (`common/auster-engine:148-181`), the
  command (`au_desc_read`, `common/auster:740`), the check job (`common/auster-check:281`) and the update check
  (`common/updates.sh:253`). Each keeps a trailing field of the build line it does not know. So the build line carries the
  part into `serving` and `kept/` byte for byte, with no new line and no new format, and only the programs that need the
  part read it.
- A `model` line has a context limit, which a vision part does not have. A number would have to be made up for a fact line.
- A3 already says how format 1 grows: by fields after the last.

**Reading** (`common/registry-lib.js`, `AU_REG_KINDS.build` at line 134 and `auRegCheckLine` at line 204). **The growth
rule for a build line:**

- 14 fields: a build with no vision part, as today.
- 21 or more: fields 15 to 21 are either the vision part, each field matched whole, or **all seven `-`**, which means no
  part. So a later version can add a field 22 to a build that has no part. Anything else in those seven (one field that
  fails its pattern, or `-` in some and not all) passes the whole line over, with a reason that names the field. A Mac
  never serves such a build without its part by mistake.
- 15 to 20: passed over, as a line cut short.
- Fields after the twenty-first are kept and not read.
- **`extra` counts the fields after the twenty-first** for a line of 21 or more, and is 0 for a line of 14. So a line
  with seven `-` and two unknown fields has an `extra` of 2, as T55 expects (`tests/t55-registry-raw.sh:24-28`).
- The four bash readers of a descriptor take the same rule: `au_desc_read` (`common/auster:740`), the engine job's and
  the check job's `read_serving`, and the update check's `_auu_desc` (`common/updates.sh:253-260`). `_auu_desc` must read
  the part's sha256, for the eleventh `desc` field its writer at line 546 carries; otherwise the update check's holdings
  leave the part out. The comments at `common/auster:741-746` and `common/auster-engine:148-150` are changed to say it.
- **T55 moves with the rule.** Its three tests give a build line unknown fields at 15 and 16
  (`tests/t55-registry-raw.sh:12-28`, `tests/t55-install-descriptor.sh:14`, `tests/t55-update-descriptor.sh:20`), which
  this rule would pass over. They are amended: seven `-` first, then the unknown fields at 22 and on. The reader's test
  also counts the report's fields for a build line (line 16), which become 40 for each line where they were 33.
- **T6 moves too** (found at build, 2026-12-14). `tests/t6-records-read.sh:42-45` gave the build line a field 15 and
  expected all four readers to read it. It is amended as T55 is, seven `-` first and the unknown field at 22, with a case
  where a field 15 alone is passed over; T6j and T6k mutate the two readers no other test reaches.
- The repo's gate takes 14 or 21 exactly (`tools/check-registry.js:59-62` fails any other count today).
- **Tiers.** A build is allowed when the recipe allows its model's tier and its vision part's (`auRegBuildsFor`,
  `common/registry-lib.js:349`). The recipe allows `publisher,endorsed`, and the part is `endorsed`.
- **The report** (`common/registry.js`'s header). The seven are a spec list of their own, apart from the build's
  thirteen, and are printed after the model's fields as a `build` line's fields 34 to 40, or `-` each for a build with
  no part. So the report spells "no part" one way, whether the line had 14 fields or seven `-`. Its contract lets a
  later version add fields at the end.
- **The release gate.** `tools/check-registry.js:146-153` writes a `uses engine` and a `uses model` record for each
  build not withdrawn, and `tools/release-gate` step 7 (lines 251 to 257) asks the publisher about each. A `uses vision`
  record is added (the build's id first, as for `uses model`, then repository, commit, file, size, sha256), with its case in step 7, so no release names a part its
  publisher does not serve at that size and sha256. T39 is amended.

**What an older Auster does with the new line.** An installed v0.1 fetches the release's `registry.tsv` at every update
check and reads it with its own reader (`common/updates.sh:170`, 584 and 610). That reader accepts a build line with more
fields and counts them in `ln.extra` (`common/registry-lib.js:225`). So it reads the new line as a build with no vision
part. On a Mac that serves today's order 1 it says `same`. On a Mac that serves today's order 2 because order 1 does not
fit, it sees that the order now puts a build ahead of the one served, and says an update is waiting. That is right.
Two things follow:

- Its figure for the download leaves the part out, since it knows only the model and the engine. The question is asked by
  the new version's driver, run from the new tree (B3 step 2), and gives the true size.
- If older programs ever start a new descriptor, they start the engine without the part. The page refuses photos as it
  does today, and nothing else changes.

T246 runs the released reader against the new registry, and T256 the released programs against a new descriptor, so
this is measured and not argued.

**Memory.** Fields 8 to 10 of the new line (weights, buffers, outside the GPU) are measured with the part loaded, at
four people and 32,768, as A6 measures every figure. Section C's arithmetic then needs no change (`v0.1.md`, C2 and C3).
The figures, measured in PH1 (section 2) and rounded to the nearest MiB as today's lines are:

| Order | Weights | Buffers | Outside | GPU need, four at 32,768 |
|---|---|---|---|---|
| 2 | 14,140 | 728 | 434 | 14,140 + 728 + 20,480 = 35,348 MiB |

Order 1's figures with its part are in section 2 (PH1). They are measured facts and become no line. A photo's tokens
come out of the person's context, so the cache per token does not change.

## 5. Fetch, check and store; the question; update, repair, verify, cleanup

**In code the part is "vision".** "Part" already means two other things here: a download cut short (`store/<sha>.part`)
and a build's engine or model (`buildsOfPart`). So the descriptor's fields are read into `AU_SV_VISION` (the sha256),
`AU_SV_VISION_FILE`, `AU_SV_VISION_SIZE`, `AU_SV_VISION_REPO` and `AU_SV_VISION_COMMIT`, empty for a build without one;
the word in `au_update_files` is `vision`; and no name or record says "part" for it. To the household it is "the
model's vision part":

| Where | The words |
|---|---|
| `au_step7_model`, fetching | "Fetching the model's vision part, mmproj-F16.gguf (878 MB)...", and for one held: "The model's vision part is already on this Mac, and still the file the registry names." Its failures are the model's sentences with "The model's vision part" for "The model" |
| `au_update_files`, the word | `vision` |
| `au_facts`, the install's Download line (`common/driver.sh:613`), which names the model's repository alone today | "  Download    Magistral-Small-2509-Q4_K_M.gguf from Hugging Face (mistralai/Magistral-Small-2509-GGUF), and its vision part mmproj-F16.gguf (unsloth/Magistral-Small-2509-GGUF): 15.2 GB in all." For a build without a part, today's line |
| The update's Download line (`common/driver.sh:1772-1774`), whose list names the model and the engine today | the part joins the list when `store/` does not hold it: "  Download    878 MB: the model's vision part mmproj-F16.gguf from Hugging Face (unsloth/Magistral-Small-2509-GGUF)." With the model too: "…, and its vision part mmproj-F16.gguf (unsloth/…)" after the model's words |
| `au_facts`, the Backups line (`common/driver.sh:643`), whose figure is the model's size and the engine archive's | the words stay, and the figure adds the part's size. Time Machine is told to leave out `store/` whole (`common/driver.sh:317`), and the part is kept there |
| `au_repair_lines` | "the model's vision part mmproj-F16.gguf, which is missing: 878 MB from Hugging Face (unsloth/…)", in the form of the model's line |

The sizes are shown as `au_bytes` writes them. The file's name is the publisher's, `mmproj-F16.gguf`, as field 17 carries it: on 2026-12-13 Hugging Face answered for
that name in `unsloth/Magistral-Small-2509-GGUF` with the commit, the size and the sha256 of section 2, and 404 for the
longer name under which the development workspace keeps the file. That name is no publisher's.

**The same step as the model's, run a second time.** `au_step7_model` (`common/driver.sh:794-831`) is made to take which
file it fetches. For the part it does what it does for the model: the publisher asked first with no login, the file fetched
from the address that names its commit, resumable, the size checked and then the sha256, a mismatch deleted, and the file
kept read-only in `store/` under its sha256 (`au_store_put`, line 757). A file `store/` already holds whole is not fetched.

| Where | Today | With a vision part |
|---|---|---|
| The question's download (`au_download_bytes`, `driver.sh:588-597`) | the model, and the engine when not held | the part too, when not held. A first install of the new order 2 says 15.2 GB (15,212,486,464 bytes); one of order 1 says what it says today, since order 1 has no part. An update from today's order 2 fetches the part alone, 878 MB |
| Before an update's question (`au_update_ask`, line 1442) | the publisher asked about the model | and about the part |
| Room on disk (`auCapDownload`, `common/capability-lib.js:367`) | the model and the engine's archive | the part too |
| What a descriptor names (`auCapFilesOf`, `capability-lib.js:359`; the `desc` lines written at `common/auster:1794` and `common/updates.sh:546`, and read at `capability-lib.js:350` and by the awk of `common/auster:1831`, its fields `$6` to `$10`; and the list of `common/auster:1824`) | five files and the engine's folder | the part too. A `desc` line has ten fields, and an eleventh only for a build with a part. Both writers and both readers change in the same tree, and so does the list at line 1824, the second bash copy of what a descriptor names. Without this `auster cleanup` would delete the part of the build in use, as a file no descriptor names |
| The files an update checks (`au_update_files`, line 1485) | model, engine, unpacked, template, system prompt, test | and `vision`, by size and sha256 |
| A repair (`au_repair_report`, `au_repair_download`, `au_repair`, lines 1503 to 1665) | every address from `serving`'s own lines; the one-build report is the build line's `cut -f2-14`, then the engine's fields and the model's (`common/driver.sh:1509-1514`) | the same, then the build line's fields 15 to 21 as the report's 34 to 40, or seven `-` for a line of 14 fields. So the part's address comes from `serving` alone, as the model's does; the part is fetched again when changed or missing, and its bytes counted |
| `auster verify` (`common/auster:1373`) and going back (`au_desc_files`, line 1586) | every file `serving` names | and the part |

**Older programs put back** (`jobs/previous/`) write and read a `desc` line of ten fields. They start a new descriptor
without `--mmproj` (section 4), and their `auster cleanup` may list the part as a file no descriptor names and delete it.
No file is lost for good, but the chat can be down for a while: if that cleanup deletes the part of the build being
served, the new engine job, once it is back, finds the part missing and says `engine-hash` (section 6), and the chat
does not answer until a repair. The next `auster update` by the new programs finds `vision` missing and fetches it alone, as a
repair. T256 measures both with v0.1.4's programs.

**The check job's fit** (`common/auster-check`, `figures()`, lines 522 to 541) builds a registry of the served lines
alone, whose recipe line allows only `SV_TIER`, the model's tier (line 299). For order 2 the model is `publisher` and the
part `endorsed`, so the new rule on tiers would rule the build out and every fit check would answer `unknown`.
**Corrected at build (2026-12-14): that premise was false.** `figures()` passes `--keep-build`
(`common/auster-check:541`), and `auCapChoose` takes the served build whatever its tiers when it is kept
(`common/capability-lib.js:487`, so since before this plan), so the tier could not rule it out and the recipe line is left as
it was. What would make the fit `unknown` is the check job's reader refusing a build line of 21 fields; it takes the
growth rule (`common/auster-check:277`), and T255 holds that.

**The install test** (`au_candidate_test`, `driver.sh:910-956`) starts the candidate with the part, as section 6 has it. A
part that cannot be loaded stops the engine before `/health` answers, and the test fails with "The engine did not start."

**For a build that names a part, the driver asks `/props` once,** after `/health` answers 200 and before
`recipe-test.js` runs, so a build that cannot see fails in seconds and not after the test's minutes:

- The key goes in a header read from a file: `curl -H @<file>`, the file of mode 0600 in the test's own 0700 folder, and
  never on a command line (the rule of `common/recipe-test.js:8-10`; the stub `curl` takes `-H @file`,
  `tests/stubs/curl:58`).
- JavaScript for Automation parses the answer. There is no `jq`.
- It passes only when the answer is 200, parses as JSON, and `modalities.vision` is `true`. It fails on `vision` false,
  on no `modalities`, on 401 or 500, and on an answer that is not JSON.
- On a pass the driver says "  Photos: the engine takes them." and the recipe's test runs as today.
- On a fail `test.out` holds two lines, shown indented like any test's: `vision fail <reason>` and `result fail`, the
  reason one of `false`, `no-modalities`, `http <code>` or `not-json`. The recipe's test is not run, and the build fails
  as on any failed test.
- A build without a part is not asked.

It is the key the page decides by (section 2), so a build that claims photos and would refuse them never serves.

**The recipe's test file does not change:** `assets/household-test.json` keeps its sha256, and the new build line names it.

**An update on a Mac that cannot hold both builds** tests in turn, not side by side (C5). A 32 GB Mac going from
today's order 2 to the new one is one: the two need 20,159 and 20,422 MiB in all (section 4). The chat stops for the
length of the test, as for any new build of that size. The question says so already, in its Switch
line: "the server does not answer while the new build is tested, up to about 3 minutes" (`common/driver.sh:1798-1799`).

## 6. The engine's start

In both places the engine is started, a build with a vision part gets one more option, straight after `-m`:

> `-m <the model's sha256> --mmproj <the vision part's sha256> --alias <build> …`

- **The engine job** (`common/auster-engine:384-388`). `read_serving` (lines 148 to 181) takes fields 15 to 21 by
  section 4's rule. A build line with 15 to 20 fields, or a field that fails its pattern, does not read, and the job
  says `engine-hash` as for any descriptor it cannot read. The sha256 pattern is matched whole, so one that is `../x`
  or holds a space gives no start.
- **The option is optional, and the job runs `set -u`** (`common/auster-engine:50`) under bash 3.2, where an empty
  array is an unset name. So it is held in an array and expanded as `${vis[@]+"${vis[@]}"}`.
- **A file missing from `store/`.** Before `exec` the job checks that the part is there as a regular file, and
  otherwise says `engine-hash` with "the model's vision part is missing." **Decided: the model gets the same check, in
  the line beside it** (`common/auster-engine:360-361`), with "the model is missing." Today step 4 of the job (lines 333 to 346) checks the engine, the
  template and the system prompt, and not the model: with the model gone the engine stops with its own words in its own
  log, and the start record still says `starting`. One `[ -f ]` for each file gives `auster status` the true reason,
  and it costs nothing at a start. Neither file is hashed there.
- **The install test** (`common/driver.sh:927-931`), from the report's field 38.
- The name is the sha256 from the build line, relative to `store/`, like the model's. No path, address or other option
  comes from the registry.
- **Never passed,** beside `--media-path` and the rest of B4's list: `--media-allow-private-urls`, `--mmproj-url` and
  `--video-ffmpeg-dir`. The engine is never told to fetch a part or a picture, or to run a program for video. Given an
  `input_video`, it tries `ffprobe` from its own PATH of its own accord (PH3b); the job's PATH holds none, and the front
  door refuses `input_video` before it reaches the engine (section 7).
- A build without a part starts exactly as today. T70's and T28's lists stand for it, `--mmproj` never passed.
- The part is not hashed at each start. Neither is the model. `auster verify` and every update check both (section 5).

`v0.1.md`, B4 step 8 (lines 601 to 602), lists what the engine is never passed, `--mmproj` among them, and says the UI
config has two keys. The build gives it a dated note for both, and adds the three options above to its list.

## 7. The page: a photo's size, the 16 MiB, the door's guard, and video

**`maxImageMPixels` is 1,** a third key in the UI config, after the two it has (`common/auster-engine:375`), written as
the number 1 and not as a string. It is written at every start, for every build, so the UI config is one form: exactly
three keys, `systemMessage` first (the job checks the file's first 18 bytes, line 377), then `customJson`, then
`maxImageMPixels`. The comment at line 365, "two keys", is changed, and T70, which holds the file byte for byte
(`tests/t70-engine-arguments.sh:35-37`), is amended.

- Why a limit: a phone's photo is 2 to 10 MB, a third more once the page encodes it, and the page sends every photo of a
  conversation again with each question. The front door refuses a chat request over 16 MiB (`door/engine.go:23`,
  `door/routes.go:241-247`). Unshrunk, the third or fourth photo in a conversation would be refused.
- Why 1: measured (section 2, PH2). Every shape costs the same tokens at 1 megapixel as whole, and the answers matched.
  The engine's own cap is below it, so nothing the model would see is lost.
- At 1 megapixel a JPEG is 0.33 to 0.85 MB as sent, so a 16 MiB request holds about twenty photos. A person's context
  holds about six at 8,192 tokens and about twenty-seven at 32,768, at 1,100 to 1,200 tokens each.

**The 16 MiB stays.** A conversation that reaches it is refused with the door's "The request is too large." T253 holds
the limit to the byte.

**The front door lets through only text, and pictures carried in the request.** The door passes one route that carries a
chat: `POST /v1/chat/completions` (`door/routes.go:241-247`). Every other path with a body is refused or rebuilt already
(`/v1/streams/lookup`), and `/completion`, `/v1/completions`, `/v1/responses` and the rest fall to the door's refusal.
Today that route's body goes to the engine unread. With a part loaded that is no longer safe: the engine may fetch an
`http(s)` image address itself (section 2), and it takes `input_video` and `input_audio`.

- **The door reads the body whole,** up to the 16 MiB, as JSON. A body over the limit is refused 413 `too_large` whether
  or not it declared its length, and the engine sees none of it. A body that is not a JSON object is refused 400, and so
  is one with any byte but white space after the object (`decodeAny` reads the first value only).
- **In every message, a `content` that is a list is judged part by part.** A part passes when its `type` is `text`, or
  when it is `image_url` and its `image_url.url` is a string that begins `data:image/`. Any other part is refused: 400
  `invalid_request`, "Only text and pictures sent inside the request are taken." That refuses `input_video`,
  `input_audio`, `video_url`, and every `http`, `https` and `file` address. A `content` that is a string passes.
  One that is absent or null passes too, as in an assistant's message that holds only `tool_calls`, sent by a program
  with a key of its own. A `content` of any other type (a number, an object, true) is refused 400. A body that is not
  one JSON object (not JSON, a list, two objects, bytes after the object, or unreadable) is refused 400 with "The body
  is not one JSON object." (as built, 2026-12-14). A `messages` that is not a list, or a message that is not an object,
  is left to the engine, which refuses both.
- **Decided: the door sends the engine a body it made, not the one it read.** It encodes again what it parsed and
  judged (`decodeAny` and `encodeAny`, `door/engine.go:262-280`, which keep every number as written and escape nothing
  for HTML). That is the rule `front-door.md` already gives for what the door passes: "The front door rebuilds these
  requests, it does not edit them" (`front-door.md:661`). The reason here is that two JSON readers can disagree about one
  text, a key given twice for one: the engine must read what the door judged. An image's string arrives byte for byte;
  the order of keys and the spacing may differ. (Since 2026-12-15 the door also adds one paragraph, the day and the
  year the model's knowledge stops, to a system message that opens the request: `dateLine`, T263, `docs/api.md`.)
  The door sets the request's length to the body it made and clears its transfer encoding, so a request that came
  chunked, with no Content-Length, goes to the engine whole with a length (`setBody`, `door/engine.go:218`, sets the
  length only today).
- **Memory.** Reading and rebuilding holds the body about three times over for a moment: at the limit about 50 MiB for
  one request, and a few MiB for a conversation of shrunk photos. Several at once are bounded by the devices paired.
- **What it does not protect.** Every paired device's bytes now reach the engine's image decoder, in the one process
  that holds everyone's conversations. A paired device could always make the engine work hard, so denial of service is
  not new in kind, and the malformed images of section 2 were refused with the engine up. A fault in the decoder itself
  is the engine's, and is met by updating the engine.

**(Since 2026-12-15 the UI config has a fourth key, `showMessageStats`, false: `v0.1.md`, B4.)**

**The page takes the UI config's defaults on a device's first visit only,** and keeps its settings by origin: the
Mac's name and its HTTPS port.

- **The devices' session puts another app on each device** (`phone/install`): `local.auster.mobile`, signed by the
  owner's LLC, where the owner's iPhone and iPad had a build signed by the owner's personal team, `local.auster.mobile.personal`
  (the same app under another identifier, so that `local.auster.mobile` was never registered to the personal team). It is a new app to
  iOS. Its page store is empty, it is paired with no Mac, and iOS has never asked it for the camera.
- **So each device shows the camera's new sentence at its first scan,** when the app is built from a commit that holds
  step 7's `Info.plist`. A device that got the LLC-signed app from an earlier commit has it deleted and installed again
  before PH5: the owner's iPhone and iPad did, on 2026-12-13.
- **Each device's first visit to the second Mac's page takes 1 from the UI config.** That holds for a device paired
  first with the household's Mac and then moved, since the second Mac's page is another origin. The household's Mac
  writes two keys until v0.2.0, so a device's page for it keeps the size off; that Mac takes no photos (section 4), so
  the setting does nothing there. This is the web's rule, not yet seen in the app, and PH5 reads the setting once on
  each device.
- **The two Macs must differ in name.** Each front door takes the next free port above the old one for HTTPS
  (`front-door.md`, "Ports"), so the port is usually the same number on both, and the name is what tells the origins
  apart. If the two went by one name, the devices would pair with the second Mac first.
- **No browser keeps the size off against a Mac that takes photos.** With v0.2.0 every device's page is at a new
  address, the front door's (`front-door.md`: its conversations "stay at the old address"), and is first visited
  under the three-key UI config.

**HEIC.** A photo from the library arrives as JPEG (section 2). A HEIC file picked from Files does not: the page then
runs `import("https://cdn.jsdelivr.net/npm/heic-to@1.5.2/dist/heic-to.js")` (read from b12359's bundle by a lens).

- In the app every address but the Mac's is blocked (`phone/Auster/Chat.swift:43-51`), so the import fails and the file
  is skipped without a word.
- In a paired browser nothing blocks it: code from a third party would run in the page that holds the conversations.
- **Decided, for the owner to object to (VD5): the front door answers the chat page's files with a
  Content-Security-Policy under which scripts load only from the Mac itself.** The page's files are the engine's,
  passed for `pageFile` paths (`door/routes.go:164` and 264); the header is set on those answers in the door's `rewrite`
  (`door/engine.go:226`), which today leaves them alone. The policy aimed at is `script-src 'self'`. If PH3a shows the
  page needs more (an inline start script, a worker from `blob:`, WebAssembly), which is expected if the engine's page
  starts from an inline script, the policy is the smallest that makes
  the page work and still names no host but the Mac.
  **As built at step 6 (2026-12-14):** `script-src 'self' 'unsafe-inline' 'unsafe-eval'; worker-src 'self' blob:`, read
  from the page's bundle at b12359; narrowed the same day, below. Its start script is inline and names a bundle file that changes with each build of
  the engine; pdf.js starts its worker from a `blob:`. A script from any other host is refused.
  **Measured by PH3a (2026-12-14), in Chromium and in WebKit, the app's engine, each policy in a fresh browser:** the page works, a photo, a PDF
  as text and a PDF as a picture included, under `script-src 'self' 'unsafe-inline'; worker-src 'self' blob:`, with no
  eval of either kind: the one eval the page reaches is a probe of its validation library, inside a `try`, which changes
  nothing when refused; the others need the page's tools, which `customJson` turns off. `worker-src blob:` is needed:
  without it pdf.js's worker is refused, the PDF goes out with no text, and the model made an answer up. pdf.js loads no
  WebAssembly here, since the page gives it no `wasmUrl`. The start script's hash could stand for `'unsafe-inline'`, but
  it changes with each engine build. **The policy is now that one** (`0c97e30`): `script-src 'self' 'unsafe-inline';
  worker-src 'self' blob:`, with T252's new mutant T252e, which puts `'unsafe-eval'` back; `common/frontdoor` rebuilt.
  **Since `docs/plans/history.md`'s step 6a (2026-12-21) the policy also holds `connect-src 'self'`**, so that the page's
  requests reach the Mac alone; a photo and a PDF were measured under the three first (that plan, section 5).
  **Since 2026-12-27 it refuses whatever it does not name,** because scripts and requests were not the only way out. An
  answer that named a picture at another address made the browser ask that address for it, as the answer came, with
  whatever words the address held; so did three kinds of diagram, and the preview of an answer's HTML, once pressed.
  Found while the Inkling plan was written (its section 3). In the app the page was kept to the Mac already
  (`phone/Auster/Chat.swift`); in a paired browser it was not, in v0.2.0 either. The policy as it is now is
  `default-src 'self'`, the three above, `style-src 'self' 'unsafe-inline'`, `font-src 'self' data:`, `img-src 'self'
  data: blob:`, `media-src 'self' data: blob:`, `object-src 'none'`, `base-uri 'none'`, `form-action 'self'` and
  `frame-ancestors 'none'`. **Measured the same day, in Chromium and in WebKit,** with the suite's stub engine in the
  model's place (`scripts/photos/outside.py`): of eighteen ways to name another address, four were fetched as the answer
  came and three more at a press of Preview; under this policy none is. With the pictures' part alone (`img-src` and the
  last five), the preview still fetched a stylesheet and a frame, hence `default-src`. An ordinary answer, a photo, a
  PDF's text and its pages as pictures were as under the three (`ph3a.py --stand-in connect closed`). What it does not
  stop is a link that somebody presses. T252g and T252h hold the two new halves; both scripts are run again when the
  engine's page changes.
- A HEIC file from Files is then refused the same way in the app and in a browser. It is rare, and section 14 holds it.

**Video: the front door says no until it is measured.** `withoutModelPath` (`door/engine.go:284`) already rewrites every
`/props` a device gets. It also sets `modalities.video` to false where the key is there, and gets a name and a comment
that cover both jobs (`propsForDevice`: no model path, and no video). The page then refuses an MP4, Ogg or WebM in its own
words, as it refused images, and sends no `input_video` (PH3b). A QuickTime `.mov`, the kind an iPhone records, is shown
in the composer and then dropped without a word, nothing of it sent (PH3b, in Chromium; what iOS's picker hands the page
was not measured on a device, and nothing of a video is sent either way). The guard above refuses one sent by any other program with a key. The
engine is not changed. `common/frontdoor` is rebuilt (`front-door.md`, section 13a).

## 8. The phone app

No code changes. WebKit's menu and iOS's picker do the work (section 2).

**The camera's sentence** (`phone/Info.plist`, line 4) is "To read the codes on the Mac's screen." The camera now also
takes photos for the chat, and iOS shows one sentence for both, at the first use, which is the pairing. It becomes:

> To read the codes on the Mac's screen, and to take photos for the chat.

The sentence is honest and not whole: WebKit's camera item also films. A film is refused by the page (section 7), so
the sentence does not promise it. The microphone's sentence, "For the sound of a video you take.", stays: iOS asks for
the microphone when the camera item records, whatever the page does with the file.

## 9. Privacy

Nothing new leaves the home. The reason: the front door passes only pictures carried inside the request, so no device
and no program that comes through the door can ask the engine to fetch one (section 7). A program on the Mac itself
that holds the engine's key can still ask the engine anything on 127.0.0.1, as it can today; and the page loads scripts from the Mac alone (section 7, the policy).

- **On the device.** The page keeps the original photo in its own storage on that device, with the conversation. The app
  leaves that store out of the device's backup (`phone-app.md`, PD4). **PD4 covers the app only:** a paired browser keeps
  the originals in its own site data, which that device's backups may include. Deleting the conversation, or the app,
  removes it.
- **A shared iPad.** Everyone who uses it sees the same conversations, now with their photos.
- **On the way.** The page sends the photo, shrunk, inside the chat request to the Mac's front door, over HTTPS on the
  home network, like every question. It is sent again with each later question of that conversation.
- **Where a photo was taken.** A photo the page shrinks is sent without its location. One at or under 1 megapixel is sent as it is, location included. The copy kept on the
  device always holds it. The model is not shown it, and it stays in the home. (The page draws a photo again only when it
  is over the limit, or when it is a JPEG whose orientation is above 1.)
- **The front door** passes the request to the engine on 127.0.0.1. Its records are devices, accounts and sessions
  (`door/records.go`), and it writes no request to a file. Its log (`logs/door.log`, capped; `door/main.go:61-68` and
  106-110) holds: its start, or why a start failed (`door/main.go:115-207`); a pairing made, refused or failed, by device
  and account id (`door/routes.go:347-410`); a revoked device cut off; the engine not reached; "delete of a kept answer
  failed" (`door/engine.go:159`); and, for plain HTTP sent to its port, the method, path and status (`door/net.go:125`).
  None holds a body, a question or anything of a photo. The guard's refusals are not logged.
- **The engine** holds the photo in memory while it answers. What it made of it stays in the prompt cache, which is one
  cache for everyone, up to 8,192 MiB of ordinary memory (`--cache-ram`; less on a smaller Mac since 2026-12-16, `give-way.md`, GW12), with no part of it set aside for
  each person. It stays until other conversations replace it or the engine restarts. The engine writes none of it to a
  file; macOS may swap memory to disk, as for any program. The engine is given no `--slot-save-path` and no
  `--media-path` (`common/auster-engine:384-388`), so it has nowhere to keep a conversation on disk. Its log held
  nothing of a photo or a question (section 2).
- **A PDF.** With vision on the page offers "parse PDF as images", off by default. Turned on, each page of the PDF goes
  as an image of about 1,100 tokens, so a long PDF overruns a person's context. It is left as the page has it (section 14).
- **Fetching the part** is one more request to Hugging Face at install, like the model's: no login, no account, and the
  person's `curl` settings ignored. It says which file a Mac fetched and nothing about the household.
- `history.md`, which keeps conversations on the Mac after v0.2.0, has to decide what it does with photos.

## 10. Steps

1. `check it` on this plan, its fixes folded and the fold checked.
2. **PH2: done 2026-12-12** (section 2). **PH3a,** by tool, with order 2 beside the household's engine (section 11).
3. **PH1: done 2026-12-12** (section 2). Order 1's photos fell short of its pass condition: VD8, answered 2026-12-13.
   No new order 1 is built.
4. The registry's reader, the gate (`uses vision` too) and the report, with T246. T55's three tests, T48, T49, T53 and
   T39 amended. The fixture `tests/fixtures/v0.1.4/` and the stubs' `/props`. `registry.tsv` not yet changed.
5. The driver, the capability rules, the command, the engine job and the check job, with T247 to T251, T255 and T256;
   T28 and T70 amended.
6. The front door: the guard, the policy and `/props`, with T252 to T254, and `common/frontdoor` rebuilt. **Then PH3b** (both passed 2026-12-14).
7. `registry.tsv`: the new order 2's build line from PH1's figures, and the order line of three, `old1 new2 old2`
   (section 4). T56, with its new cases and its three mutants of `registry.tsv` (section 11), and
   `tests/fixtures/capability/household.tsv` left as it is: A6's two builds, section C's fixture, which T88 to T93 and
   T102 stand on. The new build line goes below today's two, and the new `order` line below the old one, which stays:
   a judgement is changed by a later line, never edited in (`v0.1.md`, D3.9, lines 1845 to 1846). `registry.tsv` is
   then twelve lines: the version line, two comments and nine records. `phone/Info.plist`. Order 1's part is deleted
   from the development workspace, where nothing needs it now, and `CLAUDE.md`'s "Places outside the repo" says so
   then. The recipe's README and findings (the part's source, commit and licence), `README.md`, `CHANGELOG.md`, `docs/api.md`, the notes in `v0.1.md`, and
   `scripts/photos/` named in `CLAUDE.md`.
8. The devices' session (`SPEC.md`, item 4), with PH5 in it; the second Mac, of 32 GB, installed from a pushed commit
   of `main` (below). It is the Mac on which photos are tried on a real install.

**Steps 4 to 7 do not wait on VD7.** Only step 8 does: VD7 is about how the second Mac is installed.

**The household's own install is not updated before the release** (cut 2026-12-13, with VD8's answer). It is a 64 GB Mac
and serves today's order 1 under the new order line too (section 4), so an update would answer no photo there. It gets
the new programs with v0.2.0, as every household does. **Updated before it after all, 2026-12-17,** for Auster's own address
([`own-address.md`](own-address.md), section 8): the model is the same, and it still answers no photo.

**Where the new registry comes from before the release.** An installed Mac reads `registry.tsv` from the branch
`release`, and `install.sh update` follows `release` only (`v0.1.md`, line 1604). `release` holds v0.1.4 until v0.2.0 is
published, so the second Mac would not see the new build that way. There are three ways, and **decided: the first, which
needs no publication.**

- **The driver run from a clean copy of a pushed commit of `main`.** It is how `docs/release.md`, step 5, runs a tag's
  driver before `release` moves, and how the development Mac's install took the front door (`front-door.md`, "The trial,
  before the release"). No tag is made and `release` does not move.
  - The second Mac, from nothing: `driver.sh install <recipe id> --commit <that commit> --line tag --version v0.1.4`,
    from a copy of the tree made with `git archive` and carried over. The stamp then says `tag`, and that Mac makes no
    update checks of its own (D3.2), which is right for a Mac ahead of the release. **After v0.2.0 it stays there:**
    with a `tag` stamp `auster update` never moves it, and it joins `release` only when the installer's line is
    pasted on it again (VD7).
  - **The install's question is read first.** It gives the download and the context a person gets, and not the
    build's id (`au_facts`, `common/driver.sh:600`); both orders 2 have one model file. For the new order 2 on a 32 GB
    Mac they are 15.2 GB, the model with its part, and 8,192 tokens (sections 4 and 5). For today's order 2 they are
    14.3 GB and 9,216. The fit there was measured with a GPU limit of 26,000 and of 24,576 MiB, and on 2026-12-16 with that Mac's own
    figure, 25,559, which gives the new order 2 too; in all it has 58 MiB to spare. If the question gives today's order 2's figures, the new build did not
    fit, no photo can be tried on a real install, and this plan is changed before PH5 goes on.
- A test release through the test variables (`v0.1.md`, D7, UL2): more to set up, and it proves nothing the first way
  does not.
- A published release before v0.2.0: a publication, with its gate and its tag that can never move, for a version no
  other household is waiting for. Not taken.

## 11. Tests

**By tool, in `tests/run.sh`,** with the stubs. Each mutant is seen red. The highest number in use before this plan is
T245 (`mac-app.md`); this plan takes T246 to T256.

**Stubs and fixtures first.**

- `tests/stubs/llama-server` gains a setting, `vision`: `true`, `false` or `none`. Unset, its `/props` carries
  `modalities {vision: true, video: true, audio: false}` when it was started with `--mmproj`, and no `modalities`
  otherwise, as the engine does.
- The same stub's `/props` can also be set to answer 401, 500, or a body that is not JSON, for T249.
- `tests/stub-engine.pl` gains a way to answer a given `/props`, for the front door's tests.
- `install_registry` (`tests/install-helpers.sh:99`) takes a build with a vision part: order 2's stand-in model with a
  stand-in part, under a third build id. Its order line is already the caller's to give. The tests that must serve
  that build set a Mac where order 1 does not fit, by the test variables: 36 GB and 27,648 MiB, as
  `tests/t52-update-same-files.sh:21` does.
- **`tests/fixtures/v0.1.4/`** holds the released reader and its siblings, from `git show v0.1.4:`:
  `common/registry-lib.js`, `registry.js`, `capability-lib.js`, `capability.js`, `updates.sh`, and `common/auster` for
  T256. Its README lists each file's sha256, and T00 checks them, since the suite has no `git`. The precedent is
  `tests/fixtures/v0.1.3/` and `tree_v013` (`tests/install-helpers.sh:218`). v0.1.4's engine job is v0.1.3's byte for
  byte (`git diff v0.1.3 v0.1.4` changes `common/auster`, `common/driver.sh` and `install.sh` only), so T256 takes it
  from that fixture.

| Test | Passes when | Mutants |
|---|---|---|
| T246 The registry | A build line of 21 fields is read with its part, and one of 14 as today. One of 21 whose seven are all `-` is read as a build with no part, and a field 22 after them is kept and not read. A line of 15 to 20 fields, with `-` in some of the seven and not all, or with a part's field that fails its pattern (a repository with `..`, a size with a letter), is passed over with its reason. The report's fields 34 to 40, `-` each for a build with no part however its line spelled it. A part whose tier the recipe does not allow rules the build out as `tier`. The gate fails 15 and 22 fields, and writes a `uses vision` record. **With v0.1.4's files** (the fixture): the new build accepted, seven fields kept, its `raw` line byte for byte; and, with the fixture's order of three (`old1 new2 old2`), an update check on a Mac serving today's order 1 says `same`, and one on a Mac where order 1 does not fit, serving today's order 2, says `waiting` for the new order 2 with a download of 0, since that reader counts the model and the engine only and both are held (the true figure is the part's 878 MB, which the new driver's question gives). In both the fixture keeps the old order line above the new one | the part's fields not matched; 17 fields read as a build with no part; seven `-` passed over; the part's tier not judged; the gate taking any count |
| T247 An install with a part | The question's download is the model's and the part's together. The publisher is asked about the part; it is fetched from the address that names its commit; a wrong sha256 is deleted and the install stops with exit 5; one cut short resumes. It is read-only in `store/` under its sha256. The candidate's arguments hold `--mmproj` and that sha256. `serving` is five lines, its build line the registry's byte for byte | the part left out of the download's size; its sha256 not checked; the candidate started without it; the part fetched from the branch's address; the part left writable |
| T248 The engine's arguments | For a build with a part: T70's list with `--mmproj <sha256>` after `-m`, and nothing else new. For one without: T70's list. Neither holds `--media-allow-private-urls`, `--mmproj-url`, `--video-ffmpeg-dir` or `--media-path`. A `serving` whose build line has 17 fields, or a part's sha256 of 63 characters, of `../x`, or holding a space: no start, `engine-hash`. A part missing from `store/`, and a model missing: no start, `engine-hash`, each with its sentence. The UI config is exactly three keys, `maxImageMPixels` the number 1 last, for a build with a part and for one without | `--mmproj` passed to every build; passed to none; the file's name passed in place of its sha256; the setting left out; the setting written as `"1"`; written only for builds with a part; the missing file not checked |
| T249 The install test asks `/props` | A candidate whose `/props` says `vision: true` passes, and the driver says its Photos line. One that takes the option and says false, gives no `modalities`, answers 401 or 500, or answers what is not JSON, fails: `test.out` holds `vision fail` with its reason and `result fail`, the descriptor goes to `failed/`, the recipe's test is not run and nothing serves. The key is in no argument of any `curl` the run made. A build without a part is not asked | the question left out; any answer taken; no `modalities` taken as a pass; every build asked; the key on the command line |
| T250 An update to a build that sees | On a Mac where order 1 does not fit, from today's order 2: the question names the part alone as the download, the model is not fetched again, the new build serves and the old one is in `kept/`. Then `auster rollback`: back with no download, the engine's arguments without `--mmproj`, and the hold written. **After the rollback the update check says `same`,** with the fixture's order of three, and `auster status` offers no update | the model fetched again; the part's bytes left out of the question; the old arguments kept after going back; the hold not given to the check (`common/updates.sh:572`), so the new build is offered again |
| T251 Repair, verify, cleanup | The part changed on disk: `auster update` names it, fetches it alone, from the address in `serving`'s own line with the tree's registry naming another, and runs no test. A part missing is fetched alone the same way. `auster verify` names it. `auster cleanup` leaves a part a descriptor names and removes one that none names. After T250's update, cleanup leaves the part and the model the two builds share; after the rollback, with the new build's entry removed, cleanup lists the part. With both builds on the Mac, the `desc` line of the one with a part has eleven fields and the other's ten | the part left out of the files checked; the address taken from the tree; `auCapFilesOf` without the part, so cleanup deletes it; a ten-field `desc` line read for a build that writes eleven; the awk of `common/auster:1831` without the part; the writer giving eleven fields to a build without a part |
| T252 `/props` and the page through the door | Through the committed front door, a `/props` with `video: true` reaches the device with `video` false, `vision` true and no `model_path`, and the same when the device sent `Accept-Encoding: gzip`. No absolute path is anywhere in the `/props` a device gets. One with no `modalities` comes through as today, and one that is not JSON is answered as today. The chat page's files carry the Content-Security-Policy; `/props` and the API's answers are as before | the rewrite left out; `vision` set false too; the policy left out; the policy naming another host; the policy allowing eval again (T252e) |
| T253 The 16 MiB | A chat request of 16 MiB less one byte, holding an image, reaches the stub engine with the image's string unchanged (its sha256) and the body equal as JSON. A request within the limit sent chunked, with no Content-Length, arrives whole, with a Content-Length and no transfer encoding. One of 16 MiB and one byte is refused 413 `too_large`, with a Content-Length and without one, and the engine sees nothing | the limit not applied; applied only to a declared length |
| T254 The door's guard | Through the committed front door: a chat request whose part is an `image_url` with an `https://` address, one with `http://`, one with `file://`, an `input_video` and an `input_audio` are each refused 400 with the door's words, and the stub engine sees nothing. A `data:image/jpeg` part arrives byte for byte. A body that gives `messages` twice: with the first clean and the second holding an `https` address it is refused (Go's reader keeps the last); with the first holding the address and the second clean it reaches the stub engine with one `messages`, the clean one. A message with no `content`, or a null one, passes; a `content` that is a number or an object is refused 400. A body with bytes after its JSON object is refused 400. A body that is not JSON is refused 400 | the check left out; `http` allowed; the body passed as it came (the reversed duplicate then reaches the engine twice over); bytes after the object let through; a `content` of any type passed |
| T255 The check job's fit with a part | For a served build whose model is `publisher` and whose part is `endorsed`, the check job's fit says `yes` at its setting. For a build without a part it is as today | the check job's reader refusing a build line of 21 fields (`common/auster-check:290`) |
| T256 Older programs, a new descriptor | With v0.1.4's programs put over a Mac that serves a build with a part: the engine job starts it without `--mmproj`, and nothing else differs from T70's list; its `auster cleanup` lists the part, and on a yes removes it; with the new programs back, the engine job says `engine-hash` for the missing part and starts nothing; then `auster update` names `vision` missing, fetches it alone, and the engine starts with `--mmproj` | `vision` left out of the files an update checks, so the part is not fetched again |

**Amended, each opened at `43232a9`:**

- **T28** (`tests/t28-update-isolated.sh:7` and 54) and **T70** (`tests/t70-engine-arguments.sh:29`): their "never
  `--mmproj`" is said of a build without a part. T70's UI config (lines 35 to 37) becomes the three keys.
- **T70's trailing field gets lines of its own.** Its `inject` helper (lines 43 to 57) sets one field and takes either
  the same list or `engine-hash`, so through it a field 22 would leave 15 to 21 empty and pass as a refusal. The new
  case writes a build line with seven `-` and then a field 22, and asserts three things itself: the start says
  `starting`, the arguments are the same list, and `cut -f22` of `serving`'s build line is the field as written.
- **T55's three:** the unknown fields move to 22 and on (section 4). In `tests/t55-registry-raw.sh` the count at line 16
  becomes 40 for each build line, and the `extra` of 2 stands under section 4's rule.
- **T53:** the vision part's tier, judged with the model's.
- **T48 and T49:** the counts a build line may have, and one value inside and one outside for each of the seven patterns.
- **T39:** the `uses vision` record and the publisher asked about it.
- **T92, T91 and T135,** for the question's words (section 5). T92 (`tests/t92-install-question.sh:17`): the install's
  Download line for a build with a part names the part's file and its repository, and for one without is today's.
  T91 (`tests/t91-update-question.sh:27`): the update's Download line names the part alone when the model is held.
  T135 (`tests/t135-time-machine.sh:51`): the Backups figure counts the part. Mutants: the part's repository left out
  of the install's line; the part left out of the update's list; the part left out of the Backups figure.
- **T56,** at step 7: the repo's own registry. **`tests/fixtures/capability/household.tsv` does not change:** it stays
  A6's two builds with the order `B1 B2`, and T88 to T93 and T102 stand on it (`tests/t88-capability-macs.sh:22` and
  29 to 30 expect two builds, and order 2 at 15,360 on 36 GB). T56's three assertions on the file move
  (`tests/t56-registry-real.sh:48-59`): the records are A6's seven, then the new build line, then the later order
  line; the count is "12 2", twelve lines with two comments and nine records; and the fixture is compared with
  `registry.tsv` less the new build line and the later order line. **T56 is the test that holds the rollback on the
  shipped file.** The repo's `registry.tsv`,
  read with the reader of `tests/fixtures/v0.1.4/`: the new build line is accepted; the later order line is the one
  read, and names three builds,
  today's order 1 first and the new order 2 ahead of today's; a 64 GB Mac serving today's order 1 says `same`; and a
  32 GB Mac back on today's order 2 with the new order 2 held says `same`. Its three mutants are of the registry itself
  (`# file: registry.tsv`): today's order 2 left out of the later order line; the new order 2 placed first, which is VD8's
  (c) and turns the 64 GB Mac's `same` to `waiting`; and the new build line given a field that fails one of v0.1.4's
  patterns. T246 and T250 cannot hold these, since they run
  on `install_registry`'s fixtures, before `registry.tsv` changes.

**No test for the camera's sentence:** a test that compares a constant with itself would not fail for the wrong words. It
is read once on a device (PH5).

**Measured by tool on the development Mac, with real models,** run by hand, not part of the suite. PH1, PH2 and VD8's
comparison were run from a scratch folder that is deleted. PH3a makes `scripts/photos/`, with its proxy, and PH3b is
added to it. Done 2026-12-14: `ph3a.py`, `ph3b.py`, `ph3lib.py` and `proxy.py`, run as `/usr/bin/python3 -I
scripts/photos/ph3a.py` (or `ph3b.py`); their reports are kept in the workspace's `runs/ph3a-*` and `runs/ph3b-*`.
**A PH that fails stops the build until this plan is changed.**

| | What | When, and what passes |
|---|---|---|
| PH1 | **Done 2026-12-12** (section 2): passed but for order 1's photos, one of the first two answered wrongly (VD8). With the household's engine stopped: order 1 with its part, named by its sha256, loads; the engine's memory report for each order at four people and 32,768; two photos answered by order 1; the recipe's test passed by each with its part; `/props` read for its `audio` value and for any path | Before step 7. What order 2 needs of it passed: it loads with its part, the recipe's test passes, `/props` holds no path, and its figures are taken, the new build line's fields 8 to 10. Order 1's photos fell short, and VD8 answered that: order 1 gets no line |
| PH2 | **Done 2026-12-12** (section 2): photos of five shapes, whole and shrunk; the part named by its sha256; the engine's log; malformed images | Passed: `maxImageMPixels` is 1, a request holds about twenty photos, and the door needs no size check |
| PH3a | The page opened fresh in a headless browser, against a test engine with order 2, its part and the three-key UI config, under the policy of section 7. The door's header is not built until step 6, so the tool adds it itself: a proxy of a few lines in `scripts/photos/`, between the browser and the test engine, that sets the header on the page's files. A 12-megapixel JPEG set on the page's file input. A HEIC set on the input | Before step 5. Passes when the stored setting reads 1, the image sent is 1 megapixel or less, the page loads, sends and shows an answer under the policy, and the CDN import is refused. If the page needs a wider policy, the smallest that works is written into section 7 before step 6. What is sent for the HEIC is written down |
| PH3b | Through the built front door, by tool: a video set on the page's input; a chat request with an `https` image address | After step 6. Passes when the page refuses the video and no `input_video` is sent, and the door refuses the address with the engine seeing nothing |

**In the devices' session** (PH5; `SPEC.md`, item 4), what no tool reaches. **Photos are tried against the second Mac,**
of 32 GB, installed from nothing (section 10). The household's Mac serves today's order 1 and takes none.

- **First the install's question on the second Mac is read** (section 10). PH5 goes on only when it gave the new
  order 2's download and context.
- **The LLC-signed app is on each device** (`phone/install`; section 7). The devices are paired with the household's
  Mac first, as `phone-app.md`'s exit criterion 3 has it, and then **moved by the second Mac's code:** `auster pair`
  on that Mac, the code scanned from the app (a long press on its icon, Scan a code), and Go on at "This code is from
  a different Mac" (`phone-app.md`, sections 5 and 6). That move is that plan's exit criterion 4. Conversations are
  not deleted. Where the second Mac comes first in the session, a device pairs with it from nothing.
- **The camera's sentence is read on the first device to scan a code,** whichever Mac's.
- **On each device the page's size setting is read once:** it is 1, with nothing set by hand (section 7).
- **Then:** the camera item in WebKit's menu on a real iPhone and iPad; a photo taken and answered; the real picker
  with a HEIC and with a 48-megapixel photo; the same on the child's iPad, if `phone-app.md`'s PM1 found a way through for it; and two people sending photos at
  once.
- **Afterwards** each device goes back to the household's Mac by that Mac's code, the same way.

PH5 passes when each photo is answered with nothing set by hand, the 48-megapixel one included, and both people get
their own answer. PM1 is not measured yet: if it fails, PH5 passes without the child's iPad.

## 12. Exit criteria

1. This plan checked (`check it`), its fixes folded and the fold checked, before anything is built.
2. PH1 done, its shortfall on order 1's photos answered by VD8. PH2, PH3a and PH3b each passed as section 11 says,
   and their figures written here. A PH that fails stops the
   build until this plan is changed.
3. T246 to T256 pass and the amended tests with them, T56 with its three mutants of `registry.tsv` among them. The commands: `tests/run.sh` ends with `test files failed: 0`;
   `tests/run.sh --mutants` for each of T246 to T256 shows every mutant red; `phone/test` is green.
4. `registry.tsv` passes its gate with the new order 2's build and the order line of three, `old1 new2 old2`.
5. **In the devices' session:** the second Mac, of 32 GB, installed from nothing by the driver from a pushed commit of
   `main` (section 10), serves the new order 2, and its question gave the download with the part, 15.2 GB. On an iPhone and an iPad paired
   with that Mac, a photo taken with the camera and one from the library are each answered, with nothing set by hand.
6. The recipe's README, the findings and the changelog say what was built, and the guide's Phones and iPads page
   (`SPEC.md`, item 5) has the words for photos: the camera, the library, and that a film is refused.
7. This plan's header turned as-built.

**Rollback.**

- **A household:** `auster rollback` goes back to the build it served before, which has no vision part, with no download
  and no test, and holds it there until `auster unhold` (`au_cmd_rollback`, `common/auster:1637`). The page refuses
  photos again. **It stays there:** today's order 2 is in the order line behind the new one, so the update check says
  `same` (section 4; T250). The part stays in `store/` until `auster cleanup`: 0.88 GB.
- **The release:** a later `order` line that names today's order 2 ahead of the new one (`old1 old2 new2`) offers
  every Mac that serves the new build the way back at its next check (measured, section 4). Its cost: each household runs `auster update` and answers its question. Nothing is
  fetched, since the model and the engine are the ones held, but the build is tested, and on a Mac that cannot hold
  both builds the chat does not answer while it is. A part found to be wrong is a `withdraw` of its build.
- **Auster's own programs** go back as always (`jobs/previous/`). Older programs read the new line and start the build
  without its part; their cleanup may delete the part, and the next update fetches it again (section 5; T256).

## 13. The owner's decisions

| | Question | Decided |
|---|---|---|
| VD1 | Photos before v0.2.0, or after | **Before** (2026-12-12: "Before v0.2.0") |
| VD2 | Order 2's part comes from unsloth, linked from Mistral's card, while its model is Mistral's own file. The build then stands on `endorsed` for one of its two files | **Yes** (owner, 2026-12-12: "Yes to 3 recs"). Order 1 stands there whole, and the recipe allows the tier. The other way was order 2 without photos, so a smaller Mac would get none |
| VD3 | The household's engine stopped for PH1, about a quarter of an hour, and when | **Done 2026-12-12,** about five minutes (owner: "No one in the house can use it since they can't install the app so the rule is predicated on a constraint that doesn't exist yet") |
| VD8 | Order 1 sees less well than order 2 (section 2, PH1). Photos on order 1 as they are, or first a fair comparison of both orders on photos of the kind a household asks about: a plant's leaf, a label, a receipt, a dish, a note, a room | **The comparison first** (owner, 2026-12-12: "Yes, compare first"), with one more stop of the household's engine of about ten minutes. It decides whether the new order 1 is built at all. If order 1 reads household photos poorly, the registry gains only the new order 2, and a Mac serving order 1 gets photos once a model that sees well fits it. **Measured 2026-12-13** (section 2), a two-minute stop: of sixteen photos, order 1 answered 5 right and 10 wrong, and order 2 answered 10 and 8 right. Then four ways: (a) the new order 1 as planned, with photos that are wrong more often than right; (b) only the new order 2, so that a Mac where order 1 fits, the household's among them, stays without photos; (c) the new order 2 placed before order 1, so that such a Mac serves order 2's smaller model for chat too; (d) photos after v0.2.0. **(b)** (owner, 2026-12-13: "B"). Each Mac serves the first build in the order that fits it, and the driver has no way to choose another, so the household's Mac keeps today's order 1 and a smaller Mac gets photos. Folded 2026-12-13 into sections 1, 3 to 5, 7 and 10 to 14 ("Fold of VD8's answer", below) |
| VD4 | The camera's sentence (section 8) | **As written** (owner, 2026-12-12: "Yes to 3 recs"). It is what iOS shows a household at pairing. The camera item also films, and the page refuses the film |
| VD5 | The front door answers the chat page with a policy under which scripts load only from the Mac (section 7) | **Decided by this plan, for the owner to object to.** Without it a HEIC file in a paired browser runs a third party's code in the page that holds the conversations |
| VD6 | The app deleted and installed again on the owner's iPhone and iPad before PH5 (section 7) | **Yes** (owner, 2026-12-12: "Yes to 3 recs"). Their pages keep the size setting off otherwise, and the new camera sentence is not shown. **Since 2026-12-13 none is needed:** the devices' session puts another app on each device, signed by the owner's LLC, which starts with an empty page store and has never asked for the camera. The yes covers the one case left, a device that got that app before step 7's `Info.plist` (section 7) |
| VD7 | The second Mac is installed before v0.2.0 from a pushed commit of `main`, with a `tag` stamp (section 10). It then makes no update checks of its own, and joins `release` after v0.2.0 only when the installer's line is pasted on it again | **Yes** (owner, 2026-12-14, the day the second Mac arrived: "Yes"). The question's first half, the household's Mac taking the new builds before the release, fell away with VD8's answer: that Mac serves today's order 1 either way, and is not updated before v0.2.0 (section 10) |

Decided by this plan, for the owner to object to: video said no at the front door; the front door refusing every chat
part but text and a picture inside the request, and sending the engine a body it rebuilt; no picture question in the
recipe's test; the 16 MiB kept; `maxImageMPixels` 1; today's builds left in the registry, not withdrawn, and kept in the
order line, today's order 1 first and today's order 2 behind the new one, so that a Mac where the new build does not
fit keeps today's without photos; the household's own install not updated before the release; no device's app
reinstalled before PH5, unless the LLC-signed app reached it before step 7; no time taken by hand in PH5; the model
checked for at the engine's start, with the part.

## 14. Not in this plan

- A picture question in the recipe's test. When it comes, the picture is one the project makes itself, a plain shape of a
  plain colour, so that no licence is in question.
- Video, a short clip included, and sound.
- Raising the engine's cap on a photo (`--image-max-tokens`), for fine print such as a letter or a receipt. Whether fine
  print is readable at the default is not measured.
- A PDF sent as images (the page's `pdfAsImage`, off by default): left as the page has it, with no limit of Auster's.
- A HEIC file picked from Files. Photos from the library arrive as JPEG.
- Photos kept on the Mac (`history.md`).
- A larger limit at the front door, or a count of photos shown to the person.
- A photo taken out of the model's context once it is old.
- The page's setting changed on devices that were set up before.
- A vision part for any other recipe.
- Photos on a Mac that serves order 1, the household's 64 GB Mac among them: they wait for a model that sees well and
  fits such a Mac (VD8).

Each is a line for "After v0.2.0" in `SPEC.md` if it is wanted, and nowhere else.

## Review corrections (triple-check 2026-12-12)

Pass 1, five lenses. Each correction is folded into the sections named; this list is the record, not the rule.

**Blockers.**

1. **Rollback did not hold** (architecture and rollout). A build out of the order line is not counted as served, so
   after `auster rollback` every check offered the smaller model. The order line now names four builds,
   `new1 old1 new2 old2`. Sections 4, 12 and 13; T246, T250.
2. **The engine could be asked to fetch** (security and privacy). With a part loaded it takes `http(s)` image addresses,
   and video and audio parts. The front door now reads each chat body, refuses every part but text and a picture inside
   the request, and sends a body it rebuilt. Three options join the never-passed list. Sections 3, 6, 7, 9 and 13; T248, T254.
3. **The registry's growth rule broke T55** (builder simulation). Fields 15 to 21 are the part or seven `-`; unknown
   fields start at 22. T55's three tests move. Section 4; T246.
4. **The check job would answer `unknown` for order 2** (builder simulation). Its one-build registry allowed the
   model's tier only. It now gives both. Section 5; T255. (Corrected at build, 2026-12-14: the tier never ruled a kept
   build out; the cause would have been the reader's count of fields. Section 5.)

**Should-fix.**

5. The report prints the seven as fields 34 to 40 from a list of their own, and the repair writes seven `-` for a line
   of 14 (correctness). Sections 4 and 5.
6. The release gate asks the publisher about the part: a `uses vision` record (architecture and rollout). Section 4; T39.
7. Two more bash copies of what a descriptor names, at `common/auster:1824` and 1831; the `desc` line's eleventh field;
   older programs and cleanup (builder simulation). Section 5; T251, T256.
8. T70 holds the UI config byte for byte, and the comment said two keys (builder simulation). Section 7.
9. The install test's `/props` question: the key in a file, JXA, its words in `test.out`, its failures (test plan,
   security). Section 5; T249.
10. In code the part is "vision" (builder simulation). Sections 1 and 5.
11. `set -u` under bash 3.2 and an optional option (builder simulation). Section 6.
12. A part missing at the engine's start; decided that the model is checked too (correctness). Section 6; T248.
13. `withoutModelPath` renamed for its second job (correctness). Section 7.
14. Devices set up before keep the setting off, the owner's two among them: the app installed again before PH5
    (architecture and rollout). Sections 7, 11 and 13.
15. A HEIC from Files imports code from a CDN: the page's policy (security and privacy). Sections 7, 9 and 13; T252, PH3a.
16. A PDF as images overruns a context (correctness and third-party facts). Sections 9 and 14.
17. Privacy's words: location, a browser's backups, a shared iPad, the one prompt cache, the door's log (security and
    privacy). Section 9.
18. The camera item also films (security and privacy). Section 8.
19. The measurements restructured: PH2 done, PH3 split into PH3a and PH3b, two that decided nothing dropped (test
    plan). Sections 10 and 11.
20. Where the new registry comes from before the release: the driver from a pushed commit of `main`, no publication
    (architecture and rollout). Sections 10, 12 and 13.
21. Tests: the stubs' `/props`, the v0.1.4 fixture, more cases and mutants in T246 to T253, the amended list, pass
    conditions and commands (test plan). Sections 11 and 12.
22. Small: the commit cited; `auRegBuildsFor` at line 349 and `au_desc_read` at 740; the stored part's size for each
    order; the outage's words; the tier as a restriction in a trailing field; about twenty photos to a request
    (correctness).

**Measured with the pass, inline:** a part named by its sha256 loads; the engine's cap and `maxImageMPixels` 1; the
engine's log; malformed images; iOS's picker converting HEIC; the order line of four against the released reader; the
32 GB Mac. All in section 2 or 4. **Decided not to measure:** the engine's fetch of an `https://` image (section 2).

### Second-pass re-check (2026-12-12)

A fitted re-check of the fold, one lens. No blockers.

1. T254's duplicate key was the wrong way round for its mutant: the reverse case added. Section 11.
2. Two mutants of T246 and T250 were properties of `registry.tsv`, not of source: moved to T56 at step 7, which holds
   the rollback on the shipped file. Sections 10, 11 and 12.
3. T256's mutant needed a build without a part: moved to T251; T256 has one of its own. Section 11.
4. A `content` that is neither list nor string: absent or null passes, any other type is refused. Section 7; T254.
5. Section 1 said how the Mac is installed in stale words.
6. The fourth bash reader, `_auu_desc`, takes the growth rule and reads the part's sha256. Section 4.
7. T70's trailing-field case asserts `starting` in lines of its own. Section 11.
8. T55's field count becomes 40, and `extra` counts fields after the twenty-first. Sections 4 and 11.
9. `uses vision` starts with the build's id. Section 4.
10. The door's log: refused and failed pairings, a failed delete, a failed start. Section 9.
11. T246's update check with v0.1.4's reader names its Mac and its download of 0. Section 11.
12. The stub's `/props` answers 401, 500 and what is not JSON. Section 11.

Gaps closed, a line each: a hold does not carry to a new build id (4); the second Mac after v0.2.0 (10, VD7); how PH3a
gets the policy before the door has it (7, 11); a chunked request (7; T253); bytes after the JSON object (7; T254);
the chat down after older programs' cleanup until a repair (5; T256); who can still ask the engine to fetch (9).

### Fold of VD8's answer (2026-12-13)

The owner chose (b): only the new order 2 is built (section 13). Not a review pass; the fold was re-checked the same day (the second pass, below).

1. One new build line, order 2's, and none for order 1. Sections 1, 3, 4 and 5; step 7.
2. The order line is three builds, `old1 new2 old2`, in place of pass 1's four, with the reasons for that order.
   Section 4; T246, T250, T56; exit criterion 4.
3. The three-build line measured with the released reader, for a 64 GB and a 32 GB Mac, with a hold, after a rollback
   and with the release's line back. Section 4.
4. The 32 GB Mac's spare over C3 is 58 MiB, not 57; the GPU limit at which the new build stops fitting, 21,011 MiB.
   Section 4.
5. Section 4's memory table holds order 2 alone; order 1's figures stay in section 2 as measured.
6. Section 5's examples name order 2's part, 878 MB, under the publisher's file name, which was checked. Sizes for a
   first install and an update.
7. The Mac that tests in turn is a 32 GB one going from today's order 2 to the new one. Section 5.
8. Photos are tried on a real install on the second Mac, of 32 GB. Sections 1, 10, 11 (PH5) and 12 (criterion 5).
9. PH5: the devices are moved to the second Mac by its code and back afterwards; the install's question is read
   first, and stops PH5 if the new build did not fit. Sections 10 and 11.
10. T56 gains a third mutant, the new order 2 placed first, which holds the owner's choice of (b) over (c) on the
    shipped file. Sections 10, 11 and 12.
11. The fixtures: one build with a part, and a test Mac where order 1 does not fit. Section 11.
12. The release's way back is `old1 old2 new2`. Section 12.
13. VD6 and VD7 reworded for what is still needed and still open. Sections 7 and 13.
14. Photos on a Mac that serves order 1 are named in section 14.

**Cut, asked as `CLAUDE.md` asks ("Does it ship?"):**

- Step 8 of pass 1, the household's own install updated from a pushed commit before the release, with exit criterion
  4's second half and the cost it carried (a daily check that said an update was waiting). That Mac serves today's
  order 1 either way. Sections 3, 10, 12 and 13.
- The app installed again on the owner's devices: none, unless the LLC-signed app reached a device before step 7
  (changed by the second pass, below). Sections 3, 7, 11 and 13.
- The time to a first photo's answer, taken by hand in PH5. Sections 3 and 11.

### Second-pass re-check (2026-12-13)

A fitted re-check of the fold, one lens. No blockers. It reproduced the ten rows of section 4's table and the 58 MiB.

1. The devices' session puts another app on each device, the LLC-signed one from `phone/install`, which starts empty:
   no reinstall, and the camera's sentence is read on the first device to scan. Sections 3, 7, 11 (PH5) and 13 (VD6).
2. PH1's pass condition is what order 2 needs; exit criterion 2 says PH1 is done and VD8 answered its shortfall.
   Sections 11 and 12.
3. `tests/fixtures/capability/household.tsv` does not change, and T56's three assertions on `registry.tsv` move: twelve
   lines, nine records, the fixture compared less the new build line and the later order line. The new `order` line
   goes below the old one, which stays; measured, the reader takes the later one. Sections 10 and 11.
4. No browser keeps the size setting off against a Mac that takes photos: the release notes' line, the guide's words
   and privacy's clause for it are cut. Sections 7, 9 and 12 (criterion 6). Section 14's line stays.
5. The question's Download lines name the part and its repository, and the Backups figure counts it; T92, T91 and
   T135 amended, a mutant each. Sections 5 and 11.
6. Small: "the part's" and "the new line" (10, 12); section 3's row for order 1; an origin is the name and the HTTPS
   port, which is usually the same number on both Macs (7); T250's fourth mutant is the hold not given to the check
   (11); `scripts/photos/` is made by PH3a (11); order 1's part deleted from the workspace at step 7 (10); PH5 passes
   without the child's iPad if PM1 fails (11).
7. Steps 4 to 7 do not wait on VD7; only step 8 does. The status line and section 10.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-12 | 1, full | architecture and rollout; security and privacy; correctness and third-party facts; test plan; builder simulation | agents, with measurements inline | Fable for the first four lenses; Opus for the builder simulation and the measurements | `43232a9` | build-ready-with-fixes, fixes folded, re-check pending |
| 2026-12-12 | fitted re-check of the fold | one lens | agent | Fable | `43232a9` | build-ready-with-fixes |
| 2026-12-13 | fold of an owner's decision (VD8, (b)) | none: not a review | one agent, with the order line measured inline | Fable | `fa7a59e` | folded, check pending |
| 2026-12-13 | fitted re-check of the fold, then its corrections folded | one lens | agent | Fable | `fa7a59e` | build-ready-with-fixes, corrections folded |

Key paths: `registry.tsv`, `common/registry-lib.js`, `common/registry.js`, `tools/check-registry.js`, `tools/release-gate`,
`common/capability-lib.js`, `common/driver.sh` (`au_step7_model`, `au_download_bytes`, `au_candidate_test`,
`au_update_files`, `au_repair_*`), `common/auster` (`au_desc_read`, `au_cmd_verify`, `au_desc_files`, the `desc` lines,
`au_builds_remove`), `common/updates.sh`, `common/auster-engine`, `common/auster-check` (`figures`), `door/engine.go`,
`door/routes.go`, `phone/Info.plist`, `tests/t28-update-isolated.sh`, `tests/t70-engine-arguments.sh`, the three
`tests/t55-*.sh`, `tests/stubs/llama-server`, `tests/stub-engine.pl`, `tests/install-helpers.sh`.
