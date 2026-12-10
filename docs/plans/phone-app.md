# The Auster app for iPhone and iPad

> **Status: drafted 2026-12-09, not yet checked.** It is the plan that `front-door.md`, section 6a, names. The owner put it
> ahead of v0.2.0 on 2026-12-09 ("Yes, go to the app"; `front-door.md`, section 1): v0.2.0 waits until the app passes its
> ease check. Nothing is built. Tracking: `SPEC.md`, Next, item 10. Code is cited as it stands at `459307b`.

## 1. Why, and what decides

Adding an iPhone took about ten actions and two traps in v0.1 (`docs/phase-2.md`, section 16). Through the browser the
front door needs fifteen actions of iOS's own before a device trusts the Mac. A throwaway app needed none of them (M9,
`docs/phase-4.md`): 1.7 s from the first code to the chat page, and one question from iOS, about the camera.

**What decides is the ease check** (section 12, criterion 5): someone in the household other than the owner adds an iPhone
and an iPad from what the screens say, in fewer than ten actions each, with nothing typed on the device and no trap. An app
that passes every test and fails this is not released.

## 2. What it is

One app for iPhone and iPad, as thin as it can be. It reads the codes `auster pair` shows, keeps which Mac it belongs to,
and shows that Mac's chat page. The chat page stays the engine's own, so the app has no chat of its own to build or keep.

What the app adds to a browser:
- it accepts the Mac's key from the code, so nothing is installed in Settings;
- it says in plain words why the Mac can't be reached, which a browser does not;
- its page can reach the Mac and nothing else (section 6).

It has no account, no server of the project's, no figures sent anywhere, and no push messages.

## 3. What is known, and what is measured first

**Known:** M9's results (`docs/phase-4.md`), on iOS 27.2.1 on one iPhone. The server needed no change.

**Read on 2026-12-09, not measured:**
- **Parental controls reach into apps.** WebKit asks iOS's filter about every `http` and `https` page wherever a web view
  shows it, when the device is restricted, and its source makes no exception for names on the home network
  (`ParentalControlsContentFilter.mm`, `canHandleResponse`, WebKit's `main`). On iOS and iPadOS 27 Ask to Browse is on by
  default for a child under 13 (Apple's support article 127512): each new website needs a parent's yes, which can be given
  on the child's device with the Screen Time passcode. What iOS's filter says about a `.local` name is not public.
- **A web view deletes what a page stored** after 7 days of use without a tap or a key on that page (WebKit's tracking
  prevention, on in every app's web view since iOS 14). The conversations are such data. Someone who uses the page taps it,
  so this should not be met; the page also asks for storage that is kept (`navigator.storage.persist`).
- **The page calls things a web view leaves to the app** (the page's source at `b12359`): `alert` in its settings, links that
  open a new window, and downloads for exporting conversations. An app that does nothing about them leaves dead buttons.

| | Measured | Where | Decides |
|---|---|---|---|
| PM1 | A child's iPad with the family's own restrictions: the trust code opened with its Camera, in Safari. Is the page shown, is a parent asked, can the parent say yes there and then, and does it hold for the `.local` name? Then the app, if the iPad lets a test build on | A child's iPad, a few minutes | Whether the web view will do for children. If a parent's yes is needed once, the app says so before it happens. If there is no way through, the plan stops and is reworked (section 14) |
| PM2 | Photo and file attachments, a video taken from the same menu, an answer interrupted by locking the device and coming back, the keyboard over the page | The owner's iPhone and iPad | Section 6's permissions and the page's fit |
| PM3 | The rule that keeps the page to the Mac: the page works whole, and a request elsewhere is refused | By tool | Section 6 |
| PM4 | Whether leaving the page's data out of the device's backup holds once WebKit has written it | By tool, then one device | PD4 |
| PM5 | Whether the page's request for kept storage is granted | By tool | Whether the 7-day rule needs more than a sentence |

PM1 comes first, since it is the one that could change the design.

## 4. Adding a device, counted

`auster pair` is unchanged: the first code, then the second when the first has done its work.

1. At the Mac: `auster pair`.
2. On the device: the Camera, pointed at the code.
3. Its banner tapped. The page that opens says **Get the Auster app**, first.
4. That tapped, then the App Store's own steps: Get (5), Face ID or the passcode (6), Open (7).
8. The app opens on its camera; iOS asks; Allow.
9. Pointed at the Mac's screen. It reads the first code, the Mac shows the second by itself, and the app reads that too
   while the device is still held up. The chat page opens.

**Nine actions, one under the bar, by this count.** From TestFlight there are more, since TestFlight is itself an app to
install and has a page to accept; those are not in a household's way once the app is in the App Store (PD1). A device that
has the app already takes three: `auster pair`, the app, pointing.

The first code serves both: read by the Camera it leads to the app, read by the app it starts the pairing. `auster pair`
waits 30 minutes for a device (`AU_PAIR_LIMIT`), so the same code is still there after the install.

## 5. The screens, and their words

Four screens of the app's own. Everything else is the chat page, edge to edge, with no bar around it.

| Screen | When | Words |
|---|---|---|
| Scan | First opening, and from the others | "Point this iPhone at the code on the Mac's screen." Under it: "No code there? On the Mac, open Terminal and run `auster pair`." After the first code: "Got it. Keep pointing: a second code is coming." |
| No camera | The camera was refused | "Auster needs the camera to read the Mac's code." Button: Open Settings |
| Can't reach the Mac | The page did not load: no such name, no answer, no network | "Can't reach your Mac." Then: "It may be off, or this iPhone may not be on the home network. If a VPN is on, turn it off at home." The app tries again by itself. Buttons: Try again, Scan a new code |
| Pair again | The Mac refused the device, or showed another key | Refused: "This iPhone isn't paired with your Mac any more. Ask whoever runs the Mac to run `auster pair`, then scan the code." Another key: "This isn't the Mac this iPhone was paired with. If Auster was installed again, scan a new code. If not, ask whoever runs the Mac first." Button: Scan the code |

"iPad" stands for "iPhone" on an iPad. When the front door answers but the engine does not (502), the third screen says
"Auster is starting on your Mac." instead, and tries again.

**A code from another Mac,** read while paired: "This code is from another Mac, or Auster was installed again. Use it from
now on?" Use it, or Cancel. Nothing stored is deleted.

**Getting to the camera when all is well,** to pair for another person: a long press on the icon, Scan a code. Nothing on
the chat page is given up for it.

The pairing page's own words (`door/pair.js`: used, unknown, another account) are shown as they are: once the second code
is read, the app shows the page, not the camera. Words for a browser in them ("This browser is already paired") become
words for a device.

The look: the system's own fonts, colors and buttons, light and dark, at every text size, read by VoiceOver; the icon from
`docs/brand/app-icon/`.

## 6. How it works

- **The codes** are read as `docs/api.md`, sections 3 and 4, writes them, matched whole; an address that is not a private
  one is refused. Anything else the camera sees is passed over without a word.
- **The first code** is opened in a web view of its own that stores nothing and is never shown. The trust page's script
  makes its request to the Mac over HTTPS, the app accepts the Mac's key, and the Mac moves on. The code holds neither the
  Mac's name nor the HTTPS port, so the page is what knows them. It comes over plain HTTP and could be replaced by someone
  on the network, which is why it shares nothing with the chat's web view and is never seen.
- **The second code** is opened in the chat's web view, where the pairing page posts it and the cookie is set. Its
  fingerprint must be the first code's.
- **The key.** The app answers every certificate question itself: the key whose fingerprint the code carried, and no other.
  A renewed certificate keeps its key (`front-door.md`, FD4).
- **No network code of its own.** Everything goes through the web view, so iOS does not ask about the local network (M9).
- **The page is kept to the Mac:** a content rule refuses every request that is not to the Mac's own HTTPS address (PM3). So
  a picture address written into an answer cannot carry a conversation out. It also means pictures from the web do not show.
- **Links** to elsewhere open in the device's browser when tapped. **`alert`, `confirm` and `prompt`** are shown as iOS's own.
  **A download** goes to the share sheet.
- **What is kept:** the Mac's address, name and fingerprint in the app's settings; the credential as the page's cookie and the
  conversations as the page's data, in the web view's store. `front-door.md`, section 6a, named the Keychain for the
  credential. This plan does not use it: what is in the Keychain stays when the app is deleted, and a deleted app should
  leave nothing that opens the Mac (PD3).
- **Coming back.** The page picks up an answer that went on without it (kept answers, `docs/api.md`, section 6). If iOS ended
  the page's process meanwhile, the app loads it again.
- **One Mac.** A second household or an office waits (section 14).
- **iOS and iPadOS 17 and later,** as M9 was built.

**A Mac given a new name** has a new address, so the app can't find it and says so; scanning a new code pairs it again, and
the conversations kept under the old name are no longer shown. It is the same in a browser.

## 7. What it protects, and what it does not

- Someone on the home network can't read or change what passes, nor stand in for the Mac: the key came by the Mac's screen.
- They can replace the first, plain page. In a browser that could send a person to another app in the App Store; the page
  names Auster, and so does the store. In the app it can do no more than fail to move the Mac on.
- A person shown a false code by someone in the room, who then says yes to another Mac, gives that Mac the conversations
  stored under the same name. The question says what it is.
- A lost device is revoked at the Mac (`auster device revoke`). What is on it is as safe as its passcode.

## 8. What changes on the Mac

1. **The trust page,** on an iPhone or iPad: "Get the Auster app" first, with what to do after ("Open it and point it at the
   same code"), and the steps in Settings folded under "Without the app". Other devices see what they see today. The link is
   fixed in `door/pages.go` once the app has one.
2. **`auster pair`'s words** for both codes say the app as well as the Camera.
3. **The Web Clip** leaves the profile, with T175's assertions on it and `docs/api.md`'s mention (`front-door.md`, section 16,
   criterion 5).
4. **The pairing page's words,** as in section 5.

Nothing in the API changes. 1 waits for the link; 2 to 4 can be built at once.

## 9. Where it lives, and how it is built

- **Source in this repo, in `phone/`,** in Swift, with Apple's own frameworks and nothing else. It starts from M9's
  `scripts/phase-4/app/`, which is removed once `phone/` has replaced it. Households' Macs receive the folder with the tagged
  tree and never use it.
- **No team, certificate or device name in the repo.** The team is given on the command line when building.
- **The identifier is permanent** once the app is in Apple's hands, and stays clear of any domain, as the Mac app's does
  (`app.md`, section 12): `local.auster.mobile` is proposed (PD5). **It is never signed with the owner's personal team.**
  Developers report that an identifier once registered to a personal team could not then be used by their paid account
  (Apple's developer forums, threads 80294, 107350 and 843925). Test builds use `local.auster.mobile.test`.
- **Versions** are the app's own, from 1.0. It says which API version it knows (`Auster-API-Version`), and a Mac that answers
  with another gets: "Update the Auster app."

## 10. Getting it onto devices

| Stage | Who | Limits (Apple's pages, read 2026-12-09) |
|---|---|---|
| **1. Now: the owner's personal team,** as for M9 | The owner's iPhone and iPad, and a child's iPad if it allows it | A build opens for 7 days, then is installed again from the Mac; 3 devices; 3 such apps on each. Developer Mode, and the developer trusted in Settings |
| **2. The LLC's account, registered devices** | The household, children included | 100 iPhones and 100 iPads a year, each registered by its identifier |
| **3. TestFlight** | Testers | No one under 13 (TestFlight's terms). Apple reviews the first build given to testers outside the team |
| **4. The App Store** | Anyone | Apple's review |

**Apple's review is the risk in 3 and 4,** for two reasons in its guidelines. An app must be more than "a repackaged website"
(4.2): the camera pairing, the app's own screens and the Mac's key are the answer to that, and it may not be enough. And the
reviewer must be able to use it (2.1), with no Mac running Auster: that takes a demonstration built into the app, agreed with
Apple beforehand, or another way Apple accepts. Neither is designed here. They are taken up once the app works on the
owner's devices, before anything is sent to Apple. Also needed by then: a privacy page (nothing is collected), the privacy
manifest, and the developer's name, which the store shows.

## 11. Tests

**By tool, in `phone/test`,** which needs Xcode, so it is apart from `tests/run.sh`. It runs the app in Apple's simulator
against the committed front door and the real `auster pair`, as `m9.sh` does, with the codes handed over in place of the
camera in test builds only. Each mutant is seen red.

| Test | Passes when | Mutants |
|---|---|---|
| Codes | Both kinds read; a public address, another path, a longer string, another scheme passed over | the address not checked; a match of part of the string |
| Pairing | Both codes to the chat page, `whoami` naming the device as an iPhone or iPad | the second code's fingerprint not compared |
| The key | Another key refused with section 5's words; no pin, refused | every certificate accepted |
| The first page | The trust page stores nothing the chat's web view can see | one store for both |
| Opened again | The chat page, with no scan | the Mac not kept |
| Each refusal | Revoked, another key, the engine down, no such name: each its own screen and words, and back by itself when the Mac is | a 401 shown as "Can't reach" |
| Kept to the Mac | The page whole; a picture and a `fetch` to another server on this Mac never arrive | the rule left out |
| The page's calls | `alert` shown; a link handed to the browser; an export reaching the share sheet | each handler left out |
| Another Mac's code | Asked first; Cancel changes nothing | replaced without asking |
| Test codes | A release build takes no code but the camera's | the test way in left in |
| The look | Each screen in light and dark, the largest text, both devices: Apple's accessibility audit clean, and the pictures looked at | |

**By hand, only what no tool reaches:** PM1, PM2, and the camera on the Mac's real codes.

The simulator for iOS 27 is not on the development Mac. It comes from Apple through Xcode and is several gigabytes (PD6).

## 12. Exit criteria

1. This plan checked (`check it`), its fixes folded, and PM1 answered, before the app is built past what PM1 itself needs.
2. Section 11's tests pass, each mutant seen red, and the Mac's own suite is green with section 8's changes.
3. The app on the owner's iPhone and iPad, paired with the development Mac, and PM2 answered.
4. A build given out as PD1 decides.
5. **The ease check.** Someone in the household other than the owner, with an iPhone and an iPad that have never had Auster,
   starts at the Mac and adds each from what the screens say alone. Fewer than ten actions each, counted as in section 4;
   nothing typed on the device but its own passcode; no choice that leads somewhere wrong; no help. Then both devices ask at
   once, one is revoked, the other's answer finishes, and the first one's screen says what happened. A screen recording on
   each device is the count's source.
6. The guide's Phones and iPads page is written for the app first (`front-door.md`, criterion 6).
7. This plan's header turned as-built. v0.2.0 can then go out on the owner's word.

**Rollback:** the app holds nothing the Mac needs. A bad build is replaced by the next; the browser's way stays throughout.

## 13. The owner's decisions

| | Question | Recommended |
|---|---|---|
| PD1 | What must the app have reached for v0.2.0 to go out? | **TestFlight,** with the ease check run on a TestFlight build and TestFlight's own steps counted apart. Waiting for the App Store puts v0.2.0 in the hands of Apple's review |
| PD2 | Children under 13, who may not use TestFlight | Their devices registered with the LLC's account until the app is in the App Store |
| PD3 | The credential in the web view's store, not the Keychain | Yes: deleting the app then removes everything |
| PD4 | Conversations in the device's own backup (iCloud's included) | **Left out:** what is asked stays on the device and the Mac. The cost: a new phone starts with none |
| PD5 | The permanent identifier | `local.auster.mobile` |
| PD6 | Apple's iOS 27 simulator on the development Mac | Yes: with it a tool tests nearly everything, and the owner's devices are needed once or twice |

## 14. Not in this plan

A chat of the app's own; more than one Mac; Siri, Shortcuts, widgets, the share sheet into Auster; notifications; use away
from home; Android; auster.chat (phase 7). **If PM1 finds no way through a child's restrictions,** the candidates are a chat
of the app's own, or the app fetching the page itself, which would bring iOS's question about the local network; either is a
different app, and is planned then.

## Review log

| Date | Pass | Lenses | Method | Verified against | Verdict |
|---|---|---|---|---|---|

Key paths: `docs/api.md`, `door/`, `common/auster` (`au_cmd_pair`, `au_code_show`), `scripts/phase-4/app/`,
`scripts/phase-4/m9.sh`.
