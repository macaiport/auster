# The Auster app in Apple's App Store

> **Status: drafted 2026-12-14, not yet checked.** `check it` comes before anything here is built, and the build comes after
> v0.2.0 (owner, 2026-12-14: "Let's push toward the App Store then and avoid this madriguera de conejo"; asked to plan it now,
> while v0.2.0 waits: "Yes please"). It is the addition that `phone-app.md`, section 10, names, as a document of its own.
> Tracking: `SPEC.md`, "After v0.2.0, not before", first entry. Code is cited as it stands at `ad21d96`. Apple's pages were
> read on 2026-12-14 and are listed under Sources; a claim marked **unverified** was not read there.

## 1. Why, and what decides

Outside the EU the App Store is the only way the app reaches a household the owner doesn't know (`app.md`, "Not the Mac App
Store"). Registered devices were a bridge and are dropped (`phone-app.md`, section 10). The work it finishes is `SPEC.md`'s
first entry after v0.2.0.

**What decides:** a household that has never met the owner points an iPhone's Camera at the Mac's first code, taps "Get the
Auster app", installs it from the store, and is in the chat, in the nine actions `phone-app.md`, section 4, counts. That is
section 16's criterion 9.

**Asked of this plan, as `CLAUDE.md` asks ("Does it ship?"):** every part below is in the released app or is something Apple
requires before it. Two things were weighed and kept small: the tests that press buttons (section 14), and the
demonstration for Apple's reviewer, which is designed only in outline and built only if Apple asks (section 4).

## 2. What goes to the store

The app of `phone-app.md` as built, version 1.0, with these additions and nothing else:

1. **Native parts the owner asked for** (2026-12-14: "For the not just being a web wrapper we should gussy up the interface a
   bit. Add a settings menu with a re-pair option, email support, view profile and separately friendly names for models and
   thinking levels"): section 5.
2. **What Apple's rules need in the app:** a link to the privacy page inside it, words for someone who has no Mac yet, the
   privacy manifest, the encryption answer and a truer sentence for the camera: sections 7, 8 and 12.
3. **On the Mac:** the trust page's link to the store (`phone-app.md`, section 8, change 1), and what section 5 needs of the
   front door.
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
| 2.3.3, 2.3.7 | Screenshots "show the app in use, and not merely the title art, login page, or splash screen"; a unique name of at most 30 characters; no unverifiable claims | Section 10 |
| 2.5.5 | "Apps must be fully functional on IPv6-only networks" | Section 6 |
| 4.2 | "Your app should include features, content, and UI that elevate it beyond a repackaged website" | Section 5 |
| 4.2.3(i) | "Your app should work on its own without requiring installation of another app to function" | Section 6 |
| 4.7, 1.2 | Rules for "chatbots" and other software "not embedded in the binary", and for apps where users create and share content, "AI content creation apps" among them | Section 6 |
| 5.1.1(i) | A privacy policy linked in App Store Connect "and within the app in an easily accessible manner", saying what is collected, how long it is kept and how to have it deleted | Section 7 |
| 5.1.1(ii), (iii) | Purpose strings that "clearly and completely describe your use of the data"; only the access the app needs | Section 12 |
| 5.1.2(i) | Personal data shared with third parties, "including with third-party AI", only after clear disclosure and explicit permission | Section 7: nothing is shared |
| 1.3, 5.1.4 | The Kids Category's rules; and an app outside it "cannot include any terms in app name, subtitle, icon, screenshots or description that imply the main audience for the app is children" | Section 8: the Kids Category is not chosen |
| 1.5 | The app and its Support URL "include an easy way to contact you" | Sections 5 and 10 |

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

**Recommended (AS2, the owner's):** the video and notes, with the owner asking App Review at an appointment beforehand whether
they suffice for an app whose server is the household's own Mac. The demonstration is built only if Apple says it is needed,
at the appointment or in a rejection; the plan is then amended and that part checked before it is built.

**The notes for review** (at most 4,000 bytes) say: what Auster is and who it is for; that the app needs Auster running on a
Mac on the same home network, which is hardware Apple's reviewer may not have, so a video is attached; how to install Auster
on an Apple Silicon Mac with 32 GB of memory by the one line on auster.build, should the reviewer want to; the devices and
iOS versions tested; that the app uses no external service, no account and no third-party AI, and sends nothing to the
developer; that the model runs on the household's own Mac and is chosen and installed by the household; and what each
permission is for. Their words are written when the app is final and kept in this plan's header once it is built.

**The video** is filmed in the short session of section 13, step 6, with a made-up question. The code on the Mac's screen
holds that Mac's name and home address, so the video goes to Apple alone.

## 5. More than a web page: the native parts

Apple's 4.2 asks for more than "a repackaged website". The app already has, of its own: the pairing by two codes, the Mac's
key accepted from the code with nothing installed in Settings, the screens that say why the Mac can't be reached, the rule that
keeps the page to the Mac, exports through the share sheet, and Scan a code on the icon. The owner added the rest on 2026-12-14
(AS1). Each is kept to its smallest form.

**A bar and a menu.** Over the chat page, a slim bar of the system's own: the model's friendly name and the thinking level in
its middle, a Settings button at its right. Settings is a sheet with: Profile; Pair again; Email support; Help; Privacy; and,
at its foot, what Auster is in two sentences and the app's version. On the Scan screen, before any Mac is paired, an "About
Auster" button opens the same sheet without Profile and Pair again, with the words for someone who has no Mac yet: "Auster runs
on a Mac in your home. Set it up at auster.build." Help and Privacy open auster.build's pages in the device's browser. The bar
replaces `phone-app.md`, section 5's "edge to edge, with no bar around it"; whether a bar or one floating button sits better
over the engine's own page is looked at in the simulator first (AS9).

**Pair again.** It opens the Scan screen, with Back to the chat, as Scan a code on the icon does today. What becomes of the
old credential, as the front door and the app have it now (`docs/api.md`, section 4; `door/routes.go`; `phone/Auster/Model.swift`,
`pair`):

| The new code is | On the Mac | On the device | The person sees |
|---|---|---|---|
| The same Mac, the same account | Nothing is made: the answer is `{"paired": true, "already": true}`, and the code is spent | The same credential stays | The chat |
| The same Mac, another account | The pairing page asks; on its yes the old device is removed (`"replace": true`) and a new one made | The new cookie replaces the old | The pairing page's question, then the chat |
| Another Mac, or Auster installed again | Nothing: the old Mac is not told | The old cookie is deleted before anything loads, on Go on | The question of `phone-app.md`, section 5, then the chat |

So no credential that still works is left anywhere. In the third case the old Mac keeps a record of a device whose credential
no longer exists, until `auster device revoke` there. **The front door has no way for a device to remove itself;** adding one
would be a change to the API (AS10). The sheet says, under Pair again: "For a new code, ask whoever runs the Mac to run
`auster pair`."

**Email support.** It opens the device's own mail with a message to `support@auster.build` (`site.md`, SD6), subject "Auster
on iPhone" or "iPad", and three lines at its foot that the person can see and delete: the app's version, the device's kind and
its iOS version. Nothing of the Mac, the account, the device's name or any conversation is put in. Where no mail app answers,
the sheet shows the address to copy. The app sends nothing itself.

**Profile.** What the Mac tells this device about itself today, by `GET /auster/v1/whoami` (`door/routes.go`): the account's
name, and this device's name and kind. The profile shows those, and the Mac's name, which the app keeps. The answer names only
the account and device of the credential that asked, so it cannot show another person's. It is asked through the page, as the
app asks `whoami` already (`Chat.swift`, `ask`). **Not shown, since the front door does not tell a device:** the person's other
devices, and when each was last used. That would be an addition to the API and is left for later (section 18).

**Friendly names.** Today the engine's page shows the model by the recipe's public id, which the front door puts in place of the
file's name (`docs/api.md`, section 6). The owner wants names a person can read, for models and for thinking levels.
- **A model's friendly name is a label on the Mac, keyed by the build's id.** The registry has no such field: a build's
  `macLabel` is where it was measured, and a recipe's `label` is its public id (`common/registry-lib.js`). And the registry
  reaches a Mac only with a release. So the name is kept where accounts' and devices' labels are, `door/names/<id>`, under the
  build's minted id; written at install and at update from a default the recipe's folder carries, only where none is there;
  and changed at the Mac by one command, as `auster device rename` changes a device's. Nothing is keyed on it: the API's
  `model` stays the recipe's public id.
- **Thinking levels are "Quick" and "Thorough"** (`docs/concepts/answer-quality.md`, section 2). Both builds answer Quick
  today, and nothing else is measured. So the app shows the level in use, and a choice appears only when the Mac lists more
  than one. Choosing a level is not built here (section 18).
- **The front door tells the app,** by one new path under `/auster/v1/`, the build's id with its label, and the thinking
  levels the build offers with theirs. It is an addition within version 1 (`docs/api.md`, section 7).

**This part changes the Mac, not only the app:** the front door (one path), `docs/api.md`, `common/auster` (the default
written, and the command that renames), the recipe's folder (the default names) and the Mac's tests. The registry does not
change. The default names are the owner's words (AS11).

## 6. The other rules

- **2.2, and the two versions.** The app goes in as a finished 1.0 (`phone-app.md`, section 9): its own number, with no
  "alpha", "beta", "demo" or "test" in its name, screens or listing. Auster on the Mac numbers itself apart, and its home page
  states "an alpha" (`site.md`, T149). A reviewer who follows a link there reads that word. So the listing gives no Marketing
  URL, which is optional, and its links lead to Help and Privacy; the notes say that the app is finished and that the Mac's
  software has its own numbers (AS12).
- **4.2.3(i).** Auster needs software on a Mac, not another app on the device, as the three comparable apps do.
- **4.7 and 1.2.** The app offers no chatbot, mini app or content of its own or of other people: it shows the page of the
  household's own Mac, whose model the household installed, and nothing passes between one household and another. The notes
  say so. If Apple applies 4.7.1 all the same, what it asks is a way to filter, a way to report and a timely answer: the
  support address is the way to report, and the plan stops there to be amended before anything is built.
- **2.5.5.** The app reaches the Mac by its `.local` name, and the first code carries an IPv4 address of the home network.
  Apple's test network cannot reach a home's Mac in any case. Nothing is changed for it; it is a risk if a reviewer installs
  Auster on a network without IPv4.
- **What Apple asks of apps that chat with a model:** besides 4.7 and 1.2, only 5.1.2(i)'s sentence on third-party AI was
  found in the guidelines as published on 2026-12-14, and the age rating's questions have none about AI (section 8). The
  guidelines' last 14,000 characters (after 5.2.5) were not read: **unverified** there.

## 7. Privacy

**What is true, read in the code at `ad21d96`:**
- The app has no network code of its own (`phone/Auster/`: SwiftUI, UIKit, WebKit, AVFoundation, CryptoKit, Security,
  Foundation, Observation; `Network` in test builds only). Everything goes through two web views.
- The chat's view is kept to one address, the paired Mac's, by a content rule added before the first load (`Chat.swift`,
  `rule`), and accepts that Mac's key alone (`Code.swift`, `answer`). The first code's view opens one page, on the home
  network, and stores nothing (`First.swift`).
- **What leaves the device:** what a person types and attaches goes to their own Mac, encrypted, on the home network. A link
  they tap opens in the device's browser. A conversation they export goes where the share sheet sends it. An email to support
  goes by their own mail app. Nothing goes to the developer or to anyone else.
- **What stays on the device:** the Mac's name, port and key fingerprint in the app's settings (`UserDefaults`, key `mac`);
  the credential and the conversations in the web view's store, left out of the device's backup (PD4); an exported file until
  it is handed on. Deleting the app deletes all of it.
- The camera reads codes and keeps no picture (`Camera.swift`). A photo or video is taken only from the page's attachment menu.

**The store's privacy label:** "No, we do not collect data from this app". Apple's meaning of collect is "transmitting data off
the device in a way that allows you and/or your third-party partners to access it"; the developer can reach nothing the app
sends. An email to support is sent from the person's mail app, outside the app. Whether Apple counts that as the app's
"Customer Support" data is **unverified**; if it does, that one type is declared, not linked to tracking.

**The privacy manifest,** `PrivacyInfo.xcprivacy` at the root of the app: no tracking, no tracking domains, no collected data
types, and one required-reason API, `NSPrivacyAccessedAPICategoryUserDefaults` with reason `CA92.1` ("to read and write
information that is only accessible to the app itself"). The app reads no file's dates, no disk space and no boot time; a test
holds that to be so (section 14). Since 2024-05-01 App Store Connect refuses an upload that uses such an API without its reason.

**The privacy page,** `/privacy/` on auster.build, built from this repo like the other pages (`site.md`) and deployed from the
website's repository. It states what the list above states, in plain words, and besides: that Apple, as for any app from its
store, knows of the download, and gives the developer counts and, from people who agreed to share with developers, crash
reports without names; that nothing is collected from anyone, children included; that there is nothing held to delete, and
how to remove what is on the device (delete the app) and the device from the Mac (`auster device revoke`); what happens to
an email to support (Help's own section); who the developer is and how to write to it; and a link to What leaves the Mac for
the Mac's side. Its sentences join `site.md`'s section 9 as obligations, so T148 holds them.

**Support.** The store's Support URL must lead to real contact details (Apple's Platform version information page): `https://auster.build/help/`, which carries
`support@auster.build` once SD6's addresses take mail (`SPEC.md`, item 5).

## 8. The age rating

Apple's questionnaire leads to 4+, 9+, 13+, 16+ or 18+ on iOS 26 and later, and to 4+, 9+, 12+ or 17+ on older systems.
Children under 13 use the app in the owner's household (PD2), so a rating above 9+ would stand in their way.

**Auster's answers, each as the app is:**

| Question | Answer | Why |
|---|---|---|
| Parental controls, age assurance | No | The app has neither; accounts are made at the Mac |
| Unrestricted web access ("navigate to any webpage within the app") | No | The page is kept to the Mac; a link opens in the device's browser, under the device's own restrictions (section 7) |
| User-generated content, social media, messaging and chat, shared location, advertising | No | Each is about people reaching one another, or paid promotion; no one reaches anyone through Auster |
| Every content question (profanity, horror, alcohol, medical, sexual, violence, gambling, contests, loot boxes) | None | The app carries no content |
| Made for Kids | Not applicable | The Kids Category's rules cannot be left once chosen; the listing does not say the app is for children |

**That leads to 4+.** The one judgment in it: a model can write about medicine, violence or sex when asked, and the app shows
what the household's own Mac answers. Read on the store on 2026-12-14: ChatGPT declares such content as infrequent and is
rated 12+ on the older scale; Claude is 17+; of twelve clients for a person's own model server found by one search, nine are
4+. The questionnaire asks what the app includes, and the app includes no model. The notes for review say this plainly. If Apple
holds that the answers shown count, "infrequent" medical or mature content leads to 13+.

**If it ends above a child's limit:** with the new parental controls of iOS and iPadOS 27, a child asks, the request goes to a
parent's Messages, and the parent approves an exception for that app (Apple's support article 125399, published 2026-10-26).
On an older system no such way was read; a child's older iPad would then be without the app. The rating is the owner's to
answer in App Store Connect (AS3).

## 9. Encryption

The app's encryption is the system's: HTTPS in WebKit, and a SHA-256 of the Mac's key by CryptoKit. For an app that "uses
encryption limited to that within the Apple operating system", Apple asks for "No documentation required in App Store Connect." So
`ITSAppUsesNonExemptEncryption` is set to `NO` in `phone/Info.plist`, and App Store Connect does not ask at each upload.
Apple's page adds that an app using exempt encryption "might alternatively be required to submit a year-end
self-classification report to the U.S. government". Whether that applies is the owner's LLC's to settle with whoever advises
it; nothing in this plan depends on it.

## 10. The EU's trader rule, and the countries

- Every developer declares in App Store Connect whether it is a trader under the EU's Digital Services Act, "even if you
  don't distribute apps in the EU". Apple does not decide it: "You must assess whether you're a trader", and "if you have a
  legal status associated with a business activity, that would suggest you may be a trader".
- **A trader's details are public** on the app's page in the 27 EU countries: for an organization, "the address associated
  with your D-U-N-S Number will automatically display", with a phone number and an email address, each verified. Since
  2025-02-17 an app without a verified status is removed from the store in the EU.
- A developer that offers no app in the EU's stores is "not acting as a trader on the App Store".
- Countries are chosen before the first submission and can be changed "at any time", with effect within a day. A country
  taken away keeps the app updated for those who have it.

**The owner's (AS4):** the status itself, and the countries. Recommended: the United States alone at first, which is where the
owner's LLC is and whose rules this plan has read for; the EU once the owner has settled the trader question and has an
address and a phone number that can be public; other countries as the owner chooses. China mainland asks some apps for a
filing number (Apple's App information page); which apps was not read: **unverified**, and left out for now.

## 11. The store's page

| Field | Proposed | Apple's rule |
|---|---|---|
| Name | **Auster** | 2 to 30 characters; one app per name. A search of the US store on 2026-12-14 found no app of that exact name (the nearest: "Auster Next", "AusterMessaging", "Austere"). Only making the app's record tells whether it is free (AS5) |
| Subtitle | "Chat with the AI on your Mac" (28 characters) | At most 30; no claim that cannot be checked |
| Category | Productivity, with Utilities second | The owner's choice |
| Price | Free, with nothing to buy | |
| Description | What it is; that it needs Auster on an Apple Silicon Mac at home, set up at auster.build; that questions and answers stay between the device and that Mac | At most 4,000 characters; required |
| Keywords | The owner's, at most 100 bytes | No other app's or company's name |
| Support URL | `https://auster.build/help/` | Required |
| Privacy Policy URL | `https://auster.build/privacy/` | Required |
| Marketing URL | None (section 6) | Optional |
| Copyright | The year and the owner's LLC | Required |
| Screenshots | iPhone and 13-inch iPad, of the chat with an answer on screen, taken by tool (section 12) | At least one for each; PNG or JPEG with no transparency; in one of the sizes Apple lists |
| Accessibility labels | None at 1.0 | Voluntary for now; each one claimed must hold for every common task |

**What the store shows as the developer** is the owner's LLC: a company can "set your developer name" when it adds its first
app. That name becomes public with the app; until then tracked files do not hold it. The words of the listing are the owner's
to approve; the final ones are recorded in this plan's header once it is built.

**From April 2027** an app built with the iOS 27.1 SDK or later also needs screenshots of both displays of the iPhone Duo
(Apple's Screenshot specifications). Xcode on the development Mac is 27.2. A first submission before then needs none.

## 12. What changes in the code

**The app (`phone/`):**
1. The bar, Settings, Profile, Pair again, Email support and the friendly names (section 5).
2. `phone/Info.plist`: `ITSAppUsesNonExemptEncryption` false; the camera's sentence becomes "To read the codes on your Mac's
   screen, and to take a photo or video you add to a chat.", since the page's attachment menu uses the camera too.
3. `PrivacyInfo.xcprivacy`, in the app's target (section 7).
4. A second target for tests that press buttons, with Apple's accessibility audit (section 14).
5. **`phone/store`,** a script beside `phone/install`: `pictures DIR MODEL` takes the store's screenshots in the simulator,
   on an iPhone and a 13-inch iPad of the sizes Apple accepts, the app paired with the engine's own page and a real model as
   `phone/test --page` does, with a fixed made-up question; `upload` archives the Release app signed by the LLC's team,
   checks it (the identifier, the version, no test way, the manifest, the plist's keys) and sends it to App Store Connect.
   The iPad of `phone/test --look` is a 9th-generation one, whose pictures are not a size Apple takes.

**The Mac:**
6. The front door's new path, the names' default and the command that renames (section 5), with `docs/api.md`.
7. The trust page's link (`phone-app.md`, section 8, change 1), to the address App Store Connect gives the app once its
   record is made. It is merged only once the app is live in the store: until then the page is as it is today.

**The site:**
8. `/privacy/` (section 7); the store's link on Phones and iPads; and T147's list of addresses a page may link to, which
   gains the app's one address in the store.

## 13. Signing and upload, and whose step each is

- **Signing.** Xcode signs the archive with the LLC's team as `phone/install` does today, by `-allowProvisioningUpdates` and
  the account in Xcode's settings; `xcodebuild` then makes what it needs: "profiles, app IDs, and certificates" (its own
  help, Xcode 27.2). A distribution certificate is made that way or by the owner in Xcode. **Never the personal team**
  (`phone-app.md`, section 9).
- **Upload.** Apple lists Xcode, `altool`, Transporter and the App Store Connect API. Proposed: `xcodebuild -exportArchive`
  with an options file that names App Store Connect as the destination, under the account Xcode is signed in to, so no key is
  made. That this uploads without a key is **unverified** until it is run (measured in step 4 below).
- **If a key is needed (AS6):** a team key of App Store Connect's API with the Developer role, which may upload builds and
  cannot sign agreements. The Account Holder asks for API access and makes the key; it "can only be downloaded once". Its text,
  its id and the issuer's id go in `.env`, which the repo never tracks; a run writes the key to a file of mode 0600 in its own
  temporary folder and deletes it; no command prints any of the three. Which role makes a distribution certificate by key was
  not readable on Apple's roles page: **unverified**.
- **The owner's steps, every one:** each sign-in; Apple's agreements; the app's record; the trader status; the privacy
  answers and their "Publish"; the age rating; price and countries; the listing's words; the appointment with App Review;
  pressing submit; answering App Review; releasing the approved app. Claude drafts the words and prepares the build and the
  pictures.
- **Version and build.** The version is 1.0 (`MARKETING_VERSION`); the build number rises with each upload. The bundle's
  identifier, `local.auster.mobile` (PD5), cannot be changed once a build is uploaded (Apple's App information page).
- **Apple's present floor** is Xcode 26 and the iOS 26 SDK for uploads, and iOS 13 as the oldest system an app may target.
  The app targets iOS 17.

**The order.**

*Now, before v0.2.0, the owner's alone, and none of it code* (each can wait without harm; the first two shorten what follows):
- Make the app's record: the name, the identifier, a SKU, English. It shows whether "Auster" is free and gives the address the
  trust page needs. Whether a record with no build keeps its name for good was not read: **unverified** (AS5).
- Ask for an App Review appointment, with section 4's question and section 8's.
- Settle AS3, AS4 and AS11 at leisure.

*After v0.2.0, with auster.build launched and Help live (`SPEC.md`, items 5 to 7):*
1. This plan checked, and Apple's pages read again if four weeks have passed.
2. The bar looked at in the simulator over the engine's page (AS9), then section 12 built, each test and mutant with it.
3. The whole of `phone/test` run once on the oldest iOS simulator Xcode offers at or above 17. If it cannot be run there, the
   app's minimum is raised to the oldest system it was run on, and the listing says that system.
4. `phone/store pictures`, then `phone/store upload` once, to learn whether it needs a key.
5. The privacy page deployed by the owner, and the outside check green.
6. One short session at the devices: the store's build on the owner's iPhone and iPad, the settings looked at, and the video.
7. The owner fills in App Store Connect and submits, choosing to release by hand.
8. Review. A rejection is answered in App Store Connect first; what it asks is weighed as `CLAUDE.md` weighs a gate.
9. Approved: the owner releases the app; the store's page is seen to load; then the trust page's link is merged and goes out
   in Auster's next release on the owner's word, and Phones and iPads gains the link.
10. The ease check's first steps, once, from the Camera on (section 16, criterion 9).

## 14. Tests

**In `phone/test`,** as its other tests are (the committed front door, the simulator), each mutant seen red:

| Test | Passes when | Mutants |
|---|---|---|
| Settings | From the chat, the bar's button opens the sheet; each row is there; closing it leaves the chat as it was, the page not loaded again and what was typed still there | the sheet loading the page again |
| No Mac yet | On a fresh app the Scan screen's About opens the sheet with its words for someone without a Mac, and without Profile or Pair again | Profile shown with no Mac |
| Profile | It shows the account's and the device's names as the test Mac has them, and the Mac's name; with two accounts on the test Mac, a device of one never shows the other's name; revoked while the sheet is open, the app shows Pair again's screen, not an old profile | another account's label shown; the profile kept after a 401 |
| Pair again | It opens the scan with Back to the chat. A code for the same account: the Mac holds one device, the same, and the chat opens. A code for another account, after the page's yes: the Mac holds the new device and not the old. Another Mac's code, after Go on: the old cookie is never sent to either Mac again | the old device left on the Mac; the old cookie kept |
| Email | The address the app hands to the system is `mailto:support@auster.build` with the subject and exactly the three lines; it holds neither the Mac's name, the account's, the device's, nor any text of the page; with no mail app the address is shown | the Mac's name added to the message; another address |
| Friendly names | The bar shows the label the test Mac gives for its build, and "Quick"; the label changed at the test Mac shows after the app comes to the front, with no new build and no new pairing; a Mac that answers 404 on the new path (an older Auster) shows no name and still chats | the build's id shown for its label; the label kept after it changed; an older Mac refused |
| Links | Help and Privacy are handed to the device's browser at auster.build's addresses and are never loaded in either web view | a link loaded in the app |
| The plist | In the Release build: the encryption key false; the camera's new sentence; the name "Auster" | the key left out; the old sentence |
| The manifest | The Release app holds `PrivacyInfo.xcprivacy` at its root, which parses, with tracking false, no collected type, and `UserDefaults` with `CA92.1` alone; and `phone/Auster/` uses no other required-reason API by name (file dates, disk space, boot time, keyboards) | the file left out of the target; `systemUptime` used in the source with no reason declared |
| Buttons | In a UI test (XCUITest), every button of the app's own, on every screen of its own, is found by its name and pressed, and what it does is seen | one button's action emptied; one button removed |
| Apple's audit | `performAccessibilityAudit` passes on each of the app's own screens, light, dark and at the largest text | a button left without a name; a text given too little contrast |
| Store pictures | `phone/store pictures` leaves at least one picture for the iPhone and one for the 13-inch iPad, each of a size Apple lists and with no transparency; the pictures looked at | the 9th-generation iPad used |
| The archive | `phone/store upload`, told to stop before sending, refuses a personal team, a build with a test way in it, and a version or identifier other than the ones named | the test ways left in; the personal team taken |

**Kept small on purpose:** the UI tests cover the app's own screens. The chat page is the engine's, and the audit's reach into
a web view was not read.

**In the Mac's suite (`tests/run.sh`),** numbered when built:
- The new path: its answer for a device; a 401 without a credential; the label from `door/names/`, and the default when none
  is there; the label changed by the command and the next answer carrying it; `/v1/models` still naming the recipe's public
  id. Mutants: the label keyed in place of the id; the default written over a household's own name; the path open without a
  credential.
- The trust page (`phone-app.md`, section 8): on an iPhone and an iPad, the iPad that calls itself a Mac included, "Get the
  Auster app" is first in every state and leads to the store's address; other devices see what they see today. One mutant for
  each state that leaves the link out.
- The site: `/privacy/` built and linked from the footer; its obligations held by T148; T147 passing the store's one address
  and no other at `apps.apple.com`. Mutants: a privacy sentence removed; another address at Apple's let through.

**By hand, once:** the settings on the owner's two devices; the video; the upload; and criterion 9.

## 15. Rollback

- Before release: a build is replaced by the next upload, and a submission can be withdrawn.
- After release: a bad version is followed by a fixed one through review; the app can be taken out of every country within a
  day, and those who have it keep it. The browser's way stays throughout (`phone-app.md`, section 12).
- The trust page's link goes out only after the app is live. If the app leaves the store, the next Auster release takes the
  link out again.
- The new path is an addition; an app that meets an older Mac shows no friendly name and works (section 14).

## 16. Exit criteria

1. This plan checked and its fixes folded, before anything is built.
2. The owner's decisions of section 17 made, AS2's appointment held or declined.
3. Section 14's tests pass, each mutant seen red; `tests/run.sh` and `phone/test` whole are green, the latter also on the
   oldest iOS it claims.
4. The native parts are in the app and seen on the owner's iPhone and iPad: the bar, Settings, Profile, Pair again, Email
   support, and the friendly names for the model and the thinking level.
5. `/privacy/` and `/help/` are live at auster.build, with the outside check green.
6. The store's record is complete: the privacy answers published, the age rating, the trader status, price, countries, the
   listing with its pictures, the notes and the video.
7. A build uploaded by `phone/store` is accepted by App Store Connect with no warning about the manifest or encryption.
8. Apple approves, and the owner releases the app.
9. **From the Camera on:** a device that has never had the app reads the Mac's first code with its Camera, follows "Get the
   Auster app" to the store, installs, and reaches the chat, counted as `phone-app.md`, section 4, counts it. Run once, on a
   Mac with the released Auster that carries the link.
10. `phone-app.md`'s and this plan's headers turned to say what was built, with the notes and the listing as submitted; `SPEC.md` updated.

## 17. The owner's decisions

| | Question | State |
|---|---|---|
| AS1 | Native parts beyond the web page | **Decided 2026-12-14:** "For the not just being a web wrapper we should gussy up the interface a bit. Add a settings menu with a re-pair option, email support, view profile and separately friendly names for models and thinking levels". Built with the App Store work, after v0.2.0 (section 5) |
| AS2 | How Apple's reviewer sees the app work | **Open. Recommended:** a video and notes, an appointment with App Review first, a demonstration only if Apple asks (section 4) |
| AS3 | The age rating's answers | **Open. Recommended:** as section 8's table, which leads to 4+, with the notes saying that the model is the household's own |
| AS4 | Trader status, and the countries | **Open.** The status is the owner's LLC's to assess. Recommended for the countries: the United States first, the EU when the status and a public address are settled (section 10) |
| AS5 | The record made now; the name if "Auster" is taken; the subtitle, the category and the developer's name as shown | **Open. Recommended:** make the record now; the rest as section 11. A second name is the owner's to give if the first is refused |
| AS6 | An App Store Connect API key | **Open. Recommended:** none for now, with Xcode's own sign-in; one team key with the Developer role, in `.env`, only if the upload proves to need it |
| AS7 | Conversations and the credential left out of the device's backup (PD4, "Looked at again before the App Store") | **Open. Recommended:** unchanged. A new phone pairs again and starts without conversations until history is kept on the Mac (`SPEC.md`, Next, 12); the privacy page states it |
| AS8 | The tests that press buttons, and Apple's audit (`phone-app.md`, section 12) | **Open. Recommended:** kept, and small: the app's own screens only. The new native screens are where a button can be there and do nothing |
| AS9 | A bar over the chat, or one floating button | **Open. Recommended:** the bar, since it is where the friendly names show; decided after one look in the simulator over the engine's own page, which has a header of its own |
| AS10 | A way for a device to remove itself from a Mac it leaves | **Open. Recommended:** not for 1.0. No working credential is left either way; what is left is a dead record on the old Mac until it is revoked there. It would be a change to the API |
| AS11 | The default friendly names of the two builds' models | **Open.** Recommended: the publisher's own short names for each, with no file name or size code; a name of Auster's own would hide whose model it is |
| AS12 | Submitting while auster.build's home page calls Auster on the Mac "an alpha" | **Open. Recommended:** submit, with no Marketing URL and the notes saying the app is a finished 1.0. The risk is a question from the reviewer under 2.2 |
| AS13 | The button beside the trust page's link that opens the app at the same code (`SPEC.md`, "After v0.2.0") | **Open. Recommended:** after the store. It gives the app a second way in for a code, which wants its own look at safety, and Apple asks for nothing like it |

## 18. After the App Store, and not in this plan

- A button on the trust page that opens the app at the same code, by a scheme of the app's own (AS13).
- The person's other devices in the profile, and a device removing itself, each an addition to the front door's API.
- Choosing a thinking level in the app, once a build's levels are measured (`docs/concepts/answer-quality.md`).
- The store's accessibility labels, once each is checked on every common task.
- Screenshots for the iPhone Duo, before April 2027.
- More countries, and the listing in other languages.

Not in this plan: the Mac App Store (`app.md`); TestFlight (`phone-app.md`, section 10); a chat of the app's own; Android.

## 19. Not verified

- How Home Assistant, Jellyfin and Nextcloud satisfied Apple's reviewer: nothing citable was found (section 4).
- Apple's guidelines after 5.2.5, and whether they hold a "last updated" date: not read.
- Whether a record with no build keeps its name; the size and kinds of attachment App Review takes, so where the video goes.
- Whether `xcodebuild -exportArchive` uploads under Xcode's sign-in without a key, and which role a key needs to make a
  distribution certificate.
- Whether an email to support counts as "Customer Support" data on the privacy label.
- Whether a free app needs any agreement beyond the one the Account Holder signs in App Store Connect's Business section.
- The year-end self-classification report for encryption; which apps need a filing number in China mainland; and laws of
  US states on app stores and age, of which nothing was read on Apple's pages.
- What Apple's audit sees inside a web view; which old iOS simulators Xcode 27.2 offers.
- How a child on a system older than iOS 27 gets an app rated above their limit.
- Every design claim of section 5 about `common/auster`'s install and update writing a default name: read in outline only,
  for `check it` to verify.

## Sources

Apple, read 2026-12-14: App Review Guidelines (`developer.apple.com/app-store/review/guidelines/`, to 5.2.5); App Review
(`/distribute/app-review/`); App Review help: "Provide information for a complete review", "Request a one-on-one App Review
appointment"; App Store Connect Help: "Age ratings values and definitions", "Set an app age rating", "App information",
"Platform version information", "Screenshot specifications", "Add a new app", "Upload builds", "App Store Connect API",
"Role permissions", "Manage app privacy", "Manage availability for your app on the App Store", "Manage European Union Digital
Services Act trader requirements", "Export compliance documentation for encryption", "Overview of Accessibility Nutrition
Labels"; "App privacy details on the App Store" (`/app-store/app-privacy-details/`); "Upcoming requirements"
(`/news/upcoming-requirements/`); developer documentation: "Privacy manifest files", "Adding a privacy manifest to your app or
third-party SDK", "Describing use of required reason API", `NSPrivacyAccessedAPIType`, `NSPrivacyAccessedAPITypeReasons`,
"Complying with Encryption Export Regulations", `performAccessibilityAudit(for:_:)` (iOS 17 and later); Apple's support
article 125399; Apple's developer forums, thread 815919; `xcodebuild -help` of Xcode 27.2. The store's public record of each
app named, by Apple's search and lookup service.

Others, read 2026-12-14: `home-assistant/iOS` at `57f81f1` (`fastlane/`, `Sources/App/Onboarding/Steps/Servers/`); Home
Assistant's community forum, thread 1004385; Jellyfin's forum, "iOS app not connecting to local server", as a search showed it.

## Review log

| Date | Pass | Lenses | Method | Verified against | Verdict |
|---|---|---|---|---|---|
| | | | | | Not yet checked |

Key paths: `phone/` (`Auster/`, `Info.plist`, `Auster.xcodeproj`, `test`, `install`), `door/` (`routes.go`, `pages.go`,
`trust.js`, `records.go`), `docs/api.md`, `common/auster` (`au_cmd_pair`, the `device` commands), `common/registry-lib.js`,
`recipes/household-assistant/`, `site/` (`pages.tsv`, `pages/`), `tests/t147-site-elsewhere.sh`,
`tests/t148-site-obligations.sh`, `docs/plans/phone-app.md`, `docs/plans/site.md`.
