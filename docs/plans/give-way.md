# The model gives its memory back

> **Status: planned 2026-12-15, its check begun and not finished: nothing is built from it before then.** The first pass, a
> builder's simulation that built and ran sections 4 and 5 in a scratch copy, is folded in (section 15); the review of the
> whole is still to come. It is `SPEC.md`'s item 2c, on the way to v0.2.0. Owner, 2026-12-15, asked whether Auster should restart its own engine after a game had broken it:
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
order of the build as well. **What warned of it:** the figure of section 4, which a game takes over the line within about 20 s
(GM2), so some seven minutes before the lockup; and the engine's first error, two minutes before it. macOS's own memory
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
| The server check after a start or an update asks until 180 s have passed, whatever code `start` holds | `common/auster`, `au_server_check` | It stops at once at `no-room`, and at no other code |
| The check, every four hours: HTTP 500 with `/health` 200 is `broken` and a notification names `auster restart`; no engine is `down`, told at the second run | `common/auster-check` | `no-room` is neither. `broken` stays, as the net under this plan |
| The install's sum (C3) counts Auster's own builds alone, and the largest context that fits is chosen (C4) | `common/capability-lib.js` | **So on many Macs the sum already sits close to the limit,** and a plain "is there room?" would keep the engine from ever starting there. Section 4's rule is measured against the Mac's own quiet level |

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

In MiB, rounded down:

- **L**, the limit: `gpu-mib`.
- **N**, the build's need: C2's sum on the GPU.
- **quiet**, the lowest figure seen at a start of the job in this boot, with no engine of Auster's running:
  `builds/<recipe>/quiet`. At the first start of a boot it is the figure of that moment. **It counts as at least 2,048 and
  at most 4,096.** Without the upper bound, a Mac that comes back from a freeze with the game reopened takes the game for
  its quiet level, starts the engine beside it, and sets the line where nothing reaches it. Without the lower one, a Mac
  whose build just fits keeps the engine out all evening because the morning was quieter. Both were seen when this was run.
- **Room to start:** figure ≤ the larger of `L − N − 2048` and `quiet + 1024`.
- **Step aside:** figure > the larger of `L` and `N + quiet + 3072`, at two looks in a row a second apart, or at one look when
  it is more than 1,024 over that.

What that gives, with an engine that takes 900 more than its sum (GM1), in MiB held by other programs:

| Mac | Quiet level | Starts at or under | Steps aside over |
|---|---|---|---|
| The development Mac (L 53,084, N 45,136) | 800 to 4,000 | 5,900 | 7,048 |
| One whose build just fits (L = N + 1,024) | 800 or 2,000 | 3,072 | 4,220 |
| The same | 4,000 | 5,024 | 6,172 |

The game of 2026-12-15 took other programs to 10,435 (GM2): over the first Mac's line, and over its line for a start, so the
engine goes and stays away until it is closed. **It can climb far faster than the first measurement showed:** that evening, beside the engine, the whole went from 53,498 to
56,849 in one second and to 58,290 in the next, 5,200 over L, before a guard with the rule of two looks, 2 s apart, had ended
the engine, four seconds after the line was passed (GM5). So the watcher looks **every second**, and **one look is enough when
the figure is more than 1,024 over the line**; two are asked for only nearer to it. An excess of the same size stood for
minutes that afternoon and nothing failed until a question came, so the line itself stays at L.

On the second kind of Mac the line lies 2,848 to 6,144 above L, so the engine can break before the sum says so. There the
break itself is the sign (section 5).

**When the figure cannot be had** (no `ioreg`, not exactly one accelerator, no such number, `builds/mac` unreadable), there
is no rule and no watcher of the sum: the job does what it does today.

## 5. What the engine's job does

Appendix A has the code as it was built and run.

**At a start,** a new step between today's 3 and 4, so that the files are checked after any wait. `read_serving` and
`mac_read` check the numbers it needs and keep none of them today; they keep them now.

1. The figure is taken. `quiet` is written if this boot has none, or a higher one.
2. No room is believed only at the third look, a second apart: a restart (`kickstart -k`) can still count the engine that
   is going.
3. If the last `start` of this boot is `no-room`, or there is no room now: `start` says `no-room`, with `-` for its address,
   the log says it once with the two numbers, and the job looks again every 60 s until there has been room at **two looks in
   a row**. After 30 minutes of waiting it exits, so that launchd starts it on the programs of the day.
4. Then the steps go on as today, and step 6 writes `starting`.

So after a game is closed the assistant is back in one to three minutes, and a game still loading does not draw the engine
back in between. The worst case, a program whose need swings across the line, costs one load of the model about every two
minutes, with the Mac usable throughout.

**While it runs,** a watcher, a loop in the same file, started directly before the `exec` (two faults can still end the job
after `caffeinate` is started):

1. Every second it takes the figure. Over the line twice in a row, or once by more than 1,024: it steps aside.
2. At each look it also reads what `logs/engine.log` gained since the last one, with 64 bytes before it, from this start on,
   and from the file's beginning when the check has cut it short. It looks for the engine's own words for a break, `command
   buffer <n> failed with status` and `backend is in error state`, which came in the same millisecond on 2026-12-15. Found:
   it steps aside, whatever the figure says.
3. It does nothing while `builds/paused` names a live run of Auster: an update keeps its own sums (C5). Today an update
   takes `paused` only when it tests in turn; it takes it for a test side by side as well, since two engines that each go
   over their sum could pass the line.
4. Stepping aside: `start` gets `no-room`, a line goes to the log with the reason, the engine gets SIGTERM, and SIGKILL if it
   is still there 5 s later. launchd starts the job again, which waits as above.

Stopping the engine frees its memory in 0.7 s, and a start that finds the model's file still in memory answers in 2.9 s
(GM1). An answer being written is cut off; the question is kept in the conversation and can be asked again.

The watcher ends with the engine: its loop asks at each look whether that process lives (seen when run; that launchd would
end it too is in its manual and was not tried). It signals only the process it was started by, whose start time it compares
first, so that a number used again is not taken for it.

## 6. What people are told

| Where | Today | With this plan |
|---|---|---|
| The front door, when the engine does not take the connection and `start` says `no-room` in this boot | 502, "The engine isn't answering. Try again soon." | 503, type `no_room`, with the header `Auster-Reason: no_room`: "Another program on the Mac, such as a game, is using the memory Auster needs. Auster comes back by itself when that program is closed." The chat page shows a refused question's message as it is (GM5 looks at it) |
| The phone app, opened then | "Auster is starting on your Mac." | Title "Your Mac is busy", text "Another program on it, such as a game, is using the memory Auster needs. Auster comes back by itself when that program is closed." It tries again by itself |
| The phone app, with the chat up | the line "Auster is starting on your Mac" | the line "Your Mac is busy with another program" |
| `auster status`, and `auster start` or `restart` that meets it | | "Another program on this Mac is using the memory the model needs, so the engine is waiting (no-room). It starts by itself, within about three minutes, once that program is closed." |
| A notification on the Mac | none, or `broken`'s | None when it steps aside: whoever is at the Mac chose the other program. One, once, when two runs of the check in a row find no server (it runs at login and every four hours): "Auster has been waiting for this Mac's memory. Close what you don't need, or restart the Mac, and it comes back by itself." |

The front door reads `start` with its own record reader, at each failed connection and never otherwise, and takes the code
only when the record's boot session is this one. It gets the file's path from `main.go`, which has the data root and the
recipe. No figure of the Mac's leaves it: a phone learns that the Mac is busy, not with what. `/health` asks for no
credential, so any device on the network can learn that much, as it can learn today that the engine is away (GW8).

The header is for the app, which never sees the body of a refused page. 503 alone would not do: the engine itself answers
`/health` with 503 while it loads.

**The Mac is called by the name its household gave it** (owner, 2026-12-15: "we should also refer to the devices by their given
names, a home may have 2 imacs for example"): "Kitchen iMac is busy", "Another program on Kitchen iMac, such as a game, …". That
is the name in its System Settings (`scutil --get ComputerName`), which nothing of Auster's reads today; the app knows only the
network's form of it, `<name>.local`. The door's job reads it at each start and the front door gives it in `whoami`, as `mac`, and in
the 503's words to a device with a good credential. `/health` keeps the words "the Mac", since it answers anyone. The app keeps the last name it was
given and says "your Mac" while it has none. It is a label, shown and never used to find or recognise a Mac, so it can be changed at any time.

`docs/api.md` gains the 503, and `mac` in `whoami`. A program that reads only the status is served as before: 502 and 503 both mean "not now".

## 7. The check, the commands, updates and the install

- **`common/auster-check`:** with no engine and `start` at `no-room` in this boot, the result is `no-room`, not `down`: it
  counts in `failures` and is told as above. **`start` is read again after the probe:** when the engine steps aside in the
  middle of the check's question, the check would say `open` today, and its notification that anyone on the network may use
  the server, which is false. So `no-room` of this boot wins over `down`, `failed` and `broken`, and over `open` when the
  request with no credential got no answer at all. A server that *answers* such a request stays `open`, whatever `start` says.
  Its readers are `start_read`, the two patterns of `state_read`, the default after the probe, and the notify block. A
  program of an earlier version reads such a record as absent, which is what a rollback needs.
- **`common/auster`:** `au_start_read` and `au_probe_read` take the new words; `au_start_words`, `au_probe_words` and
  `AU_CHECK_WHY` get the sentence, and so does `auster open`'s alert, which today says only that the server is not answering.
  `au_server_check` stops at once at a `no-room` written since the run's start: waiting out the 180 s would tell nobody more.
  It exits as it does for `not-home`.
- **`docs/report-fields.tsv`:** `no-room` in the fields `probe` and `start`. The field `probe` lacks `door` as well, a result
  the check has written since the front door: added with it.
- **`auster stop` is refused while another run of `auster` is at work,** nine seconds long when the temporary guard met it behind
  an `auster start` (2026-12-15). The watcher ends the engine itself and never goes through the command, so it has no such wait.
- **An update, a change of setting and a rollback** (`common/driver.sh`):
  - **Before anything is changed,** a `start` at `no-room` in this boot ends the run with the sentence: close the program and
    run it again. That is the ordinary case.
  - A game opened *during* the run: `au_programs_failed` and `au_switch_check` say the sentence, not that the fault is the new
    programs' and not `auster rollback`; `auster start` checks again once the game is closed. The exit stays 4, and
    `jobs/previous/` stays.
  - `au_candidate_test` (the update's test and the install's) takes the figure when a candidate has failed and is gone. With
    no room for it, the build is "not tested", and **nothing is written in `failed/`**, so that the next update offers it again.
- **The install** tests its first build with no engine job. With a game open that test fails as it does today, after the
  download, and a second paste goes on from the files. Left as it is (section 9).

## 8. The measurements

| | What | Needs | State |
|---|---|---|---|
| GM1 | The figure with the engine on and off; what one look costs; how fast the memory comes back; how soon it answers again | The household engine stopped for a minute | **Made 2026-12-15:** 48,123 MiB with it, 2,081 without, so the engine holds about 46,040 where the sum says 45,136. Ten looks in 0.166 s. The process gone, and the figure down, 0.7 s after `auster stop`. `/health` 200 at 2.9 s, the model's file still in memory |
| GM2 | The figure over a day of ordinary use, every 10 s, with and without the engine: how far other programs swing | A recorder of numbers alone | Running since 2026-12-15. **First afternoon:** 47,644 to 49,360 MiB with the engine, 2,081 to 4,114 without it and with no game, so ordinary use stayed some 1,800 under the line for a start and 2,900 under the one for stepping aside. **A game, with the engine stopped first:** from 3,513 to 10,435 in 30 s or so, up to 270 a second, then 9,400 to 10,000 for a quarter of an hour; 3,875 at the first look after it was closed. It passed 7,048 within about 20 s of its start. **The first evening, with no engine:** under 5,500 for over two hours, then
10,900 to 12,076 twice for minutes, by programs not noted: over both lines, so the engine would have stepped aside. Twice more
it was at 6,500 for moments: over the line for a start, which only delays it, and under the one for stepping aside. **If a longer record of ordinary use passes a line,** the line moves before the build |
| GM3 | The built job, with a limit in `builds/mac` of a test data root set low, and a small program that sets GPU memory aside in steps: stepping aside, the wait, coming back, and the times. The figure with order 2 as well, since only order 1's 900 over its sum is known, and a build that takes 2,048 or more over it would start and step aside for ever | By tool. **The whole never passes 48 GiB,** so nothing on the Mac can run out. Order 2 where its model file is: here, or the second Mac at item 4's session | At the build |
| GM4 | Whether the engine still goes within 5 s when it is broken | Only as part of GM5: breaking it on purpose is what preceded the freeze | With GM5 |
| GM5 | The real thing: the game of 2026-12-15 opened while the engine answers a question on a phone, then closed. The Mac stays usable; the phone's words; the engine back | **The owner, at the Mac, with their work saved,** ten minutes. Their yes on the day | Last, with item 4's session if it can be the same day. **A first half made 2026-12-15** with a temporary guard in the watcher's place, the owner opening the game: 51,178 MiB as it started, over L nine seconds later, 58,290 at the most, the engine gone 4 s after L was passed, and the Mac usable throughout. The game then held the whole at 12,400 to 13,400 for 26 minutes. Closed, it left 5,200 at once, and the engine answered again about 70 s later with nobody typing anything. No question was asked while it loaded. Left for the build: the phone's words, and a question being answered as the game opens |

## 9. What is left out, and why

- **Sleeping when idle** (`--sleep-idle-seconds`, which the engine has): it would free the memory every evening, but the
  first question then waits for the load, it does not help when a question comes during the game, and the engine ends itself
  when the load fails. After v0.2.0, if GM2 shows the memory is missed in ordinary use.
- **A smaller model while the Mac is busy:** a real idea for later; it needs a second model on disk and its own measurements.
- **A question before stepping aside:** a full-screen game hides it, and there are seconds to act in.
- **The front door or the check restarting the engine:** the first would give the program that faces the network a way to run
  commands; the second acts every four hours.
- **The install refusing while a game is open.** Rare, and a second paste goes on.
- **Memory outside the GPU:** macOS moves idle programs' memory to disk by itself; what froze on 2026-12-15 was the GPU.

One line goes to `SPEC.md`'s "After v0.2.0": sleeping when idle, and a smaller model when busy.

## 10. Build order

1. GM2 read. The line of section 4 kept or moved.
2. `common/auster-engine`: the figure, the rule, the wait, the watcher; an `ioreg` stub; T264, T265, from appendix A. Then GM3.
3. `common/auster-check`, `common/auster`, `common/driver.sh`, `docs/report-fields.tsv`: T266.
4. `door/engine.go`: T267; `docs/api.md`.
5. The phone app's state and words: `phone/test`, `--look`.
6. Documents: `SPEC.md`, `CHANGELOG.md`, `v0.1.md` (B4's steps, BD19, D3.5's sentences), `front-door.md` section 9,
   `phone-app.md` section 5, `docs/phase-4.md` (GM1 to GM3), and the guide's Help page (item 5): "Auster stopped while a game
   was open".
7. The development Mac's temporary guard removed (`CLAUDE.md`, "Places outside the repo"), or it acts before this build does.
   Then GM5.

## 11. Tests

Each mutant is applied to the source and seen red.

| | What | Mutants |
|---|---|---|
| T264 | The start, against an `ioreg` stub: room, and the engine is started with today's arguments; no room, and `start` says `no-room`, nothing is started, and the wait is `sleep 60`; after `no-room`, one look with room is not enough and two in a row are; a figure high at the first look alone is no `no-room`; a Mac whose build just fits starts at 3,000 after a morning at 800; a boot's first start with 30,000 held does not start; a new boot forgets the old `quiet`; a figure that cannot be had, and a `builds/mac` that does not read, start as today | (a) no room taken for room; (b) one look with room enough; (c) the quiet level left out of the rule; (d) an unreadable figure taken for no room; (e) `quiet` kept over a boot; (f) no upper bound for `quiet`; (g) one look enough for no room |
| T265 | The watcher, against stand-ins for the engine: a little over the line at one look, nothing; at two, or at one by more than 1,024, SIGTERM to the engine and nothing else, `start` at `no-room` first; an engine that ignores SIGTERM is killed; each of the engine's two phrases for a break, with the figure low and 20,000 bytes of log after it; the same words from before this start, nothing; after the log is cut short, still found; `builds/paused` live, nothing; the watcher gone once the engine is | (a) one look enough; (b) the log's older lines read; (c) no SIGKILL; (d) `paused` not asked; (e) the watcher left behind; (f) a second look asked for however far over |
| T266 | The check: `no-room` is not `down`; an engine that goes in the middle of the check's question is `no-room` and no notification says `open`; a server that answers with no credential is `open` even with `start` at `no-room`; nothing told at one run, one notification at the second and none after. `status`, `start`, `restart` and `open` say the sentence, `start` in under ten seconds. An update met by `no-room` before it begins changes nothing; one that meets it during keeps the build, names no rollback, and writes nothing in `failed/`. `auster report` takes `no-room` and `door` | (a) told at the first run; (b) told at every run; (c) the code not taken by `au_start_read`; (d) `failed/` written; (e) `start` not read again after the probe; (f) `no-room` believed over an answer without a credential; (g) the 180 s waited out |
| T267 | The front door: `no-room` of this boot gives 503, the header and its words for `/health`, a question and `/props`; another code, another boot, no record, a link in its place and a record of 5 KiB give 502 as today, without the header; nothing is read while the engine answers; `whoami` and a paired device's 503 have the Mac's name, one with an apostrophe, an accent and a space included, and `/health` does not | (a) another boot's record believed; (b) the record read in place of asking the engine; (c) no header; (d) the name given to a device with no credential |
| T70, T76, T77, T103 | Unchanged and green: the engine's arguments, the other faults' wait, the probe's other results, the Mac kept awake | |
| `phone/test` | `/health` 503 with the header, and the page itself refused so: the screen and the line say busy; plain 503 and 502 still say starting; back by itself | the header not read |

**The `ioreg` stub says 2,081 MiB unless a test tells it otherwise,** so that no test of the engine's job reads the Mac it
runs on.

The engine's words for a break are text of the pinned engine. `docs/release.md`'s list for a new engine gains one line: look
for both in the new one (`strings` on its Metal library), since no test with stand-ins can notice them change.

## 12. Exit criteria, and going back

1. T264 to T267 and the app's tests green, every mutant seen red, the whole suite green.
2. GM2 and GM3 recorded, GM3 with the engine back by itself in three minutes or less.
3. GM5: the game opens and the Mac stays usable, the phone says why, and the assistant is back with nobody typing anything.
4. The words read by someone who did not write them (the Fable check).

**Going back:** the change is in programs that an update replaces and `auster rollback` puts back. `builds/<recipe>/quiet`
is read by nothing older and harms nothing left behind. An older check reads `no-room` as an absent record.

## 13. Decisions

| | Question | Taken | Why |
|---|---|---|---|
| GW1 | Restart after a break, or step aside before it | Step aside, with the break itself as the second sign | Section 2: the break came minutes before a frozen Mac |
| GW2 | Which program wins | The other one, always | The engine cannot make it yield |
| GW3 | Who acts | The engine's own job | It already owns the engine's life; the check stays a reader (D2.2) |
| GW4 | Which figure | All programs' "Alloc" | "In use" looks free while an idle engine's memory is moved out |
| GW5 | The line | Against the limit and against the Mac's quiet level, whichever is higher | A Mac whose build just fits must still start |
| GW6 | A notification when it steps aside | None; one after two checks | The person at the Mac chose the program |
| GW7 | The status code | 503 with a type and a header | 502 stays "cannot say why"; the app sees no body |
| GW8 | `/health` says "busy" to a device with no credential | Yes | It already says that the engine is away; a paired phone whose page is gone needs the reason too |
| GW9 | Bounds for the quiet level | 2,048 and 4,096 | Section 4: a game taken for the quiet level, and a morning quieter than the evening |
| GW10 | What the Mac is called | The name its household gave it, in this plan's words; the app's other sentences follow when a second Mac answers | Owner, 2026-12-15 |

## 14. Not settled here

- Other games and programs: one that takes its memory faster than the one measured (GM2) can break the engine before two
  looks are over. The engine's own words for a break are the net.
- Macs with 16 to 48 GB: the rule's second term has been measured on none. One whose build breaks at every question, at a
  figure under the line, would start and step aside for as long as people ask. Today such a Mac stays broken until someone
  restarts the engine. The figure is taken on the second Mac at item 4's session.
- An `ioreg` that never returns, in a Mac whose graphics chip is locked up: the engine's job would wait for it. Not seen.
- Whether the freeze of 2026-12-15 needed the engine at all.

## 15. Review corrections (first pass, 2026-12-15)

A builder's simulation on Opus built sections 4 and 5 in a scratch copy with drafts of T264 and T265, and read the rest
against the code. Its two drafts pass with the rule as it now stands (70 checks) and fail with the rule as first written;
twelve mutants of twelve were seen red; the engine job's other tests stayed green (370 checks). Its findings were read against
the code again before they were folded in.

| Found | Now in |
|---|---|
| **The quiet level had no upper bound:** a Mac that starts with a game open took the game for quiet | Section 4, GW9, T264 |
| **It had no lower bound:** a Mac whose build just fits stayed without its assistant after a quiet morning | Section 4, GW9, T264 |
| The server check waits 180 s at every code; the plan said it stopped early | Sections 3 and 7, T266 |
| An update met by a game blamed its own programs and named `auster rollback`; a tested build could land in `failed/` | Section 7, T266 |
| The check could tell the household its server is open to everyone when the engine stepped aside mid-question | Section 7, T266 |
| `builds/paused` is taken only for a test in turn | Section 5 |
| The app sees no body, so it needs a header | Sections 3 and 6, GW7, T267 |
| Readers not named: `auster open`, `au_probe_words`, the report's fields | Section 7 |
| One look at a start can count the engine that is going; "the last 8 KiB" of the log can miss the words | Section 5, T264, T265 |
| The test stand-in must not read the real Mac | Section 11 |
| *After the pass, from GM5's first half:* a game climbs faster than two looks 2 s apart can follow | Sections 4 and 5, T265 |

## Appendix A. The job's new code, as it ran in the scratch copy

A start for the builder, not a contract: sections 4 and 5 are. `read_serving` keeps `weights=${F[7]} buffers=${F[8]}
cache=${F[10]}`, and `mac_read` keeps `MAC_GPU`. The second phrase for a break is added here and not run yet. The watcher below
still looks every 2 s and always twice, as it ran: section 5 has since changed both.

```bash
ROOM_SECS=60 ROOM_LOOKS=30 QUIET_LOW=2048 QUIET_HIGH=4096 WATCH_SECS=2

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
quiet_take() { # -> QUIET
  local f="$B/quiet" t="$B/.quiet.new.$$"
  QUIET=$HELD
  quiet_kept || { [ -n "$BOOT" ] && printf 'auster-record 1\t%s\t%s\n' "$BOOT" "$QUIET" > "$t" && mv -f "$t" "$f"; }
  [ "$QUIET" -ge "$QUIET_LOW" ] || QUIET=$QUIET_LOW
  [ "$QUIET" -le "$QUIET_HIGH" ] || QUIET=$QUIET_HIGH
}
quiet_kept() { # -> 0 and QUIET when the record is of this boot and no higher than HELD
  local f="$B/quiet" line
  if [ -f "$f" ] && [ ! -L "$f" ] && [ "$(size "$f")" -le 4096 ] && [ "$(wc -l < "$f" | tr -d ' ')" = 1 ] &&
     IFS= read -r line < "$f"; then
    split "$line"
    if [ "${#F[@]}" -eq 3 ] && [ "${F[0]}" = 'auster-record 1' ] && [ -n "$BOOT" ] && [ "${F[1]}" = "$BOOT" ] &&
       [[ ${F[2]} =~ $RE_NUM ]] && [ "${F[2]}" -le "$HELD" ]; then QUIET=${F[2]}; return 0; fi
  fi
  return 1
}
was_no_room() { # -> 0 when the last start of this boot was no-room
  [ -n "$BOOT" ] && [ -f "$B/start" ] && [ ! -L "$B/start" ] && [ "$(size "$B/start")" -le 1024 ] &&
    [ "$(head -n 4 "$B/start")" = "auster-record 1"$'\n'"code${T}no-room"$'\n'"address$T-"$'\n'"boot$T$BOOT" ]
}
room_rule() { # -> ROOM and LINE, and 0; 1 when there is no rule
  mac_read && gpu_held || return 1
  quiet_take
  NEED=$((weights + buffers + (cache * people * context + 1048575) / 1048576))
  ROOM=$((MAC_GPU - NEED - 2048)) LINE=$MAC_GPU
  [ "$ROOM" -ge $((QUIET + 1024)) ] || ROOM=$((QUIET + 1024))
  [ "$LINE" -ge $((NEED + QUIET + 3072)) ] || LINE=$((NEED + QUIET + 3072))
}
wait_for_room() {
  local in=0 want=1 looks=0
  was_no_room && want=2
  while [ "$HELD" -gt "$ROOM" ] && [ "$looks" -lt 2 ]; do looks=$((looks + 1)); sleep 1; gpu_held || return 0; done
  looks=0
  while :; do
    if [ "$HELD" -le "$ROOM" ]; then in=$((in + 1)); else in=0 want=2; fi
    [ "$in" -lt "$want" ] || return 0
    if [ "$looks" = 0 ]; then
      start_record no-room -
      say "no-room: other programs hold $HELD MiB of GPU memory, and the engine starts at $ROOM MiB or less. It looks again every $ROOM_SECS s."
    fi
    looks=$((looks + 1))
    if [ "$looks" -gt "$ROOM_LOOKS" ]; then say "no-room: still none, so it exits, and launchd starts it again."; exit 1; fi
    sleep "$ROOM_SECS"
    gpu_held || return 0
  done
}
watch_engine() { # LOG-SIZE, taken before the engine starts
  local from=$1 seen=$1 f="$DATA/logs/engine.log" over=0 born s i why
  born=$(ps -p $$ -o lstart= 2>/dev/null)
  while sleep "$WATCH_SECS" && kill -0 $$ 2>/dev/null; do
    if paused_live; then over=0; continue; fi
    why=
    if [ -n "$LINE" ] && gpu_held && [ "$HELD" -gt "$LINE" ]; then over=$((over + 1)); else over=0; fi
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
| 2026-12-15 | 1 | A builder's simulation, with T264, T265 and their mutants run | One agent in a scratch copy; its findings read against the code before the fold | Opus 5.5 | `9908bbc` and the chat page's change | Two faults in the rule and nine corrections, folded in; the review of the whole is to come |

Key paths: `common/auster-engine`, `common/auster-check`, `common/auster`, `common/driver.sh`, `door/engine.go`,
`door/main.go`, `phone/Auster/Chat.swift`, `phone/Auster/Model.swift`, `docs/api.md`, `docs/report-fields.tsv`.
