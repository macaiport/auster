# Changelog

One section per release, newest first. A release is a tag, `v<a>.<b>.<c>`, and a page on GitHub whose
text is its section here. Its heading is `## v<a>.<b>.<c> (YYYY-MM-DD)`, the date the tag is made, and
each change in it opens with one bold sentence saying what a household will notice. Installed Macs read
the first heading of that form to learn which version is out, so a release's commit begins with its own
section; `tools/release-gate` checks both before a tag is pushed (`docs/release.md`). What `main` holds
and no release names yet is under "Unreleased", which a release's commit turns into its own heading.

## v0.2.2 (2026-12-31)

**An update to Auster's own programs: no model or engine is downloaded, and every device stays paired.** No device has
to be paired or confirmed again.

- **A newly paired device says that a person's conversations are on their way, and shows them by itself.** After the
  number was typed at the Mac, the device could say "No conversations yet" for half a minute or more, or wait for a
  tap on a line that spoke of "your other devices". Now, with the device in front of you, it goes on within a few
  seconds of the number, a line at the top says "Fetching your conversations from the Mac." with a wheel that turns,
  and ten of the latest show by themselves. The rest follow: by themselves if you have not touched the screen since,
  otherwise at a tap on a line that says they are here. With something typed, a photo chosen, or conversations of the
  device's own, nothing is shown until you tap that line; send what you are typing first, since the tap loses it.
- **On an iPhone or iPad, Auster's own words follow the text size set on the device.** The lines Auster shows over the
  top of the chat are a little larger than they were at the usual text size, and they grow and shrink with the
  device's own, up to a limit that leaves room for the chat. The message such a line opens and the Mac's pages for a
  new device follow it too. The chat itself, and all of it on a computer, is as it was.
- **Auster's questions in Terminal take `y` and `n`, as well as `yes` and `no`.** Before, `y` got the question again.
  `auster account remove` and `auster history restore` also ask theirs in plainer words.

## v0.2.1 (2026-12-30)

**An update to Auster's own programs: no model or engine is downloaded, and every device stays paired.** Most of it
is one change: a person's conversations are now kept on the Mac. Nothing is carried until you type a number at the
Mac, so read the first three changes before your yes.

- **A person's conversations are now kept on the Mac, and follow that person from one of their devices to another.**
  This is for a person with an account of their own. What is written on one of their devices goes to the Mac, into
  Auster's folder, and from there to their other devices: a conversation begun on the phone is on the iPad within
  about half a minute while Auster is open there, and otherwise when it is next opened. If the chat is in use on the
  iPad then, a line at its top offers the changes at a tap; send what you are typing first, since the tap loses it. A
  new phone, once paired and its number typed at the Mac, gets all of them. Nothing of it leaves the home. A
  conversation of more than about 33 MB, which takes many photos, stays on the device it was written on, and that
  device says so. The Mac keeps up to 2 GB for each person, and takes nothing new while its disk has less than 2 GB
  free. The app needs no update for this.
- **After the update no device carries anything until its number is typed at the Mac.** The update confirms no
  device. A device already paired for a person shows a number of four digits, in a line over the chat, the next time
  Auster is opened on it; in Safari it can take a second opening, so close Auster there and open it again. Nothing at
  the Mac asks for it by itself: type `auster device confirm`, choose the device, and type the number you read on the
  device in your hand. Until then it chats as before and carries nothing. From then on it carries that person's
  conversations, and every conversation already on it goes to that person's account, with nothing more asked. That is
  not taken back: what went to the account leaves it only by being deleted. To stop one device carrying, revoke it
  with `auster device revoke` and pair it again, with Return alone at its number. The number is there so that a device
  that scanned a code meant for another is not given a person's conversations. A new device is asked its number by
  `auster pair` as it pairs; Return alone leaves it paired without them.
- **Devices paired for the household stay as they are: each keeps its own conversations.** Nothing written on a
  shared device is kept on the Mac or carried anywhere, and a line at the top of its chat now says so. Once a day, at
  the first new conversation, a shared device also shows a short message over the chat that says how to give a person
  an account; it closes at Close, or when you start typing. If nobody made accounts, every device of yours is one of
  these. To give someone their own, type `auster pair Sam` at the Mac, with their name, once for each of their
  devices, and scan the code. A shared device made one person's own this way now keeps what is on it, where v0.2.0
  cleared it: every conversation on it becomes that person's, and the device asks first. So leave an iPad that
  several people use shared. A person's device paired for someone else, or made shared, is still cleared, and is
  paired only once nothing of the old is left on it; when the clearing cannot finish, it says so and is not paired.
- **Whoever uses the Mac's account can read every person's conversations.** They are files in Auster's folder, in
  the folder named history. Auster has no command that shows one, and puts none in a log or a report. It says who can
  read them when an account is made, and on the person's own device beside the number. They are in the Mac's backup
  too, where whoever can open the backup can read them.
- **A deleted conversation is kept on the Mac for 30 days.** Deleting it on one device takes it off every device of
  that person. The Mac keeps it for 30 days more, where no device sees it, and then removes it. Until then
  `auster history restore Sam` brings back everything of Sam's deleted in the last 30 days, after asking.
- **`auster history off` stops conversations being carried, for everyone, and `auster history on` carries them again.**
  While it is off each device keeps what it shows, and what the Mac keeps stays as it is.
- **`auster account remove` and `auster remove` now delete conversations.** Removing a person's account deletes that
  person's conversations kept on the Mac, and they cannot be brought back. The second question of `auster remove` now
  says that it deletes everyone's. Either way, what had reached a device stays in that device's storage until the app
  or its data is deleted there, but that is no way back: Auster no longer shows it on that device, and pairing the
  device again removes it. A device that is lost or revoked keeps what had reached it too.
- **`auster pair` asks before it makes an account, and asks whose device it is.** `auster pair Sam`, when no account
  is named Sam, asks whether to make one and shows no code before a yes. `auster pair` with no name asks, once the
  device has paired, whose it is: a person on its list, a new name, or Return alone, which leaves it shared.
- **A Mac restored from a backup gets the conversations back, and offers each person's back by name.** They come with
  the backup, without what was written after it was made. The installer line sets them aside, and every device pairs
  again, as before. When you make a person's account again under the same name, Auster asks whether to give them to
  it, and gives nothing without a yes.
- **`auster status` says what is carried.** For each person's account it says whether its conversations are carried,
  and for each device whether its number was typed or it still waits, and the day it last carried any. It also says
  when carrying is switched off, and whose conversations are set aside after a restore. It shows no number.
- **The Auster app for iPhone and iPad is in the App Store, and the Mac's pages link to it.** It is named Auster AI.
  On an iPhone or iPad, the page a new device meets at the first code now offers the app first, and keeps the steps
  for Safari under "Without the app". With the app a device pairs with no profile. It needs iOS 26 or later; an older
  iPhone or iPad uses Safari, under "Without the app".
- **The chat page can now reach only the Mac.** In a browser, an answer that named a picture at another address made
  the browser fetch it as the answer came, and so did some diagrams; an answer could have used that to tell the address
  something of your chat. Now nothing at another address is fetched, for an answer or for the preview of a web page it
  wrote, and such a picture is not shown. The app never fetched one. A link still opens when you press it. A tool
  server (MCP) at another address, set up in the chat's own settings, no longer works from the page.

## v0.2.0 (2026-12-19)

- **Every device now reaches Auster over an encrypted connection, and each one pairs again, once, after this update.**
  Auster has a front door: a program of its own between your devices and the model, which lets in only the devices
  paired with this Mac, and encrypts what they send and what comes back. The keys of v0.1 stop working when the update
  restarts the server, and `auster key` is gone. The update's question says so before your yes. When its check has
  passed, `auster pair` starts in the same window: take the first phone or iPad, press Return, and scan the code on
  the Mac's screen. The device first learns to trust this Mac, by a profile of Auster's that the page walks you
  through, and then scans a second code, which works once and for five minutes. On an iPhone or iPad this is done in
  Safari. An Android device or another computer waits for a later version of Auster: if your household uses one with
  Auster today, wait with this update, since it cannot be undone. `auster pair` at the Mac pairs each further device,
  whenever you like. Auster is at a new address, beginning https://, so an old bookmark no longer opens the chat. A
  device's earlier conversations stay in its browser at the old address and are not shown at the new one; this Mac's
  own browser keeps its address and its conversations. Once the update's check has passed, `auster rollback` does not
  go back to v0.1. The front door comes with Auster's own programs: no model or engine is downloaded for it.
- **Each person can have an account, and each device a name.** `auster account add` makes an account for a person
  and `auster pair` with that account's name pairs a device for them; `auster account remove` takes an account away,
  with its devices. `auster device rename` gives a device another name, and `auster device revoke` takes away the
  place of one that is lost, sold or given away: it is refused from its next request, and nothing restarts.
  `auster status` lists the accounts and their devices.
- **The household assistant can see photos, on a Mac where its smaller model is the one that fits.** A photo taken
  with the camera or picked from the library is sent with a question and answered. On such a Mac a new build of the
  same model, Magistral Small, comes with the model's vision part: an install fetches it with the model, and on a Mac
  already installed `auster update` offers the build, fetches the part alone (878 MB), tests the build and asks first.
  The question says what each person's context becomes: on a 32 GB Mac, by Auster's arithmetic, 8,192 tokens where it
  was 9,216. A Mac that serves the larger model, Mistral Small 4, keeps it, without photos for now: on photos of the
  kind a household asks about it was wrong more often than right. The chat page shrinks each photo to 1 megapixel
  before it sends it, which loses nothing the model would see. A video is refused, and a HEIC file picked from Files
  is not sent; photos from the library arrive as JPEG. `auster rollback` goes back to the build without photos, and
  it stays there.
- **The household assistant knows what day it is, and that its knowledge is old.** Auster now tells the model today's
  date and that what it knows stops in 2024, with each question. Before, it took the year to be 2023 or 2024, gave
  ages two or three years too low, and named an old president or phone as today's. Now it counts from the right day,
  and says when an answer may have changed. It knows no more than it did.
- **The chat page calls the assistant Assistant, and shows no figures under an answer.** A code such as
  `b7275bkg6tizv` stood under each answer and beside the message box, and the number of tokens, the seconds and the
  speed beside it; the figures are still in the engine's log. On a device that has already opened the page at the
  same address the figures stay until they are turned off: Settings, Display, "Show message generation statistics",
  then "Save settings". An answer from before keeps the code.
- **Auster steps aside when a game or another heavy program needs the Mac's memory, and comes back by itself.** The
  model holds much of what the graphics chip can use. Before, a game opened beside it could break the engine until
  somebody ran `auster restart`, and the two together may have frozen a Mac. Now Auster gives its memory back within a
  few seconds, which cuts short an answer being written, and is there again a few minutes after the other program is
  closed. Meanwhile a question asked in the chat is refused with the reason; `auster status` says it too, and so does
  the question of an update started at such a moment.
- **Auster has an address of its own on your network, so you can rename the Mac.** Your devices used to reach Auster
  by the Mac's own name, so a new name cut every one of them off and hid their earlier conversations. Now Auster makes
  itself an address, at an install or at this update, and keeps it. It also follows the Mac by itself from Wi-Fi to a
  cable and back, and to a new IP address. After a new router, open Auster on the Mac: it asks whether this is your
  home network, and on a yes your devices find it again without pairing. If another device has Auster's address, or
  macOS does not announce it, a notification on the Mac, the app there and `auster status` say so.
- **Auster leaves a smaller Mac more of its memory.** The engine keeps recent conversations in the Mac's ordinary
  memory, so that going back to one is quick, and it could take 8 GB for that on any Mac. Now the limit follows the
  Mac: about 2 GB on one of 32 GB. Going back to a conversation it no longer keeps takes some seconds more before the
  answer starts.
- **Pairing a device again for someone else removes the conversations kept on it.** When a device that was last
  paired with this Mac for one account scans a code for another, the page that asks says so, and removes them once the
  Mac has paired the device, also when the device was revoked in between. Before, they stayed, under the new person's
  name. A question left unanswered, or a code that has run out, removes nothing, and neither does a code for the same
  account.
- **The chat takes text and photos, and nothing from elsewhere on the internet.** A picture given by a web address, a
  video and a sound are refused with the reason, and the engine never fetches anything for a chat. The chat page runs
  scripts from the Mac alone. One account's devices can no longer learn what the engine still holds from another
  account's questions. What a program written for Auster may send is in `docs/api.md`.
- **Auster can be downloaded, with no line to paste.** The release's page on GitHub carries `Auster.dmg`, signed and
  checked by Apple: open it, drag Auster onto Applications and open it there. It asks first, then runs the same
  installer in a Terminal window, where three questions are answered by typing. Opened again later, it opens the chat
  page. The one-line install stays as it was, and a Mac that has Auster needs none of this.
- **A long download says how far it is.** The installer's window said nothing between the start of the model's
  download and its end, which can be hours. Now it says now and then how much has arrived and about how long is left,
  and when all of it is there. A download that stalls is taken up again where it stopped, twice, before the install
  stops and says how to go on.
- **The code for the first device waits for you.** An install used to show it as soon as it ended, often hours after
  anybody had last looked. Now the window waits until you press Return with the phone or iPad in hand, and the code
  then works for half an hour.
- **A Mac restored from a backup is put right by pasting the installer line.** Time Machine's backups leave out the
  model, the engine and the front door's keys. The installer asks one question, which says that new keys are made,
  then fetches the model and the engine again, makes the front door again, checks the server and starts
  `auster pair`: every device pairs again.
- **Auster's app on the Mac has a new icon.** Its rings no longer carry a gear, which read as Settings. The update
  puts the new icon on the app this Mac already has.
- **An Auster app for iPhone and iPad is on its way to the App Store, and this version is ready for it.** Until it is
  there, a phone or iPad pairs in a browser, as above. The app is the chat and a camera for the Mac's codes, and it
  pairs with no profile. Its Settings show who the device is paired for, and hold Scan a new code, Email support, Help
  and Privacy. Scanning a code of another Mac removes the conversations kept on the device and ends its pairing with
  the first Mac; the question says so before it does.

## v0.1.4 (2026-12-06)

**An update to Auster's own programs only: no model or engine is downloaded.** It sees to it that Terminal
finds the command `auster`, and fixes a fault in `auster remove` that could cut `~/.zprofile` short or delete it.

- **The install now sees to it that Terminal finds the command `auster`, and the terminals built into other apps find it too.**
  The line that lets them find it now goes at the end of `~/.zshrc`, which Terminal and those terminals both read;
  it used to go in `~/.zprofile`, which Terminal's own windows and tabs read and the others do not. The install no
  longer asks about it, so a no can no longer leave it out: what the install shows before its question says the line
  will be added, and the install's yes adds it. On a Mac already installed, the next update that asks a question
  says so, and its yes adds the line. If `~/.zshrc` is a link, or a file Auster may not change, Auster leaves it as
  it is and shows the line to add yourself. A line already in `~/.zprofile` stays, and `auster remove` takes it out
  of both files.
- **`auster remove` no longer cuts `~/.zprofile` short, or deletes it, when it cannot write it.** Until now, a full
  disk while `remove` took Auster's line out could leave the file shorter than it was, or delete it. Now the file is
  replaced only when the whole of it was written; otherwise it is left as it was, and Auster shows the line to take
  out yourself. Adding the line takes the same care, and Auster no longer rewrites a file that is read-only or that
  it cannot read.

## v0.1.3 (2026-12-04)

**An update to Auster's own programs only: no model or engine is downloaded.** It adds one command.

- **`auster report` makes a short report on how Auster runs on this Mac, for you to read.** It shows the report in
  Terminal and writes the same lines to the file auster-report.txt in your home folder. It sends nothing and opens
  nothing, and it works while the server is stopped. The report says which version of Auster runs and which build
  of the recipe, with its setting and speed; the week it was made; the kind of Mac, its chip, memory and macOS
  version; free disk space and the number of devices, as ranges; and how the server's checks, starts and updates
  have gone. It never holds a question or an answer, a name, a key, an address, a path, a day or a time, or anything
  else that names this Mac. If you want to share it with the Auster project, read it first, then email the file to
  reports@auster.build.

## v0.1.2 (2026-12-03)

**An update to Auster's own programs only: no model or engine is downloaded.** It changes how Auster finds the
home network, and adds one setting.

- **Auster's server can now start while a VPN app is on at the Mac.** Until now Auster looked for its home network
  on whichever connection the Mac used for the internet, so a VPN that takes over that connection made the Mac look
  as if it were away from home, and the server did not start. Auster now looks at the Mac's Wi-Fi and wired
  connections themselves. It still listens only on the home network it was installed on, never on the VPN, and the
  installer no longer asks for a VPN to be switched off. Whether devices at home reach the server while a VPN is on
  depends on the VPN app: if they get no answer, switch the VPN off.
- **When the Mac is away from its home network, Auster says what happens next.** `auster status` says that the
  server starts by itself once the Mac is on its home network again, and that `auster network`, run at home, records
  a new router. The regular check's notification now says the same, where it used to say only that the server had
  not answered its check. `auster open` and the app now name `auster network` too.
- **The server can be set to answer on other networks too, when someone at the Mac chooses that.** Nothing changes
  for a Mac where nobody does: the server answers only on the home network it was installed on. `auster network
  --any`, typed in Terminal at the Mac, says what it opens and asks first. From its next start the server also
  answers on other Wi-Fi and wired networks the Mac joins. On a network that is not the household's own, anyone on
  it can reach the server, which still asks every device for its key, and anyone there who sets out to can read
  what is sent, the keys included. `auster status` says while the setting is on, and `auster network --home` goes
  back to the home network alone, from the server's next start. A server that is running does not follow the Mac
  from one network to another: devices reach it on the new one after `auster restart`.

## v0.1.1 (2026-12-02)

**An update to Auster's own programs only: no model or engine is downloaded.** It is the first update to go
through the built-in update (`auster update`).

- **When the build your Mac serves is withdrawn, Auster's regular check now tells you, and says why.** Its
  notification gives the reason: a security problem found in it, a connection to the internet by itself, poor or
  wrong answers, a license that no longer lets Auster offer it, or a file its publisher no longer offers. It comes at
  most twice for one build. The assistant keeps serving, since nothing Auster does from a distance stops it; the
  notification names `auster update` when another build is offered, and `auster stop` for a security problem or a
  connection to the internet when none is.
- **`auster status`, `auster rollback` and the update give the same reason, in the same words.** A build replaced by a
  newer one, or by the same files with corrected figures, is called replaced, not withdrawn, and `auster rollback`
  goes back to it without `--withdrawn-ok`.
- **An update that cannot fetch again a file its publisher no longer offers now says what will work.** It used to
  say that pasting the installer line again would fetch it, which cannot work. It now names `auster rollback` when an
  earlier build is kept on the Mac, and otherwise `auster remove` and a fresh install, after which every device
  needs a new key.

## v0.1.0 (2026-12-02)

**The first alpha, with one recipe: the household assistant.** It is in use in one home for now, and not yet
ready for others. Fixes come as v0.1.1 and up, through the built-in update.

- **Pasting one line into Terminal installs the assistant.** Everyone in the home can use it from their phones
  and iPads, and the questions stay in the home. The installer first checks that the Mac can run it: Apple
  Silicon, 32 GB of memory or more, macOS 27 or later, and room on the disk. A Mac that cannot is refused
  before the large download, and nothing is left behind.
- **It picks the model that fits the Mac.** Mistral Small 4 (a 44.4 GB download) on a Mac with 64 GB of memory
  or more, and Magistral Small (14.3 GB) on the rest. Each file comes from its publisher (the engine,
  llama.cpp's `llama-server` b12359, from GitHub; the model from Hugging Face) and is checked against a fixed
  sha256 before it is used.
- **Each phone or iPad gets its own key, shown as a QR code to scan.** The key is written beneath it too, for
  a camera that cannot copy it (`auster key add`; `auster key revoke` takes one away).
- **An app named Auster opens the chat page on the Mac itself.** It has Auster's icon, and the install puts it
  in the Applications folder of your home folder, as its question says. `auster key copy` puts a key on this
  Mac's clipboard for its browser, never your other devices', and clears it when you press Return.
- **The assistant starts on its own when you log in.** It serves only on the home network it was installed on,
  and Auster checks that it refuses any request without a key: after a start or an update it stops a server
  that does not, and its regular check tells you.
- **Auster tells you when an update is waiting.** `auster update` runs it in a Terminal window that shows every
  step. A new model is tested on this Mac before it serves, and `auster rollback` goes back to the one before.
- **`auster status` says what is serving and anything that needs you.** `auster remove` takes Auster off the
  Mac.
- **Time Machine leaves out the model and the engine.** They can be fetched again, so they do not fill the
  backup disk.
