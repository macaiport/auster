# Terminal finds `auster` (after v0.1.2)

> **Status: drafted 2026-12-03, not yet checked.** Asked for by the owner on 2026-12-03, after v0.1.2's release: on
> the development Mac a terminal did not find `auster`, so a key could not be copied, and "we need a similar process
> in the install". The recommendations in section 8 wait for the owner; `check it` follows them, before any build.
> Tracking: `SPEC.md`, Next, item 9.

## 1. What happened, and what the code does today

**On the development Mac (2026-12-03).** The first install's answers came from a file, which answered no to the
line in `~/.zprofile` (`docs/phase-2.md`, section 17). Nothing offers that line again, so Terminal did not find
`auster` until the line was added by hand. Even then, a terminal built into another app did not find it, because
its shells are not login shells and zsh reads `~/.zprofile` only in a login shell. A new Terminal window found it.
The Mac's own details are kept out of this repo.

**The line.** `AU_ZPROFILE_LINE` (`common/auster:201`), fixed and the same on every Mac:
`export PATH="$HOME/Library/Application Support/Auster/bin:$PATH"   # added by Auster; auster remove removes this line`.
It is one of the names that never change once anyone has installed (`docs/conventions.md:34`; D3.9), since
`remove` matches it byte for byte (`docs/plans/v0.1.md:796`).

**The install** asks for it after the device's name, inside the install's yes (`au_step6_question`,
`common/driver.sh:667`): `au_zprofile_question` (`:694`) asks "Add one line to the end of ~/.zprofile, so that
Terminal finds the command auster?", and no answer is a no. On a yes, `au_zprofile_add` (`common/auster:2276`)
appends it by rename with the file's own mode (0644 when it makes the file); a `~/.zprofile` that is a link, or not
this account's own file, is never rewritten, and the line is printed instead.

**An update** never asks for it and never adds it. So a Mac that said no, or whose answers came from a file, keeps
no line for good.

**`auster remove`** says it removes "its line in ~/.zprofile" (`common/auster:2353`) and calls
`au_zprofile_remove` (`:2292`, called at `:2363`): the line taken out wherever it is equal byte for byte, every
other line as it was, the file deleted when nothing else is left.

**The tests.** T85 and T86 write the line themselves and check that `remove` takes it out (`tests/t85-remove.sh:19`,
`tests/t86-remove-refuses.sh:15`; mutant T85a); T64 and T65 check that `--check` and a second paste leave
`~/.zprofile` as it was. **No test checks the line being added:** neither `au_zprofile_question` nor
`au_zprofile_add` is exercised by an outcome test (no test file holds "Added to" or the question's words).

**The guide** names `~/.zprofile` in three places: `site/pages/install.html:36`, `remove.html:12` and `:19`, and
`use.html:3`.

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

So `~/.zprofile` reaches only login shells, and `~/.zshrc` reaches every shell a person types into.

## 3. The change (on the recommendations of section 8)

1. **The line goes in `~/.zshrc`** (T1), the same fixed line, appended the same way: by rename with the file's own
   mode, 0644 when Auster makes the file; never into a link or a file not this account's own, where it is printed
   instead. `~/.zprofile` is never written again.
2. **No question of its own** (T2). The install's account, above "Install for N people?", gains one line while
   `~/.zshrc` lacks it:
   `  Terminal    One line at the end of ~/.zshrc, so that Terminal finds the command auster.`
   The install's yes adds it, at the place `au_zprofile_question` is called today, so nothing is asked after the
   downloads. `au_zprofile_question` goes.
3. **An update adds it where it is missing** (T3). Each question an update run asks that can lead to
   `au_update_yes` (`au_update_question`, `common/driver.sh:1544`; `au_update_programs_question`, `:1658`) carries the
   same account line while `~/.zshrc` lacks it. On the run's yes it is added once, beside `au_update_mac`
   (`:1679`), which is the same kind of once-a-run step. A run that asks nothing (a second paste that changes
   nothing, T65) adds nothing.
4. **A line already in `~/.zprofile` stays** (T4). Login shells then find `auster` twice in `PATH`, which changes
   nothing. `auster remove` takes the line out of both files.
5. **Another shell** (T5). When `$SHELL` is set and does not end in `/zsh`, the line is still added, and the
   account says one more sentence (below), naming no shell, since `$SHELL` is not matched to a pattern.
6. **The contract grows** (D3.9): the line's text and both its places, `~/.zprofile` and `~/.zshrc`, never change
   once anyone has installed this version; every later `remove` takes the line out of both.

## 4. The words

- The install's account and an update's, while `~/.zshrc` lacks the line:
  `  Terminal    One line at the end of ~/.zshrc, so that Terminal finds the command auster.`
- Under it, only when `$SHELL` is set and does not end in `/zsh`:
  `              This account's Terminal does not use zsh, so it may not read that file: type auster's whole name instead, "$HOME/Library/Application Support/Auster/bin/auster".`
- After it is added (today's sentence, with the file's name changed):
  `Added to ~/.zshrc, so that a new Terminal window finds auster: <the line>`
- A link, or a file not this account's own (today's two sentences, with the file's name changed):
  `~/.zshrc is a link, or not your own file, so Auster does not change it. For Terminal to find auster, add this line to it yourself:` then the line.
- `auster remove`'s first sentence (`common/auster:2353`):
  `This stops Auster's server on this Mac, removes its two background jobs, its line in ~/.zshrc and ~/.zprofile and the app Auster in the Applications folder of your home folder.`
- `au_zprofile_remove`'s sentences gain their `~/.zshrc` twins, one set for each file that held the line.
- **The guide:** `install.html:36` names `~/.zshrc` and drops "only if you say yes to its own question" (it is
  in the account the install's yes covers); `remove.html:12` names both files; `remove.html:19` and `use.html:3`
  name `~/.zshrc`, and `use.html:3` says to open a new window, or a terminal's new tab, after the install.
- The words are read by a reader of the most capable model against `docs/conventions.md` section 2 before the
  release.

## 5. What changes, by file

| File | Change |
|---|---|
| `common/auster` | `AU_ZPROFILE_LINE` becomes `AU_PATH_LINE` (the same bytes); `au_zprofile_has`, `_add` and `_remove` take the file as an argument; `remove` calls the remover for both files; the header's paragraph (`:154`) and the sentence at `:2353` |
| `common/driver.sh` | `au_facts`' account line (`:588`); the install's yes adds the line where `au_zprofile_question` is called (`:667`), which goes; the update's two questions carry the line; a once-a-run `au_update_line` beside `au_update_mac` |
| `tests/helpers.sh` | `make_home` gains `--zshrc-link`; by default it makes no `~/.zshrc`, so the made-file case is the default one (`tests/t00-fixtures.sh` checks both) |
| `tests/` | T64, T65, T85, T86, T133 as in section 6; T161 and T162, new |
| `site/pages/install.html`, `remove.html`, `use.html` | the sentences of section 4 |
| `docs/conventions.md` | the row at `:21` names `~/.zshrc`, and `~/.zprofile` as where earlier versions wrote; `:34` names both places among what never changes |
| `docs/plans/v0.1.md` | B6 (`:700`) and the line's bullet (`:796`); the rows of T64, T85 and T86 (`:2096`, `:2117`, `:2118`); T161 and T162 added to the test table |
| `CHANGELOG.md` | one item under Unreleased |

## 6. Tests

Run by `tests/run.sh` under bash 3.2 with the bare PATH and an empty environment (T98), so `$SHELL` is unset unless a
test sets it, and unset counts as zsh. Each mutant is a `sed` script in `tests/mutants/`; it must turn its test red
for the reason given, and the test must be green again without it. A mutant that names a function this plan adds
is addressed to the code as built.

| Test | What it checks | Mutants |
|---|---|---|
| T161 (new), the install | With no `~/.zshrc`: the account shows the Terminal line, the yes makes `~/.zshrc` 0644 holding the line alone, and no question beyond today's is read (an answer file with no extra answer still gets the line). With a `~/.zshrc` that lacks a final newline: one newline added before the line, every other byte as it was, the file's mode kept. With the line already there: no account line, the file byte for byte as it was. A link: not rewritten, the link kept, the line printed. A no at the install's question: no `~/.zshrc` made. `~/.zprofile` byte for byte as it was in every case. `SHELL=/bin/bash`: the extra sentence; unset or `/bin/zsh`: not | T161a the add not called after the yes; T161b a link rewritten; T161c the account line shown though the line is there; T161d the old question kept (no answer, so no line); T161e the newline before the line dropped |
| T162 (new), an update | A Mac installed with no line in `~/.zshrc`: the update's question shows the Terminal line; a yes adds the line once, also over two recipes' questions; a no adds nothing; with the line there, no account line and the file as it was; programs-only and recipe updates both | T162a the line added before the yes; T162b the account line missing from the programs-only question; T162c added once per recipe (twice) |
| T85 | `remove` takes the line out of `~/.zshrc` and `~/.zprofile`, every other line as it was; a file left empty is deleted; the home folder equals its snapshot from before the install on the second yes | T85a as today, addressed to the new remover; T85b `~/.zshrc` not passed to the remover |
| T86 | a `~/.zshrc` that is a link stays a link, and the line is printed | (T86's own, addressed again) |
| T64 | `--check` leaves `~/.zshrc` as it was too | none |
| T65 | a second paste leaves `~/.zshrc` as it was | none |
| T133 | the new first sentence of `remove` | none |

## 7. Exit criteria

1. `tests/run.sh` ends with `test files failed: 0`, and every mutant above is seen red, then green without it.
2. `grep -rn 'zprofile' site/pages/` finds only the sentences of section 4 that name both files.
3. The words were read against `docs/conventions.md` section 2 by a reader of the most capable model.
4. **On the development Mac, on the owner's word, after the update that brings this:** the update's question showed
   the Terminal line; afterwards a new Terminal window and a new tab of a terminal built into another app both find
   `auster`; `~/.zprofile` is as it was.
5. **On a second Mac, if it is installed after this is released:** the install's account showed the line, and a new
   Terminal window finds `auster` with no line added by hand.
6. The design gate: the guide's pages change words only; they are built (`site/build <out> --preview`) and looked at.
7. This plan's header turns as-built; `SPEC.md`, Next, item 9, says where it was released.

## 8. Decisions for the owner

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
it takes the marked line out; `auster remove` does the same.

**Rollback.** `auster rollback`, straight after the update, puts the earlier programs back and leaves the line in
`~/.zshrc`. The earlier version's `remove` does not know that file, so a remove made with it leaves the line there:
a `PATH` entry for a folder that may no longer exist, which changes nothing a household would notice. Releases move
forward only (D3.9), so a fault is fixed in the next version, whose `remove` takes it out.

## 10. Not in this plan

- Files of other shells (`~/.bash_profile`, fish's own); a command that adds the line later; `ssh <mac>
  <command>` without a login (`~/.zshenv`, T1's other choice).
- Which terminal apps other than Terminal open login shells (not measured).
- The front door's own way of running Auster's commands, which may make this line matter less (`SPEC.md`).

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|

Key paths: `common/auster` (`AU_ZPROFILE_LINE`, `au_zprofile_has`, `au_zprofile_add`, `au_zprofile_remove`,
`au_remove`), `common/driver.sh` (`au_facts`, `au_step6_question`, `au_zprofile_question`, `au_update_question`,
`au_update_programs_question`, `au_update_yes`, `au_update_mac`), `tests/helpers.sh` (`make_home`),
`tests/t00-fixtures.sh`, `tests/t64-install-check.sh`, `tests/t65-update-second-paste.sh`, `tests/t85-remove.sh`,
`tests/t86-remove-refuses.sh`, `tests/t133-app-remove.sh`, `tests/mutants/T85a`, `site/pages/install.html`,
`remove.html`, `use.html`, `docs/conventions.md`, `docs/plans/v0.1.md`.
