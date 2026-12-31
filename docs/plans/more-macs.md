# More than one Mac in a house

> **Status: planning only. check-it'd 2026-12-17 — build-ready-with-fixes (pass 1, after two reworks and a security read of the
> joining), folded the same day** (section 16). That evening the owner ruled out the joining's 16-character code; the
> joining is now six digits carried to the first Mac and three carried back, and its security read is folded (Review log). It is one of the targets
> the owner set out that day (`SPEC.md`, "The targets beyond": "more than one Mac in a house"; the owner's phrase was
> "multi-node support"). It is built after v0.2.0 and after the work `SPEC.md` orders ahead of it; where it enters that
> order is the owner's to set (MN13). Earlier words of the owner's that it answers: 2026-12-02, "several Austers on one
> network working together" (`docs/concept.md`); 2026-12-13, "routing to the larger server when we exceed model capacity";
> 2026-12-15, with a game open on the household's Mac and its model stepped aside, "what if the shell kept running and could
> route to the [other Mac] instead?", and "a home may have 2 imacs for example" (`docs/concepts/answer-quality.md`, section
> 1). Code is cited as it stands at `52c271c`. Other projects' pages and sources were read on 2026-12-17 and are named where
> they are used. **Whatever is marked "unverified" or "not measured" is not known.** Decisions carry the prefix MN,
> measurements MNM (`MM` is `mac-app.md`'s). One measurement, MNM1, decides whether this plan can be built before the Mac
> window. It is read again against history's as-built front door before step 3, since history changes the same routes.

## 1. What it is, and what decides

A house has two Macs with Auster on each. Today they know nothing of each other. When someone opens a game on one, its model
steps aside (`give-way.md`) and its people read "Kitchen iMac is busy", while the other Mac's model sits idle in the next room.

**The smallest version that meets the target: one Mac's front door passes a person's question to the other Mac's front door
when its own model is away, and passes the answer back.** The person's device does nothing new. It stays paired with its own
Mac, which keeps its account, its history and the chat page, and the app says which Mac is answering. No model is split
across Macs, and no account is shared or copied.

Three promises, in this order:

1. **Joining two Macs loses nothing and merges nothing.** Each keeps its people, devices and conversations as they were,
   and ending the joining leaves both as they were before it.
2. **A question goes only to a Mac the household joined at both screens,** over the encryption a phone already uses, and
   to no one who merely is on the home network. Private words reaching another party is harm (`CLAUDE.md`, "'Never' is kept
   for harm"), so the plan says never here: an unjoined or unrecognized Mac is never sent a question. **And what one Mac
   sends to a device is never code from the other Mac:** the chat page always comes from the person's own Mac (section 6).
3. **In the app, the person is told which Mac answers,** in the app's own line and not in the conversation. A browser on
   the chat page is not told, and the guide is to say so.

**Does it ship?** (1) It stays. It is a route in the front door, which nothing planned replaces, and the routes the owner
asked for later (the larger model, a photo, a long conversation; `agents-and-escalation.md`, section R and AE19) sit on the
same link. (2) Its measurements are in section 11, each with what its answers would change. MNM2 and MNM7 are settled by
reading sources (section 2). MNM1 is made first, under the job form that ships with it, since a no there moves the whole
plan behind the Mac window; it rides a session that already has both Macs and the owner. (3) Smaller and larger were weighed
in section 3, and the fold made the first build smaller still: no page and no kept answers cross between Macs, no child's
question is passed, and "both busy" has no words of its own. What is left out is a line each in section 15.

**The real case.** The development Mac (64 GB) and the second Mac (32 GB), installed as its own Auster with its own devices
(`SPEC.md`, item 4). They are exactly "two Austers already in use".

## 2. What is there today, read from the code

- **One Mac, one Auster, whole.** Each install makes its own address (`auster-` and six characters, `own-address.md`, section
  2), its own certificate authority (`front-door.md`, FD13), its own accounts and devices (`door/records.go:119` to `146`),
  and, once built, its own history store with an id of its own (`history.md`, section 5, `history/id`).
- **The front door has one engine,** on `127.0.0.1` (`door/engine.go:57` to `64`). It makes no connection to the network: its
  only client is the engine's (`door/engine.go:64`), and the only program it starts is `dns-sd` (`door/follow.go:78`).
- **Every Auster already announces itself** as `_auster._tcp` on the home network (`door/follow.go:45`), by its address and
  not by the Mac's given name.
- **When the engine is away the front door stays up** and answers 503 with `Auster-Reason: no_room`, or 502, from the
  proxy's error handler (`door/engine.go:77` to `92`, `noRoom` at `97` to `100`). The same handler is also reached when the
  door's own rewrite of an answer fails with the engine up (`door/engine.go:356` to `381`).
- **The chat page is the engine's.** The front door passes `/`, the page's files, `/props`, `/v1/models`, the chat and the
  kept answers to the engine (`door/routes.go:245` to `285`), and `/health` with no credential, before any credential is
  read (`door/routes.go:197` to `199`). So with the engine away there is no page either, and the app shows its own "busy"
  screen (`phone/Auster/Model.swift:295`). The page's settings, the recipe's system message among them, come from the engine
  that serves it (`common/auster-engine:518`); whether they ride in `/` or in `/props` is read at the build, since with the page from one Mac and `/props` from the other it decides whose system message a passed question carries.
- **The page sends the whole conversation with each question** (`answer-quality.md`, section 1), so any engine can carry one
  on.
- **The door judges and dates a chat body in one step** (`chatBody`, `door/engine.go:249` to `278`, the date added at
  `:269` to `271`), and passes every top-level key on, `id_slot` among them; the engine answers with `cached_tokens`
  (llama.cpp's server at `b12359`, read in its source: `server-context.cpp:5406`, `server-task.cpp:362`).
- **A client that is not a browser sends `Authorization: Bearer`** and needs no `Origin` (`docs/api.md`, section 5). Auster's
  own probe is such a client, a device of the household account with a mark (`door/records.go:139`; `front-door.md`,
  section 8).
- **The app trusts a Mac by the fingerprint of the front door's key,** carried in the codes, and needs no authority
  (`front-door.md`, section 6, way D; `phone/Auster/Model.swift:95` to `102`). The key stays the same when the certificate
  is renewed (FD4).
- **A device belongs to one Mac.** A code from another Mac asks first, and on Go on the device's cookies and stored
  conversations are cleared (`phone-app.md`, section 5; `app-store.md`, AS15, decided 2026-12-17).
- **The Mac's given name reaches paired devices only,** as `mac` in `whoami` (`door/routes.go:232` to `241`, `macName` at
  `294`), as a label and never to find a Mac. The app's help says: "What you write goes to that Mac and no further."
  (`phone/Auster/Settings.swift:157`).
- **A pairing code** is 32 hex characters, good once and for five minutes while `auster pair` runs (`docs/api.md`, section
  4), taken by rename (`takeCode`, `door/records.go:205`), with tries limited by address (`door/main.go:168`). A code record
  names an account, a label, a session and an end (`door/records.go:166` to `186`), and nothing says what it is for.
- **Today's `auster` lists only household and person accounts** (`common/auster:2112`) and the devices of listed accounts
  (`:2144` to `2145`).
- **Read in sources for this plan's check, 2026-12-17:**
  - **MNM2 settled:** Go 1.27.4 on macOS, built with `CGO_ENABLED=0` (`tools/build-frontdoor:43`), resolves names through
    libSystem's `getaddrinfo` without cgo (`net/cgo_unix.go:10`, `net/conf.go:176` to `181`, `net/cgo_unix_syscall.go`), so
    `.local` names resolve as macOS resolves them. This holds while no `netgo` tag or `GODEBUG=netdns=go` is added.
  - **MNM7 settled for the source:** llama.cpp's server at `b12359` logs request bodies only at debug, with that logger not
    installed (`server-http.cpp:73` to `74`, `268`), and writes prompts to disk only with a setting Auster's launch line does
    not give (`server-context.cpp:5369` to `5373`). One real log is still to be read.
  - **Apple's TN3179** (local network privacy, read through the page's data, revised to 2026-10-06): on macOS from 15; an
    outgoing TCP connection to the local network needs the permission, a listener does not; a daemon started by launchd is
    allowed without asking, and "the exception for daemons doesn't apply to agents"; code signed ad hoc is tracked
    unreliably, and the main program's UUID is part of its identity. Auster's front door is a launch agent today
    (`common/auster:714` to `721`); a later version makes its jobs daemons with `UserName` (`start-with-mac.md`).
- **The two Macs' builds differ.** On the 32 GB Mac a person has 8,192 tokens and the build sees photos; the 64 GB Mac's
  build has more room for a conversation and sees none (`photos.md`, its opening and VD8; `answer-quality.md`, section 1).

## 3. What was weighed

| | Shape | What it would take | Found |
|---|---|---|---|
| A | **Questions passed from one front door to the other** | A link between two front doors, by the pairing a phone uses; a second target for the route that exists | **Proposed.** No change to accounts, history, pairing or the page. Each Mac goes on working alone if the other is gone. It does nothing when a person's own Mac is off (section 7) |
| B | **One model split across Macs** (`docs/concept.md`, `brain-cluster`: "Multi-Mac MLX distributed for >512GB aggregate", for households with two large Macs) | With Auster's engine, llama.cpp's RPC server on the second Mac and `--rpc` on the first | Not for now. llama.cpp's own page says of it: "the functionality is fragile and insecure. **Never run the RPC server on an open network or in a sensitive environment!**", and names no authentication or encryption (`tools/rpc/README.md`, read 2026-12-17). A split model is away whenever either Mac steps aside, which is the opposite of what the owner asked on 2026-12-15. What 64 and 32 GB together could run, and how fast over a home network, is not measured. The MLX way is unverified: not read. It stays `brain-cluster`, later |
| C | **Devices paired with the house,** each device knowing every Mac and choosing | A credential good on both Macs, so accounts shared or copied; the app holding two Macs; the chat page's storage, which is filed by web address (`own-address.md`, section 1), split in two or moved | Larger, and it reopens AS15 and the history plan's one store. It is what would cover a Mac that is off. Later (section 15) |
| D | **One set of accounts and history for the house,** kept across its Austers (`docs/concept.md`, "a shared operational database") | Copies kept in step between Macs that are not always both on; a rule for two changes made apart | Largest. Nothing in A stands in its way |
| E | **Nothing between Macs; the app offers the other Mac** when one is busy | The app paired with two Macs | The person would hold two sets of conversations and choose a Mac by hand. It needs C's app work and gives less |

A is the brief's guess, and the reading bears it out. It is also the shape `answer-quality.md` set down on 2026-12-15: "the
two Macs paired with each other, over the same encryption and credentials a phone uses", the first Mac keeping what it
knows of a person, "so the second stores nothing".

## 4. What it does

1. **Two Macs are joined once,** by a short code shown at one and typed at the other, with a yes at each screen and a number
   compared before the first Mac makes anything (section 5).
2. **While a Mac's own engine is away, its front door asks the other Mac for the model's part alone:** `/props`,
   `/v1/models` and the question, with the answer as it streams. The page, its files and `/health` still come from the
   person's own Mac (section 6). When its engine is back, the next request is its own again. Nobody types anything.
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

**Who says yes: whoever is at each Mac,** which is who the admin is today (`front-door.md`, section 8). Where two people run
the two Macs, each says yes for their own Mac's people, and either can end it alone.

**The way recommended (MN3, (a3)): six digits carried between the Macs, and nothing else typed.** The owner, 2026-12-17,
of the 16-character code the fold had reached: "sixteen characters is not user friendly especially if the user is 9". So
no code is shown or typed. The person compares a short number, which a child can do, and the order of the exchange is what
keeps a stranger out: it has the shape of Bluetooth's numeric comparison (each side's random number fixed before the
other's is seen, then a short number checked by a person on both sides).

1. **At the first Mac, `auster join`.** It says what joining means (the words below) and asks. On a yes the running front
   door takes one joining, for ten minutes, and the command says to go to the other Mac. It shows no code.
2. **At the second Mac, `auster join`.** It says the same words and asks. On a yes it runs the front door's program once,
   as a command (`frontdoor join`), which asks each Auster announced on the home network (`_auster._tcp`; only an address
   of the form `auster-` and six characters, `.local`, with a port in range) whether it is waiting to join. Each answers
   one of three: not waiting, waiting, or taken by another Mac's try. **Exactly one must be waiting and none taken:** with
   none waiting, more than one, or any taken, it says so and sends nothing more. One run of the command makes one exchange,
   with no second try inside it; the code, the credential and the numbers are never in its arguments or its environment,
   which other accounts on the Mac can list. The question and the request in step 3 are under the same limiter as
   `POST /pair` (`door/routes.go:367`).
3. **The exchange, in an order that lets neither side choose the digits.** Over TLS to the waiting Mac, the second Mac
   sends its own front door's key fingerprint, a code of the joining's kind for the first Mac to pair back with (`use join`
   in the code's record, which `POST /pair` refuses, new code in `pair`; its record ends at ten minutes whatever happens to
   the command), and the SHA-256 of a random number it keeps back. The first Mac takes this one request and refuses any
   later one, even when this one goes no further, and only then makes a random number of its own and answers with it. The
   second Mac then sends the number it kept back, and the first Mac checks it against the hash; a number that does not
   match, or none, ends the joining. **Nine digits** are made from the first Mac's key as the second Mac met it in the TLS
   handshake, the second Mac's fingerprint, and both random numbers, each of 32 bytes: six to carry to the first Mac, and
   three to carry back. Someone between the Macs runs two exchanges, one with each; since each number was fixed before the
   other side's was seen, their two sets of digits match one time in a million.
4. **The second Mac shows the six digits; the first Mac asks for them.** The second Mac says to go to the first Mac and
   type them there, then come back with the three it gives. The first Mac asks for the six only once the number has been
   checked against its hash: three tries, counted in the running door's record (so that a second `auster join` gives no
   three more), and nothing made until they are this joining's. A stranger who asked the first Mac first gains nothing: the
   real second Mac, told the first is taken, shows no digits, so there is nothing to type.
5. **On the right six digits,** in this order: (i) the first Mac's front door pairs back with the second Mac by the code
   it was sent, at the address the request gave (held to the same form as step 2, and dialled only now), over a connection
   that checks the key whose fingerprint made the digits; (ii) it makes the second Mac's device and writes its own
   `door/peer`, marked waiting until a time ten minutes from the start; (iii) it answers the second Mac's request, which
   the second Mac's command has held open, with the credential, and **shows the last three digits as it made them itself,**
   saying to type them at the second Mac; (iv) **the second Mac asks for the three digits the first Mac now shows,** one
   try, since only the person can carry word that the first Mac really took the six; a yes is not asked, because a yes can
   be said by habit; (v) on the right three, the second Mac's command writes its own `door/peer`, and asks the first Mac's
   `/auster/v1/peer` once; (vi) that first look clears the first Mac's mark, and only then does each say "Joined", naming
   the other Mac by the name it read from the other's `/auster/v1/peer`. The name passes `macName`'s rule
   (`door/routes.go:294`) before it is written to `door/peer-state`, since bash prints it, and is never taken as a check of
   anything. **A `peer`-marked device is good only while `door/peer` names its id,** so the device made at the second Mac
   from its code answers nothing until (v), and there is no mark on it to clear. The front door passes nothing to a peer
   whose `door/peer` is still marked waiting. A step that fails undoes the ones before it: the first Mac deletes its
   `door/peer` and the device, and answers the second Mac's held request with a refusal if it is still open; if it is not,
   it tells the second Mac it is ended. If the second Mac's one look at (v) fails, it deletes its `door/peer` and the
   device and says nothing was joined; its command, ending without (v), deletes the device made from its code. The front
   door, when it starts and each minute, undoes a waiting `door/peer` past its time, so that a crash of the first Mac's
   door leaves no half joining live.
6. **A refusal, three wrong tries of the six, wrong digits or Return at the second Mac, or the ten minutes ending, makes
   nothing on either Mac:** the second Mac's code and any device made from it are removed. `auster join` and
   `auster join --end`, when they start, remove a `peer`-marked device that has no `door/peer`, and a `door/peer` whose
   device is gone or still marked waiting after its time, so that a crash at any point is cleaned by the next command or
   the front door's own minute.

**This exchange is the plan's own design, and is checked again by a security reader before it is built** (section 16, and
the build's own `check it`). Its pieces are in Go's standard library. The other ways stay open to the owner: (a) the long
line of the draft (address, code and fingerprint, about 110 characters) pasted between the Macs; (a2) a 16-character code
shown at the first Mac and typed at the second, which saves the walk back and which the owner ruled out; and (c) waiting
for the Mac window's button. **Bluetooth's passkey entry was weighed and not taken:** six digits shown at the second Mac and
typed at the first, then twenty short rounds in which each Mac proves it knows them, would save the walk back.
But there the digits are a secret, and digits left on a screen from an earlier try would let a stranger who asks first in:
the fault the security read had just found. The way above is stronger than Bluetooth's numeric comparison, which asks only
for a yes at each side: here each side's yes is digits typed. A walk fewer needs a secret, and a secret on a screen is what the first security read found used against it. The fold's read found that the first fold's secret code let someone who saw it become the
second Mac's peer; digits that neither side can choose, checked by a person at both Macs, have no secret to see.

**Counted on paper, the recommended way is about eight actions:** open Terminal and type `auster join` at the first Mac;
read and say yes; go to the second Mac, open Terminal and type `auster join`; read and say yes; go back to the first Mac and
type the six digits; go back to the second Mac and type the three the first Mac gives. Nine digits typed in two
turns, nothing copied, no code to read. **How MNM4 counts:** each command typed, each question read and answered, each
walk between the Macs and each number typed is one action, which gives eight here; reading the words before a yes is part
of the yes. The draft's
line was nine to eleven actions with a copy and a five-minute clock across two rooms. MNM4 counts it with someone who did
not write it.

**The words, at both screens, before the yes:** "Joining lets each Mac answer for the other while the other is busy with
another program. Questions asked of this Mac may then be answered on the other one, and whoever runs Auster there could read
them. Nothing is copied: each Mac keeps its own people, devices and conversations. It does not help while a Mac is off or
asleep. Join only a Mac in your own home. Either Mac can end it with `auster join --end`."

**What the commands say:**

| When | Words |
|---|---|
| The first Mac, waiting | "Now run `auster join` on the other Mac. This Mac waits for it for ten minutes." |
| The second Mac, the digits shown | "This Mac's six digits are 482 117. Go to the first Mac and type them there, then come back here with the three digits it gives you." |
| The first Mac, asked | "Another Mac has asked to join. Type the six digits it shows, or press Return to refuse:" |
| Wrong digits | "Those aren't the digits of this joining. Type them again, or press Return to refuse." After the third: "Nothing was joined." |
| The first Mac, the digits right | "The digits are right. Now go back to the other Mac and type 905 there; the joining is made when you do." |
| The second Mac, asking, once the first Mac's answer arrives | "Type the three digits the first Mac shows now. If it shows none, or said anything else, press Return: nothing will be joined." |
| The first Mac, the other's try not finished | "The other Mac's try did not finish. Nothing was joined. Run `auster join` again here, then at the other Mac." |
| The second Mac, told the first refused | "The first Mac refused, or the digits were wrong three times. Nothing was joined." |
| The second Mac, the three digits wrong | "Those aren't the digits the first Mac gave. Nothing was joined. Run `auster join` again at the first Mac." |
| Done, at the second Mac | "Joined with Kitchen iMac. When this Mac is busy, Kitchen iMac answers, and the other way round. `auster status` shows it." |
| Done, at the first Mac, once the other's first look arrives | "Joined with Office Mac. When this Mac is busy, Office Mac answers, and the other way round. `auster status` shows it." |
| The time ran out | "Nothing was joined in the ten minutes. Run `auster join` again at the first Mac." |
| The first Mac is answering another try | "The first Mac is already taken by another Mac's try, not this one's. Go to the first Mac now and press Return there to refuse it; then start again." |
| No Mac waiting | "No Mac on this network is waiting to join. Check that `auster join` is waiting at the other Mac, and that both Macs are on the home network." With a Mac that answered as an older Auster: "… A Mac with an older Auster can't join: run `auster update` there." |
| More than one Mac waiting | "More than one Mac on this network is waiting to join, so this Mac joins neither. Press Return at the Macs you don't mean to join, and try again." |
| Already joined | "This Mac is already joined with Office Mac. Auster joins two Macs. End that first with `auster join --end`." |
| A no | "Nothing was changed." |
| `--end` | "Ended. This Mac and Office Mac no longer answer for each other. Nothing else changed on either." With the other away: "Ended here. Office Mac wasn't reachable; it will find out at its next try." |
| `--end`, not joined | "This Mac isn't joined with another Mac. Nothing was changed." |

**Ending it: `auster join --end`,** at either Mac (MN14 holds the name). It tells the other Mac first, with the peer
credential, and then deletes what this Mac holds of the other: `door/peer`, and the device it made for the other. The telling is
made by the front door's program run once as a command (`frontdoor join --end`), as the joining is; bash has no pinned
client of its own. A Mac that is told deletes the other's device and its own `door/peer`, and keeps `door/peer-state`
saying the other Mac ended it, so that `auster status` says so until `auster join --end` there clears it. A Mac that
was not told finds its credential refused at its next try, stops asking, and says the same. `auster device revoke` refuses the peer's device and says to use `auster join --end`, so that half a joining is
never left. `auster remove` ends a joining first.

**What each Mac keeps.** `door/peer`, one record, written by the front door's program (the running door at the first Mac,
the one command at the second) and deleted by bash at the end: the other Mac's address, port and key fingerprint, the
credential it was given (kept as it is, as `door/probe` is, since this Mac must present it), and the id of the device made
here for it. **That device is the household account's, marked `peer`,** as the probe's is marked `probe`
(`door/records.go:139`), with `reach network`. So today's `auster device list` and `revoke` see it, history (which the
household account has none of, HD3) never opens to it, and no band of `children.md` is applied to it at the Mac it reaches. In `auster device list` it reads as the joined Mac, by name, and `auster device rename` refuses it as `revoke` does; older programs list it as a device with no label.
`auster pair` never makes a device with that mark. The program keeps the joining's state for `status` and the check job in a
record of its own, `door/peer-state`, rewritten whole: when the other Mac last answered, its name, and whether it is at
another version or ended the joining.

**`auster status`** gains a line on each Mac:

| State | Words |
|---|---|
| Not joined | No line at all |
| Joined | "Joined with Office Mac. It answered at the last try." |
| Away | "Joined with Office Mac. It hasn't answered since 3 January; it may be off or asleep." After 14 days: "… If Office Mac is gone for good, run `auster join --end`." |
| Ended there | "Office Mac ended the joining. Run `auster join --end` here to clear it." |
| Another version | "Office Mac runs another version of Auster, so the two can't answer for each other until they match. Run `auster update` on both." |
| Refused by macOS | "This Mac isn't allowed to reach Office Mac on the home network." with what MNM1 finds the household can do |

## 6. Which Mac answers, and what the person sees

**The rule, for the first build (MN6): a Mac's own engine answers whenever it takes the connection.** Only when the
connection to it cannot be made (a dial error, never a rewrite's error or an answer the engine gave) does the front door
look to the other Mac. That is the moment it already reads why (`door/engine.go:77` to `92`).

**What goes over, and what never does.**
- **Over:** `/props`, `/v1/models`, the chat request, all with the peer credential. The chat body goes as this Mac judged
  it and before this Mac's date line (`chatBody` is split in two: judge, then date; the undated body rides with the
  request), since the other Mac adds its own.
- **No kept answers across Macs in the first build:** a passed chat request goes without `X-Conversation-Id`, so the other
  Mac keeps no answer for it, and the lookup and pick-up of kept answers stay this Mac's. A passed answer is lost if the
  phone leaves in the middle of it (MN15).
- **Never over:** the page and its files, and `/health`. While its engine is away, this Mac serves the page its own engine
  last served, from a copy it keeps (`door/page/`; history's own rewrite of `/` applies to it as to any, `history.md`, section 5). The copy holds each
  file as the engine gives it uncompressed, fetched by the door itself when `serving` changes and not taken from what devices
  happened to ask; it is served with the headers the engine's page gets (`Content-Security-Policy` among them,
  `door/engine.go:352` to `354`), and is cleared when `serving` changes. It and answers `/health` itself from its last look at the
  other Mac (section 9). So no script from the other Mac ever runs in this Mac's origin on a device, and an unauthenticated
  `/health` never makes this Mac call the other.
- **Never a question that came from a peer.** A request with a peer's credential is answered by that Mac's own engine or
  refused, on every path; it is not sent back or onward, so two busy Macs cannot hand a question to and fro.
- **Never a background job of the Mac's own** (`summaries.md`): the second target is for a device's request alone.
- **Not, in the first build, a question from an account with an age band** (`children.md`): the band's words were measured
  with this Mac's model and not the other's. Such an account reads today's busy words (MN16).
- **No summaries block** (`summaries.md`, section 10) goes with a passed question in the first build.

| The person's own Mac | The other Mac | Who answers | What the person reads in the app |
|---|---|---|---|
| Engine answering | any state | Their own | Nothing new |
| Stepped aside for another program (`no-room`) | Engine answering | The other | "Kitchen iMac is busy, so Office Mac is answering." |
| Engine gone for another reason while the front door is up (a fault, a restart, an update's switch) | Engine answering | The other | "Office Mac is answering for Kitchen iMac." |
| Engine away | Away too, off, asleep, unreachable, unjoined, or at another version (section 9) | Nobody | Today's words for their own Mac, unchanged |
| Engine loading (it takes the connection and answers 503 itself) | any | Their own, once loaded | "Auster is starting on your Mac", as today. This is the end of every evening's handover: a known rough edge of the first build (MN6, (a2)) |
| All of the engine's places taken (busy with other people's questions) | any | Their own; the question waits, as today | Nothing new. Not in the first build: the front door cannot see it (`/slots` is refused, `docs/api.md`, section 6) |
| Front door down, or the Mac off or asleep | any | Nobody | "Can't reach your Mac", as today (section 7) |

**The other Mac puts its own people first.** It steps aside for its own programs as before, and then both are busy. Its
front door lets the peer have one question in flight at a time; a second gets today's busy answer (MN11).

**The smaller Mac's limits apply while it answers.** A long conversation from the 64 GB Mac may not fit the 8,192 tokens a
person has on the 32 GB Mac. Auster's own sentence stands in for the engine's refusal: "This conversation is too long for
Office Mac. It can go on when Kitchen iMac is free." MNM5 reads how the page shows it.

**What changes with the Mac while it answers:** the model, so the quality; the room for a conversation; and whether photos
can be sent, since the page takes that from `/props`, which comes from the Mac that is answering. The front door of the
person's own Mac still judges every chat body first (`door/routes.go:248` to `266`), and the other Mac's front door judges
it again; a refusal of the other Mac's door, such as a newer rule for photos, is shown in its own words.

**The person sees, and does not choose (MN8).** Inside the house rules choose for now (`agents-and-escalation.md`, AE19).
- `whoami` gains `answering` (the other Mac's given name) and `why` (`no_room` or `away`). Both are present while the door's last
  try of its own engine was a dial error (`/health` is such a try) and its last look at the other Mac was good, and are gone
  from the first request its own engine takes. The name
  passes `macName`'s rule (`door/routes.go:294`) on the person's own Mac before it is given.
- `/health`, which this Mac answers itself while its engine is away, carries `Auster-Answered-By: other` with 200 while the
  other Mac can answer, and today's 503 when it cannot. The app reads the header at 200, which is new.
- **Which line:** `why` `no_room` gives the first line of the table, `away` the second. With no name: "Your Mac is busy, so
  another Mac is answering." and "Another Mac is answering for your Mac."
- **The app's help and Settings say it once joined.** When `whoami` has carried `answering`, the help's sentence
  (`Settings.swift:157`) reads: "Auster is a chat with an AI that runs on a Mac in your home. Your home has two Macs with
  Auster, and when yours is busy the other one answers. What you write goes to those Macs and no further." and the Settings'
  Mac row gains "Also answers" with the other Mac's name.
- A browser on the chat page reads no line: the page is the engine's (promise 3). Nothing is written into the conversation,
  since the page sends the conversation to the model again.

**Later routes on the same link** (a line each in section 15): a photo to the Mac whose build sees; a conversation too long
for one Mac to the one with more room; the larger model when the person asks for a better answer. Each is a rule that needs
no model, each needs its own words, and the last is `answer-quality.md`'s to order.

## 7. Accounts and history; a Mac that is off; two Austers already in use

**Devices pair with one Mac (MN4),** as today. That Mac is the person's own: it holds their account, their devices'
records and, once built, their history. The other Mac never learns who asked: every passed question arrives as the one peer
device.

**History is unchanged.** Its paths are the front door's own and need no engine (`history.md`, section 5, "The paths"), so a
person's history carries between their devices while the other Mac answers; the page they run is their own Mac's, with its
own history line. The other Mac's store gets nothing: the peer's device is the household account's, which has no history.

**When a person's own Mac is off, asleep or its front door is down, nothing answers them.** Joining does not change that,
and the plan says so plainly: the first build covers a busy Mac, not an absent one. Three things keep it rare. The front
door stays up while the engine steps aside (`give-way.md`). The engine's job keeps the Mac awake while the engine runs, if
the household said yes (`common/auster-engine:497` to `499`); the job starts that after its wait for room
(`common/auster-engine:464`), so whether a Mac whose engine is waiting can fall asleep is `give-way.md`'s to measure (its
list, not this plan's). And a later version brings Auster back after a restart whoever logs in (`start-with-mac.md`). The guide's
advice: pair each person's devices with the Mac that stays on. Covering an absent Mac needs shape C, later.

**Two Austers already in use are joined as they are, and nothing is merged (MN5).** No account, device, credential or
conversation moves, so nobody's conversations can be lost by joining, and ending the joining leaves both as they were
before it. A person with devices on both Macs has two accounts and two histories, before and after. Bringing them together
is not offered here: moving a device to the other Mac is today's pairing, which clears what the device holds (AS15), and a
person's history moved from one Mac's store to the other's is a line in section 15. Joining is refused only where it cannot
be made safely: a third Mac (MN10), a Mac that is already joined, or more than one Mac waiting at once.

## 8. Trust between the Macs, and what someone on the home network gains

**Keys.** Each Mac trusts the other by the SHA-256 of its front door's public key, as the app does (`docs/api.md`, section
4), proved at the joining and kept in `door/peer`. The connection checks the leaf's key against it during the handshake,
with no authority consulted; a connection whose key differs is closed before anything is sent.

**The certificate authorities are not used and not changed.** Neither Mac adds the other's root to anything, nothing is
cross-signed, and no new certificate is made. The constraint to `.local` names (FD13) stands as it is.

**The credential** each Mac holds for the other is a device credential like any other: 64 hex characters, kept by the other
Mac only as a hash, revoked by ending the joining. It sits in `door/`, mode 0600, which is left out of Time Machine
(`docs/conventions.md`, section 1). It is bound to nothing else: a copy of `door/peer` works from any machine on the network
until the joining is ended. Requiring the other Mac's own key as a client certificate for the peer's device is a line in
section 15.

**What a peer's credential may ask:** `/props`, `/v1/models`, the chat, one new path of the front door's own that says
what this Mac serves (section 9), and the telling that the joining is ended. It may not pair, may not read or write history, gets no page, and is not passed on
(section 6). `/auster/v1/peer` answers a peer's credential alone: an ordinary device's, the probe's, and none are refused.

**What the other Mac holds of a passed question.** Its engine has it in memory while it answers, and may keep it in its
store of earlier conversations, in ordinary memory, until it is pushed out or the engine restarts (`--cache-ram`,
`common/auster-engine:536`; `give-way.md`, GW12); ending the joining clears none of it. Its front door writes none of it, and
its engine's log holds no text at the level Auster runs it (section 2). Whoever runs Auster on that Mac could read what its
engine holds, and the joining's words say so (MN2).

**The engine's shared memory, said plainly.** Every device the other Mac serves shares its engine's slots and store with the
passed questions, and today a device can learn, from `cached_tokens` and by naming a slot, whether a guessed opening matches
what the engine holds. The peer's credential gives the first Mac's devices the same probe at the second. **So before this
plan is built, the front door removes `cached_tokens`, the prompt's side of `timings` (the writing speed stays, which Auster's own server check reads through the door) and the progress object's `cache` from what it passes back,
and drops `id_slot` and `cache_prompt` from what it is sent** (the same fix `summaries.md`, section 6, requires; the time to
the first word still hints, far less). Until it lands, MN2's words would understate who can learn a passed question.

**Someone on the home network who has no credential:**

| What they try | What they gain |
|---|---|
| Listen | Nothing new. The Macs speak TLS to each other. That an Auster exists at an address is already announced |
| Answer in the other Mac's name, or take its address | No question. The key does not match, so nothing is sent, and the busy Mac says what it says today. They can stop the passing, as they can stop a phone reaching a Mac today |
| See either screen | Nothing. The digits are no secret: they say only whether both Macs saw the same exchange, and each joining makes new ones |
| Answer the second Mac in the first Mac's name | Beside the real first Mac, the second Mac sees two waiting and joins neither. With the real one hidden from it, or its joining ended by a number that did not match, the second Mac shows digits of the exchange with them, which the first Mac cannot take; the first Mac shows no three digits, so the second Mac has nothing to be given, and the device made from its code never answered |
| Stand between the Macs during the joining | Nothing, but one time in a million: each Mac's number was fixed before the other side's was seen, so the digits at the two Macs differ, the first Mac refuses them and shows no three, and the second Mac is given none |
| Ask the first Mac to join, in the second Mac's place | No joining: the first Mac asks for digits, which are made with a number it chose after their request and so cannot be steered to match digits seen earlier; the real second Mac shows none, only that the first Mac is answering another try. They can stop a joining, as they can stop the passing |
| Ask `/health` | Whether this Mac's own engine or the other Mac is answering (`Auster-Answered-By: other`), so that a second Auster is joined. As today for a heavy program (`give-way.md`, GW8). Never a name |

**Someone who has one Mac's account** (the person who installed Auster there, or whoever took that account over) gains what
that Mac may ask: answers from the other Mac's model, one question at a time. They gain none of the other Mac's people,
devices, history or keys, and no way to run code on the other Mac's people's devices, since no page crosses. They already
hold everything of their own Mac.

**A Mac restored from a backup** has a new `door/`, so a new key and no `door/peer`. The other Mac's next try meets another
key, sends nothing, and says the joining has to be made again. **A Mac erased, sold or given away** never answers: `status`
says since when, and after 14 days suggests ending; the guide is to say to end the joining before a Mac leaves the house. A
Mac copied by Migration Assistant would give two Macs one key and one credential; the guide is to say to end the joining
before migrating.

## 9. Auster at different versions on the two Macs

**Each Mac updates itself, as today.** Nothing updates both, and nothing makes one wait for the other.

**Passing happens only between Macs whose engines are the same build.** The page each device runs is its own Mac's
(section 6), but the answers it reads come from the other: the same engine build gives the same shape of `/props`, the same answers'
shape and the same page database version (`history.md`, section 5: 20 for `b12359`). The check: the new path
`GET /auster/v1/peer` answers the API version, the engine's id (the third field of the build line of `builds/<recipe>/serving`, an `e` and twelve characters from the
registry, `common/auster-engine:175`), its own given name, and whether its engine is answering. A Mac passes a request only when the
API version and the engine's id are its own and the look says the engine answers. It looks once a minute while joined,
from a worker of its own and not on a device's request, and again after any failure; a failure holds passing off for thirty
seconds. Neither look counts as a device's question at the other Mac (`summaries.md`, section 7).

**Otherwise nothing is passed, and it is said.** `auster status`, as section 5's table gives it. The check job notifies
once, when it has found the versions apart at two runs, with no name or address: "This Mac and the other Mac with Auster run
different versions, so they can't answer for each other. Update both."

**During an update of one Mac** the other can answer while the first Mac's engine is switched, as long as its front door is
up and the engines still match; once the updated Mac serves a new engine, passing stops until the other is updated too. The
update's own test of a new build is not passed anywhere, nor is the check job's probe through the loopback listener: a probe
answered by the other Mac would report a healthy server.

**Auster's own routes are versioned already** (`Auster-API-Version`, `door/routes.go:20`, `55`). The joining and the new path
come under `/auster/v1/`. A Mac that does not know them answers 401 as for any path not passed (`docs/api.md`, section 8);
a Mac that knows the path and is not waiting answers 409, and one whose one request is taken answers 409 with `taken`. When no Mac is waiting and one answered 401, `auster join`
says that a Mac may need a newer Auster. A passed answer carries this Mac's own
`Auster-API-Version`, once.

## 10. What changes

- **`door/`:**
  - **A second target for `engine.pass`,** in a file of its own (`door/peer.go`): on a dial error to the engine, for a
    device's request on the passed paths, when `door/peer` reads, the last look was good and the request did not come from a
    peer, the request goes to the other Mac's front door with this Mac's peer credential, over TLS with the leaf's key
    checked during the handshake, the undated body and no `X-Conversation-Id`. A second reverse proxy, with its own client,
    whose rewrite deletes the duplicated `Auster-API-Version` and does not reuse `e.rewrite` (its renaming of models would
    give the other Mac's model this Mac's recipe).
  - The existing guard on a revoked device covers the second target, since it wraps the writer and the request's context.
  - A connection to the other Mac that is not made within two seconds counts as a failure, and it is not tried again for
    thirty.
  - **The page's copy,** `door/page/`, and `/health` answered from the look while the engine is away (section 6). The loopback listener's `/health` then says 200 too, which `auster open` waits on (`common/auster:2858`), as wanted; the check job and `status` ask the engine's own port (`common/auster-check:465`, `common/auster:1062`), so they are not misled.
  - The peer's one question in flight (MN11); the refusal of every passed path to a peer's own request.
  - `chatBody` split into judging and dating.
  - The joining: `frontdoor join` as a one-time command, the running door's side of the joining (the one request, its random number made after the hash arrives, the hash checked, the digits) and of the pairing back, the
    join code's kind, `/auster/v1/peer`, `door/peer-state`, `whoami`'s `answering` and `why`, and the header.
  - New flags, so that tests need no network: where `door/peer` is, a file of addresses in place of the name's lookup (as
    `--addresses` is today, `door/main.go:118`), and the waits and the look's interval.
- **`common/auster`:** `auster join` (which reads the six digits from the running door's record of the joining), `auster join --end`, `status`'s lines, `device revoke` refusing a peer's device,
  `auster remove` ending a joining first. `common/auster-check`: the notification of section 9. `door/peer` and
  `door/peer-state` under the rule of two writers (`door/records.go:3` to `6`).
- **`phone/`:** the line in both forms and with no name, the help's sentence and the Settings row once joined, the header
  read at 200. No change to pairing or storage. A new version for the App Store, on the owner's yes.
- **`docs/api.md`:** the header, `answering` and `why`, and a sentence that a client needs nothing new. The joining's
  requests are between Austers and are described there as such.
- **The guide:** a page "Two Macs in one house": what it does, in the app's own sentence; what it does not (a Mac that is
  off, a browser gets no line, two histories stay two, a child's account is not passed); who can read what; "pair each
  person's devices with the Mac that stays on"; that answers may be shorter or less good while the smaller Mac answers; the
  joining in its counted steps, and ending it, before a Mac leaves the house or is migrated.

## 11. Measurements

| | What | Needs | What its answer changes |
|---|---|---|---|
| MNM1 | Whether macOS lets the front door, under the job form that ships with this plan (`start-with-mac.md`'s daemons with `UserName`, if built first; else today's agent) and signed as `tools/build-frontdoor` signs it, connect to the other Mac; in both directions; and again after the program is rebuilt, since its identity rests on the program's UUID. The throwaway program is started only as the shipped job starts the door (`common/auster-door:358`), never from Terminal or a session's shell: macOS credits a program started there to the app that started it, which may already hold the permission, so a pass would prove nothing (a sibling project measured this for another permission). macOS's own log is read for when a question was put and answered, beside what the owner sees. The committed program's ad hoc signature carries the identifier `a.out` (`codesign -dv common/frontdoor`), not its file's name as `tools/build-frontdoor:12` says; that comment is corrected with the build, and MNM1 says whether the identifier matters. If refused, what error the door sees, so that `status` can say it in its own sentence | Both Macs, a throwaway program built and started as the front door is, and the owner at the screen if macOS asks. In a session that already has both Macs | **Refused, or asked again at every update: the plan waits for the signed app with the jobs inside it (`mac-app.md`).** Allowed: it stands alone |
| MNM2 | Settled by Go's source (section 2). One real lookup of the other Mac's `.local` name is read in MNM8 | — | — |
| MNM3 | The time from a question to its first word when it is passed, beside the same question asked of the other Mac directly | Both Macs, a loaded model on one | More than about a second added: the connection to the other Mac is kept open between questions |
| MNM4 | The joining done by someone who did not write it, from the screens' words alone; counted actions and minutes | Both Macs, a person of the household | Over the owner's number (MN3): joining waits for the Mac window's button |
| MNM5 | What the page shows for Auster's sentence when the other Mac refuses a conversation as too long | A loaded model on the 32 GB Mac, a browser or the simulator | The page hangs or hides it: Auster's sentence takes another form the page shows |
| MNM7 | One real log of the other Mac's engine after passed questions, read for text (the source says none, section 2) | A loaded model | It holds text: the joining's words say so, or the engine's logging is turned down |
| MNM8 | The real case: a game opened on the 64 GB Mac while a phone paired with it asks; the 32 GB Mac answers; the game is closed; the 64 GB Mac answers again. Then the other way round. Then the joining ended and the game opened again: the phone reads its own Mac's busy words. Then one Mac updated: `status` says another version; both updated: passing again | Both Macs, a phone, the owner, about fifteen minutes | It is exit criterion 3 |

## 12. Tests

**Without two real Macs:** two front doors on one machine, each with a data root, an authority, a `.local` name and a stub
engine of its own, as the front door's tests already run one (`tests/door-helpers.sh`: `door_fixture`, `engine_up`,
`door_up`; `tests/stub-engine.pl`). The helpers hold one of each today, in single variables, and their cleanup stops only the
last (`tests/door-helpers.sh:37` to `43`); they gain `door_use a|b|c`, which switches the whole set (pids, files, `DNAME`,
cleanup), so that a third front door can stand in for an impostor. Each front door finds the other's name through the file
of addresses, both at `127.0.0.1` with their own ports. A stub engine is "away" as `tests/t267-door-no-room.sh` makes it:
stopped, with `code no-room` of this boot in `builds/<recipe>/start` and `--boot` passed to the door; the helpers gain
`engine_away`. Two homes are needed for the two `auster join`s, and the first runs in the background while the second is fed
its answers. No test needs the network, a model or a second Mac.

**What a front door sends is read at a TLS recorder,** never at the other Mac's stub: the other front door strips
`Authorization` and `Cookie` before its engine (`door/engine.go:70` to `75`), and an impostor door refuses an unknown
credential before its stub, so a stub's empty record proves nothing. The recorder is a listener with a key the test chooses,
which completes the handshake and writes every byte it receives (the stub gains a TLS mode with macOS's own perl and
`IO::Socket::SSL`, or `/usr/bin/openssl s_server`). A listener that accepts and stays silent, counting its accepts, stands in
for a Mac that answers nothing.

Each row becomes one test file, numbered at the build from the next free number; its mutants are `tests/mutants/T<n><letter>`
and the app's `phone/mutants/<test>-<letter>`. Each mutant is applied to the source and seen red.

| What the test checks | Mutants that must turn it red |
|---|---|
| **A passed question.** Engine A away, B up: a streamed question to front door A is answered with B's stub's chunks; at a recorder with B's key, A sent the peer credential and nothing else of the device's (no cookie, no device credential), the body with no date line and no `X-Conversation-Id`; `/props` and `/v1/models` come from B; `/` and the page's files come from A's copy and nothing of them reaches B; the answer has one `Auster-API-Version`; the page from the copy carries the same `Content-Security-Policy`, and a file never asked before is served. Engine A started again: the next question reaches A's stub and none reaches B. The recorder half and the real-B half are two runs | (a) the other Mac asked while this Mac's engine answers; (b) the device's own credential sent on; (c) page files passed; (d) the date line left in; (e) `X-Conversation-Id` passed; (f) two `Auster-API-Version`; (g) the copy served without the policy |
| **Only a dial error.** With A's engine up and its rewrite made to fail, nothing reaches B; with A's engine loading (the stub's 503), nothing reaches B and the app's words are "starting" | (a) any error of the proxy passed; (b) the engine's own 503 passed |
| **Only a joined Mac, by its key.** A recorder with another key at B's address: zero bytes of application data reach it, and A answers as today. With no `door/peer`, a link in its place, or a record too long: as today | (a) the key not compared; (b) the key compared after the request is written; (c) a missing record read as "any Mac" |
| **Never passed on, never `/health`.** Both engines away, both joined: one chat request to A makes exactly one request to B and none back to A (B's `door/peer` names a recorder holding A's key, which gets no bytes; A's names B); `/health` at A, with and without a credential, makes no request to B and answers from the look; a page file at A makes none | (a) a peer's request passed again; (b) `/health` passed |
| **What goes and what does not.** A background job's request, the check's probe through the loopback listener, and a request from an account with a band (each once built): none reaches B with A's engine away | one for each passed |
| **What a peer may ask.** With A's peer credential at B: `/props`, `/v1/models` and the chat answer; `/`, the page's files, `POST /pair` with a join code or a pairing code, every history path (once built), and `whoami`'s account label give nothing of B's people. `/auster/v1/peer` with an ordinary device's credential, the probe's, and none: refused. A second question from the peer while one is in flight: today's busy answer | (a) the peer's device treated as an ordinary device on history's paths; (b) `/auster/v1/peer` answered to a device; (c) no limit on the peer's questions |
| **The joining.** Two commands, the six digits typed at the first Mac and the three typed back at the second: both `door/peer` records exist, each credential works at the other and is kept there only as a hash. Listed and hashed before and after, both `door/` trees differ by exactly `door/peer`, `door/peer-state` and one marked device (spent codes aside). A no at either, a refusal at the first Mac, three wrong tries of the digits, or the ten minutes ended: the listings are as before. A third front door announcing that it waits, beside the first: the second Mac asks each whether it waits and sends nothing more, and joins neither. A third front door that asks the first Mac first and also announces that it waits: the second Mac shows no digits. A third front door that ends the first Mac's joining with a number that does not match and then announces that it waits: the second Mac shows digits, the first Mac shows no three, and both trees are as before. A third front door that ends TLS itself and relays, passing the second Mac's fingerprint, hash and number through unchanged: the digits at the two Macs differ, the first Mac refuses those typed, Return or wrong digits at the second Mac leaves both trees as before, and the device made from the second Mac's code answered nothing meanwhile. The first Mac's door killed while its `door/peer` waits: after its restart and the minute, its listing is as before. A revealed number that does not match its hash ends the joining. Across fresh joinings, a requester choosing its numbers never makes the first Mac expect given digits. The first Mac's door killed after the pair-back, and the second Mac's command killed before it writes: after the next `auster join` at each, both listings are as before. A third front door asking the first Mac first: the second Mac shows no digits, and a refusal leaves both trees as before. A join code at `POST /pair`, and a pairing code at the joining: refused | (a) a credential made before the digits are typed; (b) the first Mac's number made before the hash arrives; (c) a second request taken while the first Mac waits; (d) the code's kind not checked; (e) the peer's device written under a person's account; (f) the digits made without the second Mac's fingerprint; (g) the digits taken after three wrong tries; (h) the revealed number not checked against its hash; (i) "Joined" said before the second Mac's first look; (j) the second Mac's `door/peer` written before its three digits; (k) the device made from the second Mac's code answering before its `door/peer` names it; (l) one of two waiting Macs joined; (m) the second Mac taking a yes, or any three digits; (n) the digits made without the first Mac's key as the second Mac met it; (o) a taken Mac counted as not waiting |
| **A third Mac, and a Mac already joined,** are refused at the question, with nothing written | (a) the second joining written over the first |
| **Ending.** `--end` at A: afterwards, with A's engine away and B up, a question at A gets today's answer and the recorder at B gets no bytes, with no restart of either door; the listings are as before the joining. B, told, holds no credential of A's and no device for A, and its `status` says A ended it; with B away, B's next try is refused, it stops trying, and its `status` says so. `auster device revoke` of the peer's device is refused with its words. `auster remove` ends first, with the other Mac away too | (a) `door/peer` read once at start and held; (b) the other Mac's device left good; (c) a refused Mac trying for ever; (d) `door/peer-state` or the other Mac's name left |
| **Slow or absent.** B's address a silent listener: A's answer comes within about two seconds, the next within the time it takes today, the listener counts one accept in thirty seconds, and B is looked at again after that | (a) no limit on the wait; (b) no memory of the failure |
| **Midway.** A's engine killed between chunks: the question is not asked again at B. B killed between chunks: A's client is cut and A's engine is not asked. A chat body at the size limit, with a photo, arrives at B whole | (a) a cut answer retried at B; (b) the body cut at the limit |
| **The same engine only.** B's `/auster/v1/peer` gives another engine id: A passes nothing and `door/peer-state` says another version; the same id again, and it passes at the next look. B at another API version: the same | (a) the engine's id not compared; (b) compared once at the joining and never again |
| **What the person reads.** `whoami` has `answering` and `why` only while B answers, with a name of 40 characters, and none for a name with a line break; `/health` at A carries `Auster-Answered-By: other` with 200 while B can answer, and today's 503 when it cannot; the header never holds a name. `phone/test`: each line of section 6 and both forms with no name; the help's sentence and the "Also answers" row once joined, and the old sentence when never joined; the line gone when the Mac's own engine is back; a long answer at the largest text with two names of 40 characters, in `--look` | (a) `answering` kept after the engine is back; (b) the name put in a header; (c) the header not read at 200; (d) the old help sentence when joined |
| **Words and records:** `status`'s lines for each state of section 5, each a fixed sentence; the notification once, with no address or name (`docs/conventions.md`, section 2) | (a) the address in the notification |
| **Going back.** A device record as the new door writes it carries `id`, the household's `account`, `kind`, `paired` and `probe 0`, which is all v0.2.0's `au_devices` reads (`common/auster:2142` to `2146`); that release's `auster`, kept as a fixture, lists and revokes it, and its front door with `door/peer` present starts and passes nothing | the device written under an account today's `auster` does not list |

The whole suite stays green with no `door/peer`: a Mac that never joins runs the same code as today up to one read of a
missing file at a dial error, and a test checks that.

## 13. Decisions

**The owner's,** with a recommendation each; the most important first.

| | Question | Options | Recommended |
|---|---|---|---|
| MN1 | The shape | A questions passed between front doors; B one model split; C devices paired with the house; D shared accounts and history (section 3) | **A.** It is the smallest, it answers the owner's question of 2026-12-15, and B to D can follow it without undoing it |
| MN2 | Privacy: a person's question is answered on a Mac they did not pair with, where whoever runs Auster there could read it | (a) accepted for a household's own Macs, said at both screens before the yes and in the app's help; (b) only the household account's questions are passed, people's never; (c) each person turns it on for themselves | **(a),** once the front door's fix of section 8 has landed. The person who runs the first Mac can already read as much there; but the second Mac may be run by someone else in the house, a teenager's Mac and a parent's, and the owner chooses with that case in view. (c) fits better once the app has a chat of its own to ask in |
| MN3 | How the joining crosses between the screens, and how many actions it may take | (a) the long line, pasted; (a2) a 16-character code typed at the second Mac and six digits typed back, about seven actions, ruled out by the owner on 2026-12-17 ("sixteen characters is not user friendly especially if the user is 9"); (a3) six digits shown at the second Mac and typed at the first, and three shown at the first and typed back at the second, about eight actions; (c) wait for the Mac window and its button. At the first Mac, the digits typed rather than a yes after reading them: the same count, and a yes said by habit is the one way a stranger who asks first could get in | **(a3), at most eight actions counted as section 5 counts them, digits typed and nothing else, nothing copied, no trap,** by someone who did not write it (MNM4). If the Mac window is built first, the joining is built once, as its button, with `auster join` as the plain command under it |
| MN6 | Which questions go over, in the first build | (a) only when the Mac's own engine cannot be reached; (a2) also while its engine is loading, which needs the 503 the engine gives while loading read and the question sent again; (b) also photos to the Mac that sees; (c) also long conversations to the Mac with more room; (d) the person chooses a Mac | **(a),** with the loading rough edge said; (a2) next, since it is the end of every evening's handover; (b) and (c) after, each with its words; (d) with `answer-quality.md`'s choices in the app |
| MN9 | Macs at different versions | Pass only between the same engine build and API version; or whenever the API matches | **The same engine build.** The page each device runs is its own Mac's, but the answers' shape is the engine's |
| MN12 | A person's own Mac off or asleep | Not covered, and the guide to say so; or the plan waits for shape C | **Not covered.** A busy Mac is what happens every evening; an absent one is rare (section 7) |
| MN13 | Where it enters the order | After a person's history kept on the Mac, which changes the same routes; before or after the Mac window (MNM1 may decide that) | **After history, and after `start-with-mac.md`'s daemons,** since MNM1 is likelier to pass for a daemon (TN3179). Before or after the Mac window is the owner's, with MN3's note |
| MN15 | Kept answers for passed questions | None in the first build (a passed answer is lost if the phone leaves mid-answer); or kept at the other Mac, with the lookup, the delete and the prefixes across Macs | **None.** It removes the doubled prefixes, the lookup's filter across Macs, the delete at the other Mac on revocation, and a place held there after the phone leaves |
| MN16 | A child's account (`children.md`) | Not passed in the first build; or passed once the band's words have been measured with the other Mac's model | **Not passed,** in keeping with `children.md`'s rule that a fault makes the guardrails stricter |

**Taken by the plan, and changed by the owner's word.**

| | What | As written | Why |
|---|---|---|---|
| MN4 | What a device pairs with | One Mac, as today | The house is shape C |
| MN5 | Two Austers already in use | Joined as they are, nothing merged | Nobody loses anything, and ending it restores the day before |
| MN7 | Direction | Both ways with one joining | One way is half the code and half the use, and "which way" is a question a household should not need |
| MN8 | Whether the person sees or chooses | Sees, in the app's line | Rules choose inside the house (AE19) |
| MN10 | How many Macs | Two; a third is refused with a sentence | More is a list in place of one record, when a house has three |
| MN11 | Who the first Mac's people are to the second, and their share | One peer device, with one question in flight at a time | The second Mac's own people come first. Carrying people across is shape D |
| MN14 | The command's name | `auster join` and `auster join --end` | Or `auster join end`, or `auster unjoin`, beside `device revoke` and `account remove` |
| MN17 | The joining's life | Ten minutes, one request, on the first Mac's clock; the second Mac's pair-back code lives as long as its command | Three walks between rooms and two readings |
| MN18 | Where the second Mac's half runs | The front door's program run once as a command | A loopback path that made the running door connect out to an address it was handed would be one more surface |

## 14. Build order, exit criteria, and going back

0. **Before anything is built:** the front door's fix of section 8, if it has not landed.
1. MNM1, in a session that already has both Macs and the owner, and only when MN13 is being decided. A no stops here until
   the Mac window.
2. The test helpers' `door_use`, `engine_away`, the TLS recorder and the silent listener.
3. After reading this plan again against history's as-built front door: the front door's second target, the dial filter,
   the page's copy and `/health` from the look, the peer's path and limits, `chatBody` split. Their tests.
4. The joining and its end: `frontdoor join`, the running door's side, the code's kind, `auster join`, `status`,
   `device revoke`, `remove`. Their tests. Then MNM4.
5. The app's lines, help and Settings row: `phone/test`, `--look`. A version for the App Store, on the owner's yes.
6. `docs/api.md`, the guide's page, `SPEC.md`, `CHANGELOG.md`, and a line each in `answer-quality.md`, `give-way.md`
   (GW10's "when a second Mac answers") and `agents-and-escalation.md` (section R's "not planned yet").
7. MNM3, MNM5, MNM7 and MNM8, on the two Macs.

**Done when:**

1. Every test of section 12 green, every mutant seen red; `tests/run.sh`, `tests/run.sh --mutants`, `phone/test` and
   `phone/test --mutants`, with and without `--ipad`, all green.
0. The front door's fix of section 8 is in the installed programs, its test (`summaries.md`, section 15) green.
2. MNM1, MNM3, MNM5 and MNM7 recorded, each with what it changed.
3. MNM8 as section 11 gives it, both ways round, with nobody typing anything during the passing.
4. The joining made by someone who did not write it (MNM4), within MN3's number, and the person then says in their own words
   what joining did.
5. The words read by someone who did not write them.
6. The design audit gate, for the app's new line, help and row.
7. The plan's as-built header, and a security reader's check of the exchange of section 5 as built.

**Going back.** `auster join --end` at either Mac puts both where they were before the joining; nothing else was changed.
The code is in programs that an update replaces and `auster rollback` puts back. Older programs do not read `door/peer` and
pass nothing; the peer's device is the household account's, so today's `auster device revoke` lists and removes it, and until it is revoked its credential is an ordinary household device's there; the
record and the copy of the page stay, harmless, until `--end` under newer programs. A rollback on one Mac alone gives two
versions, which section 9 already answers.

## 15. Not in this plan

Later, a line each:

- A photo to the Mac whose build sees, and a long conversation to the Mac with more room (MN6).
- A question passed while the Mac's own engine is loading or full (MN6, (a2)).
- The larger Mac for a better answer, by the person's asking or a gate (`answer-quality.md`, section 3).
- What a person told Auster about themselves, or their summaries, sent along and cut to fit (`answer-quality.md`, section 1;
  `summaries.md`); it rides on memory's plan.
- Kept answers across Macs (MN15).
- A child's question passed, once the band's words are measured with the other Mac's model (MN16).
- The peer's credential bound to the other Mac's own key, as a client certificate.
- Words of their own for both Macs busy.
- Devices paired with the house, so that an absent Mac is covered (shape C).
- One set of accounts for the house, and a person's history moved or kept on both Macs (shape D).
- More than two Macs.
- One model split across Macs (`brain-cluster`, shape B), once a house has the Macs for it and a way that is not "insecure".
- Candidates compared one per Mac, one model checking another's answer, and one Auster checking from outside that another
  connects to nothing (`docs/concept.md`, owner, 2026-12-02).
- Night work given to whichever Mac is idle (`local-layer.md`, M4a).
- Small offices with several Macs: nothing here stands in their way, and nothing here is built for them.

## 16. Review corrections (check-it 2026-12-17)

Five lenses read the draft against `52c271c`: correctness and architecture; security and the network's facts (Apple's
TN3179, Go's resolver and llama.cpp's server read in their sources); the words with the ease and the decisions; the test
plan; and a builder who prototyped the second target in a scratch copy with Go 1.27.4 (a streamed answer passed chunk by
chunk; a wrong key sent nothing; an absent peer answered 502 in about a millisecond; the dial filter's mutant red; macOS's
`curl` with a pinned key worked). Four said build-ready with fixes; the security lens said needs-rework, for three changes of
design. What was folded, and where:

- **The three changes of design.** (1) The first Mac's yes came before it knew who would join, so a reader of the line could
  join in the second Mac's place: the short code, the proofs and the compared number (section 5). (2) Passing the page let
  one Mac's account run script on the other Mac's people's devices: no page or `/health` crosses; each Mac serves its own
  page's copy (section 6). (3) The engine's shared memory made MN2's words untrue: the front door's fix first (sections 8, 14).
- **Blockers of the other lenses.** `/health` could loop between two Macs, unauthenticated: answered from the look. Who
  wrote the second Mac's `door/peer` was contradictory: the one command. The two tests behind the privacy and
  nothing-lost promises could not fail: the TLS recorder, and listings of both trees. The app's help would become untrue once
  joined: its sentence and a Settings row. The draft's joining failed the ease bar on paper: seven actions.
- **Smaller:** no kept answers across Macs (MN15); no child's question passed (MN16); "both busy" cut; the peer's device on
  the household account with a mark, which today's `auster` already lists and revokes.
- **Facts corrected:** the fallback on a dial error only; `chatBody` dates in one step and is split; history's rewrite of
  `/` is applied to the page's copy; the engine's id compared, not a hash of a page a door may never have served; `whoami`'s
  `answering` defined; the two waits; MNM2 and the source half of MNM7 settled; MNM1 asked of the job form that ships, both
  ways, and after a rebuild; MNM6 is `give-way.md`'s.
- **The fold's read, the same day, and a second rework.** The first fold's exchange still let someone who saw the code
  become the second Mac's peer, since the second Mac confirmed nothing, and its proofs could be echoed back. The code is now
  a check of the first Mac's key and no secret; the second Mac speaks only to that key; the first Mac takes one request and
  asks for the six digits to be typed (section 5, the table of section 8, the joining's test row, MN3, MN17). Also folded:
  the told Mac's state, the page's copy specified, `whoami`'s two keys tied to the last try, the cache fix keeping the
  writing speed, MNM1 started only as the job starts, exit criterion 0, and smaller fixes.
- **The security read of the second rework,** the same day: build-ready with fixes. Whoever asked the first Mac could grind
  its own number until the digits matched ones seen on the second Mac's screen at an earlier try: the first Mac now adds a
  number after it takes the request. The order of step 5's writes and the cleaning of a half joining are stated; the join  code lives as long as the joining; the code is 80 bits, four characters fewer to type. (Superseded by the next bullet:
  there is no code to type.)
- **The owner's word, the same evening.** "sixteen characters is not user friendly especially if the user is 9": no code
  is shown or typed. The joining is six digits shown at the second Mac and typed at the first, made in an order that lets
  neither side choose them, and a yes back at the second Mac; one walk more, eight actions (section 5, section 8's table,
  the joining's test row, MN3, MN17).
- **The six digits' security read,** the same evening: build-ready with fixes. The closing yes at the second Mac was the
  only barrier when a stranger ended the first Mac's joining and posed as it: the first Mac now gives three digits to carry
  back. A taken first Mac now counts against the joining; the second Mac's device is good only while its `door/peer` names
  it; a waiting half is undone by the front door's own minute after a crash; one exchange per command, nothing secret in
  its arguments, and the limiter of `/pair`. Its reader judged the pair-back safe to drop (below); it stays for the build's
  own check to weigh.
- **Not taken:** passing while the engine loads, left to the owner (MN6, (a2)); test numbers, given at the build. A smaller
  joining with no pair-back (the second Mac mints the first Mac's credential and sends it in step 4) saves a connection and
  the code's kind, at the cost of the first Mac never checking at the joining that the second holds the key it named; the
  builder weighs it against the device records. Taking several requests to defeat a stranger who always asks first: more to
  build, for a stranger who can already stop the passing.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-17 | Draft | None yet | One agent, reading only; no measurement run | Fable 5.2 | `76abdfa` | Not checked |
| 2026-12-17 | 1, five lenses | Correctness and architecture; security and the network's facts; words, ease and decisions; the test plan; a builder | Five agents, each on its own; TN3179, Go's `net` and llama.cpp's server read in their sources; the second target prototyped and run in a scratch copy, then removed; each blocker checked in the code before the fold | Fable 5.2 (four), Opus 5.5 (the builder); the fold Opus 5.5 | `52c271c` | Needs rework (security); build-ready with fixes (the other four). Reworked at the fold, section 16 |
| 2026-12-17 | 1, the fold's read | One reader of the fold, against the code and the summaries, children and history plans | One agent, read only | Fable 5.2; its corrections folded by Opus 5.5 | `52c271c` | Needs rework (the joining's exchange), the rest build-ready with fixes; reworked at a second fold |
| 2026-12-17 | 1, a security read of the joining | One reader of section 5's exchange, as an attacker on the network, at either screen, or with a Mac account | One agent, read only | Fable 5.2; its corrections folded by Opus 5.5 | `6032b8a` | Build-ready with fixes; folded |
| 2026-12-17 | 1, a security read of the six digits | One reader of section 5's exchange as the owner's word left it | One agent, read only | Fable 5.2; its corrections folded by Opus 5.5 | `677a57d` | Build-ready with fixes; folded |

Key paths: `door/engine.go`, `door/routes.go`, `door/records.go`, `door/main.go`, `door/follow.go`, `common/auster`,
`common/auster-engine`, `common/auster-check`, `common/auster-door`, `tools/build-frontdoor`, `tests/door-helpers.sh`,
`tests/stub-engine.pl`, `tests/t267-door-no-room.sh`, `phone/Auster/Model.swift`, `phone/Auster/Chat.swift`,
`phone/Auster/Settings.swift`, `docs/api.md`, `docs/plans/history.md`, `docs/plans/children.md`, `docs/plans/summaries.md`.
