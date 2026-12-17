# An address of Auster's own

> **🔧 As-built (2026-12-16): built, with its tests, in `5c88ab2`; installed on the development Mac 2026-12-17** (section 8). Tracked by `SPEC.md`,
> item 2d. Left: OM6 and OM7, with the second Mac and a
> phone (2026-12-18); the guide, with v0.2.0.
> Deviations: **(1)** a front door whose `dns-sd` is missing says `failed`, as for one that does not answer, and never falls back
> to another path; **(2)** the stub of `ps` in the tests answers with a process's own command, cut as macOS cuts it, since both readers of
> `door/bound` now ask whose process it is.
> **Verify against:** `door/follow.go`, `door/main.go`, `common/auster-door` (`home_address`, the loop after it), `common/auster-check`
> (`door_said_read`, the block before the probe's sentences), `common/auster` (`au_door_unfound`, `au_open_home`,
> `au_network_record`), `common/driver.sh` (`au_step3_root`, `au_door_prepare`), `phone/Auster/Model.swift`, `tests/stubs/dns-sd`,
> `tests/t269*` to `t274*`, `phone/test gone errors release`.

> **Status: Triple-checked 2026-12-16 — build-ready with fixes, folded in** (a build in a scratch copy, four lenses, and a reader of the
> fold; section 11). Built that evening, from that copy. `SPEC.md`, item 2d, on the way to v0.2.0. Asked for by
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

So after a new name in System Settings nothing breaks: the devices go on, with their conversations. The app names the Mac in one
sentence alone, "… is busy" (`Model.called`), which takes the new name once the front door has next started, as it does today.

## 3. How

**The address**
- **`door/name`**, two lines as `door/`'s other records have: `auster-record 1`, then `name`, a tab, the name without `.local`. Written
  once by the installer with the rest of `door/` (`au_door_prepare`), from six characters of what `tools/mint-id` gives. Since `door/` is left out of backups, a
  Mac restored from one gets a new address together with its new authority, and pairs again, as today.
- **It does not join `AU_DOOR_FILES`:** a `door/` that isn't whole is deleted and made again, and with it the authority and every
  device. A whole `door/` without a readable `door/name` stops the install or update before anything is changed, and the words
  give the two ways on: put `door/name` back, or install anew and pair again. Only a Mac that ran an unreleased build can be there.
- **The door job** (`common/auster-door`, step 3) reads `door/name` in place of `scutil --get LocalHostName`. The certificate
  names it (FD4, else unchanged; the authority, made for names ending `.local`, stays). Absent or unreadable: fault `name`, a code of
  its own in `door/start`. `auster status` and `auster open` say it; it gets no notification of its own.
- **Whatever shows the address** (`auster pair`'s codes, the trust page, `auster open`, the server check) takes it from `door/start`'s
  `name`. The app needs no change to pair: it takes any `.local` name. The profile a browser installs goes on as it is, its
  identifier and its title from the address.
- **The installer's summary** comes before the yes and `door/` after it, so its `Address` line gives no name: "an https:// address of
  Auster's own on the home network, at a port of its own". Its refusals of a Mac with no local name go.
- **`builds/local-name`** and `au_status_name` go, with `auster network`'s sentence on the name. An update deletes the old record
  once its check has passed.

**The announcement**
- It is Apple's `dns-sd -i <device> -P <name> _auster._tcp local <https port> <name>.local <address>`, started by the front door's
  program as its child once its listeners are open. `-i` keeps it to the network device the Mac is served on (`en0` or another), and
  counts only as the first argument. `home_address` gives that device with the address it chose, and the job hands it on. The
  service's own name is the address too, so that two Austers in one home do not claim one. `-P` always announces a service with
  the address; nothing reads the service.
- The job hands the program the command's path, so that tests give it a stub; `tests/run.sh` refuses the real one. The child is ended
  on every way out of the program: an end of its own, TERM, INT, HUP, and a fault while it starts. After a KILL launchd ends it, since the
  job sets no `AbandonProcessGroup` and the child stays in the program's group (OM9).
- **What it has come to** is the program's to write, as a fifth line `announced` in `door/bound`, its own record: `no`, `yes`, `in-use` or
  `failed`. (`door/start` is the job's.) **`failed`:** an error, an end, no `dns-sd` found, or 30 s from the child's start without its first
  word about the address; once that word has come, silence is what success sounds like. **`in-use`** is written at the second in a
  row, the second asked 5 s after the first, since the name of a front door that has just ended may not be gone; a `yes` starts the count
  again. It tries again once a minute and goes on serving meanwhile. After the start, a record that can't be written is logged and ends
  nothing.
- Under `auster network --any` it is announced on that network too, or no device would find the Mac there. So whoever looks there
  learns that an Auster is on it, and its port: `home-network.md`, 2.3, and the words of `--any` say so.
- **This changes FD2's "no Bonjour"** for an announcement only; the front door still looks nothing up.

**Following the Mac**
- **The program looks at the Mac's addresses every ten seconds.** When its own is gone at two looks in a row **and a port the
  job would walk, the same one or another, has a private address**, it ends, and launchd starts the job again, which finds the Mac's address on the home network by the rule of today
  (`home_address`). The job hands the program the devices of every port it walks, with an address or
  without (`--ports`), and the one it chose (`--device`): a virtual machine's bridge, Internet Sharing's and a tunnel are no place to go. With no other address it stays: ending would only put the job
  into its wait of 60 s while a router starts again. While its own address is there it stays too, so a cable plugged in
  beside Wi-Fi moves nothing, and an answer under way is not cut.
- **A port that has just come up** can have an address before its route and router are known. A port has **no router seen**
  when it has a private address and the walk did not reach a router's hardware address. The job looks again, eight times at most and a second
  apart, while there is such a port and no port shows the recorded router, whatever another port shows, and under `any` too, before
  it takes the first address. After the eighth it is `other-router` if any router was seen, else `not-home`. With no private address at
  all there is no wait.
- **The engine is not moved:** it listens on `127.0.0.1`, and one that runs stays loaded. One that starts with no network waits and
  looks once a minute, as today.
- **`S_ADDRESS`** ("has changed … `auster restart`") stays for a front door that did not follow. The check job compares with
  `door/start`'s address, not with the engine's, and says it only when that address has left the Mac.

**Another router**
- `not-home`, as today, says that no network here is known. **`other-router`, a new code in `door/start`,** says that a router was seen and it
  is not the recorded one; under `any` it is never written. Each reader of the code (`au_door_start_read`, `au_door_why`, `auster open`, `auster status`
  and the server check in `common/auster`; `door_code_read` in `common/auster-check`) knows it and `name`. Nothing is served in either, since a Mac carried to a cafe must not serve there by itself.
- **On the change to `other-router` the door job has the check job look at once,** on every Mac. A start refused because the check job is
  running is left: the next look says it.
- **The check job says the new-router sentence by `door/start`'s code and not by its probe:** under the home rule, with `other-router` of
  this boot and the server not stopped, before the probe's sentences, which that run then leaves out, `S_NOT_HOME` among them. So it
  is said whether the engine answers or not, and during an update too. `told-probe` remembers it: `other-` and the
  time it was first seen, then `other-router` once it is said; a look that finds another code sets it back to `-`.
- **Without a battery it is said at the first look. With one** (`pmset -g batt` names `InternalBattery`, as `common/driver.sh` reads it), it is said
  at the first look three hours or more after it was first seen: looks in a row can be minutes apart, when the Mac wakes. So a few hours in a cafe say nothing.
- **`S_NOT_HOME`** stays for `not-home`, without its sentence on a new router, which is `other-router`'s now.
- **The Auster app on the Mac asks** when it is opened at `other-router` (section 4 has the words), each time, until it is answered yes or
  the Mac is home. Yes records the router as `auster network` does, under its lock, after looking once more that it is still the one
  asked about; both jobs start by themselves. `No` is the default button. A closed window, an error and no answer are no.
- **Two networks at once** (a cable to one router, Wi-Fi to another): the recorded one is served, as today, and alone told of the name.

**The device** can't tell these cases apart (OM5): a name nobody announces and a Mac asleep both give a time-out, and since the front
door announces its own name, an Auster that has stopped is such a name too. So the app gets one text that is true in all of them,
no new screens, and no look-up of its own, which `phone-app.md` rules out so that iOS does not ask about the local network.

## 4. What is found, and what is said

| What happened | How it is known | On the device | On the Mac |
|---|---|---|---|
| The Mac has a new name | Nothing to find: nothing depends on it | Nothing | Nothing |
| A cable pulled out or put in, Wi-Fi on or off, a new IP address | The front door's own look | The line "Can't reach your Mac", or the screen below if it is opened then. Usually under half a minute; a minute and a half if the router is slow to be seen; up to four for a device that missed the new address (OM6, OM10) | Nothing |
| **A new router** | `other-router` | The screen below | Notification: "Auster is waiting, because this Mac is on a network it doesn't know. If you have a new router, open Auster on this Mac and choose Yes, this is home." |
| **The question,** on opening Auster there | | | "Auster is waiting, because this Mac is on a network it doesn't know. Is this your home network?" and "Choose Yes only at home, after a new router or a move: Auster then answers your devices on this network, and no longer on the old one. Anywhere else, choose No: Auster starts by itself when this Mac is home again." Buttons "Yes, this is home" and "No" |
| After yes | | Comes back by itself | "Auster is starting on this network. Your devices find it again by themselves, in a minute or two. Nothing needs pairing again." If it can't be recorded: "This network could not be recorded, so nothing was changed. In Terminal, `auster network` says why." |
| **Another device has the address:** a copy of this Auster on another Mac, or a device that shouldn't | `announced` is `in-use` | The screen below, or the other Mac's Auster | "Another device on this network is using Auster's address, so your devices can't find this Mac. If Auster was moved here from another Mac, shut that Mac down, or run auster stop there. Auster tries again every minute." |
| macOS doesn't announce the address | `announced` is `failed` | The screen below | "Your devices can't find Auster, because macOS is not announcing its address. Auster tries again every minute. If this goes on for more than a few minutes, restart this Mac." |
| **The Mac and the device on two networks of one home:** the Mac by cable to the provider's box, the phones on a mesh system that is a router of its own; or a guest Wi-Fi | Neither side can tell it | At a scan (`.scan(.silent)`): "The Mac isn't answering this iPhone. Check that it's on the home Wi-Fi, not a guest network, with any VPN off." Later, the screen below | The guide's Help: put both on one network |
| The device is away, on another Wi-Fi or on a VPN; the Mac is off, asleep or logged out; Auster has stopped | Nothing came | **"Can't reach your Mac."** "Auster works at home, with this iPhone on the home Wi-Fi and any VPN off. If that's so, the Mac may be off or asleep, or waiting after a restart: ask whoever set up Auster to log in to the Mac and open Auster there. This iPhone keeps trying." | As today |

- **`in-use` and `failed`** are said in three places: a notification from the check job at its next run, once for each change; `auster
  status`; and an alert when Auster is opened on the Mac, before the page, since that is where the phone sends people. They are read only while
  `door/start` says `serving`, the program `door/bound` names is running (a live process whose command names this data root; the job removes
  the record before each start), and the address served is still the Mac's: during a
  router's outage "restart this Mac" would be wrong.
- `auster status`, `auster open` in Terminal and the check job give **one** way on from another router: open Auster on the Mac, or `auster network`.
- **In the guide, with v0.2.0:** put both on one network; a renamed Mac needs nothing; and "Auster's address is a made-up name ending .local.
  Nobody needs to type it." It is seen in the camera's banner, a browser's address bar and iOS's list of profiles.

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
| OM6 | Under launchd, with the real `dns-sd`: from cable to Wi-Fi and back; Wi-Fi off for a minute and the same address back, with no restart; asleep and awake again; a new name in System Settings; the program killed | By tool on the second Mac, on the day of item 4, under a label of its own, timed by `curl` from the development Mac. A phone in use is looked at once, with OM7 |
| OM7 | A name announced by a Mac on a cable is found by a phone on Wi-Fi | The same day. On 2026-12-16 the development Mac is on Wi-Fi, so OM4 does not show it |
| OM8 | Whether an announcement can be kept to one network port | **2026-12-16, on the development Mac:** `dns-sd -i <port> -P …` registered in 0.7 s and resolved to the right address; it is a documented option (`dns-sd -H`). That a second network hears nothing was not seen, with none at hand |
| OM9 | Whether macOS asks about, or refuses, an announcement started by a program signed as the front door is. Apple's TN3179 says that a launch agent needs the local network permission for it, and Apple's own tools, which OM1 ran through, may be let off | **2026-12-16, on the development Mac:** a program of Go, signed by its linker alone, started by launchd through `/bin/bash` as the front door's job is, started `dns-sd`. Registered in 0.7 s, heard on the network, no window of macOS's and no entry in its record of these permissions; the same with the program built anew. Killed outright, it left no `dns-sd` behind. One Mac, which has developer tools on it: the second Mac's install shows it on another |
| OM10 | What devices are told when the name ends | **The same run:** its records last 240 s, and no word of its end was heard in the 10 s after. So a device that missed the new address can look for the old one for up to four minutes |

## 8. The development Mac's own devices

Its front door was made before this and has devices paired to the Mac's old network name. `door/name` is written there by
hand, once, before the new build is installed (which would refuse without it), with that old name: macOS no longer claims it, so the front door announces it, and the devices come back with their conversations
while the Mac keeps its new name. No code is written for it, since no release has carried a front door. If that Mac is ever given its old name
again, macOS and the front door claim one name: then its devices pair anew instead.

**Done 2026-12-17** (owner: "Yes, install it"), from `6fa103e`, by `driver.sh update --commit … --line release --version v0.1.4`, in 28 s. The name is the
one in the old record `builds/local-name`, from the first install: the front door's own last `door/start` already held the Mac's
new name, which the devices don't know. Then, by tool: the server check passed at 77 tokens a second; the front door announced the
old name and said `announced yes`; the network resolved it to this Mac; the new certificate carries that name alone, under the
authority the devices hold, made 2026-12-09 and unchanged; and the five pairings were kept. **A quarter of an hour later an iPhone
paired on 2026-12-14 came back by itself,** with no new pairing, and was answered at 76 tokens a second. Its page still had the settings it had
kept since before 2026-12-15, so the phone's own store came through too.

## 9. Tests, and done when

| Test | Holds | Mutants |
|---|---|---|
| T269 | The installer writes `door/name` once; an update and a second run leave it; two installs differ; a whole `door/` without it is refused, by an update and by a second paste, and keeps its authority and devices | Made again at an update; made from the Mac's name; the folder made anew |
| T270 | With another LocalHostName the door job starts with the same name, and the certificate's own name is `door/name`'s, also after that is written by hand; with no `door/name` the fault is said | Reads `scutil`; the certificate made again each time; never made again |
| T271 | The stub answers as macOS 27.3's `dns-sd` does, its first lines among it. The arguments are `-i`, the device, `-P`, the name, the type, `local`, the port, the name with `.local` and **the address served**. Its first lines alone, and nothing at all, are each `failed` after the limit, which tests shorten; a working one's silence is not. `yes` and then `in-use` is told; a `yes` starts the count again; the second asking comes 4 to 8 s after the first. TERM, INT, HUP and a listener that fails each end the child. A record that can't be written is logged, and it serves on. No `dns-sd` is `failed` | The child left behind, at each way out; no wait between starts; the words not read; its first lines taken for an answer; no limit; the first `in-use` told; the count never begun again; asked again after 50 s; no `-i`; `-i` after `-P`; another address; ended by the record; the service's line read for the address's |
| T272 | Its address gone at two looks and another port there: it ends, and the job starts it at that port's address and device with the same name and certificate; the same for another address on the same port. Gone at one look, at two not in a row, with no other address, or with only a bridge's or a tunnel's: it stays. A second port gaining an address: it stays. The home port's router seen only at the eighth look, while another port shows another router: served at home, under `any` too, with the trust page. After a move the check job says nothing. The looks are told by the program's log and not by sleeping | One look enough; never; two looks ever; the same port not counted; moved by a new port; ended with nowhere to go; a bridge counted; seven looks; another router believed at once; compared with the engine's address |
| T273 | `auster status`, the check job's notification and the app's alert for `in-use` and `failed`, once and not every time; nothing while the front door doesn't serve, its program is gone, or its address has left the Mac; `--any`'s words name the announcement | Each sentence left out; said at every run; read when not serving; a program gone believed; `failed` said in an outage |
| T274 | Another router: nothing is served; `door/start` says `other-router` before the check job is told; it says so at that look, with the engine up or down and with no probe made, once, and `S_NOT_HOME` is not said after it; with a battery, a second look ten minutes on says nothing, one three hours on does, and a time at home between starts it again. The Mac's app asks; yes records the router under the lock and the server starts; `No`, a closed window, an error, another router by then, and an update under way record nothing. Under the rule `any` nothing is asked | Served before the answer; no answer taken for yes; the check job told first; said at the next look only; said at once with a battery; at any second look; twice, as the front door's and then the engine's; recorded without the lock |
| `phone/test` | Every fault of the network gives the one new text; the scan's silence names a guest network; the app's source holds no look-up of its own (`getaddrinfo`, `CFHost`, `NWBrowser`, `NetService`) | The old text kept; a look-up added |

Tests never run the real `dns-sd`. **Done when:** these are green with every mutant seen red, and the whole suite; the Mac is renamed
in System Settings, and moved from Wi-Fi to a cable and back, with a paired phone in hand, and the phone goes on with its conversations there; the guide and `docs/api.md` say what is true: `site/pages/devices.html` and `use.html` change with v0.2.0's guide, since they are right for v0.1.4.

**Going back:** an older door job passes over `door/name`, makes the certificate for the Mac's name with the same key, and serves there. Devices paired since lose it until the next update brings the address back. An older `auster` and check job take `other-router`, `name` and the new values in
`_update/engine` for records that don't read, and say the general words, until the older door job's next start, within a minute, writes its own. That is why it comes before the first
other household.

## 10. Decisions

| | Question | Recommended |
|---|---|---|
| OA1 | Before the devices' session of 2026-12-18, or after it | **Decided (owner, 2026-12-16): "Yes before the install".** Whatever is paired that day would otherwise pair again. OA4's question goes with it, since the notification sends people to it |
| OA2 | Auster's address | `auster-` and six random characters, never typed by anyone: the codes carry it |
| OA3 | Whether a device says that the Mac has a new name | No: nothing has changed for the person |
| OA4 | A new router | Asked at the Mac, with a button; never taken for home by itself, since a network that isn't home is a stranger's |
| OA5 | A portable Mac at a cafe | Said at a look three hours or more after the first, and asked whenever Auster is opened; a Mac without a battery says it at once |

## 11. Review corrections (a build in a scratch copy, 2026-12-16)

The plan was built whole, T269 to T274 and the question of OA4 among it, in a copy of the repo: 252 test files, four of them red from
their own fixtures and then green alone; the new tests' 29 mutants and 112 of the tests it touched red; `phone/test` green. Nothing of it
ran under launchd, with the real `dns-sd`, or on a device. What it found, each now in the section named:

| | Was | Is | Where |
|---|---|---|---|
| 1 | The app is told `NSURLErrorCannotFindHost` | Never: a time-out (and see 10) | 3, 4, OM5 |
| 2 | The check job compares with the engine's address: after every move it would say devices can't reach Auster | With `door/start`'s, and only once that has left the Mac | 3, T272 |
| 3 | The program ends whenever its address is gone | Only with another to go to | 3, T272 |
| 4 | `not-home` taken for a new router | Another router seen, after up to eight looks | 3, T272, T274 |
| 5 | Told within a minute or two, by a job that runs every four hours | The door job has it look, once, on the change | 3, T274 |
| 6 | `Name in use` reaches `door/start` | `door/bound`, the program's own | 3, T271 |
| 7 | A child left behind looks like another Mac | Ended on every way out; a first claim asked again | 3, T271 |
| 8 | `door/name` among the files that make `door/` whole | Apart: refused, nothing deleted | 3, T269 |
| 9 | The new name at the next opening, from a name read once at the start | At the front door's next start, as today | 2 |

### Four lenses, the same evening

Correctness and architecture, security and network facts, words and ease, and the test plan, each on its own, against `0f4bd0c` and the
trial build. Every verdict was build-ready with fixes, and no path was found that loses a household's pairing. Beyond the rows above:

| | Found by | Was | Is |
|---|---|---|---|
| 10 | Words | Two texts on the device, one for a Mac that is there without Auster | That one could hardly be seen: the name goes with the front door. One text, true in every case |
| 11 | Security | Whether macOS lets a program signed only by its linker announce anything | Measured under launchd: it does (OM9) |
| 12 | Correctness, seen red | One router seen, and the home port's not yet: taken for a new router | Up to eight looks while any port's router is unseen |
| 13 | Correctness | `not-home` for both cases, so that a Mac with no router was asked about a new one, and one with its engine down was told four hours on | A code of its own, `other-router` |
| 14 | Correctness, security | A virtual machine's bridge counts as another address | Only the ports the job would walk |
| 15 | Security | "30 s without a word": a working `dns-sd` is silent after its first | From its start to its first word |
| 16 | Security | "Another Mac is running this same Auster", which any device can cause | What is known, and what to do if it was moved |
| 17 | Tests | 13 mutants of the lens's own lived through the trial build's tests, and the stub refused `-i` | Section 9 written anew |
| 18 | Words | A notification at every cafe; "Auster has stopped" | OA5; "is waiting" |

**Taken out again as more than the release needs:** asking macOS for the Mac's name each minute, and that name in the browser's profile (both
of the first fold). **Declined:** `Strict-Transport-Security`, which holds for every port of a name and so would close the plain page where a
browser's first steps are, for a way in that the app replaces; an authority kept to the one name, since an older door job makes its
certificate for the Mac's own; the engine's job looking eight times, since a minute's wait there is today's. **Known and left:**
`auster pair` under way while the Mac moves shows a code with the old IP address, and is begun again; a network drive on a cable of its own costs a start away from home eight seconds; a port
added to the Mac while the front door runs is followed from its next start; and under `any`, away from home, the app's words still
speak of home.

**The reader of the fold** (the same evening) found two blockers in its text, a new address on the same port left out, and a rule for the
check job that its own order could not keep, and gave the rules of section 3 that stand there now.

**Texts that change with the build:** `front-door.md` (FD2, FD4, the records of section 9a), `home-network.md` (2.3), `phone-app.md` (section 5's words, and
section 6 on a new name), `docs/conventions.md`, `docs/api.md`.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-16 | 0, the draft | none yet | written from the code; OM1 to OM3 measured | Opus 5.5 | Auster `096f5da` | drafted, not checked |
| 2026-12-16 | 1a, a builder | the plan built whole in a scratch copy, its tests and mutants run | one agent; its three blockers checked in the code, folded the same evening; OM5 and OM8 measured | Opus 5.5 | Auster `885a49d` | build-ready with fixes, folded in section 11 |
| 2026-12-16 | 1b, four lenses | correctness and architecture; security and network facts; words and ease; the test plan | four agents, each on its own; OM9 and OM10 measured at the fold; the choices among their corrections made at the fold | Fable; the fold Opus 5.5 | Auster `0f4bd0c` | build-ready with fixes, folded in section 11 |
| 2026-12-16 | 1c, the fold read | one reader, as the builder would | one agent; its blockers checked in the code and folded | Fable; the fold Opus 5.5 | Auster `03c7430` | build-ready with fixes, folded in section 3 |

Key paths: `common/auster-door`, `common/auster`, `common/auster-check`, `common/auster-engine`, `common/driver.sh`, `common/frontdoor.src`, `door/main.go`,
`door/pages.go`, `door/routes.go`, `phone/Auster/Model.swift`, `tests/stubs/`, `site/pages/devices.html`, `docs/api.md`.
