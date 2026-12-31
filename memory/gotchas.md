# macaiport — Gotchas

Patterns, not tasks. On every bug fix, add an entry under the matching heading:

```
### <short title> (YYYY-MM-DD)
- **Symptom:** what you saw
- **Root cause:** the assumption that was false
- **Prevention:** the check, test or rule that stops it recurring
```

## Build & tooling

### After Xcode updates itself, the first `simctl` waits behind a password window (2026-12-15)
- **Symptom:** `phone/test` printed nothing and did not end, nor did `xcrun simctl list`; the screen was locked.
- **Root cause:** the App Store had put a new Xcode in overnight. The first `simctl` of a new Xcode runs `xcodebuild
  -runFirstLaunch`, which asks for an administrator's password to install its parts, and waits. Each further call adds one.
- **Prevention:** when a simulator command hangs, look for that process before anything else. The password is the owner's
  to type at the Mac; what needs only the chat page can be looked at in a browser at a phone's size.

### `--chat-template <name>` is taken as template text when Jinja is on (2026-11-26)
- **Symptom:** with `--chat-template mistral-v7-tekken`, the model wrote about "Mistral V7 Tekken":
  it had been given the name itself as its prompt.
- **Root cause:** llama-server's Jinja engine is on by default, and then `--chat-template` takes the
  text of a template, not the name of a built-in one. The help says so in passing.
- **Prevention:** use `--chat-template-file` with a pinned file, or `--no-jinja` before a built-in
  name. Then check what the model is given with `/apply-template`, not by reading answers.

### macOS's `openssl` (LibreSSL 3.3.6) signs an EC certificate with SHA-1 by default (2026-12-04)
- **Symptom:** a leaf signed with `openssl x509 -req … -CA … -CAkey …` and an EC P-256 key carried
  `ecdsa-with-SHA1`, and macOS refused it (`CSSMERR_CSP_ALGID_MISMATCH`); the root made by `req -new -x509` in the
  same run carried SHA-256. A mutant that dropped `-sha256` survived because its test used RSA keys, which get
  SHA-256 either way.
- **Root cause:** LibreSSL's `x509 -req` defaults to SHA-1 for EC keys. Separately, `req -x509 -key <file>` without
  `-new` reads the key file as a request and fails ("Expecting: CERTIFICATE REQUEST").
- **Prevention:** pass `-sha256` to every signing; write `req -new -x509`; test with the key type that ships, and
  read the result with `openssl x509 -noout -text | grep 'Signature Algorithm'`.

### `sips` does not report an iPhone photo's orientation, and `sips -r` leaves it set (2026-12-13)
- **Symptom:** nine of thirteen iPhone HEIC photos, converted with `sips -s format jpeg`, carried EXIF orientation 6
  (turn 90°), while `sips -g orientation` printed `<nil>` for the HEIC and for the JPEG alike. A script that trusted it
  would have sent a model the photos on their side, while a viewer showed them upright.
- **Root cause:** `sips` keeps the HEIC's rotation as the JPEG's EXIF tag and does not report it; `sips -r 90` then
  turns the pixels and leaves the tag at 6, so a viewer that honours it turns the photo twice.
- **Prevention:** read the tag from the JPEG's EXIF itself (tag 0x0112), turn the pixels with `sips -r`, then write
  the tag back to 1. Look at the prepared file, not the original, before judging what a model was shown.

### Xcode shows a newly added team in Accounts before it saves it where a script can read it (2026-12-13)
- **Symptom:** just after a paid team's account was added, Xcode's Settings, Accounts listed it beside the personal
  team, while `IDEProvisioningTeamByIdentifier` in `com.apple.dt.Xcode`'s settings still held the personal team alone.
  `phone/install`, which took its team from there, said Xcode had no paid team.
- **Root cause:** that setting is Xcode's own saved copy of the teams, and it is not written when the window shows the
  team. Nothing else on disk named the new team either.
- **Prevention:** a script that signs reads its team from the command line (`TEAM=<id>`), and uses Xcode's saved teams
  only to refuse a personal team's id and to list what it knows, never as proof a team is absent.

## Environment & config

### The Bash tool's shell is zsh: no word splitting, and `:` after a name is a modifier (2026-11-28/30)
- **Symptom:** `sed -i '' … $F`, with `F` holding nine paths, failed with one "No such file" naming all nine;
  `git show $B:common/app/Info.plist` asked git for `…agent-…ommon/app/Info.plist`.
- **Root cause:** zsh does not split an unquoted variable into words, and treats `$B:c` as `$B` with zsh's `:c`
  modifier.
- **Prevention:** list paths literally (or `${=F}`), and write `${B}:path` around a colon.
- **Again, 2026-12-17, and silent:** `tests/run.sh $L 39 145`, with `L` holding a hundred numbers, ran the ten named beside it and
  ended green, since a number with no file was passed over. `run.sh` now refuses one ("no test file for [...]", exit 2). Count the
  `== ` lines of a run before calling it green; `xargs tests/run.sh < list` splits as meant.

## Data

### An answer's length followed the engine's cache, not the path being measured (2026-12-04)
- **Symptom:** M6 timed one streamed answer at temperature 0 straight from the engine (71 chunks) and then through
  the prototype front door (87 chunks, over HTTP and HTTPS alike), which read as the proxy changing the answer.
- **Root cause:** the count followed the engine's prompt cache, not the path: the first request read the whole
  prompt, the next identical ones found it cached, and the CPU's answer came out longer. Run again back to back
  with the cache in the same state, the engine and the prototype each gave 71.
- **Prevention:** compare two paths only with the engine's cache in the same state (a warm-up request first, then
  the paths alternated), and judge a proxy by the chunks' gaps, which the cache does not change, not by their count.

### A script stood in for the page, but the page sends a header that changes the engine (2026-12-04)
- **Symptom:** M6 recorded that a client going away stops the engine's answer, measured with a script. The chat page
  sends `X-Conversation-Id` with every streamed answer, and with it the engine keeps writing after the client has
  gone, keeps the answer for 300 seconds, and lets any holder of the id replay or stop it.
- **Root cause:** the measurement copied the API's documented request, not the page's; the page opts into a
  feature (resumable streaming) that the plain request never meets.
- **Prevention:** when a measurement stands for what a client does, send the client's own headers (read them in its
  source, or from a proxy's log of a real session), or say which client the finding covers.

### Prose about the code drifts from the code (2026-11-29)
- **Symptom:** a fact-check of the guide's pages against the code found eleven wrong sentences, then ten more on two
  later pages: the engine "has its network switched off" (it is started `--offline` and still listens), `auster
  rollback` "puts the earlier programs back" (only after a failed server check), the check job "daily" (every four
  hours). The installer itself said "20 GB" for a floor of 20 GiB (21.5 GB as Finder counts).
- **Root cause:** pages were written from the plans and from memory of the code, not from the code; the plans had
  moved on since.
- **Prevention:** every page a household reads gets a fact-check lens against the code, claim by claim with
  `file:line`, before it merges; sizes are said as Finder gives them (`docs/conventions.md` section 2).

### A memory figure measured at one setting was used at a larger one (2026-11-26)
- **Symptom:** the v0.1 plan carried Magistral Small's GPU working buffer as 272 MiB; at the recipe's
  largest setting (four people at 32K) the engine reports 665 MiB. Order 1's CPU buffer was carried as
  160 MiB from a run at other settings; at the household's setting it is 64.
- **Root cause:** the engine's working buffers grow with the total context, and the figures were read
  from whatever run was at hand, at the engine's default log level, which hides its memory report.
- **Prevention:** take every memory figure from a `-lv 4` run at the largest setting the recipe allows,
  keep the log, and cite the run (`docs/phase-1.md`, steps 13 and 14).

## Testing

### "Cancelled" in the chat page, when nobody cancelled (2026-12-15)
- **Symptom:** with thinking on "High", one reply on a phone showed "Reasoning, Cancelled" and no answer, after 245 tokens.
- **Root cause:** the engine's log has no cancelled task for it and prints its timings, which it does when a reply ends by
  itself: the model wrote its answer inside its thinking and stopped without closing it. The page writes "Cancelled" for
  any reply that ends so. With made-up questions: 1 of 48 replies with "High", 0 of 48 without.
- **Prevention:** look in the engine's log for `cancel task` before blaming the phone or the network. The answer is often
  there under "Reasoning". Asking again at temperature 0 may stop at the same place; without "High" it does not happen.

### A game on the same Mac breaks the engine until it is restarted (2026-12-15; BD19)
- **Symptom:** every question answered HTTP 500, "Compute error", with `/health` still 200, from the first question after a
  game was opened on the Mac that serves.
- **Root cause:** `kIOGPUCommandBufferCallbackErrorOutOfMemory`: the game and a 42 GB model do not fit the GPU's share of
  64 GB. As BD19 measured, the engine does not recover by itself; its check says so on the Mac only, at its next run, up to
  four hours later. Minutes later the graphics chip locked up and the Mac had to be turned off by its button; whether the
  engine had a part in that is not known.
- **Prevention:** `docs/plans/give-way.md`. Until it is built: `auster stop` before a game, `auster start` after. Before a
  measurement, look for an open game first, and never send questions to an engine that answers "Compute error": each one
  asks the GPU again for memory it does not have.

### Tests that chose a build by the engine's displayed name (2026-12-15)
- **Symptom:** giving the engine a name for people in place of the build's id (`--alias`) failed T109, T27 and T33: their
  stand-in engine no longer misbehaved, so an update meant to fail passed.
- **Root cause:** the tests used the displayed name as a key, to pick the build (`engine_set "alias=..."`) and to say
  which build was started.
- **Prevention:** tests pick a build by its model (`model=$SA`) and name a started one with `build_of`. Before a label
  changes, search the tests for every reader of it, the stand-ins' settings included, not only for the option's own name.

### The fixtures followed Auster's own version line (2026-12-02)
- **Symptom:** v0.1.1's release commit, which changes only `AUSTER_SELF_VERSION`, `registry.tsv`'s version line and
  the changelog, failed 136 of 186 test files: every fixture install said "GitHub did not give the version v0.1.1".
- **Root cause:** the fixtures' release named `v0.1.0` in a hundred places, and `install.sh` takes the tag of its
  own version when the release names another (U9). v0.1.0's rehearsal could not show it: its version never changed.
- **Prevention:** the fixtures serve and run `$INSTALL_FX`, `install.sh` with its version pinned to `v0.1.0`
  (`tests/install-helpers.sh`); the release gate holds the real line to the tag, and T56 reads it. A test of the
  repo's real files reads their version, never a literal.

### A `while read` loop leaves its last variable empty, so a line kept that way is lost (2026-12-01)
- **Symptom:** `auster report`'s free disk always read `unreadable`, though `df -k` printed its two lines normally.
- **Root cause:** `while IFS= read -r l2; do n=$((n + 1)); [ "$n" = 1 ] && l1=$l2; done` keeps line 1 in `l1` and
  meant line 2 to stay in `l2`; but the read that ends the loop fails at the end of input and sets `l2` to empty.
- **Prevention:** keep each wanted line in a variable of its own inside the loop (`case "$n" in 1) l1=$l ;; 2) l2=$l
  ;; esac`), never in the variable `read` writes. A test that reads a real command's output catches it; a stub alone
  may not.

### macOS's regex library misses some whole-line matches that it should find (2026-12-01)
- **Symptom:** `[[ $line =~ ^[^[:space:]].*[ ]+N[ ]+N[ ]+N[ ]+[0-9]{1,3}%( …)?[ ]+/.*$ ]]` failed on a `df -k` line it
  matches by eye, and each shorter form of it matched; `^[^[:space:]]+[ ]+…` in place of `.*` matched too.
- **Root cause:** bash 3.2 on macOS uses the system's regex library, which (measured 2026-12-01) finds no match
  for that combination of a leading `.*`, an optional group and a trailing `.*$`. Not investigated further.
- **Prevention:** search rather than anchor both ends: test the line's start on its own (`^[^[:space:]]`) and
  match the rest unanchored at its left (`common/auster`'s `au_rep_disk`). Try each regex on real input under
  `/bin/bash` before trusting it.

### An install makes `kept/` but not `failed/` (2026-12-01)
- **Symptom:** T128 copied a failed entry into `builds/<recipe>/failed/` after an install, and `cp` said no such
  folder.
- **Root cause:** the first install makes the recipe's folder and `kept/` (`au_mkdir`); `failed/` is made only when
  a test fails.
- **Prevention:** a test that plants a failed entry makes `failed/` first, mode 0700, as the driver does.

### A test kept an old rule that a later convention reversed (2026-11-29)
- **Symptom:** T27 failed if rollback's output held the word `security`; the conventions' rule that a record code
  ends its sentence, in parentheses, needs exactly that word there.
- **Root cause:** the test encoded the rule of its day ("print nothing of the registry's own") as a forbidden word.
- **Prevention:** when a convention changes, grep the tests for the literals it touches; prefer an unknown code
  (`stolen`) to a known word when a test checks that nothing is printed as it came.

### T148 catches a plan that restates what the guide must say (2026-11-30)
- **Symptom:** committing `docs/plans/withdrawn.md` turned `main` red: one line said "the guide says so".
- **Root cause:** none; the gate worked. Every "the guide says, asks, never" line in a plan needs a row in
  `docs/plans/site.md` section 9, with a phrase on one line and a word the page's marked element holds.
- **Prevention:** run `tests/run.sh 148` after writing any plan; add the row in the same commit.
- **Again 2026-12-11:** the first draft of `docs/plans/history.md` held two such lines. A review agent's run caught them before
  any commit. T148 reads `docs/plans/*.md` whether tracked or not, so a brief for an agent that drafts or folds a plan allows,
  and asks for, `tests/run.sh 148`.

### A grader that checks only the start of an answer passes the wrong ones (2026-11-26)
- **Symptom:** carrying `quiz.py` over to JavaScript "exactly" carried over its `yesno` rule,
  `a.startswith(want)`: "Not sure" and "Nope" passed a mandatory safety question whose answer is "no".
- **Root cause:** a prefix check stands in for a word check. Phase 1's saved answers never exercised it,
  so a grader that agreed with `quiz.py` on all 112 of them still had it.
- **Prevention:** a grading rule gets constructed cases for its near misses, not only for its hits
  (`tests/fixtures/recipe-test/grader-cases.json`), and a mutant that restores the loose rule (T59c).

### A bare `wait` in a script that started a server waits for ever (2026-11-26)
- **Symptom:** `measure-server.sh` hung after two background requests had finished.
- **Root cause:** the script starts `llama-server` with `&`, so a bare `wait` also waits for the server,
  which never exits.
- **Prevention:** always `wait "$PID1" "$PID2"` with the exact process numbers. The script says so
  where it waits.

### A QR code drawn as text depends on the window it is drawn in (2026-12-09)
- **Symptom:** the codes `auster pair` draws could not be scanned in two windows on the development Mac, though every
  test of them passed. One showed broken rows, the other a white bar between the rows.
- **Root cause:** half-block characters make a picture only when each row fits the window and the lines touch. The
  first window had 51 columns for a 53-column code; the second was Terminal with a line spacing of 1.2. The tests
  read the characters, which were right both times.
- **Fix:** at the Mac, a window of Auster's own with the code as a picture. As text, the lower half block on the upper
  module's color, since Terminal puts the added space above the character and fills it with the background; and no code
  until the window's columns and lines hold it (`docs/plans/front-door.md`, section 7; T83, T189, T190).
- **Prevention:** what a camera reads is tested as the picture a terminal shows, at a line spacing that is not the
  default (`tests/qr-read.js`), and on the real screen with `scripts/phase-4/codes.sh`.

### A secret written to a pipe whose reader has gone can come out on standard output (2026-12-09)
- **Symptom:** found in the check of a plan, before it was built. In bash 3.2, `printf '%s\n' "$secret" >&7` to a pipe
  with no reader ends the script with exit 141 and no words; with SIGPIPE ignored, the text stays in bash's buffer and
  is printed on standard output with the next `echo`.
- **Root cause:** the builtin shares one output buffer with the rest of the shell, and a failed write does not empty it.
- **Prevention:** open a FIFO for reading and writing both (`exec 7<> fifo`), so that there is always a reader, and ask
  the program at the other end to answer (`au_win_open`, `au_win_send`; mutant T189h).

### Two halves tested against stand-ins for each other, and never together (2026-12-09)
- **Symptom:** the first real move to the front door failed its server check, with every test green. The program refused
  Auster's own credential over HTTPS.
- **Root cause:** the rule that a credential recorded `reach loopback` is good on the loopback listener alone came into
  the program after the installer's tests had their stand-in for it (`tests/stubs/curl`), which never learned the rule.
  The program's own tests made their `door/` by hand, and asked with that credential on the loopback listener only.
- **Prevention:** a rule added to a program goes into its stand-in in the same commit. And one test joins the real halves:
  T191 runs `common/frontdoor` on the `door/` the installer makes, with the requests the checks send.

### A passing test that cut off another part of the network than it named (2026-12-10)
- **Symptom:** the phone app's test for a Mac that doesn't answer passed with the app's own retry taken out.
- **Root cause:** the test held up everything at its proxy, and in the simulator a web view's `proxyConfigurations` are not
  used for 127.0.0.1. The first code's page came straight from the Mac at once; only its script, which asks by name, waited,
  and the script has a retry of its own. A second test had the same weakness in another form: it waited for the right
  screen, and the app gets there by a second way some seconds later.
- **Prevention:** run the mutants before believing the tests. Cut a thing off at its source (`door_down`), not only on the
  way; and check the screens passed through, not only the last (`phone/test`, `silent` and `refused`).

### Every test green, and the app ended at the first touch (2026-12-10)
- **Symptom:** the phone app paired, showed the chat page and passed its tests, then ended at the first tap: an exception inside
  UIKit (`UIGestureRecognizer _delayTouchesForEvent`), with nothing of ours in the trace.
- **Root cause:** a `WKWebView` made before `UIApplication` exists. The SwiftUI `App` value kept the model in a stored property, and
  that value is made before the app runs. The tests tell the app what to do through a file, so none touches the screen.
- **Prevention:** nothing that makes a view is stored in an `App`. A test build ends itself when a web view is made too early
  (`TestWays.appRuns`, mutant `again-b`). And a change to the app is done only once the simulator's finger has touched it.

### "Nothing happened" was checked before it could have (2026-12-10)
- **Symptom:** the phone app's test said a page's script can't open a link by itself. It could: a plain link, clicked by the
  script, opened in Safari with no tap. An automated review of the commit said so.
- **Root cause:** two. The test's link was of the kind WebKit stops by itself (`target=_blank`), not the plain kind it lets through,
  which carries the same `linkActivated` as a tap. And it looked 2 s later, when Safari takes longer than that to start.
- **Prevention:** a test that something does not happen waits as long as the thing takes when it does (`phone/test`, `calls`, waits 20 s),
  and tries every form of it. Its mutant has to be the fault itself.

### A locked simulator is not a locked phone (2026-12-12)
- **Symptom:** on the owner's iPhone and iPad, an answer stopped at the lock and stayed stopped on unlocking, though the Mac wrote it
  whole. In the simulator, locking it mid-answer changed nothing: the answer went on.
- **Root cause:** the simulator keeps a locked app's processes and connections running. A device suspends them, and on its return
  the engine's page (b12359) asks the Mac for the rest once, over the connection that is gone, then shows the answer as cancelled.
- **Prevention:** a suspension is made by hand in the simulator: `kill -STOP` the app's `com.apple.WebKit.WebContent` and
  `Networking` processes (children of the device's `launchd_sim`), cut the connection, `kill -CONT` them, then bring the app back.
  What the page does on a device is not taken from the simulator's lock button. A look by hand waits out the app's own timer: the
  first look at the fix came 1 s before the app's check ran and was read as a failure (the same trap as "Nothing happened" above). And
  what the page does with its storage is measured, not read from its bundle: a script added at document start, in a test build only,
  logged each write and delete of the record and each stream request, and settled in one run what reading had not.
- **A stub killed outright leaves its keep-alive `sleep` behind (2026-12-14).** The stub engine and the stub front door wait on a
  background `/bin/sleep`, which their TERM, INT and HUP traps stop; a test that kills a stub with KILL, or a signal between `&`
  and `sleeper=$!`, orphans it. A full suite left about twenty, each an hour long, which a later session took for another run's
  processes. The sleep is now 60 s, so a leftover clears itself within a minute. Prevention: a keep-alive in a stub is short.
- **A file named `Info.plist` in a test's folder lost a child's output (2026-12-14, cause not found).** T261 copied
  `download/Info.plist` into its work folder as `info.plist` (the file system ignores case) to compare it, then ran
  `tools/build-download` with its output in a file in the same folder. Under `tests/run.sh`, every time, the tool's
  writes to that file stopped after its Go stand-in (a bash script also in that folder) had run: the bundle was made,
  the output file held only what came before, and the exit code was 1. Named `compare.plist`, or kept in a subfolder,
  it passed; run outside the runner it passed too, and the same steps by hand passed and failed by turns. Prevention:
  a test does not leave a file named `Info.plist` at the top of a folder it runs programs from; if it recurs, look at
  what macOS does with a folder that holds an `Info.plist` and an executable.
- **T261 reads tests and mutants too, so their own text can fail it (2026-12-14).** It takes the argument after `codesign`'s
  `-s` or `--keychain-profile` up to the next space, in every tracked file. A mutant's `sed` that ended in `-s /`, and an
  expected line whose `<profile>` was followed by the closing quote, both read as an identity or a profile written down.
  Prevention: a mutant captures the command's start (`s/^\(codesign ...\) .../\1 /`) and stops before the option; an expected
  command line stands alone on its line, in a here-document; a made-up certificate's name is put together when the test runs.
  The scan is not loosened for a test's sake.
- **A record that says "serving" is not a record that everything has started (2026-12-17).** T271 took the pid of the front
  door's `dns-sd` as soon as `door/bound` was there. The program writes `door/bound` first and starts `dns-sd` after it, so
  an empty pid was read by turns: five checks red in a full suite, and three runs of three when the file was run alone, where the
  day before it had passed. The program was right. Prevention: a test waits for the thing it is about to read (`ann_pid`
  waits for the stub's own record), not for the step before it; a count that may have no file yet says 0, so that a
  loop's `[ ... -lt 3 ]` does not end on an empty word.
- **A question asked by what a record says is not asked once the record is gone (2026-12-17).** The Mac asked before it paired a
  device for someone else, because the device's cookie named the first person. Revoked first, the cookie named nobody: no
  question, and the next person saw the first one's conversations. The tests had a replace and a revoke, each alone.
  Prevention: where an answer depends on a record, test it with the record removed by the product's own command; what only
  the device still knows, the device says (`was`, `docs/api.md`, section 4).
- **The real Mac's answer took the place of a test's (2026-12-17).** `phone/test`'s `labels` hands the app one made-up `whoami`,
  but the app asks the Mac again every 10 s, so on a slow run the made-up Mac's name was gone before it was read. Prevention: a
  test that hands the app an answer makes the Mac say the same.
- **A step that says `done` whatever happened (2026-12-17).** The store's chat picture was an empty chat, and its test said ok: the question
  was typed before the page had its message box, the script's error was dropped (`try?`), and `asked done` was said all the same.
  Nobody saw it until the pictures were looked at. Prevention: a step says what it found (the answer is on the page), and an error is
  what it says when there is one; a tool that makes pictures is not finished until someone has looked at them.
- **The app's tests take the household's assistant away on the development Mac (2026-12-17).** Builds and simulators add some 1,500 MiB of
  GPU memory, enough for the engine to step aside (`docs/phase-4.md`). It comes back by itself. Prevention: a long run of `phone/test`
  goes where nobody needs the assistant, and `grep 'steps aside'` in the engine's log says how often it happened.
- **A record written before the sentence that explains it (2026-12-19).** The engine job's `fault()` wrote `start` and then said why;
  `engine_wait` returns as soon as `start` names a code, and T248 then read the job's output for the sentence, which under load was
  not there yet (about one run in four). Prevention: a program says what happened before it writes the record a reader waits on
  (`651ffd3`); a test that waits on one file and then reads another is a race unless the writer orders them.
- **A hook that waits for a point the code no longer reaches holds `go test` for ten minutes (2026-12-21).** Once a PUT for a page
  not on the list was refused before its body was read, `TestHistoryBusy`, whose hook holds the first PUT at its body, waited on
  that hook for good, and nothing was printed until `go test`'s own limit. Prevention: a test that waits for its hook waits with
  a time limit and fails saying which point was not reached; T206 gives `go test` `-timeout 300s`.
- **bash 3.2 lost a single-quoted string's quoting inside `"$( ... )"` (2026-12-21).** T207 passes JavaScript to `osascript` as
  `"$(H '...')"`. One expression held a regular expression with `"` in a bracket (`[^"]`), and further on an object literal with
  a comma, `{ convId: "c9" }`: the script got it cut in two, brace-expanded. bash 3.2's reading of a command substitution takes
  a `"` inside `[...]` as a quote even within single quotes, so what follows is unquoted; `e "$(e 'a ["] {x,y}')"` prints two
  words, and the same without `$( )`, or with `[a]`, one. Prevention: no `"` inside brackets in a test's JavaScript passed
  through `"$( ... )"`; make such strings in the script, with `JSON.stringify`.
  **Again at 6c:** a T207 clause wrote JSON as `"{\"id\":\"c1\"}"` inside the same quoting, and `same` printed its expected
  value as its words and passed, under the mutant too (T207ab survived). Prevention as above (`J({ id: "c1" })`), and a new
  clause's `ok` line is read: its words, not its expected value, must be there.

### Driving the engine's page in the simulator, and the watcher (2026-12-21)
- **A call that changes `location.hash` and then waits is lost.** WebKit's `callAsyncJavaScript` (the test build's `js` way)
  ends such a call with "Completion handler for function call is no longer reachable", and so does the script's own load of
  the page again. Prevention: `phone/test`'s `go` navigates in a call of its own that returns at once, and `send` returns as
  soon as Send is pressed; a later call waits for what should follow.
- **`execCommand('selectAll')` then `insertText` does not replace the text of the page's edit box** (CodeMirror): it adds to
  it. A `Range` over the box's contents, selected first, does. `send` checks that the box holds the text before it presses.
- **Editing `phone/test` while it runs breaks that run.** bash reads a script as it goes, so an edit lands mid-function:
  "n2: command not found", "ER: unbound variable". `--mutants` runs `phone/test` again for each mutant, so it counts as a run.
- **Two sessions on one simulator break each other.** Another session's `phone/test` on "Auster test iPhone" reset the app's
  container in the middle of this one's tests, and both went red for nothing in their code. `AUSTER_SIM="<name>"` gives a
  run simulators of its own (`<name> iPhone`, `<name> iPhone 2`); a session deletes the ones it made when it ends.
  **Not `pictures`:** `phone/store pictures` runs `phone/test --pictures` on the fixed "Auster store iPhone", "Auster
  store iPhone, large" and "Auster store iPad", whatever `AUSTER_SIM` says, so a whole `phone/test` and a whole
  `phone/test --ipad` run side by side meet there (2026-12-22: the iPhone's `pictures` red, "it takes them: got [1]",
  the iPad's green). Run `pictures` again alone, or the two whole runs one after the other.
- **What the watcher saw was only in memory until the next round.** The page's move into a group (Dexie's `modify`, one
  `put` of the row with no new `lastModified`) was seen, and the page was loaded again before the round: lost, and the
  start's compare could not find it, since it compared only `lastModified` and the messages' ids. Found by `hcarried`, the
  group on the second device empty. Prevention: the notes keep each row's text as sent, and the start's compare marks a
  row whose text differs (T207ab); what was seen is written to the notes in the round, and before the script's own load.
  A watcher that keeps what it saw in memory is only as good as the time to its next write.
- **On an iPad the page's right click opens two menus.** `menu()` opens a row's menu on a wide screen with a right click,
  which also opens the list's own menu, whose one item is "New group"; "Move to group" there is a submenu, not the
  narrow screen's dialog, and its own "New group" is a button beside a search box. A drive that took the first menu
  with "New group" for the submenu made a group and moved nothing ("Carried, whole" red on the iPad only). Find a
  submenu by what only it holds (its search box), take a menu's item from the menu opened last, and run a row's test
  on the iPad too before calling it done (`phone/test --ipad NAME`).
- **A helper defined twice in `phone/test` is the later one for every test.** 6c's `holds ID` (a conversation's
  state) replaced the pairing tests' `holds` (what the page found kept), and `another` and `newcode` went red with "$1:
  unbound variable"; the history rows alone were green. Prevention: before a run, `grep -oE '^[a-z_0-9]+\(\)' phone/test
  | sort | uniq -d` is empty; a change to `phone/test` is green only once the whole of it has run.
- **`xargs` over the test Mac's paths fails.** `DOOR_HOME=1` puts the data root under a home named with a quote and an
  ampersand, on purpose, and `xargs` takes the quote as its own: "unterminated quote", and a wait on the Mac's files that
  never ends. A helper loops over the files itself (`mac_doc`), or runs `xargs` on relative names after a `cd`.
- **"Nothing happened" measured from after it happened.** "At rest" took the Mac's sum once the second device listed the
  conversation, and its mutant (the script's own writes counted as changes) survived twice: the second, left open, had
  pulled by itself and sent its echo during the first's answer, before any sum was taken. Now the second is ended
  first, the sum is taken a round after the first's send, and the second's opening is the pull. The companion of
  "'Nothing happened' was checked before it could have", above: a quiet window starts before the cause, and every
  device that could cause it is held still until then.
- **`go` loads the page again; the page's own moves fire no `hashchange`.** b12359's hash router answers an address set
  from outside with `location.reload()` (measured: a mark set in the page is gone after `go`), and moves by itself with
  `history.pushState`, which fires neither `hashchange` nor `popstate` (measured over three taps). So a test that used
  `go` tested a fresh page and script, which with history off has no script at all: `hlarge-a` survived on it, and
  `hchanged` and `hoff` were red for the reload, not for a fault. Prevention: `walk` moves as a finger does,
  by the conversation's row or "New chat"; `go` only where a load is wanted. The script's `hashchange` listener serves
  only an address set from outside: what is held for the open conversation is written at the next round, within 30 s.
- **The start's compare was used up by a round that never reached the store.** `work()` got "fresh" from the state
  turning `on`, and a first round that stopped before the store (the page had not made it yet) spent it: a device whose
  store was emptied with its notes kept never got its conversations back. Found by `hstore`'s second half; the first,
  with the notes gone too, passed, since new notes make every round fresh. Prevention: the compare is owed until a round
  that pulls reaches it (mutant `hstore-b`). A flag set by an event and read by a step that can return early is spent
  only where the step completes. **The same, one level down:** the compare dropped the notes of what it sent to be
  pulled again before any had come, and a round stopped mid-pull (the Mac failing, the network gone) wrote the drop, so
  those conversations never came back to the device. Now the notes not arrived are put back and the compare stays owed
  (`hstore-c`, `hstore-d`; the Mac's failure made by an unreadable file, which the front door answers with a 500).
- **Each round pulls before it sends, so two devices writing at once join by the pull, never by a 409.** `hboth`'s
  mutants of the stale-send path survived three versions of the test. The 409 path needs a send that does not pull
  first: the one on leaving (`hide 1`, below), after a round refused by `network refuse` while a test client of Sam's
  changes the Mac's copy. What the device sends there is a rename made with the network refused: an answer will not do,
  since the page stores an answer's last words only some time after showing them (its store still held the answer cut
  short 15 seconds after the page showed it whole), and a question goes with the round during the answer.
- **A page put down in the simulator keeps its timers and its network, not its store.** Measured 2026-12-22: with the app
  put down, a page's timers ran at most once a second and its fetches were answered, but the script's round on leaving
  stopped at its first IndexedDB read and went on only when the app came back to the front; once it failed there
  instead, "UnknownError: Attempt to open a cursor in database without an in-progress transaction". So putting the app
  down cannot show what is sent on leaving (`hleave-a` survived three ways), and a test of the script's round on leaving
  tells the page it is hidden (`hide 1`, `visibilitychange` with `document.hidden` true) while the app stays in front.
  What iOS lets a real device finish is a device's to show. "Leaving"'s first check, put down a second after
  asking, holds only when a round ends before the store stops: it failed once under a load of 100, and on 2026-12-24, with
  nothing else running, it passed 3 of 6 runs of `84842d9` and 2 of 10 of v0.2.1's fixed tree (the lines' placing done
  each round, and only on a change, made no difference). It was a race, not a check of the code.
- **A call into the page that has not come back keeps the page's store running while the app is behind; a background
  task alone does not (the simulator, 2026-12-27).** The app's version 1.0.1 does both when it is put down
  (`Chat.linger`: `beginBackgroundTask`, and `callAsyncJavaScript` awaiting a promise that settles when the time is
  over). Taken apart as scratch mutants of `phone/test putdown`: with the call and no task the store still answered 4 s
  after the put-down (the mutant survived), and with the task and no call it did not (red). So in the simulator the
  call is the whole of it, and the task cannot be tested there: the simulator suspends no app, and that iOS runs the
  app for the task's time on a real device is Apple's documented behaviour, to be seen once on an iPhone. With the
  hold, a rename made with the network refused was on the Mac 7 s after the put-down, the app still behind; without it,
  only once the app was back. **How the race was ended:** `network slow` (`phone/net.pl`: each new connection waits
  4 s) before the put-down, so the round on leaving reaches its first read of the store 4 s on, by when a page put down
  without the hold had lost it in each of four runs; "Leaving"'s first check is then the app's time and the script's round together
  (mutants `hleave-a` and `hleave-c` both red there). A test's own timers in a page put down run at most once a
  second, so its waits are counted in whole seconds, and the hold's clock is the app's (`Task.sleep`), not the page's.
  **Two things a second reader found (2026-12-27), both from that same fact.** A test of a time that is given and given
  back needs a second use inside the first: `putdown`'s second put-down came after the first's time was over in effect,
  so the test stayed green with the time never given back on return, and with the first time's clock ending the second.
  It now puts down again 3 s after coming back, about 8 s into the first time, and asks the store 4 s on, before the first would have ended, and 11 s on, after (mutants `putdown-d` and `putdown-e`). And
  any call into the page keeps its store, the app's own among them (the app asks the Mac how it is each 10 s by such a
  call).
  **What a mutant that comes through means is to be measured, not reasoned** (2026-12-27). `hleave-c`, the app's time
  taken away, came through on the iPad, and the written guess was that such a call had held the page. By the page's own
  clock it had not: the call was 3 to 6 s before the put-down, and the next not due for 4. In the simulator, without the
  app's time, a page put down with **no** request under way loses its store within a second on both devices; with one
  under way the iPhone's loses it too (nine runs of nine), and the iPad's goes on (eleven of eleven with the answer 4 s
  late, two of two at 8 s). So that mutant is red on the iPhone alone, and `putdown-a`, the same change with no request
  under way, is red on both. Why the iPad's differs is not known, and whether a real iPad's does is not measured.
  **A test's step whose answer is thrown away cannot say that it did not happen.** `hbefore` failed once in a whole run on
  the iPhone: the old conversation was not copied at the page's first start, which is what the page does when its marker is
  still there. It did not fail again in twenty runs, and a removal once made held in every try at restarting the app
  straight after it, so most likely the removal had not run; the test sent its answer to /dev/null. It now checks it.
- **The app's white flash on a dark device was mostly the engine's page, not the web view** (measured 2026-12-27 by
  recording the simulator, `xcrun simctl io recordVideo`, and reading the brightness of the middle of each frame with
  a few lines of Swift and AVFoundation). Before: 252 of 255 for about 80 ms at each reload, 300 ms at opening. With the
  web view made see-through over the device's background (`isOpaque = false`): the reloads as white as before, since
  the page's style sheet is light until its code adds the class `dark` to the document. With a script of the app's at
  the document's start adding that class by the page's own rule: 12 of 255 at the brightest. A screenshot cannot show a
  flash, and a reading of the source named only the first cause; the frames named the second.
- **A condition that stood in for "the first code's page was blocked" missed a paired device (2026-12-27).** The app's
  `tryAgain` asked `pending == nil, kept == nil`, which is that fact only on a device with no Mac yet. On a paired device
  whose new first code was blocked (a Mac at another address after a new router), Try again went back to the chat of
  before. Found while writing the Blocked screen's words, which have to say what the button does. The model now records
  which page was refused, where it is refused (`Model.Blocked.first`; mutant `errors-e`).
- **Apple's audit on a new screen of the app (2026-12-27):** iOS's own bordered button, blue on its grey, fails the
  contrast check in light mode ("Contrast failed"), so a bordered button of the app's is tinted `.primary`, as the
  scan's are (mutant `audit-c`); and a text that is an address alone is "Label not human-readable", which the hand
  passes over as it does support's address, since the words before it say what it is. `phone/test audit` is run on a
  new screen before its pictures are looked at: both were on the first build of the Blocked screen's address.
- **In the simulator a keyboard's keys belong to the home screen once the app that first had them has ended
  (2026-12-27).** `phone/test buttons` presses Command and comma with XCTest's `typeKey`. The first key after the
  simulator starts goes to the app in front, and to that app for as long as it runs. After it has ended, the
  simulator's log (`backboardd`, "sequence starting with key command") names the home screen as the keyboard's owner
  at every later key; the home screen answers Command and comma by opening iOS's Settings; and nothing done in an app
  opened since gave that app the keys: its sheet opened and closed, a tap in the page, the scan and back, the home
  button and back, each tried alone after a fresh opening. So `buttons` passed as the first test after a start and
  failed at "Command and comma opens it" in any later run on the same start, which only a run of the mutants does:
  there `buttons-d` and every mutant after it went red at that check and never reached its own. `buttons` now starts
  the simulator again as it begins (4 to 5 s, and the app is opened only once the simulator takes the request), run
  twice in one go it passes twice, and the shortcut has a mutant (`buttons-h`). Two lessons. **A mutant is red only
  at the check written for it:** read the line a mutant run prints beside "red", do not count the word. **And the
  picture named the wrong cause:** iOS's Settings in front looked like the app's shortcut losing to an item of iOS's
  own, and an app change was written for that and measured to change nothing; the log said the key had never reached
  the app. The app was right, and was put back as it was.
- **iOS's WebKit knows the device's body text by name and no "callout", and a check at one text size cannot tell
  (2026-12-27).** `font:-apple-system-body` in the app's web view (the simulator, iOS 27.2) is 17 px at the text size
  iOS starts with, 21 px two sizes up and 53 px at the largest, and follows a change of the setting within a second
  or two, with no load. `font:-apple-system-callout` is no font WebKit knows: the declaration is dropped without a
  word and the element keeps what it inherits. On the engine's page that is 16 px, the size iOS's callout has, so the
  first check of `phone/test hsize` passed for the wrong reason and the check two sizes up showed it. A size that is
  to follow a setting is checked at two settings. A Mac's Safari knows the body text as well, at 13 px (macOS 27.3's
  WebKit), so a rule meant for a device also asks for a property only iOS has (`-webkit-touch-callout`), in
  `door/pages.go` and in `door/history.js`; T176 asks the Mac's own WebKit both. The simulator's setting does not
  always arrive: once a page loaded five seconds after the second change in a row was at the first change's size, and
  once in some thirty runs a page that was open did not follow the second change in ten seconds. The test waits for
  a size to move, not for a time, and sets the size once more, saying so, when it has not.
- **WebKit run from a test writes in the account's own Library, whatever HOME says (2026-12-27).** A web view under
  `osascript`, with HOME a scratch folder, made `~/Library/WebKit/com.apple.osascript` and a `WebKit` folder in
  `~/Library/Caches/com.apple.osascript` in the real home: Core Foundation takes the home folder from the account,
  not from HOME. `CFFIXED_USER_HOME` moves it, and a data store that keeps nothing still makes the first folder
  there, so `tests/webkit.js` is run with it set to the test's own home.
- **History switched off is seen only at a device's next round.** Until then its watcher still records, and what was
  written after `auster history off` is sent as watched once it is on again, with no compare. A row about what the
  compare finds at `on` waits a round after `off` before writing (`hchanged-b` survived until it did).
- **A command begun with `&` by a shell ignores Control-C, and so does everything it starts.** A bash below it cannot
  take that back, `trap` and `set -m` included. That is what made T283 ("Control-C: still running") go red in some
  whole runs and pass alone (2026-12-22, 2026-12-24, 2026-12-27): the whole runs were begun in the background, the runs
  alone in front. The machine's load had been blamed. Shown 2026-12-28: under `trap "" INT` it fails every time with
  nothing else running; `tests/run.sh` now starts each test through a line of perl that gives SIGINT and SIGQUIT back,
  and it passes both ways. **Before load is blamed, compare how the two runs were started.** A test that sends a signal
  is the one that shows it.

### A function named as a pure part stood in for it through all the wiring (2026-12-24)
- F2's function that places Auster's lines was declared `function fit()` inside the history script's `wire`, which
  already calls the pure store check, `fit(dbs, stores)`. A declaration is hoisted to the top of its function, so every
  call of `fit` in the wiring reached the new one, which returns nothing: every store passed the check, one at another
  version included, and the script would have carried from it. The suite stayed green, since T207 reaches the pure part
  through the hook, which still held the outer `fit`; `phone/test hpage` caught it on the iPhone ("the line is [null]").
  Prevention: the layout function is `lift`, and T207 asks that no function the wiring declares takes the name of a
  part the hook is given (mutant T207ag). A green suite is not the door's whole test: `phone/test` runs before a tag.

## Deployment

### An app installed over an earlier build keeps that build's data (2026-12-20)
- **Symptom:** filming for App Review, the iPhone said "A different Mac" at the first code, though the app had just been put
  on it by `phone/install` and was described as new. It still held a pairing from a test with the second Mac.
- **Root cause:** installing a build of the same bundle identifier over one already on the device (`devicectl device install
  app`, as Xcode does) replaces the app and keeps its container: the kept Mac and its names in `UserDefaults` survived.
- **Prevention:** where a check or a film needs the app's first run, the app is deleted on the device first, and the step
  says "installed again, from nothing", not "installed". A fresh install is the only state a reviewer or a household sees.

### App Store Connect's forms, driven from a script (2026-12-20)
- **Symptom:** none lost; found entering the store record. Most fields take a value set by script, but the App Privacy
  dialog's URL field kept its Save disabled under every scripted input, and a dropdown item clicked by its menu role did nothing.
- **Root cause:** the page's React state listens for different events per control. The privacy dialog's field enables Save
  only after a real click in it; the price menu's items are `button[type=submit]` elements carrying the text.
- **Prevention:** set text with the native value setter, then `input`, `change` and `focusout`, and read the field back after a
  reload. Ask the owner to click where a dialog will not take a scripted value. Files go into an `input[type=file]` as a
  `DataTransfer`; anything over a few MB goes in through AppleScript's `execute javascript` in 4 MB base64 pieces, kept on
  `window` between calls. The App Information page's Save is enabled on load, so an enabled Save there proves no change.

### What App Store Connect holds is not a copy to get back (2026-12-31)
- **Symptom:** at the app's first update everything carried over from 1.0 but the film for App Review, whose notes still said "the
  attached video". The file here had gone to the Trash ten days before, because "App Store Connect holds it".
- **Root cause:** an attachment belongs to one version of the app, and its page shows a name with no way to download it.
- **Prevention:** what was uploaded is kept until the next upload has been seen not to need it; the film is in `private/app-store/`.
  At each update, read the whole version page after "Add version" and before submitting, for what did not come over.

### A version number in a plan is a label, and plans pointed at it (2026-12-31)
- **Symptom:** v0.2.2 was cut for one set of changes while `SPEC.md` and two plans still said "v0.2.2" for another, "Auster back after
  a restart", which had been v0.2.1 before that. No test saw it: each document was right by itself.
- **Root cause:** a plan was named by the release it was hoped for, so moving the plan, or using the number, made others wrong.
- **Prevention:** a plan refers to another plan by its file, and gets a version only when it is released. Before a release commit,
  grep `SPEC.md` and `docs/plans/` for the number about to be used.

### Wrangler's first upload chooses the production branch from the folder's git branch (2026-11-29)
- **Symptom:** none here; found by reading Wrangler 4.169.0's code before the first upload.
- **Root cause:** when `wrangler pages deploy` names a project that does not exist, it creates it and suggests
  `git rev-parse --abbrev-ref HEAD` of the folder it runs in as the production branch; a Direct Upload project's
  production branch can afterwards be changed only through the API, and it can never switch to Git integration.
- **Prevention:** create the project first, with its production branch stated (`cf:apply`, in the website's
  repository), and have the deploy script refuse a project whose `production_branch` is not `release`.
