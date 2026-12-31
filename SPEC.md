# Auster — Spec

Product name Auster (decided 2026-11-25), repo `macaiport/auster`. Concept, roadmap and open questions:
[docs/concept.md](docs/concept.md).

## The way to v0.2.0

The first version to share with another household. **Work comes from this list** (`CLAUDE.md`, "Does it ship?"; owner, 2026-12-10).

| | What | Whose | State |
|---|---|---|---|
| 1 | The iPhone and iPad app finished in Apple's simulator ([`phone-app.md`](docs/plans/phone-app.md)) | Claude | Done 2026-12-10 |
| 2 | Photos in the chat: the model's vision part fetched and checked like the model, and the engine started with it ([`photos.md`](docs/plans/photos.md); owner, 2026-12-12: "Before v0.2.0") | Claude | Checked 2026-12-12, build-ready with its fixes folded; steps 4 to 7 built 2026-12-14 (the registry reads a build's vision part, and `registry.tsv` offers the new order 2 between orders 1 and 2; the installer, the engine job, the update and the repair carry it; the front door judges each chat body, sets the page's policy and rewrites `/props`); VD2, VD4 and VD6 said yes 2026-12-12; PH1 measured 2026-12-12; VD8's comparison measured 2026-12-13 (16 photos: order 1 right on 5, order 2 on 10 and 8); VD8 answered 2026-12-13, only the new order 2 gains photos (owner: "B"), folded and re-checked the same day: build-ready with its fixes folded. PH3a, which measures the page's policy, and PH3b passed by tool 2026-12-14; left: step 8, the second Mac and the devices' session (VD7: yes, 2026-12-14), item 4 |
| 2a | The model told today's date and that its knowledge stops in 2024, by the front door, with each question (`dateLine`, `door/engine.go`; T263). Owner, 2026-12-14, after talking with it: "none to bright. a least a year behind", and to adding this before v0.2.0: "Yes, add it" | Claude | Done 2026-12-15, measured on both models ([findings](recipes/household-assistant/findings.md)) |
| 2b | The chat page calls the assistant `Assistant`, not by the build's id, and shows no token count, time or speed under an answer (the engine's log has them): `--alias` and the UI config's `showMessageStats`, `common/auster-engine` (T70, T71, T248). Owner, 2026-12-15, with a picture of the page on a phone: "Remove recipe name or change to a friendly name. Don't really need token count or time, fine to log these but users don't care" | Claude | Built 2026-12-15 and looked at in a browser at a phone's size and in the app in Apple's simulator, with the real engine and model. A device that has the page already keeps the figures until they are turned off in its Settings (Display, "Show message generation statistics"), as the owner's iPhone did on 2026-12-17. **The page's list of models still named the recipe** (owner, 2026-12-19, with a picture of it on a phone: "The model names are not user friendly"): the front door gave its id to every caller; since then the chat page, by its cookie, gets `Assistant`, and a program with a key the recipe's id (`door/engine.go`, `byRecipe`; T174) |
| 2c | The engine steps aside when another program, such as a game, needs the graphics memory, and comes back by itself when it is closed; whoever asks meanwhile is told why ([`give-way.md`](docs/plans/give-way.md)). Owner, 2026-12-15, after a game on the development Mac had broken the engine, asked whether Auster should restart it by itself: "Yes, plan it" (BD19 reversed). The same afternoon that Mac froze with both running and was turned off by its power button, so the plan gives the memory back and does not only restart | Claude; its last measurement with the owner at the Mac | Planned 2026-12-15, its figures measured (GM1); checked 2026-12-16 (a build in a scratch copy, four lenses and a reader of the fold), build-ready with its fixes folded. **Built 2026-12-16**, on the development Mac since 2026-12-17, and tried with the real engine (GM3, [`docs/phase-4.md`](docs/phase-4.md)): gone one to three seconds after another program takes the memory, back by itself a minute after it is free, and the phone says which Mac is busy and why. **Also since 2026-12-16** (owner: "Yes, limit it"), the engine keeps at most about 2 GB of earlier conversations on a 32 GB Mac where it kept up to 8 (GW12, GM6). **GM5 made 2026-12-19** with the owner and a game on the development Mac: the engine gone 13 s after the game started, the game smooth, the iPad told why, the engine back by itself 5 min after the game closed. Left: GM5 on the second Mac once a game is there; the second Mac's own figures before it is installed, since other programs may leave it no room on an ordinary day (`give-way.md`, section 14) |
| 2d | An address of Auster's own, so that a Mac given a new name keeps its devices and their conversations, a move between Wi-Fi and cable or to a new IP address is followed by itself, a new router is one question at the Mac, and what can still go wrong is found and explained ([`own-address.md`](docs/plans/own-address.md)). Owner, 2026-12-16, after renaming both Macs had cut off a paired phone: "We keep the name and we found a fault we need to design for. The system needs to be able to handle a change like this in the wild and detect it an explain what's going on to the user" | Claude | Drafted, measured (OM1 to OM5, OM8 to OM10, a real iPhone included) and checked 2026-12-16: built whole in a scratch copy, four lenses and a reader of the fold, build-ready with its fixes folded. **Built 2026-12-16**, the same evening, each new test's mutants seen red and the app's tests green on a simulated iPhone and iPad. **Installed on the development Mac 2026-12-17** (owner: "Yes, install it"): it serves at the address its devices know, their pairings kept, and an iPhone paired before came back by itself. Left: OM6 and OM7 with the second Mac and a phone on 2026-12-18, and the guide with item 5. Before any other household pairs, since a later change of address cuts off every device; **before item 4's installs** (owner, 2026-12-16: "Yes before the install") |
| 2e | The engine's reuse hidden from other accounts: the front door takes off the request keys that name a slot or ask for counts, and removes from answers what says how much of a prompt the engine reused, keeping the writing speed the update's check reads ([`reuse-window.md`](docs/plans/reuse-window.md)). Required first by the summaries and more-Macs plans. Owner, 2026-12-17, asked whether it comes before v0.2.0 or after: "Before v0.2.0" | Claude | Planned and checked 2026-12-17 (two passes, folded); built 2026-12-17 (`24a7c76`, with `d0774f3` and `b2a24d0`): a chat's seven request keys taken off, the ten answer fields cleaned from chat answers and replays, a replay's `from` counted in the front door's own bytes, and the server check's fifth outcome, `tells`. T285 and T286 green, their 18 mutants red; the whole suite green and every mutant seen red; the Go tests green. The server check passed against the real engine on the second Mac's install from `651ffd3`, 2026-12-19 (`docs/phase-4.md`); exit criterion 4 is read again at the release's update. Left: the guide's sentence with item 5 |
| 2f | Three things the second Mac's install showed (`docs/phase-4.md`, "The second Mac installed from nothing"): **(1)** the installer's lines, in Terminal's own window of 80 columns, break inside words, and the top of its list (the download, the memory) is gone before the question, so its lines are wrapped at words to the window's width; **(2)** one stall of two minutes stopped the install, and the line had to be pasted again, so a download that stalls is taken up again where it stopped, twice, before it stops; **(3)** "open Auster again" was said to an install begun by pasting, since the downloaded app was in Applications, so the sentence names both ways. Owner, 2026-12-19, shown the four findings and a recommendation for each: "Accept all four" (the fourth, the pairing page naming the app, goes with the App Store's item 9: `app-store.md`) | Claude | **Built 2026-12-19:** (1) the list is folded between words to the window's width, and the window is asked to grow to 45 lines of 100 columns first, since folding alone kept 34 rows in 24 (measured; Terminal grows its window when asked, tried on the development Mac; T287); (2) a stall (curl's 28) is taken up again twice, a cut (56) is not, as before (T288); (3) `au_again` (T283). Not yet seen in a real 80 x 24 window: on the next install from nothing |
| 3 | The Apple Developer account | Owner | Done 2026-12-13: approved (owner: "Apple has approved my developer application"), the LLC's team in Xcode on the development Mac, and the app signed by it on the owner's iPhone and iPad (`phone/install`; `phone-app.md`, section 10, stage 2) |
| 3a | Auster on the Mac as a download: a disk image, signed and notarized, whose app is dragged into Applications and, opened, runs today's installer in a Terminal window, where the person types the install's three answers ([`mac-download.md`](docs/plans/mac-download.md); `app.md`, section 12, item 5). Owner, 2026-12-14: "In v0.2.0", asked whether the drag-and-drop install comes in v0.2.0 or right after it; at the plan's check, the questions "Typed in Terminal", and the download tried "After publish": after the release and before item 7 launches the guide, on item 4's second Mac | Claude; the Developer ID certificate and the notary's key the owner's | Checked 2026-12-14 (four lenses, on Opus), build-ready with its fixes folded; checked again 2026-12-17 on Fable (owner, the same day: "start the Mac download review"), build-ready with its fixes folded: the installer's window now says how far a download is, waits for the person before it shows the code to scan, and tells someone who came by the download to open Auster again, not to paste a line (built that day, T282 and T283). DL15 decided and done the same day ("Yes, turn it on"): GitHub keeps a published release's file from being changed. Steps 2 and 3 built 2026-12-14 (the launcher, `open.sh` and `tools/build-download`; a downloaded app takes the script app's place); ML1 measured; the Developer ID certificate and the notary's profile made by the owner 2026-12-14; step 4 built 2026-12-14 (`tools/sign-download`, the gate's questions 13 to 15: until the first pin no release passes the gate, a v0.1.x fix included); step 6 under way: the first real signing, 2026-12-14 (owner: "Sign now"), was taken by Apple's notary, and then lost to one request that timed out, so the tool now keeps the signed image and goes on with it (ML3, `docs/phase-4.md`); a second image, signed 2026-12-15 (owner: "Sign now"), was accepted within 24 minutes, stapled and pinned (`download/pin.tsv`), so step 6's first half is done; its other half, ML4 and ML5, is a sitting of about twenty minutes at the Mac's second account, after the re-check; step 7 comes with item 5 |
| 4 | One session with the devices: the owner's iPhone and iPad, and a second Mac installed from nothing. **The ease check left it 2026-12-17** (item 8), **and so did the child's iPad** (PM1): it is tried with the App Store's app, and no device is installed by cable for it (owner, 2026-12-17: "I thought we dropped the wired test and were waiting for the App Store") | Both | After 1, 2, 2c and 3 (its second Mac is installed as `photos.md`, VD7, decided, not from the download). **2c first, since 2026-12-15:** that Mac has 58 MiB to spare by the sum, so anything else on it that draws can bring the shortage that froze the development Mac. The second Mac is ready (owner, 2026-12-15); its limit and its ordinary use, by day and in the evening, are read before it is installed, with one command (`give-way.md`, section 14). **Read 2026-12-16, by day:** its programs held 3,468 MiB at the most in three hours. **In the evening:** 3,925. The engine starts there at 4,148 or less (GW13), so it is installed as planned, with little to spare for a start (`give-way.md`, section 14). **Set for Friday, 2026-12-18** (owner, 2026-12-16), with `give-way.md`'s GM5 in it, on the development Mac (made 2026-12-19); on the second Mac it follows once a game is installed there (owner, 2026-12-16: "i can install some later for testing"), after v0.2.0 (owner, 2026-12-19: "low priority but we can do later, i dont think we hold this up for that"). **Moved to 2026-12-19, step 1 done** (`docs/phase-4.md`): the second Mac installed from nothing from `651ffd3`, the new build fitting, the server check passing, the owner's iPhone paired, and a photo read in a real chat (PH5); ML4 and ML5 the same morning in another account there. **Its phone checks moved to item 8, 2026-12-19** (PM2, PM4, and a device moved between Macs and back; owner: "yes to both but use the simulator for any testing you can rather than have me do it"), since both devices hold an app from before `835f799`. Left here, after v0.2.0: the second Mac's network, by tool another day, and GM5 there once a game is installed |
| 5 | The guide brought up to v0.2.0 ([`site.md`](docs/plans/site.md)): Phones and iPads written for the app, the install written for the download (3a), every other page checked against what v0.2.0 does, Help once `support@auster.build` takes mail, Privacy at `/privacy/`, whole since 2026-12-17 ([`app-store.md`](docs/plans/app-store.md), sections 7 and 13; AS17, (owner, 2026-12-14: "Yes, in v0.2.0")), and the design audit gate | Claude; the test message to `support@` the owner's | Written 2026-12-19, read against the code twice and folded, the design audit gate passed (`site.md`, the as-built header). Help listed 2026-12-19 (owner: "support@auster.build works"), and "alpha" gone from the guide (AS12). Left: words again if item 4 changes them |
| 6 | The release | Owner says "publish" | **Done 2026-12-19:** v0.2.0 at `2af52e2` (owner: "start the checks and publish"), steps 1 to 7 of `docs/release.md`, step 5 on the development Mac |
| 7 | auster.build launched from the release commit, the same day (`site.md`, section 10, step 4): the owner's deploy, the domain's settings and the outside check; then the README's line linking to it. On the list since 2026-12-14 (owner: "V0.2.0 list"), since the App Store needs its privacy and support pages | Owner, with Claude | **Done 2026-12-20 (UTC):** live at `auster.build` from `2af52e2`, deployed and applied by the owner from the website's repository, the outside check passed on 15 paths, tag `site/prod-2026-12-20`; DNSSEC on, waiting for the registrar's DS record. The README carries the line (T146) and links to it, and `docs/release.md` has step 9 |
| 8 | The app in the App Store ([`app-store.md`](docs/plans/app-store.md)), and then the ease check with it, from the Camera to the chat: someone else in the household, a device without Auster, no help. Owner, 2026-12-17, asked to ready spare devices for the check by cable: "how soon can we get an app store version for an actual test? I don't really think this test is telling us something useful if does not use our actual final install process", then "Yes, move it". **Built now, beside items 4 to 7;** the Mac's half of it goes out in v0.2.0 (item 6), so that no other release stands before the submission. **v0.2.0 is published before the check,** since Apple's reviewer needs it and its pages; **no other household is invited until the check passes**. Six choices taken 2026-12-17 ("Accept all six"; section 17 there): no model's name in the app, conversations cleared when a device moves to another Mac or account, the identifier, the United States first, 9+, a video and notes for the reviewer | Claude builds; the steps with Apple the owner's | **The app's part and the pairing page's built 2026-12-17,** tested in Apple's simulator: Settings, a device cleared when it moves to another Mac or person, the button tests, Apple's audit, and `phone/store` for the pictures and the upload. The app's record in App Store Connect made the same day by the owner, as "Auster AI", since "Auster" was taken. Build 1.0 (1) sent to App Store Connect 2026-12-19, no key needed, and the store's pictures taken (`app-store.md`, section 13, step 5). **Submitted for review by the owner 2026-12-20,** to be released by hand, with the video attached and the age rating 9+ (`app-store.md`, section 13, steps 7 and 8); `/privacy/` and Help are written (item 5), the oldest iOS is 26 (owner, 2026-12-19: "we dont need to go back that far"), and AS12 is decided (owner: "change the guide to remove the word alpha then send"). Submitted once 6 and 7 are done; the check once Apple has approved it and a release carries the trust page's link. **Approved by Apple 2026-12-21, with nothing asked, and released by the owner the same day;** App Store Connect said it would show in the store within about 24 hours. Next: the trust page's link to the store, the pairing page's words for another browser and the guide's link (`app-store.md`, section 12, items 9 and 10), **built 2026-12-21** at the store's address, `https://apps.apple.com/app/id6848868374` (`app-store.md`, the as-built header), in `main` since 2026-12-23, the store's page loading since 2026-12-22, to go out in the next release on the owner's word; then the check **With the build that goes to Apple:** item 4's PM2 and PM4 and a device moved between Macs (2026-12-19), in Apple's simulator first, and the owner's hands only for what it cannot reach: a real camera, the local network question, VoiceOver |

Beside it, for its date: the README by 2026-12-16 (Next, 8).

**After v0.2.0, not before** (the App Store alone moved up, 2026-12-17: item 8): first, the iPhone and iPad app in the App Store ([`app-store.md`](docs/plans/app-store.md), check-it'd 2026-12-14, built 2026-12-17 in the simulator, submitted for review 2026-12-20; [`phone-app.md`](docs/plans/phone-app.md),
section 12, "Then the App Store"; owner, 2026-12-14: "Let's push toward the App Store then and avoid this madriguera de conejo", after asking whether getting other
households the app by their devices' identifiers was a rabbit hole); then a person's history kept on the Mac (Next, 12; v0.2.1, which carries it, tagged 2026-12-23 on the development Mac alone and held at `docs/release.md`'s step 5, then tagged again 2026-12-24 with both fixes and 2026-12-28 with the chat page closed to every address but the Mac's (`photos.md`, section 7; owner, 2026-12-27: "Add it to v0.2.1"), where criterion 5's session found two faults that block it: a device paired for another person showed the first person's conversations, and Auster's lines cover the top of the page, `history.md`, section 10; both fixed before it goes out, owner, 2026-12-23: "Yes" (`history.md`, section 10a); the first stalled again on the owner's iPad, 2026-12-29, its cause found and fixed the same day (the same section, "F1's cause"), so the tag was made once more that day, on that fix, and again 2026-12-30 with an answer no longer lost when two devices write in one conversation (the same section, F3; owner, 2026-12-30: "Yes"); **out since 2026-12-30**, once that iPad's session had passed (section 10; owner: "Yes, do both"); and after it two tabs in Safari looked at on a real device, and the app's own clearing); then the coding recipe (phase 3); a better answer when it matters, kept at home first (owner, 2026-12-13): thinking chosen as each build allows and offered in the Auster app, another Mac in the house, then a provider the person chose, each by a gate that night work trains, all within budgets; gathered in [`docs/concepts/answer-quality.md`](docs/concepts/answer-quality.md), its parts' order the owner's to set; the App Store, and with it Apple's accessibility audit, the tests that press
the app's buttons, and the link on the trust page, with a button beside it that opens the app at the same code by a scheme
of the app's own, which needs no developer account (owner's question, 2026-12-12); the pairing page following the device's text size (built 2026-12-27, on `main` since 2026-12-30: [`phone-app.md`](docs/plans/phone-app.md), section 11); what a newly paired device shows while its conversations arrive (built 2026-12-30, on `main` since that day: [`history.md`](docs/plans/history.md), section 10b); what to borrow from
Hermes Agent; the power cut; Stop on an answer picked up after coming back, which keeps only what came
before it (the engine's page, b12359, found 2026-12-12); Spotlight in a fresh account; U8's criterion 8; pairing from a button in Auster's app on the Mac,
and commands the front door answers in the chat, such as `/me`, and the note under a household conversation's first answer
(owner, 2026-12-11: "Moved", after history's ease check) (all three in `docs/plans/history.md`, section 5b); what history's
sixth check set down (2026-12-20): the test of the page's worker taken away, for the Mac app's tests; the ease check's two Safari
items, for when a browser is again a household's way in; the door's answer for a page from `b12475` on, when an engine is to
move, and with it the registry's `page` kind, the gate's check and the update's (`history.md`, section 9, step 7: put off at its start, 2026-12-22); and the rest of `summaries.md`'s section 19, for that plan's build (`history.md`, section 13); voice (owner,
2026-12-11, asking how feasible): the device's own dictation and reading aloud first, a hands-free voice mode in the app later,
both on the device so nothing spoken leaves it; then glasses, such as Even Realities' G2, through their Enterprise SDK inside Auster's app: the glasses' microphone, the words made text on the phone, the answer on the glasses (Even AI itself takes no other model; the SDK's own documents not yet read; owner's question, 2026-12-19: "Can we integrate with even AI?"); the engine asleep while nobody asks, and a smaller model while another program holds the memory (`docs/plans/give-way.md`, section 9); after a game, the engine on the development Mac, which serves the larger model, stayed away while ordinary programs (two browsers, Screen Sharing) held 6,794 to 7,593 MiB of graphics memory against its line of 6,022, until some were quit (2026-12-19, at v0.2.0's step 5), so the line, or what the person is told while it waits, is looked at again; video, a short clip included, waits for local models that can watch (photos come before v0.2.0, `docs/plans/photos.md`); a worksheet or another document as a PDF ready to print (owner, 2026-12-16, asking whether Auster can make one): today the model writes the text, and the person makes the PDF in a program of their own; starting with what another assistant already knows
about a person (owner, 2026-12-15: "Should one of the set up steps include exporting per user profiles from existing AI systems, so that you user starts with a better
baseline functionality than a blank system"): offered on a person's own device once it is paired, not at the Mac's install; a short page about them, read and edited before it is
kept, added to their questions alone, and the first piece of the memory plan (`docs/plans/local-layer.md`, M); support mail received by
Resend and answered with Auster's help from a private support repository (owner, 2026-12-14: "let's move the emails off of cloudflare an onto resend so we can automate responses, hopefully, eventaully via auster and a support repo"; `docs/plans/site.md`, SD6); the downloaded app telling an installed Mac by the install's stamp, not by `_update/scripts`, so that a Mac whose update check was switched off by moving `_update` to the Trash still opens the chat (found by the guide's fact-check, 2026-12-19; the guide says what happens meanwhile, and a change needs the app signed again); pairing Android devices and other computers, which no one has tried and a computer cannot do by scanning (`front-door.md`, M7; the guide says they wait, owner, 2026-12-19: "Later release"); the iPhone and iPad app on a Mac with Apple Silicon, which the Mac App Store calls "Not compatible with this device" (found 2026-12-22, the app live): its build has said so since its first commit (`SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO`, never decided), and App Store Connect has a setting of its own for it, so which one keeps it off is looked at first; it is for a second Mac in the house, whose pairing by its camera, pointed at the serving Mac's screen, no one has tried, and it needs a build, tests on a Mac and App Review (owner, 2026-12-22: "After the release"); publishing in mainland China (owner, 2026-12-19: "an idea for a later day, but let's make sure we can publish in china ... it may not be avoidable, but we should try"), where what is thought to stand in the way is: the App Store there asking for two things, which App Store Connect's App Compliance page lists for China mainland as missing (read 2026-12-20): a Security Assessment, and a filing for AI-generated or synthetic content; that a developer with no company in China cannot get them is thought, not checked; GitHub and Hugging Face, from which the install line, the download, the engine and the models are fetched, being blocked or unreliable there, though the pinned sha256 of each file would let a mirror serve the same bytes safely; and the guide and the app being in English only; in the iPhone and iPad app, a way to forget the paired Mac and the conversations kept on the device without deleting the app (owner, 2026-12-20, while filming for App Review: "an app reset button or remove current profiles"), where the Mac's own record of the device still goes only by `auster device revoke`, since a device has no way to remove itself (`app-store.md`, section 5); and, on a Mac whose model cannot read pictures, the chat page still offering to add a photo and then refusing it as "Images require a vision-capable model" (found the same day): no work on it, since it goes once the front door sends a photo to the Mac whose build sees (`more-macs.md`, "Later routes on the same link"; owner, 2026-12-20: "will be deprecated once front door routes to the other workstation"); and `auster account remove` taking only yes, not y, and saying "0 paired device(s) are refused" of an account with none (found the same day; met again three times in criterion 5's session, 2026-12-23, with `auster history restore` saying "(yes/no) [yes/no]" and "conversation(s)": **fixed 2026-12-27, on `main` since 2026-12-30,** for the Mac's next release: y and n answer each of Auster's questions in Terminal, the install's among them, and the two questions say their numbers in the singular or the plural and name only what is there); and what that session found besides (`history.md`, section 10): the app's first store update, 1.0.1, before the ease check: put down with the chat up, the app keeps the page running for 15 s so that the send begun on leaving finishes, and on a device set to dark nothing is white at a load (**built 2026-12-27 in the simulator, on `main`, submitted to Apple for review 2026-12-31:** `phone-app.md`, the as-built header and section 6, "Put down" and "Dark"; with it `hleave`'s first check, which raced the simulator's stopped store, is a check of the app's time; left for the owner: the yes to `phone/store upload 1.0.1 2`, the words for "What's New" (`app-store.md`, section 13), the submission, and two looks on real devices, which the simulator cannot show: one put-down on an iPhone, and the Blocked screen's address pasted into Screen Time's list on a child's iPad); `auster pair` alone at a device already shared saying "nothing changed" where it could ask whose it is; the words small and many to read in a dark room (owner: "Text was pretty small and the messages are pretty text heavy"; **the size built 2026-12-27, on `main` since 2026-12-30,** for the Mac's next release: on an iPhone or iPad a line over the chat follows the device's text size, 16 px as iOS starts where it was 14 and 24 px at the most, and the Mac's own pages and the message a line opens are the device's own text; fewer words are still open, the owner's to choose); a sign of work while a device catches up after pairing (owner: "maybe needs progress wheel"); a device's old pairing still listed once it has paired again without its old credential; and for a child's iPad under Screen Time's Only Approved Websites, the two entries a parent adds, the first code's, a home address that a new router changes, and the chat's (`phone-app.md`, PM1, measured 2026-12-23): **built 2026-12-27 with the app's 1.0.1, on the same branch,** the Blocked screen naming each address as it is refused, with a button that copies it, and the guide's paragraph beside it (`phone-app.md`, section 5; not yet tried on a child's device, where the address is pasted into Screen Time's list); still open, whether the first code could carry the Mac's own name instead. The long list
under "Next" is the record of each. **Planned while v0.2.0 waits, built later:** the link to a provider's model, MCP and
routing, rewritten onto the front door in [`docs/plans/agents-and-escalation.md`](docs/plans/agents-and-escalation.md)
(owner, 2026-12-11: "Yes, plan it"); planning only, checked just before it is built, which is after the two above unless the
owner reorders. And the window on the Mac, phase 7's launcher window, with pairing as its first button, in
[`docs/plans/mac-app.md`](docs/plans/mac-app.md) (owner, the same day: "Yes, plan it"), on the same terms.
**v0.2.2, made ready 2026-12-31** (owner: "Yes, get it ready"), neither tagged nor published: what a newly paired device shows while its conversations arrive (`history.md`, section 10b), Auster's words at the device's text size, and `y` and `n` in Terminal. It goes out on the owner's "publish", best once the app's 1.0.1 is in the store, since the guide that goes with it gives that version's steps for Screen Time (`docs/release.md`, the record).
**Later, with no version set: Auster back after a restart whoever logs in** (owner, 2026-12-27: "this is a lower priority now as the use cases are unlikely given how most people use the system"; it was to be v0.2.2, and before that v0.2.1; owner, 2026-12-16: "let's plan the real fix for v0.2.1"; AD15, `v0.1.md`, D9's end; the plan is `docs/plans/start-with-mac.md`). Today it waits for the account that installed it, so on a Mac the household shares someone else's restart stops it. The guide says so, and since the same day the phone's "Can't reach your Mac." does too. **The Mac window then closes what is left against Apple's practice** (owner, 2026-12-17: "so, i guess we will plan to close that gap?"): the jobs inside the signed app and listed as Auster, people and devices without Terminal ([`mac-app.md`](docs/plans/mac-app.md)); its recommended place is right after a person's history kept on the Mac (MW11) and so before the coding recipe, the owner's to change.

**The targets beyond, as the owner set them out on 2026-12-17** (with dates, kept privately in `private/roadmap.md`; nothing here is phased by it). First, **a beta shared with other households** that has the coding recipe (phase 3), a person's history across their devices (Next, 12), **summaries made in the background** ([`docs/plans/summaries.md`](docs/plans/summaries.md); night work, `docs/plans/local-layer.md`, M4a), **more than one Mac in a house** ([`docs/plans/more-macs.md`](docs/plans/more-macs.md): whole questions passed between the Macs' front doors; one model split across Macs, `brain-cluster` below, stays later), and **guardrails suited to a child's age**, with profiles that protect minors ([`docs/plans/children.md`](docs/plans/children.md); phase 6). Then **a production release**, whose meaning is still to be written down. Then: the link to more capable models through a relay that keeps nothing and providers whose hardware attests to it (Oblivious HTTP; `docs/plans/agents-and-escalation.md`, `docs/concepts/central-services.md`); the gate refined from the household's own ratings (`answer-quality.md`); a homework helper with no internet (`kids-homework-box`); trusted access from outside the home (`docs/concepts/reaching-home.md`); more models; an assessment of whether Windows and Linux are viable; a fully open model, Apertus (`audit-tower`); a trust label published for every model; deployments for small businesses that work with their own local systems; a proposed standard for private access to larger models; guidelines for recipes and contributors; and a public report on a year at home with AI. The three plans named in the first group were drafted on 2026-12-17 (owner: "Draft the plans") and checked the same day, and each fold read again: summaries and guardrails for children build-ready with fixes; more than one Mac reworked three times at the joining of two Macs, the last at the owner's word (six digits carried to the first Mac and three carried back, no long code), read again for security and its fixes folded: build-ready with fixes. Each puts the owner's decisions first. Summaries and more than one Mac need a change of the front door first, not yet placed: the engine's counts of reused text, and the choice of its slot, kept from devices (`summaries.md`, section 6). Plug-ins, named beside MCP, appear in no plan. **Where each enters the order is the owner's to set.**

## Build Status

| Phase | Scope | Status |
|---|---|---|
| 0 | Scaffold: CLAUDE.md, SPEC.md, memory/, docs/, concept captured | Done 2026-11-25 |
| 1 | Household assistant built by hand on the Studio: engine, a model that fits, always-on server, one client, per-user keys, all measured | Current: under way. Models A, B and C measured and quizzed; MLX compared; keys, the chat page and an iPad on the home network tested ([docs/phase-1.md](docs/phase-1.md)). Left: the restart tests (AD15): a planned restart passed 2026-12-02 ([docs/phase-2.md](docs/phase-2.md), section 18), the power cut is still to measure. Two devices with one key revoked passed 2026-12-01 on the installed engine ([docs/phase-2.md](docs/phase-2.md), section 16). The model is chosen (plan A6) and a cold start measured (step 10) |
| 2 | v0.1: the `household-assistant` recipe. Recipe format, from-zero installer, capability rules, and the built-in update of Auster and of its models | **v0.1.0 released 2026-12-02** (an alpha; tag at `8b03a53`; [`docs/phase-2.md`](docs/phase-2.md), section 17); **v0.1.1 released 2026-12-02** (U8 alone; tag and `release` at `1057381`; [`docs/release.md`](docs/release.md)); **v0.1.2 released 2026-12-03** (the home network found by its port, and one setting; tag and `release` at `92e960c`); **v0.1.3 released 2026-12-04** (`auster report`; tag and `release` at `5ba9c2b`); **v0.1.4 released 2026-12-06** (Terminal finds `auster`, and `remove` keeps `~/.zprofile` whole; tag and `release` at `4e85cf6`). Building. V1 to V8 built and tested (`tests/run.sh`: the test stubs and fixtures, the registry reader and gate, section C, the recipe's test, the first install: `install.sh` and `common/driver.sh`; the engine job and the check job; keys, the QR code, the `auster` command and removal; the repo's own `registry.tsv`, `assets/` and recipe folder), order 1's chat template patched where it failed on some dates (BD20); U1, the update's rule file, U2, the records' readers and the ownership rule, U3, the registry fetch and each recipe's line, U4, `auster update` and the update run up to its question, and U5, the update's yes to the end (Auster's programs first, a change of setting and `auster people`, the checks with the publisher, the download, the isolated test and both ways of switching), and U6, `auster rollback`, `hold`, `auster unhold`, `auster cleanup` and the disk rule's and `auster verify`'s tests, built; U7, the update-waiting notification and the ownership rule in both jobs, built; U6's third part, an update that repairs a changed file of the build in use before Auster's programs change, built; U9, the release gate and the first real install's two findings, built; the model and the engine kept out of Time Machine, built (T135); the conventions' audit's faults fixed (2026-11-28: no key left in `$TMPDIR` by an interrupted check, curl's numbers in words, values matched before they are named, `status`'s codes in sentences; T136 to T144); the Auster app, built 2026-11-28 (`~/Applications/Auster.app` with the icon, `auster open`, `auster app`, `auster key copy`; T129 to T134), released in v0.1.0 with its checks at the Mac made, the Handoff check made 2026-12-04 and passed ([`docs/plans/app.md`](docs/plans/app.md) section 8); U8, withdrawn builds, built and verified 2026-11-30 on the branch `u8-withdrawn`, released as v0.1.1 2026-12-02 ([`docs/plans/withdrawn.md`](docs/plans/withdrawn.md)); `auster report`, built and verified 2026-12-01 on the branch `report` (made from `u8-withdrawn`), released as v0.1.3 2026-12-04 ([`docs/plans/report.md`](docs/plans/report.md); T121 to T128); the home network found by its port, so that a VPN on the Mac does not stop the server, with one setting the household can change at the Mac (`auster network --any`), both built 2026-12-03 and released as v0.1.2 the same day ([`docs/plans/home-network.md`](docs/plans/home-network.md); T73, T158 to T160); Terminal finding `auster` through `~/.zshrc`, with `auster remove` no longer cutting `~/.zprofile` short, built 2026-12-03 on the branch `terminal` and released as v0.1.4 2026-12-06 ([`docs/plans/terminal.md`](docs/plans/terminal.md); T161, T162). [`docs/plans/v0.1.md`](docs/plans/v0.1.md) is drafted in full (2026-11-26). The whole plan was reviewed the same day (pass 2, seven lenses), found to need rework, and reworked; re-checked six times and each pass's fixes folded; the owner accepted BD8 to BD20. **check-it'd 2026-11-26 — build-ready-with-fixes (pass 2g)**. V1 begun (`tools/mint-id`, `tests/run.sh`). Phase 2's first step settled the facts that can be settled on the development Mac ([docs/phase-2.md](docs/phase-2.md)) |
| 3 | `coders-companion`, the second recipe on the same format, as a test of the server's design: the recipe only (its editor integrations come with the clients, phase 7), and the decision on more than one recipe on a Mac (BD14) | Planning only: [`docs/plans/coders-companion.md`](docs/plans/coders-companion.md), drafted 2026-12-02; check-it'd the same day: build-ready-with-fixes on its second pass (a registry kind and descriptor format 2 for a recipe that serves this Mac only), corrections folded; CD1, CD3 and CD4 decided, CD2's principles set and its detail open. **Section 5's first runs, 2026-12-02** ([`docs/phase-3.md`](docs/phase-3.md)): Devstral Small 2 passes the entry rule's smallest form on the development Mac (10 of 10 tool calls, the coding test passed twice alike, 25,600 a person beside order 2); Devstral Small 2507 makes no tool calls with its own template; the household's build misses one tool call of ten, so option 5 does not hold as measured. **Devstral Small 2 is the coding recipe's order 1** (owner, 2026-12-02) |
| 4 | Auster's own front door, first part: pairing in place of pasted keys, encryption on the home network, accounts with an admin (from the concept's v0.4) | Next, ahead of phase 3's build (owner, 2026-12-04): [`docs/plans/front-door.md`](docs/plans/front-door.md), drafted 2026-12-04, its FD3 decided; checked 2026-12-04: needs rework (pass 1); reworked the same day, its ease check restated (R1 (a)); checked again: build-ready with fixes (pass 2), folded the same day, and its fold checked (pass 3), build-ready with fixes, folded; section 14's recommendations accepted by the owner the same day ("Accept all"); built once section 4 is measured. **Section 4 measured 2026-12-04 and 05** as far as the owner took it ([`docs/phase-4.md`](docs/phase-4.md); exit criteria 1 and 2 done; M9, the app's, measured 2026-12-09: an app needs no trust step, and iOS asks only for the camera). **Built 2026-12-05 on the branch `front-door`**, `main` brought into it after v0.1.4, and **merged into `main` on 2026-12-07** (owner: "Merge."), not yet released: exit criteria 3 and 4 met (every section 15 test and mutant, the whole suite green, the release gate's questions 9 to 12, `docs/api.md`); 5 (the ease check: **the app's since 2026-12-09, and v0.2.0 waits for it**, item 10 below), 6 (the guide) and 7 (released as v0.2.0) to come. The plan's as-built header lists what was built and its deviations |
| 5 | The front door, second part: limits for each person, which also makes MLX builds possible; optional escalation-tier hook (concept v0.4) | Planning only |
| 6 | `kids-homework-box`, `audit-tower`, trust-tier labels (concept v0.3) | Planning only |
| 7 | The clients, once the server's design is stable: the launcher window (concept v0.2), auster.chat, auster.codes' editor integrations, the browser the assistant drives | Planning only |
| later | `brain-cluster`, contribution guidelines. Several Austers on one network working together, and a shared operational database for a household or work group (owner, 2026-12-02, to evaluate later; [docs/concept.md](docs/concept.md)). **Windows and Linux on Intel** (owner, 2026-11-26: much later, not dropped) | Unscheduled |

**The server before the clients (owner, 2026-12-01).** "In terms of order, the clients are much less important than
the server": the clients would have to be designed again with every major change to the server's architecture, so
the server is brought to a stable conceptual design first, and the clients are built on it. The front door, which
was phase 6, now comes right after the second recipe, in two parts; the concept's v0.3 recipes follow; and the
launcher window, which was phase 4, comes last with the other clients, as one phase. This replaces the order agreed
on 2026-11-26 (household first, which phase 2 still is), the concept's roadmap, and the option of a slim first front
door noted earlier on 2026-12-01, which it takes up whole.

What follows from it, each to be settled in the front door's plan ([`docs/plans/front-door.md`](docs/plans/front-door.md), drafted
2026-12-04, checked, reworked and checked again the same day, build-ready with fixes; its FD2 finds the signing below
not needed to run, measured on the engine and on a prototype under launchd (`docs/phase-4.md`)):
- **Until phase 7, a household's client is a browser:** the engine's own chat page, and the Auster app that opens it,
  both built. Pairing first works in a browser; credentials kept in a device's Keychain come with a thin app for iPhone and
  iPad right after phase 4 (the plan's section 6a).
- **The front door is the first thing Auster needs a compiled program for,** since bash cannot serve an encrypted
  connection. So signing with the owner's Apple Developer account comes with phase 4, not with a window.
- **Encryption needs each device to trust the Mac's certificate,** which on an iPhone or iPad is a step the household
  takes by hand; the plan has to design it. **Decided (owner, 2026-12-04):** "let's build now with CA step and plan
  for app in the near term". Phase 4 builds the Mac's own certificate authority, trusted once a device; a thin app
  for iPhone and iPad, which accepts the Mac's key from the pairing code with no step in Settings, follows right
  after phase 4, ahead of phase 7's other clients (the plan's FD3 and section 6a). And the gate over all of it: "we
  need to remember the goal is to make this easy for users. If we fail the last check, the project will not be
  adopted" (the plan's ease check). **Restated after the plan's check (owner, 2026-12-04, R1 (a)):** iOS's own steps to
  trust a profile are about fifteen actions, so under the Mac's authority the check asks that Auster add nothing beyond
  them and leave no dead end; fewer than v0.1's ten actions is the app's bar, and no one but the owner adds a device
  by the trust step alone before the app has passed it. **Since 2026-12-09 the app comes before the release** (owner:
  "Yes, go to the app"): there is no ease check of the browser's way, and v0.2.0 is held until the app passes its own. **Since 2026-12-17 the check is made with the
  App Store's app,** after v0.2.0 (the way to v0.2.0, item 8), and what is held until it passes is other households.
- **Phase 7 starts once the server's design is stable** (a draft criterion): what a client talks to, which is pairing,
  credentials, the API and how it is versioned, is written down as one document and has held through a release, in use
  and not only on paper. A client depends on that interface and not on the server's insides: the registry, the update
  and the engine can change without reaching it.
- **So the front door is used by a test client before its design counts as stable** (agreed with the owner,
  2026-12-01; a draft, to settle in the front door's plan). An interface that nothing has used is usually wrong
  somewhere, and the first real client would then change the server: the same double work, the other way round. So the
  front door's phase builds a small test client, a script and not a product, which pairs, keeps a credential, chats
  over the encrypted connection and is refused once its access is revoked. It is a test in the suite, and what a
  client's author reads beside the document. An app on an iPhone or iPad meets rules of iOS that a browser and a
  script on the Mac do not, so the plan decides whether pairing is tried from an app on a real device before phase 7.
- **Where the front door listens is its own decision** (owner, 2026-12-02). Until then the engine itself listens on
  the home network, so the rule for where is strict: the network whose router was recorded (BD9), with one setting
  beside it from v0.1.2 (`docs/plans/home-network.md`). Once Auster's own program faces the network with pairing and
  encryption, where it listens becomes a preference the admin sets. The plan decides it then: a range of addresses (a
  subnet), several networks, an office's, and what becomes of the recorded router and of v0.1.2's setting. A subnet
  was left out of v0.1.2 for this reason, and because the usual ranges repeat from one network to the next.
- **The baseline pairing must beat** (a draft, 2026-12-01, from phase 2's key test, `docs/phase-2.md` section 16).
  Adding a phone or iPad to v0.1 takes about ten actions: a command in Terminal, the Camera's round button and Copy,
  an address typed into a browser, and the key pasted into the chat page's settings. It has two traps: the Camera's
  banner, which offers only Search and sends the key to a search engine, and a changed key, which leaves the page
  with nowhere in sight to enter the new one. The target is one scan, with nothing typed. Pairing should rest on what
  the Camera does on every device, opening a link: the Copy it offered for plain text went from the phone with an
  iOS change the same night.

**Phase 3 stays before the front door, narrowed to a test of the server's design (owner, 2026-12-01).** Its place
was inherited from the order of 2026-11-26; the owner asked for its rationale and kept it there, narrowed, for what
it settles before the front door is designed, and not as a finished coding product. Draft scope, to settle in its plan:
- **A second recipe of a different shape,** the concept's: a coding model for one person's editor on the same Mac,
  over localhost, carried through the same recipe format, registry, capability rules and update as the household
  assistant, with every change they needed made. Everything in v0.1 has carried one recipe only.
- **BD14 decided:** whether a Mac ever serves more than one recipe, and what that asks of memory. The front door
  either guards one engine or routes between several, so it is designed after this, not before. **Decided (owner,
  2026-12-02):** one recipe per Mac in phase 3, several expected later; the front door routes by the recipe of a
  request's credential from the start (phase 3's plan, CD1).
- **Measured on the development Mac,** as the household recipe was.

Not in it: editor setup beyond what its own test needs (phase 7), and limits for a coding agent that shares a Mac with
a household (the front door's second part). Whether it is released, and to whom, is decided when it closes. What the
local-layer plan gives to phase 3 (its section on what comes when) is weighed in phase 3's plan.

Estimated 2026-12-01, from phase 2's pace and with the uncertainty that grows with each later phase: the front door's
first part, pairing and encryption, lands around March 2027.

**Required from the first release (owner, 2026-11-26):** a built-in update. Starting the model checks whether a newer Auster is
out, and Auster can move a recipe to a newer model when one is available and appropriate. It is part
of phase 2 and is designed in the v0.1 plan, so no version is ever installed without it.

**Auster stands on its own (owner, 2026-11-26).** 1launcher is where the method came from: how
releases are cut, plans are checked and findings are measured. That stays shared. It is not the guide
for Auster's design, which has problems 1launcher never had: a server that is always on, several
people, models that can be quietly worse, and rules worked out on each Mac. Auster's documents read
without opening another repo, and its update code is its own.

**Engine principle (owner, 2026-11-26):** each platform gets the engine that is best on it, decided by
measurement. The Mac need not run what Windows and Linux run. A recipe therefore names its use and its
model, and carries a separate build (engine, file, checksum) for each engine and platform.

**Engine order on the Mac (agreed 2026-11-26):** v0.1 ships on llama.cpp alone, because it has keys
and TLS built in. MLX is measured once in phase 1, on the small model, for information. MLX builds
are added in phase 5, behind the front door of phase 4, since MLX's own server has no keys. If the phase 1
measurement shows MLX is much better on Mistral Small 4, it moves up to right after v0.1.

**Auster assesses the Mac and adapts (owner, 2026-11-26).** Nothing that depends on memory or disk is
a fixed choice. How a model is swapped, how many stay loaded and how many earlier builds stay on disk
are rules evaluated on each Mac. A Mac with room for five models is treated as one.

**Small businesses are a later use case to keep possible (owner, 2026-11-30).** v0.x is for households. The plans for
the front door (phases 4 and 5) and the clients (phase 7) keep an office's needs in view: accounts with an admin
role and offboarding rather than device keys, encryption on the network as a requirement, the server starting at
boot, updates on a schedule with notices to an admin, recipes whose models' licenses allow commercial use, and more
people at once. Office use would be a profile of the same server and a recipe of its own, never a second product;
the software stays MIT.

**Fewest parts on the household's Mac (owner, 2026-11-26).** "Lean" means few things installed on the
person's Mac, ahead of little code for us to write. What follows from it, each to be confirmed in the
plan: v0.1 requires no Homebrew, Python or Docker; the engine's own chat page is tried before a
separate client such as Open WebUI (`llama-server` serves one by default); as few background jobs as is
safe. The shape this points to in the long run is the engine inside one native app, which is where
MLX fits.

Side tracks, not phases: funding, whose notes are kept privately. The name is settled (2026-11-28).

**Current phase:** 2, building: V1 to V8, U1 to U7 and U9 done, with U6's third part, the Time Machine exclusion, the conventions' audit's fixes and the Auster app; **v0.1.0 released 2026-12-02**, an alpha, and **v0.1.1 the same day**, U8 alone. **v0.1.2 released 2026-12-03:** the home network found by its port, so that a VPN on the Mac does not stop the server, with its one setting (Next, 1). **v0.1.3 released 2026-12-04:** `auster report` (Next, 3). **v0.1.4 released 2026-12-06:** Terminal finds `auster` (Next, 9). Phase 1's last item needs the owner, and so do three of phase 2's first-step checks ([docs/phase-2.md](docs/phase-2.md)). The household recipe's model is chosen: Mistral Small 4, then Magistral Small (plan A6)

**First release (owner, 2026-11-28):** installable well before 2026-12-17, for a few testers. It is
**v0.1.0**, with "alpha" said in the README and on auster.build (an alpha, not a beta: owner, 2026-12-02); fixes go out as v0.1.1 and up, through the
built-in update. In order: a real install from zero on the Studio (done 2026-11-28); U6's third part (built); U9 (built)
and the first `release` branch and tag (public, on the owner's word; done 2026-12-02); the D12 checks at the Mac; U8 as
v0.1.1 (released 2026-12-02; the Studio took it at the release's step 5, so the first real update by `auster
update` waits for another Mac); auster.build's how-to, the guide the program already
names ([`docs/plans/site.md`](docs/plans/site.md), checked build-ready-with-fixes 2026-11-28: a preview to discuss
first, then launched after v0.1.0; it closes v0.1's exit criterion 4. The preview is live since 2026-11-29 at
preview.auster-build.pages.dev, uploaded by the website's deploy; Daily use, Removing it and T148 are built since, and
Help waits for the owner's SD6 answers). Also before v0.1.0: the model and
the engine kept out of Time Machine ([`docs/plans/backup.md`](docs/plans/backup.md); built), and the Auster app
([`docs/plans/app.md`](docs/plans/app.md); built; v0.1.0 carries it (owner, 2026-11-28), since an update never adds it to a Mac
that does not have it, once its checks at the Mac pass at the release's step 5); both checked 2026-11-28, and Auster's conventions
are on one page ([`docs/conventions.md`](docs/conventions.md)). Then `auster report`, a report
a tester reads and emails to reports@auster.build ([`docs/plans/report.md`](docs/plans/report.md), re-checked
and built 2026-12-01 on the branch `report`, released as v0.1.3 on 2026-12-04), after U8 and after v0.1.2, which is the home network's (Next, 1); the owner set that address up with the domain, and it received a test message on 2026-12-04. A tester's Mac, by section C:
Apple Silicon with 32 GB or more (24 GB is refused), on macOS 27 (BD15).

**No one but the owner before phase 6 (owner, 2026-12-01, after the key test):** "I think we're going to get to
phase 6 before I invite anybody besides me to work on this." Adding a device to v0.1 was too confusing to put in
front of a tester (`docs/phase-2.md` section 16), so testers wait for the front door. It makes v0.1.0 an alpha
(owner, 2026-12-02); what else it changes in the release above and the README's lines is not yet worked through.

**The README by 2026-12-16** (owner, 2026-11-28), each line only once it is true: the status, dated, and
"alpha" only after v0.1.0 is tagged; the households it is in daily use in, as a count; what was measured on
which Mac (added 2026-11-28); which of "What it is meant to do" v0.1.0 does and which are planned, with no
link to data centers claimed before it works; a link to auster.works once that site is live; auster.build
once it is a site, not a redirect here. The mark at the top only if the owner chooses it.

**Next:**
1. **The home network and a VPN** (owner, 2026-12-02: a household must be able to use a VPN on the Mac that
   serves). Today the engine job, the check job, the installer and `auster network` each find the home network by
   the default route (`home_address`, `address`, `au_home_network`, `au_router_now`), so a Mac whose VPN takes that
   route is refused as `not-home`, and an install there is refused, though its Wi-Fi or wired port is still on the
   home network. **Decided (owner, 2026-12-02), for v0.1.2, ahead of `report`:** (1) the rule stays for every Mac,
   the recorded router its default; (2) the home network is found by its port (each Wi-Fi or wired port with a
   private address, that port's own router compared with the one recorded), the engine listening as now on that
   port's address and `127.0.0.1` only; (3) when the network is not the recorded one, the words name `auster
   network`; (4) one setting, the household's to change at the Mac: any Wi-Fi or wired network with a private
   address, for a Mac that stays where it is. No subnet now: that is the front door's (above). The plan:
   `docs/plans/home-network.md`, checked 2026-12-03 (build-ready-with-fixes, corrections folded). **Part A was built
   on `main` (2026-12-03):** points 1 to 3, the three programs walking the ports and never reading
   the default route, and the words (T73, T76, T104, T158, T160). It follows the plan's recommendations for the two
   of section 8's eight decisions that shape it (N3, the notification when the Mac is not at home; N8,
   `auster status` not naming the setting). **Part B, the setting, was built too (2026-12-03):**
   `auster network --any`, which says what it opens and asks first, and `auster network --home`, which ends it; the
   record `builds/network`, read by the engine job, the check job and `bin/auster`; the words; the guide's account
   of what the setting opens (T159, and T87's, T95's and T148's edits). It follows the recommendations for N1, N2,
   N4 and N6. **The owner accepted all eight recommendations (2026-12-03),** so v0.1.2 carries both parts and
   nothing else that changes a program. On `7cab1ff` the whole suite is green and so is every mutant (533 red), and
   `main` is merged into `report` with the suite green on the merge. **Released as v0.1.2 on 2026-12-03** (tag and
   `release` at `92e960c`), on the owner's word, after the plan's exit criterion 6 was measured on a Mac with a VPN
   app connected and holding the default route (the plan, "Measured with a VPN connected"): the update's restart,
   `auster restart`, and `auster network --any` and `--home` each with a restart, all started the engine and passed
   the check; a phone at home opened the chat page with the VPN on; with Wi-Fi off, `no-network`. Not measured: a
   Mac with two ports. Left for the owner: `auster restart` waits the check's whole three minutes before it says
   `no-network` or `not-home`, though the engine job's start says so within seconds.
2. v0.1.1 is out (2026-12-02). Left: U8's exit criterion 8 (UL7), on the owner's word; and the first real `auster
   update`, which opens its `.command` file in Terminal at the Mac's screen (a D12 check no test makes: the tests
   replace `open`). It needs a Mac still on an older version when `release` moves: step 5 leaves the Mac it runs on
   at the new version, `auster update` refuses when nothing is waiting (`au_cmd_update`), and `auster rollback` no
   longer gives back the earlier programs once the server check has passed (it deletes `jobs/previous/`). A second
   Mac is expected: v0.1.3 was published before it came (owner, 2026-12-04), and v0.1.4 on 2026-12-06 with no
   install on it recorded, so it installs v0.1.4 from the release line and takes v0.2.0 by `auster update`. Whether it is the iMac of item 6 is not recorded.
3. `report` (`auster report`, built 2026-12-01, with issue #1's spelling sweep on top). **Released as v0.1.3 on
   2026-12-04** (tag and `release` at `5ba9c2b`), on the owner's word, after the report plan's exit criterion 4:
   reports@auster.build received a test message, and a report made on the Studio, 26 fields, was read line by line
   by the owner, with no private value in it. Step 5 took it on the Studio (the server check at 75.0 tokens a second,
   `auster status` naming v0.1.3), not through `auster update` itself (item 2). Left: Help (criterion 3), with SD6.
4. Phase 1's last item: the power cut (AD15); the planned restart passed 2026-12-02 (`docs/phase-2.md` section 18).
5. The app's checks left (`docs/phase-2.md` section 17): Spotlight in a fresh account (UL11); the Dock through the
   first update that changes the app. Handoff, with an iPhone by the Mac, passed 2026-12-04.
6. Phase 3's build (`docs/plans/coders-companion.md`, sections 4 and 9), once the coding recipe's context range is
   decided; Devstral Small 2 is its order 1 (2026-12-02). The range was measured on the development Mac on 2026-12-04
   (`docs/phase-3.md`): answers right to 120K tokens; a prompt of 64K read whole in about two minutes, one of 120K in
   about six. **Decided (owner, 2026-12-04): 32,768 to 131,072 a person,** section C giving each Mac the most that
   fits (CD5). Built after the front door (item 10). The iMac (M6, 32 GB), for the runs on the smallest Mac and its GPU
   limit, is expected between 2026-12-11 and 2026-12-15 (owner, 2026-12-04).
7. The guide: auster.works uploads `main` again for the preview (Daily use and Removing it; the website's issue 6);
   Help once the owner answers SD6 and mail works (Email Routing to receive, Resend to send replies: SD6 as amended
   2026-12-01; their records, the website's issue 7); the launch after v0.1.0 (`docs/plans/site.md` section 10).
8. The README by 2026-12-16 (above). Its status line is dated 2026-12-16, says alpha, and names what `main` holds toward v0.2.0 and no release does yet. Which of "What it is
   meant to do" v0.1 does is in (2026-12-04, the owner's approval), and so is the count: in daily use
   in one household (the owner, 2026-12-04). auster.works is linked (2026-12-14, once live). Left: auster.build, still a redirect here. The GitHub About's
   description stands; its website and topics wait for the same links (owner, 2026-12-11: "Leave for later").
9. **Terminal finding `auster` after an install** (owner, 2026-12-03: "we need a similar process in the
   install"). On the development Mac, Terminal did not find `auster`, so its key could not be copied: the first
   install's answers came from a file, which said no to the line in `~/.zprofile`, and nothing offers that line again
   (`docs/phase-2.md`, section 17). The line was added by hand. Even then, a terminal built into another app did not
   find `auster`: its shells are not login shells, and zsh reads `~/.zprofile` only in a login shell. Planned in
   `docs/plans/terminal.md` (the owner accepted its six recommendations on 2026-12-03: the line goes in `~/.zshrc`,
   under the install's yes, and an update adds it where it is missing), checked, and **built on 2026-12-03 on the
   branch `terminal`, for v0.1.4, after `report`'s v0.1.3**. It also fixes a fault in every release so far: `auster
   remove` can cut `~/.zprofile` short or delete it when its write fails, as on a full disk. **Merged into `main` and
   released as v0.1.4 on 2026-12-06** (owner, 2026-12-06: "Yes, prepare v0.1.4", then "Publish"; tag and `release` at
   `4e85cf6`). The update on the development Mac showed the Terminal line and added it, and the plan's exit criterion
   4 was checked by tool on 2026-12-09. Left: its criterion 5 (a second Mac's install).
10. **The front door, phase 4** ([`docs/plans/front-door.md`](docs/plans/front-door.md), drafted 2026-12-04). Built
   next, ahead of phase 3's build (owner, 2026-12-04: "let's build now with CA step and plan for app in the near
   term"). Checked 2026-12-04: needs rework, folded the same day. The owner restated the ease check (R1 (a)): iOS's
   own steps are about fifteen actions, so the full bar is the app's. Pairing became two codes, so that no secret
   travels where a plain-HTTP page can read it; the authority signs through an intermediate held to `.local` names,
   its root's key deleted; the program travels in the tagged tree with Auster's own programs; the move is checked
   through the front door. Checked again the same day: build-ready with fixes, folded. The second check moved two
   recommendations: the cookie to `SameSite=Lax` (FD5), and the profile to the trust page by default (FD14). A
   fitted check of that fold found the `Origin` rule grown to cover Bearer requests, which would have refused
   Auster's own probes; folded. The owner accepted section 14's recommendations the same day ("Accept all"). Go
   1.27.4 installed on the development Mac the same day, on the owner's yes (`CLAUDE.md`, places outside the repo).
   Before code: the measurements by hand (section 4). Its last gate is the ease check. **Section 4 measured
   2026-12-05** (`docs/phase-4.md`): with the iPhone, the browser's trust step works in Safari, fails in Firefox
   Focus at every step, and fails the ease check in Safari (owner: "This is the state of kludge"); macOS's firewall
   asked nothing. The rest of the browser measurements stop there (owner, 2026-12-05: "continue along the same dev
   path but just not get sidetracked on browser rabbit holes. keep the eye on the prize so to speak"); M9, the app's,
   was measured on 2026-12-09 (below). Resumable answers stay, each device's kept apart (owner, 2026-12-05: "Keep
   resume, per device").
   Section 4's findings are folded into the plan and checked the same day (build-ready with fixes, folded), and the
   check's two measurements by tool taken and folded the same day: deleting a kept answer frees the engine's slot at
   once, and `.svg` joins the page's patterns. **Built 2026-12-05 on the branch `front-door`** (the phase 4 row above),
   `main` brought into it after v0.1.4, and merged into `main` on 2026-12-07 (owner, 2026-12-07: "Merge."); not yet
   released. **When the ease check runs: before the release, on the development Mac's own install** (owner, 2026-12-09:
   "it is ok to test on this setup rather than a second copy, no one is relying on this working at the moment"). So that
   Mac moves to the front door first, from `main`, and stays on it whatever the check finds (the plan, section 13, "The
   trial"). **Moved 2026-12-09,** at the second try: the first failed its server check on a fault that every install
   would have met, fixed the same day (T191). Until v0.2.0, neither the installer line nor
   `auster people` is used on that Mac. **The ease check is the app's, and v0.2.0 waits for the app** (until 2026-12-17, when the check moved to
   the App Store's app and v0.2.0 stopped waiting for it: item 8 above; owner, the same
   evening, on running it through the browser: "do we really need this though if we are going to a dedicated app from the
   app store? i feel like this could be a rabbit hole", then "Yes, go to the app"). The app's plan
   (`docs/plans/phone-app.md`) is checked (2026-12-09, build-ready-with-fixes, folded). The owner decided its
   section 13 the same evening: no TestFlight, registered devices first. **It is built
   (2026-12-10), in Apple's simulator; signed by the LLC's team and on the owner's iPhone and iPad since 2026-12-13.** Real devices, a
   child's iPad among them (since 2026-12-17 with the App Store's app), are tried in one session, and before anyone else gets the app
   (owner, 2026-12-10; the plan, section 3). A second Mac, of 32 GB and expected 2026-12-14 (owner, 2026-12-13: "32 I think. It will be here Monday"), tries it before v0.2.0, and is where photos are tried, since order 1 does not fit it (`docs/plans/photos.md`, VD8);
   another household comes after the release. The Apple Developer account, the owner's LLC's, was approved 2026-12-13; each device is registered with it by `phone/install`.
   **M9 measured 2026-12-09** on the owner's iPhone: a throwaway app paired by the two codes alone, 1.7 s from the first
   to the chat page, with one question from iOS, for the camera, where Safari took fifteen actions of iOS's own. So the
   app's plan (section 6a) has its measurement. **Found and fixed the same day:** a narrow window or a Terminal line
   spacing above 1 broke the codes `auster pair` draws, so at the Mac they now come as pictures in a window of their own,
   and as text only where they fit (the plan, section 7). No phone has scanned the new ones yet: the app's first build does.
11. **What to borrow from Hermes Agent** ([issue 5](https://github.com/macaiport/auster/issues/5), filed 2026-12-09
   at the owner's request). Hermes is a client of a model, not a model server, so it gets no recipe; its designs for
   memory, night work, scheduled jobs and skills go into the two drafted, unphased plans (`docs/plans/local-layer.md`,
   `docs/plans/agents-and-escalation.md`), and it may test Auster's interface as an outside client. To be taken into
   the roadmap (owner, 2026-12-09: "we will incorporate into roadmap"). **The outside-client check is phase 3's**
   (owner, 2026-12-09: "Yes, phase 3"; `docs/plans/coders-companion.md`, section 6a, not yet checked): by its own
   documents, as the issue cites them, Hermes needs 64,000 tokens of context, the household build gives each person
   32,768, and the coding recipe up to 131,072.
12. **A person's history kept on the Mac** (owner, 2026-12-10: "a users history should carry over between devices on the
   server"). Today each device keeps its own conversations: the engine's page stores them in that device's browser (IndexedDB,
   `b12359`), with nothing on the Mac, and can only export and import them as a file. So carrying them over needs a chat page
   that keeps them on the Mac, for each account; a script slipped into the engine's page to copy its store would break with the
   page's next change. To be settled with it: the pairing's check, a number on the device confirmed at the Mac (a pairing taken by
   someone else would read that person's history); whether the history goes into the Mac's backups; that it is deleted with its
   account; and moving each device's existing conversations in. The memory plan's night work already assumes conversations on the
   Mac (`docs/plans/local-layer.md`, M4b). **When: right after v0.2.0, ahead of the coding recipe** (owner, 2026-12-10: "Right
   after v0.2.0"). **Its plan is [`docs/plans/history.md`](docs/plans/history.md),** checked whole on 2026-12-11 and
   build-ready-with-fixes after a fitted re-check (pass 5), its corrections folded; its last open decision, HD17, is
   decided (owner, 2026-12-11: the yes is kept when pairing makes a person's account). History is for
   people's own accounts; the household's devices carry nothing. The Mac's side comes first. Its HD1 weighs this item's
   sentence on a script against a script used only in pages it was tested with; the measurements (HM1 to HM6, in
   `docs/history.md`, scripts in `scripts/history/`) found the script's way sound. The owner's decisions are in its section 11.
   The check and the measurements were done on 2026-12-11 while v0.2.0 waits on the developer account (owner: "Yes, start
   now"). Two measurements waited for a real iPhone and a real model; the model's was made at step 5. **The build began on 2026-12-20,** after v0.2.0: HD18
   and HD19 decided that day (a shared device's conversations kept when it becomes a person's; a restored Mac's history
   offered back), the plan checked again (pass 6, its fold re-checked as pass 7: build-ready with fixes), and step 3 of its
   section 9, the store on the Mac, built and tested (3a to 3c). The build found that deleted documents still kept had to
   count among an account's 20,000, or a device could fill the Mac with them; the plan says so now. Step 4 followed the
   same day: the number a person's device shows, typed at the Mac before it carries their conversations (`auster device
   confirm` for later), whose device it is when `auster pair` names no one, and the pairing page's three texts (HD18),
   with a v0.2.0 front door's data kept byte for byte through the update. Step 5 followed on 2026-12-21: `phone/test` serves
   the pinned engine's own page through the front door, drives two devices at once and reads the page's rows; a real
   model's rows were the stub's, field by field (HM5), and the shared fixture gained the system prompt's row, which the
   page writes into every household's conversation. Step 6a followed the same day: the front door now serves the chat
   page itself where history needs it. The page's requests reach the Mac alone (`connect-src 'self'`, issue 7); `/sw.js`
   is Auster's own worker, which removes the page's; and a page the script was tested with, by its sha256 on
   `door/history-pages`, gets the line that loads the script. A page not on the list goes as the engine sends it, and
   the state says why. Step 6b followed the same day: the script's pure parts, in `door/history.js`, which make and read
   the documents exactly as the shared fixture has them, join a conversation changed on two devices without losing
   either side, apply what the Mac sends without removing what was written here, find at the start what changed while
   no script watched, check the page's store before touching it, tell a person's delete from an emptied store, keep a
   device's conversations apart when it changes hands, and load the page again only once the engine answers. Loaded in
   the page they still do nothing: 6c wires them to the Mac, the page's store and the line a person sees. Step 6c began
   the same day: the script works in the page, and in the simulator a conversation made on one device, with a photo, a
   group, a pin and an edited question, shows whole on the other at its next opening; an open page loads again by
   itself only when unused, never mid-answer and never while the engine is away, and otherwise shows its line. The
   build found that a move into a group could be lost when the page was loaded again at once; the script now notices it
   at its start. Then: two devices left at rest write nothing; a rename and a delete reach the other device; a page the
   front door does not know is reported and touched nothing; and, from the security review, a conversation left on a
   device that changes hands, known to the notes or not, is never sent to the new account, nor is one left on a shared
   device that is later made a person's own. On 2026-12-22 the other fourteen rows followed, each on an iPhone and an
   iPad in the simulator: a device's conversations from before go to the Mac when it is first confirmed, and nothing of
   another person's goes with a device that changes hands; a shared device shows its line and sends nothing; what is
   written goes, and what the Mac refused goes again; an emptied store is filled again from the Mac; two devices writing
   at once keep both; a conversation made while a device waits to be confirmed arrives once it is; a Mac put back to an
   earlier copy gets back what the devices hold; what was written while history was off is found when it is on again;
   the conversation a person has open is never changed under them; a page that never started is left alone; one
   conversation too large holds up no other. The build found, and fixed, that a device whose store was emptied but whose
   notes were kept never got its conversations back, nor one whose refill was cut short (the Mac failing, or the network
   gone, before every conversation had come). It also found that in the simulator a page put down soon cannot
   read its store, so what a real iPhone sends as it is put down is for the session with the devices to measure. Step 7
   followed the same day: the install and the update make the Mac's store of conversations; a Mac restored from a
   backup sets each person's aside, whole, and making their account again by the same name offers them back; and
   `auster status` says what is carried, what waits for a number, and what is set aside. Step 9, the guide and the other documents, followed on 2026-12-22: the guide, the privacy page,
   `docs/api.md` and the backup plan say what history does. Step 8, the ease check, is next.

**Auster's icon on the Mac (owner, 2026-11-28):** the app icon in `docs/brand/app-icon/` is to be Auster's own
icon wherever it shows in Finder or the Dock. The first thing to carry it is the Auster app, a double-clickable
Auster that opens the chat page ([`docs/plans/app.md`](docs/plans/app.md), built 2026-11-28). Since 2026-12-14 the icon is
the one in `docs/brand/app-icon-glass/`, on the Mac and in the iPhone and iPad app (owner: "if we're gonna compete with things
on the App Store, we need to look pretty and be ready"). **The Apple Developer account will be an organization's, the owner's LLC, registered within about a week of
2026-12-04, once its D-U-N-S number arrives** (owner, 2026-12-04; first planned for the week of 2026-11-30), so that
Auster's app can later be signed and notarized. What Apple's documentation says that needs, not yet measured, is
in the app plan's section 12: a small compiled launcher, the signed app as a release file fetched by sha256, and
once notarized, a replacement made only by software of the same developer team. That is a plan of its own. **The
Mac App Store does not fit Auster** (its rules bar downloading the engine and updating outside the store; the app
plan's section 12, read 2026-12-04): the Mac's standard install is a notarized download, and the iPhone and iPad app
goes onto registered devices while Auster is a beta, then into the App Store (owner, 2026-12-09; no TestFlight).

**Parked, for later discussion** (not phased, not in any plan): [docs/concepts/](docs/concepts/).
- [central-services.md](docs/concepts/central-services.md): a central service that Auster works
  without: a collector of figures shared back, and a relay to data centers that pools households and
  keeps nothing (2026-11-27).
- [browsing-and-search.md](docs/concepts/browsing-and-search.md): the assistant using a browser the household can
  see and take over, and searching without one, with the rails both need (2026-11-30).
- [reaching-home.md](docs/concepts/reaching-home.md): a low-cost broker that connects a browser anywhere to the household's
  own Mac and can't read what passes, the phone app giving the yes (2026-12-09).

---

## Public since 2026-11-26

The repo is public: transparency is part of the ethos, and the update
check has to be able to read it. The project is kept apart from the owner's other projects, not hidden.

What was done first:

1. Internal notes (funding, naming, the original concept note) were moved out of the tracked files into
   `private/`, which is never tracked. `docs/concept.md` is an edited public version.
2. The GitHub repo was deleted and created again from a history of one commit, so no commit carries
   those notes. The earlier history is kept privately.
3. An MIT license, in the name of the contributors.
4. README, CHANGELOG, CONTRIBUTING, SECURITY and CODE_OF_CONDUCT.
5. A scan of every commit and file for references to the owner's other projects: none.
6. Repo settings: issues and discussions on, wiki off, private vulnerability reporting on.

Still open:

- ~~The name checks.~~ **Settled by the owner on 2026-11-28:** searches found no prior art, no legal
  clearance is sought, and the name stays Auster.
- The rulesets on `release` and the `v` tags, which come with the first release (plan AD10).

---

## Review of the concept against the development Mac (2026-11-26)

Measured on the Mac Studio (M5 Max, 64 GB) unless a source is named.

- **Usable GPU memory is 53,084 MiB (about 55.7 GB).** Read from `llama-server --list-devices`,
  llama.cpp 0.3.0 from Homebrew. That is 81% of the total, above the concept's "⅔–¾" rule.
- **The flagship model does not fit.** The concept gives Mistral Small 4 as 119B. At exactly 4 bits
  that is 59.5 GB of weights, before any context. So the matrix row "64 GB: 119B MoE 4-bit tight" is
  wrong, and `household-assistant` as specified cannot be tested on this Mac.
- **A "4-bit" file is not 4 bits.** The Devstral Small 2 Q4_K_M file was 14,334,446,752 bytes for a
  24B model, about 4.8 bits per weight.
- **The only engine installed is llama.cpp.** No LM Studio, Ollama, MLX or Open WebUI.
- **No model is installed.** The one that was (Devstral Small 2, trialled 2026-10-26, never adopted)
  went to the Trash on 2026-11-26. The owner's decision: start fresh from the concept and do not port
  that trial.
- **The trial's measurements still stand as reference** (`runbooks/devstral.md` in the private
  `metal-working` repo):
  - It needed two chat-template fixes and a temperature setting, all specific to the client. A recipe
    must pin the template, sampling settings and client version, as well as engine, model and quant.
  - Decode ran at 30–36 tok/s and was bound by memory bandwidth; a 128K context took 33.4 GB in all.
    The capability rules need bandwidth and context, not only total memory.
  - The file came from a third-party quantizer (unsloth), not the model's publisher.
  - Its no-egress sandbox is the mechanism `kids-homework-box` and the trust tiers need.
- **The household server has not been built by hand yet.**
- **Checked later the same day** ([docs/shortlist.md](docs/shortlist.md)):
  Mistral Small 4 is 119.4B and Apache 2.0, with no service clause in its license field; its 4-bit
  files are 69.5–73.8 GB. Apertus 70B fits at 4 bits (43.7 GB).
- **Disk:** the Studio had 64.2 GB free of 2.0 TB on 2026-11-26. Phase 1's candidates are about
  44 GB each. **Planning assumption (owner, 2026-11-26): at least 500 GB will be free** once another
  project's tests finish and its files are tidied. Until the space is really there, nothing large is
  downloaded. Measurements also wait for those tests to end, because both would be competing for the
  same memory bandwidth.

---

## Phase 1 — the household assistant, by hand

No product code. The aim is one working household server on the Studio, and the measurements the
v0.1 plan needs. What is done by hand is written down in order in [docs/phase-1.md](docs/phase-1.md).

**The checks Auster will make are made by hand first, and nobody's word is taken for them:** free
disk, memory, what else is running, and whether the publisher still offers the pinned file. They are
run again before each download and each measurement.

### Scope
- Engine: llama.cpp (agreed). Choose the model from the three in the shortlist: about 55.7 GB is
  usable by the GPU, and context and several users need room inside that.
- Measure MLX once on the small model, same questions and context size, and record the difference.
  Preferably through the Swift MLX stack Osaurus uses ([docs/shortlist.md](docs/shortlist.md)), since
  Python is not something Auster would ship.
- Run it as an always-on server that comes back after a restart and answers at a fixed name on the
  home network.
- One client that works from an iPad, with a separate key for each person.
- Proposed as out of scope: fail-over to a second Mac (concept Q2).

### Exit criteria (draft, to be confirmed)
1. The model is chosen, with the reason and the alternatives that were measured, and the one MLX
   measurement is recorded beside llama.cpp's.
2. Written down from measurement: memory in use at the working context, prefill and decode speed,
   and the time to a first answer after a restart.
3. Two people use it from two devices at the same time, each with their own key. Revoking one key
   stops that person only.
4. The Mac restarts and the server is answering again without anyone touching it. **Not true of a
   Mac with FileVault on, or with restart after a power cut off:** someone has to start the Mac or
   unlock its disk first. The plan's decision AD15 settles how.
5. Every step done by hand is written down in order. Phase 2 turns that list into the installer.

### Test plan (draft)
Each criterion is tested by doing it and recording what was seen, with the command and its output.
Criterion 3 is run with a key that was never issued as well, which must be refused.

### Rollback
Everything phase 1 installs is listed as it goes in, with the way to remove it. Nothing else on the
Studio depends on it.
