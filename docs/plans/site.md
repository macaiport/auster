# auster.build: the guide, as a site

> **🔧 As-built (2026-12-20): launched** (section 10, step 4; `SPEC.md`, item 7). Live at `auster.build` from v0.2.0's
> commit `2af52e2`, deployed and applied by the owner from the website's repository (its issue 8, and its `aebf631`):
> production deployment from `release`, the outside check passed on 15 paths, each byte for byte the build; `http://` and
> `www.` redirect; DMARC `p=reject`, TLS 1.2 at least, no CAA, Web Analytics off by a Configuration Rule; DNSSEC on and
> waiting for the registrar's DS record. Here: the tag `site/prod-2026-12-20`, the README's line and its link (T146 now
> holds the README's copy equal), and `docs/release.md` step 9. Deviation: the launch came a day after the release (UTC),
> not the same day. Still to read back and record: the accounts' two-factor sign-in (section 8), which is the website's
> session's and the owner's. **Verify against:** `README.md`, `docs/release.md` (step 9), `tests/t146*`.
>
> **🔧 As-built (2026-12-19): the guide rewritten for v0.2.0** (`SPEC.md`, "The way to v0.2.0", item 5), each sentence read
> against the code as it stands on `78dd578`. **Rewritten:** Home (the app, photos, today's date, stepping aside, pairing
> and encryption; what is planned), Install (the download first, the three typed answers, three background jobs, "If it
> stops part way", the sha256, and the one line kept), Phones and iPads (whole: the app, pairing by `auster pair`'s two
> codes, the browser's trust step, accounts, photos, where conversations are kept, Auster's own address, a new router, the
> risks as they now are), Daily use (`auster status`'s lines, a game, backups without the front door's keys, the commands
> of `au_usage` with `key` gone and `pair`, `device` and `account` in), and words in Updates, What leaves the Mac, Removing
> it and Measured. **New:** Privacy, `/privacy/`, as `app-store.md` section 7 gives it, with `reuse-window.md`'s sentence;
> ten pages now. **Help** was written and left out of `pages.tsv` until `support@auster.build` took mail, since nothing
> may link to a page not built (T150); listed the same day, eleven pages (owner: "support@auster.build works"); and
> "an alpha" left the home page's status (owner: "change the guide to remove the word alpha", T149). **`site/build`** reads
> `download/pin.tsv` and fills `{{download-size}}` and `{{download-sha256}}`; `<!--download-->` and `<!--no-download-->`
> blocks hold the two forms of the Install page, and `--no-download` chooses the second (`mac-download.md`, section 10).
> Deviations: **(1)** none any more: at first a missing `download/pin.tsv` gave the form without the download; the same
> day `site_tree` came to copy the pin, a missing pin fails the build unless `--no-download` is given, and T146 reads
> the form with the download. **(2)** The one-line
> install's words stand twice in `install.html`, once in each form, since a block cannot move. **(3)** Three v0.1
> obligations went or changed, section 9 says why. **(4)** Privacy does not link to Help, and no page links to the App
> Store, until each is there (T150, T147). **(5)** The Install page gives the order of the questions as the installer asks
> them (the list, then awake, people, the device's name: `common/driver.sh`, `au_step6_question`), not as
> `mac-download.md` section 10 has it. **(6)** Daily use's commands are still checked against `au_usage` by hand. Not done
> here: the design audit gate, then (see below). **Verify against:** `site/`,
> `common/auster` (`au_usage`, `au_status`, `au_cmd_pair`, `au_cmd_device_revoke`, `au_cmd_account_add`, `au_open_home`,
> `au_remove`, `au_app_put`), `common/driver.sh` (`au_facts`, `au_step6_question`, `au_step7_model`, `au_pair_end`,
> `au_again`), `common/auster-check` (its sentences), `door/pages.go`, `door/engine.go` (`dateLine`), `download/open.sh`,
> `phone/Auster/Model.swift`, `docs/phase-4.md` (ML4, ML5 and the second Mac).
> **Fact-checked the same day** by a second reading of the pages against the code, and its fourteen findings folded: the
> wait after a game is "a few minutes" (`docs/phase-4.md`: 5 minutes, and 4 to 44 in other runs); what each of the app's
> screens means; where the SHA-256 shows; when the install's window may be closed; the Desktop copy; what a browser keeps
> at a code of another Mac; the microphone and the Settings rows on Privacy; and `privacy-on-device`, whose sentence
> changed in `app-store.md`, in section 9 and on the page together, since the Mac's name and key are in the device's
> backup (`Model.swift`, `leaveOutOfBackup`). The check also found a fault of the installer on a Mac restored from a
> backup, fixed in `common/driver.sh` with T289; Daily use describes the fixed run. Further to verify against:
> `phone/Auster/Settings.swift`, `phone/Info.plist`, `door/pair.js`, `common/driver.sh` (`au_move_words`).
> **Re-checked after the fold** by a third reading, of the folded sentences alone, which found: Phones and iPads promised
> that a computer pairs by scanning, which no computer can, and which nobody has tried (`front-door.md`, M7 not pursued),
> so the page now says that Android devices and other computers wait for a later version (owner, 2026-12-19, asked
> whether to keep them as not tried yet or say they wait: "Later release"); a device restored from its own backup also gets the "isn't paired" screen; on a restored Mac
> the downloaded Auster only says the chat cannot open; and a restored Mac with a newer version out got the move's words
> ("the old keys stop working"), now the restore's (`au_move_words`, T289's second case). **Design audit gate passed**
> the same day: `style.css` and `frame.html` unchanged, no class or element the style lacks, each page looked at 320 and
> 1440 wide, light and dark, none wider than the screen.
>
> **🔧 As-built (2026-11-28):** partial. Section 10's step 2, this repository's half, is built: `site/build`,
> `site/frame.html`, `site/pages.tsv`, `site/style.css`, `site/_headers`, and the Home, Install, Phones and iPads,
> Updates, What leaves the Mac, Measured and Not found pages; T145, T146, T147, T149 and T150, each with the mutants
> section 11 lists; `tests/run.sh`'s mutant copy list. **Step 3 but Help is built too (2026-11-29):** the Daily use and
> Removing it pages, `pages.tsv`'s two lines (Daily use in the header after Phones and iPads, Removing it in the footer
> only, after What leaves the Mac), and T148 with its three mutants. Not built: Help (it waits for SD6), step 3's design
> audit gate and its entry in `docs/conventions.md` section 3, the website's half, and the README's line (the launch).
> Step 3's deviations: T148 reads the marked elements in two builds, one with a release and one with none, so that a
> marker inside a released or unreleased block is caught; it requires each phrase on exactly one line of its file, each
> id marked once in the whole site, by an element closed on the line it opens on, and no marker for an id section 9
> lacks; a plan's line is covered only by a row naming that plan. T150a's link moved from `/use/`, now built, to
> `/help/`. Daily use lists the commands in `au_usage`'s order, and says the account that installed Auster must log in,
> as B9 does. Step 2's deviations: the frame has a sixth placeholder, `{{robots}}`,
> since the robots meta belongs in `<head>` and the preview note in `<body>`; the colors were first the mark's, then
> changed to the website's, as SD7 says; `/404.html` is a line of
> `pages.tsv`, linked from nowhere, so it has no `aria-current`; the footer leaves auster.works out until that site is
> live. After the build: a fact-check of every page against the code corrected eleven sentences (the engine is
> started offline, not cut off from the network; the larger model comes from Unsloth's repository; `auster rollback`
> puts programs back only after a failed server check; the check job runs every four hours, and does nothing at all
> with `_update` gone), and found the installer saying "20 GB" for a floor of 20 GiB, now "21.5 GB" in
> `common/driver.sh` and T144. Looked at in a browser, phone width and desktop, light and dark: the line wraps
> whole, and copies as 191 bytes with no newline, equal to `install.sh`'s. Still to confirm before the launch: an
> iPad reading the key's code from Terminal (the beta's first gate) and `key copy` keeping the key off other
> devices (the app plan's section 8). Verify against: `site/`, `tests/site-helpers.sh`, `tests/t145-site-build.sh`
> to `tests/t150-site-links.sh`, `common/auster` (`au_usage`, `au_status`, `au_remove`, `au_left`, `au_app_remove`) and
> `install.sh` for the two new pages. **The preview is live** since 2026-11-29 at `preview.auster-build.pages.dev`, built
> from `b64add4` and uploaded by the website's deploy with the owner's approval; checked from outside by the website's
> session (ten paths byte for byte, the headers, the folder redirects) and again here (200, 404 for an unknown path,
> the CSP, HSTS and noindex headers, no script, the live line equal to `install.sh`'s). Measured on the way: Cloudflare
> records Auster's commit on each deployment; `/install` answers 308 to `/install/`; a new deployment's own address
> answers 522 for about twenty seconds before it serves.
>
> **Triple-checked 2026-11-28 — build-ready-with-fixes, corrections folded (pass 1 and its fitted re-check).**
> Asked for by the owner on 2026-11-28 ("Yes, write it and check it"), who wants a preview he can show a
> reader and discuss before the site is launched. Phase 2: the guide is the v0.1 plan's exit criterion 4, and
> Auster's own sentences already send people to it. Code and plans are cited by function name, section or
> decision at `781579d`.

## 1. Why now

**The program already points at a guide that does not exist.** Eighteen lines in `common/auster`,
`common/driver.sh` and `common/updates.sh` tell a person to paste "the installer line from the guide"
(`git grep -c 'from the guide' -- common`: 10, 5 and 3), and `install.sh`'s usage says "install the recipe the
guide names" (`install.sh:54`). Today the only copy of that line is the comment at the top of `install.sh`.

**The v0.1 plan does not close without it.** Its exit criterion 4: "The guide says what is sent, how to switch
the check off, how to go back, what an unattended Mac does not tell anyone, and that no update for months does
not mean all is well." Nine more lines in the plans say what the guide says or asks (section 9).

**What is already settled** (`CLAUDE.md`, "Name and home"; the website's own plans): `auster.build` is the
technical site, for how to use Auster, support, what it works with and the road map. Its source is kept in
this repository, so that it changes in the same commit as the code it describes. Until a second household can
install, the domain is to redirect to this repository. How it is published "is not decided yet": that is this
plan.

**What exists for it in the website's repository, auster.works** (its Cloudflare plan, partly built): the
`auster.build` zone in the project's Cloudflare account; a temporary 302 redirect to this repository,
**declared in its settings file and not yet made** (made by its first confirmed `cf:apply`); a script that
declares the account's settings in that file and checks them against the live account; a deploy script; and
the tokens they use. That plan names "`auster.build` as a site" as outside its scope and expects the change.

**Between the release and the launch** (SD5), testers get the line from the invitation (the private beta
plan), and the program's sentences point at a guide that is not yet live. v0.1's exit criterion 4 closes at
the launch, not at the cut of v0.1.0.

## 2. What it is

**The Auster guide:** a static site of ten pages and a "not found" page (nine listed until Help is: section 4), one per thing a household does or
needs to know (section 4). Its header says "Auster, the guide", the name the program already uses; "build"
already means a model build on its pages, so the site never calls itself "Auster Build". It holds no form, no
script, no cookie, no analytics and nothing fetched from another site. Every page that describes what Auster
does describes the released version, never `main` ahead of it.

It is not the essays (auster.works) and not a second README. The README stays the repository's front page for
people reading code; the guide is for a person deciding whether to install, installing, and living with it.
Each links to the other, and to auster.works.

## 3. Decisions for the owner

**Decided 2026-11-28** (the owner: "Go ahead"): SD1 to SD10 as recommended below. Still to give, before Help is
built: SD6's name of who reads the mail. SD6 was amended on 2026-12-01: replies go
out through Resend; and on 2026-12-14: the pages name no mail service, and receiving moves to Resend. SD11 was raised on 2026-11-29,
after the check, and **decided the same day by the owner, for now: one token, as today,** to be revisited at his desk in a day or
two, since a token limited to Pages takes several screens to set up.

| # | Question | Recommended | Why |
|---|---|---|---|
| SD1 | How the pages are written and built | **Plain HTML page bodies in `site/`, put together by a bash script, `site/build`,** that adds the shared frame and fills in the values that must come from the code (section 5). No Node, no site generator and no `package.json` in this repository | The repository's own stack (bash 3.2 and what macOS ships), so its tests run in `tests/run.sh` like every other. Anyone with a Mac can build the site from a commit. The script sits in `site/` so that a fix to it can ride a correction (SD2). The alternative, Eleventy as auster.works uses, writes more pleasantly in Markdown but brings Node and a lock file into the public repository and a second test runner |
| SD2 | Which commit the public site is built from | **The commit `release` names,** or a correction made on top of it whose only changes are under `site/`, pushed to a branch of its own and merged into `main`, then that commit (not the merge) deployed | The guide never describes something the release does not do. A commit of `main` cannot serve: `docs/release.md` step 8 puts `## Unreleased` back on `main` after every release, so `main` always differs from `release` outside `site/` |
| SD3 | Who deploys, and with what | **Claude, on the owner's "publish", with the website's tools** (since 2026-12-30, `docs/release.md`, step 9; before that the owner, by hand): a new deploy script there takes a commit of this repository, builds it from a clean archive (`git archive`, as `docs/release.md` step 5 does) with no token in the build's environment, checks SD2, uploads, then runs the outside check (section 11). Never a side effect of a push | The deploy tools and the account's settings already live in the website's private repository, and nothing here holds the account's identifiers or a token. A deploy that ships what a commit holds, from an archive of it, can be checked against that commit by anyone |
| SD4 | Where Cloudflare's settings for `auster.build` are declared | **The website's settings file,** changed there under its own plan and check (section 7) | One file and one check for the whole account, changed through the API and read back |
| SD5 | When `auster.build` becomes the site | **After v0.1.0 is released and exit criteria 1 to 5 pass,** as the owner's act, like the website's own launch. Until then the redirect stays | A guide whose installer line answers 404 (no `release` yet) would be worse than the redirect |
| SD6 | The support addresses, and who is named as reading them | **`support@auster.build`, with `reports@auster.build` beside it for `auster report`,** forwarded by Cloudflare's Email Routing to the owner's mailbox. Set up by the owner in Cloudflare's dashboard, where the destination is verified; the destination is named in no file of either repository. The Help page names who reads the mail, as the report plan's section 6 requires (the name is the owner's to give). **Amended 2026-12-01 (owner): replies are sent through Resend,** as `support@auster.build`, from the owner's mail program by Resend's SMTP server, so that a reply no longer shows the mailbox's own address. Email Routing still receives. Resend's own receiving was not used then: it stores every message and hands it to a webhook rather than a mailbox, and its `MX` must be the domain's first. **Amended 2026-12-14 (owner), twice. The pages name no mail service:** Help and the privacy page say the mail is carried and kept by the services the developer uses to receive and answer it, as any email is, and name none of the services ("why don't we just say something generic that does not have to be changed? Having email reside on an email server is normal expected workflow..."). **Receiving moves to Resend** ("let's move the emails off of cloudflare an onto resend so we can automate responses, hopefully, eventaully via auster and a support repo"). What made it the wrong choice on 2026-12-01 is what the automation needs: Resend takes every message sent to the domain, sends a notice to a webhook, and hands the message out by its Receiving API; nothing reaches the owner's mailbox unless code of the project's forwards it (Resend's documentation, read 2026-12-14). The switch is the website's DNS (section 10, step 5) and the owner's steps in both dashboards; the addresses do not change. **When: with the automation, after v0.2.0** (owner, 2026-12-14: "With the automation"; `SPEC.md`, "After v0.2.0"), since before it nothing of the project's reads what Resend receives. Until then Email Routing receives, as above. Opening the Resend account, adding the domain there and holding its API key (in the owner's Keychain or mail program, in no file of either repository) are the owner's steps | The report plan and SPEC already name `reports@`; a household with a question that is not a report should not write to an address called reports. No existing token covers Email Routing, and none is given it |
| SD7 | How it looks | **The brand already here (`docs/brand/`) and the website's colors and system fonts,** copied into `site/style.css` with a header saying they come from the website's stylesheet, which is the original; a plainer layout for reading and copying commands; light and dark by `prefers-color-scheme`, with no switch | Two sites of one project should look related. The tokens pass WCAG AA in both schemes (computed by the design lens: text 16.18 and 13.80, links 6.76 and 9.24, on code 5.66 at the least) |
| SD8 | A preview to show a reader before launch | **A preview build of `main`, uploaded to the same project under the branch name `preview`,** answering at `preview.<the project's subdomain>.pages.dev` (Cloudflare's documented branch alias, confirmed at the first upload), never indexed, with a note at the top of every page. **It is public:** anyone with the address can read it, and every upload stays reachable at its own address until deleted. Cloudflare Access could make it private, at the cost of a sign-in for the reader | The owner wants to discuss the site with a reader before it is public (2026-11-28). A preview costs no domain change |
| SD9 | HSTS preload for `auster.build` | **Decide after measuring** whether `.build` is already on browsers' preload list as a whole; if not, whether to submit it. Production sends `Strict-Transport-Security: max-age=31536000; includeSubDomains` either way | A first visit over plain HTTP, before Cloudflare's redirect to HTTPS, is where a network attacker could change the line. Preloading closes it and is slow to undo |
| SD10 | One Cloudflare account for both sites, or one each | **One, for the beta,** with every read of the deploy token asking the owner first. **Measured 2026-11-29 by the website's session: it does not ask today** (two reads ran with no prompt); the owner is choosing between making it ask and accepting it | A separate account is the only way that no other site's deploy can reach this one. The cost is a second account and its own tokens; revisit if the website's build grows dependencies |
| SD11 | Which token Wrangler is given | **A token limited to uploading to Pages,** for every upload of either site, made by the owner and kept outside both repositories; any broader token stays with `cf:apply`, which reaches Cloudflare's API with Node's own `fetch` and no third-party package | Wrangler is an npm package with dependencies of its own. No token that can change `auster.build`'s DNS should pass through it, since that domain serves the line households paste into Terminal (section 8). **Decided 2026-11-29, for now: one token,** to be revisited in a day or two. Meanwhile what guards the line is the outside check after every deploy, the guide's build run in the website's sandbox, and Wrangler pinned to one version |

## 4. The pages, and what each must say

Each page lists the obligations it carries (section 9). In the page, the element that says it carries
`data-obligation="<id>"`, written by the page's author, and holds the row's word (T148).

| Page | Path | Says | Obligations |
|---|---|---|---|
| Home | `/` | What Auster is, in the README's words, with the download in place of the pasted line; **what it can and cannot do:** it answers in the app and in a browser, sees a photo where the smaller model serves, answers can be wrong, it does not search the web and is told today's date, it works at home only unless someone at the Mac chooses otherwise (linked to Phones and iPads), it steps aside for a game, how fast it is on the two Macs measured (linked to Measured); the status, made by the build (section 5); what this version does (pairing, encryption, an account for each person, a person's conversations kept on the Mac and carried between their devices, updates on a yes) and what is planned (in plain words, no date promised; nothing about children, `children.md` CG16); who can install, in one line; "What leaves the Mac" linked in its first screen | |
| Install | `/install/` | **Before you start:** each requirement with where to check it, as before, with the smaller model's download counted with its vision part, "start the install again" after a VPN, and the account that stays logged in. **Download and install** (`mac-download.md`, section 10): the link and the size, made by the build; the steps, each a sentence, with macOS's one question as ML5 found it and the three typed answers in the installer's own order; the wait; the first device's code at Return. **The question, and what a yes writes:** that the engine is fetched and run first; the list; Auster's folder, the three background jobs, the app (none added beside a downloaded one), the line in `~/.zshrc`, Time Machine; never download the engine by hand. **If it stops part way:** open Auster again, or paste the line again; a slow download taken up again twice; `auster pair` when the window was closed before a device paired. **To check the download:** the pin's sha256 and `shasum`. **By one line in Terminal instead:** Terminal, the line (section 5), "The line ends with `<id>`", where it fetches from, never by mail or message, macOS's warning at a paste. `--check`. With `--no-download`, or no pin: the one line first and no word of the download | `install-engine-first`, `never-by-hand` |
| Phones and iPads | `/devices/` | That each device pairs once and what it sends is encrypted; **the app** (Auster AI), and that until it is in the App Store a browser is the way (one paragraph, to go when it is there); **pairing:** `auster pair` at the Mac, the two codes, with the app and with a browser (the trust step as the front door's page gives it, Safari only on iOS, the certificate elsewhere), how long a code lasts, what the profile can vouch for and how to remove it; **an account for each person:** `auster account add`, `auster pair <name>`, `auster status`, `device rename`, `device revoke`, `account remove`, `device confirm`; **the number** a person's device shows, typed at the Mac, and why; **a device paired again for someone else:** a shared device made a person's own keeps everything, every other way clears; this Mac's own browser (the app Auster, `auster open`); **photos:** the camera, the library, only where the smaller model serves, a film refused; **where conversations are kept** (`history.md`, section 7, item 10): a person's on the Mac and on each of their devices, what a device already held, a household's devices each keeping their own, who at the Mac can read them, the 30 days after a deletion and `auster history restore`, the device's own copy; **a lost or revoked device;** `auster history off` and `on`; **a Mac restored from a backup:** `history/restored`, offered back by name, and `auster status`; what the app says when it cannot reach the Mac, and why; **a child's device under Screen Time** (`phone-app.md`, PM1): the two addresses a parent adds to the approved websites, which the app shows from 1.0.1, and that one setting alone was tried; **at home only:** the VPN's sentences as before, Auster's own address that nobody types, nothing to set on the router, a new router ("Yes, this is home", or `auster network`), `auster network --any` with what it opens now, `auster stop`, `--home`. **The risks, plainly:** a paired device stays paired; others on the network see that Auster is there; a browser's profile trusts this Mac's authority for `.local` names; whoever sits at the Mac pairs | `router-address`, `own-address`, `any-network`, `history-number`, `history-household`, `history-admin-reads`, `history-deleted-kept`, `history-lost-device`, `history-restored` |
| Daily use | `/use/` | `auster status` and what it says, the engine's and the front door's last starts, the engine waiting, the accounts and their devices and the setting for other networks among it; stop, start, restart; keeping the Mac awake; **a game:** Auster gives the memory back and comes back by itself; **what a restart of the Mac means:** the server comes back once someone has logged in to the installing account, and with FileVault on nobody can be logged in until the disk is unlocked. **Backups:** Time Machine leaves out the model, the engine and the front door's keys, and why; that the conversations kept on the Mac are backed up, and that a deleted one stays in older backups; a Mac restored from a backup fetches them again, every device pairs again, and each person's conversations are offered back by name; other backup software may not read Time Machine's mark. **The commands,** one line each with what it does: every command `au_usage` in `common/auster` names, checked against it by hand at each release | `restart`, `other-backup`, `history-old-backups` |
| Updates | `/updates/` | The daily check and its notification; `auster update` in Terminal; `auster rollback`; withdrawn builds once they ship. **How to switch the check off:** in Finder, Go, Go to Folder, paste `~/Library/Application Support/Auster/`, and move `_update` to the Trash; pasting the installer line again turns it on. **A Mac that nobody sits at tells nobody,** a withdrawal included. **A Mac installed from a named version, or whose checks are off, is never told.** **No update for months does not mean all is well** | `check-off`, `go-back`, `unattended`, `no-news`, `named-version`, `off-not-told` |
| What leaves the Mac | `/network/` | D3.10's "What is sent" and "Who is never asked", in full and in plain words: two requests to GitHub on each check, the same whether or not anything is waiting, naming curl and its version and nothing of Auster's; one more at install or update, to learn which version is current; before an update's question, a question about each file the Mac does not yet hold; GitHub sees the Mac's address and the time; a download is seen by Hugging Face and the servers it hands the download to: the address, the file and the time, with no login. The hosts the install reaches. Nothing about the household, its questions or its answers, ever. Who is never asked | `what-is-sent`, `never-asked` |
| Help | `/help/` | **When something goes wrong:** a phone that cannot connect (other Wi-Fi, a VPN, or the router gave the Mac a new address: `auster restart`); after a restart with FileVault; an install that stopped (open Auster again, or paste the line again); "not found" before the first release. **How to ask:** the address (SD6), what to include, **never a key**; for now by email, not public issues; security problems through GitHub's private vulnerability reporting (`SECURITY.md`). **What happens to a message:** who reads it, that the mail is carried and kept by the services the developer uses to receive and answer it, as any email is, naming none of them (SD6, amended 2026-12-14), what a mail's headers carry, how long it is kept, and the rest of the report plan's section 6 list (the legal basis, never published, shared,
  sold or combined, access and deletion, not in public), from the first day, not only once `auster report` ships. Once `auster report` ships, its field list, built from `docs/report-fields.tsv` (report plan RD4) | |
| Removing it | `/remove/` | `auster remove`, its two yeses (the first also deletes the front door's keys), and what is left: macOS's record that the three background jobs are switched on, which Auster cannot delete; the downloaded app, moved to the Trash by hand; Auster's profile on a device paired in a browser; that the second yes deletes everyone's conversations kept on the Mac, `history/restored` among them, and what each device and each backup still keeps; **removing one person:** `auster account remove` deletes that person's conversations on the Mac, whole; `install.sh remove` for an install that stopped early | `history-remove-all`, `history-account-remove` |
| Measured | `/measured/` | Which Mac, which build, which figures, dated, with the engine's version (section 5): the README's figures, one table per build so that it fits at 320 pixels; the second Mac's one install, of 32 GB, in a paragraph | |
| Privacy | `/privacy/` | `app-store.md`, section 7, whole: its seven obligations, each in a marked element; the developer called "the developer named on Auster's page in the App Store" until the app is in the store; `support@auster.build`; what a tapped link, an export, the camera and the local network do; that a code for another Mac or account removes the conversations on the device (AS15), but for a shared device made a person's own (`history.md`, HD18); what is kept on the household's Mac, who can read it and how it is deleted (`history.md`, section 7, item 10); `reuse-window.md`'s sentence on the time to the first word; a link to What leaves the Mac. No link to Help until Help is built. Footer only | `privacy-not-collected`, `privacy-own-mac`, `privacy-on-device`, `privacy-on-mac`, `privacy-apple`, `privacy-mail`, `privacy-children`, `privacy-remove`, `reuse-hint` |
| Not found | `/404.html` | That the page does not exist, and a link home. Without it, Cloudflare answers an unknown address with the home page and a 200 | |

**The header** carries six links, in this order: Install, Phones and iPads, Daily use, Updates, What leaves the
Mac, Help. **The footer** carries every page, the source on GitHub, the security policy and auster.works. Both
are made from `site/pages.tsv`, so a preview lists only the pages it built. Each household page ends with a
"Next" link to the next page in `pages.tsv` that was built, made by the build like the header.

**Privacy, at `/privacy/`, is in since 2026-12-19** (AS17, (owner, 2026-12-14: "Yes, in v0.2.0"); `app-store.md`, section 7): after
Measured and before "Not found", with no place in the header. **Help was written before it was listed:** its body is
`site/pages/help.html`, by its row above, with "Auster stopped while a game was open" (`give-way.md`, section 10). It joins
`pages.tsv` (a line `/help/`, `Help`, `Help`, `help.html`, `-`, after What leaves the Mac) once `support@auster.build` takes
mail, and Privacy gains its link to it then. **Listed 2026-12-19** (owner: "support@auster.build works"), with Privacy's link,
and with its two sentences as written, the owner's to change: who reads the mail, the developer named on Auster's page in the
App Store (SD6), and how long a message is kept, as long as it takes to answer it and to mend what it tells of.

**Words.** Page text follows `docs/conventions.md` section 2. A term a household would look up is said in words
the first time on each page: Terminal, a key, the home network, FileVault, Time Machine; "the data root" is
"Auster's folder". Sizes as Finder gives them, memory as About This Mac does. Never on a page: "CDN"
("Hugging Face's servers"), "launchd" ("macOS's list of background jobs"), "plain HTTP" without what it means,
"volume" ("disk"), "checkout", U-numbers and decision ids. Where something has gone wrong: what happened, then
the way on. Each `h2` that carries an obligation has a stable `id`.

## 5. Values that come from the code, never typed

The build fills these in, so that the page cannot drift from what installs:

- **The installer line:** the line in `install.sh`'s header, with `<recipe id>` replaced by the household
  recipe's id, read from `registry.tsv` (its `recipe` line whose third field is `household-assistant`). The
  build fails, with `site/build:` and the reason on standard error and exit 1, unless the id matches
  `install.sh`'s own `AUSTER_RE_RECIPE` (read from `install.sh`, not typed again), exactly one line of
  `install.sh` begins `#   /bin/bash -c "` (today line 4) and it fetches `refs/heads/release` (line 23 names that
  ref in prose, so a count of the ref alone gives two), and the filled-in line is exactly
  `/bin/bash -c "$(curl -q --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh)" auster-install `
  followed by the id, every byte of it printable ASCII (0x20 to 0x7E). The id is substituted first; the
  exact-form check leaves no `&`, `<` or `>` to escape. It goes into `<pre class="line">` with nothing else: no element, no newline, the
  closing tag on the same line. No copy button (a button needs a script); one click selects it whole (section 6).
- **The recipe id alone,** for "The line ends with `<id>`".
- **The version and its date:** the first heading of `CHANGELOG.md` matching
  `^## v[0-9]+\.[0-9]+\.[0-9]+ \([0-9]{4}-[0-9]{2}-[0-9]{2}\)$`. Anything else, `## Unreleased` included, counts as
  no release (in a preview, the first version heading below any `## Unreleased`, since `main` gets that heading
  back after every release). **The status sentence** is the build's: with a release, "Version vX.Y.Z of DATE"; with
  none, "Nothing is released yet". The word "alpha" appears nowhere (it ended the status until 2026-12-19; owner, of the
  App Store's review: "change the guide to remove the word alpha"; `app-store.md`, AS12).
- **The engine's version** for Measured: the tag (field 4) of the `engine` line named (field 3) by every build in
  the household recipe's latest `order` line. The build fails if those builds name different engines or the
  engine is not in the registry.
- **Released and unreleased text:** a page body may hold `<!--released-->` … `<!--/released-->` and
  `<!--unreleased-->` … `<!--/unreleased-->`, each marker on a line of its own; the build keeps one and drops
  the other.
- **The download** (since 2026-12-19; `mac-download.md`, sections 9 and 10): `download/pin.tsv`'s one line gives the
  image's size (field 5), shown as Finder gives it, and its sha256 (field 6), as `{{download-size}}` and
  `{{download-sha256}}`; the link is `https://github.com/macaiport/auster/releases/download/{{version}}/Auster.dmg`.
  The build fails on a pin that is there and not in form: one line, `auster-download`, `1`, `Auster.dmg`, a size and 64
  hex digits. A body may hold `<!--download-->` … `<!--/download-->` and `<!--no-download-->` … `<!--/no-download-->`,
  by the same rules as the released blocks and never inside one: the first is kept when the pin is there, a version is
  released and `--no-download` was not given, the second otherwise. Without `--no-download` a missing pin fails the
  build. In a preview of `main` the link names the last
  release, which may carry no image.
- **The preview** (SD8), only with `site/build --preview`: the note "Preview, not the published guide: it
  describes work not yet released, and may change." first in `<body>`; "Preview · " before each `<title>`; a
  `robots` meta of `noindex`; and `X-Robots-Tag: noindex` for every path.

Placeholders, each replaced literally (never through a regular expression, `sed`'s replacement or `awk -v`,
which mangle `&`, `/` and `\`): in the frame `{{title}}`, `{{nav}}`, `{{footer}}`, `{{preview}}`, `{{body}}`; in
a body `{{install-line}}`, `{{recipe-id}}`, `{{status}}`, `{{version}}`, `{{date}}`, `{{engine}}`. Any `{{` left
fails the build. Anything else on a page is written by hand, and a claim about a measurement is dated.

## 6. How it is built

```
site/
  build             bash 3.2, awk and sed, like tools/release-gate and tools/mint-id
  frame.html        the shared head, skip link, header, footer
  pages.tsv         one line per page: path, title, nav label, body file, its obligation ids
  pages/*.html      each page's body
  style.css         SD7
  _headers          the response headers below
site/build <out> [--preview]
```

- **It finds the repository** from its own path (`$(dirname "$0")/..`), so the tests run it on a copy of the tree.
- **`<out>`** is made if it does not exist, and refused, untouched, if it holds anything (`ls -A`). The build
  writes only there, its own temporary files in a `mktemp` folder in `$TMPDIR` that it deletes on any exit. It
  reads only `site/`, `docs/brand/`, `install.sh`, `registry.tsv` and `CHANGELOG.md`, makes no network request
  and runs no `git`.
- **Paths:** `/` is `index.html`, `/install/` is `install/index.html`, `/404.html` is itself.
- **Assets:** the header's mark, `docs/brand/mark/auster-mark-side-bold-{light,dark}.svg`, by `<picture>` with
  `prefers-color-scheme`, `alt=""` inside the home link beside the name; the tab icon, since 2026-12-14 the app icon
  flattened, `docs/brand/app-icon-glass/tab-icon.svg`, the same in both schemes, by one `<link rel="icon">` (it was
  the bold mark, one for each scheme). Copied into `<out>/assets/`, never edited.
- **The head:** `<meta name="color-scheme" content="light dark">`, the page's `<title>`, the stylesheet.
- **Accessibility:** "Skip to the text", first in `<body>` after the preview note, to `main#main`, visible on
  focus; exactly one `aria-current="page"`, on the page's own link; links in text keep their underline (a link
  against text is 2.39 in light, below 3:1); `:focus-visible` outlined in the link color; any box that still
  scrolls has `tabindex="0"`, `role="region"` and an `aria-label`; the reduced-motion rule copied, though nothing
  moves.
- **The line's block** (`pre.line`): `white-space: pre-wrap; overflow-wrap: anywhere;
  font-variant-ligatures: none`, a hanging indent so that wrapped rows read as one line, and
  `-webkit-user-select: all; user-select: all`. A soft wrap puts no newline into copied text; a scrolling box
  would hide the end of the line on a Mac, whose scroll bars are hidden.

**The response headers** (`site/_headers`), for `/*`:
`Content-Security-Policy: default-src 'none'; img-src 'self'; style-src 'self'; base-uri 'none'; form-action
'none'; frame-ancestors 'none'` (no `script-src`: there is no script; no `font-src` or `manifest-src`: system
fonts, no manifest), `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: no-referrer`,
`Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()`, `Cross-Origin-Opener-Policy:
same-origin`, `Cross-Origin-Resource-Policy: same-origin`, and `Strict-Transport-Security: max-age=31536000;
includeSubDomains` (SD9). In both builds, `X-Robots-Tag: noindex` for the two host rules the website uses and
Cloudflare documents, `https://:project.pages.dev/*` and `https://:version.:project.pages.dev/*`; in a preview,
for `/*` as well. No line detaches a header (`!`). Pages' own `Access-Control-Allow-Origin: *` stays: the pages
are public anyway. The brand's SVGs use presentation attributes, since the CSP blocks a `<style>` inside one
opened alone.

## 7. How it reaches Cloudflare (in the website's repository)

These are the website's changes, made there under its own plan and check, and listed here so that this plan
says everything the site needs:

1. **The project, before any upload:** declared in the website's settings file with production branch `release`,
   created by its `cf:apply` once its dry run has been read with the owner, and read back (the owner's decision,
   2026-11-29: the website's methods and gates, not a command by hand; tracked in the website's issue 5). **Done
   2026-11-29:** created by `cf:apply` with the owner's approval, Direct Upload, production branch `release`, subdomain
   `auster-build` (the name was free), nothing deployed yet; so the preview answers at `preview.auster-build.pages.dev`. When the
   first upload names a project that does not exist, Wrangler's own code offers the current folder's git branch as
   the production branch, which from the website's repository is `main`; and a Direct Upload project's
   production branch can afterwards be changed only through the API. The project's subdomain is read once and
   recorded, since it is `auster-build` only if that name is free. **A Direct Upload project can never switch to
   Git integration, nor back** (Cloudflare's documentation): a later change of method is a new project and the
   domain attached again.
2. **A deploy script** taking a commit of this repository and `--preview` or not. It refuses a commit that
   `origin/main` or `origin/release` does not contain (`git merge-base --is-ancestor`); without `--preview`, it
   refuses unless the commit is the one `origin/release` names, or has it as an ancestor (`git merge-base
   --is-ancestor origin/release <commit>`) and changes nothing outside `site/` since it (SD2), so that an older
   commit is refused. It
   refuses unless the project exists with production branch `release`, reading only that field and the
   subdomain, never printing the rest. It archives the commit into a new temporary folder, runs that tree's
   `site/build` with no token in its environment (`env -i` with only `PATH` and `HOME`), and only then reads
   the token and uploads with `--project-name auster-build --branch release|preview --commit-hash <commit>
   --commit-message <its subject> --commit-dirty=false`, so that each deployment records Auster's commit, not
   the website's. Then the outside check (section 11). It prints a tag to record in this repository,
   `site/prod-<date>`, a record only (the `v*` ruleset does not cover it).
3. **The settings file:** it holds one `pages` object and one `launched` today; a second project makes both
   per site, which changes `cf:check`, `cf:apply`, the deploy script and their tests. At launch (SD5), in one
   apply: the custom domain `auster.build` attached; the apex's placeholder `A` and `AAAA` moved to `absent` and
   its `CNAME` listed under `managed_elsewhere`, as the website's own apex is; the redirect rule replaced by one
   for `www.auster.build` alone, a 301 to `https://auster.build` (writing the entry point replaces every rule in
   it); `www`'s placeholders kept for it. Attaching the domain through the API makes no DNS record (measured by
   the website's session, 2026-11-29), so the `CNAME` is declared by hand. Expect a few minutes while the certificate is
   issued. `email_obfuscation` off and `always_use_https` on are already declared for the zone.
4. **DNS and transport,** in the launch apply: DNSSEC on (the `DS` record at the registrar, the owner's step),
   minimum TLS 1.2, and `CAA` records for the authorities Cloudflare uses (measured, not guessed).
5. **Mail's records, declared when the owner turns mail on, not at the launch** (corrected 2026-12-01, from the
   website's session). Email Routing writes its own `MX`, SPF and DKIM records the moment the owner turns it on
   (SD6), and from then the website's `cf:check` reports them as undeclared on `auster.build`. Mail may well come
   before the launch: `reports@` must receive a test message before the version that ships `auster report`, and
   Help waits for the addresses. So each record is declared as it appears, through the website's dry run and the
   owner's approval:
   - **Email Routing's,** when it is turned on: the `MX` and DKIM records by name under `managed_elsewhere`, and
     the SPF `TXT` with its content, since `managed_elsewhere` matches on type and name only and would accept any
     apex `TXT`.
   - **Resend's** (by its documentation, DKIM at `resend._domainkey` and an `MX` and an SPF `TXT` on its sending
     subdomain, `send`), when the owner adds the domain there: copied from Resend's Domains page, never guessed,
     and declared with their content. They stand beside Email Routing's and replace none of them.
   - **When receiving moves to Resend** (SD6, amended 2026-12-14): Email Routing turned off and its `MX`, DKIM and SPF
     records taken out of the declaration; the `MX` Resend's Domains page gives for receiving at `auster.build` itself,
     copied, never guessed, declared with its content. Through the website's dry run and the owner's approval, as above.
   - **`_dmarc.auster.build` `TXT` `v=DMARC1; p=reject`,** in the same apply as Resend's DKIM record or after it,
     never before. Until 2026-12-01 its reason was that the domain sends no mail of its own; since replies go out
     through Resend (SD6), the policy holds only with Resend's DKIM record in place, signing as `auster.build`, so
     that a reply passes DMARC.
6. **Web Analytics stays off, by a Configuration Rule** (corrected 2026-12-01, from the website's session). This
   plan had the owner turn it off in the dashboard, since the API for the account's switch needs a permission too
   broad to give. On 2026-11-29 the website found the zone's automatic setup injecting the beacon into its pages
   (so it is on by default, as the website's plan read it, not opt-in, as this plan's platform lens did), and
   turned it off with a zone Configuration Rule instead (its plan's D10): phase `http_config_settings`, action
   `set_config`, expression `true`, `disable_rum: true`, declared as `config_rules` in the settings file and
   written by `cf:apply`. It needs Config Settings Read on the read token and Config Settings Write on the deploy
   token, on the zone it is written to; a missing one shows in `cf:check` as a 403 naming the call. After that
   apply no beacon was served on `auster.works`, its 404 page included. So the launch apply that attaches the
   domain declares the same rule for `auster.build`, and the outside check's test for `<script` and
   `cloudflareinsights` stays as the backstop. Until the launch `auster.build` only redirects, so nothing is
   injected there yet.

## 8. Security and privacy

- **The site is a second copy of the line people paste into Terminal.** Whoever can change the site, or the
  domain, can show a different line. So: the line is made by the build from `install.sh`, in its one exact
  form, in printable ASCII, alone in its block (section 5; T146); **from the launch the README carries it too,**
  under GitHub's sign-in rather than Cloudflare's, and T146 holds it equal; the outside check compares the live
  line with `install.sh` on `release` after every deploy and at every release (section 11); and the install
  page says where the line fetches from and that no line is ever sent by mail.
- **The accounts that can change the site** are Cloudflare, GitHub and the registrar of `auster.build`. Each
  has two-factor sign-in, read back and recorded at the launch like the rulesets: GitHub's organization
  setting that requires it, Cloudflare's account members, and the registrar's transfer lock.
- **No script, nothing from elsewhere** (section 6; T147). A page with no script cannot be made to run one by a
  link. Edge features that inject scripts or cookies (Web Analytics, Rocket Loader, Zaraz, Bot Fight Mode) are
  caught by the outside check, which no test of the build can see.
- **No cookies, no forms.** Cloudflare sees each visit's address, as any host does; Help says so.
- **The forwarding destination** (SD6), while Email Routing receives, is set in Cloudflare's dashboard and named in
  no file of either repository. A reply goes out through Resend as `support@auster.build` (SD6, amended 2026-12-01)
  and does not show the mailbox's address. Help and the privacy page say the mail is carried and kept by the services the developer uses to receive and answer it, as any email is,
  and name none of the services (SD6, amended 2026-12-14).
- **No details of any machine or network** (`CLAUDE.md`), on any page, in any example or screenshot: no
  address, `.local` name, account name or `/Users/<name>` path. Examples use `~` and placeholders such as
  `<the Mac's address>`. Measured names the Mac by model and memory, as the README does.
- **Never a key in a page, an example or a screenshot.** A key's place is shown as `<the key auster key show
  gives>`, which is not hex; a QR code in a page or a screenshot is decoded before it is committed, to confirm
  that it holds no key.
- **Screenshots** for the design audit show the page area only, never the browser's tabs, bookmarks or menu
  bar, and are kept in `private/`, not committed; `docs/phase-2.md` records what was looked at.
- **The preview is public** (SD8). An old upload's own address stays live until it is deleted
  (`wrangler pages deployment delete <id> --project-name auster-build`), so an upload with a wrong line is
  deleted, not only replaced.

## 9. The obligations, one table

The tests read this table (T148), so its form is fixed: one row per source; the `id`; the file; a phrase copied
exactly from that file, on one line of it; the page; and a word the marked element on that page must hold. An
`id` has more than one row when more than one source asks for it.

| id | File | Phrase | Page | Word |
|---|---|---|---|---|
| install-engine-first | `docs/plans/v0.1.md` | Next to the line, the guide says that it fetches and runs the 17 MB engine | `/install/` | 17 MB |
| never-by-hand | `docs/plans/v0.1.md` | so the guide never asks anyone to download the engine by hand | `/install/` | by hand |
| router-address | `docs/plans/v0.1.md` | The guide asks the household to have the router keep the Mac's address | `/devices/` | router |
| own-address | `docs/plans/own-address.md` | Nobody needs to type it. | `/devices/` | Nobody needs to type it |
| any-network | `docs/plans/home-network.md` | anyone on it can reach the server's port | `/devices/` | not yours |
| restart | `docs/plans/v0.1.md` | The guide says plainly | `/use/` | FileVault |
| other-backup | `docs/plans/backup.md` | Other backup software may not read Time Machine's mark; the guide says so. | `/use/` | Other backup software |
| what-is-sent | `docs/plans/v0.1.md` | The guide says what is sent | `/network/` | curl |
| never-asked | `docs/plans/v0.1.md` | Who is never asked. | `/network/` | never asked |
| check-off | `docs/plans/v0.1.md` | how to switch the check off | `/updates/` | Trash |
| check-off | `docs/plans/v0.1.md` | Moving `_update` to the Trash switches the update check off | `/updates/` | Trash |
| go-back | `docs/plans/v0.1.md` | how to go back | `/updates/` | auster rollback |
| unattended | `docs/plans/v0.1.md` | what an unattended Mac does | `/updates/` | tells nobody |
| unattended | `docs/plans/v0.1.md` | accepted for v0.1 and said in the guide | `/updates/` | tells nobody |
| unattended | `docs/plans/v0.1.md` | with the gap for an unattended Mac said in the guide | `/updates/` | tells nobody |
| no-news | `docs/plans/v0.1.md` | no update for months does not mean all is well | `/updates/` | all is well |
| named-version | `docs/plans/v0.1.md` | never told of a withdrawal; the guide says so | `/updates/` | named version |
| off-not-told | `docs/plans/v0.1.md` | A Mac whose state is `off` or `manual` is not told. The guide says so. | `/updates/` | never told |
| off-not-told | `docs/plans/withdrawn.md` | it is not told, and the guide says so | `/updates/` | never told |
| privacy-not-collected | `docs/plans/app-store.md` | The developer collects nothing from the app: no account, no analytics, no advertising and no tracking. | `/privacy/` | collects nothing |
| privacy-own-mac | `docs/plans/app-store.md` | What a person types and attaches goes to the household's own Mac, over the home network, and nowhere else. | `/privacy/` | own Mac |
| privacy-on-device | `docs/plans/app-store.md` | The credential and the conversations stay on the device, outside its backup; the Mac's name and key are in its backup too; deleting the app deletes them all. | `/privacy/` | deleting the app |
| privacy-apple | `docs/plans/app-store.md` | Apple, as for any app from its store, knows of the download and gives the developer counts, and crash reports without names from people who agreed to share them. | `/privacy/` | Apple |
| privacy-mail | `docs/plans/app-store.md` | An email to support is sent from the person's own mail app, and the developer keeps it to answer it; the services used to receive and answer it carry and keep it, as with any email. | `/privacy/` | keeps |
| privacy-children | `docs/plans/app-store.md` | Nothing is collected from anyone, children included. | `/privacy/` | children |
| privacy-remove | `docs/plans/app-store.md` | There is nothing held by the developer to delete; a device is removed from the Mac with auster device revoke. | `/privacy/` | device revoke |
| reuse-hint | `docs/plans/reuse-window.md` | One faint hint is left: an answer can start a moment sooner when | `/privacy/` | a moment sooner |
| history-number | `docs/plans/history.md` | A device paired for a person's account gets a number, | `/devices/` | four digits |
| history-household | `docs/plans/history.md` | carry no history, so nothing changes for them | `/devices/` | keeps its own |
| history-admin-reads | `docs/plans/history.md` | Whoever runs the Mac can open every person's conversations as files. | `/devices/` | can read |
| history-deleted-kept | `docs/plans/history.md` | is not yet true on the Mac for 30 days, which the guide is to tell | `/devices/` | 30 days |
| history-lost-device | `docs/plans/history.md` | A revoked or lost device holds the account's whole history, | `/devices/` | still holds |
| history-restored | `docs/plans/history.md` | They are offered back, by name | `/devices/` | by name |
| history-old-backups | `docs/plans/history.md` | conversations live on in older backups | `/use/` | backups made before |
| history-remove-all | `docs/plans/history.md` | deletes everyone's history on the Mac | `/remove/` | everyone's conversations |
| history-account-remove | `docs/plans/history.md` | Deleted with its account. | `/remove/` | whole |
| privacy-on-mac | `docs/plans/history.md` | the household's Mac is the household's own device, so | `/privacy/` | own device |

Rows whose phrase does not hold "guide" (`own-address`, `any-network`, `never-asked`, both `check-off`, `go-back`,
the first `unattended`, `no-news`, the `privacy-` rows, `reuse-hint`, the `history-` rows but `history-deleted-kept`) are this plan's additions, another plan's own
list of what a page must say, or the rest of a sentence that began on another line.

**Changed with v0.2.0's guide (2026-12-19), each because the code no longer does what the row said:**
- `plain-http` is gone. Its page said "The connection is not encrypted"; since the front door every device pairs and
  what it sends is encrypted (`common/driver.sh`, `au_facts`: "What it sends is encrypted, and nobody else on the network
  can read it"). No plan's line asked the guide for it, so no row stands in its place.
- `local-name` is gone. It warned that a device answering for the Mac's `.local` name could show its own page and read a
  saved key; the front door's certificate, which the device checks, ends that, and no key is saved. What is left of the
  risk is on the page unmarked: a device that installed Auster's profile trusts this Mac's authority for `.local` names.
- `router-address` stays, since `v0.1.md` still holds its sentence and T148 asks for a row, and its element now says the
  opposite of what the sentence asks: nothing needs setting on the router, since Auster follows the Mac to a new address
  by itself (`own-address.md`, section 4). The sentence in `v0.1.md` is the one to change; the row goes with it.
- `any-network` keeps its row and says what the setting opens now: anyone on such a network can reach the front door and
  see that Auster runs on the Mac, and no more (`common/auster`, `au_cmd_network_any`).
- `own-address` is new (`own-address.md`, section 4), as are Privacy's eight.

**Changed with history's guide (2026-12-22; `history.md`, section 7, item 10, and section 9, step 9), since a person's
conversations are now kept on the Mac and carried between that person's devices:**
- Nine `history-` rows are new, one for each sentence of `history.md` that the guide is to carry: the number
  (`history-number`), that a household's devices carry nothing (`history-household`), who can read
  (`history-admin-reads`), the 30 days a deleted conversation is kept (`history-deleted-kept`), what a lost or revoked
  device holds (`history-lost-device`), what a restored Mac brings back (`history-restored`), deleted conversations in
  older backups (`history-old-backups`), and what `auster remove` and `auster account remove` delete
  (`history-remove-all`, `history-account-remove`). `history.md` writes "the guide is to tell", which T148's search
  does not catch, so these rows are held by their ids and words alone.
- `privacy-on-mac` is new, Privacy's ninth: the privacy page keeps its promise, since the household's Mac is the
  household's own device (owner, 2026-12-20: "The server is the device"), and says what is kept there, who can read
  it and how it is deleted.
- `privacy-on-device` keeps its row and its phrase. Its element now says "the device's copy of the conversations" and
  "from the device", since deleting the app no longer deletes the Mac's copy; and the paragraphs after it no longer
  say that a new phone starts with no conversations, or that every code for another account clears the device
  (`history.md`, HD18).
- `privacy-remove` keeps its row; a paragraph after it says how what the Mac keeps is deleted.

**The test's reach:** it catches obligations written as "the guide says, asks, never" or "said in the
guide". The report plan's ("auster.build publishes", "what the Help page says") are not caught; their rows
and the `report-page` id join the table in the version that ships `auster report`.

## 10. Build order

1. **SD1 to SD11 decided** by the owner.
2. **The preview, for the owner's reader:** in this repository `site/build`, the frame, `style.css`, `_headers`,
   and the Home, Install, Phones and iPads, Updates, What leaves the Mac, Measured and Not found pages, with T145 to T147,
   T149 and T150 and `tests/run.sh`'s copy list (section 11); in the website's repository the project made with
   production branch `release` and read back, and the deploy script (its plan, its check). The first preview
   upload, by the owner; he looks at it, and shares the address. Help waits until the addresses of SD6 take
   mail, so that a reader of the preview never writes to an address that bounces; a hand-written link to a page
   outside the slice waits for that page (T150).
3. **The rest:** Daily use, Help (once SD6 is set up) and Removing it; every obligation in section 9;
   T148; the design audit gate; the new parts recorded in `docs/conventions.md` section 3.
4. **Launch,** after v0.1.0 is released (SD5), and **with v0.2.0** (owner, 2026-12-14: "V0.2.0 list"; `SPEC.md`, items 5
   and 7): a guide built from v0.1.4 would describe the key copied through Terminal, and the App Store needs the site's
   privacy and support pages: the production upload from `release`; the website's settings for
   the domain, DNS and the Configuration Rule, applied with the owner (mail's records come earlier, when mail is
   turned on: section 7, item 5); the outside check; the accounts' two-factor sign-in read back;
   the README's line and its link to `auster.build`; the website's "three sites" row; and a new step in
   `docs/release.md`, after the move: deploy the guide from the release commit, then the outside check. All the
   same day.

## 11. Tests

All in `tests/run.sh`, under its bare PATH (no `git`, `node`, `python3` or `jq` is needed), against a build into a
temporary folder of a copy of the tree, with fixtures typed into the test rather than computed by the build's
own code. **`tests/run.sh --mutants` copies `site`, `CHANGELOG.md`, `README.md`, `docs/plans` and all of
`docs/brand`** besides what it copies today (`tools tests common assets install.sh registry.tsv` and
`docs/brand/app-icon`), or every mutant of these tests would fail for want of a file. Each mutant is a source
mutant in `tests/mutants/`, seen red, then restored.

| Test | What it checks | Mutants |
|---|---|---|
| T145 the build | Every page in `pages.tsv` is built at its path, inside the frame, with its `<title>`; `404.html` is built; no `{{` is left; every page has the skip link first after any preview note and exactly one `aria-current="page"`, on its own link; nothing is written outside `<out>`; an `<out>` that holds a file is refused and left as it was; a missing `<out>` is made; a page in `pages.tsv` with no body fails the build with `site/build:` on standard error | (a) skip the frame for one page; (b) remove the refusal of an `<out>` that holds a file from `site/build`; (c) leave one placeholder unreplaced and remove the leftover-`{{` check, both in `site/build`; (d) mark the home link current on every page |
| T146 the line | Against a fixture `install.sh` and `registry.tsv` typed in the test (two recipes): the install page's `<pre class="line">` holds exactly the expected line, nothing else and no newline; a fixture line holding `&` or `<` fails the build; the build fails for a `refs/tags/` line, two such lines, no `household-assistant` recipe, an id that fails `AUSTER_RE_RECIPE`, another host, or a byte outside 0x20 to 0x7E; from the launch, a README holding a line must hold the same one | (a) take the line from a copy typed into `site/`; (b) accept a `refs/tags/` line; (c) take the other recipe's id; (d) take the household build's `b…` id; (e) let a U+200B through; (f) wrap the id in a `<span>`; (g) a README line that differs |
| T147 nothing from elsewhere | No `<script`, `<style`, `<iframe`, `style=` attribute or `on…=` attribute (an attribute name beginning `on`, so `data-obligation` does not count); every `src`, `srcset` and stylesheet on the site; every link off the site to `https://github.com/macaiport/auster…`, `https://auster.works…` or `mailto:` an SD6 address (the line's address is text in a `<pre>`, not a link); `style.css` has no `@import`, no `@font-face` and no off-site `url(`; every `<pre>` and `<code>` is printable ASCII; `_headers`' `/*` block is section 6's list exactly, and no line begins `!`; both builds carry the two host rules' noindex; a production build has no `X-Robots-Tag` under `/*`, no preview note and no robots meta; a preview has all three and "Preview · " in every title | (a) an image from another site; (b) the CSP dropped; (c) HSTS dropped; (d) the noindex missing from a preview's `/*`; (e) the preview note in a production build |
| T148 the obligations | Each row's phrase is found in its file, on one line; each page declares in `pages.tsv` exactly the ids section 9 gives it, both ways; each `data-obligation` element is on its page, holds text, and holds its row's word; every line of `docs/plans/*.md` other than this plan that matches "the guide says\|the guide asks\|said in the guide\|the guide never" (case ignored; ten lines at `781579d`: nine in `v0.1.md`, one in `backup.md`) holds some row's phrase. A failure names the `id` and the file, since a re-wrapped line in a plan is the likeliest cause | (a) delete the `check-off` marker from `site/pages/updates.html`; (b) append to `docs/plans/backup.md` a line "The guide says to keep the receipt." that no row covers; (c) reword "no update for months does not mean all is well" in `docs/plans/v0.1.md` |
| T149 the version | With a fixture `CHANGELOG.md` whose first heading is `## v0.4.2 (2026-12-01)`, the home page's status says that version and that date, and no built page holds "alpha"; with `## Unreleased` only, or a heading of another form (`## v0.1 (…)`, no date), it says nothing is released; no file in `site/pages/` holds "beta" (case ignored) | (a) "beta" in a hand-written page; (b) the version taken from `registry.tsv`'s first line, which says v0.1.0, not the fixture's v0.4.2; (c) the status saying "an alpha" again |
| T150 the links | Every link inside the site leads to a built page or asset (`/x/` read as `x/index.html`, fragments and queries ignored, `mailto:` checked by T147) | (a) a link to a page not built; (b) an image whose file was not copied |

**At the screen, not in a test** (the design audit gate, `.claude/rules/shared.md`): each page at 320, 375 and 1440
pixels wide, light and dark, and at 200% text; contrast WCAG AA; the keyboard reaches every link in order with
the focus visible; nothing moves; the line selected with one click and copied in Safari and in Chrome, and
`pbpaste | shasum` equal to the line's.

**The outside check** (the deploy script, section 7; at launch, after every deploy, and at every release): every
page answers 200 over HTTPS and `/no-such-page/` answers 404; `http://` and `www.` redirect; every response
carries section 6's headers, Pages' own folder redirects and the 404 included; each page's body is byte for byte
the build of the commit deployed; no response holds `<script`, `cloudflareinsights`, `/cdn-cgi/` or a
`Set-Cookie`; Help holds the literal SD6 addresses; and the live line equals `install.sh`'s on `release`. Its
first runs also measure what is still only documented: the branch alias, that `/install` redirects to
`/install/`, and the headers on a preview.

## 12. Exit criteria

1. SD1 to SD11 decided.
2. T145 to T150 pass with every mutant red, and the whole suite is green.
3. Every obligation in section 9 is on its page, and the owner has read each page.
4. The design audit gate passes, its results recorded in `docs/phase-2.md` and the new parts (header and
   footer, skip link, the line's block, tables, the preview note) in `docs/conventions.md` section 3.
5. The preview has been shown at its branch alias, never indexed.
6. Launched (SD5): the outside check passes; the README carries the line, equal to `install.sh`'s, and links to
   `auster.build`; the redirect is gone from Cloudflare and from the website's settings; the accounts'
   two-factor sign-in is recorded; `docs/release.md` has its new step.

## 13. Rollback

- **A wrong page:** Cloudflare's rollback to an earlier production deployment (its dashboard, or its API with the
  deploy token); Cloudflare keeps the current one, the 100 most recent and those of the last 30 days. Then a
  correction on top of `release` (SD2). The deploy script refuses an older commit by design.
- **An upload with a wrong line:** deleted, not only replaced (section 8).
- **The site itself:** in one apply, remove the custom domain, delete its `CNAME`, and put back the apex `A` and
  `AAAA` and the 302 to this repository. Nothing on a household's Mac depends on the site: no Auster code
  fetches from `auster.build`, and its sentences name "the guide", never an address.
- **Nothing here touches a household's Mac,** so no release is needed to undo it.

## 14. Not in this plan

- **Auster's sentences naming `auster.build`** in place of "the guide": a change to the program, for a later
  v0.1.x once the site has been live a while.
- **A search box, a feed, translations, a copy button:** each needs a script or a service.
- **Redirecting the project's own `pages.dev` address to `auster.build`** after the launch: it needs Bulk
  Redirects, which the website's plan declined; until then it stays never indexed.
- **The website's own changes** (section 7) are planned and checked there.
- **The report's pages** wait for `auster report`.
- `site/` reaches every household's Mac in the tree an install fetches. It is small and runs nothing there.

## Review corrections (triple-check 2026-11-28)

Five lenses, each against the code and the website's repository: architecture and correctness, security and
privacy, Cloudflare's documented behavior (26 of its pages, and Wrangler 4.169.0's own code), a builder that
built the design in a scratch folder under `/bin/bash` 3.2 and ran T148's logic on today's plans, and design. All
five: build-ready-with-fixes. What changed:

- **Blockers.** `tests/run.sh --mutants` copied none of `site/`, `CHANGELOG.md`, `README.md`, `docs/plans` or
  most of `docs/brand`, so every mutant of these tests would have failed for want of a file (section 11). T148's
  mutants edited the test itself, which cannot turn it red; they are now source mutants. The first upload would
  have set the project's production branch from Wrangler's prompt, whose suggestion from the website's
  repository is `main`; the project is now made first with `release` (section 7, item 1).
- **Corrected facts.** The recipe id pattern is `install.sh`'s `^r[a-z2-7]{12}$`, read from it. SD2's "a later
  commit of `main`" could never pass, since `main` gets `## Unreleased` back after every release. The redirect is
  declared, not made. Mail forwarding is not a DNS change any token covers, and its destination belongs in no
  file. The README held no copy of the line. "Cloudflare keeps every deployment" was wrong. Web Analytics is
  not read by `cf:check`. The settings file holds one project today. The disk floor is 20 GiB. "Seven more
  places" is nine lines.
- **Added.** The line's exact form and printable ASCII, its block selectable whole and wrapped rather than
  scrolled; the README's copy and its test; the outside check after every deploy; DNSSEC, TLS 1.2, CAA and DMARC;
  two-factor on the registrar too; SD9 (preload) and SD10 (one account); `--commit-hash`; `404.html`; the
  `.local` risk and "Who is never asked"; Help's privacy duties from the first day; the pages cut to nine with a
  six-link header; the words rule; the Finder path to `_update`; skip link, `aria-current` and focus; the
  placeholders, the released and unreleased blocks, the engine lookup.
- **Rejected.** The builder counted eleven lines for T148; there are ten (nine in `v0.1.md`, one in
  `backup.md`), as two other lenses and an inline count found. One lens proposed a detach line for Pages'
  `Access-Control-Allow-Origin: *` and another a ban on detach lines; the ban is kept, since a detach could strip
  the CSP, and the open CORS header is harmless on public pages.
- **Left out of the public plan:** where the deploy token is kept and what it can reach.

### Second-pass re-check (fitted, 2026-11-28)

One lens on the fold alone. **Blocker:** T146 asked for `&` and `<` to appear escaped, but section 5's exact form
fails any line holding them, so the escape step was dead; the fixture now must fail the build. **Fixed:**
`install.sh:23` names `refs/heads/release` in prose, so the line is found by its start, not by the ref; a correction
on its own branch was refused by the deploy script's own rule, and an older commit accepted, so the rule now
requires `release` as an ancestor; the preview slice gains Measured and the Next links are made by the build, or
T150 would fail; T149's fixture is v0.4.2, since v0.1.0 equals `registry.tsv`'s and its mutant could survive; Web
Analytics is stated as the two readings it has; two of T145's mutants are now source mutants; the commands list
is checked by hand against `au_usage`; a preview after the first release reads the heading below
`## Unreleased`; Help carries all of the report plan's section 6; the SPF record is declared with its content.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-11-28 | 1, the whole plan | architecture and correctness; security and privacy; platform facts (Cloudflare Pages, Wrangler, Email Routing, Web Analytics); builder simulation and test plan; design | five agents, the blockers checked by hand (the mutant copy list in `tests/run.sh`, Wrangler's first-deploy prompt in its code, T148's logic run on today's plans) | Opus for four lenses, Sonnet for the builder; fold by Opus 5.5 | Auster `781579d`; auster.works at its `main` | build-ready-with-fixes from all five; folded above |
| 2026-11-28 | 1b, the fold | one fitted lens: the fold's consistency across the four places, each mutant as a sed script, the facts the fold introduced, the obligations table run again | one agent; the blocker and the `install.sh:23` prose mention checked by hand | Opus; fold by Opus 5.5 | Auster `781579d`; auster.works at its `main` | build-ready-with-fixes: one blocker (the escape step the exact form made dead) and ten smaller, all folded. **check-it'd 2026-11-28 — build-ready-with-fixes (pass 1b)** |

Key paths: `install.sh` (its header, `AUSTER_RE_RECIPE`), `registry.tsv`, `CHANGELOG.md`, `README.md`,
`docs/plans/v0.1.md` (B2, B9, BD11, D2, D3.1, D3.5, D3.8, D3.10, D12, exit criterion 4, AD4),
`docs/plans/backup.md`, `docs/plans/report.md` (sections 4 and 6), `docs/conventions.md`, `docs/release.md`,
`docs/brand/`, `tests/run.sh`; in the website's repository its Cloudflare plan, settings file, deploy script and
headers.
