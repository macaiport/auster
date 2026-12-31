# A person's history, kept on the Mac

> **Status: a draft of 2026-12-11, reviewed the same day (four lenses) with the review's corrections folded in; section 3's
> measurements were taken the same day (`docs/history.md`), with the measurement table checked beside them (owner,
> 2026-12-11: "Yes, start now"), and their answers and that check's findings are folded in (second pass, below). HD15 and
> HD16 were then decided and HD16's measurement, HM6, taken and folded (third pass, below). The whole plan was then checked
> by three lenses, and what survived is folded (fourth pass, below).
> **Triple-checked 2026-12-20 — build-ready-with-fixes (pass 7), corrections folded.** Before that: the whole plan checked
> on 2026-12-11 (fourth pass), and one fitted re-check then read that fold, and its corrections are folded too (fifth pass, below). HD17 was then decided (owner, 2026-12-11: "Yes", the yes is kept) and folded; no decision is open, and measurements wait for a real iPhone and a real model (section 3).
> The sixth pass (2026-12-20, after v0.2.0 went out) read the whole plan against the code as it then stood, HD17's fold
> with it, and a builder built steps 3 and 4 of section 9 in a scratch copy, with their tests and mutants. HD18 and HD19
> were decided the same day. All of it is folded (sixth pass, below). One fitted re-check read that fold, found one
> blocker (no test of the Mac's `from`), and its corrections are folded (seventh pass, below).
> The Mac's side comes before the device's, which is chosen after the Mac's side is done (HD1). Tracking: `SPEC.md`,
> Next, item 12. Its place is `SPEC.md`'s: after v0.2.0, the app in the App Store and the ease check with that app
> (item 8), and ahead of the coding recipe (owner, 2026-12-10: "Right after v0.2.0", said before the App Store moved up
> on 2026-12-17). Code is cited as it stands at
> `52572ac`. The engine's chat page is cited as it is in build `b12359`, read from the engine's own files on the development
> Mac on 2026-12-11; what later builds changed is said where it matters (section 3).

> **🔧 As-built (2026-12-22): partial. Steps 3 to 7 and step 9 of section 9 are done (6a to 6c, 7a to 7d; 9, the documents);
> step 8, the ease check, is not, nor the registry's `page` kind, which waits for the first release that moves the engine (section 9, step 7).** Step 3 in three commits: 3a (the
> store's documents, the paths, `changes`, the state's order and the counter's rebuild, with `tools/mint-id`'s kind
> `h`) in `cd80652`; 3b (`k/`, the marks, the sweep, `back`, `auster history restore`, and the account's folders and
> `name`, made by `auster account add` and deleted by `auster account remove`) in `86611ab`; 3c (the limits and their
> flag, `unfit`, `auster history off` and `on`, and the data root's checks) in `0cca117`. **Step 4** in four: 4a
> (`door/`'s five new folders, made by `au_door_prepare` on a list of their own, `AU_DOOR_MORE`, at every install and
> every update that prepares `door/`, reused or new, with `AU_DOOR_DIRS` as v0.2.0 has it; `au_root_check` and
> `au_newer_records` take them; T204's clause on a v0.2.0 `door/` kept byte for byte, and T202's on `door/`) in
> `7a9099e`; 4b (the number and the move in the program: `pin` in the waiting state and in `POST /pair`'s answer,
> `h.pin` and `h.move`, each looking for its device again after it writes; `accountOf`, by which `lookup` and pairing
> take a moved device's account and never fall back; `from` and `to` in the `other-account` answer; `forget` and bash's
> `au_device_forget` removing the five files and both `seen` files; bash's `au_device_account` for `au_devices` and
> `auster account remove`; T194, T206's two races, T198's moved device) in `071bc73`; 4c (the pairing page: its three
> texts by `from` and `to`, nothing cleared from the household account to a person's, `AusterHistory` deleted last, a
> clearing that does not finish stopped with its words and a button, the number shown for two seconds; T176) in
> `4035a22`; 4d (`auster pair`: HD17's yes after everything that refuses, the number for a person's device, whose
> device it is when no account is named, the move and the wait for it; `auster device confirm`; T195 but for its clause
> on the offer, and T82's and T178's clauses for HD17) in `6811962`. **Step 5** in parts: 5a (the suite's stub engine:
> `DIR/pagedir`, a folder of the page's files served as the engine serves them, byte for byte with their ETag, 304 and
> 415 and the two Cache-Control forms; `DIR/full` and `DIR/reasoning`, the stream as b12359 writes it, with `id`, `model`,
> `reasoning_content`, and `timings` on the last chunk or, asked `timings_per_token`, on every one; `DIR/away`, `/health`
> answering 503; T290, mutants T290a to T290i) in `c6d0cb6`; 5b (`phone/test` builds its own front door at every run, from
> a copy of `door/`, `tools/`, `common/`, `tests/` and `assets/`, and runs that copy's door, commands and helpers;
> `--mutants` takes a mutant whose file is named from `phone/` as `../door/...` or the like, applies it in a copy of
> that, and builds its door again; `pair_start` gives `auster pair` `AU_TTY=/dev/null`; the mutant `newcode-c`, of
> `door/pair.js`, seen red by `t_newcode`) in `bd48c49`; 5c (the test build's `js` way, which runs a file's content in
> the chat page and adds its result, as JSON, to `js.out`; a second simulator, `Auster test iPhone 2` or `Auster test
> iPad 2`, booted beside the first only for a test that needs it (`TWO`), and `on2`, which runs any helper on it; the
> engine's own page taken out of the pinned engine's archive at every run, checked against `registry.tsv`
> (`page_unpack`, `phone/page.pl`, in perl), and served by the stub with the household's UI config in its `/props`
> (`stub_page`); `t_two`; `t_rows`, the page's rows held to the shared fixture field by field (`phone/rows.js`), and
> `--rows MODEL [DIR]`, the same with a real model on the CPU; mutants `rows-a` to `rows-e` and `two-a`) with HM5's
> comparison (the shared fixture gained the system prompt's row and the front door's `timings`; `docs/history.md`,
> HM5) in `70867de`. On `70867de`, the whole suite (273 files, 0 failed), `phone/test` and `phone/test --ipad` (387 ok
> each, 0 failed) and `phone/test --mutants` (106, all red) passed. **Step 6a** (the page's serving) in `c401ba1`, with
> T174 changed in `9cafe5c`:
> `connect-src 'self'` joined to the one policy, `pagePolicy`, so on every file of the page on both listeners (issue 7
> of `macaiport/auster`); `door/sw.js`, embedded and answered by the door for `GET /sw.js` on the HTTPS listener without
> the engine asked, the loopback listener passing the engine's; `/` on the HTTPS listener asked of the engine with gzip
> and none of the device's conditional headers (`asRoot`), read and unpacked under 32 MiB and judged by the sha256 of
> its unpacked bytes (`root`), and for a listed page sent with the script's line after its first `<head>` (`withLine`),
> no `ETag`, its own `Content-Length`, gzipped again for a device that takes it, and `no-cache`; `door/history-pages`
> and `door/history.js`, a placeholder that does nothing and says so in its first comment, embedded with `door/sw.js`
> (`door/chatpage.go`); `GET /auster/v1/history.js?p=`, the script or the idle one, `no-store`; `history/page` written
> when the judged page changes, and the state's `off` with `page` after a `/` not listed; a PUT whose page has no line,
> 422 `not_this_page`. The tracked page `tests/fixtures/pages/b12359.html`, with llama.cpp's license and a README;
> `HP_PAGE` is its sha256, and `door/history-pages` holds its line, as a green `phone/test` run printed it. Tests: T200,
> new (`tests/t200-history-page.sh`, mutants T200a to T200i); T203's clause on `/` (T203d); T206's `TestHistoryLine`
> and `TestHistoryWorker` (`door/chatpage_test.go`, T206f); T199's `not_this_page` (T199k); T0's on the page's files.
> `tests/run.sh --mutants` for T174, T199, T200, T203, T206 and T252: 42, all red. `phone/test --ipad` on `c401ba1`
> and `phone/test` on `d17af8a`: 387 ok each, 0 failed, each ending with the line now on the list; `phone/test
> --mutants` on `c401ba1`: 106, all red. The whole suite found one file red on `c401ba1`, T174, which held that the
> engine's `/sw.js` passes on the HTTPS listener; it leaves that to T200 now (`9cafe5c`), and on `d17af8a` the whole
> suite passed (274 files, 0 failed). (The commits as rebased onto `main`'s docs commits; the code is the code tested.)
> **Step 6b** (the script's pure parts) in `1d5c317`: `door/history.js` holds them, each synchronous and
> reaching nothing but its arguments, and hands them to one hook, `AusterHistoryTest`, which only the suite sets; loaded
> in a page, the file defines them and does nothing at all. They are `conversation` and `group` (a document made from
> the page's rows), `read` (the Mac's identity check, keys matched exactly), `row` and `join` (section 5's joining rule),
> `apply` (a pulled document applied), `compare` (the start's compare) and `outbox` (what is sent next), `fit` (the
> store check), `started` (the start's marker), `opened` (the address), `hold` (a connection closed by a higher
> version's open), `reduce` (the watcher's reduction of one transaction), `another`, `stays` and `mine` (whose device),
> and `again` (loading again). T207, new (`tests/t207-history-script.sh`, 48 checks), runs them under JavaScript for
> Automation through two new modes of `tests/door-js.js`: `history`, the parts with the shared fixture and a few
> builders, and `history-bare`, the file loaded as a page loads it with every global it could reach to fetch, store,
> wait or listen made a trap. Its documents are the fixture's byte for byte, both ways. `tests/run.sh --mutants 207`:
> T207a to T207aa, 27, all red. `door/history-pages` holds the page's line with this script, as a green `phone/test`
> printed it (T0), and `common/frontdoor` is rebuilt with it. With this script, `phone/test` (387 ok, 0 failed, ending
> with that line) and T0, T176, T199, T200, T203, T206 and T207 passed, and on `1d5c317` the whole suite (275 files, 0
> failed).
> **Step 6c** (the script whole, `phone/test`'s table and T205) is built, all nineteen of section 8's rows ("The Mac
> went back"'s second half, the Mac restored, is step 7's): the first group in `9ca0846`; the security
> review's fix and three more rows in `9f53297`; a state with no store in `534ede1`; two fixes to `phone/test` found by
> its whole run, in `1ea6b1f` and `1e6629c`; the other fourteen rows in `ac5ebf1`, `0d903ae` (a fix to the script),
> `819648a`, `5273545`, `37c52a2` and `6432e00`; a pull again cut short, closed in `b9a4771` (a fix to the script). The
> script is wired (`wire()` in `door/history.js`): the state asked first and nothing touched while `off`, the number's
> line while `waiting`, the store check before any open, the watcher on IndexedDB's own calls, the notes database
> `AusterHistory`, the start's compare, rounds of pulling and sending on the counter every 30 seconds, sending on
> leaving, pulls applied and joined and held for the open conversation, loading again and its line, whose device it is
> with the household's line and message, and `unfit` reports; it uses 6b's parts and repeats none. `au_history_on` reads
> `history/page`'s `listed`, so `auster pair` asks no number while the page is not listed (T195, mutant T195p). T205,
> new (`tests/t205-history-list.sh`, mutants T205a and T205b; the registry's clause is step 7's). T207 gains a clause
> on the start's compare of a row's text (T207ab); its bare clause now loads the file with a script address, as the
> page does, and holds that nothing is read but `document` before the state is known. `phone/test`: the helpers of
> section 8 (`person_paired`, which pairs for a person and types the number the page shows; `two_sams`; the 40-second
> waits; `phone/drive.js`, which presses the page's own buttons), and five of the table's rows: `hcarried` ("Carried,
> whole"), `hwhile` ("While open"), `hrest` ("At rest"), `hrename` ("Renamed and deleted") and `hpage` ("A page it does
> not know"), with mutants `hcarried-a` to `-e`, `hwhile-a` to `-d`, `hrest-a`, `hrename-a`, and `hpage-a` and `-b`,
> each seen red. "Renamed and deleted"'s second mutant, "a 410 answered by sending again", survived when tried (a 410 at
> the send of a conversation already deleted on the Mac answered with the same PUT at base 0), and is not kept: the Mac
> refuses a deleted id at any base (T197), and the device's next pull, at the latest when it comes back to the front,
> removes the conversation whatever the send did, so nothing a device or the Mac shows tells the two apart. `hpage` leaves `auster status`'s sentence for an `unfit` device to step 7, which builds it
> (T196); it reads `history/unfit` instead. The other fourteen rows, each with its mutants seen red on an iPhone: `hmovein`
> ("Moving in", with the security review's new case; `hmovein-a` to `-f`), `haccount` ("Another account", `-a` to `-f`),
> `hshared` ("A household device", `-a` to `-e`), `hleave` ("Leaving", `-a`, `-b`), `hstore` ("The store emptied",
> `-a`, `-b`), `hboth` ("Both write", `-a`, `-b`), `hwait` ("Not confirmed", `-a`), `hwent` ("The Mac went back", its
> first half, `-a`), `hchanged` ("Changed while off", `-b`), `hoff` ("Off and on, at the device", `-a`), `hopen` ("The
> open conversation", `-a`, `-b`), `hbefore` ("Before the page's start", `-a`), `hnever` ("A device that never opened
> the page", `-a`, `-b`) and `hlarge` ("Too large", `-a`). "Changed while off"'s first mutant, "a pull removing rows
> the notes do not know", survived and is not kept: when the state turns `on`, the start's compare marks every row the
> notes lack as changed before any pull, so the pull never meets an unknown row in the page; T207g holds the rule in
> `apply()`. `hmovein-f`, "A household device"'s mutant of a clearing stopped with its conversations left, is red in
> `hmovein`, where the clearing stops.
> **Found by the build:** the page moves a conversation into a group with one `put` of its row and no new
> `lastModified`; seen by the watcher and the page loaded again before the round, it was lost, since the start's compare
> read only `lastModified` and the messages' ids (`hcarried`: the group empty on the second). The notes now keep each
> row's text as sent, and the start's compare marks a row whose text differs, a conversation's or a group's; and what
> the watcher saw is written to the notes in the round and before the script's own load (`memory/gotchas.md`).
> **The security review's fix** (section 5, "Notes of another account" and "On a household device", as corrected on
> 2026-12-21): `another()` takes the device's `c/` and `g/` keys and holds back every one the notes do not drop,
> unknown ones too, except under notes a household device wrote, which hold back only what they name; a new part,
> `household()`, gives a household device's notes, marked so and naming what stays, or none when nothing does, and
> `shared()` deletes the notes only then. **A state that names no store** (the door adds `id` only when `history/id` is
> there) is not another store: `another()` and `household()` then decide nothing, so a device that is `on` touches
> nothing that round and asks again at the next, and a household device keeps its notes as they are (found by the
> review of `9f53297`, where a missing id read as another store would have reset an `on` device's notes and sent what
> it held as new). T207's "Whose device" clauses, mutants T207ac to T207af. The "Moving in" row's
> new case (a clearing stopped before the notes, then a code) is in `hmovein`, with `fail_clear`, a stand-in that makes
> the pairing page's deletion of `LlamaUi` fail as a deletion can.
> **Found by the other fourteen rows:** the start's compare was spent by a round that stopped before the page's store
> (its database not yet made), so a device whose store was emptied with its notes kept never got its conversations
> back ("The store emptied", its second form; the first, with the notes gone too, passed). Fixed in `0d903ae`: the
> compare is owed until a round that pulls reaches it (mutant `hstore-b`); the round on leaving, which does not pull,
> leaves it owed, and no row covers that half. **And a pull again cut short** (the Mac failing, or the network gone,
> before every conversation the compare named had come) dropped their notes and spent the compare, so the device did not
> get them until they changed on the Mac. Closed in `b9a4771`: `work()` keeps the notes of the compare's `again` keys, and
> when the round stops before all have arrived (a 404 or 410 counts as arrived, as in `fetched`) puts back those not
> arrived and leaves the compare owed, so that the next round that pulls asks for them again; a page ended mid-pull
> wrote no drop. "The store emptied" gains the case (one of the two refused by the Mac with a 500, then answered),
> mutants `hstore-c` (the notes not put back) and `hstore-d` (the compare not owed again). **In the simulator a page put down keeps its timers
> and its network but not its store** (measured 2026-12-22): the round on leaving waited at its first IndexedDB read
> until the app came back to the front, and once failed there ("UnknownError: Attempt to open a cursor in database
> without an in-progress transaction"). So what is sent on leaving cannot be seen by putting the app down; `hide`
> tells the page it is hidden while the app stays in front, and "Leaving"'s second check and "Both write"'s stale send
> use it. "Leaving"'s first check, put down a second after asking, held when a round ended before the store stopped (it
> failed once under a load of about 100, and on 2026-12-24, with nothing else running, passed 3 of 6 runs before v0.2.1's
> fixes and 2 of 10 after: a race). **Since the app's first store update (2026-12-27) it is no race:** the app keeps the page's
> store running for 15 s after a put-down (`phone-app.md`, section 6, "Put down"), and the check slows the network so that the
> round reaches the store 4 s on, when a page without that time has lost it; mutant `hleave-c`, the app's time taken away, is red
> there on the iPhone (the iPad's page goes on without it while a request is under way: `memory/gotchas.md`). What a real iPhone lets that round finish stays a device's to show (section 5
> promises nothing of the send on leaving). **The page's own moves fire no
> `hashchange`** (it moves by `pushState`), and an address set from outside loads it again: what is held for the open
> conversation is written at the next round, within 30 seconds, not at the move, and `phone/test`'s `walk` moves as a
> finger does (`go` loads the page again, and with history off brings no script). **The page stores an answer's last
> words some time after showing them**: its store still held an answer cut short 15 seconds after the page showed it
> whole, so a row that needs a change kept from the Mac uses a rename. **A device sees `auster history off` at its
> next round**; until then its watcher records, and what it wrote is sent as watched once `on` again.
> **Choices for those rows, where the plan is silent:** "nothing sent" is read on the page too, by its own resource
> timing (`docAsks`, the requests to `history/c/` and `g/`); "Moving in"'s other store holds only the later of Sam's two
> documents, so that its counter is not lower than the device's (with a lower one the device sends everything, as for a
> Mac gone back); the loopback listener's page is fetched with curl, as a household test client; a page loaded while history is off has no script, so `haccount` loads the
> page again after `on`; the stand-ins `broken_page` (the page served without its code, so that it never starts),
> `madeDb` (the store as the page makes it, with no rows, and a marker of eleven names) and `oldDb` (`LlamacppWebui`
> as `scripts/history/hm1.py`'s fixture makes it); the Mac's refusal made by the floor limit; the mutants whose form
> the plan leaves open: "the others stopped too" stops the script's sending at a 413, "the state not asked before working" keeps
> the state once it is `on`, and "the second write dropped" counts the stale send as sent on the Mac's number; "Both
> write"'s stale send (409) is a send on leaving after a round refused by `network refuse`, with a rename made meanwhile
> and a test client of Sam's putting a question on the Mac; "Changed while off" waits a round after `off` before writing.
> **Runs on `1e6629c`:** `phone/test` whole, 424 checks, 0 failed (exit 0), and `phone/test --ipad` whole, 424 and 0
> (exit 0), each printing the line now in `door/history-pages` (`48ac08bf…  e78ca775…`); `tests/run.sh --mutants 207`
> 32 red, 0 not; `phone/test --mutants hcarried hwhile hrest hrename hpage`, 13 mutants, 0 not red (exit 0); the other
> tests' mutants were not run again, since 6c changed none of their tests or code. The whole `tests/run.sh` on
> `af756a1`: 276 files, 1 failed, T283 (Control-C at the install's last wait did not end it within 10 seconds), twice;
> T283 passes alone (three runs), after T28 and T282, after T205, and beside eighteen busy processes, and 6c touched
> neither the installer nor that wait. In a throwaway checkout of `391d223`, with nothing else running, the whole
> `tests/run.sh` then passed (2026-12-22): 276 files, 0 failed (exit 0), T283 among them. The two failures' cause was
> found on 2026-12-28: a run begun with `&` ignores Control-C, and `tests/run.sh` gives it back now (`memory/gotchas.md`).
> The iPad's run found a drive
> fault, not a script one: a right click there opens the list's own menu too, whose one item is "New group", and
> "Carried, whole" made a group and moved nothing (`memory/gotchas.md`).
> **Runs on `6432e00`, for the other fourteen rows** (with this commit's `door/history-pages` and `common/frontdoor`):
> `phone/test` whole, 520 checks, 0 failed (exit 0), and `phone/test --ipad` whole, 520 and 0 (exit 0), each printing
> the line now in `door/history-pages` (`48ac08bf…  6e09abf4…`). A first whole iPhone run, beside the iPad's, failed
> only `pictures` (8 checks): `phone/store pictures` takes fixed simulators whatever `AUSTER_SIM` says, and the two runs
> met there (`memory/gotchas.md`); the iPhone's run above was alone. The fourteen rows' 33 mutants, run with their rows
> on an iPhone as they were built (`phone/test --mutants NAME…`), each seen red. `tests/run.sh 0 148 195 205 207`, 0
> failed (exit 0); `tests/run.sh --mutants 207`, 32 red, 0 not (exit 0); and, after the phone runs and with nothing of
> this build beside it, the whole `tests/run.sh`: 276 files, 0 failed (exit 0), T283 among them.
> **Runs on `b9a4771`, for the pull again cut short** (with the next commit's `door/history-pages` and
> `common/frontdoor`): `phone/test` whole, 522 checks, 0 failed (exit 0), then, alone after it, `phone/test --ipad`
> whole, 522 and 0 (exit 0), each printing the line now in `door/history-pages` (`48ac08bf…  f121c87d…`).
> `hstore-a` to `hstore-d` each seen red on an iPhone (`phone/test --mutants`, exit 0). `tests/run.sh 0 148 195 205
> 207`, 0 failed (exit 0); `tests/run.sh --mutants 207`, 32 red, 0 not (exit 0); and, last and alone, the whole
> `tests/run.sh`: 276 files, 0 failed (exit 0), T283 among them.
> **Choices where the plan is silent, for the household's conversations:** with the test hook set, the file hands over
> its parts and wires nothing; `used` is set again from typing when the page comes to the front, so a look at another
> app is not use; a pull held for the open conversation counts as use, so the page is never loaded under it by
> itself; an address of a form not known reports `address` and holds every pull; a household device takes its carried
> conversations off before it clears its notes, and an unsent one stays; the round on leaving sends and does not pull;
> the counter gone back keeps the notes' pending deletes and nothing else; the lines are put on `<html>`, outside the
> page's own tree, so that the page's rendering never removes them; the household's message and the lines' words are a
> draft for the word pass (section 12). `phone/test` gained `AUSTER_SIM`, simulators of a run's own, since two sessions
> on one simulator break each other. "While open"'s slow answer is about 67 seconds (2.5 s between the stub's chunks),
> not 20, so that a round falls inside it.
> Step 7 is built: its own paragraph, below.
> **Deviations:** a DELETE (the rename into `k/` and the mark) is built with 3a, since T192 and the rebuild need it, and
> T197 holds it at 3b; the write's second look for its device is held now, in Go (T206, mutant T206c), ahead of T194's
> clause at step 4; the state reads `history/off` from 3a; there is no `pin` before step 4 and no `page` before step
> 6; the identity check matches the keys exactly, as the page reads them, so that `ID` does not stand for `id`;
> `--history-test-limits` came at 3b with `days` and `tick`, which T197 needs, and 3c added the rest; until the update
> makes `history/` (step 7), `auster account add` makes no folders and says nothing of conversations, `account
> remove`, `device revoke` and `remove` add their words only where there is a folder, and `history off` refuses;
> T203's clauses but `/` are built with `off` and `on` (t203-history-off.sh), since the commands ship here;
> `au_newer_records` and `au_root_check` take history's files and folders, and from 4a `door/`'s five.
> **Step 4's deviations:** `door_fixture` (`tests/door-helpers.sh`) makes `door/`'s five folders, as the install
> now does, and `history_fixture` no longer does; T202 gains two mutants of its own for `door/` (T202h, T202i), since
> T202a and T202f hold history's entries alone. `pair_to` (`tests/history-helpers.sh`) waits out the pairing limit
> (ten at once, then one each six seconds), since T194 pairs more than ten devices. A pins file that is there but cannot
> be read gives no `pin` and is left as it is; one the program writes is removed again when the device's record is gone
> by then (T206d), and a move's rename the same (T206e). An already-paired answer carries no `pin`: bash asks for the
> number the device already shows, from its pins file. The program has no `self` yet (that is `mac-app.md`'s).
> **Where the plan says nothing, at 4d:** `auster pair NAME` naming the household's own account asks no question of
> whose device it is (the plan asks it when no name is given); digits that are no number on the list leave the device
> shared, with "No person has that number, so iPhone stays shared.", where a name that cannot be a label does the same;
> three wrong numbers end with the words on revoking and "`auster device confirm` asks for its number again.";
> `auster device confirm` exits 1 after three wrong numbers, where `auster pair` exits 0; `auster device confirm` with
> history off says that no number is asked, before listing anything; a person's account made at pairing is made by
> `auster account add`, so its words, "`auster pair "Sam"` pairs a device to it." among them, are said before the code;
> with no terminal to ask on (`au_ask`'s "Auster needs a terminal to ask its questions."), the number is taken as not
> given and the device recorded declined, and whose device as not answered. History counts as off only by
> `history/off` until step 6 brings `history/page` (section 5b: "or the engine's page not listed").
> **For steps 5 to 7:** the state gives `pin` while `waiting` and `whoami` names a moved device's new account, so the
> script's waiting line (step 6) reads both; the pairing page already shows the number for two seconds and deletes the
> database `AusterHistory` last, so the script's notes must be that database, by that name; on the way that keeps
> (household to person) the page calls no clearing at all, `localStorage` included, so the script will find a
> household device's `AusterHistory.shared` key still there on a device that is now a person's. `au_history_on` is
> where `history/page` joins (step 6). HD19's offer (step 7) goes where an account is made by name: after the yes in
> `au_cmd_pair`'s `make` block and at `au_whose`'s new name, both of which make it with `au_cmd_account_add`.
> `auster status` says nothing yet of a device waiting for its number or its move (step 7).
> `phone/test`'s `pair_start` runs `auster pair` with no `AU_TTY`: from a tool, with no terminal to open, each question
> goes unanswered (a person's device recorded declined, a household device left shared), and the run passed, 371 ok and
> 0 failed, on 4d; from Terminal, its questions would be asked on that terminal. At 5b it is given `AU_TTY=/dev/null`,
> which answers each with the end of input, the same outcome; 371 ok and 0 failed again.
> **Where the plan says nothing, at 4c:** the button that tries a clearing again reads "Try again"; a list of the
> databases that cannot be had (`indexedDB.databases()` refused, or missing) counts as a clearing that did not finish,
> since what was kept could not be known gone; a `pin` that is not four digits is not shown; `from` `gone` with `to`
> `household` takes v0.2.0's words, as `gone` does. `tests/door-js.js` lists `AusterHistory` first among the
> databases, so that a script deleting in the list's order is seen, and fires the timers a script set once all else is
> done.
> **Found at the build, and corrected in the plan** (section 5, "Limits"; HD10; T199; the fourth pass's list): kept
> documents count among the 20,000 documents. Counted in the bytes alone, a device could PUT a small document and DELETE
> it over and over, each round leaving a file in `k/` and a mark for 30 days, with only the 2 GB to stop it. A new
> document is now refused when live and kept together reach the limit; a deletion moves one from live to kept and
> `back` the other way, so neither changes the sum and a deletion is still never refused. The marks of kept documents
> are so at most 20,000, and the others at most 100,000 (`dropMarks`). Mutant T199j.
> **Where the plan says nothing:** the state of a device that is `on` whose account has no folder is 500 `failed`, as
> the paths are; `seen/` is written at each GET, PUT, DELETE and `changes` answered; `since`, a base and a version take
> no leading zero; a path under `history/` that is no route is refused as any unknown path is (401); the sweep does
> nothing while `history/off` is there, since history/ is left as it is (section 10); documents come back in the order
> of their deletion, each file's second line changed in its number alone, and with no limit asked; a `back` stays for
> the next sweep when a document could not be written; `auster history restore` with nothing kept says so and writes
> nothing; 2 GB is 2,000,000,000 bytes, for the account and the floor; a PUT is held to the floor and the account's
> limits under the lock, after the number's checks, the floor first; the marks past their limit are dropped after the
> deletion's own is written; an `unfit` needs no `Content-Type`, and its file is written over whatever its format.
> **Measured cost to weigh at step 7:** `au_newer_records` now opens each mark in `x/` and each file in `seen/` on
> every command that writes, as section 7, item 6 asks; at about two processes a file, an account with thousands of
> deletions adds seconds to each such command. **Weighed at step 7 and left as it is** (2026-12-22): nothing was changed.
> **Step 5's deviations, and where the plan says nothing:** the `js` way runs with `callAsyncJavaScript`, in the page's
> own world, not `evaluateJavaScript`, so that what it runs can wait on the page's database; it adds `ok` and the
> result as JSON.stringify gives it, or `error` and the words. Typing is the `ask` way as it was: nothing a row of step 5
> needs was missing. Two booted simulators were quick enough (both tests in under a minute), so the plan's other way, a
> test way naming the store's id, was not made. The stub's `/props` for the page is a file `phone/test` writes, the
> household's UI config under `ui_settings`, where `b12359` gives it; the stub's own `/props` is as it was. `model_up`
> takes a UI config, and `--page` and `--pictures` keep theirs, without the system prompt. `rows` takes `PLAIN=1`
> (no system prompt, so that a real model's template asks it to reason) and `REASONING=N` (the stub's). The page comes
> from `ENGINES` (the archive's folder on the development Mac); without the archive, `rows` and `two` fail and say why.
> `door_copy` copies `registry.tsv` too since 5c: a `phone/test` run inside another (`pictures`, through `phone/store`)
> has the outer run's copy as its root, and reads the page's line there.
> `page.pl` names the page's files as `unpack-page.py` does and writes the list on its output, so that nothing but the
> page is in the folder the stub serves. HM5's comparison was made twice with a real model, with the household's
> system prompt (no reasoning) and without it (reasoning), each beside the stub set the same way.
> **For step 6:** every household's conversation has the system prompt's row, of type `system` and with no
> `toolCalls`, between the root and the question, and the script carries it as any other message. An answer that did
> not reason has no `reasoningContent` at all. The store holds four fields with no value (`cwd`, `groupId` and
> `disabledToolCategories` on a conversation, `isSynthetic` on a question), which JSON.stringify leaves out, so a
> document read back lacks them where the page's own row has them as undefined. `timings` come through the door with
> their keys sorted. `door_copy` in `phone/test` is where each run writes its `door/history-pages` line, between the copy
> and the build; `js` and `on2` are there for section 8's rows.
> **Step 6a's deviations, and where the plan says nothing:** a page is listed when a line pairs its sha256 with the
> sha256 of the `door/history.js` the program holds; a line naming another script counts as none, for `/`, the state,
> `history/page` and `not_this_page` alike, as T205 asks of every line. `/` is judged for GET and HEAD on the HTTPS
> listener while there is no `history/off`; with it, and on loopback, `/` is passed as before, not judged, and
> `history/page` is not written, so that `auster history off` leaves `history/` as it is (T203). A HEAD of `/` is asked
> of the engine as a GET, so that its headers are those of the page the door sends. The device's `Accept-Encoding`
> decides the packing: gzip when it names gzip with no `q=0`. An answer for `/` other than 200 is passed on, not judged;
> one that cannot be read or unpacked under 32 MiB, or that comes in an encoding other than gzip, is refused as any
> rewritten answer is (502 `engine_unavailable`, and logged). A page not listed is the engine's bytes and headers, its
> `ETag` kept; its conditional headers were not sent, so it gets 200, never 304. `/sw.js` carries the page's policy, as
> every file of the page does, and `application/javascript`. `history.js` is answered on the HTTPS listener alone; one
> `p` that is listed gives the script, and none, two or another give the idle script, which posts `{"code":"page"}` to
> `unfit` and touches nothing; both go with `nosniff`. `history/page` is written at the first `/` judged after the door
> starts and whenever the page or its listing differs from the last; a failure to write it is logged and the page still
> goes. `not_this_page` comes after the headers' format (400) and before the body is read. In `phone/test`, the copy's
> `door/history-pages` becomes the one line for the page under test and the copy's own script, written by `door_build`
> (`page_line`) before each build, the mutants' included, so that a mutant of `door/history.js` is served as the
> script; without the page the committed list stays. The page is unpacked before the copy is made, and a green run whose
> tests served the page (`rows` or `two`) ends with the page's line, with the repo's script. The words of the two new
> codes: `page`, "This engine's chat page is not one Auster has been tested with.", after `auster status`'s sentence;
> `not_this_page`, "The page that sent this document is not one Auster has been tested with." T252's policy, `docs/api.md`
> and `photos.md`, section 7, carry the third directive; T252's mutant T252f, added at the merge, takes it out and is red. T206's `go test` has `-timeout 300s`, and `TestHistoryBusy`
> waits for its hook with a time limit: when 6a first refused the fixture's page, that test waited for good
> (`memory/gotchas.md`).
> **Step 6b's deviations, and where the plan says nothing:** a conversation's document lists its messages in the tree's
> order (from each root a message, then its children in their list's order; then any the tree does not reach, as they
> came), so the same rows make the same bytes in whatever order the page's store gives them; the fixture, a chain, is in
> that order. The notes' shape is written out in the file's first comment: {store, account, counter, kept, docs}, a
> conversation's note {number, dirty, ids, lastModified, changed, row, deleted} and a group's {number, dirty, row}. In a
> join a message's children are the kept side's list, then the other side's additions, less any message not kept, so
> that no child names a message that is gone. `currNode` is this device's, as section 5 says, except where that message
> was deleted on another device and is removed here: then the Mac's, when it is kept, so that the page is never left on
> a message it no longer has (the reading that keeps the conversation shown). In applying a pull: a conversation here
> with no note at all is taken as changed throughout, its row and every message, and joined, never overwritten; rows the
> notes do not know mark the conversation as changed before the choice between join and overwrite, so they are joined,
> and kept in the tree; a document of a conversation deleted here and not yet sent is not applied, so that the deletion
> wins, as section 5's 410 has it from the other side; a group with changes here keeps its row by the row's rule and is
> sent. The start's compare covers conversations, as section 5 does: a group's change is the watcher's alone. `fit`
> takes the three tables exactly, so one table more is `table` too; the marker's form is an object whose `completed` and
> `failed` are lists of strings, its `version` and `lastRun` not read. The address: b12359's own routes (`#/`, its
> query, `#/settings`, `#/models`, `#/search`, `#/mcp-servers`, read from the page's bundle) are none; `#/chat/<id>`
> with an id the Mac's store takes is that conversation; anything else is the form the script does not know.
> `reduce` gives each row's last change by id alone; a put's row and a delete's conversation are the wiring's to find.
> `outbox` was added so that a conversation kept from another account can be tested as never sent (section 5a).
> **For 6c and step 7:** `au_history_on` (bash) still reads `history/off` alone; once it reads `history/page`'s
> `listed` too, `auster pair` asks no number while the page is not listed (section 5b, "While history is off"), as the
> plan's "For steps 5 to 7" above expects at step 6; no test of 6a's asks it. `door/history.js` holds 6b's pure parts,
> and 6c adds the wiring around them in the same file, behind the same hook, so that T207 keeps running them as they
> ship; `door/history-pages` is remade by a green `phone/test` each time the script changes (T205, T0), as 6b's was.
> What the wiring must bring to the parts: the script's own writes into `LlamaUi` (a pull applied, a join's result) are
> not changes here, so the watcher must not count them; `reduce` names messages, and the wiring maps each to its
> conversation (a put's row carries `convId`, a delete's key is looked up before the call runs) to set that
> conversation's `changed` and `dirty`; `stays` takes {account, household} for each side, built from the state, whose
> household form carries no account; `fit`'s `db-missing` and `started`'s `false` become `unfit` only 30 seconds after
> the page loaded; `opened`'s null is `address` only while the page shows a conversation. And one limit of the pure
> parts: an edit in place made while no script watched (history off, or a page not listed) is found at the start only as
> a later `lastModified`, which marks the conversation's row and no message, since the notes keep no message's content;
> sent, the whole document carries it, but if that send is refused as stale and joined, the Mac's copy of that message
> wins. The idle script is a constant in `door/chatpage.go`, not a file, so that it needs no line.
> `docs/api.md`'s section and `site/pages/remove.html` wait for step 9.
> **Step 7** in four parts, each green with its mutants seen red before the next. **7a** (the install's and the update's
> part) in `d33d7f4`: `au_history_prepare DOOR ANEW` (`common/auster`), run by `au_door_prepare` last, after `au_door_more`
> for a `door/` reused and before the rename for one made anew, so that a run stopped there makes `door/` anew again. It
> makes `history/` when it is missing; moves into `history/restored/`, by one `mv` each, every account folder whose
> account has no record in `door/accounts/` (every one when `door/` is made anew); writes a new `history/id` when `door/`
> is made anew or there is none, after every move; and makes each person's account folders with their `name`. Section 5a's
> words are said by `au_update_programs` when that run made `history/` (`AU_HISTORY_MADE`). T204 rewritten
> (`t204-history-update.sh`: a first install, the v0.2.0 `door/`, a folder set aside at an update, a restored Mac, a stop
> part way), T202's Time Machine clause; mutants T202j and T204d to T204i (T204b's pattern follows the new line). **7b**
> (HD19's offer) in `c81d5d4`: `auster account add` asks it after everything that can refuse and before the id is minted,
> so after HD17's yes for `auster pair NAME` and the new name at whose device, which both make the account with it;
> `au_restored_find` (the newest folder of that name, by the newest file in its `c/`, and that file's day) and
> `au_history_take` (one rename, `seen/` emptied, `name` written again, missing folders made). T195's clause
> (`t195-history-offer.sh`) and T204's (`t204-history-offer.sh`); mutants T195q to T195s and T204j to T204m. **7c**
> (`auster status`) in `112659d`: `au_status_devices` says, once `history/` is there, for each person's account whether
> its conversations are carried, and after each device's line its part (`au_device_history`): declined, confirmed with the
> day it last carried any (`history/<account>/seen/`), waiting for its number, or for a household device waiting to be
> moved, and to whom; under a device, the sentence for its `unfit` code with the line's day (`au_unfit_read`,
> `au_device_unfit`); then `au_status_history`: switched off, or the page's sentence, and what `history/restored/` holds.
> T196, new (`t196-history-status.sh`, mutants T196a to T196d); T200's clause (T200j); T204's on the restored sentence.
> T142's list of accounts gains the two new lines, since an installed Mac now has `history/`. **7d** in `c45d10b`:
> `phone/test`'s `hrestored`, "The Mac went back"'s restored half (`mac_step`, `mac_restored`, `mac_offered`), with
> mutants `hrestored-a` (the folder given empty on a yes), `-b` (a no that still gives it) and `-c` (the restored
> folder's marks dropped), each seen red on an iPhone.
> **Where the plan says nothing, at step 7, read so that no conversation is lost:** each set-aside is one rename, after a
> check that `history/` and the folder are on one disk, so never a copy and a delete; the set-aside stops at the first
> folder that cannot be moved, the update then stopping with exit 3 and its words, each folder whole in one place and
> `history/id` as it was, and the next run moves the rest and writes the new id (shown in T204, a folder made 0500). A
> folder whose id is already in `history/restored/` is left where it is, never written into or over. On the offer's yes
> the folder is renamed, its `seen/` emptied and its `name` written before the account's record; an account that then
> cannot be made renames it back to `history/restored/<old id>/` (its `seen/` stays empty and its `name` has the label
> as typed), and is never deleted; when that rename cannot be made it stays in `history/` under an id no account has,
> and the next update sets it aside. The name is matched as `au_account_find` matches a label, and a `name` that is no
> label is never offered; a folder with no file in `c/` ranks oldest, and two alike go by their ids' order. In `auster
> status`: a person's account whose folder is missing says so; a household device's line says nothing of history unless
> it waits to be moved; one folder set aside is "1 earlier account"; with no name to print, the sentence ends at
> `history/restored` and leaves out the offer's sentence, since nothing would be offered; a name is printed once,
> whatever its case; `history/off` comes before the page's sentence, as in the front door's order. T200's clause sources
> `au_status_history`, since T200's fixture has no installed Auster; the whole command's words are T196's. T195's and
> T204's new clauses are files of their own beside step 4's. **The row's mutant "the restored folder's marks dropped, so
> that a deleted conversation shows again"** cannot show on the device, which arrives empty and holds nothing to show
> again: it is red in `hrestored` by the mark looked for in the new account's `x/`, and in T204 by the changes list.
> **Runs, step 7:** each part's tests and mutants as it was built (7a: `tests/run.sh --mutants 202 204`, 19 red, 0 not;
> 7b: `--mutants 195 204`, 31 red, 0 not, and T204m, red; 7c: `--mutants 196 200`, 14 red, 0 not, and `--mutants 142`,
> 7 red, 0 not; 7d: `phone/test --mutants hrestored`, 3 red, 0 not). On `c45d10b`: `tests/run.sh 142 195 196 200 202
> 204`, 9 files, 0 failed (exit 0); `tests/run.sh --mutants 142 195 196 200 202 204`, 63 red, 0 not (exit 0);
> `phone/test` whole, 530 checks, 0 failed (exit 0), beside that mutant run, then, alone, `phone/test --ipad` whole,
> 530 and 0 (exit 0), each printing the line already in `door/history-pages` (`48ac08bf…  f121c87d…`), since
> `door/history.js` did not change; and, last and alone, the whole `tests/run.sh`: 279 files, 0 failed (exit 0), T283 among them.
> **Verify against:** `common/driver.sh` (`AU_DOOR_MORE`, `au_door_more`, `au_door_prepare`), `door/history.go`,
> `door/history_test.go`, `door/records.go` (`lookup`, `accountOf`, `kindWord`, `forget`), `door/routes.go` (the history
> case, whoami's move, `other-account`'s `from` and `to`, the pairing's `pin`), `door/pair.js`, `door/main.go`
> (`--history-test-limits`, the sweep), `tools/mint-id`, `common/auster` (`AU_RE_HISTID`, `au_root_check`,
> `au_newer_records`, `au_cmd_account_add`, `au_history_folders`, `au_cmd_account_remove`, `au_cmd_device_revoke`,
> `au_device_account`, `au_devices`, `au_device_forget`, `au_cmd_history_restore`, `au_cmd_history_off`,
> `au_cmd_history_on`, `au_remove`, `au_cmd_pair`, `au_history_on`, `au_number`, `au_whose`, `au_cmd_device_confirm`),
> `tests/history-helpers.sh`, `tests/door-helpers.sh`, `tests/door-js.js`, `tests/fixtures/history/`,
> `tests/t82-key-revoke.sh`, `tests/t176-door-scripts.sh`, `tests/t178-pair.sh`, `tests/t192-history-account.sh`,
> `tests/t193-history-stale.sh`, `tests/t194-history-number.sh`, `tests/t195-history-pair.sh`,
> `tests/t197-history-deleted.sh`, `tests/t198-history-accounts.sh`, `tests/t199-history-names.sh`,
> `tests/t202-history-root.sh`, `tests/t202-history-log.sh`, `tests/t203-history-off.sh`,
> `tests/t204-history-update.sh`, `tests/t206-history-go.sh`, `tests/run.sh` (`AU_TEST_GO`), `docs/conventions.md`
> (section 2), `tests/stub-engine.pl` (`page_of`, `real_page`, `full_chunk`, `/health`), `tests/t290-stub-page.sh`,
> `phone/test` (`door_copy`, `door_build`, `page_line`, `pair_start`, `--mutants`, `sim2`, `page_unpack`, `on2`, `js`,
> `answered`, `ui_config`, `stub_page`, `model_up`, `t_rows`, `t_two`, `--rows`), `phone/page.pl`, `phone/rows.js`,
> `phone/Auster/TestWays.swift` (`js`), `phone/mutants/newcode-c`, `rows-a` to `rows-e`, `two-a`; for 6a,
> `door/engine.go` (`pagePolicy`, `pageMax`, `rootKey`, `asRoot`, `takesGzip`, `root`, `withLine`), `door/chatpage.go`,
> `door/chatpage_test.go`, `door/sw.js`, `door/history.js`, `door/history-pages`, `door/routes.go` (`/sw.js`,
> `history.js`, `/`), `door/history.go` (`stateOf`, `put`, `histWords`), `tests/t200-history-page.sh`,
> `tests/t252-door-props.sh`, `tests/fixtures/pages/`, `tests/t00-fixtures.sh`; for 6b, `door/history.js`,
> `tests/door-js.js` (`history`, `history-bare`), `tests/t207-history-script.sh`, `tests/mutants/T207a` to `T207aa`;
> for 7, `common/auster` (`au_history_prepare`, `au_cmd_account_add`, `au_restored_find`, `au_history_take`,
> `au_status_devices`, `au_device_history`, `au_unfit_read`, `au_device_unfit`, `au_status_history`),
> `common/driver.sh` (`au_door_prepare`, `au_update_programs`), `tests/t204-history-update.sh`,
> `tests/t204-history-offer.sh`, `tests/t195-history-offer.sh`, `tests/t196-history-status.sh`,
> `tests/t200-history-page.sh`, `tests/t202-history-root.sh`, `tests/t142-status-words.sh`, `phone/test`
> (`t_hrestored`, `mac_step`, `mac_restored`, `mac_offered`), `phone/mutants/hrestored-a` to `-c`.
>
> **Step 9, the documents (2026-12-22),** written from the code as built, each sentence read against it. The guide:
> `site/pages/devices.html` (the number, a device paired again, where conversations are kept, a lost device,
> `auster history off`, a restored Mac), `remove.html`, `privacy.html`, `use.html`, `help.html`, `index.html` and one
> sentence of `install.html`; nine `history-` rows and `privacy-on-mac` in `docs/plans/site.md`, section 9, and
> `site/pages.tsv` (T148). Beside it: `docs/api.md`, section 9; `docs/plans/backup.md`; `docs/conventions.md`,
> section 2; and in `docs/plans/app-store.md` one bullet of the listing, proposed for the owner and changed nowhere.
> **Where the code differs from this plan, the documents follow the code:** (1) section 5's table gives no `pin` to a
> device whose record has `self`; the door has no such test, since this Mac's own browser is on the loopback listener,
> where no history path answers, so `docs/api.md` does not name `self`. (2) The guide gives a conversation's limit as
> "about 33 MB" (32 MiB in `door/history.go`), and does not name the limit on a group.

## 1. Why, and what decides

Owner, 2026-12-10: "a users history should carry over between devices on the server". Today each device keeps its own
conversations and the Mac keeps none (section 3). A question asked on the phone is not there on the iPad.

**What decides is the ease check** (section 10, criterion 6): someone who is not the owner starts a conversation on one device
and goes on with it on another, from what the screens say alone. A design that passes every test and fails this is not released.

**And it must fail loudly.** The Mac's side is Auster's own. The device's side leans on a chat page that llama.cpp's people
change as they please. When their page changes in a way this design does not know, history must stop carrying over and say so at
the Mac, before any household gets that engine. It must never carry over wrongly, or damage what a device holds.

## 2. What it is

Each person's conversations are kept on the household's Mac, by their account's id. Every device paired to that account, and
confirmed at the Mac (section 6), shows them. A conversation made, renamed or deleted on one is made, renamed or deleted on the
others. Devices paired for the household, with no person named, stay as they are today: each keeps its own (HD3).

Three parts:

1. **A store on the Mac,** in the front door: one document for each conversation, by account, with a number that rises at every
   change. It is Auster's own envelope around the page's rows (section 4 says what that is worth), and it is where a client of
   phase 7 and the memory plan's night work will read (`docs/plans/local-layer.md`, M4a, M4b).
2. **A small script of Auster's,** which the front door adds to the engine's chat page. It keeps the page's own store on the
   device in step with the Mac's. It is the part that leans on the page, so it works only in a page it was tested with
   (section 5, "Only a page it knows").
3. **A number at pairing,** shown on the device and typed at the Mac, before a device may read an account's history.

The chat page stays the engine's own. The app for iPhone and iPad stays as thin as it is (`phone-app.md`, section 2): it shows
whatever the Mac serves at `/`, and the script comes with that page. Auster's app on the Mac, when it is built, is one more
such device (`mac-app.md`, MW14; section 6).

## 3. What is known, and what is measured first

**Read in the page's own code, build `b12359`** (its JavaScript, 9.8 MB unpacked, from the engine's library file):

- **The store.** One IndexedDB database named `LlamaUi`, through the Dexie library, with three tables: `conversations` (key
  `id`; also `lastModified`, `currNode`, `name`), `messages` (key `id`; also `convId`, `parent`, `children`) and `groups` (key
  `id`). Ids are the browser's own random UUIDs. A conversation's messages are a tree: each names its parent and its children,
  and the conversation names the leaf being shown. Dexie's version is 2, so the database's native version is 20.
- **Attachments are inside the message's row,** as base64 text. So a conversation with a 10 MB photo is a row of about 13 MB.
- **The page reads the list of conversations when it starts,** and after its own import. Nothing in it watches the store. So
  rows written under a running page do not show until the page is loaded again (seen, HM3).
- **How the page writes.** Its Dexie writes with `put` and `add`, and deletes with a `delete` call for each key. Its `modify`
  reads keys and rows and writes them back with `put`; it uses no cursor to write. The page's own code calls no `clear()` on a
  table and no `deleteDatabase` (HM1).
- **The page's start leaves a marker:** localStorage `LlamaUi.migration-state`, `{version, completed, failed, lastRun}`,
  written after each of the migrations, twelve as of `b12359` (HM1).
- **The page saves an answer at its start and at its end, with none between** (HM1). With the engine's real stream the
  start is more than one write: `completionId` and `model` each add one (`docs/history.md`, HM1).
- **The open conversation's id is in the address:** `location.hash` is `#/chat/<id>` (HM3).
- **A photo is kept whole.** The page makes a picture smaller only when it sends it to the model, and only when its setting
  `maxImageMPixels` is set; Auster sets none (HM4).
- **Export and import.** One conversation is exported as a `.jsonl` file: a line for the conversation, then a line for each
  message. Several are exported as a ZIP of those files. Import takes either, or the older JSON, and **skips any conversation
  whose id it already has**: it adds whole conversations and never brings an existing one up to date.
- **The store has already changed under its users.** The page runs migrations of its own at each start, twelve as of
  `b12359`. One copies the
  whole database from its earlier name, `LlamacppWebui`, and runs only while `LlamaUi` is empty. One rewrites every stored
  message from an older form. The `groups` table came in the store's second version.
- **A service worker keeps a copy of the page** on the device, the page at `/` among it, and serves that copy before asking the
  Mac. It was seen doing so in macOS's web view (`docs/phase-4.md`, M9, the last row of the Mac's table) and in Safari (HM2).
  **The app for iPhone and iPad has no worker at all** (HM2): its web view offers none, so every load there asks the Mac.
  In `b12359` the worker's file is `sw.js`, which names `./` once, with a revision beside it. It takes over only when the page asks it to or when
  nothing uses the old one, and it keeps nothing under `/auster/` (HM2).
- **This and the next two points are `b12359`'s, and hold for no build from `b12475` on** (read on llama.cpp's pages by
  the sixth pass, 2026-12-20, not measured by Auster). Pull request 32463, merged 2026-11-17, moved the page to
  SvelteKit's own service worker: the worker's file is `service-worker.js`, the `workbox-b3c04f83.js` beside it is gone,
  and upstream's own `sw.js` became a worker that unregisters itself and loads its windows again. So section 5's design
  for `sw.js` is `b12359`'s alone. It is measured again, as HM6 was, against the page of the first later build a recipe
  is to pin, before that recipe moves (below, "Still open").
- **The page tells of a new version itself.** It checks `sw.js` once a minute, and when it has changed it shows "Update
  available", "A new version is available. Reload to update." and a **Reload** button. Reload loads the new page at once,
  and text being typed is lost (HM2).
- **The page's worker can be taken away without that prompt** (HM6). A `sw.js` whose `install` deletes every cache, calls
  `unregister` and then fails, shows no prompt, loads nothing again and keeps typed text, in Safari and in macOS's web view.
  WebKit keeps the old worker's record, with no copies, until the page is once loaded again in place; until then it passes
  every request to the Mac.
- **The engine serves `/` only gzipped.** Asked without `Accept-Encoding: gzip`, it answers 415. It sends no
  Content-Security-Policy. **The front door adds one to every file of the page** since 2026-12-14
  (`docs/plans/photos.md`, section 7; `pagePolicy`, `door/engine.go:35`, set in `rewrite()` at `:372`): `script-src 'self'
  'unsafe-inline'; worker-src 'self' blob:`. And it passes `/` on as the engine sent it, gzipped: `rewrite()` refuses a
  compressed answer only for the three it reads whole, `/props`, `/v1/models` and the lookup (`:385`).
- **Kept answers are each device's own** (`docs/api.md`, section 6; the prefix at `door/routes.go:231`): an answer still being written when a
  device leaves can be picked up again by that device, not by another.
- **The door takes the engine's reuse counts out of every answer** (`door/reuse.go`, `cleanValue`: of `timings` only the
  writing speed stays). So a row the page saves through the door differs from one saved straight from the engine, and
  any comparison of rows is made through the door (HM5).
- **The door answers for itself while the engine is away** (`docs/plans/give-way.md`, section 6): when another program
  holds the memory the engine needs, the door answers a chat and the page's files with 503 `no_room`, and `/health`
  with 503 too.

**Read on llama.cpp's public pages on 2026-12-11** (`github.com/ggml-org/llama.cpp`):

- Storing conversations on the server was asked for and closed as not planned (issue 16131, closed 2025-11-13: "we aren't
  planning to implement any server-side storage directly in the core WebUI app"). Issue 16604 asked the same; its author
  closed it as completed on 2025-10-17, and the maintainers' answer in its comments is the same in substance. A request for
  several users in the page was closed as not planned too (issue 21649).
- **Then the web UI's own maintainer drafted it** (pull request 31361, opened 2026-10-29): the page's store behind an adapter,
  and the server keeping one JSON file for each conversation, `{rev, conv, messages}`, where a write based on an old `rev` is
  refused with a 409. It was closed unmerged on 2026-11-12, the day before `b12359` was published. `b12359` holds none of it.
  Its text says that anyone who can reach the server can read what is stored, and that each browser chooses the storage once,
  in the page's settings.
- **Upstream is moving in exactly this area, and has not settled** (read again on 2026-12-20, by the sixth pass). The
  maintainer's own copy of the repository, `allozaur/llama.cpp`, had a successor to 31361 (its pull request 224, opened
  2026-12-10), which kept sessions on disk and in step with every browser. It was closed unmerged on 2026-12-16, its
  branch kept. So the page keeping its history on the server is further off than it looked on 2026-12-11 (section 4, C).
- **The rename would be a quiet break, not a loud one.** The same copy's pull request 217, still open, renames
  conversations to sessions. Its text says the rows stay in the `conversations` store with its old index, that the
  label is written under both `title` and `name`, and that a migration is added. So no check of names would see it:
  only the real-page tests would (section 4).
- **Two more open pull requests of upstream's touch what the script leans on:** 34711 (the page's settings and MCP
  servers kept in a file by the server) and 34837 (an agent mode whose conversations are kept in step over a WebSocket,
  with nothing in its text that keeps one user's from another's). Neither is merged.
- **The store at `b13550`,** the build read on 2026-12-20: the same database, tables and keys as `b12359`; rows gained
  only optional fields. Read on upstream's pages, not measured: a recipe that moves to a later build has its page
  measured by the real-page tests, as section 4 says of every build.
- The page's store goes on changing: its handling of the message tree and of `lastModified` was reworked (pull request 26278,
  2026-07-30). Pull request 32032 was merged on 2026-11-16, after `b12359`; its text says that no application code
  changes and no flag, option or setting is renamed, and that the page is called Llama Chat from then on, in the
  documents, the help text and its package's name.
- **A newer page can send a conversation out of the house.** The page gained a button that shares a conversation to a
  dataset at Hugging Face, in every build by default since pull request 34178 (merged 2026-12-09). `b12359` has none of
  it. Before any recipe's engine moves past `b12359`, `connect-src 'self'` joins the door's policy on the page, whether
  or not history is built by then: issue 7 of `macaiport/auster` holds it.
- A report that attaching a video emptied a browser's whole store was closed unanswered (issue 27627).

**Known of the Mac's side** (`door/`, `common/auster`): section 7 lists it where it changes.

**Measured first, before the build's first commit: done on 2026-12-11,** by tool, on the development Mac, with throwaway
scripts (`scripts/history/`) against `b12359`'s page, through the committed front door's HTTPS listener wherever the door
forwards what is asked. The results are in [`docs/history.md`](../history.md), and section 12 has what each answer changes.
The table below is the measurements as they were run, after the check of 2026-12-11 corrected them, each with its answer.

**Still open, and when:** how often iOS ends the page's web process in the background, which only use will tell.
(A photo and a PDF under the door's policy with `connect-src 'self'` joined: done, 2026-12-21, section 5. HM4 on the
owner's iPhone: done, 2026-12-21, below. HM3's two seconds on the owner's iPhone: done, 2026-12-23, in criterion 5's session, section 10.)
**For a build from `b12475` on,** before a recipe moves to it: HM6 again, against that page's own worker
(`service-worker.js`), and what the door answers for each of the two names.
**HM6 left three things unmeasured:** a real iPhone's Safari, and how long the old worker's record lingers there in ordinary
use; Safari on the Mac, where the owner's own is not used, and macOS's web view stands
for it; and an engine update that renames the page's files. The first two are a browser's, and wait until a browser is
again a household's way in (section 13); the third is HM6 measured again when a recipe's engine is to move (above).

| | Measured | Where | Decides |
|---|---|---|---|
| HM1 | **Whether watching sees exactly what the page does.** For each action below, the three tables are copied before and after. The watcher runs in the page's own world, loaded by a `<script src>` straight after `<head>`. Its log of (table, id, write or delete) must equal the difference: none missed and none extra. An extra delete is the dangerous result. Actions: the page's start with its twelve migrations, and its start from the old database; merely opening a conversation; a new conversation; an answer as it is written, where "often enough" is a write of its row at least every 3 seconds; an edit; a new try; a rename; a pin; a group; one conversation deleted; all deleted; an import, and one of 80 messages; and as guards, which the page's own code does not do: an aborted transaction, a delete by key range, a cursor's update and delete, `clear`, `deleteDatabase`. The video of issue 27627 is tried once at each of two sizes. Three ways are measured side by side: watching IndexedDB's own calls; comparing sums of rows; and Dexie's `BroadcastChannel` named `x-storagemutated-1` with the window event of the same name, which pass when their key sets, resolved by one read after the commit, cover the difference. Also: the signal that the page's own start has finished. **Answer: watching the calls passed every action in both WebKits; the channel missed every guard that wrote or deleted (four of five); the start's signal is `LlamaUi.migration-state`; the page does not save an answer while it is written; the video did not empty the store** | macOS's WebKit and the simulator's; both passed | How the script learns what changed, and when it may first write (section 5) |
| HM2 | **A device that already holds the page's service worker and its copy of `/`.** First: whether each kind of web view has a worker at all. The Mac's change is the one section 5 planned when this was measured (HD16 has since replaced it), `/` with the script's line and `sw.js` with the one revision beside `./` replaced, served together to a device holding `b12359`'s unchanged worker. Openings are counted until the device runs the new page: cold launches, where a pass is at most two; and, told separately, the app brought back to the front with its web process alive, and after that process was ended. The page's own "new version" prompt is recorded: its words, and what its button does while text is being typed. And: the worker keeps no copy of `/auster/v1/history.js` or of any answer under `/auster/v1/history/`, by reading `sw.js` and by one request. **Answer: the phone app's web view has no worker and runs the new page at its first cold launch; Safari and the Mac's web view at the second; none when only brought to the front with the page alive; the page's prompt shows within about a minute where there is a worker, and its Reload loses typed text; the worker keeps nothing under `/auster/`** | The app's web view in the simulator; the simulator's Safari, counted from the server's requests; a macOS `WKWebView` with a store of its own, which is what Auster's app on the Mac will hold (`mac-app.md`, MW14). The owner's own Safari is not used | How the script reaches devices paired before this release; what Auster does about the page's prompt (HD16) |
| HM3 | **Rows written by the script, then the page loaded again.** Each kind shows whole, opens, and takes a new message: a plain conversation; one with an attachment; one with a branch whose `currNode` is off the default leaf; a group; a pin. Then: pull into the conversation that is open, do not reload, and edit a message (the page's edit and delete paths build `children` from memory). Then: a device that has never opened the page, where the script must make no database. All of it with `Content-Security-Policy: connect-src 'self'` on the page, and the page's own features tried once each under it. And the time from opening to the list showing, since a pull with news means a second load; in the simulator a fail is decisive and a pass provisional. **B is dropped** if a written row does not show whole or cannot take a message, if the unreloaded edit damages a conversation and no rule of the script's can prevent it, or if the script cannot avoid making the database. A slow second load, or a page feature that needs a wider policy, changes the design and does not drop B. **Answer: B stands. Every kind showed whole and took a message; a new message and an edit after an unreloaded pull kept both branches; the page's delete of a message also deleted what the pull had written under it, which one rule prevents (section 5, "Applying a pulled document"); no database before the page; no violation of the policy; the list in 140 to 210 ms** | macOS's WebKit and the simulator's | Whether the design stands at all (section 14) |
| HM4 | **Size and time.** A conversation with a photo of about 10 MB (the door takes no chat request over 16 MiB, `door/engine.go:23`, its history included, so a second such photo on the same branch cannot be sent, nor a 20 MB video at all); two branches with such a photo each, about 27 MB, then ten short messages on one branch, since each save sends everything again; and three branches, about 40 MB, which the limit must refuse. First: whether anything makes a photo smaller before it is kept. "Fits" means that the page's web process makes the document and sends it to a throwaway path without being ended, and the page still answers a tap. Also the longest block of the page's main thread. **Answer: nothing makes the photo smaller; every case fitted, in both WebKits, with a longest block of 55 ms; each of the ten later saves sent 26.9 MB again; 32 MiB takes two photos and refuses three. On the owner's iPhone (2026-12-21, a page of its own in Safari on the home Wi-Fi, `hm4-phone.py`): every case fitted and the page's process was never ended; a 26.9 MB save took 0.8 to 1.2 s, in the background, with a longest block of 46 ms. Whole documents stay** | macOS's WebKit and the simulator's, where a fail is decisive and a pass provisional: they have the Mac's processor and memory. Then the owner's iPhone, in Safari, for the pass | Section 5's size limit, and whether rows travel apart |
| HM6 | **Whether a worker of Auster's own, answered for `sw.js`, takes the page's worker and its copies away without showing the page's prompt or loading the page again** (HD16). From a device holding `b12359`'s worker, with the page open and text typed: 135 s watched, past two of the page's checks; the open page used; four cold openings and one reload in place; `/` changed again; the Mac out of reach. Four workers: A, `skipWaiting` then unregister on `activate`; B, `install` deletes the caches, unregisters without waiting for it, and fails; Bw, B waiting for the unregister; C, an empty worker that stays. **Answer: B passes in both places. A loads the open page again and loses the text; C shows the prompt and keeps the copies; Bw stays "installing" for good. The phone app's web view asked for no `sw.js` and was not touched** | The simulator's Safari and a macOS `WKWebView` with a store of its own; the app's web view checked | What the door answers for `sw.js` (section 5) |
| HM5 | **Whether `phone/test` can drive the real page with no model.** When this was measured the suite's stub engine served only `/` from a file and streamed only `delta.content`. (Since then it answers for the page's files, each gzipped, though with a stand-in for all but `/`, `tests/stub-engine.pl:208-212` and `:311-317`; and its stream carries `timings`, `:119-127`. Section 7 says what is left.) So: what it must serve (the page's folder: `/_app/immutable/*`, `sw.js`, `workbox-b3c04f83.js`, `manifest.webmanifest`, each gzipped with its ETag); which fields its stream must gain; then whether the page starts and takes a stubbed answer, a tool can type into the real page, press its button and read its list, and the rows match a real model's. **Answer: yes to serving and driving, through the front door, in both WebKits; the rows have `b12359`'s fields once the stream carries `id`, `model`, `timings` and `reasoning_content`. The comparison with a real model's rows is open: no model small enough is on the development Mac. It is made through the front door, which takes the reuse counts out of `timings` (`door/reuse.go`), and is part of step 5. The file list is `b12359`'s: `workbox-b3c04f83.js` and `sw.js` are gone or changed from `b12475` on. At step 5 (2026-12-21; `docs/history.md`, HM5), Magistral Small on the CPU, through the front door with the household's UI config, answered without reasoning, and its rows were the stub's field by field, types and order included, as were its rows with reasoning, asked without the system prompt; the shared fixture gained the system prompt's row and the door's `timings`** | macOS's WebKit and the simulator's | Whether the real-page tests run at every `phone/test`, or only with a real model |

## 4. How history gets to the Mac and back: the choice

Four ways were weighed. The first two are the task's own; the others came from the reading.

**A. A chat page of Auster's own, keeping history on the Mac.** It depends on nothing of the engine's page: only on the chat
API, which is stable. But it is a client, and the owner put the clients after the server (`SPEC.md`, "The server before the
clients", and phase 7). It must do everything a household does on the page today: an answer as it is written, stopping it,
Markdown and code, photos and files, trying again, a kept answer picked up, the phone's screen, VoiceOver, dark mode. The
engine's page is 9.8 MB of code for that. Even a small one is weeks, and it would lose the page's handling of PDFs and sound.
The app's tests of the page's calls would be written again (`phone-app.md`, section 11), and so would the guide. And it would be
auster.chat built in a hurry, before the design it is to stand on has held through a release.

**B. The engine's page kept, with a script of Auster's that keeps its store in step with the Mac.** Smaller than A, but not
small. The draft said days. After the review it is: the store and its paths, which every way needs; the script with its joining
rule; the list of tested pages and its gate; the page's service worker; and a second device in `phone/test`. HM1 and HM3
took nothing off that list, and added one rule and one lean on the page's address (section 5). Its
weakness is the one `SPEC.md` names: the script reads and writes a store that someone else owns, and that store has changed
(section 3). How it would fail when the page changes:
- *The database's name, a table or a key changes:* the script finds no store it knows. Told at once, on the device and at the
  Mac, since the script checks before it does anything (section 5).
- *A row's meaning changes with its shape unchanged,* as `lastModified` did: no check of shapes sees it. Only a test that drives
  the real page sees it. The open pull request that renames conversations to sessions would be this kind: it keeps the
  store's name and moves the label to another field (section 3).
- *The page keeps more in memory, or reads its store differently:* what the script wrote does not show, or the page writes over
  it. Again only a test with the real page sees it.

  **Does the pinned, tested update make that loud?** As it stands, no: the update's test in isolation asks the engine a question
  and never opens its page (`docs/plans/v0.1.md`, D3.6, step 4). It can be made to. The script works only in a page whose sha256
  is on a list in that release, beside the sha256 of the script itself, and a line goes on the list only after the real-page
  tests passed with that page and that script (section 5). The release gate refuses a recipe whose engine serves a page not on
  the list, and a household's update refuses such an engine in its isolated test. Then a changed page stops the project's next
  release, on the development Mac, and reaches no household.

  **What it costs, counted honestly.** Every new engine build means running the real-page tests against its page, and so does
  every edit of the script. When they fail, the script is mended before a recipe can move to that build. Upstream is working
  on this very part of the page (section 3), so that cost should be expected at most builds for a while, not at a rare one. A
  household is never the one who pays it; the project's next release is.

  *A variant, weighed and set aside:* the app could put a loader into the page itself, in place of the front door doing it. It
  would leave browsers without history, and it would tie the script's line to App Store releases, which is the slowest thing
  to change when a page breaks.

**C. Waiting for llama.cpp.** If the maintainer's draft is merged, the page itself would keep its history on the server and move
a browser's conversations in. The front door would answer the draft's storage paths itself, by account, as it already answers
`/tools` itself (`door/routes.go:242`), and Auster would need no script. But it was refused outright once, and drafted
and closed unmerged twice since (2026-11-12 and 2026-12-16, section 3); it has no date, and is further off than when
this was first weighed. The owner asked for history right after v0.2.0.

**D. Catching conversations at the front door as they pass.** Every chat request carries the conversation so far, so the front
door could keep a copy with no knowledge of the page. That gets history to the Mac, where the memory plan's night work reads
conversations (`local-layer.md`, M4b: "Night work already reads conversations, locally"). It does not get it back onto another
device's page, which is the half the owner asked for.

**Recommended: B, built so that A and C come cheaper later** (HD1).

- The store on the Mac and its paths are built once and stay: the script uses them now, and auster.chat uses them in phase 7.
  A document is close to the shape the draft chose, `{conv, messages}` as the page's own rows, with a number that refuses a
  stale write. So the server comes first, as the owner ordered it.
- **What the store is, said plainly.** It is Auster's envelope around the page's own rows. The envelope is Auster's and stays.
  The rows inside are the page's, in the form of the page that wrote them, which is why each file records that page's sha256
  and the database's version (section 5). A reader other than the page, such as a client of phase 7 or M4a's night work, needs
  a translation from those rows. Answering llama.cpp's draft (C) would need the door to read and write `rev` and `conv`, which
  it does not today. The store is built to make those possible. It does not outlast every page as it stands.
- The script is the part that will be replaced. It is kept small, it works only in a page it was tested with, and it is off
  by one command (section 10, rollback).
- **HM3 passed** (2026-12-11), so B stands; had it failed, B would have been dropped before anything was built (section 14).
- **The Mac's side first, the device's side chosen last.** The store, its paths and the number are the same for A, B and C, so
  they are built first. HM1 and HM3 have passed; B's script is chosen only once the Mac's side is done, with a fresh look at
  upstream (section 3). If it has merged a store on the server by then, C is the cheaper way and B is not built. As of
  2026-12-20 it has not, and the successor draft is closed.

This goes against one sentence of `SPEC.md`, item 12: "carrying them over needs a chat page that keeps them on the Mac". The
sentence's worry is right, and the list above is the answer to it. It is the owner's to accept or not (HD1).

## 5. The design

### On the Mac: the store

- **Where.** `history/` at the top of the data root, mode 0700, beside `door/` and not inside it: `door/` is left out of Time
  Machine whole (`common/driver.sh:338`), and whether history is backed up is its own decision (HD5).
- **The program is handed the place.** Its store of records is rooted at `door/` (`door/records.go:35`), so history gets
  a root of its own, made from the data root the program is already started with (`-data`, `door/main.go:102`). No new
  flag, and no change to the door's launchd file.
- **By account, for people's accounts only** (HD3). `history/<account id>/`, the id minted (`a` and twelve characters,
  `door/records.go:27`), and not a label. In it: `c/` for conversations, `g/` for the page's groups, `x/` for marks of what was
  deleted, `k/` for deleted documents kept for 30 days (HD6), and `seen/`; and one file of bash's, `name` (HD19, below).
  The household account has no folder. **Anything else in an account's folder is passed over:** the program lists only
  the five folders it knows, so a folder another plan adds (`s/`, for `docs/plans/summaries.md`) breaks nothing here,
  and travels with the account's folder when bash moves or deletes it.
- **Bash makes the folders; the program never does.** `auster account add` makes `history/<a>/` and its five folders. The
  installer and the update make `history/` and `history/id` when they are missing, and the folders of the accounts that
  exist (section 7, item 9). The program only writes a new file beside its place and renames it, into a
  folder that is already there. So a write in flight during `auster account remove` fails, and cannot bring the folder
  back; a request for an account whose folder is gone is answered 500 `failed`, and no folder is made.
- **The account's name is kept beside its history** (HD19; owner, 2026-12-20: "Offer it back"). `history/<a>/name` is a
  record of bash's own with one key, `label`: the account's label, written by `auster account add` with the folders, and
  by the update's step for the accounts that exist. The program does not read it. It is there for one use: after a Mac
  is restored, the folder that came back can be offered to the person of that name (below, "A Mac whose `door/` was
  made anew"). It is a label and names nothing: no path, id or lookup is made from it. No command of Auster's renames
  an account today; one that does writes this file again.
- **A file's name is the sha256 of the conversation's id.** The id is the device's own text, and the front door never makes a
  file that a request names (`front-door.md`, section 9a). An id is taken only when it matches `^[A-Za-z0-9-]{1,64}$`.
- **A file** is three parts. Line 1: `auster-history 1`. Line 2, the front door's own, keys and values with a tab between each:
  `id`, `number`, `device`, `time`, `page` (the sha256 of the page that wrote the document) and `dbversion` (the database's
  native version, 20 for `b12359`); the last two come from the PUT's own headers (below), since a device can be on any
  listed page. So a reader other than the page knows what it holds. Then the document as the device sent
  it, byte for byte. Written by rename, mode 0600. Like what the engine reads, it is not an `auster-record` (D3.1): a record is
  at most 4,096 bytes (`door/records.go:23`). A file of a newer format is never written over: a GET, a PUT and a DELETE
  of it are each answered 409 `newer`, and it is left out of the change list.
- **A document's shape, written out.** A conversation's document is one JSON object with two keys:
  `{"conv":{"id":"…", …},"messages":[{"id":"…","convId":"…", …}, …]}`. `conv` is the page's row of its `conversations`
  table as the page holds it; `messages` is every row of its `messages` table whose `convId` is that id, in any order,
  and may be empty. A group's document is the group's row itself: `{"id":"…", …}`. Both keys must be there; the Mac
  looks at nothing else. **One fixture holds this shape for both halves:** `tests/fixtures/history/` has a
  conversation's document and a group's, with the fields `b12359`'s page writes (section 3) and made-up words. The
  tests' helper (`tests/history-helpers.sh`) reads them, so T192 to T199, at step 3, put them to the store; T207, at
  step 6, has the script's pure parts make and read the same files; and step 5's comparison with the real page's rows
  (HM5) is where they are held to the page: from step 5, `phone/test`'s `rows` holds them there at every run. That
  comparison gave the conversation's document a row for the system prompt, which the page writes into every
  household's conversations, and the answer's `timings` as the front door passes them. So the Mac's half and the device's are not each tested against a stand-in
  of its own (the gotcha of 2026-12-09, "Two halves tested against stand-ins").
- **What the Mac reads in a document:** that it is JSON, how large it is, and its identity. The conversation row's `id` must be
  the path's id, and every message's `convId` must equal it; a group's `id` must be the path's. Anything else is refused. It
  reads no text, name or attachment. So one account's device cannot file a document under an id that is not its own.
- **One counter for each account.** Every write and every deletion takes the next number. A device asks "what changed after
  number N" and gets a list, each entry with its number and whether it was deleted. The counter and the list are held in
  memory, and rebuilt at an account's first use from the files' second lines and the marks, under the account's lock. So they
  survive a restart of the front door. The rebuild also removes the unfinished files an interrupted write left beside
  their place (`.<name>.new.<pid>`, as `door/records.go:73-80` names them).
- **A stale write is refused.** A write names the number the device last saw for that conversation. If the Mac's is
  another, higher or lower, the answer is 409 `stale` with the Mac's number, and nothing is written: a base above the
  Mac's number is a device that knows another store's numbers, and is told the same way. Of two writes at once, one wins: each account has one lock. A write with a base
  above 0 for a document the Mac does not have is answered 404, or 410 when a mark stands for it.
- **A write looks for its device once more.** The state is checked before the body is read (below), and a large body
  takes a while. So under the account's lock, before the rename, the program looks for the device's record again; when
  it is gone the write is dropped and the device refused like any that was revoked. A revoke so stays a revoke for a
  PUT already on its way.
- **A deletion is carried at once, and can be undone for 30 days** (HD6). The program renames the document from `c/` into `k/`
  and leaves a mark in `x/`. In `x/` and in `k/` a file's name is `<kind>-<sha256>`, `c-…` or `g-…`, so that a
  conversation and a group whose ids are the same text cannot meet. A mark is a record (`auster-record 1`) with four
  keys: `kind` (`c` or `g`), `name` (the id's sha256), `number` and `time` (the deletion's, in seconds). It does not
  hold the id. A DELETE of a document already deleted is answered 410 with the mark's number. From then on
  no device is given the document, and each device drops the conversation at its next pull. The program removes a kept
  document 30 days after its deletion, by the mark's time and never by the file's own: a rename keeps the time of the
  last write, so a conversation last written 40 days ago and deleted today is kept 30 days more. Marks stay as long as
  the account does, so that a device that was away does not bring the
  conversation back. A deletion needs no base number: a deletion wins over a change made meanwhile. A group is deleted,
  kept, marked and brought back as a conversation is.
- **Bringing deleted conversations back** is the admin's, at the Mac: `auster history restore NAME`. It says how many of that
  person's conversations were deleted in the last 30 days, asks one yes, and writes a request, `history/<a>/back`, a file of
  bash's own: a record with one key, `time`. Bash counts by the marks in `x/` that still have their kept file, and opens
  no document. The program looks for the request once a minute, with its sweep of kept documents past their days, and
  unlinks it when done: each kept document goes back into `c/` or `g/` with a new number and its mark is
  removed, so every device of that person shows it again at its next pull. It brings back all of them, since no command of
  Auster's prints a conversation's name to choose by; the person deletes again what they do not want.
- **Nothing is ever deleted because it is missing.** A device that holds a conversation the Mac lacks sends it (section 5a).
  Only a mark deletes.
- **`history/id`** holds a minted id (`h` and twelve characters), made with the folder. A device keeps it, and so can tell this
  store from another Mac's or a new install's. The new kind `h` needs four things: `tools/mint-id` (its lines 5, 7 and 9), an
  `AU_RE_HISTID` in `common/auster`, the same pattern in `door/`, and a line in `docs/plans/v0.1.md`, A2.
- **Limits** (HD10). One conversation: 32 MiB, which HM4 found can be reached: it takes a conversation with two 10 MB
  photos on two branches and refuses one with three. A group: 64 KiB. One account: 2 GB, kept documents counted in it;
  20,000 documents, conversations and groups together, kept ones counted; 100,000 marks. And no write is taken while the disk has less than 2 GB free: a full disk would also
  stop the door's own records, pairing among them (`door/records.go:73-80`). Past any of them the write is refused with a code
  of its own, and `auster status` says so. The chat request's own limit stays 16 MiB (`door/engine.go:23`).
  **A deletion is not refused for a limit.** It moves a document from `c/` or `g/` to `k/`, and `back` moves it the other
  way, so neither changes the count. Kept documents are counted among the 20,000 because otherwise a device could PUT a
  small document and DELETE it over and over, each round leaving a file in `k/` and a mark for 30 days, with only the 2 GB
  to stop it (found at the build of step 3, 2026-12-20). So the marks of kept documents are at most 20,000. At 100,000
  marks the program drops the oldest marks whose kept document
  is gone. What that gives up: a device that was away since before such a mark was made can bring that one conversation
  back.
- **Who writes what.** Only the front door's program writes documents, marks and kept documents. It also writes three small
  things for `auster status`: `history/page` (the sha256 of the page the engine serves, and whether it is listed),
  `history/unfit` (below) and `history/<a>/seen/<device id>` (the day a device last carried anything, written at most hourly).
  Bash writes `history/` and `history/id`, the account folders and each one's `name`, `history/off` (section 10) and `history/<a>/back`, and it
  deletes an account's folder whole; and `history/restored/` (below, "A Mac whose `door/` was made anew"). In `door/`,
  five folders hold files named by a device's id (section 6). Bash writes `confirmed/`, `declined/` and `moves/`; the
  program reads them. The program writes `pins/`, and `moved/` by renaming a `moves` file into it; bash reads them. Each
  side may unlink the other's file, as bash already unlinks a device's record, and neither changes one. **A device's
  record is still written once, at pairing, and never again** (a second write could undo a revoke: section 6). Bash
  opens no document: it reads the marks, which are records, and files' names and times. That keeps `front-door.md`'s
  rule of two writers and no shared list.
- **The small files, each written out,** since the builder of the sixth pass had to make them up. Each is a record
  (`auster-record 1`, keys and values) unless said, written by rename, mode 0600:

  | File | Whose | Holds |
  |---|---|---|
  | `history/id` | bash | `id`, the store's minted id |
  | `history/off` | bash | `time`; that it is there is what counts |
  | `history/<a>/name` | bash | `label` (HD19) |
  | `history/<a>/back` | bash | `time`; the program unlinks it |
  | `history/<a>/x/<kind>-<sha256>` | the program | `kind`, `name`, `number`, `time` |
  | `history/<a>/seen/<device id>` | the program | `day`, as `2026-12-20` |
  | `history/unfit` | the program | Not a record: a device's id holds digits, so it cannot be a key. Line 1 is `auster-unfit 1`; then one line for each device, its id, the code and the time, with tabs between, the latest for each device |
  | `history/page` | the program | `page` (the sha256) and `listed` (`1` or `0`); built at step 6 |
  | `door/pins/<device id>` | the program | `pin`, four digits |
  | `door/confirmed/<device id>` | bash | `account`, the account's id |
  | `door/declined/<device id>` | bash | `time` |
  | `door/moves/<device id>` | bash | `account` and `end`, in seconds |
  | `door/moved/<device id>` | the program, by renaming the `moves` file | the same two keys; `account` is what is read |
- **The program's log says that a write failed, and not which file.** An error from the file system carries the file's
  path, and a document's file is named by its conversation; so `logs/door.log` gets the account's id and no error's own
  words (T202).
- **What `docs/plans/summaries.md` asks of this store** (its section 19), taken in now where it touches what is built
  here: unknown folders are passed over (above), so its `s/` can come later with no change to this plan's five; a
  summary would be held to the disk's floor and not counted in an account's limits, which this plan's counting already
  allows, since it counts `c/`, `g/` and `k/` alone. **Left for that plan's build, since nothing here makes a summary:**
  `s/` as a sixth folder made by `auster account add`, the install and the update; `history/summaries-on` and
  `history/<a>/summaries-off`; a summary unlinked under the account's lock at a write or a deletion; no job while
  `history/off` exists; and a "not again" mark removed when a kept document's 30 days end. That plan names the places
  in this one where each lands: the lock, the sweep, and the folder list.

### The paths

All but the script's own are under `/auster/v1/history/`. All are on the HTTPS listener only, and do not answer on the
loopback listener at all. Each needs a paired device's credential, as `/` does. The script's path, `/auster/v1/history.js`,
and `unfit` answer any paired device, whatever its state, a household's among them: the shared line is the script's
(section 5b), and an idle script must be able to say why. They are
additions to version 1 of the API (`docs/api.md`, section 7), and `docs/api.md` gains a section for them with what is below.
**They are the door's own, so they answer while the engine is away** (another program holding its memory,
`give-way.md`, section 6; or another Mac answering in its place, `more-macs.md`, section 7): a device whose page is open goes on pulling and sending, and only the page's own files and
the chat wait for the engine.

**The state's order.** The first that holds: `off` with `switched-off` (`history/off` is there); `off` with `page` (the
engine's page is not listed); `off` with `household` (the device's account is the household's); `off` with `declined`
(a `declined` file, which wins over a `confirmed` file when a fault leaves both); `on` (a `confirmed` file that names
the device's account); else `waiting`. To tell a household's device the program reads the account's record for its
`kind`, which it did not read before (`door/accounts/<id>`, `kind household` or `kind person`).

| Request | Answer |
|---|---|
| `GET /auster/v1/history/state` | `{"state":"on\|waiting\|off","code":"…","id":"h…","account":"a…","counter":N}`. `code` only when `off`: `page`, `switched-off`, `household` or `declined`. `"pin":"0471"` only while `waiting`, and not for a device whose record has `self` (section 6). `account` and `counter` only when `on`; `id` when `on`, and when `off` with `household`, so that a device made shared can tell this Mac's store from another's |
| `GET /auster/v1/history/changes?since=N` | `{"counter":N,"changes":[{"kind":"c\|g","name":"<sha256>","id":"…","number":n,"deleted":false}]}`. `name` always; `id` only for a live document |
| `GET /auster/v1/history/c/<id>` | The document, with the header `Auster-History-Number: n` |
| `PUT /auster/v1/history/c/<id>` | With `Content-Type: application/json` and three headers: `Auster-History-Base: N` (0 for a new one), `Auster-History-Page: <sha256>` (the script's own `p`) and `Auster-History-Db: <the database's native version>`. The door writes the last two into the file's second line. 200 `{"number":n}` |
| `DELETE /auster/v1/history/c/<id>` | 200 `{"number":n}`. No base |
| the same three for `g/<id>` | |
| `POST /auster/v1/history/unfit` | `{"code":"…"}`, a code from the fixed list below and nothing else, in a body of at most 4,096 bytes. 204 |
| `GET /auster/v1/history.js?p=<sha256>` | The script, or one that does nothing (below). `Cache-Control: no-store` |

**Errors,** in the shape `apiError` already gives every refusal of the door's:

| Status | Code | When |
|---|---|---|
| 400 | `invalid_request` | `since`, `Auster-History-Base` or `Auster-History-Db` is not plain digits, or `Auster-History-Page` is not a sha256; a document's id in the path is not one the store takes (section 5); an `unfit` body that is not exactly a code from the list |
| 403 | `waiting`, `declined`, `household`, `switched-off`, `page` | The state is not `on`; the code is the state's |
| 404 | `unknown` | No such document, and no mark for it: a GET, a DELETE, or a PUT with a base above 0 |
| 409 | `stale` | The base is not the Mac's number, lower or higher. The answer holds the Mac's number |
| 410 | `deleted` | A mark stands for that id: a GET, a PUT or a second DELETE. The answer holds the mark's number, and tells the script to delete locally |
| 409 | `newer` | The document's file is of a newer format: a GET, a PUT or a DELETE. It is never written over |
| 500 | `failed` | The write could not be made, or the account's folder is gone. No folder is made, and the log names no file |
| 413 | `too_large` | Over the conversation's limit |
| 415 | `not_json` | A PUT without `Content-Type: application/json`, or a body that is not JSON |
| 422 | `not_this_id` | The identity check failed |
| 422 | `not_this_page` | `Auster-History-Page` names a page that is not on the list |
| 429 | `busy` | That device has another PUT being read. The script takes it as not sent, and sends at its next round |
| 507 | `account_full`, `disk_low` | An account's limit, or the disk's floor |

- **The state is checked before any of a body is read,** so a device that is waiting, declined or of the household never
  makes the door read one; and one device has one PUT read at a time (`busy`). Otherwise a device that took a code and
  waits could hold many 32 MiB bodies in the door's memory.
- A PUT's body is capped with `MaxBytesReader` and checked with `json.Valid` and for its identity before the account's lock is
  taken.
- Every history answer carries `Content-Type: application/json`, `X-Content-Type-Options: nosniff` and `Cache-Control:
  no-store`.
- A request that changes anything and comes with the cookie carries the listener's own `Origin`, as every such request
  must already (`originOK`, `door/routes.go:79-82`). One with the app's Bearer credential needs none, as today.
- One account's device never reaches another account's documents: the account comes from the credential, never from the
  request.
- **`unfit` codes** are a fixed list: `page`, `db-missing`, `db-version`, `table`, `key`, `too-large`, `start`,
  `address`. The program
  writes the device's id, the code and the time to `history/unfit`, the latest for each device, and leaves out the lines
  of devices that have no record when it next writes the file. The body is one key, `code`, and no other: a second key
  is refused like a code off the list, so that no key can carry free text. Anything else, free text among
  it, is refused (400 `invalid_request`) and written nowhere.

### How the front door serves `/` and `sw.js`

- **It asks the engine with `Accept-Encoding: gzip`,** since the engine serves `/` no other way, and it drops the device's
  `If-None-Match` and `If-Modified-Since`, so that it always has the body to judge. It unpacks under a cap of 32 MiB.
  Today `rewrite()` passes `/` on as it came, gzipped, with the door's policy added (`door/engine.go:369-373`); it
  refuses a compressed answer only for the three it reads whole (`:385`). So `/` gets its own handling beside those: it
  is the first answer the door both unpacks and packs again. The engine is not asked for `sw.js` on the HTTPS listener
  (below).
- **The page's sha256 is of the unpacked `/` as the engine sent it,** not of what the door sends on.
- **A listed page** gets one line straight after `<head>`: `<script src="/auster/v1/history.js?p=<that sha256>"></script>`. So
  the script runs before any of the page's own code, and names the page it came with. The door sends the page with no
  `ETag`, with its own `Content-Length` and `Content-Encoding` (gzipped again for a device that takes it), and adds
  `connect-src 'self'` to the page's policy and `Cache-Control: no-cache`, so that with no worker every load asks the
  Mac. `HEAD /` gets the same headers and no body. A conditional `GET /` for a listed page gets 200 with the body; the
  door sends no 304 for it, since a device told "not changed" could go on with a page that names an older script.
- **One policy header, three directives.** The door already sends a policy on every file of the page (`pagePolicy`,
  `door/engine.go:35`; `photos.md`, section 7). Two `Content-Security-Policy` headers would each be enforced, which
  works but hides the whole from a reader; so `connect-src 'self'` joins the one header, by joining the constant:
  `script-src 'self' 'unsafe-inline'; worker-src 'self' blob:; connect-src 'self'`. It is then on every file of the
  page, listed or not, with history on or off, on both listeners: a header, so a page not listed still comes byte for
  byte. That is also what issue 7 of `macaiport/auster` asks before the engine moves (section 3), so step 6 closes it,
  or it is done sooner on its own. T200 holds all three on `/`, so that the photos plan's two are still there. **Measured before step 6:** a photo, a PDF's text and a PDF's
  pages as pictures, in Chromium and in WebKit, under the three together, as `photos.md`'s PH3a measured the two. HM3
  tried `connect-src` alone, before the other two existed; pdf.js starts its worker from a blob and may fetch from it.
  **Measured, 2026-12-21** (`scripts/photos/ph3a.py connect`, runs `ph3a-20261221-095533` and
  `ph3a-webkit-20261221-095757`): in both, the page loads, a photo is made smaller, sent and answered, a PDF's text and
  its pages as pictures are read and answered, and the CDN's import is still refused. The only `connect-src` refusal was
  the tool's own probe, which in WebKit now falls back to a picture to show its dead end is in the way. The three stand
  as written.
- **When the door knows the engine's page.** It judges each `/` it passes, remembers the last, and writes `history/page`
  when that changes. The state's `page` and `auster status`'s sentence follow the last `/` passed; before the first one
  after the door starts, the state does not say `page`. The guard does not wait for it: a script is the working one only
  for the `p` its own page named (below).
- **Why the policy.** A hostile answer that got past the page's own sanitizer and ran as script could otherwise send an
  account's whole history anywhere. With `connect-src 'self'` its requests reach only the Mac. It closes `fetch`, `XHR` and
  WebSockets, not every way out of a browser; in the app the page is kept to the Mac whatever it runs (`phone-app.md`,
  section 6). (Since 2026-12-27 the policy also refuses whatever it does not name: a picture in an answer was such a way
  out, and needed no script. `photos.md`, section 7.) HM3 found no violation in the page's own use and in nine of its features. What it shuts: an MCP server on
  another origin, reached from the page directly. Through the front door that does not work today either, since the door
  forwards no `/cors-proxy`.
- **A page not listed** is sent on as the engine sent it, byte for byte.
- **What follows on `sw.js` is for `b12359`'s page,** the only build a recipe pins. From `b12475` on the page's worker
  is `service-worker.js`, and upstream's own `sw.js` already unregisters itself (section 3). What the door answers for
  the two names then is decided by HM6 measured again against that page, before a recipe moves to it; nothing is built
  for it now.
- **`sw.js` is Auster's own, and takes the page's worker away** (HD16, decided 2026-12-11; HM6). On the HTTPS listener the
  door answers `GET /sw.js` itself, to a paired device as it answers the page's other files, with these bytes and no
  others, whatever page the engine serves, listed or not, and whether history is on or off. They are embedded in the program as `door/sw.js`, sent as `application/javascript` with
  `Cache-Control: no-cache`:

  ```js
  self.addEventListener("install", e => e.waitUntil((async () => {
    for (const k of await caches.keys()) await caches.delete(k);
    self.registration.unregister();
    throw new Error("no worker");
  })()));
  ```

  - **What it does.** The page registers `sw.js` at every load. This worker's `install` deletes every copy the page's
    worker kept, unregisters, and then fails, so it never installs, never waits and never takes over. The page sees no new
    version: no "Update available" prompt, no reload, and text being typed is kept.
  - **The `unregister` is not awaited, and must not be.** Awaited, it waits for the install, which waits for it, and the
    worker stays half-installed for good (HM6, Bw). A test holds the bytes (T200).
  - **Why not another.** A worker that takes over at once (`skipWaiting`) makes the page load itself again, and the typed
    text is lost. A worker that stays and does nothing waits behind the old one like any new worker, so the page shows its
    prompt, and the old copies stay. Leaving the engine's worker alone leaves the prompt, whose Reload loses typed text, at
    every engine update (HM2, HM6).
  - **Its bytes stay the same from release to release, while the page is `b12359`'s.** Since it does not install, nothing
    depends on its bytes changing: not a new script, not `auster history off` or `on`. An engine update to a page with
    another worker is where they may change (above).
  - **The loopback listener passes the engine's own `sw.js`,** byte for byte, as it passes the engine's page: the Mac's own
    browser is not changed (T200).
- **When the new page is the one a device runs** (HM2, HM6): at its next load, since nothing on the device keeps a copy
  of `/`.
  - **The app for iPhone and iPad** never had a worker, and asks for no `sw.js`: the new page at its next cold launch, or
    when iOS has ended its web process. Brought back to the front with its page alive, it goes on with the page it has.
  - **Safari, and Auster's app on the Mac:** a device that still holds the engine's worker shows that worker's copy once
    more, at its first opening after this release; the copies are deleted during that opening, and every load after it is
    the Mac's page. A page left open goes on as it is until it is loaded again.
  - Until then the device runs the old page with the script that page names, which works as long as that page is still
    listed (below). `auster history off` does not wait for any of this: the script asks the state first.
- **What is left on such a device** (HM6). WebKit keeps the old worker's record, emptied, until the page is once loaded
  again in place; ending the app or the browser does not clear it. It has no copies, so it passes every request to the Mac,
  and Auster's worker unregisters it again at each load. One thing shows: with the Mac out of reach, Safari names a fetch
  error ("FetchEvent.respondWith received an error") in place of its usual "couldn't connect to the server".
- **The cost, as the owner accepted it:** in Safari and in Auster's app on the Mac the page no longer opens from a stored
  copy when the Mac is out of reach. It could do nothing there but show the conversations the device holds.

### Only a page it knows

The device must run only the page the script was tested with. A page left open over an engine update goes on with the
script it loaded. A page restored from the browser's own cache can name a page the list no longer pairs with the current
script. The one opening at which a device still shows the engine's worker's copy has no script at all (above). Hence:

- **`door/history-pages`** is the list. Each line: `<sha256 of the unpacked />  <sha256 of
  door/history.js>`. The engine's `sw.js` is not on it, since the door never serves it where the script runs. It is in `door/` because `//go:embed` cannot reach outside it, and because `common/frontdoor.src` is the
  hash of `door/` alone (`tools/build-frontdoor:21`). The program embeds it. Bash reads `$AU_TREE/door/history-pages`.
- **A line is made by a green run, and the run makes its own door.** `phone/test`, in green runs and in mutant runs
  alike, builds its front door from a copy of `door/` whose `history-pages` has one line: the page under test and the
  copy's own `history.js`. So a run does not need the line it is there to make, and a mutant of `door/history.js` is
  served as the working script and goes red only for what it changed. Green against the real page, the run prints the
  line for that page and the script as it stands; `phone/test --page` prints the page's sha256 and the line too. A
  person adds the line to the file; a test writes no tracked file.
- **The script is served only for a page it was tested with.** `GET /auster/v1/history.js?p=P` gives the working script only
  when the list has a line whose first field is `P` and whose second is the sha256 of the script the program holds. For any
  other `P`, or none, it gives a script that touches nothing and tells the Mac `unfit` with the code `page`.
- **When the engine's own page is not listed,** no line is put in, the state is `off` with `page`, and `auster status` says:
  "Conversations are not being carried between devices: this engine's chat page is not one Auster has been tested with (page)."
  The release gate and a household's update both refuse an engine whose page is not listed (section 7), so this sentence should
  be seen only by someone who changed the engine by hand.
- **Editing the script turns the suite red** until the real-page tests pass again: T205 requires, for every page a recipe pins
  and every page a household may still run (a kept build, a rollback target), a line whose second field is the current script's
  sha256.

### On the device: the script

One file, `door/history.js`, embedded in the program as `pair.js` and `trust.js` are, with no library. Its pure parts (the
store check and the joining rule) load under the stand-ins of `tests/door-js.js`.

- **It asks the Mac's state first, and touches no store when it is `off`,** but for the one thing the next point has.
  That is what makes `auster history off`
  immediate, even on a device whose open page already runs the script. While `waiting` it shows the number's line
  (section 6) and touches nothing. While `off` or `waiting` it asks the state again when the page comes to the front and
  every thirty seconds while it is in front; every two seconds for five minutes while the number shows (section 10b); and
  every five seconds for the first two minutes after a load while `off` with `household`. So a device moved to a person's account (section 6) shows its number within seconds, without being
  opened again.
- **It keeps the pairing page's note of whose device this is true.** The pairing page keeps the account's id in
  `localStorage`, as `auster.account`, and sends it at the next pairing so that the Mac can tell a device that was
  someone else's (`door/pair.js`, `MINE`; `app-store.md`, AS15). Nothing writes it when a device is moved at the Mac
  (section 6), and a device paired before v0.2.0 has none. So whenever `whoami` answers, the script writes the
  account's id there when it is missing or another. Without this a moved device, revoked and paired again for its own
  person, would be asked whether to clear, and would lose what it had not sent.
- **One tab, one account.** The script keeps the account it started under. At each round the state's `account`, or
  `whoami`'s on a household device, is compared with it. From the household account to a person's is the move of section 6, and the script goes on: it
  shows the number, and once confirmed sends what the device holds. Any other change (a second tab paired the device
  again for someone else, or for the household) stops this tab's script: it sends nothing, writes nothing into the
  page's store, and loads the page again as "Showing what arrived" does, by itself if the page was not used and by its
  line if it was.
- **Notes of another account.** When the script's notes are of this Mac's store and name another account than the
  device's now, the pairing page's clearing did not finish (below, "The device's copy and the Mac's"). The
  conversations the notes mark as carried, with nothing left to send, are taken off the device. Every other
  conversation on it stays on the device as its own and is never sent to the new account: those with changes not yet
  sent, and those the notes do not know, made in the moments before the pairing. The notes keep which they are. Notes a
  household device wrote (next) are the one exception: they name only what was kept from before, and every other
  conversation on the device is the household's, which goes to the person's account as section 5b and HD18 say.
- **On a household device** (`off`, `household`) it shows the shared line (section 5b), makes no database and sends
  nothing. It does one thing in the page's store, and only on a device that was a person's before and whose clearing at
  the pairing page did not finish (below, "The device's copy and the Mac's"). When the notes that
  pairing left (`AusterHistory`) are of this Mac's store, by the state's `id`, the conversations they mark as carried
  and with nothing left to send are taken off the device, as when it is paired for another person. Every other
  conversation then on the device stays, and is never sent. When there are any, the script keeps its notes, now the
  household's and marked as a household device's, naming only those; when there are none, it deletes its notes. So a
  shared device later made a person's own (HD18) carries the household's conversations and not those left from the
  person before. (Found by the automated security review of step 6c's first commit, 2026-12-21: with the notes deleted
  here, those left conversations would have gone to the new person's account, and an unknown one in the paragraph
  above too.)
- **It checks before it touches anything,** with one pure function: the database's name and native version, the three tables
  and their keys. It asks `indexedDB.databases()` before any `open`, and opens with no version, so it never makes the database
  on a device that never opened the page (HM3: none was made). If the database has not appeared 30 seconds after the page
  loaded, it reports `db-missing`. If any check fails it does nothing more, shows one line ("Conversations aren't being carried to your other
  devices. Tell whoever runs the Mac."), and tells the Mac the code, which `auster status` puts into a sentence.
- **It does not hold the page up.** It closes its connection on `onversionchange`, so the page's own upgrade goes through.
- **It writes nothing until the page's own start has finished.** The page's migration from `LlamacppWebui` runs only while
  `LlamaUi` is empty, so a row written early would stop it. The signal (HM1): localStorage `LlamaUi.migration-state` names
  all twelve migrations under `completed` or `failed`. The store check knows the twelve ids; a marker of another form, or
  none 30 seconds after the page loaded, is `unfit` with the code `start`.
- **How it learns what changed** (HM1: exact in both WebKits): it watches IndexedDB's own calls on the page's three tables,
  a web standard, not the page's code.
  - `IDBObjectStore`'s `put`, `add`, `delete` and `clear`; `IDBFactory.deleteDatabase`; and `IDBCursor`'s `update` and
    `delete` as a guard. This page's Dexie writes with `put` and `add` and deletes key by key (section 3); the others are
    watched so that code which writes past Dexie is seen too.
  - A transaction's calls count when it completes, and never when it aborts.
  - A `delete` by key range, and a `clear`, are turned into ids by reading the keys (`getAllKeys`) in the same transaction
    before the call runs.
  - Dexie's `BroadcastChannel` is not used: it missed every write that did not go through Dexie.
- **What counts as a person's delete:** only a delete of a known key, or of a key range once it is turned into known keys,
  in a completed transaction. `clear()`, `deleteDatabase`, an aborted transaction and a store found empty never count. That
  is how it tells a person's delete from a store that the browser or the page emptied: nothing is deleted on the Mac, and the
  conversations come back at the next pull. The page's own "Delete all conversations" is key by key (HM1), so it is carried,
  and HD6 keeps it recoverable.
- **How it knows an answer is being written** (HM1: the page saves an answer only at its start and its end, so the store
  does not tell). The script wraps `fetch`: from the page's request to `/v1/chat/completions`, or to `GET /v1/stream` when a kept
  answer is picked up again (`door/routes.go:271`), until that answer's stream has
  ended or failed, an answer is being written. The answer's last save follows, and counts as a change like any other.
- **The wrappers only observe.** They are put in at once, before the state is known, since the page's code must not run
  first. So they are there on a household device, on one that waits, and with history off. Each passes the page's call on
  with its arguments unchanged and returns the original's result unchanged. Its own bookkeeping, the read of keys before
  a range's delete among it, is inside a `try`. It never reads the page's response body except through a clone. While
  the state is not `on` the wrappers record nothing. So a fault in the script's bookkeeping does not reach the page's
  chat or its store.
- **Its own notes** are in a database of its own, `AusterHistory`: the store's id, the account's id, the last counter seen,
  the conversations it kept from another account (below), and for each carried conversation its number,
  whether it has changes to send, the message ids and the row's `lastModified` as of the last pull, the set of messages changed here since, those of them only written under, and the answers with nothing in
  them yet (section 10a, F3).
  It is opened at a fixed version, 1 in this release. Every connection of the script's, to either database, closes on
  `versionchange`, so a later release's open is not held up by a page left open. Notes are deleted by clearing its
  stores in one transaction, and not with `deleteDatabase`, which another open tab would hold up. Should its own open be blocked all the same, the script does
  nothing until it succeeds; that is not `unfit`.
- **When it works.** At the page's start; when the page comes to the front; three seconds after the last change; every thirty
  seconds while the page is in front; and when the page is hidden (`visibilitychange`), since asking on
  the phone and putting it down at once is the commonest flow. First it pulls what changed on the Mac and writes those rows
  into the page's store, then it sends what changed here. What the Mac refused while the device was waiting or away is not
  counted as sent.
- **What it finds at its start.** The watcher is the only source of "changed here", and it sees nothing while no working
  script runs: with history off, on a page not listed, or before this release. So at its start, and whenever the state
  turns `on`, the script compares each carried conversation's message ids with its notes, and its row's `lastModified` with the one the
  notes keep; a later one marks it as changed. A conversation with ids the
  notes lack is marked as changed, and so is one with an answer that the notes have as empty and that has words now (section 10a, F3). One the notes hold and the store lacks, with no watched delete, is pulled again from
  nothing, its note kept until it has arrived: a round that stops first compares again at the next.
- **Sending on leaving** is an ordinary send, begun when the page is hidden: a plain `fetch`, with `keepalive` only when
  the body is under 60 KiB, about the most a browser lets such a request carry. Nothing is promised of it, since iOS may
  suspend the page before a large document is through. What did not arrive stays marked as changed and goes when the
  page next comes to the front. The send three seconds after the last change has usually carried it already. `pagehide`
  starts nothing more. What a real iPhone does with a device put down at once is measured in criterion 5's session,
  with the built script on the development Mac's own install (section 10; section 9, step 6); the simulator's row
  cannot prove it.
- **Applying a pulled document.** A conversation with changes to send is never overwritten by a pull: its pulled document
  is joined (below) and sent. Otherwise the pull removes only local rows whose ids are in the notes' ids of the last
  pull and that the document lacks. A local row the notes do not know was made here unseen: it is kept, and marks the
  conversation as changed. The script checks the document's identity as the Mac does before it writes anything. A
  document with a message whose id is here under another conversation is not applied at all: the page's table is keyed
  by `id` alone, so the write would take that row out of the other conversation. The other documents are applied.
- **Never into the conversation the page has open** (HM3). The page's delete of a message reads that message's descendants
  from the store, so it would delete, unseen, what a pull had written under it. The open conversation's id is in
  `location.hash`, `#/chat/<id>`. A pull for that conversation, and a join's result for it (below), are held in the script's
  notes and written only when the address names another conversation or none, or just before the script loads the page
  again. Until then the line of "Showing what arrived", below, shows, and its tap loads the page again. A hash of a form the script does not know, while the page shows a conversation, is `unfit` with the code `address`.
- **A deletion** arrives as a `name`, the sha256 of an id. The script hashes its own ids with `crypto.subtle.digest` to find
  the one meant.
- **Showing what arrived.** The page reads its list only at its start (section 3). So after a pull that changed anything, the
  script loads the page again by itself, but only if nobody has used the page since it loaded or came to the front, and no
  answer is being written (the script knows from the chat request, above). **And only once the engine answers:** the
  history paths answer while the engine is away, but `/` does not (`give-way.md`, section 6), so a load then would put
  the door's 503 where the chat was. Before any load of its own, and before the tap's, the script asks `GET /health`
  and loads only on a 200; otherwise it waits for its next round, and the line stays. Each load took 140 to 210 ms in HM3. It takes any `pointerdown`, `keydown` or `input` event as use, and does not look at `isTrusted`, so
  that a tool's touch counts as a person's and the rule can be tested. Otherwise it shows a line over the page, "Changes
  from your other devices. Tap to show them. Text you have typed and not sent will be lost.", and waits for the tap. The
  words fit a new message, a rename and a delete as well as a new conversation. The tap loads the page again, and a load
  loses text being typed (HM2): so the line says it, and the script does not load the page by itself once it was used, but
  for one case: a device's first pull, while the page shows no conversation and holds nothing a person could lose (section
  10b, which also has the order in which conversations come, the stop after ten, and the line shown while they are fetched).
- **A document** is the conversation's row and all its messages' rows, as the page holds them, under the two keys
  `conv` and `messages`. A group is its row. The shape is written out above ("A document's shape, written out").

### Two devices at once

One person seldom writes in one conversation on two devices within the same few seconds. So the rule is simple, and it can be
computed from the script's notes alone:

- Different conversations never meet: each is its own document.
- The same conversation: the second device's write is refused as stale. Its script fetches the Mac's document and joins the two.
  - **A message.** One that only one side has is kept, with two exceptions, each the other's mirror. A message that is in
    the notes' ids of the last pull and is missing here was deleted here, and stays deleted. One that is in those ids, is
    missing from the Mac's document and was not changed here since, was deleted on another device, and is removed here.
    A message this device changed since its last pull stays as
    this device has it, unless all that changed is its list of children (section 10a, F3). Every other is the Mac's. An
    answer with nothing in it never stands for one with words, on either side. A message's list of children is the two lists joined.
  - **The conversation's row.** This device's if this device changed it since its last pull, else the Mac's. `currNode` is
    always this device's, so nobody's place in a conversation moves under them. A group follows the same rule.
  - Then it writes again, on the Mac's number. In its own store the joined rows wait, like any pull, while that conversation
    is the one open.
- What the person sees: both devices' new messages, as two branches under the same earlier message, which the page already
  shows with its own arrows for an edited message. Nothing is dropped.
- A conversation deleted on one device and changed on another meanwhile stays deleted: the change is answered 410, and the
  second device drops it. The admin can bring it back for 30 days.

### Attachments and size

Attachments travel inside their conversation, since that is where the page keeps them, whole: a 10 MB photo is 13.4 MB of its
row (HM4). Each save sends the whole document again, the attachments with it; llama.cpp's draft accepts the same. HM4: a
conversation with two such photos is 26.9 MB at every later message, made and sent with no block over 55 ms on the Mac's
processor. On the owner's iPhone over the home Wi-Fi each such save took 0.8 to 1.2 s, with no block over 46 ms
(`docs/history.md`, HM4, 2026-12-21), so whole documents stay (section 12). A conversation past the
limit is not carried: it stays on its device, the script says so in a line, once ("One conversation is too large to
carry to your other devices. It stays on this device."), tells the Mac `too-large`, and every other
conversation goes on.

### The device's copy and the Mac's

- The Mac's copy is the account's. A device's page store is a copy of it that the page works from, and works from alone when
  the Mac is out of reach.
- **A device shows one account.** When a device is paired again for another account on the same Mac, the pairing page
  asks first, and on its yes clears the device: every conversation on it, sent or not, and the page's settings. That is
  built, and went out with v0.2.0 (`app-store.md`, AS15; `clear()`, `door/pair.js:60-102`). What was carried is on the
  Mac, under the old account. What was not yet sent is gone, and the question says so.
- **But one way keeps everything: a shared device made a person's own** (HD18; owner, 2026-12-20: "Keep and carry").
  As built, the clearing takes every way alike, so a shared device scanned with a code from `auster pair NAME`, which
  is the way section 5b teaches, loses every conversation on it, and those exist nowhere else. So from the household
  account to a person's, the pairing page clears nothing: the device's conversations stay, and all of them go to the
  person's account once the device is confirmed (section 5a). The question before it says that whoever runs the Mac
  can then read them. That is how a person moves to an account of their own (section 5b).
- **Which way it is, the Mac decides, from what it knows itself.** The `other-account` answer (`door/routes.go:466-476`)
  gains `"from"` and `"to"`. `to` is the kind of the code's account, `household` or `person`. `from` is `household` or
  `person` when the device's credential is still good, by its account's kind, a moved device's by its `moved` file
  (section 6); and `gone` when the Mac has no record of the device and only the device says what it was (`"was"`), or
  its account is gone. **Only `from` `household` with `to` `person` keeps.** Every other pair clears, as AS15 built: a
  device the Mac no longer knows could say anything of itself, and one person's words filed under another's account is
  the harm the clearing is there to prevent.
- **The pairing page's words, one text for each way.** `door/pair.js:143-155` chooses among them in place of its one:
  - Household to person, which keeps: "This device is shared now. Make it this person's own? Every conversation on it
    will then be kept on the Mac as theirs, where whoever runs the Mac can read them. The pairing it has now ends."
  - Person to person, and `gone`, which clear, in the words v0.2.0 has: "This device was last paired with this Mac for
    someone else. Pair it for the person this code is for instead? Any pairing it has now ends, and the conversations
    kept on this device are removed."
  - Person to household, which clears: "Make this a shared device? Any pairing it has now ends, and the conversations
    kept on this device are removed. Those already carried stay with their owner's other devices."
- **A clearing that does not finish does not go on to the chat, and the device is not paired by then** (section 10a,
  F1). On the yes the page asks the Mac whether it would pair (`check`), deletes every database but the script's notes,
  then the notes, `AusterHistory`, looks again for anything left, and only then removes its settings and posts the
  pairing (`clear()`, `door/pair.js:60-102`). When a database cannot be deleted, or is still there, the page stays where
  it is and says so, with a button that tries again from the check ("Some of what this device kept could not be removed.
  Close Auster's other windows on this device, then try again."); when a step of the clearing goes 15 seconds without an
  answer, it stops for good with words of its own. Either way the Mac pairs nothing: the device is the old account's
  still, or refused, and its settings still say whose it was. Once cleared, a pairing with no answer says only what was
  removed, since the Mac may yet pair it (section 10a, F1, step 6). The notes still go last for a door from before
  `check`, which pairs at once and is cleared after, as v0.2.0 was: while they are there, the script knows the
  conversations they mark as another account's, takes off those that were carried, and holds back from the new account
  those that were not (the script's rules above, "Notes of another account" and "On a household device"). That rule was
  the plan's first design for every such pairing; it now stands behind that case, and any other that leaves another
  account's notes on a device.
- **Another store at the same address** (another `history/id`: `history/` deleted and made again, with `door/` as it
  was): nothing is taken off the device, and what it holds is sent to the new store as at a first confirmation
  (section 5a).
- **Another Mac, or Auster installed again, is another address, and the device arrives empty.** Each install makes its
  own name and keys (`au_door_prepare`, `common/driver.sh:1192-1194`; `docs/plans/own-address.md`, section 3). The app
  clears everything its web view kept when it meets another Mac (`forget`, `phone/Auster/Chat.swift:105-115`), and to a
  browser another address is another site, with a store of its own. So a device brings nothing across; what it gets is
  what the new Mac's account holds.
- **A Mac whose `history/` alone went back** (the folder put back from a backup, with `door/` as it was) keeps its
  `history/id` and has a lower counter. When `state` gives a counter below the last
  one the device saw, the script starts again from nothing: it forgets its numbers, pulls everything, and sends everything it
  holds that was carried before. So the Mac is filled again from the devices. What is lost: marks made after the backup.
  The folder put back holds every conversation deleted since that backup, so each of them shows again on every device
  of its account, and the person deletes it again.
- **A Mac whose `door/` was made anew.** A Mac restored whole from a backup has no `door/`: no backup holds it
  (`common/driver.sh:338`), so its accounts and devices are gone, and each person's account is made again with a new id
  (`front-door.md`, section 6: "A Mac restored from a backup has no authority and makes a new one"), at a new address
  (`own-address.md`, section 3). `history/` does come back (HD5), under account ids
  that nothing names any more, and every device arrives empty (the point above). So the folders on the Mac are all
  that is left of each person's conversations, and no device could reach them. Two things follow.
  - **They are set aside whole.** The step that makes `door/` anew, when it finds `history/` already there, moves every
    account folder into `history/restored/` and writes a new `history/id`. The step that makes the account folders, at
    an install and at an update (section 7, item 9), also moves there any account folder whose account has no record:
    that is what an account removed while the release before was running leaves behind.
    `history/restored/<account id>/` is kept as it is, kept documents and `name` with it. No device reaches it, and it
    counts in no account's limits. `auster remove` deletes it with the rest.
  - **They are offered back, by name** (HD19; owner, 2026-12-20: "Offer it back"). When `auster account add NAME`
    makes an account, by itself or for `auster pair NAME` and the question of whose device, it looks in
    `history/restored/*/name` for the label NAME, matched whatever its case, as an account's label is. Finding one, it
    says what it found and asks one yes, through `au_yes`: "Conversations kept under the name Sam are on this Mac
    from an earlier account, last added to on 2026-12-18. Give them to this account? Whoever uses Sam's devices will
    then see them."
    - **The name only suggests; the yes decides.** A label is not a key: two people can have had the same name, and
      the admin is the one who knows. Nothing is given without the yes; Return alone is asked again, and the end of
      input is a no.
    - **The date** is the day of the newest file in the folder's `c/`, by the file's own time. Bash opens no document.
      With no file in `c/`, the sentence leaves the date out ("…from an earlier account. Give them to this account?…").
    - **On yes,** bash renames `history/restored/<old id>/` to `history/<new id>/`, in place of making an empty
      folder, empties its `seen/` (those devices are gone), writes its `name` again with the new account's label (the
      case may differ), and makes any of the five folders it lacks. One rename, so
      the program meets the account's folder either absent or whole. The marks and the kept documents come with it, so
      what was deleted stays deleted and can still be brought back for the rest of its 30 days.
    - **On no,** the account gets an empty folder, the old one stays in `history/restored/`, and Terminal says:
      "They stay on this Mac, in history/restored/<old id>. Delete that folder in Finder to remove them.", with the old
      id written out: it names that folder alone, where `history/restored/` may hold other people's. Nothing offers them
      to that account again; giving a set-aside folder to an account that already exists is not in this plan
      (section 13).
    - **With more than one folder under that name,** the newest is offered, and the rest stay.
    - **It comes after everything that can refuse the command,** and after HD17's yes where that is asked: the name
      checked as a label, the account not already there. So a no to HD17 asks nothing more.
  - **`auster status` says what is set aside,** in words that are true whichever way the folders came: "Conversations
    of N earlier account(s) are kept on this Mac, in history/restored: Sam, Alex. Making an account with one of those
    names offers that person's back. Deleting history/restored in Finder removes all of them." A folder with no `name`,
    one that is not a label Auster prints (`au_label_ok`'s rule), or one whose name an account already has (making that
    account is refused, so nothing would offer it) is counted and not named.
  - **What the devices do.** Each pairs again with the new Mac, empty, and once confirmed pulls the account's
    conversations like a new phone (below). Nothing needs to be sent back from them.
- **WebKit's seven-day rule** (`phone-app.md`, section 3) stops being a loss: an emptied page store is filled from the Mac.
- **A new phone** pairs, is confirmed, and has the account's history. `phone-app.md`'s PD4 stays as decided: the device's own
  backup still holds neither credential nor conversations, and no longer needs to.
- **An answer still being written** when a device is put down is saved by that device's page when it comes back, and shows on
  the others after that. Until then they show the question and whatever part was saved.

## 5a. What a device already holds

- **Sent with nothing asked** (HD11, owner, 2026-12-11: "edge, low yield only likely during early version testing"). When a
  device of a person's account is first confirmed, the script sends every conversation in the page's store, then each new one.
  Pairing that device to that person was the choice. Not sent: a conversation over the limit, and those a device kept from
  another account (section 5, "Notes of another account").
- **What that gives up, knowingly:** conversations made on a device before it had an account of its own go to that account; a
  device that meets another store at the same address (section 5) sends what it holds to that store; a device whose
  notes were lost sends what it holds again, those it kept from another account among them; and a shared iPad given to
  one person, at the Mac's question or by a code (HD18), sends everyone's conversations on it to that person's
  account, which nothing undoes but that person deleting them. The pairing page's question and section 5b's message
  both say so before it happens.
- **Another Mac gets nothing a device held.** Since v0.2.0 the app clears what its web view kept when it meets another
  Mac, a false one of the same name among them (`app-store.md`, AS15; `phone-app.md`, section 7), and a browser keeps
  each address's store apart. So nothing here sends one Mac's conversations to another.
- **After a restore** the devices hold nothing, and the Mac offers each person's conversations back by name (HD19;
  section 5, "A Mac whose `door/` was made anew").
- **A device of the household account** carries nothing and is asked nothing (HD3). Its state is `off` with `household`.
- **Every device of v0.2.0 is in the household account** unless someone made accounts: `auster pair` pairs for the household
  when no account is named (`au_cmd_pair`, `common/auster:2578`). So the update that brings history says, once, at the Mac: "Conversations
  now carry between a person's devices. Devices paired for the household stay as they are: each keeps its own. To give someone
  their own, type `auster pair` and their name here, once for each of their devices. Each shared device now says so in a
  line at its top." `auster pair NAME` makes the account when there is none, after a yes (section 5b; HD17), with
  `auster account add`'s sentence on who can read (section 6). Pairing a device that has the app
  for another account is three actions (`phone-app.md`, section 4), and then the number (section 6).
- **The conversations still at v0.1's old `http://` address** (`front-door.md`, section 13) are in each device's browser, under
  an address that now serves the trust page and no chat page. They are not moved (HD7). Moving them needs a page at the old,
  unencrypted address that reads them, in a browser that is not paired, and a way across to the paired app: several steps a
  household would have to be walked through, for conversations made with an alpha. The release's notes say where they are. The
  smaller thing, if the owner wants their own: a button on the trust page that saves them as a file the chat page can import.

## 5b. The household account, made rare

Owner, 2026-12-11: "if a person sets up a userless account, it needs to be clear in the process that no context will develop,
no memories form, none of the useful things the system is designed to do. it's like having an AI with dementia. it's fine to
keep for now, but the plan should be for this to be a rarely used option". The owner also suggested a banner in the app, "No
user profile - click here for more info", shown at the top all the time, or again with each new session.

So a device on the household account keeps nothing beyond itself, and both ends say so: when it is paired, and while it is used.
The owner's decisions are HD12, HD13 and HD14.

**What of this section is in this build, and what is not.**
- **In:** whose device, asked at the Mac after the code is taken, and the move of a device to a person's account (HD12); the
  line that stays on household devices, its message with the steps, and its opening by itself once a day (HD13, and HD14's
  first way). Sections 6, 7, 8 and 10 carry them.
- **Not in, each a later build's:** the note under a conversation's first answer (HD14's second way; owner, 2026-12-11:
  "Moved"); the button in the phone app that opens the scanner from the message, which needs an app release, so the message
  gives the steps in words; the larger way to move; commands answered in the chat.

- **At the Mac, whose device it is, asked after the code is taken** (HD12; owner, 2026-12-11: "yes, but they are allowed to
  not answer and keep an anon account").
  - `auster pair` with no name shows the code at once, as today. Once a device has paired, it asks whose device it is. It
    lists the accounts by number, takes a new person's name, and says what leaving it shared means: "Return alone leaves it
    shared: nothing said on it is remembered or carried to other devices." A reply of digits alone is always a number on
    the list, not a name. A new name makes the account, after a yes (HD17), and `auster account add`'s sentence on who
    can read is said for it. A no makes no account and leaves the device shared, with no move written.
  - **Not answering is allowed:** Return alone, or closing the window, keeps the device on the household account.
  - A person chosen: the device moves to that account (section 6, "Moving a device to a person's account"), shows its
    number, and the number is asked next. Its conversations go with it (section 5).
  - `auster pair NAME` asks only for the number. When there is no account by that name it asks a yes first, before the
    code is shown, then makes the account and tells who can read. A no pairs nothing: no account is made and no code is
    shown.
  - **Making the account asks a yes** (HD17; owner, 2026-12-11: "Yes", to keeping it), by name or at the question.
    Without it, a device's label typed where the person's name goes (`auster pair "Sam's iPad"`) would make an account
    by that name, unasked; the iPad's conversations would be kept apart from Sam's; and removing the stray account
    later would delete its history on the Mac. The question says the name that was typed ("No account is named Sam.
    Make one, for Sam's devices and conversations?"), and is asked through
    `au_yes`: only yes, or y, is a yes; anything but yes, y, no or n, Return alone among them, is asked again, at most five times;
    and the end of input is a no. A no says: "No account was made, and nothing was paired.", or at the question of
    whose device, "No account was made, so iPhone stays shared."
  - **The yes comes last of all that can stop the command.** First everything that refuses: the door not ready, a
    device's label Auster does not take, the name itself checked as a label (`au_label_ok`), and the checks
    `au_cmd_pair` makes today after it looks the account up (`common/auster:2594-2603`): a stopped server
    (`au_refuse_stopped`), `au_door_why`, a Mac off its home network, and a front door that is not whole. The yes moves
    after that block, so a refused pairing leaves no account behind. So a name that could
    be no account's is refused with exit 2 and no question, where v0.2.0 said no account has that label and exited 1
    (`auster pair '../x'`; T82 and T178 change with it). Then the yes; then the account; then HD19's offer, when
    history is kept under that name (section 5); then the code.
  - What it costs, from the App Store: a shared device is ten actions, the ninth pairing and the tenth Return at the
    question. A person's device, the account already made, is ten with the name typed on the command line, and eleven
    with the person chosen at the question: the person's number and Return, then the device's number and Return.
    **Eleven is over HD2's bar, and is accepted for the unnamed way** (HD15; owner, 2026-12-11: "Yes to both").
    **A person's first device costs one more, the yes** (HD17): eleven by name, and twelve with a new name given at
    the question. Eleven by name is over HD2's bar too, and is accepted for a person's first device (owner, 2026-12-11:
    "Yes"); each later device is ten and eleven. The guide and the update's words teach `auster pair NAME`, which is
    ten once the account is made.
  - **While history is off** (`switched-off`, or the engine's page not listed) no device runs the working script, so
    none shows a number. `auster pair` then pairs as above, asks no number, and says: "Conversations are not being
    carried now, so no number is asked. Once they are, type `auster device confirm`." A move is still written, and
    stands for its hour (section 6). In a browser the move waits for history to be on; if its hour has passed,
    `auster pair` and the name again.
  - It changes FD7's default (`front-door.md`, section 8) only in that the question is asked. A device nobody claims is the
    household's, as today.
- **When `auster pair` is a button** (owner, 2026-12-11: "ultimately auster pair will be a button in the app interface on the
  server"). The steps above are written so that a window can ask them in the same order: the code, then whose device, then the
  number.
  - The button belongs in Auster's own app on the Mac, which runs as the Mac's own user, as Terminal does.
  - It does not belong in the chat page, even the Mac's own. The chat page is reached from every device. On the Mac itself, the
    Mac's own browser's credential is sent to every server on 127.0.0.1, including another macOS user's and a sandboxed app's
    (`front-door.md`, the as-built note, item 4).
  - That button is `mac-app.md`'s Add a device (its section 5), which draws these steps in bash's order. The first open of
    that app's chat asks the same question (its MW15), and closing it leaves the Mac shared, as not answering does here.
  - So every question of this plan's is asked through `au_ask` or `au_yes` (`common/auster:706`, `:720`), and none is read from the
    terminal directly: that app's `--app` names each question and answers it on a pipe (`mac-app.md`, section 6, item 2).
- **On the device, a line that stays.** On every household device the chat page has one thin line at its top, not closed by a
  tap, with words such as "Shared device: Auster won't remember anything said here. Why?". The script shows it, when the state is `off` with `household`,
  so it shows in a browser as in the app, and changes with the Mac, not with an App Store release. Its words get the guide's
  word pass before they are built.
  - It shows only where the script is: on a listed page, on the HTTPS listener. The page that `auster open` opens in the
    Mac's own browser, on loopback, is not changed (T200) and has no line. Auster's app on the Mac shows it when its chat
    is left shared (`mac-app.md`, MW15).
  - With history switched off (`auster history off`) or the page not listed, there is no script and so no line.
- **The tap explains it in the chat, and offers the move** (owner, 2026-12-11: "clicking the banner would cause an explanation
  of how personalized accounts work directly in the chat and offer to help a user migrate maybe?").
  - The explanation shows over the chat, as a message from Auster: what an account of one's own gives (history on every
    device now, memory later), and that whoever runs the Mac can read what is kept there.
  - It is fixed text from the Mac, not the model's answer. A local model can't be relied on to say true things about
    Auster, and a fixed text costs no model run. The text is in `door/history.js`, so no new path serves it.
  - It is drawn over the page and not written into the page's store, so it is not left in the device's conversations and
    needs nothing of the page beyond a place to show.
- **The offer to move, the smaller way first.** The message ends with the steps and one button:
  - "If this is your own device: ask whoever runs the Mac to type `auster pair` and your name, then scan the code it shows."
  - The device's conversations then go to the new account by themselves: from the household account to a person's the
    pairing page asks first and clears nothing (HD18; section 5, "The device's copy and the Mac's"). As v0.2.0 has
    it, that yes would clear the device, so these steps are not taught before HD18 is built.
  - In this build the message says, in words, to touch and hold Auster's icon on the Home Screen and choose "Scan a
    code" (`phone/Info.plist:12`), or in a browser to point the Camera
    at the code. A button in the message that opens the app's scanner needs an app release, and is a later build's.
  - On a shared iPad it says not to, since every conversation on it would go to that one person.
  - What it costs: nothing new on the Mac.
- **The move, the larger way, for later if the smaller one proves fiddly.** The device sends a request with the person's name.
  `auster status` and the next `auster pair` show it, and one yes at the Mac moves the device to that account, with the number
  still typed. It saves the scan, and adds a path from the device to the Mac and a command that changes a device's account.
- **When the offer interrupts** (HD14; owner, 2026-12-11: "curious about how to include the interrupt"). Three ways, gentlest
  first:
  1. **The line opens by itself, once a day.** At the first new conversation of the day on a household device, the line opens
     into the message, then folds back to the line when the person taps past it or starts typing. The script knows a new
     conversation by the address (`#/chat/<id>` with an id it has not seen). It keeps the day and the ids seen in a
     `localStorage` key of its own, `AusterHistory.shared`, since it makes no database on a household device. It is the owner's "pops up
     with each new session", kept to once a day so that it is still read.
  2. **A note in the conversation.** The front door adds one line under the first answer of each new conversation: "This
     device is shared, so this conversation won't be remembered." The door takes its note out again before the conversation
     next reaches the model. It is seen more often, and it stays in the device's conversations.
  3. **The model told to say it.** A note to the model on household devices, asking it to explain when someone refers to an
     earlier conversation. It costs nothing to build, but a local model says it at the wrong times or wrongly.

  **Decided: the first and the second, both** (owner, 2026-12-11: "Yes, once a day", then "i also like 2 though"). Not the
  third. **The second is moved to a later build, after the ease check** (owner, 2026-12-11: "Moved"): the check of that day
  found it needs the front door to edit a streamed answer and strip it from every later request, which nothing does or tests
  yet. This build has the first alone. What the second takes, kept for that build:
  - The front door knows a new conversation by its request: one person's message and no answer before it.
  - It adds the note at the end of the model's streamed answer, before the stream ends. It is fixed text, given the guide's
    word pass like the line.
  - It removes the note, matched exactly, from every earlier answer before a request goes on to the engine, so the model never
    reads it. A kept answer that is picked up again carries the note too.
  - Household devices carry no history, so the note stays on the one device and reaches neither the Mac nor another device.
- **Commands answered in the chat, an idea for later** (owner, 2026-12-11: "cant we build commands with that the harness pulls
  out of the convo like '/command' does in this app?").
  - It can be done: every message passes through the front door before the model, so the door can answer one that starts with
    `/` itself, and its answer shows in the chat as Auster's, with the engine's page unchanged. `/me`, for example: whose device
    this is, what is kept and where, and how to move to one's own account.
  - **What a device may ask for itself only.** Pairing and accounts stay with whoever runs the Mac's own user, for the reasons
    the button above gives.
  - Four things to settle in its own plan:
    - the page saves the command and its answer like any message, so with history they carry, and the door must take them out
      before the conversation reaches the model;
    - the page's "try again" sends a command again, so no command may do harm twice;
    - the door answers in the engine's streaming form;
    - whether the engine's page does anything of its own with a leading `/` is to be measured.
  - Once it exists, the line's message (HD13) can be the answer to `/me`.
- **A line that stays, rather than a box at each new conversation:** a box is closed unread after the second time, and stands
  between the person and the question each time. The line is there whenever someone wonders why Auster did not remember.
- **A v0.2.0 household meets it at the update:** every one of its devices is on the household account, so every one shows the
  line, which is the point. The update's words at the Mac (section 5a) say how to give each person an account.
- **For the memory plan, not decided here:** FD6 says that when memory comes, a shared device "sees only what the household
  shares", and `local-layer.md` imagines plans shared with everyone. The owner's words above say that on the household account
  no memories form. Whether it may still read what the household shares is for the memory plan to settle.

## 6. What it protects, and what it does not

**The number at pairing** (HD2). Today the first device to post a pairing code gets it (`takeCode`, `door/routes.go:471`); the device that
was meant says the code was used, and `auster pair` names what paired and how to revoke it (`au_cmd_pair`, `common/auster:2578`). That is told
after the fact. With history on the Mac, the taker would read that person's history meanwhile.

**The threat it answers is narrow:** someone who saw the Mac's screen and paired their own device first, while nobody in the
room noticed. It answers nothing else.

- **A device paired for a person's account gets a number,** four digits, made by the front door (`newDevice`,
  `door/records.go:256`) and kept in a file of the program's own, `door/pins/<device id>`, made whole and removed
  whole. A device paired for the
  household gets none, and neither does the probe device (`door/records.go:121`), which is never confirmed. The pairing
  page learns the number from the answer to `POST /pair`, which gains `"pin"`.
- **A device's record is never written twice,** and this never is kept: a second write could put back a device that
  was just revoked, with a person's history behind it. Today the program writes it once, at pairing, and bash revokes by
  unlinking it, so a revoke that races a pairing stays a revoke (`au_device_forget`, `common/auster:2252`, T179). A record read, changed and
  renamed back would let a revoke that lands between the read and the rename be undone, and the prompt at the Mac tells
  the admin to revoke at just the moment a device is asking its state. So the number, the move and the confirmation
  each live in a file of their own, named by the device's id: `pins/`, `moves/` and `moved/`, `confirmed/`,
  `declined/`. After the program writes a `pins` file or renames a `moves` file, it looks for the device's record
  again and removes its own file when the record is gone. `forget` (`door/records.go:276`) and `au_device_forget`
  remove all five. The five folders are made by bash, with `door/`'s others (section 7, item 6); the program makes
  none.
- **The Mac's own app is asked no number** (`mac-app.md`, MW15, that plan's recommendation; this rule is built when that
  app is, and holds whichever listener its MM5 leaves it). Its code comes from `auster pair --app --self` (the name is that
  plan's to settle), is on no screen, and goes down a pipe to a program that the Mac's own user runs, who can read
  `history/` already. Checked in the fourth pass: bash writes that code with a key `self`; for such a code
  `newDevice` writes `self 1` into the device's record, which is made once like any other, and makes no `pins` file. A
  record with `self` is given no number, at pairing or at its first state ("Devices paired before this release",
  below). Bash writes `door/confirmed/<device id>` as soon as the session's `paired` mark names
  the device; when the mark says `already`, only if that device's record has `self`. In the moment between, the state
  is `waiting` with no `pin`, and the script shows no line. No other code
  carries `self`: a code made by `auster pair NAME` always gets a number. Its tests are that plan's, written when that
  app is built (`mac-app.md`, T240).
- **Moving a device to a person's account** (HD12), when whose device it is was answered after the code was taken, so the
  device paired for the household.
  - Bash writes `door/moves/<device id>`, a file of its own that holds the account's id and an `end`, one hour on, and
    nothing else of the device's.
  - The program acts on it when that device next asks its state or `whoami`, which the app asks by itself
    (`phone/Auster/Chat.swift:134-138`). It acts only for a device whose record is of the household account, for an account
    that exists and is a person's, before the `end`: it renames the file to `door/moved/<device id>` and makes the
    device's `pins` file. From then on **a device with a `moved` file is of the account that file names, and of no
    other.** When that account has no record the device is refused, like any device whose account is gone; it never
    falls back to the household's. Every reader takes a device's account by this rule: the program's `lookup` and its
    check for a device already paired to a code's account (`door/routes.go:443`), and bash's `au_devices` and
    `au_cmd_account_remove`, so `auster status`, `auster device revoke` and `auster account remove` count, list and
    forget a moved device under the person's account. The record itself is not written again. Anything else moves nothing, and the file is
    removed: the household's id, an account that is gone, a device already on a person's account, a file past its `end`.
  - The device's script asks its state every five seconds in the two minutes after a load, and within thirty seconds
    after that while its page is in front (section 5), so the number shows on
    the device without anything done on it. Bash says "Waiting for iPhone to show its number…", waits for the `moves`
    file to go, up to 60 seconds (`AU_MOVE_SECS`; a test shortens it with `AU_PAIR_MOVE_SECS`), and then asks for the
    number as below.
  - If the file is still there: "Open Auster on the iPhone. It will show a number; then type `auster device confirm`." The
    request stands until its `end`, and the device moves and shows its number when its page is next in front before
    then. After the `end` the device stays shared, `auster status` no longer says it waits to be moved, and the way back
    is `auster pair` and the person's name. So a shared iPad nobody opened does not leave the household account days
    later, under whoever picks it up.
  - Until the number is typed the device has moved and has no history, like any device that waits.
  - The device's conversations then go to the account (section 5, "The device's copy and the Mac's").
- **Nothing waits on the device.** The pairing page shows "Paired. Number for the Mac: 4 7 1 9" for two seconds and goes on to the
  chat page at once, as today. The app saves the Mac only when the chat page loads (`phone/Auster/Model.swift:224-227`), and
  its "Scan again" button sits under the pairing page (`phone/Auster/App.swift:63-65`), so a wait there would change the app's
  flow. There is none.
- **The number then stays in a line over the chat page** until the Mac answers: "Sam, the conversations on this device,
  and new ones, will be kept on the Mac. Whoever runs the Mac can read them. To carry them between your devices, the Mac
  needs this number: 4 7 1 9. If the Mac is not asking for it, type `auster device confirm` there." The script shows it,
  from the state's `pin`, with the account's label from `whoami`. Its last sentence is for a device of before this
  release (HD9) and for one whose prompt at the Mac has gone: nothing at the Mac waits for the number then.
- **Once it is on, the person is told on their own device.** In the usual pairing whoever runs the Mac holds the
  device, and the waiting line goes the moment the number is typed, so the person whose conversations become readable
  may never have seen it. At its first `on` the script shows a line, once for each device, closed by a tap: "Sam's
  conversations are now kept on the Mac and carried to Sam's other devices. Whoever runs the Mac can read them." It
  stays until it is tapped, over later openings too, and the script's notes keep that it was closed.
- **`auster pair` asks in Terminal,** after the code's window has closed (`au_qr_leave`, called at `common/auster:2644`). With no
  name given it asks first whose device it is (section 5b), and Return alone ends there, with the device shared and nothing
  more asked. For a person: "iPhone has
  paired, for Sam. To let it carry Sam's conversations, type the number it shows, then Return. Return alone leaves it without
  them. If the device in your hand shows no number, another device took the code: `auster device revoke` revokes the one
  that paired, iPhone." `scripts/phase-4/codes.sh` gains a check that Terminal has the keyboard at that moment.
- **How the number is read.** Bash reads `door/pins/<device id>` for the one device this session paired (`sessions/<s>.paired`), and compares
  with no other device's. The program writes that file just after the pairing, so bash waits for it, up to five
  seconds, before it asks. With no file by then it asks nothing and says: "iPhone shows no number yet. Open Auster
  on it; it will show a number; then type `auster device confirm`." Spaces and tabs are taken out of what was typed, since the device shows the digits spaced. What is
  left must be four digits, and is compared as text, not as a number: `0471` is not octal, and `471` is not `0471`.
- **The right number** makes `door/confirmed/<device id>`, a file of bash's own that holds the account's id. It counts
  only while that is the device's account. The program removes the device's `pins` file when
  it next sees the device, and the state turns `on`.
- **A wrong one:** "That is not the number." Three tries, then the words on revoking again. The device stays
  waiting, and `auster device confirm` asks again later. `auster pair` still ends with exit 0: the device did pair,
  and a script that reads the exit status is told so.
- **Return alone,** or the end of input, makes `door/declined/<device id>`, a file of bash's own. The state turns `off` with
  `declined`, and the line leaves the device. The device's `pins` file stays, so that the same number shows again when
  `auster device confirm` takes the `declined` file away. The device chats as before. Terminal says: "iPhone is paired without
  Sam's conversations. `auster device confirm` adds them later."
- **Until then the device chats, and has no history:** every history path is refused, with the state `waiting`. Someone who
  took a code gets what they get today, and nothing that was said before.
- **A code used by a device already paired to that account** (`door/routes.go:443`) pairs nothing new. If that device is still
  waiting, `auster pair` asks for the number it already shows.
- **Later, or over SSH:** `auster device confirm` lists the devices waiting or declined, and asks for the number of the one
  chosen. For a declined device it removes the `declined` file first, so that the device shows its number again.
- **The number is in no other place:** not in `auster status`, `auster report` or any log.
- **A PIN beside the code on the Mac's screen would guard nothing:** whoever sees the code sees the PIN. The number has to be
  made after the code is taken, and shown on the device.
- **What it costs, counted.** Adding a device from the App Store was nine actions (`phone-app.md`, section 4) under a bar of
  fewer than ten. Pairing by name stays nine, since the device chats without the number; a shared device by the unnamed
  way is ten, with its Return at the question (section 5b). A device that is to carry history adds
  one at the Mac, the number and Return, which makes ten. That is at the bar, not under it. HD2 accepted that.
  With no name given, the question of whose device adds one more: eleven, accepted for that way (HD15, decided
  2026-12-11). A person's first device costs one more than a later one, the yes at making the account: eleven by name and
  twelve with a new name given at the question, accepted for a first device (HD17, decided 2026-12-11).
- **What it does not stop:** someone in the room who pairs their own device and reads its number out to whoever is at the Mac,
  while the device that was meant says the code was used. The prompt's words name that sign.

**Devices paired before this release** get no special path (HD9). One that is on a person's account has no number. The
rule is one for old devices and new: a device of a person's account with no `pins` file, no `confirmed` file and no
`declined` file, whose record has no `self`, gets a `pins` file when it next asks its state, and shows the number's line
like a new one. It is confirmed with
`auster device confirm`. A device nobody knows then waits, unconfirmed, and `auster status` shows it.

**At rest.** Files of mode 0600 in a folder of mode 0700, readable by the Mac's own user account, and protected when the Mac is
off by FileVault if the household turned it on. No further encryption: a key held on the devices would shut out the memory
plan's night work, which reads conversations on the Mac (`local-layer.md`, M4a), and a key held on the Mac beside the files
protects them from nobody.

**What the admin can read: everything** (HD8). Whoever runs the Mac can open every person's conversations as files. Until now
a person's conversations were on their own device alone. Three places are to tell it plainly: the guide; `auster account add`,
once ("Sam's conversations will be kept on this Mac. Whoever uses this Mac's account can read them."); and the two lines
on the person's own device, above. No command of Auster's prints a conversation, and no log, report or notification holds a
conversation's text, name or id. `docs/conventions.md`, section 2, does not yet cover conversations: the build adds that rule
there and to the comment in `door/main.go:23-24`.

**A revoked or lost device holds the account's whole history,** not only what was typed on it. Until now a lost phone held its
own conversations. The Mac cannot reach in: the device keeps what its page store held until its app or its browser's data is
deleted. The guide is to tell this where it tells of revoking a device, and the two commands say it where the admin
acts, in words that are true of a device that pulled conversations nobody opened on it. `auster device revoke` gains:
"It still holds every conversation of Sam's that had reached it, until the app or its data is deleted on it."
`auster account remove`'s question gains: "Its devices still hold every conversation that had reached them, until the
app or its data is deleted on them." Emptying a device's store when the Mac refuses it is
not in this plan (section 13).

**The Mac's backups** (HD5). `store/`, `engines/` and `door/` are left out of Time Machine (`common/driver.sh:333`, `:338`).
`history/` is the only thing in the data root that cannot be fetched or made again. In the backup, a lost disk's files
come back, but its accounts and devices do not, since no backup holds `door/`. So the folders that come back are kept in
`history/restored/`, and each is offered back to the person of its name when their account is made again (HD19;
section 5, "A Mac whose `door/` was made anew"). A deleted conversation stays
in older backups until they age out, and a `history/` put back from one shows again what was deleted since. Out of it, a lost disk loses every
conversation: the devices pair with the new Mac empty (section 5), so nothing comes back from them. Recommended, and decided: in the backup. The guide is to tell that deleted
conversations live on in older backups, and `docs/plans/backup.md` changes with the build.

**Deleted with its account.** `auster account remove` unlinks the account's record first, which refuses its devices from their
next request (`au_cmd_account_remove`, `common/auster:2307`), then deletes `history/<account id>/` whole, kept documents with it, and tells so in its
question: "Sam's devices are refused from their next request, and Sam's conversations kept on this Mac are deleted,
those deleted in the last 30 days with them. They cannot be brought back." Nothing of it goes to `history/restored/`:
a removal is meant, and what is set aside there is what a restore or an older release left. `auster remove` deletes everyone's history on the Mac, `history/restored/` with it, and its question is to tell that too ("Delete all of
it, the models and everyone's conversations kept on this Mac included?"); the guide's page on
removing (`site/pages/remove.html:30`, which today has conversations kept in each device's browser) changes with the build.

**Deleting a conversation** takes it off every device of the account at its next pull. On the Mac it is kept for 30 days, out
of every device's sight, and then removed (HD6). Without that, a slip, a child, or a fault in the page that deletes through
IndexedDB would destroy a person's history on every device beyond recall, and the page's "delete all" on one device would empty
them all.

**Devices paired for the household** (HD3) carry no history, so nothing changes for them: a shared iPad shows what was asked on
it, as `phone-app.md`, section 7, has it. **The Mac's own browser** is on the household account too (`auster open`,
`au_cmd_open`, `common/auster:2903`), so it is left out with them and needs no rule of its own (HD4); and no history path answers on the
loopback listener. **Auster's app on the Mac does not use that listener,** if `mac-app.md`'s MW14 holds: it pairs over HTTPS
as a device, so every rule here for a person's device holds for it but one, the number (above).

**A script in someone else's page.** It comes from the Mac over the same encrypted connection as the page, and it reaches
nothing but the Mac. In the app the page is kept to the Mac whatever it runs (`phone-app.md`, section 6). It can read every
conversation on the device, as the page's own code can.

**A paired device can fill the Mac's disk** up to its account's limits, and never below the disk's floor.

## 7. What changes on the Mac

1. **`door/`:** the store and the paths; `history.js` and `history-pages`, both embedded; the handling of `/`
   (unpacking, the script's line, the policy, `no-cache`); `door/sw.js`, embedded, answered for `/sw.js` on the HTTPS
   listener in place of the engine's; a `pins` file made when `newDevice` (`door/records.go:256`) pairs a person's
   device, and for an old device at its first state, with the number in `POST /pair`'s answer; `self 1` in the record
   and no `pins` file for a `self` code, when the Mac's app is built (section 6); the account's `kind` read from its
   record; the check of
   `door/confirmed/` and `door/declined/` on every history request, and of `door/moves/` when a device asks its state or
   `whoami`, with the file renamed into `door/moved/` and no record written a second time; the watch of the page's chat
   request, the start's marker and the open
   conversation's address in `history.js` (section 5); the files for `auster status`; `connect-src 'self'` joined to
   `pagePolicy` (`door/engine.go:35`); and the store's own root, made from `-data` (section 5). `forget` (`door/records.go:276`) and
   `au_device_forget` (`common/auster:2252`) also remove a device's `confirmed`, `declined`, `moves`, `moved` and `pins`
   files, and both of its `seen` files: `door/seen/<id>` and `history/<account>/seen/<id>`.
2. **`door/pair.js` and the pairing page:** the number shown for two seconds; section 5's three texts for a device
   paired again, chosen by the answer's `from` and `to`; **no clearing from the household account to a person's**
   (HD18), and the clearing as built for every other way; `AusterHistory` deleted last; and a clearing that did not
   finish stops there, with its words and its button. No wait. `POST /pair`'s `other-account` answer gains `from` and
   `to` (`door/routes.go:472-473`).
3. **`auster pair`** with no name asks whose device it is once a device has paired, writes the move, and asks for the
   number; with a name it asks for the number alone; either way it makes the account when there is none, after a yes,
   which `auster pair NAME` asks before it shows the code (section 5b, section 6; HD17); **`auster device confirm`** is new; **`auster account add`** makes the account's history folders and its `name`, offers back history kept under that name after a restore (HD19; section 5), and gains its
   sentence; **`auster account remove`** deletes them and gains its words, and forgets the devices that a `moved` file gives the account, with those whose record names it; it and **`auster device revoke`** gain their
   sentences on what a device keeps (section 6). Every new question goes through `au_ask` or
   `au_yes` (section 5b).
4. **`auster status`** says for each person's account whether its conversations are carried; for each of its devices whether
   it is confirmed, waiting, declined or waiting to be moved, and the day it last carried any; when history is off or a device is unfit, why,
   in a sentence with its code; and what `history/restored/` holds, in section 5's sentence, with the names. It reads
   `history/page`, `history/unfit`, `history/<a>/seen/`, `history/restored/*/name` and the five folders of `door/`,
   and opens no document. Built at step 7, and tested by T196 (section 8).
5. **`auster history off`** and **`auster history on`** (section 10, rollback): a file of bash's own, `history/off`.
   **`auster history restore NAME`** (section 5).
6. **The data root:** `au_root_check`'s list (`common/auster:506`), which checks only the folders that are there, takes
   `history`, `history/restored`, `door/confirmed`, `door/declined`, `door/moves`, `door/moved` and `door/pins`, and its
   second loop the account folders, each with its five. **`AU_DOOR_DIRS` (`common/driver.sh:1092`) stays as v0.2.0 has it.** `au_door_whole`
   requires every folder on that list (`:1101`), and `au_door_prepare` (`:1177`) deletes a `door/` that is not whole and makes a
   new one, with a new authority and no devices. A longer list would so take every household's `door/` away at this
   update, and every device would have to trust and pair again. The five new folders are on a list of their own and
   are made with `au_mkdir`
   (`common/auster:559`) in a step of their own, inside `au_door_prepare`, after `door/` is made or reused.
   **When that step runs.** An install always prepares `door/` (`common/driver.sh:1241`). An update prepares it only
   when the programs change, when a build before is still kept, or when `door/` is not whole (`:2282-2289`). The
   release that brings history changes `common/frontdoor`, so its update does prepare `door/`, and the folders are
   there before the new program starts. The step that makes `history/` and the account folders (item 9) runs in the
   same place, for the same reason.
   **A newer release's records.** `au_newer_records` (`common/auster:588`) is what keeps an older Auster from running
   over files of a format it does not know; its list is fixed, and names nothing of history's. It gains the records
   bash and the program share here: `history/id`, `history/off`, `history/page`, each account's `name` and `back` (those
   under `history/restored/` too), the files in its `seen/` and the marks in its `x/`, and the files in
   `door/confirmed`, `door/declined`, `door/moves`, `door/moved` and `door/pins`. Documents are not on it: the program
   answers `newer` for each by itself (section 5). T202 holds it.
   `auster
   remove` lists whatever the data root holds, so it lists `history` too (`au_left`, `common/auster:3051`), and its question changes
   (section 6); `auster report` holds nothing of it; the Time Machine step follows HD5.
7. **Two checks against `door/history-pages`** (waiting for the first release that moves the engine: section 9, step 7).
   - **The release gate** runs no engine (`docs/release.md`, "What the gate asks"). So the registry records, for each engine a
     build pins, the sha256 of its page, taken by `phone/test --page`, in a line of a new kind: `page`, the engine's id,
     the sha256. A released `engine` line is not edited, and a Mac of an older release passes over a kind it does not
     know (`docs/plans/v0.1.md`, A3). The kind is added to `registry.tsv`, `common/registry-lib.js`,
     `tools/check-registry`, the gate, v0.1's A3 and the registry's own tests (T39, T48). The gate checks that every
     `page` line has a line on the list with the current script's sha256.
   - **The update's test in isolation** fetches `/` from the candidate with `Accept-Encoding: gzip`, unpacks it with `gzip`,
     which macOS ships, and fails the candidate when the sha256 of the unpacked bytes is not listed. The old build then stays,
     as after any failed test.
8. **`tools/mint-id`** takes `h`, with the three other places section 5 names. It is the first thing step 3 does,
   with T47, since nothing can make `history/id` before it.
9. **The update that brings it, and a first install,** make `history/` and its id when they are missing, the folders of
   the accounts that exist, each with its `name` from the account's label (HD19), and `door/`'s five new folders
   (item 6), in the step that prepares `door/`. The same step moves into `history/restored/` every
   account folder whose account has no record; and the step that makes `door/` anew moves them all and writes a new
   `history/id` (section 5, "A Mac whose `door/` was made anew"). The update says section 5a's
   words. It confirms no device, and it leaves a `door/` that has paired devices byte for byte as it was.
10. **`docs/api.md`;** `docs/conventions.md`, section 2; `docs/plans/backup.md`; and the guide: its Phones and iPads page (what
    carries over, that household devices do not, what the admin can read, the number, what a lost device holds, what a
    restored Mac brings back) and its page on removing. Each sentence here that the guide is to carry gets its row in `docs/plans/site.md`, section 9, at the build.
    The privacy page (`site/pages/privacy.html`) keeps its promise: the household's Mac is the household's own device, so
    conversations kept there have not left it (owner, 2026-12-20, on the sixth pass: "The server is the device"). Only its
    wording follows history: a new phone no longer "starts with no conversations" once it is confirmed, and "kept on that
    person's devices" names the Mac too. Changed in the same release, with its `data-obligation` rows.

**In the app, nothing changes in the build households get.** The number is the pairing page's and the script's, and so are
the shared line and its message.

**The suite's stub engine** (`tests/stub-engine.pl`) is partly there already, from the photos and reuse plans: it
answers for the page's files, each gzipped (`page_file`, `:208-212`; `:311-317`), though with a stand-in for all but
`/`, and its stream carries `timings` (`:119-127`). What it gained at step 5 (`page_of`, `real_page`, `full_chunk`; T290), shown to work by
`scripts/history/stub-page.pl` (HM5): the page's real folder served as the engine serves it (each file's own bytes,
with its ETag and 304, and 415 without gzip), and the rest of the engine's fields in the stream (`id`, `model`, and
`reasoning_content` for a reasoning model's row); and a switch that has `/health` answer 503, as the engine's does while
it is away, where `tests/stub-engine.pl` had answered 200 always (the row "While open"; `DIR/away`).

**Where the page comes from, in each runner.**
- **`tests/run.sh`** runs with an empty HOME and no python, and its fixtures' test fails a stub or helper that names
  the real `curl`, `Library/Developer` or an engine's folder (`tests/t00-fixtures.sh:414-416`). It cannot unpack the engine. So one file of the page is tracked:
  `tests/fixtures/pages/b12359.html`, the unpacked `/` of `b12359` byte for byte (12,659 bytes); beside it `LICENSE.llama.cpp`,
  llama.cpp's MIT licence whole with its copyright line, and a `README` giving the build, the path it was unpacked
  from, the size and the sha256, as `tests/fixtures/templates/README` does; `README.md`'s License section gains "One
  file of llama.cpp's chat page is kept under `tests/fixtures/pages/` for the tests, under its own MIT license." The test gzips it with `gzip`, which macOS ships, for the stub to serve. T200, T201 and the update's
  check use it, and its sha256 is the one on the list. Each engine build a recipe pins adds its own file.
- **`phone/test`** needs the page's whole folder, 9.8 MB. It unpacks that from the pinned engine's archive, as
  `scripts/history/unpack-page.py` does; none of it is tracked.

**Existing files of the suite that change:** `tests/t00-fixtures.sh` (the page fixture's size and sha256, and that the
list has its line); `tests/door-helpers.sh` (its list of `door/`'s folders, line 98, and a way to start the door
with the limits' flag); T47 (the
kind `h`); T39 and T48 (the kind `page`); T176's file (a case for each of the pairing page's three texts, what each
clears, that the page keeps only on `from` `household` with `to` `person`, with the mutant "kept on any `from`
but household", and the number
in `POST /pair`'s answer); T82 and T178 (`tests/t82-key-revoke.sh`, `tests/t178-pair.sh`), which hold today that
`auster pair` with a name no account has makes nothing and exits 1, and come to hold HD17's question and its no, and
exit 2 for a name that is no label; and `tests/run.sh`, which finds Go for T206 and hands it on (section 8). One new
helper, `tests/history-helpers.sh`, holds what T192 to T199 share: a person's device paired and confirmed, and the
shared fixture's documents (section 5).

**In the app's test build only,** `phone/test` needs two things it lacks today, and has the third. It has one simulator, one app and one web
view store with a fixed id (`phone/Auster/Chat.swift`); it presses elements by id (`phone/Auster/TestWays.swift:141`) and can type one message into the real page and send
it (the `ask` way, `:84-108`, `:144`); and
it reads only the app's screen names, never the page. So `TestWays` gains:
- **two devices:** the second simulator the harness can already make, both booted, each with the test app (or, if two booted
  simulators prove too slow, a test way that names the store's id). `phone/test` is written for one device today, with
  one simulator, one folder and one app in its globals, so its helpers come to take the device as an argument;
- **a `js` way,** which runs a file's content in the page with `evaluateJavaScript` and appends its result to a file;
- **typing is there already:** the `ask` way types a question into the page's message box (`insertText`), presses
  Send, and waits for the answer to be whole. It is used as it is, and gains only what a row needs and it lacks, such
  as text typed and not sent.

`t_release` already checks that `TestWays` is not in the release build, and goes on doing so.

## 8. Tests

**The Mac's side, in `tests/run.sh`:** the committed front door against the stub engine, the test client with `/usr/bin/curl`,
and Auster's own commands, as `front-door.md`, section 15, has them. Mutants in `tests/mutants/`, each seen red. Numbers from
T192. T196, which the fourth pass left unused, is now what `auster status` says (section 7, item 4), which had no test.

**Accounts on the development Mac's own install** (owner, 2026-12-12: "it is ok if you need to set up a user or two to check
memory and cross memory privacy functions, this install is more or less a throw away"). Where a check needs a real device and a
real model, such as two people's devices kept apart, a test account or two may be made there with `auster account add`, and is
removed with `auster account remove` when the check is done. Everything a tool can reach stays in the suite and the simulator.

A test that checks that something does **not** happen waits until it could have, and then reads the Mac's files (the gotcha of
2026-12-10, "'Nothing happened' was checked before it could have", `memory/gotchas.md`).

**The limits' test way.** The program takes a flag that only tests pass, `--history-test-limits`, which sets the sizes, the
counts, the disk's floor and the 30 days to values given with it, as `AU_PAIR_SECS` does for bash's wait. Its value is
one word of `key=value` pairs with commas between, any of them left out: `conv=`, `group=` and `account=` in bytes,
`docs=` and `marks=` as counts, `floor=` in bytes, and `days=` and `tick=` in seconds. `days` is how long a deleted
document is kept, and `tick` how often the program sweeps and looks for a `back` request, a minute when not given; so
a test of the 30 days and of `restore` waits seconds. A key it does not know stops the program at its start. A floor set
above the disk's free space is how the floor's refusal is shown. T199 checks that no launchd file and no
command of Auster's passes it.

**Three things the tests need that the suite does not give today.**
- **Go, for T206.** Tests run with an empty environment and an empty HOME. So `tests/run.sh` asks `tools/build-frontdoor
  --go` for Go's path before it empties the environment, and passes the path and Go's own folder in (`AU_TEST_GO`,
  `AU_TEST_GO_HOME`). Under an empty HOME, `go test` also needs to be told where its cache and its path are, and to
  fetch no other toolchain: T206 runs it with `GOCACHE` and `GOPATH` under that folder, `GOTOOLCHAIN=local`,
  `GOFLAGS=` and `CGO_ENABLED=0`. With no Go on the Mac, T206 fails and says so: the suite is run where the front door is built.
- **A terminal that can be typed into later, for T195.** Its `AU_TTY` is a FIFO, made with `mkfifo`, which macOS ships.
  T178's empty regular file gives the end of input at once, which T195 counts as declined; and the number is known only
  after the device has paired. Three things the sixth pass's builder met, kept here so they are not met again:
  the test holds the FIFO's writing end open itself for the whole case (`exec 7<> fifo`), or bash's first read sees
  the end of input as soon as one answer's writer closes, and starts the commands it does not mean to answer with that
  end closed; the door's limit on pairing (ten, then one each six seconds) is met by a file that pairs this often, so
  the helper waits and tries again on `busy`; and pairing a device again with its cookie needs the page's `Origin`.
  The file takes about two and a half minutes, most of it those waits.
- **A body held back, for T199.** `curl` waits for the whole upload before it shows an answer, so it cannot show that
  a refusal came before the body was read. The test speaks HTTP/1.1 through `openssl s_client`, which macOS ships:
  the headers with `Expect: 100-continue`, then a wait, and the answer read with no byte of the body sent.
- **A way into the script's pure parts, for T207.** `door/history.js` gives them to the stand-ins through one export
  hook, and they are synchronous: JavaScript for Automation runs no event loop.

**The worker's row is not in this build's suite** (the sixth pass, under "Does it ship?"). The app's web view has no
worker, so the row "The page's worker taken away" needed a macOS web view harness built for it alone, and the front
door of the release before to plant the old worker. What it showed is measured (HM6, by `scripts/history/hm6.py`), and
what the door sends is held by T200 and T206, text and bytes. The harness is no app of Auster's and would be replaced
by the Mac app's own tests, so it gets no more work now; section 13 keeps the row for then, and HM6 is run by hand
once more at step 6, against the built door.

| Test | Passes when | Mutants |
|---|---|---|
| T192 By account | Two devices of one account and one of another: a document one puts, the second lists and gets byte for byte. The third lists nothing, and its GET, PUT, DELETE and `changes` for that id are refused, for `c/` and for `g/`. A PUT with the cookie and no `Origin` is refused. A household device gets `off` (`household`) and every path refused. On the loopback listener no history path answers. With the stub engine stopped, a PUT and `changes` still answer | the store keyed by device; the account taken from the request; the paths on both listeners; a household device served; the history paths refused while the engine is away |
| T193 A stale write | A write based on an old number gets 409 `stale` with the Mac's number and changes nothing, and so does one based on a number above the Mac's; on the right number it is taken. Three writes, the front door restarted, and the fourth gets number 4 | the number not compared; the counter only in memory and not rebuilt |
| T194 Not confirmed, and moved | A device paired for a person: state `waiting` with its `pin`, which is in `door/pins/<its id>` and in no record, every history path refused, a chat answered. Confirmed: `on`, the `pins` file gone and no `pin` in the state. A `confirmed` file that names another account confirms nothing. Declined: `off` (`declined`), and so with both files there. Declined, its `pins` file is still there, and with the `declined` file taken away the same number shows again. Revoked: its `confirmed`, `declined`, `moves`, `moved` and `pins` files gone. **Revoked with a write under way** (T206's hook): the write is dropped and no file is left. A person's device with no `pins` file, as before this release, gets one at its first state. The probe device never gets one. **After each of these the device's record is byte for byte what pairing wrote.** **The race,** in Go, with T206's hook: a revoke between the program's read of the record and its write of a `pins` file, and the same at a move, leaves the device revoked and no file of its behind. **Moved:** a household device with `door/moves/<its id>` naming a person's account is, at its next state or `whoami`, of that account, `waiting` with a `pin`, and the file is in `moved/`; `whoami` names the new account; with the household's id, an unknown id, another device's file, a device already on a person's account or a file past its `end`, it stays as it was and the file is gone. The person's account then removed: the moved device is refused at its next request, `auster account remove` counted it, and its five files are gone. **`POST /pair`'s `from` and `to`** (HD18), for each way: a household device's cookie and a person's code, `household` and `person`; a person's device and another person's code, `person` and `person`; a person's device and the household's code, `person` and `household`; a moved device, its record still the household's and its `moved` file naming A, with B's code, `person` and `person`; a code with no record behind the cookie and a `was`, `gone`. The `self` clauses are `mac-app.md`'s (T240), written when that app is built | a moved device's `from` read from its record; `from` taken from `was`; the device not looked for again before the rename; the paths open before the number; the file left behind; a move with no `pin`; a move to an account that is gone; the record written a second time; a move acted on past its `end`; a `confirmed` file for another account honoured; a moved device falling back to the household account |
| T195 Whose device, and the number, at the Mac | `auster pair NAME` asks after the code's window closed. The right number confirms; so does `4 7 1 9` for `4719`, and `0471` for `0471`. `471` and `47190` do not. Return alone, and the end of input on `AU_TTY`, record declined, and Terminal says the device is paired without the conversations. Three wrong ones end with the words on revoking, the device still waiting, and exit 0. With no `pins` file five seconds after the pairing, no number is asked and the words on `auster device confirm` are said. With two devices waiting, the other one's number is refused. A code used by a waiting device of that account asks for its number. `auster device confirm` does the same later, for a declined device too. `auster pair NAME` for a name with no account asks its yes before any code is shown; on yes it makes the account and its folders, and tells who can read; a no, and the end of input on `AU_TTY`, make no account, show no code and pair nothing; Return alone is asked again (HD17). A name that is no label (`../x`) is refused with exit 2 and no question. **With history set aside under that name** (`history/restored/<id>/name`, T204's fixture): after HD17's yes the offer is made, with the name and the date; yes gives the folder to the new account whole, and `restored` no longer has it; a no, Return alone asked again, and the end of input leave it where it was and give the account an empty folder; a name that differs only in case is offered, another name is not (HD19). With `history/off`, `auster pair NAME` pairs, says that no number is asked, and asks none. **`auster pair` with no name** shows the code at once and asks nothing before a device has paired (the test waits one second with no device, and nothing has been read from `AU_TTY`); then it asks whose device it is, with its sentence on leaving it shared. Return alone, and the end of input, leave the device on the household account with no `moves` file and no number asked. A person's number, or a new name after its yes, which makes the account and tells who can read, writes `door/moves/<device id>`, with its `end`, for the device this session paired and no other; a no to that yes, and the end of input at it, make no account, write no `moves` file and leave the device on the household account; a reply of digits is the list's number even when an account's label is those digits. The words on waiting for the number are said; once the test client has asked its state the number is asked, and the right one confirms. With the state never asked, the words on opening Auster on the device come after the wait (shortened by a test's variable, as `AU_PAIR_SECS` is), and the request stands until its `end`. Every question comes through `au_ask` or `au_yes`: the test answers each on `AU_TTY`, and a search of `common/auster` finds no `read` from the terminal in this plan's commands outside those two. A code from `auster pair NAME` is never confirmed without its number, whatever the session. The number is in no log, `status` or `report` | any number taken; a number matched in part; the number compared as a number; another waiting device's number taken; the number logged; the question asked before a device paired; Return alone taken as the first person; the move written for another device; any session's device confirmed unasked; the number asked while history is off; the account made without its yes; Return alone taken as the yes; a no that still makes the account; a no to `auster pair NAME` that still shows a code; a no at the question that still writes the move; set-aside history given without its yes; offered under another name; a no that still gives it |
| T196 What `auster status` says | For a person's account with a confirmed device, a waiting one, a declined one and one waiting to be moved: each is said so, with the day a device last carried anything, from `seen/`. With `history/off`: that it is switched off. With an `unfit` line for a device: the sentence for its code, and none for a code not on the list. With `history/restored/` holding two folders, one with a `name` and one without: the sentence, the one name, and the count of two. With a `name` that is no label Auster prints, or one an account already has: counted and not named. A household-only Mac says nothing of numbers. No number, id or name of a conversation is in what it prints | a waiting device said confirmed; the restored sentence left out; a `name` printed unchecked; the number printed |
| T197 Deleted, kept and back | A delete moves the file to `k/` and leaves a mark that holds kind, sha256, number and the time of the deletion, and no id. The change list gives `deleted` with a `name` and no `id`. A GET, a later PUT and a second DELETE of that id get 410 with the mark's number; a DELETE of an id never seen gets 404. A conversation and a group of the same id are deleted, kept and marked apart. `auster history restore NAME` asks its yes, and then the document is listed again with a higher number and its mark is gone. A kept document past its days is removed and its mark stays. A document last written 40 days ago and deleted now is still kept, and comes back with `restore`. A group is deleted, kept and brought back the same way | the file left in `c/`; no mark; the mark holding the id; a kept document served; never removed; the age taken from the last write |
| T198 With its account | `auster account add` makes the account's folders and its `name`, a record whose `label` is the account's; `auster account remove` deletes that account's folder and no other, and its question tells it, that nothing can be brought back, and what its devices still hold; nothing of it is in `history/restored/`; `auster device revoke` says the same of the one device; the household's is refused. A device moved to the account is counted and forgotten with it. A PUT for an account whose folder is gone gets 500 `failed` and makes no folder. A folder the program does not know inside an account's (`s/`) changes no answer and goes with the account | the folder left; every account's deleted; the program making the folder; no `name` written |
| T199 Names, sizes and identity | An id with a slash, dots, a percent escape or 65 characters is refused; a file's name is the id's sha256. Each gets its own refusal: no `Content-Type`; a body that is not JSON; a conversation row with another id; a message with another `convId`; a body over the limit; a group over 64 KiB; an account over each of its limits, groups counted with conversations and kept documents among the documents; the disk under its floor; `since`, a base or a database's version that is not digits (`invalid_request`); a page not on the list (`not_this_page`); a base of 3 for a document that is not there (404); an `unfit` body over 4,096 bytes; an `unfit` body with a second key. The documents are the shared fixture's (section 5), and a document missing `conv` or `messages` is refused. A document taken has, in its second line, the page and the version its headers gave. A waiting device's PUT is refused before its body is read: the test sends the headers and holds the body back (above). With some documents and some kept, together at the count's limit, a new document is refused, and an update of one there and a delete are taken. A delete is taken with the account at its limits and the disk under its floor; at the marks' limit the oldest mark with no kept document is dropped. The test flag is in no launchd file | the id as the file's name; no limit; identity not checked; the body read before the state; a delete refused for a limit; the page's header not checked; kept documents not counted among the documents |
| T200 How `/` is served | A listed page comes back with the script's line once, naming its sha256, with one `Content-Security-Policy` header that holds `script-src`, `worker-src` and `connect-src 'self'`, the right `Content-Length`, and still unpacks; the page's other files carry the same header; `HEAD /` has the same headers; there is no `ETag`, and a conditional `GET /` gets 200 and no 304. The page is the tracked `tests/fixtures/pages/b12359.html`. **`sw.js` on the HTTPS listener is Auster's own worker,** byte for byte the file `door/sw.js`: the same for a listed page and one not listed, and with history on and off, and the stub engine is never asked for it; it is sent with `no-cache`. Its text is held to its three steps in order: every cache deleted, `self.registration.unregister()` called with no `await` and no `waitUntil` of its own, then the throw; and it has no `skipWaiting`, no `clients.claim` and no `fetch` handler. On the loopback listener `sw.js` is the engine's, byte for byte. `/` carries `no-cache`. `history.js?p=` gives the working script for a listed page and the idle one for any other. A page not listed, and the page on the loopback listener, come back byte for byte, with state `off` (`page`) and `auster status`'s sentence | the line always put in; the engine's `sw.js` passed on; `await` put before the unregister; `skipWaiting` added; Auster's worker served on loopback; the list not read; the script served for any `p`; a 304 passed on; the photos plan's directives dropped from `/` |
| T201 An engine with another page (waits with the registry's `page` kind: section 9, step 7) | An update whose candidate serves a page not listed fails its test, exit 3, with the old build serving; the release gate refuses a registry whose `page` line has no line on the list, and a reader of the release before passes the `page` kind over. **And the two halves together** (the gotcha of 2026-12-09, "Two halves tested against stand-ins"): the update's check and the front door judge the same bytes, both listed, and both not listed after one byte of the page changes | the check left out of the test; out of the gate; the driver hashing the gzipped bytes |
| T202 The data root | `au_root_check` refuses a `history`, a `door/moves` and a `door/pins` that is not a folder of this account's; `auster remove` lists it and its question tells of everyone's history; `auster report` and `logs/door.log` hold no id, name or text of a conversation, **and no file's path: a write made to fail (its folder made read-only) is logged with the account's id and nothing of the error's own words**; an `unfit` with a code not on the list, or free text, is refused and written nowhere, and a revoked device's line is gone from `history/unfit` at its next write; a file of format 2 is answered `newer` to a GET, a PUT and a DELETE, and left as it is; **a `history/id`, a `door/pins` file and a `door/confirmed` file of record format 2 each stop this Auster's commands with `au_newer_records`' words.** Built at step 3 for the store's clauses and step 4 for `door/`'s; Time Machine as HD5 decides is its last clause, at step 7 | `history` left out of the list's message; an id logged; a failed write's path logged; any `unfit` text kept; a newer file written over; history's records left off `au_newer_records`' list |
| T203 Off and on | `auster history off`: the state is `off` (`switched-off`), the paths are refused, `/` comes without the line, the files are untouched; `on` puts it back | off deleting the files; off leaving the paths open |
| T204 What the update and the install do | The update says section 5a's words, makes `history/`, its id, a folder for each person's account and `door/`'s five new folders, and confirms no device. **From a `door/` as v0.2.0 made it, with a person's paired device:** `tls/root.crt`, `accounts/` and `devices/` are byte for byte as before, and the device is still paired. **A first install** makes `history/` and its id too. The folders of the accounts that exist each get a `name` with the account's label. **`door/` deleted whole with `history/` kept,** and the installer's step run: every account folder is in `history/restored/` with its `name` and its documents byte for byte, `history/id` is another, and `auster status` says its sentence with the names. **Then `auster account add` with one of those names** (HD19): the offer, and on yes the folder is the new account's, whole, with its `seen/` empty, and a device paired and confirmed for it lists every document; T195 holds the answers other than yes. At an update with `door/` whole, a folder whose account has no record is moved the same way, the others stay, and `history/id` stays. Built at step 4 for `door/`'s five folders and step 7 for the rest | a device confirmed by the update; no folder made; the new folders added to `AU_DOOR_DIRS`; `history/id` kept when `door/` is new; a folder moved whose account has its record; a restored folder's `name` lost in the move |
| T205 The list | Every page a recipe pins, and every page a household may still run, has a line whose second field is the sha256 of the current `door/history.js`; every `page` line of the registry is among those pages (this clause waits with the kind: section 9, step 7). That the program's copy of the list is the file bash reads needs no test of its own: every run of the suite already holds `common/frontdoor.src` to `door/` (`tests/run.sh:18-21`) | the second field not compared; the registry's `page` lines not read |
| T206 The store, in Go | Runs `go test` on `door/` with the Go that `tools/build-frontdoor` names, found before the suite empties its environment, and the environment above: the file's name from an id; the second line; the number's comparison; **the race,** with a hook that pauses between reading the number and the rename, so that of two writes at once one is refused; with the same hook, a device's second PUT while its first is read gets `busy`, and T194's revoke races; the counter rebuilt, and an interrupted write's unfinished file swept then; the script's line put in once, and not at all with no `<head>`; `/sw.js` answered from the embedded file without the engine asked, the same bytes whatever the script's file holds | no lock for an account; the line put in twice; two PUTs of one device read at once |
| T207 The script's pure parts | Under JavaScript for Automation with `tests/door-js.js`'s stand-ins, as T176 runs the pairing page's script. **Its documents are the shared fixture's** (section 5): what it makes from the fixture's rows is the fixture's document byte for byte, and it reads that document back into the same rows. **The joining rule,** one case for each clause of section 5, the message deleted on another device among them. **Applying a pull:** rows the notes do not know are kept and mark the conversation; a conversation with changes is joined, not overwritten; a document with a message's id from another conversation is not applied. **The start's compare:** ids the notes lack mark a conversation as changed, and so does a row's `lastModified` later than the notes'. **The store check,** with near misses: another name, another version, a table missing, a key changed; the start's marker with eleven of its twelve ids, with an id it does not know, and in another form; an address of another form; the notes' open at a higher version closes an older connection. **The watcher's reduction:** a completed transaction's calls reported and an aborted one's not; a key range and a `clear` turned into the keys read; `clear` and `deleteDatabase` never a person's delete. **Whose device:** notes of another account, and nothing sent: carried conversations are taken off, and unsent ones and those the notes do not know held back from the new account; notes a household device wrote hold back only what they name; the state's account changed from the household's to a person's, and the script goes on; changed any other way, and it stops and sends nothing; `auster.account` written when it is missing or another than `whoami`'s. **Loading again** waits for `/health` to answer 200 | one for each clause of the join (children not joined; the Mac's message always taken; a message deleted here brought back; a message deleted on another device brought back; the row's rule; `currNode` taken from the Mac); a pull removing rows the notes do not know; one for each clause of the check; an aborted transaction's calls counted; `clear` taken for deletes; another account's unsent conversation sent; a conversation the notes do not know sent to the new account; a household device's notes deleted while they name a conversation; a tab that goes on under another account; the page loaded while the engine is away |

Three existing mutant runners need to see these red. `tests/run.sh --mutants` already copies `door/` and builds it for a mutant
under `door/` (`tests/run.sh:63`). T202's old mutant "`history` not checked" could not go red, since `au_own_tree` already
refuses a folder others can write; it is replaced above.

**The real page, in `phone/test`,** with two devices (section 7), a front door each run builds for itself (below), and the engine's own page (HM5
decides whether from the stub or a real model). The stub's rows were held to a real model's once, through the front door, at step 5 (HM5, `docs/history.md`): they were the same. The test types into the page and presses its button; it does not write the
page's store itself, since the page's own writing is what is under test. Mutants in `phone/mutants/`.

- **`phone/test --mutants` changes.** It copies only `phone/` today (`phone/test:1015`) and runs the committed
  `common/frontdoor`. For a mutant under `door/` it copies `door tools common tests` as `tests/run.sh` does, runs the copy's
  `tools/build-frontdoor`, and uses that copy's front door. Without this, no mutant of `door/history.js` can be seen red.
- **Every run builds its own door,** green or mutant: from a copy of `door/` whose `history-pages` has the one line for
  the page under test and the copy's own script (section 5, "A line is made by a green run"). With the committed list, a
  mutant would change the script's sha256, the door would serve the idle script, and every row would go red whatever
  was changed.
- **Existing tests that change** once `auster pair` asks for a number: `paired()` and `t_pairing` pair for the household, which
  asks nothing, and stay as they are; a new helper pairs for a person and answers the number from the page.
- **The waits.** A row that says nothing is sent waits 40 seconds, past the script's 30-second round, and then reads the Mac's
  files.
- **`phone/test --ipad`** runs the same table, with both devices iPads, and is part of green (criterion 3).

| Test | Passes when | Mutants (in `door/history.js`) |
|---|---|---|
| Carried, whole | A conversation made on the first shows on the second at its next opening, with every message's text in order, opens, and takes a message that then shows on the first. A photo, a group, a pin and an edited message each show on the second | nothing pulled at the start; nothing sent; the attachment's field dropped; `currNode` not written; `g/` not pulled |
| While open | The second is open: unused, it loads again by itself and shows the conversation; used, it shows the line with its words, and the tap shows it; text being typed is never lost without that tap. While a slow answer is being written on it (the stub's 20 seconds, with no save between its start and its end), it does not load again until the answer ends. With the engine away (the stub's `/health` answering 503) it does not load again by itself, and does once `/health` answers 200 | loaded again whenever; the line never shown; loaded again mid-answer; the chat request not watched |
| The open conversation | The second has a conversation open, and the first adds a message to it: the second's store has none of it while that conversation is open, and the line shows. The second then deletes its own last message with the page's button: nothing the first wrote is deleted, on the device or on the Mac. Leaving the conversation, or the tap, shows the first's message whole. The same when both wrote and the join's result waits | a pull written into the open conversation; a held pull never written |
| Before the page's start | On a device whose page has never started, and on one given the old database `LlamacppWebui` (the fixture `scripts/history/hm1.py` makes, brought into `phone/`): the script writes nothing until the marker names all twelve, the page's own copy from the old database is whole, and it is then sent. A marker of another form: `start` is at the Mac within 40 seconds | written before the marker was complete |
| A household device | The line shows at the top and stays after a tap; the tap shows the message with its steps, drawn over the page, and the page's store has no row of it; at the first new conversation of a day it opens by itself, once, and folds when typing starts; nothing is sent for 40 seconds; a message is sent and answered, and one stopped with the page's button. The page on the loopback listener has no line. Moved to a person at the Mac (T195's way, with the page left in front): the number shows within 40 seconds with nothing done on the device, and once confirmed the line is gone and its conversations are on the Mac. **A device that was a person's, paired again for the household on the same Mac:** the pairing page asks with its words for that case, every conversation leaves the device, the unsent with them, and nothing is sent | the line on a person's device; the message written into the store; opened at every new conversation; the state asked only at the page's start; carried conversations left on a household device; a wrapper's fault passed to the page |
| At rest | Two devices in step for 90 seconds: the Mac's counter does not rise and neither page loads again | the script's own writes counted as changes |
| Leaving | A conversation made and the device put down at once: it is on the Mac (provisional in the simulator; a real iPhone's answer is criterion 5's session's). With `network hang`, a conversation made, then `network ok`: it arrives without the app being opened again | nothing sent on leaving; a failed send counted as sent |
| Renamed and deleted | Each on the first shows on the second; a delete moves the Mac's file to `k/`. Deleted on the first and changed on the second meanwhile: it stays deleted on both | deletes not sent; a 410 answered by sending again |
| The store emptied | With the app ended, the database's folder is removed, in two forms: both databases gone; and `LlamaUi` alone gone with `AusterHistory` kept. Each time the Mac keeps everything and the device gets it back | missing taken for deleted |
| Both write | With `network hang` on both devices, each writes in one conversation; then `network ok`: both messages are in both, as two branches | the second write dropped; the first written over |
| A device that never opened the page | The script makes no database; after the page's first start the account's conversations arrive. With the database never appearing, `db-missing` is at the Mac within 40 seconds | the database made by the script; written before the page's start finished |
| Moving in | A device with conversations from before, first confirmed: every one is on the Mac within 40 seconds, with nothing asked. The same for another store (another `history/id`). A household device sends nothing after 40 seconds. **A shared device made a person's own by a code** (HD18): a household device with conversations scans a code from `auster pair NAME`; the pairing page asks with its words for that case; after the yes every conversation is still on the device, and once confirmed every one is on the Mac under that person's account. **And one left from a person before:** a person's device with a conversation not yet sent, paired for the household with its clearing stopped before the notes, then made another person's own by a code: that conversation stays on the device and is never on the Mac under the new person | only those made since confirmation sent; a household device's notes deleted, and the conversation left from before sent to the new person; another store taken for this one; a household device's sent; the device cleared on household to person |
| Another account | Paired again for another person: the pairing page asks with its words for that case; after the yes nothing of the old account is on the device, carried or unsent, nothing of it is sent to the new account, and the new account's conversations show. **Revoked first, then paired for another person** (the Mac has no record, the device says what it was): the same. **A household device revoked first, then paired for a person:** cleared too, since only the device says it was shared | the old ones sent to the new account; the old account's conversations left on the device; `AusterHistory` deleted first; a clearing that failed going on to the chat; a revoked device's word taken for the Mac's |
| Not confirmed | The number shows on the pairing page and over the chat page, with the line's words; a conversation made while waiting arrives once the Mac confirms. Once confirmed, the line that tells who can read shows, stays over one more opening until it is tapped, and does not show after. Declined: the line goes | what was refused while waiting counted as sent |
| A page it does not know | The store's version changed by the test: the script touches nothing, shows its line, and `auster status` says why. And `history.js?p=` asked directly with a sha256 the run's list does not pair with its script: the idle script comes, and the Mac has `unfit` (`page`) | the check left out; `p` not sent |
| Too large | A conversation over the limit stays on its device with its line; the others carry | the others stopped too |
| The Mac went back | The Mac's `history/` is put back to an earlier copy: the device pulls everything and sends what it holds, and the Mac has it again. **And the Mac restored** (HD19): `door/` made anew with `history/` kept (T204's step), so at a new address; the app scans the new Mac's code and arrives with nothing kept; the account made again by its name and the offer answered yes; the device confirmed: every conversation the old account had on the Mac shows on the device. Answered no: the device shows none, and the folder is still in `history/restored/` | a lower counter ignored; the restored folder's marks dropped, so that a deleted conversation shows again |
| Off and on, at the device | `auster history off` at the Mac: a device with the page open, and one opened after, send nothing for 40 seconds and show nothing new, and on each a message is sent and answered meanwhile; `on`, and they carry again | the state not asked before working |
| Changed while off | `auster history off`; each device adds a message to one carried conversation; `on`: both messages are on both devices and on the Mac, as two branches, and nothing either device held is gone | a pull removing rows the notes do not know; nothing compared when the state turns `on` |

**By hand, only what no tool reaches:** the ease check; HM3's two seconds on a real iPhone and, in the same session, a
device put down at once (section 5, "Sending on leaving"), both in criterion 5's session with the built script (HM4's
times there: done, 2026-12-21, in Safari); and `scripts/phase-4/codes.sh`'s check of the keyboard, which now covers the question of whose device as well.

## 9. Phase and order of work

One piece of work after v0.2.0: after the App Store's app and the ease check with it, and ahead of the coding recipe
(`SPEC.md`, the list at its top). In order:

1. HM1 to HM5, with section 3 and section 12 checked beside them: **done, 2026-12-11** (`docs/history.md`).
2. The answers and that check's findings folded: **done, 2026-12-11** (second pass, below). Then one fresh check of that
   fold, the review's fold, sections 5a and 5b and the Mac app's decisions together. HD15 and HD16: **decided, 2026-12-11,**
   and HD16's measurement, HM6, taken and folded (third pass, below). The check of the whole plan: **done, 2026-12-11,**
   by three lenses, and folded (fourth pass, below). The fitted re-check of that fold: **done, 2026-12-11,** and folded
   (fifth pass, below). HD17: **decided, 2026-12-11,** the yes is kept, and folded into sections 5a, 5b, 6 and 7, T195
   and criterion 6.
   HD18 and HD19: **decided, 2026-12-20,** and folded with the sixth pass's findings (sixth pass, below); that fold's
   re-check comes before step 3.
3. The store and its paths, in three parts, each green with its mutants before the next. The sixth pass built steps 3
   and 4 once, in a worktree, to find what the plan did not say; that code is not on `main`, and the build starts from
   the plan as folded.
   - **3a. Documents.** First `tools/mint-id`'s kind `h` with T47 (section 7, item 8). Then `c/` and `g/`, the paths,
     `changes`, the state's order with its reading of `door/confirmed/` and `door/declined/`, and the counter's
     rebuild: T192, T193, T206, and T199's clauses on names, identity and the body held back.
   - **3b. Deleted and kept.** `k/`, the marks, the sweep, `back` and `auster history restore`; the account's folders,
     its `name`, and `auster account add` and `remove`: T197, T198.
   - **3c. Limits and the root.** The limits and their flag, `unfit`, `auster history off` and `on` (section 7, item 5),
     and the data root's checks: the rest of T199, and T202's clauses on the store.
   Clauses that join later: T206's on the script's line and `/sw.js`, and T199's on the page's header, at step 6;
   T202's on `door/moves` and `door/pins`, T206's revoke races, and T198's on a moved device, at step 4; T202's on Time
   Machine at step 7.
   Until steps 4 and 7 the tests make `door/`'s folders, `history/` and `history/id` themselves
   (`tests/history-helpers.sh`).
4. Whose device, the move and the number: T194, T195 but for its clause on the offer, and the pairing page's part of
   HD18 with T176. This is the first step that makes a folder in `door/`, so T204's
   clause on a v0.2.0 `door/` kept byte for byte is written here, before anything else of the step.
5. `phone/test`'s two new test ways and its mutant runner; the stub engine serving the page's real folder and the rest
   of the engine's stream, and a switch that has its `/health` answer 503, for the row "While open". **And HM5's open comparison, as part of this step:** a real model's rows, made through the
   front door, held against the stub's and against the shared fixture (section 5); a difference changes the stub and
   the fixture before step 6 reads either. (Done, 2026-12-21: the stub needed nothing, and the fixture gained the system
   prompt's row and the door's `timings`.)
6. The script, the page's serving and the list: T200, T203, T205, T207, and `phone/test`'s table. Before it: a photo
   and a PDF under the page's policy with `connect-src 'self'` joined (section 5), by a tool (done, 2026-12-21); HM4's
   times on the owner's iPhone, since they decide whether whole documents stay (section 12) (done, 2026-12-21: they
   stay). **HM3's two seconds and a device put down at once moved to criterion 5's session** (owner, 2026-12-21:
   "Yes", to moving them until the script exists): measured then with the built script and the store's app on the
   development Mac's own install, where now they could only be stand-ins. HM3's answer can change how the script shows
   what arrived (its line in place of loading again, section 12); the put-down's can change the app, which would then
   ask iOS for time to finish a send, in a store update before the ease check (built 2026-12-27, section 10). **HM4 is a page of its own in Safari** on the
   home Wi-Fi (`scripts/history/hm4-phone.py`, 2026-12-21), not the app: what it measures is the phone's processor and
   memory and the Wi-Fi, which every page in iOS's WebKit shares, and it costs the owner one address and one tap. It
   makes hm4.py's three documents (13.4, 26.9 and 40.3 MB) and its ten saves, and reports each step before it starts,
   so a process that is ended says where; tried first in the simulator's Safari, where every case passed. After it, HM6
   by hand once more, against the built door. In three parts, each green with its mutants before the next:
   - **6a. The page's serving,** which no device's answer changes: `connect-src 'self'` joined to the one policy
     (issue 7 of `macaiport/auster`), `door/sw.js`, `/` with the script's line for a listed page, `door/history-pages`,
     `history.js?p=` with the idle script, `history/page` and the state's `page`, and `not_this_page`: T200 but its
     clause on `auster status`, T203's clause on `/`, T206's on the line and `/sw.js`, and T199's on the page's header.
   - **6b. The script's pure parts** (HM4 answered, 2026-12-21: whole documents): T207.
   - **6c. The script whole** and `phone/test`'s table, then the list's line made by a green run: T205.
   At step 7 join T200's clause on `auster status`'s sentence and the restored half of `phone/test`'s row "The Mac went
   back". T205's clause on the registry's `page` lines waits with the kind (step 7).
7. The update's and the install's part, what is set aside and offered back (HD19), and `auster status`: T196, T204,
   T195's clause on the offer, T202's on Time Machine, T200's on `auster status`, and the restored half of "The Mac
   went back" (done, 2026-12-22, in parts 7a to 7d: the as-built header). **The registry's `page` kind waits for the first release that moves the engine** (decided at the start of
   step 7, 2026-12-22, by `CLAUDE.md`'s "Does it ship?"): section 7, item 7, both its checks, T201, T205's clause on the
   registry and criterion 4's second half. They guard an engine whose page differs from the one listed, and the release
   that carries history keeps `b12359`, whose page T205 already holds to the script's line in every run of the suite.
   Until then a page not listed turns history off with its code, `page`, which `auster status` says; nothing is lost.
   **Step 9's documents come before step 8.** The ease check needs a release (the trust page's link to the store,
   `SPEC.md`, item 8); that release is cut from `main`, which carries history from step 6 on, so it carries history,
   and the privacy page's and the guide's words change in that same release (section 7, item 10). Until step 7 is on
   `main`, no release is cut from it: no install or update made `history/` before step 7, so a person's device would be
   asked its number and then refused each write.
8. The ease check, with the App Store's app (criterion 6).
9. The guide and the other documents. (Done, 2026-12-22: the as-built header says which, and where they follow the
   code rather than this plan.)

The store alone changes nothing a household sees, so it can go to `main` first.

## 10. Exit criteria

1. HM1 to HM6 measured and written into `docs/history.md`, and section 12's answers folded into this plan (done,
   2026-12-11; HM3 passed). What is still open is listed in section 3 ("Still open"); each is taken before the step of
   section 9 that waits for it, and its answer folded.
2. This plan checked whole once more (`check it`: done, 2026-12-11), its fixes folded (fourth pass) and that fold checked
   by one fitted re-check (done, 2026-12-11; fifth pass), before anything is built. Checked again against `main` after
   v0.2.0 (sixth pass, 2026-12-20), folded, and the fold re-checked (done, 2026-12-20), its corrections folded. HD17 answered (done, 2026-12-11: the yes is kept), and its answer folded into section 5b, T195 and
   criterion 6.
3. Section 8's tests pass, each mutant seen red, and the whole suite, `phone/test` and `phone/test --ipad` are green.
4. The page of every engine build a recipe pins has its line in `door/history-pages`, printed by `phone/test` passing against
   it with the script as released (T205). The registry's record of each page's sha256 waits for the first release that
   moves the engine (section 9, step 7).
5. On the development Mac's own install: two of the owner's devices carry a conversation both ways; a conversation is deleted
   and brought back; one device is revoked; an account is made, used and removed, and its folder is gone. In the same
   session, on the owner's iPhone: HM3's two seconds, and a conversation that reaches the Mac when the phone is put
   down as soon as the answer ends (section 9, step 6).
6. **The ease check, counted.** Someone in the household who is not the owner, with an account of their own, **on the
   App Store's app,** installed from the store on each device: it is what a household gets, and a stand-in is not
   counted (`SPEC.md`, item 8). The app needs no release for this plan (section 7), so the store's build as it then is
   serves. A screen recording
   on each device is the source of every count and time. A question from the person about what a screen means is a fail.
   Safari is not part of the check: its two items of the fourth pass (no "Update available" prompt, and what the
   screen says with the Mac out of reach) were for the browser as a household's way in, which the app replaced; they
   are in section 13.
   - **A person's first device,** `auster pair NAME` making the account, which is the way the update's words teach a
     household where nobody has an account yet: at most eleven actions, the yes at making the account among them (HD17).
   - **Adding a second device, the account already made,** at the Mac, from the screens' words, with `auster pair NAME` as the update's words and
     the guide teach it: at most ten actions, and the number typed right the first time. The count is written down beside
     `phone-app.md`'s nine.
   - **The same with `auster pair` alone,** the person chosen at the question: at most eleven (HD15); the
     question of whose device is answered with no help, and the number shows on the device with nothing done on it.
   - **A household device.** Someone reads the shared line and its message and says, unprompted or asked once, what the
     device does not do. They are then moved to an account of their own by the message's steps, and every conversation
     that was on the device is still on it, and on their second device once that is confirmed (HD18).
   - **The wrong number,** once, on purpose asked of them: they get from the Mac's words to the right one with no help.
   - **Carrying over.** They ask something on the first device and put it down as soon as the answer ends. On the second, from
     what its screen says alone: they find that conversation and ask the next thing in it. **At most three actions on the
     second device before typing:** the app opened, the line tapped if it shows, the conversation tapped. If the simulator
     shows, with `phone/test --page`, that an iPhone keeps its list of conversations behind a menu, the bar is four, and that
     is settled before the check, not during it. The time from opening the second device to the conversation showing is read
     from the recording and written down.
   - **Once more, put down while the answer is still being written.** The second device shows the question, and the answer
     once the first device has been opened again (section 5).
   - Then the first device shows the second's message, with at most one tap.
7. `docs/api.md`, `docs/conventions.md`, `docs/plans/backup.md`, the guide and the release's notes carry what sections 5a and
   6 require of them, each of the guide's sentences with its row in `docs/plans/site.md`, section 9.
8. This plan's header turned as-built. The release goes out on the owner's word.

**Criterion 5's session, 2026-12-23,** at `docs/release.md`'s step 5 of v0.2.1 (the tag at `3c5e421`, on the development
Mac only, not pushed): the owner's iPhone and iPad on the App Store's app, the Mac updated from v0.2.0 by the tag's driver
(the server check passed at 76.2 tokens a second). The owner's account made, both devices moved into it and confirmed.
- **Passed:** the two devices carried conversations both ways, within half a minute with the app open; a conversation deleted
  on one left the other, went to the Mac's `k/` with its mark, and `auster history restore` brought it back on both, by the
  door's next sweep; one device revoked and refused; an account made and removed, its folder gone. **HM3 on the owner's
  iPhone:** well under two seconds from the tap to the list with the other device's new conversation, the second load
  counted (owner: "Well under two seconds"), so section 12's line in place of loading again is not needed.
- **The put-down failed, and loses nothing:** a question asked on the iPhone, the phone locked as the answer ended; the Mac
  had the conversation up to the exchange before, and the last one arrived at 14:15:32 local, when the phone was opened
  again. The send begun on leaving does not finish before iOS suspends the app's web view. Section 9, step 6's answer for
  this case: the app asks iOS for time to finish a send, in a store update before the ease check. **Built 2026-12-27, in the
  simulator** (`phone-app.md`, section 6, "Put down"; the app's version 1.0.1): put down with the chat up, the app keeps the page
  and its store running for 15 s. There a rename made with the network refused was on the Mac 7 s after the put-down, the app
  still behind, and without the change only once the app was back. **Not yet seen on a real iPhone,** where it is tried once
  with the update's build: a question asked, the phone locked as the answer ends, the Mac's count read while it is locked.
- **Not done:** the account used. It was to be used on the revoked iPad paired for it, and that pairing found the first
  fault below; the iPad was paired back to the owner instead, with nothing lost or carried wrongly.
- **Found, and blocking the release** (what keeps a household's words where they belong is not cut, `CLAUDE.md`):
  1. **A device paired for another person showed the first person's conversations.** The revoked iPad, the owner's, scanned a
     code of a new account's. The pairing page asked its question and showed no button; the owner: "i did not do anything
     but send the screenshots". The Mac logged the pairing at 19:20:02Z, as a new device (no "replaced by" line). The page stayed on the question;
     its clearing, if it began, removed none of the databases (the page's settings seemed reset afterwards: the list was
     closed, which is a guess at `localStorage.clear()` having run, not a reading). Opened again, the app went to
     the chat as the new account's device, the owner's four conversations in its list and its number shown. Return alone
     was typed at the Mac, the account removed, and the account's folder held only its name before. Said in the session, and
     wrong: that the number would have carried them into the other account. The notes, deleted last, were most likely still
     there, and once confirmed they would have taken the carried conversations off and sent nothing (section 10a, F1). What
     failed is that a device shows one account. The button showed and was touched (section 10a); why the clearing stopped
     without a word is not known.
  2. **Auster's lines cover the top of the page.** They are fixed over it (`door/history.js:1046`, before the fix;
     `:1047` now) and nothing moves the page down: on the iPad the shared line hid half of the tab row and the logo, the
     number's and the carried lines (three lines each) all of it, and on the iPhone the page's own bar, with its menu,
     search and logo, until the line was tapped. The shared line never goes, and after this update every household's
     devices are shared.
- **Found, not blocking** (SPEC's "After v0.2.0", one line each): the app's white flash at each load, since its web view
  has no background of its own (measured 2026-12-27: more of it was the engine's page, light until its code runs; both gone in the
  app's version 1.0.1, `phone-app.md`, section 6, "Dark"); `auster pair` alone at a device already shared says "nothing changed" and never asks whose
  it is (`common/auster:2842`), so it cannot move one; Terminal refuses `y` and `n`, and `auster history restore` says
  "(yes/no) [yes/no]" and "conversation(s)"; the owner found the words small and many in a dark room (which screen not
  said); a short message on deleting, gone before it was read; the iPad unresponsive for a while after pairing back, with no
  sign of work (owner: "maybe needs progress wheel"); a device paired again without its old credential leaves its old
  pairing listed. The iPhone restarted once during the session, cause unknown.
- **Criterion 5's session again, 2026-12-30, on v0.2.1 as tagged (`8b60986`): passed.** The owner's iPad, paired for them, was paired for an empty test account: F1's clearing ended, none of their conversations
  showed, one conversation of four questions was kept on the Mac whole, the last answer three seconds after it ended, and the line at the top covered nothing. Paired back, it held their seven conversations and not the
  test account's. The shared line's own look was left out: the same function draws it.
- **After the release: "No conversations yet", said while they are on their way.** For about a minute after the pairing back the iPad's list was empty, and the owner took them for missing. The Mac's files are
  small and came at once; what took the time is, first, that a page showing its number asks the Mac only every 30 seconds (`later`), so it learned 17 seconds late that the number had been typed; and then that a page touched since it loaded
  waits for a tap on "Changes from your other devices" (`again`), which reads as if nothing concerned it. They showed by themselves when the app next came to the front. Owner: "I wonder if we need some sort of progress wheel on the left or something maybe we
  said header first so that the conversations don't have to fully load in order to share a list of conversations? Maybe we limit that to 10 conversations with More ellipses?" To build, smallest first: ask every
  second or two while the number shows; on a page with no conversation in it and nothing typed, show what came without a tap; until then a line that says that the conversations are being fetched, with a sign of work; and
  fetch the newest first (`changes` gives the oldest first), shown after the first ten. A list of titles alone, before the conversations, would need the engine's page to know of conversations it does not hold, and it does not; the page itself lists
  six and "Show more".

**Rollback.**
- **At once, at the Mac:** `auster history off`. The paths are refused, and the script does nothing when the state is `off`,
  so it holds even on a device whose open page already runs the script. Every device keeps, in its own page store, all
  that it showed, since the script never removes anything but what was deleted on purpose, belongs to another account,
  or was a person's on a device since paired for the household.
  `history/` is left as it is. `auster history on` picks up where it stopped, and finds what was added meanwhile
  (section 5, "What it finds at its start").
- **Devices stay paired through this update and a rollback of it.** `door/` is not made anew (section 7, item 6), and
  the release before passes over `door/`'s five new folders as it passes over `history/`.
- **The update itself:** as any update, `auster rollback` until its check has passed (`front-door.md`, section 13). The release
  before this one passes over a `history/` folder it does not know, as long as only the Mac's user can write in it
  (`au_dir_ok`, `common/auster:497`), and its page has no script; each device goes on with its own copy. Its front door passes the
  engine's own `sw.js` again, so in Safari the engine's worker and its prompt come back with it.
- **A fault in the script found after release:** off at the Mac by the command above, then fixed by the next release.
- **A device confirmed by mistake:** `auster device revoke`. It keeps what it already pulled (section 6).
- **An account removed while the release before is running** leaves its folder, which that release does not know. The
  next update sets it aside in `history/restored/` (section 5), and HD19's offer would then name it if an account of
  that name is made again. The offer's yes is what stands between; `auster status` names the folder meanwhile. So does
  an `auster account remove` stopped between unlinking the record and deleting the folder, under this release, though
  its question said nothing could be brought back: the yes still decides.
- **Conversations deleted by mistake, or by a fault:** `auster history restore NAME`, for 30 days.

## 10a. The two faults of criterion 5's session, and their fixes

> **Status: planned 2026-12-23.** The owner, the same day, asked whether both are fixed before v0.2.1 goes out: "Yes".
> v0.2.1's tag at `3c5e421` was never pushed; it is made again on the fixed commit (`docs/release.md`).
> **Triple-checked 2026-12-23 — build-ready-with-fixes (pass 9), corrections folded.** Pass 8 read this section before the
> build; pass 9 read it again against the build, and both folds are in the text below (Review log).
> **🔧 As-built (2026-12-23):** built, both fixes, in the commit that carries this note (on `main`, not pushed until v0.2.1
> is cut again). F1: `door/routes.go` (`pair`, `check`), `door/pair.js` (the check, the clearing in order, the one timer),
> T170, T176 with `tests/door-js.js`, `phone/test` (`hstall` new; `haccount`, `hmovein` and `one()` reworked), `docs/api.md`
> section 4, `app-store.md` AS15. F2: `door/history.js` (`lift()`), `door/history-pages`, `phone/test` (`hlines` new, and a
> look in `hshared`). Deviations from the plan as first written: the deletions go one at a time; a pairing with no answer
> once cleared, and one refused as busy, have words of their own (steps 5 and 6); the shared line is checked in `hshared`,
> not `hlines`; a mutant red on one device alone names it, and a run on the other passes it by. F2's function was first
> named `fit`, as the pure store check is; declared in the wiring, it stood in for the check there and every store
> passed. `phone/test hpage` found it before the tag (2026-12-24); it is `lift` now, and T207 asks that no function of
> the wiring takes a pure part's name (T207ag). Verify against: `door/pair.js`, `door/routes.go`, `door/history.js`
> (`lift`), `tests/t176-door-scripts.sh`, `tests/t170-door-pairing.sh`, `tests/t207-history-script.sh`, `phone/test`
> (`t_hlines`, `t_hpage`, `t_hstall`, `t_haccount`, the mutants' loop).
> **Built 2026-12-27, on `main` since 2026-12-30:** the lines' words follow the device's text size on an
> iPhone or iPad (`phone-app.md`, section 11, "Seen in the first pictures"), 16 px as iOS starts where they were 14 px,
> so the number's line on an iPhone is 143 px high where it was 107; `hlines` is green on both devices with them, and
> `hsize` checks the page's top clear of a line two sizes up and at iOS's largest text, placed again each time by the
> page as the line grew, with no load between.

### F1. A device paired for another person showed the first person's conversations

**What is known.** Section 10 has the session. Beside it, measured afterwards in the simulator (iOS 27.2, the iPad's path:
a person's device in use, revoked at the Mac, then a code for another person, in dark mode): the pairing page's "Pair it" shows,
a light grey button of 79 by 40 points under the question, so the iPad's picture without it was taken after a tap, since the
button hides itself; and there the clearing finished and the chat opened within four seconds. The stall did not happen
again, so the fix may not depend on its cause. What the code shows, read 2026-12-23: once the device was confirmed, its notes
of the owner's account, deleted last, would have taken the carried conversations off and sent nothing to the new account
(`another()`, `door/history.js:267`; `outbox()`, `:178`). Until then they were on its screen under the other account, and
with no number typed they stay. A device shows one account (section 5) is what failed, not the carrying.

**Why it could.** The clearing runs after the Mac has paired the device (AS15's order, `door/pair.js:83` before this fix: "once the Mac has
said yes, and not before"), so a clearing that neither finishes nor fails leaves a paired device holding what it was to remove,
and nothing says so: `clear()` has no time limit, and its words change only on an error or a blocked deletion.

**The fix: the device is cleared before the Mac pairs it, and a clearing that stops pairs nothing.** On the yes of every
way that clears (all but a shared device made a person's own, HD18, which is unchanged):
1. **A check first.** The page posts the pairing again with `"replace": true, "check": true`. The Mac runs every test the
   pairing runs (the limiter, the body, the code known and unused on this listener, its account there, the device's
   account and `was`) and answers before anything that spends the code, the "already" answer's `dropCode` included
   (`door/routes.go:443`): `200 {"ok": true}` when the pairing would go ahead; `200 {"already": true}`, the code kept, when
   the device is already the code's account's; or the refusal the pairing would give. No code is spent, no device made, no
   session marked. **The page goes on only on `"ok": true`.** On `already` it posts the pairing with no check, which
   answers as today and opens the chat with nothing removed; a door that does not know `check` (a rollback with the page
   open) pairs at once and answers `paired`: the device is then paired, and the page clears as v0.2.0 does, after the
   Mac's yes, then opens the chat, which is no worse than the release before. AS15's reason for its order was a question left open past the code's 300
   seconds, which would clear the device and pair nothing; the check finds that before anything is removed.
2. **Then the clearing:** every database but the script's notes, then the notes (`AusterHistory`).
3. **Then the device is looked at again:** `indexedDB.databases()` must list nothing. Anything listed, or a listing that
   fails, stops the clearing as a failed deletion does.
4. **Then the page's settings, last:** `localStorage` and `sessionStorage`. `localStorage` holds whose device it was
   (`auster.account`), and until the look has found the databases gone, a page loaded again sends it as `was`, so the Mac
   asks again rather than pairing a revoked device with no question.
5. **Then the pairing:** the replace as today, and on its answer the page notes the account, shows the number and opens the
   chat as today. Should the code run out or be used elsewhere in the clearing's own moment, the page writes no account and
   says, with no button: "What this device kept was removed, but the code ran out or was used. Ask whoever runs the Mac for
   a new code." The person had said yes to the removal. A refusal as busy (the limiter: a yes costs two posts, each Try
   again two more) keeps today's busy words, since the code is still good; `other-account` cannot come back, since the
   replace skips that test. A replace that cannot reach the Mac keeps today's words ("This device couldn't reach the
   Mac. Scan the code again.") and writes no account.
6. **No step waits for ever.** One timer of 15 seconds runs from the yes and starts again at each answer (each deletion's,
   the listing's, each post's); when it runs out with a step unanswered, the clearing stops for good: whatever answers later
   is ignored (a run marked stopped goes no further, since a deletion cannot be called back), nothing more is removed and
   nothing is posted. The page says, with no button: "This device couldn't finish removing what it kept, so it wasn't
   paired. Close Auster, or this page, and open it again, then scan the code again, or ask whoever runs the Mac for a new
   one." (its second sentence changed 2026-12-29: "F1's cause", below). A deletion that is blocked (another window holds the store) keeps its words and waits, since the person was told
   what to do; once it goes on, the timer starts again. A deletion that fails keeps today's words and Try again, which
   starts again from step 1. **Once the clearing is done** and the pairing is what has no answer, the Mac may yet pair the
   device when its answer comes late (the cookie lands with it), so the words say only what is sure: "What this device kept
   was removed, but the Mac didn't answer in time. Close Auster, or this page, and open it again: if the chat doesn't open,
   ask whoever runs the Mac for a new code." On the `paired` way (the rollback with the page open) a stall shows the
   stopped clearing's words though the device is paired; left so, since `door/pair.js` is in the door's own binary
   (`door/pages.go:18`) and a page meets an older door only when it stayed open across the rollback. The `already` way's
   pairing post is under the same timer and, unanswered, shows the stopped clearing's words too, though nothing was to
   be removed; left so, since that way needs the device paired for the code's account between the question and the
   yes.

So the Mac pairs only a device the page has found empty, and a clearing that stalls leaves the device not paired: the old
account's, or refused, and possibly partly cleared. What was removed before the stall is gone; carried conversations come
back from the Mac at the next pairing for that account (`compare()`, `door/history.js:155`), and ones not yet sent are lost,
as with any clearing the person said yes to. Section 5's rule for notes of another account stays as it is, behind it.

**What changes.**
- `door/routes.go`, `pair`: the `check` field and its early answers, after the code's and the account's tests, before the
  `already` branch's `dropCode`, and again after the `other-account` test, before `takeCode`.
- `door/pair.js`: the order above, the check, the look again, the one timer, the stopped run, the new words; its header's
  account of the order and its comment at line 83. The household-to-person way posts its replace with no check and no
  clearing, as today. The deletions go one at a time, where today's run together: a blocked or slow one then holds those
  after it, which the one timer covers, and each answer restarts the timer.
- `docs/api.md`, section 4: `check`. Section 5 above, "The device's copy and the Mac's": its bullet "A clearing that
  does not finish does not go on to the chat" says the device is not paired by then, and its cites move (`pair.js:25-40`
  is now `:58-100`, `:59-62` is `:141-153`, `routes.go:433-434` is `:454-464`). `docs/plans/app-store.md`, AS15's part:
  its order.
- `phone/test`: a test name that has no function fails the run, rather than counting as passed (found 2026-12-23: a
  misplaced probe reported "failed: 0"). `haccount` and `hmovein` reach section 5's notes of another account through a
  stand-in for a door from before `check` (the page's posts sent without it), since today's door pairs nothing when the
  clearing stops.

**Tests**, each with its mutant applied and seen red:

| Test | What it shows | Mutant |
|---|---|---|
| T170 (`POST /pair`, the door) | `check` answers 200 `{"ok":true}` and spends nothing: checked twice, then paired once; no device made and no session mark by a check. A check from a device already the code's account's answers `already`, the code still good, no mark. A check without `replace` from another account's device answers `other-account`. A used code, an unknown one, one whose account was removed and one on the other listener each refused as the pairing refuses them | the check after `takeCode`; the check after the `already` branch's `dropCode`; the check before the account's test |
| T176 (`door/pair.js`, stand-ins) | On the yes: the check's post, then every database but the notes, the notes, the listing again, then the settings, then the replace, then the chat. A check refused: nothing removed, its words. A check answering `already`: nothing removed, the chat. A check answering `paired` (a door that ignores `check`): v0.2.0's order, cleared then the chat. A deletion with no answer: the timer, its words, no replace, the settings and `auster.account` kept. The same deletion answering after the timer: still no replace, nothing more removed. A database still listed, or the second listing failing: stopped, no replace, settings kept. A replace refused after the clearing: step 5's words, no chat, no account written; refused as busy, the busy words. A replace with no answer once cleared: the words that do not say it wasn't paired, no account written. A replace that cannot reach the Mac once cleared: its words, no chat, no account written. A failed deletion: Try again, from the check. Blocked, then done: goes on, and the timer starts again. A shared device made a person's own: no check, nothing removed | the clearing after the replace; the settings cleared before the look; no check; going on on any 200; no timer; a late answer not ignored; no listing again; a blocked deletion stopped by the 15 s; the stall's words once cleared saying it wasn't paired; busy once cleared given step 5's words; a post that fails leaving the timer running |
| `phone/test haccount`, `hmovein` | A stopped clearing: the Mac pairs nothing (the one device record still the old account's), and the app opened again is still the old account's, with what it kept. Then, on purpose, a second through the stand-in for a door from before `check`, which pairs before the clearing, so that section 5's rule for notes of another account keeps its test | the clearing after the replace (`haccount-e`) |
| `phone/test hstall` (new) | The iPad's case on the real path: a person's device revoked, a code for another, the yes, a deletion that never answers: within 20 s the words, nothing paired; the app opened again is refused, scans again, is asked again (whose it was kept), and on the yes pairs; it then holds none of the first person's conversations, and once confirmed sends none | no timer; the settings cleared before the look |

### F1's cause, found 2026-12-29, and its fix

> **Triple-checked 2026-12-29 — build-ready-with-fixes (pass 10), corrections folded** (Review log).
> **🔧 As-built (2026-12-29):** built, in the commit that carries this note (on `main`, not pushed until v0.2.1 is cut again).
> `alike` in `door/routes.go`, `rewrite` in `door/engine.go`, the words in `door/pair.js`, the stub's two headers, T200, T290
> and `phone/test hfrozen` with their mutants. No deviation from the text below, which the build and pass 10 were folded into.
> The whole suite green (279 test files), every mutant of the tests that touch the changed files red (196), and `hfrozen-a`
> seen to stall in the page's own words. Not proven until the owner's iPad is cleared ("What decides it"). Verify against:
> `door/routes.go` (`alike`), `door/engine.go` (`rewrite`), `tests/t200-history-page.sh`, `phone/test` (`t_hfrozen`).

**The stall came back.** On the owner's iPad, in the app, at `docs/release.md`'s step 5 of v0.2.1 (the tag at `07da3aa`,
on the development Mac alone, not pushed), a code for a throwaway account was scanned twice, and each time the page asked,
was answered yes, and 15 seconds later said that it couldn't finish removing what the device kept. The Mac paired nothing,
so the fix above held: the device was still its owner's, and the Mac's copy of the conversations was as before. But a
stall at every try leaves a device that can never be paired for another person, so it blocks the release.

**The cause: the chat page and the pairing page were in different processes.** The engine sends its page with
`Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp` (b12359,
`tools/server/server-http.cpp:536-539`; seen on the running engine: on `/`, answered 200, and on no other file), which the
front door passed on. The pairing page had neither. A browser gives a page whose policies differ from the last one's a
process of its own (WebKit, `matchingCOOP`, `CrossOriginOpenerPolicy.cpp`). The chat page left behind is kept whole for a
way back, its databases open, and an iPad suspends its process. A deletion first asks every open connection to close and
waits for each answer, with no limit (`UniqueIDBDatabase.cpp`, `maybeNotifyConnectionsOfVersionChange`), so one asked of a
suspended process is never answered: no success, no error, no `blocked`. In a process that runs, its own or the pairing
page's, the kept page's connections are closed for it (`IDBConnectionProxy.cpp`, `fireVersionChangeEvent`) and the
deletion goes on.

**Why no test had shown it.** The suite's stub engine sent the page without the two headers, so there was one process; and
the simulator suspends none.

**Made to happen, 2026-12-29** (the simulator's iPad, iOS 27.2, the engine's own page, the stub sending the two headers as
the engine does; at the pairing page the chat page's process stopped with `kill -STOP`, as an iPad suspends it; then the
yes), one run each:

| The front door | Processes at the pairing page | After the yes |
|---|---|---|
| As at `07da3aa`, the old process stopped | two | the stall, in the iPad's words |
| The same, nothing stopped | two | cleared, and the chat opens |
| `/pair` with the chat page's two headers | one, so nothing to stop | cleared, and the chat opens |
| The check answered with `Clear-Site-Data: "storage"`, the old process stopped | two | cleared, and the chat opens |
| The chat page sent with `Cache-Control: no-store`, the old process stopped | two, the chat page not kept | cleared, and the chat opens |

That it is what happened on the owner's iPad is not proven: nothing there says which processes it had. It fits all that was
seen: every try stalled, on a device whose chat had been open, and none in the simulator.

**The fix.**
1. **The front door sends the two headers itself, the same on everything it answers** on its HTTPS and loopback listeners
   (`alike`, `door/routes.go`; a request under a name not the Mac's, another origin with a store of its own, is refused
   before it), and takes the engine's own off the engine's answers (`rewrite`, `door/engine.go`), so that each goes once.
   So the chat, the pairing page and the pages that say no (not paired, another site's request) are always alike, whatever
   a later engine sends: llama.cpp's own next versions send `credentialless` in place of `require-corp` (its `master`,
   read 2026-12-29), which a copy of today's values on `/pair` alone would no longer match. Not only `/pair`: Safari shows
   the page that says a device isn't paired, and one page between without the headers splits the processes again. Not the
   trust step's plain HTTP listener, where a browser ignores them. The page's policy already keeps it to its own address
   (`pagePolicy`), so `require-corp` forbids it nothing new. It does mean that no page of these listeners may ever show
   anything from another address, the trust step's own port included; none does. A chat page already open from v0.2.0 or
   before has the same two values from the engine, so it matches.
2. **The stopped clearing's words name the way through in a browser.** A code scanned with the Camera opens a tab of its
   own, so a chat left open in another tab is in another process whatever the headers say, and may be suspended: the
   headers do nothing for it, and closing the pairing page alone would stall at every try. So the words ask for every page
   closed, and for none opened again before the scan: "This device couldn't finish removing what it kept, so it wasn't
   paired. Close Auster and open it again, or in a browser close every page of it, then scan the code again, or ask
   whoever runs the Mac for a new one." Read from the code, not measured: no test here opens two tabs in Safari.

**What decides it.** The real iPad: v0.2.1 goes out only once the owner's iPad, in the app, is asked, answered yes, and opens
the new account's chat with none of the owner's conversations. If it stalls once more, `Clear-Site-Data` (below) is built
before the release, not after it.

**Not taken.** `Clear-Site-Data` is the only one of the three that would reach another tab's process, but it rests on one
run in the simulator, and it removes everything as the Mac answers the check, in no order, whose device it was included,
against steps 2 to 4 above, so the page would have to write that back; it is the way to go if a stall is ever seen again.
`no-store` on the chat page would load it whole at every way back, and does nothing for a page already open.

**What changes.** `door/routes.go`, `door/engine.go`, `door/pair.js` (the words), and so `common/frontdoor`;
`tests/stub-engine.pl` (the two headers on its page, as the engine sends them); T176, T200, T290, `phone/test` and their
mutants. `docs/api.md`: nothing; the headers mean nothing to a
client that is not a browser.

**Tests**, each with its mutant applied and seen red:

| Test | What it shows | Mutant |
|---|---|---|
| T290 (the stub engine) | The page's `/` carries the two headers, with their values, and no other file does | the headers left out (T290j); on every file (T290k) |
| T200 (the door) | On the HTTPS and the loopback listener: `/` listed and not listed, `/pair`, the page that says a device isn't paired, the one that refuses another site and an answer that is no page (`whoami`) each carry each header once, with the one value; and the trust step's page carries neither | not set by the door (T200k); the engine's not taken off, so that they go twice (T200l); not on `/pair` (T200m) |
| T176 | The stopped clearing's new words | (T176ah, T176ac: the words' own) |
| `phone/test hfrozen` (new) | The chat in use, then a code for another person: the pairing page is in the chat page's own web process, so there is none to suspend; on the yes it pairs, and holds nothing of the first person's. Were there a second process, the test stops it, as an iPad does | `/pair` without the headers (`hfrozen-a`): two processes, the chat page's stopped, and the stall |

**Left for after v0.2.1:** Safari on a real device with the chat open in another tab, which the headers do not help:
whether it stalls, and then `Clear-Site-Data`. The app can also clear its web view itself, without the page
(`Chat.forget`, `phone/Auster/Chat.swift:105`).

### F2. Auster's lines cover the top of the page

**What is known.** The lines are fixed over the page (`door/history.js:1047`), and nothing moves the page down. On the iPad the
shared line hid half of the tab row and the logo, and the number's and the told line (three lines each on an iPhone) the page's
own bar. The shared line never goes, on any household device.

**The page has a way to be moved down.** b12359's page places its top from one variable, the notch's: `:root
{--safe-area-top: env(safe-area-inset-top, 0px); --corner-control-top: calc(1rem + var(--safe-area-top)); --page-top:
calc(var(--corner-control-top) + 3.75rem)}`, and its corner buttons (`top-(--corner-control-top)`), its top fade, its content's
top padding (`pt-(--page-top)`) and its sheets on a phone (`border-t-(length:--safe-area-top)`) hang from it (read in its
CSS and script, 2026-12-23). The one place that reads `env()` itself is a drawer's scale while it is dragged.

**Measured in the simulator, 2026-12-23** (iOS 27.2, dark, the told line shown; every button, link, field, heading and
picture within the top 220 points listed with its box, against the lines' bottom). **iPhone** (402 wide; the told line is
70 points): with nothing done, the menu, search and the corner buttons lie under it; with `--safe-area-top` set on the root
to 69.7 px, every one of them is below it, before and after an answer, and only messages scrolled up past the top are under,
as they are under the page's own fade. **iPad** (810 wide, the page's wide layout; the line is 32 points): the variable moves
nothing. Its two things at the top are sticky, not fixed, and do not read it: the sidebar (`md:sticky md:top-2 md:mt-2`)
and the open conversations' tabs (`nav[aria-label="Open conversations"]`, `sticky top-0 pt-3.25`), read in the page's script.
Both stay at 16 to 52 points, under the line, and the window scrolls, so they stick there.

**The fix.** While any line shows, the script sets, on the page's root, `--safe-area-top` to the lines' height (their box
includes the device's own inset), a variable of its own with the same height (`--auster-lines`) and an attribute of its
own (`data-auster-lines`), and adds one small style of its own: at the wide layout (`min-width: 768px`, the page's `md`),
the sidebar and the tabs are placed that much lower (`top` plus the height), the sidebar that much shorter, and the body is
given that much padding at its top, so the page starts below the lines and its sticky parts stop below them. It follows
the height as the lines change or wrap (a `ResizeObserver` on the box) and with the last line removes both variables and
the attribute; its style stays in the page, inert, since every rule in it asks for the attribute. So the page with no line
is as the engine made it (`lift()`, `door/history.js:1067-1091`). Naming the page's own parts is safe here because the script runs only on
a page it was tested with ("Only a page it knows", section 5): a new engine's page is tested before the script runs on it,
and this test goes red if its markup moved.

**Tests**, in `phone/test`, on an iPhone and on an iPad: `hlines` (new), with the number's line and then the told line, at
the chat's top and again after an answer has scrolled it: no button, link, field or heading in a fixed or sticky part of the
page (its bar, the sidebar, the tabs; messages scrolled up behind the page's own fade are not counted) lies under the lines;
and with no line shown, neither variable nor the attribute is set and `--safe-area-top` is the engine's own again. `hshared`
checks the same for the shared line, on a household device. Not tested: the height followed as the lines change or wrap
after they are drawn. Mutants: the variable never set (`hlines-a`, red on the iPhone); the wide layout's style left out
(`hlines-b`, red on the iPad); the variable left set after the last line goes (`hlines-c`, red on both). A mutant red on
one device names it (`# device:`), and a mutant run on the other passes it by.

### F3. An answer still being written when another device pulled it could be lost

> **🔧 As-built (2026-12-30):** built, in the commit that carries this note, for v0.2.1 (owner, 2026-12-30, asked whether
> it goes in before the release: "Yes"), then read by a second reader, whose three findings are in it. `door/history.js`: `relinked`, `touched`,
> `emptier`, `empties`, `join`, `apply`, `compare`, `reduce`, the watcher's `written`, `shape`, and the notes' `links` and
> `empty`. T207 with T207ah to T207ao; `phone/test hslow` and `hcut` with `hslow-a`, `hslow-b` and
> `hcut-a`. Verify against those.

Found 2026-12-30, while the newer engine was measured (`newer-model.md`, NMM5), and made to happen with the stub engine and
b12359's own page in the simulator. A question is asked on one device; a round sends the conversation about 3 s later, the
answer's row in it still empty, since the page writes an answer's words only once it has ended. A second device opens the
conversation then. The first finishes its answer and sends it, whole. Someone now writes under that answer on the second,
before the second has pulled again.

**The cause.** For every message put under another the page writes the upper one's row again, with a longer list of children.
So the second had "changed" the empty answer since its last pull, and the joining rule kept its row: the empty one, which then
went to the Mac and to the first device. The answer was gone everywhere, with no copy of it left.

**The fix, in three parts.**

1. **A message only written under is not a changed one,** so words changed on another device are kept too. The watcher reads a message's row just before the page writes over
   it, in the page's own transaction, and notes when the list of children is all that differs (`links`). The join then takes
   the Mac's row for that message and joins the two lists of children as before. A write that changed anything else, before or
   after, makes it this device's again; a row that could not be read, and a note from before this change, count as they did.
2. **An answer with nothing in it never stands for one with words,** on whichever side it is and whoever changed it: in a
   join, and in a pull that would otherwise replace the device's copy, which is then joined and sent. For answers alone: any
   other message emptied on purpose stays so.
3. **An answer that filled in unseen is sent.** The page moves the conversation's `lastModified` when a question is asked and
   not when its answer ends (b12359's `onComplete`), so an app gone in the 3 s between that write and the script's note left
   the Mac with the question alone, until something else changed. The notes now name the answers that were empty at the last
   send or pull (`empty`), and the start looks at those rows alone.

**What stays as it was:** a message edited in place and the app gone within those 3 s, while another device changed the same
conversation: the join takes the Mac's words. The person made the edit seconds before and sees it undone.

**Tests.** T207: each of the three rules, and which writes count as new children alone. Mutants: this device's row kept all the
same (T207ah), one such write among several taken for all (T207ai), the words not compared (T207aj), an empty answer taken in a
join (T207ak) and in a pull (T207al), an answer filled unseen passed over (T207am), a later edit still counted as only written
under (T207an), that note lost at a pull (T207ao). `phone/test hslow`: the steps above on two simulated devices, the answer
twenty seconds long; both then hold both answers, whole (`hslow-b`: the script as it was). Then an answer changed on the Mac by
another device while the second, which has it open, writes under it: both are kept, on the Mac and on both devices (`hslow-a`:
every such write counted as a change). `hcut`: the app gone
the moment the answer ends, then opened again: the Mac has the answer, and so does the second device (`hcut-a`: the start does
not look).

Run on the final code, 2026-12-30: the whole suite, 279 files, none failed; the mutants of T192 to T194, T197 to T200, T202, T203
and T205 to T207 red; every history test of `phone/test` on an iPhone and on an iPad, 68 checks with two devices and 121 with one on
each, none red; `hslow-a`, `hslow-b` and `hcut-a` red.

### What is done again before the release
The suite (`tests/run.sh`, with the mutants), the phone tests that touch pairing and the lines (`haccount`, `hstall`, `hfrozen`, the lines'
test, `pairing`, `another`, `refused`), on an iPhone and an iPad; then `docs/release.md` from its first step, with step 5 on the
development Mac. Then, on the owner's iPad in one short session: a code for a throwaway account, the yes, the chat with none of
the owner's conversations, a conversation carried into that account, the account removed; and a look at the top of the page
with the shared line and the number's line.

## 10b. What a newly paired device shows while its conversations arrive

> **Status: planned 2026-12-30.** The owner, the same day, after pairing an iPad back to their own account (section 10,
> "After the release"), asked whether to build what follows for the next release: "Start it".
> **Check-it'd 2026-12-30 — build-ready-with-fixes, corrections folded** (pass 11, one lens; the review log).

> **🔧 As-built (2026-12-30): built, on `main` since the same day (owner: "Yes, merge them"), with the three branches under it.** Plan
> `69c94f9` and `06dd048`, code `5808fd4`, the guide and the changelog `e1221fb`, the code review's fixes `669537c`.
> Deviations: **(1)** a first fetch that fails is asked for again every two seconds, its line staying (`cut`), which the plan
> had not thought of; **(2)** the test is two rows, `hnew` and `hkeep`, where the plan had one, and what a page waits for is
> read from its store, since the app asks `/health` too. Run on `669537c`: the whole suite, 279 files, 0 failed; every row of
> `phone/test` on the iPhone and on the iPad, 62 each, 0 failed; the mutants of `hnew` and `hkeep` on both, 13 red of 13, and
> `hwhile`'s on the iPhone, 4 of 4; T207's, 58 of 58. Looked at on both in light and dark: on an iPhone the line
> under the notice of where conversations are kept makes four lines at the top, until that notice is tapped away. Not tried on a
> real device: that is the next pairing after the release that carries it.
> **Verify against:** `door/history.js` (`bare`, `again`, `pause`, `arrange`, `outbox`, `pull`, `show`), `phone/test` (`t_hnew`,
> `t_hkeep`), `tests/t207-history-script.sh`, `tests/stub-engine.pl` (`health-held`).

**What was seen.** The number was typed at the Mac, and for about a minute the iPad's list said "No conversations yet",
with seven on their way or already in the page's store. Three causes, all in `door/history.js`: a page that shows its
number asks the Mac every 30 seconds (`later`); a page touched since it loaded waits for a tap on "Changes from your other
devices" (`again`), which reads as if nothing concerned it; and nothing says that anything is on its way.

**The fix, in five parts.**

1. **While the number shows, the page asks every two seconds,** as long as it is in front, for five minutes from when the
   number first showed or the page came to the front, then every 30 as before (`pause`, a pure part). The number is on the
   screen because someone is about to type it. An asking costs the Mac two small requests; it takes no lock, and writes and
   logs nothing.
2. **On its first pull, a page that shows no conversation loads again without a tap, touched or not** (`bare`, a pure
   part; `again` takes it). All of these hold: the first pull of this load of the page, from a counter of 0, brought a
   conversation, so a page whose list stays empty for a month is never loaded under someone; the address is the page's start (`START`
   alone, not its settings or other pages); nothing was typed since it loaded or was last sent; the message's own box was
   not touched, since a photo, a recording or a model is chosen there by taps alone; no answer is being written; nothing is
   held, and no change of the page's waits to be noted; and every conversation in the store is one the script itself put
   there since the page loaded (`brought`, set in `place` when the page had no row of it). A page with a conversation of its
   own, from before, made since, imported or written by another tab, waits for its tap as today.
   **Looked at twice:** before `/health` is asked, and again after its answer with nothing between that look and the load.
   A file chosen, a picture pasted or a file dropped makes no `input` event the script could count on, so `change`, `paste`
   and `drop` count as typing from now on, on every page.
3. **A line says so while they are fetched,** with a wheel that turns: "Fetching your conversations from the Mac." It
   shows during the first pull of a load, from a counter of 0, once the Mac has named a conversation to fetch, and goes when
   that round ends, or as what is the device's own begins to be sent. A later round draws no line, and an account with
   nothing on the Mac is told nothing. If the Mac does not give a conversation it named, as when the network fails for a
   moment, the pull is not over (`cut`): the line stays, and the page asks again every two seconds, for five minutes from
   the first failure; then the line goes, and the page asks every 30 as before. Without that, one failed request brought
   back all of what was seen (the review of the build, 2026-12-30).
   The wheel is a ring drawn by the script's own style, hidden from VoiceOver, still under Reduce Motion; the words are a
   `status`, as the other lines are.
4. **The newest first, shown after the first ten.** The script orders what the Mac names (`arrange`, a pure part):
   deletions, then groups, so that a conversation finds its group there, then conversations from the highest number down.
   The Mac's list stays as it is (`changes`, `docs/api.md`). While the page is bare the script stops once it has written
   ten conversations (written, not fetched: a document it refuses must not be counted, or ten such would stop every round
   at the same place), if more are left, and the page loads with those ten. The counter is not raised, so the round after
   the load goes on with the rest, skipping what the notes hold, as after any pull cut short today; with no load, the next
   round comes a second later. The rest then shows as anything does: by itself if the page was not used, otherwise at the
   tap.
   **A number is the order in which the Mac took a conversation, not its age.** So the script now sends conversations never
   sent from the least recently changed (`local`, by the page's own index `lastModified`, when there is one, with any row it
   lacks after them), and before them the ones already carried that changed here, so that what was just written does not wait
   behind a move. A device's conversations moved in from now on have numbers that rise with their age. Conversations already
   on a Mac keep the numbers they have: there the first ten may not be the newest ten, for the seconds until the rest is in.
5. **When the first pull does wait for a tap,** the line says "Conversations from the Mac are here. Tap to show them. Text
   you have typed and not sent will be lost." instead of "Changes from your other devices". It shows too when the engine is
   away, since they are here and the page cannot load yet: the page then asks every two seconds, within the same five
   minutes, and loads by itself once the engine answers.

**What it is not.** The owner's first thought was the titles alone, before the conversations: the engine's page lists what
its store holds, and a row with no messages would open empty and could be written in. Ten whole conversations come in well
under a second on a home network. The page itself lists six and "Show more".

**What stays as it was.** A page not used loads again by itself. A page with conversations of its own and used waits for
the tap. Nothing changes on the Mac's side, in the notes' shape, or in what is sent, but its order. Known, older, and left:
an answer asked for again while something new is typed clears the script's note of the typing (`typed`), so that a page put
down and brought back then loads under it.

**Tests.** T207, for the pure parts: `bare`, each condition alone keeping it false; `again` with it; `arrange`; `pause`,
its two bounds; `outbox`'s order. Mutants, one for each condition and rule: T207ap to T207bf. For the wiring, two new
rows of `phone/test`, on an iPhone and an iPad: `hnew`, what shows by itself, and `hkeep`, what waits for a tap. The Mac
holds thirteen of Sam's conversations and a group, the later the higher its number, one of them sharing a message's id
with a newer one, so that the script refuses it. The test holds a conversation back by putting a pipe in its file's place
once the front door has listed it: the read waits, with Sam's account locked, until the test fills it and puts the file
back. It is not given while its file cannot be read.

`hnew`:

- The number typed just after the page asked, the page is on within 8 seconds.
- Touched, with nothing yet arrived: the line with its words and a wheel that turns, the group there; the newest let
  through, the page has not loaded with nine written and one refused, and loads by itself with the tenth; the line shows
  again while the next waits.
- Used then, and the rest let through: no load, the line that waits with its new words, and the tap shows them all.
- As new again, the newest not given: the line, there throughout while the page asks again; given, the page loads by
  itself within 10 seconds, and the line is gone once all are here.

`hkeep`:

- As new again, a word typed while `/health` is being asked: no load, the word still there, the line that waits, and the
  rest fetched all the same. The same with a photo chosen by the page's own input, and with the message's box touched.
- As new again with the engine away: the line that waits; and it loads by itself within 10 seconds of the engine's answer.
- A device with conversations of its own, made while the number showed until the order of their ids is not that of their
  making, back at the page's start and touched: no load, the line that waits; and on the Mac their numbers rise with their
  age.
- A later change from another device: no fetching line.

Mutants: every 30 seconds while the number shows (`hnew-a`); never bare (`hnew-b`); no stop after ten (`hnew-c`); no line
while fetching (`hnew-d`); documents fetched counted, not those written (`hnew-e`); the first pull given up on at a failure
(`hnew-f`); the second look left out (`hkeep-a`); a chosen file not counted (`hkeep-b`); sent in the order of their ids
(`hkeep-c`); bare whatever the page holds (`hkeep-d`); the message's box not counted (`hkeep-e`); nothing said, and asked
every 30 seconds, while the engine is away (`hkeep-f`); the line at every pull (`hkeep-g`).

**Exit criteria.** T207 and its mutants; `hnew`, `hkeep` and their mutants on both devices; every other history row of `phone/test` on
both, since the ordinary load goes through the same function; the whole suite; the line looked at on both devices, light and
dark; section 5's "Showing what arrived" and "When it works" saying what the script does. It reaches a household with the
release after it, and the owner's iPad then pairs once more or not at all: no session is asked for.

**Known, and left for a later release** (v0.2.2's reader, 2026-12-31, from the code; not measured): in the first pull of a load, once
ten conversations are written, `pull` asks again before each further one whether the page is still untouched, and that reads every
conversation's id twice (`convs`). For a few hundred conversations nobody would notice; for thousands, on a new device, it adds up. The
answer cannot turn back to yes within one load, so it need not be asked again after its first no.

## 11. The owner's decisions

| | Question | Recommended |
|---|---|---|
| HD1 | How history gets to the devices: the engine's page with Auster's script (B), a chat page of Auster's own now (A), or waiting for llama.cpp (C) | **B,** with the Mac's store built first so that A and C come cheaper later, chosen for good only after HM1, HM3 (both passed, 2026-12-11) and the Mac's side, and dropped for a new choice if upstream has merged its draft by then. It sets aside one sentence of `SPEC.md`, item 12. Its standing cost: the script is tested again, and mended if need be, at every engine build (section 4) |
| HD2 | The number at pairing | **Four digits, shown on the device, typed at the Mac in Terminal once the code's window has closed. A device chats without it and has no history until it is typed.** Pairing stays nine actions; with history, ten, which is at the bar of fewer than ten and not under it. The threat it answers is narrow: someone who saw the Mac's screen and paired first, unnoticed. The other ways: the number before any chat, which makes every pairing ten; or a yes in place of the digits, which a person gives without looking |
| HD3 | **New, and not decided by FD6.** Which accounts have history. FD6 (`front-door.md`, section 8) decided that a *shared* device is paired for the household, because "what a shared device asks is nobody's in particular". It did not decide that every device paired without a name is shared; yet every device of v0.2.0 is on the household account by default (`common/auster:2578`). The owner's words were "a users history", a person's | **People's accounts only.** Devices of the household account carry nothing and work as today. History comes with an account of one's own: `auster account add NAME`, then `auster pair NAME`. The update says so, once, at the Mac. The other way: household devices share one history, with a notice shown on every household device before anything is sent, and a way to keep a device out |
| HD4 | This Mac's own browser | **Nothing to decide if HD3 is as recommended:** this Mac's own browser (`auster open`, on loopback) is on the household account, so it is left out with it. A person's account in that browser is not in this plan. **Auster's own app on the Mac** is another matter (`mac-app.md`, MW14 and MW15, that plan's recommendations): its chat would be a paired device on the HTTPS listener, for a person's account or shared, and for a person it carries history as any of their devices does, with no number asked (section 6). It holds if that plan's MM5 does; if not, the app's chat is on loopback and has no history |
| HD5 | History in the Mac's Time Machine backup | **In.** It is the one thing in the data root that cannot be made again. The cost: a deleted conversation lives on in older backups, which the guide is to tell |
| HD6 | A deleted conversation. Deleting on one device deletes on all, and the page's "delete all" on one device empties every device of that person | **Carried to the devices at once; the file kept on the Mac for 30 days, out of every device's sight; `auster history restore NAME` brings a person's back.** Then a slip, a child or a fault in the page cannot destroy a history beyond recall. The cost: "deleted" is not yet true on the Mac for 30 days, which the guide is to tell. The other ways: gone from the Mac at once; or only single deletes carried, and "delete all" kept to its device |
| HD7 | Conversations at v0.1's old address | **Not moved;** the notes say where they are. If the owner wants their own, the file from the trust page (section 5a) |
| HD8 | What the admin can read | **Everything, told plainly** by the guide, by `auster account add` and on the person's own device; no encryption beyond FileVault, so that night work can read (`local-layer.md`, M4a) |
| HD9 | Devices paired before this release | **No special path.** One on a person's account shows the number's line like a new device and is confirmed with `auster device confirm`. The probe device is never confirmed. The other way: one yes at the Mac for a list of them, which confirms whatever is on the list |
| HD10 | The limits: 32 MiB a conversation; 2 GB, 20,000 documents and 100,000 marks an account; 2 GB free on the disk. The fourth pass counted groups among the 20,000, gave a group 64 KiB, and took deletions out of every limit (section 5). The build of step 3 counted kept documents among the 20,000 too, so that a PUT and a DELETE repeated cannot fill `k/` without end (2026-12-20) | **As written,** until a household's use says otherwise. HM4: 32 MiB can be reached, and takes a conversation with two 10 MB photos |
| HD11 | Whether a device is asked before it sends what it already holds | **Decided: not asked** (owner, 2026-12-11: "edge, low yield only likely during early version testing"). Section 5a says what that gives up. The fold had recommended one question, one tap |
| HD12 | Whether `auster pair` with no name asks whose device it is, so that a person is the default and the household is chosen on purpose (section 5b) | **Decided: yes, asked once the code is taken, and not answering keeps the device on the household account** (owner, 2026-12-11). In this build, with the move of section 6 |
| HD13 | How a household device says it keeps nothing (section 5b) | **Decided: a thin line at the top of the chat page that stays** (owner, 2026-12-11). Its tap shows a fixed message from Auster over the chat, explaining accounts and offering the move |
| HD14 | How a person moves from the household account to their own, and when the offer interrupts (section 5b) | **Decided (owner, 2026-12-11). The smaller way:** the message gives the steps (whoever runs the Mac types `auster pair` and the name; the person scans), and the device's conversations follow by themselves. The larger way, a request from the device and one yes at the Mac, only if the smaller proves fiddly. **The interrupt, both ways:** the line opens itself into the message once a day, at the first new conversation; and a note under each new conversation's first answer, which the model never reads. **The note is moved to a later build, after the ease check** (owner, 2026-12-11: "Moved"); this build has the line alone |
| HD15 | **Decided (owner, 2026-12-11: "Yes to both"): as recommended.** `auster pair` with no name, and the person chosen at the question, is eleven actions from the App Store: one over the ten HD2 accepted | **Accept eleven for that way.** `auster pair NAME` is ten, and the update's words and the guide teach that one. A shared device by the unnamed way is ten, with its Return at the question, which this row had not named. What a person's first device costs is HD17: one more, for the yes. The other ways: `auster pair` with no name never asks, which undoes HD12; or the question comes before the code, which makes every pairing wait on it |
| HD16 | **Decided (owner, 2026-12-11: "Yes to both"): as recommended; its measurement, HM6, passed the same day, and section 5 has the worker's text.** The engine's page shows its own "Update available" prompt on devices with a service worker (Safari, and Auster's app on the Mac; not the app for iPhone and iPad), about a minute after Auster changes the script or history is switched off or on, and after an engine update. Its Reload loses text being typed (HM2) | **The front door answers `sw.js` with a small worker of Auster's own that takes the page's worker and its copies away and keeps nothing.** Then no device shows the prompt, every device runs the page the Mac serves at its next load, as the phone app already does, and section 5's change to `sw.js` and the list's field for `sw.js` are not needed (a line now has two fields: the page and the script). The cost: in Safari the page no longer opens from its stored copy when the Mac is out of reach, where it could do nothing but show old conversations. The measurement that came first, HM6, found the one worker of four that does it without the prompt or a reload, and what it leaves: the old worker's emptied record, until one load in place. The other ways: leave the prompt, and tell of it in the guide; or have the script hide the prompt, which leans on one more thing of the page's |
| HD17 | **Decided (owner, 2026-12-11: "Yes", answering "Keep the yes when pairing makes a person's account?"): the yes is kept.** Raised by the fourth pass. Whether making a person's account at pairing asks a yes. With the yes, a person's first device is eleven actions by name, and twelve with a new name given at the question. After the update nobody has an account, and the update's words teach exactly that way; HD15 was decided on ten and eleven | **Keep the yes, and accept eleven and twelve for each person's first device;** later devices stay ten and eleven. Eleven by name is over HD2's bar, and is accepted for a first device. Without the yes, a device's label typed where the person's name goes (`auster pair "Sam's iPad"`) makes an account by that name, unasked; the iPad's conversations are kept apart from Sam's; and removing the stray account later deletes its history on the Mac. With `auster pair NAME` the yes comes before the code, and a no pairs nothing. At the question, a no makes no account and leaves the device shared, with no move written. Sections 5a, 5b, 6 and 7, T195 and criterion 6 are written this way. **The other way,** which the fourth pass recommended and the plan was first written to: no yes, the name having been typed on purpose and a mistyped one undone with one `auster account remove`; then a first device would be ten and eleven |
| HD18 | **Decided (owner, 2026-12-20: "Keep and carry").** Raised by the sixth pass. Since 2026-12-17 the pairing page clears a device paired again for another account, whichever account it came from (`app-store.md`, AS15; `door/routes.go:454`, `door/pair.js:58-100`), so a shared device made a person's own by a code from `auster pair NAME`, the way HD14 teaches, loses every conversation on it, and those exist nowhere else | **Household to person by a code: nothing is cleared, and the device's conversations go to the person's account,** after a question that says whoever runs the Mac can read them. Person to person, person to household, and a device whose account is gone still clear, as AS15 built. The sixth pass folds it |
| HD19 | **Decided (owner, 2026-12-20: "Offer it back").** Raised by the sixth pass. A Mac restored from a backup makes `door/` anew, with a new address and new keys (`common/driver.sh:1192-1194`; `own-address.md`, section 3), so every app device empties itself when it pairs again (`phone/Auster/Chat.swift:105-115`), and the history that came back sits under account ids nothing names | **Each account's name is kept beside its history; after a restore, `auster account add NAME` or `auster pair NAME` finds history kept under that old name, shows it with its date, and asks one yes to give it to the new account.** The name only suggests; the yes decides. The sixth pass folds it |

**Decided (owner, 2026-12-11):**
- HD1 and HD4 to HD10 as recommended ("accept the rest as noted"). With them T206, which puts `go test` into every run of
  `tests/run.sh`, so the development Mac's Go is needed for every run.
- HD2 as recommended: ten actions from the App Store, at the bar and not under it ("yes", after it was explained that the tenth
  is the number typed at the Mac, and that a device with the app already takes four).
- HD3 as recommended for now: devices of the household account carry nothing ("it's fine to keep for now"). The household
  account was explained as an account like any other, not an admin's: the admin is whoever runs commands at the Mac.
- HD11 as above.
- HD12: yes, with not answering allowed ("yes, but they are allowed to not answer and keep an anon account").
- HD13: yes.
- HD14: the smaller way to move; the line opening by itself once a day ("Yes, once a day"); and the note under each new
  conversation's first answer as well ("i also like 2 though"), then moved to a later build, after the ease check ("Moved").
- HD15 and HD16, both raised by the second pass: as recommended ("Yes to both").
- HD17, raised by the fourth pass: the yes is kept ("Yes", to "Keep the yes when pairing makes a person's account?"). It
  was explained that without the yes a device's label typed where the name goes makes an account by that name, keeps
  that device's conversations apart from the person's, and that removing the stray account deletes its history; and that
  a person's first device is then eleven actions by name, over HD2's bar, and twelve with a new name at the question.

- HD18 and HD19, raised by the sixth pass (2026-12-20): as recommended ("Keep and carry"; "Offer it back"), each answered to a question that said what is lost without it.

**No decision is open.** What stands between this plan and its build: the sixth pass's fold and its re-check; then the build, with what section 3 lists as still open
taken before the steps that wait for it (section 9).

## 12. What only a measurement can answer

Answered on 2026-12-11 (`docs/history.md`). The column that holds is marked; "open" is what a real iPhone or a real model
still has to say.

| | If yes | If no |
|---|---|---|
| HM1: watching IndexedDB's calls gives exactly the difference, in both WebKits. **Yes** | **Holds.** The script as section 5 has it, with the watcher's four points there | If the `BroadcastChannel` way passes, that one. If neither: the script compares instead. At each round it works out a short sum of each conversation's rows and sends those whose sum changed. Then a conversation is taken for deleted when it is missing, so one more rule is built: when every conversation is missing at once, nothing is deleted on the Mac and all are pulled back, and the page's own "delete all" is then not carried |
| HM1: the page saves an answer as it is written, at least every three seconds. **No:** once at its start and once at its end | "An answer is being written" is a message's row written in the last few seconds | **Holds.** The script watches the page's chat request instead, to know when an answer ends (section 5) |
| HM1: the watcher can see the page's start finish, by a named signal. **Yes:** localStorage `LlamaUi.migration-state` | **Holds.** The script waits for that signal, and is `unfit` (`start`) when it has another form | The script waits for the database's version and a quiet store, or B is weighed again |
| HM2: a device with the old worker runs the new page within two cold openings. **Yes:** two in Safari and the Mac's web view; the phone app has no worker, and one. Brought to the front with the page alive: never, in any | `sw.js` with its one value changed. Not chosen, though the count passed: the page's own prompt would come with every change, and its Reload loses typed text (HD16) | **Holds, by HD16.** The front door answers `sw.js` with a worker of its own that removes the old one and its copies (section 5). What that costs: the page no longer opens away from home from its stored copy |
| HM6: a worker of Auster's own takes the page's worker and its copies away with no prompt and no load. **Yes, with one of four,** in Safari and the Mac's web view; a real iPhone's Safari is open | **Holds.** The door answers `sw.js` with that worker's text, the unregister not awaited, and its bytes stay the same while the page is `b12359`'s (section 5) | The prompt is left, and the guide is to tell of it; or the script hides it |
| HM2: the worker keeps no copy of the script or of a history answer. **Yes** | **Holds,** and with HD16 no worker is left to keep anything | The worker is replaced as above |
| HM3: rows the script wrote show whole, the unreloaded edit is safe, and the page starts clean on a new device. **Yes,** with one rule | **Holds.** B stands, with the rule that no pull is written into the conversation the page has open (section 5) | **B is dropped.** Section 14 |
| HM3: the page works whole with `connect-src 'self'`. **Yes,** for all that was tried | **Holds.** The policy as written | The policy names what the page needs and no more; if that is "anything", it is left out and section 6 loses that protection, which the owner is told |
| HM3: the list shows within about two seconds of opening, the second load counted. **Yes** on the Mac's processor (0.31 and 0.41 s for two loads), **and on the owner's iPhone** (2026-12-23): well under two seconds | **Holds.** As written | The script pulls before the page's first read where it can, or shows the line in place of loading again |
| HM4: a 10 MB photo's conversation fits, is sent without blocking the page for more than about a tenth of a second, and two photos on two branches with ten messages after them do not make every save slow. **Fits and does not block** on the Mac's processor, **and on the owner's iPhone** over the home Wi-Fi (2026-12-21): a 27 MB save took 0.8 to 1.2 s, at 23 to 34 MB a second, with no block over 46 ms | **Holds.** Whole documents, as written; the limit stays 32 MiB, which takes two such photos and refuses three | Messages' rows travel and are kept one by one, each with its own number, and a save sends only the rows that changed. More to build in the store and the script, and T193 is written for rows |
| HM5: the stub engine can serve the real page, a tool can drive it, and its rows match a real model's. **Yes, yes, and yes** (step 5): the rows have the engine's fields once the stub's stream carries them, and a real model's rows through the front door were the stub's, with reasoning and without | **Holds.** The real-page tests run at every `phone/test`, with the stub of section 7, and hold the page's rows to the shared fixture | They run with a real model, on the CPU, only when `door/history.js` or a recipe's engine changes, and at the release gate |

## 13. Not in this plan

Memory and night work (`local-layer.md`); search across history at the Mac; the page's settings carried over; a person's account
in the Mac's own browser on loopback (the Mac's app is `mac-app.md`'s); the note under a conversation's first answer, and a
button in the message that opens the app's scanner (section 5b), each a later build's; history for devices of the household account (HD3); picking up, on another device, an answer still
being written; telling people apart on a shared iPad (FD6); a
person bringing back their own deleted conversation from a device, bringing back one conversation alone, or any after 30 days;
emptying a device's store when the Mac refuses it; giving set-aside history (`history/restored/`) to an account that
already exists, joining it with what an account holds, or offering it a second time after a no; a
command that deletes `history/restored/` alone; a command that renames an account; a limit on how often a device may write; clearing the old worker's
lingering record by a load of the script's own; history for clients that are not the page, beyond the paths being there;
export from the Mac as files; use away from home; pairing from a button, and the chat in Auster's app on the Mac (`mac-app.md`): this plan gives them only the order of
pairing's questions and the rule of no number (section 6); commands the front door answers in the chat, such as `/me` (section 5b), in a plan of their own.

**Set down by the sixth pass, since they would not be in what a household gets** (2026-12-20; `CLAUDE.md`, "Does it
ship?"). Each is a line for `SPEC.md`'s "After" list when this plan's fold is committed:
- `phone/test`'s row "The page's worker taken away", with its macOS web view harness and the front door of the release
  before: for the Mac app's tests, when that app has them. HM6 by hand stands for it until then (section 8).
- The ease check's two Safari items (no "Update available" prompt; the screen with the Mac out of reach): for whenever
  a browser is again a household's way in.
- What the door answers for `service-worker.js` and `sw.js` on a page from `b12475` on: measured when a recipe's engine
  is to move (section 3).
- What `summaries.md`, section 19, asks beyond passing unknown folders over (section 5): for that plan's build.

## 14. If HM3 fails

**It passed** (2026-12-11, `docs/history.md`). This section is kept for the next engine's page, where the same measurement is
the real-page tests: if they cannot be made to pass, then the engine's page cannot be kept in step from outside, and the choice is between A and C alone. A small page of Auster's
own would be planned as its own document, against the same store and paths, and the owner would decide whether it comes then or
with phase 7. Nothing built for the Mac's side would be thrown away: sections 5 ("On the Mac", "The paths"), 6 and 7 hold
either way, which is why the measurements come before the script and the store may come before both.

## Review corrections (triple-check 2026-12-11)

What the review changed, and why. Each is folded into the sections above.

**The owner's decisions**
- HD3 recast as a new decision, recommending people's accounts only: FD6 decided shared devices, not every unnamed one.
  Section 5a's household question, its tests and most of HD4 went with it.
- HD6 now keeps a deleted document 30 days in `k/`, with `auster history restore`: one delete would otherwise be beyond recall
  on every device.
- HD9 has no special path: a list confirmed by one yes would confirm whatever was on it. The probe device is never confirmed.
- HD2 counts ten actions as at the bar, and names the narrow threat.
- HD11 is new: the one question before a device sends what it already holds (see "Folded differently", below). The owner
  then decided otherwise: not asked (section 5a).
- Section 6 gains that a revoked or lost device holds the account's whole history.

**The page and the script**
- The script's line names the page (`?p=`), and the door serves the working script only for a listed page: a device's worker
  can run an old page with a new script.
- The list moved to `door/history-pages`, three fields a line (two since the third pass), with T205: `//go:embed` and `frontdoor.src` see `door/` alone,
  and an edit of the script must turn the suite red.
- The release gate checks page hashes recorded in the registry, since it runs no engine. The update's check and the door's
  are tested on the same bytes (T201).
- The door asks the engine for `/` gzipped, drops conditionals, and sends its own headers: the engine serves `/` no other way.
- The `sw.js` revision is a hash of page, script and on or off, and the script does nothing when the state is `off`: so off is
  immediate. (The revision went in the third pass: the door answers `sw.js` itself.)
- `connect-src 'self'` on a listed page, and three headers on history answers.
- The script waits for the page's start, never makes or blocks the database, sends on leaving, and counts only a keyed,
  committed delete.
- The joining rule is stated so that it can be computed, clause by clause, and the "used" rule no longer needs a trusted touch.

**Pairing**
- The pairing page goes on at once and the number stays over the chat page: the app's flow does not allow a wait.
- The number is typed in Terminal after the code's window closes, kept as `pin` in the device's record (in a file of its
  own since the fourth pass), matched to this session's device alone, and compared as text.
- Return alone records declined. The device's line tells the person that the Mac's admin can read their conversations.

**The store and the protocol**
- `history/store` became `history/id` (it read like the data root's `store/`); the kind `h` has four places to change.
- Bash makes account folders and the program never does, so a removed account cannot come back.
- Marks hold a sha256 and no id; the change list gives `name` always and `id` only for a live document.
- The protocol is typed out: state, changes, headers, the error table. `this-mac` went, since loopback has no paths.
- The Mac checks a document's identity; the file's second line records the page and the database's version.
- The counter is rebuilt after a restart. `unfit` is a fixed list. Counts and a disk floor joined the limits.
- A Mac restored from a backup, and another store, each have their rule and their test.
- Section 4 calls the store an envelope around the page's rows, and counts the per-build cost.

**Measurements and tests**
- HM1 has a pass rule and a third way; HM2 defines an opening; HM3 lists row kinds and what drops B; HM4 is sized to what the
  door accepts; HM5 covers driving the page and the stub serving a folder.
- `phone/test` gets two devices, a `js` way and a typing helper in the test build, and its mutant runner builds `door/`.
- Tests of "nothing happens" wait 40 seconds. "Sent while waiting" was replaced by a mutant that can go red. T202's mutant too.
- T206 runs the Go cases, the race among them; T207 the script's pure parts. T196 merged into T192 and T200.
- The ease check has a bar for adding the device, a time, the put-down cases and the wrong number.

**Facts**
- Issue 16604, pull request 32032, the maintainer's successor draft and rename, and option D's citation are corrected.
- Sentences about what the guide carries are worded as the build's obligations, so that T148 holds until their rows exist.

**Folded differently from the review's list, each for a stated reason**
- State codes gained `household` and `declined`, the errors `not_json`, `not_this_id` and `disk_low`, and `unfit` gained
  `page`: each stands for a refusal the review asked for and gave no code.
- Account folders are `c g x k seen`, not `c g x`: `k/` is HD6's, and `seen/` must exist before the program writes in it.
- A person's device with conversations from before is asked once, where the draft sent them unasked: a first run and lost
  notes look the same to the script, and the review asked that lost notes never send. This is HD11, which the owner then
  decided the other way: nothing is asked (section 5a).
- T204 no longer has a yes to test, since HD9 has no special path.

### Second-pass re-check (2026-12-11)

One lens checked the fold, the measurement table and the Mac app's decisions while the measurements ran; this block is its
findings and the measurements' answers (`docs/history.md`), folded together. A fold is new material: it gets one fresh
check before the build.

**The measurements, corrected before they ran and then answered**
- Section 3's table is the measurements as run, each with its answer; section 12 marks the column that holds and gains a
  row for the start's signal. Sections 9 and 10 say they are done, and name the two still open (HM4 on a real iPhone, HM5's
  real model) with the step each must come before.
- HM1: the script watches IndexedDB's calls, reports on completion, turns a range and a `clear` into keys, and patches
  `deleteDatabase`. The sentence that Dexie's `modify` goes through cursors was wrong and is gone. The start's signal is
  `LlamaUi.migration-state`. "An answer is being written" comes from the chat request, since the page saves an answer only
  twice. New `unfit` codes: `start`, `address`.
- HM2: the app for iPhone and iPad has no worker; where one is, the new page comes at the second cold opening or on the
  page's own prompt, whose Reload loses typed text. Section 5 says when a device runs the new page. What Auster does about
  the prompt was HD16, raised here and decided since. "Safari on the Mac" went: the owner's Safari is not measured.
- HM3: B stands, with one rule, never a pull into the open conversation; it has its row in `phone/test`'s table. The policy
  holds; what it shuts is said.
- HM4: the case of three photos on one branch could not be made (the door's 16 MiB) and became branches. 32 MiB stands.
  A pass on the Mac's processor is provisional.
- HM5: the stub must serve the page's folder and the engine's stream; section 7 lists both.

**Section 5b, which no lens had read**
- It now says what is in this build (HD12 with the move; HD13's line and message; the once-a-day opening) and what is not
  (the note, moved by the owner; the scanner's button; the larger way; commands).
- The move has a mechanism: `door/moves/<device id>`, bash's request, acted on by the program at the device's next state,
  with a `pin` (by a file of its own, `door/moved/`, since the fourth pass). The script asks its state every thirty
  seconds while `off` or `waiting`, so the number shows.
- T195 is rewritten for the question of whose device (it had said that `auster pair` with no name asks nothing); T194
  gains the move; `phone/test`'s table gains "A household device", "The open conversation" and "Before the page's
  start"; T207 gains the marker, the address and the watcher's reduction; the ease check gains the unnamed way, a household
  device and the prompt.
- The shared line is the script's, so it is not in the page `auster open` opens.
- Eleven actions for the unnamed way is over HD2's bar: HD15, raised here and decided since. A shared device is counted as ten with its Return,
  where the draft said nine.
- The update's words teach `auster pair NAME` alone, which makes the account.

**The Mac app** (`mac-app.md`, whose MW14 and MW15 are recommendations)
- HD4, sections 2, 5b, 6, 7, 8 and 13 say that the Mac's own browser stays on the household account and that Auster's app
  on the Mac would be a paired device with no number asked. The `self` key on its code is proposed here and not yet
  checked (checked in the fourth pass, below). Every new question goes through `au_ask` or `au_yes`, for that app's pipe.

**Stale wording removed**
- HD11's "when the person has agreed", "chose to keep on this device" and "changing one's mind about conversations kept on
  one device": nothing is asked.
- The order of work: the header, sections 9, 10 and 11 agree that the measurements came first and one check follows.
- `au_qr_leave` is called at `common/auster:2556`; the press by id is at `TestWays.swift:65`; the worker was seen in
  macOS's web view.

### Third pass (2026-12-11): HD15, HD16 and HM6

The owner decided HD15 and HD16 ("Yes to both"), and HD16's measurement, HM6, ran (`docs/history.md`, "HM6"). Folded:
- **HD16 is the design.** Section 5: on the HTTPS listener the door answers `/sw.js` itself with Auster's own worker, whose
  text is given, with its unregister not awaited, and why the three other workers were not chosen. The change to the
  engine's `sw.js` revision is gone, and with it the list's field for `sw.js`: a line of `door/history-pages` has two
  fields, and T205 compares the second. `/` is sent with `no-cache`. What is left on a device, and the cost, are said.
- **Tests.** T200 holds the served bytes and the worker's three steps, with mutants for the engine's `sw.js` passed on, an
  awaited unregister, `skipWaiting`, and Auster's worker on loopback. T206's clause follows. `phone/test`'s table gains
  "The page's worker taken away", in a macOS web view.
- **Sections 3 and 12** have HM6: its row, its answer, the column that holds for HM2, and what it left unmeasured (a real
  iPhone's Safari, Safari on the Mac, an engine update that renames the page's files), each with where it is covered.
- **The ease check** fails on any "Update available" prompt, and writes down what Safari says with the Mac out of reach.
- **HD15's eleven** is accepted in section 5b, section 6's cost and criterion 6.
- **The header, sections 9, 10 and 11** say that no decision is open and that one fresh check of the whole plan comes next.
- **Rollback** says the engine's worker comes back with the release before.

### Fourth pass (2026-12-11): the whole plan checked

Three lenses read the whole plan against `70f993b`: design and facts; safety, privacy and ease; and a simulated build with
an audit of the test plan. Each said build-ready-with-fixes. This block is what was folded and what was not. The fold is
new material, and one fitted re-check of it comes before the build.

**The five blockers, all folded**
- **The update would have made every `door/` anew** (build). `AU_DOOR_DIRS` stays as v0.2.0 has it, since `au_door_whole`
  requires every folder on it and `au_door_prepare` deletes a `door/` that is not whole. The new folders are made in a
  step of their own (section 7, item 6). T204 holds a paired `door/` byte for byte through the update.
- **A pull removed rows the Mac never saw** (design). A pull removes only rows the notes know; a conversation with
  changes is joined, never overwritten; and the script compares its notes with the store at its start and when the state
  turns `on` (section 5). `phone/test` gains "Changed while off", and T207 its clauses.
- **A restored Mac orphaned every account's history, and the devices then emptied themselves** (safety). The step that
  makes `door/` anew moves the account folders into `history/restored/` and writes a new `history/id`, so every device
  meets another store and keeps what it holds (section 5, "A Mac whose `door/` was made anew"). Folded as small as that:
  the folder is kept and named by `auster status`, and nothing offers it back.
- **The list's second field stopped `phone/test` from ever being green, and made every mutant of the script red for the
  wrong reason** (build). Every run builds its own door, with the one line for the page and the script under test.
- **`tests/run.sh` could not get a listed page** (build). One file is tracked, `b12359`'s unpacked `/`, with llama.cpp's
  notice; `phone/test` still unpacks the whole folder itself (section 7).

**Where two lenses met, one answer**
- **The `self` code against HD9** (design 5, safety 6). `self 1` is in the record, written once at pairing. One rule
  gives a number to old devices and new: a person's device with no `pins`, `confirmed` or `declined` file and no `self`.
- **A person's first device** (design 6, safety 11). It was eleven and twelve actions, not ten and eleven. Written as
  recommended then, without a yes at making the account, and put to the owner as **HD17**, which was open then (since decided: the yes is kept, and the plan is written that way). HD15's row names the
  shared device's ten.
- **Device records written once** (build 5, safety 4). The number is in `door/pins/`, the move in `door/moved/`, and no
  record is read, changed and renamed back, so a revoke cannot be undone by a race. T194 holds the record byte for byte,
  and has the race.

**The store and the paths**
- A PUT carries the page and the database's version in two headers, since the Mac reads no text of a document
  (`not_this_page`).
- The state has an order, and the program reads an account's `kind`. `id` is given to a household device too.
- The state is checked before a body is read, and one device has one PUT read at a time (`busy`).
- Groups count among the 20,000 and are at most 64 KiB. A deletion is never refused for a limit (since found at the build
  of step 3, 2026-12-20: kept documents count among the 20,000 too, or a PUT and a DELETE repeated would fill `k/`).
- A kept document's 30 days run from the mark's time, not the file's.
- `invalid_request` for numbers that are not digits; a cap on `unfit`'s body; a base for a document that is not there.
- `unfit` lost `blocked`: the script opens the page's database with no version, which is never blocked; its own notes
  are kept from it by rule (section 5, "Its own notes").
- A listed `/` has no `ETag`. When the door knows the engine's page is said. `history.js`, `unfit` and `sw.js` say which
  devices they answer.
- The registry gets a line of a new kind, `page`, since a released line is never edited.

**The script**
- Its wrappers only observe, and `/v1/stream` counts as an answer being written.
- The join removes a message that another device deleted. A document that would take a row from another conversation is
  not applied.
- A person's device made shared loses that person's carried conversations.
- Sending on leaving has its transport, and a real iPhone's answer is the devices' session's.
- It asks its state every five seconds for two minutes after a load on a household device.
- The lines "cached page" and "old page with a new script" went: with HD16 nothing on a device keeps `/`.

**Pairing and the number**
- A move has an `end`, an hour on, is acted on only for a household device, and also at `whoami`.
- A `confirmed` file holds the account's id.
- With history off, `auster pair` asks no number and says why.
- A reply of digits at the question is always the list's number.

**Words a household reads, each given whole for the word pass**
- The pairing page's three texts (section 5); the update's words (section 5a); the waiting line and the line shown once
  a device is on (section 6); "Waiting for iPhone to show its number…"; Terminal's words after Return alone; the line for
  changes from other devices, which says that a tap loses typed text; the line for a conversation too large; "Scan a
  code" by touch and hold; `auster status`'s sentence for `history/restored/`; and the sentences `auster device revoke`
  and `auster account remove` gain on what a device keeps.

**Tests and their setup**
- Go is found before the suite empties its environment; T195's terminal is a FIFO; the limits' flag takes values; the
  worker's row gets its first phase from the front door of the release before; T207 has an export hook.
- T205's clause on the program's copy went: every run already holds `common/frontdoor.src` to `door/`.
- T194's `self` clauses are `mac-app.md`'s; T200's clause on a changed script moved to T206.
- A fresh install makes `history/`, and T204 covers it.
- Section 9 says which clauses of a test join at a later step.

**Facts corrected**
- The channel missed four of five guards. Each load took 140 to 210 ms. An answer's start is more than one write with
  the real stream. `phone-app.md`'s sentence is at line 220. The runner's lines are `tests/run.sh:53-62`. HD2 was
  accepted. HD16's row named the wrong field. Sections 10 and 11 point at section 3's list of what is still open.
- `docs/history.md`: four workers were tried; its table gains the start's signal and HD16's outcome; HD16's quote.
- `SPEC.md`, item 12: the measurements are done, HM6 taken, HD17 then open.

**Declined, each for a stated reason**
- **Offering a restored folder back at `auster account add`, a kept label for it, and `auster history forget-restored`**
  (safety 1). They are features. The folder kept, `auster status`'s sentence and the devices sending again keep the
  history recoverable and on every device; section 13 names the rest.
- **A limit on how often a device writes** (safety 7). One PUT at a time bounds what a faulty script holds in the door,
  and `phone/test`'s row "At rest" goes red on a script that writes in a loop. Section 13.
- **A load by the script to clear the old worker's record** (safety 12). It leans on one more thing of the page's, and a
  real iPhone's Safari is not measured yet. Criterion 6 exempts that one screen instead.
- **Showing "Tap to show them" only when the page's field is empty** (safety 12). It reads the page's field, one more
  lean. The line says what the tap costs.
- **`pin -` in a household device's record** (safety 6). Not needed: the number is in no record, and a household
  device is told by its account's `kind`.
- **A flag to read the list the program holds** (build, minor). The clause was dropped instead.
- **A perl unpacker, or a made-up page with a line of its own, as the suite's page** (build 3's other two). The first
  needs a path outside the tree passed into every test; the second puts a line in the released list that no green run
  made.

### Fifth pass (2026-12-11): the fitted re-check

One agent read the fourth fold against `0610e80`: every accepted finding had landed, and the fold had made one new
fault. Its corrections are folded here; HD17 stayed open then (since decided: the yes is kept).

- **A moved device and its account** (the one blocker, made by the fourth pass's own cure for the record race). A
  device with a `moved` file is of the account that file names and of no other, and is refused when that account is
  gone; before, it would have gone back to the household account and stayed paired after `auster account remove`.
  Every reader, the program's and bash's, takes the account by that rule (section 6). Section 7, item 3, T194 with a
  mutant, and T198 hold it.
- **The script's own notes** are opened at a fixed version, close on `versionchange` and are never deleted with
  `deleteDatabase`, so nothing of the script's is blocked (section 5); T207 has the clause. `blocked` stays off the
  `unfit` list, for the reason now given in the fourth pass's block.
- **`phone/test`'s front door:** section 8's opening sentence now agrees that each run builds its own.
- **The page fixture's licence:** the licence's whole text and a `README` beside the file, a sentence for `README.md`
  at the build, and `tests/t00-fixtures.sh` among the suite's files that change (section 7).
- **Changed while off:** the start's compare also reads the row's `lastModified`, kept in the notes, so a rename or an
  edit in place is found (section 5, T207).
- **Step 3** says what it builds of the state, and what its tests make for themselves (section 9).
- **`SPEC.md`** was changed by the fourth fold, so that line moved from "Declined" to "Facts corrected".
- **HD17's row** gains the other way's "no" at the question, and the recommended way's cost: a label typed in the
  account's place makes an account.
- **Small things:** both `seen` files named (section 7, item 1); how `history/restored/` is deleted, in `auster
  status`'s sentence; a browser device moved while history is off (section 5b).
- **The header, sections 9, 10 and 11** say that the re-check is done.

### Sixth pass (2026-12-20): the plan against v0.2.0's code, and steps 3 and 4 built once

Nine days and one release after the fifth pass. v0.2.0 went out on 2026-12-19, and four plans had been built over the
code this one cites (the phone app's clearing, the photos' policy, reuse, give-way). Four lenses read the plan against
`9098240`: the design against the code, safety with privacy and ease, llama.cpp's own pages, and a builder who built
steps 3 and 4 in a worktree with their tests and 49 mutants. The owner decided HD18 and HD19 the same day. This block
says what the fold changed and what it did not take; the fold was written against `52572ac`, with each claim about
code opened there first. It is not yet checked: its re-check sets the verdict.

**The owner's two decisions, folded.**
- **HD18, "Keep and carry".** From the household account to a person's, the pairing page clears nothing and the
  device's conversations go to the person's account; every other way clears, as v0.2.0 does. The Mac says which way it
  is (`from`, `to`). In section 5 ("The device's copy and the Mac's", and the script's "Notes of another account",
  "One tab, one account" and its keeping of `auster.account`), sections 5a, 5b and 6, section 7 items 1 and 2, T176,
  T207, `phone/test`'s rows "Moving in", "Another account" and "A household device", and criterion 6.
- **HD19, "Offer it back".** Each account's label is kept in `history/<a>/name`; after a restore, `auster account add`
  and `auster pair NAME` offer the folder set aside under that name, with its date, for one yes. In section 5 (the
  store, the small files' table, "A Mac whose `door/` was made anew"), sections 5a, 5b and 6, section 7 items 3, 4 and
  9, T195, T196, T198, T204, `phone/test`'s row "The Mac went back", step 7 and the rollback.

**Facts corrected.**
- **A restored or reinstalled Mac is another address, and a device arrives empty.** The plan had devices filling a new
  Mac's accounts again. Since `own-address.md` and AS15 they cannot: the app clears its web view for another Mac, and
  a browser keeps each address apart. Sections 5, 5a and 6 now say so; it is why HD19 was needed.
- **The pairing page clears a device paired again,** for any account, since 2026-12-17. The plan described its own
  earlier design (carried conversations taken off, unsent ones kept) as if it were to be built in its place. That
  design is now what stands behind a clearing that did not finish, and the two `phone/test` rows say what v0.2.0 does.
- **The door already sends a policy on the page,** and passes `/` gzipped; it refuses a compressed answer only for the
  three it reads. `connect-src 'self'` joins the one header (section 5), and a photo and a PDF are tried under the
  three together before step 6.
- **`sw.js` is `b12359`'s worker's name.** From `b12475` the page's worker is `service-worker.js`. Section 5's design is
  scoped to `b12359`; HM6 is measured again before a recipe's engine moves. Not opened by the fold: this is the
  platform lens's reading of upstream's pull request 32463 and of `b13550`'s store, and is written as read, not measured.
- **Upstream:** the successor draft was closed unmerged on 2026-12-16, so C is further off; the rename (the fork's pull
  request 217) keeps the store's name, so it would be a quiet break, which only the real-page tests see; pull request
  32032 did rename the page in its documents; a later page can share a conversation to a site outside the house
  (issue 7 of `macaiport/auster`). Sections 3 and 4.
- **The stub engine and `TestWays`** already have part of what section 7 said they lacked (the page's files gzipped,
  `timings`, a typed message). Section 7 says what is left.
- **Give-way.** The history paths answer while the engine is away; the script loads the page again only once `/health`
  answers 200 (section 5, T207, "While open").
- **`SPEC.md`'s order.** History comes after the App Store's app and the ease check with it. Header, section 9,
  criterion 6.
- **Cites.** Every `file:line` in sections 3 to 10 was read again at `52572ac` and moved where the code had moved:
  `common/auster`, `common/driver.sh`, `door/routes.go`, `door/engine.go`, `door/main.go`, `door/pair.js`, the app's
  three files, `phone/Info.plist`, `phone/test`, `tests/run.sh`, `tests/door-helpers.sh`, `tests/t00-fixtures.sh`,
  `tests/stub-engine.pl`, `site/pages/remove.html`, and the three plans cited by line, now cited by section. The
  earlier passes' blocks below keep the numbers they were written with.

**What the builder found the plan did not say, now said.**
- The document's shape (`conv` and `messages`), with one fixture for the Mac's tests and the script's (section 5).
- Every small file's format, and the names in `x/` and `k/` (the table in section 5).
- Where the program gets `history/`'s place: from `-data` (section 5).
- The answers at the edges: a base above the Mac's number, a second DELETE, a DELETE of nothing, a file of a newer
  format for each verb, an account whose folder is gone, an `unfit` body with a second key (the table in section 5;
  T193, T197, T198, T199).
- The limits' flag, with `tick` (section 8).
- That a failed write's log must not carry the error's words, which name the file (section 5, T202).
- `au_newer_records` knew nothing of history's records (section 7, item 6; T202).
- When the update makes `door/`'s five folders: only when it prepares `door/`, which this release's update does
  (section 7, item 6).
- HD17's yes after everything that refuses, so that a name that is no label exits 2; T82 and T178 change (section 5b,
  section 7).
- The number: bash waits up to five seconds for the `pins` file; three wrong numbers still exit 0; the `pins` file
  stays while a device is declined (section 6, T194, T195).
- T195's FIFO, the pairing limit and the `Origin`; T199's body held back through `openssl s_client`; T206's
  environment (section 8).
- `tools/mint-id` and T47 are step 3's first work; `auster status` had no test and no step, and has T196 and step 7.
- Step 3 is three parts; T202 and T204 say which clauses are built at which step (section 9).
- **A write looks for its device again before the rename,** so that a revoke is not undone by a PUT already on its way
  (section 5, T194). The builder's store did not do this; the safety lens asked for it.

**Moved out, under "Does it ship?"** (section 13): `phone/test`'s row "The page's worker taken away" with its harness;
the ease check's two Safari items; what `summaries.md` asks beyond passing unknown folders over.

**"Never", weighed** (`CLAUDE.md`, 2026-12-13). Kept where breaking the rule would lose, damage or expose a person's
conversations: one account reaching another's, a record written twice, a pull into the open conversation, a count that
would take a cleared store for a person's deletions, the disk's floor. Reworded where it guarded no harm, to say what
is done and why: that bash opens no document; that the door sends no 304 for a listed page; that `sw.js`'s bytes stay
the same; that the script does not hold the page up; that questions go through `au_ask`; and six smaller ones (an id
that is not a label, a deletion and a limit, `deleteDatabase`, digits at the question, a `self` record, a number
compared as text).

**Not taken, or taken another way.**
- **HD18, one case narrower than its row.** A household device that was revoked first, and then scans a person's code,
  is cleared: the Mac has no record of it, and only the device says it was shared. A device moved to a person at the
  Mac while history was off still says "household" of itself, and to keep on that word could file one person's
  conversations under another. Keeping needs the Mac's own record. The owner may widen it.
- **Two policy headers,** as the plan had it by saying "adds `Content-Security-Policy`": one header instead, so that a
  reader of the answer sees the whole policy.
- **The builder put HD17's yes before the door's own checks.** The plan keeps it after them: an account made for a
  pairing that is then refused is a stray account.
- **T194's mutant "a `pin` for the probe"** is dropped: the probe is a household device, so no code path gives it one
  and no change of one line makes the test red. The clause stays in the test.
- **The builder's code** is not on `main` and is not the build's start; what it taught is above.
- **`summaries.md`, section 19,** beyond the one rule taken in: nothing here makes a summary, so its folder, its two
  switches and its hooks in the lock and the sweep are that plan's build.
- **A second offer of set-aside history,** to an account that exists or after a no: section 13. One question at the one
  moment the admin is naming the person is what HD19 asked.

**For the owner, raised by this fold.**
- HD18's narrowing, above.
- HD19 offers the newest folder when two were kept under one name, and dates it by its newest file. An account removed
  while an older release ran after a rollback is set aside and would be offered too (section 10, rollback).
- `auster account remove` puts nothing in `history/restored/`: a removal is meant (section 6).

### Seventh pass (2026-12-20): the fitted re-check of the sixth fold

One agent read the fold (`52572ac..b1c1dd3`) against the code and against the plan itself. Every new code claim it
opened was true. Its verdict, build-ready-with-fixes, with one blocker; all of it folded here, by Opus 5.5:
- **The Mac's `from` had no test** (blocker, checked inline: no row of section 8 named it). A household device moved to
  Sam at the Mac keeps a record that says household; a door that read `from` from the record would let it keep, and
  Sam's conversations would go to Alex with every test green. T194 now holds `POST /pair`'s `from` and `to` for each
  way, the moved device among them, with the mutants "a moved device's `from` read from its record" and "`from` taken
  from `was`"; T176's file holds that the page keeps only on `household` to `person`.
- **Steps that ran a clause before what it tests:** T200's on `auster status`, and the restored half of "The Mac went
  back", join at step 7; T198's on a moved device at step 4; `auster history off` and `on` are named in step 3c.
- **A clause with no mutant:** the write's second look for its device gains "the device not looked for again before
  the rename". The paths answering while the engine is away gain a clause in T192, and the stub a switch for `/health`.
- **Words:** `auster status` no longer says `auster account add` offers back a name an account already has (counted,
  not named, as T196 holds); after a no, Terminal names `history/restored/<old id>`, not the folder that holds
  everyone's; the offer with no file in `c/` leaves the date out; `name` is written again on the yes.
- **Smaller:** the one "never" the rewording dropped from a cross-account rule is back (section 5, "Notes of another
  account"); `TestWays.swift`'s cites; section 5b names `au_cmd_pair`'s other refusals, so the yes lands after them;
  `au_newer_records` gains `history/page`, `seen/`, the marks and `history/restored/*/name`; criterion 2 and the
  rollback (an interrupted `auster account remove`) say so.
- **Left as it is:** HD18's text says the conversations "will then be kept on the Mac"; they are, once the device is
  confirmed, which follows at the Mac. It warns a moment early, never late.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-11 | 1, full review | Design and facts; safety, privacy and ease; the tests; a builder's simulation | Four agents; blockers checked inline | Fable (three lenses), Opus (the builder's simulation) | `cfeeade` | The lenses': needs-rework twice, build-ready-with-fixes twice. Folded the same day; the fold is not yet checked |
| 2026-12-11 | 2, the fold, the measurement table and the Mac app's decisions; then the measurements' answers folded | One: the fold both ways, code claims, section 3 and section 12, `mac-app.md` | One agent, read-only; the page's claims checked in `b12359`'s own files; then the fold, with a two-sided grep and `tests/run.sh 148` | Fable | `7e2ff49` (no key path of code moved since `cfeeade`) | Before the measurements: build-ready-with-fixes for measuring, needs-rework for the build. This fold is not yet checked; HD15 and HD16 were then open |
| 2026-12-11 | 3, a fold only: HD15 and HD16 decided, HM6's answer | None: no lens; the fold's own two-sided grep and `tests/run.sh 148` | One agent | Fable | `4254a02` (no key path of code moved since `cfeeade`) | Not checked. One fresh check of the whole plan comes next, before the build |
| 2026-12-11 | 4, the whole plan, then its fold | Design and facts; safety, privacy and ease; a simulated build with the test plan's audit | Three agents, read-only, the builder's running `tests/run.sh`, `go test` and `tests/run.sh --mutants 176`; three of the five blockers checked inline against `common/driver.sh` and the plan; then the fold, by one agent, with a two-sided grep and `tests/run.sh 148` | Fable (two lenses), Opus (the build); the fold by Fable | `70f993b` (no key path of code moved since `cfeeade`) | Each lens: build-ready-with-fixes, five blockers between them. Folded the same day. **Triple-checked 2026-12-11 — build-ready-with-fixes, one fitted re-check of this fold to come.** HD17 is open |
| 2026-12-11 | 5, the fitted re-check of the fourth fold, then its own fold | One: every accepted finding landed, new contradictions, the declines, the `blocked` claim, the fixture's licence, HD17 both ways | One agent, read-only for the check, against `common/driver.sh`, `common/auster`, `door/records.go`, `door/routes.go` and `tests/`; then the fold, with a two-sided grep and `tests/run.sh 148` | Fable | `0610e80` (no key path of code moved since `cfeeade`) | build-ready-with-fixes, one blocker; corrections folded. **Triple-checked 2026-12-11 — build-ready-with-fixes (pass 5), corrections folded; HD17 then open (decided since: the yes is kept)** |
| 2026-12-20 | 6, full | Design against code; safety, privacy and ease; llama.cpp platform facts; a builder's simulation of steps 3 and 4 | Three agents, read-only; the builder in a worktree, with its tests and mutants run; then the fold, by one agent, each claim opened at `52572ac`, with a two-sided grep and `tests/run.sh 148` | Fable 5.2 (three lenses), Opus 5.5 (the builder); the fold by Fable 5.2 | `9098240`; folded at `52572ac` | The lenses': build-ready-with-fixes; the builder's one blocker taken as a should-fix (section 5 named the shape in prose). Folded the same day |
| 2026-12-20 | 7, the fitted re-check of the sixth fold, then its own fold | One: every new code claim opened, the fold against itself across sections 5 to 13, the words, safety, "never", the gate, "Does it ship?" | One agent, read-only; the blocker checked inline; then the fold, with a two-sided grep and `tests/run.sh 148` | Fable 5.2; its corrections folded by Opus 5.5 | `b1c1dd3` | build-ready-with-fixes, one blocker; corrections folded. **Triple-checked 2026-12-20 — build-ready-with-fixes (pass 7), corrections folded** |
| 2026-12-23 | 8, section 10a before its build | One: F1 and F2 against the code, the words, the order of the clearing against the Mac's answers | One agent, read-only; its findings checked inline (the `already` branch's `dropCode`, read in `door/routes.go`); then the fold; a builder (Opus) found the same order defect on its own | Fable 5.2; the fold by Opus 5.5 | `fd345fb` | build-ready-with-fixes, five should-fix; folded, then built |
| 2026-12-23 | 9, the fitted re-check of section 10a against the build | One: every behaviour, quoted word and cite in 10a against `door/pair.js`, `door/routes.go` and `door/history.js`; the tests table against T170, T176 and `phone/test`; 10a against section 5, `docs/api.md` section 4 and AS15 | One agent, read-only; then the fold, with T176 run, one case and one mutant added (T176aj), and the device-marked mutants run on both devices | Fable 5.2; the fold by Opus 5.5 | `84842d9` with the build uncommitted | build-ready-with-fixes, no blocker, five should-fix; corrections folded. **Triple-checked 2026-12-23 — build-ready-with-fixes (pass 9), corrections folded** |
| 2026-12-29 | 10, section 10a's "F1's cause", beside its build | One: the mechanism against WebKit's and llama.cpp's sources, every page the app and Safari can show between the chat and the pairing page, what the two headers could break, the words, the tests table, the ways not taken | One agent, read-only; two of its claims checked inline (llama.cpp's `master` sends `credentialless`; "Scan again" is the app's button, so the stall was in the app); then the fold, with the suite, the mutants and `phone/test hfrozen` run on it | Fable 5.2; the fold and the build by Opus 5.6 | `07da3aa` with the build uncommitted | build-ready-with-fixes, no blocker, three should-fix (the words, which in a browser led back to the stall; the tests table; what decides it); folded |
| 2026-12-30 | 11, section 10b before its build | One: any load that could lose words, a picture or an answer; the stop after ten and the rounds after it; who reads the changed order; the line's life; the two-second asking on the Mac's side; whether each mutant would go red | One agent, read-only; its findings checked inline (the composer's form, the file input and the store's index in the page's own bundle; the lock in `door/history.go`, `get`); then the fold, by Opus 5.6 | Fable 5.2 | `4b409a8` (branch `page-text-size`) | build-ready-with-fixes, no blocker, six should-fix, all folded: a load under a photo being chosen by taps alone, so only on the first pull and not once the message's box was touched; the second look put next to the load; the asking bounded; written conversations counted, not fetched ones; how the test holds a document; three mutants that could stay green. Its minor ones folded too, but one older fault, named in 10b and left |

Key paths: `door/` (`routes.go`, `records.go`, `engine.go`, `main.go`, `pair.js` and its clearing, `reuse.go`, `follow.go`, `door_test.go`), `common/auster`
(`au_cmd_pair`, `au_qr_leave`, `au_cmd_account_remove`, `au_cmd_device_revoke`, `au_device_forget`, `au_root_check`,
`au_own_tree`, `au_mkdir`, `au_cmd_open`, `au_cmd_account_add`, `au_label_ok`, `au_newer_records`, `au_left`,
`au_ask`, `au_yes`), `common/driver.sh` (`AU_DOOR_DIRS`, `au_door_whole`, `au_door_prepare` and the name it mints, `au_update_programs`, the update's test in isolation, the Time Machine step), `tools/build-frontdoor`,
`tools/mint-id`, `tools/release-gate`, `tools/check-registry`, `common/registry-lib.js`, `registry.tsv`, `tests/run.sh`,
`tests/t00-fixtures.sh`, `tests/door-helpers.sh`, `tests/door-js.js`, `tests/stub-engine.pl`,
`tests/t82-key-revoke.sh`, `tests/t178-pair.sh`,
`phone/test`, `phone/Info.plist`, `phone/Auster/` (`TestWays.swift`, `Chat.swift` and its `forget`, `Model.swift`, `App.swift`), `scripts/phase-4/codes.sh`,
`docs/api.md`, `docs/conventions.md`, `docs/release.md`, `docs/plans/site.md` (section 9), `site/pages/remove.html`, `docs/history.md`, `scripts/history/`, `docs/plans/mac-app.md` (sections 5 and 6, MW14, MW15), `docs/plans/own-address.md`, `docs/plans/app-store.md` (AS15), `docs/plans/photos.md` (section 7), `docs/plans/give-way.md` (section 6), `docs/plans/more-macs.md` (section 7), `docs/plans/summaries.md` (section 19),
and the engine's page at each build a recipe pins.
