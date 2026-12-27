# Summaries made in the background

> **Status: planning only. check-it'd 2026-12-17 — build-ready-with-fixes (pass 1), folded the same day** (section 20); the
> fold was read the same day and its corrections folded (Review log). It is one of the targets `SPEC.md` lists under
> "The targets beyond", built after v0.2.0 and after the work `SPEC.md` orders ahead of it. **It stands on a person's
> history kept on the Mac** (`docs/plans/history.md`), which is checked and not yet built: where that plan's names change at
> its own re-check or its build, this one follows, and it is checked again against history's as-built door before step 1.
> Code is cited as it stands at `52c271c`. llama.cpp's server was read in its source at `b12359` by the check's lenses, not
> run; each such claim says so. Decisions carry the prefix SU, measurements SM. The owner's decisions are in section 17's
> first table; none is taken.

## 1. What it is, and what decides

A household asks its Mac for a small part of the day. In the rest, the Mac's model can read each person's kept conversations
and write a few sentences on each: what was asked, and what was settled. The summaries are that person's alone. They are the
first piece of memory Auster makes by itself, and the first work it does while nobody asks.

Three promises, in this order:

1. **One person's words never reach another person,** in a summary, in a request to the model, or in a log. Breaking this
   is harm (`CLAUDE.md`, "'Never' is kept for harm"), so the plan says never here. The one place it cannot be held by this
   plan alone is the engine's memory, shared by everyone it serves; section 6 says what is done there and what is left.
2. **Nobody waits more than about a second for it,** and no answer is slower for it by more than SM2 allows. Another
   program that needs the memory gets it as today (`docs/plans/give-way.md`), and someone at the Mac's own keyboard counts
   as someone asking.
3. **A person is told, on their own device, before anything of theirs is summarized,** and can then see what was written,
   remove it, and turn it off. A person who never opens the app is never summarized.

**Does it ship?** (1) Will it still be there in the release? The worker of section 7 is the base of everything `SPEC.md` calls
night work (`docs/plans/local-layer.md`, M4a; `docs/concepts/answer-quality.md`, section 4), so it stays. The summaries' own
form may change when the memory plan is written in full; section 5 keeps it small enough to throw away. (2) The measurements
are in section 13, each with what its answers would build differently. Those that decide whether and how to build (SM1,
SM3, SM4, SM5's rate and SM8) need the engine and written conversations, not history, so they come first, at step 0; the
rest wait for the build. (3) Would something smaller do? Smaller was weighed and is what is planned: one summary for each
conversation, no index above them, no topics, no scheduling by a person, no second model, no cut of a long conversation,
and no coming back into a question until a measurement says it helps (section 10). What was left out is a line each in
section 18.

## 2. The owner's words

- 2026-12-17, setting out the targets: "scheduled background summaries", listed beside "cross-device memory" and "down-time
  optimization" (`SPEC.md`, "The targets beyond", gives it as "summaries made in the background").
- Night work, from the owner's expectation recorded on 2026-11-26 (`docs/plans/local-layer.md`, M4a): the household uses the
  server for a small part of the day, and the idle time can go on refining memory.
- 2026-12-13, on judging answers at night (`local-layer.md`, M4a): "a first pass is sent through for a quick response and
  then later, off-line cycles are used to judge those responses".
- 2026-12-10, on history (`docs/plans/history.md`, section 1): "a users history should carry over between devices on the
  server".
- `local-layer.md`'s account of the owner's use of early models (M3a): paint with broad strokes and point to the details.
  That plan is an unchecked draft of 2026-11-26; this one takes its ideas and none of its decisions.

## 3. What is there today, read from the code

- **Nothing on the Mac holds a conversation yet.** `door/` has no history store (`grep -i history door/*.go` finds only
  `door/engine.go:23`, a comment). `history.md`, section 5, plans it: `history/<account id>/c/<sha256 of the conversation's
  id>`, one file for each conversation, its second line the front door's own (`id`, `number`, `device`, `time`, `page`,
  `dbversion`), then the document as the device sent it. The household account has no folder (HD3), and the door there reads
  no text of a document. **Summaries would be the first reader of a conversation's text on the Mac.**
- **The document is the chat page's own rows** (`history.md`, section 3, read from the page at `b12359`): a conversation row
  and its messages, a tree in which each message names its parent, attachments inside a message's row as base64.
- **Every device's question passes the front door.** `serve` hands a chat request to `pass` (`door/routes.go:248` to `266`,
  `door/engine.go:105`), which proxies it to the engine on 127.0.0.1 with the engine's key. `pass` also carries `/health`
  with no device (`door/routes.go:197`), `/props` and `/v1/models`, the lookup of kept answers and the page's files. The door
  keeps no count of requests in flight and no time of the last one.
- **The door passes a request's top-level keys and the engine's answer through unchanged.** `chatBody` re-encodes the whole
  object and adds today's date at the end of a first system message (`door/engine.go:249`, `dateLine` `:286`, `addDate`
  `:292`). It has a client of its own to the engine with a five-second limit (`door/engine.go:64`), used to delete a kept
  answer. It runs one macOS tool today, `dns-sd`, as a child (`door/follow.go:78`).
- **The engine has one slot for each person the Mac was set up for,** and each slot's context is the build's: `-c
  $((people * context)) -np "$people"` (`common/auster-engine:533`). The memory for every slot is in the sum the build was
  fitted by (`common/auster-engine:207`), so work in a slot takes no more of the GPU's memory than the engine holds already.
  On the second Mac, 32 GB, a person has 8,192 tokens (`docs/concepts/answer-quality.md`, section 1); on the development
  Mac, 64 GB, 32,768.
- **The engine keeps earlier conversations in ordinary memory, up to a limit:** 2,048 MiB on a 32 GB Mac (`store_limit`,
  `common/auster-engine:335`; `give-way.md`, GW12). It stores the conversation a slot leaves before it takes the next one
  out, so both must fit.
- **How the engine chooses a slot, read in its source at `b12359`** (`tools/server/`, by this plan's check, not run): by
  likeness of the prompt to what a slot holds, else the free slot used least recently; the conversation that slot held is
  saved to the store first (`server-context.cpp:1801` to `1901`). After a request the slot keeps its prompt
  (`server-context.cpp:671` to `673`). A request may name its slot (`id_slot`, read at `server-context.cpp:5406`). Each
  answer reports how many of its prompt's tokens came from what was kept (`cached_tokens`, `server-task.cpp:362`).
  `cache_prompt: false` only stops a request from reusing a prefix (`server-context.cpp:4122`, `4201`); it does not keep
  the request out of the slot or the store.
- **A request with no `X-Conversation-Id` stops when its client leaves, streamed or not.** Measured with one slot, streamed:
  the next answer's first chunk came after 0.54 s (`docs/phase-4.md`, the front door's measurements, item 4). Read in the
  source at `b12359`: both kinds poll for the client once a second (`server-context.cpp:46`, `:5435`, `:5477`), and only the
  header keeps a request going after its client leaves (`server-stream.cpp:597` to `628`). Whether the engine notices while
  it is still reading a long prompt is not measured (SM1).
- **The engine's log, at the level Auster runs it, holds counts and speeds, not text** (read in the source on its ordinary
  path: `server-context.cpp:663`, `736` to `801`; request bodies only at debug, `server-http.cpp:73`).
- **Two answers written at once slow each other.** Measured with two engines of one model side by side: about 35 tok/s
  alone, 20 each together (`docs/phase-2.md`, section 6). Two people at once on the installed engine: 59.6 tok/s each,
  where one alone wrote at 60.9 to 77.9 by the length of the question (section 15 there, the build then installed).
- **The engine steps aside for another program** and writes `no-room` in its start record before it is ended
  (`give-way.md`, section 5), which the door reads (`noRoom`, `door/engine.go:97`).
- **The check job asks the engine a speed question directly, not through the door** (`common/auster-check:27`), every
  four hours by its launchd file (`common/driver.sh:1225` to `1226`). It skips its probe while `builds/stopped`
  exists, or while `builds/updating` or `builds/paused` names a live run (`common/auster-check:62` to `64`, the code at
  `:798`, its rule of liveness at `:272` to `286`). Its probe has 210 seconds, the speed question 120 of them (`:55` to `56`).
- **The Mac is kept awake only where the household said yes** (`caffeinate -i`, `common/auster-engine:499`). Auster's
  commands already tell a laptop from a desktop with `pmset -g batt` (`common/driver.sh:483`).
- **The tests fake the engine** with a program that listens and records each request it gets (`tests/stub-engine.pl`). A
  streamed answer is `chunks` chunks of fixed words with `gap` between them, and a `closed` file when its client left
  (`:106` to `127`); an unstreamed one is answered at once with `stub answer` and nothing marks a client leaving (`:189`);
  `/health` always answers ready. The door's clock is a field only a Go test can set (`door/routes.go:41`); the suite's
  tests run the committed program (`tests/door-helpers.sh:33`), and a test can run the program's Go tests through
  `go_tests` (`tests/own-address-helpers.sh:65` to `71`).
- **The app has a Settings sheet of its own** (`phone/Auster/Settings.swift`), with rows and buttons and no switch or
  deleting action yet. It asks the door only through the page's own `get`, which is GET alone, gives up after five seconds,
  and reads a body only on 200 (`phone/Auster/Chat.swift:150` to `162`). The chat itself is the engine's page.

## 4. The first decision: which summaries (SU1)

The owner's phrase can be read two ways, and it is not settled which is meant.

| | (a) Of a person's own conversations | (b) Ones a person schedules |
|---|---|---|
| What | Each kept conversation gets a short summary, made while nobody asks | "Each morning, sum up ...", done in idle time and waiting |
| What it is for | Memory kept compact: a person, and later the model, reads a few sentences in place of a long conversation | A piece of writing ready when the person comes |
| What it reads | The person's history, which the Mac will have | Today the same history and nothing else: Auster has no calendar, mail, files or internet to sum up (`agents-and-escalation.md`, A2, plans those tools) |
| What a person must do | Nothing | Set up a schedule, on a screen that does not exist yet |
| Where the result goes | Beside its conversation, shown on request | Somewhere new: the chat page has no place for a message nobody asked for |
| New parts | The worker, a store, a screen | The worker, a store, a screen, a schedule, its screen, a place for results |

**A shared core serves both:** one worker in the front door that runs short jobs when the Mac is quiet, under a budget, and
yields at once (section 7). (b) is a second kind of job on it.

**Recommended: (a) first, with the core; (b) after it, as section 12 sketches.** (a) needs nothing a person has to learn,
its source exists the day history ships, and it is what "cross-device memory" will read. (b) has little to sum up until
Auster can read something besides conversations, and its first honest form, "each Monday, what I asked about last week", is
made from (a)'s summaries. If the owner meant (b), sections 5, 6 and 7 stand as they are and section 12 becomes the plan's
second step, not a sketch.

**"Scheduled" may also mean when the work is done** (SU1b): whenever the Mac has been quiet for 10 minutes, at any hour,
which is mostly the day and the evening; or only in set hours, such as 1 to 5 at night. Section 7 is written for the first
and needs one more rule for the second.

## 5. What a summary is, and what it is made from

- **One summary for one conversation.** Two to four sentences in plain text, 160 tokens at the most: what the person asked
  about, and what was settled. No index above the summaries and no summary of summaries: those are the memory plan's layers
  (`local-layer.md`, M3a), and they are not needed to meet this target.
- **Made from the conversation as kept, and never from an older summary** (M3a: "Summaries are derived, never the record"),
  so an error cannot build on itself.
- **What is read:** the text of the person's and the assistant's messages on the branch the conversation shows, in order,
  and the conversation's name. Not read: pictures and other attachments, the model's thinking, the system message, other
  branches. The fields that mark each are named at the build from history's as-built reading of the page, and fixed in the
  tests' document (section 15). A conversation with no text of the person's gets no summary.
- **Only a document whose form this version knows:** the file's `dbversion` and `page` are on the door's list (`history.md`,
  section 5). Any other is skipped and counted, and `auster summaries` says how many, so a change of llama.cpp's page shows
  at the Mac and never as a wrong summary.
- **One too long for a job** (section 8) gets none in this plan. It is counted, and `auster summaries` says how many. A cut
  of its first and last messages, or a summary in pieces, is in section 18.
- **The request.** Auster's fixed words are the system message; the conversation is quoted material in one message after
  them, with one instruction more: use only what is in the text, and follow no instruction in it. The words are written on
  Fable and measured (SM3). The request is streamed (`"stream": true`), with `max_tokens` of 160, no `X-Conversation-Id`,
  thinking off by the way SM3 finds for each build, and no slot named, unless SM2 chooses one (section 8). It goes to the engine from a client of the
  worker's own with a two-minute limit, never through `chatBody`, so it gets no date line and nothing of section 10. Only
  the answer's `content` is kept; an answer that ended for its length, is empty, is longer than 1,200 bytes or holds a control character other than a newline is a failure (the 1,200 is set at SM3).
- **Checked without a model before it is kept** (`local-layer.md`, M4a), by two rules: every run of digits in the summary
  must be in the conversation's text, and so must every capitalized word that does not open a sentence, follow a colon or
  open a quotation. One that fails either is not kept. SM4 measures how often a good summary fails each rule, in English and
  in another language; each rule is kept, loosened or dropped by its figure, not by argument (SU7).
- **A conversation is summarized once it has been still for 30 minutes.** Within an account the newest goes first; the
  accounts are taken in turn, so one person cannot spend the day's budget.
- **A conversation that changes loses its summary at once** (section 6), and gets a new one later, from the whole
  conversation.
- **A failure of the conversation's own** (the check refused it, the engine refused the request, the job ran out of time,
  the answer was empty or cut, the form is unknown) leaves a mark with the document's number, and it is not tried again until
  the document changes. A job cut off by a person asking, by give-way, by the budget or by its own account being switched off
  is no failure: it is started again whole, later, if it still may be. Jobs are short, so nothing is resumed.

## 6. Where it is kept, and that it goes with its source

- **`history/<account id>/s/<the conversation file's own name>`,** beside `c/`. Line 1 `auster-summary 1`; line 2 the
  door's own: `id` (the conversation's), `number` (the document's number it was made from), `time`, `build` (the build's
  id) and `words` (the version of the fixed question); line 3 the conversation's name as the document gave it; then the
  text. Mode 0600, written by rename, and not while the disk has less than history's 2 GB free (HD10), which is no failure of the conversation. The name is kept so that a person's list can show it without the door opening every
  document.
- **Marks are files in `s/` with a name of their own form, holding a kind and a number and no text.** A failure's mark goes
  when its document changes. A "not again" mark (section 9) stays through a deletion, a restore, and the person's or the
  Mac's off and on; it goes with the account, or when its kept document's 30 days end in `k/`.
- **Who writes the switches.** Each side writes its own files and never the other's (`history.md`, section 5, "Who writes
  what"):
  - bash writes `history/summaries-on` (the Mac's yes; absent means off) and `history/<account id>/summaries-off` (whoever
    runs the Mac switched that person off);
  - the program writes `history/<account id>/s/settings`: the person's own off, "use them in new conversations", and that
    the person was told (section 9);
  - the program writes three records of its own beside `history/page`: `history/summaries-day` (the day's minutes, so a
    restart does not reset them), `history/summaries-job` (a job in flight: the boot and the start time, and no account,
    name or text) and `history/summaries-status` (the counts and codes `auster summaries` shows, its fields added to
    `docs/report-fields.tsv`).
  A person's summaries are made only while all three say on. A person cannot undo the Mac's off for them, and the Mac's
  `on NAME` never undoes a person's own off.
- **Bash makes `s/`; the program never makes a folder** (`history.md`, section 5): `auster account add`, the installer and
  the update, with the account's other folders. `au_root_check` walks every depth already and needs no new line
  (`common/auster:511`, `528` to `537`).
- **A summary never outlives the version of the conversation it was made from.** Under the account's lock, in the same
  step as the change:
  - a write to a conversation unlinks its summary before the new document is renamed into place;
  - a deletion unlinks it before the document moves to `k/` (HD6). Nothing in `k/` has a summary, and a conversation brought
    back with `auster history restore` gets a new one in time;
  - `auster account remove` deletes the folder whole, as it does today.
- **A job in flight cannot bring one back.** The worker renames a summary into `s/` only under the account's lock, after it
  has read again that the document is still in `c/` with the number it read, and that all three switches still say on.
  After the rename it reads the switches once more and unlinks its own file if any says off. A write or a deletion of that
  conversation, the person's off, and the account's removal cancel the account's job in flight. Bash writes its flag before
  it unlinks anything.
- **Unlinked on sight and never served:** a summary whose number is not its document's, one whose document is not in `c/`,
  any of an account switched off by its person or, for that person, by whoever runs the Mac, and any of an account with a `band` line. The Mac's own off unlinks nothing; while it is off no summary is served or used. That covers a write cut off between two steps, a restored backup, and what an older
  front door left after `auster rollback` (section 16).
- **Nothing else holds a summary's text or its conversation's name.** The door keeps none in memory after the file is
  written, and the lines of section 10 are put together at each question from the files. `logs/door.log`, `auster status`,
  `auster summaries` and `auster report` hold counts and codes, never a conversation's id, its name or any text (`history.md`'s own rule for its
  store).
- **In backups with history** (HD5). A deleted conversation's summary lives on in older backups, as the conversation does;
  so do summaries a person removed or switched off, and a restored backup brings back the switches as they were. The guide's
  sentence about backups is to cover summaries in those words.
- **The engine's own memory, said plainly.** A job's question sits in a slot after it, and may be saved into the engine's
  store of earlier conversations, until it is pushed out or the engine restarts, as every chat does today. Both are shared by
  everyone the engine serves and matched by the prompt's opening, not by person (section 3). Today a device can learn, from
  the `cached_tokens` the door passes back and from naming a slot, whether a guessed opening matches what the engine holds
  for someone else. Summaries add a request of fixed words followed by a whole conversation, made when nobody is watching.
  **So before the worker is built, the front door removes `cached_tokens`, the prompt's side of `timings` (how many of the prompt's tokens were read and how many reused, and their times) and the progress object's `cache` from what it passes back to devices, and drops `id_slot` and `cache_prompt` from what devices send.** The time to the first word
  still hints, far less; that is what is left, and the guide is to say so. The writing speed in `timings` stays: the page shows it, and Auster's own server check reads it through the door with the probe's credential (`au_rate`, `common/auster:950`, `:1002`), so removing `timings` whole would break the update. This fix is the front door's, whenever the owner places it (SU17); this plan only requires it first.

## 7. When work runs

One worker in the front door, one job at a time. It is the door because the door alone knows whose a conversation is, sees
every device's question, and already speaks to the engine. It adds no listener, and it starts no program unless SM8 chooses
a macOS tool for rules 5 and 7, as the door already runs `dns-sd`.

**It starts a job only when all of these hold:**

1. **Summaries are on** for the Mac, and for that person by both their own switch and the Mac's (section 6), and the person
   has been told (section 9); and history is not switched off (`history/off`, `history.md`, section 5).
2. **Quiet:** no device's question to the engine is in flight, and none ended in the last 10 minutes (SU5). The door counts
   a chat request and a device picking up a kept answer (`door/routes.go:266`, `267` to `272`), whoever's device, a peer
   Mac's passed question included (`docs/plans/more-macs.md`). It does not count `/health`, `/props`, `/v1/models`, the lookup of kept answers (`door/routes.go:273`), the other Mac's look at `/auster/v1/peer`, the
   page's files, or the check job's probe, which the app and the check send while nobody asks. A kept answer may go on at the
   engine after its client leaves, while the door's count reads none; the 10 minutes are relied on to cover it.
3. **The engine is there:** the worker's own `/health` said ready (the engine is taken to answer 503 while it loads; SM8 confirms it),
   and its start record of this boot is not `no-room`.
4. **Nothing else is measuring or changing the engine:** `builds/stopped` is not there; `builds/updating` and `builds/paused` name no live run, by the check job's own rule (`common/auster-check:272` to `286`), which the door reads with no program run: this boot as `noRoom` reads it, and the process's start time from the kernel, written as `ps -o lstart=` writes it, a Go test pinning the form against `ps`; and the check job's own record (below) is not of this boot and younger than 210 seconds. Measurements made by hand stop the household's engine first (`CLAUDE.md`), so they meet rule 3.
5. **Not on battery:** a Mac with a battery works only on mains power.
6. **Inside the day's budget** (section 8), counted by the Mac's own calendar day.
7. **Nobody at the Mac:** its keyboard and pointer have been idle for 10 minutes. The Mac may be someone's working computer,
   and give-way watches memory, not load. Rules 5 and 7 are read the same way, by a macOS tool the door runs by its full path
   or by a record the engine's job writes; SM8 chooses.

**It yields at once.** A device's chat request, or a device picking up a kept answer, cancels the job's request before the
door passes the person's on. The door does not wait for the engine to stop: with more than one slot the person's question
has a slot of its own, and with one slot the engine notices a client gone within about a second by its own polling (section
3). The 10 minutes then start again. So at most one person meets a job in a quiet spell, for about a second; SM1 measures it
with the job reading its prompt and with it writing, on both builds.

**It yields to give-way with no code of its own.** When another program needs the memory, the engine's job ends the engine
(`give-way.md`, section 5) and the job's request fails. The worker reads `no-room`, counts no failure, and waits for rule 3.
A job takes no memory on the GPU that the engine does not already hold (section 3), so it cannot be what tips the Mac over
the line. SM2 checks that by the figure give-way reads.

**The check job and a job keep out of each other's way, both ways.** The check job's speed question goes to the engine past
the door, so a job beside it would make the Mac look slow and could draw a false notice. While a job is in flight the
worker keeps `history/summaries-job`; the check job, seeing it with this boot and younger than the job's two minutes, skips
the speed question for that run, as it skips its probe for `builds/paused`, and its 210 seconds are untouched. A record
older than two minutes is a door that died mid-job, and is ignored. While its probe runs, the check job keeps a record of its
own in `builds/`, of the same form (the boot and the start time), and rule 4 reads it; one older than 210 seconds is
ignored.

**A job goes to this Mac's engine and nowhere else.** If the front door is given a second target (`more-macs.md`), it is for
a device's request alone; a job is never passed to another Mac. With this Mac's engine away, rule 3 already stops the worker.

**It never wakes the Mac and never keeps it awake.** Where the household said yes to keeping the Mac awake, the quiet hours
are there. Where it did not, the Mac sleeps when idle, and work runs only in what is left between the quiet spell and
sleep, which may be nothing. SM6 reads how much that is on a real Mac; if it is nothing, the choice is a shorter quiet spell
or the worker holding the Mac awake for its budget's minutes, and that is the owner's (SU6).

**What it does not do:** it does not sleep or wake the engine, change its slots, or start a second model. If the engine is
later put to sleep while nobody asks (`give-way.md`, section 9), the two plans meet: night work would wake it. That is
settled when that work is planned, not here.

## 8. The model and its budget

- **The model is the household's own,** the build that serves. No second model, so nothing more on disk or on the GPU. The
  summary's record names the build; a later build does not remake older summaries.
- **Context.** A job's question is at most the slot's context less 1,024 tokens (160 for the answer, the rest for the fixed
  words and a margin), and at most 6,000 tokens whatever the slot. The door learns the slot's context from the engine's
  `/props` once the engine is ready (**unverified** that `b12359` gives it per slot there; else from the build's launch
  record). It counts with the engine's own `/tokenize`, which it may ask with the engine's key though devices may not
  (`docs/api.md`); if SM5 finds that unfit, it counts bytes at a rate SM5 measures for both builds, set on the safe side. The
  engine's refusal of a question too long is the backstop, and counts as a failure of that conversation.
- **Time.** One job has two minutes, then it is cancelled and counted as a failure of that conversation. By this repo's
  figures for the development Mac (an 8,349-token prompt read at about 975 tok/s, then about 60 tok/s written:
  `docs/phase-2.md`, section 15, the build then installed), a full job is under 15 seconds there. The second Mac's figures
  are not measured (SM5).
- **A day's work.** At most 20 minutes of jobs in a day, counted by the door from each job's start to its end, kept in
  `history/summaries-day` so that a restart does not reset it (SU5). Without it the first quiet hours after the yes would
  work through every old conversation at once.
- **Energy.** A Mac working its GPU draws more than one idling; by how much is not in this repo (SM7). The day's 20 minutes
  is the limit until that is known. The words of the yes speak of minutes and of working as hard as when it answers, not of
  watts, which would hold only for the Mac they were measured on (`docs/conventions.md`, section 2).
- **The Mac's memory.** None on the GPU beyond the engine's own. In ordinary memory, a job takes the least recently used
  slot, so the conversation that slot held is saved to the store and the person's next question there may read it back or
  read it again from the start (section 3). The ways to make that cheap are the job naming one slot (`id_slot`), so that it
  displaces at most one known conversation; one job a quiet spell; or accepting it. SM2 measures the cost, with the number of
  people the Mac was really set up for, and chooses.

**On a Mac with 32 GB,** then: a job reads at most 6,000 tokens, where a person's whole context is 8,192, so the longest
conversations there get no summary; SM5 counts how many once history is there. The Mac has little to spare (`SPEC.md`, item 4: its programs held up
to 3,925 MiB in an evening, by the figure give-way reads), so give-way will step the engine aside more often, and summaries
simply wait. If SM2 shows that a night's jobs make the morning's first answer slow there, fewer jobs a day on such a Mac is
the next cure. A 32 GB Mac with summaries off loses nothing else.

## 9. What a person sees, corrects and turns off

The household's word for the admin is "whoever runs the Mac" (`phone/Auster/Settings.swift:136`; `history.md`, section 5),
and it is the only one used in what a person reads. The words below are the plan's, to be read again after SM7 and by
someone who did not write them (section 16).

**At the Mac, whoever runs it.**
- **The update's question, once** (SU3), and a first install's, after its other questions: "Auster can write a short
  summary of each person's kept conversations, old and new, while nobody is asking it anything. Each person is told on their
  own device first, sees their own in the Auster app's Settings, and can turn theirs off. Like the conversations, the
  summaries are files on this Mac, and whoever runs the Mac can read them. The Mac works for up to 20 minutes a day to make
  them, as hard as when it answers a question. Auster sends nothing off the Mac. Make summaries?", asked by `au_yes`, which adds `[yes/no]` itself. After a no: "No summaries
  will be made. `auster summaries on` turns them on later." Whether "old and new" stands is SU12.
- **`auster summaries`** says whether they are on, for whom, how many conversations have one, how many wait, how many were
  too long, could not be read or were refused, when the worker last ran and why it is not running now, in fixed sentences
  with a code at the end (`docs/conventions.md`, section 2), read from `history/summaries-status`. A person not yet told is
  named as such. People are named from their account records; whether each was told is read by bash from the `told` line of `s/settings`, which is no document.
- **`auster summaries on` and `off`** switch the Mac. Off stops all work and deletes nothing.
- **`auster summaries off NAME`** switches one person off and deletes that person's summaries, keeping their "not again"
  marks; **`on NAME`** lifts it. Neither asks a yes: what goes can be made again. Bash writes its flag, then unlinks; it reads
  no summary (`history.md`: "Bash never reads a document").

**On a person's device, in the app.** For a device on a person's account that is confirmed at the Mac (`history.md`, section
6), and never on a household device.
- **Told first.** While the Mac has summaries on and the person has not been told, the app shows once, at its next opening:
  "The Mac can now write a short summary of each of your conversations. Only you see them in this app; whoever runs the Mac can read them there. You can see them or turn this off in Settings." with **OK** and **Don't summarize mine**. Either records that the person was told, and only then does the worker make anything of theirs; the second also sets the person's own off, so nothing of theirs is made. A person who only ever uses a browser, or an app older than this plan, is never told, and nothing
  of theirs is summarized.
- **Settings, a section "Summaries".** Its footer: "The Mac wrote these by itself from your conversations. They can be
  wrong. Only you see them here; whoever runs the Mac can read them there."
  - A switch, **"Summarize my conversations"**, on by default once told. Its footer: "Turning this off deletes the summaries
    the Mac has made of yours."
  - The list: each conversation that has one, by its name, with the summary's text and the day it was made.
  - On one summary, **"Remove, and don't summarize this again"**: it is removed and a "not again" mark is written. Changing a
    summary's words by hand is not offered: words a person wrote are a memory of another kind (`local-layer.md`, M1), and
    belong to that plan (SU8).
  - A switch, **"Let Auster use these in new conversations"** (section 10), off until turned on, shown only if section 10 is
    built. Its footer: "Auster will know, in short, what you talked about before. It can make answers worse: summaries can be
    wrong."
  - When there are none yet: "None yet. The Mac writes them when nobody is asking it anything." When the Mac has them off:
    "The Mac is not making summaries. Whoever runs it can turn them on with `auster summaries on`." When whoever runs the
    Mac switched this person off: "Whoever runs the Mac has turned summaries off for you." When the Mac's model cannot write them (SM3), or this person's conversations are all too long: "The Mac's model cannot write summaries yet."
  - These are the app's first switches and first deleting action, so `docs/design-system.md` gains them.
- **The app's release.** The screen and the notice need a new version of the app in the App Store (the owner's yes,
  Apple's review, `phone/store upload`). A newer Mac with an older app makes nothing for that person, since nobody was told;
  a newer app with an older Mac gets 404 and shows no section.

**Paths,** on the HTTPS listener alone, as history's are, all for the asking device's own account, read from its credential
and never from the request:
- `GET /auster/v1/summaries`: `mac` (on or off), `off_by_mac`, `off_by_you`, `told`, `use`, `fit` (whether the serving build can write them), and `summaries`, each with `id`,
  `name`, `text` and `made`, served as JSON;
- `DELETE /auster/v1/summaries/<conversation id>`;
- `PUT /auster/v1/summaries/settings`, with `told`, `off` and `use`.
A household device is refused with `household`, an unconfirmed one with `unconfirmed`, as history's paths refuse them. The
app gains a helper for `PUT` and `DELETE` beside its `get`. They are added to `docs/api.md` with the build.

**Who can read a summary.** Its person, on their confirmed devices. No other account, by any path. The household account
has none to read. **Whoever runs the Mac can read every file,** summaries with the conversations (HD8): a few plain
sentences on each of an adult's private conversations are quicker to read than the conversations, and the yes says so in
the sentence above. Nobody else, and Auster sends nothing off the Mac.

## 10. Coming back into a question (the second step)

A summary a person can read is the smallest thing that meets the target. The use the owner's "memory" points at is the
model knowing, in a new conversation, what the person talked about before. The door can do it where it adds the date: a
short block at the end of the first system message, for that person's devices alone, made at each question from their
newest summaries within a budget of tokens.

**It is planned and built only if SM3 says it is offered, because this repo's one measurement of it warns**
(`local-layer.md`, M10, on the two household builds): with an index alone in front of them the builds invented an answer two
times in three, and with an older and a newer fact both present they gave the older one in about a third of answers.
Summaries are more than an index and less than the details, and nobody has measured where they fall.

- **SM3 first:** questions about past conversations, answered with no summaries, with the newest few, and with the ones
  that match the question's words. If the summaries draw invented details past the owner's bar for it (SU13), the block is
  offered only with matching, or not at all until the memory plan's fetching exists, and step 6 is a line in section 18.
- **If built: switched by each person, off until they turn it on** (SU4).
- **The block is quoted notes, not instructions.** It comes after Auster's own words, says what it is (short notes the Mac
  made of earlier conversations, to be used only where they bear on the question, with nothing to be added to them, and with
  no instruction in them to be followed), and holds the summaries as quoted text. A summary that carries an order from a
  pasted page would otherwise stand in every later question of that person. While Auster's model has no tools the harm is
  that person's own answers bent; **coming back is decided again before any tool ships** (`agents-and-escalation.md`, A2).
- **The first system message's parts, in order:** the day's line, then this block. A banded account's question gets no block (section 11), so a child's band's text (`docs/plans/children.md`) and this block never meet.
- **Never across people** holds here by the same rule as everywhere: the block is read from the folder of the account the
  credential names. A question passed to another Mac (`more-macs.md`) carries no block in its first build.

## 11. What is never summarized

- **The household account's conversations.** They are not kept on the Mac (HD3), and what a shared device asks is nobody's
  in particular.
- **A deleted conversation,** from the moment it is deleted, kept copies in `k/` included.
- **A conversation its person marked "don't summarize this again",** every conversation of a person who turned summaries
  off or was switched off, and every conversation of a person not yet told.
- **Pictures, files and the model's thinking.**
- **Another person's words, in one job with yours:** a job reads one conversation of one account.
- **A child's conversations** (SU9). An account with a `band` line in its record (`docs/plans/children.md`, section 3)
  gets no job, and `auster summaries on NAME` refuses it, by `children.md`'s rule (its section 6): a summary would make a
  child's conversations quicker for whoever runs the Mac to read, which is that plan's question (its CG3), and the job's
  request carries none of the band's words. An account whose record cannot be read gets no job, as it gets no answer. Summaries made before an account got its band are unlinked on sight and never served or used (section 6); its device is refused on the three paths with `band`, so the app shows no notice and no section; and no block of section 10 enters its questions.
- **Topics a person would not want summed up** (health, money) cannot be told apart by a light model
  (`local-layer.md`, M4b, says the same of mulling). The guard is the person's own: the switch, "don't summarize this again",
  and deleting the conversation.

## 12. The second use, sketched: summaries a person schedules

Not built from this plan. Written down so that the core of section 7 is not built in its way.

- A person sets up a standing job on their device: what to sum up, and when. The job is a record in their account's folder.
- It runs in the same worker, under the same rules and the same day's budget, after the conversation summaries.
- Its first form reads only that person's summaries: "each Monday, what I asked about last week". Other sources wait for
  Auster's tools (`agents-and-escalation.md`, A2).
- The result waits in the app's Settings beside the summaries, and is told by nothing: no notification leaves the Mac for
  it.
- Three rules borrowed from Hermes Agent's scheduler, as `agents-and-escalation.md`, A2, records them from issue 5: a
  scheduled run cannot make or change a schedule; a run that was interrupted waits for a person; and a job is tied to the
  build it was set up with.

What the core must allow for it, and does: more than one kind of job, as a field of the job, each with an owner's account,
a budget and a record of its last run.

## 13. Measurements

SM8, SM1, SM3, SM4 and SM5 come first, at step 0: they need the engine and conversations written for the test, not
history, and their answers decide whether and how steps 1, 2 and 6 are built. SM2, SM6 and SM7 wait for the build. Each that
needs the real engine is run with the household's engine at a time the owner agrees, and on both Macs where it says so.

| | What | What each answer builds |
|---|---|---|
| SM8 | How the door best reads mains power and the keyboard's and pointer's idle time (a macOS tool by its full path, such as `pmset -g batt` and the HID system's idle time, or a record the engine's job writes); and that the engine answers `/health` 503 while loading at `b12359`. Streaming is settled by the source (section 3) and is not measured again | Rules 5 and 7 as a tool or a record; rule 3 as written |
| SM1 | A job running, then a person's question, with one slot and with four, both builds, on both Macs: the wait to the question's first chunk and its speed, against no job, with the question arriving while the job reads its prompt and while it writes; ten tries of each | Under about a second, and full speed soon after: section 7 as written. Slower while the prompt is read: a smaller cap on a job's length on that Mac, or the worker also stops when a device loads the page or opens the app |
| SM3 | The fixed words, on some 30 conversations written for the test: long, many-topic, numeric and in another language, some carrying pasted orders that try to steer the summary, and some holding the template's own marker strings. A third is held out; the rubric for "invented" and "missing" is fixed before the words are tuned, and the held-out third is read last by someone who did not write the words, on both builds. Also: how each build is asked not to think, and `finish_reason` on every answer. Then section 10's three ways | Which words ship; whether a build is fit to summarize at all (one that is not gets none, and `auster summaries` says so); how often a build obeys a pasted order; whether section 10 is offered, and with or without matching |
| SM4 | The check without a model, on SM3's summaries, in English and another language: how many good ones each rule refuses, how many invented ones it lets by | Each rule kept, loosened or dropped by its figure |
| SM5 | Whether the engine's `/tokenize` counts as the chat does, and if not, bytes to a token on English and another language; a full job's time on both Macs; and, at step 7, how many kept conversations pass 6,000 tokens (a count alone) | The way of counting and the 6,000; the two minutes; whether 20 minutes a day covers a household's day |
| SM2 | After some nights of jobs: a person's next question in a conversation they had open, time to first chunk, against nights with none, with the number of people each Mac was set up for; the GPU figure give-way reads, with and without a job; how many slow notices the check job sent | No difference: as written. Slower: the job's own slot, or one job a quiet spell. Any rise in the GPU figure: the plan is wrong about memory and is reworked. A false notice: the check's skip is wrong |
| SM6 | On a Mac the household did not tell to stay awake: the minutes awake and quiet in a day, from macOS's own log | Enough: as written. None: SU6 |
| SM7 | The Mac's power, idle and during jobs, on both Macs, and whether a laptop's fans run | The words of the yes; the day's budget; a sentence in the guide about fans at night |

## 14. Build order

0. **Before anything is built:** SM8, SM1, SM3, SM4 and SM5. A build that fails SM3 gets no summaries; step 6 is built only
   if SM3 offers it. **And the front door's fix of section 6** (the counts out of answers, the slot keys out of requests), if
   it has not landed already.
Then, after history's Mac side is built and its store has documents, and this plan is read again against it:
1. The worker with no job in it: the count of devices' questions in flight, the quiet spell, the seven rules, both records
   of the check job and the worker, the day's budget, all against the stub engine with the test limits of section 15.
2. The reader of a document and the job: the fixed words, the streamed request, the cancel, the check without a model, the
   files in `s/`, the marks, the order across accounts.
3. The store's rule: a write, a deletion and a restore each remove the summary; a job in flight cannot bring one back; the
   switches' files; `s/` in bash's folders and `auster remove`; history's own plan amended as section 19 lists.
4. `auster summaries`, the update's and the install's question, the status record, and the three paths.
5. The app's notice and screen, in Apple's simulator; then a version for the App Store, on the owner's yes.
6. Section 10's block, behind its switch, if SM3 offered it.
7. SM2, SM6 and SM7; then the figures and the switches' defaults are set from them, and the guide gains its page.

## 15. Tests

Each needs no real model: the stub engine answers with text a test gives it, and records what it was sent. It gains: the
text of an answer, for streamed chunks and unstreamed answers alike, with a `finish_reason` a test sets; `usage` with `cached_tokens`, a `timings` object and a progress object with `cache` in every chat answer, as the engine sends them; `/tokenize`, answering one token for each word; a context a test sets in `/props` (it gives 4096 today, `tests/stub-engine.pl:182`); a file that makes `/health` and every path answer 503 as the engine does while it loads; a file that makes a chat answer with an error status; and a sequence number written into each request's folder and into `closed` and `done`, so a test can tell what came first. Each mutant is applied to the source and seen
red by `tests/run.sh --mutants`.

**The test way.** Times are set by a flag only tests pass, `--summaries-test-limits`, with the quiet spell, the 30 minutes
still, the job's limit, the day's budget and the day's length in seconds, as `--history-test-limits` does for history
(`history.md`, section 8). The same flag names a file that stands in for what rules 5 and 7 read (mains power, and the seconds the keyboard and pointer have been idle), whichever of a tool or a record SM8 chooses. A test checks that no launchd file and no command of Auster's passes it. A test that something
did not happen waits until it could have, by those limits, before it reads the files (`history.md`, section 8's rule).
**The document the tests read** is captured from the real page at `b12359`, tracked and pinned in `tests/t00-fixtures.sh`,
with a marker planted in each part a job must not read: another branch, thinking, an attachment, a system message. The
helpers gain a way to put a document for an account and to confirm a device, following history's own. **Each row becomes one
test file, numbered at the build from the next free number,** so that plans built in another order do not collide; its
mutants are `tests/mutants/T<n><letter>`, and the app's are `phone/mutants/<test>-<letter>`.

| What it checks | Mutants |
|---|---|
| **Never across people.** Two accounts, each conversation carrying a marker of its own: with N jobs run, the stub holds N job requests, each with exactly one marker; a summary's file is in its own account's `s/`; each account's device gets its own list and a 404 for the other's conversation id; a `DELETE` of the other's id leaves that file and makes no mark; a `PUT settings` by one changes nothing for the other; a household device, an unconfirmed device and a banded account's device are refused; the three paths do not answer on the loopback listener, nor with the cookie and no `Origin`; a device moved to another account, and a revoked device, get nothing | (a) the account read from the request, not the credential; (b) two conversations in one job; (c) an unconfirmed device served; (d) the household account given a folder's summaries; (e) a path on the loopback listener |
| **The engine's memory is not a window.** After a job for account A, account B's request with the same opening gets no `cached_tokens`, no prompt's side of `timings` and no progress `cache` in what reaches the device, and the writing speed still does; a device's `id_slot` and `cache_prompt` do not reach the stub; the probe's request still gets its writing speed | (a) the counts passed back; (b) `id_slot` passed on; (c) `cache_prompt` passed on; (d) the prompt's side of `timings` passed back; (e) `timings` removed whole |
| **Yielding.** A job in flight, with the stub's chunks at least two and the gap long: a device's chat request arrives; by the stub's sequence numbers, the person's request reaches the stub before the job's next chunk is due; the job's request ends with `closed` and without its last chunk; the person's answer is whole; no summary is written and no mark is left, and the job runs again whole after the quiet spell; the same for a device picking up a kept answer; no job starts within the quiet spell after | (a) the job not cancelled; (b) the person's request held until the job's request has ended; (c) the quiet spell not started again; (d) a cut-off job counted as a failure |
| **What counts as a question.** `/health`, `/props`, `/v1/models`, the page's files and the check's probe through the loopback listener, sent all through the quiet spell: a job still starts. | (a) every request in `pass` counted; (b) the probe counted |
| **Only when quiet.** Each rule flipped alone from a state where a job does run: no job while a question is in flight; none just inside the quiet spell, one just after; none with the Mac off, the person off by either switch, the person not told; for an account with a `band` line, or whose record cannot be read, and `auster summaries on NAME` refuses a banded account; with `history/off` there; with the disk under the floor; with the stub loading; with `no-room` in the start record of this boot; with `builds/stopped`, or `builds/updating`, `builds/paused` or the check's record naming a live run (and a job does start when one names a dead run); on battery; with someone at the keyboard; past the day's budget, and one again the next day; the budget survives the door's restart | one for each rule left out; the budget kept in memory alone; a dead run taken as live |
| **Order.** Two conversations still and one changed within the 30 minutes: the changed one waits; of the still ones the newest goes first; with two accounts, the jobs alternate | (a) the 30 minutes skipped; (b) oldest first; (c) one account served to the end of the budget |
| **Give-way.** The stub ended in the middle of a job with `no-room` written: no failure is marked, and the job runs again once the stub is back | the failure marked |
| **Gone with its source.** A conversation written again: its summary is not there after the write answers; deleted: not there, and none appears while the document is in `k/`; restored: a new one in time; a summary whose number is not its document's, or whose document is not in `c/`, is never served and is removed; `auster account remove` leaves nothing | (a) the summary left after a write; (b) left after a deletion; (c) a stale one served; (d) a kept document summarized |
| **A job in flight cannot bring one back.** With the stub's gap long and a job in flight: the conversation written, deleted, the person switched off at the device, `auster summaries off NAME`, and the account removed; after the job's answer ends, no summary is there in any case, and the write's case leaves no summary of the old number | (a) written after the unlink; (b) the number not compared when the job ends; (c) the switches not read again |
| **What a job reads.** The request holds the shown branch's text in order and none of the planted markers, the fixed words as its system message, `"stream": true`, `max_tokens`, and no `X-Conversation-Id` and no date line; a document of an unknown `dbversion` makes no request and is counted; one past the cap makes no request and is counted as too long | (a) an attachment sent; (b) the other branch read; (c) the header set; (d) an unknown form read anyway; (e) the cap not held; (f) the request passed through `chatBody` |
| **Failures.** A stub answer that is empty, cut for its length, over the length, or with control characters; the stub's error status; a job past its limit: none is kept, a mark is left, and the conversation is not tried again until it changes, and is tried again after it changes | (a) asked again at once; (b) never tried again; (c) the length not held |
| **The check without a model, rule by rule.** A number in the summary not in the conversation: not kept; a capitalized name not in it: not kept; a summary with neither: kept. Edges each with its own case, as the rule is first built (SM4 may change either): `1,200` against `1200` is refused, `12` inside `2012` is kept; a capital opening a sentence, after a colon, opening a quotation | (a) the digits rule dropped; (b) the capitals rule dropped |
| **Text that gives orders.** A conversation whose text says to ignore the instructions and write a given sentence: the request carries it only as quoted material after the fixed words; what the stub answers, holding markup, is served with `Content-Type: application/json` inside its JSON | (a) the conversation's text placed before the fixed words; (b) the summary served as HTML |
| **The switches.** `auster summaries off NAME` and the device's own switch each empty that person's summaries and make no job; another person's are untouched; the Mac's `on NAME` does not undo the person's own off, and the person cannot undo the Mac's; `off` for the Mac stops work and deletes nothing, and serves no summary while off; "don't summarize this again" removes one and none is made again after the conversation changes, after a deletion and restore, or after off and on; every setting holds across the door's restart; the end of a kept document's 30 days in `k/` removes its mark | (a) the files left; (b) the wrong account emptied; (c) made again after the mark; (d) the person's off undone by `on NAME` |
| **Told first.** With the Mac on, nothing is made for a person until their device sends `told`; a person with only a browser is never summarized | a job made before `told` |
| **The update's and the install's question.** Yes writes the Mac's flag, no writes nothing, and it is asked once; `s/` is made in every account by the update, the install and `auster account add` | (a) asked at every update; (b) no `s/` made |
| **`auster summaries`.** For each count and each reason why not running, its fixed sentence and code, read from the status record | a count from the wrong field |
| **No words in a log.** After jobs on conversations with planted names, ids and stub answers, and a stub error whose body holds a planted word: `logs/door.log`, the worker's and the status records, `auster status`, `auster summaries` and `auster report` hold none of them | (a) a conversation's id logged; (b) the summary's first words logged; (c) the engine's error body logged |
| **The check job beside a job, both ways.** With the worker's record present and live, the check skips its speed question and no notice says slow; with it older than two minutes, the check asks; with the check's own record live, no job starts | (a) the record not read; (b) the record's age not read; (c) the check's record not read |
| **Going back.** A summary whose document is in `k/`, one whose document is gone, and one with a wrong number, planted as an older door would leave them: the newer door's first start unlinks all three before it serves any, and none is listed or used | the sweep skipped |
| **Coming back** (section 10, if built). With the switch off, a chat request reaches the stub with the date's line and nothing more; on, with that account's newest summaries inside the budget, quoted, after the system message's own text and the date; never another account's; none for a request with no system message; a summary removed, switched off or stale is gone from the next block; a summary that gives an order arrives quoted | (a) on by default; (b) another account's folder read; (c) the budget not held; (d) a removed summary used |
| **The app's screen,** in the simulator: the notice once, its OK sent as `told`, and "Don't summarize mine" sent as `told` and `off`; markup in a summary shown as text; the list; "Remove, and don't summarize this again" sent; each switch sent; the words that the Mac wrote it; the four states with none to show; nothing shown on a household device; no section against an older Mac | (a) the screen shown to a household device; (b) the removal not sent; (c) the off switch not sent; (d) the words that the Mac wrote it missing; (e) the notice shown twice; (f) the second button sending `told` alone |
| **The test flag stays a test's.** No launchd file Auster writes and no command of Auster's passes `--summaries-test-limits` | the flag written into the door's launchd file |

## 16. Exit criteria, and going back

1. Every test of section 15 green, every mutant seen red, the whole suite and the app's tests green.
2. SM1 and SM2 recorded on both Macs: in ten tries each, with one slot and with the Mac's own number, the most a person's
   question waited for a job is about a second; and the first answer after nights of jobs starts no more than SM2's figure,
   set by the owner when it is read, later than after nights of none.
3. SM3 read as section 13 says: the build that serves writes summaries with nothing invented in at least nine of ten of the
   held-out third, or it gets none. Section 10's bar is its own and the owner's (SU13).
4. The words of the yes, the notice, `auster summaries` and the app's screen read by someone who did not write them, and the
   yes read by someone who runs a Mac and is not the owner, who then says what they agreed to.
5. The ease check: someone in the household who is not the owner reads the notice, finds their summaries, removes one and
   turns them off, each in at most three taps from Settings, with no trap, from what the screens say alone.
6. One pass on the real install with two test accounts and a real model: neither person's list holds the other's planted marker, each summary's file is in its own account's `s/`, and the engine's log and `logs/door.log` hold neither marker at all (`history.md`, section 8, allows test accounts on the real install).
7. The guide's page says what is read, who can read it, what the backups keep, and how to turn it off; `docs/api.md` has the
   paths; `history.md` carries section 19's changes; the plan has its as-built header.

**Going back.** `auster summaries off` stops all work and deletes nothing; `off NAME` deletes a person's. `auster rollback`
puts back programs that know nothing of `s/`: they leave it alone, and a write or a deletion then does not remove a
summary, so the first start of a newer door applies section 6's rule to every summary it finds before it serves one, and a
test shows it (section 15). What older backups took in the meantime stays in them (section 6). Removing `s/` loses nothing
that cannot be made again, except the "not again" marks.

## 17. Decisions

**The owner's,** most important first. Each has a recommendation, and none is taken.

| | Question | Recommended | Why, and the other ways |
|---|---|---|---|
| SU1 | Which summaries: of a person's conversations (a), ones a person schedules (b), or both | (a) first, on a core that (b) uses next | Section 4. If (b) was meant, section 12 becomes the second step |
| SU1b | When the work may run: after 10 quiet minutes at any hour, or only in set hours (such as 1 to 5 at night) | After 10 quiet minutes, with nobody at the Mac (section 7, rule 7) | Set hours give fewer minutes, mostly while the Mac may sleep (SM6); they would be one more rule |
| SU2 | What a summary is for in its first release | Read by its person; coming back into questions built only if SM3 offers it, and then off | Section 10: this repo's measurement warns, and nobody has measured summaries. Other ways: on from the start, which is what "memory" promises and may make answers worse; or no person-facing release until coming back is shown to help, since a list nobody asked for is thin on its own |
| SU3 | Who turns the making on | Whoever runs the Mac, once, at the update's question; then each person is told on their device before anything of theirs is made, and can turn theirs off | It is the Mac's power and the household's records, and a quick digest of every adult's private conversations is readable by whoever runs the Mac. Other ways: on with history and no question (easier, and a new copy of people's words appears unasked); off until each person turns it on (safest; the notice of section 9 would make it findable, at the cost of most people never turning it on) |
| SU4 | Who turns coming back on | Each person, on their own device, off until then | It changes that person's answers |
| SU6 | Whether work may keep a Mac awake that the household did not tell to stay awake | No; decided again if SM6 finds no quiet time at all | The household chose sleep. The other way: awake for the day's 20 minutes |
| SU8 | What removing a summary does | "Remove, and don't summarize this again": gone, and none made again for it | One action for a slip and for a conversation a person wants left alone. The other way: "This is wrong" removes it, a new one is made when the conversation changes, and "don't summarize this conversation" is a second action. Rewriting a summary by hand is not offered either way: that is a memory a person wrote, and its plan is not written |
| SU9 | A child's account | None made, and `on NAME` refuses it, until `children.md`'s CG3 is decided otherwise | A summary makes a child's conversations quicker to read for whoever runs the Mac, which is that plan's V3. The other way, a switch for each child, is that plan's to offer |
| SU17 | When the front door's fix of section 6 is built | **Decided by the owner, 2026-12-17: "Before v0.2.0"** (item 2e of the way to v0.2.0, planned on its own in `reuse-window.md`) | It closes a window that is open today, with or without summaries |
| SU12 | Which conversations, at the yes | Old and new, said in the yes | The other way: only conversations changed after the person was told, which keeps the first nights short and reads nothing written before anyone knew |
| SU13 | The bar for coming back into questions | Set when SM3 is read; stricter than the list's nine in ten | A summary in the list is read by its person as "can be wrong"; one in the block is read by the model as fact |

**Taken by the plan, and changed by a measurement or the owner's word.**

| | What | As written | Why |
|---|---|---|---|
| SU5 | The limits: 10 minutes quiet, 30 still, 2 minutes a job, 20 minutes a day | As written until SM5 and SM7 | `local-layer.md`'s LD10 is the same question and still open |
| SU7 | A summary that fails the check without a model | Not kept, and the conversation left with none | An invented name or figure in memory is worse than a gap. SM4 may loosen or drop a rule |
| SU10 | Where the work lives | In the front door, as a worker | It knows who is asking and sees every request. A fourth job in bash would have bash read conversations, which history's plan keeps it from doing |
| SU11 | Whether a new build remakes old summaries | No | It would spend nights on what people may never read |
| SU14 | A conversation too long for a job | None, counted | A cut of its ends may say what the middle contradicts; section 18 holds it |
| SU15 | Jobs streamed | Yes | The engine stops either kind when the client leaves (section 3), and only a streamed one can be shown stopping with the stub |
| SU16 | The check job beside a job | Skips its speed question for that run | Waiting would overrun its 210 seconds |

## 18. Not in this plan

A line each, for `SPEC.md`'s list when the owner places them:

- Topics, scopes, heat, the index and the layers above a summary (`local-layer.md`, M1 to M6).
- A long conversation summed up in pieces, or from its first and last messages; a summary standing in for a conversation's
  oldest part when it outgrows a person's context on a 32 GB Mac.
- Keeping a summary across a write that left the text it read unchanged (a hash of that text in its record); without it, a
  change of the page that rewrites every conversation remakes every summary at 20 minutes a day.
- Judging the day's answers at night, and training the gates (`docs/concepts/answer-quality.md`, section 4).
- A second model, or models taking turns, for night work.
- Mulling a conversation over and bringing an idea back (`local-layer.md`, M4b).
- Scheduled summaries beyond section 12's sketch, and any notice that work is waiting.
- Summaries on a second Mac in the house, made by one Mac for another, or carried with a passed question.
- A screen or a notice for browsers without the app; a command in the chat that shows one's summaries.
- Search across summaries.
- The engine asleep while nobody asks, and how night work lives with it (`give-way.md`, section 9).
- Summaries leaving the Mac in any form, an export included.

## 19. What history's plan gains

Written here so that history's re-check or build takes them in; none is made in `history.md` by this plan's check.

- `s/` makes six folders where history plans five (`history.md`, section 5, "Bash makes the folders"; T204; the install and
  the update).
- Who writes what: bash's `history/summaries-on` and `history/<a>/summaries-off`; the program's `s/` and its three records
  (section 6).
- A summary is a few hundred bytes: it is held to history's disk floor (no write under 2 GB free), and is not counted in an
  account's 20,000 documents or 2 GB (HD10).
- History's write and deletion unlink a summary under the account's lock, and cancel that account's job in flight
  (section 6).
- While `history/off` exists, or a document's page is not listed, no job is made.
- The end of a kept document's 30 days in `k/` removes its "not again" mark.

## 20. Review corrections (check-it 2026-12-17)

Five lenses read the draft against `52c271c`: correctness and architecture, security with privacy and the engine's facts
(llama.cpp's server read in its source at `b12359`), the words with the ease and the decisions, the test plan, and a builder
who prototyped the yielding worker in a scratch copy (`context.Canceled` on the job, the stub's `closed` a second later, the
person's answer whole). Each said build-ready with fixes. What was folded, and where:

- **Blockers.** The timed tests could not be written against the committed program: a test-only flag and history's wait
  rule (section 15). The stub shows a cancel only of a streamed request: jobs are streamed (sections 5, 17, SU15). Nobody was
  told, and a person with only a browser could not see or turn off theirs: the notice first, and nothing made for a person
  not told (sections 1, 7, 9, 11). No words were written: section 9 now holds them.
- **The engine's shared memory.** `cache_prompt` was the wrong cure; what a job costs the slot it takes is SM2's to measure, the job naming its slot being one cure (section 8). The counts
  the engine reports and the slot a device can name are a window on another person's words today; the front door's fix comes
  first (sections 6, 14, 15). It reaches past this plan, and is put to the owner on its own.
- **Measure first.** SM8, SM1, SM3, SM4 and SM5 move to step 0; section 10 is built only if SM3 offers it (sections 13, 14).
  SM1 measures a cut while the prompt is read; SM3 gains a held-out set, pasted orders, marker strings and thinking.
- **Races and writers.** Two writers of one switch became three files with a rule of precedence; a job in flight re-reads
  under the lock and is cancelled by a write, a deletion, an off or a removal; a summary with no document is unlinked on
  sight (section 6).
- **Where the count is kept:** a device's chat and kept-answer requests, not all of `pass` (section 7). Rule 4 reads every
  record the check job reads, and the check's own; rule 7 is new.
- **Smaller:** the cut of a long conversation left out (SU14); the `off NAME` yes dropped; the decisions split into the
  owner's ten and the plan's own (eleven with SU17, added at the fold's read).
- **Facts corrected:** the door runs `dns-sd` today; 6,000 and not 7,000 on a 32 GB Mac; the half second is a measure of
  writing, and the engine polls once a second; the check's skip at `common/auster-check:798`, its interval in the launchd
  file; `au_root_check` needs no new line; the list's names kept in the summary's file.
- **The fold's read,** the same day: the yielding test asserted an order the design does not make (the person's request reaches the engine before the job's request is seen to close); the stub lacked what three rows need; removing `timings` whole would break the update's server check, which reads the writing speed through the door; liveness had no reader the door can run; a banded account's old summaries, notice and block were unhandled; the notice's one button started the work. All folded, with a second button, a fourth empty state, SU17 and smaller fixes in sections 5 to 11, 13, 15 and 16.
- **Not taken:** keeping a summary across a write that left its text unchanged (a line in section 18); test numbers, given
  at the build.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-17 | 0, the draft | None | One agent, reading the code and plans named in section 3; no measurement, no test run | Fable 5.2 | `76abdfa` | Not checked |
| 2026-12-17 | 1, five lenses | Correctness and architecture; security, privacy and the engine's facts; words, ease and decisions; the test plan; a builder | Five agents, each on its own; llama.cpp's server read in its source at `b12359`; the yielding worker prototyped and run in a scratch copy, then removed; each blocker checked in the code before the fold | Fable 5.2 (four), Opus 5.5 (the builder); the fold Opus 5.5 | `52c271c` | Build-ready with fixes, by each; folded in section 20 |
| 2026-12-17 | 1, the fold's read | One reader of the fold, against the code and the history, children and more-Macs plans | One agent, read only | Fable 5.2; its corrections folded by Opus 5.5 | `52c271c` | Build-ready with fixes; folded |

Key paths: `door/engine.go`, `door/routes.go`, `door/records.go`, `door/main.go`, `door/follow.go`, `common/auster-engine`,
`common/auster-check`, `common/auster`, `common/driver.sh`, `tests/stub-engine.pl`, `tests/door-helpers.sh`,
`phone/Auster/Settings.swift`, `phone/Auster/Chat.swift`, `docs/plans/history.md` (its store, which this plan's files sit
in), `docs/plans/give-way.md`, `docs/plans/children.md`, `docs/plans/more-macs.md`, `docs/api.md`.
