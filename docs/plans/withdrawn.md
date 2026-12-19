# U8: withdrawn builds, in Auster's own words

> **🔧 As-built (2026-11-30):** built, on a branch of its own held until v0.1.0 is tagged (section 8: v0.1.1 carries
> it and nothing else). Commits: `880d57d` (the code: `au_wd_words`, `au_wd_reason` and the status, rollback and
> `au_newer_records` changes in `common/auster`; the judge, the question and the repair's words in `common/driver.sh`;
> the shared ask, the twelve `S_WD_*` sentences, `withdrawn_note` and its record in `common/auster-check`), `d95ef59`
> (T13, T21, T151 to T156, U8's clauses in T27, T35, T52, T79 and T95, and every mutant of section 6), `880d967` (the
> v0.1 plan's edits of section 5, the guide's sentence of section 4 on `site/pages/updates.html`, `SPEC.md`), then
> `87a92b7` (T79's first hung run watched for 30 s, as its later ones are: with the ask now on every run, T79c's
> mutant hung that run rather than failing it) and `6c42a8d` (T57a's address follows `AU_WD_REASONS`; the change it
> makes is the same). Measured at the build: `tests/run.sh` 185 test files, none failed (41 min);
> `tests/run.sh --mutants` over 13, 21, 27, 35, 52, 79, 95 and 151 to 156, 49 red, 0 not, and over the tests whose
> mutants address code U8 touched (5, 6, 18, 19, 20, 37, 57, 94, 107, 109, 117, 118), every one red. No marker of U8
> is left in the code; this plan's section 1 and exit criterion
> 1 still quote it as the code had it at `510fe75`. Measured: one `updates.sh --recipes` on a test install takes 0.17
> s on the development Mac (Mac Studio, M5 Max, 64 GB), the cost of the shared ask every four hours. Deviations:
> (1) In Terminal every command keeps the backticks the code gives commands (`` `auster stop` ``, `` `auster
> unhold` ``, `` `auster rollback --withdrawn-ok` ``, `` `auster remove` ``), as section 2 says; a flag alone
> (`--withdrawn-ok`) and the notifications carry none. (2) The question's two lines over 120 characters wrap so that the
> code stays with the words of its reason: `egress` before "by itself (egress).", `publisher` before "publisher
> (publisher).". (3) The check job takes RECIPE's line when it has at least fifteen fields, as `update_note` and
> `au_status_recipe` read the rule file's lines (D3.2 lets a later version add fields), not exactly fifteen. (4)
> `au_rollback_withdrawn` keeps `AU_WD_REASONS` alone (`AU_WD_BUILDS`, which nothing read any more, is gone), read
> through `au_wd_reason`, which `au_repair_end` shares for "(it may ask for --withdrawn-ok)". (5) Tests beyond section
> 6: T35's withdrawn clause quoted the old sentences and follows the new ones; T6's and T95's tables gain the record
> (`tests/records-helpers.sh`, reader `check.withdrawn`); `tests/job-helpers.sh` gains the stand-in rule file of T152
> and T156; T154 also reads the `ok` sentence of every alarming code, the entry's files failing so that nothing
> changes, and T155 the guide's sentence, so that a test reads every sentence (exit criterion 2); T79's bound for a run
> whose two asks hang is 16 s, not 12. T52's update half keeps order 2 in its release's order, after the build that
> corrects it, as its header said, since rollback knows a withdrawal only of a build in the recipe's order. **Found,
> and closed at the gate:** `auster rollback` marks, refuses or calls calm only a build in the recipe's order in
> `_update/registry` (registry.js reports the builds of the order alone, U6's reader), so a release that withdrew a
> build and dropped it from the order would leave it unmarked. Since a Mac's reader cannot be changed once it has
> shipped, the registry gate now fails such a release (`tools/check-registry.js`, T157 and its mutant T157a; the
> owner's word, 2026-11-30): a withdrawn build that an order named stays in its recipe's latest order, where the
> chooser skips it. It takes one of the order's 64 places for good. **US spelling** (the owner, 2026-11-30): the code
> and its words are `license`, merged from `main` before v0.1.0 freezes the code. Exit criterion 7, the words read
> against `docs/conventions.md` section 2 by the most capable model: done 2026-11-30, nothing changed (the repair's
> long sentence follows the form T109 and T118 already hold). **Merged into `main` 2026-12-02** (`da11446`), with
> v0.1.1's release commit (`a0bed7b`) after it; **released as v0.1.1 2026-12-02** (tag and `release` at `1057381`). Open: exit criterion 8 (UL7, the owner's). Verify against: `common/auster` (`au_wd_words`, `au_wd_reason`, `au_status_recipe`,
> `au_rollback_withdrawn`, `au_cmd_rollback`, `au_newer_records`), `common/driver.sh` (`au_update_judge`,
> `au_update_question`, `au_repair_ask`, `au_repair_end`), `common/auster-check` (`S_WD_*`, `withdrawn_read`,
> `withdrawn_write`, `withdrawn_clear`, `withdrawn_note`, step 6), `site/pages/updates.html`, `tests/t13-*.sh`,
> `tests/t21-*.sh`, `tests/t15[1-7]-*.sh`, `tools/check-registry.js`, `tests/mutants/T13a` to `T157a`.

> **Status: Triple-checked 2026-11-29 — build-ready-with-fixes, corrections folded (pass 1b).** Asked for by the
> owner: U8 is the one step of the v0.1 plan not built, and is to be built next and released as v0.1.1, the first
> real update. The v0.1 plan was checked on 2026-11-26 and `main` has moved a long way since, so U8 gets a short plan
> of its own, read against today's code. Code is cited by function name and `file:line` at `510fe75`. The review's
> corrections are folded into every section they touch; the section "Review corrections" says what changed.

What this plan settles: the words for every withdrawal reason, wherever Auster says them (section 2); the check
job's notification for a Mac whose served build is withdrawn (section 3); the repair's known limit for a build
withdrawn for `publisher` (section 4); the tests that finish T13, T21, T27 and T52, extend T79, and add T151 to T156
(section 6). What it does not change: format 1 of the registry and its `withdraw` record (A3, frozen), the list of
reason codes, and AD9: nothing Auster does from a distance stops a household's server.

## 1. What the code does today

Withdrawals are read and judged everywhere already; only their words, the notification and one known limit are
left. Read at `510fe75`:

- **The registry.** `common/registry-lib.js:122` lists the seven known codes (`AU_REG_REASONS`); `:200` marks a
  withdrawal `known` when its code is one of them; `:286` to `:289` keep the first `withdraw` of a build and pass over
  a second. Its report gives the code when it is known and `other` when it is not (`auRegReport`, `:429`), and so
  does section C's `line` record (`common/capability-lib.js:580`). **So a code not in the list never reaches bash:**
  everything downstream sees one of the seven, `other`, or `-`.
- **The rule file.** `updates.sh --recipes` gives each recipe a fifteen-field line whose sixth field is the
  withdrawal of the build served (`common/updates.sh:99` to `:111`). `_auu_recipe_line` accepts capability.js's
  line only when that field is `-`, `other` or one of `_AUU_REASONS` (`:181`, `:592`); otherwise the recipe is
  `unknown`. **The word `unknown` can still carry a code:** a `waiting` line with no build is made `unknown` with its
  withdrawal field kept (`:593` to `:604`). With the Mac `off`, `none`, `manual` or `unknown`, the word is `unknown`
  and the field `-`, so such a Mac is never told (D3.8).
- **`auster status`.** `au_status` (`common/auster:2335`) says the stopped line (`au_stopped_read`, `:2380` to
  `:2387`) before the recipes' lines (`au_status_updates`, `:2414`). `au_status_recipe` (`:2273`) says one sentence
  for the word `withdrawn` (`:2308`, `TODO(U8)`), the same for every code, and for any other word, `same` and
  `unknown` included, adds "The build it serves ... has been withdrawn." when the field is `other` or matches
  `^[a-z]{1,20}$` (`:2312`, `TODO(U8)`). A field out of form says nothing.
- **`auster rollback`.** `au_rollback_withdrawn` (`common/auster:1188`) reads `_update/registry` through
  `jobs/registry.js` and collects the **build ids** it withdraws; it matches the code (`:1200`) and then drops it.
  `au_cmd_rollback` (`:1247`) marks an entry ", withdrawn" (`:1284`), refuses it without the flag (`:1304`) and with
  `--withdrawn-ok` says "Build <n> has been withdrawn; Auster goes back to it because --withdrawn-ok says so."
  (`:1307`, `TODO(U8)`).
- **The update.** `au_update_judge` (`common/driver.sh:1188`) takes the withdrawal from section C's `line` as
  `AU_JWD` (`:1231`), unmatched, and compares it only with `-`; its `withdrawn` case says one sentence for every code
  (`:1259`, `TODO(U8)`), and the question adds "  Withdrawn   The build it serves now has been withdrawn." (`:1596`).
  The update never runs while `builds/stopped` exists (`au_refuse_stopped`, `common/auster:929`, called at
  `common/driver.sh:2090`).
- **The check job.** Its header says "U8 joins it to withdrawn builds (TODO(U8))" (`common/auster-check:9`), and so
  does step 1 (`:486`). It notifies nothing about a withdrawal. It asks `updates.sh --recipes` only inside
  `update_note` (`:400`), when an update notification is already due. Each part runs as a child inheriting the job's
  whole environment (`part`, `:179`). Its record `_update/engine` is exactly seven lines (header `:87` to `:97`,
  `state_read` `:428`), and `auster status` reads the same seven lines (`au_probe_read`, `common/auster:2157`).
  `au_newer_records` (`common/auster:423`) lists `_update/engine`, so a new format of that record would make every
  older version refuse to write on that Mac (T95).
- **The repair.** In the update's loop (`common/driver.sh:2107` to `:2125`), a recipe with a changed or missing file
  of the build in use asks `au_repair_ask` (`:1372`) first; when that fails the recipe is passed over with
  `continue`, before any question, a move to another build included, and the run ends in `au_repair_end`
  (`:1488`). `au_publisher_ask` (`:736`) tells a 404 apart (`AU_PUB_WHY=gone`), but `au_repair_end` then says
  "Pasting the installer line again fetches it again." (`:1492`) whatever stopped the repair (section 4).
- **The tests.** T13 and T21 have no test file. T21's fixture `tests/fixtures/registry/reasons.tsv` is read by no
  test. T27 checks that rollback prints nothing of the registry's own by `grep -q security` on its output
  (`tests/t27-rollback.sh:72`), which the conventions' rule for record codes (below) now contradicts. T44 already
  covers the judgement (serving a withdrawn first gives the second `waiting`; with everything else ruled out,
  `withdrawn`), so U8 adds words, not judgements.

## 2. The words

Under `docs/conventions.md` section 2: fixed sentences written in the code; what happened, then the way on; plain
words. **A record code appears only in parentheses directly after the words of its reason, and ends its sentence;**
the way on starts a new sentence. **The code in a sentence is a literal in that sentence**, never the value read: one
function picks the whole text by the code, and a value that is not one of the seven codes gets the text of `other`,
which names no code. So nothing read from a record is ever printed, and a code a newer Auster knows shows as
"withdrawn" here. No sentence says that the server keeps serving while `builds/stopped` exists.

**What each code means.** A3 lists the codes and defines none. This plan defines them by their words, and the
owner confirms (decision W1):

| Code | Meaning, as the words say it | Calm |
|---|---|---|
| `security` | a security problem was found in it (the engine or the model) | no |
| `egress` | it was found to connect to the internet by itself | no |
| `quality` | it was found to give poor or wrong answers | no |
| `license` | its license no longer lets Auster offer it | no |
| `publisher` | a file it is made from is no longer offered by its publisher | no |
| `superseded` | it has been replaced by a newer build | yes |
| `corrected` | it has been replaced by the same files with corrected figures (A3, "Correcting a build") | yes |
| any other | withdrawn, and nothing more | no |

The five alarming codes and `other` are the six that notify and that rollback refuses without the flag; the two calm
codes do neither (decision W2).

**The way on.** In Terminal `auster stop` has one form, `` `auster stop` stops the server meanwhile, and `auster
start` starts it again. ``, said for `security` and `egress` only, and only when no build is waiting, since the update
refuses while `builds/stopped` exists (decision W3); beside a build waiting the way on is the update. While the
server is stopped, the way on is `auster start`. `auster rollback` is named in none of these sentences, since whether
it would work depends on kept/ (section 4 gives the one place it is named).

**One function.** `au_wd_words PLACE CODE [BUILD [NAME]]` in `common/auster`, which the driver sources
(`common/driver.sh:105`). It maps CODE to itself when it is one of the seven and to `other` otherwise, then prints the
text of the tables below for PLACE and that code. PLACE is one of `status`, `waiting` and `passed`, each with a
`-stopped` form that `au_status_recipe` chooses when `AU_STOPPED` (read by `au_status`, `common/auster:2380`) is not
`no`; `mark`, `refuse`, `ok` and `back` (rollback); `update` and `question`. For a PLACE it does not know, `same`
among them, and for a cell the tables leave empty (`refuse` and `ok` for a calm code, `back` for any other), it prints
nothing and returns 1. `<name>` is "The recipe <label>" or "This Mac's recipe", as `au_status_recipe` and
`au_update_judge` already choose it; `<b>` is a build id that has matched its pattern, and "`, <b>,`" is left out
when it did not, as today. In Terminal the commands keep the backticks the code gives them; the tables leave them out
so that they read. The check job sources nothing, so its sentences are constants of its own (section 3).

### 2.1 `auster status`, the word `withdrawn` (place `status`)

The build served is withdrawn and no other build is offered for this Mac. Replaces `common/auster:2309`. `<reasons>`
is the reasons the other builds are ruled out, in words, from the map `au_status_recipe` already uses for
`passed-over` (`does not fit`, `no room`, `held`, `failed here`, `withdrawn` and the rest), comma-separated, handed to
`au_wd_words` in `AU_WD_WHY`; with none, " (<reasons>)" is left out. When `held` is among them, `au_status_recipe`
then says `A build held on this Mac is not offered: auster unhold lets it back.` (the word `withdrawn` only;
`passed-over`'s line is unchanged)

| Code | The server running | The server stopped (`status-stopped`) |
|---|---|---|
| `security` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because a security problem was found in it (security). It keeps serving: auster stop stops the server meanwhile, and auster start starts it again.` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because a security problem was found in it (security). The server is stopped (above).` |
| `egress` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving: auster stop stops the server meanwhile, and auster start starts it again.` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because it was found to connect to the internet by itself (egress). The server is stopped (above).` |
| `quality` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving, and auster status says when another build is offered.` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because it was found to give poor or wrong answers (quality). The server is stopped (above).` |
| `license` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving, and auster status says when another build is offered.` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because its license no longer lets Auster offer it (license). The server is stopped (above).` |
| `publisher` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving, and auster status says when another build is offered.` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). The server is stopped (above).` |
| other | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn. It keeps serving, and auster status says when another build is offered.` | `<name>: withdrawn, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been withdrawn. The server is stopped (above).` |
| `superseded` | `<name>: replaced, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been replaced by a newer build (superseded). It keeps serving, and nothing needs doing.` | `<name>: replaced, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been replaced by a newer build (superseded). The server is stopped (above).` |
| `corrected` | `<name>: replaced, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been replaced by the same files with corrected figures (corrected). It keeps serving, and nothing needs doing.` | `<name>: replaced, and no other build is offered for this Mac now (<reasons>). The build it serves, <b>, has been replaced by the same files with corrected figures (corrected). The server is stopped (above).` |

### 2.2 `auster status`, beside a build waiting (place `waiting`)

The word is `waiting` and the build served is withdrawn; this line follows the waiting lines, whose last already says
that nothing changes until `auster update` asks. Replaces the line at `common/auster:2313` for this word.

| Code | The server running | The server stopped (`waiting-stopped`) |
|---|---|---|
| `security` | `The build it serves now, <b>, has been withdrawn because a security problem was found in it (security). It keeps serving until the update above is made.` | `The build it serves now, <b>, has been withdrawn because a security problem was found in it (security). The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |
| `egress` | `The build it serves now, <b>, has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving until the update above is made.` | `The build it serves now, <b>, has been withdrawn because it was found to connect to the internet by itself (egress). The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |
| `quality` | `The build it serves now, <b>, has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving until the update above is made.` | `The build it serves now, <b>, has been withdrawn because it was found to give poor or wrong answers (quality). The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |
| `license` | `The build it serves now, <b>, has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving until the update above is made.` | `The build it serves now, <b>, has been withdrawn because its license no longer lets Auster offer it (license). The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |
| `publisher` | `The build it serves now, <b>, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving until the update above is made.` | `The build it serves now, <b>, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |
| other | `The build it serves now, <b>, has been withdrawn. It keeps serving until the update above is made.` | `The build it serves now, <b>, has been withdrawn. The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |
| `superseded` | `The build it serves now, <b>, has been replaced by a newer build (superseded). Nothing needs doing before the update above.` | `The build it serves now, <b>, has been replaced by a newer build (superseded). The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |
| `corrected` | `The build it serves now, <b>, has been replaced by the same files with corrected figures (corrected). Nothing needs doing before the update above.` | `The build it serves now, <b>, has been replaced by the same files with corrected figures (corrected). The server is stopped (above). auster start starts it, and auster update then moves it to the build above.` |

### 2.3 `auster status`, beside a recipe passed over (place `passed`)

The word is `passed-over` (section C passes the recipe over, for room for instance) and the build served is
withdrawn; this line follows "passed over (...). No update is offered for it." **The withdrawal line is said only
beside the words `waiting` and `passed-over`,** and only when the field is `other` or matches `^[a-z]{1,20}$` and is
not `-`. Beside `same`, `unknown` (which can carry a code, section 1) or a word out of form, nothing is said: the rule
file did not judge that the recipe moves, and `same` cannot serve a withdrawn build.

| Code | The server running | The server stopped (`passed-stopped`) |
|---|---|---|
| `security` | `The build it serves, <b>, has been withdrawn because a security problem was found in it (security). It keeps serving: auster stop stops the server meanwhile, and auster start starts it again.` | `The build it serves, <b>, has been withdrawn because a security problem was found in it (security). The server is stopped (above).` |
| `egress` | `The build it serves, <b>, has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving: auster stop stops the server meanwhile, and auster start starts it again.` | `The build it serves, <b>, has been withdrawn because it was found to connect to the internet by itself (egress). The server is stopped (above).` |
| `quality` | `The build it serves, <b>, has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving.` | `The build it serves, <b>, has been withdrawn because it was found to give poor or wrong answers (quality). The server is stopped (above).` |
| `license` | `The build it serves, <b>, has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving.` | `The build it serves, <b>, has been withdrawn because its license no longer lets Auster offer it (license). The server is stopped (above).` |
| `publisher` | `The build it serves, <b>, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving.` | `The build it serves, <b>, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). The server is stopped (above).` |
| other | `The build it serves, <b>, has been withdrawn. It keeps serving.` | `The build it serves, <b>, has been withdrawn. The server is stopped (above).` |
| `superseded` | `The build it serves, <b>, has been replaced by a newer build (superseded). It keeps serving, and nothing needs doing.` | `The build it serves, <b>, has been replaced by a newer build (superseded). The server is stopped (above).` |
| `corrected` | `The build it serves, <b>, has been replaced by the same files with corrected figures (corrected). It keeps serving, and nothing needs doing.` | `The build it serves, <b>, has been replaced by the same files with corrected figures (corrected). The server is stopped (above).` |

### 2.4 `auster rollback` (places `mark`, `refuse`, `ok`, `back`)

`au_rollback_withdrawn` keeps each build's code beside its id in `AU_WD_REASONS`, as ` <build>:<code> ` pairs (bash
3.2 has no associative arrays). It reads `jobs/registry.js`'s `build` lines, whose fields are `AU_F[0]` the kind
`build`, `AU_F[1]` the position in the order, `AU_F[2]` the verdict, `AU_F[3]` the withdrawal (one of the seven,
`other`, or `-`) and `AU_F[4]` the build id; only a field 3 other than `-` that matches `^[a-z]{1,20}$` and a field 4
that matches a build id are kept. The mark follows an entry in the list (`common/auster:1284`) and is always the last
of its marks, so the code ends the line; `au_wd_words mark` prints the cell without its leading `, `, which
`au_cmd_rollback` adds. **A rollback to a `superseded` or `corrected` build needs no flag** and says
the calm words (decision W2): A3 withdraws a replaced build with `superseded`, so an ordinary update leaves one in
kept/. The flag stays for the five alarming codes and `other`. The refusal replaces `:1304`, the sentence with the
flag `:1307`; a calm build gone back to says its `back` sentence, with or without the flag.

| Code | Mark | Refused without `--withdrawn-ok` | With `--withdrawn-ok` | Going back, no flag needed |
|---|---|---|---|---|
| `security` | `, withdrawn: a security problem was found in it (security)` | `Build <n> has been withdrawn because a security problem was found in it (security). Auster goes back to it only when told so: auster rollback --withdrawn-ok. Nothing was changed.` | `Build <n> has been withdrawn because a security problem was found in it (security). Auster goes back to it because --withdrawn-ok says so.` | |
| `egress` | `, withdrawn: it connects to the internet by itself (egress)` | `Build <n> has been withdrawn because it was found to connect to the internet by itself (egress). Auster goes back to it only when told so: auster rollback --withdrawn-ok. Nothing was changed.` | `Build <n> has been withdrawn because it was found to connect to the internet by itself (egress). Auster goes back to it because --withdrawn-ok says so.` | |
| `quality` | `, withdrawn: it gives poor or wrong answers (quality)` | `Build <n> has been withdrawn because it was found to give poor or wrong answers (quality). Auster goes back to it only when told so: auster rollback --withdrawn-ok. Nothing was changed.` | `Build <n> has been withdrawn because it was found to give poor or wrong answers (quality). Auster goes back to it because --withdrawn-ok says so.` | |
| `license` | `, withdrawn: its license no longer lets Auster offer it (license)` | `Build <n> has been withdrawn because its license no longer lets Auster offer it (license). Auster goes back to it only when told so: auster rollback --withdrawn-ok. Nothing was changed.` | `Build <n> has been withdrawn because its license no longer lets Auster offer it (license). Auster goes back to it because --withdrawn-ok says so.` | |
| `publisher` | `, withdrawn: a file it is made from is no longer offered by its publisher (publisher)` | `Build <n> has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). Auster goes back to it only when told so: auster rollback --withdrawn-ok. Nothing was changed.` | `Build <n> has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). Auster goes back to it because --withdrawn-ok says so.` | |
| other | `, withdrawn` | `Build <n> has been withdrawn, so Auster goes back to it only when told so: auster rollback --withdrawn-ok. Nothing was changed.` (as today) | `Build <n> has been withdrawn; Auster goes back to it because --withdrawn-ok says so.` (as today) | |
| `superseded` | `, replaced by a newer build (superseded)` | | | `Build <n> has been replaced by a newer build (superseded). Going back to it needs no --withdrawn-ok.` |
| `corrected` | `, replaced by the same files with corrected figures (corrected)` | | | `Build <n> has been replaced by the same files with corrected figures (corrected). Going back to it needs no --withdrawn-ok.` |

A withdrawn build's files may be gone from the Mac too; rollback hashes them again (`au_desc_files`) and refuses as it
does today, so these sentences promise nothing about the files.

### 2.5 The update (places `update`, `question`)

`AU_JWD` gets its words through `au_wd_words`, which maps any value not among the seven to `other`; the judge's
`withdrawn` case replaces `common/driver.sh:1260` and the question's line replaces `:1596`. There are no stopped forms:
the update refuses while `builds/stopped` exists. A question line longer than 120 characters wraps at a word under the
column, as the question's other lines do.

| Code | `au_update_judge`, the word `withdrawn` | The question's line, beside a change |
|---|---|---|
| `security` | `<name>: the build it serves, <b>, has been withdrawn because a security problem was found in it (security). No other build is offered for this Mac; it keeps serving: auster stop stops the server meanwhile, and auster start starts it again.` | `  Withdrawn   The build it serves now has been withdrawn because a security problem was found in it (security).` |
| `egress` | `<name>: the build it serves, <b>, has been withdrawn because it was found to connect to the internet by itself (egress). No other build is offered for this Mac; it keeps serving: auster stop stops the server meanwhile, and auster start starts it again.` | `  Withdrawn   The build it serves now has been withdrawn because it was found to connect to the internet by itself (egress).` |
| `quality` | `<name>: the build it serves, <b>, has been withdrawn because it was found to give poor or wrong answers (quality). No other build is offered for this Mac; it keeps serving.` | `  Withdrawn   The build it serves now has been withdrawn because it was found to give poor or wrong answers (quality).` |
| `license` | `<name>: the build it serves, <b>, has been withdrawn because its license no longer lets Auster offer it (license). No other build is offered for this Mac; it keeps serving.` | `  Withdrawn   The build it serves now has been withdrawn because its license no longer lets Auster offer it (license).` |
| `publisher` | `<name>: the build it serves, <b>, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). No other build is offered for this Mac; it keeps serving.` | `  Withdrawn   The build it serves now has been withdrawn because a file it is made from is no longer offered by its publisher (publisher).` |
| other | `<name>: the build it serves, <b>, has been withdrawn, and no other build is offered for this Mac; it keeps serving.` (as today) | `  Withdrawn   The build it serves now has been withdrawn.` (as today) |
| `superseded` | `<name>: the build it serves, <b>, has been replaced by a newer build (superseded). No other build is offered for this Mac; it keeps serving, and nothing needs doing.` | `  Replaced    The build it serves now has been replaced by a newer build (superseded).` |
| `corrected` | `<name>: the build it serves, <b>, has been replaced by the same files with corrected figures (corrected). No other build is offered for this Mac; it keeps serving, and nothing needs doing.` | `  Replaced    The build it serves now has been replaced by the same files with corrected figures (corrected).` |

## 3. The check job's notification

B5 step 6 and D3.8: a Mac serving a withdrawn build is told at the next check, in fixed words, and keeps serving.

**When the rule file is asked.** At step 6 of every run, after the exit for a newer `_update/engine`
(`common/auster-check:542` to `:545`, where the run already notifies nothing), not while `builds/updating` names a
live run, and only when `_update/updates.sh` is a regular file: the job asks `updates.sh --recipes` once, with the
update check's limit (60 s) and its own watchdog, on every run (T79), and copies the answer to `$WORK/recipes`.
`update_note` reads `$WORK/recipes` instead of asking again; when the ask failed, it names no recipe, as it does today
when its own ask fails (T20, T35, T37 unchanged). The job asks on every run, not only after a check that fetched,
because the build served changes without a fetch (an update, `auster rollback`) while `_update/registry` stays. The
cost is one `updates.sh --recipes` (capability.js, registry.js and the disk holdings) every four hours, measured at
the build and recorded in the as-built header.

**When it is judged.** `withdrawn_note` runs only when `SERVING=1`: `SV_BUILD` is otherwise unset, and under the
job's `set -u` the run would abort before `_update/engine` is written, or it holds the build line of a descriptor
that `read_serving` refused at a later line (`common/auster-check:220`). While `builds/stopped` exists it notifies
nothing and leaves the record as it is; the count resumes once the stop is gone. It reads the recipe line whose id is
`RECIPE`, the recipe the probe already chose (one recipe on a Mac, BD14; a second recipe's withdrawal is told only by
`auster status`), with fifteen fields, its served build (field 5) equal to `SV_BUILD`, and its word one of `same`,
`waiting`, `withdrawn` and `passed-over`. Anything else changes nothing: no notification, and the record is left as
it is. So a rule file that has not judged (the Mac `off` or `manual`, a registry not of the offered version, the
word `unknown` even with a code) never clears what was told.

**What it does with the withdrawal field** (field 6):

- `-`, `superseded` or `corrected`: the record is deleted if it is there (unless it is of a newer format), and nothing
  is notified.
- any other value matching `^[a-z]{1,20}$` (each of the five alarming codes and `other`, or a code a newer rule file
  knows): **at most two notifications for one withdrawn build**, as an update has at most two for one version
  (decision N1). The first at the first run that sees it; the second at the next run whose update check fetched
  (`FETCHED=1`, a day later, D3.4), so that a notification lost because nobody was logged in is given once more;
  never a third. A different withdrawn build starts again at the first. The record is written **before** the
  notification, as `noted` is (U7), so a notification that is lost still counts.
- anything else: nothing changes.

**The record: `_update/withdrawn`,** a new record of D3.1, one line, the shape of `_update/noted`
(`common/updates.sh:58`):

```
auster-record 1<TAB><build id><TAB><1 or 2>
```

Written only by the check job's `withdrawn_write`, which copies all of `_auu_put`'s rules (`common/updates.sh:350`):
a folder in the record's place refuses the write, and then nothing is notified; otherwise the line and a newline go
into `_update/.withdrawn.new.<pid>` beside it, a link in the record's place is removed, never followed, and the new
file is renamed into place. Read only by the check job's `withdrawn_read`, which applies
`_auu_read`'s rules (`common/updates.sh:199`) copied, since the jobs source nothing and T18 keeps a broken rule file
from reaching the check job:

- **absent:** told nothing (build `-`, count 0);
- **damaged,** which counts as absent: a link, a folder, or anything else not a regular file; over 4,096 bytes; a
  second line; a first field other than `auster-record 1` that is not a newer format's (`auster-record 0` is
  damaged); three fields not exactly; a build that does not match `^b[a-z2-7]{12}$`; a count other than `1` or `2`.
  The worst a damaged file does is one more notification; a folder in its place gives none, since its write is
  refused and the notification follows only a write (T156);
- **newer** (`auster-record` and a number above 1, in `state_read`'s form): left byte for byte, never deleted or
  rewritten, and no withdrawal is notified while it is there. The rest of the run goes on.

`au_newer_records` (`common/auster:423`) gains it, so a later format makes this version refuse as T95 says.

**Why a record of its own, not an eighth line of `_update/engine`** (decision N4). `_update/engine` is read as exactly
seven lines by two readers, and `au_newer_records` lists it. An eighth line would need format 2, and then every older
version that meets the record refuses to write on that Mac, a v0.1.0 installed by tag included (B2); without format
2, an older reader takes the eight lines as absent and writes seven again, losing what was told. A new file is
ignored by every older version, and `au_rollback_programs` (`common/auster:1225`) need not delete it: the programs it
puts back never read it, and the ones that return read it again.

**The words** (D3.5: fixed sentences; no address, no `.local` name, no device name, no key, no path, no build id; no
value at all goes into them, so none is matched). The form with a build waiting is used when the line's word is
`waiting`. At about 190 characters, the longest run past what a macOS banner shows, as `S_OPEN` already does; UL7
looks at how they show.

| Code | No other build offered (`S_WD_<CODE>`) | A build waiting (`S_WD_<CODE>_WAITING`) |
|---|---|---|
| `security` | `The build Auster serves on this Mac has been withdrawn because a security problem was found in it (security). It keeps serving; auster stop stops the server, and auster status says more.` | `The build Auster serves on this Mac has been withdrawn because a security problem was found in it (security). It keeps serving until auster update moves it to another build.` |
| `egress` | `The build Auster serves on this Mac has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving; auster stop stops the server, and auster status says more.` | `The build Auster serves on this Mac has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving until auster update moves it to another build.` |
| `quality` | `The build Auster serves on this Mac has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving, and auster status says more.` | `The build Auster serves on this Mac has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving until auster update moves it to another build.` |
| `license` | `The build Auster serves on this Mac has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving, and auster status says more.` | `The build Auster serves on this Mac has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving until auster update moves it to another build.` |
| `publisher` | `The build Auster serves on this Mac has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving, and auster status says more.` | `The build Auster serves on this Mac has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving until auster update moves it to another build.` |
| other | `The build Auster serves on this Mac has been withdrawn. It keeps serving, and auster status says more.` | `The build Auster serves on this Mac has been withdrawn. It keeps serving until auster update moves it to another build.` |

**With an update notification in the same run.** A build is withdrawn only by a release whose version rises (D3.8),
so the check that fetches a withdrawal usually finds a new version too. Both are sent, the update's first, as
`update_note` runs now (decision N2). The second of each comes a day later, at the next check that fetches.

**After `auster rollback --withdrawn-ok`** onto a build withdrawn for an alarming code or `other`, the next run sees a
build the record does not name and notifies, at most twice, although the person has just read the reason. Rollback
writes nothing in `_update/`; the reminder is accepted as honest (decision N3).

**Macs still on v0.1.0** have no such notification: the check job that sends it is one of Auster's programs, put in
place by the update (B3 step 6). Until they update they are told "Auster v0.1.1 is out" by the update notification
and see the generic sentence in `auster status`. A Mac whose repair is passed over keeps its old programs (section
4), and so stays without it.

## 4. The repair's known limit

**The problem, from the code.** An update repairs a changed or missing file of the build in use before anything
restarts it (D3.6, BD18): step 6's restart, which checks Auster's new programs on the build already serving, and the
restart of the serving engine after a candidate's failed side-by-side test would otherwise meet files that fail the
engine job's check (it refuses to start, `engine-hash`, and step 6 would blame the programs), or a model that is not
the build's (the engine job never hashes the model). So in the update's loop (`common/driver.sh:2107` to `:2125`) a
repair that cannot be asked passes the recipe over with `continue`, **before the question for a move to another
build is reached**, and `au_repair_end` (`:1488`) changes no program, restarts nothing and writes no stamp; exit 3.
`au_repair_ask` (`:1372`) asks the publisher for a changed model (`:1394` to `:1400`) or archive (`:1401` to
`:1407`); a 404 is `AU_PUB_WHY=gone` (`au_publisher_ask`, `:736`).

**The limit begins when a publisher stops offering a file of the build in use, which the owner does not control; the
build is then withdrawn (for `publisher`, as a rule) at the next release, since** the release gate fails while a
build not withdrawn names a file whose `HEAD` fails (D3.9). From the publisher's pull onwards, on a Mac whose copy of
that file has changed or is missing, every paste ends 3, and once the build is withdrawn the move the registry offers
is never asked. The realistic way there is a Mac restored from Time Machine: `store/` and `engines/` are left out of
backups (`docs/plans/backup.md`, `docs/conventions.md` section 1), so every file of the build in use is missing, the
engine job refuses to start, and the server is already down. kept/'s builds have no files either, so `auster
rollback` hashes each and refuses. What is left is `auster remove`, whose second yes deletes the data root, `keys/`
with it, and a fresh install, after which every device pairs again (it needed a new key before the front door). Meanwhile:

- **The words are wrong.** `au_repair_end` says "Pasting the installer line again fetches it again." (`:1492`) after
  a 404, a way on that cannot work (conventions section 2: name a way only when it would work). And `au_repair_ask`'s
  `keep` (`:1380`) says the recipe keeps serving, which is false after a restore.
- **The programs never change** while the repair is passed over, so such a Mac never gets v0.1.1's words or its
  notification.

**The options.**

| | What | What a failed test or a failed server check then restarts on | Risk |
|---|---|---|---|
| O1 | **Keep the limit.** Correct the words after a publisher refuses, and say the limit in the guide | Nothing changes: no restart is made | None to a running server. The household of a restored Mac whose build's file was pulled re-pairs its devices |
| O2 | Skip the repair when a publisher refuses, and move as today | Step 6 restarts the build in use on its broken files: `engine-hash`, exit 4 blaming the programs, and every later paste fails at `jobs/previous/`. A failed side-by-side test restarts the serving engine on them: down, or, with a model changed at the same size, a server that passes its check while serving a model that is not the build's | The very failures BD18 was settled to prevent. Rejected |
| O3 | Treat a build in use that cannot be made whole as nothing serving: the move runs as a first install of its build does (`paused` held for the whole run, the programs put in place without their own restart and checked by the switch's server check, the test in turn, no undo onto the old build) | Nothing, by Auster: after a failed test the engine stays stopped; after a failed server check there is no build to go back to, exit 4 naming `auster status`, and `jobs/previous/` lets `auster rollback` put the old programs back, which then start the new build. launchd's own restarts (a login, a restart of the Mac) still meet the broken build, as they do today | A second exception to BD18 and a run with no fallback. It stops an engine that may still be answering from a model it mapped before the file changed |
| O4 | O3, only when the server is already down: the engine job's last start is `engine-hash` (`builds/<recipe>/start`), so stopping it loses nothing | As O3 | As O3 but never takes down an answering server. Still a new switch path, with its own question, words and tests (in the order of T117 and T118) |

**Recommended: O1 for v0.1.1, and say so plainly in the guide.** The limit needs two things at once: a publisher that
has pulled a file of the very build in use, and that file changed or missing on the Mac. O4 is the shape worth
building if it ever matters; it is a plan of its own, not part of the first real update, whose job is to change as
little as can be checked. The owner reconsiders it as soon as the release gate's publisher check fails for a build
that Macs may serve, or a publisher is known to have pulled a file (decision R1).

**What O1 changes.**

- `au_repair_ask`'s `keep` (`common/driver.sh:1380`) becomes `<name> stays on build <b>, and nothing was fetched.`,
  true whether the server is up or not. No test at `510fe75` quotes the old sentence (checked by grep of T117 and
  T118); T155 reads the new one.
- `au_repair_ask` sets `AU_RP_GONE=1` when `au_publisher_ask` fails with `AU_PUB_WHY` `gone`, `size` or `sha` (the
  publisher no longer offers the file as the registry names it) for the model or the archive; not for `unreached`,
  `none` or another code, after which a paste may well work.
- `au_repair_end` then says, in place of "Pasting the installer line again fetches it again.", and without repeating
  what `AU_RP_SAY` already said (that the publisher no longer offers the file):

| Case | Sentence |
|---|---|
| kept/ holds an entry | `Pasting the installer line again will not fetch it either. auster rollback goes back to what it served before, with no download, if that build's files are still whole on this Mac, and the next paste moves on from there; otherwise auster remove, answering yes to both its questions, then the installer line from the guide, installs the build offered now from the start, and every device then pairs again.` |
| kept/ holds an entry withdrawn for one of the five alarming codes or `other` | the same, with `(it may ask for --withdrawn-ok)` after `with no download`; decided by `au_rollback_withdrawn`, from the same `_update/registry` rollback itself reads |
| kept/ holds an entry, and `jobs/previous/` is there | the same, with `(run it twice: the first time puts Auster's previous programs back)` after `with no download`, as today, and after the flag's parenthesis when both apply |
| kept/ is empty | `Pasting the installer line again will not fetch it either. auster remove, answering yes to both its questions, then the installer line from the guide, installs the build offered now from the start, and every device then pairs again.` |
| any of these, when the judge had a move waiting (`AU_J` `change`, `AU_JK` `build`) | first: `So the update cannot move it to build <p> either: the build it serves is made whole before anything restarts it.` |

With no stamp (an install that never finished) the words stay as they are. The guide's page on updates,
`site/pages/updates.html`, gains at U8's build: "When the publisher of a build no longer offers one of its files, and
that file is missing or changed on a Mac (a Mac restored from Time Machine has none of its model files), an update
cannot repair it or move past it. `auster rollback` goes back to an earlier build whose files are whole; otherwise
`auster remove`, answering yes to both its questions, and a fresh install, after which every device pairs again."
Once v0.1.1 is released the same page holds the table of codes and their meanings (section 2). The v0.1 plan's D3.6
"A known limit" paragraph is rewritten to point here.

## 5. What changes, by file

| File | Change |
|---|---|
| `common/auster` | `au_wd_words` (section 2); `au_status_recipe` chooses the `-stopped` places from `AU_STOPPED`, hands the reasons in words to `au_wd_words` in `AU_WD_WHY`, says the `held` sentence, and says the withdrawal line only beside `waiting` and `passed-over` when the field is `other` or matches `^[a-z]{1,20}$` and is not `-` (nothing beside `same`, `unknown` or a word out of form); `au_rollback_withdrawn` keeps `AU_WD_REASONS`; `au_cmd_rollback` uses `mark`, `refuse`, `ok`, `back`, and needs no flag for a calm code; `au_newer_records` lists `_update/withdrawn`; the header's "Still to come" line goes |
| `common/driver.sh` | `au_update_judge`'s `withdrawn` case and `au_update_question`'s line use `au_wd_words` (`update`, `question`); `au_repair_ask`'s `keep` and `AU_RP_GONE`; `au_repair_end` says section 4's sentences |
| `common/auster-check` | the twelve `S_WD_*` sentences; `withdrawn_read`, `withdrawn_write`, `withdrawn_clear` for the record; the one ask of `--recipes`, copied to `$WORK/recipes` and read by `update_note`; `withdrawn_note` (section 3), called at step 6 after `update_note`, only when `SERVING=1`; the header's record forms and notification rules, and both `TODO(U8)` lines |
| `tests/` | section 6 |
| `site/pages/updates.html` | at U8's build, the guide's sentence of section 4; at the release, the table of codes. Not touched by this plan |
| `docs/plans/v0.1.md` | as-built header; the "Left by" rows marked U8 struck; D3.1's table gains `_update/withdrawn`; B5 step 6 and D3.5 say "at most two for one withdrawn build" if N1 is accepted, and nothing while stopped; D3.6's known limit and its rollback of a withdrawn build (no flag for the calm codes); D3.8: calm words are shown when no other build is offered too, and the words are in section 2 here; D11's deferred "a household's own switch to stop on a withdrawal" (`v0.1.md:2275`): `auster stop` is that switch, named by the words |
| `CHANGELOG.md` | `## v0.1.1`, at the release |

No change to `registry.tsv` (but its version line at the release), `common/registry-lib.js`,
`common/capability-lib.js`, `common/updates.sh`, the engine job or any record but the new one.

## 6. Tests

Run by `tests/run.sh` under bash 3.2 with the bare PATH (T98). Each mutant is a `sed` script in
`tests/mutants/T<n><letter>` whose first line names the file it changes (`# file: ...`), applied to a copy, and must
turn its test red for the reason given, and back to green without it. Mutants of code this plan adds name its planned
function and lines (given after the mutants); the builder corrects an address to the code as built, never the change
it makes. No mutant calls `launchctl`. In T152 and T156, `b1` and `b2` stand for the fixture's build ids.

| Test | What it checks | Mutants |
|---|---|---|
| T13 (built here) | A build withdrawn while the server runs, by a release whose registry is the earlier one plus exactly one `withdraw` line (`security`), fetched by the real `updates.sh --refresh` from the stub host: the next check notifies `S_WD_SECURITY_WAITING` or `S_WD_SECURITY` as the registry offers; `auster status` says section 2.1's or 2.2's sentence; the build's own registry line and `serving` are byte for byte as before; the stub engine answers `/health` after the check; `builds/stopped` is never made; the stub `launchctl`'s log gains no `bootout` and no `kickstart` | T13a (the check job writes `builds/stopped` on a withdrawal), T13b (the withdrawal never judged). The v0.1 plan's (b) "read withdrawals only at start" and (c) "a flag on the build line" guard designs the code does not have; T13's byte-for-byte and next-check clauses hold them |
| T21 (built here) | With `tests/fixtures/registry/reasons.tsv`: registry.js gives order 1 the verdict `withdrawn` and the withdrawal `other` for `stolen`, passes over the `Security` and escape-sequence lines, and order 2 is chosen; `tools/check-registry` fails the file and names both lines; serving order 1, `auster status` says section 2.2's `other` sentence, the update's question says the `other` line, and the check job notifies `S_WD_OTHER_WAITING`; `stolen` appears in none of their output, nor in the stub notifier's log. With a build withdrawn `superseded`, and one `corrected`, each typed into the test as T52 types its registries (`extend` with `rec withdraw`): no notification and no record over three runs that fetch. Rollback's half is T27's | T21a (registry.js prints the reason as it came), T21b (capability.js's line gives it as it came, so the rule file refuses the line and the recipe reads `unknown`), T21c (a withdrawal of an unknown reason passed over), T21d (notify on `superseded`) |
| T27 (finished) | The withdrawn clause in Auster's own words: an entry withdrawn `security` is marked `, withdrawn: a security problem was found in it (security)`, refused with section 2.4's sentence, and gone back to with `--withdrawn-ok` saying its sentence; the line `grep -q security` (`tests/t27-rollback.sh:72`) is replaced by an entry withdrawn `stolen`: marked ", withdrawn", the `other` sentences, and `stolen` nowhere in the output; an entry withdrawn `superseded` is marked with its calm words and gone back to without the flag, saying its `back` sentence (exit 0) | T27a to T27c as today; T27d (the code taken from the verdict field), T27e (the words of the reason not chosen with the flag) |
| T52 (finished) | The calm words: T52's update half shows `  Replaced    The build it serves now has been replaced by the same files with corrected figures (corrected).` in the question, and `auster status` before the yes says section 2.2's `corrected` sentence; after the switch, `auster rollback` back to order 2, withdrawn `corrected`, needs no flag and says its `back` sentence; the registry half's `superseded` registry gives section 2.2's `superseded` sentence | T52a, T52b as today; T52c (`corrected` said as an unknown reason: the question's line reads `Withdrawn`, and rollback's `back` sentence is empty) |
| T79 (extended) | The shared ask of `--recipes` has the update check's limit on every run: on a run whose update check fetched nothing, a `--recipes` that hangs is left behind at the limit (the log says `recipes: still running after 3 s, so it is left behind`), and the run still writes `_update/engine` and exits 0 | T79c (as today; it now addresses the shared ask), T79d (the shared ask only after a check that fetched) |
| T151 | `auster status` for every code under each of the words `withdrawn`, `waiting` and `passed-over`, from a stand-in rule file whose `--recipes` prints the line (as T20's does), with the server running and with `builds/stopped` there: each of section 2.1 to 2.3's 48 sentences byte for byte, and none of the stopped ones says "keeps serving"; the word `withdrawn` with the reasons `withdrawn,held` says `(withdrawn, held)` and then the `held` sentence, and with the reasons `withdrawn` alone no `held` sentence; the word `same` with a code, and the word `unknown` with a code, say no withdrawal line; a field of `Security`, of 21 letters, or holding an escape sequence says no withdrawal line; a code appears only in parentheses directly after the words of its reason, and ends its sentence | T151a (every code said as an unknown one), T151b (a field out of form taken as `other`), T151c (no withdrawal line beside a build waiting), T151d (the `held` sentence never said), T151e (the stopped forms never chosen) |
| T152 | The check job's notification, with a stand-in rule file whose `--refresh` says `fetched` or not and whose `--recipes` prints the line: (i) `security` with no build waiting: one notification, `S_WD_SECURITY`, the fixed script and one argument, and `_update/withdrawn` holds `auster-record 1	b1	1`; (ii) the next run, not fetched: none; (iii) the next run that fetched: `S_WD_SECURITY` again, count 2; (iv) a third that fetched: none; (v) the word `same` and `-`: the record deleted, then withdrawn again: notified again (a stand-in sequence; no registry can lift a withdrawal); (vi) the word `unknown`, with `-` and with a code: nothing notified, the record unchanged; (vii) the line's build not `serving`'s: nothing; (viii) each of the five alarming codes and `other`, with and without a build waiting, gives its sentence; (ix) a new version noted in the same run: the update's notification, then the withdrawal's; (x) no address, `.local` name, device name, key, path or build id in any notification; (xi) after `told b1 2`, serving another build b2 withdrawn `security`: notified, and the record holds b2 and 1; (xii) with `builds/stopped` there: nothing notified, the record unchanged, and once it is gone the count resumes where it was; (xiii) two cases, `serving` unreadable at its first line, and `serving` with a whole build line but a broken `launch` line, the rule file's line in both naming that build withdrawn `security`: nothing notified, the record unchanged, `_update/engine` still written, exit 0 | T152a (notified at every run), T152b (the second at the next run, not at the next that fetched), T152c (the build's id in the sentence), T152d (the count kept for another build: red at (xi)), T152e (a word not judged clears the record), T152f (notified while stopped), T152g (judged without `serving`: the first case aborts under `set -u`, the second notifies) |
| T153 | The update's words: for each code, a judge with nothing else offered says section 2.5's sentence and exits as today; with a move offered, the question carries section 2.5's line | T153a (the judge's sentence without its reason), T153b (the question's line without its reason) |
| T154 | Rollback for every code: with `_update/registry` withdrawing order 2 by each of the seven codes and `stolen` in turn, the list's mark is section 2.4's; for each of the five alarming codes and `stolen` the refusal without the flag is section 2.4's and nothing changes (exit 1); for `superseded` and `corrected` it goes back without the flag, saying its `back` sentence (exit 0) | T154a (every entry marked ", withdrawn"), T154b (a calm code refused without the flag) |
| T155 | The repair's words (section 4, O1), the build in use's model changed and the stub publisher answering: (i) 404, kept/ empty: `AU_RP_SAY` with the new `keep` (`<name> stays on build <b>, and nothing was fetched.`), then the `auster remove` sentence, never "Pasting the installer line again fetches it again.", exit 3, nothing fetched, nothing restarted, no program changed; (ii) 404, kept/ holding an entry: the rollback sentence, and with `jobs/previous/` its "run it twice"; (iii) kept/ holding an entry withdrawn `security` in `_update/registry`: `(it may ask for --withdrawn-ok)`; (iv) a size other than the registry's: as (i); (v) 404 with order 1 withdrawn `publisher` and order 2 waiting: the "cannot move it to build <p>" sentence first; (vi) the host not reached: today's words after the new `keep` | T155a (`AU_RP_GONE` never set), T155b (set for a host not reached too), T155c (the old `keep`) |
| T156 | `_update/withdrawn` through T6's table: absent; `b1` with 1 and with 2; a link; 4,097 bytes; a second line; two fields and four; a first field other than `auster-record 1` that is not a newer format's, `auster-record 0` among them; a build out of pattern; counts 0 and 3: each damaged one reads as told nothing; a folder in its place: read as told nothing, the write refused, nothing notified; a newer format (`auster-record 2`) is left byte for byte, never deleted by a clear, and no withdrawal is notified while the probe's notifications still are; and T95's row: `au_newer_records` names it | T156a (a newer record read as absent), T156b (the record missing from `au_newer_records`), T156c (a folder in the record's place written into: notified at every run) |

The mutants, each a file under `tests/mutants/`:

```
T13a
# file: common/auster-check
# stop the server on a withdrawal: the check job writes builds/stopped when it notifies one
/^withdrawn_note() {/,/^}/s/^  notify "\$s"$/  : > "$DATA\/builds\/stopped"; notify "$s"/

T13b
# file: common/auster-check
# the withdrawal never judged: withdrawn_note returns before it reads the rule file's answer
/^withdrawn_note() {/a\
  return 0

T21a
# file: common/registry-lib.js
# print the reason field: registry.js reports a withdrawal's reason as the registry gives it
s/^    var w = e\.withdrawn ? (e\.withdrawn\.known ? e\.withdrawn\.reason : 'other') : '-';$/    var w = e.withdrawn ? e.withdrawn.reason : '-';/

T21b
# file: common/capability-lib.js
# the reason as it came reaches the rule file: capability.js's line gives the registry's reason, not `other`
s/^  var w = line\.withdrawn ? (line\.withdrawn\.known ? line\.withdrawn\.reason : 'other') : '-';$/  var w = line.withdrawn ? line.withdrawn.reason : '-';/

T21c
# file: common/registry-lib.js
# pass over a withdrawal whose reason is unknown
s/^    if (why) auRegPass(l, why); else reg\.withdrawn\[l\.fields\[1\]\] = auRegFact(l);$/    if (!why \&\& AU_REG_REASONS.indexOf(l.fields[2]) < 0) why = 'unknown reason';\
&/

T21d
# file: common/auster-check
# notify on superseded
/^withdrawn_note() {/,/^}/s/^    superseded|corrected) withdrawn_clear; return 0 ;;$/    corrected) withdrawn_clear; return 0 ;;/

T27d
# file: common/auster
# the code taken from the verdict field: every withdrawn entry gets the words of an unknown reason
/^au_rollback_withdrawn() {/,/^}/s/AU_WD_REASONS+="\${AU_F\[4\]}:\${AU_F\[3\]} "/AU_WD_REASONS+="${AU_F[4]}:${AU_F[2]} "/

T27e
# file: common/auster
# the words of the reason not chosen: going back with --withdrawn-ok says the words of an unknown reason
/^au_cmd_rollback() {/,/^}/s/au_wd_words ok "\$wr" "\$n"/au_wd_words ok other "$n"/

T52c
# file: common/auster
# the calm words of corrected lost: corrected is said as an unknown reason
/^au_wd_words() {/,/^}/s/^  case "\$c" in security|egress|quality|license|publisher|superseded|corrected) ;; \*) c=other ;; esac$/  case "$c" in security|egress|quality|license|publisher|superseded) ;; *) c=other ;; esac/

T79d
# file: common/auster-check
# the shared ask of --recipes only after a check that fetched
s/^  if part "\$L_UPDATE" recipes /  if [ "$FETCHED" = 1 ] \&\& part "$L_UPDATE" recipes /

T151a
# file: common/auster
# every code said as an unknown one
/^au_wd_words() {/,/^}/s/^  case "\$c" in security|egress|quality|license|publisher|superseded|corrected) ;; \*) c=other ;; esac$/  c=other/

T151b
# file: common/auster
# a withdrawal field out of form taken as an unknown reason
/^au_status_recipe() {/,/^}/s/\[\[ \$wd =~ ^\[a-z\]{1,20}\$ \]\]/[ -n "$wd" ]/

T151c
# file: common/auster
# no withdrawal line beside a build waiting
/^au_status_recipe() {/,/^}/s/^  case "\$word" in waiting|passed-over) /  case "$word" in passed-over) /

T151d
# file: common/auster
# the held sentence never said
/^au_status_recipe() {/,/^}/s/\*,held,\*)/*,nothing,*)/

T151e
# file: common/auster
# the stopped forms never chosen
/^au_status_recipe() {/,/^}/s/^  \[ "\$AU_STOPPED" = no \] || st=-stopped$/  :/

T152a
# file: common/auster-check
# notified at every run: the count never stops it
/^withdrawn_note() {/,/^}/s/^  else return 0; fi$/  fi/

T152b
# file: common/auster-check
# the second at the next run, not at the next run whose update check fetched
/^withdrawn_note() {/,/^}/s/^  elif \[ "\$WD_COUNT" = 1 \] && \[ "\$FETCHED" = 1 \]; then WD_COUNT=2$/  elif [ "$WD_COUNT" = 1 ]; then WD_COUNT=2/

T152c
# file: common/auster-check
# the build's id in the notification
/^withdrawn_note() {/,/^}/s/^  notify "\$s"$/  notify "$s ($SV_BUILD)"/

T152d
# file: common/auster-check
# the count kept for another build
/^withdrawn_note() {/,/^}/s/^  \[ "\$WD_BUILD" = "\$SV_BUILD" \] || WD_COUNT=0$/  :/

T152e
# file: common/auster-check
# a word not judged clears the record
/^withdrawn_note() {/,/^}/s/^  case "\$word" in same|waiting|withdrawn|passed-over) ;; \*) return 0 ;; esac$/  :/

T152f
# file: common/auster-check
# notified while the server is stopped
/^withdrawn_note() {/,/^}/s/^  \[ ! -e "\$DATA\/builds\/stopped" \] && \[ ! -L "\$DATA\/builds\/stopped" \] || return 0$/  :/

T152g
# file: common/auster-check
# judged without serving: SV_BUILD unset under set -u, or the build line of a descriptor read_serving refused
s/^\[ "\$SERVING" = 0 \] || withdrawn_note "\$WORK\/recipes"$/withdrawn_note "$WORK\/recipes"/

T153a
# file: common/driver.sh
# the judge's sentence for a withdrawn build without its reason
/^au_update_judge() {/,/^}/s/au_wd_words update "\$AU_JWD"/au_wd_words update other/

T153b
# file: common/driver.sh
# the question's line for a withdrawn build without its reason
/^au_update_question() {/,/^}/s/au_wd_words question "\$AU_JWD"/au_wd_words question other/

T154a
# file: common/auster
# every withdrawn entry marked the same way
/^au_cmd_rollback() {/,/^}/s/m+=", \$(au_wd_words mark "\$wr")"/m+=", withdrawn"/

T154b
# file: common/auster
# a calm code refused without the flag
/^au_cmd_rollback() {/,/^}/s/^    superseded|corrected) au_say "\$(au_wd_words back/    nothing) au_say "$(au_wd_words back/

T155a
# file: common/driver.sh
# a publisher that no longer offers the file not told apart: the words after it say a paste fetches it again
/^au_repair_ask() {/,/^}/s/AU_RP_GONE=1/AU_RP_GONE=0/g

T155b
# file: common/driver.sh
# any refusal told as gone: a host that could not be reached is said to offer the file no longer
/^au_repair_ask() {/,/^}/s/case "\$AU_PUB_WHY" in gone|size|sha) AU_RP_GONE=1 ;; esac/AU_RP_GONE=1/g

T155c
# file: common/driver.sh
# the old keep: a restored Mac is said to keep serving
/^au_repair_ask() {/,/^}/s/ stays on build \$AU_SV_BUILD, and nothing was fetched\./ keeps serving build $AU_SV_BUILD, and nothing was fetched./

T156a
# file: common/auster-check
# a newer _update/withdrawn read as absent: notified, and overwritten in the older format
/^withdrawn_read() {/,/^}/s/-gt 1 \] && return 1/-gt 1 ] \&\& return 0/

T156b
# file: common/auster
# _update/withdrawn not among the records whose newer format makes this version refuse
/^au_newer_records() {/,/^}/s| "\$AU_DATA"/_update/withdrawn||

T156c
# file: common/auster-check
# a folder in the record's place written into: notified at every run
/^withdrawn_write() {/,/^}/s/^  if \[ -d "\$f" \] && \[ ! -L "\$f" \]; then return 1; fi$/  :/
```

The planned lines these mutants address:

- in `au_wd_words`: `  case "$c" in security|egress|quality|license|publisher|superseded|corrected) ;; *) c=other ;; esac`;
- in `au_status_recipe`: `  [ "$AU_STOPPED" = no ] || st=-stopped`; the withdrawal line's gate,
  `  case "$word" in waiting|passed-over) ...` with `[[ $wd =~ ^[a-z]{1,20}$ ]]` in it; and, in the `withdrawn)` case only,
  `case ",$reasons," in *,held,*) …`, which says section 2.1's `held` sentence;
- in `au_rollback_withdrawn`: `AU_WD_REASONS+="${AU_F[4]}:${AU_F[3]} "`;
- in `au_cmd_rollback`: `m+=", $(au_wd_words mark "$wr")"`, `au_wd_words ok "$wr" "$n"`, and
  `    superseded|corrected) au_say "$(au_wd_words back "$wr" "$n")" ;;` ahead of the refusal;
- in `au_repair_ask`: `keep="$AU_JNAME stays on build $AU_SV_BUILD, and nothing was fetched."` and
  `case "$AU_PUB_WHY" in gone|size|sha) AU_RP_GONE=1 ;; esac`;
- in the check job: the ask, inside step 6's block that checks the lock and the rule file, beginning with exactly two
  spaces and `if part "$L_UPDATE" recipes `, as T79c's and T79d's addresses expect, `  if part "$L_UPDATE" recipes /bin/bash "$DATA/_update/updates.sh" --recipes; then cp "$PART_DIR/out" "$WORK/recipes"; fi`;
  the call, `[ "$SERVING" = 0 ] || withdrawn_note "$WORK/recipes"`; `withdrawn_write`'s first line,
  `  if [ -d "$f" ] && [ ! -L "$f" ]; then return 1; fi`; `withdrawn_read`'s newer-format test in
  `state_read`'s form, `[ "${first#auster-record }" -gt 1 ] && return 1`; and:

```
withdrawn_note() { # RECIPES -> B5 step 6 for a withdrawn build (docs/plans/withdrawn.md, section 3)
  [ ! -e "$DATA/builds/stopped" ] && [ ! -L "$DATA/builds/stopped" ] || return 0
  [ -f "$1" ] || return 0
  ... b, word and wd from the line of RECIPE in RECIPES ...
  [ "$b" = "$SV_BUILD" ] || return 0
  case "$word" in same|waiting|withdrawn|passed-over) ;; *) return 0 ;; esac
  case "$wd" in
    -) withdrawn_clear; return 0 ;;
    superseded|corrected) withdrawn_clear; return 0 ;;
  esac
  [[ $wd =~ ^[a-z]{1,20}$ ]] || return 0
  withdrawn_read || return 0
  [ "$WD_BUILD" = "$SV_BUILD" ] || WD_COUNT=0
  if [ "$WD_COUNT" = 0 ]; then WD_COUNT=1
  elif [ "$WD_COUNT" = 1 ] && [ "$FETCHED" = 1 ]; then WD_COUNT=2
  else return 0; fi
  WD_BUILD=$SV_BUILD
  withdrawn_write || return 0
  ... s, the sentence for wd and word ...
  notify "$s"
}
```

## 7. Exit criteria

1. `git grep -n 'TODO(U8)'` finds nothing.
2. Every sentence of sections 2, 3 and 4 is in the code byte for byte, and a test reads each one; a wrapped line
   counts as its words, wrapped as the question's other lines wrap.
3. T13, T21, T27, T52, T79 and T151 to T156 pass; every mutant listed in section 6 was applied, observed red for its
   reason, and observed green again; the whole suite is green under `tests/run.sh`, `--mutants` included.
4. No older version is made to refuse: `_update/engine` keeps its format, and `au_newer_records`' only addition is
   `_update/withdrawn` (T95, T156).
5. No sentence says the server keeps serving while `builds/stopped` exists (T151), and the check job notifies no
   withdrawal while it exists (T152).
6. The v0.1 plan carries U8's as-built header, its "Left by" rows marked U8 struck, and the edits of section 5; this
   plan's header turns as-built.
7. The words were read by a reader of the most capable model against `docs/conventions.md` section 2 (prose no gate
   checks), and the owner settled section 9.
8. UL7, on the owner's word: a build withdrawn by a registry the check job fetched is named at the next check, by a
   notification, and in `auster status`, on a real Mac, by the mechanism in section 8; how the long notifications
   show in a banner is noted.
9. The design gate: no user-visible chrome changes; the words are the only surface, and criterion 7 covers them.

## 8. Release and rollback

**Placement.** Built on a branch of its own, `u8-withdrawn`, cut from `main` after this plan's corrections. The
branch is pushed only as itself and never merged before `v0.1.0` is tagged and released, so that nothing of U8 rides
in v0.1.0. Then it is brought up to date with `main` (the suite and the mutants run again on the result), merged, and
released as v0.1.1 by `docs/release.md`'s steps 1 to 8: the release commit (step 1) gives `CHANGELOG.md` its
`## v0.1.1` heading and changes `registry.tsv`'s version line and `AUSTER_SELF_VERSION` in `install.sh`; then the
tests, `tools/release-gate`, the tag, and `release` moved. v0.1.1 carries U8 and nothing else (decision P1), so that
the first real update changes as little as can be checked. No `withdraw` line is needed in `registry.tsv` to release
it.

**UL7 without publishing.** `updates.sh` takes its curl from `AU_CURL` when that is an absolute path matching
`_AUU_PROG` (`common/updates.sh:444`, `:167`), and the check job's parts inherit its whole environment (`part`,
`common/auster-check:179`). So the owner, at the development Mac, with Auster installed from the release, sets three
variables for one run: `AU_CURL`, the suite's stub curl (`tests/stubs/curl`, from a path with no spaces);
`STUB_CURL_DIR`, the folder of its routes (`tests/stubs/curl:4`), made as T13 makes them, serving a release whose
registry is the real one plus one `withdraw` line for the build served; and `AU_UPDATE_NOW`, a day past the last fetch
in `_update/tried`, so that the check fetches. Then `/bin/bash "<data root>/jobs/auster-check"` runs once by hand. The
probe and the notification are the real ones (only the rule file reads `AU_CURL`), so the banner is the one a
household sees. The run writes, in the data root, `_update/tried`, `offer`, `notes.md`, `registry`, `engine` and
`withdrawn`, and the check job's log. Afterwards `bash "<data root>/_update/updates.sh" --refresh --now`, with no
override, puts back the first four; the next scheduled check rewrites `engine`; and `_update/withdrawn` is deleted by
hand.

**For a household.** v0.1.1 changes Auster's programs only: no build, no download (the question's Programs line, B3
step 6). The check job's first run on v0.1.1 judges the build served and, when it is withdrawn, notifies.

**Rollback.**
- **Before the merge:** the branch is deleted; nothing reached `main`.
- **On a Mac, straight after the update** while `jobs/previous/` exists: `auster rollback` puts the v0.1.0 programs
  back (`au_rollback_programs`). `_update/withdrawn` stays and is ignored by them; no record of an older format is
  left behind, since U8 changes no format.
- **After v0.1.1 is released:** releases move forward only (D3.9). A fault is fixed, or U8 reverted (`git revert`),
  in v0.1.2. The registry, its format and every record but the new one are as before, so nothing needs undoing on a
  Mac.

## 9. Decisions for the owner

**Decided 2026-11-30** (the owner: "Accept recs. Ok to proceed"): W1 to P1, all nine, as recommended below.

| # | Decision | Recommendation |
|---|---|---|
| W1 | The meaning and words of each code (section 2), above all `egress` and `publisher`, which A3 lists without defining | The words in section 2, `publisher` as "a file it is made from is no longer offered by its publisher" |
| W2 | Whether a rollback to a `superseded` or `corrected` build needs `--withdrawn-ok` | No: it needs no flag and says the calm words, since an ordinary update leaves a superseded build in kept/; the flag stays for the five alarming codes and `other` |
| W3 | Whether Auster names `auster stop` for `security` and `egress` | Yes, when no other build is offered and the server runs, in one form: in Terminal "`auster stop` stops the server meanwhile, and `auster start` starts it again", in a notification "auster stop stops the server"; never beside a build waiting, since the update refuses while stopped |
| N1 | How many notifications for one withdrawn build: one (B5 step 6 as written) or at most two, as an update has | At most two, the second at the next check that fetches; none while the server is stopped |
| N2 | A run that finds a new version and a withdrawal: both notifications, or only the withdrawal's | Both, the update's first |
| N3 | After `auster rollback --withdrawn-ok` onto a withdrawn build: the check notifies, or rollback marks it told | The check notifies; rollback writes nothing in `_update/` |
| N4 | Where the record of what was told lives | A separate one-line record, the shape of `_update/noted`: `_update/withdrawn`, not an eighth line of `_update/engine`, so no older version is made to refuse |
| R1 | The repair's limit when a publisher pulls a file of the build in use (section 4) | O1 in v0.1.1: keep the limit, correct the words, say it in the guide. Reconsider O4, as a plan of its own, as soon as the release gate's publisher check fails for a build that Macs may serve, or a publisher is known to have pulled a file |
| P1 | What else rides in v0.1.1 | Nothing: U8 alone |

## 10. Not in this plan

- O3 and O4 (section 4).
- A notification for a Mac nobody is logged in at (D3.5's accepted gap; the launcher window, with the clients in phase 7, fills it).
- A withdrawal told to a Mac that is `off` or `manual` (D3.8: it is not told, and the guide says so).
- A notification for a second recipe's withdrawal (BD14: one recipe on a Mac; `auster status` names it).
- New reason codes. Words for a new code are added by a later version; until then it shows as "withdrawn". **A new
  code must never be a calm one:** older Macs show and notify any code they do not know as "withdrawn".
- The data root that fails the ownership rule, which takes the server down with no notification (the "Left by"
  table's row for the owner); unchanged here.

## Review corrections (triple-check 2026-11-29)

Three lenses read the plan against `510fe75`: correctness and architecture; the words a household reads, with
security; and a builder that built a slice and audited the tests. All three found it build-ready-with-fixes. Every
correction below is folded into each normative place it touches (narrative, tables, tests and mutants, exit
criteria, decisions).

**What changed.**

1. **The stopped server.** The check job notifies no withdrawal while `builds/stopped` exists and leaves the record;
   the count resumes after (section 3, T152 (xii), T152f, exit criterion 5). `auster status` has stopped forms for
   sections 2.1 to 2.3, chosen from `AU_STOPPED`, which `au_status` already reads (`common/auster:2380`) and says
   above the recipes' lines (`:2414`); none says the server keeps serving (T151, T151e). The update needs none: it
   refuses while stopped.
2. **`withdrawn_note` runs only when `SERVING=1`,** since `SV_BUILD` is otherwise unset under `set -u`, or holds the
   build line of a descriptor that `read_serving` refused at a later line (`common/auster-check:220`) (T152 (xiii),
   its two cases, T152g).
3. **The withdrawal line is said only beside `waiting` and `passed-over`;** beside `same`, `unknown` or a word out
   of form, nothing. The plan had said `unknown` carries no code; it can (`common/updates.sh:593` to `:604`). Section
   2.3, section 5, T151, T151c; the check job's word gate likewise (T152e).
4. **A code ends its sentence;** the way on starts a new one, everywhere: sections 2.1 to 2.5, the notifications, and
   T151's clause.
5. **The reasons for the word `withdrawn`,** in words as `passed-over` gives them, with the `held` sentence naming
   `auster unhold` (section 2.1, T151, T151d). "No other build is offered for this Mac" now reads "now".
6. **`publisher`'s words** are "a file it is made from is no longer offered by its publisher", everywhere.
7. **One form for `auster stop`** in Terminal and one in a notification (section 2, W3).
8. **Section 4.** The limit begins with the publisher's pull, which the owner does not control, not with the
   withdrawal; R1's trigger is the release gate's publisher check or a known pull; the guide's sentence starts from
   the publisher; `au_repair_end`'s new words do not repeat `AU_RP_SAY` and open "Pasting the installer line again
   will not fetch it either."; the rollback clause may name `--withdrawn-ok`; the remove clause says both questions
   are answered yes; `keep` becomes "stays on build" (T155, T155c).
9. **W2 flipped:** a rollback to a `superseded` or `corrected` build needs no flag and says the calm words (section
   2.4, T27, T52, T154, T154b, W2).
10. **The told record is one line,** the shape of `_update/noted` (section 3, T156, N4).
11. **The builder's points:** T152 (xi) is the case that turns T152d red; T21's rollback leg is dropped (T27 has it)
    and its calm registries are typed in; `au_wd_words PLACE CODE [BUILD [NAME]]` prints nothing and returns 1 for
    a place it does not know, `same` included; the shared answer is `$WORK/recipes`, asked after the newer-record
    exit and not during a live run; `withdrawn_read`'s rules and `au_rollback_withdrawn`'s field indexes are spelled
    out; the guide is `site/pages/updates.html`; T13a no longer calls `launchctl`.
12. **The minors:** the release commit's version lines and "steps 1 to 8"; T79 extended (T79d); the cost as one
    `updates.sh --recipes`; T152 (v) marked as a stand-in sequence; "each of the five alarming codes and `other`";
    exit criterion 2's wrapped lines; rollback's marks give the reason in words; `corrected` said one way; a new
    code is never calm (section 10); `v0.1.md` D3.8 and D11 amended (section 5); the banner length; a second recipe
    told only by `auster status`; the branch pushed only as itself; UL7's mechanism (section 8), checked in the code:
    `AU_CURL` and the check job's unchanged environment.

**Folded in another form than the one given, and why.** Nothing was rejected.

- The stopped form of section 2.1 and the reasons' form were given as two different first sentences. They are one
  shape here: the reasons in the first sentence, then the withdrawal, then "The server is stopped (above)." Both
  facts the review asked for are kept.
- Section 2.3 gained stopped forms too, which the review did not list, because its running forms say the server keeps
  serving.
- `au_wd_words` takes the stopped state as `-stopped` places rather than a further argument, and the reasons in
  `AU_WD_WHY`, so that its arguments stay `PLACE CODE [BUILD [NAME]]` as the review gave them.
- "Read by the same generic reader": the check job sources nothing (T18), so `withdrawn_read` applies `_auu_read`'s
  rules copied rather than calling it.
- "(it may ask for --withdrawn-ok)" is said when a kept/ entry is withdrawn for an alarming code or `other` in
  `_update/registry`, which is when rollback asks for the flag, rather than when the build in use is, which says
  nothing about kept/.
- UL7 runs on "the development Mac", the v0.1 plan's own name for it.

### Second-pass re-check (fitted, 2026-11-29)

One lens re-read the fold against the code at `510fe75` and found it build-ready-with-fixes. Its ten fixes are folded
into every normative place each touches:

1. The reason for `SERVING=1` also covers a descriptor whose build line reads but whose later line `read_serving`
   refuses, since it sets `SV_BUILD` before it checks the engine line (`common/auster-check:220`). T152 (xiii) has
   both cases, and T152g's reason says what each does.
2. `withdrawn_write` copies all of `_auu_put`'s rules: a folder in the record's place refuses the write and nothing is
   notified; a link is removed rather than followed (section 3, the planned lines, T156, T156c).
3. T79d is replaced. `tests/mutants/T79c` already takes away the ask's limit, and since its address is not anchored it
   reaches the moved line too; T79d now asks only after a check that fetched, and T79's row names the log line that
   shows the ask left behind.
4. T52c's reason names what turns red: the question's `Withdrawn` line and rollback's empty `back` sentence.
5. Section 2.4 says that `au_wd_words mark` prints the cell without its leading comma.
6. The `held` sentence belongs to the word `withdrawn` alone (section 2.1, the planned lines).
7. Section 2.2's stopped forms give the way on a sentence of its own: "The server is stopped (above). auster start
   starts it, and auster update then moves it to the build above."
8. Section 3's damaged list: `auster-record 0` is damaged, not a newer format.
9. UL7 names `STUB_CURL_DIR`, lists what the run writes in the data root and how each is put back; section 1 says the
   parts inherit the job's whole environment.
10. Section 6 says once that `b1` and `b2` stand for the fixture's build ids.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-11-29 | 1, the whole plan | correctness and architecture; words and security; builder simulation and tests | three agents; fold by Opus | Opus, Opus, Sonnet; fold by Opus | Auster `510fe75` | build-ready-with-fixes; corrections folded (the section above) |
| 2026-11-29 | 1b, the fold | one fitted lens on the fold | one agent | Opus | Auster `510fe75` | build-ready-with-fixes; folded (the second-pass block) |

Key paths: `common/auster` (`au_status`, `au_status_recipe`, `au_stopped_read`, `au_rollback_withdrawn`,
`au_cmd_rollback`, `au_newer_records`, `au_probe_read`), `common/driver.sh` (`au_update_judge`,
`au_update_question`, `au_repair_ask`, `au_repair_end`, `au_publisher_ask`, the update's loop), `common/auster-check`
(`part`, `update_note`, `state_read`, step 6), `common/updates.sh` (`_auu_recipe_line`, `_auu_read`, `_auu_put`,
`AU_CURL`), `common/registry-lib.js` (`auRegReport`, the `withdraw` reader), `common/capability-lib.js` (the `line`
record), `tests/t27-rollback.sh`, `tests/t52-*.sh`, `tests/t44-*.sh`, `tests/t20-check-notify-values.sh`,
`tests/fixtures/registry/reasons.tsv`, `site/pages/updates.html`, `docs/plans/v0.1.md` (A3, B5, D3.1, D3.5 to D3.8,
D11, the "Left by" table), `docs/conventions.md` section 2, `docs/release.md`.
