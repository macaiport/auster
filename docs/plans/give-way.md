# The model gives its memory back

> **Status: planned 2026-12-15, not checked yet: nothing is built from it before its check.** It is `SPEC.md`'s item 2c, on
> the way to v0.2.0. Owner, 2026-12-15, asked whether Auster should restart its own engine after a game had broken it:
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
| The phone app: 502 or 503 from `/health` shows "Auster is starting on your Mac." | `phone/Auster/Model.swift`, `ask()` | One state more |
| The check, every four hours: HTTP 500 with `/health` 200 is `broken` and a notification names `auster restart`; no engine is `down`, told at the second run | `common/auster-check` | `no-room` is neither. `broken` stays, as the net under this plan |
| The install's sum (C3) counts Auster's own builds alone, and the largest context that fits is chosen (C4) | `common/capability-lib.js` | **So on many Macs the sum already sits close to the limit,** and a plain "is there room?" would keep the engine from ever starting there. Section 4's rule is measured against the Mac's own quiet level |

## 4. The figure and the rule

**The figure** is macOS's own count of GPU memory for all programs together:

```
ioreg -r -d 1 -w 0 -c IOAccelerator     "PerformanceStatistics" = {… "Alloc system memory"=<bytes> …}
```

It needs no permission and takes 17 ms (GM1). "Alloc" counts what programs have set aside, "In use" what is in memory at this
moment. The rule reads **Alloc**: an idle engine's memory may be moved out, and "In use" then looks free until the next
question needs all of it back at once, which is how 14:11 failed.

In MiB, rounded down:

- **L**, the limit: `gpu-mib`.
- **N**, the build's need: C2's sum on the GPU.
- **quiet**, the lowest figure seen at a start of the job in this boot, with no engine of Auster's running:
  `builds/<recipe>/quiet`. At the first start of a boot it is the figure of that moment.
- **Room to start:** figure ≤ the larger of `L − N − 2048` and `quiet + 1024`.
- **Step aside:** figure > the larger of `L` and `N + quiet + 3072`, at two looks in a row.

On the development Mac (L 53,084, N 45,136, quiet 2,081): the engine starts while other programs hold up to 5,900, and steps
aside when the whole passes 53,084, which is others at about 7,000, since the engine takes about 900 more than the sum (GM1).
On a Mac whose build just fits, the second term of each rule holds: others may grow by 1,024 over the quiet level at a start,
and by about 2,000 while it runs. There the engine can break before the sum says so, so the watcher also looks for the break
itself (section 5).

**When the figure cannot be had** (no `ioreg`, not exactly one accelerator, no such number, `builds/mac` unreadable), there
is no rule and no watcher of the sum: the job does what it does today.

## 5. What the engine's job does

**At a start,** a new step between today's 3 and 4, so that the files are checked after any wait:

1. The figure is taken. `quiet` is written if this boot has none, or a higher one.
2. If the last `start` of this boot is `no-room`, or there is no room now: `start` says `no-room`, the log says it once with
   the two numbers, and the job looks again every 60 s until there has been room at **two looks in a row**. After 30 minutes
   of waiting it exits, so that launchd starts it on the programs of the day.
3. Then the steps go on as today, and step 6 writes `starting`.

So after a game is closed the assistant is back in one to three minutes, and a game still loading does not draw the engine
back in between. The worst case, a program whose need swings across the line, costs one load of the model about every two
minutes, with the Mac usable throughout.

**While it runs,** a watcher started beside `caffeinate`, before the `exec`, a loop in the same file:

1. Every 2 s it takes the figure. Over the line twice in a row: it steps aside.
2. At each look it also reads the last 8 KiB of `logs/engine.log` written since this start, for the engine's own words
   `backend is in error state`. Found: it steps aside, whatever the figure says.
3. It does nothing while `builds/paused` names a live run of Auster: an update keeps its own sums (C5).
4. Stepping aside: `start` gets `no-room`, a line goes to the log with the two numbers, the engine gets SIGTERM, and SIGKILL
   if it is still there 5 s later. launchd starts the job again, which waits as above.

Stopping the engine frees its memory in 0.7 s, and a start that finds the model's file still in memory answers in 2.9 s
(GM1). An answer being written is cut off; the question is kept in the conversation and can be asked again.

The watcher ends with the job: launchd ends what is left of a job when its main process goes, and the loop's condition is
that the engine lives. It never signals anything but the process it was started by.

## 6. What people are told

| Where | Today | With this plan |
|---|---|---|
| The front door, when the engine does not take the connection and `start` says `no-room` in this boot | 502, "The engine isn't answering. Try again soon." | 503, type `no_room`: "Another program on the Mac, such as a game, is using the memory Auster needs. Auster comes back by itself when that program is closed." The chat page shows a refused question's message as it is (GM5 looks at it) |
| The phone app, opened then | "Auster is starting on your Mac." | Title "Your Mac is busy", text "Another program on it, such as a game, is using the memory Auster needs. Auster comes back by itself when that program is closed." It tries again by itself |
| The phone app, with the chat up | the line "Auster is starting on your Mac" | the line "Your Mac is busy with another program" |
| `auster status`, and `auster start` or `restart` that meets it | | "Another program on this Mac is using the memory the model needs, so the engine is waiting (no-room). It starts by itself, within about three minutes, once that program is closed." |
| A notification on the Mac | none, or `broken`'s | None when it steps aside: whoever is at the Mac chose the other program. One, once, when two runs of the check in a row find it waiting (four hours or more): "Auster has been waiting for this Mac's memory. Close what you don't need, or restart the Mac, and it comes back by itself." |

The front door reads `start` with its own record reader, at each failed connection and never otherwise, and takes the code
only when the record's boot session is this one. No figure of the Mac's leaves it: a phone learns that the Mac is busy, not
with what.

`docs/api.md` gains the 503. A program that reads only the status is served as before: 502 and 503 both mean "not now".

## 7. The check, the commands, updates and the install

- **`common/auster-check`:** with no engine and `start` at `no-room` in this boot, the result is `no-room`, not `down`: it
  counts in `failures` and is told as above. `no-room` joins the results that its reader, and `common/auster`'s, take. A
  program of an earlier version reads such a record as absent, which is what a rollback needs.
- **`common/auster`:** `au_start_read` takes the code; `au_start_words` and `AU_CHECK_WHY` get the sentence. The server check
  after `auster start` stops waiting when it meets it, as for the other codes, and exits as it does for `not-home`.
- **An update** (`driver.sh`): the switch's own start can meet `no-room` when a game is open. The server check fails with its
  sentence, and the update says what it says today when the Mac is away from home. The builder confirms by a test that no
  build is taken for a bad one, and none rolled back, for that reason.
- **The install** tests its first build with no engine job. With a game open that test fails as it does today, after the
  download, and a second paste goes on from the files. Left as it is (section 9).

## 8. The measurements

| | What | Needs | State |
|---|---|---|---|
| GM1 | The figure with the engine on and off; what one look costs; how fast the memory comes back; how soon it answers again | The household engine stopped for a minute | **Made 2026-12-15:** 48,123 MiB with it, 2,081 without, so the engine holds about 46,040 where the sum says 45,136. Ten looks in 0.166 s. The process gone, and the figure down, 0.7 s after `auster stop`. `/health` 200 at 2.9 s, the model's file still in memory |
| GM2 | The figure over a day of ordinary use, every 10 s, with and without the engine: how far other programs swing | A recorder of numbers alone | Running since 2026-12-15. **If ordinary use passes the line,** the line moves before the build |
| GM3 | The built job, with a limit in `builds/mac` of a test data root set low, and a small program that sets GPU memory aside in steps: stepping aside, the wait, coming back, and the times | By tool. **The whole never passes 48 GiB,** so nothing on the Mac can run out | At the build |
| GM4 | Whether the engine still goes within 5 s when it is broken | Only as part of GM5: breaking it on purpose is what preceded the freeze | With GM5 |
| GM5 | The real thing: the game of 2026-12-15 opened while the engine answers a question on a phone, then closed. The Mac stays usable; the phone's words; the engine back | **The owner, at the Mac, with their work saved,** ten minutes. Their yes on the day | Last, with item 4's session if it can be the same day |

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
2. `common/auster-engine`: the figure, the rule, the wait, the watcher; an `ioreg` stub; T264, T265. Then GM3.
3. `common/auster-check`, `common/auster`, `common/driver.sh`'s update path: T266.
4. `door/engine.go`: T267; `docs/api.md`.
5. The phone app's state and words: `phone/test`, `--look`.
6. Documents: `SPEC.md`, `CHANGELOG.md`, `v0.1.md` (B4's steps, BD19, D3.5's sentences), `front-door.md` section 9,
   `phone-app.md` section 5, `docs/phase-4.md` (GM1 to GM3), and the guide's Help page (item 5): "Auster stopped while a game
   was open".
7. GM5.

## 11. Tests

Each mutant is applied to the source and seen red.

| | What | Mutants |
|---|---|---|
| T264 | The start, against an `ioreg` stub: room, and the engine is started with today's arguments; no room, and `start` says `no-room`, nothing is started, and the wait is `sleep 60`; after `no-room`, one look with room is not enough and two in a row are; a Mac whose build just fits starts at its quiet level; a new boot forgets the old `quiet`; a figure that cannot be had, and a `builds/mac` that does not read, start as today | (a) no room taken for room; (b) one look enough; (c) the quiet level left out of the rule; (d) an unreadable figure taken for no room; (e) `quiet` kept over a boot |
| T265 | The watcher, against stand-ins for the engine: over the line at one look, nothing; at two, SIGTERM to the engine and nothing else, `start` at `no-room` first; an engine that ignores SIGTERM is killed; the engine's own words for a break, with the figure low; the same words from before this start, nothing; `builds/paused` live, nothing; the watcher gone once the engine is | (a) one look enough; (b) the log's older lines read; (c) no SIGKILL; (d) `paused` not asked; (e) the watcher left behind |
| T266 | The check: `no-room` is not `down`; nothing told at one run, one notification at the second and none after; `status`, `start` and `restart` say the sentence; an update that meets it keeps the build | (a) told at the first run; (b) told at every run; (c) the code not taken by `au_start_read`; (d) the build rolled back |
| T267 | The front door: `no-room` of this boot gives 503 and its words for `/health`, a question and `/props`; another code, another boot, no record, a link in its place and a record of 5 KiB give 502 as today; nothing is read while the engine answers | (a) another boot's record believed; (b) the record read in place of asking the engine |
| T70, T76, T77, T103 | Unchanged and green: the engine's arguments, the other faults' wait, the probe's other results, the Mac kept awake | |
| `phone/test` | `/health` 503 with `no_room`: the screen and the line say busy; plain 503 and 502 still say starting; back by itself | `no_room` taken for starting |

The engine's words for a break are text of the pinned engine. `docs/release.md`'s list for a new engine gains one line: look
for them in the new one (`strings` on its Metal library), since no test with stand-ins can notice them change.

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
| GW7 | The status code | 503 with a type | 502 stays "cannot say why" |

## 14. Not settled here

- Whether "Alloc" counts everything a game takes, and how fast it climbs while one loads. GM5 shows it; until then the
  engine's own words for a break are the net.
- Macs with 16 to 48 GB: the rule's second term has been measured on none.
- Whether the freeze of 2026-12-15 needed the engine at all.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|

Key paths: `common/auster-engine`, `common/auster-check`, `common/auster`, `common/driver.sh`, `door/engine.go`,
`phone/Auster/Model.swift`, `docs/api.md`.
