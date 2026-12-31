# The Auster app in Apple's App Store

> **Status: check-it'd 2026-12-14 — build-ready-with-fixes (pass 2): four lenses, needs-rework; reworked; a fitted re-check of the rework found no blocker, and its corrections are folded.**
> The findings and where each landed are under "Review corrections", near the foot. The builder-simulation lens ran
> 2026-12-17, as the build itself (Review log, pass 3). The build was to come after v0.2.0 (owner, 2026-12-14: "Let's push toward the App Store then and avoid this
> madriguera de conejo"; asked to plan it now, while v0.2.0 waits: "Yes please"). It is the addition that `phone-app.md`,
> section 10, names, as a document of its own. Tracking: `SPEC.md`, the way to v0.2.0, item 8 (until 2026-12-17, "After v0.2.0, not before", first entry). Code is cited as
> it stands at `ae3dade`, and the re-check read it at `9e669d1`. Apple's pages were read on 2026-12-14 and are listed under Sources; a claim marked **unverified**
> was not read there.
>
> **Moved up 2026-12-17:** built now, beside v0.2.0's last items, not after them (owner, asked to ready spare devices for an ease check by
> cable: "how soon can we get an app store version for an actual test? I don't really think this test is telling us something
> useful if does not use our actual final install process", then "Yes, move it"). So the Mac's half goes out in v0.2.0 itself, which
> is the release before submission, and the ease check is made with the store's app (section 13, "The order"; criterion 10;
> `SPEC.md`, item 8). Where a section below still speaks of a release after v0.2.0 and before the submission, v0.2.0 is meant.
>
> **Six of the owner's decisions taken 2026-12-17:** AS2, AS3, AS4, AS15, AS18 and AS20, each as recommended (the owner, shown the six with
> their reasons: "Accept all six"). AS11, AS16 and AS19 fall with AS20. Where a section below still builds the model's
> name or its rename, that part is left out of 1.0. The rest of section 17 stays as recommended there until the owner says otherwise.

> **🔧 As-built (2026-12-21): build 1.0 (1), sent to App Store Connect 2026-12-19, was submitted for review by the owner on 2026-12-20, to be released by hand (section 13, step 8), and approved by Apple on 2026-12-21; the owner released it the same day, and App Store Connect said it would show in the store within about 24 hours (steps 9 and 10).** The app's record is made, as "Auster AI" (AS5). Section 12's items 1 to 7 and the
> pairing page's half of item 8 (`9fa82a9` to `a961d81`, and the commit that carries this header). Left: item 9 and item 10's link to the store, built since (the paragraphs below) and to go out once the store's page loads (`/privacy/`
> went out with v0.2.0); the oldest iOS (section 13, step 4), and the rest of the owner's in section 13. Deviations, each marked where it belongs:
> a device revoked before it is paired for someone else is asked too (section 5, the second row of its table); a code of another Mac
> ends the old pairing at Go on, finished or not; the store's pictures are taken at both iPhone sizes; Apple's audit passes over more than the web view. **Verify against:** `phone/Auster/Settings.swift`, `Chat.swift`
> (`forget`), `door/pair.js`, `door/routes.go` (`pair`), `phone/store`, `phone/test` (`newcode`, `another`, `buttons`, `audit`), T171, T176, T284.
>
> **🔧 As-built (2026-12-21): item 9 built, in the commit that carries this paragraph; it goes out in the next release once the store's page is
> seen to load (section 13, step 10), which it had not been when this was written.** The store's address is the one App Store Connect gave, as
> of 2026-12-21: `https://apps.apple.com/app/id6848868374`, in the short form, the Apple ID alone (AS5). Apple's own link also carries a
> name (`/app/auster-ai/id…`), made from the display name, which is a label and may change, so it is left out. The address is one
> constant, `appStore` in `door/pages.go`, and typed in T176. On an iPhone and an iPad, the iPad whose Safari calls itself a Mac told by
> its touch points, the trust page's first words, in every state, are "Get the Auster app", linked there, and "Open it and point it at
> the code on the Mac's screen."; the steps in Settings fold under "Without the app", and the state for another browser no longer asks
> for Safari. A Mac and other devices see the page as before. The pairing page's words for another browser name Auster AI from the App
> Store before Safari. T176 holds each, with T176p to T176z, each seen red: the link left out in one state each (eight), another app's
> address, the pairing page's old words, and the fold left out of the page. Deviation: "the same code" (`phone-app.md`, section 8) is
> "the code on the Mac's screen", since in the trusted state the Mac already shows the second code, and a page opened with no session,
> or from an icon, came from no code at all. **Verify against:** `door/pages.go` (`appStore`, `trustPage`), `door/trust.js`,
> `door/pair.js`, `tests/door-js.js` (`trust-at`), T176.
>
> **🔧 As-built (2026-12-21): item 10's link to the store built, in the commit that carries this paragraph, after item 9's (`b2ed8f9`); it goes
> out with item 9.** Phones and iPads links "Get Auster AI from the App Store" to the same address, and its steps for a browser say that the
> trust page offers the app first, with the steps under "Without the app", and in another browser the app alone. T147 lets that one
> address at Apple's through, typed there, and no other, and finds it linked from `/devices/`: T147f (another app's page) and T147g (the
> link gone) seen red. Daily use lists no new command, since AS20 left out `auster model rename`. **Verify against:**
> `site/pages/devices.html`, T147.

## 1. Why, and what decides

Outside the EU the App Store is the only way the app reaches a household the owner doesn't know (`app.md`, "Not the Mac App
Store"). Registered devices were a bridge and are dropped (`phone-app.md`, section 10). The work it finishes is `SPEC.md`'s
first entry after v0.2.0.

**What decides:** a household that has never met the owner points an iPhone's Camera at the Mac's first code, taps "Get the
Auster app", installs it from the store, and is in the chat, in the nine actions `phone-app.md`, section 4, counts. That is
section 16's criterion 10.

**Asked of this plan, as `CLAUDE.md` asks ("Does it ship?"):** every part below is in the released app or is something Apple
requires before it. Three things were weighed and kept small: the tests that press buttons (section 14), the demonstration
for Apple's reviewer, which is designed only in outline and built only if Apple asks (section 4), and the thinking level,
which is left out of 1.0 because nothing on the Mac knows one yet (section 5).

## 2. What goes to the store

The app of `phone-app.md` as built, version 1.0, with these additions and nothing else:

1. **Native parts the owner asked for** (2026-12-14: "For the not just being a web wrapper we should gussy up the interface a
   bit. Add a settings menu with a re-pair option, email support, view profile and separately friendly names for models and
   thinking levels"): section 5.
2. **What Apple's rules need in the app:** a link to the privacy page inside it, words for someone who has no Mac yet, the
   privacy manifest, the encryption answer and truer sentences for the camera and the microphone: sections 7, 8 and 12.
3. **On the Mac:** what section 5 needs of the front door and of `auster`, which reach households in v0.2.0, before
   the app is submitted; and, after Apple approves, the trust page's link to the store (`phone-app.md`, section 8,
   change 1), in the release after that (section 13).
4. **On auster.build:** a privacy page, and the store's link on Phones and iPads. Help and the site's launch are on v0.2.0's
   list already (`SPEC.md`, items 5 and 7).

It stays free, with no purchase, no account of the project's, no advertising and no code but Apple's own frameworks.

## 3. What Apple asks, in short

| Rule (Apple's App Review Guidelines) | What it says | Where answered |
|---|---|---|
| 2.1(a) | Final versions, tested on a device; "include demo account info (and turn on your back-end service!) if your app includes a login"; a built-in demo mode in place of an account only "with prior approval by Apple" | Section 4 |
| "Before You Submit" | "provide either an active demo account or fully-featured demo mode, plus any other hardware or resources that might be needed to review your app (such as login credentials or a sample QR code)" | Section 4 |
| 2.2 | "Demos, betas, and trial versions of your app don't belong on the App Store" | Section 6 |
| 2.3.1(a) | New features described "with specificity" in the notes; nothing hidden | Sections 4 and 14 (a release build holds no test way) |
| 2.3.3, 2.3.7 | Screenshots "show the app in use, and not merely the title art, login page, or splash screen"; a unique name of at most 30 characters; no unverifiable claims | Section 11 |
| 2.3.6 | "Answer the age rating questions in App Store Connect honestly so that your app aligns properly with parental controls" | Section 8 |
| 2.5.5 | "Apps must be fully functional on IPv6-only networks" | Section 6 |
| 4.2 | "Your app should include features, content, and UI that elevate it beyond a repackaged website" | Section 5; the notes and the screenshots make the case (sections 4 and 11) |
| 4.2.3(i) | "Your app should work on its own without requiring installation of another app to function" | Section 6 |
| 4.7 (4.7.1 to 4.7.5), 1.2 | Rules for "chatbots" and other software "not embedded in the binary", and for apps where users create and share content, "AI content creation apps" among them | Section 6 |
| 5.1.1(i) | A privacy policy linked in App Store Connect "and within the app in an easily accessible manner", saying what is collected, how long it is kept and how to have it deleted | Section 7 |
| 5.1.1(ii), (iii) | Purpose strings that "clearly and completely describe your use of the data"; only the access the app needs | Section 12 |
| 5.1.2(i) | Personal data shared with third parties, "including with third-party AI", only after clear disclosure and explicit permission | Section 7: nothing is shared |
| 1.3, 5.1.4 | The Kids Category's rules; and an app outside it "cannot include any terms in app name, subtitle, icon, screenshots or description that imply the main audience for the app is children" | Section 8: the Kids Category is not chosen |
| 1.5 | The app and its Support URL "include an easy way to contact you" | Sections 5 and 7 |
| 5.6.2 | "Your representation of yourself, your business, and your offerings on the App Store or alternative distribution must be accurate" | Sections 10 and 11: the developer shown is the owner's LLC, and its contact details are real |

## 4. Apple's reviewer has no Mac running Auster

The reviewer must be able to use the app, and without a Mac running Auster the app shows its camera and nothing more.

**What comparable apps did, as far as it can be cited:**
- Home Assistant, Jellyfin Mobile and Nextcloud are in the store, each rated 4+, each needing the person's own server (the
  store's public record of each, read 2026-12-14; Jellyfin's page: "To use the app, you must have a Jellyfin server set up
  and running"). **How each passed review is not published anywhere that was found:** not in their repositories
  (`home-assistant/iOS` at `57f81f1`: its `fastlane/` folder holds no review notes or demo account, and the "demo servers" in
  its onboarding are for debug builds only), nor in their documentation or issue lists as searched.
- A developer of another Home Assistant client reported that Apple would not approve it "because the reviewers need to be
  able to login to an existing server", and was advised to set up a server with Home Assistant's demo integration (Home
  Assistant's community forum, thread 1004385, April 2026). A user reported Jellyfin's app working with the project's public
  demo server (Jellyfin's forum). So those projects have servers a reviewer can reach over the internet. Auster cannot: the
  app takes only a home network's address and a `.local` name (`phone/Auster/Code.swift`, `isHome`).
- An app that talks only to a Pi-hole on the person's own network was rejected under 2.1, asked to "provide access
  information". Apple's reply on its forum named only the ways to answer: reply in App Store Connect, ask for a call, or
  appeal. No outcome is recorded (Apple's developer forums, thread 815919, February 2026).

**What Apple's own pages offer:**
- "If features require an environment that is hard to replicate or require specific hardware, be prepared to provide a demo
  video or the hardware" (App Review's page).
- "Apps with required hardware must provide a video (not a screen recording) that shows your app running on a physical Apple
  device as it pairs and interacts with the hardware" ("Provide information for a complete review").
- A demonstration mode in place of a demo account, for an app that "handles sensitive user information, or operates in a
  highly regulated industry", showing "your app's full features and functionality using demonstration data" (the same page);
  the guideline adds "with prior approval by Apple".
- A 30-minute appointment with App Review before submitting, on Tuesdays and Thursdays, "informational": it "cannot preapprove
  apps or specific features" ("Request a one-on-one App Review appointment").

**The three ways, compared:**

| Way | What it takes | Against it |
|---|---|---|
| **A video and notes** | A film, by a second camera, of an iPhone pairing with a Mac and chatting; notes saying what Auster is, that the Mac is the hardware, and the line that installs Auster on any Apple Silicon Mac with 32 GB | The reviewer may still ask to use it (thread 815919) |
| **A demonstration in the app** | A page inside the app with a made-up conversation, reached from Settings, marked as a demonstration; Apple's approval first | It cannot show the pairing, which is most of what the app adds; a page of the app's own to write, keep and test (2 to 3 days); it shows the household something that is not their Mac |
| **A demo server of the project's** | A Mac of the project's on the internet, a model running on it, and an app that accepts an address outside the home | The app's first promise is that it reaches the household's Mac and nothing else (`phone-app.md`, section 6). A build that takes an internet address breaks it, and whatever a reviewer or anyone else typed would go to a server the project runs. Not proposed |

**Decided (AS2, the owner, 2026-12-17):** the video and notes, with the owner asking App Review at an appointment beforehand whether
they suffice for an app whose server is the household's own Mac. The demonstration is built only if Apple says it is needed,
at the appointment or in a rejection; the plan is then amended and that part checked before it is built.

**The notes for review** (at most 4,000 bytes) say:
- what Auster is and who it is for; that the app needs Auster running on a Mac on the same home network, which is hardware
  Apple's reviewer may not have, so a video is provided; how to install Auster on an Apple Silicon Mac with 32 GB of memory
  by the one line on auster.build, should the reviewer want to;
- **that there is no account to give:** the app has no sign-in, so App Store Connect's sign-in information is left empty and
  the notes say why;
- **the native functions, by name, which is the answer to 4.2:** pairing by two codes read with the camera; the Mac's key
  taken from the code and held to, with nothing installed in Settings; the screens that say why the Mac can't be reached;
  the rule that keeps the page to the Mac; exports through the share sheet; Scan a code on the icon; and Settings, with
  Profile, Scan a new code and Email support;
- the devices and iOS versions tested; that the app uses no external service, no account and no third-party AI, and sends
  nothing to the developer; that the model runs on the household's own Mac and is chosen and installed by the household,
  which is why the age rating's content questions are answered as they are (section 8);
- **what each permission is for:** the camera reads the Mac's codes and takes a photo or video a person adds to a chat; the
  microphone is for the sound of such a video; the local network is how the app reaches the Mac.

Their words are written when the app is final. What is recorded of them in this plan's header, which is public, holds no
address, no code and no name.

**As entered in App Store Connect on 2026-12-20,** with "Sign-in required" unticked, both read back after a reload (owner: "draft
the review notes", then "Enter them"). Drafted by the most capable model from the list above, each claim checked against the
app's source, `phone/Info.plist`, the project file and the guide's pages, and the main ones checked again. 3,652 bytes, then
3,678. Three parts were written ahead of what they describe, and each became true the same day: the video's paragraph, once
the film was attached (below); the age rating's sentence, 9+ (section 8); and "Tested on", whose iPhone became the filmed one's
iOS 27.3 after the film, while its iPad is still the run of 2026-12-12. The guide's install page now leads with the signed download, so the notes give both
ways, not the one line alone; and they say the model is installed by the household, not chosen, since Auster chooses it.

```text
WHAT THE APP IS
Auster AI is the iPhone and iPad client for Auster, a free, open-source server that a household installs on its own Mac to run an AI model at home. The app pairs with that Mac and is then the household's chat with it. It is for families who want an AI assistant whose conversations do not leave the house.

WHY A VIDEO IS ATTACHED
The app needs Auster running on a Mac on the same local network. That Mac is the hardware this app requires, and you may not have one, so the attached video, filmed by a second camera, shows the app on a real iPhone pairing with a Mac and then chatting. Without such a Mac the app shows its camera, waiting for a code, and About Auster (support, Help, Privacy).

NO ACCOUNT OR SIGN-IN
The app has no account, sign-in or password, so the sign-in fields are left empty on purpose. A device is paired by scanning codes shown on the Mac's screen.

TO TEST IT YOURSELF (OPTIONAL)
You need a Mac with Apple Silicon, 32 GB of memory or more and macOS 27 or later, on the same Wi-Fi as the test device, with any VPN off.
1. Follow https://auster.build/install/ : download Auster and drag it to Applications, or paste the one line shown there into Terminal. It asks three questions, then downloads a model (15.2 GB or 44.4 GB); the time taken is nearly all download.
2. The install ends by showing a code. Later, type "auster pair" in Terminal on the Mac.
3. Open the app, allow Camera and Local Network, and point it at the code. A second code replaces the first; keep pointing. The chat opens.
The app accepts only private home-network addresses and .local names, so it cannot reach a server over the internet.

NATIVE FUNCTIONS (GUIDELINE 4.2)
The chat is the Mac's own page in a web view. The app adds:
- Pairing by two QR codes read with the camera.
- The Mac's key: the code carries the fingerprint of the Mac's key, and the app accepts an encrypted connection to that key alone. No profile or certificate is installed in Settings.
- A content rule that blocks every address but the paired Mac's. A link in an answer opens in the device's browser, not in the app.
- Its own screens saying why the Mac can't be reached and what to do: "Can't reach your Mac", starting, busy, blocked by Screen Time, no longer paired, a different Mac, no camera access.
- Export of a conversation through the share sheet.
- "Scan a code" as a quick action on the Home Screen icon.
- Settings: Profile (the account, device and Mac names), Scan a new code, Email support, Help, Privacy.

PRIVACY
The app uses no external service, no account, no third-party AI, no analytics and no advertising, and sends nothing to the developer. What a person types or attaches goes only to their own Mac, encrypted, on the local network. Help and Privacy open auster.build pages in the device's browser. Email support opens the person's own mail app with a message to support@auster.build; the app sends nothing itself.

THE MODEL AND THE AGE RATING
The app contains no model and no content. The model runs on the household's Mac and is installed there by the household. Because a model can answer questions on health or use crude language, the age rating questions declare such content (9+) rather than claim it is absent.

PERMISSIONS
- Camera: reads the codes on the Mac's screen (no picture is kept), and takes a photo or video a person adds to a chat.
- Microphone: the sound of such a video only.
- Local Network: how the app reaches the Mac.

TESTED ON
Minimum iOS 26. Run on a real iPhone (iOS 27.3, as in the attached video) and a real iPad (iPadOS 26.7), and by automated tests on iPhone and iPad in Apple's simulator (iOS 27.2).

Contact: support@auster.build
```

**The video** is filmed in the short session of section 13 with a made-up question, and with these, since the code on the
Mac's screen and the screens after it show what a household would not publish:
- **A made-up account and a made-up device label,** made for the film (`auster pair <account> <label>`), never the
  household's own; Profile, if filmed, then shows only those.
- **The code filmed is spent before the film leaves the Mac.** A pairing code works once and lives 300 seconds
  (`AU_CODE_LIFE`, `common/auster:215`; `door/routes.go`, `takeCode`). The film shows it being used, so it is spent; a film
  whose code was never used is not sent.
- **The filmed device is revoked afterwards** (`auster device revoke`) unless it is kept on purpose, and the made-up account
  removed.
- **The Mac's `.local` name and its address on the home network are in the first code, so the film discloses them** to
  whoever sees it. They lead nowhere from outside the home; the owner sends the film knowing it.
- **Where the film is kept for Apple is the owner's (AS14):** as an attachment in App Store Connect if it takes one of that
  size, or behind a private link. **Settled 2026-12-20:** an attachment, which App Store Connect took (below).

**As filmed on 2026-12-20** (step 7; owner: "Send it as is"). The owner's iPhone, with the build of version 1.0 put on it by
`phone/install`, was filmed by the iPad's camera, pairing for a made-up account and label at the development Mac. Two clips
were joined on the development Mac into one film of 33 seconds, 1920 by 1080, H.264, 29.4 MB: the camera's question, the
scan at the Mac's screen, Pairing, the chat with a short question and its answer, and Settings' Profile, showing the made-up
names and the Mac's. Cut out: the Home Screen, whose wallpaper is a photo of a person; a photo added to the chat and refused,
with the photo library it opened, since this Mac's larger model reads no pictures; and all the sound. Left in, on the owner's
word: the Mac's screen behind the code for about four seconds, with its desktop picture and part of Terminal and of App Store
Connect. Attached under App Review Information as `review-film.mp4`, read back after a reload, and listed by App Store
Connect as complete. Kept, since each update needs it attached again (section 13), as `private/app-store/review-film.mp4`, never
tracked. Found on the way: the iPhone
still held a pairing from an earlier test, since installing over an app keeps its data, so the app was deleted and put on
again for the film, as new as a reviewer's. The device was revoked and the made-up account removed afterwards, by the owner at the Mac.

## 5. More than a web page: the native parts

Apple's 4.2 asks for more than "a repackaged website". The app already has, of its own: the pairing by two codes, the Mac's
key accepted from the code with nothing installed in Settings, the screens that say why the Mac can't be reached, the rule that
keeps the page to the Mac, exports through the share sheet, and Scan a code on the icon. The owner added the rest on 2026-12-14
(AS1). Each is kept to its smallest form.

### Where each part shows

| Screen (`phone/Auster/App.swift`) | What is added | Not there |
|---|---|---|
| The chat, when the Mac's page shows | **The bar** (AS9, by its measure): "Auster", since no model is named (AS20), and a Settings button | |
| The pairing page, and the first code's page | Nothing | The bar: the page is the Mac's question, and nothing sits over it |
| Can't reach, Starting, Busy, Blocked, Refused, Another key, No camera (the covers) | A **Settings** button at the top, trailing; on No camera with no Mac kept, **About Auster** | The bar, since no page shows |
| Opening, the moment before the page or a cover | Nothing | |
| The scan, with a Mac kept | The same Settings button | |
| The scan, with no Mac kept | An **About Auster** button in the scan's panel, a text button, opening the same sheet | |

So Email support and Help are one tap away on the very screens where something has gone wrong, which the first draft left
reachable only from a working chat. The notice the app shows over the chat (`App.swift:59-63`, a capsule at the top) is laid
out under the bar, never over it; the Look pictures hold that (section 14). **What comes while the sheet is open waits under it:** a code the
camera sees is passed over, and the page's alert or export shows once the sheet is closed.

### The sheet

One sheet, the system's own: a `Form` in a navigation stack, titled Settings, with **Done** at the top. It does not load the
page again and loses nothing typed. Its sections, in order:

1. **Profile** (only with a Mac kept): the account's name, this device's name and kind, the Mac's name. Not a row to tap:
   the values are there when the sheet opens.
2. **Scan a new code** (only with a Mac kept), the app's existing words for it (`App.swift:92`), with a line under it: "For
   a new code, ask whoever runs the Mac to run `auster pair`."
3. **Email support,** with a line under it: "Opens your mail app."
4. **Help** and **Privacy,** each opening auster.build's page in the device's browser.
5. At the foot: what Auster is in two sentences, and the app's version. With no Mac kept, the words for someone who has no
   Mac yet come first: "Auster runs on a Mac in your home. Set it up at auster.build."

**Taps, counted from the chat** (the count is the criterion, section 16):

| To | Taps | Which |
|---|---|---|
| See Profile | 1 | Settings |
| Scan a new code | 2 | Settings, Scan a new code |
| Write to support | 2, then Send in the mail app | Settings, Email support |
| Help, or Privacy | 2 each | Settings, then the row |
| Leave | 1 | Done; a swipe down does the same |

From a cover screen the counts are the same, the first tap being that screen's Settings button. The nine actions of
`phone-app.md`, section 4, from the Camera to the chat, are unchanged: nothing here is in that path.

**Words the Mac supplies are shown as they are.** The account's, the device's and the Mac's names go to the screen with
`Text(verbatim:)`. The app's helper for its own words makes Markdown (`App.swift:104`, `marked`), which would turn a label
such as `[x](https://…)` into a link; it is not used for anything the Mac sends. A name is one line, cut with an ellipsis
where it does not fit.

**Accessibility of the new parts:**
- The Settings button is an icon with the label "Settings"; About Auster is text. Each is at least 44 points.
- The bar is one VoiceOver element for its title and one for the button.
- At the largest text sizes a cut name keeps its full value in the accessibility label, and the bar's items answer the
  large content viewer (a long press shows them large).
- On an iPad with a keyboard: ⌘, opens Settings and Esc closes it; focus goes to the bar first, then the page.
- Light, dark and the largest text are looked at for the bar, the sheet and About (section 14).

### Scan a new code

It opens the scan, with Back to the chat, as Scan a code on the icon does today. What becomes of the old credential and of
what the page has stored, as the front door and the app have it at `ae3dade` (`docs/api.md`, section 4; `door/routes.go`;
`door/pages.go:130-133`; `phone/Auster/Model.swift`, `pair`) and as this plan changes it:

| The new code is | On the Mac | On the device, today | Changed here | The person sees |
|---|---|---|---|---|
| The same Mac, the same account | Nothing is made: the answer is `{"paired": true, "already": true}`, and the code is spent | The same credential stays | Nothing | The chat |
| The same Mac, another account | The pairing page asks; on its yes the old device is forgotten (`"replace": true`) and a new one made | The new cookie replaces the old. **The page's stored conversations stay:** the pairing page clears nothing, so the previous account's conversations would show under the new account's name | AS15: on its yes the pairing page clears what the page has stored, and its question says so | The pairing page's question, then the chat |
| The same Mac, another account, **the device revoked there first** (found by the trial build, 2026-12-17) | The revoked device's record is gone, so its cookie says nothing: the Mac paired it with no question | The same: the previous account's conversations would show under the new account's name, and nobody was asked | The pairing page keeps the account's id beside the conversations and sends it with the next code (`"was"`, `docs/api.md`, section 4); the Mac then asks as in the row above. Revoked and paired again for the **same** account: no question, and everything stays | The pairing page's question, then the chat |
| Another Mac, or Auster installed again | Nothing: the old Mac is not told, and **keeps the device's record, with a credential that still works, until `auster device revoke` there** | Only the new host's cookie is deleted (`forgetCredential(mac.host)`): **the old Mac's cookie stays in the store,** and so do its conversations | **Every `__Host-auster` cookie is deleted** when the new code's fingerprint differs from the kept Mac's. AS15: the store's other data is cleared too, and the question says so | The question of `phone-app.md`, section 5, then the chat |

**A pairing with another Mac that is left half done** leaves the device paired with neither: the old pairing and its conversations went at
Go on, as the question says. The app still belongs to the old Mac, which answers with Pair again.

The cookie change is not a choice: a credential for a Mac the app no longer talks to has no reason to stay on the device.
What is left after it, in the third case, is the old Mac's record of the device, which that Mac's owner removes with
`auster device revoke`. **The front door has no way for a device to remove itself;** adding one would be a change to the API
(AS10).

**What becomes of the stored conversations: they are cleared (AS15, the owner, 2026-12-17).** Until history is kept on the Mac, conversations live in
the web view's store on the device, under the page's address. **Where the engine's page keeps them** (`history.md`,
section 3, "The store"): one IndexedDB database named `LlamaUi`, through the Dexie library, with three tables
(`conversations`, `messages`, `groups`); a marker in localStorage, `LlamaUi.migration-state`; and, from before the page
renamed it, a database named `LlamacppWebui`. The two ways:
- **Clear them, and say so in the question the person already answers** (taken).
  - *After another Mac's code,* the app's question gains "Conversations kept on this iPhone from the other Mac will be
    removed." On Go on the app first takes the chat's web view off the old Mac's page, then clears its store, which holds
    one Mac's data and nothing else, with `removeData(ofTypes:)` for every kind of website data; that removes the cookies
    too. Only then does the new pairing load.
  - *After a replace on the same Mac,* the pairing page's question gains the same in its own words. v0.2.0 cleared
    **after the replace had answered 200 and before `location.replace('/')`,** never before it posted: a question left
    open past the code's 300 seconds ends in "used" or "isn't known", and cleared first, the conversations would be gone
    and the pairing unchanged. **Since `history.md`, section 10a, F1, the page asks the Mac first** (`"check": true`,
    which spends nothing and finds that case before anything is removed), then clears, looks again, and posts the
    replace only once nothing is left, so a clearing that stops pairs nothing. It clears by what is there, not by name:
    every database `indexedDB.databases()` lists is deleted, the history script's notes last, and then `localStorage`
    and `sessionStorage` are cleared, so that a rename of the engine's database (it has happened once) is still covered.
    This part also covers a browser, where the same thing happens today.
  - Cost: a person who scans a code for another account loses the old conversations on that device, having been told.
  - **Once history is kept on the Mac this is weighed again by the history plan:** its watcher in the page patches
    `deleteDatabase` (`history.md`, HM1, in its second-pass re-check), so a clearing on the device would then mean something else.
- **Keep them, and say so** on the privacy page and in the question: one person's words then show under another's name on a
  shared device. Not taken.

### Email support

It opens the person's own mail app with a message to `support@auster.build` (`site.md`, SD6), subject "Auster on iPhone" or
"iPad", and three lines at its foot that the person can see and delete: the app's version, the device's kind and its iOS
version. Nothing of the Mac, the account, the device's name or any conversation is put in. The app sends nothing itself: the
person presses Send in their mail app, or doesn't. Where the system reports that nothing opened the address (`open`'s
completion, so that no `LSApplicationQueriesSchemes` entry is needed), the sheet shows the address with a Copy button.

### Profile

What the Mac tells this device about itself today, by `GET /auster/v1/whoami` (`door/routes.go:229-233`): the account's
name, and this device's name and kind. The profile shows those, and the Mac's name, which the app keeps. The answer names only
the account and device of the credential that asked, so it cannot show another person's. It is asked through the page, as the
app asks `whoami` already (`Chat.swift`, `ask`), each time the sheet opens.

- **Nothing of it is remembered.** The names live in the model for as long as the sheet shows them, and are dropped when a
  new code is scanned, so a profile of the previous pairing is never shown after another.
- **When the Mac isn't answering:** the Mac's name, and "The Mac isn't answering, so your name can't be shown just now." On the covers where
  the Mac does answer and something else is wrong (Starting, Busy, Refused, Another key): "Your name can't be shown just now."
- **When the Mac refuses the device** (`whoami` answers 401) while the sheet is open: the sheet closes and the app shows its
  screen for a refused device, as it does today without a sheet.
- **Not shown, since the front door does not tell a device:** the person's other devices, and when each was last used
  (section 18).

### Friendly names

> **Since this was written (2026-12-17):** the page and the front door's answers call the model `Assistant`, for everyone (owner,
> 2026-12-15: "Remove recipe name or change to a friendly name", "users don't care"; `docs/api.md`, section 6; `SPEC.md`, item 2b). That is the
> friendly name AS1 asked for, and a publisher's "Magistral Small 2509" in a bar over it would bring back what was taken out. So **AS20,
> decided 2026-12-17: all of this section is left out of 1.0:** no path, no reader of the descriptor, no name file, no command, no label in the bar,
> and with them section 14's rows "The model's name" and "An older Mac" and the Mac's suite's first four bullets. What follows is
> kept for the day a household can choose between models.

Today the engine's page shows the model by the recipe's public id, which the front door puts in place of the engine's own
name for it (`docs/api.md`, section 6; `door/engine.go:307`, `byRecipe`). The owner wants names a person can read.

**What is built, the Mac's half:**

1. **A label for the model, keyed on the model's id** (`m…`, minted, the registry's). Not on the build's id: a build is an
   engine with a model, so an update that changes only the engine makes a new build, and a household's rename would be lost
   with it. The registry has no field for such a name: a build's `macLabel` is where it was measured, and a recipe's `label`
   is its public id (`common/registry-lib.js`).
2. **One new path, `GET /auster/v1/model`,** for a paired device: `{"model": {"label": "<name>"}}`. It carries no id of the
   build or the model, since the front door hides the build from a client; nothing of any account or device; and it refuses
   any method but GET. It is an addition within version 1 (`docs/api.md`, section 7).
3. **How the front door knows which model is served.** It is started with `--recipe` alone and is not restarted when the
   build changes (`door/main.go:95`). On each request for the path it reads `builds/<recipe>/serving`, the descriptor the
   update writes at a switch, whose model line is the registry's own (`common/auster`, `au_desc_read`): the model's id and
   its publisher's repository (fields 1 and 2 of the model line). The update writes the file whole and moves it into place
   (`mv -f`, `common/auster:1718`), so a reader never sees half of one. **The front door's reader is new,** since its
   store today holds only `door/` (`door/main.go:111`), and it is as strict as `au_desc_read`: a regular file, not a
   link, of at most 8,192 bytes, whose first line is `auster-descriptor 1`, with the model line's first two fields matched
   by `au_desc_read`'s patterns. Any other shape gives an empty label, and so does a name that fails the label's pattern.
4. **The label it answers:** the one in `door/names/<model id>` when that file holds a good label; else the default. **No
   name is written at install or at update:** nothing on a household's Mac reads `recipes/` (only the programs of
   `AU_PROGRAMS` are copied there, `common/driver.sh:286-290`), and a name written once would have to be kept right ever
   after. A rename writes the file; removing it brings the default back; a changed default never overwrites a rename, since
   a file that is there always wins.
5. **The default's source (AS11, the owner's; recommended: computed, the smallest).** Three were weighed:

   | Source | What it takes | Against it |
   |---|---|---|
   | **Computed when asked, from the descriptor's model line** (recommended): the publisher's repository name after its `/`, less a trailing `-GGUF`, hyphens shown as spaces, so "Magistral Small 2509" | A few lines in the front door; no file, no registry change, nothing stored. For display only: nothing is keyed on it | The name is the publisher's, not chosen; a name that fails the label's pattern shows as empty |
   | A new kind of line in `registry.tsv`, a name per model | The owner's own words for each model | A released Auster passes over a kind it does not know (`registry-lib.js:231`), which is safe, but the line reaches the front door only if the update also copies it somewhere the door reads; `tools/check-registry` and `tools/release-gate` must learn the kind; a registry change for a display word |
   | A file among `AU_PROGRAMS` | The owner's own words | It joins `jobs/previous/`, `au_programs_differ` and the rollback's tests, for a display word |

6. **The command, `auster model rename <new name>`, if AS19 keeps it in 1.0** (recommended: it waits, and items 4's file,
   this command and item 7 wait with it; the default of item 5 then is the name). At the Mac it renames the model now
   serving, takes no id from the person, since a minted id is nothing a person should type, and writes
   `door/names/<model id>` as `auster device rename` writes a device's (`common/auster`, `au_cmd_device_rename`).
   **Removing a name is said outright:** `auster model rename --default` removes the file and says which name shows again.
   A bare `auster model rename` changes nothing and prints how it is used, as no other command of Auster's deletes by
   being given nothing. The name must match the label's
   pattern (`AU_RE_LABEL`, and `reLabel` at `door/records.go:32`: 40 characters, letters, digits, spaces and `,:'.-`; no
   parentheses or slashes), and the front door answers an empty label for a file that fails it. The command joins `au_usage`,
   so Daily use on auster.build lists it, in the release that carries it.
7. **Other readers of `door/names/*`,** each read at `ae3dade`: the newer-format check takes every file there
   (`common/auster:582`) and needs no change; the accounts' and devices' readers look files up by an account's or a device's
   id (`:2124`, `:2160`, `:2575`) and never list the folder; an account's label is checked for uniqueness against accounts
   alone (`au_account_find`, near `:2253`). A model's id begins `m`, an account's `a`, a device's `d`, so the names cannot
   meet. `auster report`'s use of the folder was not read: checked at build (section 19).
8. **Two names on one screen.** The engine's page still shows the recipe's public id where a person picks a model, and the
   bar shows the label. For 1.0 that is accepted: the `model` a client sends is a key (`docs/api.md`, section 6), and the
   front door does not rewrite the page's words. If the look of AS9 finds the two names side by side confusing, the name
   moves from the bar into Settings' top section, and the page's own stays the only one over the chat.

**Thinking levels are left out of 1.0.** Nothing on the Mac knows a build's levels: both builds answer without thinking, and
nothing else is measured (`docs/concepts/answer-quality.md`, section 2). So the path's answer carries no level and the bar
shows none. When levels are measured and built, their words are "Quick" and "Thorough", as that document has them, and the
answer gains a field, which is an addition within version 1. The owner's sentence asks for names for thinking levels; this
is the part of it that waits, and why (AS16).

**The app's half:** when the chat shows, and each time the app comes to the front, the app asks the path through the page
and shows the label in the bar. **Any answer other than 200 with a body that parses and a non-empty label means "no name":**
the bar then shows "Auster". In particular a front door from before this path answers 401 `not_paired` for any path it does
not pass, in the very words it uses for a revoked device (`docs/api.md:172`). So the app judges revocation by `whoami`
alone, as today, and never by this path.

**This part changes the Mac, not only the app:** the front door (the pairing page alone, since AS20 leaves the path out),
`docs/api.md`, `common/auster` (the command, `au_usage`) and the Mac's tests. The registry does not change. It reaches
households only in a release of Auster, which therefore comes before the app is submitted (section 13).

## 6. The other rules

- **2.2, and the two versions.** The app goes in as a finished 1.0 (`phone-app.md`, section 9): its own number, with no
  "alpha", "beta", "demo" or "test" in its name, screens or listing. Auster on the Mac numbers itself apart; its home page
  said "an alpha" until 2026-12-19, and says it nowhere now (AS12, T149). The listing's Marketing URL is `auster.works`
  (owner, 2026-12-19: "make marketing auster.works"), whose two pages said none of those words when read that day; its other
  links lead to Help and Privacy; the notes say that the app is finished and that the Mac's software has its own numbers.
- **4.2.3(i).** Auster needs software on a Mac, not another app on the device, as the three comparable apps do.
- **4.7 and 1.2.** The app offers no chatbot, mini app or content of its own or of other people: it shows the page of the
  household's own Mac, whose model the household installed, and nothing passes between one household and another. The notes
  say so. **If Apple applies 4.7 all the same,** what it asks is more than the first draft listed: 4.7.1's privacy rules and
  a way to filter and to report; 4.7.4, "an index of software and metadata available in your app", with universal links to
  each; and 4.7.5, "a way for users to identify software that exceeds the app's age rating, and use an age restriction
  mechanism based on verified or declared age". And 1.2 names "AI content creation apps" among those that must have "A
  method for filtering objectionable material from being posted to the app", "A mechanism to report offensive content and
  timely responses to concerns" and a way to block abusive users. Auster has one model per Mac, installed by the household,
  and nobody posts to anybody: the support address is the way to report. Anything beyond that is not built on a guess: the
  plan stops there and is amended.
- **2.5.5.** The app reaches the Mac by its `.local` name, and the first code carries an IPv4 address of the home network.
  Apple's test network cannot reach a home's Mac in any case. Nothing is changed for it; it is a risk if a reviewer installs
  Auster on a network without IPv4.
- **What Apple says of AI in ratings** is in section 8: the age rating is where it asks a developer to weigh "AI assistants
  and chatbot functionality".

## 7. Privacy

**What is true, read in the code at `ae3dade`:**
- The app has no network code of its own (`phone/Auster/`: SwiftUI, UIKit, WebKit, AVFoundation, CryptoKit, Security,
  Foundation, Observation; `Network` in test builds only). Everything goes through two web views.
- The chat's view is kept to one address, the paired Mac's, by a content rule added before the first load (`Chat.swift`,
  `rule`), and accepts that Mac's key alone (`Code.swift`, `answer`). The first code's view opens one page, on the home
  network, and stores nothing (`First.swift`).
- **What leaves the device:** what a person types and attaches goes to their own Mac, encrypted, on the home network. A link
  they tap opens in the device's browser; WebKit itself opens a connection to that link's host as it is tapped, before the app sends it on,
  and nothing is asked for over it (seen by the trial build; so in the app of 2026-12-10 too). A conversation they export goes where the share sheet sends it. An email to support
  goes by their own mail app. Nothing goes to the developer or to anyone else.
- **What stays on the device:** the Mac's name, port and key fingerprint in the app's settings (`UserDefaults`, key `mac`);
  the credential and the conversations in the web view's store, left out of the device's backup (PD4); an exported file until
  it is handed on. Deleting the app deletes all of it.
- The camera reads codes and keeps no picture (`Camera.swift`). A photo or video is taken only from the page's attachment menu.

**The store's privacy label: "Data Not Collected".** Apple's meaning, in full: "'Collect' refers to transmitting data off the
device in a way that allows you and/or your third-party partners to access it for a period longer than what is necessary to
service the transmitted request in real time." The app transmits nothing to the developer or to any partner. An email to
support is composed in the person's own mail app and sent by them, from their own account; the app transmits none of it, so
the label holds. Apple's criteria for data that need not be disclosed (collected only "in infrequent cases that are not part
of your app's primary functionality", optional, with the person's name on what is sent and their choice to send it) point
the same way and are not leaned on. **The developer does keep the mail a person sends,** as any correspondent does; the
privacy page states it, and that the mail is carried and kept by the services the developer uses to receive and answer it, as any email is, naming none of them (`site.md`, SD6, amended 2026-12-14).

**The privacy manifest,** `PrivacyInfo.xcprivacy` at the root of the app: no tracking, no tracking domains, no collected data
types, and one required-reason API, `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1` ("to read and write
information that is only accessible to the app itself"). The app reads no file's dates, no disk space and no boot time; a test
holds that to be so by Apple's own list of symbols (section 14). Since 2024-05-01 App Store Connect refuses an upload that
uses such an API without its reason.

**The privacy page, `/privacy/` on auster.build.** It is a page of the guide like the others (`site.md`), built from this
repo and uploaded by the owner from `release`, or a site-only correction on it (`site.md`, SD2). So its words can be
corrected without a release of Auster; the release before submission stays all the same, for the front door's path
(section 13). Its parts, when it is built:
- **`site/pages.tsv`:** one line of five fields, `/privacy/`, `Privacy`, `-` (no place in the header), `privacy.html`, and
  the seven ids below, placed after `/measured/` and before `/404.html`. The footer then lists it, as it lists every page.
  In the chain of "Next" links, which the build makes in `pages.tsv`'s order, Measured's leads to Privacy and Privacy is
  the last.
- **`site/pages/privacy.html`,** its body, each obligation's sentence in an element marked `data-obligation="<id>"`.
- **`site.md`:** a row for Privacy in section 4's table of pages, the count of pages in section 2 one higher, and the
  seven rows below in section 9's table. **These go in with the page, in one commit, not before:** T148 holds every row of
  section 9 against a built page and against `pages.tsv`, so a row without its page turns the suite red. Until then
  `site.md`, section 4, carries a note that the page is planned here.
- **The app's Privacy row and the store's Privacy Policy URL** lead to it.

**What the page must say.** Each line below is one obligation: its id, the sentence T148 will look for on exactly one line
of this plan, and the word the page's marked element must hold.

- `privacy-not-collected`: **The developer collects nothing from the app: no account, no analytics, no advertising and no tracking.** Word: "collects nothing".
- `privacy-own-mac`: **What a person types and attaches goes to the household's own Mac, over the home network, and nowhere else.** Word: "own Mac".
- `privacy-on-device`: **The credential and the conversations stay on the device, outside its backup; the Mac's name and key are in its backup too; deleting the app deletes them all.** Word: "deleting the app".
- `privacy-apple`: **Apple, as for any app from its store, knows of the download and gives the developer counts, and crash reports without names from people who agreed to share them.** Word: "Apple".
- `privacy-mail`: **An email to support is sent from the person's own mail app, and the developer keeps it to answer it; the services used to receive and answer it carry and keep it, as with any email.** Word: "keeps".
- `privacy-children`: **Nothing is collected from anyone, children included.** Word: "children".
- `privacy-remove`: **There is nothing held by the developer to delete; a device is removed from the Mac with auster device revoke.** Word: "device revoke".

Besides those the page says how to write to the developer, and names it. **Until the app is released in the store the
page calls it "the developer named on Auster's page in the App Store"** and gives the support address, since tracked files
do not hold the name before that day (section 11); the name itself joins the page in step 10's release, or a site-only
correction after it. Apple's reviewer reads the name in App Store Connect meanwhile. The page also links to What leaves the Mac for the Mac's side and
to Help for what happens to a message; and, as AS15 decided, that scanning a code for another Mac or
another account removes the conversations kept on the device.

**When it is written (AS17, decided (owner, 2026-12-14: "Yes, in v0.2.0")).** The store asks for the address at submission, and the app links to it.
`/privacy/` is written with v0.2.0's item 5 (`SPEC.md`), which it widens by one page. **Since 2026-12-17 it is written whole,** with what
this plan adds (the mail to support, the store, the clearing of AS15), because v0.2.0 is the release before the submission.

**Support.** Apple's rule for the Support URL: it "must lead to actual contact information (legal address, email address,
telephone number), as may be required by local law" (the Platform version information page). It is
`https://auster.build/help/`, which carries `support@auster.build` once SD6's addresses take mail (`SPEC.md`, item 5).

## 8. The age rating

Apple's questionnaire leads to 4+, 9+, 13+, 16+ or 18+ on iOS 26 and later, and to 4+, 9+, 12+ or 17+ on older systems.
Children under 13 use the app in the owner's household (PD2). **9+ is the highest rating that keeps them in;** 13+ (12+ on
an older system) puts the app behind a parent's exception.

**What Apple says of apps like this one.** Its news of 2025-07-24, on the new ratings: "you must consider how all app
features, including AI assistants and chatbot functionality, impact the frequency of sensitive content appearing within your
app to make sure it receives the appropriate rating". And guideline 2.3.6: "Answer the age rating questions in App Store
Connect honestly so that your app aligns properly with parental controls. If your app is mis-rated, customers might be
surprised by what they get, or it could trigger an inquiry from government regulators." So "the app contains no model" is an
argument to put to Apple, not a fact to answer by.

**The answers that do not turn on the model:**

| Question | Answer | Why |
|---|---|---|
| Parental controls, age assurance | No | The app has neither; accounts are made at the Mac |
| Unrestricted web access ("Users can navigate to any webpage within the app or freely browse the web") | No | The page is kept to the Mac by the content rule; a link in an answer opens in the device's browser, under the device's own restrictions, and never in either web view. A test holds that (section 14), since a "yes" here costs 16+ (17+ on a system before 26) by itself |
| User-generated content, social media, messaging and chat, shared location, advertising | No | Each is about people reaching one another, or paid promotion; no one reaches anyone through Auster |
| Gambling, contests, loot boxes, alcohol, weapons | None | The app carries no content of its own |
| Made for Kids | Not applicable | The Kids Category's rules cannot be left once chosen; the listing does not say the app is for children |
| Regulated medical device (a separate declaration in App Store Connect) | Not one | The app is not a medical device and makes no such claim |

**The answers that do turn on it, two ways (AS3; the owner took the second on 2026-12-17, unless App Review says otherwise):**

| | The content questions | Rating | For it | Against it |
|---|---|---|---|---|
| **4+, argued** | None for every content question | 4+ | The app carries no content; the model is on the household's Mac, chosen and installed there; nine of twelve clients for a person's own model server found by one search on 2026-12-14 are 4+ | Apple's sentence above. If Apple disagrees it is a rejection or a changed rating, and a mis-rating is the developer's to answer for |
| **9+, declared** | Health or wellness topics: yes. Profanity or crude humor, and mature or suggestive themes: infrequent. Medical or treatment information: none. The rest: none | 9+ | It answers Apple's sentence as written: a model asked about diet or told a rude joke can answer. Under-13s still get the app | A higher number on the store's page than the app's own contents earn |

**13+ follows only if medical or treatment information is declared** ("diagnoses or guidance around the management of
medical conditions"), and 16+ from unrestricted web access. Read on the store on 2026-12-14: ChatGPT declares such content
and is 12+ on the older scale; Claude is 17+.

**Decided:** ask at the App Review appointment first, with both tables in hand. If Apple gives no view, answer for 9+:
it is the honest reading of Apple's sentence and costs the household's children nothing. 4+ is taken only if App Review says
at the appointment that a client of a person's own server answers for its own contents.

**Entered 2026-12-20, without the appointment** (owner: "do the age rating, 9+"): the answers of the two tables above, the
9+ row's for the content questions, and every other question no or none; Made for Kids not chosen, no override, no age
suitability URL. App Store Connect calculated 9+, read back after a reload: 9+ in 172 countries or regions, 12+ in Brazil,
Vietnam and South Korea, none of which the app is offered in (section 10).

**If it ends above a child's limit:** with the new parental controls of iOS and iPadOS 27, a child asks, the request goes to a
parent's Messages, and the parent approves an exception for that app (Apple's support article 125399, published 2026-10-26).
On an older system no such way was read; a child's older iPad would then be without the app.

## 9. Encryption

The app's encryption is the system's: HTTPS in WebKit, and a SHA-256 of the Mac's key by CryptoKit. App Store Connect's help
("Export compliance documentation for encryption") lists an app whose encryption is limited to what the operating system
provides as needing no documentation there. So `ITSAppUsesNonExemptEncryption` is set to `NO` in `phone/Info.plist`, so that
App Store Connect does not ask at each upload. **Unverified:** that key's name and effect, and the sentence about a year-end
self-classification report to the U.S. government, were not read on Apple's documentation page ("Complying with Encryption
Export Regulations") on the day; both are read there before the key is set. Whether a report applies is the owner's LLC's to
settle with whoever advises it; nothing in this plan depends on it.

## 10. The EU's trader rule, and the countries

- Every developer declares in App Store Connect whether it is a trader under the EU's Digital Services Act, "even if you
  don't distribute apps in the EU". Apple does not decide it: "You must assess whether you're a trader", and "if you have a
  legal status associated with a business activity, that would suggest you may be a trader".
- **A trader's details are public** on the app's page in the 27 EU countries: for an organization, "the address associated
  with your D-U-N-S Number will automatically display", with a phone number and an email address. That Apple verifies the
  phone number and the email address each was not read: **unverified**.
- Since 2025-02-17 an app without a trader status is removed from the store in the EU (Apple's "Upcoming requirements").
- A developer that offers no app in the EU's stores is "not acting as a trader on the App Store".
- Countries are chosen before the first submission and can be changed "at any time", with effect within a day. A country
  taken away keeps the app updated for those who have it.

**The owner's (AS4):** the status itself, and the countries (both settled 2026-12-20, below). Decided 2026-12-17: the United States alone at first, which is where the
owner's LLC is and whose rules this plan has read for; the EU once the owner has settled the trader question and has an
address and a phone number that can be public; other countries as the owner chooses. China mainland is left out for now:
some apps need a filing number there (Apple's App information page), and services that generate content with AI may need
filings of their own, of which nothing was read.

**Settled 2026-12-20:** the owner declared the app a trader's in App Store Connect, whose dialog says Apple "will publish the
verified address and contact information associated with your developer account" in the EU, and asked to offer it there
("can we offer this in the EU as well?"). Its availability is the United States and the EU's 27 countries: 28 in all.

## 11. The store's page

| Field | Proposed | Apple's rule |
|---|---|---|
| Name | **Auster AI** (the record, 2026-12-17). Under the icon on the device the app is still "Auster" | 2 to 30 characters; one app per name. A search of the US store on 2026-12-14 found no app of that exact name (the nearest: "Auster Next", "AusterMessaging", "Austere"), but App Store Connect answered that "Auster" is already used, by a record the store does not show (AS5) |
| Subtitle | "Chat with the AI on your Mac" (28 characters); in the record since 2026-12-17 | At most 30; no claim that cannot be checked |
| Category | Productivity, with Utilities second; in the record since 2026-12-17 | The owner's choice |
| Price | Free, with nothing to buy | |
| Description | What it is; that it needs Auster on an Apple Silicon Mac at home, set up at auster.build; that questions and answers stay between the device and that Mac | At most 4,000 characters; required |
| Keywords | The owner's, at most 100 bytes | No other app's or company's name |
| Support URL | `https://auster.build/help/` | Required (section 7) |
| Privacy Policy URL | `https://auster.build/privacy/` | Required |
| Marketing URL | `https://auster.works/` (owner, 2026-12-19: "make marketing auster.works"). Read that day: its home page and About, neither saying "alpha", "beta", "demo" or "test", and one link out, to the repository on GitHub (section 6) | Taken to be optional: Apple's page marks other fields required and not this one, which is an inference |
| Copyright | The year and the owner's LLC | Required |
| Screenshots | iPhone and 13-inch iPad, taken by tool (section 12): the chat with an answer on screen; the scan or the pairing; Settings with Profile. Made-up labels throughout, never a real account's, device's or Mac's name | At least one for each; PNG or JPEG with no transparency; in the sizes Apple lists (section 14). Apple's page says two things of the iPhone: its top asks for the medium size, its table for the large one (read 2026-12-17), so `phone/store` takes both. **The scan's picture is black above its words,** since the simulator has no camera: for the listing it is replaced by one taken on a real device, or by the pairing's |
| Accessibility labels | None at 1.0 | Voluntary for now; each one claimed must hold for every common task |

The screenshots carry part of the 4.2 case: a reviewer who sees only a chat page sees a web page, so the scan and Settings
are among them.

**What the store shows as the developer** is the owner's LLC: a company can "set your developer name" when it adds its first
app. **The name becomes public when the app is released in the store,** not when the record is made; until that day tracked
files do not hold it. This is the one order: section 7's privacy page, live before submission, points to the store's page
for the name, and carries the name itself from step 10's release.
The words of the listing are the owner's to approve; the final ones are recorded in this plan's header once it is built.

**As entered in App Store Connect on 2026-12-19,** read back after a reload. A reader of the most capable model checked the
draft against the guide and the app first, and its seven corrections were folded: "chat", not "talk" (the app has no voice);
the two codes of pairing; the photo said of both models; the give-way sentence no longer promising a return by itself (the
engine stayed away after a game that day until other programs were quit); the model's download after the questions; four
people chatting, not using the Mac; and two lines added, the Mac on and logged in, and conversations kept on the device. The
app's own busy screen still says it comes back by itself, which the build already sent cannot change. The owner asked for
them to be entered ("can you drive the browser for this?"). The Support URL, Marketing URL, copyright (the year and the
owner's LLC) and manual release were entered the same way.

- **Promotional text:** Chat with the AI that runs on your own Mac at home. Your questions and its answers stay between this device and that Mac.
- **Keywords** (88 bytes): `local AI,private AI,chat,assistant,home server,self-hosted,LLM,household,writing,privacy`
- **Description:**

> Auster AI is the chat for Auster, a free, open-source AI server that runs on a Mac at home. Ask questions, get help with writing, and think things through on your iPhone or iPad, with the model running on your own Mac rather than in someone else's data center.
>
> What you need
> • A Mac with Apple Silicon, 32 GB of memory or more and macOS 27 or later, with Auster installed. auster.build says how: a download, three questions and a wait while the model arrives.
> • This iPhone or iPad on the same home network as that Mac.
>
> How it works
> • Each device pairs once. Whoever runs the Mac shows a code on its screen. Point this iPhone or iPad at it and keep pointing while a second code follows.
> • Up to four people can chat at once, each with an account of their own if the household wants that.
> • It can look at a photo on a Mac that runs the smaller of Auster's two models, as a Mac with 32 GB of memory does. On a Mac that runs the larger one it cannot.
> • It answers only at home, on the network Auster was installed on, unless someone at the Mac chooses otherwise.
>
> Private by design
> Your questions and its answers go between this device and your Mac, encrypted, and nowhere else. The developer
> collects nothing from the app: no account, no analytics, no advertising and no tracking.
>
> Good to know
> • Answers can be wrong. Check what matters.
> • It does not search the web; it answers from what its model learned.
> • The Mac has to be on and awake, with its account logged in.
> • Conversations are kept on this device, and are not on your other devices.
> • When a game or another program needs the Mac's memory, Auster steps aside, and the app says the Mac is busy. It comes back when enough memory is free again, which can mean closing other programs on the Mac.

**Proposed, for the owner (2026-12-22): one bullet of the description, once a release carries history.** Nothing in App
Store Connect was changed, and this plan decides nothing about it. `docs/plans/history.md` keeps a person's
conversations on the household's Mac and carries them between that person's devices, so the fourth bullet under "Good to
know" is then untrue for a device paired for a person, and still true for a shared one. Words that are true of both:

> • With an account of your own on the Mac, your conversations are kept on that Mac too, and follow you to your other devices. Whoever runs the Mac can read them there. On a shared device they stay on that device.

Three things are the owner's to weigh. The store shows one description to every household, and one whose Mac still runs
a version from before history has the old behaviour until it updates; so the words belong with, or after, the release
that carries history. Whether the description changes without a new build of the app is App Store Connect's rule at the
time, to be read there. And no other field says anything that history makes untrue: the promotional text, the keywords,
the paragraph "Private by design", the privacy label (Data Not Collected: the household's Mac is not the developer) and
the notes for App Review were each read against it. The app's own words stay true as well: its one sentence about
conversations is the question before a code for another Mac, which says that those kept on the device are removed.

**In App Store Connect on 2026-12-20,** read back after a reload: App Privacy's answer, Data Not Collected, published on the
owner's yes the day before; the Privacy Policy URL above; and two screenshots each for the iPhone with Dynamic Island (medium
display) and the 13-inch iPad, the chat and then Settings, from `phone/store pictures`. The scan's picture is not among them,
for the reason in section 11's table. The page's tabs were the medium iPhone, the iPhone Duo, the 13-inch iPad and the Apple
Watch, so the large iPhone's pictures were not uploaded; the page says it scales screenshots down to smaller sizes. On the owner's yes the same day ("Yes, do those"), build 1 was attached to version 1.0, the price set to
$0.00, the availability to the United States and the EU's 27 countries (section 10), and the boxes that offer the app on Apple
Silicon Macs and on Apple Vision Pro unticked: the app is built and tested for iPhone and iPad only.

**From April 2027** an app built with the iOS 27.1 SDK or later also needs screenshots of both displays of the iPhone Duo
(Apple's Screenshot specifications). Xcode on the development Mac is 27.3. A first submission before then needs none.

## 12. What changes in the code

**The app (`phone/`):**
1. The bar, the sheet, Profile, Scan a new code and Email support (section 5; no model's name, AS20), their state in `Model` so
   that `phone/test` can drive them (section 14); every `__Host-auster` cookie deleted when the Mac changes; and the
   store cleared with it (AS15).
2. `phone/Info.plist`: `ITSAppUsesNonExemptEncryption` false. The camera's sentence becomes "To read the codes on your Mac's
   screen, and to take a photo or video you add to a chat.", since the page's attachment menu uses the camera too. The
   microphone's sentence (`Info.plist:5`, "For the sound of a video you take.") becomes "For the sound of a video you take
   to add to a chat.", so that it says what the sound is used for.
3. `PrivacyInfo.xcprivacy`, in the app's target (section 7).
4. A second target for the tests that press buttons, with Apple's accessibility audit (section 14, AS8).
5. **`phone/store`,** a script beside `phone/install`: `pictures DIR MODEL` takes the store's screenshots in the simulator,
   on an iPhone and a 13-inch iPad of the sizes Apple accepts, the app paired with the engine's own page and a real model as
   `phone/test --page` does, with a fixed made-up question and made-up labels; `upload` archives the Release app signed by
   the LLC's team, checks it (the identifier, the version, no test way, the manifest, the plist's keys) and sends it to App
   Store Connect. **Each `upload` is the owner's yes,** as putting the app on a real device is: it sends a build under the
   LLC's name. Like `phone/install` (its lines 10 and 11), it makes its archive, its export folder and its options file in a
   folder of its own and deletes them on any exit, so nothing of the team is written into the repo. The iPad of
   `phone/test --look` is a 9th-generation one, whose pictures are not a size Apple takes.
6. `.gitignore` holds `*.p8` (section 13); it was there already.
7. **Test ways and fixtures** (section 14, "How each test is driven"): the test way that hands the model an answer. (Left out with AS20: the
   door fixtures of `tests/door-helpers.sh` and `phone/test`, which write `door/start` alone today, also write a
   `builds/<recipe>/serving` descriptor with a made-up model line.)

**The Mac:**
8. The pairing page's clearing and its sentence (AS15). Left out with AS20: the front door's new path and its reader of the
   descriptor (section 5, item 3), `docs/api.md`'s part, `auster model rename` and `au_usage`.
9. The trust page's link (`phone-app.md`, section 8, change 1), to the address App Store Connect gives the app once its
   record is made. It is merged only once the app is live in the store: until then the page is as it is today. **With it,
   the pairing page's words for a browser other than Safari** (`door/pair.js`) name the app first: get Auster AI from the
   App Store and scan the code with it. On the second Mac's day the iPhone's Camera opened the code in another browser, whose
   page spoke only of Safari (`docs/phase-4.md`; owner, 2026-12-19: "Accept all four").

**The site:**
10. `/privacy/` (section 7); Daily use lists the new command, if there is one, by the build, from `au_usage`; and, with item 9, the store's
   link on Phones and iPads and T147's list of addresses a page may link to, which gains the app's one address in the store.

## 13. Signing and upload, and whose step each is

- **Signing.** Xcode signs the archive with the LLC's team as `phone/install` does today, by `-allowProvisioningUpdates` and
  the account in Xcode's settings; `xcodebuild` then makes what it needs: "profiles, app IDs, and certificates" (its own
  help, Xcode 27.2). A distribution certificate is made that way or by the owner in Xcode. **Never the personal team:** an
  identifier once registered to it could not be used by the paid account (`phone-app.md`, section 9).
- **Upload.** Apple lists Xcode, `altool`, Transporter and the App Store Connect API. Proposed: `xcodebuild -exportArchive`
  with an options file that names App Store Connect as the destination, under the account Xcode is signed in to, so no key is
  made. That this uploads without a key is **unverified** until it is run.
- **If a key is needed (AS6):** a team key of App Store Connect's API with the Developer role, which may upload builds and
  cannot sign agreements. The Account Holder asks for API access and makes the key; it "can only be downloaded once", as a
  file named `AuthKey_<its id>.p8`. **The file is kept outside the repo,** in a folder of the owner's with mode 0600, or in
  the Keychain, and is given to `phone/store` by its path (`xcodebuild`'s `-authenticationKeyPath`, with the key's id and the
  issuer's id beside it). It is not put in `.env` in the repo's folder, for now, because every agent session that works here
  can read that file. `.gitignore` gains `*.p8`, so that a copy dropped in the repo by mistake cannot be committed. No
  command prints the key; **a key that was printed, pasted or committed is revoked in App Store Connect and made again.**
  Which role makes a distribution certificate by key was not readable on Apple's roles page: **unverified**.
- **The owner's steps, every one:** each sign-in; signing Apple's latest agreement when App Store Connect asks; the app's
  record, under the bundle identifier confirmed on 2026-12-17 (AS18); the trader status; the privacy answers and their "Publish";
  the age rating; the Content Rights declaration (the app shows no third party's content of its own); price and countries;
  the listing's words; the App Review contact (a name, a phone number and an email address App Review can reach, entered
  there and in no tracked file); the appointment with App Review; **each `phone/store upload`;** where the video is kept
  (AS14); pressing submit; answering App Review; releasing the approved app. Claude drafts the words and prepares the build
  and the pictures.
- **Version and build.** The version was 1.0 (`MARKETING_VERSION`) at the first submission, and is 1.0.1 for the first update
  (below); the build number rises with each upload (1 was 1.0's, 2 is 1.0.1's). `phone/test` reads both from the project. **The bundle's
  identifier becomes permanent at the first upload:** "You can't change this property after you upload a build" (Apple's App
  information page). It is `local.auster.mobile` (PD5), confirmed by the owner on 2026-12-17
  (AS18).
- **Apple's present floor** is Xcode 26 and the iOS 26 SDK for uploads, and iOS 13 as the oldest system an app may target.
  The app targets iOS 26 since 2026-12-19 (it targeted 17 before; owner, asked whether to test on the oldest iOS 17
  simulator or raise the minimum: "we dont need to go back that far"). The oldest system it has run on is the owner's iPad,
  on iOS 26.7.2 (`phone-app.md`, 2026-12-12), and section 13's step 7 runs the store's build there again.

**The order.**

**Since 2026-12-17 the two lists below run side by side:** the steps numbered 1, 2, 4 and 5 are done before v0.2.0, and step 3's release is
v0.2.0.

*Now, before v0.2.0, the owner's alone, and none of it code* (each can wait without harm; the first two shorten what follows):
- *Done 2026-12-17, as "Auster AI" (AS5).* The bundle identifier is confirmed (AS18); make the app's record: the name, the identifier, a SKU, English. It shows
  whether "Auster" is free and gives the address the trust page needs. Whether a record with no build keeps its name for
  good is **unverified** (AS5).
- Ask for an App Review appointment, with section 4's question and section 8's.
- *Done 2026-12-20.* The trader status assessed and declared (AS4); the countries, AS3, AS15 and AS20 are decided. AS17 is settled: `/privacy/` is written with v0.2.0's item 5.

*The build, the release and the submission* (steps 6 on need auster.build launched and Help live; `SPEC.md`, items 5 to 7):
1. *Done 2026-12-17.* This rework checked (one fitted pass, then the builder-simulation lens against the code as it then stands), and Apple's
   pages read again if four weeks have passed.
2. *Done 2026-12-17.* The bar looked at in the simulator over the engine's page, and AS9 decided by its measure. Then section 12 built, each
   test and mutant with it: the Mac's half first, since the app's tests need it.
3. *Done 2026-12-19.* **v0.2.0,** on the owner's word (`docs/release.md`): it carries the pairing page's change (AS15), and the guide's pages, `/privacy/` whole among them. The site's production upload is from
   `release` (`site.md`, SD2). No release with a front door is older than it, so no household's Mac lacks what the app
   expects; the development Mac's and the second Mac's are updated with it.
4. The whole of `phone/test` run once on the oldest iOS simulator Xcode offers at or above 17. If it cannot be run there, the
   app's minimum is raised to the oldest system it was run on, and the listing says that system. **Done 2026-12-19,
   otherwise:** the development Mac holds only the iOS 27.2 simulator, and the owner chose not to go back to 17 ("we dont
   need to go back that far"), so the minimum is iOS 26, the system of the owner's iPad, where the app ran on 2026-12-12 and
   where step 7 runs the store's build again.
5. `phone/store pictures`; then, on the owner's yes, `phone/store upload` once, to learn whether it needs a key. **Done
   2026-12-19** (the owner's yes: "then send"). The pictures, with the household's engine stopped and a model on the CPU, at
   the three sizes (large iPhone, iPhone, 13-inch iPad), every name in them made up, wait in the folder `CLAUDE.md` names for
   the owner's upload. Then PM2 by tool in the simulator, over the engine's page: a photo from the library reaches the page
   (which names it, and refuses it only because the tests' model has no vision part), the Files picker opens, and the
   keyboard lifts the message box with its buttons above it; a question typed there is answered. **No key was needed:** build
   1.0 (1) went to App Store Connect under the account Xcode is signed in to. Xcode's saved list held only the personal team,
   so `phone/store` was given `TEAM=`, read from the LLC's Developer ID certificate in the keychain and never printed.
6. The site uploaded by the owner from that release, and the outside check green: `/privacy/` and `/help/` answer.
7. One short session at the devices: the store's build on the owner's iPhone and iPad, the taps of section 5 counted, and
   the video, by section 4's rules. *Done 2026-12-20:* the build on both, and the video, attached (section 4, "As filmed").
   The taps were not counted.
8. The owner fills in App Store Connect and submits, choosing to release by hand. *Done 2026-12-20:* submitted by the owner,
   "Waiting for Review", release by hand; the made-up account and its device removed from the Mac before it.
9. Review. **Apple's holiday week:** in 2024 Apple kept taking submissions but warned that reviews from December 20 to 26 could
   take longer (as reported by MacRumors, 2024-12-02); no notice for 2026 was found on 2026-12-17, so a submission that week may
   wait (**unverified** for 2026). A rejection is answered in App Store Connect first; what it asks is weighed as `CLAUDE.md` weighs a gate.
   *Done 2026-12-21:* approved, the day after the submission, with nothing asked (owner: "your app, Auster AI, has been
   approved for distribution").
10. Approved: the owner releases the app; the store's page is seen to load. *Released by the owner 2026-12-21* (owner: "It Says it
    will take about 24 hours to show up on the App Store"); the store's page is still to be seen loading. Then the trust page's link, the pairing page's words (item 9) and Phones and iPads'
    link are merged and go out in **the next release of Auster,** on the owner's word, with the site uploaded from it.
11. **The ease check, whole** (section 16, criterion 10; `phone-app.md`, section 12, criterion 5), on a Mac with that release. Until it
    passes, no other household is invited.

**The first update, 1.0.1 (build 2).** Built 2026-12-27 in the simulator, on `main` since 2026-12-30, sent to App Store Connect that day, its page filled in and submitted for review 2026-12-31
(`phone-app.md`, the as-built header): the time to finish a send when the app is put down, no white at a load on a device set to
dark, and the Blocked screen naming the address a parent adds in Screen Time, with a button that copies it. It changes nothing
this plan decided: no new permission, no new data, no entitlement and no background mode (the time is asked for by
`beginBackgroundTask`, which needs none; the button writes the Mac's address to the device's clipboard and reads nothing from
it), so the privacy answers, the age rating and the manifest stand. The Blocked screen tells a parent what to allow and allows
nothing itself: the list is behind the Screen Time passcode. The steps, each the owner's but the first:
1. The branch's tests and mutants green on both devices, the pictures looked at, and the diff read once more by a reader
   who had not written it, whose four findings (two in the tests, two in the Blocked screen's words and button) were
   fixed (Claude).
2. The owner's yes to merging it, then `phone/store upload 1.0.1 2` on the owner's yes, as step 5 above. *Done 2026-12-30*
   (owner: "Yes, merge them", then "Yes, upload it"): from `bf7780a`, checked first with `--check`, then sent, again with
   `TEAM=` read from the Developer ID certificate, since Xcode's saved list still holds only the personal team. What App Store
   Connect makes of the build comes to the owner by email.
3. In App Store Connect the owner adds version 1.0.1, chooses build 2, writes "What's New in This Version", and submits. Proposed
   words, the owner's to change: "Auster now finishes saving a conversation to your Mac when you put the device down (on a Mac with
   Auster 0.2.1 or later). No more white flash when a page loads in Dark Mode. On a child's device, when Screen Time blocks your
   Mac, Auster shows the address a parent can allow." The first sentence waits for step 4 if the owner would rather claim only
   what a real iPhone has shown. *Filled in 2026-12-31* (owner: "Yes, fill it in"), by Claude in the owner's signed-in Chrome, saved
   and read back after a reload: version 1.0.1 "Prepare for Submission", those words, build 2, and released by hand once
   approved, as 1.0 was. By themselves came over the description, keywords, addresses, review notes and pictures (two for the
   iPhone, two for the iPad). **The film did not:** App Store Connect attaches it to one version, and 1.0's page shows its name with no link
   to fetch it, while the notes still say "the attached video". So it is attached again for each update, and the file is kept for
   that in `private/app-store/`, on the development Mac and never tracked, since it shows that Mac's screen and name (owner, 2026-12-31).
   Attached to 1.0.1 that day and read back after a reload. Submitted by the owner the same day; App Store
   Connect says "Waiting for Review". It is released by the owner's click once approved.
4. Two looks on real devices (`phone-app.md`, section 11, by hand): one put-down on an iPhone, and on a child's iPad the Blocked
   screen's address copied and pasted into Screen Time's list. The simple way is after the update's release, with the store's
   build: if iOS does not give the time there, nothing is lost and the device behaves as 1.0 does, and an address the list does
   not take as pasted can still be typed. To know before the review, the uploaded build can be put on the devices by TestFlight,
   which App Store Connect offers for every upload and which no one here has set up (**unverified** here: that it installs over
   the store's app and keeps what the app holds).
5. The guide's paragraph for a child's device (`site/pages/devices.html`, "A child's device, under Screen Time") describes 1.0.1.
   It is in a commit of its own, after the screen's, so that it can be held back. A guide published from a release cut before
   1.0.1 is in the store is ahead of the store's app by that paragraph: the paragraph names the version, so a household with 1.0
   reads why its screen shows no address.

## 14. Tests

### How each test is driven

`phone/test` never touches the screen. A test build (`AUSTER_TEST`) reads files in the app's Documents/test/: `do` names a
function of the model to call, or an element of the page to click by its id, and the app adds one line to `said` for each
screen it shows (`phone/Auster/TestWays.swift:1-5`: "that the buttons are there is not told by it"). So, for the new parts:

- **Their state lives in `Model`:** whether the sheet is open and with which sections; the bar's text; the profile's three
  strings or its "isn't answering" words; the address shown when no mail app opened. The views draw from it and hold no
  state of their own.
- **`said` gains lines:** `sheet <its sections, in order>`; `profile <account>|<device>|<kind>|<mac>`;
  `sheet closed`; `open <address>`.
- **`do` gains verbs,** each the model's function a button calls: `settings`, `done`, `scanNew`, `email`, `help`,
  `privacy`, `copyAddress`.
- **One seam for opening an address.** The model hands every address (`mailto:`, auster.build's pages) to one function. In a
  test build it writes `open <address>` to `said` and opens nothing, with a `fail` value that makes it answer "nothing
  opened"; so a test never fetches auster.build and never starts a mail app. In a release build it is `UIApplication.open`,
  whose completion says whether anything opened.
- **A test way that hands the model an answer.** `phone/net.pl` is a CONNECT tunnel (`net.pl:4`): it never sees inside
  TLS, and the app accepts only the Mac's key, so no test can change an answer on the wire. Two seams were weighed. Taken,
  as the smaller: a file `answer` in Documents/test/, read by test builds only, holding `whoami <json>` or `model
  <status>`; the model takes it once in place of what the page would have answered for that path. It costs a few lines in
  `TestWays.swift`, leaves `net.pl` a tunnel and the key check untouched, and is absent from a release build like every
  test way (the archive test holds that). Left: a `tls` mode in `net.pl` ending TLS with the test door's own key from
  `door/tls/`, which would exercise the web view's real path at the price of a second TLS server to keep right. What the
  taken seam does not show, the door's real answer to an unknown path, the older-Mac test shows with a real door.
- **The door fixtures write a descriptor.** `tests/door-helpers.sh` and `phone/test` write `door/start` alone today. Each
  also writes `builds/<recipe>/serving`, in `auster-descriptor 1`'s form, with a made-up model line (a made-up `m…` id and
  a made-up repository such as `example/Test-Model-1-GGUF`), so that the path has something to answer from.
- **The older Mac is a real, pinned door:** `git show v0.2.0:common/frontdoor`, written to the test's folder and run as
  `tests/door-helpers.sh:32` runs the committed binary, so no Go is needed. `v0.2.0` is named literally, as the last
  release without the path: "the last release" would move once step 3's release carries it, and `v0.1.4` holds no
  `common/frontdoor`.
- **What this cannot tell** is whether a button is on the screen and wired to its function. That is the XCUITest target's
  job, and the only reason for it (AS8).

**The XCUITest target** (`AusterUITests`, built by `xcodebuild build-for-testing` in the Test configuration and run by
`phone/test` as ordinary tests: `buttons`, `labels`, `audit`): the app is launched once for each state it must show, set by the same files (a fresh app; a Mac kept
and the page showing; a Mac kept and unreachable; refused), and once for each appearance, set before launch with
`xcrun simctl ui <device> appearance` and `content_size`; the camera is allowed first with `xcrun simctl privacy <device>
grant camera`. It finds each button by its accessibility label and presses it. Its mutants name their buttons: Settings on
the bar, Settings on Can't reach, About Auster on the scan, Done, Scan a new code, Email support, Help, Privacy, Copy.
**Since 2026-12-27** `buttons` starts the simulator again as it begins, and the keys have a mutant of their own
(`buttons-h`): the simulator gives a keyboard's keys to the app in front at the first key after its start, and to no app
after that one has ended, so in a run of the mutants every `buttons` mutant after the first to reach "Command and comma
opens it" had stopped there and not at its own check (`memory/gotchas.md`, Testing). That is the simulator's keyboard and the way the
test opens the app; nothing was found wrong in the app. No record here says a keyboard was ever tried on a real iPad.

### In `phone/test`

As its other tests are (the committed front door, the simulator), each mutant seen red. `phone/test --mutants` copies only
`phone/` (`phone/test:566`), so every mutant here is in the app's source; a mutant of the front door is in the Mac's suite
below. `tests/run.sh --mutants` copies no `phone/`, so `phone/store`'s are here too.

| Test | Driven by | Passes when | Mutants |
|---|---|---|---|
| Settings | `do`, `said` | From the chat, `settings` gives `sheet` with Profile, Scan a new code, Email support, Help, Privacy in that order; `done` gives `sheet closed`; the page was not loaded again and what was typed is still there. From Can't reach and from Blocked, `settings` gives the same sheet | the sheet loading the page again; no Settings from Can't reach |
| No Mac yet | `do`, `said` | On a fresh app `settings` gives the sheet with the words for someone without a Mac, and neither Profile nor Scan a new code | Profile shown with no Mac |
| Profile | `do`, `said` | It shows the account's and the device's labels as the test Mac has them, and the Mac's name. With the page down it shows the Mac's name and the "isn't answering" words, and no label. **Revoked while the sheet is open:** `sheet closed` is said, then the refused screen | the profile kept after a 401, the sheet left open; a remembered label shown with the page down |
| A stale profile | `do`, `said`, `code` | Paired as one account, the profile seen; a new code for another account scanned and accepted; the profile then shows the new account's label and never the first's, even before `whoami` answers again | the profile kept across a pairing |
| Hostile labels | the test way `answer`, `whoami <json>` | A device label that is Markdown, `[x](https://example.com)`, cannot be written at the Mac (the pattern refuses it), so the test hands the model a `whoami` answer holding it: the profile's line holds it character for character, and no link is made. A label of 200 characters shows cut, whole in the accessibility value | the Markdown initialiser used for a Mac's string |
| Scan a new code: the same account | `do`, `code` | `scanNew` gives the scan with Back; a code for the same account: the Mac holds one device, the same, and the chat opens | Back missing from the scan |
| Scan a new code: another Mac | `do`, `code`, the web view's cookie store read by the test way | After Go on, **the store holds no `__Host-auster` cookie for any host but the new Mac's,** and none at all before the new pairing answers. A conversation seeded in the store before is gone after, and the store was cleared only after the view had left the old page | only the new host's cookie deleted; the store left when AS15 says cleared; the store cleared while the old page still shows |
| Scan a new code: another account | `do`, `code`, the page's button by its id | After the page's yes the chat opens as the new account. A conversation seeded before is gone after, and the page's question holds its sentence; **with a code that has expired, the page's yes ends in its "used" words and the seeded conversation is still there.** **Revoked at the Mac first:** a code for the same account pairs with no question and everything is still there; a code for the other is asked all the same, and nothing is left after its yes | the page's storage left; the page clearing before the replace answers. The second half's are the Mac's: T171g, T171h, T176j, T176k |
| Email | `do`, `said` | `email` gives `open mailto:support@auster.build` with the subject and exactly the three lines; it holds neither the Mac's name, the account's, the device's, nor any text of the page. With `fail` set so that nothing opens, the sheet's state holds the address and `copyAddress` puts it on the pasteboard | the Mac's name added to the message; another address; nothing shown when nothing opened |
| The model's name | `said`, the test Mac's descriptor | **Left out of 1.0 (AS20).** `bar` says the default made from the fixture's model line ("Test Model 1"); with the descriptor rewritten for another model and the app coming to the front, `bar` says the new one, with no new pairing. If AS19 keeps the rename: after `auster model rename` at the test Mac, the same | the recipe's id shown for the label; the label kept after it changed |
| An older Mac | `v0.2.0`'s front door, from `git show v0.2.0:common/frontdoor` | **Left out of 1.0 (AS20).** `bar` says "Auster"; the chat works; **the refused screen is never shown;** `whoami` still answers 200. The same with the test way `answer`, `model 500` and `model 200` with a body that does not parse | a 401 on `/auster/v1/model` shows the refused screen |
| Links | `do`, `said` | `help` and `privacy` give `open https://auster.build/help/` and `/privacy/`, and neither is loaded in either web view | a link loaded in the app |
| A link in an answer | the page, a link clicked by its id | An arbitrary `https://` link in an answer is handed to the opening seam and loads in neither web view; the chat's view stays at the Mac's address. This is what the "No" on unrestricted web access rests on (section 8) | the content rule loosened to let one other host load |
| The plist | the Release build read | The encryption key false; the camera's and the microphone's new sentences; the name "Auster"; a launch-screen key (`UILaunchScreen`); the iPad's four orientations and the iPhone's as the project sets them | the key left out; the old camera sentence; the launch-screen key removed |
| The manifest | the Release build read, the source searched | `PrivacyInfo.xcprivacy` is at the app's root, parses, with tracking false, no collected type, and `UserDefaults` with `CA92.1` alone. And `phone/Auster/` names none of Apple's other required-reason symbols, the list copied from Apple's page into the test: `creationDate`, `modificationDate`, `fileModificationDate`, `contentModificationDateKey`, `creationDateKey`, `getattrlist`, `getattrlistbulk`, `fgetattrlist`, `stat`, `fstat`, `fstatat`, `lstat`, `getattrlistat`; `systemUptime`, `mach_absolute_time`; `volumeAvailableCapacityKey`, `volumeAvailableCapacityForImportantUsageKey`, `volumeAvailableCapacityForOpportunisticUsageKey`, `volumeTotalCapacityKey`, `systemFreeSize`, `systemSize`, `statfs`, `statvfs`, `fstatfs`, `fstatvfs`; `activeInputModes` (read 2026-12-14 on `NSPrivacyAccessedAPIType`'s page) | the file left out of the target; `systemUptime` used in the source with no reason declared |
| Buttons | XCUITest | Every button named above is found by its label on its screen and pressed, and what it does is seen (the sheet, the scan, the `said` line) | one button's action emptied (Email support); one button removed (Settings on Can't reach) |
| Apple's audit | XCUITest, `performAccessibilityAudit` | It passes on each of the app's own screens and the sheet, in light, dark and at the largest text. Findings inside the chat's web view are left out by the audit's issue handler, which passes over an issue whose element is within the web view. **As built it passes over a little more,** each by name in `phone/AusterUITests/Hand.swift`: iOS's own controls (its Done, its blue and grey), which Apple's audit faults too; text on iOS's glass; words behind the sheet. **The contrast mutant is seen red before the row is relied on;** if the audit does not catch it, the row says so and contrast is looked at in the pictures | a button left without a label; a text given too little contrast |
| Look | `phone/test --look`, with `--ipad` | Pictures of the bar over the chat with a notice showing, Settings, Profile, and About on the scan, on the iPhone and the iPad, in light, dark and at the largest text; looked at: nothing overlaps, nothing is cut without an ellipsis | none: it is looked at |
| Store pictures | `phone/store pictures` | It leaves, for the large iPhone, pictures of 1320 × 2868, 1290 × 2796 or 1260 × 2736 pixels (Apple's sizes for the large iPhone with Dynamic Island, read 2026-12-14; the simulator's iPhone 17 Pro Max gives the first), for the medium one 1206 × 2622 or 1179 × 2556 (asked for at the top of the same page, read 2026-12-17), and for the iPad 2064 × 2752 or 2048 × 2732 (the 13-inch iPad Pro gives the first); the status bar fixed with `xcrun simctl status_bar <device> override` (9:41, full battery and signal); no transparency; among them the chat, the scan or pairing, and Settings; no label in them is a real one (each is one of the test's made-up strings) | an iPhone of neither size used; the 9th-generation iPad used; the status bar left live; pictures with transparency; the question typed before the page has its message box; the tests' build named at the top of the iPad |
| The archive | `phone/store upload`, told to stop before sending | It refuses a personal team, a build with a test way in it, and a version or identifier other than the ones named; it leaves no archive, export folder or options file behind, on success and on failure | the test ways left in; the personal team taken; the export folder left |

**Kept small on purpose:** the UI tests cover the app's own screens. The chat page is the engine's.

### In the Mac's suite (`tests/run.sh`), numbered when built

- **The new path** (left out of 1.0, AS20, with the three bullets after it): its answer for a paired device; a 401 without a credential; **any method but GET refused;** the answer
  holds one key, `model`, with one key, `label`, and nothing of any account or device; the default when `door/names/<model
  id>` is absent; the file's label when it is there; **an empty label for a file that fails the label's pattern;** an empty
  label when `serving` does not read; `/v1/models` still naming the recipe's public id. Mutants: the name keyed on the
  build's id; the path open without a credential; POST answered; a bad file's text sent as it is.
- **The names through an update, if AS19 keeps the rename:** install → the default; `auster model rename` → the new name; an update that changes the
  engine alone (a new build, the same model) → still the new name; an update whose default differs → still the new name;
  the file removed → the default. Mutants: the default written over a household's name at update; the rename lost at an
  engine-only update.
- **`auster model rename`, if AS19 keeps it:** a name that fails the pattern is refused with words; it is in `au_usage`;
  with no model serving it says so and writes nothing; `--default` removes the file and says so; bare, it prints its use
  and removes nothing. Mutants: a bad name written; the bare command removing the name.
- **Without the rename (AS19 as recommended):** the default changes when the descriptor's model does, and a file at
  `door/names/<model id>` is not read. Mutant: none beyond the path's own.
- **`whoami` across accounts:** with accounts A and B on the Mac and a device of each, `whoami` for A's device carries only
  A's account and device labels. Mutant: the label looked up by the wrong id. (This and the next were listed under
  `phone/test` in the first draft, where a front-door mutant cannot be applied.)
- **A device revoked before it is paired for someone else** (T171, T176): posted with `was`, another account's, it is answered
  `other-account` and the code is not taken; with this account's, it is paired. The page sends what it kept, and keeps the new account after
  the clearing. Mutants: `was` passed over; asked whoever it was; not sent; kept before the clearing, and gone with it.
- **Replace:** after a pairing with `"replace": true` the old device's record and its label are gone and its credential
  answers 401. Mutant: the old device left.
- **The pairing page (AS15):** in the page's source the clearing (every database of `indexedDB.databases()`
  deleted, `localStorage` cleared) stands after the replace's 200 and before `location.replace('/')`, on no other path,
  and names no database; its question holds the sentence. Mutants: the clearing removed; the clearing moved before the
  post. That it works in a web view is `phone/test`'s row above.
- **The descriptor's reader:** a link, a file over 8,192 bytes, another first line, a model line whose fields fail the
  patterns: each gives an empty label and a 200. Mutant: a link followed.
- **The trust page** (`phone-app.md`, section 8): on an iPhone and an iPad, the iPad that calls itself a Mac included, "Get the
  Auster app" is first in every state and leads to the store's address, **which the test holds as a fixed literal,** so a
  link to anywhere else at Apple's fails; other devices see what they see today. One mutant for each state that leaves the
  link out, and one with another app's address.
- **The site:** `/privacy/` built and listed in the footer; its seven obligations held by T148; Daily use lists `auster
  model rename`; T147 passing the store's one address and no other at `apps.apple.com`. Mutants: a privacy sentence removed;
  another address at Apple's let through.

**By hand, once:** the taps of section 5 counted on the owner's two devices; the video; the upload; and criterion 10.

## 15. Rollback

- Before release: a build is replaced by the next upload, and a submission can be withdrawn.
- After release: a bad version is followed by a fixed one through review; the app can be taken out of every country within a
  day, and those who have it keep it. The browser's way stays throughout (`phone-app.md`, section 10).
- The trust page's link goes out only after the app is live. If the app leaves the store, the next Auster release takes the
  link out again.
- The new path is an addition; an app that meets a Mac without it shows "Auster" for the name and works (section 14). A Mac
  rolled back to the release before keeps `door/names/<model id>`, which that release never reads.
- Clearing the store (AS15) cannot be undone on the device; that is why the question says it first.

## 16. Exit criteria

1. This rework checked and its fixes folded, before anything is built; the builder-simulation lens run against the code as
   it stands then.
2. The owner's decisions of section 17 made, AS2's appointment held or declined.
3. Section 14's tests pass, each mutant seen red; `tests/run.sh` and `phone/test` whole are green, the latter also on the
   oldest iOS it claims; the XCUITest target green if AS8 keeps it.
4. **The native parts, counted on the owner's iPhone and iPad:** Profile in 1 tap from the chat; Scan a new code in 2; a
   message to support in 2 and then Send; Help and Privacy in 2 each; Done leaves; Settings reached in 1 from Can't reach
   and from the scan. The app names no model (AS20).
5. After a code for another Mac, no `__Host-auster` cookie of the old Mac is left on the device, and the stored
   conversations are as AS15 decided, the question having said so; a "Pair it" pressed on an expired code removes nothing.
6. v0.2.0, the release of Auster before submission, is out; `/privacy/` and `/help/` are live at auster.build from it, with the
   outside check green.
7. The store's record is complete: the privacy answers published, the age rating as AS3 decided, the trader status, the
   Content Rights declaration, the App Review contact, price, countries, the listing with its pictures (the scan or pairing
   and Settings among them), the notes naming the native functions, and the video by section 4's rules: a made-up account
   and label, its code spent, its device revoked.
8. A build uploaded by `phone/store`, on the owner's yes, is accepted by App Store Connect with no warning about the manifest
   or encryption; nothing of the upload is left on disk, and no key is in the repo's folder.
9. Apple approves, and the owner releases the app.
10. **From the Camera on:** a device that has never had the app reads the Mac's first code with its Camera, follows "Get the
    Auster app" to the store, installs, and reaches the chat, in the nine actions `phone-app.md`, section 4, counts. Run
    on a Mac with the released Auster that carries the link, **by someone in the household other than the owner, with no
    help: since 2026-12-17 this is the ease check** (`phone-app.md`, section 12, criterion 5, which says how it is counted).
11. `phone-app.md`'s and this plan's headers turned to say what was built, with the listing as submitted and the notes with
    no address, code or name in them; `SPEC.md` updated.

## 17. The owner's decisions

| | Question | State |
|---|---|---|
| AS1 | Native parts beyond the web page | **Decided 2026-12-14:** "For the not just being a web wrapper we should gussy up the interface a bit. Add a settings menu with a re-pair option, email support, view profile and separately friendly names for models and thinking levels". Built with the App Store work, after v0.2.0 (section 5). The thinking level's part waits (AS16) |
| AS2 | How Apple's reviewer sees the app work | **Decided 2026-12-17** ("Accept all six"): a video and notes, an appointment with App Review first, a demonstration only if Apple asks (section 4) |
| AS3 | The age rating's answers | **Decided 2026-12-17** ("Accept all six"): ask at the appointment; without a view from Apple, answer for 9+ (health or wellness topics, infrequent profanity and mature themes), which keeps under-13s in; 4+ only if App Review says a client answers for its own contents (section 8). **Entered 2026-12-20 as 9+, without the appointment** ("do the age rating, 9+") |
| AS4 | Trader status, and the countries | **Decided 2026-12-17** ("Accept all six"): the United States first, the EU when the status and a public address are settled (section 10). **Settled 2026-12-20:** the owner declared the app a trader's in App Store Connect, and the EU's 27 countries were added to the United States ("can we offer this in the EU as well?") |
| AS5 | The record made now; the name if "Auster" is taken; the subtitle, the category and the developer's name as shown | **The record made 2026-12-17 by the owner, as "Auster AI":** "Auster" was taken, and freeing it takes a trademark claim, which is not sought. The developer's name is the LLC's legal name as enrolled, set once and not editable (Apple's "Set your developer name"; the owner kept it). The bundle identifier had to be registered first, by hand in Certificates, Identifiers & Profiles (Explicit, no capability): Xcode's automatic signing had not registered it by name. The app's Apple ID is **6848868374**, so the store's address, the one the trust page and T147 are to hold, is `https://apps.apple.com/app/id6848868374`; it answers once the app is released. **Set the same day by the owner, as section 11 has them:** the subtitle, the category (Productivity, then Utilities) and the Content Rights declaration (no third party's content). Each can still be changed before the submission |
| AS6 | An App Store Connect API key | **Open. Recommended:** none for now, with Xcode's own sign-in. If the upload proves to need one: one team key with the Developer role, its `.p8` file outside the repo, mode 0600 or in the Keychain, given by path; `*.p8` in `.gitignore`; revoked and remade if ever printed (section 13) |
| AS7 | Conversations and the credential left out of the device's backup (PD4, "Looked at again before the App Store") | **Open. Recommended:** unchanged. A new phone pairs again and starts without conversations until history is kept on the Mac (`SPEC.md`, Next, 12); the privacy page states it |
| AS8 | The tests that press buttons, and Apple's audit (`phone-app.md`, section 14) | **Built 2026-12-17 as recommended,** the owner's to drop: kept, and small: the app's own screens only. `phone/test` cannot tell that a button is there and wired, and the new screens are mostly buttons |
| AS9 | A bar over the chat, or one floating button | **The bar, by the measure below, 2026-12-17;** the owner's to change on seeing it. On the iPhone SE (3rd generation) with the keyboard up, the engine's page shows 6 full lines above the message box with the bar, 7 with the button and 7 with neither. The button has nowhere to be: the page's own header has a control in each corner, and it covers one. **The rule was:** decided by a measure, in the simulator, on the smallest iPhone it offers, portrait, the keyboard up, default text: the lines of conversation left with the bar, with a floating button, and with neither. The bar is taken if it costs no more than two lines against the button and the engine's page shows no header of its own repeating the name; else the button. No model is named either way (AS20) |
| AS10 | A way for a device to remove itself from a Mac it leaves | **Open. Recommended:** not for 1.0. With every cookie deleted the device holds no credential for the old Mac; the old Mac keeps the device's record, which still names a credential, until `auster device revoke` there. A way to remove it from the device would be a change to the API |
| AS11 | The default name of each model, and where it comes from | **Falls with AS20** (2026-12-17). Was recommended: computed when asked, from the publisher's repository name ("Magistral Small 2509"), nothing stored; a household's own rename is AS19. The owner's own words for each model would need a registry line or a shipped file (section 5) |
| AS12 | Submitting while auster.build's home page calls Auster on the Mac "an alpha" | **Decided 2026-12-19, otherwise:** the guide no longer says "alpha" anywhere, and the app is sent (owner: "change the guide to remove the word alpha then send"; T149). The listing still gives no Marketing URL, and the notes still say the app is a finished 1.0 and the Mac's software has its own numbers |
| AS13 | The button beside the trust page's link that opens the app at the same code (`SPEC.md`, "After v0.2.0") | **Open. Recommended:** after the store. It gives the app a second way in for a code, which wants its own look at safety, and Apple asks for nothing like it |
| AS14 | Where the video for App Review is kept | **Settled 2026-12-20:** an attachment in App Store Connect, which took a film of 29.4 MB (section 4, "As filmed"); the owner sent it with the Mac's screen in it ("Send it as is") |
| AS15 | The conversations left in the device's store after a code for another Mac, or for another account on the same Mac | **Decided 2026-12-17** ("Accept all six"): clear them, the question the person already answers saying so first: the app clears on Go on, once its view has left the old page; the pairing page after its replace has answered and before it goes to the chat. Keeping them shows one person's words under another's name |
| AS16 | The thinking level's name in 1.0 | **Falls with AS20** (2026-12-17): nothing in 1.0 would show it. Was recommended: left out of 1.0's bar and of the path's answer, since no build has more than one level and nothing on the Mac knows them; "Quick" and "Thorough" kept as the words for when levels are built (section 18) |
| AS17 | When `/privacy/` is written | **Decided 2026-12-14:** "Yes, in v0.2.0". Written with v0.2.0's item 5, whole since 2026-12-17, as v0.2.0 is the release before the submission |
| AS19 | `auster model rename` in 1.0, or the computed name alone ("Does it ship?") | **Falls with AS20** (2026-12-17). Was recommended: the computed default alone for 1.0, and the rename after the App Store. Neither Apple nor AS1 asks for a rename: the computed name is already one a person can read. Waiting leaves out the names file for a model, the command and its tests, the update test and its mutants, the `au_usage` entry and Daily use's line; what stays is the path, the descriptor's reader and the bar. Keeping it gives a household its own word for the model at the cost of all of those before the first submission |
| AS18 | The bundle identifier, permanent from the first upload | **Decided 2026-12-17** ("Accept all six"): `local.auster.mobile` (PD5). It is permanent from the first upload; a household does not see it in the app |
| AS20 | The model's own name in the app (section 5, "Friendly names"), now that the page says "Assistant" | **Decided 2026-12-17** ("Accept all six"): left out of 1.0, with the front door's new path and everything behind it; AS11, AS16 and AS19 fall with it. The owner's words of 2026-12-15 are later than AS1's. It takes about half of the Mac's work out, and Apple asks for none of it |

## 18. After the App Store, and not in this plan

- A button on the trust page that opens the app at the same code, by a scheme of the app's own (AS13).
- The person's other devices in the profile, and a device removing itself, each an addition to the front door's API.
- Thinking levels: named in the bar, then chosen in the app, once a build's levels are measured
  (`docs/concepts/answer-quality.md`).
- The model's own name in the app, and `auster model rename`, a household's own name for it (AS20; section 5, "Friendly names"), once a household can choose between models.
- The front door giving the engine's page the model's label where a person picks, so that one name shows.
- The store's accessibility labels, once each is checked on every common task.
- Screenshots for the iPhone Duo, before April 2027.
- More countries, and the listing in other languages.

Not in this plan: the Mac App Store (`app.md`); TestFlight (`phone-app.md`, section 10); a chat of the app's own; Android.

## 19. Not verified

- How Home Assistant, Jellyfin and Nextcloud satisfied Apple's reviewer: nothing citable was found (section 4).
- Whether a record with no build keeps its name: no current page of Apple's says; only old forum threads do.
- The size and kinds of attachment App Review takes: not read, but it took an `.mp4` of 29.4 MB on 2026-12-20 (AS14).
- Whether `xcodebuild -exportArchive` uploads under Xcode's sign-in without a key, and which role a key needs to make a
  distribution certificate.
- Whether a free app needs any agreement beyond the one the Account Holder signs in App Store Connect's Business section.
- Encryption: the plist key's name and effect and the year-end report, on Apple's documentation page (section 9).
- The trader rule: that Apple verifies a trader's phone number and email address each (section 10).
- That the Marketing URL is optional: inferred (section 11).
- China mainland: which apps need a filing number, and what services that generate content with AI must file. Left out.
- Laws of US states on app stores and age: nothing was read on Apple's pages.
- How a child on a system older than iOS 27 gets an app rated above their limit.
- That the large iPhone's screenshots are the set Apple requires when no other iPhone size is given: the sizes were read on
  Apple's page, the requirement's wording through a summary. Read again before `phone/store pictures` is written.
- Which old iOS simulators Xcode offers (27.3 on the development Mac since the build).
- That `indexedDB.databases()` answers in the web views of every iOS the app claims: checked on the oldest simulator.

Apple's guidelines page says "Last Updated: October 16, 2026", read 2026-12-14, and was read whole for the rules cited.

## Review corrections (triple-check 2026-12-14)

Four lenses read the first draft against `ae3dade`: Apple's facts; security and privacy; architecture and correctness; design
and tests. The architecture lens said needs-rework, on section 5's Mac half and on the release order; the other three said
build-ready-with-fixes. Every blocker was checked again in the code and on Apple's page before it was folded. Each finding,
and where it landed:

| | Finding | Landed in |
|---|---|---|
| A1 | After a code for another Mac the app deletes only the new host's cookie, so the old Mac's credential stays on the device and still works there. One lens had listed the opposite as verified; that claim was rejected on reading `Model.swift`, `pair` | Section 5 (the table and the paragraph after it); section 12, item 1; section 14 ("Scan a new code: another Mac", its mutant); criterion 5; AS10 reworded |
| A2 | Stored conversations survive a change of Mac and a change of account; the pairing page clears nothing | Section 5; section 7 (the page's extra sentence); section 14 (two rows and the pairing page's test); section 15; criterion 5; AS15, open |
| B | The video: a made-up account and label; the code spent; the device revoked; the `.local` name disclosed; where it is kept undecided | Section 4; section 13 (the owner's steps, step 7); criterion 7; AS14, open; section 19 |
| C | The API key's file, its place and its handling; each upload the owner's yes; `phone/store` deleting what it makes; the App Review contact, Content Rights, the latest agreement, no sign-in to give | Section 4 (the notes); section 12, items 5 and 6; section 13; section 14 ("The archive"); criteria 7 and 8; AS6 |
| D1 | A front door without the path answers 401 in a revoked device's words, not "not found" | Section 5 (the app's half); section 14 ("An older Mac", its mutant); section 15 |
| D2 | The name keyed on the model's id, not the build's; no id in the answer | Section 5, items 1 and 2; the Mac's suite (the update test and its mutants) |
| D3 | No name written at install or update; the default's source to choose | Section 5, items 4 and 5; the Mac's suite; AS11 reworded, open |
| D4 | How a front door that is never restarted knows the model served | Section 5, item 3 (the `serving` descriptor, read on each request) |
| D5 | Thinking levels: nothing on the Mac knows them; the draft contradicted itself | Section 5; section 1; section 18; AS1 and AS16 |
| D6 | Labels' pattern; the command named; `au_usage`; other readers of `door/names/*` | Section 5, items 6 and 7; section 12, items 7 and 9; the Mac's suite; section 19 (`auster report`) |
| D7 | Two names on one screen | Section 5, item 8; AS9; section 18 |
| E | A release of Auster must come before submission; `/privacy/` specified in full; when it is written | Section 2; section 7; section 13 (steps 3, 6 and 10); criterion 6; AS17, decided 2026-12-14 (with v0.2.0); `site.md`, section 4 (a note) |
| F | Where the bar shows; Settings from the cover screens; "Scan a new code" as the action's words; Profile first; a Form with Done; taps counted; accessibility; AS9's measure; Profile with the page down; verbatim text; the 4.2 case in notes and screenshots | Section 5 ("Where each part shows", "The sheet", "Profile"); section 4 (the notes); section 11; section 14; criterion 4; AS9 |
| G1 | `phone/test` cannot press or see a button; the draft's rows assumed it could | Section 14, "How each test is driven", and the "Driven by" column |
| G2 | Front-door mutants cannot be applied by `phone/test --mutants` | Section 14: moved to the Mac's suite (`whoami` across accounts, Replace) |
| G3 | Missing tests: a stale profile; the sheet closed on revocation; hostile and long labels; a link in an answer; the path's refusals; the names through an update; the contrast mutant seen red; the pictures' devices, sizes and status bar; Look rows; Apple's symbols listed; launch-screen and orientation keys | Section 14, each as a row or a bullet |
| H1 | The age rating: Apple's sentence on AI assistants, 2.3.6, the honest alternative, the right rating for each answer, the ceiling for under-13s, the cost of a "yes" on web access, the medical device declaration | Section 8, rewritten; section 3; AS3 |
| H2 | Section 6's claim about what was found on AI, and its unread remainder; 4.7.4, 4.7.5, 1.2's words; 5.6.2 | Section 6; section 3; section 19 (the page's date) |
| H3 | "Collect" quoted in full; the mail to support; the Support URL's rule quoted | Section 7 |
| H4 | Encryption, the trader rule, the Marketing URL: what was and was not read | Sections 9, 10, 11 and 19 |
| I | The microphone's sentence; two wrong section numbers for `phone-app.md`; one order for when the developer's name is public; "Opens your mail app."; the store's link a fixed literal in a test; notes in the header without address, code or name; made-up labels in screenshots; the bundle identifier permanent | Section 12, item 2, and section 4; sections 15 and 17 (AS8); section 11; section 5; section 14; section 4 and criterion 11; section 11 and section 14; section 13 and AS18, open |

**Not folded, and why:** `.gitignore` and `site.md`'s tables are not changed by this fold. The first is code's, and is
section 12's item 6. The second would turn T148 red today, since a row of `site.md`'s section 9 is held against a built
page; the rows are in section 7 here, ready, and `site.md` carries a note.

### Second-pass re-check (2026-12-14)

One lens read the rework against `9e669d1`. It verified the descriptor as the front door's source (no sandbox in the way;
written whole and moved into place; the model line's fields; both defaults pass the label's pattern), the hostile-label
premise, A1, D1, AS11 as display only, the release order, and every row above but for what follows. Its verdict:
build-ready-with-fixes, with no blocker. Each finding, and where it landed:

| | Finding | Landed in |
|---|---|---|
| R1 | Two tests changed an answer "at the proxy", which is a tunnel that never sees inside TLS | Section 14, "How each test is driven" (the test way `answer`, taken over a `tls` mode, and why); the rows "Hostile labels" and "An older Mac"; section 12, item 7 |
| R2 | The older Mac's fixture named a tag that moves, and an older tag holds no front door | Section 14: `v0.2.0` named literally, by `git show`; the fallback at the proxy dropped |
| R3 | No test fixture writes a descriptor | Section 12, item 7; section 14, "How each test is driven"; the row "The model's name" |
| R4 | The Camera check is criterion 10, not the one before it | Sections 1, 13 (step 11) and 14 ("By hand, once") |
| R5 | The pairing page cleared before posting the replace, so an expired code lost the conversations and changed nothing; databases named instead of listed; the app's clearing unordered | Section 5 (AS15's two ways); section 14 (both "Scan a new code" rows, their mutants; the Mac's suite); criterion 5; AS15 |
| R6 | The conversations' place was called unverified though `history.md` names it; history kept on the Mac changes what clearing means | Section 5 (the place, citing `history.md`, section 3; the history plan weighs AS15 again); section 19, the line removed |
| R7 | The privacy page named the developer before the name may be in tracked files | Section 7 (what the page says until the app is released; the name joins in step 10's release); section 11 |
| R8 | The site can take a correction without a release (SD2) | Section 7 |
| R9 | The front door's reader of the descriptor was not specified | Section 5, item 3; section 12, item 8; the Mac's suite ("The descriptor's reader") |
| R10 | A bare rename removed the name without saying so | Section 5, item 6 (`--default`); the Mac's suite |
| R11 | The mutant's path misnamed; the Settings row's sections fixed against AS9's other outcome; `SPEC.md`'s link text | Section 14 (two rows); `SPEC.md`, "After v0.2.0, not before" |
| R12 | The rename is more than Apple or AS1 asks | AS19 (left out with AS20, 2026-12-17); section 5, item 6; section 12, items 8 and 10; section 14 (the rows and bullets marked "if AS19 keeps"); criterion 4; section 18 |

### Third pass: the builder's (2026-12-17)

One agent built section 12 in a scratch copy at `88aa8bf`, each test and mutant with it. Its blocker was checked again in the code,
fixed in `main` and tested there. What it found, and where it landed:

| | Finding | Landed in |
|---|---|---|
| T1 | **Blocker, reproduced.** A device revoked at the Mac and then paired for someone else was asked nothing, and showed the first person's conversations: the Mac asks by the device's cookie, which a revoke makes unknown | Section 5 (the table's third row); `"was"` in `door/routes.go`, `door/pair.js` and `docs/api.md`; section 14 (the row and the Mac's suite); T171, T176, `newcode` |
| T2 | After Go on, a pairing left half done has already ended the old Mac's; `phone-app.md` said otherwise | Section 5; `phone-app.md`, sections 5 and 11 |
| T3 | Apple's page on screenshot sizes contradicts itself | Sections 11 and 14 |
| T4 | Apple's audit faults iOS's own controls, so it can't pass over the web view's findings alone | Section 14 ("Apple's audit") |
| T5 | WebKit connects to a tapped link's host before the app is asked | Section 7 |
| T6 | Screens missing from "Where each part shows"; one sentence untrue where the Mac does answer; what arrives under the open sheet; `*.p8` already ignored; where `phone/store`'s mutants run | Section 5; section 14 |

Line numbers cited above are as they stood at `ae3dade`; several had moved by the build.

## Sources

Apple, read 2026-12-14: App Review Guidelines (`https://developer.apple.com/app-store/review/guidelines/`, "Last Updated:
October 16, 2026"); App Review (`/distribute/app-review/`); App Review help: "Provide information for a complete review",
"Request a one-on-one App Review appointment"; the news of 2025-07-24 on age ratings
(`https://developer.apple.com/news/?id=ks775ehf`); App Store Connect Help: "Age ratings values and definitions", "Set an app
age rating", "App information", "Platform version information"
(`https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information`), "Screenshot
specifications", "Add a new app", "Upload builds", "App Store Connect API", "Role permissions", "Manage app privacy", "Manage
availability for your app on the App Store", "Manage European Union Digital Services Act trader requirements", "Export
compliance documentation for encryption", "Overview of Accessibility Nutrition Labels"; "App privacy details on the App
Store" (`https://developer.apple.com/app-store/app-privacy-details/`); "Upcoming requirements"
(`https://developer.apple.com/news/upcoming-requirements/`); developer documentation: "Privacy manifest files", "Adding a
privacy manifest to your app or third-party SDK", "Describing use of required reason API", `NSPrivacyAccessedAPIType`,
`NSPrivacyAccessedAPITypeReasons`, `performAccessibilityAudit(for:_:)` (iOS 17 and later); Apple's support article 125399;
Apple's developer forums, thread 815919; `xcodebuild -help` of Xcode 27.2. The store's public record of each app named, by
Apple's search and lookup service. Not read on the day, and marked so above: "Complying with Encryption Export Regulations".

Others, read 2026-12-14: `home-assistant/iOS` at `57f81f1` (`fastlane/`, `Sources/App/Onboarding/Steps/Servers/`); Home
Assistant's community forum, thread 1004385; Jellyfin's forum, "iOS app not connecting to local server", as a search showed it.

## Review log

| Date | Pass | Lenses | Method | Model | Verified against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-14 | 1 | Apple's facts; security and privacy; architecture and correctness; design and tests | four agents; every blocker checked again in the code and on Apple's page | Fable 5.2 | `ae3dade` | needs-rework. Reworked the same day |
| 2026-12-14 | 2, a fitted re-check of the fold | the fold's edits against the code | one agent | Fable 5.2 | `9e669d1` | build-ready-with-fixes, no blocker; its corrections folded |
| 2026-12-17 | 3, the builder-simulation lens | section 12 built, with section 14's tests and mutants, in a scratch copy | one agent; its blocker reproduced and fixed, its code read and its tests run again before it came to `main` | Opus 5.5 | `88aa8bf` | build-ready-with-fixes: one blocker, folded and built |

Key paths: `phone/` (`Auster/`, `Info.plist`, `Auster.xcodeproj`, `test`, `net.pl`, `install`), `door/` (`routes.go`, `pages.go`,
`engine.go`, `main.go`, `trust.js`, `records.go`), `docs/api.md`, `common/auster` (`au_cmd_pair`, the `device` commands,
`au_desc_read`, `au_usage`), `common/driver.sh` (`AU_PROGRAMS`), `common/registry-lib.js`, `site/` (`pages.tsv`, `pages/`),
`tests/t147-site-elsewhere.sh`, `tests/t148-site-obligations.sh`, `tests/door-helpers.sh`, `docs/plans/history.md` (section 3), `docs/plans/phone-app.md`, `docs/plans/site.md`,
`.gitignore`.
