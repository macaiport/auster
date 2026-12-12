# Photos in the chat

> **Status: written 2026-12-12, not yet checked.** `check it` comes before any of it is built (section 12, criterion 1).
> The owner put it ahead of v0.2.0 on 2026-12-12, answering "Should the household's model see photos before v0.2.0?" with
> "Before v0.2.0". Tracking: `SPEC.md`, "The way to v0.2.0", item 2. Code is cited as it stands at `b37364e`.

## 1. Why, and what decides

A photo picked in the phone app reaches the engine's own chat page today, and the page refuses it: "Images require a
vision-capable model. This model supports: text files, PDFs". Both of the recipe's models can see. The engine is started
without the model's vision part (llama.cpp's `--mmproj`), so it says it cannot.

This plan adds that part to both builds of `household-assistant`: named in the registry, fetched and checked like the model,
and given to the engine at its start. **What decides** is section 12's criterion 5: on a real iPhone, paired with a Mac
installed by the usual line, a photo taken with the camera is answered, with nothing set by hand.

## 2. What is known

Measured on 2026-12-12, on the development Mac (M5 Max, 64 GB; the GPU reports 53,084 MiB), with engine `b12359`.

**The files.** Each was downloaded into the development workspace and matched its sha256.

| Order | Vision part | Bytes | sha256 | From |
|---|---|---|---|---|
| 1 | `mmproj-F16.gguf` | 857,078,496 | `8afb5309…76a4e7` | `unsloth/Mistral-Small-4-119B-2603-GGUF` at `bd93c721…`, the model's own repository and commit |
| 2 | `mmproj-F16.gguf` | 878,054,208 | `88a9f83a…090eb2` | `unsloth/Magistral-Small-2509-GGUF` at `77fe877e…`, Apache-2.0 |

Order 2's model comes from `mistralai/Magistral-Small-2509-GGUF`, which has no vision part. Mistral's own card for
`mistralai/Magistral-Small-2509` (revision `a31cc96a…`) links to unsloth's files. That is the footing order 1's model
already stands on, the tier `endorsed` (`v0.1.md`, A3). Order 1's repository also holds the part as BF16 and F32; F16 is
the smallest, and the one measured for order 2.

**The engine,** run with order 2's model, unsloth's part and the repo's template, `-c 16384 -np 2`:

- The pair loads ("loaded multimodal model").
- `/props` gains `modalities: {vision: true, video: true, audio: false}` and `media_marker`. No key gives the part's path.
  `model_path` is the only path, and the front door already takes it out wherever it is (`door/engine.go:284-293`).
- The part takes 837.36 MiB on the GPU, which is its file's size (878,054,208 bytes are 837.4 MiB). Its working buffer is
  62.62 MiB on the GPU and 2.30 MiB outside it.
- Both templates turn an image into `[IMG]` the same way (`assets/unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja`,
  lines 101 to 118; `assets/mistralai-Ministral-3-14B-Reasoning-2512.jinja`, lines 57 to 74). No template changes.

**Photos.**

| Photo | Prompt tokens | What came back |
|---|---|---|
| 4288×2848 JPEG, 1.9 MB | 1,058, in 1.7 s | a right answer |
| The same, 1,500 px on its long side, 239 KB | 1,058 | the same answer |
| The same, 1,000 px | 906 | a vaguer answer |
| Another 4288×2848 | 1,183, in 2.2 s of a 7 s answer | right, and it did not invent the flowers the question asked about |

So the engine shrinks a photo to about 1,500 px itself, and a photo costs about 1,100 of a person's tokens.

**The page** (b12359's, read from its bundle). It decides from `/props` `modalities` whether the model takes images. It has
a setting `maxImageMPixels` ("Maximum image resolution (megapixels)", 0 by default, which is off): at send time it shrinks
each larger image with a canvas, in the image's own type, and the original stays in the device's storage. It reads its
settings' defaults from the `--ui-config-file` Auster writes, and only on a browser's first visit (`docs/phase-2.md`,
section 16). It sends the whole conversation with each question (the same section). With `video: true` it may also send
`input_video`; that is not measured.

**The phone app,** in Apple's simulator. The page's "+", then "Add files", opens WebKit's own menu: Photo Library and Choose
Files. On a device a camera item is expected too. The library's picker is iOS's own, which asks no permission. The photo
arrived as `IMG_0111.jpeg`.

**Not known yet:**

- Order 1 with its part has never run. Its model does not fit beside the household's running engine, and stopping that
  engine is the owner's step (PH1).
- Whether the engine takes a part named by its sha256, with no `.gguf` ending, as it takes the model (`store/` holds
  every file under its sha256: `common/auster-engine:384`).
- The working buffers with the part at the recipe's largest setting, four people at 32,768.
- A photo that is not 3:2. A phone's photos are 4:3.

## 3. Does it ship? What was made smaller

Asked of this plan as `CLAUDE.md` asks it.

| Considered | Taken? | Why |
|---|---|---|
| Photos for order 1 only | No | v0.2.0 is for another household, and a smaller Mac gets order 2. Order 2 costs one registry line and one measurement |
| The part's name written into the engine job, with no registry change | No | A file the engine loads would then have no pinned size and sha256 (A3, A4) |
| A new kind of registry line, or a sixth line in the descriptor | No | Seven fields at the end of the build line need no change in the four programs that read a descriptor (section 4) |
| A picture question in the recipe's test | No, after v0.2.0 | A build that cannot load its part does not start, so the test fails already. The install test asks `/props` instead (section 5) |
| Raising the front door's 16 MiB | No | The page shrinks photos before it sends them (section 7) |
| Measuring video before deciding | No | The front door says no to video in six lines. Measuring it is more work, and video waits anyway (`SPEC.md`) |
| A change to the phone app's code | No | One sentence in `phone/Info.plist` (section 8) |

## 4. The registry: a build's vision part

**A build that sees has seven more fields at the end of its `build` line,** after the Mac's label:

| Field | What | Pattern (A3's own) |
|---|---|---|
| 15 | the part's Hugging Face repository | repository |
| 16 | commit | commit |
| 17 | file name | model file name |
| 18 | size | size |
| 19 | sha256 | sha256 |
| 20 | license | license |
| 21 | trust tier | one tier |

Two new `build` lines, each with a new id from `tools/mint-id`, name the same engine, model, template, system prompt and
test as today's two. A new `order` line names the two new builds and no others. Today's lines stay as they are: a released
fact line is never edited (A3). They are not withdrawn. Out of the order, they are never chosen for a new install (A3,
"Order"), and they stay the builds a household goes back to (section 12, Rollback).

**Why fields, and not a `model` line or a new kind.**

- A descriptor is five lines, counted exactly, in four programs: the engine job (`common/auster-engine:148-181`), the
  command (`common/auster:741-758`), the check job (`common/auster-check:281`) and the update check
  (`common/updates.sh:253`). Each keeps a trailing field of the build line it does not know. So the build line carries the
  part into `serving` and `kept/` byte for byte, with no new line and no new format, and only the programs that need the
  part read it.
- A `model` line has a context limit, which a vision part does not have. A number would have to be made up for a fact line.
- A3 already says how format 1 grows: by fields after the last.

**Reading** (`common/registry-lib.js`, `AU_REG_KINDS.build` at line 134 and `auRegCheckLine` at line 204).

- 14 fields: a build with no vision part, as today.
- 21 or more: fields 15 to 21 are each matched whole. One that fails passes the whole line over, with a reason that names
  the field. A Mac never serves such a build without its part by mistake. Fields after the twenty-first are kept and not read.
- 15 to 20: passed over, as a line cut short.
- The repo's gate takes 14 or 21 and nothing else (`tools/check-registry.js:59-62` fails any other count today).
- **Tiers.** A build is allowed when the recipe allows its model's tier and its part's (`auRegBuildsFor`,
  `common/registry-lib.js:359`). The recipe allows `publisher,endorsed`, and both parts are `endorsed`.
- **The report** (`common/registry.js`'s header): a `build` line gains fields 34 to 40, the seven, or `-` each. Its
  contract lets a later version add fields at the end.

**What an older Auster does with the new lines.** An installed v0.1 fetches the release's `registry.tsv` at every update
check and reads it with its own reader (`common/updates.sh:170`, 584 and 610). That reader accepts a build line with more
fields and counts them in `ln.extra` (`common/registry-lib.js:225`). So it reads each new line as a build with no vision
part, sees that the Mac serves a build the order no longer names, and says an update is waiting. That is right. Two things
follow:

- Its figure for the download leaves the part out, since it knows only the model and the engine. The question is asked by
  the new version's driver, run from the new tree (B3 step 2), and gives the true size.
- If older programs ever start a new descriptor, they start the engine without the part. The page refuses photos as it
  does today, and nothing else changes.

T246 runs the released reader against the new registry, so this is measured and not argued.

**Memory.** Fields 8 to 10 of a new line (weights, buffers, outside the GPU) are measured with the part loaded, at four
people and 32,768, as A6 measures every figure. Section C's arithmetic then needs no change (`v0.1.md`, C2 and C3). The
figures expected, from today's lines and section 2:

| Order | Weights | Buffers | Outside | GPU need, four at 32,768 |
|---|---|---|---|---|
| 1 | 41,923 + 818 = 42,741 | 333 + 63 = 396 | 484 + 3 = 487 | 42,741 + 396 + 2,880 = 46,017 MiB |
| 2 | 13,302 + 838 = 14,140 | 665 + 63 = 728 | 432 + 3 = 435 | 14,140 + 728 + 20,480 = 35,348 MiB |

On the development Mac order 1 still fits: 46,017 + 1,024 is 47,041, under the limit of 53,084; in all 46,504 MiB, which
leaves 18.6 GiB for the rest of the Mac, over C3's 12. Order 1's 818 is its file's size and is not measured. **The lines
are written from PH1's figures, not from this table.** A photo's tokens come out of the person's context, so the cache per
token does not change.

## 5. Fetch, check and store; the question; update, repair, verify, cleanup

**The same step as the model's, run a second time.** `au_step7_model` (`common/driver.sh:794-831`) is made to take which
file it fetches. For the part it does what it does for the model: the publisher asked first with no login, the file fetched
from the address that names its commit, resumable, the size checked and then the sha256, a mismatch deleted, and the file
kept read-only in `store/` under its sha256 (`au_store_put`, line 757). A file `store/` already holds whole is not fetched.

| Where | Today | With a vision part |
|---|---|---|
| The question's download (`au_download_bytes`, `driver.sh:588-597`) | the model, and the engine when not held | the part too, when not held. A first install of order 1 says 45.3 GB (45,264,718,240 bytes), of order 2 15.2 GB (15,212,486,464). An update from today's build fetches the part alone, 857 or 878 MB |
| Before an update's question (`au_update_ask`, line 1442) | the publisher asked about the model | and about the part |
| Room on disk (`auCapDownload`, `common/capability-lib.js:367`) | the model and the engine's archive | the part too |
| What a descriptor names (`auCapFilesOf`, `capability-lib.js:359`; the `desc` lines of `common/auster:1794` and `common/updates.sh:546`, read at `capability-lib.js:350`) | five files and the engine's folder | the part too: a `desc` line has ten fields, or eleven. Without this `auster cleanup` would delete the part of the build in use, as a file no descriptor names |
| The files an update checks (`au_update_files`, line 1485) | model, engine, unpacked, template, system prompt, test | and `vision`, by size and sha256 |
| A repair (`au_repair_report`, `au_repair_download`, `au_repair`, lines 1503 to 1665) | every address from `serving`'s own lines; the build line's fields 2 to 14 | fields 2 to 21, so the part's address comes from `serving` alone, as the model's does; the part fetched again when changed or missing, and its bytes counted |
| `auster verify` (`common/auster:1373`) and going back (`au_desc_files`, line 1586) | every file `serving` names | and the part |

**The install test** (`au_candidate_test`, `driver.sh:910-956`) starts the candidate with the part, as section 6 has it. A
part that cannot be loaded stops the engine before `/health` answers, and the test fails with "The engine did not start."
After `/health`, for a build that names a part, the test asks `/props` once with its own key. Unless `modalities.vision`
is true, the build fails as on any failed test. It is the key the page decides by (section 2), so a build that claims
photos and would refuse them never serves.

**The recipe's test file does not change:** `assets/household-test.json` keeps its sha256, and the new build lines name it.

**An update on a Mac that serves order 1** tests in turn, not side by side: two copies of that model do not fit (C5). The
chat stops for the length of the test, as for any new build of that size. The question says so already, in its Switch
line: "the server does not answer while the new build is tested, up to about 3 minutes" (`common/driver.sh:1798-1799`).

## 6. The engine's start

In both places the engine is started, a build with a vision part gets one more option, straight after `-m`:

> `-m <the model's sha256> --mmproj <the part's sha256> --alias <build> …`

- **The engine job** (`common/auster-engine:384-388`). `read_serving` (lines 148 to 181) matches fields 15 to 21 when the
  build line has them. A build line with 15 to 20 fields, or a field that fails its pattern, does not read, and the job
  says `engine-hash` as for any descriptor it cannot read.
- **The install test** (`common/driver.sh:927-931`), from the report's field 38.
- The name is the sha256 from the build line, relative to `store/`, like the model's. No path, address or other option
  comes from the registry. `--media-path` and the rest of B4's list are still never passed.
- A build without a part starts exactly as today. T70's and T28's lists stand for it, `--mmproj` never passed.
- The part is not hashed at each start. Neither is the model. `auster verify` and every update check both (section 5).

`v0.1.md`, B4 step 8 (line 602), says the engine never passes `--mmproj`. The build gives that sentence a dated note.

## 7. The page: a photo's size, the 16 MiB, and video

**`maxImageMPixels` is 2,** a third key in the UI config, after the two it has (`common/auster-engine:375`). It is written
at every start, for every build.

- Why a limit: a phone's photo is 2 to 10 MB, a third more once the page encodes it, and the page sends every photo of a
  conversation again with each question. The front door refuses a chat request over 16 MiB (`door/engine.go:23`,
  `door/routes.go:242-246`). Unshrunk, the third or fourth photo in a conversation would be refused.
- Why 2: the engine works at about 1.5 megapixels for a 3:2 photo (1,500 × 996 gave the same 1,058 tokens and the same
  answer as the original), and at 0.66 the answer was vaguer. 2 is the first whole number above what the engine uses, so
  nothing the model would see is lost.
- **PH2 settles it** before it is built: photos of 4:3, 3:4 and 1:1, each whole and shrunk to 2 megapixels. If every pair
  costs the same tokens, 2 stands. If not, it is the smallest whole number at which they do.
- At 2 megapixels a JPEG is expected to be under 1 MB as sent, so about fifteen photos fit in one conversation's request,
  and a person's context holds about seven at 8,192 tokens and about twenty-eight at 32,768. PH2 measures the size.

**The 16 MiB stays.** A conversation that reaches it is refused with the door's "The request is too large."; what the page
shows then is looked at once (PH3).

**A device set up before this** keeps the page's own default, off, since the page takes the UI config on a first visit
only. That is a browser paired under v0.1. The phone app is new on every device, so its first visit comes after. The
release notes say where the setting is, in one line.

**Video: the front door says no until it is measured.** `withoutModelPath` (`door/engine.go:284`) already rewrites every
`/props` a device gets. It also sets `modalities.video` to false where the key is there. The page then refuses a video with
its own words, as it refused images, and sends no `input_video`. The engine is not changed. A program with a key of its own
could still send video straight to the API; that path is as unmeasured as before and is not this plan's. `common/frontdoor`
is rebuilt (`front-door.md`, section 13a).

## 8. The phone app

No code changes. WebKit's menu and iOS's picker do the work (section 2).

**The camera's sentence** (`phone/Info.plist`, line 4) is "To read the codes on the Mac's screen." The camera now also
takes photos for the chat, and iOS shows one sentence for both, at the first use, which is the pairing. It becomes:

> To read the codes on the Mac's screen, and to take photos for the chat.

The microphone's sentence, "For the sound of a video you take.", stays: WebKit's camera item can record video, and iOS
asks for the microphone then, whatever the page does with the file.

## 9. Privacy

Nothing new leaves the home.

- **On the device.** The page keeps the original photo in its own storage on that device, with the conversation. The app
  leaves that store out of the device's backup (`phone-app.md`, PD4). Deleting the conversation or the app removes it.
- **On the way.** The page sends the photo, shrunk, inside the chat request to the Mac's front door, over HTTPS on the
  home network, like every question. It is sent again with each later question of that conversation.
- **On the Mac.** The front door passes the request to the engine on 127.0.0.1. Its records are devices, accounts and
  sessions (`door/records.go`), and it writes no request to a file. The engine holds the photo in memory while it answers,
  and what it made of it stays in that person's part of the prompt cache until other conversations replace it or the
  engine restarts. The engine is given no `--slot-save-path` and no `--media-path` (`common/auster-engine:384-388`), so it
  has nowhere to keep a conversation on disk. That its log holds nothing of a photo is looked at in PH3.
- **Fetching the part** is one more request to Hugging Face at install, like the model's: no login, no account, and the
  person's `curl` settings ignored. It says which file a Mac fetched and nothing about the household.
- A photo can hold where it was taken. Whether the page's shrinking drops that is not known; it stays in the home either
  way. `history.md`, which keeps conversations on the Mac after v0.2.0, has to decide what it does with photos.

## 10. Steps

1. `check it` on this plan.
2. **PH2 and PH3,** by tool, with order 2 beside the household's engine (section 11).
3. **PH1,** on the owner's word: the household's engine stopped for about a quarter of an hour.
4. The registry's reader, the gate and the report, with T246. `registry.tsv` not yet changed.
5. The driver, the capability rules, the command and the engine job, with T247 to T251; T28 and T70 amended.
6. The front door, with T252 and T253, and `common/frontdoor` rebuilt.
7. `registry.tsv`: the two build lines from PH1's figures, and the order line. `phone/Info.plist`. The recipe's README and
   findings (each part's source, commit and licence), `README.md`, `CHANGELOG.md`, `docs/api.md`, the note in `v0.1.md`,
   and `scripts/photos/` named in `CLAUDE.md`.
8. The household's own install updated, on the owner's word (`v0.1.md`, D7).
9. The devices' session (`SPEC.md`, item 4), with PH5 in it.

## 11. Tests

**By tool, in `tests/run.sh`,** with the stubs. Each mutant is seen red. The highest number in use is T245 (`mac-app.md`).

| Test | Passes when | Mutants |
|---|---|---|
| T246 The registry | A build line of 21 fields is read with its part, and one of 14 as today. A line of 15 to 20 fields, or with a part's field that fails its pattern (a repository with `..`, a size with a letter), is passed over with its reason. Fields after the twenty-first are kept. The report's fields 34 to 40. A part whose tier the recipe does not allow rules the build out as `tier`. The gate fails 15 and 22 fields. **The reader released in v0.1.4, kept as a fixture, reads the new registry:** both new builds accepted, seven fields kept, each `raw` line byte for byte | the part's fields not matched; 17 fields read as a build with no part; the part's tier not judged; the gate taking any count |
| T247 An install with a part | The question's download is the model's and the part's together. The publisher is asked about the part; it is fetched from the address that names its commit; a wrong sha256 is deleted and the install stops with exit 5; one cut short resumes. It is read-only in `store/` under its sha256. The candidate's arguments hold `--mmproj` and that sha256. `serving` is five lines, its build line the registry's byte for byte | the part left out of the download's size; its sha256 not checked; the candidate started without it |
| T248 The engine's arguments | For a build with a part: T70's list with `--mmproj <sha256>` after `-m`, and nothing else new. For one without: T70's list. A `serving` whose build line has 17 fields, or a part's sha256 of 63 characters: no start, `engine-hash`. The UI config holds `maxImageMPixels` 2 after its two keys | `--mmproj` passed to every build; passed to none; the file's name passed in place of its sha256; the setting left out |
| T249 The install test asks `/props` | A candidate whose `/props` says `vision: true` passes. One that takes the option and says false, or gives no `modalities`, fails: the descriptor goes to `failed/` and nothing serves. A build without a part is not asked | the question left out; any answer taken |
| T250 An update to a build that sees | From today's build: the question names the part alone as the download, the model is not fetched again, the new build serves and the old one is in `kept/`. Then `auster rollback`: back with no download, the engine's arguments without `--mmproj`, and the hold written | the model fetched again; the part's bytes left out of the question; the old arguments kept after going back |
| T251 Repair, verify, cleanup | The part changed on disk: `auster update` names it, fetches it alone, from the address in `serving`'s own line with the tree's registry naming another, and runs no test. `auster verify` names it. `auster cleanup` leaves a part a descriptor names and removes one that none names | the part left out of the files checked; the address taken from the tree; `auCapFilesOf` without the part, so cleanup deletes it |
| T252 Video said no | Through the committed front door, a `/props` with `video: true` reaches the device with `video` false, `vision` true and no `model_path`. One with no `modalities` comes through as today | the rewrite left out; `vision` set false too |
| T253 A photo through the door | A chat request holding a 3 MB image reaches the stub engine with that image byte for byte. One of 17 MiB is refused with `too_large`, and the engine sees nothing | the image changed on the way; the limit not applied |

T28 and T70 are amended: their lists stand for a build without a part, and their "never `--mmproj`" is said of that build.

**No test for the camera's sentence:** a test that compares a constant with itself would not fail for the wrong words. It
is read once on a device (PH5).

**Measured by tool on the development Mac, with real models** (`scripts/photos/`, run by hand, not part of the suite):

| | What | When, and what it decides |
|---|---|---|
| PH1 | With the household's engine stopped, on the owner's word: order 1 with its part, named by its sha256, loads; the engine's memory report for each order at four people and 32,768; two photos answered by order 1; the recipe's test passed by each with its part | Before step 7. The build lines' fields 8 to 10. A part that does not load by that name changes section 6 |
| PH2 | Photos of 4:3, 3:4 and 1:1, whole and shrunk to 2 megapixels by a canvas as the page does it: tokens, answers, and the bytes sent | Before step 5. The value of `maxImageMPixels`, and how many photos a request holds |
| PH3 | The page in the app (`phone/test --page`), on a first visit: the request's image is the shrunk one; a second question in a conversation that holds a photo, and its prompt time; a video picked, with the door saying no; what the page shows at 16 MiB; the engine's log read for anything of the photo | After step 6. Whether the UI config's key is taken. A photo read again at every question would be a line for after v0.2.0, not a change here |

**In the devices' session** (PH5; `SPEC.md`, item 4), what no tool reaches: the camera item in WebKit's menu on a real
iPhone and iPad; a photo taken and answered; a photo from the library, which a phone keeps as HEIC; iOS's question with the
new sentence; the same on a child's iPad; two people sending photos at once; and the time to a first photo's answer from
the household's Mac with order 1.

## 12. Exit criteria

1. This plan checked (`check it`) and its fixes folded, before anything is built.
2. PH1 to PH3 done, and their figures written here.
3. T246 to T253 pass, each mutant seen red, and `tests/run.sh` and `phone/test` are green.
4. `registry.tsv` passes its gate with the two new builds, and the household's own install serves one of them after
   `auster update`, on the owner's word.
5. **In the devices' session:** on an iPhone and an iPad, a photo taken with the camera and one from the library are each
   answered, with nothing set by hand; and on the second Mac, installed from nothing, the question named the part's size
   and a photo is answered.
6. The recipe's README, the findings, the changelog and the guide's words say what was built.
7. This plan's header turned as-built.

**Rollback.**

- **A household:** `auster rollback` goes back to the build it served before, which has no vision part, with no download
  and no test, and holds it there until `auster unhold` (`common/auster:1637`). The page refuses photos again. The part
  stays in `store/`, 0.86 GB, until `auster cleanup`.
- **The release:** a later `order` line that names today's two builds first moves every Mac back at its next update, with
  no download. A part found to be wrong is a `withdraw` of its build.
- **Auster's own programs** go back as always (`jobs/previous/`). Older programs read the new lines (section 4).

## 13. The owner's decisions

| | Question | Decided |
|---|---|---|
| VD1 | Photos before v0.2.0, or after | **Before** (2026-12-12: "Before v0.2.0") |
| VD2 | Order 2's part comes from unsloth, linked from Mistral's card, while its model is Mistral's own file. The build then stands on `endorsed` for one of its two files | **Open. Recommended: yes.** Order 1 stands there whole, and the recipe allows the tier. The other way is order 2 without photos, so a smaller Mac gets none |
| VD3 | The household's engine stopped for PH1, about a quarter of an hour, and when | **Open.** Order 1 with its part cannot be measured otherwise, and its build line cannot be written without it |
| VD4 | The camera's sentence (section 8) | **Open. Recommended as written.** It is what iOS shows a household at pairing |

Decided by this plan, for the owner to object to: video said no at the front door; no picture question in the recipe's
test; the 16 MiB kept; today's builds left in the registry and not withdrawn.

## 14. Not in this plan

- A picture question in the recipe's test. When it comes, the picture is one the project makes itself, a plain shape of a
  plain colour, so that no licence is in question.
- Video, a short clip included, and sound.
- Photos kept on the Mac (`history.md`).
- A larger limit at the front door, or a count of photos shown to the person.
- A photo taken out of the model's context once it is old.
- The page's setting changed on devices that were set up before.
- A vision part for any other recipe.

Each is a line for "After v0.2.0" in `SPEC.md` if it is wanted, and nowhere else.

## Review log

Not yet reviewed.

Key paths: `registry.tsv`, `common/registry-lib.js`, `common/registry.js`, `tools/check-registry.js`,
`common/capability-lib.js`, `common/driver.sh` (`au_step7_model`, `au_download_bytes`, `au_candidate_test`,
`au_update_files`, `au_repair_*`), `common/auster` (`au_desc_read`, `au_cmd_verify`, `au_desc_files`, the `desc` lines),
`common/updates.sh`, `common/auster-engine`, `door/engine.go`, `phone/Info.plist`, `tests/t28-update-isolated.sh`,
`tests/t70-engine-arguments.sh`.
