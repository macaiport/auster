# A person's history, kept on the Mac

> **Status: a draft of 2026-12-11, reviewed the same day (four lenses) with the review's corrections folded in. Not yet
> build-ready:** section 3's measurements come first, and then one check of this fold and their answers together, before
> the build. The Mac's side comes before the device's, which is chosen after HM1 and HM3 (HD1). Tracking: `SPEC.md`,
> Next, item 12. It is the first work after v0.2.0 (owner, 2026-12-10: "Right after v0.2.0"). Code is cited as it stands at
> `cfeeade`. The engine's chat page is cited as it is in build `b12359`, read from the engine's own files on the development
> Mac on 2026-12-11.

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
whatever the Mac serves at `/`, and the script comes with that page.

## 3. What is known, and what is measured first

**Read in the page's own code, build `b12359`** (its JavaScript, 9.8 MB unpacked, from the engine's library file):

- **The store.** One IndexedDB database named `LlamaUi`, through the Dexie library, with three tables: `conversations` (key
  `id`; also `lastModified`, `currNode`, `name`), `messages` (key `id`; also `convId`, `parent`, `children`) and `groups` (key
  `id`). Ids are the browser's own random UUIDs. A conversation's messages are a tree: each names its parent and its children,
  and the conversation names the leaf being shown. Dexie's version is 2, so the database's native version is 20.
- **Attachments are inside the message's row,** as base64 text. So a conversation with a 10 MB photo is a row of about 13 MB.
- **The page reads the list of conversations when it starts,** and after its own import. Nothing in it watches the store. So
  rows written under a running page do not show until the page is loaded again.
- **Export and import.** One conversation is exported as a `.jsonl` file: a line for the conversation, then a line for each
  message. Several are exported as a ZIP of those files. Import takes either, or the older JSON, and **skips any conversation
  whose id it already has**: it adds whole conversations and never brings an existing one up to date.
- **The store has already changed under its users.** The page runs twelve migrations of its own at each start. One copies the
  whole database from its earlier name, `LlamacppWebui`, and runs only while `LlamaUi` is empty. One rewrites every stored
  message from an older form. The `groups` table came in the store's second version.
- **A service worker keeps a copy of the page** on the device, the page at `/` among it, and serves that copy before asking the
  Mac. It was seen doing so in a web view (`docs/phase-4.md`, M9, the last row of the Mac's table). Its file, `sw.js`, names
  `./` once, with a revision beside it.
- **The engine serves `/` only gzipped.** Asked without `Accept-Encoding: gzip`, it answers 415. It sends no
  Content-Security-Policy.
- **Kept answers are each device's own** (`docs/api.md`, section 6; `door/routes.go:227`): an answer still being written when a
  device leaves can be picked up again by that device, not by another.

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
- **Upstream is moving in exactly this area.** The maintainer's own copy of the repository has an open successor to 31361,
  opened 2026-12-10, which keeps sessions on disk and in step with every browser. It also has an open pull request that renames
  conversations to sessions, which would be the loud kind of break for the script (section 4).
- The page's store goes on changing: its handling of the message tree and of `lastModified` was reworked (pull request 26278,
  2026-07-30). Pull request 32032 was merged on 2026-11-16, after `b12359`; its text says no code, display name or setting
  changes.
- A report that attaching a video emptied a browser's whole store was closed unanswered (issue 27627).

**Known of the Mac's side** (`door/`, `common/auster`): section 7 lists it where it changes.

**Measured first, before the build's first commit.** Each is a day or less, by tool, on the development Mac, with a throwaway
script against `b12359`'s page. Section 12 says what each answer changes. The results are written into `docs/`.

| | Measured | Where | Decides |
|---|---|---|---|
| HM1 | **Whether watching sees exactly what the page does.** For each action below, the three tables are copied before and after. The watcher's log of (table, id, write or delete) must equal the difference: none missed and none extra. An extra delete is the dangerous result. Actions: the page's start with its twelve migrations; merely opening a conversation; a new conversation; an answer as it is written (and how often the page saves it meanwhile); an edit; a new try; a rename; a pin; a group; one conversation deleted; all deleted; an import; an aborted transaction; a delete by range and one by cursor; `clear`; and the store emptied by the page's own code, by attaching a video as issue 27627 reports. Three ways are measured side by side: watching IndexedDB's own calls (`IDBObjectStore` and `IDBCursor`); comparing sums of rows; and listening on the `BroadcastChannel` named `x-storagemutated-1`, on which Dexie announces committed changes and which patches nothing. Also: the moment the page's own start has finished, as the watcher can see it | macOS's WebKit, then the simulator's; both must pass | How the script learns what changed, and when it may first write (section 5) |
| HM2 | **A device that already holds the page's service worker and its copy of `/`.** An opening is counted two ways: the app launched cold, and the app brought back to the front. How many of each until the device runs the page the Mac now serves. The same count, with the page changed back, is how long a device keeps running an old page. And: the worker keeps no copy of `/auster/v1/history.js` or of any answer under `/auster/v1/history/` | The simulator, and Safari on the Mac | How the script reaches devices paired before this release; how fast `auster history off` and a new script reach a device |
| HM3 | **Rows written by the script, then the page loaded again.** Each kind shows whole, opens, and takes a new message: a plain conversation; one with an attachment; one with a branch whose `currNode` is off the default leaf; a group; a pin. Then: pull into the conversation that is open, do not reload, and edit a message (the page's edit and delete paths build `children` from memory). Then: a device that has never opened the page, where the script must make no database. All of it with `Content-Security-Policy: connect-src 'self'` on the page, and the page's own features tried once each under it. And the time from opening to the list showing, since a pull with news means a second load. **B is dropped** if a written row does not show whole or cannot take a message, if the unreloaded edit damages a conversation and no rule of the script's can prevent it, or if the script cannot avoid making the database. A slow second load, or a page feature that needs a wider policy, changes the design and does not drop B | The simulator | Whether the design stands at all (section 14) |
| HM4 | **Size and time.** A conversation with a photo of about 10 MB (the door takes no chat request over 16 MiB, `door/engine.go:23`, so a 20 MB video cannot be chatted at all); a branched one; and three 10 MB photos followed by ten short messages, since each save sends everything again. For each: whether it fits, how long the send takes, and the longest block of the page's main thread while the document is made. The simulator decides only fit and the page's responsiveness, not Wi-Fi times | The simulator; the owner's iPhone in the devices' session, if one is due anyway, for the times | Section 5's size limit (32 MiB may be more than can be reached), and whether rows travel apart |
| HM5 | **Whether `phone/test` can drive the real page with no model.** The suite's stub engine serves only `/` from a file today (`tests/stub-engine.pl:218`), so it must learn to serve a folder. Then: the page starts and takes a stubbed answer; a tool can type into the real page, press its button and read its list; and the rows the page writes after a stubbed answer have the same tables, keys and fields as after a real model's | The simulator | Whether the real-page tests run at every `phone/test`, or only with a real model |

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
rule; the list of tested pages and its gate; the page's service worker; and a second device in `phone/test`. A fresh estimate
comes with HM1 and HM3. Its
weakness is the one `SPEC.md` names: the script reads and writes a store that someone else owns, and that store has changed
(section 3). How it would fail when the page changes:
- *The database's name, a table or a key changes:* the script finds no store it knows. Told at once, on the device and at the
  Mac, since the script checks before it does anything (section 5). The open pull request that renames conversations to
  sessions would be this kind.
- *A row's meaning changes with its shape unchanged,* as `lastModified` did: no check of shapes sees it. Only a test that drives
  the real page sees it.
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
`/tools` itself (`door/routes.go:234`), and Auster would need no script. But it is unmerged, was once refused outright, and has
no date. The owner asked for history right after v0.2.0.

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
- **If HM3 fails, B is dropped** before anything is built, and the owner chooses again between A and waiting (section 14).
- **The Mac's side first, the device's side chosen last.** The store, its paths and the number are the same for A, B and C, so
  they are built first. B's script is chosen only once HM1 and HM3 have passed and the Mac's side is done, with a fresh look at
  the maintainer's successor draft (section 3). If upstream has merged it by then, C is the cheaper way and B is not built.

This goes against one sentence of `SPEC.md`, item 12: "carrying them over needs a chat page that keeps them on the Mac". The
sentence's worry is right, and the list above is the answer to it. It is the owner's to accept or not (HD1).

## 5. The design

### On the Mac: the store

- **Where.** `history/` at the top of the data root, mode 0700, beside `door/` and not inside it: `door/` is left out of Time
  Machine whole (`common/driver.sh:322`), and whether history is backed up is its own decision (HD5).
- **By account, for people's accounts only** (HD3). `history/<account id>/`, the id minted (`a` and twelve characters,
  `door/records.go:27`), never a label. In it: `c/` for conversations, `g/` for the page's groups, `x/` for marks of what was
  deleted, `k/` for deleted documents kept for 30 days (HD6), and `seen/`. The household account has no folder.
- **Bash makes the folders; the program never does.** `auster account add` makes `history/<a>/` and its five folders, and the
  update makes them for the accounts that exist. The program only writes a new file beside its place and renames it, into a
  folder that is already there. So a write in flight during `auster account remove` fails, and cannot bring the folder back.
- **A file's name is the sha256 of the conversation's id.** The id is the device's own text, and the front door never makes a
  file that a request names (`front-door.md`, section 9a). An id is taken only when it matches `^[A-Za-z0-9-]{1,64}$`.
- **A file** is three parts. Line 1: `auster-history 1`. Line 2, the front door's own, keys and values with a tab between each:
  `id`, `number`, `device`, `time`, `page` (the sha256 of the page that wrote the document) and `dbversion` (the database's
  native version, 20 for `b12359`). So a reader other than the page knows what it holds. Then the document as the device sent
  it, byte for byte. Written by rename, mode 0600. Like what the engine reads, it is not an `auster-record` (D3.1): a record is
  at most 4,096 bytes (`door/records.go:23`). A file of a newer format is never written over, and is answered with `newer`.
- **What the Mac reads in a document:** that it is JSON, how large it is, and its identity. The conversation row's `id` must be
  the path's id, and every message's `convId` must equal it; a group's `id` must be the path's. Anything else is refused. It
  reads no text, name or attachment. So one account's device cannot file a document under an id that is not its own.
- **One counter for each account.** Every write and every deletion takes the next number. A device asks "what changed after
  number N" and gets a list, each entry with its number and whether it was deleted. The counter and the list are held in
  memory, and rebuilt at an account's first use from the files' second lines and the marks, under the account's lock. So they
  survive a restart of the front door.
- **A stale write is refused.** A write names the number the device last saw for that conversation. If the Mac's is higher, the
  answer is 409 and nothing is written. Of two writes at once, one wins: each account has one lock.
- **A deletion is carried at once, and can be undone for 30 days** (HD6). The program renames the document from `c/` into `k/`
  and leaves a mark in `x/`. A mark holds the kind (`c` or `g`), the id's sha256 and the number, and never the id. From then on
  no device is given the document, and each device drops the conversation at its next pull. The program removes a kept
  document when it is 30 days old. Marks stay as long as the account does, so that a device that was away does not bring the
  conversation back. A deletion needs no base number: a deletion wins over a change made meanwhile.
- **Bringing deleted conversations back** is the admin's, at the Mac: `auster history restore NAME`. It says how many of that
  person's conversations were deleted in the last 30 days, asks one yes, and writes a request, `history/<a>/back`, a file of
  bash's own. The program acts on it within a minute: each kept document goes back into `c/` with a new number and its mark is
  removed, so every device of that person shows it again at its next pull. It brings back all of them, since no command of
  Auster's prints a conversation's name to choose by; the person deletes again what they do not want.
- **Nothing is ever deleted because it is missing.** A device that holds a conversation the Mac lacks sends it, when the
  person has agreed (section 5a). Only a mark deletes.
- **`history/id`** holds a minted id (`h` and twelve characters), made with the folder. A device keeps it, and so can tell this
  store from another Mac's or a new install's. The new kind `h` needs four things: `tools/mint-id` (its lines 5, 7 and 9), an
  `AU_RE_HISTID` in `common/auster`, the same pattern in `door/`, and a line in `docs/plans/v0.1.md`, A2.
- **Limits** (HD10). One conversation: 32 MiB (HM4 settles the figure). One account: 2 GB, kept documents counted in it;
  20,000 conversations; 100,000 marks. And no write is taken while the disk has less than 2 GB free: a full disk would also
  stop the door's own records, pairing among them (`door/records.go:73-80`). Past any of them the write is refused with a code
  of its own, and `auster status` says so. The chat request's own limit stays 16 MiB (`door/engine.go:23`).
- **Who writes what.** Only the front door's program writes documents, marks and kept documents. It also writes three small
  things for `auster status`: `history/page` (the sha256 of the page the engine serves, and whether it is listed),
  `history/unfit` (below) and `history/<a>/seen/<device id>` (the day a device last carried anything, written at most hourly).
  Bash writes `history/` and `history/id`, the account folders, `history/off` (section 10) and `history/<a>/back`, and it
  deletes an account's folder whole. Bash never reads a document. That keeps `front-door.md`'s rule of two writers and no
  shared list.

### The paths

All under `/auster/v1/history/`, on the HTTPS listener only. They do not answer on the loopback listener at all. They are
additions to version 1 of the API (`docs/api.md`, section 7), and `docs/api.md` gains a section for them with what is below.

| Request | Answer |
|---|---|
| `GET /auster/v1/history/state` | `{"state":"on\|waiting\|off","code":"…","id":"h…","account":"a…","counter":N}`. `code` only when `off`: `page`, `switched-off`, `household` or `declined`. `"pin":"0471"` only while `waiting`. `id`, `account` and `counter` only when `on` |
| `GET /auster/v1/history/changes?since=N` | `{"counter":N,"changes":[{"kind":"c\|g","name":"<sha256>","id":"…","number":n,"deleted":false}]}`. `name` always; `id` only for a live document |
| `GET /auster/v1/history/c/<id>` | The document, with the header `Auster-History-Number: n` |
| `PUT /auster/v1/history/c/<id>` | With `Content-Type: application/json` and the header `Auster-History-Base: N` (0 for a new one). 200 `{"number":n}` |
| `DELETE /auster/v1/history/c/<id>` | 200 `{"number":n}`. No base |
| the same three for `g/<id>` | |
| `POST /auster/v1/history/unfit` | `{"code":"…"}`, a code from the fixed list below and nothing else. 204 |
| `GET /auster/v1/history.js?p=<sha256>` | The script, or one that does nothing (below). `Cache-Control: no-store` |

**Errors,** in the shape `apiError` already gives every refusal of the door's:

| Status | Code | When |
|---|---|---|
| 403 | `waiting`, `declined`, `household`, `switched-off`, `page` | The state is not `on`; the code is the state's |
| 404 | `unknown` | No such document, and no mark for it |
| 409 | `stale` | The base is older than the Mac's number. The answer holds the Mac's number |
| 410 | `deleted` | A mark stands for that id. The answer holds the mark's number, and tells the script to delete locally |
| 409 | `newer` | The document's file is of a newer format. It is never written over |
| 413 | `too_large` | Over the conversation's limit |
| 415 | `not_json` | A PUT without `Content-Type: application/json`, or a body that is not JSON |
| 422 | `not_this_id` | The identity check failed |
| 507 | `account_full`, `disk_low` | An account's limit, or the disk's floor |

- A PUT's body is capped with `MaxBytesReader` and checked with `json.Valid` and for its identity before the account's lock is
  taken.
- Every history answer carries `Content-Type: application/json`, `X-Content-Type-Options: nosniff` and `Cache-Control:
  no-store`.
- A request that changes anything carries the listener's own `Origin`, as every such request must already
  (`door/routes.go:78`).
- One account's device never reaches another account's documents: the account comes from the credential, never from the
  request.
- **`unfit` codes** are a fixed list: `page`, `db-missing`, `db-version`, `table`, `key`, `blocked`, `too-large`. The program
  writes the device's id, the code and the time to `history/unfit`, the latest for each device. Anything else, free text among
  it, is refused and written nowhere.

### How the front door serves `/` and `sw.js`

- **It asks the engine with `Accept-Encoding: gzip`,** since the engine serves `/` no other way, and it drops the device's
  `If-None-Match` and `If-Modified-Since`, so that it always has the body to judge. It unpacks under a cap (32 MiB for `/`,
  1 MiB for `sw.js`). `rewrite()` refuses a compressed answer today (`door/engine.go:231`); these two paths get their own
  handling beside it.
- **The page's sha256 is of the unpacked `/` as the engine sent it,** not of what the door sends on.
- **A listed page** gets one line straight after `<head>`: `<script src="/auster/v1/history.js?p=<that sha256>"></script>`. So
  the script runs before any of the page's own code, and names the page it came with. The door sends the page with its own
  `ETag`, `Content-Length` and `Content-Encoding` (gzipped again for a device that takes it), and adds
  `Content-Security-Policy: connect-src 'self'`. `HEAD /` gets the same headers and no body. A conditional `GET /` is never
  answered 304 on the strength of the engine's page without the script.
- **Why the policy.** A hostile answer that got past the page's own sanitizer and ran as script could otherwise send an
  account's whole history anywhere. With `connect-src 'self'` its requests reach only the Mac. It closes `fetch`, `XHR` and
  WebSockets, not every way out of a browser; in the app the page is kept to the Mac whatever it runs (`phone-app.md`,
  section 6). HM3 checks that the page works whole under it.
- **A page not listed** is sent on as the engine sent it, byte for byte, and so is its `sw.js`.
- **`sw.js`.** For a listed page, the door replaces the one revision beside `./` with a hash of three things: the page's
  sha256, the sha256 of `history.js`, and whether history is on or off. So a new script, or `auster history off` or `on`, makes
  each device's worker fetch `/` again. The door changes only an `sw.js` whose sha256 is the one listed for that page.

### Only a page it knows

The device must run only the page the script was tested with. The page's service worker serves `./` from its own copy, so after
an engine update a device can run the old page with whatever script the Mac serves now. Hence:

- **`door/history-pages`** is the list. Each line: `<sha256 of the unpacked />  <sha256 of sw.js>  <sha256 of
  door/history.js>`. It is in `door/` because `//go:embed` cannot reach outside it, and because `common/frontdoor.src` is the
  hash of `door/` alone (`tools/build-frontdoor:21`). The program embeds it. Bash reads `$AU_TREE/door/history-pages`.
- **A line is made by a green run.** `phone/test`, green against the real page, prints the line for that page and the script
  as it stands. A person adds it to the file; a test writes no tracked file.
- **The script is served only for a page it was tested with.** `GET /auster/v1/history.js?p=P` gives the working script only
  when the list has a line whose first field is `P` and whose third is the sha256 of the script the program holds. For any
  other `P`, or none, it gives a script that touches nothing and tells the Mac `unfit` with the code `page`.
- **When the engine's own page is not listed,** no line is put in, the state is `off` with `page`, and `auster status` says:
  "Conversations are not being carried between devices: this engine's chat page is not one Auster has been tested with (page)."
  The release gate and a household's update both refuse an engine whose page is not listed (section 7), so this sentence should
  be seen only by someone who changed the engine by hand.
- **Editing the script turns the suite red** until the real-page tests pass again: T205 requires, for every page a recipe pins
  and every page a household may still run (a kept build, a rollback target), a line whose third field is the current script's
  sha256.

### On the device: the script

One file, `door/history.js`, embedded in the program as `pair.js` and `trust.js` are, with no library. Its pure parts (the
store check and the joining rule) load under the stand-ins of `tests/door-js.js`.

- **It asks the Mac's state first, and does nothing when it is `off`.** That is what makes `auster history off` immediate, even
  on a device whose cached page still has the script's line. While `waiting` it shows the number's line (section 6) and
  touches nothing.
- **It checks before it touches anything,** with one pure function: the database's name and native version, the three tables
  and their keys. It asks `indexedDB.databases()` before any `open`, and opens with no version, so it never makes the database
  on a device that never opened the page. If the database has not appeared 30 seconds after the page loaded, it reports
  `db-missing`. If any check fails it does nothing more, shows one line ("Conversations aren't being carried to your other
  devices. Tell whoever runs the Mac."), and tells the Mac the code, which `auster status` puts into a sentence.
- **It never blocks the page.** It closes its connection on `onversionchange`, so the page's own upgrade is not held up.
- **It writes nothing until the page's own start has finished.** The page's migration from `LlamacppWebui` runs only while
  `LlamaUi` is empty, so a row written early would stop it. HM1 measures the moment the script waits for.
- **How it learns what changed** (HM1): it watches IndexedDB's own calls on the page's three tables, a web standard, not the
  page's code. `IDBObjectStore`'s `put`, `add` and `delete`, and `IDBCursor`'s `update` and `delete`, since Dexie's `modify`
  goes through cursors. A change counts only when its transaction commits.
- **What counts as a person's delete:** only a delete of a known key, in a committed transaction. `clear()`,
  `deleteDatabase`, an aborted transaction and a store found empty never count. That is how it tells a person's delete from a
  store that the browser or the page emptied: nothing is deleted on the Mac, and the conversations come back at the next pull.
- **Its own notes** are in a database of its own, `AusterHistory`: the store's id, the account's id, the last counter seen,
  the conversations the person chose to keep on this device (section 5a), and for each carried conversation its number,
  whether it has changes to send, the message ids as of the last pull, and the set of messages changed here since.
- **When it works.** At the page's start; when the page comes to the front; three seconds after the last change; every thirty
  seconds while the page is in front; and when the page is hidden (`visibilitychange`) or left (`pagehide`), since asking on
  the phone and putting it down at once is the commonest flow. First it pulls what changed on the Mac and writes those rows
  into the page's store, then it sends what changed here. What the Mac refused while the device was waiting or away is not
  counted as sent.
- **Applying a pulled document** removes the local rows of that conversation that the document lacks, and checks the
  document's identity as the Mac does before it writes anything.
- **A deletion** arrives as a `name`, the sha256 of an id. The script hashes its own ids with `crypto.subtle.digest` to find
  the one meant.
- **Showing what arrived.** The page reads its list only at its start (section 3). So after a pull that changed anything, the
  script loads the page again by itself, but only if nobody has used the page since it loaded or came to the front, and no
  answer is being written. It takes any `pointerdown`, `keydown` or `input` event as use, and does not look at `isTrusted`, so
  that a tool's touch counts as a person's and the rule can be tested. Otherwise it shows a line over the page, "New
  conversations from your other devices. Tap to show them.", and waits for the tap.
- **A document** is the conversation's row and all its messages' rows, as the page holds them. A group is its row.

### Two devices at once

One person seldom writes in one conversation on two devices within the same few seconds. So the rule is simple, and it can be
computed from the script's notes alone:

- Different conversations never meet: each is its own document.
- The same conversation: the second device's write is refused as stale. Its script fetches the Mac's document and joins the two.
  - **A message.** One that only one side has is kept, with one exception: a message that is in the notes' ids of the last
    pull and is missing here was deleted here, and stays deleted. A message this device changed since its last pull stays as
    this device has it. Every other is the Mac's. A message's list of children is the two lists joined.
  - **The conversation's row.** This device's if this device changed it since its last pull, else the Mac's. `currNode` is
    always this device's, so nobody's place in a conversation moves under them. A group follows the same rule.
  - Then it writes again, on the Mac's number.
- What the person sees: both devices' new messages, as two branches under the same earlier message, which the page already
  shows with its own arrows for an edited message. Nothing is dropped.
- A conversation deleted on one device and changed on another meanwhile stays deleted: the change is answered 410, and the
  second device drops it. The admin can bring it back for 30 days.

### Attachments and size

Attachments travel inside their conversation, since that is where the page keeps them. Each save sends the whole document
again, the attachments with it; llama.cpp's draft accepts the same. HM4 measures what that costs. A conversation past the
limit is not carried: it stays on its device, the script says so in a line, once, tells the Mac `too-large`, and every other
conversation goes on.

### The device's copy and the Mac's

- The Mac's copy is the account's. A device's page store is a copy of it that the page works from, and works from alone when
  the Mac is out of reach.
- **A device shows one account.** When a device is paired again for another account on the same Mac, the conversations it had
  from the old account are taken off the device (they are on the Mac, under the old account). Whatever it had not yet sent
  stays on the device as its own and is never sent to the new account. The pairing page's words for that case (`door/pair.js:29`) gain: "This
  device will then show that person's conversations in place of the ones it shows now." **From the household account it is
  the other way:** it sent nothing, so every conversation on the device goes to the person's account once the device is
  confirmed. That is how a person moves to an account of their own (section 5b).
- **Another Mac, or Auster installed again,** is another store, with another `history/id`: nothing is taken off the device, and
  what it holds is sent to the new store as at a first confirmation (section 5a).
- **A Mac restored from a backup** keeps its `history/id` and has a lower counter. When `state` gives a counter below the last
  one the device saw, the script starts again from nothing: it forgets its numbers, pulls everything, and sends everything it
  holds that was carried before. So the Mac is filled again from the devices. What is lost: marks made after the backup. A
  conversation deleted since then can come back from a device that was away when it was deleted.
- **WebKit's seven-day rule** (`phone-app.md`, section 3) stops being a loss: an emptied page store is filled from the Mac.
- **A new phone** pairs, is confirmed, and has the account's history. `phone-app.md`'s PD4 stays as decided: the device's own
  backup still holds neither credential nor conversations, and no longer needs to.
- **An answer still being written** when a device is put down is saved by that device's page when it comes back, and shows on
  the others after that. Until then they show the question and whatever part was saved.

## 5a. What a device already holds

- **Sent with nothing asked** (HD11, owner, 2026-12-11: "edge, low yield only likely during early version testing"). When a
  device of a person's account is first confirmed, the script sends every conversation in the page's store, then each new one.
  Pairing that device to that person was the choice. Not sent: a conversation over the limit, and those a device kept from
  another account (section 5).
- **What that gives up, knowingly:** conversations made on a device before it had an account of its own go to that account; a
  device that meets another store (another Mac, Auster installed again, or a false Mac of the same name, `phone-app.md`, line
  219) sends what it holds to that store, as the app already accepts for the conversations on the device; and a device whose
  notes were lost sends what it holds again, those it kept from another account among them.
- **A device of the household account** carries nothing and is asked nothing (HD3). Its state is `off` with `household`.
- **Every device of v0.2.0 is in the household account** unless someone made accounts: `auster pair` pairs for the household
  when no account is named (`common/auster:2490`). So the update that brings history says, once, at the Mac: "Conversations
  now carry between a person's devices. Devices paired for the household stay as they are: each keeps its own. To give someone
  their own: `auster account add NAME`, then `auster pair NAME` on each of their devices." Pairing a device that has the app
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
Ideas, being walked through with the owner (HD12, HD13, HD14):

- **At the Mac, whose device it is, asked after the code is taken** (HD12; owner, 2026-12-11: "yes, but they are allowed to
  not answer and keep an anon account").
  - `auster pair` with no name shows the code at once, as today. Once a device has paired, it asks whose device it is. It
    lists the accounts by number, takes a new person's name, and says what leaving it shared means: "Return alone leaves it
    shared: nothing said on it is remembered or carried to other devices."
  - **Not answering is allowed:** Return alone, or closing the window, keeps the device on the household account.
  - A person chosen: the device's number is asked next (section 6). Then the device moves to that account, and its
    conversations go with it (section 5).
  - `auster pair NAME` asks only for the number, and makes the account when there is none, after a yes.
  - What it costs, from the App Store: a shared device stays nine actions. A person's device is ten with the name typed on the
    command line, eleven with it chosen after.
  - It changes FD7's default (`front-door.md`, section 8) only in that the question is asked. A device nobody claims is the
    household's, as today.
- **When `auster pair` is a button** (owner, 2026-12-11: "ultimately auster pair will be a button in the app interface on the
  server"). The steps above are written so that a window can ask them in the same order: the code, then whose device, then the
  number.
  - The button belongs in Auster's own app on the Mac, which runs as the Mac's own user, as Terminal does.
  - It does not belong in the chat page, even the Mac's own. The chat page is reached from every device. On the Mac itself, the
    Mac's own browser's credential is sent to every server on 127.0.0.1, including another macOS user's and a sandboxed app's
    (`front-door.md`, the as-built note, item 4).
  - That button is its own plan, with the Mac app's (section 13).
- **On the device, a line that stays.** On every household device the chat page has one thin line at its top, not closed by a
  tap, with words such as "Shared device: Auster won't remember anything said here. Why?". The front door puts it in the page,
  so it shows in a browser as in the app, and changes with the Mac, not with an App Store release. Its words get the guide's
  word pass before they are built.
- **The tap explains it in the chat, and offers the move** (owner, 2026-12-11: "clicking the banner would cause an explanation
  of how personalized accounts work directly in the chat and offer to help a user migrate maybe?").
  - The explanation shows over the chat, as a message from Auster: what an account of one's own gives (history on every
    device now, memory later), and that whoever runs the Mac can read what is kept there.
  - It is fixed text from the Mac, not the model's answer. A local model can't be relied on to say true things about
    Auster, and a fixed text costs no model run.
  - It is drawn over the page and not written into the page's store, so it is not left in the device's conversations and
    needs nothing of the page beyond a place to show.
- **The offer to move, the smaller way first.** The message ends with the steps and one button:
  - "If this is your own device: ask whoever runs the Mac to type `auster pair` and your name, then scan the code it shows."
  - The device's conversations then go to the new account by themselves (section 5). Replacing a pairing on the same Mac is
    already built: the pairing page asks first (`door/pair.js:29-30`).
  - In the app, the button opens the scanner, as "Scan a code" on the app's icon does today. In a browser, it says to point
    the Camera at the code.
  - On a shared iPad it says not to, since every conversation on it would go to that one person.
  - What it costs: nothing new on the Mac; the app's button needs an app release.
- **The move, the larger way, for later if the smaller one proves fiddly.** The device sends a request with the person's name.
  `auster status` and the next `auster pair` show it, and one yes at the Mac moves the device to that account, with the number
  still typed. It saves the scan, and adds a path from the device to the Mac and a command that changes a device's account.
- **When the offer interrupts** (HD14; owner, 2026-12-11: "curious about how to include the interrupt"). Three ways, gentlest
  first:
  1. **The line opens by itself, once a day.** At the first new conversation of the day on a household device, the line opens
     into the message, then folds back to the line when the person taps past it or starts typing. It is the owner's "pops up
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

**The number at pairing** (HD2). Today the first device to post a pairing code gets it (`door/routes.go:385`); the device that
was meant says the code was used, and `auster pair` names what paired and how to revoke it (`common/auster:2490`). That is told
after the fact. With history on the Mac, the taker would read that person's history meanwhile.

**The threat it answers is narrow:** someone who saw the Mac's screen and paired their own device first, while nobody in the
room noticed. It answers nothing else.

- **A device paired for a person's account gets a number,** four digits, made by the front door (`newDevice`,
  `door/records.go:256`) and kept as a `pin` key in the device's record, `door/devices/<hash>`. A device paired for the
  household gets none, and neither does the probe device (`door/records.go:121`), which is never confirmed.
- **Nothing waits on the device.** The pairing page shows "Paired. Number for the Mac: 4 7 1 9" for a moment and goes on to the
  chat page at once, as today. The app saves the Mac only when the chat page loads (`phone/Auster/Model.swift:210-213`), and
  its "Scan again" button sits under the pairing page (`phone/Auster/App.swift:49-51`), so a wait there would change the app's
  flow. There is none.
- **The number then stays in a line over the chat page** until the Mac answers: "Sam, your conversations will be kept on the
  Mac. Whoever runs the Mac can read them. To carry them between your devices, type 4 7 1 9 at the Mac." The script shows it,
  from the state's `pin`.
- **`auster pair` asks in Terminal,** after the code's window has closed (`au_qr_leave`, `common/auster:2558`): "iPhone has
  paired, for Sam. To let it carry Sam's conversations, type the number it shows, then Return. Return alone leaves it without
  them. If the device in your hand shows no number, another device took the code: `auster device revoke` revokes the one
  that paired, iPhone." `scripts/phase-4/codes.sh` gains a check that Terminal has the keyboard at that moment.
- **How the number is read.** Bash reads the `pin` of the one device this session paired (`sessions/<s>.paired`), and compares
  with no other device's. Spaces and tabs are taken out of what was typed, since the device shows the digits spaced. What is
  left must be four digits, and is compared as text, never as a number: `0471` is not octal, and `471` is not `0471`.
- **The right number** makes `door/confirmed/<device id>`, a file of bash's own. The program removes `pin` from the record when
  it next sees the device, and the state turns `on`.
- **A wrong one:** "That is not the number." Three tries, then the words on revoking again.
- **Return alone,** or the end of input, makes `door/declined/<device id>`, a file of bash's own. The state turns `off` with
  `declined`, and the line leaves the device. The device chats as before.
- **Until then the device chats, and has no history:** every history path is refused, with the state `waiting`. Someone who
  took a code gets what they get today, and nothing that was said before.
- **A code used by a device already paired to that account** (`door/routes.go:374`) pairs nothing new. If that device is still
  waiting, `auster pair` asks for the number it already shows.
- **Later, or over SSH:** `auster device confirm` lists the devices waiting or declined, and asks for the number of the one
  chosen. For a declined device it removes the `declined` file first, so that the device shows its number again.
- **The number is in no other place:** not in `auster status`, `auster report` or any log.
- **A PIN beside the code on the Mac's screen would guard nothing:** whoever sees the code sees the PIN. The number has to be
  made after the code is taken, and shown on the device.
- **What it costs, counted.** Adding a device from the App Store was nine actions (`phone-app.md`, section 4) under a bar of
  fewer than ten. Pairing itself stays nine, since the device chats without the number. A device that is to carry history adds
  one at the Mac, the number and Return, which makes ten. That is at the bar, not under it. HD2 is whether that is accepted.
- **What it does not stop:** someone in the room who pairs their own device and reads its number out to whoever is at the Mac,
  while the device that was meant says the code was used. The prompt's words name that sign.

**Devices paired before this release** get no special path (HD9). One that is on a person's account has no `pin`; the program
makes one when the device first asks its state, and the device shows the number's line like a new one. It is confirmed with
`auster device confirm`. A device nobody knows then waits, unconfirmed, and `auster status` shows it.

**At rest.** Files of mode 0600 in a folder of mode 0700, readable by the Mac's own user account, and protected when the Mac is
off by FileVault if the household turned it on. No further encryption: a key held on the devices would shut out the memory
plan's night work, which reads conversations on the Mac (`local-layer.md`, M4a), and a key held on the Mac beside the files
protects them from nobody.

**What the admin can read: everything** (HD8). Whoever runs the Mac can open every person's conversations as files. Until now
a person's conversations were on their own device alone. Three places are to tell it plainly: the guide; `auster account add`,
once ("Sam's conversations will be kept on this Mac. Whoever uses this Mac's account can read them."); and the line on the
person's own device, above. No command of Auster's prints a conversation, and no log, report or notification holds a
conversation's text, name or id. `docs/conventions.md`, section 2, does not yet cover conversations: the build adds that rule
there and to the comment in `door/main.go:15-16`.

**A revoked or lost device holds the account's whole history,** not only what was typed on it. Until now a lost phone held its
own conversations. The Mac cannot reach in: the device keeps what its page store held until its app or its browser's data is
deleted. The guide is to tell this where it tells of revoking a device. Emptying a device's store when the Mac refuses it is
not in this plan (section 13).

**The Mac's backups** (HD5). `store/`, `engines/` and `door/` are left out of Time Machine (`common/driver.sh:317`, `:322`).
`history/` is the only thing in the data root that cannot be fetched or made again. In the backup, a lost disk loses no
history, and a deleted conversation stays in older backups until they age out. Out of it, a lost disk leaves each device with
what it last showed, which the devices then send to the new Mac. Recommended: in the backup. The guide is to tell that deleted
conversations live on in older backups, and `docs/plans/backup.md` changes with the build.

**Deleted with its account.** `auster account remove` unlinks the account's record first, which refuses its devices from their
next request (`common/auster:2248`), then deletes `history/<account id>/` whole, kept documents with it, and tells so in its
question. `auster remove` deletes everyone's history on the Mac, and its question is to tell that too; the guide's page on
removing (`site/pages/remove.html:27`, which today has conversations kept in each device's browser) changes with the build.

**Deleting a conversation** takes it off every device of the account at its next pull. On the Mac it is kept for 30 days, out
of every device's sight, and then removed (HD6). Without that, a slip, a child, or a fault in the page that deletes through
IndexedDB would destroy a person's history on every device beyond recall, and the page's "delete all" on one device would empty
them all.

**Devices paired for the household** (HD3) carry no history, so nothing changes for them: a shared iPad shows what was asked on
it, as `phone-app.md`, section 7, has it. **The Mac's own browser** is on the household account too (`auster open`,
`common/auster:2741`), so it is left out with them and needs no rule of its own (HD4); and no history path answers on the
loopback listener.

**A script in someone else's page.** It comes from the Mac over the same encrypted connection as the page, and it reaches
nothing but the Mac. In the app the page is kept to the Mac whatever it runs (`phone-app.md`, section 6). It can read every
conversation on the device, as the page's own code can.

**A paired device can fill the Mac's disk** up to its account's limits, and never below the disk's floor.

## 7. What changes on the Mac

1. **`door/`:** the store and the paths; `history.js` and `history-pages`, both embedded; the handling of `/` and `sw.js`
   (unpacking, the script's line, the policy, the revision); `pin` made by `newDevice` (`door/records.go:256`) and for an old
   device at its first state; the check of `door/confirmed/` and `door/declined/` on every history request; the files for
   `auster status`. `forget` (`door/records.go:276`) and `au_device_forget` (`common/auster:2193`) also remove a device's
   `confirmed` and `declined` files and its `seen` file.
2. **`door/pair.js` and the pairing page:** the number shown for a moment, and the words of section 5 for a device paired
   again. No wait.
3. **`auster pair`** asks for the number, for a person's account; **`auster device confirm`** is new; **`auster account add`**
   makes the account's history folders and gains its sentence; **`auster account remove`** deletes them and gains its words.
4. **`auster status`** says for each person's account whether its conversations are carried; for each of its devices whether
   it is confirmed, waiting or declined, and the day it last carried any; and when history is off or a device is unfit, why,
   in a sentence with its code.
5. **`auster history off`** and **`auster history on`** (section 10, rollback): a file of bash's own, `history/off`.
   **`auster history restore NAME`** (section 5).
6. **The data root:** `au_root_check`'s list (`common/auster:514`) takes `history`, `door/confirmed` and `door/declined`, and
   its second loop the account folders; `AU_DOOR_DIRS` (`common/driver.sh:976`) takes `confirmed` and `declined`; `auster
   remove` lists whatever the data root holds, so it lists `history` too (`common/auster:2887`), and its question changes
   (section 6); `auster report` holds nothing of it; the Time Machine step follows HD5.
7. **Two checks against `door/history-pages`.**
   - **The release gate** runs no engine (`docs/release.md`, "What the gate asks"). So the registry records, for each engine a
     build pins, the sha256 of its page, taken by `phone/test --page`. The gate checks that every recorded page has a line on
     the list with the current script's sha256.
   - **The update's test in isolation** fetches `/` from the candidate with `Accept-Encoding: gzip`, unpacks it with `gzip`,
     which macOS ships, and fails the candidate when the sha256 of the unpacked bytes is not listed. The old build then stays,
     as after any failed test.
8. **`tools/mint-id`** takes `h`, with the three other places section 5 names.
9. **The update that brings it** makes `history/`, its id and the folders of the accounts that exist, and says section 5a's
   words. It confirms no device.
10. **`docs/api.md`;** `docs/conventions.md`, section 2; `docs/plans/backup.md`; and the guide: its Phones and iPads page (what
    carries over, that household devices do not, what the admin can read, the number, what a lost device holds) and its page
    on removing. Each sentence here that the guide is to carry gets its row in `docs/plans/site.md`, section 9, at the build.

**In the app, nothing changes in the build households get.** The number is the pairing page's and the script's.

**In the app's test build only,** `phone/test` needs three things it lacks today. It has one simulator, one app and one web
view store with a fixed id (`phone/Auster/Chat.swift`); it presses only elements by id (`phone/Auster/TestWays.swift:54`); and
it reads only the app's screen names, never the page. So `TestWays` gains:
- **two devices:** the second simulator the harness can already make, both booted, each with the test app (or, if two booted
  simulators prove too slow, a test way that names the store's id);
- **a `js` way,** which runs a file's content in the page with `evaluateJavaScript` and appends its result to a file;
- **a typing helper,** built on it, which sets the page's text field, dispatches `input` and presses send.

`t_release` already checks that `TestWays` is not in the release build, and goes on doing so.

## 8. Tests

**The Mac's side, in `tests/run.sh`:** the committed front door against the stub engine, the test client with `/usr/bin/curl`,
and Auster's own commands, as `front-door.md`, section 15, has them. Mutants in `tests/mutants/`, each seen red. Numbers from
T192. T196 is not used: its two points went into T192 and T200.

A test that checks that something does **not** happen waits until it could have, and then reads the Mac's files (the gotcha of
2026-12-10, "'Nothing happened' was checked before it could have", `memory/gotchas.md`).

**The limits' test way.** The program takes a flag that only tests pass, `--history-test-limits`, which lowers the sizes, the
counts, the disk's floor and the 30 days, as `AU_PAIR_SECS` does for bash's wait. T199 checks that no launchd file and no
command of Auster's passes it.

| Test | Passes when | Mutants |
|---|---|---|
| T192 By account | Two devices of one account and one of another: a document one puts, the second lists and gets byte for byte. The third lists nothing, and its GET, PUT, DELETE and `changes` for that id are refused, for `c/` and for `g/`. A PUT with no `Origin` is refused. A household device gets `off` (`household`) and every path refused. On the loopback listener no history path answers | the store keyed by device; the account taken from the request; the paths on both listeners; a household device served |
| T193 A stale write | A write based on an old number gets 409 and changes nothing; on the right number it is taken. Three writes, the front door restarted, and the fourth gets number 4 | the number not compared; the counter only in memory and not rebuilt |
| T194 Not confirmed | A device paired for a person: state `waiting` with its `pin`, every history path refused, a chat answered. Confirmed: `on`, and `pin` gone from the record and the state. Declined: `off` (`declined`). Revoked: its `confirmed` and `declined` files gone. A record with no `pin`, as before this release, gets one at its first state. The probe device never gets one | the paths open before the number; the file left behind; a `pin` for the probe |
| T195 The number at the Mac | `auster pair NAME` asks after the code's window closed. The right number confirms; so does `4 7 1 9` for `4719`, and `0471` for `0471`. `471` and `47190` do not. Return alone, and the end of input on `AU_TTY`, record declined. Three wrong ones end with the words on revoking. With two devices waiting, the other one's number is refused. A code used by a waiting device of that account asks for its number. `auster device confirm` does the same later, for a declined device too. `auster pair` with no name asks nothing. The number is in no log, `status` or `report` | any number taken; a number matched in part; the number compared as a number; another waiting device's number taken; the number logged |
| T197 Deleted, kept and back | A delete moves the file to `k/` and leaves a mark that holds kind, sha256 and number and no id. The change list gives `deleted` with a `name` and no `id`. A GET and a later PUT of that id get 410 with the mark's number. `auster history restore NAME` asks its yes, and then the document is listed again with a higher number and its mark is gone. A kept document past its days is removed and its mark stays | the file left in `c/`; no mark; the mark holding the id; a kept document served; never removed |
| T198 With its account | `auster account add` makes the account's folders; `auster account remove` deletes that account's folder and no other, and its question tells it; the household's is refused. A PUT for an account whose folder is gone fails and makes no folder | the folder left; every account's deleted; the program making the folder |
| T199 Names, sizes and identity | An id with a slash, dots, a percent escape or 65 characters is refused; a file's name is the id's sha256. Each gets its own refusal: no `Content-Type`; a body that is not JSON; a conversation row with another id; a message with another `convId`; a body over the limit; an account over each of its limits; the disk under its floor. The test flag is in no launchd file | the id as the file's name; no limit; identity not checked |
| T200 How `/` is served | A listed page comes back with the script's line once, naming its sha256, with `connect-src 'self'`, the right `Content-Length`, and still unpacks; `HEAD /` has the same headers; a conditional `GET /` gets 200, never 304. `sw.js` has its one value changed, and the value differs after `auster history off` and after a changed script. `history.js?p=` gives the working script for a listed page and the idle one for any other. A page not listed, and the page on the loopback listener, come back byte for byte, with state `off` (`page`) and `auster status`'s sentence | the line always put in; `sw.js` untouched; the list not read; the script served for any `p`; a 304 passed on |
| T201 An engine with another page | An update whose candidate serves a page not listed fails its test, exit 3, with the old build serving; the release gate refuses a registry whose recorded page has no line. **And the two halves together** (the gotcha of 2026-12-09, "Two halves tested against stand-ins"): the update's check and the front door judge the same bytes, both listed, and both not listed after one byte of the page changes | the check left out of the test; out of the gate; the driver hashing the gzipped bytes |
| T202 The data root | `au_root_check` refuses a `history` that is not a folder of this account's; `auster remove` lists it and its question tells of everyone's history; `auster report` and `logs/door.log` hold no id, name or text of a conversation; an `unfit` with a code not on the list, or free text, is refused and written nowhere; Time Machine as HD5 decides; a file of format 2 is answered `newer` and left as it is | `history` left out of the list's message; an id logged; any `unfit` text kept; a newer file written over |
| T203 Off and on | `auster history off`: the state is `off` (`switched-off`), the paths are refused, `/` comes without the line, the files are untouched; `on` puts it back | off deleting the files; off leaving the paths open |
| T204 What the update does | It says section 5a's words, makes `history/`, its id and a folder for each person's account, and confirms no device | a device confirmed by the update; no folder made |
| T205 The list | Every page a recipe pins, and every page a household may still run, has a line whose third field is the sha256 of the current `door/history.js`. The list the program holds is the file bash reads, line for line | the third field not compared; one line dropped from one copy |
| T206 The store, in Go | Runs `go test` on `door/` with the Go that `tools/build-frontdoor` names: the file's name from an id; the second line; the number's comparison; **the race,** with a hook that pauses between reading the number and the rename, so that of two writes at once one is refused; the counter rebuilt; the script's line put in once, and not at all with no `<head>`; `sw.js` changed only when its sha256 is listed | no lock for an account; the line put in twice |
| T207 The script's pure parts | Under JavaScript for Automation with `tests/door-js.js`'s stand-ins, as T176 runs the pairing page's script. **The joining rule,** one case for each clause of section 5. **The store check,** with near misses: another name, another version, a table missing, a key changed | one for each clause of the join (children not joined; the Mac's message always taken; a message deleted here brought back; the row's rule; `currNode` taken from the Mac); one for each clause of the check |

Three existing mutant runners need to see these red. `tests/run.sh --mutants` already copies `door/` and builds it for a mutant
under `door/` (`tests/run.sh:54-60`). T202's old mutant "`history` not checked" could not go red, since `au_own_tree` already
refuses a folder others can write; it is replaced above.

**The real page, in `phone/test`,** with two devices (section 7), the committed front door, and the engine's own page (HM5
decides whether from the stub or a real model). The test types into the page and presses its button; it never writes the
page's store itself, since the page's own writing is what is under test. Mutants in `phone/mutants/`.

- **`phone/test --mutants` changes.** It copies only `phone/` today (`phone/test:497`) and runs the committed
  `common/frontdoor`. For a mutant under `door/` it copies `door tools common tests` as `tests/run.sh` does, runs the copy's
  `tools/build-frontdoor`, and uses that copy's front door. Without this, no mutant of `door/history.js` can be seen red.
- **Existing tests that change** once `auster pair` asks for a number: `paired()` and `t_pairing` pair for the household, which
  asks nothing, and stay as they are; a new helper pairs for a person and answers the number from the page.
- **The waits.** A row that says nothing is sent waits 40 seconds, past the script's 30-second round, and then reads the Mac's
  files.
- **`phone/test --ipad`** runs the same table and is part of green (criterion 3).

| Test | Passes when | Mutants (in `door/history.js`) |
|---|---|---|
| Carried, whole | A conversation made on the first shows on the second at its next opening, with every message's text in order, opens, and takes a message that then shows on the first. A photo, a group, a pin and an edited message each show on the second | nothing pulled at the start; nothing sent; the attachment's field dropped; `currNode` not written; `g/` not pulled |
| While open | The second is open: unused, it loads again by itself and shows the conversation; used, it shows the line, and the tap shows it; text being typed is never lost. While a slow answer is being written on it, it does not load again until the answer ends | loaded again whenever; the line never shown; loaded again mid-answer |
| At rest | Two devices in step for 90 seconds: the Mac's counter does not rise and neither page loads again | the script's own writes counted as changes |
| Leaving | A conversation made and the device put down at once: it is on the Mac. With `network hang`, a conversation made, then `network ok`: it arrives without the app being opened again | nothing sent on leaving; a failed send counted as sent |
| Renamed and deleted | Each on the first shows on the second; a delete moves the Mac's file to `k/`. Deleted on the first and changed on the second meanwhile: it stays deleted on both | deletes not sent; a 410 answered by sending again |
| The store emptied | With the app ended, the database's folder is removed, in two forms: both databases gone; and `LlamaUi` alone gone with `AusterHistory` kept. Each time the Mac keeps everything and the device gets it back | missing taken for deleted |
| Both write | Both write in one conversation before either pulls: both messages are in both, as two branches | the second write dropped; the first written over |
| A device that never opened the page | The script makes no database; after the page's first start the account's conversations arrive. With the database never appearing, `db-missing` is at the Mac within 40 seconds | the database made by the script; written before the page's start finished |
| Moving in | A device with conversations from before, first confirmed: every one is on the Mac within 40 seconds, with nothing asked. The same for another store (another `history/id`). A household device sends nothing after 40 seconds | only those made since confirmation sent; another store taken for this one; a household device's sent |
| Another account | Paired again for another: the old account's conversations leave the device, an unsent one stays on the device and is not sent to the new account, the new account's show | the old ones sent to the new account; the old account's conversations left on the device |
| Not confirmed | The number shows on the pairing page and over the chat page, with the line's words; a conversation made while waiting arrives once the Mac confirms. Declined: the line goes | what was refused while waiting counted as sent |
| A page it does not know | The store's version changed by the test: the script touches nothing, shows its line, and `auster status` says why. And an old cached page with a new script: the device runs the idle script, and the Mac has `unfit` (`page`) | the check left out; `p` not sent |
| Too large | A conversation over the limit stays on its device with its line; the others carry | the others stopped too |
| The Mac went back | The Mac's `history/` is put back to an earlier copy: the device pulls everything and sends what it holds, and the Mac has it again | a lower counter ignored |
| Off and on, at the device | `auster history off` at the Mac: a device with the page open, and one with the page cached, send nothing for 40 seconds and show nothing new; `on`, and they carry again | the state not asked before working |

**By hand, only what no tool reaches:** the ease check, HM4's times on a real iPhone, and `scripts/phase-4/codes.sh`'s check
of the keyboard.

## 9. Phase and order of work

One piece of work after v0.2.0, ahead of the coding recipe (`SPEC.md`, the list at its top). In order:

1. This plan's fold checked.
2. HM1 to HM5.
3. The store and its paths: T192, T193, T197 to T199, T202, T206.
4. The number: T194, T195.
5. `phone/test`'s three test ways and its mutant runner.
6. The script, the page's serving and the list: T200, T203, T205, T207, and `phone/test`'s table.
7. The update's part: T201, T204.
8. The ease check.
9. The guide and the other documents.

The store alone changes nothing a household sees, so it can go to `main` first.

## 10. Exit criteria

1. This plan checked (`check it`), its fixes folded and the fold checked, before anything is built.
2. HM1 to HM5 measured and written into `docs/`, and section 12's answers folded into this plan. If HM3 fails, the plan stops
   here (section 14).
3. Section 8's tests pass, each mutant seen red, and the whole suite, `phone/test` and `phone/test --ipad` are green.
4. The page of every engine build a recipe pins has its line in `door/history-pages`, printed by `phone/test` passing against
   it with the script as released, and the registry records each page's sha256 (T205).
5. On the development Mac's own install: two of the owner's devices carry a conversation both ways; a conversation is deleted
   and brought back; one device is revoked; an account is made, used and removed, and its folder is gone.
6. **The ease check, counted.** Someone in the household who is not the owner, with an account of their own. A screen recording
   on each device is the source of every count and time. A question from the person about what a screen means is a fail.
   - **Adding the second device,** at the Mac, from the screens' words: at most ten actions, and the number typed right the
     first time. The count is written down beside `phone-app.md`'s nine.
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

**Rollback.**
- **At once, at the Mac:** `auster history off`. The paths are refused, and the script does nothing when the state is `off`,
  so it holds even on a device whose cached page still has the script's line. Every device keeps, in its own page store, all
  that it showed, since the script never removes anything but what was deleted on purpose or belongs to another account.
  `history/` is left as it is. `auster history on` picks up where it stopped.
- **The update itself:** as any update, `auster rollback` until its check has passed (`front-door.md`, section 13). The release
  before this one passes over a `history/` folder it does not know, as long as only the Mac's user can write in it
  (`common/auster:491`), and its page has no script; each device goes on with its own copy.
- **A fault in the script found after release:** off at the Mac by the command above, then fixed by the next release.
- **A device confirmed by mistake:** `auster device revoke`. It keeps what it already pulled (section 6).
- **Conversations deleted by mistake, or by a fault:** `auster history restore NAME`, for 30 days.

## 11. The owner's decisions

| | Question | Recommended |
|---|---|---|
| HD1 | How history gets to the devices: the engine's page with Auster's script (B), a chat page of Auster's own now (A), or waiting for llama.cpp (C) | **B,** with the Mac's store built first so that A and C come cheaper later, chosen for good only after HM1, HM3 and the Mac's side, and dropped for a new choice if HM3 fails or upstream has merged its draft by then. It sets aside one sentence of `SPEC.md`, item 12. Its standing cost: the script is tested again, and mended if need be, at every engine build (section 4) |
| HD2 | The number at pairing | **Four digits, shown on the device, typed at the Mac in Terminal once the code's window has closed. A device chats without it and has no history until it is typed.** Pairing stays nine actions; with history, ten, which is at the bar of fewer than ten and not under it. The threat it answers is narrow: someone who saw the Mac's screen and paired first, unnoticed. The other ways: the number before any chat, which makes every pairing ten; or a yes in place of the digits, which a person gives without looking |
| HD3 | **New, and not decided by FD6.** Which accounts have history. FD6 (`front-door.md`, line 502) decided that a *shared* device is paired for the household, because "what a shared device asks is nobody's in particular". It did not decide that every device paired without a name is shared; yet every device of v0.2.0 is on the household account by default (`common/auster:2490`). The owner's words were "a users history", a person's | **People's accounts only.** Devices of the household account carry nothing and work as today. History comes with an account of one's own: `auster account add NAME`, then `auster pair NAME`. The update says so, once, at the Mac. The other way: household devices share one history, with a notice shown on every household device before anything is sent, and a way to keep a device out |
| HD4 | This Mac's own browser | **Nothing to decide if HD3 is as recommended:** it is on the household account, so it is left out with it. A person's account in the Mac's browser is not in this plan |
| HD5 | History in the Mac's Time Machine backup | **In.** It is the one thing in the data root that cannot be made again. The cost: a deleted conversation lives on in older backups, which the guide is to tell |
| HD6 | A deleted conversation. Deleting on one device deletes on all, and the page's "delete all" on one device empties every device of that person | **Carried to the devices at once; the file kept on the Mac for 30 days, out of every device's sight; `auster history restore NAME` brings a person's back.** Then a slip, a child or a fault in the page cannot destroy a history beyond recall. The cost: "deleted" is not yet true on the Mac for 30 days, which the guide is to tell. The other ways: gone from the Mac at once; or only single deletes carried, and "delete all" kept to its device |
| HD7 | Conversations at v0.1's old address | **Not moved;** the notes say where they are. If the owner wants their own, the file from the trust page (section 5a) |
| HD8 | What the admin can read | **Everything, told plainly** by the guide, by `auster account add` and on the person's own device; no encryption beyond FileVault, so that night work can read (`local-layer.md`, M4a) |
| HD9 | Devices paired before this release | **No special path.** One on a person's account shows the number's line like a new device and is confirmed with `auster device confirm`. The probe device is never confirmed. The other way: one yes at the Mac for a list of them, which confirms whatever is on the list |
| HD10 | The limits: 32 MiB a conversation; 2 GB, 20,000 conversations and 100,000 marks an account; 2 GB free on the disk | **As written,** until HM4 and a household's use say otherwise |
| HD11 | Whether a device is asked before it sends what it already holds | **Decided: not asked** (owner, 2026-12-11: "edge, low yield only likely during early version testing"). Section 5a says what that gives up. The fold had recommended one question, one tap |
| HD12 | Whether `auster pair` with no name asks whose device it is, so that a person is the default and the household is chosen on purpose (section 5b) | **Decided: yes, asked once the code is taken, and not answering keeps the device on the household account** (owner, 2026-12-11) |
| HD13 | How a household device says it keeps nothing (section 5b) | **Decided: a thin line at the top of the chat page that stays** (owner, 2026-12-11). Its tap shows a fixed message from Auster over the chat, explaining accounts and offering the move |
| HD14 | How a person moves from the household account to their own, and when the offer interrupts (section 5b) | **Decided (owner, 2026-12-11). The smaller way:** the message gives the steps (whoever runs the Mac types `auster pair` and the name; the person scans), and the device's conversations follow by themselves. The larger way, a request from the device and one yes at the Mac, only if the smaller proves fiddly. **The interrupt, both ways:** the line opens itself into the message once a day, at the first new conversation; and a note under each new conversation's first answer, which the model never reads. **The note is moved to a later build, after the ease check** (owner, 2026-12-11: "Moved"); this build has the line alone |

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

**Every decision is now made.** What stands between this plan and its build: v0.2.0, then HM1 to HM5, then one check of this
fold, the measurements' answers and sections 5a and 5b together.

## 12. What only a measurement can answer

| | If yes | If no |
|---|---|---|
| HM1: watching IndexedDB's calls gives exactly the difference, in both WebKits | The script as section 5 has it | If the `BroadcastChannel` way passes, that one. If neither: the script compares instead. At each round it works out a short sum of each conversation's rows and sends those whose sum changed. Then a conversation is taken for deleted when it is missing, so one more rule is built: when every conversation is missing at once, nothing is deleted on the Mac and all are pulled back, and the page's own "delete all" is then not carried |
| HM1: the page saves an answer as it is written, often enough to tell | "An answer is being written" is a message's row written in the last few seconds | The script watches the page's chat request instead, to know when an answer ends |
| HM2: a device with the old worker runs the new page within two openings, of either kind | `sw.js` with its one value changed | The front door answers `sw.js` with a worker of its own that removes the old one and its copies. What that costs: the page no longer opens away from home from its stored copy |
| HM2: the worker keeps no copy of the script or of a history answer | As written | The door's `sw.js` change also takes those paths out of what the worker keeps, or the worker is replaced as above |
| HM3: rows the script wrote show whole, the unreloaded edit is safe, and the page starts clean on a new device | B stands | **B is dropped.** Section 14 |
| HM3: the page works whole with `connect-src 'self'` | The policy as written | The policy names what the page needs and no more; if that is "anything", it is left out and section 6 loses that protection, which the owner is told |
| HM3: the list shows within about two seconds of opening, the second load counted | As written | The script pulls before the page's first read where it can, or shows the line in place of loading again |
| HM4: a 10 MB photo's conversation fits, is sent without blocking the page for more than about a tenth of a second, and three photos with ten messages after them do not make every save slow | Whole documents, as written; the limit set to what can be reached | Messages' rows travel and are kept one by one, each with its own number, and a save sends only the rows that changed. More to build in the store and the script, and T193 is written for rows |
| HM5: the stub engine can serve the real page, a tool can drive it, and its rows match a real model's | The real-page tests run at every `phone/test` | They run with a real model, on the CPU, only when `door/history.js` or a recipe's engine changes, and at the release gate |

## 13. Not in this plan

Memory and night work (`local-layer.md`); search across history at the Mac; the page's settings carried over; a person's account
in the Mac's own browser; history for devices of the household account (HD3); picking up, on another device, an answer still
being written; telling people apart on a shared iPad (FD6); changing one's mind about conversations kept on one device; a
person bringing back their own deleted conversation from a device, bringing back one conversation alone, or any after 30 days;
emptying a device's store when the Mac refuses it; history for clients that are not the page, beyond the paths being there;
export from the Mac as files; use away from home; pairing from a button in Auster's app on the Mac (section 5b), with that app's
own plan; commands the front door answers in the chat, such as `/me` (section 5b), in a plan of their own.

## 14. If HM3 fails

Then the engine's page cannot be kept in step from outside, and the choice is between A and C alone. A small page of Auster's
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
- HD11 is new: the one question before a device sends what it already holds (see "Folded differently", below).
- Section 6 gains that a revoked or lost device holds the account's whole history.

**The page and the script**
- The script's line names the page (`?p=`), and the door serves the working script only for a listed page: a device's worker
  can run an old page with a new script.
- The list moved to `door/history-pages`, three fields a line, with T205: `//go:embed` and `frontdoor.src` see `door/` alone,
  and an edit of the script must turn the suite red.
- The release gate checks page hashes recorded in the registry, since it runs no engine. The update's check and the door's
  are tested on the same bytes (T201).
- The door asks the engine for `/` gzipped, drops conditionals, and sends its own headers: the engine serves `/` no other way.
- The `sw.js` revision is a hash of page, script and on or off, and the script does nothing when the state is `off`: so off is
  immediate.
- `connect-src 'self'` on a listed page, and three headers on history answers.
- The script waits for the page's start, never makes or blocks the database, sends on leaving, and counts only a keyed,
  committed delete.
- The joining rule is stated so that it can be computed, clause by clause, and the "used" rule no longer needs a trusted touch.

**Pairing**
- The pairing page goes on at once and the number stays over the chat page: the app's flow does not allow a wait.
- The number is typed in Terminal after the code's window closes, kept as `pin` in the device's record, matched to this
  session's device alone, and compared as text.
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
  notes look the same to the script, and the review asked that lost notes never send. This is HD11.
- T204 no longer has a yes to test, since HD9 has no special path.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-11 | 1, full review | Design and facts; safety, privacy and ease; the tests; a builder's simulation | Four agents; blockers checked inline | Fable (three lenses), Opus (the builder's simulation) | `cfeeade` | The lenses': needs-rework twice, build-ready-with-fixes twice. Folded the same day; the fold is not yet checked |

Key paths: `door/` (`routes.go`, `records.go`, `engine.go`, `main.go`, `pair.js`, `door_test.go`), `common/auster`
(`au_cmd_pair`, `au_qr_leave`, `au_cmd_account_remove`, `au_device_forget`, `au_root_check`, `au_own_tree`, `au_cmd_open`,
`au_ask`), `common/driver.sh` (`AU_DOOR_DIRS`, the update's test in isolation, the Time Machine step), `tools/build-frontdoor`,
`tools/mint-id`, `tools/release-gate`, `registry.tsv`, `tests/run.sh`, `tests/door-js.js`, `tests/stub-engine.pl`,
`phone/test`, `phone/Auster/` (`TestWays.swift`, `Chat.swift`, `Model.swift`, `App.swift`), `scripts/phase-4/codes.sh`,
`docs/api.md`, `docs/conventions.md`, `docs/release.md`, `docs/plans/site.md` (section 9), `site/pages/remove.html`, and the
engine's page at each build a recipe pins.
