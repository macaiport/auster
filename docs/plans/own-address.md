# An address of Auster's own

> **Status: drafted 2026-12-16 and built the same day in a scratch copy, whose findings are folded in (section 11); the lenses have
> not read it yet; nothing here is built in the repo.** `SPEC.md`, item 2d, on the way to v0.2.0. Asked for by
> the owner that day, after both Macs had been given new names in System Settings and the app on a phone had "failed to
> connect": "Why would the prior convos be tied to the network name and not the user. We keep the name and we found a fault we
> need to design for. The system needs to be able to handle a change like this in the wild and detect it an explain what's going
> on to the user"; and the same evening: "We should also anticipate wifi and wired changes being possible". Code is cited by function, read at `096f5da`. Decisions carry the prefix OA, measurements OM.

## 1. The fault

Devices reach Auster at `https://<the Mac's network name>.local:<port>`. macOS makes that name from the name a person gives
the Mac, so **a new name is a new address**. Three things follow, each seen or read on 2026-12-16:

1. Every paired device loses the Mac at once. The old name answers nothing, and the app says "Can't reach your Mac. It may be off
   or asleep", which is not what happened.
2. Paired again, a device shows none of its earlier conversations. The chat page is the engine's, and it keeps them in the
   device's own storage for web pages, which is filed by web address. Nothing is lost, but only the old address opens them.
3. The Mac's words are wrong. `auster status` says "macOS has changed this Mac's name (it does when another device takes the
   name)", whoever changed it, and nothing is said unless someone asks for the status.

It was known and taken for a limit (`phone-app.md`, section 6: "A Mac given a new name has a new address"). It breaks the
project's own rule that nothing lasting is made from a label. macOS also changes the name by itself when two devices claim it.

**A second fault of the same kind, read in the code: the connection.** Auster listens at one IP address, the one the Mac had when it
started. A cable pulled out, Wi-Fi turned off, or another address from the router, and devices are cut off until someone types
`auster restart` (`common/auster-check`, `S_ADDRESS`); the check job looks every four hours. A new router is worse: the home network
is known by its router's hardware address (BD9), so at its next start Auster does not serve at all, and the way back is
`auster network` in Terminal (`S_NOT_HOME`).

**Does it ship?** (1) It stays: the app, the codes and the certificate all rest on the address. (2) It has to come **before any
other household pairs**: changing the address later is this same fault, done by Auster to every device at once. (3) Smaller was
weighed in section 6.

## 2. What it does

1. **Auster has an address of its own,** made once at the install: `auster-` and six random letters and digits, as
   `auster-k7m3qd.local`. It says nothing about the household and never changes. The Mac's name is a label, shown to people and
   used for nothing else.
2. **The front door announces it** on the network, for as long as it serves.
3. **It follows the Mac from cable to Wi-Fi and back, and to a new IP address, by itself.**
4. **A new router is one question at the Mac,** answered with a button and not in Terminal.
5. **What can still go wrong is found and explained,** on the Mac and on the device (section 4).

So after a new name in System Settings nothing breaks: the devices go on, with their conversations, and the app shows the new
name the next time it opens (`Model.called`).

## 3. How

- **`door/name`**, two lines as `door/`'s other records have: `auster-record 1`, then `name`, a tab, the name without `.local`. Written
  once by the installer with the rest of `door/` (`au_door_prepare`), from `tools/mint-id`. **It does not join `AU_DOOR_FILES`:**
  a `door/` that isn't whole is deleted and made again, and with it the authority and every device. A whole `door/` without a
  readable `door/name` stops the install or update with the reason, and nothing is changed. Since `door/` is left out
  of backups, a Mac restored from one gets a new address together with its new authority, and pairs again, as today.
- **The door job** (`common/auster-door`, step 3) reads `door/name` in place of `scutil --get LocalHostName`. The certificate
  names it (FD4, else unchanged). Absent or unreadable: fault `name`, a code of its own in `door/start`, known to its readers in
  `common/auster` and `common/auster-check` with words of its own.
- **The announcement** is Apple's `dns-sd -i <port> -P Auster _auster._tcp local <https port> <name>.local <address>`, started by the
  front door's program as its child once its listeners are open. `-i` keeps it to the network port the Mac is served on (`en0` or
  another), so a second network isn't told (OM8). The job hands the program the command's path and the port, so that tests
  give it a stub; `tests/run.sh` refuses the real one. The child is ended on every way out of the program, signals
  among them: one left behind would hold the name, and the Mac would take itself for another.
- **What the announcement has come to** is the program's to write, as a line `announced` in `door/bound`, its own record: `no`, `yes`,
  `in-use` or `failed`. (`door/start` is the job's.) A first `Name in use` is asked again after 5 s before it is written, since the
  name of a front door that has just ended may not be gone. An end, an error, or 30 s without a word is `failed`. It tries again
  once a minute and goes on serving meanwhile. After the start, a record that can't be written is logged and ends nothing.
  **This changes FD2's "no Bonjour"** for an announcement only; the front door still looks nothing up.
- **The Mac's name, as a label:** the program asks macOS for it (`scutil --get ComputerName`, its path given by the job) when a device
  asks who it is (`/auster/v1/whoami`), at most once a minute, in place of once at the job's start. The profile a browser installs says
  "Auster on" that name, not the address: two Macs' would look alike in iOS's Settings.
- **The installer's summary** comes before the yes and `door/` after it, so its `Address` line gives no name: "an https:// address of
  Auster's own on the home network, at a port of its own". Its refusals of a Mac with no local name go.
- **The codes** of `auster pair`, the trust page, `auster open` and the server check use it, all through `door/start`'s `name`. The app
  needs no change to pair: it takes any `.local` name.
- **Another connection or IP address:** the program looks at the Mac's addresses every ten seconds. When its own is gone at two looks
  in a row **and the Mac has another private one**, it ends, and launchd starts the job again, which finds the Mac's address on the
  home network by the rule of today (`home_address`: each wired or Wi-Fi port in macOS's order, the recorded router behind it). With no
  other address it stays where it is: ending then would only put the job into its wait of 60 s while a router starts again. A port
  that has just come up can have an address before its route and router are known, so the job looks up to eight times, a second
  apart, before it says `not-home`. The name is then announced at the new address. While its own address is there it stays, so
  a cable plugged in beside Wi-Fi moves nothing, and an answer under way is not cut.
- **`S_ADDRESS`** ("has changed … `auster restart`") stays for a front door that did not follow. The check job compares with
  `door/start`'s address, not with the engine's, which no longer changes with it, and says it only when that address has left the Mac.
- **No network for a while** (the router restarting): a front door that runs goes on at its address and is there when the network is. One that
  starts then waits and looks once a minute, as today. So does the engine: one that runs stays loaded, since it listens on `127.0.0.1`.
- **Another router behind the Mac's port:** `not-home`, as today, since a Mac carried to a cafe must not serve there by itself. `not-home` also covers no router seen yet, so the
  job keeps apart whether **another router was seen**. New is that it then has the check job look at once, on the change and not
  every minute, and that the check job says it at that first look and not at its second failure, four hours on. The Auster app on the
  Mac asks, when it is opened: "Auster has stopped, because this Mac is on a network it doesn't know. Is this your home network?", with
  "This is home" and "Not now", which is the default. Yes records the router as `auster network` does, after looking once more
  that it is still the one asked about, and both jobs start by themselves within a minute or two. Only a person at the Mac answers it, and no answer is no.
- **Two networks at once** (a cable to one router, Wi-Fi to another): the recorded one is served, as today, and told of
  the name.
- **`builds/local-name`** and `au_status_name` go, with `auster network`'s sentence on the name, since nothing depends on the
  Mac's name any more. An update deletes the old record once its check has passed.
- **On the device the app learns two things, not three** (OM5): the Mac refused the connection (-1004), so it is there and Auster is not; or
  nothing came in time (-1001), which is all a name nobody answers gives, and a Mac asleep too. It does not look the name up
  itself: `phone-app.md` keeps network code out of the app, so that iOS does not ask about the local network. With the page already up it
  learns only that nothing answered, and the line over the page stays as it is.

## 4. What is found, and what is said

| What happened | How it is known | On the device | On the Mac |
|---|---|---|---|
| The Mac has a new name | Nothing to find: nothing depends on it | The new name, at the next opening, a minute later at the most | Nothing |
| A cable pulled out or put in, Wi-Fi on or off, a new IP address | The front door's own look | Usually under half a minute of "Can't find your Mac", a minute and a half if the router is slow to be seen; then it goes on (OM6) | Nothing |
| **A new router** | The door job sees another router behind the Mac's port | "Can't find your Mac on this Wi-Fi" | A notification within a minute or two: "Auster has stopped, because this Mac is on a network it doesn't know. If this is home, open Auster and say so." Then the question |
| **The Mac and the device on two networks of one home:** the Mac by cable to the provider's box, the phones on a mesh system that is a router of its own; or a guest Wi-Fi | Neither side can tell it from a Mac that is off | "Can't find your Mac on this Wi-Fi", with "or on a guest network" among the reasons, at the first scan too (`.scan(.silent)`) | The guide's Help: put both on one network |
| **Two Macs with the same Auster,** after everything was moved to a new Mac and the old one is still on | `announced` is `in-use` | It stays with the Mac that had it first | A notification and `auster status`: "Another Mac on this network is running this same Auster. Devices reach that one. Turn Auster off there, with `auster stop`, and this one takes over." |
| macOS refuses the announcement, or it fails | `announced` is `failed` | "Can't find your Mac on this Wi-Fi" | At the check job's next run, and in `auster status`: "Devices cannot find Auster on the home network, because macOS does not announce its address. Auster tries again every minute. If this stays, restart this Mac." |
| The device is on another Wi-Fi or a VPN, or the Mac is off or asleep | Nothing came in time, or any other fault of the network | **"Can't find your Mac on this Wi-Fi.** It may be off or asleep, or this iPhone may be on another network. If a VPN is on, turn it off at home." | Nothing |
| The Mac is there and Auster is not | The Mac refuses the connection (`NSURLErrorCannotConnectToHost`) | **"Your Mac is there, but Auster isn't answering.** Ask whoever runs the Mac to look at it." | As today |

Words for people are checked with the rest of the plan. "Can't reach your Mac" goes: these two take its place.

## 5. Conversations, and whose they are

The owner's question goes further than the address: conversations should belong to a person, not to a place in a device's
storage. That is planned, as a person's history kept on the Mac ([`history.md`](history.md), after v0.2.0 and the App Store). This
plan makes the address a thing that does not move, so that until then nothing is hidden by a new name.

## 6. What was weighed instead

- **Keep the Mac's name, and also announce the old one after a change.** No device pairs again, but the address would still be made from a
  label, and when another device has taken the old name two would claim it.
- **The app finds the Mac by its key,** wherever it is. The app would reach it, but the page's storage goes by the address, so the conversations would be
  hidden all the same, and a browser gains nothing.
- **Pair again and carry the conversations across.** Work on every device for something that need not happen.
- **Only better words.** The smallest, and the household still loses its devices.

## 7. Measured, and to be measured

| | What | State |
|---|---|---|
| OM1 | A background job of this kind announces a name of its own, on macOS 27.3 | **2026-12-16:** registered 0.7 s after it started, with no refusal; looked up on the same Mac, and asked of it over its network address, it gave the right address. No window of macOS's was looked for |
| OM2 | A second claim on the same name | **The same day, on one Mac with two addresses:** `Name in use, please choose another`, and the first claim stood |
| OM3 | How soon the name is gone when the job ends | **5 s or less** |
| OM4 | A real phone or tablet finds it | **2026-12-16, 19:18:** the owner's iPhone, on the home Wi-Fi and not in Safari, opened the trust page's port by the new name and got the front door's "Refused.", its answer to a name that isn't its own |
| OM5 | What the app is told when the name is not found, and when it is found and nothing answers | **2026-12-16, in the simulator, iOS 27.2:** a name nobody has gives -1001, a time-out, at the app's own 10 s and at 100 s, and never -1003. A name that is there with nothing on the port gives -1004 at once |
| OM6 | How long a device is cut off, in practice; two Macs claiming it; the Mac asleep and awake again; from cable to Wi-Fi and back, with a phone in use, timed | With the second Mac and a cable, on the day of item 4 |
| OM7 | A name announced by a Mac on a cable is found by a phone on Wi-Fi | The same day. On 2026-12-16 the development Mac is on Wi-Fi, so OM4 does not show it |
| OM8 | Whether an announcement can be kept to one network port | **2026-12-16, on the development Mac:** `dns-sd -i <port> -P …` registered in 0.7 s and resolved to the right address; it is a documented option (`dns-sd -H`). That a second network hears nothing was not seen, with none at hand |
| OM9 | Whether macOS asks about, or refuses, an announcement started by a program signed as the front door is. Apple's TN3179 says that a launch agent needs the local network permission for it, and Apple's own tools, which OM1 ran through, may be let off | **2026-12-16, on the development Mac:** a program of Go, signed by its linker alone, started by launchd through `/bin/bash` as the front door's job is, started `dns-sd`. Registered in 0.7 s, heard on the network, no window of macOS's and no entry in its record of these permissions; the same with the program built anew. Killed outright, it left no `dns-sd` behind. One Mac, which has developer tools on it: the second Mac's install shows it on another |
| OM10 | What devices are told when the name ends | **The same run:** its records last 240 s, and no word of its end was heard in the 10 s after. So a device that missed the new address can look for the old one for up to four minutes |

## 8. The development Mac's own devices

Its front door was made before this and has devices paired to the Mac's old network name. `door/name` is written there by
hand, once, before the new build is installed (which would refuse without it), with that old name: macOS no longer claims it, so the front door announces it, and the devices come back with their conversations
while the Mac keeps its new name. No code is written for it, since no release has carried a front door.

## 9. Tests, and done when

| Test | Holds | Mutants |
|---|---|---|
| T269 | The installer writes `door/name` once; an update and a second run leave it; two installs differ; a whole `door/` without it is refused and keeps its authority and devices | Made again at an update; made from the Mac's name; the folder made anew |
| T270 | With another LocalHostName the door job starts with the same name and the same certificate; with no `door/name` the fault is said | Reads `scutil`; the certificate made again |
| T271 | The program starts the announcer (a stub) with the name, the port and the address, ends it when it ends, starts it again once a minute at the most; `Name in use`, an error and 30 s of silence each reach `door/bound`; a first `Name in use` is asked again before it counts; a signal ends the child; a record that can't be written ends nothing; it is kept to the port served | The child left behind; no limit; the words not read; silence taken for well; told at the first; no `-i` |
| T272 | Its address gone at two looks and another there: it ends, and the job starts it at the other port's address with the same name and certificate; gone at one look, or with no other address: it stays; a second port gaining an address: it stays; a router seen only at the third look is found; after a move the check job says nothing | One look enough; never; moved by a new port; ended with nowhere to go; one look for the router; compared with the engine's address |
| T274 | Another router: nothing is served, the check job is told at once, and the Mac's app asks. Yes records the router and starts the server; "Not now", a closed window and no answer record nothing. Under the rule `any` nothing is asked | Served before the answer; no answer taken for yes; told at the next check only |
| T273 | `auster status` and the check job's notification for each row of section 4, once and not every time | Each sentence left out; said at every run |
| `phone/test` | A refused connection and a time-out give two texts; a new name of the Mac is shown at the next opening, with the conversations; no look-up in the app's own code | The texts swapped; the name of the first opening kept |

Tests never run the real `dns-sd`. **Done when:** these are green with every mutant seen red, and the whole suite; the Mac is renamed
in System Settings, and moved from Wi-Fi to a cable and back, with a paired phone in hand, and the phone goes on with its conversations there; the guide and `docs/api.md` say what is true: `site/pages/devices.html` and `use.html` change with v0.2.0's guide, since they are right for v0.1.4.

**Going back:** an older door job passes over `door/name`, makes the certificate for the Mac's name with the same key, and serves there. Devices paired since lose it until the next update brings the address back. That is why it comes before the first
other household.

## 10. Decisions

| | Question | Recommended |
|---|---|---|
| OA1 | Before the devices' session of 2026-12-18, or after it | **Decided (owner, 2026-12-16): "Yes before the install".** Whatever is paired that day would otherwise pair again. That holds for the address, the announcement, following the Mac's connection, and the words; OA4's question at the Mac may follow the session, before v0.2.0 |
| OA2 | Auster's address | `auster-` and six random characters, never typed by anyone: the codes carry it |
| OA3 | Whether a device says that the Mac has a new name | No: it shows the new one, and nothing has changed for the person |
| OA4 | A new router | Asked at the Mac, with a button; never taken for home by itself, since a network that isn't home is a stranger's |

## 11. Review corrections (a build in a scratch copy, 2026-12-16)

The plan was built whole, T269 to T274 and the question of OA4 among it, in a copy of the repo: 252 test files, four of them red from
their own fixtures and then green alone; the new tests' 29 mutants and 112 of the tests it touched red; `phone/test` green. Nothing of it
ran under launchd, with the real `dns-sd`, or on a device. What it found, each now in the section named:

| | Was | Is | Where |
|---|---|---|---|
| 1 | The app is told `NSURLErrorCannotFindHost` | Never: a time-out. Two texts by what it does learn | 3, 4, OM5 |
| 2 | The check job compares with the engine's address: after every move it would say devices can't reach Auster | With `door/start`'s, and only once that has left the Mac | 3, T272 |
| 3 | The program ends whenever its address is gone | Only with another to go to | 3, T272 |
| 4 | `not-home` taken for a new router | Another router seen, after up to eight looks | 3, T272, T274 |
| 5 | Told within a minute or two, by a job that runs every four hours | The door job has it look, once, on the change | 3, T274 |
| 6 | `Name in use` reaches `door/start` | `door/bound`, the program's own | 3, T271 |
| 7 | A child left behind looks like another Mac | Ended on every way out; a first claim asked again | 3, T271 |
| 8 | `door/name` among the files that make `door/` whole | Apart: refused, nothing deleted | 3, T269 |
| 9 | The new name at the next opening, from a name read once at the start | Asked for again when a device asks | 3, `phone/test` |

**Changed against that build, at the fold:** the app's own look-up of the name is dropped for the rule in `phone-app.md`; the announcement
is kept to one port (OM8); silence counts as a failure; the Mac's name is asked for again. These are new and no test has run on them.

**Left open for the lenses:** a portable Mac that runs Auster is told of an unknown network at every cafe; and the wording of OA4's question.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-16 | 0, the draft | none yet | written from the code; OM1 to OM3 measured | Opus 5.5 | Auster `096f5da` | drafted, not checked |
| 2026-12-16 | 1a, a builder | the plan built whole in a scratch copy, its tests and mutants run | one agent; its three blockers checked in the code, folded the same evening; OM5 and OM8 measured | Opus 5.5 | Auster `885a49d` | build-ready with fixes, folded in section 11 |

Key paths: `common/auster-door`, `common/auster`, `common/auster-check`, `common/driver.sh`, `common/app/`, `door/main.go`, `door/net.go`,
`door/routes.go`, `door/trust.js`, `phone/Auster/Code.swift`, `phone/Auster/Model.swift`, `site/pages/devices.html`, `docs/api.md`.
