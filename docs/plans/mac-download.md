# Auster on the Mac as a download

> **🔧 As-built (2026-12-15): partial, steps 1 to 5 and half of step 6 of section 12 built:** step 2 in `5e57efd`, step 3 in `e1618ce`, ML1 and
> its notes in `78f09a9`, step 4 in `a809ce6` (the tool) and `c85cf76` (the gate). **Step 1:** ML1 by tool (`docs/phase-4.md`): signed ad hoc with the
> hardened runtime, the launcher runs `open.sh` as its child under its fixed environment, `vtool` reads SDK 26.2, and opened
> with `open` the dialog is in front and a `.command` file reaches Terminal, so section 3 stands. **Step 2:**
> `download/` (`Info.plist`, `open.sh`, the launcher and its Go test, whose two hand mutants went red), `tools/build-download`
> (OUT, or `--src`), `download` and `docs/phase-4.md` in the mutant copy, `AU_APPS_SYSTEM` and the dialog answers
> (`STUB_DIALOG`, `STUB_DIALOG_LOG`) in `stub_env`; T257, T258, T261 without its pin clause, T98's source check reading
> `open.sh` (T98d). **Step 3:** `au_app_downloaded`, `au_app_script` and `au_app_system` in `common/auster`; the app's step,
> `au_app_tidy`, `auster app`, `auster remove`, `au_left` and the question's `App` line; T259, T260; T129 to T133 unchanged
> and green, T133's three mutants moved to the changed lines. Deviations: T261 reads the tracked tree from `git ls-files`
> (git put back for that file, as T39 does) and, in the mutant runner's copy, which has no `.git`, from its folders; it allows
> a `<placeholder>` after `codesign`'s `-s` and `--keychain-profile`, since this plan holds `-s <identity>`; its mutant (b)
> wrote the identity into `tools/build-download` until step 4 moved it onto `tools/sign-download`. `au_app_tidy` deletes only a
> script app, and `auster remove`'s line after the first yes drops "and its app" when no script app was removed. With a
> downloaded app in `/Applications` and an `Auster.app` at home that is not Auster's, nothing is said of it. T98d was
> observed red on T98's source check alone, not in a whole-suite run. **Step 4:** `tools/sign-download`; stubs of `codesign`,
> `hdiutil`, `xcrun` and `spctl`, which read and change a stand-in image (`tests/stub-lib.sh`), with `signing_guard`
> (`tests/helpers.sh`) behind them, which fails a call that reached no stub; T262; the gate's questions 13 to 15 and T39's
> cases; `docs/release.md`; four patterns in `.gitignore`. No real signing tool was run in that step.
> Deviations: the identity must be the certificate's whole name, since step 7 compares it with `codesign`'s first
> Authority (a hash or part of a name is refused); the notary is asked for JSON, and both exit 0 and the status `Accepted`
> are required; the tool fetches origin, refuses a commit that is not on its `main`, and refuses to run over SSH; the image is
> mounted in the tool's own folder, and detached by force if it is busy; the link to `/Applications` is checked too. The gate
> reads the identity from `AUSTER_SIGN_IDENTITY`, as the tool does, and names each failure of question 15 on a line of its
> own. `docs/release.md` gives the signing a section before "Each release", not a step, so that the step numbers other
> documents cite stand. T262 has two mutants more, (i) the signer not compared and (j) the image left mounted; T39's nine are
> T39r to T39z. **Changed 2026-12-15, after the first real run** (ML3, `docs/phase-4.md`): the tool sent the image with
> `--wait`, one of `notarytool`'s questions timed out after hours, and the signed image was deleted as if refused.
> Section 9's steps 5 to 8 are as rebuilt: the image sent once, kept in DL10's folder under `waiting/` until it is
> pinned or refused, asked after through questions that get no answer, and gone on with by `--resume`; T262's mutants
> (k) to (n). **Step 6, its first half, 2026-12-15:** the second image, made from `22a99f4`, was accepted by the notary and
> stapled (ML3), and its pin is `download/pin.tsv`, with T261's pin clause and its mutant (c). Step 7 is to
> come. **ML4 and ML5, 2026-12-19** (`docs/phase-4.md`), on the second Mac in an administrator's account that
> had never had Auster: one question from macOS in all, the install started from the image's window as from Applications,
> Terminal ran the command file with no prompt; the installer's list breaks mid-word in Terminal's 80-column window. **After the second check, 2026-12-17:** what section 8 gives the installer's window (`au_fetch_far`, `au_again` and
> the wait for Return in `au_pair_end`, `common/driver.sh`; T282, T283), the notary's log printed for an accepted image too
> (`tools/sign-download`, T262o), and the gate's comparison of the app in the image with the commit's files (T39aa). Nothing
> that goes into the app changed, so the pinned image stands. Verify against: `download/pin.tsv`, `download/`, `tools/build-download`, `common/auster`
> (`au_app_*`, `au_cmd_app`, `au_left`, `au_remove`), `common/driver.sh` (`au_facts`, `au_step_app`),
> `tests/stubs/osascript`, `tests/helpers.sh`, `tests/t257` to `t262`, `tools/sign-download`, `tools/release-gate` (its
> `download`), `tests/t39-release-gate.sh`, `docs/release.md`.
>
> **Status: check-it'd 2026-12-17 — build-ready-with-fixes (pass 2, on Fable: the fold of the pass of 2026-12-14, and what was
> built since), its corrections folded (section 19).** It is `SPEC.md`'s item 3a, on the way to v0.2.0, and the plan that
> `app.md`, section 12, item 5, and `docs/conventions.md` ("the rest is a plan of its own") leave open. Asked for by the
> owner on 2026-12-14: "can we make the version for the imac drag and drop into the application folder?", and, offered
> "right after v0.2.0" or "in v0.2.0": "In v0.2.0". Two decisions taken at the check, the same day: the install's questions
> are "Typed in Terminal" (DL5), and the download is tried "After publish" (DL13). Code is cited by function name as it
> stands at `0363cac`. Facts read from Apple's pages are dated in section 16 and are not measurements; section 11 lists what
> is measured first. Decisions carry the prefix DL, measurements ML. The checks' corrections are listed in sections 18 and 19.

## 1. What it is, and what decides

A household downloads one file from the guide's Install page, `Auster.dmg`, opens it, drags Auster into Applications and opens
it. The app says what is about to happen, and on a yes runs today's installer for the person in a Terminal window, where they
read each step and type the install's three answers. When the install ends, the same app opens the chat page, as today's
app does.

It is the smallest thing that makes that true:

- **The installer is today's, called as today.** The app fetches `install.sh` from `release` and runs it as
  `install.sh <recipe id>`, as the pasted line does, the way `Update Auster.command` runs an update (`common/updates.sh`,
  `_auu_command`). No step of the install is written a second time, no option is added to `install.sh` or the driver (its window
  says more since 2026-12-17: section 8), and the app works with every release since v0.1.0.
- **The app holds no logic,** as today's does not (`app.md`, section 1): it opens the page through `auster open --app`, or
  starts the install. So it changes rarely, and an update of Auster does not need to replace it (section 6).
- **It is not the window.** `mac-app.md` (phase 7) plans an app with screens, in `mac/`, in Swift. This plan builds none of
  it, takes nothing from `mac/`, and leaves its measurements (MM1 to MM5) to it. What the window will replace here is named
  in section 14, so that nothing more is spent on those parts than the release needs.

**What notarization covers, and what it does not.** Apple's check covers what is in the image: the launcher and `open.sh`.
`install.sh`, the tree it fetches, `bin/auster` in the person's data root and the models are outside it, as they are for the
pasted line: they are covered by HTTPS, the commit `install.sh` fixes and checks against the archive, and the registry's
sha256s. The page says only what macOS itself shows, and never that Apple checked the install.

**What decides is the ease check** (section 14, criterion 7): someone in the household who is not the owner installs Auster
on a Mac from the Install page alone, after the release. A download that passes every test and fails this is not offered on
the page; the one-line install stays, so the release is not lost with it.

"Does it ship?" (`CLAUDE.md`), asked of the whole: it is in the release (item 3a), and the smaller forms were weighed part by
part (sections 3, 6, 8 and 14). Item 4's second Mac is not installed from it: it is installed as `photos.md` decided (VD7),
and the download is tried after the release (DL13).

**Why the download matters more than it looked** (section 16): from macOS 26.4, a command pasted into Terminal from a browser
on a Mac where Terminal has not been opened for 30 days, and with no developer tools, stops at a warning that the paste may be
malware, until the person chooses to paste anyway. On a household's Mac the pasted line meets that warning; the development
Mac, with Xcode, never shows it. The download pastes nothing.

## 2. What is there today, read from the code

| What | Where | What it means here |
|---|---|---|
| Today's app is four files written by the installer into `~/Applications/Auster.app`, unsigned, a bash script as its program | `common/app/`, `AU_APP_FILES`, `au_app_put`, `au_app_build` (`common/auster`); `au_step_app` (`common/driver.sh`) | It is made on the Mac, so it carries no quarantine mark and opens with no prompt (`app.md`, section 3). A downloaded copy would carry the mark and be refused, so the download needs a signature and Apple's notarization |
| An app is "Auster's" when its `Info.plist` names `local.auster.app` | `au_app_ours`, `AU_RE_APP` | A signed app with the same identifier (kept by the owner, 2026-11-28) passes this test. Today's `au_app_put` would then find its files different from the tree's and replace it with the script app. Section 5 changes that |
| The app is replaced whole, by two renames, and deleted by `auster remove` at its first yes | `au_app_put`, `au_app_tidy`, `au_app_remove` (which checks only `au_app_ours`) | Both are done by bash under Terminal or launchd. For a notarized app Apple says only software of the same team may do so (section 16). This plan has bash do neither to a signed app (sections 5 to 7) |
| The driver sources the tree's `common/auster`, not the installed one | `common/driver.sh`, line 112 | An update from v0.1.4 runs v0.2.0's app step, so the rules of section 5 hold on that update too |
| An update is a `.command` file made in a folder of its own and handed to Terminal with `open -a Terminal` | `_auu_command`, `auu_open` | The first open does the same for an install (section 4) |
| `install.sh <recipe id>` installs what `release` holds; an option it does not know ends in usage, exit 2 | `install.sh`, `auster_install_main` | The app passes only the recipe id, so any release's `install.sh` takes it (section 8) |
| A first install asks three things on the terminal: keep awake, how many people, and the first device's name | `au_step6_question`, `au_device_name`, `au_yes`, `au_ask` | Typed, as today, in the window the app opened (DL5) |
| An install that never finished has no stamp; the stamp is the last thing written | `au_step15_stamp`, `AU_HAD_STAMP`; the stamp is `_update/scripts` (`common/updates.sh`, header) | The app tells "installed" from "not yet" by that one file (section 4) |
| A compiled program is already built for Auster: the front door, in Go, on the development Mac, the same bytes from the same sources; its hash is kept outside the folder it hashes (`common/frontdoor.src`) | `tools/build-frontdoor`, `tools/release-gate` questions 9 to 12 | The launcher is built the same way (section 3); the pin keeps out of its own hash (section 9) |
| Files `curl` fetches carry no quarantine mark and run | `front-door.md`, FD2; `v0.1.md`, BD2; `docs/phase-1.md`, step 4 | Unchanged: after the app, everything is fetched as today |
| The guide's Install page is written for the pasted line | `site/pages/install.html` | Section 10 says what it becomes |
| A release has eight steps and a gate; nothing in them makes or attaches a file; the tag is pushed at step 6 | `docs/release.md`, `tools/release-gate` | Section 9 adds the image |
| The mutant runner copies a fixed list of the tree's folders; `stub_env` sets the test variables | `tests/run.sh`, the copy list; `tests/helpers.sh`, `stub_env` | Both gain the new folder and variable (section 13) |

## 3. The app that is downloaded

Its sources are a new folder of the tree, `download/` (not `mac/`, which is the window's, and not `common/app/`, which stays
the script app's):

| File in the bundle | From | What |
|---|---|---|
| `Contents/Info.plist` | `download/Info.plist` | As `common/app/Info.plist`: the identifier `local.auster.app`, `LSUIElement`, `LSMinimumSystemVersion` 27.0, with `CFBundleShortVersionString` and `CFBundleVersion` beside them (DL14). No `NSUpdateSecurityPolicy` (section 6) |
| `Contents/MacOS/Auster` | `download/launcher/` (`go.mod`, `main.go`), Go | The compiled launcher `app.md`, section 12, item 1, asks for: it finds its own bundle, runs `/bin/bash` on `Contents/Resources/open.sh` as its child with standard input from `/dev/null` and a fixed environment, and exits with its code; a missing `open.sh` exits 1. About forty-five lines, arm64 only, built with the Go and the flags `tools/build-frontdoor` uses (`-trimpath -buildvcs=false -ldflags='-s -w'`) |
| `Contents/Resources/open.sh` | `download/open.sh`, bash 3.2 | What the app does (section 4). A resource, sealed by the signature; bash reads it, so macOS does not judge it as a program |
| `Contents/Resources/Auster.icns`, `Contents/PkgInfo` | `common/app/` | The same files; a test holds them equal |

**The launcher's environment is fixed.** It passes the child `HOME`, `USER`, `LOGNAME`, `TMPDIR` and `LANG` from its own,
`PATH=/usr/bin:/bin:/usr/sbin:/sbin`, and nothing else, so `BASH_ENV`, `AU_*` and anything set with `launchctl setenv` never
reach bash: the hardened runtime closes injection into the launcher, and this closes it one layer down. `open.sh` calls
`osascript` by name on that `PATH`, as `au_alert` does, so that a test's stub is reached when a test runs it directly.

**Why Go and not C,** which Apple's staff used for their example: Auster's compiled code is Go (`CLAUDE.md`, Stack), its
toolchain is on the development Mac, and the gate already rebuilds and tests Go. An `osacompile` applet would drop the
launcher but run Apple's stub with bytes from the OS; not clearly smaller. **Why a child and not `exec`:** the program macOS
started stays the app's program for as long as it runs. Nothing the app does needs a permission (an alert or a dialog with no
`tell application`, which needs no Apple Events entitlement; `open`; a file in `$TMPDIR`), so how macOS attributes a
permission through the launcher (`app.md`, section 12, measurement 3) is not measured here: no answer would change this
build. If a `tell application` is ever added under the app, it needs the entitlement, a usage string and the person's yes.

`tools/build-download OUT` makes the unsigned bundle in an empty folder; `tools/build-download --src` prints the sha256 of
the files that go into the bundle (`download/Info.plist`, `download/open.sh`, `download/launcher/go.mod` and `main.go`, and
the two shared ones), the way `tools/build-frontdoor --src` does. It leaves out `download/pin.tsv`, which records that hash,
and `download/launcher/main_test.go`, so that a change to the test alone needs no new image. The launcher's binary is not
committed: unlike the front door, no Mac takes it from the tree.

## 4. What the app does when opened

`open.sh` does one of three things, each time it is opened:

1. **Auster is installed** (the stamp `~/Library/Application Support/Auster/_update/scripts` is a regular file): if
   `bin/auster` can be run, it runs `bin/auster open --app`, exactly as today's script does (`common/app/Auster`), with the
   same fallback alert for an exit code other than 0 or 1; if it cannot, the same fallback alert. On a Mac still on v0.1.4
   this opens that version's page; nothing in the app depends on v0.2.0. The stamp's path becomes part of the contract that
   never moves (`v0.1.md`, D3.9), since every downloaded app reads it for good.
2. **Auster is not installed, or its install did not finish** (no stamp): one dialog, its sentences passed as arguments:
   "Auster is not installed on this Mac yet. Installing opens a Terminal window that shows each step, says what it would
   download, and asks before anything large is downloaded or changed. If Auster is installed for another account on this
   Mac, choose Not now and open it there." Buttons: **Not now**, **Install**. Not now, or the dialog closed, or `osascript`
   failing, ends there with nothing written.
3. **On Install:** it writes `Install Auster.command`, mode 0700, in a folder of its own made by `mktemp -d` and checked to be
   0700, and hands it to Terminal with `open -a Terminal`. If Terminal cannot be opened, one alert says so and the folder is
   removed.

**`Install Auster.command`** is the update's file with an install's words (`_auu_command` is its model; a test holds the
`curl` line and the check of GitHub's answer equal to the update's). It holds constants only, written into it by `open.sh`:
the path of `curl`, the address of `release`'s `install.sh`, and the household recipe's id. It reads nothing from its
environment. It fetches `install.sh` into a file beside itself (`curl -q --proto =https --proto-redir =https --tlsv1.2
--max-filesize 1048576`, so the person's curl settings are ignored), checks it is a regular file and not a link, runs it
only when GitHub answered 200, as the pasted line runs it: `/bin/bash -c "<install.sh>" auster-install <recipe id>`, says
one closing sentence by the installer's exit code, and removes itself and its folder, when interrupted too. The closing
sentences: 0, "Auster is installed. You can close this window."; 1, "Nothing was installed. You can close this window.";
any other, "The install did not finish: the lines above say why. Open Auster again to try again. You can close this
window." When the installer could not be fetched: "Auster could not fetch its installer from GitHub: <the reason in plain
words>. Check the internet connection, then open Auster again." (as T139's sentences, with no curl exit code). The pairing
of the first device starts in the same window when the install ends (`au_pair_end`), once the person presses Return (section
8).

**Opened again while the install runs,** the app finds no stamp and offers the install again; a second run is refused by the
driver's lock with its own sentence, and changes nothing. **Opened after an install that stopped** (the window closed during
the download, or a failed check), the same offer goes on from where it stopped: the downloads resume (`au_step7_model`); an
install that had reached `serving` goes through the update's questions, typed in the same way. So there is no state from
which the app leads nowhere.

**The recipe id is a constant of the app,** as it is of the pasted line. A test holds it equal to `registry.tsv`'s
`household-assistant` recipe and to the guide's line. Ids are minted and never reused (A1), so it does not go stale.

**Terminal, and what is typed** (DL5, the owner's, 2026-12-14: "Typed in Terminal"). Terminal is where the install is shown:
a download of up to 44 GB that takes from tens of minutes to hours, whose lines say how far it is (since 2026-12-17: section
8), what failed and what to do. Anything smaller than a window that replaced Terminal would have to show the same, which is
`mac-app.md`'s window. Run there, the installer is Terminal's child exactly as with the pasted line, so every answer macOS gave in the measured installs
still holds. The person types the three answers the install asks today: yes to keeping the Mac awake, yes to the number of
people, and the first device's name. The page tells them so (section 10). Nothing is pasted. Whether this passes is the ease
check's to say (criterion 7); if it does not, dialogs are a plan for v0.2.1, with their costs as the check found them
(section 18).

**No check of where the app is opened from** (DL6). Opened from the disk image's window or from Downloads, without being moved,
macOS runs it the first time from a randomized read-only copy (section 16), and `open.sh` needs nothing from its own place:
the install runs the same, and since no signed app is then in an Applications folder, the installer writes the script app
as it does today (section 5). The person ends with a working Auster either way. ML5 measures it; if it fails, the launcher
gains an alert that says to drag first.

## 5. Where the app lives, and one copy

**The signed app's place is the Mac's Applications folder, `/Applications`,** because that is where a drag onto the disk
image's shortcut puts it and where a household looks. An account that is not an administrator is asked for an administrator's
name and password by Finder (unverified; ML4). Someone who has neither drags the app to the Desktop and opens it there, which
works from anywhere (DL6): the Applications folder of the home folder, which would do as well, does not exist in a new
account until something makes it (ML4 looks). Auster treats both Applications folders alike. **Auster itself still writes
nothing in `/Applications`** (`docs/conventions.md`, "Never written"):
the person puts the app there, and no program of Auster's writes, replaces or deletes it. Programs read `/Applications`
through `AU_APPS_SYSTEM`, which defaults to it and which every test sets to an empty folder of its own (section 13).

**A downloaded app** is, to Auster's programs, an app that passes `au_app_ours` and holds a regular file
`Contents/_CodeSignature/CodeResources` (a new `au_app_downloaded`; no program is run to tell). **The script app** is one that
passes `au_app_ours` and is not downloaded. The test is only ever used to leave a downloaded app alone, so a forged one gains
nothing; and every removal of an app removes only a script app.

**The rule, held by the app's step** (`au_app_put`, so by a first install, every update that reaches its stamp, and `auster
app`):

| On the Mac | The step |
|---|---|
| A downloaded app in `/Applications`, and the script app in `~/Applications` | Writes no app. The script app is removed, with one sentence: "The app Auster in the Applications folder of your home folder was removed: the one in this Mac's Applications folder takes its place." |
| A downloaded app in `/Applications`, and nothing of Auster's at home | Writes nothing. `~/Applications` is not made |
| A downloaded app in `~/Applications`, whatever is in `/Applications` | Left exactly as it is, whatever the tree's files are. Nothing is written and nothing is said |
| Neither place holds a downloaded app | As today: the script app is written, compared and replaced whole (`app.md`, section 5) |
| An `Auster.app` in `/Applications` that is a link, or names another identifier | Counts as none there |

The install's question says which: its `App` line reads, with a downloaded app present, "Auster, in an Applications folder,
opens the chat page on this Mac. The install adds no other app."

**A Mac that already runs Auster.** Nothing is asked of it. Its update from v0.1.4 to v0.2.0 keeps the script app in
`~/Applications`, rewritten when its files change, as every update since v0.1.0 has. If the household later downloads the
signed app and drags it into `/Applications`, it opens the chat page at once (case 1 of section 4), and the next update or
`auster app` removes the script app, by the first row. Until then there are two apps named Auster, which do the same thing.
**The script app stays in the tree** (`common/app/`), for the one-line install, for Macs that never download, and for a
release that has to go back.

**One known edge, left as it is:** on a Mac still running v0.1.4's programs, that version's `auster app` or `auster remove`,
typed by hand, would replace or delete a downloaded app that sits in `~/Applications`, or be stopped by macOS. The guide
tells a household to drag into the Mac's Applications folder, and v0.2.0's update ends the edge.

## 6. Updates

**`auster update` does not touch a downloaded app,** in either place (section 5). The app holds no logic, so a new version of
Auster is new programs in the data root and the same app. This is the answer to App Management for v0.2.0: nothing of
Auster's tries to change a notarized app, so macOS has nothing to block, and `NSUpdateSecurityPolicy` is not declared. Apple
lets software of the same team update an app with or without that key (section 16), so leaving it out now closes nothing for
the window later.

**When the app itself changes** (a change to what `--src` hashes, which the gate notices: section 9), a new disk image is
signed and attached to the release, and the changelog says in one sentence that a household may download Auster again and
drag it over the old one; Finder asks whether to replace it. The old app keeps working meanwhile, because what it calls is
fixed: `auster open --app` (since v0.1.0), `install.sh <recipe id>` (since v0.1.0) and the stamp's path, all under D3.9.

**Not built:** the app replacing itself, or the installer fetching the signed app by sha256 (`app.md`, section 12, items 2
and 3). Both belong to the window (`mac-app.md`, section 8, MW8 and MM4), which will change often enough to need them. So
`app.md`'s measurements 1, 2 and 4 are not made here: with no program replacing the app, no answer changes this build.
`mac-app.md`'s section 8 and MM4 put the window in `~/Applications`, written by Auster; DL1 and DL2 change that, so they are
re-planned against this plan before the window is built (criterion 9).

## 7. `auster remove`, `auster app`, `auster open`

- **`auster remove`** removes the script app at its first yes, as today, and leaves a downloaded app where it is, with one
  sentence: "The app Auster in the Applications folder was not removed: Auster did not put it there. Move it to the Trash
  yourself." Its opening sentence and the closing "what is left" line (`au_left`) name the home folder's app only when the
  script app is there. B8's "Nothing else on the Mac was touched by Auster" stays true. Opened after a removal with both
  yeses, the app offers to install again; after the first yes only, the stamp and `bin/auster` remain, and the app runs
  `open --app`, which says Auster is not serving.
- **`auster app`** with a downloaded app present writes nothing, applies section 5's rows, and says: "The app Auster is
  already in an Applications folder, so nothing was written."
- **`auster open`** and `open --app` are unchanged.

## 8. The questions, and what the window says

**The questions are unchanged** (DL5, the owner's, 2026-12-14). The app runs `install.sh <recipe id>`, which asks what it asks
today, typed in the window the app opened: keep the Mac awake, how many people, the first device's name. No option is added to
`install.sh` or to the driver, so the app holds no new contract, and works against `release` whatever version it holds, before
v0.2.0 as after.

**Three things the second check found in that window,** where this plan's promise is kept or lost. All three are the driver's
(`common/driver.sh`), so they come with the release, serve the pasted line and an update as well, and need no new image. Built
2026-12-17:

1. **The download says how far it is** (`au_fetch_far`). Until then the window printed "Fetching ... (44.4 GB)..." and nothing
   more until the end, hours later on a home connection, and a window that looks stopped gets closed. Now it says that it will
   say how far it is and that the Mac can be used meanwhile; then, after the first minute, at each tenth, and whenever ten
   minutes have passed without a line, "  4.5 GB of 44.4 GB so far, about 35 minutes left.", worked out from what this run
   fetched; and at the end "All of it has arrived. Checking it...". Plain lines, no bar that redraws itself, so that a log or a
   scrolled window reads the same.
2. **It waits for the person before it shows the code** (`au_pair_end`): "Take the phone or iPad that comes first, then press
   Return here to see the code it scans." A code is offered for half an hour, and whoever went away during the download came back
   to one that no longer worked and to a command to type. The install is whole before the wait, stamp and all, and the lock is
   given back, so a closed window loses nothing but the pairing. An answer file that has ended goes on at once, as a test's does.
3. **It speaks to the person who has no line to paste** (`au_again`). With a downloaded app in either Applications folder, the
   sentences of an install that stopped say "open Auster again" where they said "paste the line again" (since 2026-12-19 "open
   Auster again, or paste the line again if that is how you began": on the second Mac an app there had told an install begun by
   pasting to open Auster, `docs/phase-4.md`; owner: "Accept all four"), and the install says
   "On this Mac, the app Auster opens the chat page from now on: open it again when this is done." Opened without the drag (DL6) the
   window still names the line; the command file's own last sentence, right below, says to open Auster again. Left as they
   are: `install.sh`'s one such sentence, said before the driver is there, and those of an installed Auster's commands, which are
   typed in Terminal and are the window's to replace.

## 9. How an image is signed, notarized, pinned and released

**Where:** on the development Mac, at its own screen (over SSH the login keychain is locked), by one tool,
`tools/sign-download`, run by hand. Not on a hosted runner: that would put the signing key's export and the notary's
credential into a service's secrets, for a file that changes a few times a year.

**What the tool does,** in order, each step stopping the rest when it fails:

1. A `git archive` copy of a pushed commit of `main` (the one named, or `origin/main`), in a new folder made by `mktemp -d`;
   `tools/build-download` from that copy. So the pin names a commit anyone can read.
2. `codesign -f --timestamp -o runtime -s <identity>` on the app (the hardened runtime and a secure timestamp, which
   notarization requires). The launcher is the bundle's one piece of code, so one signing covers it; `--deep` is not used.
3. A folder holding `Auster.app` and a link named `Applications` to `/Applications`, filled with `ditto`; then
   `hdiutil create -volname Auster -srcfolder <folder> -format UDZO Auster.dmg`. No background picture and no arranged
   window (DL12).
4. `codesign --timestamp -s <identity> -i local.auster.app.dmg Auster.dmg` (Apple: the image's identifier is the code's
   bundle id with something added, and no other product's).
5. The signed image moved into DL10's folder under `waiting/`, with what it was made from, and
   `xcrun notarytool submit Auster.dmg --keychain-profile <profile>`, without `--wait`; then `xcrun notarytool info` on that
   submission every half minute for up to an hour. A question that gets no answer is asked again. The notary's log is
   printed either way, since Apple says to read it even for an image it accepts; `Accepted` goes on, its issues to be null; a
   refusal removes the image and stops.
6. `xcrun stapler staple Auster.dmg`. One submission, of the image, which Apple says covers the app inside; the image alone
   is stapled (DL11).
7. Checks, with macOS's own tools: the image mounted read-only, `codesign --verify --strict` on the app in it, its link to
   `/Applications` there, and unmounted; `stapler validate` and `spctl -a -t open
   --context context:primary-signature` on the image (that command is from Apple's archived TN2206: if the first real image
   fails it, the command is suspected before the image); the signing authority of both equal to the identity given.
8. The stapled image is moved into DL10's folder under the name `Auster.dmg`, its pin line is computed from that file and
   printed, and the tool's folder and `waiting/` are removed. It writes nothing in the repo.

**A run that stops after step 4 keeps the signed image,** unless the notary refused it, because another needs the owner at
the screen: `tools/sign-download --resume` goes on from step 5, with the submission it has. It asks for no key, signs
nothing, and sends the image only if no submission of it was written down, which the first run's yes covered (one that arrived
and whose answer was lost is sent a second time, which harms nothing). While an image waits no other is
made; deleting `waiting/` gives it up. The notary's credential cannot be read while the Mac's screen is locked (measured
2026-12-15), so a locked Mac gets no answer, and the tool goes on asking.

The tool calls `codesign`, `hdiutil`, `xcrun`, `spctl` and `git` by name on `PATH`.

**The identity and the profile are given when it runs,** as `AUSTER_SIGN_IDENTITY` and `AUSTER_NOTARY_PROFILE`, and are
written nowhere in the repo, as the team is given to `phone/install`. The tool passes the notary a profile's name only: no
password, key or account is ever an argument or in the environment. Records of measurements name the signer as "the owner's
LLC", never by the certificate's name, and output of `codesign -dv` or `spctl -a -vv` is never pasted into a tracked file
whole.

**The credentials, and where they are kept:**
- **The Developer ID Application certificate** and its private key: in the login keychain of the owner's account on the
  development Mac. Only the Account Holder can make one whose key is held on the Mac; an Admin's cloud-managed certificate
  does not serve `codesign -s` (section 16). No exported copy of the key is made (DL9): a lost key is answered by a new
  certificate, and images signed before keep opening, while every copy is one more way to leak it. If the owner makes one
  anyway, it is kept offline, never in the repo, `private/`, DL10's folder or a synced folder, with its password elsewhere.
- **The notary's credential** (DL9): a team key of App Store Connect's API with the least role that notarizes (Developer,
  shown by ML3), stored once in a keychain profile with `xcrun notarytool store-credentials`, typed by the
  owner in a Terminal window of their own, outside any agent session, so that no secret reaches a transcript. Its `.p8` is
  kept as AS6 says (`app-store.md`) and deleted once the profile holds it; a lost key is revoked and a new one made. The
  profile is kept in the data protection keychain, shown in Keychain Access as `com.apple.gke.notary.tool` (under iCloud, or
  Local Items when iCloud Keychain is off), which is where it is found and removed. **Not an app-specific password:** it
  belongs to the Account Holder's Apple Account, and Apple describes such passwords as the way other apps reach that
  account's iCloud mail, contacts and calendars, so a leak would expose those; offered only if that account keeps none of
  them in iCloud.

**Which steps are the owner's yes:** making the certificate; making the key and the profile; **each run of
`tools/sign-download`,** since it signs in the LLC's name and sends a file to Apple, with macOS's prompt for the key answered
**Allow** at the screen, twice a run (the app and the image), never Always Allow, which would let any program of the account,
an agent session included, sign as the LLC unasked; and "publish", as now. **Whether that is still so is looked at before each
run** (`docs/release.md`; criterion 11): in Keychain Access, the private key, Access Control, "Confirm before allowing access"
is chosen and no program is listed. The same key signs the LLC's other download, whose tool suggested Always Allow
(section 11), and the notary's profile never asks. Building the unsigned bundle, signing a scratch
copy ad hoc for a measurement, and every test are not.

**If the key or the profile leaks:** the owner revokes the certificate at developer.apple.com and the key in App Store
Connect, makes new ones, and a new image is signed and pinned for the next release. Images signed with a revoked certificate
no longer install or open, so the changelog and the page say to download Auster again; installed servers, their jobs and the
one-line install do not depend on the app.

**Pinned before the release commit.** The app holds nothing of a version's, so an image is made from an ordinary pushed
commit of `main`, days before a release if need be, and its line is committed to `download/pin.tsv`:

`auster-download` TAB `1` TAB the app's version (`CFBundleShortVersionString`) TAB `Auster.dmg` TAB its size TAB its sha256
TAB the sha256 of the sources it was built from (`tools/build-download --src`) TAB the commit it was built from TAB the date.

No program on a household's Mac reads it: a browser fetches the image, and Gatekeeper refuses a modified one (not a wholly
different notarized one, which is why the gate checks the pin and the signer). The pin is for the gate, the guide and anyone
who wants to compare (`shasum -a 256`). **The pin does not keep the attached file from being swapped after step 7's check:** whoever
holds the project's GitHub credential could put any developer's notarized image in its place, and only a household that compares
would notice. GitHub's immutable releases close that (its documentation, read 2026-12-17): once such a release is published, its
files cannot be changed or deleted, nor its tag moved, by anyone, while its text can still be edited; the five releases so far
are not immutable and hold no file. It is a setting of the repo's, turned on 2026-12-17 on the owner's word (DL15), and it holds for
releases published after that.

**The image is kept** between its signing and each release in `~/Library/Developer/Auster/download/`, a new place outside the
repo (a signed release file, not part of the tree), which needs the owner's yes and a line in `CLAUDE.md` before it is made
(DL10).

**What joins `docs/release.md`:**
- **Before step 1,** when the gate would say the image is stale: the owner's yes, `tools/sign-download`, the pin's line
  committed. Before it, the look at the key's access. The change to the app carries the next release's number in both of
  `Info.plist`'s version strings (DL14), which nothing else checks. While an image waits for the notary, `main` cannot be
  released: an urgent release reverts the app's change first, and the pin and the kept image stand.
- **Step 3, the gate,** three questions more: (13) `download/pin.tsv` is one well-formed line and its sources' sha256 is the
  commit's own (`tools/build-download --src`), so a change to what it hashes without a new image fails; (14) `go vet` and
  `go test` pass on `download/launcher/`, with the Go the front door's questions name; (15) given `--image FILE` and the
  identity, the file has the pin's size and sha256; mounted read-only (`hdiutil attach -nobrowse -readonly`, detached after),
  its app passes `codesign --verify --strict` and holds the commit's own `open.sh` and `Info.plist`, so that a pin whose sources
  were edited by hand in place of a new image fails; the image passes `stapler validate` and `spctl`; both are signed by the
  identity given. Without `--image` it fails, saying the image must be shown.
- **Step 7, the release page:** the kept file, named `Auster.dmg` (the asset's name, and so its address, is the file's own;
  `gh`'s `#` sets only a label), is attached with `gh release create` to a draft, compared with the pin there, and only then published (a published file
  cannot be replaced, DL15; changed 2026-12-17, untried before v0.2.0). Then the published file is fetched with `curl` from
  `https://github.com/macaiport/auster/releases/download/vX.Y.Z/Auster.dmg` and its sha256 compared with the pin. Every
  release carries the image, the same bytes while what `--src` hashes has not changed, so that the guide's link, which names
  the version, always answers.

## 10. The guide's Install page

Written with item 5, after the download's trial (section 12, step 9) where it changes the words. What it says, in order:

1. **Before you start,** as now, with two sentences more or changed: "Install in the account that stays logged in on this Mac:
   Auster runs while that account is logged in", and, where it says to paste the installer line again after a VPN, "start the
   install again".
2. **Download and install,** the page's main way: a link, **Download Auster**, made by `site/build` from the version and the
   pin (`https://github.com/macaiport/auster/releases/download/{{version}}/Auster.dmg`), with the file's size. Then the steps,
   each a sentence: open `Auster.dmg` in Downloads; drag Auster onto Applications; open Auster from Applications, not from the
   disk image's window (ML5 found macOS asking only once, so this reason is rewritten with item 5); macOS says it was downloaded from the internet and that
   Apple checked it, choose Open (the words from ML4, as macOS 27 shows them); Auster asks whether to install, choose Install; a
   Terminal window opens, and nothing has to be typed in it until it asks. It asks whether Auster may keep the Mac awake, then
   shows a long list of what it would do, whose last line is the question: each is answered by typing `yes` and pressing Return.
   Then a name for the first device, such as Kitchen iPad. Then the wait: "The window says now and then how far the download is.
   Leave it open, and do not open Auster again meanwhile; you can use the Mac." Then the first device: "When it is done, take the
   phone or iPad, on the home Wi-Fi, press Return in the window, and point the device at the code." Last: "Close the window and open
   Auster from Applications: it opens the chat page on this Mac." And: "If Finder asks for an administrator's name and password you
   do not have, drag Auster to the Desktop and open it there."
3. **The question, and what a yes writes,** as now, with the app's line changed (it adds no app when you installed from the
   download), and, after the steps and not among them, that the disk image can be ejected and moved to the Trash.
4. **If it stops part way,** the window was closed, or the Mac restarted: open Auster again. It asks its three questions again
   and goes on with the download where it stopped. **If the window was closed before a device was paired:** open Terminal, type
   `auster pair` and press Return.
5. **To check the download,** for those who want to: the sha256 from the pin, and the one command that prints a file's.
6. **By one line in Terminal instead** (DL8): today's sections "Terminal", "The line" and "To look first", kept whole, under
   one heading, for a Mac reached over SSH, for `--check`, and as the way that needs no download. It says that macOS may stop
   the paste with a warning that it could be malware, and that the line is to be pasted anyway only when it was copied from
   this page. "Never by email" stays.
7. Removing (on its own page): `auster remove`, then the app to the Trash by hand.

**A form without the download** (section 14, "Going back"): the download's steps, its check and its link stand between two
markers, and `site/build --no-download` leaves them out and puts the one-line install first, as the page is today. So a trial
that fails costs one word at the launch, not a page edited by hand that its own build then refuses.

`site/build` fails when the pin is missing or malformed, and its header's list of what it reads gains the pin. The page's
obligations (`site.md`, section 8) gain two: the link's form, and the sha256 equal to the pin's.

## 11. Measured before the build

Each changes the build. Recorded in `docs/phase-4.md`, naming the signer only as "the owner's LLC".

| | Measured | Needs | If one way | If the other |
|---|---|---|---|---|
| ML1 | A bundle made by `tools/build-download`, signed ad hoc with the hardened runtime in a scratch folder (no quarantine mark), opened with `open`: the launcher runs `open.sh` as its child under its fixed environment, the dialog shows in front, a `.command` file reaches Terminal; and the launcher's build version and SDK read with `vtool -show-build` (Apple wants the macOS 10.9 SDK or later; today only the notary would say) | A tool; no certificate. At an unlocked Mac, as `scripts/phase-4/codes.sh` is | Works: section 3 stands | The hardened runtime stops the launcher or its child, or the SDK field is missing: an entitlement, a linker flag, or the launcher in C; decided again before step 2 of section 12 |
| ML3 | **Measured 2026-12-15 (`docs/phase-4.md`): accepted, under the Developer role.** The first real submission: the notary accepts the image, with the identifier `local.auster.app`, a Go launcher and a script as a resource, under the key's role | The certificate, the key and the profile; the owner's yes | Accepted: go on | Refused: by its log. If it is the identifier, the owner decides again before anything is published, since the identifier is for good (`app.md`, section 12, item 4); if it is the key's role, the owner gives the key the next role |
| ML4 | The notarized image downloaded in Safari on the development Mac's second account, where Auster has never been installed, **a standard account and not an administrator's if it can be made one**; dragged to `/Applications`; opened. What Safari, Finder and macOS show and ask at each step, counted, with their words, and a picture of each: the download's own question; the image's window, whether the drag is plain; what the drag asks, and whether the account has an Applications folder of its own; the first open. Then whether `Install Auster.command`, written by the app just opened, carries a quarantine mark, and whether Terminal runs it with no prompt. The install runs `release`'s `install.sh <recipe id>` and is left at its question: a picture of the window there (how the lines wrap, whether the question is in sight; its Address and Memory lines, with another account's Auster serving on that Mac); Auster opened again beside it; then the window closed, what Terminal asks, and nothing left behind. At the end the app is moved to the Trash, since `/Applications` is every account's | ML3's image; the owner at the second account for about twenty minutes | No mark, no prompt: section 4 stands; the count and macOS's words go to the guide | A mark or a prompt: `open.sh` removes the mark from the one file it just made, `xattr -d com.apple.quarantine` on that path, after checking it is a regular file and not a link (never `-r` or `-c`, never on the app, the image, the folder or `install.sh`), with a T257 case, and measured again; if Terminal still refuses, another way is planned and checked before the build goes on |
| ML5 | Before ML4's drag, the same app opened once from the mounted image's window; then, in ML4, whether the open from Applications asks macOS's question again. (Opened a second time, and from Downloads, as this row asked before, would change nothing: `open.sh` reads nothing from its own place, and that an app starts from the image was seen) | With ML4 | The install starts and runs the same: DL6 stands | It fails: the launcher checks its place and shows "Drag Auster into the Applications folder first, then open it there." |

ML1 was made by tool before any code. ML3 to ML5 need the certificate, so the code was built and tested against stubs first
(section 12), and what ML4 and ML5 find is folded before the download's trial. Neither sees anything after the yes: what macOS
shows then (a notice of background items, a question about the local network) only the trial sees. Since the app runs `install.sh <recipe id>`, ML4 and
ML5 work against `release` at v0.1.4, before the release.

**Seen meanwhile in 1launcher** (2026-12-16, its `docs/plans/signed-app.md`, SP1 to SP3: the same kind of download, signed by the same
LLC, macOS 27), and what the second check made of it:

- **ML4, its first half.** On a Mac that had never had the app, in an administrator's account, fetched with Brave and not Safari: the drag
  asked for no password; the first open asked one question, "… is an app downloaded from the Internet. Are you sure you want to open it?",
  with "Apple checked it for malicious software and none was detected."; a second open asked nothing. Opened from the image first, the app
  asks the same question there, and once more from Applications, so the page says to drag first. Not seen there either: Safari, a
  standard account, a first open with the network off. **Still ML4's own:** whether the `.command` file carries a mark, and whether
  Terminal runs it with no prompt.
- **ML5, in part.** An app opened from the mounted image does start. That its install runs the same from there is still to be seen.
- **Taken: the notary's log, read after an accepted image too.** `tools/sign-download` prints it since 2026-12-17. The pinned image's own was
  read that day: accepted, no issues, the app and its program both in its ticket.
- **Taken: one key for both.** The keychain holds one Developer ID identity, so "Always Allow", answered in either project's run, opens the
  key for both, and their tool suggests it where section 9 forbids it. The look at who may use the key is section 9's now, before each run.
- **Looked at: a name in what is built.** Their tool searches the built program itself for the Mac's and the account's names. Done by hand
  here for a bundle built from these sources: none found (T261 holds the path).
- **Not taken:** the app notarized and stapled by itself before the image is made. They do it so that a first open with the network off
  passes, which neither project has tried; Auster's install needs the network (DL11), and Apple says to notarize the outermost
  container only.
- **An app that replaces itself** can, in both Applications folders, from its own process and with no question from macOS, in an
  administrator's account (their SP3). Auster's needs none (section 6); if it ever should, the way is measured.

**Not measured, because no answer changes this build:** `app.md`, section 12's measurements 1, 2 and 4 (what stops a program
replacing a notarized app), since nothing replaces it (section 6); measurement 3 (permissions through the launcher), since
nothing needs one (section 3); measurement 5 (a changed identifier), since it does not change; how a dialog from a script in
Terminal behaves, since there is none (DL5); who owns an app that a non-administrator dragged in with an administrator's
password, since both places are treated alike (section 5); whether a Mac offline at first open accepts the unstapled app
inside, since the install needs the network (DL11).

## 12. Build order

Each step ends with its tests green and its mutants red. Steps 1 to 4 need no certificate.

1. **ML1,** by tool, recorded. Half a day.
2. **`download/`:** `open.sh`, the command file, `Info.plist`, the launcher with its `go.mod` and Go test;
   `tools/build-download`; `download` added to the mutant runner's copy list (`tests/run.sh`); `AU_APPS_SYSTEM` set by
   `stub_env`; the `osascript` stub answering dialogs from a file a test names; T257, T258 and T261 (without its pin clause).
   One day.
3. **One copy:** `au_app_downloaded`, the app's step, the question's `App` line, `auster app`, `auster remove` and `au_left`;
   T259 and T260; T129 to T133 read again, since their fixtures have no downloaded app and are to stay green unchanged. One
   day.
4. **`tools/sign-download`,** new stubs for `codesign`, `hdiutil` (attach and detach too), `xcrun` and `spctl`, and a Go
   stand-in through `AUSTER_GO_HOME` as T39 has; T262; the gate's three questions and T39's cases; `docs/release.md`. Two
   days.
5. **The owner's steps** (section 15): the certificate, the key and the profile. Under an hour of the owner's time.
6. **The first image:** the owner's yes; ML3; the pin committed, and T261's pin clause with it. Then ML4 and ML5 in one
   sitting at the second account, and their folds. Half a day, and the sitting.
7. **The page** (section 10), with item 5: `site/build`'s link and pin, its `--no-download`, its tests. Half a day to a day.
8. **Item 4's session** (`SPEC.md`), with its second Mac installed as `photos.md` decided (VD7: the driver from a clean copy
   of a pushed commit of `main`, a `tag` stamp, no tag made, `release` not moved). Not from the image.
9. **The download's trial** (DL13, the owner's, 2026-12-14: "After publish"), after "publish" and before item 7 launches the
   guide: on the second Mac, `auster remove` with both yeses, then someone in the household who is not the owner installs
   from the Install page's preview and the real image at its real address, as criterion 7 says. It installs the real v0.2.0
   with no code made for the trial, and leaves the second Mac on `release`. It costs a second download of about 15 GB and a
   second short sitting. If it fails, the guide is built with `--no-download` and launched with the one-line install, and the fix is v0.2.1.

**About six days of building,** with the plan's check before them, one sitting of the owner's at step 6, and the trial at
step 9.

## 13. Tests

Under `tests/run.sh`: `/bin/bash` 3.2, the bare PATH (T98), the stubs. **No test runs the real `codesign`, `spctl`,
`notarytool`, `stapler` or `hdiutil`, shows a real dialog, opens a real Terminal window or reads the real `/Applications`.**
`/Applications` is read through `AU_APPS_SYSTEM`, which `stub_env` sets to an empty folder of the test's own, as questions
are read through `AU_TTY`; without it, a signed app dragged into the development Mac's `/Applications` would change every
install test. New stubs log their arguments; a stub missing from `PATH` would let the real tool run, so T262 fails when any
of the four was not reached through its stub. `osascript` answers a dialog from a file a test names, and fails when the file
has no answer left; it never passes `display dialog` to the real one. `open.sh` honours `AU_CURL` and `AU_OPEN` as
`updates.sh` does (an absolute path of plain characters, or nothing is fetched or opened), which tests set and which the
launcher's fixed environment never passes. A downloaded
app in a fixture is a bundle with the identifier and a `Contents/_CodeSignature/CodeResources` file, signed by nothing.
The second check's two tests are T282 and T283: T275 to T281 are `start-with-mac.md`'s.

| Test | What | Mutants |
|---|---|---|
| T257 | `open.sh`, run directly with its stubs: with a stamp and a `bin/auster`, exactly `bin/auster open --app` and nothing else, its exit code passed on, the fallback alert for 2; with a stamp and no runnable `bin/auster`, the fallback alert. With no stamp: one dialog, its sentences as arguments; Not now, a closed dialog and a failed `osascript` write nothing and open nothing; Install writes `Install Auster.command`, mode 0700, in a 0700 folder of its own, holding the recipe id, the address and `curl`'s path as constants, and `open` is called once, with `-a Terminal` and that file. Terminal failing to open removes the folder and shows one alert | (a) Terminal opened without Install; (b) the install offered though the stamp is there; (c) the file in a folder others can read; (d) a sentence written into the script; (e) a failed `osascript` read as Install; (f) the command file reading `AU_CURL` when run |
| T258 | `Install Auster.command`, run with the stub `curl`: `install.sh` fetched into a file beside it, HTTPS only, at most 1 MiB, the person's curl settings ignored; run as `auster-install <recipe id>` only after a 200; each exit code's closing sentence; itself and its folder gone at the end, an interruption included; GitHub's failures in plain words, no curl exit code (as T139). Its address equals `_AUU_INSTALL_URL` and the line in `install.sh`'s header; its `curl` line and answer check equal the update's; its recipe id equals `registry.tsv`'s `household-assistant` | (a) a 404's body run; (b) fetched into a pipe; (c) another recipe's id; (d) the file left behind; (e) plain HTTP allowed; (f) `-q` dropped; (g) `--proto-redir` dropped; (h) `--tlsv1.2` dropped |
| T259 | The app's step with a downloaded app: in the system folder and the script app at home, the script app is removed with its sentence and nothing is written; in the system folder and none at home, nothing is written and `~/Applications` is not made; at home, its inode and every byte stay, though the tree's files differ; in both places, the one at home stays; a link or a foreign identifier at the system path counts as none, and the script app is written as in T129. The question's `App` line says which. `auster app` writes nothing and says so | (a) a downloaded app at home replaced; (b) both copies left; (c) a link or a foreign app trusted; (d) `~/Applications` made; (e) the home downloaded app deleted while one is in `/Applications` |
| T260 | `auster remove` deletes no downloaded app, in either place, and says the sentence that names the Trash; its opening sentence and `au_left`'s line name the home app only when the script app is there; the script app goes at the first yes as in T133 | (a) the downloaded app deleted; (b) nothing said; (c) the home app named when none was removed |
| T261 | `download/`: `Info.plist` passes `plutil -lint`, names `local.auster.app`, the floor of `AUSTER_MACOS_FLOOR`, and a version equal to the pin's; the icon and `PkgInfo` named equal `common/app/`'s; the bundle `tools/build-download` makes holds exactly the listed files; the launcher's binary holds no `/Users/` string; `--src` does not change when `pin.tsv` or `main_test.go` changes, and does when any bundled file does; `download/pin.tsv` is one line of its form (from step 6). The tracked tree holds no signing identity (`Developer ID Application:` followed by anything but a placeholder), no team (`([A-Z0-9]{10})`), no `codesign -s` argument but `"$AUSTER_SIGN_IDENTITY"` or `-`, no `--keychain-profile` argument but `"$AUSTER_NOTARY_PROFILE"`, and no email address outside an allowed list | (a) another identifier; (b) an identity written into the tool; (c) a pin of eight fields; (d) a team in a measurement record; (e) `-trimpath` dropped; (f) `pin.tsv` hashed by `--src` |
| T262 | `tools/sign-download` against the stubs: built from a `git archive` copy; the app signed with the runtime option and a timestamp, without `--deep`, before the image is made; the image signed with its identifier; the notary given a profile's name and no other credential; stapled only after an accepted answer; the checks run, the image mounted and detached, and the signer compared; the notary's log printed for an accepted image too; the image moved into the kept folder as `Auster.dmg`; one pin line printed, from that file; with no identity or no profile, or a refused submission, it stops, prints no pin and leaves no folder; stopped after the signing for any other reason, a notary that does not answer among them, it keeps the signed image and `--resume` goes on with it, signing nothing and sending it only if it was not sent; a question that gets no answer is asked again; no other image is made while one waits; the repo's tree is unchanged after every case; every tool reached through its stub | (a) no runtime option; (b) stapled after a refusal; (c) a password as an argument; (d) a pin printed for an image not stapled; (e) the pin written into the tree; (f) `--timestamp` dropped; (g) `--deep` added; (h) built from the working tree; (i) the signer not compared; (j) the image left mounted; (k) one question not answered ends the run; (l) the signed image lost when it stops; (m) another made while one waits; (n) sent again when resumed; (o) an accepted image's log not read |
| T98 | Its source check reads `download/open.sh` | (a) `python3` in `open.sh` |
| T39 | The gate's questions 13 to 15: a changed bundled file with the old pin fails; a malformed pin fails; `go test` failing on the launcher fails; no `--image` fails; an image of another size or sha256 fails; a failing check (stubbed) fails; another signer fails; an app in it that is not the commit's fails, though the pin's sources were made to agree; the image is detached after | one for each (the last, T39aa) |
| T146 | The guide: the Install page's link is exactly the release's address for `Auster.dmg` at the version, and the sha256 and size shown are the pin's; the build fails with no pin; `--no-download` gives a page with no link to it and the one-line install first | (a) another host; (b) a sha256 typed into the page; (c) the link left in by `--no-download` |
| T282 | A model that arrives in parts, a second apart: the window says that it will say how far it is, then how much has arrived and roughly how long is left, then that all of it has arrived; with sizes made up, a line at each tenth and not at each look, and after a resume a time left worked out from what this run fetched | (a) nothing said; (b) a line at each look; (c) the time left from the whole |
| T283 | The install waits for Return before the code, with the stamp written, no session, the display not kept awake and the lock given back; Return pairs; Control-C ends the wait at once and pairs nothing. With a downloaded app, an install that stopped says to open Auster again, and one that ended what the app now does | (a) no wait; (b) the lock kept; (c) paired after Control-C; (d) the line's words whatever the Mac holds |
| T129 to T133 | Unchanged, and green: a Mac with no downloaded app behaves as today | theirs |

`download/launcher/` has a Go test of its own (a made-up bundle: `open.sh` is run by `/bin/bash` with empty input, its exit
code is the launcher's, a missing `open.sh` exits 1, and `BASH_ENV` and `AU_*` set for the launcher do not reach the child),
run by the gate's question 14; its mutants (the environment passed whole; the exit code not passed on) are applied by hand
at the build and recorded, since the mutant runner builds only `door/`. By hand, with the real tools: ML1, ML3 to ML5, and
`tools/sign-download` itself at each signing.

## 14. Exit criteria, phase, and going back

1. DL1 to DL14 decided by the owner: done 2026-12-14, DL5 and DL13 by their own answers and the other twelve as
   recommended (section 15). DL15 decided and done 2026-12-17.
2. This plan checked (`check it`), with a platform-facts lens for section 16 and the builder's lens, and its fold re-checked:
   done 2026-12-14 and 2026-12-17.
3. ML1, ML3, ML4 and ML5 made and recorded in `docs/phase-4.md`; what they found is folded here, in the tables as well as the
   text.
4. T257 to T262, T282 and T283 pass, with T39's, T98's and T146's cases and the launcher's Go test; their mutants end with `0 not`; the
   whole suite is green.
5. The gate passes with the pin and the image; the published file's sha256 is the pin's.
6. After "publish": on the second Mac, after `auster remove` with both yeses, from the preview of the Install page in Safari:
   downloaded, dragged, opened, v0.2.0 installed, and the app then opens the chat page. The second Mac's stamp then says
   `release`.
7. **The ease check,** in the same sitting. Someone in the household who is not the owner installs Auster from the Install
   page alone, with no help: no trap and no step they had to guess. The actions before the wait for the download are counted
   and written down with anything they stopped at; the expected ten are the download, opening the image, the drag, opening
   Applications, opening Auster, macOS's Open, Install, and the three typed answers, and more than twelve is a fail. Whoever watches also writes down every window and notice of macOS's after the yes, which nothing
   before the trial shows. The second Mac's network is fast, so the wait is shorter there than in most homes, and what the window
   says during it is judged by reading it (section 8), not by how the trial went. A fail
   is fixed in v0.2.1, and meanwhile the guide gives the one-line install, warning and all.
8. A Mac updated from v0.1.4 keeps its app and opens the page with it; with the signed app then dragged into
   `/Applications`, one copy is left after the next update.
9. Written with the build: the Install and Removing pages; `docs/conventions.md` (the app's row, the signed app's row,
   "Never written"); `docs/release.md`; `CLAUDE.md` (how to run the two tools, the place outside the repo); `SPEC.md`;
   `CHANGELOG.md`; `.gitignore` gaining `*.p12`, `*.cer`, `*.certSigningRequest` and `*.dmg`; `v0.1.md`, D3.9, gaining the
   stamp's path; `app.md`, section 12, given a line pointing here; `mac-app.md`, section 8 and MM4, marked to be re-planned
   against DL1 and DL2; this plan's as-built header.
10. Nothing tracked names a person, the LLC, a team, a certificate, an account or a machine (T261, and a read of the diff).
11. Before each signing, and once now for the image already made: the private key's Access Control in Keychain Access says
    "Confirm before allowing access" and lists no program (section 9).

**Phase:** v0.2.0's, with phase 4's release. **Going back:** the guide is built with `--no-download` (section 10), and the one-line install is
what it gives; the image stays attached to each release, so the gate's questions stand. Apps already downloaded keep
working as long as `install.sh <recipe id>`, `auster open --app` and the stamp's path stand, which is for good. If the
certificate were revoked, macOS would stop the app from opening (section 16); the installed server, its jobs and the
one-line install do not depend on it.

**What the window replaces, so that no more is spent on it than this:** the launcher and `open.sh` (the window is the app);
the plain disk image; "download it again" as the app's update; and, if the ease check asks for them, the dialogs. What
stays: the certificate, the key and profile, `tools/sign-download`'s steps, the pin and the gate's questions, the release's
steps, one copy and its rule, the page.

## 15. The owner's decisions

**All fourteen decided 2026-12-14:** DL5 and DL13 by the owner's answers in their rows; the other twelve as recommended
here, the owner answering "All 3" to starting the build "taking the twelve decisions as recommended".

| # | Question | Decided |
|---|---|---|
| DL1 | Where the signed app lives | The Mac's Applications folder, by the person's drag; the home folder's Applications folder taken as well. No program of Auster's writes it |
| DL2 | One copy | With a downloaded app in `/Applications`, the script app at home is removed at the next install, update or `auster app`, and none is written; a downloaded app is never removed by Auster. Otherwise the script app stays as it is, and stays in the tree |
| DL3 | What the app holds | A launcher in Go with a fixed environment, `open.sh`, the icon; no logic; the identifier `local.auster.app`, as decided 2026-11-28 |
| DL4 | The first open | One dialog, then today's installer in a Terminal window (section 4) |
| DL5 | The install's questions | **Decided 2026-12-14: "Typed in Terminal".** The app runs `install.sh <recipe id>`, no option is added, and the ease check says whether dialogs are needed in v0.2.1 |
| DL6 | Opened without the drag | It installs all the same; no check of its place, unless ML5 fails |
| DL7 | Updates and removal | `auster update` and `auster remove` leave a downloaded app alone; a changed app is a new image, dragged over the old; `remove` says to move it to the Trash. No `NSUpdateSecurityPolicy` |
| DL8 | The one-line install | Stays, second on the page, with macOS's paste warning explained: it is what an update runs, and the way over SSH |
| DL9 | Signing and its credentials | On the development Mac, at its screen, by `tools/sign-download`, each run the owner's yes, the key prompt answered Allow. The notary's credential a team API key with the least role that notarizes, in a keychain profile made by the owner outside any session, its `.p8` deleted afterwards; not an app-specific password. No exported copy of the signing key |
| DL10 | Where the image is kept between signing and releases | `~/Library/Developer/Auster/download/`, recorded in `CLAUDE.md` first. The other way: fetched again from the last release and compared with the pin, which needs no place but gives the first image none |
| DL11 | What is notarized and stapled | The disk image, once; the app inside is covered by the same submission and is not stapled by itself |
| DL12 | The disk image's look | Plain: the app and the shortcut, no picture; the page shows the drag. A picture only if the ease check stops there |
| DL13 | How the download is tried before the guide is launched | **Decided 2026-12-14: "After publish".** Item 4's second Mac is installed as `photos.md`'s VD7; the download's trial is after "publish" and before item 7, on that Mac after a full removal (section 12, step 9). No rehearsal file and no early tag |
| DL14 | The app's version | The version of Auster whose release first carried that image (`0.2.0`), in `CFBundleShortVersionString` and `CFBundleVersion`, equal to the pin's, unchanged until what `--src` hashes changes |
| DL15 | Whether GitHub keeps a published release's files from being changed | **Decided 2026-12-17: "Yes, turn it on".** "Immutable releases" is on in the repo's settings since that day (off before it; read back as on after it), before v0.2.0, the first release with a file. The file households download can then not be swapped by anyone, the project's own credential included. What it costs: a release published with a wrong file cannot be mended, only followed by the next version; step 7 of `docs/release.md` then attaches and compares before it publishes |

**The owner's steps, in plain words:**

1. **The certificate.** Signed in to developer.apple.com as the account's holder: Certificates, Identifiers & Profiles; the
   add button; under Software, Developer ID; **Developer ID Application**. It asks for a certificate signing request: on the
   development Mac, open Keychain Access (Spotlight finds it); Certificate Assistant, Request a Certificate From a Certificate
   Authority; your email and a common name, the CA's email left empty; saved to disk. Upload it, download the `.cer` file,
   and double-click it; it appears under My Certificates. (Done 2026-12-14. A double-click failed with -25294, "The
   specified keychain could not be found", though `login` was the default keychain; the way in is to select `login` in
   Keychain Access's sidebar and use File, Import Items, or `security import <file> -k ~/Library/Keychains/login.keychain-db`.
   `security find-identity -v -p codesigning` then lists the Developer ID Application identity as valid.) Then move the request and the `.cer` to the Trash: the keychain
   holds what is needed. Xcode's Accounts settings can make the same certificate (Apple's page says so; the menu in Xcode 27
   was not read). Do not export the private key.
2. **The notary's key and profile.** In App Store Connect, under Users and Access, make a team key for the App Store Connect
   API with the Developer role, and download its `.p8` once. (As found 2026-12-14: Users and Access, Integrations, App Store
   Connect API, Team Keys, Generate API Key; the role is the dialog's Access menu, and the Issuer ID is above the keys
   table.) In a Terminal window of your own,
   not in a session: `xcrun notarytool store-credentials`, with a profile name of your choosing, the key's file, its id and
   the issuer; it checks them and saves the profile in the keychain. Then delete the `.p8`. Tell the session only the
   profile's name. (Done 2026-12-14: the profile `auster-notary`, a team key with the Developer role, which
   `store-credentials` validated; that the role may submit is shown by the first submission, ML3.)
3. **The first signing.** At the development Mac's own screen, say yes to `tools/sign-download`. macOS asks whether
   `codesign` may use the key, twice: choose **Allow** each time, not Always Allow.
4. **ML4 and ML5:** about twenty minutes at the development Mac's second account.
5. **"Publish",** as before; then the download's trial on the second Mac, before the guide is launched.

## 16. Apple's facts, their sources and dates

Read on 2026-12-14 from Apple's own pages unless marked. None is a measurement. Developer documentation carries no date;
support pages do.

| Fact | Source |
|---|---|
| Notarization needs a Developer ID certificate, the hardened runtime and a secure timestamp on the signature; a disk image (UDIF) can be submitted | "Notarizing macOS software before distribution"; "Hardened Runtime" |
| The notary makes tickets for a submitted file and for what is nested in it; a ticket is also published online, which Gatekeeper finds with a network; `stapler` attaches one to an app, a bundle, a disk image or a package, so that Gatekeeper finds it with none; a zip cannot be stapled | "Customizing the notarization workflow" |
| With nested containers, sign from the innermost outward and notarize only the outermost; build an image with `hdiutil create -srcFolder`, fill its folder with `ditto`, which keeps links; a styled image is signed and of type UDZO; sign the image with `codesign -s <identity> --timestamp -i <identifier>`, the identifier the code's bundle id with something added, and no other product's | "Packaging Mac software for distribution", "Build a disk image file" |
| Opened without being moved, an app is run from a randomized path at its first launch only, so test a later launch as well; once the person has moved it, it is not | "Packaging Mac software for distribution", "Test your distributed product"; Apple Platform Security, "Gatekeeper and runtime protection" (2024-12-19) |
| `-o runtime` for a main executable, `--timestamp` for Developer ID, `-f` to sign again; do not sign with `--deep`; a bundle's signing identifier is its bundle id by default | "Creating distribution-signed code for macOS" |
| Executable code in a bundle means Mach-O; a shell script has nowhere to hold a signature and is placed as a resource, in `Contents/Resources/`, not in `Contents/MacOS/` | "Placing content in a bundle"; "Customizing the notarization workflow" |
| `notarytool` takes an app-specific password or an App Store Connect API key (`--key`, `--key-id`, `--issuer`); `store-credentials` checks and saves either under a profile, used as `--keychain-profile`, in the data protection keychain unless `--keychain` names another; `--wait` returns when the notary has answered | TN3147; "Customizing the notarization workflow" (which shows the password form only) |
| An app-specific password is how another app signs in to an Apple Account to reach its iCloud mail, contacts and calendars; it needs two-factor authentication | Apple Support, 102654 |
| Only the Account Holder makes a Developer ID certificate whose key is held locally; an Admin with cloud-managed access gets a cloud-managed one; made through a signing request, in the account or in Xcode; at most five of each kind; an app signed while the certificate was valid still runs after it expires; one signed with a revoked certificate no longer installs or opens | "Create Developer ID certificates", "Create a certificate signing request", Developer Account Help |
| Apps of the same team may change each other's bundles; `NSUpdateSecurityPolicy` (macOS 13 and later) names other teams' processes and packages that may | `NSUpdateSecurityPolicy` reference |
| From macOS 13 Gatekeeper checks every notarized app's signature at first launch, quarantined or not; a change to an app by software that is neither of its team nor allowed by its policy is blocked, and the person is told that an app wants to manage other apps | WWDC22 session 10096, "What's new in privacy" (its transcript) |
| Opening an app from the internet for the first time, the Mac asks whether you mean to; one that is not notarized needs Open Anyway in System Settings | Apple Support, 102445 (2026-05-27). **The dialog's exact words on macOS 27 were not on the page:** ML4 records them |
| The Apple Events entitlement is needed only to send events to other apps, not to the app itself or to the same team | "Apple Events entitlement" reference |
| A bundle identifier holds letters, digits, hyphens and periods; reverse-DNS is usual | `CFBundleIdentifier` reference |
| From macOS 26.4, a paste into Terminal is held at a warning that it may be malware when Terminal has not been opened for more than 30 days, no developer tools such as Xcode are found, and the paste comes from a browser, Messages, Mail, Preview or a messaging app; the person may paste anyway; there is a 24-hour grace after setup | Apple Platform Security, "Terminal and script protections" (2026-08-03); Apple Support, 127377 |
| **Not on an Apple page read:** whether apps on a signed disk image escape the randomized path (forums say so; ML5); files written by an app that is not sandboxed carry no quarantine mark unless it asks for one (`LSFileQuarantineEnabled` implies it, without a default; ML4); whether Terminal prompts for such a `.command` file (ML4); an administrator drags into `/Applications` with no password, and another account is asked for an administrator's; which role an API key needs to notarize (forums: Developer; ML3); `spctl -a -t open --context context:primary-signature` (archived TN2206, not read); the keychain's "Always Allow" | ML3 to ML5 measure the first three and the role; the rest change only words |
| A script as a bundle's main program keeps its signature where copying can lose it; Apple's staff advise a small compiled launcher | `app.md`, section 12 (read 2026-11-28: developer forums thread 720057); not read again |

## 17. Not settled here

- **A second account on a Mac where Auster is installed** is offered the install by the app, as it can paste the line today;
  the dialog tells it to open Auster from the account that has it. Whether two installs on one Mac collide (their ports,
  the GPU) is not measured, and the installer does not look for another account's Auster.
- **The dialog's first sentence** is wrong for a second person in the house: "Auster is not installed on this Mac yet", said to an
  account that has not installed it. It is in the signed app, so it waits for the next image, whatever asks for one (ML4, or
  `start-with-mac.md`, ST5): "Auster is not installed for this account yet." Three typed answers stand between that dialog and a
  second install.
- **The typed answers:** "ok" is answered "Please type yes or no.", and a name with an emoji or an accent is refused and asked
  again. No one is stuck by it; the trial shows whether anyone stops there. ("y" and "n" were refused too until 2026-12-27; every
  question that ends "[yes/no]" takes them since. How many people to install for takes yes, no or a number, and still not "y".)
- **The disk image's window** as Finder shows it with no arrangement was not looked at.
- **`tools/build-frontdoor`'s header** says the linker's ad hoc signature takes its identifier from the file's name; the
  builder's lens read `a.out` on both the front door and the launcher. Outside this plan; a line in that header to correct.

## 18. Review corrections (check-it 2026-12-14)

Four lenses read the draft (`5aab159`) against the code at `0363cac`: architecture and correctness, security and privacy,
Apple's facts, and a builder that built the launcher, the bundle, an ad hoc signature and drafts of two tests in a scratch
copy. All four: build-ready with fixes. Fable's limit was reached, so all four ran on Opus at the owner's word ("Opus"); a
re-check of this fold on Fable is to come. What changed:

- **Owner's decisions.** DL13: the draft's rehearsal file and early tag are dropped (the tag is pushed only at release step
  6, so its step 5 addition could not be carried out, and `photos.md`'s VD7 had already rejected a tag before v0.2.0); item
  4's second Mac is installed by VD7, and the download is tried after "publish". DL5: "nothing typed" was the draft's own
  reading, not the owner's words; the questions stay typed, so `install.sh --app`, `--asked app`, the dialogs, ML2, and the
  draft's T259 to T261 are dropped. Their cost, if the ease check asks for them in v0.2.1: about a day and a half, two
  options kept for good, and an app that then works only with v0.2.0 or later.
- **The pin's blocker.** `download/pin.tsv` sat inside what `--src` hashed, so committing it changed the hash it recorded
  (measured). `--src` now hashes only what goes into the bundle, and the pin names the commit it was built from.
- **Security.** The notary's credential is a team key, not an app-specific password; the key prompt is answered Allow, not
  Always Allow; signing runs at the screen; no exported key; a revocation paragraph; the launcher passes a fixed
  environment and the command file reads none; the image's signer is checked; the identifier patterns of T261 cover the
  whole tracked tree; `.gitignore` gains four patterns.
- **One copy.** "The script app" is defined as Auster's app that is not downloaded, so a downloaded app at home is never
  removed when another is in `/Applications`; the table gains that row; `auster remove`'s two existing sentences follow.
- **Tests.** The mutant runner's copy list gains `download`, without which `download/`'s mutants went red without running
  (measured); `stub_env` sets `AU_APPS_SYSTEM`; the `osascript` stub's answers come with the first tests; T262 gets a Go
  stand-in and stubs for mounting; mutants added for `curl`'s safety flags, `--timestamp`, `--deep`, the fixed environment
  and `-trimpath`; tests renumbered T257 to T262.
- **Apple's facts.** The paste warning (section 1, 10, 16); the randomized path is Apple's own statement, with ML5 opening
  twice; the image's identifier; the Account Holder's certificate; where the profile is kept; the request's fields; the
  SDK check in ML1.
- **Smaller corrections.** Closing sentences for every exit code and for a failed fetch; the case of a stamp with no
  runnable `bin/auster`; the image moved into the kept folder as `Auster.dmg`, since `gh`'s `#` sets only a label; the gate
  mounts the image; going back keeps the image on releases; `mac-app.md`'s section 8 and MM4 to be re-planned; the stamp's
  path held by D3.9; the estimate about six days.

## 19. Review corrections (check-it 2026-12-17)

Two lenses on Fable, each given the plan as built and not the last check's conclusions: the trust chain and the release; and
the path of a person who has never opened Terminal, walked with the words the code prints. Both: build-ready with fixes. What
changed:

- **The blocker: a download of hours in silence,** where section 4 said its lines tell how far it is. They did not: `curl` ran
  with its output thrown away. Built (section 8, T282).
- **The end of the install.** The pairing code was offered for half an hour after a wait that is usually longer, and the way back
  was a command; nothing said what to do on the Mac next; and an install that stopped told people to paste a line they never had.
  Built (section 8, T283), with the page's sentences (section 10).
- **The page** (section 10): drag first; which account to install in; what the long list's last line is; what to do when the window is
  closed; the Desktop for an account with no administrator's password, in place of a folder that is not there; the eject at the end.
- **The key** (sections 9 and 11, criterion 11): who may use it is looked at before each run, since the same key signs another
  download whose tool suggested Always Allow.
- **The published file** (section 9, DL15): nothing kept it from being swapped. Decided and turned on the same day.
- **Going back** had no form that could be built: `site/build --no-download`.
- **The gate** took the pin's word for what the image was made from; it now compares the app in the image with the commit (T39aa).
- **The notary's log** is read for an accepted image too; the pinned image's was read, and it notes nothing.
- **`docs/release.md`:** the look at the key, the app's version strings, and an urgent release while an image waits.
- **ML4 and ML5** rewritten for the one sitting they get: a standard account, pictures, the window at its question, closed and opened again; ML5
  cut to one open.
- **Not taken:** a limit of the tool's own on one question to the notary (Control-C and `--resume` are the way out); the pin's line
  kept in a second place (`docs/release.md` writes it into the file as it is printed); the app stapled by itself (DL11).

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-14 | 0, the draft | none yet | written from the code and Apple's pages; nothing measured, no test run | Fable 5.2 | Auster `c131c96` | drafted, not checked |
| 2026-12-14 | 1, full | architecture and correctness; security and privacy; Apple's facts; builder | four agents; the builder built and ran in a scratch copy; inline checks of the blocker, the release's tag step, `install.sh`'s usage path, the paste warning and the app-specific password's scope; DL5 and DL13 put to the owner | Opus 5.5 (4), Opus 5.5 synthesis and fold | Auster `0363cac` (the code unchanged since `c131c96`) | build-ready-with-fixes; folded |
| 2026-12-17 | 2, the fold and what was built since | the trust chain and the release; the household's path, with the installer's words printed from the code | two agents, one running single tests in a copy; each serious finding checked by hand; the notary's log of the pinned image read | Fable 5.2 (2), Opus 5.5 synthesis, fold and build | Auster `92c2323` | build-ready-with-fixes; folded |

Key paths: `common/auster` (`au_app_ours`, `au_app_put`, `au_app_tidy`, `au_app_remove`, `au_cmd_app`, `au_cmd_open`,
`au_remove`, `au_left`, `au_alert`, `AU_APP_FILES`, `AU_RE_APP`), `common/driver.sh` (`au_facts`, `au_step_app`,
`au_step15_stamp`, `au_pair_end`, `au_update`, `au_fetch_far`, `au_again`), `common/updates.sh` (`_auu_command`, `auu_open`, `_AUU_INSTALL_URL`),
`common/app/`, `install.sh` (its header and `auster_install_main`), `tools/build-frontdoor`, `tools/release-gate`,
`docs/release.md`, `site/pages/install.html`, `site/build`, `tests/run.sh`, `tests/helpers.sh`, `tests/stubs/`,
`registry.tsv`, `docs/plans/photos.md` (section 10, VD7).
