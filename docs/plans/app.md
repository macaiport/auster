# The Auster app: a double-clickable Auster with its icon

> **🔧 As-built (2026-11-28): built; released in v0.1.0 on 2026-12-02.** Code and tests `360b81f`, the v0.1 plan's sections
> `485a133`, merged into main in `0da2223`; the whole suite green and every mutant of T129 to T134, T70, T84 and
> T98 observed red. Deviations from this plan: (1) the data root keeps `app/`, a copy of the tree's `common/app/`
> refreshed at a first install and at every update that reaches its stamp, and `auster app` writes the app from it
> (the plan named no source, and `bin/auster` has no tree); (2) the question's words are an `App` line of their
> own, after `Backups`; (3) an update with no `Auster.app` and no `.Auster.app.old.*` says nothing, even when
> `~/Applications/` would fail `au_dir_ok`, so that no sentence comes back at each update about an app the person
> removed; (4) `auster app` takes the lock, `key copy` exits 2 for a name Auster does not give and 3 when the
> clipboard could not be cleared. **Released in v0.1.0 (2026-12-02),** its checks made
> at the release's step 5 (`docs/phase-2.md`, section 17): 2, 5, 6 and 7 passed, 3 for Apps, and exit criterion 4;
> 1 deferred by the owner until an iPhone is by the Mac, 4 waits for an update that changes the app, and Spotlight's
> part of 3 for a fresh account (UL11). An update never adds the app to a Mac that does
> not have it (section 5), so a Mac installed before the app gets it from `auster app`. **v0.1.0 carries it**
> (owner, 2026-11-28), its checks made at the release's step 5 (`docs/release.md`). Verify against: `common/app/`, `common/clipboard.js`, `common/auster`
> (`au_app_put`, `au_app_tidy`, `au_app_ours`, `au_app_same`, `au_app_build`, `au_app_remove`, `au_cmd_app`,
> `au_cmd_open`, `au_cmd_key_copy`, `auster_main`), `common/driver.sh` (`au_step_app`, `AU_PROGRAMS`, `au_facts`),
> `common/auster-engine` (the third origin), `tests/t129` to `t134`.

> **Status: planned and built 2026-11-28 (the header above); check-it'd 2026-11-28 — build-ready-with-fixes (pass 2), fixes folded.**
> Its first check found it needed rework and it was rewritten; the re-check of the rewrite found one blocker
> and mechanical fixes, all folded. What is left to settle is settled by building it against section 9. Asked for by the owner on 2026-11-28 ("yes plan it"), after his
> word that the app icon in `docs/brand/app-icon/` is to be Auster's icon on the Mac. For the beta: in
> v0.1.0 (owner, 2026-11-28: carry it), so that testers get it at install, since an update never adds it to a
> Mac that does not have it (section 5) (`SPEC.md`, "First beta"). The concept's "double-clickable results" (`docs/concept.md`) in their smallest form; phase
> 4's launcher window is the larger one. Code is cited by function name at `de6b9f4`.

## 1. What it is

`~/Applications/Auster.app`: an app with Auster's icon that opens the chat page on this Mac when it is
double-clicked. It can be kept in the Dock and found by Spotlight and Launchpad, like any app. It is not a
second program: what it does is `auster open --app`, a new command, so there is one place that knows how.

Nothing else changes for the household's other devices. The app is how a person at the Mac reaches what the
Mac already serves.

## 2. Where it goes, and why not the Desktop

**`~/Applications/`**, the account's own Applications folder: macOS lists it in Launchpad and Spotlight, it
needs no administrator, and it is not synced to iCloud. **Not the Desktop:** with iCloud's Desktop and
Documents turned on (the development Mac has it on: `docs/plans/report.md`, RD2) a file there is uploaded to
iCloud, and macOS guards the Desktop with a permission prompt. **Not `/Applications`:** it needs an
administrator, and Auster runs as the person (AD15).

`~/Applications/` is made, mode 0700, when it does not exist, and is never deleted: it is a standard folder
that other software uses too. Before anything is read or written in it, it must pass `au_dir_ok` (a folder,
not a link, this account's, writable by nobody else); otherwise the app is not written and one sentence says
so. The server is not affected either way.

## 3. What the app holds

A folder of four files, from the tree's `common/app/`, with nothing compiled and nothing fetched:

| File | What |
|---|---|
| `Contents/Info.plist` | its name `Auster`; its identifier `local.auster.app` (beside the jobs' `local.auster.engine` and `local.auster.check`); its program `Auster`; its icon `Auster`; its kind, an application (`APPL`); `LSMinimumSystemVersion`, written `27.0`, Auster's floor (BD15: `install.sh`'s `AUSTER_MACOS_FLOOR`; a test holds the two equal by major version); and `LSUIElement`, so that it shows no window and no Dock tile of its own while it runs, which is a moment |
| `Contents/MacOS/Auster` | its program, a bash script, mode 0755: `"$HOME/Library/Application Support/Auster/bin/auster" open --app`, reaching `osascript` by its name on `PATH`. When `bin/auster` is missing or not executable, or exits with anything but 0 or 1 (a `bin/auster` too old to know `open` exits 2 through its usage), it shows one alert with a fixed sentence held in the app itself: "Auster could not open its page. In Terminal, `auster status` says why." An exit 1 has already shown its own alert (section 4) |
| `Contents/Resources/Auster.icns` | the icon (AP2, AP3) |
| `Contents/PkgInfo` | `APPL????`, which older parts of macOS still read |

**The app is not one of Auster's own programs** (B3 step 6). Those live in the data root, are kept in
`jobs/previous/` and put back by `auster rollback`, and changing one restarts the server for its check; none
of that fits the app, and it would break things: `au_rollback_programs` keeps only names like `auster` or
`check.js` and deletes the rest, and on a Mac's usual case-insensitive disk the app's program `Auster` and
`bin/auster` share a name (measured: copied into one folder, they leave one file, `auster`, holding the
app's script). So the app has its own step (section 5), nothing of it goes into `jobs/previous/`, and a
rollback leaves it as it is; the program's fallback alert covers a `bin/auster` that does not know `open`.

**Made here, so not blocked** (measured on the development Mac, macOS 27.2.1, 2026-11-28, in a scratch
folder): a bundle like this, unsigned (`codesign`: "code object is not signed at all") and with no
quarantine mark, opened with `open` and `open -a` with no prompt, though `spctl --assess` rejects it ("no
usable signature"): Gatekeeper asks only about what carries the quarantine mark. `install.sh` fetches the
tree with `curl` and unpacks it with `tar`, which give it no mark, so the app carries none. A file that did
carry it would keep it through `cp`, `cp -X` and `ditto --noextattr` (measured), so a test asserts that no
file of the written app carries `com.apple.quarantine`.

**Its icon shows at once** (measured): a bundle made this way shows its own icon in Finder without `touch`
or `lsregister`, and `LSUIElement` made it a `UIElement` while it ran (`lsappinfo`). Replacing the icon file
inside an existing bundle left the old icon showing until the bundle's folder was touched (measured), so an
update touches it (section 5).

**One look.** An `.icns` file has one look; an icon that follows light and dark is a different kind of file,
made in Apple's Icon Composer, which has not been made (`docs/brand/README.md`). AP3 picks one.

## 4. `auster open`

A new command. It opens the chat page **on this Mac**, at `http://127.0.0.1:<port>/`, with `open` (the
person's default browser), never with a key in the address. The port is `serving`'s (`au_serving_read`).

**The engine must allow that page's origin, and today it does not** (measured on the development Mac's real
install, 2026-11-28): a request carrying `Origin: http://127.0.0.1:<port>` is refused with 400 before the key
is looked at, and so is its preflight, because the engine's `--cors-origins` lists only its home address
and its `.local` name (B4 step 8). Browsers send `Origin` on a page's POSTs, so the page would open and
never answer. So **the engine job adds `http://127.0.0.1:<port>` to its origins**: B4 step 8's "its own two
addresses" becomes three, in the order `http://<addr>:<port>[,http://<name>.local:<port>],http://127.0.0.1:<port>`. Another page on this Mac on another port is still refused, since its origin
differs. This is a change to the engine job's program, so the update that brings it restarts and checks the
server, as B3 step 6 does for any program.

It opens the page only when the server is up (`/health` answers 200 even when a model cannot answer a
question, and 503 while it loads after a cold start: `docs/phase-1.md` step 11). In order, each with one
fixed sentence (never one of `status`'s or `au_ready`'s, whose words can hold the home address, a device's
name or the home folder's path) and exit 1:

1. Auster is not installed here, or not whole, or serves nothing yet (`au_ready` fails; its own words are
   discarded): "Auster is not installed on this Mac."
2. The engine is stopped (`builds/stopped`): "Auster's server is stopped. In Terminal, `auster start`
   starts it."
3. The engine job's last start is `not-home` or `no-network` (`au_start_read`). For `not-home`: "This Mac is not
   on its home network, and Auster's server only runs there. If the router at home is new, `auster network`, run in
   Terminal at home, records it." (since v0.1.2, `docs/plans/home-network.md`, 3.3). For `no-network`: "This Mac is not on its home
   network, and Auster's server only runs there." For either code while `builds/network` sets the rule `any`
   (v0.1.2's setting): "Auster's server is not running: this Mac had no Wi-Fi or wired network that it could
   answer on. It starts by itself, within about a minute, once this Mac is on one."
4. The server does not answer `GET http://127.0.0.1:<port>/health` with 200 within 5 s: "Auster's server is
   not answering, or is still starting. In Terminal, `auster status` says why."

Otherwise it opens the page and exits 0.

- **From the app** (`--app`, which only the app's program passes), each sentence is shown in one
  `display alert` instead of printed, with its value passed to `osascript` as an argument (`on run argv`),
  never written into the script, and no `tell application`, so no permission prompt (measured: an argument
  holding quotes, `&` and `$(...)` ran nothing). `osascript`'s standard error is discarded: from inside an
  app it writes a sandbox warning and still succeeds (measured). Every exit 1 under `--app` shows exactly one
  alert, including a failure of `au_identity`: `auster_main` sees `open --app` before `au_identity` runs.
- **Over SSH** (`au_ssh`: `SSH_CONNECTION` or `SSH_TTY`) there is no screen to open a page on: it opens
  nothing, says "Open http://127.0.0.1:<port>/ in a browser at this Mac.", and exits 1.
- `auster key add`'s words end, whatever the name: "For a browser on this Mac itself, `auster key copy
  <name>` puts the key on this Mac's clipboard instead." (A QR code is no use to this Mac's own screen.)

## 5. Written, updated and removed

The app's own step, never part of B3 step 6, and never a reason to restart the server:

- **Where:** at a first install, between step 14 (the keys shown, so only after a passed server check) and
  step 15; in `au_update`, just before `au_step15_stamp`, a point every run that writes the stamp reaches,
  whether or not anything else changed, and that a no, a refusal, a failed repair and exit 4 never reach;
  and by `auster app` (AP5), which refuses when Auster is not installed. So a release that changes only the
  app updates it with no question, since writing the app restarts nothing.
- **Whether:** `~/Applications/` must pass `au_dir_ok`. An `Auster.app` that is a link, or whose `Contents`
  or `Contents/Info.plist` is a link, or whose identifier (read with `plutil -extract CFBundleIdentifier raw
  -o -` from a file of at most 8 KiB, matched whole to `^local\.auster\.app$`) is not Auster's, is left
  alone, with one sentence. On an update, an app that is missing is not put back (the person moved it to the
  Trash, and `auster app` puts it back), except when the Mac had no stamp when the run began
  (`AU_HAD_STAMP=0`: an install that never finished), when it is written as at a first install.
- **The whole bundle, always** (changed 2026-11-28, before the build, at the owner's direction toward a
  signed app: section 12). A signed bundle's signature seals every file in it, so a signed app can only be
  replaced whole, as Mac updaters such as Sparkle do; rewriting files one by one inside it would not survive
  signing. So the unsigned app is replaced the same way from the start, and there is one way to write it.
- **How, when there is none:** the bundle is built complete in `~/Applications/.Auster.app.new.<pid>`, each
  file written with `cat` (never `cp`, which would carry a quarantine mark), then the folder renamed to
  `Auster.app`.
- **When Auster's is there and its four files equal the tree's** (`cmp`): nothing is written, and no folder
  is made.
- **When it differs:** the new bundle is built as above, `Auster.app` is renamed to `.Auster.app.old.<pid>`,
  the new one is renamed to `Auster.app`, the old one is deleted, and the bundle is touched so that a changed
  icon shows. Whether a Dock item survives the replacement is section 8's item 4.
- **An interruption between the two renames** leaves no `Auster.app` and an `.Auster.app.old.<pid>`. Each run
  starts by renaming such a folder back to `Auster.app` when `Auster.app` is missing and the old folder is
  Auster's (the checks above), so that an update does not take it for an app the person moved to the Trash.
- **Leftovers:** each run then deletes `~/Applications/.Auster.app.new.*` and `.Auster.app.old.*` folders that
  are not links and whose `Info.plist` names `local.auster.app`, and leaves any other.
- **The question** (B3 step 6) names it: "...and an app named Auster in the Applications folder of your home
  folder." No new question is asked.
- **`auster remove`** deletes the app at its **first** yes, with the two jobs, since without them it opens
  nothing; that yes's sentence names it. It never deletes an app that is not Auster's (the same checks as
  above), never through a link, and never `~/Applications/`. B8's sentence "Nothing else on the Mac was
  touched by Auster" names the app. `install.sh remove` runs the same `au_remove`, and removes the app too.

## 6. A key for this Mac's browser

The chat page asks for a key in its settings, once per browser (B7). The engine applies its key on every
address it listens on, `127.0.0.1` included (`common/auster-engine`'s launch line; `docs/phase-1.md` step
3), and a key-free loopback would open the server to every program and every account on the Mac, so this
Mac's browser needs a key of its own, as any device does.

**`auster key copy <name>`** puts that device's key on **this Mac's clipboard only**, through a small program
in JavaScript for Automation, `clipboard.js`: one of Auster's own programs, in `AU_PROGRAMS` as
`common/clipboard.js:jobs/clipboard.js:644`, kept in `jobs/previous/` and put back by a rollback like the
others, and run as `osascript -l JavaScript "$AU_DATA/jobs/clipboard.js" write|clear`:

- the key read on its standard input from `keys/<id>`, its trailing newline dropped, never an argument and
  never printed;
- the clipboard prepared with `NSPasteboardContentsCurrentHostOnly`, so that Universal Clipboard does not
  carry it to the person's other Apple devices (`pbcopy` cannot ask for this: it would offer the key to every
  nearby device on the person's Apple Account, which B7's one key per device forbids);
- the key as plain text, with the markers `org.nspasteboard.ConcealedType` and
  `org.nspasteboard.TransientType`, which clipboard managers that follow nspasteboard.org leave out of their
  history (measured: the write and the read-back worked on a scratch pasteboard);
- then the words: "The key for this-mac is on this Mac's clipboard only, not your other devices'. Paste it
  into the chat page's settings as its API key, then press Return here and it is cleared. Do not let the
  browser save it as a password." `clipboard.js write` reads the key on its standard input, writes it, and
  prints only the clipboard's change count; `bin/auster` then waits for Return with `au_ask` (the terminal),
  and runs `clipboard.js clear <count>`, which clears the clipboard only if its change count is still that.

It refuses an unknown or revoked name, a name that is a path, and over SSH (the clipboard would be the
Mac's, with nobody at it). If the clipboard cannot be written, it says so and exits 1, never claiming the key
is there.

**What T84 does not reach:** the clipboard is not a stub log or a file, so "no key leaves the Mac" holds here
by the host-only option, which section 8 measures, not by T84.

**The browser:** its localStorage is per origin, so the page at `127.0.0.1:<port>` keeps its own key and
conversations, apart from the `.local` page's, and a change of port leaves them behind. A browser's sync
carries history and bookmarks, which here hold only `127.0.0.1`.

## 7. Decisions

All seven accepted by the owner as recommended, 2026-11-28.

| # | Question | Recommended |
|---|---|---|
| AP1 | Whether the app is in the beta | Yes: in v0.1.0 if built and checked in time; otherwise the first v0.1.x |
| AP2 | Where the tree keeps the app's files | `common/app/` (four files), written by the app's own step, not as Auster's programs; the icon copied from `docs/brand/app-icon/` (from 2026-12-14, `docs/brand/app-icon-glass/Auster.icns`), and a test holds the two copies equal |
| AP3 | The icon's one look | The light tile, `Auster-light.icns`, since most app icons on a Mac are light whatever the mode; the owner decides. Superseded 2026-12-14 by the new icon flattened to its default look, `docs/brand/app-icon-glass/Auster.icns` (issue 6) |
| AP4 | The app's words when it cannot open the page | One `display alert` with section 4's fixed sentences, by argument |
| AP5 | A way to put the app back | `auster app`, which writes it as section 5 does |
| AP6 | `auster key copy` | Yes, to this Mac's clipboard only, concealed, and cleared on Return (section 6). If section 8 finds the host-only option does not keep the key off another device, the key is shown once as text on `au_qr_show`'s alternate screen, to be typed, never copied |
| AP7 | The engine's third origin, `http://127.0.0.1:<port>` | Yes (section 4); without it the page at `127.0.0.1` cannot answer |

## 8. Measured before the build

Made on the development Mac, recorded in `docs/phase-2.md`, before any code (exit criterion 2):

**Already measured, 2026-11-28** (sections 3, 4 and 6): the bundle opens unsigned with no prompt; its icon
shows without `touch`; `LSUIElement` holds; an argument to `display alert` runs nothing; the engine refuses
the `127.0.0.1` origin today; the host-only, concealed clipboard write works on a scratch pasteboard;
`pbcopy`, `open`, `osascript`, `plutil` and `xattr` are on the bare PATH.

**Still to measure, at the Mac, in the real `~/Applications`:**
1. With an iPhone or iPad on the same Apple Account nearby and Handoff on, a key written by `clipboard.js`
   does not arrive there; and Spotlight's clipboard history on macOS 27, if it is on, does not list it.
2. The clear on Return empties the clipboard.
3. The app is listed by Spotlight and Launchpad.
4. Kept in the Dock, the app survives an update that replaces the bundle, and shows the new icon.
5. Renaming the bundle and its replacement from Terminal is not stopped by macOS's App Management protection.
6. Started by a real double-click, the alert shows in front.
7. With the third origin added, the page at `http://127.0.0.1:<port>/` answers a question.

A measurement that fails stops the part of the plan it carries: 1 sends AP6 to its alternative; 4 is
recorded, and a Dock item lost at an update is weighed against signing, which needs the whole bundle
replaced; 5 stops the app's update until it is understood; 7 stops the app until the origin is understood.
**Made at v0.1.0's release, 2026-12-02** (`docs/phase-2.md`, section 17): 2, 5, 6 and 7 passed, and 3 for Apps;
1 deferred (owner), then made on 2026-12-04 and passed; 4 waiting for an update that changes the app, Spotlight's
part of 3 for a fresh account.
**The code was built before these were made** (owner, 2026-11-28: "build now"), so none of them is yet
reflected in it; the release that carries the app waits for them.

## 9. Tests

Each under T98's bare tools. **Stubs:** `osascript` logs `display alert`, with its script and each argument
in separate fields, to `STUB_ALERT_LOG` (apart from `STUB_NOTIFY_LOG`, which tests count) and never shows it;
for `clipboard.js write` it writes its standard input to `STUB_CLIP` (outside the test's home) and prints a
count, for `clipboard.js clear` it logs the call; its arguments go to `STUB_LOG`, never its input. `open` is
read from `STUB_LOG` for a URL. **Helpers:** `make_home` gains `--applications`, `--applications-link`,
`--app-foreign` and `--app-link` (`install_env`, in `tests/install-helpers.sh`, already passes its options to
it); `app_run` runs the app's program as the app runs it, `env -i HOME="$H" PATH="$TESTS/stubs:<bare>"` with
`stub_env`'s variables, `STUB_ALERT_LOG` and `STUB_CLIP`, standard input from `/dev/null`, so that no real
dialog or browser is ever reached. **The mutant copier** (`tests/run.sh`) copies `docs/brand/app-icon` as
well, so that T129 compares with it in a mutant's copy too.

| Test | What | Mutants |
|---|---|---|
| T129 | A first install writes `~/Applications/Auster.app`: the four files byte for byte the tree's `common/app/`, `Info.plist` passing `plutil -lint`, the program mode 0755 by `stat`, no file carrying `com.apple.quarantine`, the folder made 0700 when it was missing, after the server check passed; a failed check (as T107 stages one) writes no app and no `.Auster.app.new.*`. `common/app/Auster.icns` equals the file AP3 names in `docs/brand/app-icon/`; `LSMinimumSystemVersion` equals `AUSTER_MACOS_FLOOR` by major version; the tree's app files hold no address, `.local` name or 32-hex string. The failed check is staged with the stub engine set to open before the install | (a) write it before the check; (b) the program not executable; (c) `CFBundleIconFile` naming another file; (d) a floor that differs |
| T130 | Staged before the install or `auster app`: a link at `Auster.app` to a folder holding a sentinel; an `Auster.app` whose identifier is another's; `Contents/Info.plist` a link to a genuine Auster plist elsewhere; `~/Applications` a link, and group-writable: each is left as it is, the sentinel too, with one sentence, and the install goes on to its end. Leftovers: an Auster `.Auster.app.new.<pid>` is deleted; one that is not Auster's, and a link, are left | (a) replace an app that is not Auster's; (b) follow the link; (c) accept a group-writable folder; (d) trust a linked `Info.plist` |
| T131 | `auster open` opens exactly `http://127.0.0.1:<serving's port>/` (the whole URL) and nothing else, exit 0, while `/health` answers; not installed, stopped, `not-home`, `no-network` and not answering each open nothing, print their one sentence and exit 1; over SSH (`SSH_CONNECTION`, then `SSH_TTY`) nothing is opened and the address is given. `auster open --app` and `app_run` do the same with each sentence as one `display alert` and nothing printed; plain `auster open` never alerts. With `bin/auster` missing, and with one that does not know `open` (exit 2), the app shows its own fixed alert; with `au_identity` failing, `--app` shows one alert and prints nothing | (a) the home address in place of 127.0.0.1; (b) open while stopped; (c) open while `not-home`; (d) a key in the address; (e) the alert from the plain command; (f) the words printed from the app; (g) the sentence written into the script; (h) `au_ready`'s own words shown |
| T132 | An update with only `common/app/` changed asks no question, leaves an `Auster.app` with a new inode whose files equal the tree's and no `.Auster.app.new.*` or `.Auster.app.old.*`, and makes no engine restart (the kickstarts counted); with it unchanged neither the bundle's inode nor its mtime (set old with `touch -t` beforehand) nor any file's inode moves; an interrupted swap staged (no `Auster.app`, an Auster `.Auster.app.old.<pid>`) is put back and then updated; with the app removed nothing is put back and `~/Applications/` is not made, but a second paste after an install that never finished writes it; `auster rollback` of the programs leaves the app and `jobs/previous/auster` is byte for byte the old `bin/auster`; `auster app` puts back a removed app and refuses when Auster is not installed | (a) count the app as a program (a restart logged); (b) put back an app the person removed; (c) replace the bundle on every update; (d) leave the old bundle behind, or not put back an interrupted swap; (e) run the app's step only after a yes |
| T133 | `auster remove` deletes Auster's app at its first yes and names it in that yes's sentence; a foreign `Auster.app` and a link named `Auster.app` are left, the link's target's sentinel too; `~/Applications/` is never deleted, even empty; a missing app is not an error | (a) delete an app that is not Auster's; (b) delete `~/Applications/` when empty; (c) delete the app only at the second yes |
| T134 | `auster key copy <name>` with two devices: `STUB_CLIP` equals the named device's `keys/<id>` less its newline, byte for byte; `clipboard.js` got it on standard input, and no argument, no output and no stub log holds it; an unknown name, a revoked one and a path refuse with nothing written; over SSH it refuses without running `clipboard.js`; a failing write is reported, exit 1. T84's run gains `key copy` and `auster open`, with the positive control that `STUB_CLIP` holds the key, while its search of every output and log finds none; `clipboard.js clear` is called with the count `write` printed, after Return; `auster key add`'s words name `auster key copy` | (a) print the key; (b) pass it as an argument; (c) copy the wrong device's key; (d) claim it is on the clipboard when the write failed; (e) no host-only option (`clipboard.js`'s source); (f) no clear on Return |
| T98 | Its source check skips anything under `common/` that is not a file, and reads `common/app/Auster` and `common/app/Info.plist` | (c) `python3` in the app's program, red |
| T70 | The engine job's `--cors-origins` is `http://<addr>:<port>[,http://<name>.local:<port>],http://127.0.0.1:<port>` (its fixed argument list) | (d) the third origin missing |

## 10. Exit criteria

1. AP1 to AP7 decided by the owner (done, 2026-11-28: as recommended).
2. Section 8's measurements still to make, made at the Mac and recorded in `docs/phase-2.md`; one that fails
   applies its fallback before any code.
3. T129 to T134 pass, with T70's and T98's cases; `tests/run.sh --mutants 129 130 131 132 133 134 70 98`
   ends with `0 not`; the whole suite green.
4. On the development Mac's real install, at the screen: the app opens the chat page; `auster key copy`
   gives this Mac's browser a key that the page accepts; the page answers. Then a screenshot of the app in
   the Dock and the page, read by the owner against a list: the page and the Dock show no home address,
   `.local` name, device name or key (the address bar shows `127.0.0.1:<port>`, by design); and `grep -rF`
   of the installed app for the home address, the `.local` name and each key, and of `logs/` for the `.local`
   name and each key, finds nothing. `logs/` may hold the home address (`docs/conventions.md`, Logs): the
   engine's own lines name the addresses it listens on (corrected 2026-12-02, when 26 such lines were found).

## 11. Phase, release and rollback

Phase 2, for the beta. It adds the app, three commands (`open`, `app`, `key copy`), `clipboard.js`, and a
third origin for the engine; it changes no record and no step of the server but B4 step 8's origins. Going
back is a later version without it: the app's own fallback alert covers a `bin/auster` that no longer knows
`open`, and moving the app to the Trash removes it; nothing depends on it. A rollback past the version that
brought the app puts back an `au_remove` that does not know it, so B8's "Nothing else on the Mac was touched
by Auster" is then untrue: that version's `remove` leaves the app.

**What a build touches:** `common/app/` (four files); `common/auster` (`open`, `open --app`, `app`, `key
copy`, the `key add` words, `au_usage`, `auster_main`'s dispatch, `au_remove` and `au_left`, the header);
`common/clipboard.js` (new, one of Auster's programs: `AU_PROGRAMS`); `common/auster-engine` (the third
origin); `common/driver.sh` (the app's step at a first install and after the programs step, the question's
words; `AU_PROGRAMS` and its header's `jobs/previous/` list gain `clipboard.js`); `tests/stubs/osascript`,
`tests/helpers.sh` (`make_home`, `stub_env`'s two logs, `app_run`), `tests/run.sh` (the copier);
`tests/t98-source-check.sh`; `tests/t84`, `t70`, `t129` to `t134` and their mutants; `docs/plans/v0.1.md`
(B3, B4 step 8, B6, B7, B8, D3.1, D3.10); `docs/phase-2.md`; `SPEC.md`; `CHANGELOG.md`; this plan's
as-built header.

## 12. Toward a signed app

Added 2026-11-28, when the owner asked for the app to be built "with an eye to a more standardized osx install
process with a registered developer in a couple days". What follows is what Apple documents, gathered the same
day (sources at the end); **none of it is measured yet**. It is the start of the plan of its own that
`docs/conventions.md` names, not that plan.

**What this build already keeps open:**
- The app holds no logic: `auster open --app` does the work, so a signed app needs a new launcher, not new
  behavior.
- The bundle is replaced whole, never file by file (section 5). Apple's staff advise exactly that for updating
  a signed app (build a complete new bundle and move it into place), and Apple documents that changing a file
  inside a signed bundle breaks its seal.
- Apple neither registers nor checks the identifier for Developer ID signing or notarization, and nothing it
  documents rejects one beginning `local.`.

**What a signed app changes:**
1. **A compiled launcher.** Apple's documentation treats a script in a bundle as a resource, not as code; a
   script as the main executable keeps its signature in extended attributes, which copying often drops, and
   Apple's staff advise against it and for a small compiled launcher (one they posted is about 40 lines of C).
   macOS 27 runs only on Apple silicon, so it is built for arm64 alone, compiled and signed on the build Mac or
   in CI, never on the household's Mac, and it runs `bin/auster open --app` as the script does now.
2. **It comes as a file, not from the tree.** A signature is made where the certificate is, after the commit,
   so the signed app is a release file (a zip of the stapled app, or a disk image) that the installer fetches
   and checks against a fixed sha256, as it does the engine.
3. **Updating it needs something of the same developer.** Notarizing an app brings it under App Management
   (macOS 13 and later): only software signed by the same developer team, or processes and packages its
   `NSUpdateSecurityPolicy` names by team, may change or delete it, and macOS tells the person when anything
   else tries. `bin/auster` is bash, which has no team, run by Terminal or by launchd, so section 5's step would
   be blocked by a notarized app. The likely way is for the signed launcher to make the replacement itself
   when `bin/auster` asks it to.
4. **The identifier becomes part of the app's identity,** in its signature and in macOS's privacy permissions;
   changing it later makes it a different app to macOS. **It stays `local.auster.app`** (owner, 2026-11-28),
   beside the jobs' `local.auster.` labels, so that no permanent name depends on keeping a domain; nothing in
   Apple's documentation rejects it for a Developer ID or notarization. Registering it in Apple's developer
   portal, which only the App Store and services such as iCloud need, has not been tried.
5. **A standard download** becomes possible: a notarized disk image, downloaded in a browser, opens after
   macOS's dialog saying Apple checked it for malicious software, and an app whose first open runs the
   installer in Terminal (as `Update Auster.command` does for an update) could sit beside the one-line install.
   A per-user installer package exists on paper but is poorly maintained, and is not proposed. **Decided for
   v0.2.0** (owner, 2026-12-14: "In v0.2.0"; `SPEC.md`, item 3a), planned in `docs/plans/mac-download.md`.
6. **What it needs from the owner:** an Apple Developer account, which will be an organization's, the owner's LLC,
   registered once its D-U-N-S number arrives (owner, 2026-12-04: "registered with apple in the next week or so");
   a Developer ID Application certificate, which only the account holder can make; credentials for Apple's notary service, of which an App Store Connect API key is the kind a CI runner
   can hold as secrets. An expired certificate does not stop apps signed with a secure timestamp; a revoked one
   does.

**To measure once the account exists:**
1. Whether a notarized app in `~/Applications` is under App Management, and from when (its writing, or its
   first open).
2. With the app notarized, which step of a replacement is blocked (the old bundle renamed away, the new one
   renamed in, the old one deleted) when run by bash in Terminal, by bash under launchd, and by a signed
   launcher of the same team; and what the person sees.
3. How macOS attributes the launcher's permissions when it hands on to bash, by replacing itself or by starting
   bash as a child.
4. Whether Gatekeeper checks an unquarantined notarized app again when a file in it changes, at every open or
   the first only.
5. What changes in LaunchServices, preferences and privacy permissions when the identifier changes.

**Not the Mac App Store** (read 2026-12-04, when the owner asked whether Auster could go there once the front door
is written; Apple's App Review Guidelines as published that day, sections 1 to 4.8 read). It is not a question of
stability: the store's rules do not fit how Auster works.
- **No code downloaded to add features** (2.4.5(iv), 2.5.2). Auster fetches the engine from llama.cpp's releases
  and checks its sha256 (the v0.1 plan's BD2), and a recipe can name another engine. In the store the engine would
  ship inside the app, and every new llama.cpp build would be an app release through Apple's review.
- **Updates only through the store** (2.4.5(vii)), so `auster update` would go.
- **One bundle, packaged with Xcode, no installer of its own, sandboxed to its own container** (2.4.5(i) and (ii),
  2.5.2). The installer, the data root and the launch agents as they are would go.
- **Starting at login, or running after the person quits, only with their consent** (2.4.5(iii)).
- **A download needed at first launch,** a model for one, is allowed if the app says its size and asks first
  (4.2.3).
- **A server on the local network:** nothing in the part read covers it, so it would be a risk at review.

A Mac App Store Auster would so be a different product: one app with its engine inside, updated on Apple's
schedule. What it would bring is a sandbox, which the engine runs without today (BD16). Not for v0.x. The way to a
standard Mac install is item 5's notarized download; notarization is an automated check for malicious software,
not a review, and asks nothing about stability. The iPhone and iPad app is another matter: outside the EU the App
Store is its only way onto the devices of people the owner doesn't know; until then, registered devices (2.2;
`docs/plans/phone-app.md`, section 10).

Sources: Apple's "Placing content in a bundle", "Updating Mac software", "Notarizing macOS software before
distribution" and the `CFBundleIdentifier` and `NSUpdateSecurityPolicy` references; technotes TN3125, TN3126,
TN3147 and TN3161; WWDC22 session 10096, "What's new in privacy"; Apple staff's answers on the developer forums,
threads 720057 (the launcher) and 779326 (replacing a whole bundle); for the Mac App Store, the App Review
Guidelines (read 2026-12-04).

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-11-28 | 1, the whole plan | platform and builder (a bundle built and opened in a scratch folder, its icon rendered, the alert and the clipboard tried); security, privacy and architecture; test plan | three agents; the engine's origins measured by hand on the real install (no key used) | Opus for platform and security, Sonnet for the test plan; fold by Opus 5.5 | Auster `de6b9f4` | needs-rework from two lenses, build-ready-with-fixes from one; rewritten: the app out of Auster's programs, the key to this Mac's clipboard only, `--app`, open only when the page can answer, the engine's third origin (found by measurement), the stubs and mutants |
| 2026-11-28 | 2, the rewrite | one fitted lens: every name against the code, the design's consistency, each test and mutant, anything private | one agent | Opus; fold by Opus 5.5 | Auster `5860c6a` | build-ready-with-fixes; folded: the app's step before the stamp (the blocker: an update changing only the app never reached it), `clipboard.js` in `jobs/`, Return-to-clear specified, the app's fallback by exit code, `au_ready`'s words discarded, `app_run` keeping the stubs, the copier, T132's inodes and mtime, T70 and T98 in place of T135. **check-it'd 2026-11-28 — build-ready-with-fixes (pass 2)** |
| 2026-11-28 | 3, just before the build | staleness: the plan's names against main since `5860c6a`; then the bundle replaced whole (section 5) and Apple's requirements for a signed app (section 12) | inline; one research agent for section 12, from Apple's documentation and staff answers, nothing measured | Opus 5.5; research by Opus | Auster `93c9981` | still build-ready-with-fixes; section 5 rewritten for the whole bundle, T132's mutants with it, section 12 added. Built the same day (the as-built header) |

Key paths: `common/auster` (`au_status`, `au_ssh`, `au_ready`, the key commands, `au_qr_show`, `au_remove`,
`au_rollback_programs`, and since the build `au_app_*`, `au_cmd_open`, `au_cmd_key_copy`), `common/app/`,
`common/clipboard.js`, `common/auster-engine` (its launch line and origins), `common/driver.sh`
(`AU_PROGRAMS`, B3 step 6), `install.sh` (how the tree is fetched), `docs/brand/app-icon/`,
`docs/plans/v0.1.md` B3, B4, B6, B7, B8, D3.1, D3.10.
