# History: what the page does, measured before the build

Findings for `docs/plans/history.md`, section 3, which are measured before the build's first commit (HM1 to HM5), and
the answers they give to section 12; and HM6, the measurement its decision HD16 waits on. Measured 2026-12-11, by
tool, on the development Mac, against build `b12359`'s own page. The scripts are in `scripts/history/`. The runs'
folders are in `~/Library/Developer/Auster/phase-1/runs/`, named `hm*`, outside the repo. Nothing of the installed
Auster was touched: not its engine, its front door, its data root or its apps.

| | Status |
|---|---|
| HM1 | **Measured** in macOS's WebKit and the simulator's. Watching IndexedDB's own calls gave exactly the difference in every action, in both. The page does not save an answer while it is written |
| HM2 | **Measured** in the three places asked for. The phone app's web view has no service worker at all. Safari and the Mac's web view run the new page at the second cold opening. None loads it when only brought back to the front |
| HM3 | **Measured** in macOS's WebKit and the simulator's. B stands, with one rule for the conversation that is open |
| HM4 | **Measured** in macOS's WebKit and the simulator's, and on the owner's iPhone over the home Wi-Fi (2026-12-21, in Safari): every case fits, a 27 MB save takes about a second there with no block over 46 ms, and whole documents stay |
| HM5 | **Measured.** The stub serves the real page and a tool drives it; the rows match once the stub's stream carries what `b12359`'s does. At step 5 (2026-12-21), a real model's rows through the front door were the stub's, field by field, with reasoning and without; the shared fixture lacked the system prompt's row and had the engine's `timings`, and was changed |
| HM6 | **Measured** in the simulator's Safari and macOS's WebKit, and the phone app checked. Of four workers tried, one passes: B, which deletes the page's copies and never installs. Of the other three, one loses typed text, one shows the prompt, and one stays "installing" for good |

## Section 12's rows, answered

| Row | Answer | So |
|---|---|---|
| HM1: watching IndexedDB's calls gives exactly the difference, in both WebKits | **Yes.** 26 actions, an 80-message conversation imported and deleted, and the start from the old database, in both, none missed and none extra (HM1 below) | The script as section 5 has it, with the four points under "What the watcher must do" |
| HM1: the page saves an answer as it is written, often enough to tell | **No.** The answer's row is written when it is added and once more at the end: 19.6 s apart for a 20-second answer, in both | The script watches the page's chat request instead, to know when an answer ends |
| HM2: a device with the old worker runs the new page within two openings, of either kind | **Yes for cold openings: two in Safari and the Mac's web view.** The phone app's web view has no worker, and runs the new page at its first cold launch. **Bringing back to the front with the page still alive never loads it, in any of the three** | `sw.js` with its one value changed. For the front: where a worker is, the page shows its own "Update available" prompt within a minute, and a tap on Reload loses what was being typed. In the phone app nothing does, until iOS ends its web process or it is launched again. **HD16 has since replaced this outcome:** the front door answers `sw.js` with a worker of its own (HM6, below) |
| HM1: the watcher can see the page's start finish, by a named signal | **Yes:** localStorage `LlamaUi.migration-state` (HM1 below, "The start's signal") | The script waits for that signal, and is `unfit` (`start`) when it has another form |
| HM2: the worker keeps no copy of the script or of a history answer | **Yes**, by reading and by one request | As written |
| HM3: rows the script wrote show whole, the unreloaded edit is safe, and the page starts clean on a new device | **Yes**, with one rule: the page's delete of a message also deletes what a pull wrote under it unseen | B stands. The rule: a pull does not write into the conversation the page has open (its id is in `location.hash`) until the page has left it or been loaded again |
| HM3: the page works whole with `connect-src 'self'` | **Yes** for every feature tried; MCP servers on another origin were not tried | The policy as written. What it costs is under HM3 |
| HM3: the list shows within about two seconds of opening, the second load counted | **Yes:** two loads took 0.31 s on the Mac and 0.41 s in the simulator (the simulator's pass is provisional) | As written |
| HM4: a 10 MB photo's conversation fits, is sent without blocking the page for more than about a tenth of a second, and three photos with ten messages after them do not make every save slow | **Fits and does not block, in both WebKits, and on the owner's iPhone over the home Wi-Fi** (2026-12-21). The longest block was 55 ms on the Mac and 46 ms on the iPhone; each save of a two-photo conversation is 27 MB again, and took 0.8 to 1.2 s over Wi-Fi | Whole documents, as written. A limit of 32 MiB takes two such photos and refuses three |
| HM5: the stub engine can serve the real page, a tool can drive it, and its rows match a real model's | **Yes, yes and yes** (step 5, 2026-12-21): Magistral Small's rows through the front door were the stub's field by field, types and order included, with the household's UI config and an answer without reasoning, and without the system prompt and an answer with it. Rows match `b12359`'s fields when the stub's stream carries `id`, `model`, `timings` and `reasoning_content` | The first column: the real-page tests run at every `phone/test`, with a stub that sends those fields (`rows`, `two`), and the page's rows are held to the shared fixture, which was changed to them (HM5 below) |
| HM6 (HD16): a worker of Auster's own takes the page's worker and its copies away without showing the prompt or loading the page again | **Yes, with B,** in Safari and the Mac's web view: no prompt in two of the page's checks, no reload, the typed text kept, and `/` from the Mac at every load after. A reloads the open page at the page's first check; C shows the prompt | The door answers `sw.js` with B's text (HM6 below), for every page, and it need never change. What is left on a device: WebKit keeps `b12359`'s registration, with no copies, until the page is once loaded again in place. Until then every request still goes to the Mac, and away from home Safari names a fetch error instead of its usual message |

## How it was measured

- **The page.** `unpack-page.py` takes the page's 70 files out of the engine's library as the engine keeps them,
  gzipped, each with its ETag (the sha256 of the gzipped bytes). It checks them against the sizes known: `/` is
  12,659 bytes unpacked (sha256 `48ac08bf…`) with ETag `47550b54…`, `sw.js` 6,829 bytes (`5396541b…`) with ETag
  `93d4e488…`, and the bundle, `_app/immutable/bundle.DG7eroDT.js`, 9,810,310 bytes. (Until 2026-12-21 this line gave the
  sha256 of the unpacked bytes as the ETags; `phone/page.pl` measured both.)
- **The engine.** `stub-page.pl` is a throwaway copy of `tests/stub-engine.pl` that also serves those files. Each
  measurement sets what it needs in the stub's folder: a Content-Security-Policy on `/`, a line put after `<head>` in
  `/`, a changed `sw.js`, or the throwaway scripts under `/_app/hm/` (HM5 below).
- **The route.** HM1, HM2, HM3 and HM5 go through the committed front door's HTTPS listener, as `phone/test --page`
  does: `common/frontdoor` with a test data root of its own, its own test authority, a real pairing by code, and a
  CONNECT proxy (`phone/net.pl`) that leads the test name to 127.0.0.1. The web view takes only the door's certificate.
  HM4, and HM2's check of what the worker keeps, go to the stub directly on 127.0.0.1, because the door forwards no
  large request but a chat one, and nothing under `/auster/v1/history`.
- **The web view.** `harness/` is a small app around one WKWebView, built twice: HMMac on macOS (an accessory app;
  each run has a data store of its own) and HMPhone in the simulator, on an iPhone 17 and an iPad Pro 13-inch made for
  these measurements and deleted after. Its web view is configured as the phone app's (`phone/Auster/Chat.swift`): a
  store by identifier and no app-bound domains. Like the phone app, it loads the page again when its web process
  ends. A driver (`hmlib.py`, `hmsim.py`) sends it the page's own clicks and typing (`drive.js`) through files. The
  Mac's Safari was not used. HM2 uses the simulator's own Safari.
- **To run it again:** `unpack-page.py`, then `hmlib.py build` and `hmsim.py build`. Each driver's first lines give
  its command.
- **The watcher.** `watch.js` runs in the page's own world, loaded by a `<script src>` straight after `<head>` from
  the page's origin, as a history script would be. It reports to the harness:
  - each committed transaction's calls on `IDBObjectStore` and `IDBCursor`;
  - opens, upgrades and `deleteDatabase`;
  - what arrives on Dexie's `BroadcastChannel` and as the window's event of the same name;
  - a short sum of every row, at each round;
  - the page's migration marker in localStorage;
  - any policy violation;
  - the moment the list's first row appears.

## HM1: whether watching sees exactly what the page does (2026-12-11)

**Answers** section 3's HM1, as corrected before the run:
- The `BroadcastChannel` way passes if its key sets, resolved by one read after the commit, cover the difference with
  nothing lost. The window event `x-storagemutated-1` is measured beside it.
- A key-range delete is turned into ids with `getAllKeys(range)` in the same transaction. The cursor case is kept as
  a guard.
- The signal that the page's start has finished is named.
- "Often enough" means a write of the answer's row at least every 3 seconds while it streams.
- The video case is capped at a fixed number of tries. If it does not reproduce, `clear` and `deleteDatabase` stand
  in for it.

**How.** `hm1.py` reads the three tables before and after each action and reduces each way's report to (table, id,
write or delete). It compares that with the difference: missed, extra, a delete of a row still there, or a write of a
row that is gone all fail. The actions marked *guard* are not the page's own: they are the driver's calls on the
store, from the page's world, to test the watcher's mechanics. Runs: `hm1-mac`, `hm1-ipad`, and `hm1-big-mac` and
`hm1-big-ipad` for the 80 messages.

| Action | Difference (rows) | IndexedDB's calls | Channel and event | Sums |
|---|---|---|---|---|
| The page's first start | none | pass | pass | pass |
| A new conversation; a second | 4 written; 4 | pass | pass | pass |
| Opening a conversation | none | pass | pass | pass |
| An answer as it is written (40 chunks, 20 s) | 4 written | pass | pass | pass |
| An edit; a new try | 4 written; 3 | pass | pass | pass |
| A rename; a pin; a new group; into a group | 1 written each | pass | pass | pass |
| An import (one conversation of 4 messages) | 5 written | pass | pass | pass |
| One conversation deleted | 4 deleted | pass | pass | pass |
| An aborted transaction (guard) | none | pass | pass | pass |
| A cursor's update and deletes (guard) | 1 written, 3 deleted | pass | **missed all 4** | pass |
| A delete by key range (guard) | 3 deleted | pass | **missed all 3** | pass |
| The page loaded again (twice) | none | pass | pass | pass |
| A 6 MB and a 12 MB video attached and sent | 4 written each | pass | pass | pass |
| All deleted, by the page's "Delete all conversations" | 16 deleted | pass | pass | pass |
| `clear` of the three tables (guard) | 5 deleted | pass | **missed all 5** | pass |
| `deleteDatabase` with the page open (guard) | 4 deleted | pass | **missed all 4** | pass |
| A new conversation after each of the last three | 4 written each | pass | pass | pass |
| An import of 80 messages; its delete | 81 written; 81 deleted | pass | pass | pass |
| The start from the old database (below); a start after it | 4 written; none | pass | pass | pass |

**Both WebKits gave the same table,** row for row. The iPhone's narrow layout puts the page's menus where the driver
does not look, so on the iPhone (`hm1-iphone`) rename, pin, the groups, the import and the deletes did not run. The
iPad ran all of it. Every action that did run on the iPhone passed as on the iPad.

**What the watcher must do,** each needed for a pass above:
- Report a transaction's calls when it completes, and nothing when it aborts.
- Turn a key-range `delete` and a `clear` into ids with `getAllKeys` in the same transaction.
- Patch `IDBFactory.deleteDatabase`, since deleting the database is not a call on any store.
- Patch `IDBCursor`'s `update` and `delete`.

**The page's own code never reached the guards' paths.** Its deletes go through Dexie's
`where("convId").equals(id).delete()`, which Dexie carries out as a `delete` call for each key: 4, 16 and 81 of them
above. The bundle has no `clear()` on a table and no `Dexie.delete()`; its only `deleteDatabase` is inside Dexie
itself. So the channel's way passed every action the page did, and it would fail only on code that writes past Dexie.
Dexie listed every key on the channel, each as a single key and never as a range. That held for the import's 80
single writes and for the page's delete of the same 80 messages at once. A limit of 50 values, below which alone Dexie
lists keys, was expected before the run; it did not show in any write the page made here. The window event carried
exactly what the channel did, each time.

**Sums** passed everything too, at the cost of reading every row at each round (every 500 ms here).

**The start's signal.** The page keeps its migrations' state in localStorage, `LlamaUi.migration-state`:
`{version, completed, failed, lastRun}`. It writes this after each of the twelve. The start has finished when all
twelve ids are in `completed` or `failed`.
- On a first start on the Mac, the database was made at version 20 at 216 ms after the page's time origin, and the
  marker was complete at 219 ms. In the simulator the marker was complete at 287 ms.
- On later starts it was complete at 13 to 16 ms (Mac) and 25 to 42 ms (simulator).

**An answer as it is written.** The stub streamed 40 chunks half a second apart.
- The answer's row was written twice: by `add` when the answer began, and by `put` with its content when it
  ended. 19.57 s apart on the Mac and 19.53 s in the simulator, with nothing between.
- Read in the page's code: a stream that carries an `id` and a model's name makes one more write of each, at its
  start (`completionId`, `model`), and then none until the end.
- So no write comes every 3 seconds.

**The video case (issue 27627) did not reproduce,** in one try of each size, in both WebKits.
- The store was not emptied.
- The 6 MB video went to the stub and was answered.
- The 12 MB one is over 16 MiB once in base64, and the front door refused its chat request: the page showed "Server
  error (413)". The question's row, with the video in it, was kept.
- `clear` and `deleteDatabase` stand in, as rows above. With the page open, `deleteDatabase` went through. The page
  made `LlamaUi` again at its next send.

**The start from the old database.** The old database, `LlamacppWebui` at version 10, was given a conversation with
a message in the old form (reasoning between `<<<reasoning_content_start>>>` markers). `LlamaUi` was deleted. The page
then started:
- It made `LlamaUi` at version 20 and copied the conversation and its three messages.
- It rewrote the old message, with its reasoning moved to `reasoningContent`.
- It left `LlamacppWebui` in place.
- All four ways passed, in both WebKits.

## HM2: a device that already holds the page's worker (2026-12-11)

**Answers** section 3's HM2, as corrected before the run:
- Step 0 is whether the phone app's web view has a worker at all.
- The change is `/` with the script's line, together with `sw.js` with its one revision beside `./` replaced.
  It is measured from a device holding `b12359`'s unchanged worker.
- The page's own "new version" prompt is recorded: its words, and what a tap does while text is being typed.
- A pass is at most two cold launches. Bringing to the front is reported separately: (a) with the page's web process
  alive, and (b) after it was ended.
- The count with the page changed back is dropped.
- Whether the worker keeps the history paths is answered by reading, with one confirming request.
- Three places: the app's web view in the simulator, the simulator's Safari, and a macOS WKWebView with a persistent
  store.

**How** (`hm2.py`):
- The device first runs the unchanged page twice, so its worker holds it. Then the change is served.
- Openings of one kind are counted until the device runs the new page, at most four.
- **Cold:** the app ended, then started; in Safari, Safari ended, then the address opened.
- **Front:** another app brought forward, then this one again; on the Mac, the window taken away and put back.
- **Front after its web process was ended:** the same, with the web view's process killed while it was behind. The
  harness then loads the page again, as the phone app does (`Chat.swift`, `webViewWebContentProcessDidTerminate`).
- In Safari, the openings are counted from the stub's log of requests for `/`, `sw.js` and the script.

| Place | Worker | Cold | Front, page alive | Front, after its process ended |
|---|---|---|---|---|
| The app's web view, simulator (`hm2-app`, `hm2-app-killed`) | **None:** `'serviceWorker' in navigator` is false | **1** | never in four | **1** |
| Safari, simulator (`hm2-safari`) | Yes: at the first opening it showed the old page | **2** | never in four | not measured |
| macOS WKWebView, a store of its own (`hm2-mac`, `hm2-mac-killed`) | Yes, controlling the page | **2** | never in four; the page's prompt after about a minute | **2** |

**The phone app holds no worker,** so it never keeps a copy of `/` either.
- Every load of the page asks the Mac. A device paired through the app runs a new page at its next cold launch, or
  when iOS has ended its web process.
- Brought back to the front while its page is alive, it goes on running the page it has. There is no worker to
  notice a change, and so no prompt.
- A device in Safari, or a web view elsewhere with a worker, keeps `b12359`'s worker and its copy until the second
  cold opening.
- The phone app's `load()` asks with `.reloadIgnoringLocalCacheData`, and the harness does the same after its process
  ends. A first try that used `reload()` instead showed the old page from WebKit's cache, without asking the Mac.

**Why two,** as the counts and the worker's code agree:
- The worker serves `/` from its own copy, which is never fresher than the worker.
- At the first opening, the browser checks `sw.js`, finds it changed, and installs the new worker beside the old one.
  That worker waits, because it calls `skipWaiting` only when the page asks (on its prompt's Reload) and it has no
  `clientsClaim`.
- On the Mac, the page saw the waiting worker at once and showed its prompt.
- Once the app or the browser has ended, nothing uses the old worker. So at the second opening the new one is in
  charge, and serves the new `/`.

**Bringing back to the front with the page alive** loads nothing. The page checks `sw.js` once a minute by itself
(`CHECK_INTERVAL_MS`, 60,000). On the Mac, about a minute after its load, its prompt appeared:
- **"Update available"**, then "A new version is available. Reload to update.", and a **Reload** button.
- With text typed into the message box, a tap on Reload loaded the new page at once, and the typed text was gone.
- In Safari the prompt was not looked for: no tool here reads Safari's page. Nothing was asked of the Mac in Safari's
  four openings from the front. They came about 11 s apart, by the driver's pauses, and the last ended about a
  minute after the page's load, so whether its one-minute check fell due while Safari was in front is not settled.

**What the worker keeps.** Read in `sw.js`:
- The precache list has 67 entries, none under `/auster/`.
- Its two runtime routes are `/^\/v1\/.*/` and `/^\/(health|props|models|tools|slots|cors-proxy).*/`, each
  `NetworkFirst` into a cache `api-cache`. But this Workbox tests a route's pattern against the whole URL
  (`t.exec(e.href)` in `workbox-b3c04f83.js`), and both patterns begin with `^\/`, so they match nothing.

The confirming request (`hm2-keeps`, macOS's WebKit, stub direct) agreed. With the page under its worker, it fetched
`/auster/v1/history.js`, `/auster/v1/history/abc`, `/v1/models` and `/props`, and sent a chat. Afterwards the
worker's only cache was its precache, 67 entries, none under `/auster/` and none of the others. The front door serves
neither history path today, so this one request was made with no door in front.

## HM3: rows written by the script, then the page loaded again (2026-12-11)

**Answers** section 3's HM3, with macOS's WebKit added. A pass in the simulator on the two-second figure is
provisional, and a fail would be decisive.

**How** (`hm3.py`, runs `hm3-mac` and `hm3-ipad`). The whole run has `Content-Security-Policy: connect-src 'self'` on
`/`.
- **Device A** makes five conversations with the page's buttons: a plain one; one with a picture; one with two
  branches, whose `currNode` is moved in the rows given to B to the older branch, off the page's default; one in a
  group; a pinned one.
- **Device B** is a new store. A probe runs before the page, as a history script would. Then A's rows (5
  conversations, 1 group, 17 messages) are written into B's store in one transaction, as a pull would write them.

| | macOS's WebKit | The simulator's (iPad) |
|---|---|---|
| Databases before the page, on a new device | none | none |
| Written rows shown before a load | none | none |
| After a load | all five, pinned and grouped where they belong | the same |
| Each kind opened whole | yes; the picture shown; the branched one on its older branch ("1/2") | the same |
| Each took a new message, its parent the conversation's `currNode`, the tree whole | yes, all five | yes, all five |
| A pull into the open conversation, then the page's new message | whole: the page's message is a second branch ("2/2") | the same |
| A pull into the open conversation, then the page's edit | whole, "2/2" | the same |
| A pull into the open conversation, then the page's delete of its last message | **the pulled question and answer deleted with it**; `currNode` left on a deleted row | the same |
| From opening to the list's first row, first and second load | 172 ms, 140 ms | 206 ms, 203 ms |
| Policy violations: A's five, B's run, nine features | none | none |

**The delete is the one unsafe case.** The page deletes a message with `deleteMessageCascading`. It reads the
message's descendants from the store, not from what it shows. So a pull written under that message goes with it,
unseen by the person deleting. The `currNode` the pull wrote is left on a deleted row; after a load the page showed
its newest remaining message, and the tree was otherwise whole. A rule of the script's prevents it: no pull is
written into the conversation the page has open until the page has left it or been loaded again. The script knows
which one is open: `location.hash` is `#/chat/<id>`. A new message and an edit, by contrast, kept both branches: the
parent's `children` named the pulled question and the page's new one.

**A new device.**
- Before the page, `indexedDB.databases()` listed nothing. The page's start made `LlamaUi` at version 20.
- The counter-case was a script that carelessly opens `LlamaUi` with no version before the page. That made a version
  1 database with no tables. The page then upgraded it from 1 to 20 and worked. So in this build even that mistake is
  mended. But the script should still check `indexedDB.databases()`, or wait for the start's signal (HM1), before it
  opens.

**The policy.** The nine features tried under it once each were:
- search;
- the models list;
- the MCP servers dialog;
- the settings' export;
- a conversation's export;
- fork;
- copy;
- a new try;
- a text file attached.

None was refused. A control showed that the policy was in force and that its refusals are heard (`hm3-control-mac`,
`hm3-control-ipad`). The page's world fetched the stub's own listener, another origin. With the policy, a
`connect-src` violation was reported, naming that URL. Without it, none was.
- **Not tried:** an MCP server on another origin, for want of one. The page reaches such a server directly, which this
  policy refuses. Or it goes through the engine's same-origin `/cors-proxy`, when that server's proxy setting is on;
  the front door forwards no `/cors-proxy` (`door/routes.go`). So with the policy, MCP servers on other origins do
  not work through the front door. They do not work through it today either.

## HM4: size and time (2026-12-11)

**Answers** section 3's HM4, as corrected before the run:
- The cases are two branches, each with a photo of about 10 MB (each request under 16 MiB, the document about
  27 MB), then ten short messages on one branch; and three branches, about 40 MB, which the limit must refuse.
- First: whether the engine's UI settings set `maxImageMPixels`.
- "Fits" means the page's web process builds the document and sends it without being ended, and the page still
  answers a tap. In the simulator a fail is decisive and a pass provisional.

**How** (`hm4.py`, runs `hm4-mac` and `hm4-iphone`, stub direct on 127.0.0.1).
- The photo is a 2000 by 1440 PNG of random pixels, 10.08 MB, attached with the page's own file input and sent.
- The second and third branches are written beside the first in the same form, each with a new photo.
- After each step, the document is made as a history script would make it: the conversation's rows read in one
  transaction, one `JSON.stringify` of `{rev, conv, messages}`, and one PUT to a throwaway path.
- A timer every 4 ms gives the main thread's longest block.
- A tap on Search follows each save; its dialog is looked for every 100 ms.

**Whether the photo is made smaller first:** no.
- `common/auster-engine` writes the engine's UI settings with `systemMessage` and `customJson` only; the store's
  `ui-config.json` holds `systemMessage` only. Neither sets `maxImageMPixels`, and the page's own setting was unset.
- The photo's row held it whole: 10.08 MB became 13.4 MB of base64. A chat request with it was 13.4 MB, under the
  door's 16 MiB.

| | Document | Read | JSON | Sent (loopback) | Longest block | Tap answered |
|---|---|---|---|---|---|---|
| One photo, Mac / simulator | 13.4 MB | 17 / 16 ms | 4 / 5 ms | 37 / 41 ms | 21 / 28 ms | at the first look |
| Two branches with a photo each | 26.9 MB | 32 / 27 ms | 7 / 5 ms | 64 / 60 ms | 33 / 32 ms | at the first look |
| Each of the ten messages after them | 26.9 MB | 27–39 / 15–33 ms | 6–9 / 2–13 ms | 62–77 / 47–63 ms | 33–45 / 27–45 ms | at the first look |
| Three branches | 40.3 MB | 38 / 42 ms | 12 / 11 ms | 105 / 80 ms | 55 / 45 ms | at the first look |

- **The page's web process was never ended,** in either WebKit, and every document arrived at its full size.
- **Each of the ten saves sent the whole 26.9 MB again,** for a message of a few words. On the loopback address that
  took well under a tenth of a second, which says nothing about Wi-Fi. At 5 to 20 MB a second, it would be 1.3 to
  5.4 s per save, and the iPhone's times are what decide whether every save is slow.
- **The limit.** A limit of 32 MiB (33.6 MB) takes the two-photo conversation and refuses the three-photo one, so it
  can be reached. Through the chat, each request carries only the shown branch: 13.4 MB here, with one photo.

**On the owner's iPhone (2026-12-21, `hm4-phone.py`, run `hm4-phone-20261221-100132`).** What the simulator could not
say is the phone's own: its processor, its memory and the home Wi-Fi. They are the same for any page in iOS's WebKit,
so this was a page of its own in Safari, not the app: the same three documents and ten saves as above, made from rows
in a database of the page's shape, each sent over plain HTTP on the home network to a program on the Mac that counted
the bytes and kept none. One address and one tap; tried first in the simulator's Safari.

| | Document | Read | JSON | Sent (Wi-Fi) | Longest block | Next frame |
|---|---|---|---|---|---|---|
| One photo | 13.4 MB | 34 ms | 6 ms | 0.52 s | 29 ms | 1 ms |
| Two branches with a photo each | 26.9 MB | 39 ms | 5 ms | 1.10 s | 29 ms | 0 ms |
| Each of the ten messages after them | 26.9 MB | 54–64 ms | 7–10 ms | 0.78–1.16 s | 36–42 ms | 0–2 ms |
| Three branches | 40.3 MB | 75 ms | 9 ms | 1.34 s | 46 ms | 0 ms |

- **The page's process was never ended,** and every document arrived at its full size. WebKit gives a page no measure
  of its memory; a process ended for it would have been reported where it stopped, and none was.
- **The home Wi-Fi carried 23 to 34 MB a second,** so a save of the two-photo conversation takes about a second, in the
  background, and the page answers the next frame at once.
- **So whole documents stay** (the plan's section 12): rows need not travel apart.

## HM5: whether `phone/test` can drive the real page with no model (2026-12-11)

**Answers** section 3's HM5, as corrected before the run:
- The stub streams only `delta.content`. So the question is which fields its stream must gain, and then whether the
  rows match.
- Serving must cover `/_app/immutable/*`, `sw.js`, `workbox-b3c04f83.js` and `manifest.webmanifest`.

**Serving.** `scripts/history/stub-page.pl` is a copy of `tests/stub-engine.pl`, which is unchanged.
`diff tests/stub-engine.pl scripts/history/stub-page.pl` shows 95 lines of the copy in place of 13 of the original.
They divide as follows:
- **About 30 serve the page's folder:** every file named, `/` as `index.html`, 415 without gzip, the ETag and its 304,
  content types, and Cache-Control in the engine's two forms: `no-cache` for `/`, `sw.js`, the manifest,
  `version.json` and `build.json`, and `public, max-age=31536000, immutable` for the rest. Both values are in the
  engine's library; which file gets which is the copy's choice and was not checked against the engine. That covers
  the four named above.
- **About 15 give the stream the engine's fields.**
- **The rest serve only these measurements:** the policy, the injected line, the changed `sw.js`, the throwaway
  scripts, the history paths, and the video setting.

**Through the front door** (`hm5-mac`, `hm5-sim`):
- The page started: 0.66 s on the Mac and 2.71 s in the simulator, from the load to the message box.
- A tool typed into it, pressed its Send button, and read its list back ("Full stream", "Plain stream").
- Both chat requests reached the stub.

**The rows.** The tables and keys were the same either way, and so were the fields of the conversation, the question
and the root.
- **With the stub's chunks as they are** (`delta.content` only), the answer's row had no `completionId`,
  `reasoningContent` or `timings`, and its `model` was null.
- **With the chunks as `b12359` writes them,** the row gained `completionId` (from the chunks' `id`),
  `reasoningContent`, `timings`, and `model`. The fields are:
  - `id`, `object`, `created`, `model` and `system_fingerprint` on every chunk;
  - a first chunk with the role and `prompt_progress`;
  - `reasoning_content` before the content;
  - a last chunk with `finish_reason`, `usage` and `timings`.
- So the stream must gain `id`, `model` and `timings`, and `reasoning_content` to make a reasoning model's row.
- Those fields were taken from the strings in the engine's library (`chat.completion.chunk`, `completion_tokens`,
  `predicted_per_second`, `prompt_progress`, `reasoning_content`, `system_fingerprint`, `timings`), not from a real
  answer. **That was the comparison left open:** a real model's rows beside the stub's. No model small enough to run
  beside the household's engine was on this Mac, and none was downloaded. It was made at step 5 (below).

### The comparison with a real model (2026-12-21, step 5)

**How.** `phone/test --rows MODEL DIR`: the test app in the simulator, paired by code through a front door the run
built for itself, and `b12359`'s engine serving its own page and answering through that door. The model was Magistral
Small 2509 at Q4_K_M (14.3 GB, already on the Mac), on the CPU (`--device none -ngl 0`), with the recipe's template
and the household's UI config, its system prompt among it (`common/auster-engine`, step 8). One question was typed
into the page and sent by the test build's `ask` way: "Describe a plimble, a made-up flower, in three short points."
The page's rows were read whole by its `js` way (`phone/rows.js`). The stub's rows were made the same way with
`phone/test rows`, the same question and the same UI config, with no reasoning (`REASONING=0`) and with three chunks
of it.

**Numbers.** `memory_pressure` gave 85% free before the model was loaded, and 84% to 86% while it ran; the household's
engine was not running then. The engine's resident memory reached 27.2 GB. The answer was 41 tokens at 13.5 a
second, 3.0 s of writing, and whole on the page 8 s after Send; the run took 43 s. The engine was stopped by the run's
end, and no engine of the run was left.

**The rows,** field by field, types and order included:
- **The real model's and the stub's without reasoning were the same.** Three tables, `conversations`, `groups` and
  `messages`; five rows: the conversation, the root, the system prompt, the question and the answer, each with the same
  fields in the same order. Both also hold four fields with no value, which JSON.stringify leaves out of a document:
  `cwd`, `groupId` and `disabledToolCategories` on the conversation, and `isSynthetic` on the question.
- **The answer** has `completionId` (the stream's `id`), `model` (`Assistant` from the engine, the stub's own name
  from the stub) and `timings`. The model did not reason, since with a system prompt its template leaves out the
  instruction to, and the page then writes no `reasoningContent`, not even an empty one. With the stub's reasoning,
  `reasoningContent` comes between `completionId` and `timings`, where the fixture has it.
- **The stub needed no change.**
- **The shared fixture differed twice, and was changed** (`tests/fixtures/history/`; T192 to T199 pass with it):
  - **The system prompt's row.** Every household's engine has a system prompt in its UI config, and the page writes
    it into each new conversation as a row of its own, of type `system`, between the root and the question, with no
    `toolCalls`. The fixture was made from HM3's runs, which had no system prompt, and had no such row.
  - **`timings`.** Through the front door they are the writing speed alone, `predicted_ms`, `predicted_n`,
    `predicted_per_second` and `predicted_per_token_ms`, in that order: the door decodes each chunk and writes it
    again, and Go writes an object's keys sorted (`door/reuse.go`, `cleanValue`). The fixture had `prompt_n` and
    `prompt_ms`, which the door takes out, in the engine's order.

**A real model's row with reasoning,** asked without the household's system prompt (`PLAIN=1`), so that the model's own
template asks it to reason. It waited at first: the household's engine had come back, and `memory_pressure` gave 16% to
17% free, under the 20 GB the run waits for. Once it gave 87%, the run was made: 85% to 87% free while it ran, the
engine's resident memory again 27.2 GB. The model reasoned (799 characters) and answered (405), 299 tokens at 13.2 a
second, whole on the page 28 s after Send; the run took 60 s. Its rows and the stub's with three chunks of reasoning
were the same, field by field: four rows with no system prompt's row, and the answer's `reasoningContent` between
`completionId` and `timings`, where the fixture has it.

## HM6: taking the page's worker away (2026-12-11)

**Answers** the measurement HD16 called for (`docs/plans/history.md`, HD16, decided 2026-12-11, "Yes to both"): whether a worker of Auster's own, answered by the front door for `sw.js`, itself shows the page's prompt or
loads the page again. Either would lose text being typed.
- **The starting state:** a device holding `b12359`'s unmodified worker and its copies, with the page open, two
  conversations (one with a picture), and text typed in the message box but not sent.
- **Places:** the simulator's Safari (an iPad), and a macOS `WKWebView` with a store of its own. The phone app's web
  view, which has no worker (HM2), is only checked.
- **Workers tried,** each served as `sw.js` in place of the page's own:
  - **A:** `install` calls `skipWaiting`; `activate` deletes every cache and unregisters. No `clients.claim`.
  - **B:** `install` deletes every cache, unregisters, and then fails, so it never installs.
  - **C:** no handler but an empty `install`: no fetch handler, no caching, never taking control. It stays registered.
  - **Bw:** B with its unregister awaited. It was added to see whether that matters.

**How** (`hm6.py`, runs `hm6-safari-A`, `-B`, `-C` and `hm6-mac-A`, `-B`, `-C`; `hm6-app-B`; and the short runs
`hm6-safari-B-short`, `hm6-mac-B-short` and `hm6-mac-Bw-short`). No tool here reads Safari's page, so the page reports
on itself:
- `/` carries a probe's line, `<script src="/_app/hm/probe.js?g=1">`, from the very first load. So the worker's copy
  of `/` carries it too.
- Whenever `/` is meant to change, `g` changes. So the page's `g` tells which `/` it runs: the worker's copy (1) or the
  Mac's (2, then 3).
- Every 3 s the probe reports the page's state by a GET under `/_app/hm/`, which the front door forwards and the
  stub logs:
  - whether a worker controls it, and what `getRegistrations()` and `caches.keys()` list;
  - whether the prompt's words are on the page;
  - what is in the message box.
- The probe also runs what the driver puts in `/_app/hm/cmd.js`. That is how text is typed, a message sent and
  conversations opened, in Safari as in the harness.
- Safari is opened with `xcrun simctl openurl` and photographed with `xcrun simctl io screenshot`. WebKit's own
  record of registrations (`ServiceWorkerRegistrations*.sqlite3` and the scripts beside it) is read in the harness's
  store and in the simulator device's data.

The steps, for each worker, on an origin or a store of its own:
1. The starting state, as above.
2. The worker served, and `/` changed (g=2). Watched for 135 s, past two of the page's checks: the page asks for
   `sw.js` at about 25 s and 85 s.
3. The open page used: a message sent, the other conversation opened, the picture opened.
4. Three cold openings.
5. The page loaded again in place (`location.reload()`, its process kept), then a fourth cold opening.
6. An engine update: `/` changed again (g=3) with the page open, watched for 70 s, then a cold opening.
7. The front door stopped (the Mac out of reach), then a cold opening.

| | A | B | C |
|---|---|---|---|
| The page's prompt, in 135 s (Safari / the Mac) | not seen; see the next row | **none** / **none** | shown at 28.6 s / 28.2 s, and still at 135 s |
| The page loaded again by itself | **yes**, at the page's first check: 26.0 s / 25.5 s | **no** / **no** | no / no |
| The typed text at 135 s | **lost** / **lost** | **kept** / **kept** | kept, under the prompt |
| The page's copies after the check | deleted | deleted | kept: 67 entries, after every opening |
| Worker and registration after three cold openings | none | none listed, but WebKit keeps `b12359`'s record (below) | C, active, kept |
| `/` at each cold opening | from the Mac | from the Mac | from the Mac (C has no fetch handler) |
| The Mac out of reach | Safari's usual "couldn't connect to the server" | the same, once the record is gone; before that, a fetch error (below) | the same as A: C has no fetch handler, so its kept copies are never used |

**A loads the open page again.** At the page's first check, its worker took over the open page (`skipWaiting`).
The page then loaded itself again, from the Mac, and the typed text was gone. In the bundle, the page listens for that
takeover only once it has raised its own prompt (`onNeedRefresh`). So the prompt was raised too, for an instant that no
3-second report caught. After that, A leaves nothing: no registration, no copies, no record in WebKit's store, and no
worker at the next cold opening.

**C shows the prompt.** C waits behind the old worker as any new worker does, and the page shows "Update available"
for it; the screenshot shows the prompt beside the typed text. It also keeps the old copies, 67 entries, for good.

**B passes.** Its text, as the front door would answer `sw.js`:

```js
self.addEventListener("install", e => e.waitUntil((async () => {
  for (const k of await caches.keys()) await caches.delete(k);
  self.registration.unregister();
  throw new Error("no worker");
})()));
```

What B did, point by point, the same in Safari and the Mac's web view unless said:
1. **No prompt** in 135 s, past two of the page's checks, nor in the 70 s of step 6. In Safari, the screenshot at
   135 s shows the typed text and no prompt.
2. **No reload.** One page from the change to the end of the wait, with the typed text still there.
3. **The open page works without its copies.** At its first check the copies were deleted, and `getRegistrations()`
   listed nothing. The old worker still controlled the page. With the typed text still there:
   - a message was sent, and its chat request reached the engine;
   - the other conversation opened;
   - the picture showed, 64 pixels wide, and opened in its own view.
   Nothing under `/_app/` was asked of the Mac.
4. **The next cold opening ran the Mac's page:** `GET /` in the stub's log and g=2 in the page, at all four cold
   openings. At the cold openings the bundle was not asked of the Mac. With the worker's caches empty, it can only
   have come from WebKit's own HTTP cache, which the engine's `immutable` Cache-Control allows. The reload in place
   (step 5) asked the Mac for it again.
5. **What is left.**
   - After one cold opening and after three: no registration listed, no cache, no prompt, and no words about working
     offline.
   - Each load asked for `sw.js` once (the page's own `register`), and B failed again. There was no loop: one page per
     opening.
   - **But the old worker lingers.** Each page was still controlled, and its navigation went through a worker.
     WebKit's store still held one registration, with `b12359`'s two scripts beside it (6,829 and 21,669 bytes: `sw.js`
     and its Workbox file).
   - Why, as these runs show: unregistering hides a registration at once, but WebKit removes its record only when no
     page uses it. Here every page was ended with its process, not closed.
   - The lingering worker has no copies, so its fetch handler asks the Mac for everything. `/` came from the Mac every
     time. The page's `register` meets it at each load, and B unregisters it again.
   - **Loaded again in place once** (step 5), the page was no longer controlled. At the next cold opening, WebKit's
     store held no record and no worker answered.
   - **B's unregister must not be awaited.** Bw, which awaits it, stayed "installing" through 135 s and a cold opening:
     the unregister waits behind the install, which waits for the unregister. The page asked for `sw.js` at its first
     check and not at its second. Bw showed no prompt and deleted the copies, but it leaves a worker stuck
     half-installed.
6. **An engine update** changed `/` with the page open. In 70 s there was no prompt and no reload, and the next cold
   opening ran the new `/` (g=3). B's text stayed the same throughout, as the door's would: since B never installs,
   nothing depends on its text changing.
7. **The Mac out of reach, which is the stated cost.**
   - In Safari, after the lingering record was gone: "Safari can't open the page because it couldn't connect to the
     server."
   - While the record still stood (`hm6-safari-B-short`, after one cold opening): "Safari can't open the page", with
     the error "FetchEvent.respondWith received an error: TypeError: Load failed". The Mac's web view failed the same
     two ways: `NSURLErrorDomain -1005`, and `WebKitServiceWorker 0` while the record stood.
   - Either way, the page does not open from a stored copy. With `b12359`'s worker it would have opened from that
     copy (HM2).

**The phone app's web view** (`hm6-app-B`, iPad) has no worker, and B did not touch it:
- not one request for `sw.js`;
- no prompt, and no reload;
- the typed text kept;
- every launch ran the Mac's `/` (g=2, then 3 after the update).

**Not measured:**
- A real iPhone's Safari, and Safari on the Mac.
- How often a person's own reload, or a closed tab, clears the lingering record.
- An engine update with new file names: there is one build here, so only `/` changed.

## What only a real device or the owner can answer

- **HM4's times:** answered on 2026-12-21 (HM4 above): whole documents stay.
- **HM3's two seconds on a real iPhone.** The simulator's pass is provisional. Measured with the built script, in the
  history plan's criterion 5 session (moved there 2026-12-21).
- **How often iOS ends the page's web process** in the background, which decides how often a device runs into HM2's
  last column and HM3's second load.
- **HM6 in a real iPhone's Safari,** and how long the emptied registration lingers there in ordinary use.

## Removals

- **Keys.** Each run's test data root was deleted when the run ended (`hmlib.TestMac.stop`). It held the test
  authority's key, the front door's key and the engine's test key. The run folders hold logs, rows and summaries, and
  no key.
- **Bodies.** The photos and documents HM4 sent, 10 to 40 MB each, were deleted from the stub's folder when each run
  ended, and HM1's video requests afterwards.
- **Servers.** Every stub, front door and proxy a run started was stopped at its end. None is running.
- **The simulator's devices,** the iPhone and the iPad made for these measurements, were deleted with everything on
  them, Safari's data among it (`hmsim.py delete`). HM6 made an iPad again and deleted it at its end.
- **The Mac's harness:** its app (`runs/hm-build`) and its web data stores (`~/Library/WebKit/local.auster.hm.mac`,
  825 MB after HM1 to HM5, 109 MB after HM6) were deleted, each time.
- **The unpacked page** (`runs/hm-page`) was deleted, after HM5 and again after HM6; `unpack-page.py` makes it again.
- **HM6's runs** keep their logs, the probe's reports in the stub's folder, the results (`hm6.json`) and Safari's
  screenshots. A first run of B on the Mac, before the reload in place and WebKit's record were added, was deleted;
  `hm6-mac-B-short` measures what it showed.
- **Step 5's comparison** (2026-12-21) ran in `phone/test`'s own folders and devices: its front door, engine and data
  root went with each run, and the rows it kept were deleted once they were written here. Nothing was written under
  `runs/`.
- **Earlier tries** of HM1 and HM3 on the Mac, before their drivers were fixed, were deleted. The runs named above are
  kept, under `~/Library/Developer/Auster/phase-1/runs/`. They go with that folder, when phases 2 and 3 no longer
  measure by hand (`CLAUDE.md`).
