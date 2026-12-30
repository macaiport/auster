# The Auster app for iPhone and iPad

> **Status: Triple-checked 2026-12-09 — build-ready-with-fixes,** the fixes folded the same day (Review log). Apple's review is
> not designed yet (section 10). It is the plan that `front-door.md`, section 6a, names. The owner put it ahead of v0.2.0 on
> 2026-12-09 ("Yes, go to the app"; `front-door.md`, section 1): v0.2.0 waits until the app passes its ease check. **Changed 2026-12-17:**
> the check is made with the App Store's app, and v0.2.0 goes out before it (section 12, criterion 5; PD1).
> Tracking: `SPEC.md`, Next, item 10. Code is cited as it stands at `5af1720`.
>
> **🔧 As-built (2026-12-10): built, in Apple's simulator only.** All of sections 4 to 7 is in `phone/`, with the icon and Scan a code
> on it, and section 8's changes 2 to 4 are on the Mac. **Not yet on a real device:** the camera has read nothing, and nothing is known
> of a child's restrictions (PM1). Seen in the simulator with the engine's own page and a real model: pairing, a question answered, a
> link, the menu for attachments, an export, dark mode. Each button pressed once.
> Deviations: a button back to the chat and words for a second code from another Mac (section 5); "Open in new tab" opens in the app's own
> page (section 6); the tests call what a button does, not the button (section 11, "Cut for v0.2.0"). `phone/test`'s 17 tests pass on an
> iPhone 17 and a 9th-generation iPad, and each of its 45 mutants was seen red (since 2026-12-17, with `app-store.md`'s build: 30 tests and 99 mutants). **Verify against:** `phone/test`, `phone/Auster/`, T83, T175, T176, T189.
> **Section 8's change 1 built 2026-12-21,** with `app-store.md`'s item 9 (its header says how): it goes out once the store's page loads.
>
> **🔧 As-built (2026-12-27): the app's first store update, 1.0.1 (build 2), built in Apple's simulator, sent to App Store Connect 2026-12-30, not submitted.** Two things
> criterion 5's session found (`history.md`, section 10): **put down with the chat up,** the app keeps the page and its store running
> for 15 s, so that what the page sends on leaving reaches the Mac; and **on a device set to dark** nothing is white while a page
> loads (section 6, "Put down" and "Dark"). Measured there: a rename made with the network refused was on the Mac 7 s after the app was
> put down, and without the change only once the app was back; the brightest frame of three reloads and one opening fell from 252 of
> 255 to 12. Deviations from what that session's record named: the white was the engine's page more than the web view, so the app marks
> the page dark before it paints, as well as giving the web view a background; and the time is the app's own 15 s, not as long as iOS
> allows. **Not seen on a real device:** whether iOS lets the send finish there, which the simulator cannot show (it suspends nothing;
> section 6 says which half it does show). **And PM1's words:** the Blocked screen names the address a parent adds in Screen Time,
> the first code's or the chat's, with a button that copies it, and Try again after a first code's page was blocked begins the scan
> anew on a paired device too (section 5). **Not seen on a real device:** that Screen Time's list takes the address as the button
> copies it, the host and the port with no scheme. `phone/test`'s 56 tests and 182 mutants (57 and 192 with the text size's,
> section 11, on its own branch). **Run on `81866cb`, 2026-12-27** (then on an older `main`): the
> whole of `phone/test` green on the iPhone and on the iPad (576 checks each), and `hleave` six times over with its first check
> green each time, where it had passed 5 runs of 16 before the change (`memory/gotchas.md`). **Its mutants, the same day,** run
> two branches further on (`f35957c`), where the app's own sources are these: on the iPhone all 191 red; on the iPad 38 red of the
> 39 of `hlines`, `putdown`, `dark`, `hleave`, `errors`, `buttons`, `audit` and `hshared` that run there, and not `hleave-c`,
> which the iPad cannot show and which is now the iPhone's alone. In that round's whole runs `hbefore` failed once, on the iPhone, and
> not again in twenty; it now checks the step that most likely had not run. Both are told in `memory/gotchas.md`. **Put on v0.2.1's
> commit (`07da3aa`), 2026-12-28,** as the first of three branches: the Mac's whole suite on the third is green (279 files), all 1,180 of
> its mutants are red, 917 of them before the move, and `hleave`, `hsize`, `hbefore`, `hshared`, `errors`, `putdown` and `dark` are green
> on the iPhone. On `main`, without this change, `hleave`'s first check failed 3 runs of 4 the same night. **Verify against:**
> `phone/Auster/Chat.swift` (`linger`, `back`, `darkFirst`), `phone/Auster/Model.swift` (`went`, `Blocked`, `copyBlocked`,
> `tryAgain`), `phone/Auster/App.swift` (`cover`), `phone/test` (`putdown`, `dark`, `hleave`, `errors`, `buttons`). Tracking:
> `SPEC.md`, the After list.
>
> **On the owner's iPhone and iPad (2026-12-12, iOS 27.2.1 and 26.7.2),** a release build signed with the owner's own Apple
> account (section 10, stage 1), paired with the household's Mac as installed, which is older than section 8's changes. The camera read
> the Mac's real codes on both; the iPhone's whole pairing was done by VoiceOver, with everything read; iOS asked nothing about the local
> network on the iPad. The iPad showed Developer Mode only after it was connected by cable. **Found:** (1) locked mid-answer, both
> devices kept what had arrived (187 and 228 tokens, after 2.6 and 3.2 s) and did not pick up the rest when unlocked, so section 6's
> "Coming back" does not hold as built; (2) after its web process was ended (by `devicectl`, as iOS does to save memory), the app loaded
> the Mac's `/`, a new chat, not the conversation that was open; (3) read by the Camera, the first code opened the trust page in a
> default browser that was not Safari, whose words said Safari (the installed `auster pair` still names only the Camera); (4) `auster
> pair NAME` with no such account refused, HD17's case (`history.md`); (5) a name told in a conversation on the iPad was unknown on the
> iPhone, since each device keeps its own conversations (`history.md`). (1) and (2) were taken to the simulator (owner,
> 2026-12-12: "automate any test that will produce reliable results"), where (1) came back with the app's web processes stopped and
> its connection cut: the page asks the Mac for the rest once, and gives up. Both are fixed there (section 6, "Coming back"; section
> 11, Coming back). A video from the camera and one look at the fixes wait for the devices' session.

## 1. Why, and what decides

Adding an iPhone took about ten actions and two traps in v0.1 (`docs/phase-2.md`, section 16). Through the browser the
front door needs fifteen actions of iOS's own before a device trusts the Mac. A throwaway app needed none of them (M9,
`docs/phase-4.md`): 1.7 s from the first code to the chat page, and one question from iOS, about the camera.

**What decides is the ease check** (section 12, criterion 5): someone in the household other than the owner adds an iPhone
and an iPad from what the screens say, in fewer than ten actions each, with nothing typed on the device and no trap. Until the app
passes it, no other household is invited (since 2026-12-17; before that day, v0.2.0 itself was held for it).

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
  (`ParentalControlsContentFilter.mm`, `canHandleResponse`, WebKit's `main`). A page it blocks fails in the app with WebKit's
  error 105 or 106. Developers report that a web view then stays blank where Safari offers to ask a parent (Apple's forums,
  threads 728426, 732008 and 810534), so Safari's answer does not settle the app's. On iOS and iPadOS 27 Ask to Browse is on by
  default for a child under 13 (Apple's support article 127512): each new website needs a parent's yes, which can be given
  on the child's device with the Screen Time passcode. What iOS's filter says about a `.local` name is not public.
- **A web view deletes what a page's script stored** after 7 days of use without a tap or a key on that page (WebKit's
  tracking prevention, on in every app's web view since iOS 14). The conversations are such data; the credential, a cookie the
  Mac sets, is not. Someone who uses the page taps it, so this should not be met.
- **The page calls things a web view leaves to the app** (the page's source at `b12359`): `alert` in its settings, links that
  open a new window, and downloads for exporting conversations. An app that does nothing about them leaves dead buttons.

**Measured on the Mac on 2026-12-09,** in macOS 27.2's WebKit against servers on loopback, none of it on iOS yet: the rule that
keeps the page to the Mac, two separate stores, how each failure reaches the app, the page's calls, and what is kept when the
app is killed. Section 6 holds the results.

| | Measured | Where | Decides |
|---|---|---|---|
| PM1 | A child's iPad with the family's own restrictions. First, in minutes, the trust code opened with its Camera, in Safari: shown, blocked, or a parent asked. Then the app itself, for both the Mac's address and its `.local` name, under Ask to Browse and under Approved Websites Only. Also whether the iPad lets an app be installed (Ask to Buy) and use the camera | A child's iPad | Whether the web view will do for children, and the words for a parent. If there is no way through, the plan stops and is reworked (section 14). **Moved 2026-12-17 to the App Store's app:** no device is installed by cable for it (owner, 2026-12-17: "I thought we dropped the wired test and were waiting for the App Store"). A block already has its screen (Blocked, errors 105 and 106); what a parent is to do goes in the guide, and in the app's words with its next update |
| PM2 | Photo and file attachments, a video taken from the same menu, an answer interrupted by locking the device and coming back, the page after iOS has ended its process, the keyboard over the page, a whole pairing by VoiceOver, and that iOS asks nothing about the local network | The owner's iPhone and iPad | Section 6's permissions and the page's fit |
| PM3 | Section 6's rule, stores and failures again, on iOS | By tool, in the simulator | Whether section 6 holds there. **2026-12-10, iOS 27.2: the stores and the failures do** (`phone/test`), and the rule lets the Mac's own pages through and no other Mac's. That it stops every kind of request, as it did on the Mac, is section 11's "Kept to the Mac" |
| PM4 | That the web view's folder stays out of the device's backup | By tool, then one device's backup | PD4. If it can't be kept out, the owner decides again before anyone else gets the app |

**PM1, PM2 and PM4's device wait for one session** (owner, 2026-12-10: "Can we skip the multi device testing [until] we can publish an
app or is it really needed at this point?"). It isn't needed to build: M9 paired a real iPhone this way, and PM1's first half is
Safari's answer, which does not settle the app's. So the app is finished in the simulator, and the devices are tried once, when
the LLC's account can put it on them (section 12, criterion 3). The risk taken: PM1 could still change the design for children, and
then the chat's part of the app is built again (section 14).

**PM1, measured 2026-12-23** with the App Store's app (v0.2.1's tag on the Mac), on a child's iPad whose Web Content is Only
Approved Websites. The first code was blocked, and the app showed its Blocked screen ("This iPad's Screen Time settings are
blocking your Mac. A parent can allow it in Screen Time."); nothing reached the Mac. A parent then added the Mac to the approved
list, and it got through, paired for an account of the child's own. **What it took is two entries, not one:** the first code's
address, which is the Mac's home address, a number, with the old port (`common/auster:2805`, `http://$AU_DS_TRUST:$AU_DP_OLD`),
and the chat's, the Mac's own name with the HTTPS port (`common/auster:2826`). The list keeps the port and drops the scheme; an
entry of the name with the old port does nothing. So the design holds for children under this setting, and the web view does,
and nothing is built again. What it changes is words: the guide, and the Blocked screen at the app's next update, name both
entries for a parent, and the first is a number a new router can change, which the Mac's own name (`own-address.md`) does not
cover. Not tried: Ask to Browse, Limit Adult Websites, and whether installing asked a parent (the owner installed it).
**Built 2026-12-27, for the app's 1.0.1** (section 5, Blocked; the guide, "A child's device, under Screen Time"): the app names
each address as it is refused, one at a time, so a parent adds the first, scans again, and is shown the second. That order is
what PM1 met, with only the first entry added: the Blocked screen came once more, at the chat. It is read as the filter judging a
page and not what a page fetches, since the first code's page reached the Mac by its name; nothing here can show it, and nothing
in the simulator gives 105 or 106 at all. **For the device check of 1.0.1,** with the put-down (section 11, "By hand"): on a
child's iPad with both entries removed, the address copied by the button and pasted into Screen Time's list, both times.

## 4. Adding a device, counted

`auster pair` is unchanged: the first code, then the second when the first has done its work.

1. At the Mac: `auster pair`.
2. On the device: the Camera, pointed at the code.
3. Its banner tapped. The page that opens says **Get the Auster app**, first.
4. That tapped, then the App Store's own steps: Get (5), Face ID or the passcode (6), Open (7).
8. The app opens on its camera; iOS asks; Allow.
9. Pointed at the Mac's screen. It reads the first code, the Mac shows the second by itself, and the app reads that too
   while the device is still held up. The chat page opens.

**Nine actions, one under the bar, by this count, from the App Store.** On a registered device (section 10) the app is put there
beforehand, by whoever looks after it. A device that has the app already takes three: `auster pair`, the app, pointing.

The first code serves both: read by the Camera it leads to the app, read by the app it starts the pairing. `auster pair`
waits 30 minutes for a device (`AU_PAIR_LIMIT`), so the same code is still there after the install.

## 5. The screens, and their words

Everything but these is the chat page, edge to edge, with no bar around it.

| Screen | When | Words |
|---|---|---|
| Scan | First opening, and from the others | "Point this iPhone at the code on the Mac's screen." Under it: "No code there? Ask whoever runs the Mac to run `auster pair`." |
| | The first code read | "Got it. Keep pointing: a second code is coming." |
| | No second code 15 s later | "The Mac isn't answering this iPhone. Check that it's on the home Wi-Fi, not a guest network, with any VPN off." It goes on trying, and goes on reading codes |
| | The Mac that answers the first code has another key | "The Mac that answered isn't the one that showed this code. Tell whoever runs the Mac." |
| | The second code is from another Mac than the first | "That code is from another Mac. Point this iPhone at the Mac you started with." (Added in the build, 2026-12-10) |
| | Opened while the app belongs to a Mac | Button: Back to the chat, on No camera too; without it, a scan begun by mistake had no way out. (Added in the build, 2026-12-10) |
| No camera | The camera was refused | "Auster needs the camera to read the Mac's code." Button: Open Settings. Under it: "On a child's device, Screen Time may have turned the camera off." |
| Blocked | iOS's filter refused a page of the Mac's (105, 106): the first code's, or the chat's | "This iPhone's Screen Time settings are blocking your Mac." Then: "A parent can allow it. In Settings, under Screen Time, they add this website to the ones allowed:" and under it the address that was refused, as that list takes it, the host and the port and no scheme (`192.168.1.20:8765` at the first code, `kitchen-imac.local:8443` at the chat). Button: Copy the address, since the list is in Settings on the same device. Then, at the first code: "Then tap Try again and scan the Mac's code once more. If Auster shows a second address, add that one too." ("If", since a device paired before, or one whose parent added both addresses from the guide, sees no second.) At the chat: "Then tap Try again." The button reads Copied once pressed, until the app is next in front. Button: Try again: after the first code's page it begins the scan anew, on a paired device too, where 1.0 went back to the chat of before; after the chat's it loads the page again, and a pairing code that ran out meanwhile (5 minutes) is said by the pairing page, with Scan again. The name is shown in lower case, as WebKit asks for it. (Written from PM1 and built 2026-12-27, for the app's 1.0.1. 1.0 says: "This iPhone's Screen Time settings are blocking your Mac. A parent can allow it in Screen Time.") |
| Can't reach the Mac | The page did not load: no such name, no answer, no network | "Can't reach your Mac." Then: "Auster works at home, with this iPhone on the home Wi-Fi and any VPN off. If that's so, the Mac may be off or asleep, or waiting after a restart: ask whoever set up Auster to log in to the Mac and open Auster there. This iPhone keeps trying." One text for all of them, since the app looks nothing up by itself and cannot tell them apart ([`own-address.md`](own-address.md), section 4, 2026-12-16). The app tries again by itself. Buttons: Try again, Scan a new code |
| Starting | The front door answers and the engine does not, or not yet (502, 503) | "Auster is starting on your Mac." It tries again by itself |
| Busy | The same, with the header `Auster-Reason: no_room`: another program, such as a game, holds the memory the engine needs (2026-12-16, [`give-way.md`](give-way.md), section 6) | "Kitchen iMac is busy", by the name the household gave that Mac, or "Your Mac is busy". Then: "Another program on it, such as a game, is using the memory Auster needs. Auster comes back by itself, a few minutes after that program is closed." It tries again by itself |
| Pair again | The Mac refused the device | "This iPhone isn't paired with your Mac any more. Ask whoever runs the Mac to run `auster pair`, then scan the code." Button: Scan the code |
| | Another key | "This isn't the Mac this iPhone was paired with. If Auster was installed again, scan a new code. If not, ask whoever runs the Mac first." Button: Scan the code |

"iPad" stands for "iPhone" on an iPad.

**While the chat page is up,** a device that is refused, or meets another key, gets Pair again in place of the page. A Mac that
has stopped answering gets one line over the top of the page, "Can't reach your Mac", "Auster is starting on your Mac" or "Kitchen iMac is busy with another program", gone
when it answers: the conversations can still be read away from home.

**After the second code** the pairing page is shown with its own words (`door/pair.js`: used, unknown, busy, another account
and its button), and a Scan again button under it until the chat page is up. Words there for a browser ("This browser is
already paired") become words for a device.

**A code from another Mac,** read while paired: "This code is from a different Mac, or Auster was installed again on yours. Go
on only if whoever runs your Mac showed you this code." Go on, or Cancel.

**Getting to the camera when all is well,** to pair for another person: a long press on the icon, Scan a code.

The look: the system's own fonts, colors and buttons, light and dark, at every text size, read by VoiceOver; the icon from
`docs/brand/app-icon-glass/Auster.icon` (since 2026-12-14; it was `docs/brand/app-icon/`).

## 6. How it works

Measured on the Mac where marked (M); section 3's PM3 repeats it on iOS.

**The codes**
- Read as `docs/api.md`, sections 3 and 4, writes them, matched whole. The first code's address must be private (10/8,
  172.16/12, 192.168/16, as `common/auster` has it), with no leading zeros, which WebKit reads as octal. Anything else the camera sees is passed over without a word.
- **The Mac's name is lower-cased** before it is compared, kept or put in the rule below. The code carries it as the Mac has it
  ("Anns-MacBook-Pro"), WebKit lower-cases it, and M9's code then refuses the Mac's own page (M).
- **The first code** is opened in a web view of its own, which stores nothing and sees none of the chat's cookies or data (M).
  The trust page's script makes its request to the Mac over HTTPS, the app accepts the Mac's key, and the Mac moves on. The
  code holds neither the Mac's name nor the HTTPS port, so the page is what knows them. It comes over plain HTTP and could be
  replaced by someone on the network, so this view opens the code's own page and nothing else, answers no dialog, link,
  download or request for the camera, and is thrown away once the second code is read or the scan is left. It sits in the window
  behind the camera: outside any window WebKit slowed the page's timers (M). The page tries again by itself only once it has
  loaded, so until then the app loads it again every 5 s.
- **The second code** is opened in the chat's web view, where the pairing page posts it and the cookie is set. When a first code
  was read in this run, the two fingerprints must match. Read on its own it is taken as it is, since it carries the name, the
  port and the fingerprint: the app may have been closed between the two, or the Mac may have moved on already.
- **Another Mac's code,** after Go on: the cookie kept for that name is deleted before anything loads, so the old credential
  never reaches the new key. The content rule and the accepted key are the new code's for this pairing, and the old ones are put
  back if it does not finish; the Mac the app belongs to is replaced only once it has. **Since 2026-12-17** (`app-store.md`, AS15) everything
  kept on the device goes at Go on, the old credential and the conversations with it, and the question says so first: a pairing left
  half done meets Pair again on the old Mac, whatever its name.

**The key and the failures**
- The app answers every certificate question itself: the key whose fingerprint the code carried, and no other. A renewed
  certificate keeps its key (`front-door.md`, FD4). Any other key is answered `.rejectProtectionSpace`, which fails as -1202;
  M9's `.cancelAuthenticationChallenge` fails as -999, the same as a page replaced by the next (M).
- A 401, a 502 or a 503 for the page itself arrives as a page that loaded. The app cancels it, shows its own screen, and passes
  over the error 102 that follows. The Mac counts as paired only after a 200 for `/`: the pairing page is a 200 too, and M9
  took a 401 for success (M). A load gives up after 10 s,
  not WebKit's 60.
- **Once the page is up, the app hears nothing of its requests** (M). So it asks two things through the page, from a
  script world of its own, when it comes to the front and every 10 s while it is there, each given 5 s. A 401 from
  `/auster/v1/whoami` is refused; the front door answers that path itself, so it says nothing of the engine. A 502 or a 503 from
  `/health`, which is passed to the engine, is starting, or busy when the header `Auster-Reason` says `no_room`. Two rounds without an answer are out of reach. No other path's 401 is
  taken to mean refused, since paths the front door does not pass get one too.

**The page**
- **No network code of the app's own.** Everything goes through web views, so iOS does not ask about the local network: so says
  Apple's TN3179, and so it was on one iPhone (M9), though macOS asked. The app carries `NSAllowsLocalNetworking` and the
  sentence iOS would show. If a device is seen to ask, Can't reach gains a line naming the setting.
- **The page is kept to the Mac** by a content rule, added before the first load; if it does not compile, nothing is loaded. With
  NAME lower-cased and PORT the HTTPS port:

  ```json
  [{"trigger":{"url-filter":".*"},"action":{"type":"block"}},
   {"trigger":{"url-filter":"^https://NAME\\.local:PORT/","url-filter-is-case-sensitive":true},"action":{"type":"ignore-previous-rules"}},
   {"trigger":{"url-filter":"^wss://NAME\\.local:PORT/","url-filter-is-case-sensitive":true},"action":{"type":"ignore-previous-rules"}},
   {"trigger":{"url-filter":"^blob:https://NAME\\.local:PORT/","url-filter-is-case-sensitive":true},"action":{"type":"ignore-previous-rules"}},
   {"trigger":{"url-filter":"^data:"},"action":{"type":"ignore-previous-rules"}}]
  ```

  Without it 18 requests of every kind a page makes reached another server; with it, none (M). So a picture address written into
  an answer cannot carry a conversation out, and pictures from the web do not show. WebRTC is not a page load and was not tried.
- **Links** to elsewhere open in the device's browser, only from the chat page's main frame and only `http` and `https`.
  A link is opened only on a person's tap: the app takes only links that open a new window, as every link in an answer does (`b12359`),
  and WebKit lets those through on a tap alone. A plain link went through on a script's click too, with the link's kind no different
  (found 2026-12-10). **`alert`** is shown as iOS's own; with nothing done about it, it does nothing (M).
  `confirm` and `prompt` are left out: the page's own code (`b12359`) calls neither. **A download** is
  answered `.download` before any rule about addresses, and goes to the share sheet; allowed as a page, it replaces the chat with
  the file's text (M). The copy in the app is deleted once it has been handed on.
- **Attachments** are WebKit's own menu. The page takes any kind of file, so the menu offers to film a video, and iOS ends an app
  that records sound without saying why: the app carries the sentence for the microphone.
- **One window,** on an iPad too: there is one page, and a web view can't be in two. A conversation's "Open in new tab" opens it in
  the app's own page.
- **Coming back.** The Mac goes on with an answer when the device goes quiet (kept answers, `docs/api.md`, section 6), and the page
  keeps in its storage how far it got. Back from a suspension, the page asks the Mac for the rest once; on a device that first
  request fails, and the page shows the answer as cancelled (found 2026-12-12; the same in the simulator with the app's web
  processes stopped and the connection cut). Loaded at the conversation, the page picks the answer up while the Mac still keeps it.
  So 4 s after the app comes to the front, and every 10 s while the Mac answers, the app reads the page's record for the
  conversation that is open (`LlamaUi.streamResume.<id>`, b12359) from its own script world. While bytes come the page writes it, at
  most every 500 ms, and on coming back it may write it once more before it gives up (it did in the simulator). Not written since
  1.5 s after the app came back, or not for 15 s, the answer was cut short, and the page is loaded again at the same address. The
  engine's progress on a long question is bytes too; should a step of it be quieter than that, the page loaded again joins the
  answer still under way. Measured with the engine's page and a model, the app's web processes stopped and the connection cut: an
  answer still coming is picked up 4 s after the app comes back, and one the Mac finished meanwhile is shown whole 5 s after. Never
  while the message box holds text, which the page keeps in memory only. If iOS ended the page's process meanwhile, the app loads it
  again at the address it was on, which is the conversation that was open.
- **Put down.** As the page is hidden it sends the Mac what it has not yet sent (`history.md`, section 5, "Sending on leaving"), and
  on the owner's iPhone that send did not finish: locked as an answer ended, the phone's last exchange reached the Mac only when it
  was opened again (2026-12-23). So when the app goes behind with the chat up, it asks iOS for time (`beginBackgroundTask`) and makes
  a call into the page that does not come back until the time is over. For `lingerSeconds`, 15 s, the page goes on as if in front:
  its timers, its network and its store. The time ends when the 15 s are over, when iOS says its own limit is near (about 30 s, by
  Apple's documents), or when the app is in front again; put down again, it begins again. **What each half does, measured in the
  simulator (2026-12-27):** the call into the page is what keeps the page's store running: with it alone the store answered 4 s after
  the put-down, and with the background task alone it did not. The simulator suspends no app, so it cannot show the task's half:
  that iOS runs the app for that time on a real device is Apple's documented behaviour, **not seen here**, and one put-down on a real
  iPhone settles it (section 11, by hand). It is a best effort, as the page's own send is: what does not arrive in the time arrives
  when the app is next opened, and nothing is lost either way.
- **Dark.** On a device set to dark the app showed white at each load, for about 80 ms at a reload and 300 ms at opening (measured in
  the simulator, frame by frame, 2026-12-27). Two causes. Where a page has painted nothing, WebKit shows white: the web view is now
  see-through over the device's own background. And the engine's page paints its light colours until its own code has run, which then
  marks the document `dark` (b12359): a script of the app's, run before the page's first, sets that mark by the page's own rule, the
  page's setting if it has one (`mode-watcher-mode` in its storage, `dark` or `light`) and the device's otherwise. With the first
  change alone the reloads were as white as before; with both, the brightest frame is 12 of 255. A page that knows no such mark is
  left as it was, and the Mac's own pages (pairing, refusals) follow the device already. Safari has the same white from the engine's
  page, which only the front door could change; not built, since the app is the household's way in.

**What is kept**
- The Mac's address, name and fingerprint in the app's settings. The credential as the page's cookie, and the conversations as
  the page's data, in a web view store of the app's own (`WKWebsiteDataStore(forIdentifier:)`), which is one folder; both were
  still there after the app was killed straight after pairing (M). The folder as a whole is left out of the device's backup
  (PD4): the cookie's file is written anew each time, so a mark on the file would not last (M).
- **Not the Keychain,** which `front-door.md`, section 6a, first named: what is there can outlast the app, and a deleted app
  should leave nothing that opens the Mac (PD3).
- So a device restored from a backup, or a new phone set up from an old one, knows its Mac and meets Pair again. That is
  intended: the old phone's credential does not travel.

**Limits**
- One Mac. A second household or an office waits (section 14).
- iOS and iPadOS 17 and later, since older iPads are what children are often given; only 27 has been measured, and the guide
  says so.
- The Mac's name in System Settings is not its address: Auster has an address of its own, kept for good, so renaming the Mac
  changes nothing on any device (2026-12-16, [`own-address.md`](own-address.md)).

## 7. What it protects, and what it does not

- Someone on the home network can't read or change what passes, nor stand in for the Mac: the key came by the Mac's screen.
- They can replace the first, plain page. In a browser that could send a person to another app in the App Store; the page
  names Auster, and so does the store. In the app it can at most move the Mac on to its second code, which `front-door.md`,
  section 12, accepts already, or fail to.
- A person shown a false code by someone in the room, who then goes on, gives that Mac the conversations stored on the device, if
  it goes by the same name. The question says whose code to trust; it can't do more. The old credential is not given.
- A link a person taps can carry text out in its address, as in any browser. A script that got into the page could open one at the
  next tap anywhere on it; the browser then comes to the front.
- On a shared iPad everyone who opens the app sees the same conversations, as whoever it was paired for.
- A lost device is revoked at the Mac (`auster device revoke`). What is on it is as safe as its passcode.

## 8. What changes on the Mac

1. **The trust page,** on an iPhone or iPad, told by the page's script, since an iPad's Safari calls itself a Mac: "Get the
   Auster app" first, above whatever else the page has to say, with what to do after ("Open it and point it at the same code";
   as built, "the code on the Mac's screen", since the trusted state's screen already shows the second code),
   and the steps in Settings folded under "Without the app". It is there in every state, the two that show one sentence alone
   today included (`door/trust.js`: another browser than Safari, the Mac's name not found), and the advice to make Safari the
   default browser goes. Other devices see what they see today.
2. **`auster pair`'s words** for both codes say the app as well as the Camera.
3. **The Web Clip** leaves the profile, with T175's assertions on it, the trust page's words for it and `docs/api.md`'s mention
   (`front-door.md`, section 16, criterion 5).
4. **The pairing page's words,** as in section 5.

Nothing in the API changes. The link in 1 is fixed in `door/pages.go` and is the App Store's. Until there is one the page is as it is
today. 2 to 4 are built (2026-12-10: T83, T175, T176, T189), and 1 is built (2026-12-21: T176), to go out once the store's page
loads. Each has its test in the Mac's own suite, 1 with a mutant for each state that leaves the link out.

## 9. Where it lives, and how it is built

- **Source in this repo, in `phone/`,** in Swift 6, with Apple's own frameworks and nothing else. It starts from M9's
  `scripts/phase-4/app/`, which is removed once `phone/` has replaced it. Households' Macs receive the folder with the tagged
  tree and never use it.
- **No team, certificate or device name in the repo.** The team is given on the command line when building.
- **The identifier is permanent** once the app is in Apple's hands, and stays clear of any domain, as the Mac app's does
  (`app.md`, section 12): `local.auster.mobile` is proposed (PD5). **It is never signed with the owner's personal team.**
  Developers report that an identifier once registered to a personal team could not then be used by their paid account
  (Apple's developer forums, threads 80294, 107350 and 843925). Test builds use `local.auster.phonetest`.
- **Versions** are the app's own, from 1.0. The app never refuses a Mac for its version: the pages it shows are the Mac's own,
  and `docs/api.md`, section 7, keeps version 1 for a stated time.

## 10. Getting it onto devices

| Stage | Who | Limits (Apple's pages, read 2026-12-09) |
|---|---|---|
| **1. Now: the owner's personal team,** as for M9 | The owner's iPhone and iPad, and a child's iPad if it allows it | A build opens for 7 days, then is installed again from the Mac; 3 devices; 3 such apps on each. Developer Mode, with its restart, and the developer trusted in Settings |
| **2. The LLC's account, registered devices** | People the owner knows, in more than one household, children included | No review by Apple. 100 iPhones and 100 iPads a year, each registered by its identifier; a new device needs a new build. Developer Mode, by developers' reports (Apple's forums, thread 720596). The internet at the first opening (Apple's account help, "Provisioning profile updates"). By developers' reports a build stops when its profile or the membership runs out, within a year |
| **3. The App Store** | Anyone, by the age the app is rated for | Apple's review |

**TestFlight is left out** (owner, 2026-12-09: "Is there anyway around testflight? it is kind of annoying to use"). It would add an
app to install and a page to accept, no one under 13 may use it, its builds stop after 90 days, and Apple reviews the first build
given outside the team. It stays possible if people the owner doesn't know are to try the app before the App Store has it.

**A stage 2 build is a private file:** it lists the identifiers of the devices it is made for. It is in no release, no repository
and on no public page, and goes onto a device by cable, from a Mac. **As built (2026-12-13):** `phone/install` makes it for a device paired with the Mac, over the network once the device has trusted the Mac by cable, registers the device with the LLC's team as it builds, installs it, and deletes the build. It refuses a personal team. The team's id is given as `TEAM=`, since Xcode showed a newly added team in its Accounts window before it saved it where a script reads it. On 2026-12-13 it put the app on the owner's iPhone and iPad, beside stage 1's build, which was the Release app under `local.auster.mobile.personal`, signed by the personal team; that one is deleted by hand.

**Other households: the device's identifier sent, the app sent back** (owner, 2026-12-14: "bringing the phone to me will
be infeasible, so it will have to be they send me the device id method"). Apple's ad hoc distribution, not built, and Apple's
pages on it not read yet. The person sends each device's identifier, which Finder on their own Mac shows while the device is
connected by cable (every household has a Mac); the owner registers it and makes a build for that household's devices only,
so that no household's build lists another's; it reaches the device by a link (an `itms-services` address and an HTTPS page
holding the build) or as a file the person drags onto the device in their own Mac's Finder. To check before it is planned:
whether Developer Mode is still needed; that the page is private, since a build lists its devices' identifiers; and what a
later device of the same household needs. Tried first on one person's iPhone, before the next household (owner,
2026-12-14, naming whose), which measures the Developer Mode question on a real device.
**A person may not connect the device at all** (owner, the same day: "she's not going to plug in"), and Finder shows the
identifier only while it is connected. Without a cable, a device gives its identifier only to a configuration profile it is
asked to install from a web page; TestFlight needs no identifier at all. **The owner chose the first** (2026-12-14: "she
will test the ota method"), run "same as if she was one of my friends somewhere else": no cable, no help from the home
network, the identifier from a profile on a web page and the build from a link. Apple's page on Developer Mode names only
apps run from Xcode and `.ipa` files installed with Apple Configurator ("doesn't affect ordinary installation techniques",
read 2026-12-14), so whether a build installed from a link needs it is what the trial measures. Where the two pages are
hosted is the owner's to choose.
**Dropped the same day, before anything was built:** the owner asked whether it was a rabbit hole, and it was. Devices
registered by identifier are a bridge the App Store replaces, and v0.2.0 involves no other household. So the App Store
comes first after v0.2.0 (owner: "Let's push toward the App Store then and avoid this madriguera de conejo"), and nothing is built for identifiers or
install links. A household that wants the app before then uses a public identifier page, the owner registering its devices.

**Apple's review stands before 3,** and its guidelines are in the way. The reviewer must be able to use the app
(2.1), with no Mac running Auster: that takes a demonstration built into the app, agreed with Apple beforehand, or another way
Apple accepts. And an app must be more than "a repackaged website" (4.2): the pairing, the app's own screens and the Mac's key
are the answer to that, and it may not be enough. And "demos, betas, and trial versions" don't belong in the App Store (2.2), so the
app goes there as a finished 1.0, whatever Auster's own version says. **None of this is designed here.** It is planned in
[`app-store.md`](app-store.md), a document of its own, checked like the rest (section 12, "Then the App Store"). With
it: the age rating, since one above a child's limit blocks the install; what the guidelines ask of chatbots (4.7); a privacy page
saying that nothing is collected; the privacy manifest; and the developer's name, which the store shows.

## 11. Tests

**By tool, in `phone/test`,** which needs Xcode, so it is apart from `tests/run.sh`. Each mutant is seen red.

- **The Mac's side** is the committed front door, run as the suite runs it (`door_up`, `tests/door-helpers.sh`, no launchd), and
  the real `auster pair`, its links read from its screen file as `m9.sh mac` does. The test writes `door/start` and
  `door/ports` itself, with the trust listener's port (`TP`) as the old port: `door_bash_records` names the loopback listener's,
  which refuses the first code's page. The engine is the stub throughout, and the page it serves for `/` can be the test's own.
- **The app** runs in Apple's simulator. A test build reads codes from a file in its own folder, which it watches, since the second
  code exists only after the first has worked; and writes the screen it shows and its words to another. It does what a button
  does when told to in a file. A test build alone also takes 127.0.0.1 for a private address, and a proxy on loopback that
  leads the test Mac's name there (`proxyConfigurations`), so no test uses the home network or the Mac's real name.
- **Cut for v0.2.0** (2026-12-10; `CLAUDE.md`, "Does it ship?"): a second test harness that presses the buttons (XCUITest), with
  Apple's accessibility audit, which come with the App Store; until then each button is pressed once by tool. And the real engine in
  two of the tests: what they check is the app's, so a page of their own makes the same requests and calls. The engine's own page is
  looked at once in the app, with a real model.

| Test | Passes when | Mutants |
|---|---|---|
| Codes | Both kinds read; a public address, a home address with a leading zero (010 is 8 to WebKit), another path, a longer string, another scheme passed over | the address not checked; a leading zero taken; a match of part of the string |
| Pairing | Both codes to the chat page, `whoami` naming an iPhone or iPad; the Mac's name holding capitals; a second code alone pairs; a second code with another fingerprint than the first's is refused | the name not lower-cased; the second code alone refused; the fingerprints not compared; the pairing page's 200 taken for paired |
| A pairing that fails | Used, late, and for another account: the page's words, Scan again, and the next code pairs | Scan again left out |
| No second code | With the Mac not answering from the start: the words after 15 s, and the pairing finished when it answers | the wait without an end; the first page loaded only once |
| The first page replaced | A hostile page in its place sets storage, calls `alert`, opens windows, navigates and downloads: nothing is shown or opened, and the chat's view holds nothing of it | one store for both; one delegate for both |
| The key | Another key refused with section 5's words, at the first code, at opening and with the page up | every certificate accepted |
| Opened again | The chat page, with no scan; the app killed straight after pairing too | the Mac not kept; the web view made before the app runs, which ends it at the first touch |
| Each refusal | Revoked, the engine down, no such name, no answer, each at opening and with the page up: its own words, and back by itself when the Mac is | a 401 taken for a page; `whoami` not asked; `/health` not asked |
| Blocked | Errors 105 and 106, made by the test since nothing in the simulator gives them, get the Blocked screen, with the address that was refused, the first code's with its port and the chat's by its name, each with no scheme; the button copies it; Try again after the first code's page is the scan, on a paired device too, and after the chat's the chat (`errors`). By the button's own name: the address on the screen, Copy the address copying it and saying Copied, until the app is back from Settings (`buttons`) | shown as "Can't reach"; the port left out; the scheme left in; Try again to the chat of before; nothing copied; a blocked chat told to scan once more; the button doing nothing; no address shown; Copied staying |
| Another Mac's code | Cancel changes nothing. Go on: the old cookie never arrives at the new Mac, of the same name or another, and the new Mac's page opens. Nothing of the old pairing is left on the device. A pairing left half done still belongs to the old Mac, which answers with Pair again | the cookie kept; the conversations kept; cleared under the old page; the Mac replaced before the pairing; the old rule kept |
| Scan a code by the icon | It opens the camera's screen, which the page loading behind it does not end, and a code for another person ends in that account | the page ending the scan; a scan under way begun again |
| Kept to the Mac | The page's own blob pictures and workers load; a picture, `fetch`, WebSocket, beacon, form, frame and change of address to another server are never asked for | the rule left out; the blob line left out |
| The page's calls | `alert` shown, and the page waiting for it; a link handed to the browser on a tap alone, not on a script's click, form or change of address; an export reaching the share sheet with the chat still there, and no copy of it left; a new tab opened in the app | each handler left out; a link opened without a tap; the copy kept |
| Coming back | An answer coming in is left alone; one cut short is picked up at its conversation, once, and not while something is typed; quiet since the app came back, within 10 s; cut short with the app in front, once quiet for 15 s; with its process ended, the page is loaded again at the conversation that was open | not looked for; loaded over what is typed; an answer coming in taken for one cut short; loaded at the start, not where it was; nothing done when the process ends; quiet since coming back waits 15 s; cut short in front never picked up |
| Put down | With the chat up and the app put down, a page writes to its store 4 s on and tells the Mac, where a page put down without the app's time has lost its store; again at the next put-down, inside the first time's 15 s, where its time is its own, the store still answering 11 s on; and 21 s on, the time over, the store answers no more (`putdown`). With the history script: a conversation made and the app put down at once, the network slow, is on the Mac while the app is still behind (`hleave`, first check) | no time asked for; the time once given back never asked for again; the app's own limit left out; the time not given back when the app is in front again; the clock of a time given back ending the one running |
| Dark | On a device set to dark a page is marked dark before its first script runs, and the screen is dark where it paints nothing; not marked when the page's own setting says light; on a device set to light, marked only by the page's own setting, and white where it paints nothing; the engine's own page, its code not yet come, is dark (`dark`) | the web view left white; the page not marked; the page's setting passed over, light and dark |
| Backup | The store's folder is marked as left out, after a pairing and after opening again | the mark left out |
| A release build | Takes no code but the camera's, no script, no proxy and no loopback address | the test ways left in |
| The look | Each screen in light and dark, at the largest text, on both devices: the pictures looked at | |

**By hand, only what no tool reaches:** PM1, PM2, the camera on the Mac's real codes, a stage 2 build put on a device
by cable, and once the App Store has the app, the way from the Camera through the trust page to it. **With the first store update:**
one put-down on a real iPhone, a question asked and the phone locked as the answer ends, and the Mac looked at while it is still
locked (the account's conversations in the Mac's history folder, counted by tool, none read): the simulator shows the page's half of
"Put down" and not iOS's. And on a child's iPad under Only Approved Websites, with the Mac's two entries removed first: the
Blocked screen's address copied by its button and pasted into Screen Time's list, at the first code and at the chat, since no
tool shows whether that list takes an address with no scheme as it is pasted (it showed its entries so on 2026-12-23).

**Seen in the first pictures** (2026-12-10, an iPhone 17): the pairing page's words, the Mac's own, stay small at the largest
text size, where the app's grow; `door/pages.go` is to follow the device's text size, after v0.2.0. **Built 2026-12-27 on the
branch `page-text-size`, on `main` since 2026-12-30,** for the Mac's next release, with Auster's lines over the chat (owner, 2026-12-23: "Text
was pretty small"). On an iPhone or iPad the Mac's own pages are the device's own text (`-apple-system-body`: 17 px as iOS
starts, 53 px at its largest, where the page's sides stop at 20 px), and so is the message that a line over the chat opens. A
line is a pixel under it, 16 px where it was 14 px, and stops at 24 px, since it stays over the chat. A change of the setting
reaches a page with no load. A Mac's browser shows all of it as before: its WebKit knows the body text too, at 13 px, so the
rule also asks for a property only iOS has (`memory/gotchas.md`), and T176 loads the style, as served, into the Mac's own
WebKit and reads 17 px. On a device a box's sides stop at 17 px and a word wider than its row is broken: a second reader
reckoned, from the words' widths, that "configuration" in the trust step's box would pass a phone's edge at the largest
size. The trust step is Safari's, which no tool here drives, so the test puts such a box and a word too long for any row
into the pairing page. `phone/test hsize` and its nine mutants, with the message's size in `hshared`; pictures looked at:
on the iPhone the lines and the message at iOS's first size and its largest, a line in dark at the largest, and the Mac's page
at the largest; on the iPad the number's line and the message at the largest. **The owner's to change:** one pixel under, and
the 24 px. At the largest size the number's line fills a third of an iPhone's screen, and the message is 53 px with no limit,
two or three words to a row, as iOS's own text is there. Fewer words on a line is a question of its own, still open.

The simulator for iOS 27.2 is on the development Mac since 2026-12-10 (PD6): build 24B8117, 8.3 GB from Apple through Xcode. Asked for as
`27.2` alone, Xcode fetched another build that runs the iPhone Duo and nothing else.

## 12. Exit criteria

1. This plan checked (`check it`) and its fixes folded, before the app is built. **Done 2026-12-09.**
2. Section 11's tests pass, each mutant seen red, and the Mac's own suite is green with section 8's changes 2 to 4.
3. **The devices, in one session** once the app is finished in the simulator and the LLC's account is there (section 3). The app on the
   owner's iPhone and iPad, paired with the development Mac; PM2 and PM4 (PM1, the child's iPad, with the App Store's app since 2026-12-17), and the Blocked
   screen's words written from PM1. Criteria 4 and 5 follow in the same session where they can. Nobody else gets the app, and
   neither v0.2.0 nor the App Store has it, before this.
4. **A second Mac.** The household's devices registered, with the app on them (section 10, stage 2), and the front door installed on
   a second Mac; one device moved from one Mac to the other by its code (section 6).
5. **The ease check, with the App Store's app** (owner, 2026-12-17: "how soon can we get an app store version for an actual test? I don't really think this test is telling us something useful if does not use our actual final install process", then "Yes, move it"). A device that had the app put on it by cable skips six of section 4's nine
   actions. So it runs once the app is in the store and a release of Auster carries the trust page's link
   ([`app-store.md`](app-store.md), criterion 10, the same check), and v0.2.0 goes out before it. Someone in the household other than the
   owner, with an iPhone and an iPad that don't have Auster, starts at the Mac and adds each from what the screens say alone. Fewer than ten actions each, the App Store's three and
   the way to it counted in as section 4 has them (PD1); nothing typed on the device but its own passcode; no choice that leads
   somewhere wrong; no help. Then both devices ask at once, one is revoked, the other's answer finishes, and the first one's
   screen says what happened. A screen recording on each device is the count's source.
6. The guide's Phones and iPads page is written for the app first (`front-door.md`, criterion 6).
7. This plan's header turned as-built. v0.2.0 goes out on the owner's word once criteria 3, 4 and 6 are met; criterion 5 follows it.

**After the ease check, another household:** one the owner knows installs it by the usual line, its devices registered beforehand. The app
needs the front door, so this can't come before the release.

**Then the App Store** ([`app-store.md`](app-store.md)): Apple's review planned (section 10), that plan checked and built, the buttons' tests and Apple's
accessibility audit (section 11), the app in the store, the
link on the trust page (section 8, change 1) with its tests green, and the ease check's first steps run once from the Camera on.

**Rollback:** the app holds nothing the Mac needs. A bad build is replaced by the next; the browser's way stays throughout.

## 13. The owner's decisions

Decided on 2026-12-09, but for PD1's second half.

| | Question | Decided |
|---|---|---|
| PD1 | How people get the app before the App Store has it, and what v0.2.0 waits for | **No TestFlight:** registered devices, then the App Store (section 10). **What v0.2.0 waits for, decided 2026-12-17 ("Yes, move it"):** not the ease check, which is made with the App Store's app after it; v0.2.0 goes out after the devices' session (criteria 3 and 4). The cost: v0.2.0 is public some weeks before anyone new has added a device with it, so no other household is invited until the check passes |
| PD2 | Children under 13 | Their devices registered with the LLC's account, Developer Mode on, until the app is in the App Store ("ok") |
| PD3 | The credential in the web view's store, not the Keychain | Yes: deleting the app then removes everything (recommended, not objected to) |
| PD4 | The conversations and the credential in the device's own backup (iCloud's included) | **Left out, for now** ("i think this is fine until we are further along"): what is asked stays on the device and the Mac. The cost: a new phone starts with no conversations and pairs again. Looked at again before the App Store |
| PD5 | The permanent identifier | `local.auster.mobile`. **Confirmed by the owner 2026-12-17** ("Accept all six", `app-store.md`, AS18); permanent from the first upload to Apple |
| PD6 | Apple's iOS 27 simulator on the development Mac | Yes ("yes to this 100%"): iOS 27.2's, through Xcode |

## 14. Not in this plan

A chat of the app's own; how long the model thinks, offered as each build allows ([answer-quality.md](../concepts/answer-quality.md)); more than one Mac; Siri, Shortcuts, widgets, the share sheet into Auster; notifications; use away
from home ([reaching-home.md](../concepts/reaching-home.md)); Android; auster.chat (phase 7).

**If PM1 finds no way through a child's restrictions,** the candidates are a chat of the app's own, or the app fetching the page
itself, which would bring iOS's question about the local network; either is a different app, and is planned then.

## Review log

| Date | Pass | Lenses | Method | Verified against | Verdict |
|---|---|---|---|---|---|
| 2026-12-09 | 1 | Design, repo and Apple's facts (Fable 5.2); safety, ease and tests (Fable 5.2); a builder's simulation in WebKit on the Mac (Opus 5.5) | Three agents, read-only but for the builder's scratch folder; the name's capitals, the error codes, Developer Mode and the 90 days checked again by hand | `f423222` | needs-rework: no word to the app once the page is up, dead ends in the scan, a 401 taken for success, names with capitals, the tests' means, and TestFlight's review. Folded the same day |
| 2026-12-09 | 2 | The rework itself, against the code (Fable 5.2) | One agent, read-only; its two blockers confirmed by hand in `door/routes.go` and `tests/door-helpers.sh` | `5af1720` | build-ready-with-fixes: `whoami` can't tell that the engine is starting; the test helper's old port; the rule and the cookie with another Mac's code; tests without means; criteria out of order. Folded the same day |

Key paths: `docs/api.md`, `door/`, `common/auster` (`au_cmd_pair`, `au_code_show`), `scripts/phase-4/app/`,
`scripts/phase-4/m9.sh`.
