# Auster starts with the Mac

> **Status: drafted 2026-12-16, not yet checked: no code before `check it`.** For a later version, none set: the owner, 2026-12-27, "this is a lower
> priority now as the use cases are unlikely given how most people use the system". "v0.2.2" below is the version it was planned for, which carries
> other changes; read it as that later version. `SPEC.md`,
> "After v0.2.0", and `v0.1.md`, AD15 and D9's end. Asked by the owner that day: "Do we know what will happen when i install
> auster on the [second Mac] on my account and then [another person in the household] restarts the computer and never logs me in?",
> and then: "let's plan the real fix for v0.2.1". Code is cited by file and line, read in the working tree on top of
> `d984860`, with the uncommitted build of `own-address.md` in it. Apple's words were read on 2026-12-16: the manual pages
> of macOS 27.3 (`launchd.plist(5)`, `launchctl(1)`), TN3179 and TN2083. **Whatever is marked "not measured" is not known.**
> Decisions carry the prefix ST, measurements STM. One measurement, STM1, decides whether this plan stands at all.

## 1. The fault

Auster's three jobs, the engine's, the front door's and the check's, are launch agents: files in the installing account's
`~/Library/LaunchAgents` (`common/auster:714`, `common/driver.sh:1208`), loaded into that account's own session
(`gui/<uid>`, `common/auster:716` to `722`). macOS starts them when that person logs in, and not before. So after a restart
**the server stays down until the account that installed Auster logs in.** On a Mac one person uses this is hardly seen. On
a Mac a household shares, someone else restarts it and logs in to their own account, and every phone in the house reads
"Can't reach your Mac" until the installer comes home. FileVault makes no difference to this. `v0.1.md`, B9, has said so
since the first plan, and AD15 has been open since.

**Does it ship?** (1) It stays: nothing planned replaces the jobs. (2) STM1 is a measurement, and each of its answers builds
something different (section 6). (3) Smaller was weighed in section 5. Only what is needed for the server to come back is
here; the rest is a line in section 11.

## 2. What it does

1. **The engine and the front door start when the Mac starts,** whoever logs in, and with nobody logged in. They run as the
   account that installed Auster, from the same folder, as the same programs.
2. **It costs an administrator's password once,** when it is switched on, and once more to switch it off or to remove Auster.
   Nothing day to day asks for it: `stop`, `start`, `restart`, `update`, `people` and `pair` work as they do now.
3. **A no changes nothing.** Auster then starts when its account logs in, as today, and `auster status` says so.
4. **Another account on the Mac is told that Auster is already there,** and is not led into a second install.

## 3. How

**Two job files for the whole Mac.** `/Library/LaunchDaemons/local.auster.engine.plist` and `local.auster.door.plist`, owned
by root, mode 0644, which is what launchd requires of them (`launchctl(1)`: "All system-wide daemons (LaunchDaemons) must be
owned by root. Configuration files must disallow group and world writes"). Each is today's file (`au_plist`,
`common/driver.sh:1184`) with three changes:
- **`UserName`**, the installing account. The manual: "specifies the user to run the job as. This key is only applicable for
  services that are loaded into the privileged system domain"; the group follows from it. So the program never runs as root.
- **`HOME`** beside `PATH` in `EnvironmentVariables`, so that nothing rests on what launchd gives such a job (not measured).
- **No `StandardOutPath` or `StandardErrorPath`.** The manual does not say whether launchd opens them as root, and a root
  process that opens a path inside a folder its user can write is the classic way to be led elsewhere by a link. Instead
  **each job's program sends its own output to its log** in its first lines (`exec >> "$DATA/logs/…" 2>&1`), as the
  account. It does so in both ways of starting, so the two are one program.

**What System Settings calls them** (General, Login Items) is most likely "bash", today's agents included, and not Auster: Apple's
"Updating helper executables from earlier versions of macOS" (read 2026-12-16) says that a job is listed under its app's name
only when its program is signed by the app's own team, and the jobs' program is `/bin/bash`, which is Apple's. The key
`AssociatedBundleIdentifiers` alone doesn't change that. STM6 looks; the guide and `auster status` say the name it has (ST10).

The labels stay. The data root, the ports, `door/`, the keys and every record stay where they are. The programs already find
their folder from their own path and not from `HOME` (`common/auster-engine:70`, `common/auster-door:57`).

**The check job stays an agent** of the installing account (ST3). It is the one that notifies, and a system job reaches
nobody's screen (TN2083: a daemon "is not allowed to connect to the window server"). So notifications, the update check
and the four-hourly probe run while that person is logged in, as today, and not otherwise. The door job's nudge to it
(`common/auster-door:328`) already fails quietly when there is no such session.

**Which way an install starts is read, not recorded.** It starts with the Mac when both files are there, regular, root's, and
name this account and this data root; otherwise with the login. `au_job_file` and a new `au_job_domain` give the file and
the domain (`system` or `gui/<uid>`) for a label, and every place that names `gui/$AU_UID` today asks them. The folder is
`AU_DAEMONS`, `/Library/LaunchDaemons` by default, and every test sets it to a folder of its own (as `AU_APPS_SYSTEM`).

**The one step that is root's** is a fixed command line with absolute paths, never a file that the account could change: copy
the two files from a folder of mode 0700 into place as root's; **then read the copies** (`plutil -extract`) and go on only
if `UserName` is the account that asked, the program is `/bin/bash` and the label is Auster's, else delete them; then
`launchctl bootstrap system` for each. Its opposite is `bootout` for each and the two files deleted. `au_plist` moves from
`common/driver.sh` into `common/auster`, which the driver already reads, so that the command can write job files too.

**Who is asked, and how.** At the Mac's own screen, macOS's own dialog (`osascript`, `do shell script … with administrator
privileges`, with the sentence of section 4 as its prompt): it takes any administrator's name and password, so an install on
a standard account is switched on by whoever in the house is an administrator, at that Mac, once (not measured: STM6). Over
SSH (`au_ssh`, `common/auster:1939`), `sudo`, which only an administrator's account can use; a standard account over SSH is
told to do it at the Mac. Auster never sees, keeps or passes on the password.

**Day to day, with no root.** `launchctl(1)`: "Anyone may read or query the system domain, but root privileges are required
to make modifications." Read on this Mac today: `launchctl print system/<label>` answers an ordinary account with the job's
state. So Auster reads launchd and changes nothing in it:

| Today, by `launchctl` in `gui/<uid>` | Started with the Mac |
|---|---|
| Is the job loaded? `print` (`common/auster:716`) | `print system/<label>`, the same |
| `kickstart -k`: `auster restart`, a start of a loaded job, the update's test in turn (`common/auster:1147`, `1160`; `common/driver.sh:2111`) | **The account ends its own process:** the `pid` that `print` gives, checked to be this account's (`ps`), sent TERM. launchd, which keeps the job alive, starts it again, and ends what is left of its process group (`launchd.plist(5)`, `AbandonProcessGroup`). One function, `au_job_kick`, does either |
| `auster stop`: `disable`, `bootout`, then `builds/stopped` (`common/auster:724` to `732`, `1199` to `1200`) | **`builds/stopped` first,** then the two processes ended. Both jobs, at their start, **wait while `builds/stopped` exists**, looking every two seconds, and write nothing meanwhile. If the record can't be written nothing is ended |
| `auster start`: `enable`, `bootstrap` (`common/auster:1138` to `1151`) | `builds/stopped` deleted; the waiting jobs go on within two seconds, and the server check follows as today |
| The server check's own stop of an open server (`common/auster:1058`) | The same two steps as `stop`, with the reason `open` |
| An update's switch and its new programs (`au_step12_switch`, `common/driver.sh:1223`; B3 step 6) | No job file is written and nothing is loaded: the files are there. The jobs are ended and come back with what the switch wrote |
| `auster status`: jobs switched off in Login Items (`common/auster:3357`) | `print-disabled system` and `print system/<label>`; not loaded is said with its way on (section 4) |

A stop lasts across restarts in both ways, since the record is a file. The wait is in the programs and not in launchd's
`KeepAlive`/`PathState`, which would do the same: a loop is one line, runs under the tests' stub, and reads the same in an
agent. An agent started by an older `auster` is unchanged by the wait, since its `stop` unloads the job.

**Switching it on and off: `auster startup`.** With no argument it says which way this Mac starts Auster, what the other
costs, and asks. On a yes, under the lock: the two agents are unloaded and their files deleted; the root step runs; the
server check follows. **Refused or failed, the agents' files are written and loaded again,** so the Mac is as it was.
`auster startup --login` goes back the same way round. At no moment do both sets of files exist, so the port never has two
owners. Each transition is one function, used by the install, the command, the rollback and the removal.

**When it is offered** (ST2). A first install asks its one new question only on a Mac where more than one person can log in
(accounts with a home in `/Users`), after the install's yes and before the jobs are loaded; elsewhere its summary gains one
line naming `auster startup`. **After an update, the Auster app asks, once,** so that nobody needs Terminal for it (owner's question,
2026-12-16: "do we need any control panel or system settings to go with the 'service' version of the app with 0.2.1?"). Its
question is in the programs the update brings, since the app runs `bin/auster open --app` (`download/open.sh:37`), so no new
image is signed for it: on a Mac with more than one account that starts Auster at login, the first opening after the update
shows section 4's dialog before the page. Yes is `auster startup`'s own yes; Not now is kept in `builds/startup-asked`, and it is
not asked again. **An update moves nothing by itself:** it can run over SSH, a password in its middle would be
one more way for it to stop half done, and its way back to v0.2.0 would then cross the move. The update that brings these
programs says once, at its end, on a Mac with more than one account, that opening Auster on this Mac offers it.

**`auster rollback`** to programs that know none of this (they carry no `startup-known` among them, told as the front
door is told today, `common/auster:1620`) first goes back to the login, which asks for the password; refused, the rollback
refuses and changes nothing. Then the older `auster start` loads the agents as it always has. An update's own trial of new
programs that fails goes back the same way only if the person had already switched, which v0.2.0's programs never have.

**`auster remove`** asks for the password after its first yes. Refused, it goes on (ST6): the server is stopped, everything
else is removed as today, and the two files stay, with one sentence that gives the line for an administrator. What is left
runs nothing: a job whose program is gone.

**Another account's Auster.** Before its question, the installer (`common/driver.sh`, with the facts it gathers) looks in
`AU_DAEMONS`. A job file of Auster's whose `UserName` is another account stops it with section 4's sentence, exit 1, and
nothing changed. It is found only when that install starts with the Mac; an install that starts at login is as hidden as
today. The downloaded app's own dialog (`download/open.sh:47`) keeps its words until an image is next signed (ST5): the
installer it opens says the new sentence.

**FileVault, power and sleep.** With FileVault on, nothing on the disk runs until someone unlocks the Mac; then the system
starts, the jobs with it, whoever unlocked (expected of macOS's one key for the whole disk; STM3). With it off, nothing is
needed. After a power cut a Mac stays off unless it is set to start again (`pmset`: `autorestart`), which `auster status`
says and Auster does not set (ST7). Whether a Mac at the login window sleeps as one in use does, and whether the engine
job's `caffeinate -i` holds there, is not measured (STM5).

**With the step-aside build** ([`give-way.md`](give-way.md)). Its figure is the whole Mac's, so the engine also gives way to
a game played in another account, and comes back when it is closed; the phone says the Mac is busy, and nobody at the Mac is
told (GW6). Its watcher ends its own process, which needs no launchd. Whether `ioreg` gives the figure to such a job with
nobody logged in is STM1's to show.

**Security.**
- **No more rights than today.** The programs run as the account, in its folder, with the same empty environment for the
  engine (`common/auster-engine:532`). Root owns two files that name an account and a path; it runs nothing of Auster's.
- **More hours.** The server now answers paired devices while its account is logged out, so a flaw a paired device can
  reach (BD16: no sandbox) reaches that account's files then too. Pairing, TLS and the home-network rule are unchanged.
- **The local network.** TN3179 lists what macOS lets on the local network without asking: "Any daemon started by
  `launchd`", and adds "The exception for `launchd` daemons doesn't apply to `launchd` agents." So the announcement
  (`own-address.md`, OM9) stands on firmer ground than today. It does not speak of a daemon with a `UserName`: STM1.
- **macOS's firewall** asked nothing of the front door as an agent (`front-door.md`, M6). With nobody logged in there is
  nobody to ask: STM7, with the real build.
- **An account renamed or deleted** leaves files that name it. The jobs then fail to start and `auster status` says they
  are not loaded; a deleted account's files are an administrator's to remove. Known and left.

## 4. What is found, and what is said

| When | What people read |
|---|---|
| **The install's question,** on a Mac with more than one account | "Start Auster whenever this Mac starts, whoever logs in? Without this, it starts only when <account> logs in. It needs an administrator's password, once. [yes/no]" |
| **macOS's password dialog** | "Auster wants to start with this Mac, so that your devices reach it whoever is logged in. It will run as <account>, as it does now." |
| Yes, done | "Auster now starts with this Mac. After a restart nobody needs to log in for it." With FileVault on, also: "Someone unlocks the Mac first, with any account's password." |
| No, or the password refused | "Nothing was changed: Auster starts when <account> logs in to this Mac. To change that later: auster startup" |
| **A standard account over SSH** | "Starting with the Mac needs an administrator's password, which this account cannot give from here. At the Mac, run auster startup, and have an administrator type theirs." |
| The summary's line, on a Mac with one account | "  Starts      When <account> logs in. `auster startup` makes it start with the Mac instead (an administrator's password)." |
| The update that brings it, once, with more than one account | "On a Mac that several people use, Auster can't be reached after someone else restarts it. It can start with the Mac instead, whoever logs in: open the Auster app on this Mac, or run auster startup." |
| **The Auster app, opened the first time after that update** | "Start Auster whenever this Mac starts, whoever logs in? Today it starts only when <account> logs in, so after a restart your devices wait for that. It needs an administrator's password, once." Buttons: **Not now**, **Start with this Mac** |
| After Not now there | "Auster goes on starting when <account> logs in. To change that later, run auster startup in Terminal." |
| **`auster status`** | "Auster starts with this Mac, whoever logs in." or "Auster starts when <account> logs in to this Mac; after a restart it waits for that. `auster startup` changes it." |
| `auster status`, FileVault on | "After a restart someone must unlock this Mac first; any account's password does." |
| `auster status`, power | "After a power cut this Mac stays off until someone turns it on (System Settings, Energy)." |
| `auster status`, a job for the whole Mac not loaded or switched off | "macOS is not running Auster's <engine job/door job>. `auster startup` sets it up again (an administrator's password)." |
| `auster status`, the check job, in either way | Unchanged, and when started with the Mac also: "Notices and update checks run while <account> is logged in." |
| **Another account pastes the line or opens the app** | "Auster is already set up on this Mac, by the account <account>, and it runs for everyone in the house. Nothing needs installing here. To use it on your phone or on this Mac, ask them to add your device." |
| `auster remove`, the password refused | "Auster is removed. Two small files that only an administrator can delete are left, and run nothing. An administrator removes them with: sudo rm /Library/LaunchDaemons/local.auster.engine.plist /Library/LaunchDaemons/local.auster.door.plist" |
| `auster rollback`, the password refused | "The earlier programs start Auster at login only, and going back to that needs an administrator's password. Nothing was changed." |
| **The phone** | Unchanged. Its "waiting after a restart: ask whoever set up Auster to log in" stays true of an install that starts at login |

## 5. What was weighed instead

- **Keep the agents and add a daemon** that serves until the account logs in. Two owners of one port and one GPU: a
  hand-over at every login and logout, each a moment when a phone's answer is cut, and each needing the same root-free
  stop this plan builds. More parts for a worse result.
- **Automatic login.** No code, but it needs FileVault off and opens the installer's whole account to anyone at the Mac;
  and on a shared Mac the next person logs it out or switches away. It moves the fault and does not end it.
- **A service account of Auster's own, with its data in `/Library`** (AD15's option b as first written). It would also end
  BD16, since a flaw would reach no person's files. It moves 14 to 44 GB, changes every ownership rule and makes each
  command root's or a group's: a redesign of the install, not a small release. Section 11.
- **`SMAppService`, from the signed app,** is what Apple recommends since macOS 13: the jobs live inside the app, are
  listed under its name, are allowed by the person in System Settings, and go when the app goes. Files in
  `/Library/LaunchDaemons` are the earlier way, which still works and which Apple calls legacy. Not now, for three reasons: it
  needs a real app to register the jobs, and the downloaded app is a launcher of one script (`mac-download.md`, section 3); a
  household that pastes the line has no such app; and the job's file would be sealed in the app, the same on every Mac, so it
  could not name the account, and Auster's first program would start as root and have to step down by itself (inferred, not
  tried). It comes with the window ([`mac-app.md`](mac-app.md)), and the move from these files to it is planned there.
- **The user's own domain without a login** (`user/<uid>`, which the manual says "may exist independently of a logged-in
  user"). Nothing documented brings it up at the Mac's start.
- **A control panel, or a page in System Settings.** There is one thing to set, it is asked where the person already is, and
  macOS has its own switch for jobs like these (General, Login Items). Apple's guidelines say the same (Settings, read
  2026-12-16): as few settings as possible, and one that belongs to a task is offered in the task; and a pane in System
  Settings only for what several apps share (Preference Panes). The place for Auster's settings is its window on the Mac ([`mac-app.md`](mac-app.md), the manager), which gains this one as a line when it is built.
- **Only words.** The guide and the phone say it since 2026-12-16. The household still loses its server at every restart.

## 6. Measured, and to be measured

| | What | If one way / if the other |
|---|---|---|
| STM0 | Read today on the development Mac, macOS 27.3: an ordinary account's `launchctl print system/<label>` and `print-disabled system` answer; `/Library/LaunchDaemons` is root's, 0755, its files 0644 | Done. The table of section 3 rests on it |
| **STM1** | **The engine has the GPU, run as a system job with `UserName`, with nobody logged in:** its `--list-devices` names the Metal device with its memory, and one short answer comes at the speed the Mac has when logged in. Also in that state: `osascript -l JavaScript` (the jobs use it for JSON, `common/auster-engine:512`), `ioreg`'s figure, `HOME` and `TMPDIR` as given, `dns-sd`'s announcement heard from the development Mac, and the time from the Mac's start to the answer | **Yes:** this plan. **No GPU:** this plan is dropped; what is left is automatic login in the guide, or the service account with an engine that still could not see the GPU, so neither: v0.2.2 ships words only and AD15 stays open. **GPU only once someone has logged in:** the plan stands for the owner's case (someone else logs in) and its words lose "with nobody logged in". **No `osascript`:** the two jobs' JSON is written another way first (a day) |
| STM2 | **Which network is up before anyone logs in:** each port's address every ten seconds from the start. No page of Apple's read today says whether a Mac joins its known Wi-Fi at the login window | **Wi-Fi up:** nothing. **Only after a login:** the jobs already wait and look once a minute (`fault`, 60 s), so the server comes with the first login of anyone; the words say "once someone has logged in" for a Mac on Wi-Fi, and the guide recommends a cable |
| STM3 | FileVault on: after a restart, another account unlocks; the jobs start and the installer's home is readable to them | **Yes:** as written. **No:** with FileVault on the question is not asked, and `status` says why |
| STM4 | The account ends its own job's process: launchd starts it again, how soon (`ThrottleInterval`), and a child left behind is ended | **Yes:** as written. **No:** this plan is dropped; every command would need root |
| STM5 | Ten minutes at the login window with `caffeinate -i` held by the job: gaps in a line written every ten seconds, and `pmset -g assertions` | **No gaps:** `status` says nothing new. **It sleeps:** `status` says "With nobody logged in this Mac sleeps after N minutes, and a sleeping Mac does not answer", and the question says it too |
| STM6 | macOS's password dialog raised from a standard account, and from a script the downloaded app started: its words, and whether an administrator's name and password are taken. And what Login Items calls the jobs | At the build, on the development Mac's second account, with `mac-download.md`'s ML4. **No:** `sudo` alone, and a standard account is told to ask an administrator to run one line |
| STM7 | The real build on the second Mac: restarted, nobody logged in, a paired phone answers; macOS's firewall on | At the build. **Blocked:** the question says that the firewall must allow Auster, with the place in System Settings |

**STM1 to STM5 are one script, run once: `scripts/start-with-mac/probe.sh`,** written 2026-12-17 and to be run at the devices'
session of Friday 2026-12-18 on the second Mac. Tried on the development Mac with a stand-in engine, as an ordinary agent: the
answer timed, the engine ended within a second of the account's return, and launchd starting the job again 24 s after it ended
itself (30 s after its last start, as `ThrottleInterval` says), the child it left gone. The owner's part: one line with `sudo` in Terminal, restart, leave the Mac
at its login window for ten minutes, log in. With FileVault on, they unlock with another account if the Mac has one, which
is the owner's own case; otherwise with their own, then **log out** and leave it for the ten minutes: nobody is logged in
then either, and only STM2's time before a first login is not learnt.

- **With `sudo` it writes two job files** under a label of its own, `local.auster-probe.run` and `.clean`, and loads neither, so nothing
  runs before the restart; the folder `~/Library/Application Support/Auster-probe` (recorded in `CLAUDE.md`) is made by the account
  and not by root. It refuses on a Mac
  with no Auster installed, reads Auster's engine and model where they are and writes nothing in Auster's folder.
- **`run`** has `UserName`, `KeepAlive` and no log path, as section 3's files. At each start it appends to one log: the
  time, whose session has the screen (the owner of `/dev/console`: nobody, this account or another, with no name), the group,
  `HOME`, `TMPDIR`, `fdesetup status`, `pmset -g`. Once the answer below is in, or five minutes after the Mac's start, it ends its own
  process once, for STM4. Every ten seconds, until the second job takes it away: which ports have an address (by kind, no address
  kept), `pmset -g assertions`, the GPU figure. Once, while the installing account has no session (no `loginwindow` of its own) and no program of its
  Auster runs, and at most 4,096 MiB of GPU memory is in use: the engine's `--list-devices`; the engine on `127.0.0.1` at a port of its own, one person, a context of 2,048, one answer of 64 tokens,
  timed from its start; `osascript`'s JSON; `dns-sd -P` of a made-up name for a minute, which the session on the development
  Mac listens for by tool. It holds `caffeinate -i` throughout. **Its engine and Auster's are never in memory together,** since
  the second Mac has no room for two models and a Mac whose graphics memory is overfilled can freeze, with unsaved work lost.
  That Auster's port is silent is not enough to go by: at a login its engine loads for a minute before it answers. So the
  probe's engine is looked after every second and ended the moment that account has a session, and
  the answer is then tried again after the next logout.
- **`clean`** is root's and holds one fixed line and no file: it waits twenty minutes from the restart, deletes both files and
  unloads both jobs. `probe.sh remove`, with `sudo`, does it at once. So nothing of root's is left and the owner types nothing more.
  The folder, a log of some hundred lines with no key and no conversation in it, is read and then deleted by hand.
- **In the tree it is never run with `sudo` by a tool.** `tests/run.sh` does not run it.

## 7. Tests, and done when

| Test | Holds | Mutants |
|---|---|---|
| T275 | The two files: `UserName`, `HOME`, `PATH`, no log path, the same label and program as the agent's. The root step's line names absolute paths and no file of the account's; a copy with another `UserName`, another program or no `UserName` is deleted and nothing is loaded. The stub `launchctl` refuses every change to `system` without the test's mark of root, and prints it to anyone | `UserName` left out; a log path kept; the copy not read back; read before the copy; loaded before it is read |
| T276 | Started with the Mac: `stop` writes `builds/stopped` and then ends both processes, and ends none when the record can't be written; `start` deletes it and the check follows; `restart` ends only the process `print` names and only when it is this account's. None of them asks launchd to change anything. Started at login, each does what it does today | The record after the end; a process of another account ended; `kickstart` asked of `system`; the agent's way changed |
| T277 | Both jobs wait while `builds/stopped` exists, a link or unreadable included, write no `start` meanwhile, and go on within three seconds of its going; each sends its output to its own log, appended, in both ways | No wait; the wait only for a readable record; `start` written while waiting; the log replaced, not appended |
| T278 | `auster startup`: the agents' two files gone before the root step and never both sets at once; refused or failed, the agents are back, loaded, and the server answers; `--login` the other way; the check job's file untouched by both; over SSH `sudo` is asked, and a standard account is told; an update writes no job file and loads nothing when started with the Mac, and its test in turn ends the engine without launchd | Both sets left; a refusal leaves neither; the check job moved; the dialog asked over SSH; the update writes an agent |
| T279 | `auster rollback` to programs without `startup-known` goes back to the login first; refused, nothing is put back. `auster remove`: the password asked after the first yes; refused, the rest is removed, the two files are named and the server is stopped | Put back before the move; the rollback goes on after a refusal; the removal stops at a refusal; the sentence left out |
| T280 | A job file of Auster's for another account stops the installer before its question, with the sentence, exit 1 and the home folder as it was; one for this account does not; a link, or a file that is not root's, counts as none | Asked after the question; this account's own refused; a link believed |
| T281 | The question is asked only with more than one account and the summary's line only with one; the app's dialog comes once, with more than one account and a start at login, never over SSH or while a start with the Mac is set, and Not now is kept; no answer or a closed dialog counts as Not now; `auster status` says each sentence of section 4 in its case, and "not loaded" by `system` when started with the Mac and by `gui` otherwise | Asked on a Mac of one; the app asks at every opening; no answer taken for yes; each sentence left out; the wrong domain read |

Tests never run `sudo`, the real `launchctl` or the password dialog: `tests/run.sh` refuses them. **Done when:** these are green
with every mutant seen red, and the whole suite; on the second Mac, switched on, restarted, with another account logged in
and with nobody, a paired phone gets its answer and keeps its conversations; `auster stop`, `start`, `restart` and an update
are run there with no password; switched off again, it starts at login as before; the guide's Install and Help pages,
`docs/conventions.md` ("Never written" gains the two files) and `docs/api.md` say what is true; and a counted ease check:
someone in the household other than the owner answers the question and the dialog without help.

## 8. Decisions

| | Question | Recommended | What it costs |
|---|---|---|---|
| ST1 | The design | Two system job files that run today's programs as the installing account; the commands end their own processes and obey `builds/stopped` | An administrator's password, once. The server runs while its account is logged out |
| ST2 | When it is offered | Asked at a first install where more than one person can log in; named in the summary elsewhere; after an update, asked once by the Auster app; the update itself moves nothing | A fourth typed answer on shared Macs. One record of a "Not now" |
| ST3 | The check job | Stays an agent | While the installer is logged out: no notice, no update check, no probe, and logs are not cut at 50 MB. Making it a system job with a small agent that only shows what waits is about a day and a half more, and a second design for what is told late |
| ST4 | How the password is asked | macOS's dialog at the Mac, `sudo` over SSH | Two paths to test. `sudo` alone shuts out standard accounts |
| ST5 | Another account's words | The installer says them now; the downloaded app's dialog at its next signing | Until then that account clicks Install once and reads the sentence in Terminal. Changing the app now is a signing sitting of the owner's |
| ST6 | `auster remove` without the password | Goes on, leaves the two files, says the line | Two inert files on a Mac whose administrator is not at hand |
| ST7 | Starting again after a power cut | Said by `auster status`; not set by Auster | A household sets it in System Settings. Setting it for them is one more thing done as root |
| ST8 | The command's name | `auster startup`, `auster startup --login` | None |
| ST9 | A control panel or settings page for it | None in v0.2.2: one question, macOS's own Login Items, and `auster startup`. The window on the Mac takes it over when it is built | Changing one's mind later is a command in Terminal until then |
| ST10 | The name in Login Items | Said as it is in v0.2.2. A small starter signed by the owner's LLC, which would list it as Auster, comes with the window | Someone tidying Login Items may switch off "bash" without knowing that it is Auster. `auster status` finds that and says so |

## 9. Build order

1. **`probe.sh`, and STM1 to STM5 on 2026-12-18.** Half a day to write and try without `sudo`; ten minutes of the owner's.
   **Nothing below is built before its answers are folded in and the plan has passed `check it`.**
2. The stub `launchctl` learns `system`; `au_job_domain`, `au_job_kick`, `au_plist` moved; the jobs' wait and their own
   logs; T276, T277. A day.
3. The root step, `auster startup` both ways, the install's question and summary line; the app's dialog; T275, T278, T281. Two days.
4. Rollback, removal, another account's Auster; T279, T280. A day.
5. On the development Mac: the guard removed, STM6, then switched on and lived with for some days. On the second Mac:
   STM7 and the ease check. The guide. Half a day, and the two sittings.

About five days of building, after v0.2.0 is out. It touches every command that starts or stops the server, so
it is not small by its lines; it is small by what it adds: two files, one command, one question.

## 10. Going back

`auster startup --login` is the way back for a household, at any time. `auster rollback` to v0.2.0's programs does it first
(section 3). If a release has to be withdrawn, v0.2.0's programs on a Mac still started with the Mac would serve, since the
job files name programs by path, but its `auster` would read the wrong domain: `stop` would not stop. So a withdrawal's
note tells such a household to run `auster startup --login` first, and the rollback enforces it. The one new record,
`builds/startup-asked`, is read by the new programs alone.

## 11. Not in this plan

A service account for the engine, and a sandbox (BD16). The app registering the jobs itself (`SMAppService`), with the
window. The check job for the whole Mac, and notices for other accounts. A second install on one Mac. Setting the Mac to
start after a power cut. Unlocking FileVault from afar (D12). An install that starts at login being found by another account.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-16 | 0, the draft | none yet | written from the code and the Mac's manual pages; STM0 read | Fable | the working tree on `d984860` | drafted, not checked |
| 2026-12-16 | 0a, read through | none yet | inline: the probe's engine kept apart from Auster's own by the account's session, not by a silent port; a logout in place of a second account under FileVault | Opus | the same | drafted, not checked. `check it` follows the measurements, before any code |

Key paths: `common/auster`, `common/driver.sh`, `common/auster-engine`, `common/auster-door`, `common/auster-check`,
`download/open.sh`, `tests/stubs/launchctl`, `docs/conventions.md`.
