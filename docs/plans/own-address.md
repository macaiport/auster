# An address of Auster's own

> **Status: drafted 2026-12-16, not yet checked; nothing here is built.** `SPEC.md`, item 2d, on the way to v0.2.0. Asked for by
> the owner that day, after both Macs had been given new names in System Settings and the app on a phone had "failed to
> connect": "Why would the prior convos be tied to the network name and not the user. We keep the name and we found a fault we
> need to design for. The system needs to be able to handle a change like this in the wild and detect it an explain what's going
> on to the user". Code is cited by function, read at `096f5da`. Decisions carry the prefix OA, measurements OM.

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

**A second fault of the same kind, read in the code:** when the router gives the Mac another IP address, the front door stays on
the old one until someone types `auster restart` (`common/auster-check`, `S_ADDRESS`). The check job finds it within hours, not
minutes.

**Does it ship?** (1) It stays: the app, the codes and the certificate all rest on the address. (2) It has to come **before any
other household pairs**: changing the address later is this same fault, done by Auster to every device at once. (3) Smaller was
weighed in section 6.

## 2. What it does

1. **Auster has an address of its own,** made once at the install: `auster-` and six random letters and digits, as
   `auster-k7m3qd.local`. It says nothing about the household and never changes. The Mac's name is a label, shown to people and
   used for nothing else.
2. **The front door announces it** on the network, for as long as it serves.
3. **It follows the Mac's IP address by itself.**
4. **What can still go wrong is found and explained,** on the Mac and on the device (section 4).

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
- **A new IP address:** the program looks at the Mac's addresses every ten seconds. When its own is gone at two looks in a row it
  ends, and launchd starts the job again, which finds the new one by the rule of today (`home_address`), recorded router and all.
  `S_ADDRESS` stays for the case where that fails.
- **`builds/local-name`** and `au_status_name` go, with `auster network`'s sentence on the name, since nothing depends on the
  Mac's name any more.

## 4. What is found, and what is said

| What happened | How it is known | On the device | On the Mac |
|---|---|---|---|
| The Mac has a new name | Nothing to find: nothing depends on it | The new name, at the next opening | Nothing |
| The Mac has a new IP address | The front door's own look | At most a short "Can't reach your Mac", then it goes on | Nothing |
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
| OM4 | A real phone or tablet finds it | To be done: one link opened on the owner's phone |
| OM5 | What the app is told when the name is not found, and when it is found and nothing answers | In the simulator, at the build |
| OM6 | Two Macs claiming it; the Mac asleep and awake again; a new IP address | The first with the second Mac on the day of item 4; the others by tool |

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
| T272 | Its address gone at two looks: it ends; at one look: it stays | One look enough; never |
| T273 | `auster status` and the check job's notification for each row of section 4, once and not every time | Each sentence left out; said at every run |
| `phone/test` | The two errors give two texts; a new name of the Mac is shown at the next opening, with the conversations | The texts swapped |

Tests never run the real `dns-sd`. **Done when:** these are green with every mutant seen red, and the whole suite; the Mac is renamed
in System Settings with a paired phone in hand, and the phone goes on with its conversations there; the guide and `docs/api.md` say what is true.

**Going back:** the job reads the Mac's name again, and devices paired since pair once more. That is why it comes before the first
other household.

## 10. Decisions

| | Question | Recommended |
|---|---|---|
| OA1 | Before the devices' session of 2026-12-18, or after it | **Before:** whatever is paired that day would otherwise pair again |
| OA2 | Auster's address | `auster-` and six random characters, never typed by anyone: the codes carry it |
| OA3 | Whether a device says that the Mac has a new name | No: it shows the new one, and nothing has changed for the person |

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-16 | 0, the draft | none yet | written from the code; OM1 to OM3 measured | Opus 5.5 | Auster `096f5da` | drafted, not checked |

Key paths: `common/auster-door`, `common/auster`, `common/auster-check`, `common/driver.sh`, `door/main.go`, `door/net.go`,
`door/routes.go`, `door/trust.js`, `phone/Auster/Code.swift`, `phone/Auster/Model.swift`, `site/pages/devices.html`, `docs/api.md`.
