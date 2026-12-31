# Auster

Local AI on Apple Silicon, one recipe per use. The free stack (engines, weights, clients) already
exists, but putting it together takes a weekend in Terminal. This project assembles it into curated
recipes with one-line installs and double-clickable results, the way
[1launcher](https://github.com/macgameport/1launcher) does for Windows games on the Mac. A recipe is one
folder: model, quant, server config and client setup, with pinned checksums and measured findings.
The full concept, roadmap and open questions are in [docs/concept.md](docs/concept.md).

## Does it ship? Asked before any work starts
Owner, 2026-12-10: "We need to complete tasks that get us to a usable, shareable version and not spend cycles on parts of the
plan that will be [deprecated] prior to release. Some side tests like this might serve a purpose and when they do, we should do
them but we have to be careful not to waste time on nonproductive dev."

**Work comes from one list: "The way to v0.2.0", at the top of `SPEC.md`.** Before starting a piece of work, or asking the owner
for a test, say in one line which item it finishes, and ask:
1. **Will it still be there in the release?** A part that is to be replaced gets no more code, tests, review or documents.
2. **If it is a test or a measurement: what would be built differently for each answer?** Nothing: skip it. Something: do it at
   the last moment that still saves work, together with whatever else needs the same devices or the same person.
3. **Would something smaller do for the release?** Then that.

What fails goes on the list's "After v0.2.0" as a line, and nowhere else. **A plan's own gate or exit criterion is asked the same
when it is reached:** it was written knowing less, so change the plan rather than follow it. Two were followed too far: the ease
check through the browser (2026-12-09) and a child's iPad tried in Safari (2026-12-10), both for the app to replace. What keeps a
household's data safe or undamaged is not cut by this. When the owner says "rabbit hole", stop and answer the three for
what is under way.

## "Never" is kept for harm
Owner, 2026-12-13, on a routing rule that said the model never chooses: "Decision A19 is coded too harsh"; "we should be
cautious when using never [in] development guidelines. Unless we're talking about something that explicitly leads to harm."
A plan's rule says never only where breaking it hurts someone: a household's private words or money leaving the house, a
key exposed, data lost or damaged. Elsewhere it says what is done for now and why, so that a measurement can change it. A
plan's older nevers are weighed against this when the plan is next checked.

## Name and home
- The product is **Auster**, decided 2026-11-25. Its home on GitHub is `macaiport/auster`, the
  counterpart to `macgameport/1launcher`. This local folder is still called `macaiport`.
- **The name is settled** (owner, 2026-11-28): searches found no prior art, no legal clearance is sought,
  and it stays Auster. The notes from the checks are in `private/`.
- **Two sites** (owner, 2026-11-28). `auster.build` is the technical site: the how-to, what connects to
  the server, the support contact and the roadmap. Its documentation, of Auster as it is and as it will
  be, is kept in this repo, so that it changes in the same commit as the code. `auster.works` says why,
  who and the project's philosophy; it has a repo of its own, and each site links to the other.
  `auster.build` is published on the owner's "publish", from the website's repository, from the release commit at each release
  (`docs/release.md`, step 9); it went live on 2026-12-20.
- Identity: the same account that manages 1launcher manages this repo. How that works is in the
  untracked `CLAUDE.local.md`; read it before running `gh` or pushing.

## Stack
- Decided by the v0.1 plan (`docs/plans/v0.1.md`): llama.cpp's `llama-server` as the engine on macOS,
  bash 3.2 for the installer and Auster's own commands, and JavaScript for Automation (`osascript -l
  JavaScript`) for JSON, the registry, the recipe's test and the QR code (BD17). No Python, `jq` or `git`
  on the household's Mac. `registry.tsv` is the registry (A3).
- **A tool written in Python is not passed over for that** (owner, 2026-12-13: "If something is written in python. We can just recode it ... in a language that we support"). Its method is recoded in what Auster
  ships: bash, JavaScript for Automation, or Go in the front door. The household's Mac still gets no Python.

## How to run things
- **A tool tests whatever a tool can reach** (owner, 2026-12-05: "any testing can be done with an automated tool,
  should be done with an automated tool"). The owner's hands are only for what no tool reaches, such as a real
  device's camera or a phone on the home network. Owner, 2026-12-12, after a device session: "let's, in general, automate
  any test that will produce reliable results"; a person's timing is less reliable and slower.
- **Which model for which work** (owner, 2026-12-05, agreeing to the split): **Fable** where only judgment can check
  the work: writing a plan, `check it`'s review lenses and its synthesis, checking a fold, and words a person or a
  model will act on (the guide, release notes, an agent's brief). **Opus or Sonnet** where a test, a mutant or a gate
  decides: the builder-simulation lens, rewriting tests against their mutants, mutant runs, mechanical searches. A
  Fable lens's brief states the goal and what to verify, not the steps. The evidence so far: in `docs/plans/v0.1.md`,
  passes 2f and 2g, one Fable lens after five Opus passes found three blockers and twelve faults they had missed.
- **Tests:** `tests/run.sh` runs every test file under `/bin/bash` 3.2 with an empty environment and a
  PATH of what macOS ships less `timeout`, `jq`, `git`, `brew`, `base32` and `python3` (T98).
  `tests/run.sh 47` runs one test's file; `tests/run.sh --mutants` applies each mutant in
  `tests/mutants/` to a copy of the source and requires its test to turn red.
- **The phone app's tests:** `phone/test` runs them in Apple's simulator, on an iPhone it makes for itself; `phone/test
  --mutants` proves each can fail; `phone/test --look DIR` takes a picture of every screen; `phone/test --page MODEL` pairs the app
  with the engine's own page, to be looked at. `--ipad` before any of them does it on an iPad. Its `buttons`, `labels` and
  `audit` press and read the app's own screens with XCUITest (`phone/AusterUITests`). They need Xcode, so they are
  apart from `tests/run.sh`. Run them when `phone/`, `door/` or `auster pair` changes. `phone/install DEVICE` puts the
  app, signed by the LLC's team, on a real iPhone or iPad paired with the Mac, which registers it; alone, it lists the
  devices and the team. It never signs with a personal team, and putting the app on a real device is the owner's yes.
  `phone/store pictures DIR MODEL` takes the App Store's pictures, with a real model; `phone/store upload VERSION BUILD` sends a
  build to App Store Connect, each time the owner's yes, and `--check` stops before sending (`docs/plans/app-store.md`).
- **The Mac download:** `tools/build-download` builds the app from `download/` (no certificate); `tools/sign-download`
  signs, notarizes and pins its disk image, each real run the owner's yes at this Mac's own screen
  (`docs/plans/mac-download.md`, section 9, and `docs/release.md`). T257 to T262 test them.
- **The guide (auster.build):** `site/build <out> [--preview]` builds it into an empty folder (`docs/plans/site.md`);
  T145 to T150 test it. It is deployed from the website's repository on the owner's "publish" (`docs/release.md`, step 9), the one thing done in another repository.
- **Measurements by hand:** `scripts/phase-1/`, `scripts/phase-2/`, `scripts/phase-4/`, `scripts/history/`, `scripts/photos/`, `scripts/give-way/` and `scripts/start-with-mac/` (see
  `docs/phase-1.md`, `docs/phase-2.md`, `docs/phase-4.md`, `docs/history.md`, `docs/plans/photos.md` section 11, `docs/plans/give-way.md` section 8,
  `docs/plans/start-with-mac.md` section 6; the last is run with the owner's own `sudo`, never by a tool).
  Whatever sets GPU memory aside runs only with the household's engine stopped, and after a look at the figure; `scripts/phase-4/devices.sh` runs the session with the devices, and `scripts/phase-4/m9.sh` the
  throwaway app's (M9). `scripts/phase-4/codes.sh` shows `auster pair`'s codes on the real screen, with made-up links, and
  reads them back: run it, at an unlocked Mac, when `AU_WIN_JS` or `AU_QR_JS` changes, since no test opens a window.

## Siblings
- **1launcher** (`macgameport/1launcher`) is where the method came from: per-item folders, an installer
  that fetches each piece from its publisher and checks it against a fixed sha256, a release branch
  with tags, plans checked before building. **It is not the guide for Auster's design** (`SPEC.md`,
  "Auster stands on its own"). Look there to see how something was done once, then decide from
  Auster's own principles and measurements, and write the rule out here in full.

## Conventions
- `.claude/`, `CLAUDE.local.md` and `private/` are never tracked. Personal rules sync into
  `.claude/rules/` on session start; notes about accounts go in `CLAUDE.local.md`.
- **Internal notes live in `private/`:** funding, naming, the roadmap with its dates (`private/roadmap.md`), the original concept note, and a bundle of
  the history from before it was restarted. Nothing from there goes into a tracked file, and tracked
  files do not name the owner's other projects. `private/` exists only on the Studio.
- Tracking: SPEC.md build-status table is the roadmap; discrete work items go in GitHub Issues on
  `macaiport/auster`.
- **No details of the owner's machines or network in tracked files:** addresses, firewall state, VPNs,
  open ports, host names. They go in `private/phase-1-local.md`. (A write-up was stopped for this on
  2026-11-26.)
- **The repo is public** (`macaiport/auster`, since 2026-11-26). Whatever is tracked is published the
  moment it is pushed, commit messages included: nothing internal goes into either.

## Places outside the repo
- **`~/Library/Developer/Auster/phase-1/`**, phase 1's workspace (since 2026-11-26): the engine build,
  model files, keys made for tests, and run logs. Outside the repo because model files are 14 to 44 GB
  and the repo is public. It is not the data root; section B of the v0.1 plan decides that. Phase 2's
  first step uses it too (`runs/p2-first-step/`), and so do phase 3's measurements (`store/` for the coding
  candidates, `runs/p3-*`, from 2026-12-02), and so do the history plan's (`runs/hm-*`, from 2026-12-11: the engine's
  page unpacked, and the browsers' stores), and so do the photos plan's (`store/mmproj-F16-Magistral-Small-2509.gguf`, order 2's
  vision part, from 2026-12-12, the owner's yes; order 1's was removed 2026-12-14 at step 7), and so does the give-way plan (`runs/give-way/`, from 2026-12-15: a recorder of the Mac's GPU memory, numbers alone). Remove it when phases 2 and 3 and the history, photos and give-way plans no longer measure by hand. Its `store/` is left out of Time Machine
  since 2026-12-31 (`tmutil addexclusion`; the owner: "Leave them out"), since every model in it can be downloaded again; `runs/` is backed up.
- **`~/Library/Developer/Auster/go/`**, Go on the development Mac (since 2026-12-04, the owner's yes): the
  toolchain in `go1.27.5/` (from go.dev, its sha256 checked; 1.27.4 until 2026-12-19, when the release gate asked for the line's
  security release and the owner said yes to the download), with `path/` and `cache/` beside it. Needed to
  build the front door (`docs/plans/front-door.md`, section 13a); households never get it. Outside the repo
  because it is a 68 MB download of someone else's tools. Run it as `GOTOOLCHAIN=local
  GOPATH=~/Library/Developer/Auster/go/path GOCACHE=~/Library/Developer/Auster/go/cache
  ~/Library/Developer/Auster/go/go1.27.5/bin/go`, so it fetches no other toolchain and never makes `~/go`. It
  is not on the PATH, and removing it is deleting the folder.
- **`~/Library/Developer/Auster/phase-4/`**, the front door's measurements by hand (since 2026-12-04;
  `docs/plans/front-door.md`, section 4): test authorities and certificates, the prototype's and the test front
  door's binaries and their launchd files, and run logs (`runs/`). Excluded from Time Machine (`tmutil addexclusion`, which marks the folder
  itself), because the test authorities' keys must reach no backup; each run deletes its keys when it ends.
  Outside the repo for the same reason. Section 4 is measured
  (2026-12-09); remove it once the ease check has passed.
- **`~/Library/Developer/Auster/download/`**, the signed disk image between its signing and the releases that carry it
  (`docs/plans/mac-download.md`, DL10; recorded 2026-12-14, made by the first real `tools/sign-download`, the owner's
  yes). Outside the repo because it is a large generated artifact and `*.dmg` is never tracked. It holds the image
  and nothing secret: the signing key stays in the keychain. Keep it while a release may still carry its image.
- **`~/Library/Developer/Auster/app-store/`** (moved to the Trash 2026-12-21, once Apple had approved the app and App Store Connect held
  the pictures and the film): the App Store's pictures from `phone/store pictures`, between their taking and the
  owner's upload in App Store Connect (`docs/plans/app-store.md`, section 13, step 5; recorded 2026-12-19). Outside the repo because
  they are large generated files. Every name in them is made up. Delete them once App Store Connect holds them. Since 2026-12-20
  also `review-film.mp4`, the film attached for App Review (section 4, "As filmed"), whose account and label are made up but which
  shows the development Mac's screen and name. Since 2026-12-31 the film alone is kept, as `private/app-store/review-film.mp4`: every update of the app
  needs it attached again (`docs/plans/app-store.md`, section 13), and it is never tracked.
- **`~/Library/Application Support/Auster-probe/`**, on the second Mac only (`docs/plans/start-with-mac.md`, section 6; recorded
  2026-12-17): the log of what that Mac does between its start and a login, written by a job of its own, with the script beside it. Outside
  the repo because launchd runs it there as the account, before anyone has logged in. It holds no key, name or address. The two job
  files in `/Library/LaunchDaemons` delete themselves twenty minutes after the restart; the folder is deleted once the log is read.

## Deliberate deviations from sibling-repo practice
- **No phases, no SPEC.md** (from 1launcher, declined 2026-11-25). The work here is phased, and
  SPEC.md holds the order (agreed 2026-11-26; it differs from the concept's roadmap).
