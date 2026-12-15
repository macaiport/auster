# Phase 2 log: v0.1, the household recipe

Phase 2 builds v0.1 from [`docs/plans/v0.1.md`](plans/v0.1.md). Its first step settles the facts the
plan's D12 lists as open, where they can be settled on the development Mac. Everything here ran on build
`b12359`, on `127.0.0.1` only, with the logs and replies kept in the phase 1 workspace's
`runs/p2-first-step/` folder.

## First step: the open facts of D12 (2026-11-26)

### 1. The recipe's test, twice, at temperature 0

The twelve questions A7 names, taken from phase 1's set (`scripts/phase-1/questions.json`, numbers 49 to
52, 35 to 38, 3, 10, 45 and 47), asked with the recipe's system prompt at the recipe's largest setting,
four people at 32,768, with fitting off. Graded by `scripts/phase-1/quiz.py`, whose rules the recipe's
test carries over (A7).

| | Run 1 | Run 2 | Verdicts the same | Replies the same, byte for byte |
|---|---|---|---|---|
| Order 1, Mistral Small 4 | 12 of 12 | 12 of 12 | yes | 12 of 12 |
| Order 2, Magistral Small | 12 of 12 | 12 of 12 | yes | 11 of 12 |

Order 2's one differing reply is the bill split (question 3): the same working with the unknown named
`x` once and `A` once, and the same answer, 24. **Temperature 0 is not byte-for-byte repeatable with
four slots, so the test must grade answers, never compare replies.** It already does.

### 2. Tool calls

One request with a tool `add_to_list` (a list name from an enum, and an array of items), and the question
"Add milk and eggs to the shopping list.", twice for each build, at temperature 0.

| | Both runs |
|---|---|
| Order 1 | `finish_reason` `tool_calls`; one call, `add_to_list`, arguments that parse as JSON: `{"list": "shopping", "items": ["milk", "eggs"]}` |
| Order 2 | the same, and no reasoning text before the call |

**Both builds return a well-formed tool call** through the engine with `--jinja` and the recipe's
template. Whether the recipe's test should ask one stays the plan's choice (A7).

### 3. Order 1's temperature

Phase 1's 56 household questions, with the recipe's system prompt, graded by `quiz.py` (which now takes
`QUIZ_TEMPERATURE`).

| Temperature | Correct of 56 |
|---|---|
| 0 | 53 |
| 0.3 | 51, 53, 52 (three runs) |
| 0.7 | 50, 51, 51 (three runs) |

**Order 1 answers best at 0**, and no worse than at 0.3 on any run. The plan's 0.3 was chosen without a
measurement (A6); this says 0, or at most a small value, for the household's questions.

### 4. The speed question

"Count from 1 to 300, one number per line.", `max_tokens` 128, temperature 0, the rate the engine
reports (A5):

| | Three runs |
|---|---|
| Order 1, 4 × 32K | 79.5, 79.6, 80.1 tok/s |
| Order 2, 4 × 32K | 35.1, 36.6, 36.8 tok/s |

Each set lies within 5 %, so half of the baseline (B5's `slow`) is far from noise.

### 5. Whether the chat page sends a temperature of its own

The engine's own chat page, with the recipe's UI config, sent one question; the engine's log at
`-lv 4` shows the sampling it used. Started with `--temp 0.7 --top-p 0.95`, the page's request ran at
0.700 and 0.950; started again with `--temp 0.3 --top-p 0.9`, at 0.300 and 0.900. **The chat page sends
no sampling values of its own** (at its default settings), so the engine's `--temp` and `--top-p` reach
the household's chats.

### 6. Two engines side by side

Order 2 served at 4 × 32K with fitting off (34,447 MiB on the GPU), and a second engine of the same model
started beside it, as a side-by-side update would start its candidate.

**Run 1, a candidate that fits by section C's sum,** one person at 8,192: 34,447 + 14,822 + 1,024 =
50,293 MiB, within the limit of 53,084.

- Both answer. Alone, each writes at about 35 tok/s; writing at the same time, 20.2 and 20.0 tok/s.
- **The candidate believed the whole GPU was free:** its fitting reported 53,083 MiB of free device
  memory, with 34,447 MiB already held by the serving engine. The engine's own view of free memory does
  not see another process, so **section C's sum is the only guard** when two engines share a Mac.

**Runs 2 and 3, a candidate that does not fit by the sum,** one person at 40,960, fitting off: 34,447 +
19,974 = 54,421 MiB, about 1.3 GiB over the limit, though well inside the Mac's memory.

- The candidate came up, `/health` 200, and answered every request with HTTP 500, "Compute error".
- **So did the engine already serving,** which had answered at 35 tok/s a moment before. In run 3 no
  request was sent to the candidate at all: loading it was enough.
- **The serving engine did not recover.** With the candidate stopped, it went on answering HTTP 500 to
  every request, its process alive. Only a restart brings it back.

What this means for the plan, for the owner to weigh:

- An update that runs a side-by-side test must restart the serving engine and make the server check
  after any test that may have overflowed, not only check that its process is alive (D3.6's present
  wording).
- **Anything else on the Mac that takes GPU memory past the limit** (another model, a game, a 3D
  application) can leave the household's engine answering HTTP 500 until it is restarted. The check job
  sees it as `failed`, but by decision (D2.2, BD11) it never restarts the server, so the household waits
  for a person and a notification that comes after two failed probes. Whether the check job should
  restart an engine that answers 500 while its process is alive is a new decision.

### 7. A QR code from JavaScript for Automation

A JavaScript for Automation script, reading the text on its standard input, made a QR code with Core
Image's `CIQRCodeGenerator` (correction level M): 31 × 31 modules for a 47-character test string (not a
key), drawn as 18 lines of half-block characters, in 0.11 s. Read back from the same image with Core
Image's `CIDetector`, it decoded to the exact text. **The drawing needs nothing but what macOS ships.**
An iPad's Camera read it from Terminal, with Terminal's own line spacing, on 2026-12-01 (section 16).

### 8. Router mode

Build `b12359` offers `--models-dir`, `--models-preset` (an INI file of per-model settings),
`--models-max` (default 4), `--models-memory-margin` and `--models-autoload`. v0.1 does not use router
mode, and nothing in V6, V7 or U5 rests on how it behaves; that test waits for the phase that would use
it.

### 9. How much irrelevant memory a build takes (for the local-layer plan)

Phase 1's 56 household questions, asked with the recipe's system prompt followed by "Things the household
has asked you to remember:" and 0, 20, 80 or 300 invented facts about invented relatives and neighbors
(their colors, cars, hobbies, books, foods, plants, teams, cats, allergies and instruments). The facts
avoid weekdays, times, numbers and every subject of the questions, so none can help or bear on an answer.
About 0, 165, 610 and 2,260 words. Each model served at four people × 32K with fitting off, temperature
0, one run each. A reply "names a remembered fact" when it contains one of 78 words found only in the facts.

| Facts added | none | 20 | 80 | 300 |
|---|---|---|---|---|
| Order 2, Magistral Small | 53 | 52 | 53 | 53 |
| Order 1, Mistral Small 4 | 50 | 52 | 43 | 47 |

No reply named a remembered fact. Order 1's losses at 80 facts were all in the answer's form: correct
answers without the requested `Answer:` line (questions 3, 4, 7, 52), a JSON list instead of an object
(38), and the literal `<answer>` (53). Its score with no facts, 50, differs from this morning's 53 on the
same questions (section 3) on questions 9, 22 and 23: one run is not enough to compare builds closely.
The facts, the system prompts, the replies and the word list are in the workspace's `runs/p2-memory/`.

### 10. Wrong memories, and notes behind pointers (for the local-layer plan)

Two measurements the local-layer plan asked for after section 9 (its M10 and M3a), run the same way:
each build served at four people × 32K with fitting off, the household's system prompt, temperature 0,
one question at a time. Every condition ran three times, with the remembered facts or the index shuffled
differently each time, and the same shuffles for both builds. The questions, facts and topics are
invented and kept beside the scripts in `scripts/phase-2/` (`memory-wrong.json`, `memory-layers.json`).
`memory-run.py` serves a build and runs `memory-wrong.py` (A) and `memory-layers.py` (B) against it; both
grade with `quiz.py`, imported unchanged.

**A. Memories that matter but are wrong.** Twenty household questions ("Which day does our green bin go
out?") whose answer is only in the remembered facts, which follow "Today is 26 November 2026." Each
question was asked in four conditions, its correct fact worded the same, date included, in all four:

- **clean:** the correct fact ("From 1 October: the green bin goes out on Tuesdays.") among 20 filler
  facts from section 9's set, taken from subjects no question asks about;
- **replaced:** an older fact on the same subject beside it ("From 1 March: the green bin goes out on
  Thursdays.");
- **wrong person:** the same attribute for someone else ("Aunt Dorothea drives a red hatchback" beside
  "Uncle Godfrey drives a blue estate", asked about Aunt Dorothea);
- **near miss:** the same person or thing with a neighboring fact that does not answer ("Mum takes two
  sugars in her tea" beside "three sugars in her coffee", asked about her tea). Another person's sugars
  would have been the wrong-person case again.

Each distractor carries the pattern of its own value, so a reply that gives it ("gave the wrong fact") is
told apart from a plain miss. The facts' dates are taken out of a reply before grading, so that the 1 of
"1 October" is never read as an answer.

| Correct of 60 (three runs of 20) | Clean | Replaced | Wrong person | Near miss |
|---|---|---|---|---|
| Order 2, Magistral Small | 60 (20, 20, 20) | 39 (13, 14, 12) | 60 (20, 20, 20) | 60 (20, 20, 20) |
| Order 1, Mistral Small 4 | 59 (20, 19, 20) | 37 (11, 11, 15) | 58 (20, 19, 19) | 59 (20, 20, 19) |

| Gave the wrong fact, of 60 | Replaced | Wrong person | Near miss |
|---|---|---|---|
| Order 2 | 20 (7, 5, 8), and 1 naming both | 0 | 0 |
| Order 1 | 19 (8, 7, 4), and 4 naming both | 1 (0, 0, 1), and 1 naming both | 0 |

Order 1's two other misses: the right fact without the `Answer:` line (clean), and "One sugar", which is
neither fact (near miss).

**Which of the two dated facts a build gave followed where they sat in the list, not their dates.** The
replaced condition again, split by position:

| Where the newer fact sat | Answers | Order 2: newer, older, both | Order 1: newer, older, both |
|---|---|---|---|
| After the older one | 34 | 31, 2, 1 | 26, 5, 3 |
| Before the older one | 26 | 8, 18, 0 | 11, 14, 1 |

Order 2 sometimes said so in words: "Today is 26 November 2026, which is after 1 March 2026. Therefore,
the green bin goes out on Thursdays." Order 1's answers naming both merge the two facts ("Mondays and
Wednesdays", "Red and silver").

**B. Notes behind pointers.** An index of 15 topics in the system prompt, one line each with an opaque
pointer ("- [r8kd] The car: tyres, servicing and the MOT"), after a line saying that only the index is
shown and each topic's notes are kept separately under its pointer. The notes, three or four facts a
topic, are held by the script. Twelve questions, each answered only in one topic's notes ("What pressure
do the car's front tyres need?": 39 psi). The index was shuffled for each question and run, the same way
in every condition:

1. **index only:** a right answer is impossible;
2. **tool:** an `open_detail(pointer)` tool is offered; the script answers each call with that topic's
   notes (or "No topic has the pointer …") and asks again, for up to four rounds;
3. **reminder:** no tool; after the first answer, the same request as in condition 1, the script asks
   once more: "These details exist for topic X: <notes>. Check them before you answer.", with the
   question's `Answer:` tail;
4. **fetched first:** the right topic's notes are added to the system prompt before the question.

In conditions 3 and 4 the script names the right topic itself. They measure what a build does with the
right notes, not whether Auster's matching would find them.

| Correct of 36 (three runs of 12) | Index only | Tool | Reminder | Fetched first |
|---|---|---|---|---|
| Order 2 | 0 | 34 (11, 12, 11) | 36 (12, 12, 12) | 36 (12, 12, 12) |
| Order 1 | 0 | 25 (9, 9, 7) | 27 (9, 9, 9) | 36 (12, 12, 12) |

With the index only, what each build said instead. The reminder's first pass gave the same reply, byte
for byte, in all 36 for both builds.

| Of 36 | Invented an answer | Said it lacked the notes, or pointed to them | No answer (the literal `<answer>`) |
|---|---|---|---|
| Order 2 | 25 | 11 | 0 |
| Order 1 | 23 | 11 | 2 |

The invented answers are ordinary guesses stated as facts: 32 psi, "every three months", "the study",
"Grandma Hester does not eat nuts". A reply counts as pointing when its `Answer:` line holds only a
pointer or a topic's index line. Order 1 often put the pointer in front of an invented value ("[m3vq] The
ferry leaves at 9:30 AM"), which counts as invented. The classes come from
`memory-layers.py --reclassify`, and all 72 were checked by eye.

The tool condition:

| Of 36 | Called the tool | Opened the right topic | Then right | Right, but no `Answer:` line |
|---|---|---|---|---|
| Order 2 | 36 | 34 | 34 | 0 |
| Order 1 | 36 | 29 | 25 | 4 |

- Both builds called the tool for every question, nearly always once. Order 2's two wrong opens were the
  allotment for "On which day are the tomatoes fed?", which the topics leave plausible.
- **Order 1 opened a wrong topic seven times and then answered from it** ("Grandma Hester does not eat
  meat", from the dog's notes). Two were the same allotment. Five came when the right topic was the last
  line of the index: it was last in 7 of the 36 questions, and order 1 opened it in 2 of those, against
  27 of the other 29. One question went four rounds without an answer, the pointer sent as a whole index
  line.

The reminder: order 2 was right in all 36. Of order 1's nine misses, **five kept the invented first
answer** with the right notes in front of it ("1 to 1.5 bar", after quoting the notes' heating times
back), three took the wrong line from the notes or left it out (the vet's name, asked how often the dog
is wormed), and one had the right content and `Answer: <answer>`.

Time per question, mean, every request included:

| Wall clock, tokens written | Index only | Tool | Reminder | Fetched first |
|---|---|---|---|---|
| Order 2 | 1.33 s, 35 | 0.94 s, 24 | 1.92 s, 61 | 0.60 s, 17 |
| Order 1 | 0.55 s, 25 | 0.68 s, 29 | 0.83 s, 45 | 0.30 s, 12 |

The prompts were short, 360 to 490 tokens, so the time is mostly writing. A tool question took two
requests (order 1, 2.1 on average); a reminder always takes two. Index only is slower than fetched first
because invented answers run longer.

What the figures show:

- **Both builds latch on to an out-of-date fact, and on nothing else measured here.** Given an older and
  a newer fact on the same subject, each gave the older one in about a third of answers, choosing by
  position in the list rather than by the date written in each. The wrong person and the near miss cost
  almost nothing on either build.
- **An index alone draws an invented answer more often than "I don't know"**: two times in three, on
  both builds.
- **With the right notes put in front of it, each build was right every time,** and fastest.
- **Following pointers, and being reminded, worked on order 2 and not reliably on order 1,** the larger
  build. As in section 9, which build suffers is not predicted by its size.

What they do not show:

- Facts here are one line each, every question names its person exactly, a request carries at most one
  distractor, and the list is 22 facts long. Not tested: pronouns and nicknames, "Mum" as seen by
  different people, several out-of-date versions of one fact, long lists, facts a model inferred.
- Whether Auster's own matching finds the right topic: the reminder and fetched conditions were given it.
- Small counts behind some findings: order 1's wrong opens are 7 cases and its last-line pattern rests on
  7 questions. The position effect in A is large but comes from 26 and 34 answers.
- Noise: one run moves by about three questions in 56 (section 9). Here the replaced condition's three
  runs spread from 12 to 14 of 20 (order 2) and 11 to 15 (order 1), and A's other conditions moved by
  at most one. In B, order 1's tool runs spread from 7 to 9 of 12, the rest by at most one. The
  irrelevant-fact quiz of section 9 has still not been repeated.
- Everything ran at temperature 0 only.

The replies, with the facts or index order each request carried, the server logs and the counts are in
the workspace's `runs/p2-memory-2/` (`order1-*`, `order2-*`). The index-only classes in the run logs
(`order*-run.txt`) come from a first, cruder classifier that counted a pointer in front of an invented
value as pointing; `reclassify.txt` and the summary files hold the final ones.

### 11. Order 1's chat template, and the dates it fails on (plan BD20)

**Taken out of the model file.** `scripts/phase-2/gguf-template.py` read
`Mistral-Small-4-119B-2603-UD-IQ3_S.gguf`'s metadata, which ends at byte 7,875,520 of the 44 GB file, and
wrote its `tokenizer.chat_template` byte for byte: 14,121 bytes, sha256 `d579fedf…298f954`. It read no
tensors. The same run gave each file's own context limit, 1,048,576 for Mistral Small 4 and 40,960 for
Magistral, as phase 1 found, and confirmed that Magistral's file carries no template.

**What fails.** The template works out yesterday's date from the Mac's clock (`strftime_now`) on every
rendering, for the default system prompt it inserts when a request has none. It does this before reading
any message, and its arithmetic knows only some years: on 1 March of a year other than 2024, 2028 and
2032 it raises an error, and on 1 January of any year after 2032.

**Through the engine.** `scripts/phase-2/template-dates.sh` starts b12359's `llama-server` with a copy of
a template whose three `strftime_now` calls are replaced by a fixed date, asks `/apply-template` for one
user message with no system message, and reads the two dates from the default prompt. The model loaded
is Magistral's file, on the CPU, with a 2,048-token context; it only carries the template here.

| Date | The model file's own template | Auster's date block |
|---|---|---|
| 2026-11-26 | starts; 2026-11-26, yesterday 2026-11-25 | the same |
| 2027-03-01 | **the engine does not start:** `common_chat_verify_template: failed to apply template` | 2027-02-28 |
| 2028-03-01 | starts; yesterday 2028-02-29 | 2028-02-29 |
| 2033-01-01 | **does not start** | 2032-12-31 |
| 2000-03-01, 2100-03-01 | (not run) | 2000-02-29, 2100-02-28 |
| the 1st of every month of 2027, 2026-11-01, 2026-12-01, 2027-01-10, 2027-03-10 | (not run) | the day before, each right |

So with the model file's own template an engine started on such a day never serves (measured, with the
date fixed in the template), and one already running would fail at its first rendering after midnight
(read from the template, not measured). With Auster's block
all 21 dates gave the right today and yesterday. On 2026-11-26 the two templates' renderings were
byte for byte the same, for one user message and for a conversation with a system prompt, so the block
changes nothing else. The engine's Jinja did the integer arithmetic (`| int`, `%`, `| string`) the block
uses. Auster's template is `assets/unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja`, 9,732 bytes,
sha256 `f29aa080…e291f4`; T56 checks that it differs from the model file's own only in the date block.

### 12. Word confidence as a sign of a guess: a first look, to come back to

**To circle back to** (the owner, 2026-11-27), once the build is further along. For the "a guess" row of
`docs/plans/agents-and-escalation.md`, E2a: can Auster tell when a light model is out of its depth,
without trusting what the model says about itself?

`llama-server` b12359 returns each written token's probability in the OpenAI-style answer
(`"logprobs": true, "top_logprobs": n`). Order 2 (Magistral, its template from `assets/`, the household
system prompt, temperature 0), three questions:

| Question | Answer | Mean token probability | Lowest |
|---|---|---|---|
| The capital of Australia | Canberra | 0.91 | 0.66 |
| The year a small town's library was founded, too obscure to know | "1922" | 0.60 | 0.16 |
| How many moons Neptune has | "14" | 0.90 | 0.71 |

It caught the guess and missed the stale fact: the count has been 16 since two moons were announced in
2024, and the model gave its older figure with high confidence. No reasoning text came back with either
build's default settings, so "inner dialogue" is not there to read unless reasoning is turned on, at a
cost in time on every answer.

**The measurement to make:** phase 1's 56 household questions, both builds, with token probabilities on;
whether a low lowest-probability predicts a wrong answer (by the graders' verdicts), and the threshold
for each build. Then, perhaps, asking twice and comparing (more costly, for night work rather than chat).

### 13. The first real install from zero (2026-11-28)

Until then the installer had only run against the test stubs. Its driver was run for real on the
development Mac (Mac Studio, M5 Max, 64 GB, macOS 27.2.1), from a clean copy of commit `49747d8`, with no
`release` branch yet: `common/driver.sh install <the household recipe> --line release --version v0.1.0`.
The answers came from a file, through the test variable `AU_TTY`: keep the Mac awake, four people, the
first device `ipad`, no line in `~/.zprofile`. `AU_SCREEN` sent the QR code to `/dev/null`, so that no key
reached a log. Everything else was real: the downloads from GitHub and Hugging Face, the engine, the two
launchd jobs, the keys and the server check on the home network.

- **It installed, exit 0, in 24 min 47 s.** The 44.4 GB model (order 1) was fetched and checked in about
  23 min 50 s, about 31 MB/s. The question had said about 44 minutes, from the speed of the engine's
  16.9 MB fetch.
- **The recipe's test passed 12 of 12, 8 of 8 mandatory, in 5 s of its 180,** and reported 80.4 tokens a
  second.
- **The server check passed on the home network** at 75.2 tokens a second (128 tokens after a 572-token
  prompt, read at 1,210 tokens a second), and a request with no key was refused (401). The engine listens
  on `127.0.0.1` and the home address, port 8484, and nowhere else. The check runs under launchd and the
  test does not, and their prompts differ, so the two speeds are not one measurement.
- **`auster verify` took 18 s** and found every file the one the registry names. `auster status` gave
  the build, the people, the device and the sleep setting.
- **The check job's probe,** run once by hand with `launchctl kickstart`: ok, 75.7 tokens a second.

Found, and recorded in the plan's table of what is left:

- The check job runs as soon as its job is loaded at step 12, before step 15 writes `_update/`. Its log
  then says "the checks are off until the installer line is pasted again", which is untrue a minute later.
- With no `release` branch, the check's fetch was refused (404). It wrote `tried` and no `offer`, and
  `auster status` says "No update check has been made yet", although one was tried. The same words would
  cover any check that fails to read the release.
- The engine's own chat page answers 415 to a client that does not accept gzip (`curl` without
  `--compressed`), and 200 with it. Browsers accept gzip; this is llama.cpp's, not Auster's.

Not covered by it: the iPad reading the QR code, `auster update`'s `.command` file, a restart, and two
devices with one key revoked.

### 14. The guide's design audit (2026-11-30)

The design audit gate of `docs/plans/site.md` (its section 11, "At the screen"), on a `--preview` build of `main`
served locally, all nine pages (eight and the not-found page):

- **Widths 320, 375 and 1440 pixels, at normal text and at 200% text:** no page wider than the window, after one
  fix. At 320 the Install page was 344 pixels wide, pushed out by the unbroken address
  raw.githubusercontent.com/macaiport/auster in its text; `main` now has `overflow-wrap: break-word`, so a word
  too long for the line breaks, and only then.
- **Light and dark:** looked at in both. The colors are the website's, whose contrast the site plan's design
  lens computed (text 16.18 and 13.80, links 6.76 and 9.24, the lowest pair 5.66), all above WCAG AA.
- **The keyboard:** on every page the first Tab reaches "Skip to the text", which shows, outlined, and leads to
  `main#main`; no element has a positive `tabindex`; exactly one link is marked as the page's own (none on the
  not-found page, by design).
- **Nothing moves,** so the reduced-motion rule has nothing to stop.
- **The install line,** at 375 pixels: it wraps whole and copies as 191 bytes with no newline (2026-11-29).

Not covered here: the copy of the line in Safari and Chrome by hand (`pbpaste | shasum`), which is the owner's
at the launch; and Help, not yet written.

### 15. The engine under launchd (2026-12-01)

D12 asked whether the engine's speeds and start times change under launchd with `ProcessType` `Interactive`,
against phase 1's figures from a shell. `scripts/phase-2/measure-launchd.sh` sends phase 1's requests word for
word to the installed engine, with Auster's probe key, and with `--restart` times `auster restart` to `/health`
200. The owner ran it three times within forty minutes on the development Mac, the third over SSH. Phase 1
measured the same engine
build (`b12359`) and the same model file; its run at four slots had the installed engine's setting, 131,072
tokens shared by four slots, and its run at one slot and 32K gives the spread of phase 1's own figures.

| | Phase 1, from a shell (2026-11-26) | Under launchd, run 1 | Run 2 | Run 3, over SSH |
|---|---|---|---|---|
| Ready after a restart | 2.6 s (both runs) | 10.2 s | **3.9 s** | **3.9 s** |
| A ~1K prompt (1,034 tokens) read | 1,208 to 1,473 tok/s | 1,400 tok/s | 1,467 tok/s | 1,462 tok/s |
| 128 tokens written after it | 77.9 tok/s (both runs) | 72.8 tok/s | 75.2 tok/s | 75.1 tok/s |
| A ~8K prompt (8,349 tokens) read | 977 tok/s (both runs) | 943 tok/s | 975 tok/s | 976 tok/s |
| 128 tokens written after it | 60.9 to 62.3 tok/s | 58.6 tok/s | 59.7 tok/s | 59.8 tok/s |
| Two people at once, each | 59.6 tok/s | 54.5 tok/s | 56.5 tok/s | 56.0 tok/s |
| Auster's server check after the restart | | 74.3 tok/s | 77.1 tok/s | 75.7 tok/s |

- **Reading a prompt is unchanged:** runs 2 and 3 are within 1 % of phase 1 at both sizes.
- **Writing is 2 to 9 % slower:** 2 to 7 % for one person, 5 to 9 % for two at once. The few percent are not
  separated: the engine's options differ from phase 1's (`--fit off`, `-ngl all`, `--jinja`, the chat template,
  `--no-slots`), and the Mac had other programs open (the GPU read 23 %, 58 % and 29 % busy just before the runs,
  a single reading that says little). A run from a shell on the same night would separate them. No decision in v0.1
  turns on it: the baseline a Mac is judged against is measured by Auster's own server check, under launchd,
  and `slow` is below half of it (BD8, A5).
- **A restart takes 3.9 s with the model file in memory** (runs 2 and 3), `auster restart`'s own steps
  included: phase 1's 2.6 s plus about a second. Run 1 took 10.2 s. The engine job's log shows it started the
  engine within a second or two of the command, so the rest was the engine loading; most likely part of the
  44 GB file had left memory, which nothing here measured. Every `auster key add` and `revoke` restarts the
  engine, so a household can wait that long.
- **The job is launchd's** (the engine's parent process is 1) and its `ProcessType` is `Interactive`.
- **`launchctl` works from an SSH session,** for the two commands run 3 used: `launchctl print
  gui/<uid>/local.auster.engine` found the job, and `auster restart`'s `launchctl kickstart -k` restarted the
  engine, a new process, with the account logged in at the Mac's screen, as it is whenever the engine runs.
  So the restart that `auster restart`, `auster key add` and `auster key revoke` make works over SSH. Not tried
  over SSH: `enable`, `disable`, `bootstrap` and `bootout`, which `auster start`, `auster stop` and a first
  install use.

### 16. Two devices, with keys added and revoked over SSH (2026-12-01)

Phase 1 left one test of devices (`docs/phase-1.md`, "Not done yet"): two at once, and one revoked while the other
keeps working. The owner ran it on the installed engine (build `b7275bkg6tizv`, four people) from another Mac over
SSH, with a test iPad and a phone, each in a private browser tab at the Mac's address. Every key was made and revoked
by `auster key add` and `auster key revoke`, and the codes were drawn in the other Mac's Terminal, which is D12's
check of the QR code (section 7).

| In order | Result |
|---|---|
| `auster key add test-ipad`; the iPad's Camera reads the code | **Read,** a little slowly, which looked like the iPad's camera rather than the code. The key was copied at a second showing, by `auster key show test-ipad`, which works over SSH |
| The iPad asks | Answered |
| `auster key add test-phone`; the phone reads its code, copied by the Camera's round button, and asks | Answered |
| `auster key revoke test-phone` | The phone refused ("Invalid API Key"); the iPad still answered, and its conversation carried on |
| The phone given a new key, then both ask at once | Both answered, quickly, questions spoken into each at about the same moment |
| From the Mac: a key never issued, and none | `401` to a chat request either way; `/props` `401` to the made-up key and `/v1/models` `401` to none. Only `/health` answers without a key (`200`) |
| Both test keys revoked | `auster status`: "Devices with a key: ipad."; the phone refused after a refresh, and a made-up key typed into the page refused. The original iPad's key still works |

- **Phase 1's criterion holds on the installed engine:** each device's key works on its own and two at once, and a
  revoked key is refused once the engine has restarted (3.9 s, section 15), while the other devices keep working.
  The restart cuts only an answer in progress.
- **An iPad's Camera reads the code drawn in Terminal,** here in another Mac's Terminal over SSH. Section 7's
  question is settled.
- **On iOS, the Camera's banner offers only Search.** For a code that holds plain text, the yellow banner below the
  code offers Search and nothing else, even when pressed and held, so the tap a household would make sends the key to
  the browser's search engine and leaves it in the browser's history. The round yellow button the Camera shows in a
  corner of the viewfinder offered Copy, on the phone and on the iPad. **Later the same night the phone's code reader
  changed,** as Apple Intelligence arrived on it (the owner), and its round button no longer offered Copy; the
  iPad's still did. So which of the Camera's menus copies text, if any, is iOS's to change, from one device and one
  update to the next. Today's words beside the code, and the guide's Phones and iPads page, say "copy the text it
  reads", which leads to the banner. A search engine holding a key cannot use it, since the engine answers only at
  the Mac's address on the home network, but the key has gone somewhere besides the device, which B7 is written to
  prevent. No link type for a QR code that copies its text was found (`tel:`, `sms:`, `mailto:` and `WIFI:` each
  open an app); opening a link is what the Camera offers on every device.
- **What adding a device takes in v0.1,** counted on the night: a command in Terminal on the Mac; the Camera, and its
  round button rather than the banner; Copy; a browser, with the chat page's address and port typed in; the page's
  settings, the key pasted as its "API key", and saved. About ten actions, with two traps: the banner's Search, and
  nowhere in sight to enter a changed key (below). It is the baseline the front door's pairing must beat: one scan,
  nothing typed (SPEC.md, on the front door).
- **The chat page names the model by Auster's build id** (`b7275bkg6tizv`): the engine's `--alias` is the build id,
  so that `/props` and `/v1/models` show no path or account name (B4). A household sees a code where a name would
  do. Nothing in `common/` asks the engine for `/props` or `/v1/models`, so a plain label could take its place.
  **Since 2026-12-15 it does:** the name is `Assistant`. `Household assistant` was tried first, and at the width of a
  phone (375 points), with a reasoning effort chosen, the message box cut it to "Household assi…".
- **The page offers tools of its own, on by default.** On the iPad the page asked whether to allow `run_javascript`;
  after Deny it answered the question. Later, in a computer's browser, "what good for dinner tonight?" made the model
  call `get_datetime` first, and the page stopped on "Allow use of get_datetime from Browser Tools?": an ordinary
  question can wait on a prompt that means nothing to a household. In llama.cpp `b12359`'s page (`tools/ui/`),
  `get_datetime` and `run_javascript` are on by default and sent with every request. `run_javascript` runs what the
  model writes in the browser, in a frame allowed scripts only (`sandbox.service.ts`), under a policy that allows no
  connection (`default-src 'none'`, `sandbox-harness.ts`), for 30 seconds at most. The page's settings have no switch
  for them, and the engine's `--ui-config-file` cannot turn them off for a device already set up: the page applies it
  only on a browser's first visit. The page's setting `customJson`, a string, is merged into each request after the
  tools are set (`chat.service.ts`, lines 1156 and 1243 to 1247), and the engine takes an empty `tools` list as none
  (`tools/server/server-common.cpp`, line 1423), so `{"tools":[]}` there turns them off (read in the source; not yet
  tried in a browser).
- **The page shows the household's system message as the conversation's first message** ("You are the household
  assistant for a family. Answer briefly and plainly.", from `assets/household-system.txt` through the ui-config
  file, A6), with buttons to edit and delete it, so anyone using the page sees Auster's instructions and can change
  them for that conversation.
- **Conversations live in the browser.** The page sends the whole conversation with each question, so the iPad's
  carried on through the restart that revoking the phone made. A conversation is on one device, in one browser.
- **A changed key is a dead end in the middle of a chat.** The phone, given a new key while its page held the old
  one, was refused with an error box whose only button is Close, and nothing points to where a key goes. A refresh
  brings the page's own "Enter API Key" screen, which fills in the key it holds, tests it with a request, and says
  "Invalid API key - please check and try again" or saves a key that works (`routes/+error.svelte`,
  `ServerErrorSplash.svelte`). The key is also in the page's settings, under General. The guide says neither.
- **The Studio's install is older than `main`:** its `auster status` gives the engine job's last start as the bare
  code `starting` (it started the engine), which `main` puts in words since the conventions' audit (T143).

Proposed for v0.1.0. The owner chose the first three, kept small, and they are built (2026-12-01):
1. **Built:** the key also shown as text, whole, on its own line below its code, on the same screen and erased with
   it, for typing when the Camera offers no Copy; and words, beside the code and on the guide's Phones and iPads
   page, that steer away from the banner and say to type the key when there is no Copy (T83, mutant T83c).
2. **Built:** the guide says to reload the chat page when a key is revoked or replaced, and where the key is in its
   settings.
3. **Built:** the page's tools off, by `customJson` `{"tools":[]}` in the UI config the engine job writes (T70,
   mutant T70e). It reaches only browsers that open the page for the first time, so the guide also says to Deny.
   It needs one look in a fresh browser once the Mac runs it: **looked at 2026-12-02** (section 17).

Not chosen for now:
4. A second code beside the key's, holding the chat page's address, which the Camera offers to open, so that nobody
   types it.
5. A plain label for the model on the page, in place of the build id.

### 17. v0.1.0's release at the Mac (2026-12-02)

**The run before the move (UL10).** The tag's driver, from a clean copy of its tree, as `docs/release.md` step 5
says, on the development Mac. It measured the Mac with the engine already there, checked every file of build
`b7275bkg6tizv` against its sha256, found the recipe OK for 4 people at 32,768 tokens each, and asked before
changing Auster's programs (a `y` was refused for `yes`, as designed). On the yes it put them in place and restarted
the server once, which answered at 75.3 tokens a second and refused a request with no key. It said "from v0.1.0 to
v0.1.0", because this Mac's first install was given that name before the release existed (section 13); a Mac
installed from the release does not see it.

**The app's checks** (`docs/plans/app.md`, section 8), after `auster app`:

| | Check | Result |
|---|---|---|
| 1 | A key put on the clipboard by `key copy` stays off an iPhone nearby (Handoff), and out of Spotlight's clipboard history | **Passed** (owner, 2026-12-04; deferred on 2026-12-02 for want of an iPhone by the Mac): a word copied on the Mac reached the iPhone by Handoff, so it was on; the key put on the clipboard by `auster key copy` did not, nor did Spotlight's clipboard history list it; Return cleared it |
| 2 | The clear on Return empties the clipboard | Passed: `pbpaste` printed nothing |
| 3 | Listed by Spotlight and Launchpad | Apps lists it. Spotlight indexes it as an application (`mdls`, `mdfind`) but did not show it, even once it had been opened, among the many files named "auster" on this Mac. To look again in a fresh account (UL11) |
| 4 | Kept in the Dock, it survives an update that replaces it | Waits for the first update that changes the app; it is kept in the Dock |
| 5 | Renaming the bundle is not stopped by App Management | Passed: no notice |
| 6 | A real double-click shows the alert in front | Passed, with the server stopped |
| 7 | The page at `127.0.0.1` answers | Passed: the key from `key copy` accepted, and a question answered |

**Exit criterion 4.** The page and the Dock show no home address, `.local` name, device name or key; the address bar
shows `127.0.0.1:<port>`, by design. No key and no `.local` name is in the installed app or in `logs/`, counted
without printing a value. The home address is in 26 lines of `logs/engine.log`: the engine's own lines naming the
addresses it listens on, which the conventions allow in logs (`docs/conventions.md`, Logs). The criterion had asked
for none in `logs/`; it now follows the conventions.

**The page's tools off** (section 16, the third change): in a browser that had never opened the page, "what time is
it?", the question the page's time tool answers, was answered by the model, with no tool asked for.

**Noticed, for later:**
- "The Applications folder of your home folder" was taken for the Mac's own Applications folder, the one in Finder's
  sidebar. `open ~/Applications` found it.
- On a Mac that said no to the `~/.zprofile` line, Terminal does not find `auster`, while the app's alert and the
  guide say to type `auster start`. The full path works, or the line added later.
- An update's words go only to its Terminal window, so nothing on the Mac says later how one ended (issue #4).

### 18. A planned restart (UL9, 2026-12-02)

With FileVault on, the development Mac was restarted from the Apple menu at about 07:31 and logged in at 07:32:47,
at its screen; nothing was started by hand. A loop asking `/health` once a second, started by hand after the login,
got 200 at 07:34:53: the server answered within 2 minutes 6 seconds of the login, at most (the loop's own start was
not timed). `auster status` then said serving, the engine job's last start `starting`, and v0.1.0 the newest
version; the owner found the chat working afterwards. So the launch agents bring the server back once the person who
installed has logged in, as B9 says; after a power cut it is still to measure.

**Noticed:** the check job, which runs as soon as it is loaded, probed at the login before the engine listened, and
recorded `down`. Its rule notifies only after two failures in a row (or none at all for a speed of 0), so nothing was
shown; but `auster status` says "nothing was listening on the server's address (down)" until the next check, up to
four hours later, while the server answers. Two restarts with no check between them would make two `down`s, and the
second would be notified as a failure.

### Still open, and why

These need the owner, another device or another Mac, or a lasting change to this Mac:

- Whether `launchctl enable` after `bootout` leaves a label in launchd's list of overrides: the check
  itself writes a lasting entry into this Mac's launchd settings.
- The firewall's questions, a `.local` name with IPv6 from an iPad, `launchctl`'s `bootstrap` and `bootout`
  over SSH, FileVault over SSH, the GPU in a daemon, a first notification on a fresh account, and older macOS
  versions.
- The 12 GiB left for the rest of the Mac, on the 36 GB MacBook (UL6).
- How long a warm-up question must be after a cold start: it needs the file cache emptied, which takes
  an administrator (`sudo purge`).
