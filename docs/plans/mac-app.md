# Auster's window on the Mac

> **Status: a draft, planning only, written 2026-12-11** on the owner's "Yes, plan it". **Not checked:** it is checked (`check it`)
> just before it is built, and nothing is built from it before. It is built when `SPEC.md`'s order reaches it (phase 7, "the
> launcher window"), unless the owner reorders; section 12 puts that question (MW11). It is the plan that `app.md`, section 12,
> and `history.md`, section 13, leave to "the Mac app's own plan". Code is cited by function name as it stands at `b4f408f`.
> Facts read from Apple's pages are dated and not measured; section 3 measures first.

## 1. Why, and what decides

Everything a household does at the Mac today, it types. The owner, 2026-12-11: "ultimately auster pair will be a button in the
app interface on the server when we get to make this easy to use, at least in my mind, so we need to think of what the context
of that button will be as well". The concept sketched a window on 2026-11-25 (`docs/concept.md`, "Launcher"): installed
recipes, model status, a headroom meter, key status, a menu-bar presence, an update check. Keys have since given way to pairing
and accounts (`front-door.md`), and the window is planned here on what is built.

**What decides is the ease check** (section 10): someone in the household who is not the owner adds a device for a person,
renames one, removes one and stops and starts Auster, from what the window says alone, with Terminal never opened. A window
that passes every test and fails this is not released.

## 2. What it is

One app on the Mac, **Auster**, in the place and under the identifier of today's `~/Applications/Auster.app`, which it
replaces. Opened, it shows a window: whether Auster is running, a button to the chat, a button to add a device, and the people
and their devices. It runs as the Mac's own user, as Terminal does, which is who the admin is (`front-door.md`, section 8).

- **It holds screens and words, and no logic.** Every button runs the `auster` command in the data root and shows what it
  answers, so there is still one place that knows how (`app.md`, section 1). Nothing the window does can't be typed.
- **It is never a page the front door serves.** The Mac's own browser's credential is sent to every server on 127.0.0.1,
  another macOS user's and a sandboxed app's included (`front-door.md`, as-built header, deviation 4), and the chat page is
  reached from every device (`history.md`, section 5b). So the admin's buttons are in an app, not in a browser.
- **Terminal keeps every command,** at the Mac and over SSH. The window adds a way; it takes none away.
- It has no account, no server of the project's, and sends nothing anywhere.

## 3. What is known, and what is measured first

**Known, from the source** (`common/auster`):
- The data root is `$HOME/Library/Application Support/Auster` and nowhere else (`au_identity`), so the app needs no setting to
  find it. Today's app already runs `bin/auster` from there when double-clicked (`app.md`, section 3; released in v0.1.0).
- `auster pair` already hands its codes to a window program over a pipe: the words' lines, then the link, and the program
  answers `up` once they are on the screen (`au_win_open`, `au_win_send`, `AU_WIN_JS`). It learns of the trust and the pairing
  from marks beside its session, and a closed window ends it and its codes (`au_cmd_pair`, `au_win_closed`).
- Questions are read from the terminal, or from the file `AU_TTY` names in the tests (`au_ask`). With neither, a command says
  "Auster needs a terminal to ask its questions." and stops.
- The commands exit 0 when done, 1 when refused, 2 for usage or a label Auster does not take (`auster_main`, `au_cmd_pair`).

**Read on 2026-12-11, not measured** (Apple's developer documentation):
- App Sandbox is required for the Mac App Store ("App Sandbox"). The pages read do not say what a sandboxed app may run
  outside its container. `app.md`, section 12, already rules the Mac App Store out, so the window is not sandboxed, and the
  sandbox is not measured: no answer would change the build.
- The first time an app asks to send notifications, the system asks the person, once ("Asking permission to use
  notifications"; the page does not name macOS).
- A menu-bar item is a `MenuBarExtra` scene, from macOS 13; an app that shows only there is ended when the person removes the
  item ("MenuBarExtra").
- What a signed app changes is in `app.md`, section 12, read 2026-11-28 and still unmeasured: a compiled launcher, a release
  file, and App Management, under which only software of the same developer team may replace a notarized app.

**Measured first.** Each changes the build; nothing else is measured.

| | Measured | Where | Decides |
|---|---|---|---|
| MM1 | An app that is not sandboxed, with the hardened runtime, signed ad hoc, runs a copy of `bin/auster status` as its child against a made-up home folder, then once against the real one with the owner at the Mac: whether every reader works (`launchctl print`, `pmset`, the records), and what macOS asks | The development Mac | Whether the shape of section 6 holds at all |
| MM2 | The same app runs `auster restart`, whose server check asks the front door at the Mac's own address on the home network (`au_server_check`): whether macOS asks about the local network on behalf of the app, and what a no does to the check | The development Mac, the owner at it | Whether Start and Restart can be buttons as they are, need words first, or stay in Terminal |
| MM3 | How long `auster status` takes | The development Mac | How often the window may ask (section 7) |
| MM4 | `app.md`, section 12's measurements 1, 2 and 4: a notarized app in `~/Applications` replaced by bash, by bash under launchd, and by the app itself; what the person sees | Once the owner's LLC's account exists | How the update replaces the app (section 8), and how `auster remove` takes it out |

MM1 to MM3 need no account. MM4 waits for it, with `SPEC.md`'s item 2.

## 4. What a household meets at the Mac today, and where each goes

From `au_usage`, `auster_main` and the installer's questions (`common/driver.sh`, `au_step6_question`, `au_device_name`), every
command and question from install to removal. "Planned" marks commands of plans not yet built.

| Today | What it asks | In the window |
|---|---|---|
| The installer line, pasted | Keep awake? How many people? The first device's name | **Stays in Terminal.** The window comes with the install, so it cannot run it. A downloaded installer is `app.md`, section 12, item 5, not this plan |
| `auster open` | Nothing | **Home: Open the chat** |
| `auster status` | Nothing | **Home and People,** as state (section 7); its full text under "What Terminal says" |
| `auster pair [account [label]]` | Nothing today. With `history.md`: whose device, then the number | **Home: Add a device** (section 5) |
| `auster device rename`, `device revoke` | Which device, by number; the new label | **People:** Rename, Remove, on each device |
| `auster device confirm` (planned, `history.md`) | Which device; its number | **People:** "Type its number" beside a device that waits |
| `auster account add`, `account remove` | Which account; a yes | **People:** Add a person; Remove, on each person |
| `auster stop`, `start`, `restart` | Nothing | **Home:** Stop, Start; Start again when the state is broken (MM2) |
| `auster update` | Its questions, in a Terminal window it opens at the Mac (`au_cmd_update`) | **Upkeep: Update,** which runs it as it is: the Terminal window opens and asks, as today (MW9) |
| The update-waiting notification (U7; `v0.1.md`, D3.5) | Nothing | **Unchanged,** the check job's. Upkeep says the same while one waits |
| `auster report` | Nothing | **Upkeep: Make a report,** shown in full with its own closing words |
| `auster provider`, `provider off`, caps, tools for each person (planned, `agents-and-escalation.md`) | Five steps (its ease check) | **A screen of its own, built with that plan,** not this one (section 5) |
| `auster history off`, `on`, `restore` (planned) | To be settled there | **Stays in Terminal** until that plan is built and asks for more |
| `auster network`, `network --any`, `--home` | A yes, for `--any` | **Stays in Terminal:** a MacBook's owner, rarely, and its warning is long. Home says in a sentence when the rule is `any` |
| `auster people <n>` | A yes, in the driver it fetches | **Stays in Terminal:** rare, and it runs the fetched installer, which asks on a terminal |
| `auster rollback`, `unhold`, `cleanup`, `verify`, `update --retry` | A number, a yes | **Stay in Terminal:** for someone following the guide or the project's advice after a failure. The window shows `auster status`'s own sentences, which name them |
| `auster remove` | Two yeses | **Stays in Terminal.** It deletes the app that would ask, and what a signed app allows there is MM4's. Upkeep says how; dragging the app to the Trash removes the window and leaves Auster running, and the guide is to tell that |
| `auster app` | Nothing | **Goes away** once the app is a release file (section 8) |

## 5. The screens, and their words

One window, three places in its sidebar, and one sheet. Words are plain, name no command, and are given the guide's word pass
before they are built. "Auster" is the server and the app both; "this Mac" is the machine.

**Home**

| When | Words | Buttons |
|---|---|---|
| Serving | "Auster is running." Under it: "It answers up to N people at a time." | **Open the chat** (Return), **Add a device**, Stop |
| Stopped by the household | "Auster is stopped. Nobody's device gets an answer until it is started." | **Start** |
| Stopped by Auster (`open`) | "Auster stopped itself, because it answered a request it should have refused." | Start and check again; What Terminal says |
| Starting | "Auster is starting." | None; it looks again by itself |
| Not at home | "This Mac isn't on its home network, and Auster only runs there." | What Terminal says |
| Anything else that is not serving | "Auster isn't running, and it needs a look." | Start again; What Terminal says |
| The Mac sleeps | A line under any of these: "This Mac goes to sleep after N minutes, and a sleeping Mac answers nobody." | |
| An update waits | A line: "An update is waiting." | Update, which goes to Upkeep |
| Not installed, or an Auster too old or too new for the app | "Auster isn't installed on this Mac." / "Update Auster to use this window." / "Update this app to use this window." | None that act |

Add a device is grey, with its reason beside it, whenever `auster pair` would refuse: stopped, not at home, starting.

**Add a device** (a sheet over the window). The order is bash's, the one `history.md`, section 5b, sets: the code, then whose
device, then the number. The window draws each step as `auster pair` reaches it, so a window built before that plan shows the
first and last alone.

1. **The code, at once.** The first code with the words `auster pair` sends with it today ("On the device, point the Auster
   app at this code and hold it there. No app? Point the Camera at it, and tap the link it shows."), then the second by
   itself. The words stay bash's own, so the Terminal and the window never differ. Cancel, or closing the sheet, ends the
   codes.
2. **Whose device** (with `history.md`). "Whose is it?" A button for each person, **Someone new** with a name to type, and
   **Leave it shared**, under which: "Nothing said on a shared device is remembered or carried to other devices."
3. **The number** (with `history.md`, for a person). "Sam's iPhone shows a number. Type it here." Four digits. Wrong: "That
   is not the number." After three, the words on removing the device.
4. **Done.** "Sam's iPhone is paired." A link: "Not the device you meant? Remove it."

**The button's context.** On Home it starts with nobody named, as `auster pair` alone does. On People, **Add a device** under
a person's name runs `auster pair NAME`, which skips step 2. Nowhere else: not in the chat page, for section 2's reason.

**People**

Each account as `auster status` lists it, the household first as **Shared devices**, with under it the same sentence as step 2.

| Row | Shows | Buttons |
|---|---|---|
| A person | The name | Add a device; Remove: "Remove Sam? Sam's 2 devices stop working with this Mac at once." Remove, Cancel |
| A device | Its label, its kind, "paired 4 December", "last used 10 December" or "not used yet" | Rename (a field); Remove: "Remove Sam's iPhone? It stops working with this Mac at once. Pairing it again brings it back." |
| A device that waits (with `history.md`) | "Waiting for its number" | Type its number |
| The foot | | Add a person (a name) |

"Remove" stands for Terminal's "revoke": a household removes a phone, and the sentence says what follows.

**Upkeep**

- The version, and when the last check for an update was made; while one waits, `auster status`'s own lines for it, and
  **Update**, with "A Terminal window opens and asks before it changes anything."
- **Make a report**: the report in full, then `auster report`'s own words that nothing was sent and where the file is.
- "Auster's model and engine are left out of Time Machine; they are fetched again after a restore." A fixed sentence: no
  record or command holds whether that is so on this Mac (`backup.md`, exit criterion 3), and the window adds none.
- **What Terminal says**: `auster status`'s text as it is, to read or copy.
- "To do more, or to remove Auster": one sentence that Terminal has the rest, with the two words to type, `auster remove`.

**The provider, later.** When `agents-and-escalation.md` is built, its five steps (the provider, the key, the cap, who may
use it), each person's cap, the month so far and Off become a fourth place. The key goes to `auster provider` on its standard
input, never as an argument (its T213). That screen is designed and checked with that plan.

**Not shown:** a meter of memory in use. `auster status` and `auster report` hold the Mac's memory, the GPU limit and the
people at a time, and nothing live; a meter would need something new on the server, and nothing in section 1 needs it.

The look: the system's own fonts, colors and controls, light and dark, at every text size, read by VoiceOver, every button
reachable from the keyboard; the icon from `docs/brand/app-icon/`.

## 6. Where it runs, and how it talks to Auster

| Shape | For | Against |
|---|---|---|
| **A. A native app (SwiftUI) that runs `auster` and reads what it prints** | One place knows how. The readers, the ownership rule and the newer-format rule stay bash's. Terminal, SSH and the window can never disagree | `common/auster` must say its state in a form a program reads, and take answers from a pipe |
| B. A native app that reads the records itself | No change to bash | A second reader of every record of `front-door.md`, section 9a, and D3.1, with their rules, in another language; and a second writer if it acts. The thing `app.md` was built to avoid |
| C. A menu-bar item alone | Always in sight | No room for people and devices or a code; it must run from login, one more entry under Login Items; removing the item ends it (section 3) |
| D. More windows drawn by bash through `osascript`, as the codes' window is | Nothing compiled, no account | Text fields, lists and their accessibility written by hand in a string of JavaScript in a bash file, with no test of the look |
| E. A with C | The concept's "running" in the menu bar | C's costs, for a state the check job already notifies when it changes |

**Recommended: A** (MW1), with no menu-bar item in its first build (MW5).

**What the commands give the app,** all under one new word, `--app`, as `open --app` already is the app's own way in:

1. **`auster status --app`: the state as lines of a key, a tab and a value,** made the way `auster report` makes its lines
   (`au_rep_add`), every value matched before it is written. Its first line is its format, `auster-app 1`. Then: installed
   or not; what serves (build, people, context); stopped and why; the engine's and the door's last start, by their codes; the
   check job's last probe; the network rule; the sleep setting; the update's word and versions; whether `auster pair` would
   refuse and by which code; each account (id, kind, label) and each device (id, account, kind, label, paired, last used). A
   list of its fields is kept as `docs/report-fields.tsv` is, and a test holds the command to it.
2. **Questions on a pipe.** Under `--app`, `au_ask` writes a line naming the question (an id, then bash's own prompt) and
   reads the answer from standard input, never from `/dev/tty`. The window knows a few ids and asks them in its own words; an
   id it does not know it shows with bash's prompt and a field, and it never answers one by itself. The end of the input is a
   no. Of the eight places `common/auster` asks a question today (three through `au_ask`, five through `au_yes`), the
   window's commands meet three: which device or account (one place serves both), the new label, and the yes to removing an
   account; `history.md` adds pairing's.
3. **Codes on the same pipe.** Under `--app`, `au_code_show` has a third way beside `window` and `text`: the lines and the
   link go to standard output in the form `au_win_send` already uses, and the app answers `up`. No `osascript`, no terminal.
4. **A device or an account by its id.** Under `--app` the argument that is a label in Terminal is an id from `status --app`,
   so two devices with one label can never be confused, and nothing the person typed chooses a record.
5. **Exit codes as they are,** and sentences as they are. The window greys what `status --app` says would refuse, with its
   own words; a refusal that comes anyway, in a race, is shown in bash's sentence under "Auster says".

**What it costs in `common/auster`:** one new function for item 1, of the size of the report's; a second source in `au_ask`
and an id at each of those three places; a third branch in `au_code_show`; an id taken in `au_device_pick` and
`au_account_find`; `--app` in `auster_main`. An estimate, to be counted at the check: about 150 lines, with their tests. It
changes nothing a person in Terminal sees.

**How the app runs a command:** `/bin/bash` with the path of `bin/auster` in the data root and the arguments as an array,
never through a shell's `-c`, with an environment of its own making (`HOME`, a fixed `PATH`). A name the person types is one
argument; bash matches it (`AU_RE_LABEL`) and its refusal is shown. The app writes nothing in the data root itself.

**Versions.** The app's version is its own, from 1.0 (today's `common/app/Info.plist` carries none). An Auster that does not know
`--app` exits 2 through its usage; a format above the app's own is not read. Each gets its sentence on Home.

## 7. What it shows of the server's state

Only what `status --app` holds, which is what `auster status` already reads: running or not and why; the build and how many
people at a time; devices and accounts; the update's state; the sleep setting; the network rule. Backups and the provider are
in section 5. **Nothing new on the server's side** but the one command.

**When it asks:** when the window opens or comes to the front, after each action, and on a timer while the window is in
front, whose interval MM3 sets. Never while the window is closed: the check job watches the server and notifies
(`v0.1.md`, D3.5), and the window sends no notification of its own, so macOS asks nothing about them (MW10).

## 8. How it is delivered and signed

- **Source in this repo, in `mac/`,** in Swift 6, with Apple's own frameworks and nothing else, as `phone/` is
  (`phone-app.md`, section 9). No team, certificate or host name in the repo; the team is given when building.
- **The identifier stays `local.auster.app`** (owner, 2026-11-28; `app.md`, section 12), beside the phone app's
  `local.auster.mobile`. Test builds use `local.auster.mactest`, so that the development Mac's own installed app and its
  permissions are never the test's (MW6).
- **Signed with the Developer ID of the owner's LLC's account and notarized** (MW7), which waits on the D-U-N-S number
  (`SPEC.md`, item 2). Until then it is built and tested on the development Mac, signed ad hoc, and no household gets it.
- **It replaces today's `Auster.app`,** in the same place. The script app becomes the compiled one; `auster open --app` and
  the four files of `common/app/` stay in the tree for one release, for a rollback.
- **A release file, not part of the tree** (`app.md`, section 12, item 2): a zip of the stapled app, attached to a release,
  with its address and sha256 recorded in the tree in a later commit, as the engine's are. The installer and the update fetch
  it, check the sha256, and put it in place whole, by the app's step (`au_app_put`) or by the way MM4 finds. A fetch that
  fails leaves the app that is there, says so in one sentence, and never stops the install or the server.
- **Updating a notarized app** is MM4's: if bash may not replace it, the app replaces itself when `bin/auster` asks it to
  (`app.md`, section 12, item 3). The app changes rarely, since the logic is not in it.
- **An update never adds the app to a Mac whose person removed it** (`app.md`, section 5), and that rule stays.

## 9. Tests

**Two places,** as the phone app has. What bash gains is tested in `tests/run.sh`, with no Xcode: under `/bin/bash` 3.2, the
stubs, and the committed front door (`tests/door-helpers.sh`). The app is tested by `mac/test`, which needs Xcode and no
simulator, and is run when `mac/` or `--app` changes. `mac/test` gives the app a home folder of its own making, so it never
reads the real data root; its `bin/auster` is the tree's `common/auster` in front of the stubs, or a script that plays fixed
answers. No test runs the real `launchctl`, `osascript`, `open`, `security` or `tmutil`. A test build does what a button does
when told to in a file, and writes the screen it shows to another, as `phone/test` does; tests that press the buttons
themselves come later, with the phone app's. Each mutant is seen red. Numbered from T225; the check may renumber them.

| | The outcome | Its mutant | Runs in |
|---|---|---|---|
| T225 | `status --app` gives exactly the fields of its list, each matching its pattern, for a Mac that serves, one stopped, one away from home, one with an update waiting and one not installed; and each agrees with what `auster status` says of the same fixture | A stopped server reported as serving | `tests/run.sh` |
| T226 | A record with a label Auster does not take, an unreadable record and one of a newer format each give `none`, `unreadable` or `newer`, never the record's bytes | A label written unmatched | `tests/run.sh` |
| T227 | `pair --app` in front of the front door and the test client: the first code's lines and link on standard output, nothing more until `up` is answered, the second code after the trust, and at the end the paired device's id; no `osascript` run, no terminal opened | The window's way taken when `--app` is given | `tests/run.sh` |
| T228 | Under `--app` every question is named before it is asked and answered from standard input; the end of the input is a no and changes nothing; without `--app` every question still comes from the terminal alone | The end of the input taken as yes | `tests/run.sh` |
| T229 | With two devices of one label, `device revoke --app` with an id revokes that one alone; a label given where an id belongs is refused | The argument matched as a label | `tests/run.sh` |
| T230 | The install and the update put the app in place only when the fetched file's sha256 is the recorded one; otherwise the app that was there is whole, one sentence says so, and the run goes on | The check skipped | `tests/run.sh` |
| T231 | Home's words and buttons for each state of T225's fixtures; Add a device is grey, with its reason, in each state where `auster pair` refuses | Add a device left live while stopped | `mac/test` |
| T232 | Add a device, end to end, with the tree's `auster` and the test client as the device: the code shown, the device paired, each question bash asks answered by a button in bash's order, and People then lists the device under the right account | `up` answered before the code is drawn | `mac/test` |
| T233 | Cancel, the sheet closed, the window closed and the app quit each end `auster pair`: its process is gone and its session's folder with it | The process left running | `mac/test` |
| T234 | The app runs only `bin/auster` of the data root: a program named `auster` earlier in `PATH` never runs, and a typed name holding quotes, `$(` or a newline reaches bash as one argument and is refused there | The command run through a shell | `mac/test` |
| T235 | A `bin/auster` that exits 2 for `--app`, and one that answers `auster-app 2`, each get their sentence on Home and no button that acts | An unknown format read as the known one | `mac/test` |
| T236 | A question whose id the app does not know is shown with bash's prompt and waits; it is never answered by the app | Answered yes | `mac/test` |
| T237 | Rename, Remove a device, Add a person and Remove a person each end in what `auster status` then says; a refusal is shown in bash's sentence | Remove acting without its confirmation | `mac/test` |
| T238 | A release build takes no file's orders, no other home folder and no other identifier | The test ways left in | `mac/test` |
| T239 | The look: each screen in light and dark, at the largest text, and read by VoiceOver: the pictures looked at | | `mac/test --look` |

**By hand, only what no tool reaches:** MM1, MM2 and MM4; and the phone app's camera on the code the window draws, in the
session that the ease check needs anyway.

## 10. The ease check

Counted in actions, by someone in the household who is not the owner, from what the screens say alone, on a Mac where the
window is installed and Terminal is closed. Fiddly for a household is a fail, whatever the tests say.

| Task | Today, in Terminal | In the window | Fails when |
|---|---|---|---|
| Add a device that has the app, shared | 3: `auster pair`, the app, pointing (`phone-app.md`, section 4) | 4: Auster opened, Add a device, the app, pointing | More than 4, or anything typed |
| Add one for a person (with `history.md`) | The name on the command line, then the number | 6: the same four, the person's button, the number | More than 7, or anything typed at the Mac but a new person's name and the number |
| Rename a device | `auster device rename`, its number, the new label | 3: People, Rename, the label | More than 4 |
| Remove a lost phone | `auster device revoke`, its number | 4: People, the device, Remove, Remove | More than 4, or the wrong device removed |
| Stop Auster, then start it | `auster stop`; `auster start` | 1 each | Either needs a second look to find |

**The count does not fall for pairing; the typing does.** Terminal's "one action" is Terminal found and opened, a command
known and typed, and Return. Opening Auster is counted here though opening Terminal never was. What the check asks is that
nobody needs a command, the guide or help, and that no choice leads somewhere wrong. A screen recording is the count's source.

## 11. Order and phase

`SPEC.md` puts the window in phase 7, last, on the owner's order of 2026-12-01: the clients "will have to be redesigned with
every major change to the server architecture". Against that: pairing and the people and devices are an admin's tasks, not a
client's, and the owner holds ease as a gate. The three ways:

1. **Keep it whole in phase 7.** Nothing is redone. Until then every household types, and `history.md` adds a name and a
   number to what is typed at each pairing.
2. **Split it; the first build right after the history plan is built.** Home, Add a device and People, with Upkeep as section
   5 has it. It comes after `history.md` because that plan changes what pairing asks and adds `device confirm`: built before,
   the sheet would be built twice. The provider's screen comes with its plan, and the menu-bar item with phase 7 if at all.
3. **Before v0.2.0.** No: v0.2.0's list holds nothing of it (`CLAUDE.md`, "Does it ship?"), and it needs the account besides.

**Recommended: 2** (MW11). MM1 to MM3 can be taken whenever the development Mac is free, since they decide whether the shape
holds; nothing else is done before its turn. The order is the owner's to change.

## 12. The owner's decisions

| | Question | Recommended |
|---|---|---|
| MW1 | The shape | A native app that runs `auster` and reads what it prints (section 6, A) |
| MW2 | What `common/auster` gains for it | `--app`: `status --app` as lines of key and value, questions and codes on a pipe, ids for labels; exit codes and sentences unchanged; about 150 lines, counted at the check |
| MW3 | Who draws the code's picture | The app, from the link, with Apple's own generator (Core Image; not read this session, to confirm at the check), and T232 reads the link back from the picture. The other way keeps one encoder: bash sends the picture `AU_QR_JS` makes, at the cost of running `osascript` under the app |
| MW4 | What a double-click does | It opens the window, with Open the chat as the button Return presses: two actions to the chat where today's app takes one. The other way: the chat as today, and the window from the app's menu, which hides the window |
| MW5 | A menu-bar item | Not in the first build. The check job already tells of a change; an item needs the app running from login |
| MW6 | The identifiers | `local.auster.app` for the app, as decided 2026-11-28; `local.auster.mactest` for test builds |
| MW7 | Signing | The owner's LLC's Developer ID, notarized. Not ad hoc for households, though the front door runs so: the app is what macOS shows a person, and its permissions hold across updates only under one team |
| MW8 | Delivery | A release file fetched and checked by sha256, replacing today's app in place; a failed fetch leaves what is there. The script app stays in the tree one release more |
| MW9 | The update's questions | In the Terminal window `auster update` opens today, for the first build. In the window itself only if the ease check finds that window a trap |
| MW10 | Notifications | Unchanged, the check job's. The app sends none, so macOS asks nothing |
| MW11 | When | Split: the first build right after `history.md` is built; the rest with their own plans (section 11, way 2) |
| MW12 | What stays in Terminal | Section 4's rows: install, removal, `network`, `people`, `rollback`, `unhold`, `cleanup`, `verify`, `update --retry`, `history` |
| MW13 | The word for revoke | "Remove", with a sentence that says what follows |

## 13. Exit criteria

1. This plan checked (`check it`) and its fixes folded, before anything is built; MM1 to MM3 measured and written into
   section 3 before the check, since MM1 can undo section 6.
2. Section 9's tests pass, each mutant seen red; `tests/run.sh` is green with `--app` in `common/auster`, and nothing a person
   in Terminal sees has changed.
3. MM4 measured once the account exists, and section 8 written from it.
4. Each screen looked at on the development Mac, light and dark, with every button pressed once against the real install by
   the owner.
5. **The ease check** (section 10), passed.
6. The guide's pages on adding a device and on people and devices written for the window first, with Terminal's way second;
   each sentence the guide is to carry gets its row in `docs/plans/site.md`, section 9, at the build.
7. This plan's header turned as-built, and `app.md`'s header pointing here. It is released on the owner's word.

**Rollback.** The window holds nothing the server needs: every command stays in Terminal, and a household that has the
window can ignore it. A bad build of the app is replaced by the next, or by the script app from the tree with `auster app`,
which is why both stay one release. `--app` in `common/auster` goes back with Auster's programs, as any change to them does
(`auster rollback`); an older `bin/auster` under a newer app gets T235's sentence, not a broken window.

## 14. Not in this plan

A menu-bar item; a meter of memory; notifications from the app; the install and the removal as buttons, and a downloaded
installer (`app.md`, section 12, item 5); the update's questions asked in the window; `network`, `people`, `rollback`,
`cleanup` and `verify` as buttons; the provider's screen and tools for each person (`agents-and-escalation.md`); history's
switches and restores; a chat of the app's own, in place of the browser's page; more than one recipe or more than one Mac;
an admin page on the network, or for another macOS user; the Mac App Store (`app.md`, section 12); commands answered in the
chat (`history.md`, section 5b); auster.chat and the other clients of phase 7.

## Review log

Not yet checked. Key paths: `common/auster` (`auster_main`, `au_ask`, `au_code_show`, `au_win_send`, `au_cmd_pair`,
`au_status`, `au_status_devices`, `au_device_pick`, `au_account_find`, `au_app_put`, `au_cmd_open`), `common/driver.sh`
(`au_step6_question`, `au_device_name`), `common/app/`, `docs/report-fields.tsv`, `phone/test`, `tests/door-helpers.sh`.
