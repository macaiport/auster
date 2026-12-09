# Terminal finds `auster` (after v0.1.2)

> **Status: Triple-checked 2026-12-03 — build-ready-with-fixes, corrections folded (pass 1 and its re-check); built
> 2026-12-03 on the branch `terminal`; released as v0.1.4 on 2026-12-06 (tag and `release` at `4e85cf6`).** The owner accepted
> all six recommendations of section 8 the same day. Asked for by the owner on 2026-12-03, after v0.1.2's release:
> on the development Mac a terminal did not find `auster`, so a key could not be copied, and "we need a similar
> process in the install". The check found a fault in released code that this plan also fixes: `auster remove`
> can cut short or delete `~/.zprofile` when its write fails (section 1). Tracking: `SPEC.md`, Next, item 9.

> **🔧 As-built (2026-12-03):** built on the branch `terminal`, cut from `main` at `f643552` (before `report`'s v0.1.3
> is merged, so the cites of section 1 are `main`'s), in `6b0ea38`; to be released as v0.1.4 after
> v0.1.3 (T6). The build began from the code and tests the pass-1 builder left in its worktree, which predated the
> fold, and brought them to sections 3 to 6. Deviations: **(1)** T162c and T162f are T24b and T24c, in T24, which has
> the hand-built recipes a run with two questions needs (a test number's mutants run only that number's files); T24's
> home has `~/.zshrc` as a link. **(2)** T161g's own case is a file of mode 200, writable and not readable: a file of
> mode 000 fails the writable test too, so T161g survived on it; the 000 case stays. **(3)** The add also checks the
> copy's size (the file's, a newline when one is added, and the line's), so that every write is checked without
> resting on `printf`'s status, which section 6 left to reading. The test the account and both writers share is
> `au_zprofile_may`; the copy is made by `au_zprofile_copy`. **(4)** The words review (exit criterion 3) changed one
sentence of section 4: `use.html`'s says the line "is not in `~/.zshrc`, or Terminal on this account does not read
that file", since with another shell the line can be there and not read. Exit criteria 1 to 3 and 6 are met at the build. **Released
> as v0.1.4 on 2026-12-06** (`4e85cf6`, `docs/release.md`): criterion 7 met, and criterion 4: the update's question on
> the development Mac showed the Terminal line and its yes added the line to `~/.zshrc`; checked by tool on
> 2026-12-09, a tab of a terminal built into another app found `auster`, and so did zsh started bare as a login shell,
> as a new Terminal window starts it, and as one that is not; `~/.zprofile` was last changed before the update. 5
> waits for a second Mac's install. `report` was merged into the branch on 2026-12-03 (`9d9a39e`); section 1's cites
> stay those of `f643552`, and the functions named below are where to look now. **Verify against:** `common/auster`
> (`au_zprofile_may`, `au_zprofile_copy`, `au_zprofile_add`, `au_zprofile_remove`, `au_tmp_clean`, `au_remove`),
> `common/driver.sh` (`au_terminal_lines`, `au_step6_question`, `au_update_question`, `au_update_programs_question`,
> `au_update_yes`, `au_update_line`, the `remove` branch of `au_main`), `tests/t161-install-terminal-line.sh`,
> `tests/t162-update-terminal-line.sh`, `tests/t24-update-recipes.sh`, `tests/t85-remove.sh`,
> `tests/t86-remove-refuses.sh`, `tests/t64-install-check.sh`.

## 1. What happened, and what the code does today

**On the development Mac (2026-12-03).** The first install's answers came from a file, which answered no to the
line in `~/.zprofile` (`docs/phase-2.md`, section 17). Nothing offers that line again, so Terminal did not find
`auster` until the line was added by hand. Even then, a terminal built into another app did not find it, because
its shells are not login shells and zsh reads `~/.zprofile` only in a login shell. A new Terminal window found it.
The Mac's own details are kept out of this repo.

**The line.** `AU_ZPROFILE_LINE` (`common/auster:201`), fixed and the same on every Mac:
`export PATH="$HOME/Library/Application Support/Auster/bin:$PATH"   # added by Auster; auster remove removes this line`.
It is one of the names that never change once anyone has installed (`docs/conventions.md:34`, `docs/release.md:18`),
since `remove` matches it byte for byte; "a version that changes it must remove both" (`docs/plans/v0.1.md:796` to
`:798`).

**The install** asks for it after the device's name, inside the install's yes (`au_step6_question`,
`common/driver.sh:667`): `au_zprofile_question` (`:694`) asks "Add one line to the end of ~/.zprofile, so that
Terminal finds the command auster?", and no answer is a no. It is the last thing the install asks. On a yes,
`au_zprofile_add` (`common/auster:2276`) appends it by rename with the file's own mode (0644 when it makes the
file); a `~/.zprofile` that is a link, or not this account's own file, is never rewritten, and the line is printed
instead.

**An update** never asks for it and never adds it. So a Mac that said no, or whose answers came from a file, keeps
no line for good.

**`auster remove`** says it removes "its line in ~/.zprofile" (`common/auster:2353`) and calls
`au_zprofile_remove` (`:2292`, called at `:2363`): the line taken out wherever it is equal byte for byte, every
other line as it was, the file deleted when nothing else is left.

**Faults found by the check (pass 1), in released code.**
- **`au_zprofile_remove` cuts the file short, or deletes it, when its write fails** (`common/auster:2304` to
  `:2306`): grep's status is never read, and an empty copy is taken to mean the file held nothing else.
  Reproduced in a scratch home folder with the write limited by `ulimit -f 1`: a 2,560-byte `~/.zprofile` came
  out 1,024 bytes long, ending mid-line, with "Auster's line is taken out of ~/.zprofile." and status 0; with the
  limit at 0 the file was gone. A full disk does the same; a household may run `remove` on a Mac holding a 44 GB
  model.
- **`au_zprofile_add` replaces a file it cannot read** (`:2287` to `:2288`): `cat`'s failure is not checked. An own
  file of mode 000 holding two lines became a newline and Auster's line, with "Added to" said.
- **A read-only file is rewritten**, by add and by remove, since a rename needs only the folder's permission.
- **The temporary copy is readable by anyone until the `chmod`,** and an interruption between the write and the
  rename leaves `~/.zprofile.auster-new.<pid>` behind, at 0644, for good.

**The tests.** T85 and T86 are the only tests that answer the line's question (`run_install $'no\nyes\nipad\nyes\n'`,
`tests/t85-remove.sh:21`, `tests/t86-remove-refuses.sh:59`): T85 checks the line appended and the mode kept
(`:24`, `:25`) and the line removed (mutant T85a); T86 checks a link printed and not rewritten, at the install
(`:61` to `:63`) and at the removal, with no mutant. T64 and T65 check that `--check` and a second paste leave
`~/.zprofile` as it was. No test checks a file the add makes, a file with no final newline, the no, or a write
that fails.

**The guide** names `~/.zprofile` in four sentences in three files: `site/pages/install.html:36`, `remove.html:12`
and `:19`, and `use.html:3`.

## 2. Which shell reads which file (measured)

Measured on the development Mac, macOS 27.2.1, its own `/bin/zsh` 5.9, in a scratch home folder (`env -i
HOME=<scratch>`), with the line alone in one file at a time and a stand-in `auster` in the data root's `bin/`:

| The line in | Login shell (a new Terminal window) | Interactive, not login (a terminal built into an app) | Login, not interactive | Neither (`ssh <mac> <command>`) |
|---|---|---|---|---|
| `~/.zshenv` | found | found | found | found |
| `~/.zprofile` | found | **not found** | found | not found |
| `~/.zshrc` | found | found | not found | not found |

- macOS's `/etc/zprofile` runs `path_helper` in a login shell, after `~/.zshenv`. With the line in `~/.zshenv`,
  `path_helper` moved Auster's folder after the system's (13th, `/usr/bin` 3rd); it was still found.
- `/etc/zshrc` does not set `PATH`, and there is no `/etc/zshenv`.
- Terminal opens login shells: on the development Mac its shells run as `-/bin/zsh`, started by `login`. Which
  other terminal apps open login shells was not measured.

So `~/.zprofile` reaches only login shells, and `~/.zshrc` reaches every zsh a person types into, where zsh reads
`~/.zshrc` to its end (a file that ends early, with `exec` or `return`, never reaches a line added at its end).

## 3. The change (on the owner's decisions, section 8)

1. **The line goes in `~/.zshrc`** (T1): the same fixed line, appended as section 3.7 says. `~/.zprofile` is never
   written again.
2. **No question of its own** (T2). The account `au_facts` prints before the install's questions gains one line,
   after its App lines and before its Room lines, in one of two forms (section 4): the line will be added, or
   `~/.zshrc` is one Auster leaves as it is. Neither is shown when `~/.zshrc` already holds the line. The install's
   yes adds it where `au_zprofile_question` is called today (`common/driver.sh:667`), which goes; so nothing is
   asked after the downloads. If the install stops later, the line stays, as today's does, and pasting the
   installer line again or `remove` deals with it.
3. **An update adds it where it is missing** (T3). `au_update_question` (`common/driver.sh:1544`), when `AU_MODE`
   is not `people`, and `au_update_programs_question` (`:1658`) show the same account line, after their Programs
   lines, while `~/.zshrc` lacks it and this run has not yet tried to add it (`au_update_line`'s flag). `auster
   people <n>` uses `au_update_question` too (`:2275`), and its yes never
   reaches `au_update_yes`: it shows no Terminal line and adds nothing. On a run's yes the line is added once a run
   (`au_update_line`, guarded by its own flag as `au_update_mac` is by `AU_MAC_DONE`, `:1966`), in `au_update_yes`
   after `au_update_programs` and `au_update_mac`, so only once Auster's programs, when they changed, have passed their
   check (every failure there ends the run: exit 3, 4 or 5). A run
   whose repair or programs fail adds nothing, and the next update that asks offers it again. A line that cannot be
   added changes nothing else in the update, its exit code included. A run that asks nothing (a second paste that
   changes nothing, T65) adds nothing.
4. **A line already in `~/.zprofile` stays** (T4). Login shells then find Auster's folder twice in `PATH`, which
   changes nothing. `auster remove` takes the line out of both files.
5. **Another shell** (T5). When `$SHELL` is set and does not end in `/zsh`, the line is still added, and the
   account says one sentence more (section 4). `$SHELL` is only compared, never printed.
6. **The contract grows:** the line's text and both its places, `~/.zprofile` and `~/.zshrc`, never change once
   anyone has installed this version; every later `remove` takes the line out of both.
7. **Writing the file safely, for both files** (the faults of section 1):
   - Not written, and the line printed instead, when the file is a link, is not a regular file, is not this
     account's own, or is not both readable and writable by this account.
   - The copy is written under `umask 077`, so it is never readable by anyone else; the file's own mode is set on
     it after, then it is renamed into place. The copy's path is put in `AU_COPY` before it is written and cleared
     after the rename; `au_tmp_clean` (`common/auster:319`), which both EXIT traps call (`common/auster:2679`;
     `au_cleanup`, `common/driver.sh:183`), deletes the file it names. `install.sh remove` runs `au_remove` before
     the driver sets its traps (`common/driver.sh:2324`), so that branch sets `trap au_tmp_clean EXIT`,
     `trap 'exit 130' INT` and `trap 'exit 143' TERM` first.
   - **Add:** the copy is renamed into place only if reading the file succeeded and every write succeeded.
   - **Remove:** the line is taken out with `grep -a -vxF`, and counted with `grep -a`; without `-a`, BSD grep
     answers a file holding a NUL byte with "Binary file … matches" and status 0 (measured). Grep's status is read.
     Exit 1 with an empty copy: the file held only Auster's line, and both are deleted. Exit 0, and the copy's lines
     plus the lines taken out equal the file's lines (counted with `grep -a -c ''`): the copy is renamed into place;
     a last line that had no newline gains one. Anything else (BSD grep exits 2 when its write fails, measured): the
     copy is deleted, the file is left byte for byte as it was, the "could not be rewritten" sentence is said, and the
     remover returns 1; `au_remove` goes on.

## 4. The words

- **The account, install and update, when the line will be added:**
  ```
    Terminal    One line is added at the end of ~/.zshrc, the settings Terminal reads when it opens, so that
                Terminal finds the command auster.
  ```
- **The account, when `~/.zshrc` is one Auster leaves as it is** (section 3.7's first rule):
  ```
    Terminal    ~/.zshrc is a link, or not a file Auster may change, so it is left as it is. After the yes,
                Auster shows one line to add to it yourself, so that Terminal finds the command auster.
  ```
- **Under either, only when `$SHELL` is set and does not end in `/zsh`,** with the data root's real path, as
  `common/auster:2369` prints it (under `--check`, the real data root, never the temporary one):
  ```
                Terminal on this account is set up differently from a new Mac's, and may not read that file.
                If Terminal does not find auster, type the command's whole name, as in
                "<the data root>/bin/auster" status
  ```
- **After it is added:** `Added to ~/.zshrc, so that a new Terminal window finds auster: <the line>`
- **When the file is one Auster leaves as it is, after the yes:** `~/.zshrc is a link, or not a file Auster may
  change, so Auster does not change it. For Terminal to find auster, add this line to it yourself:` then the line.
- **When writing it fails:** `~/.zshrc could not be changed. For Terminal to find auster, add this line to it
  yourself: <the line>`
- **`auster remove`'s first sentence** (`common/auster:2353`): `This stops Auster's server on this Mac, removes its
  two background jobs, its line in ~/.zshrc or ~/.zprofile and the app Auster in the Applications folder of your
  home folder.`
- **The remover, for each file that holds the line** (`<file>` is `~/.zshrc` or `~/.zprofile`): `Auster's line is
  taken out of <file>.`; `Auster's line is taken out of <file>, which held nothing else.`; `<file> is a link, or not
  a file Auster may change, so Auster does not change it. Remove this line from it yourself:` then the line;
  `<file> could not be rewritten. Remove this line from it yourself: <the line>`.
- **The guide:**
  - `install.html:36`: `<li><strong>one line at the end of <code>~/.zshrc</code>,</strong> the settings Terminal
    reads when it opens: it lets Terminal find the command <code>auster</code>. If <code>~/.zshrc</code> is a link,
    or not a file Auster may change, it is left as it is, and Terminal shows the line to add yourself. Without the
    line, type the command's whole name, as in <code>"$HOME/Library/Application Support/Auster/bin/auster"
    status</code>.</li>`
  - `remove.html:12`: `<li>takes Auster's line out of <code>~/.zshrc</code> and <code>~/.zprofile</code>, the
    settings Terminal reads when it opens, wherever one of them holds it, and leaves every other line as it was; a
    file that held nothing else is deleted. If one of them is a link, or not a file Auster may change, it is left as
    it is, and Terminal shows the line to take out yourself;</li>`
  - `remove.html:19`: "... since in a new Terminal window `auster` alone no longer works once its line is gone:"
  - `use.html:3`: "... Each begins `auster`. In a Terminal window opened before the install, open a new window or
    tab first. If Terminal still answers that it cannot find the command, the line that lets it find `auster` is
    not in `~/.zshrc`: type the command's whole name instead, as in ..."
- The words are read by a reader of the most capable model against `docs/conventions.md` section 2 at the build.

## 5. What changes, by file

| File | Change |
|---|---|
| `common/auster` | `AU_ZPROFILE_LINE` becomes `AU_PATH_LINE` (the same bytes); `au_zprofile_has`, `_add` and `_remove` take the file as an argument and follow section 3.7; `AU_COPY`, deleted by `au_tmp_clean` (`:319`); `au_remove` calls the remover for `~/.zshrc`, then `~/.zprofile`; the sentences of section 4; the comments that name `~/.zprofile` (`:10`, `:154` to `:156`, `:199`, `:2272`, `:2349`) |
| `common/driver.sh` | the account line in `au_facts` (`:588`), `au_update_question` (not for `people`) and `au_update_programs_question`; the install's yes adds the line in place of `au_zprofile_question` (`:667`, `:694`), which goes; `au_update_line`, once a run, in `au_update_yes` after `au_update_mac` (`:1679`); the `remove` branch's traps (`:2324`); the header's comment (`:17`) |
| `tests/helpers.sh` | `make_home` gains `--zshrc-link`; by default it makes no `~/.zshrc`, so the made-file case is the default one (`tests/t00-fixtures.sh` checks both) |
| `tests/` | T64, T65, T85, T86, T133 as in section 6; T161 and T162, new; mutants as in section 6 |
| `site/pages/install.html`, `remove.html`, `use.html` | the sentences of section 4 |
| `docs/conventions.md` | the row at `:21`: `~/.zshrc`, written on the install's or an update's yes, through `~/.zshrc.auster-new.<pid>` made 0600, and `~/.zprofile` as where earlier versions wrote; `:34` names both places among what never changes; `:45` ("the `.zprofile` line") |
| `docs/release.md` | `:18` names both places |
| `docs/plans/v0.1.md` | B6 (`:700`, `:701`) and the line's bullet (`:796` to `:802`); the mentions at `:376`, `:775`, `:1874` and `:2015`; the rows of T64, T85 and T86 (`:2096`, `:2117`, `:2118`); T161 and T162 added to the test table |
| `docs/plans/site.md` | the install page's row (`:110`) |
| `CHANGELOG.md` | one item under Unreleased, and one for the fix to `remove` |

## 6. Tests

Run by `tests/run.sh` under bash 3.2 with the bare PATH and an empty environment (T98), so `$SHELL` is unset unless a
test sets it, and unset counts as zsh. Each mutant is a `sed` script in `tests/mutants/`; it must turn its test red
for the reason given, and the test must be green again without it. A mutant that names a function this plan adds
is addressed to the code as built. `job_install` now leaves the line in `~/.zshrc`, so a test of a Mac installed
before this version deletes that file first. Left to reading at the build, with no test: the add's own check of
`cat` and of each write (no file passes the readable test and then fails to read, and a file-size limit around an
install cuts the install's other files), and "not this account's own", which needs another account.

| Test | What it checks | Mutants |
|---|---|---|
| T161 (new), the install | With no `~/.zshrc`: the account shows the Terminal line, the yes makes `~/.zshrc` 0644 holding the line alone, and no question beyond today's is read (an answer file with no extra answer still gets the line). With a `~/.zshrc` that lacks a final newline: one newline added before the line, every other byte as it was, the file's mode kept. With the line already there: no account line, the file byte for byte as it was. A link: the account's second form, the link and its target unchanged, the line printed. A file of mode 444, one of mode 000, and a `~/.zshrc` that is a folder: the second form, each byte for byte as it was, the line printed. A no at the install's question: no `~/.zshrc` made. `~/.zprofile` byte for byte as it was in every case. `SHELL=/bin/bash`: the extra sentence, with the data root's real path; unset or `/bin/zsh`: not | T161a the add not called after the yes; T161b a link rewritten; T161c the account line shown though the line is there; T161d the old question kept (no answer, so no line); T161e the newline before the line dropped; T161f the writable test dropped (a 444 file rewritten); T161g the readable test dropped (a 000 file: the account's first form, and "could not be changed" in place of the second form) |
| T162 (new), an update | A Mac installed with no line in `~/.zshrc`: the update's question shows the Terminal line; a yes adds it; a no adds nothing; programs-only and recipe updates both; with the line there, no account line and the file as it was. `auster people <n>`: no Terminal line, no `~/.zshrc` made. With `~/.zshrc` a link and a yes at two recipes in one run (T24's hand-built recipes, two of them with a build waiting), the sentence to add it yourself is said once, and the second question shows no Terminal line. With Auster's programs failing their check (exit 4): no `~/.zshrc` made. `SHELL=/bin/bash`: the extra sentence in the update's account | T162a the line added before the yes; T162b the account line missing from the programs-only question; T162c the once-a-run flag dropped (the sentence said twice); T162d the line shown in the `people` question; T162e the line added before `au_update_programs`; T162f the account line shown again after the run's attempt |
| T85 | The install adds the line to `~/.zshrc`; the test writes it into `~/.zprofile` itself, as an earlier version did. `remove` takes it out of both, every other line as it was; a file left empty is deleted; the home folder equals its snapshot from before the install on the second yes. A remove whose write fails leaves the file byte for byte, says it could not be rewritten, and goes on: `~/.zshrc` holds the line and two long lines, and a file-size limit (`ulimit -f`, `XFSZ` ignored) is set in a subshell around the command, sized above what the test's own output and stubs write and so that the cut falls inside the last kept line, where the line counts still agree (measured: two 600-byte lines cut at 1,024 bytes give status 2 and 2 lines; the sizes for the test are the builder's to measure). The test does not assert that the line is absent from the output, since bash 3.2's `printf` can flush it later. A `~/.zprofile` of `x`, a NUL, `y`, a newline and the line comes out as those 4 bytes. A `~/.zprofile` of mode 444 holding the line: kept, the line printed | T85a as today, addressed to the new remover; T85c `~/.zshrc` not passed to the remover; T85d grep's status not read (the file cut short); T85e `-a` dropped (the file replaced by grep's own sentence) |
| T86 | A `~/.zshrc` that is a link, and a `~/.zprofile` that is a link holding the line (an earlier version's Mac), each stay a link with its target unchanged, at the install and at the removal, and the line is printed | T86b the remover rewrites a link |
| T64 | `--check` makes no `~/.zshrc` (its snapshot of the home folder already holds the rest), and its account shows the Terminal line, since it shares `au_facts` | none |
| T65 | a second paste leaves `~/.zshrc` as it was | none |
| T68 | stays green: its "home folder as it was before the install" now rests on the remover deleting the `~/.zshrc` the install made | none |
| T133 | the new first sentence of `remove` | none |

## 7. Exit criteria

1. `tests/run.sh` ends with `test files failed: 0` as one run, and every mutant above is seen red, then green
   without it.
2. `grep -rn 'zprofile' site/pages/` finds only `remove.html`'s sentence that names both files.
3. The words were read against `docs/conventions.md` section 2 by a reader of the most capable model.
4. **On the development Mac, on the owner's word, after the update that brings this:** the update's question showed
   the Terminal line; afterwards a new Terminal window and a new tab of a terminal built into another app both find
   `auster`; `~/.zprofile` is as it was.
5. **On a second Mac, if it is installed after this is released:** the install's account showed the line, and a new
   Terminal window finds `auster` with no line added by hand.
6. The design gate: the guide's pages change words only; they are built (`site/build <out> --preview`) and looked at.
7. This plan's header turns as-built; `SPEC.md`, Next, item 9, says where it was released.

## 8. Decisions for the owner

**Accepted by the owner, 2026-12-03: all six, as recommended.**

| # | Question | Recommendation | Other choices |
|---|---|---|---|
| T1 | Which file | `~/.zshrc`: every shell a person types into, login or not (section 2) | `~/.zshenv`, which also reaches `ssh <mac> auster status`, but is read by every zsh script on the Mac, a wider change to the household's own setup; or `~/.zprofile` and `~/.zshrc` both |
| T2 | Whether the line keeps a question of its own | No: one line in the install's account, which the install's one yes covers, as it covers the two jobs and the app | Keep its own question, with a yes when nothing answers |
| T3 | Macs already installed | The next update that asks a question adds it, said in that question's account first | Only new installs get it |
| T4 | A line already in `~/.zprofile` | Left where it is; `remove` takes out both | The update moves it, so that the line has one place |
| T5 | An account whose shell is not zsh | The line is added anyway, and the account says one sentence more (section 4) | Nothing more said; or a line in that shell's own file, which is a plan of its own |
| T6 | Which release | v0.1.4, on its own, after `report`'s v0.1.3, so that each release changes one thing | With `report`, in v0.1.3 |

## 9. Release and rollback

**For a household.** A Mac installed with this version has the line in `~/.zshrc` from the start. A Mac already
installed gets it at its next update that asks a question, said in that question. A household that does not want
the line takes it out; the next update that asks a question says it will add it again, and a no to that update
leaves it out. `auster remove` takes it out of both files.

**Rollback.** The line is added only after Auster's programs pass their check. If they fail (exit 3, 4 or 5), nothing was
added, and `auster rollback` puts the earlier programs back with no line to leave behind. Once they pass there is
no way back to the earlier programs (`jobs/previous/` is deleted when the check passes, `common/auster:898`), so every `remove` from
then on knows both files. Releases move forward only (D3.9).

## 10. Not in this plan

- **Files of other shells** (the owner asked, 2026-12-03, whether they need the same). Not now. zsh is the shell
  macOS gives every account created on macOS 10.15 or later; another shell is one a person chose, or kept from an
  older Mac, and T5's sentence gives such a person the way that always works, the command's whole name. Auster's own
  programs never depend on it: each runs under `/bin/bash` by its whole name. If a tester's account turns out to
  use bash, the line goes into bash's own file under the same contract, in a plan of its own, written from what that
  Mac shows; bash reads only the first of `~/.bash_profile`, `~/.bash_login` and `~/.profile`, so that plan must not
  make a `~/.bash_profile` beside a `~/.profile`.
- An account that sets `ZDOTDIR`, whose zsh reads `$ZDOTDIR/.zshrc` and never `~/.zshrc`; a `~/.zshrc` converted
  to CRLF line ends after the line was added (the line no longer matches, so an update adds a second one and
  `remove` leaves the first); a `~/.zshrc` with a second hard link, or extended attributes, which a rename does
  not carry over.
- A command that adds the line later; `ssh <mac> <command>` without a login (`~/.zshenv`, T1's other choice).
- Which terminal apps other than Terminal open login shells (not measured).
- The front door's own way of running Auster's commands, which may make this line matter less (`SPEC.md`).

## Review corrections (triple-check 2026-12-03)

Three lenses: correctness and architecture; security, the words and the platform facts; a builder who built sections
3 to 6 in a worktree and ran the tests and mutants. Each verdict was build-ready-with-fixes. The blockers were
checked inline before folding: `auster people`'s path (`common/driver.sh:2275`), and the remover's failed write,
reproduced in a scratch home folder.

- **`auster people` shares `au_update_question`** and never reaches `au_update_yes`: as written, it would have
  promised the line and never added it. Now it shows nothing (3.3; T162d).
- **The remover and the adder were not safe for a household's own file,** in released code too (section 1): failure
  handling, read-only and unreadable files, the copy's mode and a leftover copy, now 3.7, with T85d, T161f and T161g.
- **Section 1 said no test checks the line being added; T85 and T86 do.** The claim was drawn from a search for
  the wrong words. Corrected, with what they do not cover; T85's and T86's install halves are rewritten, not only
  their remove halves; T68 is named.
- **Mutant names:** `T85b` and `T86a` already exist, so the new ones are T85c, T85d and T86b. T162c ("added once
  per recipe") could not turn red on the file, since the adder returns early when the line is there; it is restated
  on the link case, where the sentence would be said twice.
- **Rollback (section 9)** described a way back to the earlier programs that does not exist once they pass their
  check; the line is now added only after they pass, which makes the earlier `remove` unreachable.
- **"Takes the marked line out"** was not true for long, since the next update adds it again; section 9 says so.
- **The words:** the account line states what happens and glosses `~/.zshrc`; a second form for a file Auster will
  not write; the non-zsh sentence without "zsh" and with the real path; `remove`'s sentence "or", true on every
  Mac; the missing "could not be changed" sentence; the guide's four sentences.
- **Section 5** gained the other places that name `~/.zprofile`; section 10 gained `ZDOTDIR`, CRLF, hard links and
  the trap for a later bash plan.

The builder's run, on the plan before this fold: T161 31 checks and T162 18 checks green; tests 0, 64, 65, 85, 86
and 133 green; mutants T161a to T161e, T85a to T85c, T162a and T162b red; the whole suite green in seven parts,
never as one run. The fold's additions (3.7, T161f, T161g, T85d, T85e, T86b, T162c to T162f) were not built.

### Second-pass re-check (2026-12-03)

One agent read the fold against the code and against itself, and measured BSD grep on scratch files; its blocker was
measured again inline before folding.

- **A file holding a NUL byte:** `grep -vxF` without `-a` wrote "Binary file … matches" with status 0, and the
  count rule passed it, so the remover would have put grep's sentence in place of the file. The remover now uses
  `grep -a` (3.7; T85e).
- **T85d and T161g could not turn red as written:** grep's status alone keeps a file whose write failed, and a
  file the readable test refuses never reaches `cat`. T85d is now on the status, with the cut inside the last kept
  line, where the counts agree; T161g is on the readable test. The add's own checks are left to reading.
- **"Removed by the EXIT handler"** named no mechanism: now `AU_COPY`, deleted by `au_tmp_clean`, with traps set
  first in `install.sh remove`'s branch, which runs before the driver's.
- **The account line was promised again** after the run's one attempt, on a link or a failed write with two
  questions in one run (3.3; T162f); a test for "programs fail, nothing added" (T162e).
- Cites corrected (`common/auster:898`, `:2287` to `:2288`); exits 3 and 5 beside 4; section 5's missing mentions;
  a last line with no newline gains one on removal.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-03 | 1, the whole plan | correctness and architecture; security, words and platform facts; builder simulation and test-plan audit | three agents; the builder built sections 3 to 6 in a worktree and ran the tests and mutants; both blockers checked inline; fold by the session's model | Fable 5.2 for two lenses, Sonnet for the builder, Opus 5.5 for the fold | Auster `330f169` | build-ready-with-fixes; corrections folded (the section above) |
| 2026-12-03 | 1b, the fold | the fold against the code and against itself; BSD grep measured on scratch files | one agent, read-only; its blocker measured again inline before folding | Fable 5.2; fold by Opus 5.5 | Auster `330f169` | build-ready-with-fixes; corrections folded (the second-pass block above) |

Key paths: `common/auster` (`AU_ZPROFILE_LINE`, `au_zprofile_has`, `au_zprofile_add`, `au_zprofile_remove`,
`au_remove`, `au_tmp_clean`), `common/driver.sh` (`au_facts`, `au_step6_question`, `au_zprofile_question`,
`au_update_question`, `au_update_programs_question`, `au_update_yes`, `au_update_mac`, `au_people`),
`tests/helpers.sh` (`make_home`), `tests/t00-fixtures.sh`, `tests/t24-*.sh`, `tests/t64-install-check.sh`,
`tests/t65-update-second-paste.sh`, `tests/t68-install-failed-test.sh`, `tests/t85-remove.sh`,
`tests/t86-remove-refuses.sh`, `tests/t133-app-remove.sh`, `tests/mutants/T85a`, `T85b`, `T86a`,
`site/pages/install.html`, `remove.html`, `use.html`, `docs/conventions.md`, `docs/release.md`,
`docs/plans/v0.1.md`, `docs/plans/site.md`.

Once `report` (v0.1.3) is merged, `common/auster`'s lines after `:87` move by four (`:154` to `:158`, `:201` to
`:205`, `:2276` to `:2280`, `:2292` to `:2296`, `:2353` to `:2357`, `:2363` to `:2367`), and `docs/plans/v0.1.md`'s
after `:1933` by two; the builder re-reads the cites then.
