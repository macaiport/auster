# Auster on the Mac as a download

> **Status: drafted 2026-12-14, not yet checked.** Nothing is built from it before `check it` has passed it. It is `SPEC.md`'s
> item 3a, on the way to v0.2.0, and the plan that `app.md`, section 12, item 5, and `docs/conventions.md` ("the rest is a
> plan of its own") leave open. Asked for by the owner on 2026-12-14: "can we make the version for the imac drag and drop into
> the application folder?", and, offered "right after v0.2.0" or "in v0.2.0": "In v0.2.0". Code is cited by function name as
> it stands at `c131c96`. Facts read from Apple's pages are dated in section 16 and are not measurements; section 11 lists
> what is measured first. Decisions carry the prefix DL, measurements ML.

## 1. What it is, and what decides

A household downloads one file from the guide's Install page, `Auster.dmg`, opens it, drags Auster into Applications and opens
it. The app says what is about to happen, and on a yes runs today's installer for the person in a Terminal window, which they
read and do not type into. When the install ends, the same app opens the chat page, as today's app does.

It is the smallest thing that makes that true:

- **The installer is today's.** The app fetches `install.sh` from `release` and runs it, as `Update Auster.command` does for an
  update (`common/updates.sh`, `_auu_command`). No step of the install is written a second time.
- **The app holds no logic,** as today's does not (`app.md`, section 1): it opens the page through `auster open --app`, or
  starts the install. So it changes rarely, and an update of Auster does not need to replace it (section 6).
- **It is not the window.** `mac-app.md` (phase 7) plans an app with screens, in `mac/`, in Swift. This plan builds none of
  it, takes nothing from `mac/`, and leaves its measurements (MM1 to MM5) to it. What the window will replace here is named
  in section 14, so that nothing more is spent on those parts than the release needs.

**What decides is the ease check** (section 14, criterion 7): someone in the household who is not the owner installs Auster
on a Mac that has never had it, from the Install page alone, with nothing typed. A download that passes every test and fails
this is not offered on the page; the one-line install stays, so the release is not lost with it.

"Does it ship?" (`CLAUDE.md`), asked of the whole: it is in the release (item 3a); the second Mac of item 4's session is
installed from it; and the smaller forms were weighed part by part (sections 3, 6, 8 and 14).

## 2. What is there today, read from the code

| What | Where | What it means here |
|---|---|---|
| Today's app is four files written by the installer into `~/Applications/Auster.app`, unsigned, a bash script as its program | `common/app/`, `AU_APP_FILES`, `au_app_put`, `au_app_build` (`common/auster`); `au_step_app` (`common/driver.sh`) | It is made on the Mac, so it carries no quarantine mark and opens with no prompt (`app.md`, section 3). A downloaded copy would carry the mark and be refused, so the download needs a signature and Apple's notarization |
| An app is "Auster's" when its `Info.plist` names `local.auster.app` | `au_app_ours`, `AU_RE_APP` | A signed app with the same identifier (kept by the owner, 2026-11-28) passes this test. Today's `au_app_put` would then find its files different from the tree's and replace it with the script app. Section 5 changes that |
| The app is replaced whole, by two renames, and deleted by `auster remove` at its first yes | `au_app_put`, `au_app_tidy`, `au_app_remove` | Both are done by bash under Terminal or launchd. For a notarized app Apple says only software of the same team may do so (section 16). This plan has bash do neither to a signed app (sections 5 to 7) |
| The driver sources the tree's `common/auster`, not the installed one | `common/driver.sh`, line 112 | An update from v0.1.4 runs v0.2.0's app step, so the rules of section 5 hold on that update too |
| An update is a `.command` file made in a folder of its own and handed to Terminal with `open -a Terminal` | `_auu_command`, `auu_open` | The first open does the same for an install (section 4) |
| `install.sh` takes a recipe id, fixes the commit `release` holds, and hands over to that commit's driver. Its options and the driver's can be added to and not changed (D3.9) | `install.sh`, header | One option is added to each (section 8) |
| A first install asks three things on the terminal: keep awake, how many people, and the first device's name | `au_step6_question`, `au_device_name`, `au_yes`, `au_ask` | Each is typed today. Section 8 makes them clicks when the app started the install |
| An install that never finished has no stamp; the stamp is the last thing written | `au_step15_stamp`, `AU_HAD_STAMP`; the stamp is `_update/scripts` (`common/updates.sh`, header) | The app tells "installed" from "not yet" by that one file (section 4) |
| A compiled program is already built for Auster: the front door, in Go, on the development Mac, the same bytes from the same sources | `tools/build-frontdoor`, `tools/release-gate` questions 9 to 12 | The launcher is built the same way (section 3) |
| Files `curl` fetches carry no quarantine mark and run | `front-door.md`, FD2; `v0.1.md`, BD2; `docs/phase-1.md`, step 4 | Unchanged: after the app, everything is fetched as today |
| The guide's Install page is written for the pasted line | `site/pages/install.html` | Section 10 says what it becomes |
| A release has eight steps and a gate; nothing in them makes or attaches a file | `docs/release.md`, `tools/release-gate` | Section 9 adds the image |

## 3. The app that is downloaded

Its sources are a new folder of the tree, `download/` (not `mac/`, which is the window's, and not `common/app/`, which stays
the script app's):

| File in the bundle | From | What |
|---|---|---|
| `Contents/Info.plist` | `download/Info.plist` | As `common/app/Info.plist`: the identifier `local.auster.app`, `LSUIElement`, `LSMinimumSystemVersion` 27.0, with a version beside them (DL14). No `NSUpdateSecurityPolicy` (section 6) |
| `Contents/MacOS/Auster` | `download/launcher/`, Go | The compiled launcher `app.md`, section 12, item 1, asks for: it finds its own bundle, runs `/bin/bash` on `Contents/Resources/open.sh` as its child with standard input from `/dev/null`, and exits with its code. About thirty lines, arm64 only, built with the Go and the flags `tools/build-frontdoor` uses |
| `Contents/Resources/open.sh` | `download/open.sh`, bash 3.2 | What the app does (section 4). A resource, sealed by the signature; bash reads it, so macOS does not judge it as a program |
| `Contents/Resources/Auster.icns`, `Contents/PkgInfo` | `common/app/` | The same files; a test holds them equal |

**Why Go and not C,** which Apple's staff used for their example: Auster's compiled code is Go (`CLAUDE.md`, Stack), its
toolchain is on the development Mac, and the gate already rebuilds and tests Go. **Why a child and not `exec`:** the program
macOS started stays the app's program for as long as it runs. Nothing the app does needs a permission (an alert with no `tell
application`, `open`, a file in `$TMPDIR`), so how macOS attributes a permission through the launcher (`app.md`, section 12,
measurement 3) is not measured here: no answer would change this build.

`tools/build-download OUT` makes the unsigned bundle in an empty folder; `tools/build-download --src` prints the sha256 of
`download/`'s files and the two shared ones, the way `tools/build-frontdoor --src` does. The launcher's binary is not
committed: unlike the front door, no Mac takes it from the tree.

## 4. What the app does when opened

`open.sh` does one of three things, each time it is opened:

1. **Auster is installed** (the stamp `~/Library/Application Support/Auster/_update/scripts` is a regular file, and `bin/auster`
   can be run): it runs `bin/auster open --app`, exactly as today's script does (`common/app/Auster`), with the same fallback
   alert for an exit code other than 0 or 1. On a Mac still on v0.1.4 this opens that version's page; nothing in the app
   depends on v0.2.0.
2. **Auster is not installed, or its install did not finish** (no stamp): one dialog, its sentences passed as arguments:
   "Auster is not installed on this Mac yet. Installing opens a Terminal window that shows each step. It says what it would
   download, and asks before anything large is downloaded or changed." Buttons: **Not now**, **Install**. Not now, or the
   dialog closed, ends there with nothing written.
3. **On Install:** it writes `Install Auster.command`, mode 0700, in a folder of its own made by `mktemp -d` (0700), and hands
   it to Terminal with `open -a Terminal`. If Terminal cannot be opened, one alert says so and the folder is removed.

**`Install Auster.command`** is the update's file with an install's words (`_auu_command` is its model, and a test holds the
shared lines equal). It holds constants only: `/usr/bin/curl`, the address of `release`'s `install.sh`, and the household
recipe's id. It fetches `install.sh` into a file beside itself (HTTPS only, at most 1 MiB, the person's curl settings
ignored), runs it only when GitHub answered 200, as the pasted line runs it:
`/bin/bash -c "<install.sh>" auster-install --app <recipe id>` (section 8 for `--app`), says one closing sentence by the
installer's exit code, and removes itself and its folder. The closing sentences: "Auster is installed. You can close this
window."; "Nothing was installed. You can close this window."; "The install did not finish: the lines above say why. Opening
Auster again goes on from where it stopped. You can close this window." The pairing of the first device starts in the same
window when the install ends, as today (`au_pair_end`).

**Opened again while the install runs,** the app finds no stamp and offers the install again; a second run is refused by the
driver's lock with its own sentence, and changes nothing. **Opened after an install that stopped** (the window closed during
the download, or a failed check), the same offer goes on from where it stopped: the downloads resume (`au_step7_model`).
So there is no state from which the app leads nowhere.

**The recipe id is a constant of the app,** as it is of the pasted line. A test holds it equal to `registry.tsv`'s
`household-assistant` recipe and to the guide's line. Ids are minted and never reused (A1), so it does not go stale.

**Is Terminal acceptable to the ease rule?** Yes, as the place the install is *shown*; no, as a place the person *types*.
- Shown: the install is a download of up to 44 GB that takes from tens of minutes to hours, and its lines say how far it is,
  what failed and what to do. Anything smaller than a window that replaced Terminal would have to show the same, which is a
  window: `mac-app.md`'s, not this plan's. Terminal is also where the measured install runs today. Run there, the installer
  is Terminal's child exactly as with the pasted line, so every answer macOS gave in the measured installs still holds; run
  as the app's own child, macOS could ask about the local network on the app's behalf, which `mac-app.md` has still to
  measure (MM2).
- Typed: "Type yes, another number of people (1 to 4), or no:" in a window the person did not open is the step most likely
  to fail the ease check, and item 3a's own words are "with nothing typed". So when the app started the install, the three
  questions become two dialogs with buttons (section 8, DL5).

**No check of where the app is opened from** (DL6). Opened from the disk image's window or from Downloads, without the drag,
macOS runs it from a read-only copy elsewhere (section 16, unverified), and `open.sh` needs nothing from its own place: the
install runs the same, and since no signed app is then in an Applications folder, the installer writes the script app as it
does today (section 5). The person ends with a working Auster either way. ML3 measures it; if it fails, the launcher gains
an alert that says to drag first.

## 5. Where the app lives, and one copy

**The signed app's place is the Mac's Applications folder, `/Applications`,** because that is where a drag onto the disk
image's shortcut puts it and where a household looks. An account that is not an administrator is asked for an administrator's
name and password by Finder (unverified), or drags the app into the Applications folder of its home folder instead; Auster
treats both places alike. **Auster itself still writes nothing in `/Applications`** (`docs/conventions.md`, "Never written"):
the person puts the app there, and no program of Auster's writes, replaces or deletes it.

**A downloaded app** is, to Auster's programs, an app that passes `au_app_ours` and holds a regular file
`Contents/_CodeSignature/CodeResources` (a new `au_app_downloaded`; no program is run to tell). The test is only ever used to
leave such an app alone, so a forged one gains nothing.

**The rule, held by the app's step** (`au_app_put`, so by a first install, every update that reaches its stamp, and `auster
app`):

| On the Mac | The step |
|---|---|
| A downloaded app in `/Applications` | Writes no app. Auster's own script app in `~/Applications`, if there, is removed (as `au_app_remove` removes it), with one sentence: "The app Auster in the Applications folder of your home folder was removed: the one in this Mac's Applications folder takes its place." `~/Applications` is not made |
| A downloaded app in `~/Applications` | Left exactly as it is, whatever the tree's files are. Nothing is said |
| Neither | As today: the script app is written, compared and replaced whole (`app.md`, section 5) |
| An `Auster.app` in `/Applications` that is a link, or names another identifier | Counts as none there |

The install's question says which: its `App` line reads, with a downloaded app present, "Auster, in the Applications folder,
opens the chat page on this Mac. The install adds no other app."

**A Mac that already runs Auster.** Nothing is asked of it. Its update from v0.1.4 to v0.2.0 keeps the script app in
`~/Applications`, rewritten when its files change, as every update since v0.1.0 has. If the household later downloads the
signed app and drags it into `/Applications`, it opens the chat page at once (case 1 of section 4), and the next update or
`auster app` removes the script app, by the first row. Until then there are two apps named Auster, which do the same thing.
**The script app stays in the tree** (`common/app/`), for the one-line install, for Macs that never download, and for a
release that has to go back.

**One known edge, left as it is:** on a Mac still running v0.1.4's programs, that version's `auster app`, typed by hand, would
replace a downloaded app that sits in `~/Applications` with the script app, or be stopped by macOS. The guide tells a
household to drag into the Mac's Applications folder, and v0.2.0's update ends the edge.

## 6. Updates

**`auster update` does not touch a downloaded app,** in either place (section 5). The app holds no logic, so a new version of
Auster is new programs in the data root and the same app. This is the answer to App Management for v0.2.0: nothing of
Auster's tries to change a notarized app, so macOS has nothing to block, and `NSUpdateSecurityPolicy` is not declared. Apple
lets software of the same team update an app with or without that key (section 16), so leaving it out now closes nothing for
the window later.

**When the app itself changes** (a change under `download/`, which the gate notices: section 9), a new disk image is signed
and attached to the release, and the changelog says in one sentence that a household may download Auster again and drag it
over the old one; Finder asks whether to replace it. The old app keeps working meanwhile, because what it calls is fixed:
`auster open --app` (since v0.1.0) and `install.sh --app <recipe id>` (from v0.2.0), both under D3.9.

**Not built:** the app replacing itself, or the installer fetching the signed app by sha256 (`app.md`, section 12, items 2
and 3). Both belong to the window (`mac-app.md`, section 8, MW8 and MM4), which will change often enough to need them. So
`app.md`'s measurements 1, 2 and 4 are not made here: with no program replacing the app, no answer changes this build.

## 7. `auster remove`, `auster app`, `auster open`

- **`auster remove`** removes the script app at its first yes, as today, and leaves a downloaded app where it is, with one
  sentence: "The app Auster in the Applications folder was not removed: Auster did not put it there. Move it to the Trash
  yourself." B8's "Nothing else on the Mac was touched by Auster" stays true. Opened after a removal, the app offers to
  install again, which is what it should do.
- **`auster app`** with a downloaded app present writes nothing, applies section 5's first row, and says: "The app Auster is
  already in this Mac's Applications folder, so nothing was written."
- **`auster open`** and `open --app` are unchanged.

## 8. The questions, when the app asked

The installer gains one option, `install.sh --app <recipe id>`, which installs as `install.sh <recipe id>` does and hands the
driver `--asked app`. Both are additions to contracts that only grow (D3.9), and both stay for good once an image is out,
since a v0.2.0 app in someone's Applications folder will pass them to every later `install.sh`.

With `--asked app`, and only then, at a first install:

| Today, typed | With `--asked app` |
|---|---|
| "Keep this Mac awake while the engine runs and while it downloads? [yes/no]" | A dialog with the same sentence. Buttons: **No**, **Yes** |
| "Install for N people? Type yes, another number of people (1 to M), or no:" | A dialog: "Install Auster for N people at a time? The Terminal window lists what it downloads and what it changes on this Mac." Buttons: **Not now**, **Another number**, **Install**. Another number shows a list of 1 to M to pick from, then the facts again in Terminal and the dialog again |
| "Name the first device that will use Auster" | Not asked. The front door labels the device by its kind, as it does today when no name is given (`au_device_name`), and `auster device rename` changes it |

The facts stay where they are, printed in the Terminal window by `au_facts`, unchanged. Each dialog is shown by `osascript`
with its sentence as an argument and no `tell application`, as `au_alert` shows an alert. A dialog that is closed, or an
`osascript` that fails, counts as no; nothing counts as yes but the button. An update's questions are not changed: they stay
typed in `Update Auster.command`'s window until the window on the Mac takes them (`mac-app.md`, MW9).

**The smaller form, which the owner may choose instead (DL5):** no option and no dialog; the three questions are typed in the
Terminal window the app opened. It costs about a day less and does not meet "with nothing typed".

## 9. How an image is signed, notarized, pinned and released

**Where:** on the development Mac, by one tool, `tools/sign-download`, run by hand. Not on a hosted runner: that would put
the signing key's export and the notary's credential into a service's secrets, for a file that changes a few times a year.

**What the tool does,** in order, each step stopping the rest when it fails:

1. `tools/build-download` into a new folder made by `mktemp`.
2. `codesign -f --timestamp -o runtime -s <identity>` on the app (the hardened runtime and a secure timestamp, which
   notarization requires). The launcher is the bundle's one piece of code, so one signing covers it; `--deep` is not used.
3. A folder holding `Auster.app` and a link named `Applications` to `/Applications`, copied with `ditto`; then
   `hdiutil create -volname Auster -srcfolder <folder> -format UDZO Auster.dmg`. No background picture and no arranged
   window (DL12).
4. `codesign --timestamp -s <identity> -i local.auster.download Auster.dmg`.
5. `xcrun notarytool submit Auster.dmg --keychain-profile <profile> --wait`. Anything but an accepted answer stops here, and
   the tool prints the notary's log for the submission.
6. `xcrun stapler staple Auster.dmg`. One submission, of the image, which Apple says covers the app inside; the image alone
   is stapled (DL11).
7. Checks, with macOS's own tools: `codesign --verify --strict` on the app, `stapler validate` and `spctl -a -t open
   --context context:primary-signature` on the image.
8. It prints one line for `download/pin.tsv` and where the image is. It writes nothing in the repo and removes its folder.

**The identity and the profile are given when it runs,** as `AUSTER_SIGN_IDENTITY` and `AUSTER_NOTARY_PROFILE`, and are
written nowhere in the repo, as the team is given to `phone/install`. The tool passes the notary a profile's name only: no
password, key or account is ever an argument or in the environment.

**The credentials, and where they are kept:**
- **The Developer ID Application certificate** and its private key: in the login keychain of the owner's account on the
  development Mac. Only the Account Holder can make it (section 15).
- **The notary's credential:** a keychain profile made once with `xcrun notarytool store-credentials`, typed by the owner in
  a Terminal window of his own, outside any agent session, so that neither the account's address nor the secret reaches a
  transcript. Recommended (DL9): an app-specific password, the form Apple's page documents. The other form is a team key of
  App Store Connect's API, under AS6's rules (`app-store.md`): its `.p8` outside the repo, mode 0600, given by path once to
  `store-credentials`, never printed, revoked and remade if it ever is; `*.p8` is already in `.gitignore`.

**Which steps are the owner's yes:** making the certificate; making the profile; **each run of `tools/sign-download`,** since
it signs in the LLC's name and sends a file to Apple; and "publish", as now. Building the unsigned bundle, signing a scratch
copy ad hoc for a measurement, and every test are not.

**Pinned before the release commit.** The app holds nothing of a version's, so an image is made from an ordinary commit of
`main`, days before a release if need be, and its line is committed to `download/pin.tsv`:

`auster-download` TAB `1` TAB the app's version TAB `Auster.dmg` TAB its size TAB its sha256 TAB the sha256 of the sources it
was built from (`tools/build-download --src`) TAB the date.

No program on a household's Mac reads it: a browser fetches the image, and Gatekeeper, not a sha256, is what refuses a changed
one. The pin is for the gate, the guide and anyone who wants to compare (`shasum -a 256`).

**The image is kept** between its signing and each release in `~/Library/Developer/Auster/download/`, a new place outside the
repo (a signed release file, not part of the tree), which needs the owner's yes and a line in `CLAUDE.md` before it is made
(DL10).

**What joins `docs/release.md`:**
- **Before step 1,** when the gate would say the image is stale: the owner's yes, `tools/sign-download`, the pin's line
  committed.
- **Step 3, the gate,** three questions more: (13) `download/pin.tsv` is one well-formed line and its sources' sha256 is the
  commit's own (`tools/build-download --src`), so a change under `download/` without a new image fails; (14) `go vet` and
  `go test` pass on `download/launcher/`, with the Go the front door's questions name; (15) given `--image FILE`, the file
  has the pin's size and sha256, and passes step 7's three checks. Without `--image` it fails, saying the image must be
  shown.
- **Step 5, before the move:** on a Mac or an account that has never had Auster, the image is downloaded in a browser from
  where it will be published, dragged and opened, and installs the tagged version (section 12 says how, before `release`
  moves).
- **Step 7, the release page:** the image is attached, `gh release create ... "<image>#Auster.dmg"`. Then the published file
  is fetched with `curl` from `https://github.com/macaiport/auster/releases/download/vX.Y.Z/Auster.dmg` and its sha256
  compared with the pin. Every release carries the image, the same bytes while `download/` has not changed, so that the
  guide's link, which names the version, always answers.

## 10. The guide's Install page

Written with item 5, after the session, which may change the words. What it says, in order:

1. **Before you start,** as now.
2. **Download and install,** the page's main way: a link, **Download Auster**, made by `site/build` from the version and the
   pin (`https://github.com/macaiport/auster/releases/download/{{version}}/Auster.dmg`), with the file's size. Then the steps,
   each a sentence: open `Auster.dmg` in Downloads; drag Auster onto Applications; open Auster from Applications; macOS says
   it was downloaded from the internet and that Apple checked it, choose Open (the words from ML1, as macOS 27 shows them);
   Auster asks whether to install, choose Install; a Terminal window opens and shows each step: read it, there is nothing to
   type; answer the two questions; wait for the download; pair the first device. And: an account that is not an
   administrator may drag Auster into the Applications folder of its home folder instead.
3. **The question, and what a yes writes,** as now, with the app's line changed (it adds no app when you installed from the
   download), and that the disk image can be ejected and moved to the Trash afterwards.
4. **If it stops part way:** open Auster again.
5. **To check the download,** for those who want to: the sha256 from the pin, and the one command that prints a file's.
6. **By one line in Terminal instead** (DL8): today's sections "Terminal", "The line" and "To look first", kept whole, under
   one heading, for a Mac reached over SSH, for `--check`, and as the way that needs no download. "Never by email" stays.
7. Removing (on its own page): `auster remove`, then the app to the Trash by hand.

`site/build` fails when the pin is missing or malformed. The page's obligations (`site.md`, section 8) gain two: the link's
form, and the sha256 equal to the pin's.

## 11. Measured before the build

Each changes the build. Recorded in `docs/phase-4.md`.

| | Measured | Needs | If one way | If the other |
|---|---|---|---|---|
| ML1 | A bundle made by `tools/build-download`, signed ad hoc with the hardened runtime in a scratch folder (no quarantine mark), opened with `open`: the launcher runs `open.sh` as its child, the dialog shows in front, a `.command` file reaches Terminal | A tool; no certificate. At an unlocked Mac, as `scripts/phase-4/codes.sh` is | Works: section 3 stands | The hardened runtime stops the launcher or its child: an entitlement, or the launcher in C; decided again before step 2 of section 12 |
| ML2 | A dialog shown by `osascript` from a script running in a Terminal window: whether it comes in front of that window, and takes the keyboard | A tool; no certificate | In front: section 8 stands | Behind: the dialog's program brings itself forward first (JavaScript for Automation, as the codes' window does, `AU_WIN_JS`); if that fails too, DL5 falls back to typed questions |
| ML3 | The first real submission: the notary accepts the image, with the identifier `local.auster.app`, a Go launcher and a script as a resource | The certificate and the profile; the owner's yes | Accepted: go on | Refused: by its log. If it is the identifier, the owner decides again before anything is published, since the identifier is for good (`app.md`, section 12, item 4) |
| ML4 | The notarized image downloaded in Safari on an account that has never had Auster; dragged to `/Applications`; opened. What macOS shows and asks at each step, counted; then whether `Install Auster.command`, written by the app just opened, carries a quarantine mark, and whether Terminal runs it with no prompt | ML3's image; a second account on the development Mac, or the second Mac; the owner at it for about twenty minutes. The install is stopped at its question | No mark, no prompt: section 4 stands; the count and macOS's words go to the guide | A mark or a prompt: `open.sh` removes the mark from the file it just made (`xattr -d`), measured again; if Terminal still refuses, the app runs the installer another way, decided then |
| ML5 | The same app opened from the mounted image without a drag, and from Downloads | With ML4 | The install starts and runs the same: DL6 stands | It fails: the launcher checks its place and shows "Drag Auster into the Applications folder first, then open it there." |

ML1 and ML2 are made by tool before any code. ML3 to ML5 need the certificate, so the code is built and tested against stubs
first (section 12), and what they find is folded before the session.

**Not measured, because no answer changes this build:** `app.md`, section 12's measurements 1, 2 and 4 (what stops a program
replacing a notarized app), since nothing replaces it (section 6); measurement 3 (permissions through the launcher), since
nothing needs one (section 3); measurement 5 (a changed identifier), since it does not change; who owns an app that a
non-administrator dragged in with an administrator's password, since both places are treated alike (section 5); whether a
Mac offline at first open accepts the unstapled app inside, since the install needs the network (DL11).

## 12. Build order

Each step ends with its tests green and its mutants red. Steps 1 to 6 need no certificate.

1. **ML1 and ML2,** by tool, recorded. Half a day.
2. **`download/`:** `open.sh`, the command file, `Info.plist`, the launcher; `tools/build-download`; T257 to T259 and T264.
   One day.
3. **One copy:** `au_app_downloaded`, the app's step, the question's `App` line, `auster app`, `auster remove`; T262 and
   T263; T129 to T133 read again, since their fixtures have no downloaded app and are to stay green unchanged. One day.
4. **The questions as dialogs** (if DL5 is yes): `install.sh --app`, the driver's `--asked app`; T260 and T261; the
   `osascript` stub answers dialogs from a file. One day.
5. **`tools/sign-download`,** new stubs for `codesign`, `hdiutil`, `xcrun` and `spctl`; T265; the gate's three questions and
   T39's cases; `docs/release.md`. One day.
6. **The owner's steps** (section 15): the certificate and the profile. Under an hour of the owner's time.
7. **The first image:** the owner's yes; ML3. Then ML4 and ML5 in one sitting, and their folds. Half a day, and the sitting.
8. **The page** (section 10), with item 5: `site/build`'s link and pin, its tests. Half a day.
9. **The session** (item 4): the second Mac installed from the image, by someone who is not the owner (criterion 7).

**About five days of building,** with the plan's check before them and one sitting of the owner's between steps 7 and 9.

**Before `release` moves (DL13, not settled: section 17).** The session comes before the release, and the app fetches
`install.sh` from `release`, which holds v0.1.4 until the release: it has no `--app`, no front door and no pairing. The
recommended way: `open.sh` reads one file a person can make by hand, `~/Library/Application Support/Auster rehearsal`, and
when it is a regular file, not a link, of one line that matches a version (`install.sh`'s
`AUSTER_RE_VERSION`), the command file fetches that tag's `install.sh` (`refs/tags/<version>`) in place of `release`'s and
says so in its first line. `install.sh` then installs that named version, as it does today when a tag's line is pasted. It
can select only a tag of the project's own repository; anything else in the file is ignored. For the session, the owner
makes that file on the second Mac beforehand. **What it costs:** the tag is pushed before the session, and a pushed `v` tag
cannot be moved (`docs/release.md`), so a session that finds a fault in the tagged code ends with the next number released;
and the second Mac follows a named version until the installer is run once more from `release`.

## 13. Tests

Under `tests/run.sh`: `/bin/bash` 3.2, the bare PATH (T98), the stubs. **No test runs the real `codesign`, `spctl`,
`notarytool`, `stapler` or `hdiutil`, shows a real dialog, opens a real Terminal window or reads the real `/Applications`.**
`/Applications` is read through a test variable, `AU_APPS_SYSTEM`, as questions are read through `AU_TTY`. New stubs log
their arguments; `osascript` answers a dialog from a file a test names, and fails when the file has no answer left. A
downloaded app in a fixture is a bundle with the identifier and a `Contents/_CodeSignature/CodeResources` file, signed by
nothing. Numbers are taken when built, from T257 if still free.

| Test | What | Mutants |
|---|---|---|
| T257 | `open.sh`, run as the launcher runs it: with a stamp and a `bin/auster`, exactly `bin/auster open --app` and nothing else, its exit code passed on, the fallback alert for 2. With no stamp: one dialog, its sentences as arguments; Not now, a closed dialog and a failed `osascript` write nothing and open nothing; Install writes `Install Auster.command`, mode 0700, in a 0700 folder of its own, and `open` is called once, with `-a Terminal` and that file. Terminal failing to open removes the folder and shows one alert | (a) Terminal opened without Install; (b) the install offered though the stamp is there; (c) the file in a folder others can read; (d) a sentence written into the script; (e) a failed `osascript` read as Install |
| T258 | `Install Auster.command`, run with the stub `curl`: `install.sh` fetched into a file beside it, HTTPS only, at most 1 MiB; run as `auster-install --app <recipe id>` only after a 200; each exit code's closing sentence; itself and its folder gone at the end, an interruption included; GitHub's failures in plain words, no curl exit code (as T139). Its address equals `_AUU_INSTALL_URL` and the line in `install.sh`'s header; its recipe id equals `registry.tsv`'s `household-assistant` | (a) a 404's body run; (b) fetched into a pipe; (c) another recipe's id; (d) the file left behind; (e) plain HTTP allowed |
| T259 | The rehearsal file (DL13): a version selects that tag's `install.sh`, and the first line printed says so; a link, a folder, two lines, more than 64 bytes, an address, a path and `release` are each ignored and `release`'s is fetched | (a) any text taken as a ref; (b) a link followed; (c) the rehearsal not said |
| T260 | `install.sh --app <id>` hands the driver `--asked app`; `install.sh <id>` does not; `--app` alone, with `--check`, or with `update` is usage (2). The driver refuses `--asked` with any other word, and outside `install` | (a) `--asked app` always passed; (b) `--asked` taken with `update` |
| T261 | A first install with `--asked app` and a terminal file that holds no answer ends installed: awake is the button's answer (both ways, read back from the engine job); Install goes on; Not now removes the run's files, exit 1; Another number shows the list, and the facts are printed again with the number picked; no device name is asked and the first device is labelled by its kind; every failed or closed dialog is a no. Without `--asked app`, no dialog is shown and the questions are typed as today | (a) a failed dialog read as yes; (b) dialogs without `--asked app`; (c) the device's name asked; (d) a number outside 1 to M taken; (e) a sentence written into the script |
| T262 | The app's step with a downloaded app: in the system folder and a script app at home, the script app is removed with its sentence and nothing is written; in the system folder and none at home, nothing is written and `~/Applications` is not made; at home, its inode and every byte stay, though the tree's files differ; a link or a foreign identifier at the system path counts as none, and the script app is written as in T129. The question's `App` line says which. `auster app` writes nothing and says so | (a) a downloaded app at home replaced; (b) both copies left; (c) a link or a foreign app trusted; (d) `~/Applications` made |
| T263 | `auster remove` deletes no downloaded app, in either place, and says the sentence that names the Trash; the script app goes at the first yes as in T133 | (a) the downloaded app deleted; (b) nothing said |
| T264 | `download/`: `Info.plist` passes `plutil -lint`, names `local.auster.app` and the floor of `AUSTER_MACOS_FLOOR`; the icon and `PkgInfo` named equal `common/app/`'s; `open.sh` uses only the bare tools (T98's source check reads it); no file under `download/` or `tools/` holds a signing identity, a team, an account's address or a profile's name; `download/pin.tsv` is one line of its form | (a) another identifier; (b) `python3` in `open.sh`; (c) an identity written into the tool; (d) a pin of six fields |
| T265 | `tools/sign-download` against the stubs: the app signed with the runtime option and a timestamp before the image is made; the image signed; the notary given a profile's name and no other credential; stapled only after an accepted answer; the three checks run; one pin line printed, from the stapled file; with no identity or no profile, or a refused submission, it stops, prints no pin and leaves no folder; the repo's tree is unchanged after every case | (a) no runtime option; (b) stapled after a refusal; (c) a password as an argument; (d) a pin printed for an image not stapled; (e) the pin written into the tree |
| T39 | The gate's questions 13 to 15: a changed file under `download/` with the old pin fails; a malformed pin fails; `go test` failing on the launcher fails; no `--image` fails; an image of another size or sha256 fails; a failing check (stubbed) fails | one for each |
| T146 | The guide: the Install page's link is exactly the release's address for `Auster.dmg` at the version, and the sha256 and size shown are the pin's; the build fails with no pin | (a) another host; (b) a sha256 typed into the page |
| T129 to T133 | Unchanged, and green: a Mac with no downloaded app behaves as today | theirs |

`download/launcher/` has a Go test of its own (a made-up bundle: `open.sh` is run by `/bin/bash`, its exit code is the
launcher's, a missing `open.sh` exits 1), run by the gate's question 14. By hand, with the real tools: ML1 to ML5, and
`tools/sign-download` itself at each signing.

## 14. Exit criteria, phase, and going back

1. DL1 to DL14 decided by the owner.
2. This plan checked (`check it`), with a platform-facts lens for section 16 and the builder's lens.
3. ML1 to ML5 made and recorded in `docs/phase-4.md`; what they found is folded here, in the tables as well as the text.
4. T257 to T265 pass, with T39's and T146's cases; their mutants end with `0 not`; the whole suite is green.
5. The gate passes with the pin and the image; the published file's sha256 is the pin's.
6. On an account that has never had Auster, from the preview of the Install page in Safari: downloaded, dragged, opened,
   installed, and the app then opens the chat page.
7. **The ease check.** Someone in the household who is not the owner installs Auster on the second Mac from the Install page
   alone, with no help: at most ten actions before the wait for the download, nothing typed, no trap and no step they had to
   guess. The actions are counted and written down with anything they stopped at. A fail is fixed and tried again, or the
   download is left off the page and v0.2.0 ships with the one-line install.
8. A Mac updated from v0.1.4 keeps its app and opens the page with it; with the signed app then dragged into
   `/Applications`, one copy is left after the next update.
9. Written with the build: the Install and Removing pages; `docs/conventions.md` (the app's row, the signed app's row,
   "Never written"); `docs/release.md`; `CLAUDE.md` (how to run the two tools, the place outside the repo); `SPEC.md`;
   `CHANGELOG.md`; `app.md`, section 12, and `mac-app.md`, section 8, each given a line pointing here; this plan's as-built
   header.
10. Nothing tracked names a person, the LLC, a team, a certificate, an account or a machine (T264, and a read of the diff).

**Phase:** v0.2.0's, with phase 4's release. **Going back:** the link is taken off the page, and the one-line install is
what the guide gives; a later release may leave the image off, at the cost of that version's link. Apps already downloaded
keep working as long as `install.sh --app` and `auster open --app` stand, which is for good. If the certificate were
revoked, macOS would stop the app from opening (section 16); the installed server, its jobs and the one-line install do not
depend on it.

**What the window replaces, so that no more is spent on it than this:** the launcher and `open.sh` (the window is the app);
the dialogs of section 8 (`mac-app.md`, MW2's pipe); the plain disk image; "download it again" as the app's update. What
stays: the certificate, the profile, `tools/sign-download`'s steps, the pin and the gate's questions, the release's steps,
one copy and its rule, the page.

## 15. The owner's decisions

| # | Question | Recommended |
|---|---|---|
| DL1 | Where the signed app lives | The Mac's Applications folder, by the person's drag; the home folder's Applications folder taken as well. No program of Auster's writes it |
| DL2 | One copy | With a downloaded app in `/Applications`, the script app at home is removed at the next install, update or `auster app`, and none is written. Otherwise the script app stays as it is, and stays in the tree |
| DL3 | What the app holds | A launcher in Go, `open.sh`, the icon; no logic; the identifier `local.auster.app`, as decided 2026-11-28 |
| DL4 | The first open | One dialog, then today's installer in a Terminal window that is read and not typed into (section 4) |
| DL5 | The install's questions, when the app asked | Two dialogs with buttons, and no question about the device's name; about a day. The smaller form: typed in Terminal, which does not meet "nothing typed" |
| DL6 | Opened without the drag | It installs all the same; no check of its place, unless ML5 fails |
| DL7 | Updates and removal | `auster update` and `auster remove` leave a downloaded app alone; a changed app is a new image, dragged over the old; `remove` says to move it to the Trash. No `NSUpdateSecurityPolicy` |
| DL8 | The one-line install | Stays, second on the page: it is what an update and the app both run, and the way over SSH |
| DL9 | Signing | On the development Mac, by `tools/sign-download`, each run the owner's yes. The notary's credential a keychain profile from an app-specific password, made by the owner outside any session; an API key under AS6's rules if the owner prefers one |
| DL10 | Where the image is kept between signing and releases | `~/Library/Developer/Auster/download/`, recorded in `CLAUDE.md` first. The other way: fetched again from the last release and compared with the pin, which needs no place but gives the first image none |
| DL11 | What is notarized and stapled | The disk image, once; the app inside is covered by the same submission and is not stapled by itself |
| DL12 | The disk image's look | Plain: the app and the shortcut, no picture; the page shows the drag. A picture only if the ease check stops there |
| DL13 | Installing from the image before `release` moves | A file made by hand that names a version, read by the app (section 12); the tag pushed before the session. **Not settled:** section 17 |
| DL14 | The app's version | The version of Auster whose release first carried that image (`0.2.0`), unchanged until `download/` changes |

**The owner's steps, in plain words:**

1. **The certificate.** Signed in to developer.apple.com as the account's holder: Certificates, Identifiers & Profiles; the
   add button; under Software, Developer ID; **Developer ID Application**. It asks for a certificate signing request: on the
   development Mac, Keychain Access makes one (Certificate Assistant, Request a Certificate From a Certificate Authority,
   saved to disk). Upload it, download the `.cer` file, and double-click it; it appears under My Certificates. Xcode's
   Accounts settings may make the same certificate in one step (unverified for Xcode 27). The private key now exists only in
   that keychain: a copy exported with a password and kept somewhere of the owner's is worth making. Up to five can exist.
2. **The notary's profile.** At account.apple.com, under Sign-In and Security, make an app-specific password. In a Terminal
   window of your own, not in a session: `xcrun notarytool store-credentials`, with a profile name of your choosing, your
   Apple Account's address and the team; it asks for the password and saves it in the keychain. Tell the session only the
   profile's name.
3. **The first signing.** Say yes to `tools/sign-download`; the first time, macOS asks at the screen whether `codesign` may
   use the key: Always Allow.
4. **ML4 and ML5:** about twenty minutes at a second account or the second Mac.
5. **The session,** and afterwards "publish", as before.

## 16. Apple's facts, their sources and dates

Read on 2026-12-14 from Apple's own pages unless marked. None is a measurement.

| Fact | Source |
|---|---|
| Notarization needs a Developer ID certificate, the hardened runtime and a secure timestamp on the signature; a disk image (UDIF) can be submitted | "Notarizing macOS software before distribution" |
| The notary makes tickets for a submitted file and for what is nested in it; a ticket is also published online; `stapler` attaches one to an app, a bundle, a disk image or a package, so that Gatekeeper finds it with no network; a zip cannot be stapled | "Customizing the notarization workflow" |
| With nested containers, sign from the innermost outward and notarize only the outermost; build an image with `hdiutil create -srcFolder`, fill its folder with `ditto`; sign the image with `codesign -s <identity> --timestamp -i <identifier>`, the identifier one that no other product uses | "Packaging Mac software for distribution" |
| `-o runtime` for a main executable, `--timestamp` for Developer ID, `-f` to sign again; do not sign with `--deep`; a bundle's signing identifier is its bundle id by default | "Creating distribution-signed code for macOS" |
| `notarytool` takes an app-specific password or an App Store Connect API key (`--key`, `--key-id`, `--issuer`); `store-credentials` saves either in the keychain under a profile, used as `--keychain-profile`; `--wait` returns when the notary has answered | TN3147; "Customizing the notarization workflow" (which shows the password form only) |
| Only the Account Holder makes a Developer ID certificate (or an Admin given cloud-managed access); through a signing request; at most five of each kind; an app signed while the certificate was valid still runs after it expires; one signed with a revoked certificate no longer installs or opens | "Create Developer ID certificates", Developer Account Help |
| Apps of the same team may change each other's bundles; `NSUpdateSecurityPolicy` (macOS 13 and later) names other teams' processes and packages that may | `NSUpdateSecurityPolicy` reference |
| From macOS 13 Gatekeeper checks every notarized app's signature at first launch, quarantined or not; a change to an app by software that is neither of its team nor allowed by its policy is blocked, and the person is told that an app wants to manage other apps | WWDC22 session 10096, "What's new in privacy" (its transcript) |
| Opening an app from the internet for the first time, the Mac asks whether you mean to; one that is not notarized needs Open Anyway in System Settings | Apple Support, 102445 (dated 2026-05-27). **The dialog's exact words on macOS 27 were not on the page:** ML4 records them |
| **Unverified, from memory, not read on an Apple page:** a quarantined app opened where it was downloaded or from a disk image, without being moved by Finder, runs from a read-only copy at a random path; an administrator's account drags into `/Applications` with no password, and another account is asked for an administrator's; files written by an app that is not sandboxed carry no quarantine mark unless the app asks for one; which role an API key needs to notarize | ML4 and ML5 measure the first and third; the second and fourth change only words |
| A script as a bundle's main program keeps its signature where copying can lose it; Apple's staff advise a small compiled launcher | `app.md`, section 12 (read 2026-11-28: developer forums thread 720057); not read again |

## 17. Not settled here

- **How the second Mac is installed from the image before `release` moves** (DL13). `install.sh` installs what `release`
  holds or a pushed tag, and nothing else, so either the tag is pushed before the session, or the session's Mac is not
  installed by the real image, or `release` moves before the download's ease check. The plan recommends the first, with the
  rehearsal file; the owner may prefer the third, since nobody is told of the download until the page is launched (item 7).
- **How item 4's second Mac was to be installed before this plan** is not written anywhere this plan read; the same knot
  holds for the pasted line.
- **The dialogs' behavior over a Terminal window** (ML2), and the notary's answer to the identifier (ML3).
- **The disk image's window** as Finder shows it with no arrangement was not looked at.
- **Whether `open.sh` may read the stamp's path itself,** or should ask `bin/auster` (a new exit code of `open --app`): the
  check's architecture lens is asked to weigh it. The stamp was chosen because a v0.1.4 `bin/auster` knows no such code.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-14 | 0, the draft | none yet | written from the code and Apple's pages; nothing measured, no test run | Fable 5.2 | Auster `c131c96` | drafted, not checked |

Key paths: `common/auster` (`au_app_ours`, `au_app_put`, `au_app_tidy`, `au_app_remove`, `au_cmd_app`, `au_cmd_open`,
`au_ask`, `au_yes`, `au_alert`, `AU_APP_FILES`, `AU_RE_APP`), `common/driver.sh` (`au_args`, `au_facts`,
`au_step6_question`, `au_device_name`, `au_step_app`, `au_step15_stamp`, `au_pair_end`), `common/updates.sh`
(`_auu_command`, `auu_open`), `common/app/`, `install.sh` (its header and `auster_install_main`), `tools/build-frontdoor`,
`tools/release-gate`, `docs/release.md`, `site/pages/install.html`, `site/build`, `tests/stubs/`, `registry.tsv`.
