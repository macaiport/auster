# The model gives its memory back

> **🔧 As-built (2026-12-16): steps 1 to 4 of section 10 built, GM3 made; installed on the development Mac 2026-12-17,
> the temporary guard removed; GM5 made with the owner and a game 2026-12-19; on the second Mac it waits for a game there.** Step 1 in `bef175c`, the rest in the commit that carries this header. Tracked by `SPEC.md`, item 2c.
> Deviations: **(1)** an engine told to end is killed after one second, not five (GM3: it often goes on while it answers, and holds
> its memory); **(2)** an update or a change of setting met by `no-room` says so in its question and goes on at a yes, where the
> plan refused it (section 7); **(3)** the app keeps the Mac's name with the Mac's fingerprint, so that another Mac is never
> called by it; **(4)** the engine's store of earlier conversations is limited too (GW12, GM6, T268); **(5)** a start asks for less room with the smaller
> model, by a fiftieth of the build's sum (GW13). Appendix A is the draft the job was built from; where they differ, the job is right.
> **Verify against:** `common/auster-engine` (`room_rule`, `wait_for_room`, `watch_engine`), `common/auster-check`, `common/auster`
> (`au_no_room`, `au_server_check`), `common/driver.sh` (`au_room_words`), `door/engine.go` (`noRoom`), `door/routes.go` (`macName`),
> `phone/Auster/Model.swift`, `phone/Auster/Chat.swift`, `tests/t264*` to `t267*`, `phone/test busy`, `scripts/give-way/gm3.sh`.

> **Status: Triple-checked 2026-12-16 — build-ready with its fixes folded.** Planned 2026-12-15; a builder's simulation, four
> lenses and a reader of the fold, who ran appendix A, are folded in (section 15). It is `SPEC.md`'s item 2c, on the way to v0.2.0. Owner, 2026-12-15, asked whether Auster should restart its own engine after a game had broken it:
> "Yes, plan it". That reverses BD19 (`v0.1.md`), accepted on 2026-11-26, before anyone used Auster daily. Measured the same
> day, after that answer, and the reason this plan does more than restart: section 2. Code is cited by function or step, as it
> stands on 2026-12-15. Decisions carry the prefix GW, measurements GM.

## 1. What it is, and what decides

A household's Mac is not a server in a cupboard. Someone opens a game on it, or a film editor, and the model already holds
most of what the graphics chip can use. Three promises, in this order:

1. **Auster is never the reason a person's Mac stops working.** A frozen Mac loses unsaved work, which is harm
   (`CLAUDE.md`, "'Never' is kept for harm").
2. **The assistant comes back by itself.** No command, and nobody needs to know why it was away.
3. **Whoever asks meanwhile is told why, in plain words,** on a phone as well as on the Mac.

So the engine **steps aside** as soon as other programs need the memory, and **comes back** once it is free. The other
program wins: the engine cannot make it yield, and an engine that stays is broken for everyone and puts the Mac at risk.

**Does it ship?** (1) It stays in the release and after it: the Mac app will show the same state. (2) A household with one
Mac meets this in its first week. (3) Smaller was weighed: restarting a broken engine from the check, every four hours,
would leave the household without an answer for up to four hours, start the engine into the same shortage, and do nothing
for the Mac. Section 9 lists what else was left out.

## 2. What happened, 2026-12-15

On the development Mac, 64 GB, serving order 1 (45,136 MiB on the GPU by section C2's sum; the GPU's limit is 53,084 MiB):

| Clock | What |
|---|---|
| 14:06:00 | A game is opened. The engine had answered its last question at 13:54 |
| 14:11:22 to 14:12:32 | Fourteen questions reach the engine, this project's own. Each gets HTTP 500, "Compute error": `kIOGPUCommandBufferCallbackErrorOutOfMemory`, then "backend is in error state from a previous command buffer failure". `/health` stays 200 |
| 14:13:43 | macOS records a lockup of the graphics chip, found by its firmware, in the process that draws the screen |
| 14:20:04 | macOS's watchdog ends that process, which had stopped answering |
| 14:20:24 | launchd starts the engine again, as its job says, **while the game still runs**. `jobs/auster-engine` does not look at memory |
| 14:25:19 | The power button, held down, turns the Mac off. macOS's report has 54.5 GiB of the 64 locked in memory (wired) |

**What is shown and what is not.** That the game and the model together exceeded the GPU's memory is shown, and that the
engine did not recover. That this caused the lockup is likely and **not shown**: the game alone could have done it. The plan
does not need to know. It removes the one part that is Auster's.

**What it cost:** hours of writing in a web page that was open and not saved. So promise 1 comes before the other two, in the
order of the build as well. **What warned of it:** the figure of section 4, which a game takes over the line within seconds
(GM5), so some seven minutes before the lockup; and the engine's first error, two minutes before it. macOS's own memory
pressure level did not: it stayed at its lowest through a later game.

`docs/phase-2.md`, section 6, had measured the broken engine with a second model in place of the game. A frozen Mac is new.

## 3. What is there today, read from the code

| What | Where | What this plan does with it |
|---|---|---|
| The job ends in `exec` of the engine, with a helper started just before it that lasts as long as the job: `caffeinate -i -w $$ &` | `common/auster-engine`, steps 7 and 8 | The watcher is started the same way |
| A fault writes its code to `builds/<recipe>/start`, waits 60 s and exits; launchd starts the job again | `fault`, `FAULT_SECS` | `no-room` is a new code; its wait is its own (section 5) |
| launchd keeps the engine's job alive, at most one start every 30 s | `common/driver.sh`, the engine's launchd file (`KeepAlive`, `ThrottleInterval`) | Unchanged: it is what brings the engine back |
| The GPU's limit, measured at install | `builds/mac`, `gpu-mib`, read by `mac_read`, which keeps only the router and the yes to staying awake | `mac_read` keeps it too |
| What a build needs | `v0.1.md`, C2; `registry.tsv`'s build line, fields 8, 9 and 11 (from 1), with the launch line's people and context | The same sum, in the job |
| The front door, when the engine does not take the connection: 502, `engine_unavailable`, "The engine isn't answering. Try again soon." | `door/engine.go`, `newEngine`'s `ErrorHandler` | It reads `start` and says which it is |
| The phone app: 502 or 503 from `/health` shows "Auster is starting on your Mac." It asks through the page and keeps the status alone; when the page itself is refused it sees the status and the headers, never the body | `phone/Auster/Chat.swift`, `ask()` and the response policy; `phone/Auster/Model.swift`, `ask()` | One state more, told by a header (section 6) |
| The server check after a start or an update asks until 180 s have passed, whatever code `start` holds | `common/auster`, `au_server_check` | It stops at once at `no-room`, and at no other code (section 7) |
| The check, every four hours: HTTP 500 with `/health` 200 is `broken` and a notification names `auster restart`; no engine is `down`, told at the second run | `common/auster-check` | `no-room` is neither. `broken` stays, as the net under this plan |
| The install's sum (C3) counts Auster's own builds alone, and the largest context that fits is chosen (C4) | `common/capability-lib.js` | **So on many Macs the sum already sits close to the limit,** and a plain "is there room?" would keep the engine from ever starting there. Section 4's rule has a second term for such a Mac |

## 4. The figure and the rule

**The figure** is macOS's own count of GPU memory for all programs together:

```
ioreg -r -d 1 -w 0 -c IOAccelerator     "PerformanceStatistics" = {… "Alloc system memory"=<bytes> …}
```

It needs no permission and takes 17 ms (GM1), about 2 % of one core at a look every second. The name stands a second time in
the same output without its `=`, so the reader is anchored on both, and takes the figure only when there is exactly one
accelerator and one such line. "Alloc" counts what programs have set aside, "In use" what is in memory at this
moment. The rule reads **Alloc**: an idle engine's memory may be moved out, and "In use" then looks free until the next
question needs all of it back at once, which is how 14:11 failed.

In MiB, rounded down, with **L** the limit (`gpu-mib`) and **N** the build's need (C2's sum on the GPU):

- **Room to start:** figure ≤ the larger of `L − N − N/50 − 1,024` and `3,072`. A fiftieth of N is for what the engine takes over
  its sum: 900 with order 1 (GM1), while order 2 held 267 less than its sum after fourteen questions, twice (GM6). The 1,024 is how far
  the others may grow before it steps aside again. It was `L − N − 2,048` for every build until GW13.
- **Step aside:** figure > the **line**, the larger of `L` and `N + 5,120`, at two looks in a row a second apart, or at one look
  when it is more than 1,024 over it.

The second term of each is for a Mac whose build just fits: without it such a Mac would never start its engine, or would
step aside at once every time. What the rule gives, in MiB held by other programs, with order 1 taking 900 more than its sum and
order 2 no more than its sum:

| Mac | Starts at or under | Steps aside over | The line over L |
|---|---|---|---|
| The development Mac (L 53,084, N 45,136) | 6,022 | 7,048 | 0 |
| The second Mac, 32 GB, order 2 with photos (N 19,988), L as read 2026-12-16: 25,559 | 4,148 | 5,571 | 0 |
| The same build, if L were 24,576 | 3,165 | 5,120 | 532 |
| One whose build just fits (L = N + 1,024) | 3,072 | 4,220 | 4,096 |

**One look can be enough because a game climbs fast.** Beside the engine, the whole went from 53,498 to
56,849 in one second and to 58,290 in the next (GM5), and another time by more than 4,400 within ten. With this rule the
engine is told to go one to two seconds after L is passed, in both. An excess of that size stood for minutes on the first
afternoon and nothing failed until a question came, so the line itself stays at L. Ordinary use has not come nearer than 1,022
to it in some fourteen hours (GM2).

**On a Mac whose build just fits, the figure does not protect.** Its line lies up to 4,096 over L, about as far over as the
development Mac was when a question broke it. There the break itself is the sign (section 5), and that has not been measured yet
(GM4). **So no 32 GB Mac is installed on these numbers before its own are read** (section 14): its other programs may hold more
on an ordinary evening than the rule leaves them, and the engine would then step aside with no game open.

**When the figure cannot be had** at a start (no `ioreg`, not exactly one accelerator, no such number, `builds/mac` unreadable),
the job does not wait: it starts as today. When only the figure was missing, the watcher still has its line, and steps aside at
the first figures that come. **A look that fails once the wait has begun counts
as no room,** or one empty answer during a long game would start the engine beside it.

## 5. What the engine's job does

Appendix A has the code.

**At a start,** a new step between today's 3 and 4, so that the files are checked after any wait. `read_serving` and
`mac_read` check the numbers it needs and keep none of them today; they keep them now.

1. The figure is taken. No room is believed only at the third look, a second apart: a restart (`kickstart -k`) can still count
   the engine that is going.
2. With no room, `start` says `no-room`, with `-` for its address, the log says it once with the two numbers, and the job looks
   again every 60 s until there has been room at **two looks in a row**. After 30 minutes of waiting it exits, so that launchd
   starts it on the programs of the day.
3. If the last `start` of this boot is `no-room` and there is room now, it waits for the second look all the same, so that a
   game still loading does not draw the engine back in between. **`no-room` is written only at a look that finds no room:**
   until the second look the record stays as it is, and the log says that there is room again. Otherwise `auster start` after a
   game would stop at a fresh `no-room` and blame a program that is closed.
4. Then the steps go on as today, and step 6 writes `starting`.

So after a game is closed the assistant is back in one to three minutes. The worst case, a program whose need swings across
the line, costs one load of the model about every two minutes, with the Mac usable throughout.

**While it runs,** a watcher, a loop in the same file, started directly before the `exec` (two faults can still end the job
after `caffeinate` is started):

1. Every second it takes the figure. Over the line twice in a row, or once by more than 1,024: it steps aside.
2. At each look it also reads what `logs/engine.log` gained since the last one, with 64 bytes before it, from this start on,
   and from the file's beginning when the check has cut it short. It looks for the engine's own words for a break, `command
   buffer <n> failed with status` and `backend is in error state`, which came in the same millisecond on 2026-12-15. Found:
   it steps aside, whatever the figure says.
3. Stepping aside: `start` gets `no-room`, a line goes to the log with the reason, the engine gets SIGTERM, and SIGKILL if it
   is still there a second later (five until GM3: an engine that is answering often goes on, holding its memory through the
   seconds that matter, and it has nothing to save). launchd starts the job again, which waits as above.

Stopping the engine frees its memory in 0.7 s, and a start that finds the model's file still in memory answers in 2.9 s
(GM1). An answer being written is cut off; that the question stays in the conversation is looked at in GM5 (2026-12-19: a question asked while
the engine was away stayed in it, with the plan's words beside it).

**An update needs nothing from the watcher.** It takes `builds/paused` only for a test in turn, and then stops the engine, and
the watcher with it, before its candidate starts (`common/driver.sh`, `au_paused_take` and the `kickstart -k` after it).

The watcher ends with the engine: its loop asks at each look whether that process lives (seen when run, and nothing of the job was
left after GM3's thirteen engines). It signals only the process it was started by, whose start time it compares
first, so that a number used again is not taken for it.

## 6. What people are told

The sentences, word for word. **"A few minutes after", not "when":** a child who closes the game and still reads "busy" would
think Auster broken.

| Where | Today | With this plan |
|---|---|---|
| The front door, when the engine does not take the connection and `start` says `no-room` in this boot | 502, "The engine isn't answering. Try again soon." | 503, type `no_room`, with the header `Auster-Reason: no_room`: "Another program on the Mac, such as a game, is using the memory Auster needs. Auster comes back by itself, a few minutes after that program is closed." The chat page shows a refused question's message as it is, under its own title "Server Error" (read in the page at `b12359`) |
| The phone app, opened then | "Auster is starting on your Mac." | Title "Kitchen iMac is busy", text "Another program on it, such as a game, is using the memory Auster needs. Auster comes back by itself, a few minutes after that program is closed." It tries again by itself |
| The phone app, with the chat up | the line "Auster is starting on your Mac" | the line "Kitchen iMac is busy with another program" |
| `auster status`, while not stopped, and `auster start` or `restart` that meets it | | "Another program on this Mac is using the memory Auster needs, so the engine is waiting (no-room). It comes back by itself, a few minutes after that program is closed." |
| A notification on the Mac | none, or `broken`'s | None when it steps aside: whoever is at the Mac chose the other program. One, once, when two runs of the check in a row find it so (it runs at login and every four hours): "Auster has been waiting for a while. Another program on this Mac is using the memory it needs. Close what you don't need, or restart this Mac, and Auster comes back by itself." |

**The Mac is called by the name its household gave it** (owner, 2026-12-15: "we should also refer to the devices by their given
names, a home may have 2 imacs for example"): the one in its System Settings (`scutil --get ComputerName`), which nothing of
Auster's reads today.

- **Its way:** the front door's job reads it at each start and hands it to the program as an argument (`--mac`), and the
  program gives it in `whoami`, as `mac`. So a paired device learns it and nobody else does. The 503 says "the Mac" to everyone.
  A new name shows once the front door next starts (a login, `auster restart`, an update).
- **Which names:** the program gives one only when it is valid UTF-8, of 1 to 40 characters once trimmed, with no control or
  format character (Unicode Cc, Cf, Zl, Zp). macOS's own "Someone’s iMac", with its curly apostrophe, passes; the rule for a
  device's label would refuse it. It goes into no header, log, record or report.
- **In the app:** kept beside the Mac it is paired with, across launches, and forgotten when it pairs with another; not inside
  `Mac`, which the app compares. With none, "Your Mac is busy" and "Your Mac is busy with another program". The name stands in
  the title and the line alone: the text under a title is read as Markdown (`marked()`), where a name could lose its
  underscores or become a link.
- It is a label, shown and never used to find or recognise a Mac. No sentence puts an `'s` after it.

**How the front door knows.** Its job hands it this boot's session as well (`--boot`). At a failed connection, and never
otherwise, it reads `start` with its own record reader and takes the code only when the record's boot is that one. With no
`--boot` it answers as today. The path comes from `main.go`, which has the data root and the recipe.

**What the network learns.** `/health` asks for no credential, and the app's question about it goes through the page, where the
front door reads none, so the header must stand there too. Anyone on the household's network can then learn that a heavy
program is open on the Mac, not which (GW8). 503 alone would not do for the app: the engine itself answers `/health` with 503
while it loads.

`docs/api.md` gains the 503, and `mac` in `whoami`. A program that reads only the status is served as before: 502 and 503 both
mean "not now".

## 7. The check, the commands, updates and the install

- **`common/auster-check`:** with `start` at `no-room` in this boot, the result is `no-room`: it wins over `down`, `failed`,
  `broken` and `door`, and over `open` **when the request with no credential got no answer at all.** Today an engine that goes in
  the middle of the check's question gives `open`, and a notification that anyone on the network may use the server, which is
  false. A server that *answers* such a request stays `open`, whatever `start` says. So `probe()` says whether that request got
  an answer (today both print `open`), and `start`, which is read once and after the probe, decides. It counts in `failures` and
  is told at the second run, even while the build's speed is 0. What changes: `probe()`, `start_read`, the two patterns of
  `state_read`, the result after the probe, the notify block, and the header's list of results. A program of an earlier version
  reads such a record as absent, which is what a rollback needs.
- **`common/auster`:** `au_start_read` takes the word and keeps the record's boot (`AU_ST_BOOT`), and `au_probe_read` takes the
  word; `au_start_words` (while not stopped, as for `not-home`) and `au_probe_words` get the sentence.
- **`au_server_check`** stops at once at a `no-room` written since the run's start, with a fourth result, `no-room`: waiting out
  the 180 s would tell nobody more. Each of its six callers (one in `common/auster`, five in `common/driver.sh`) says the
  sentence in place of "did not answer its check within 180 s", and exits as it does for `unanswered`.
- **`docs/report-fields.tsv`:** `no-room` in the fields `probe` and `start`.
- **An update and a change of setting** (`common/driver.sh`). With a `start` at `no-room` in this boot and the engine's job
  loaded, the run's question says so: "Another program on this Mac, such as a game, is using the memory Auster needs. Close it
  before you say yes: until then the server cannot be checked." A yes goes on. *(As built, 2026-12-16. The plan had such a run
  refused; but on a Mac where the rule turned out wrong, the update that puts it right would have been refused too, for GW11's
  own reason.)* A check that then meets `no-room`, from before or from a game opened during the run: `au_programs_failed` and
  `au_switch_check` say the sentence first, not that the fault is the new programs', then that `auster restart` checks them once
  that program is closed, and that `auster rollback` goes back if no other program is open. The exit stays 4, and
  `jobs/previous/` stays.
- **`auster rollback` is never refused for `no-room`** (`common/auster`, `au_cmd_rollback`). It is the way back from this very
  change, on a Mac where the rule turned out wrong. Its check says the sentence.
- **The install** tests its first build with no engine job. With a game open that test fails as it does today, after the
  download, and a second paste goes on from the files. Left as it is.

## 8. The measurements

| | What | Needs | State |
|---|---|---|---|
| GM1 | The figure with the engine on and off; what one look costs; how fast the memory comes back; how soon it answers again | The household engine stopped for a minute | **Made 2026-12-15:** 48,123 MiB with it, 2,081 without, so the engine holds about 46,040 where the sum says 45,136. Ten looks in 0.166 s. The process gone, and the figure down, 0.7 s after `auster stop`. `/health` 200 at 2.9 s, the model's file still in memory |
| GM2 | The figure over ordinary use, every 10 s, with and without the engine | A recorder of numbers alone | **Made 2026-12-15 and the night after, some fourteen hours.** With the engine: 47,644 to 49,360 in the afternoon, 50,700 to 50,900 at the median in the evening and at night, and 52,062 at the most with no game, 1,022 under L. Without it: 2,081 to 5,500 in ordinary use, 6,026 for moments, and 10,900 to 12,076 twice for minutes, by programs not noted. A game: 10,435 the first time, 12,400 to 15,800 later. **Nothing but a game passed a line with the engine on, so the line stays.** On 2026-12-17 Apple's simulator did, seven times in a day of building the app ([`phase-4.md`](../phase-4.md), "The engine steps aside"); the engine stepped aside and came back as planned |
| GM3 | The built job under launchd, by a name of its own, on a test data root, with order 2 at a small context, and a small program that sets GPU memory aside in steps. Twice, once for each term of the line (`gpu-mib` above and below N + 5,120). The steps: up to the line; a little over it; more than 1,024 over in one step, timed; back. A streamed question runs through a test front door meanwhile: the cut, the 503 and its header, the question kept in the page, and the return. Order 2's own excess over its sum: at 2,048 or more it would start and step aside for ever | By tool, with the household engine stopped. **The whole never passes 48 GiB,** so nothing on the Mac can run out; order 1 cannot be used, since its line alone is above that | **Made 2026-12-16** ([`phase-4.md`](../phase-4.md), "The engine steps aside"), the line at L; the one at N + 5,120 was not tried, since ordinary programs held 4,550 to 5,103 that morning and such a Mac's engine starts at 3,072 or less (section 14). Under the line the engine stayed. Over it, with a question being answered, it was gone in 1.3 to 3.3 s (with five seconds to end, 1.2 to 6.4), the device got the 503 and its header, and 62 to 66 s after the memory was given back it answered again by itself. Order 2 held less than its sum, not more |
| GM4 | Whether the engine still goes within a second or two when it is broken, and its words reach `logs/engine.log` | Only if it happens: breaking it on purpose is what preceded the freeze | Open |
| GM5 | The real thing: a game opened while the engine answers a question, then closed. The Mac stays usable | **The owner, at the Mac, with their work saved,** ten minutes: open the game, look at the phone, close the game. A tool asks the questions and keeps the times. Their yes on the day | **Made 2026-12-19** ([`phase-4.md`](../phase-4.md), "GM5"), the owner at the development Mac: the engine gone 13 s after the game started, the game smooth (owner), the iPad told why, and the engine back by itself 5 min after the game closed, since ordinary programs there sit at the room it starts in (section 14). **A first half made 2026-12-15** with a temporary guard in the watcher's place: 51,178 MiB as the game started, over L nine seconds later, 58,290 at the most, the engine gone 4 s after L was passed, and the Mac usable throughout. The game then held the whole at 12,400 to 13,400 for 26 minutes. Closed, it left 5,200 at once, and the engine answered again about 70 s later with nobody typing anything. A second game that night went the same way |
| GM6 | The engine's store of earlier conversations, which it keeps in ordinary memory (`--cache-ram`, 8,192 MiB by its own default, and not in C3's sum): what it takes, whether a limit holds, and what going back to a conversation costs with it and without. Order 2 with its part at 4 x 8,192, as on the 32 GB Mac; twelve made-up conversations of 5,500 tokens | By tool (`gm6.sh`), with the household engine stopped for some ten minutes in all | **Made 2026-12-16** ([`phase-4.md`](../phase-4.md), "The engine's store of earlier conversations"). At the default it held 7,765 MiB and the engine had grown by 8 to 9 GB. The limit holds. With 2,048 and no copies of open conversations, going back to one in the store reads 1 token in 0.03 s; without it, 5,340 in 6.2 s. **The same evening, for GW13,** what it holds of the GPU's memory: 19,721 MiB after fourteen questions, twice, where the sum says 19,988. No photo was asked |

## 9. What is left out, and why

- **Sleeping when idle** (`--sleep-idle-seconds`, which the engine has): it would free the memory every evening, but the
  first question then waits for the load, it does not help when a question comes during the game, and the engine ends itself
  when the load fails. After v0.2.0, if the memory is missed in ordinary use.
- **A smaller model while the Mac is busy:** a real idea for later; it needs a second model on disk and its own measurements.
- **A question before stepping aside:** a full-screen game hides it, and there are seconds to act in.
- **The front door or the check restarting the engine:** the first would give the program that faces the network a way to run
  commands; the second acts every four hours.
- **The install refusing while a game is open.** Rare, and a second paste goes on.
- **An update's own test beside a game.** A build whose test fails because a game was opened during it is kept as failed, as
  today, and `auster update --retry` tries it again. Two engines side by side fit only where C3 says both do, and there too
  the watcher may step aside: the update then ends with exit 4 and the sentence.
- **`auster open`'s alert** says, as today, that the server is not answering.
- **Memory outside the GPU:** macOS moves idle programs' memory to disk by itself; what froze on 2026-12-15 was the GPU.

One line goes to `SPEC.md`'s "After v0.2.0": sleeping when idle, and a smaller model when busy.

## 10. Build order

1. `common/auster-engine`: the figure, the rule, the wait, the watcher. With it, in the same commit, the `ioreg` stub in
   `tests/stubs/` (section 11), without which every test that runs the job reads the Mac it runs on. T264, T265. Then GM3.
2. `common/auster-check`, `common/auster`, `common/driver.sh`, `docs/report-fields.tsv`: T266.
3. The front door: `common/auster-door` (`--boot`, `--mac`, and `scutil`'s stub), `door/main.go`, `door/engine.go`,
   `door/routes.go`, then `tools/build-frontdoor`, since `tests/run.sh` refuses to run while `common/frontdoor` is not built from
   `door/`'s sources: T267. `docs/api.md`.
4. The phone app's state, the name and the words: `phone/test`, `--look`.
5. Documents: `SPEC.md`, `CHANGELOG.md`, `v0.1.md` (B4's steps, B5's "There is no `busy`", BD19, D3.5's sentences),
   `front-door.md` section 9, `phone-app.md` section 5, `docs/phase-4.md` (GM1 to GM3), `docs/release.md` (below), and the guide's
   Help page (item 5): "Auster stopped while a game was open".
6. The development Mac's temporary guard removed (`CLAUDE.md`, "Places outside the repo") as the build is installed there, or
   it acts before this build does. Then GM5.

## 11. Tests

Each mutant is applied to the source and seen red.

| | What | Mutants |
|---|---|---|
| T264 | The start. Room, and the engine is started with today's arguments. No room at three looks: `start` says `no-room`, nothing is started, and the wait is `sleep 60`. High at the first look alone: no `no-room`. After `no-room`, one look with room is not enough and two in a row are, and between them the record is not written again. A look that fails during the wait is no room. The edges: 6,022 starts and 6,023 does not with the development Mac's numbers; 5,067 and 5,068 with order 2 on a Mac of 32 GB; 3,072 and 3,073 with L = N + 1,024. A figure that cannot be had at the start, and a `builds/mac` that does not read, start as today; after the first, figures over the line still step aside | (a) no room taken for room; (b) one look with room enough; (c) the 3,072 left out; (d) an unreadable figure at the start taken for no room; (e) a failed look in the wait starts the engine; (f) one look enough for no room; (g) `no-room` written at a look with room; (h) no line when the first figure failed; (i) it waits for ever; (j) every build allowed what order 1 takes over its sum; (k) no way left between starting and stepping aside |
| T265 | The watcher, against stand-ins for the engine. Figures over the line, one after the other: `+500, low` nothing; `+1, +1` steps aside; `+1,024, low` nothing; `+1,025, low` steps aside. With L = N + 1,024: N + 5,120 at five looks nothing, N + 5,121 at two steps aside. Stepping aside is SIGTERM to the engine and nothing else, with `start` at `no-room` by then; an engine that ignores it is killed. Each of the engine's two phrases for a break, with the figure low and 20,000 bytes of log after it; the same words from before this start, nothing; after the log is cut short, still found. The watcher's own wait is `sleep 1`, read as T76 reads `sleep 60`. The watcher is gone once the engine is | (a) one look enough near the line; (b) the log's older lines read; (c) no SIGKILL; (d) the watcher left behind; (e) a second look asked for however far over; (f) the line is L alone; (g) a look every 2 s; (h) `start` written after the signal; (i) five seconds given to end |
| T266 | The check: `no-room` is not `down`; an engine that goes in the middle of the check's question is `no-room` and no notification says `open`; a server that answers with no credential is `open` even with `start` at `no-room`; nothing told at one run, one notification at the second and none after, with a speed of 0 as well. `status`, `start` and `restart` say the sentence, `start` in under ten seconds; `status` of a stopped server does not. An update and a change of setting met by `no-room` say so in their question: a no changes nothing, a yes goes on and ends with the sentence and exit 4, not laying it on the new programs; with the engine's job not loaded the question says nothing of it. `auster rollback` goes back with `start` at `no-room`. `auster report` takes `no-room` | (a) told at the first run; (b) told at every run; (c) the code not taken by `au_start_read`; (d) not taken by the check's `start_read`; (e) `no-room` believed over an answer without a credential; (f) `no-room` not believed for twelve seconds; (g) the question says nothing of it; (h) another boot's believed; (i) `status` says it of a stopped server; (j) the fault laid on the new programs |
| T267 | The front door: `no-room` of this boot gives 503, the header and its words for `/health`, a question and `/props`; another code, another boot, no `--boot`, no record, a link in its place and a record of 5 KiB give 502 as today, without the header; nothing is read while the engine answers. One case's record is one that the job wrote. `whoami` has the Mac's name, one with a curly apostrophe, an accent and a space included, and none for a name of 41 characters or with a line break; the name is in no header and no 503. `common/auster-door` hands over both | (a) another boot's record believed; (b) the record read in place of asking the engine; (c) no header; (d) the rule for names not applied; T181 (f) `--boot` not handed over, (g) `--mac` not |
| T268 | The store's limit (GW12): 7,628 on the development Mac, 2,048 on the 32 GB Mac, either side of both bounds, rounded down to a MiB, more with fewer people, and 2,048 with a `builds/mac` that does not read. T70 and T248 hold the two options in the engine's list | (a) the option not passed; (b) the rest of the Mac left out; (c) the engine's memory outside the GPU left out; (d) no least; (e) no most; (f) an unreadable `builds/mac` gives the most; T70 (i) the copies left on |
| T70, T76, T77, T103 | Green as they are, with the stub: the engine's arguments, the other faults' wait, the probe's other results, the Mac kept awake | |
| `phone/test` | `/health` 503 with the header, and the page itself refused so: the screen and the line say busy, by name; the name after a cold start with the page refused; none after pairing with another Mac; plain 503 and 502 still say starting; back by itself | the header not read; the name not kept; the old Mac's name kept |

**The `ioreg` stub** takes a file of figures, one for each call, and says 2,081 MiB when it is empty or absent, so that a test
gives exact sequences whatever the machine's load, and no other test reads the Mac it runs on. It prints `ioreg`'s real form,
the second mention of the name included: a reader that fits only a stub would turn the feature off on every Mac, and nobody
would see it. The stub engine gains a switch to ignore SIGTERM.

The engine's words for a break are text of the pinned engine. `docs/release.md`'s list for a new engine gains one line: look
for both in the new one (`strings` on its Metal library), since no test with stand-ins can notice them change.

## 12. Exit criteria, and going back

1. T264 to T268 and the app's tests green, every mutant seen red, the whole suite green.
2. GM2 and GM3 recorded, GM3 with the engine back by itself in three minutes or less.
3. GM5: the game opens and the Mac stays usable, the phone says why, and the assistant is back with nobody typing anything. **Met on the
   development Mac 2026-12-19**, back 5 min after the game closed; on the second Mac once a game is there (section 14).
4. The words read by someone who did not write them. **Done 2026-12-16** (section 15); read again if the build changes them.

**Going back:** the change is in programs that an update replaces and `auster rollback` puts back, whatever `start` says. It
leaves no file of its own behind. An older check reads `no-room` as an absent record.

## 13. Decisions

| | Question | Taken | Why |
|---|---|---|---|
| GW1 | Restart after a break, or step aside before it | Step aside, with the break itself as the second sign | Section 2: the break came minutes before a frozen Mac |
| GW2 | Which program wins | The other one, always | The engine cannot make it yield |
| GW3 | Who acts | The engine's own job | It already owns the engine's life; the check stays a reader (D2.2) |
| GW4 | Which figure | All programs' "Alloc" | "In use" looks free while an idle engine's memory is moved out |
| GW5 | The line | The limit, or the build's need and 5,120, whichever is higher | A Mac whose build just fits must still start |
| GW6 | A notification when it steps aside | None; one after two checks | The person at the Mac chose the program |
| GW7 | The status code | 503 with a type and a header | 502 stays "cannot say why"; the app sees no body |
| GW8 | `/health` says "busy" to a device with no credential | Yes | The app asks it through the page, where the front door reads no credential. It already says that the engine is away |
| GW9 | A quiet level, measured at each start, in the rule | **Cut 2026-12-16** | The boot's first start is at login, so it was nearly always its own lower bound; on the development Mac it changed nothing |
| GW10 | What the Mac is called | The name its household gave it, in the app's two new places; its other sentences follow when a second Mac answers | Owner, 2026-12-15 |
| GW11 | Whether a rollback waits for room | Never | It is the way back from this change |
| GW12 | The engine's store of earlier conversations | Limited by the Mac's memory: what it has beside the build and C3's 12 GiB for the rest of the Mac, from 2,048 to 8,192 MiB; and the engine's own copies of the conversations it has open turned off | Owner, 2026-12-16, asked whether to limit it on smaller Macs: "Yes, limit it". On the 32 GB Mac a full store would have left about 4,150 MiB for everything else. 2,048 is the least that still works: the engine stores the conversation it leaves before it takes the other one out, so both must fit, and with 1,536, or with the copies on, nothing was found again (GM6) |
| GW13 | The room a start asks for | A fiftieth of the build's sum and 1,024, in place of 2,048 for every build | 2026-12-16: the second Mac's programs came within 55 MiB of the old number on an ordinary afternoon, with Auster not there yet. The 2,048 held 900 for an excess that only order 1 has. Nothing else moves: the line at which it steps aside is the same |

## 14. Not settled here

- **The second Mac, of 32 GB** (`SPEC.md`, item 4). Its limit, and what its other programs hold by day and in the evening, are
  read before it is installed on 2026-12-18. If an ordinary evening there passes section 4's numbers, they are chosen again for
  such a Mac, or it serves a build that needs less, before anything is installed.
  **First reading, 2026-12-16 in the afternoon:** macOS 27.3, an M6, L 25,559, and 2,703 held by its programs (which were open is not
  recorded). By `capability.js` with these figures it gets order 2 with photos, 8,192 a person for four.
  **That afternoon, 14:37 to 17:40, a look every ten seconds, 1,088 in all:** 3,468 at the most, at the end, with the Mac in use.
  The rule of that day started the engine at 3,523 or less, so it was changed (GW13): 4,148 now, and it steps aside when the
  others pass about 5,571.
  **The evening of the same day, to 20:34, 1,041 looks more:** 3,925 at the most, at 20:33, and 764 of them over 3,523, so the
  older rule would have kept the engine waiting for about three quarters of it. **It is installed as planned,** with 223 to spare for a start
  and 1,646 before a running engine steps aside. 223 is little: a busier evening than this one can make a start wait, so the same
  reading is taken there again in the first days of use, with the engine's own words in `auster status` beside it.
  **What the Mac was doing** (owner, the same evening): "that included me installing and testing the 1launcher app but not launching a
  game". So it may be more than an ordinary evening holds, how much more was not read, and it says nothing about a game.
  **A game there is not measured.** GM5's first half was made on the development Mac, whose whole passed L by about 5,200 for a few
  seconds before the engine was gone. The same on this Mac would be some 30,800 MiB in a Mac of 32 GB. No game is
  on it yet (owner, 2026-12-16: "none currently but i can install some later for testing"), so GM5 was made on the development Mac
  (2026-12-19) and is made here as the first game is opened, with work saved, **before v0.2.0**: other households with a 32 GB Mac
  will open games. If that Mac does not stay usable, the line at which the engine steps aside is chosen again for such Macs, or
  the release says to stop Auster before a game there.
  **A sign that they may not do (2026-12-16):** on the development Mac, with no game open and the engine off, ordinary
  programs held 4,543 to 5,189 over half an hour, where on 2026-12-15 they had held as little as 2,081. A Mac with no room to spare
  by the sum starts its engine at 3,072 or less: at such a time it would not have started at all, and every device would
  have read "busy" with nothing to close.
- **What a 32 GB Mac does once its engine's store of earlier conversations is full** (GW12, GM6): by the sum about 10,300 MiB are
  left for macOS and every other program, or about 8,400 if the engine takes there what it took at the most on the development
  Mac. Read on the second Mac after its first days of use.
- Other games and programs: one that takes its memory within the second between two looks can break the engine first. The
  engine's own words for a break are the net.
- A Mac whose build breaks at every question, at a figure under the line, would start and step aside for as long as people ask.
  Today such a Mac stays broken until someone restarts the engine.
- An `ioreg` that never returns, in a Mac whose graphics chip is locked up: the engine's job would wait for it. Not seen. The
  check every four hours (`broken`) is the net for a watcher that hangs or dies.
- A second recipe with a job of its own would count the first one's engine as another program. Not in v0.2.0.
- Whether the freeze of 2026-12-15 needed the engine at all.

## 15. Review corrections

### First pass, 2026-12-15

A builder's simulation on Opus built sections 4 and 5 in a scratch copy with drafts of T264 and T265, and read the rest
against the code. Its findings were read against the code again before they were folded in: the quiet level's two missing
bounds (cut since: GW9), the 180 s the server check waits out, an update that blamed its own programs, the check's false
`open`, a header for the app, the readers not named, a start that can count the engine that is going, and a stand-in for `ioreg`.

### Second pass (triple-check 2026-12-16)

Four lenses on Fable, at `b55b370`; each finding read against the code before it was folded in.

| Found | Now in |
|---|---|
| **`auster rollback` was refused at `no-room`,** the state it may be needed to leave | Section 7, GW11, T266 |
| **No test held the line's second term:** a program with L alone passed them all, and a Mac whose build just fits would have stepped aside for ever | T265 and its (f) |
| **One failed look during the wait started the engine beside the game** | Section 4, T264 (e) |
| The quiet level changed nothing where there is room, and did not help where there is not | Cut: section 4, GW9 |
| A Mac whose build just fits is not protected by the figure, and the 32 GB Mac had no row | Section 4, section 14 |
| A start after a game blamed a program already closed | Section 5, step 3; T264 (g) |
| "When that program is closed" was untrue for one to three minutes | Section 6 |
| A Mac's name had no rule, could be read as Markdown, and was not there at a cold start | Section 6, T267 (d), `phone/test` |
| The front door had no way to know this boot | Section 6, T181 (f) |
| The server check's callers, `probe()`'s two kinds of `open`, the files of the front door's step | Sections 7 and 10 |
| GM3 could not run with order 1 under its own bound, nor show what launchd does | Section 8 |
| The stand-in for `ioreg` must give a sequence and the real form; nothing held the one-second look | Section 11, T265 (g) |
| Not needed for v0.2.0: the figure for an update's candidate, `paused` for two engines side by side, `auster open`'s sentence, the name in the 503 | Section 9; cut from 5, 6 and 7 |

**The fold, read and run the same day** by a fifth reader (Fable, at `7af0e6e`): a first look that fails left the engine beside a
game with no watcher of the sum (section 4, T264 (h)); the rest was wording.

Not taken: ending the job's exit after 30 minutes (it is what ends a wait whose figure never comes back).

## Appendix A. The job's new code

A start for the builder, not a contract: sections 4 and 5 are. It ran on 2026-12-16 as it stands here, under bash 3.2 with
stand-ins: twenty cases of T264 and sixteen of T265, all as specified. `read_serving` keeps `weights=${F[7]} buffers=${F[8]} cache=${F[10]}`, and `mac_read` keeps
`MAC_GPU`.

```bash
ROOM_SECS=60 ROOM_LOOKS=30 ROOM_MIN=3072 LINE_OVER=5120 LINE_FAR=1024 WATCH_SECS=1

gpu_held() { # -> HELD, MiB, and 0; 1 when it cannot be had
  local o
  HELD=
  o=$(ioreg -r -d 1 -w 0 -c IOAccelerator 2>/dev/null | awk '
    /^\+-o / { chips++ }
    /"PerformanceStatistics" = [{]/ && match($0, /"Alloc system memory"=[0-9]+/) { n++; v = substr($0, RSTART + 22, RLENGTH - 22) }
    END { if (chips == 1 && n == 1) print v }')
  [[ $o =~ $RE_SIZE ]] || return 1
  HELD=$((o / 1048576))
}
was_no_room() { # -> 0 when the last start of this boot was no-room
  [ -n "$BOOT" ] && [ -f "$B/start" ] && [ ! -L "$B/start" ] && [ "$(size "$B/start")" -le 1024 ] &&
    [ "$(head -n 4 "$B/start")" = "auster-record 1"$'\n'"code${T}no-room"$'\n'"address$T-"$'\n'"boot$T$BOOT" ]
}
room_rule() { # -> ROOM and LINE, then HELD, and 0; 1 when there is nothing to wait by
  local need
  mac_read || return 1
  need=$((weights + buffers + (cache * people * context + 1048575) / 1048576))
  ROOM=$((MAC_GPU - need - 2048)) LINE=$MAC_GPU
  [ "$ROOM" -ge "$ROOM_MIN" ] || ROOM=$ROOM_MIN
  [ "$LINE" -ge $((need + LINE_OVER)) ] || LINE=$((need + LINE_OVER))
  gpu_held   # without it there is no wait, and the watcher has its line all the same
}
wait_for_room() {
  local in=0 want=1 looks=0 said=
  was_no_room && want=2
  while [ "$HELD" -gt "$ROOM" ] && [ "$looks" -lt 2 ]; do looks=$((looks + 1)); sleep 1; gpu_held || HELD=$((ROOM + 1)); done
  looks=0
  while :; do
    if [ "$HELD" -le "$ROOM" ]; then in=$((in + 1)); else in=0 want=2; fi
    [ "$in" -lt "$want" ] || return 0
    if [ "$in" = 0 ] && [ "$said" != none ]; then
      start_record no-room -
      say "no-room: other programs hold $HELD MiB of GPU memory, and the engine starts at $ROOM MiB or less. It looks again every $ROOM_SECS s."
      said=none
    elif [ "$in" != 0 ] && [ -z "$said" ]; then
      say "there is room again: the engine starts if there still is in $ROOM_SECS s."
      said=room
    fi
    looks=$((looks + 1))
    if [ "$looks" -gt "$ROOM_LOOKS" ]; then say "no-room: still none, so it exits, and launchd starts it again."; exit 1; fi
    sleep "$ROOM_SECS"
    gpu_held || HELD=$((ROOM + 1))   # a look that fails is no room
  done
}
watch_engine() { # LOG-SIZE, taken before the engine starts
  local from=$1 seen=$1 f="$DATA/logs/engine.log" over=0 born s i why
  born=$(ps -p $$ -o lstart= 2>/dev/null)
  while sleep "$WATCH_SECS" && kill -0 $$ 2>/dev/null; do
    why=
    if [ -n "$LINE" ] && gpu_held && [ "$HELD" -gt "$LINE" ]; then
      over=$((over + 1))
      [ "$HELD" -le $((LINE + LINE_FAR)) ] || over=2
    else
      over=0
    fi
    [ "$over" -lt 2 ] || why="all programs hold $HELD MiB of GPU memory, over the line of $LINE MiB"
    s=$(size "$f"); s=${s:-0}
    [ "$s" -ge "$seen" ] || from=0 seen=0   # cut short by the check
    if [ "$s" -gt "$seen" ]; then           # what is new, and 64 bytes before it
      [ $((seen - 64)) -le "$from" ] || from=$((seen - 64))
      if tail -c +$((from + 1)) "$f" | grep -aqE 'command buffer [0-9]+ failed with status|backend is in error state'; then
        why="the GPU failed the engine, which does not recover"
      fi
      seen=$s
    fi
    [ -n "$why" ] || continue
    [ "$(ps -p $$ -o lstart= 2>/dev/null)" = "$born" ] || return 0
    start_record no-room -
    say "no-room: $why, so the engine steps aside."
    kill -TERM $$ 2>/dev/null
    for ((i = 0; i < 10; i++)); do sleep 0.5; kill -0 $$ 2>/dev/null || return 0; done
    kill -KILL $$ 2>/dev/null
    return 0
  done
}

# between steps 3 and 4:
LINE=
if room_rule; then wait_for_room; fi
# directly before the exec:
log0=$(size "$DATA/logs/engine.log"); watch_engine "${log0:-0}" &
```

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-15 | 1 | A builder's simulation, with T264, T265 and their mutants run | One agent in a scratch copy; its findings read against the code before the fold | Opus 5.5 | `9908bbc` and the chat page's change | Two faults in the rule and nine corrections, folded in |
| 2026-12-16 | 2 | The rule and the job; how it fits the rest; the words, privacy and the app; the tests | Four agents; findings read against the code before the fold | Fable 5.2 | `b55b370` | Build-ready with fixes, by each of the four; folded in |
| 2026-12-16 | 3 | The fold alone, with appendix A run | One agent | Fable 5.2 | `7af0e6e` | Build-ready with fixes; folded in |

Key paths: `common/auster-engine`, `common/auster-check`, `common/auster`, `common/auster-door`, `common/driver.sh`,
`door/engine.go`, `door/main.go`, `door/routes.go`, `phone/Auster/Chat.swift`, `phone/Auster/Model.swift`, `docs/api.md`,
`docs/report-fields.tsv`.
