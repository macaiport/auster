# More than one Mac in a house

> **Status: a draft, planning only, written 2026-12-17** on the owner's "Draft the plans"; not checked, and nothing is built from it until `check it` passes.
> It is one of the targets the owner set out that day (`SPEC.md`, "The targets beyond": "more than one Mac in a house"; the
> owner's phrase was "multi-node support"). It is built after v0.2.0 and after the work `SPEC.md` orders ahead of it; where
> it enters that order is the owner's to set (MN13). Earlier words of the owner's that it answers: 2026-12-02, "several
> Austers on one network working together" (`docs/concept.md`); 2026-12-13, "routing to the larger server when we exceed model
> capacity"; 2026-12-15, with a game open on the household's Mac and its model stepped aside, "what if the shell kept running
> and could route to the [other Mac] instead?", and "a home may have 2 imacs for example"
> (`docs/concepts/answer-quality.md`, section 1). Code is cited by file and line, read at `76abdfa`. Other projects' pages
> were read on 2026-12-17 and are named where they are used. **Whatever is marked "unverified" or "not measured" is not
> known.** Decisions carry the prefix MN, measurements MNM (`MM` is `mac-app.md`'s). One measurement, MNM1, decides whether
> this plan can be built before the Mac window.

## 1. What it is, and what decides

A house has two Macs with Auster on each. Today they know nothing of each other. When someone opens a game on one, its model
steps aside (`give-way.md`) and its people read "Kitchen iMac is busy", while the other Mac's model sits idle in the next room.

**The smallest version that meets the target: one Mac's front door passes a whole question to the other Mac's front door when
its own model is away, and passes the answer back.** The person's device does nothing new. It stays paired with its own Mac,
which keeps its account and its history, and the app says which Mac is answering. No model is split across Macs, and no
account is shared or copied.

Three promises, in this order:

1. **Joining two Macs loses nothing and merges nothing.** Each keeps its people, devices and conversations as they were.
2. **A question goes only to a Mac the household joined at both screens,** over the encryption a phone already uses, and
   to no one who merely is on the home network. Private words reaching another party is harm (`CLAUDE.md`, "'Never' is kept
   for harm"), so this is the one place the plan says never: an unjoined or unrecognized Mac is never sent a question.
3. **The person is told which Mac answers,** in the app's own line and not in the conversation.

**Does it ship?** (1) It stays. It is a route in the front door, which nothing planned replaces, and the routes the owner
asked for later (the larger model, a photo, a long conversation; `agents-and-escalation.md`, section R and AE19) sit on the
same link. (2) Its measurements are in section 11, each with what its answers would change; none is run for this draft. MNM1
is made first, since a no there moves the whole plan behind the Mac window. (3) Smaller and larger were weighed in section 3.
What is left out is a line each in section 15.

**The real case.** The development Mac (64 GB) and the second Mac (32 GB), which is installed as its own Auster with its own
devices on 2026-12-18 (`SPEC.md`, item 4). They are exactly "two Austers already in use".

## 2. What is there today, read from the code

- **One Mac, one Auster, whole.** Each install makes its own address (`auster-` and six characters, `own-address.md`, section
  2), its own certificate authority (`front-door.md`, FD13), its own accounts and devices (`door/records.go:119` to `146`),
  and, once built, its own history store with an id of its own (`history.md`, section 5, `history/id`).
- **The front door has one engine,** on `127.0.0.1` (`door/engine.go:57` to `64`). It makes no connection to the network: its
  only client is the engine's (`door/engine.go:64`), and the only program it starts is `dns-sd` (`door/follow.go:78`).
- **Every Auster already announces itself** as `_auster._tcp` on the home network (`door/follow.go:45`), by its address and
  not by the Mac's given name.
- **When the engine is away the front door stays up** and answers 503 with `Auster-Reason: no_room`, or 502
  (`door/engine.go:77` to `92`, `97` to `101`). It reads the reason only when the connection to the engine fails.
- **The chat page is the engine's.** The front door passes `/`, the page's files, `/props`, `/v1/models`, the chat and the
  kept answers to the engine (`door/routes.go:242` to `285`), and `/health` with no credential (`door/routes.go:197`). So
  with the engine away there is no page either, and the app shows its own "busy" screen (`phone/Auster/Model.swift:295`).
- **The page sends the whole conversation with each question** (`docs/api.md`, section 6), so any engine can carry one on.
- **A client that is not a browser sends `Authorization: Bearer`** and needs no `Origin` (`docs/api.md`, section 5). Auster's
  own probe is such a client, with its credential kept as it is in `door/probe` (`front-door.md`, section 8).
- **The app trusts a Mac by the fingerprint of the front door's key,** carried in the codes, and needs no authority
  (`front-door.md`, section 6, way D; `phone/Auster/Model.swift:95` to `102`). The key stays the same when the certificate
  is renewed (FD4).
- **A device belongs to one Mac.** A code from another Mac asks first, and on Go on the device's cookies and stored
  conversations are cleared (`phone-app.md`, section 5; `app-store.md`, AS15, decided 2026-12-17).
- **The Mac's given name reaches paired devices only,** as `mac` in `whoami` (`door/routes.go:232` to `241`, `294`), as a
  label and never to find a Mac.
- **The two Macs' builds differ.** On the 32 GB Mac a person has 8,192 tokens and the build sees photos; the 64 GB Mac's
  build has more room for a conversation and sees none (`photos.md`, its opening and VD8; `answer-quality.md`, section 1).

## 3. What was weighed

| | Shape | What it would take | Found |
|---|---|---|---|
| A | **Whole questions passed from one front door to the other** | A link between two front doors, by the pairing a phone uses; a second target for the route that exists | **Proposed.** No change to accounts, history, pairing or the page. Each Mac goes on working alone if the other is gone. It does nothing when a person's own Mac is off (section 7) |
| B | **One model split across Macs** (`docs/concept.md`, `brain-cluster`: "Multi-Mac MLX distributed for >512GB aggregate", for households with two large Macs) | With Auster's engine, llama.cpp's RPC server on the second Mac and `--rpc` on the first | Not for now. llama.cpp's own page says of it: "the functionality is fragile and insecure. **Never run the RPC server on an open network or in a sensitive environment!**", and names no authentication or encryption (`tools/rpc/README.md`, read 2026-12-17). A split model is away whenever either Mac steps aside, which is the opposite of what the owner asked on 2026-12-15. What 64 and 32 GB together could run, and how fast over a home network, is not measured. The MLX way is unverified: not read. It stays `brain-cluster`, later |
| C | **Devices paired with the house,** each device knowing every Mac and choosing | A credential good on both Macs, so accounts shared or copied; the app holding two Macs; the chat page's storage, which is filed by web address (`own-address.md`, section 1), split in two or moved | Larger, and it reopens AS15 and the history plan's one store. It is what would cover a Mac that is off. Later (section 15) |
| D | **One set of accounts and history for the house,** kept across its Austers (`docs/concept.md`, "a shared operational database") | Copies kept in step between Macs that are not always both on; a rule for two changes made apart | Largest. Nothing in A stands in its way |
| E | **Nothing between Macs; the app offers the other Mac** when one is busy | The app paired with two Macs | The person would hold two sets of conversations and choose a Mac by hand. It needs C's app work and gives less |

A is the brief's guess, and the reading bears it out. It is also the shape `answer-quality.md` set down on 2026-12-15: "the
two Macs paired with each other, over the same encryption and credentials a phone uses", the first Mac keeping what it
knows of a person, "so the second stores nothing".

## 4. What it does

1. **Two Macs are joined once,** by a line shown at one and given at the other, with a yes at each screen (section 5).
2. **While a Mac's own engine is away, its front door asks the other Mac instead,** for everything it would have asked its
   own engine: the page, the question, the answer as it streams. When its engine is back, the next request is its own
   again. Nobody types anything.
3. **The app's line says so, by the Macs' given names:** "Kitchen iMac is busy, so Office Mac is answering."
   (`answer-quality.md`, section 1; names are made up).
4. **Each Mac's people, devices and history stay on that Mac.** The other Mac keeps nothing of a passed question (section 8
   says what it holds meanwhile).
5. **Either Mac alone works as today.** With the other off, asleep, unjoined or at another version, a busy Mac says what it
   says today.

It is for two Macs (MN10). Both directions come with one joining (MN7).

## 5. Joining: what joins two Macs, and who says yes

**What joins them is a pairing in each direction.** Each Mac becomes a client of the other, as a phone is: it holds a
credential the other made, and the fingerprint of the other's front-door key. Nothing else is shared: no authority, no key,
no account, no record.

**Who says yes: whoever is at each Mac,** which is who the admin is today (`front-door.md`, section 8). Two commands, one at
each screen, each with its own question first:

1. **At the first Mac, `auster join`.** It says what joining means (the words below) and asks. On a yes it shows one line,
   good once and for five minutes, as a pairing code is (`docs/api.md`, section 4): the Mac's address and port, a code of 32
   hex characters, and the fingerprint of its front door's key. It waits, as `auster pair` waits.
2. **At the second Mac, `auster join` with that line.** It says the same words and asks. On a yes it makes a code of its own
   for the first Mac, connects to the first Mac's address, goes on only if the key it meets has the line's fingerprint, and
   posts both codes with its own address and fingerprint.
3. **The first Mac's front door** takes its code (once, by rename, as `takeCode` does, `door/records.go:205`), pairs back
   with the second Mac by the code it was sent, checking that Mac's fingerprint, and only then makes the second Mac's
   credential and answers. The second Mac's fingerprint is believed because it came with a code that only the first Mac's
   screen had shown, inside a connection to the key the line named.
4. **Both commands then say what happened,** each naming the other Mac by the given name it reads from the other's `whoami`.

**The words, at both screens, before the yes:** "Joining lets each Mac answer for the other while the other is busy.
Questions asked of this Mac may then be answered on the other one, and whoever runs Auster there could read them. Nothing
is copied: each Mac keeps its own people, devices and conversations. Join only a Mac in your own house."

**How the line gets from one screen to the other is the fiddly part** (MN3). It is about 110 characters. It can be pasted,
by whatever the household uses to move text between its Macs, or typed. That is acceptable only while people and devices
are also managed in Terminal; when the Mac window brings pairing as a button (`mac-app.md`), joining becomes a button there,
and the second Mac can list the Austers it hears announced (`_auster._tcp`) so that only a short code is typed. A short
code needs a way to check the key that this plan does not design (section 15).

**Ending it: `auster join --end`,** at either Mac. It deletes what this Mac holds of the other (the credential it was given,
and the device it made), and tells the other Mac if it answers. A Mac that was not told finds its credential refused at
its next try, stops asking, and `auster status` says the other Mac ended the joining.

**What each Mac keeps.** `door/peer`, one record, written by the front door's program at the joining and deleted by bash at
the end: the other Mac's address, port and key fingerprint, the credential it gave (kept as it is, as `door/probe` is, since
this Mac must present it), and the id of the device made here for it. And one device with one account of a kind of their
own, marked `peer`, as the probe's device is marked `probe` (`door/records.go:139`). The account has no history folder,
and its label is fixed words, never the other Mac's text.

**`auster status`** gains a line on each Mac: joined or not, with which Mac by name, since when, and whether it answered at
the last try; and each fault of section 9 in a sentence of its own.

## 6. Which Mac answers, and what the person sees

**The rule, for the first build (MN6): a Mac's own engine answers whenever it takes the connection.** Only when the
connection to it fails does the front door look to the other Mac. That is the moment it already reads why
(`door/engine.go:77` to `92`).

| The person's own Mac | The other Mac | Who answers | What the person reads |
|---|---|---|---|
| Engine answering | any state | Their own | Nothing new |
| Stepped aside for another program (`no-room`) | Engine answering | The other | The app's line: "Kitchen iMac is busy, so Office Mac is answering." |
| Engine gone for another reason while the front door is up (a fault, a restart, an update's switch) | Engine answering | The other | The app's line: "Office Mac is answering for Kitchen iMac." |
| Engine away | Stepped aside too | Nobody | Today's busy screen, with "Both Macs are busy with other programs." |
| Engine away | Off, asleep, unreachable, unjoined, or at another version (section 9) | Nobody | Today's words for their own Mac, unchanged |
| Engine loading (it takes the connection and answers 503 itself) | any | Their own, once loaded | "Auster is starting on your Mac", as today |
| All of the engine's places taken (busy with other people's questions) | any | Their own; the question waits, as today | Nothing new. Not in the first build: the front door cannot see it (`/slots` is refused, `docs/api.md`, section 6) |
| Front door down, or the Mac off or asleep | any | Nobody | "Can't reach your Mac", as today (section 7) |

**The other Mac always puts its own user first.** It steps aside for its own programs as before, and then both are busy.

**A question passed over is never passed on.** A request that arrives with a peer's credential is answered by that Mac's own
engine or refused; it is not sent back or onward, so two busy Macs cannot hand a question to and fro.

**The smaller Mac's limits apply while it answers.** A long conversation from the 64 GB Mac may not fit the 8,192 tokens a
person has on the 32 GB Mac. The first build passes on what the engine says of it; what the page then shows is not read
(MNM5). A fixed sentence of Auster's own in its place, "This conversation is too long for Office Mac. It can go on when
Kitchen iMac is free.", is in the build if MNM5 shows the engine's words are not plain.

**What changes with the Mac while it answers:** the model, so the quality; the room for a conversation; and whether photos
can be sent, since the page takes that from `/props`, which comes from the Mac that is answering. The front door of the
person's own Mac still judges every chat body first (`door/routes.go:248` to `266`).

**The person sees, and does not choose (MN8).** Inside the house rules choose for now (`agents-and-escalation.md`, AE19).
The app learns it as it learns "busy": from `/health`, which a passed answer marks with the header `Auster-Answered-By: other`,
and from `whoami`, which gains `answering`, the other Mac's given name, present only while it answers. Each passed answer
carries the same header. The name passes the rule of `macName` (`door/routes.go:294`) on the person's own Mac before it is
given. A browser on the chat page reads no line: the page is the engine's. Nothing is written into the conversation, since
the page sends the conversation to the model again.

**Later routes on the same link** (a line each in section 15): a photo to the Mac whose build sees; a conversation too long
for one Mac to the one with more room; the larger model when the person asks for a better answer. Each is a rule that needs
no model, each needs its own words, and the last is `answer-quality.md`'s to order.

## 7. Accounts and history; a Mac that is off; two Austers already in use

**Devices pair with one Mac (MN4),** as today. That Mac is the person's own: it holds their account, their devices'
records and, once built, their history. The other Mac never learns who asked: every passed question arrives as the one peer
device.

**History is unchanged.** Its paths are the front door's own and need no engine (`history.md`, section 5, "The paths"), so a
person's history carries between their devices while the other Mac answers. The other Mac's store gets nothing: a peer's
credential opens no history path there.

**When a person's own Mac is off, asleep or its front door is down, nothing answers them.** Joining does not change that,
and the plan says so plainly: the first build covers a busy Mac, not an absent one. Three things keep it rare. The front
door stays up while the engine steps aside (`give-way.md`). The engine's job keeps the Mac awake while the engine runs, if
the household said yes (`common/auster-engine:497` to `499`); the job starts that after its wait for room
(`common/auster-engine:464`), so whether a Mac whose engine is waiting can fall asleep is to be read at the check (MNM6).
And v0.2.1 brings Auster back after a restart whoever logs in (`start-with-mac.md`). The guide's advice: pair each person's
devices with the Mac that stays on. Covering an absent Mac needs shape C, later.

**Two Austers already in use are joined as they are, and nothing is merged (MN5).** No account, device, credential or
conversation moves, so nobody's conversations can be lost by joining, and ending the joining leaves both as they were
before it. A person with devices on both Macs has two accounts and two histories, before and after. Bringing them together
is not offered here: moving a device to the other Mac is today's pairing, which clears what the device holds (AS15), and a
person's history moved from one Mac's store to the other's is a line in section 15. Joining is refused only where it cannot
be made safely: a third Mac (MN10), a Mac that is already joined, or a line whose fingerprint the Mac met does not have.

## 8. Trust between the Macs, and what someone on the home network gains

**Keys.** Each Mac trusts the other by the SHA-256 of its front door's public key, as the app does (`docs/api.md`, section
4), learned at the joining and kept in `door/peer`. A connection whose key differs is closed before anything is sent.

**The certificate authorities are not used and not changed.** Neither Mac adds the other's root to anything, nothing is
cross-signed, and no new certificate is made. The constraint to `.local` names (FD13) stands as it is.

**The credential** each Mac holds for the other is a device credential like any other: 64 hex characters, kept by the other
Mac only as a hash, revoked by ending the joining or by `auster device revoke` there. It sits in `door/`, mode 0600, which
is left out of Time Machine (`docs/conventions.md`, section 1).

**What a peer's credential may ask:** `/health`, the paths the front door passes to its engine, and one new path of the
front door's own that says what this Mac serves (section 9). It may not pair, may not read or write history, and is not
passed on (section 6).

**What the other Mac holds of a passed question.** Its engine has it in memory while it answers, and may keep it in its
store of earlier conversations, in ordinary memory, up to that store's limit (`--cache-ram`, `common/auster-engine:536`;
`give-way.md`, GW12). Its front door writes none of it. Whether the engine's log holds any of a question's text is
unverified here and is read before the build (MNM7). The account that runs Auster on that Mac can read what its engine
holds; the joining's words say so (MN2).

**Someone on the home network who has no credential:**

| What they try | What they gain |
|---|---|
| Listen | Nothing new. The Macs speak TLS to each other. That an Auster exists at an address is already announced |
| Answer in the other Mac's name, or take its address | No question. The key does not match, so nothing is sent, and the busy Mac says what it says today. They can stop the passing, as they can stop a phone reaching a Mac today |
| Guess the joining code | 128 bits, good once, for five minutes, while `auster join` runs, with tries limited by address as pairing's are (`door/main.go:168`) |
| Stand between the Macs during the joining | Nothing, unless they also changed the line on its way between the screens: the second Mac sends the code only to the key the line names |
| Read the line on its way (a shared clipboard, a message) | Within its five minutes and before the second Mac uses it, they could join in the second Mac's place. The first Mac would then hold a stranger as its peer and send it questions. So: the code is spent at first use; the second Mac's `auster join` fails loudly when its code was already used, with words that say to end the joining at the first Mac; the first Mac's command names the address it joined; and the words say to join only a Mac in the house. This is the weakest point of the plan, and the reason MN3 is high on the list |
| Learn that a heavy program is open | As today (`give-way.md`, GW8). The new header says only "other", never a name |

**Someone who has one Mac's account** (the person who installed Auster there, or whoever took that account over) gains what
that Mac may ask: answers from the other Mac's model, counted as one asker. They gain none of the other Mac's people,
devices, history or keys. They already hold everything of their own Mac.

**A Mac restored from a backup** has a new `door/`, so a new key and no `door/peer`. The other Mac's next try meets another
key, sends nothing, and says the joining has to be made again.

## 9. Auster at different versions on the two Macs

**Each Mac updates itself, as today.** Nothing updates both, and nothing makes one wait for the other.

**Passing happens only between Macs that serve the same chat page.** The page comes from the engine, and it keeps
conversations on the device in a database whose version the page sets (`history.md`, section 5: 20 for `b12359`). A newer
page served for an hour from the other Mac could change that database so that the person's own, older page no longer opens
it. That would damage what a device holds, so it is the plan's second never. The check: the new path
`GET /auster/v1/peer`, for a peer's credential alone, answers the API version, the sha256 of the page that Mac serves, and
whether its engine is answering. A Mac passes a request only when the API version is its own and the page's sha256 equals
the one it last served itself. It asks at most once a minute, and again after any failure.

**Otherwise nothing is passed, and it is said once.** `auster status`, on the Mac that could not pass: "Office Mac runs
another version of Auster, so the two can't answer for each other. Update both." The check job says it in a notification
once, when it has found it so at two runs.

**During an update of one Mac** the other can answer while the first Mac's engine is switched, as long as its front door is
up and the pages still match; once the updated Mac serves a new page, passing stops until the other is updated too. The
update's own test of a new build is not passed anywhere.

**Auster's own routes are versioned already** (`Auster-API-Version`, `door/routes.go:20`, `55`). The joining and the new path
come under `/auster/v1/`. A Mac that does not know them answers 401 as for any path not passed (`docs/api.md`, section 8),
and `auster join` then says the other Mac needs a newer Auster.

## 10. What changes

- **`door/`:** a second target for `engine.pass`. On a failed connection to the engine (`door/engine.go:77`), when
  `door/peer` reads, the last look at the other Mac was good and the request did not come from a peer, the request goes to
  the other Mac's front door with this Mac's peer credential, over TLS with the key checked. Details the builder needs:
  - The chat body goes as it was judged, **before this Mac's date line is added** (`door/engine.go:286` to `302`), since the
    other front door adds its own.
  - Answers come back as the other Mac's front door made them; this Mac rewrites only the conversation ids of kept answers,
    with its device's prefix (`door/engine.go:487`). The other Mac prefixes again with the peer device's id, so two people's
    kept answers stay apart there.
  - A kept answer begun on the other Mac is asked for there only while this Mac's engine is away. Once it is back, the
    page asks this Mac's engine, which does not have it. What the page then shows is not read (MNM5).
  - A connection to the other Mac that is not made within two seconds counts as a failure, and it is not tried again for
    thirty, so a busy Mac beside a Mac that is off answers as fast as today.
  - New flags, so that tests need no network: where `door/peer` is, and a file of addresses in place of the name's lookup
    (as `--addresses` is today, `door/main.go:118`).
  - The joining's two requests, the peer's path, `whoami`'s `answering`, and the header.
- **`common/auster`:** `auster join`, `auster join --end`, `status`'s lines, and `auster remove` ending a joining first.
  `common/auster-check`: the notification of section 9. A new record kind in `door/`, read by both sides under the rule of
  two writers (`door/records.go:3` to `6`).
- **`phone/`:** the line, and "Both Macs are busy". No change to pairing or storage.
- **`docs/api.md`:** the header, `answering`, and a sentence that a client needs nothing new. The joining's requests are
  between Austers and are described there as such.
- **The guide:** a page "Two Macs in one house", with the advice of section 7.

## 11. Measurements, for later

None was run for this draft. Each needs something this draft was told not to touch.

| | What | Needs | What its answer changes |
|---|---|---|---|
| MNM1 | Whether macOS lets the front door, started by launchd as it is today and signed only by its linker, connect to another device on the home network; whether it asks, and under what name. `own-address.md`, OM9, found no question for an announcement made through Apple's `dns-sd`; a connection made by the program itself is another case, and Apple's TN3179 could not be read for this draft (unverified) | Both Macs, a tool, and the owner at the screen if macOS asks | **Refused or asked under a name a household would not know: the plan waits for the signed app with the jobs inside it (`mac-app.md`).** Allowed: it stands alone |
| MNM2 | Whether the program, built with `CGO_ENABLED=0` (`tools/build-frontdoor:43`), finds the other Mac's `.local` name. Go's notes for 1.20 say that on macOS the same resolver code is used with and without cgo; whether that reaches names announced on the home network is unverified | Both Macs | No: the front door asks `dns-sd` for the address, as it already starts it to announce |
| MNM3 | The time from a question to its first word when it is passed, beside the same question asked of the other Mac directly | Both Macs, a loaded model on one | More than about a second added: the connection to the other Mac is kept open between questions |
| MNM4 | The joining done by someone who did not write it, from the screens' words alone, with the line pasted and with it typed; counted actions and minutes | Both Macs, a person of the household | Fiddly: joining waits for the Mac window's button and a short code (MN3) |
| MNM5 | What the page shows when the other Mac refuses a conversation as too long, and when a kept answer is asked of a Mac that does not have it | A loaded model on the 32 GB Mac, a browser or the simulator | The engine's words are not plain, or the page hangs: Auster's own sentence, and a 404 the page knows |
| MNM6 | Whether a Mac whose engine waits for room falls asleep, and what the other Mac's people then read | One Mac, a program that holds the memory, an hour | It sleeps: the wait keeps it awake too, a change in `give-way.md`'s job |
| MNM7 | Whether the engine's log holds any text of a question (read in the engine's source at the pinned build, then in a log) | Reading; then a loaded model | It does: the joining's words say so, or the engine's logging is turned down for passed questions |
| MNM8 | The real case: a game opened on the 64 GB Mac while a phone paired with it asks; the 32 GB Mac answers; the game is closed; the 64 GB Mac answers again. Then the other way round | Both Macs, a phone, the owner, ten minutes | It is exit criterion 3 |

## 12. Tests

**Without two real Macs:** two front doors on one machine, each with a data root, an authority, a `.local` name and a stub
engine of its own, as the front door's tests already run one (`tests/door-helpers.sh`: `door_fixture`, `engine_up`,
`door_up`; `tests/stub-engine.pl`). The helpers hold one of each today, in single variables, so they gain a second set (a
`door_fixture_b`, `engine_up_b` and `door_up_b`, or the same functions taking a letter). Each front door finds the other's
name through the new file of addresses, both at `127.0.0.1` with their own ports. A stub engine is "away" when it is stopped
and its start record says `no-room` of this boot (`door_bash_records`). No test needs the network, a model or a second Mac.

Each mutant is applied to the source and seen red.

| What the test checks | Mutants that must turn it red |
|---|---|
| **A passed question.** Engine A stopped, B up: a streamed question to front door A is answered with B's stub's chunks; B's stub received it with B's engine key and none of A's credential, cookie or peer credential; `/health`, the page, `/props` and `/v1/models` come from B. Engine A started again: the next question reaches A's stub and none reaches B | (a) the other Mac asked while this Mac's engine answers; (b) the device's own credential sent on; (c) the peer credential passed to the engine |
| **Only a joined Mac, by its key.** B's front door restarted with another key, or a third front door at B's address: A sends nothing (the impostor's record of requests is empty) and answers 503 or 502 as today. With no `door/peer`, a link in its place, or a record too long: as today | (a) the key not compared; (b) the key compared after the request is written; (c) a missing record read as "any Mac" |
| **Never passed on.** Both engines stopped, both joined: one request to A makes exactly one request to B's front door and none back to A; the answer is 503 with the reason | (a) a peer's request passed again |
| **What a peer may ask.** With A's peer credential at B: the engine's paths answer; `POST /pair` with a code, every history path (once built), and `whoami`'s account label give nothing of B's people | (a) the peer's device treated as an ordinary device on history's paths |
| **The date once.** A passed chat body reaches B's stub with one date paragraph, B's | (a) A's date line left in |
| **Kept answers stay each device's own.** Two devices of A ask through B with the same conversation id; each replays and stops only its own; B's lookup shows A's device nothing of B's own devices | (a) A's prefix left off a passed id; (b) the lookup's answer not filtered on the way back |
| **Revoked at home, cut off away.** A device of A is revoked while B streams its answer: the stream ends within about a second and B's kept answer is deleted | (a) the guard left off the second target |
| **The same page only.** B's stub serves another page: A passes nothing and its record for `status` says another version; the same page again, and it passes within a minute. B at another API version: the same | (a) the page's sha256 not compared; (b) compared once at the joining and never again |
| **The joining.** Two commands, two yeses: both `door/peer` records exist, each credential works at the other and is kept there only as a hash. A no at either changes nothing on either. The code used twice: the second is refused and nothing is made. The line with a wrong fingerprint: the code is not sent (B's record of requests is empty). The answer lost on its way: `status` on each says which half stands, and `--end` clears it | (a) the code sent before the key is checked; (b) the first Mac's credential made before its pairing back succeeds; (c) a spent code taken again |
| **A third Mac, and a Mac already joined,** are refused at the question, with nothing written | (a) the second joining written over the first |
| **Ending.** `--end` at A: A's record and B's device for A are gone, and so is B's record once it is told; with B away, B's next try is refused, it stops trying, and its `status` says so. `auster remove` ends first | (a) the other Mac's device left good; (b) a refused Mac trying for ever |
| **Slow or absent.** B's address answering nothing: A's answer comes within about two seconds, the next within the time it takes today, and B is tried again after thirty | (a) no limit on the wait; (b) no memory of the failure |
| **What the person reads.** `whoami` has `answering` only while B answers, with a name of 40 characters, and none for a name with a line break; the header is `other` and never a name. `phone/test`: the line with both names; "Both Macs are busy"; the line gone when the Mac's own engine is back; with no name, "another Mac is answering" | (a) `answering` kept after the engine is back; (b) the name put in a header; (c) the app showing the old line after a new pairing |
| **Words and records:** `status`'s lines for joined, not joined, away, another version and ended, each a fixed sentence; the notification once; nothing of the other Mac's address or name in a notification or a report (`docs/conventions.md`, section 2) | (a) the address in the notification |

The whole suite stays green with no `door/peer`: a Mac that never joins runs the same code as today up to one read of a
missing file at a failed connection.

## 13. Decisions

The owner's, with a recommendation each; the most important first.

| | Question | Options | Recommended |
|---|---|---|---|
| MN1 | The shape | A whole questions passed between front doors; B one model split; C devices paired with the house; D shared accounts and history (section 3) | **A.** It is the smallest, it answers the owner's question of 2026-12-15, and B to D can follow it without undoing it |
| MN2 | Privacy: a person's question is answered on a Mac they did not pair with, where the account that runs Auster could read it | (a) accepted for a household's own Macs, and said at both screens before the yes; (b) only the household account's questions are passed, people's never; (c) each person turns it on for themselves | **(a).** Both Macs are the household's, and the person who runs the first Mac can already read as much there. (c) fits better once the app has a chat of its own to ask in |
| MN3 | How the joining's line crosses between the screens | (a) one line, pasted or typed, a yes at each screen; (b) a short code typed and the same number compared on both screens, which needs a key agreement this plan does not design; (c) wait for the Mac window and its button | **(a) for the first build, if MNM4 does not find it fiddly; else (c).** The weak point of (a) is in section 8 |
| MN4 | What a device pairs with | One Mac, as today; or the house | **One Mac.** The house is shape C |
| MN5 | Two Austers already in use | Joined as they are, nothing merged; or a merge of people and histories; or refused | **Joined as they are.** Nobody loses anything, and ending it restores the day before |
| MN6 | Which questions go over, in the first build | (a) only when the Mac's own engine does not take the connection; (b) also photos to the Mac that sees; (c) also long conversations to the Mac with more room; (d) the person chooses a Mac | **(a).** (b) and (c) next, each with its words; (d) with `answer-quality.md`'s choices in the app |
| MN7 | Direction | Both ways with one joining; or one way, chosen | **Both.** One way is half the code and half the use, and "which way" is a question a household should not need |
| MN8 | Whether the person sees or chooses | Sees, in the app's line; chooses; neither | **Sees.** Rules choose inside the house (AE19) |
| MN9 | Macs at different versions | Pass only between the same page and API version; or pass whenever the API matches | **The same page.** The other can damage what a device holds |
| MN10 | How many Macs | Two; or any number | **Two.** A third is refused with a sentence. More is a list in place of one record, when a house has three |
| MN11 | Who the first Mac's people are to the second | One peer device, counted as one asker by any limit for each person (phase 5); or each person carried across | **One.** Carrying people across is shape D |
| MN12 | A person's own Mac off or asleep | Not covered, and the guide to say so; or the plan waits for shape C | **Not covered.** A busy Mac is what happens every evening; an absent one is rare (section 7) |
| MN13 | Where it enters the order | After a person's history kept on the Mac, which changes the same routes; before or after the Mac window (MNM1 may decide that) | **After history.** The rest is the owner's |
| MN14 | The command's name | `auster join` and `auster join --end`; or other words | `auster join` |

## 14. Build order, exit criteria, and going back

1. MNM1 and MNM2, on the day both Macs are at hand. A no at MNM1 stops here until the Mac window.
2. The test helpers' second set, and the stub's switch for another page.
3. The front door: the peer record's reader, the checked connection, the second target, the peer's path. Its tests.
4. The joining and its end: the program's two requests, `auster join`, `status`, `remove`. Their tests. Then MNM4.
5. The app's line and words: `phone/test`, `--look`.
6. `docs/api.md`, the guide's page, `SPEC.md`, `CHANGELOG.md`, and a line each in `answer-quality.md`, `give-way.md`
   (GW10's "when a second Mac answers") and `agents-and-escalation.md` (section R's "not planned yet").
7. MNM3, MNM5 to MNM8, on the two Macs.

**Done when:**

1. Every test of section 12 green, every mutant seen red, the whole suite and the app's tests green.
2. MNM1 to MNM7 recorded, each with what it changed.
3. MNM8: the game opens, the phone's question is answered by the other Mac with the line saying so, and its own Mac answers
   again after the game is closed, with nobody typing anything. Both ways round.
4. The joining made by someone who did not write it (MNM4), within the number of actions the owner sets when MN3 is taken.
5. The words read by someone who did not write them.
6. The design audit gate, for the app's new line.

**Going back.** `auster join --end` at either Mac puts both where they were before the joining; nothing else was changed.
The code is in programs that an update replaces and `auster rollback` puts back. Older programs do not read `door/peer`
and pass nothing; the record and the peer's device stay, harmless, until `--end` under newer programs or `auster device
revoke` under older ones. A rollback on one Mac alone gives two versions, which section 9 already answers.

## 15. Not in this plan

Later, a line each:

- A photo to the Mac whose build sees, and a long conversation to the Mac with more room (MN6).
- The larger Mac for a better answer, by the person's asking or a gate (`answer-quality.md`, section 3).
- What a person told Auster about themselves sent along, cut to fit (`answer-quality.md`, section 1); it rides on memory's plan.
- A question passed while the Mac's own engine is full or loading.
- Devices paired with the house, so that an absent Mac is covered (shape C).
- One set of accounts for the house, and a person's history moved or kept on both Macs (shape D).
- More than two Macs.
- One model split across Macs (`brain-cluster`, shape B), once a house has the Macs for it and a way that is not "insecure".
- A short code for joining, with the Macs finding each other, in the Mac window.
- Candidates compared one per Mac, one model checking another's answer, and one Auster checking from outside that another
  connects to nothing (`docs/concept.md`, owner, 2026-12-02).
- Night work given to whichever Mac is idle (`local-layer.md`, M4a).
- Small offices with several Macs: nothing here stands in their way, and nothing here is built for them.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-17 | Draft | None yet | One agent, reading only; no measurement run | Fable 5.2 | `76abdfa` | Not checked |

Key paths: `door/engine.go`, `door/routes.go`, `door/records.go`, `door/main.go`, `door/follow.go`, `common/auster`,
`common/auster-engine`, `common/auster-check`, `common/auster-door`, `tools/build-frontdoor`, `tests/door-helpers.sh`,
`tests/stub-engine.pl`, `phone/Auster/Model.swift`, `phone/Auster/Chat.swift`, `docs/api.md`.
