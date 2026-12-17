# An address of Auster's own

> **Status: drafted 2026-12-16, not yet checked; nothing here is built.** `SPEC.md`, item 2d, on the way to v0.2.0. Asked for by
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
name the next time it opens, as it does today (`Model.called`).

## 3. How

- **`door/name`**, `auster-record 1`, a tab, the name without `.local`. Written by the installer with the rest of `door/`
  (`common/driver.sh`, the step that makes it), from `openssl rand`, in the alphabet of `tools/mint-id`. Since `door/` is left out
  of backups, a Mac restored from one gets a new address together with its new authority, and pairs again, as today.
- **The door job** (`common/auster-door`, step 3) reads `door/name` in place of `scutil --get LocalHostName`. The certificate
  names it (FD4, else unchanged). Absent or unreadable: fault `name`, a code of its own in `door/start`.
- **The announcement** is Apple's `/usr/bin/dns-sd -P Auster _auster._tcp local <https port> <name>.local <address>`, started by the
  front door's program as its child once its listeners are open, and ended with it. The program reads what it says: registered, or
  `Name in use`, or an error. It starts it again when it ends by itself, at most once a minute. **This changes FD2's "no Bonjour"**
  for an announcement only; the front door still looks nothing up.
- **The codes** of `auster pair`, the trust page, `auster open`, the server check and the installer's `Address` line use it. The app
  needs no change to pair: it takes any `.local` name.
- **Another connection or IP address:** the program looks at the Mac's addresses every ten seconds. When its own is gone at two looks
  in a row it ends, and launchd starts the job again, which finds the Mac's address on the home network by the rule of today
  (`home_address`: each wired or Wi-Fi port in macOS's order, the recorded router behind it). The name is then announced at the
  new address. While its own address is there it stays, so a cable plugged in beside Wi-Fi moves nothing, and an answer under way is not
  cut. `S_ADDRESS` stays for the case where that fails.
- **No network for a while** (the router restarting): the job waits and looks once a minute, as today. The engine listens on
  `127.0.0.1` alone; whether it stays loaded meanwhile is read at the check.
- **Another router behind the Mac's port:** `not-home`, as today, since a Mac carried to a cafe must not serve there by itself. New is that
  the door job has the check job look at once, not within four hours, and that the Auster app on the Mac asks: "This
  Mac is on a network Auster doesn't know. Is this your home network?", with "Yes, this is home" and "Not now". Yes does what `auster network`
  and `auster restart` do. Only a person at the Mac answers it, and no answer is no.
- **Two networks at once** (a cable to one router, Wi-Fi to another): the recorded one is served, as today. Whether `dns-sd` can
  be kept to that port, or tells the other network too, is OM8.
- **`builds/local-name`** and `au_status_name` go, with `auster network`'s sentence on the name, since nothing depends on the
  Mac's name any more.

## 4. What is found, and what is said

| What happened | How it is known | On the device | On the Mac |
|---|---|---|---|
| The Mac has a new name | Nothing to find: nothing depends on it | The new name, at the next opening | Nothing |
| A cable pulled out or put in, Wi-Fi on or off, a new IP address | The front door's own look | At most half a minute or so of "Can't find your Mac", then it goes on (OM6) | Nothing |
| **A new router** | `not-home` at the door job's start | "Can't find your Mac on this Wi-Fi" | A notification within a minute or two: "Auster has stopped, because this Mac is on a network it doesn't know. If this is home, open Auster and say so." Then the question |
| **The Mac and the device on two networks of one home:** the Mac by cable to the provider's box, the phones on a mesh system that is a router of its own; or a guest Wi-Fi | Neither side can tell it from a Mac that is off | "Can't find your Mac on this Wi-Fi", with "or on a guest network" among the reasons, at the first scan too (`.scan(.silent)`) | The guide's Help: put both on one network |
| **Two Macs with the same Auster,** after everything was moved to a new Mac and the old one is still on | `Name in use` | It stays with the Mac that had it first | A notification and `auster status`: "Another Mac on this network is running this same Auster. Devices reach that one. Turn Auster off there, with `auster stop`, and this one takes over." |
| macOS refuses the announcement, or it fails | The child's words, or its end | "Can't find your Mac on this Wi-Fi" | A notification and `auster status`: that devices can't find Auster, and what to try |
| The device is on another Wi-Fi or a VPN, or the Mac is off | No such name (`NSURLErrorCannotFindHost`) | **"Can't find your Mac on this Wi-Fi.** It may be off or asleep, or this iPhone may be on another network. If a VPN is on, turn it off at home." | Nothing |
| The Mac is there and Auster is not | The name is found and nothing answers (`NSURLErrorCannotConnectToHost`, a time-out) | **"Your Mac is there, but Auster isn't answering.** Ask whoever runs the Mac to look at it." | As today |

Words for people are checked with the rest of the plan. Whether iOS gives the two errors apart in these cases is OM5.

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
| OM5 | What the app is told when the name is not found, and when it is found and nothing answers | In the simulator, at the build |
| OM6 | Two Macs claiming it; the Mac asleep and awake again; from cable to Wi-Fi and back, with a phone in use, timed | With the second Mac and a cable, on the day of item 4 |
| OM7 | A name announced by a Mac on a cable is found by a phone on Wi-Fi | The same day. On 2026-12-16 the development Mac is on Wi-Fi, so OM4 does not show it |
| OM8 | What `dns-sd` announces when the Mac is on two networks | By tool, if a second network is at hand |

## 8. The development Mac's own devices

Its front door was made before this and has devices paired to the Mac's old network name. `door/name` is written there by
hand, once, with that old name: macOS no longer claims it, so the front door announces it, and the devices come back with their conversations
while the Mac keeps its new name. No code is written for it, since no release has carried a front door.

## 9. Tests, and done when

| Test | Holds | Mutants |
|---|---|---|
| T269 | The installer writes `door/name` once; an update and a second run leave it; two installs differ | Made again at an update; made from the Mac's name |
| T270 | With another LocalHostName the door job starts with the same name and the same certificate; with no `door/name` the fault is said | Reads `scutil`; the certificate made again |
| T271 | The program starts the announcer (a stub) with the name, the port and the address, ends it when it ends, starts it again once a minute at the most; `Name in use` and an error each reach `door/start`'s reader | The child left behind; no limit; the words not read |
| T272 | Its address gone at two looks: it ends, and the job starts it at the other port's address with the same name and certificate; gone at one look: it stays; a second port gaining an address: it stays | One look enough; never; moved by a new port |
| T274 | Another router: nothing is served, the check job is told at once, and the Mac's app asks. Yes records the router and starts the server; "Not now", a closed window and no answer record nothing. Under the rule `any` nothing is asked | Served before the answer; no answer taken for yes; told at the next check only |
| T273 | `auster status` and the check job's notification for each row of section 4, once and not every time | Each sentence left out; said at every run |
| `phone/test` | The two errors give two texts; a new name of the Mac is shown at the next opening, with the conversations | The texts swapped |

Tests never run the real `dns-sd`. **Done when:** these are green with every mutant seen red, and the whole suite; the Mac is renamed
in System Settings, and moved from Wi-Fi to a cable and back, with a paired phone in hand, and the phone goes on with its conversations there; the guide and `docs/api.md` say what is true.

**Going back:** the job reads the Mac's name again, and devices paired since pair once more. That is why it comes before the first
other household.

## 10. Decisions

| | Question | Recommended |
|---|---|---|
| OA1 | Before the devices' session of 2026-12-18, or after it | **Decided (owner, 2026-12-16): "Yes before the install".** Whatever is paired that day would otherwise pair again. That holds for the address, the announcement, following the Mac's connection, and the words; OA4's question at the Mac may follow the session, before v0.2.0 |
| OA2 | Auster's address | `auster-` and six random characters, never typed by anyone: the codes carry it |
| OA3 | Whether a device says that the Mac has a new name | No: it shows the new one, and nothing has changed for the person |
| OA4 | A new router | Asked at the Mac, with a button; never taken for home by itself, since a network that isn't home is a stranger's |

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-16 | 0, the draft | none yet | written from the code; OM1 to OM3 measured | Opus 5.5 | Auster `096f5da` | drafted, not checked |

Key paths: `common/auster-door`, `common/auster`, `common/auster-check`, `common/driver.sh`, `common/app/`, `door/main.go`, `door/net.go`,
`door/routes.go`, `door/trust.js`, `phone/Auster/Code.swift`, `phone/Auster/Model.swift`, `site/pages/devices.html`, `docs/api.md`.
