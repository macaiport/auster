# Releasing Auster

How a version of Auster is released: the rulesets that protect what installed Macs read, and the steps of each
release. It follows `docs/plans/v0.1.md`, D3.9 (releases and published names), D3.10 (trust) and AD10, and was
written with U9 on 2026-11-28. Every step here is the owner's: nothing in this repo changes a GitHub setting,
makes a tag or moves `release` by itself.

What installed Macs read, once a day, is `CHANGELOG.md` and `registry.tsv` on the branch `release`, and an
update runs `install.sh` from it. So `release` moves only to a commit that a `v` tag names, after the release
gate has passed that commit. A `v` tag is a fixed name for one version that anyone may install by name; it is
never moved. No tag is ever named `release`.

## Before the first release

These hold before `release` first moves, and need doing only once.

1. **The name's checks are settled** (D3.9). Several names that can never move once anyone has installed
   carry the name Auster: the data root's path, the job labels, the marked line in `~/.zshrc` and `~/.zprofile`
   (`docs/plans/terminal.md`). **Done
   2026-11-28:** the owner's searches found no prior art, no legal clearance is sought, and the name stays.
2. **The two rulesets are set and shown active** (AD10; D8, exit criterion 5). They stop `release` being
   rewound or deleted and a pushed `v` tag being moved or deleted, by anyone, while they stand. They do not
   stop `release` moving forward or a new tag being made (D3.10): that is the gate's job, and the owner's.

   In the repository's settings on GitHub, under Rules, then Rulesets, two new rulesets, each with its
   enforcement **Active** and **nobody** on its bypass list. **Done 2026-11-28,** on the owner's word, with the
   project's account and the commands below; the read-back is at the foot of `docs/plans/v0.1.md`. A third, the same
   rules on `main`, was added 2026-11-29, so ordinary pushes to `main` work and a force-push or a deletion does not.

   | Ruleset | Kind and target | Rules |
   |---|---|---|
   | release: no force push, no deletion | branch ruleset; include by pattern `release` | Restrict deletions; Block force pushes |
   | v tags: no update, no deletion | tag ruleset; include by pattern `v*` | Restrict updates; Restrict deletions |

   The same through GitHub's API, run by the owner with the project's account (`gh auth status` must name it):

   ```bash
   gh api -X POST repos/macaiport/auster/rulesets --input - <<'EOF'
   {"name": "release: no force push, no deletion", "target": "branch", "enforcement": "active",
    "bypass_actors": [], "conditions": {"ref_name": {"include": ["refs/heads/release"], "exclude": []}},
    "rules": [{"type": "non_fast_forward"}, {"type": "deletion"}]}
   EOF
   gh api -X POST repos/macaiport/auster/rulesets --input - <<'EOF'
   {"name": "v tags: no update, no deletion", "target": "tag", "enforcement": "active",
    "bypass_actors": [], "conditions": {"ref_name": {"include": ["refs/tags/v*"], "exclude": []}},
    "rules": [{"type": "update"}, {"type": "deletion"}]}
   EOF
   ```

   **The read-back,** recorded at the foot of the plan (exit criterion 5): the list, then each ruleset by the id
   the list gives. Each must show `"enforcement": "active"` and `"bypass_actors": []`, with the rules above.

   ```bash
   gh api repos/macaiport/auster/rulesets
   gh api repos/macaiport/auster/rulesets/<id>
   ```

   What follows from them: **a tag once pushed cannot be moved or deleted while the rule stands, a mistyped one
   included.** So the gate comes before the push of a tag, every time.

## The disk image, when it is stale

From v0.2.0 each release carries `Auster.dmg`, the app households download (`docs/plans/mac-download.md`, section 9). It
holds nothing of a version's, so the same file goes out with every release until something that goes into the app changes:
`download/Info.plist`, `download/open.sh`, the launcher, or the script app's icon and `PkgInfo`. `download/pin.tsv` records
the file, and is committed before the release commit. In a clean checkout of `main`, pushed:

```bash
[ "$(cut -f 7 download/pin.tsv)" = "$(tools/build-download --src)" ] && echo "the image stands" || echo "a new image is needed"
```

A new one is made on the development Mac, at its own screen (over SSH the login keychain is locked), **each time on the
owner's yes:** it signs in the developer's name and sends a file to Apple. The certificate's whole name, as Keychain Access
shows it under My Certificates, is given when the tool runs and written nowhere in this repo:

```bash
export AUSTER_SIGN_IDENTITY='Developer ID Application: <name> (<team>)' AUSTER_NOTARY_PROFILE=auster-notary
line=$(tools/sign-download) && printf '%s\n' "$line" > download/pin.tsv
```

**Before each run, who may use the key is looked at:** in Keychain Access, under My Certificates, the private key beneath the
certificate, opened, Access Control: "Confirm before allowing access" is chosen, and no program is listed. The same key signs
another download of the developer's, so an answer given there counts here too.

macOS asks twice, for the app and for the image, whether `codesign` may use the key: **Allow** each time, never Always
Allow, which would let any program of the account sign unasked. Apple's notary then takes some minutes, or hours (the
first time it had not answered after one); keep the Mac unlocked, since its credential cannot be read while the screen
is locked. The tool builds the app from `origin/main`'s own files, and after Apple's answer it checks the image as the
gate does, moves it to `~/Library/Developer/Auster/download/Auster.dmg`, in place of the one before it, and prints its
pin. When any step fails it prints no pin, the line above changes nothing, and the image kept before stays. The
notary's log is printed whatever it answers: after `Accepted` its issues are to be `null`, and after a refusal it says why. When the notary has not answered within an hour, or a
step after the signing fails, the signed image is kept in `waiting/` beside it, and this goes on with it, asking for no
key and signing nothing:

```bash
line=$(tools/sign-download --resume) && printf '%s\n' "$line" > download/pin.tsv
```

Deleting `waiting/` gives that image up. Then commit `download/pin.tsv` and push it.

**The change to the app that asks for a new image** also sets `download/Info.plist`'s two version strings to the release that will
first carry it: nothing else checks that they moved. While that image is being made, the gate refuses `main`, as it should. A
release that cannot wait reverts the app's change first; the pin and the kept image then stand as they were.

If the kept file is lost and the app has not changed, it is fetched again from the last release's page: the gate compares
its sha256 with the pin's. The certificate, the notary's profile, and what to do if either leaks are in the plan, section 9.

## Each release

The version is `v<a>.<b>.<c>`, here `vX.Y.Z`. Work from a clean checkout of `main` with the project's account.

1. **The release commit, on `main`.** In `CHANGELOG.md`, the heading `## Unreleased` becomes
   `## vX.Y.Z (YYYY-MM-DD)`, the date the tag is made, and each change under it opens with one bold sentence
   saying what a household will notice. The gate reads a change's first line only: the bold sentence stands whole
   on it and ends in a full stop, `!` or `?` (not a colon, a comma or a semicolon), and an opening paragraph is a
   change too. The first line of `registry.tsv` names `vX.Y.Z`, and so does
   `AUSTER_SELF_VERSION` in `install.sh`. A fact line that the last release holds is never edited or removed,
   and a later judgement is added below the earlier ones (A3). Commit.
2. **The tests:** `tests/run.sh` ends with `test files failed: 0`.
3. **The gate, before the tag,** shown the kept disk image and told who signs it, as above:

   ```bash
   export AUSTER_SIGN_IDENTITY='Developer ID Application: <name> (<team>)'
   tools/release-gate vX.Y.Z --image ~/Library/Developer/Auster/download/Auster.dmg
   ```

   (The first release added `--first-release`.) It fetches `origin`, reads the commit's own files, asks
   every question it lists and names each failure. Before the tag, the one failure left is
   `there is no tag vX.Y.Z here`. Anything else is fixed with a new commit, and the gate run again; a failure of the
   pin's sources means a new image first, as above.
4. **The tag, and the gate again:** `git tag -a vX.Y.Z -m vX.Y.Z`, then the same `tools/release-gate` line,
   which must end with `release-gate: every question passes`. Until it is pushed, a wrong tag can still be
   deleted (`git tag -d vX.Y.Z`).
5. **Before the move** (UL10, D3.9): the tagged commit is taken by an update on one Mac that has Auster
   installed, with that Mac's real figures, starting the engine through the new job programs and each new
   build at the household's setting. Until `release` moves, `install.sh update` would fetch the old commit, so
   the tag's own driver is run from a clean copy of its tree, as `install.sh` hands over to it (its contract,
   in `install.sh`'s header), the way the first real install was run (`docs/phase-2.md`, section 13):

   ```bash
   T=$(mktemp -d) && git archive vX.Y.Z | tar -x -C "$T"
   /bin/bash "$T/common/driver.sh" update --commit "$(git rev-parse 'vX.Y.Z^{commit}')" --line release --version vX.Y.Z
   ```

   **For v0.1.0, the app's checks come here too** (`docs/plans/app.md`, section 8 and exit criterion 4). An update
   never writes an app the Mac does not have, so `auster app` writes it after the update; then the checks, and the
   look at the screen. One that fails is handled as section 8 says, before the tag is pushed. Its item 4 (the Dock
   through a replacement) needs an update that changes the app, so it waits for the first one that does.
6. **Publish,** in this order:

   ```bash
   git push origin main
   git push origin vX.Y.Z
   git push origin 'vX.Y.Z^{commit}:refs/heads/release'
   ```

   The last line creates `release` at the first release and moves it forward after that; the ruleset refuses
   anything that is not a fast-forward.
7. **The release page,** whose text is the tag's section of `CHANGELOG.md`, copied by a command and never
   typed in, with the disk image the gate was shown attached to it. The file's own name is the download's name, and the
   guide's link ends with it, so it is never renamed. It is made as a draft, which nobody else sees, so that the file is compared
   before anyone can fetch it (the draft was first used for v0.2.0):

   ```bash
   git show vX.Y.Z:CHANGELOG.md | awk -v h='## vX.Y.Z (' 'index($0, h) == 1 { p = 1; next } /^## / { p = 0 } p' \
     | gh release create vX.Y.Z ~/Library/Developer/Auster/download/Auster.dmg --draft --verify-tag --title vX.Y.Z --notes-file -
   gh release download vX.Y.Z --pattern Auster.dmg --output - | shasum -a 256 | cut -c1-64
   git show vX.Y.Z:download/pin.tsv | cut -f 6
   ```

   The last two lines printed must be the same. If they differ, the draft's file is replaced (`gh release upload vX.Y.Z
   ~/Library/Developer/Auster/download/Auster.dmg --clobber`) and compared again. GitHub then keeps a published release as it is,
   the file and the tag (immutable releases, on since 2026-12-17: `docs/plans/mac-download.md`, DL15), so this is the last moment to
   mend it. The first line below must print `true`, or it is not published. Then it is, the third line must print `true` as well, and
   what the page gives is fetched as a household's browser would fetch it, and compared in the same way:

   ```bash
   gh api repos/macaiport/auster/immutable-releases --jq .enabled
   gh release edit vX.Y.Z --draft=false
   gh release view vX.Y.Z --json isImmutable --jq .isImmutable
   curl -fsSL https://github.com/macaiport/auster/releases/download/vX.Y.Z/Auster.dmg | shasum -a 256 | cut -c1-64
   git show vX.Y.Z:download/pin.tsv | cut -f 6
   ```

   If they differ now, the file can be neither taken off the page nor replaced: the guide is built with no download
   (`site/build --no-download`), and the next version carries the image.

8. **After the move:** one installed Mac is looked at within the day (D3.9); after the first move, UL11 as well.
   On `main`, a new `## Unreleased` heading goes back on top for the next changes.
9. **The guide, from the release commit, the same day** (`docs/plans/site.md`, section 10, step 4). Each release changes
   it, since its version line, its download's size and its sha256 are read from the release. **The owner's "publish"
   covers it, and Claude runs it** (owner, 2026-12-30: "Yes, take it over", asked whether Claude may commit the deploy's record and deploy the guide
   each time the owner says publish; until then the owner typed it). The question that asks for the "publish" names the guide, so that the owner knows a deploy is coming, and a guide
   deployed at any other time is asked about by itself. It is run in the website's repository, with the release commit in full:

   ```bash
   npm run deploy:guide -- $(git rev-parse vX.Y.Z^{commit})
   ```

   The script builds the guide from that commit, uploads it and runs the outside check (`site.md`, section 11). It accepts
   only the commit `release` names, or a later one that changes nothing outside `site/`, and then prints a tag, which is
   recorded here as a record only:

   ```bash
   git tag -a site/prod-YYYY-MM-DD <the commit> -m 'the guide, deployed'
   git push origin site/prod-YYYY-MM-DD
   ```

   The script also writes `cloudflare/guide-manifest.json` in the website's repository. That one file is committed and pushed there, and nothing
   else is written there from here: the one exception to a session writing only in its own repository. If the deploy asks for the Keychain at the
   Mac's screen, that is the owner's to answer.

   If the outside check fails, the earlier deployment is put back as `site.md` section 13 says; nothing on a household's
   Mac depends on the site.

**Rehearsed for v0.1.0 on 2026-12-01,** steps 1 to 3, on a commit of `main` (`704d351`) that was never pushed, with
the changelog's section dated 2026-12-02: the gate (`tools/release-gate v0.1.0 --first-release`) first refused the
section's form, which gave step 1 its sentence on the first line; with that put right it passed every question but
the tag, the publishers among them (both models at Hugging Face, and the engine's archive fetched from GitHub with
the registry's sha256), and `tests/run.sh` ended with `test files failed: 0` over 177 test files. No tag was made,
since tags are shared by every worktree of a checkout. Steps 4 to 8 are untried.

**Cut on 2026-12-02:** v0.1.0 at `8b03a53`, an alpha, steps 1 to 7 as written. The whole suite green (177 test files)
and the gate passing every question but the tag; then the tag, the gate passing every question; step 5 on the
development Mac, with the app's checks (`docs/phase-2.md`, section 17); `main`, the tag and `release` pushed; the
release page made with the project's account (`GH_CONFIG_DIR` set to its `gh` folder), its text the changelog's
section. Step 8 follows.

**v0.1.1, steps 1 to 3 on 2026-12-02:** the first release to change `AUSTER_SELF_VERSION`, and with it the suite
went red, 136 of 186 test files: the fixtures ran the repo's `install.sh`, which fetches the tag of its own version
when the release names another, and their release is v0.1.0. They now run a copy pinned to v0.1.0
(`tests/install-helpers.sh`, `INSTALL_FX`); T56 reads the real line, which the gate holds to the tag. Then the whole
suite green (186 test files), the mutants of U8's tests and of the changed ones red (64 of 64), and the gate passing
every question but the tag.

**Cut on 2026-12-02:** v0.1.1 at `1057381`, steps 4 to 7 on the owner's word. The tag, and the gate passing every
question. Step 5 on the development Mac from a shell with no terminal, so the driver's question was answered from a
file (`AU_TTY`): a first run answering no, to read the question (Auster's programs alone, from v0.1.0 to v0.1.1,
nothing downloaded), then yes. The programs were put in place and the run ended at its server check (exit 4): the
engine job would not start the engine (`not-home`), for a cause v0.1.1 did not bring, the home-network rule as it
reads the default route (`SPEC.md`, Next). With the cause removed the engine job started the engine by itself,
`auster restart` passed the check and removed `jobs/previous/`, and a second run of the driver found nothing to
change and wrote the stamp. Then `main`, the tag and `release` pushed, and the release page made with the project's
account. So on that Mac v0.1.1 did not come through `auster update`: the first real one needs a Mac still on an
older version when `release` moves.

**Cut on 2026-12-03:** v0.1.2 at `92e960c`, steps 1 to 7 on the owner's word. The whole suite green (193 test files)
and the gate passing every question; step 5 on the development Mac with a VPN app connected and holding the default
route, its answers from a file (`AU_TTY`) as for v0.1.1: the programs from v0.1.1 to v0.1.2, nothing downloaded, and
this time the engine job started the engine by itself and the server check passed, which is what v0.1.2 is for. The
measurements of `docs/plans/home-network.md`'s exit criterion 6 were made the same day, before the push. Then `main`,
the tag and `release` pushed, and the release page made with the project's account.

**Cut on 2026-12-04:** v0.1.3 at `5ba9c2b`, steps 1 to 7 on the owner's word. `report` came into `main` by a
fast-forward; it had left `## Unreleased` empty, so the release commit wrote the section. The whole suite green (201
test files) and the gate passing every question but the tag; then the tag, the gate passing every question. Step 5
on the development Mac, its answers from a file (`AU_TTY`) as before: a first run answering no, to read the question
(the programs from v0.1.2 to v0.1.3, nothing downloaded), then yes; the server check passed at 75.0 tokens a second
and `auster status` named v0.1.3. Then `main`, the tag and `release` pushed, and the release page made with the
project's account.

**v0.1.4, steps 1 to 3 on 2026-12-06:** `terminal` (`docs/plans/terminal.md`) merged into `main` on the owner's word
("Yes, prepare v0.1.4"), then the release commit. A reader of the most capable model found two faults in its section:
the first change's bold sentence ran onto a second line, which the gate reads no further than the first and would
have refused, and the opening said more than the fix does. Both were put right in a second commit, with the line of
`docs/plans/front-door.md` that T148 refused on `main`, in the wording the front door's branch had given it. Then the
mutants of the Terminal tests and of the tests it changed red (30 of 30), the whole suite green (203 test files) as
one run on the last commit, and the gate passing every question but the tag.

**Cut on 2026-12-06:** v0.1.4 at `4e85cf6`, steps 4 to 7 on the owner's word ("Publish"). The tag, and the gate
passing every question. Step 5 on the development Mac, its answers from a file (`AU_TTY`) as before: a first run
answering no, to read the question (the programs from v0.1.3 to v0.1.4, nothing downloaded, and the Terminal line),
then yes; the server check passed at 75.9 tokens a second, the line was added to `~/.zshrc`, and `auster status`
named v0.1.4. Then `main`, the tag and `release` pushed, and the release page made with the project's account.


**Cut on 2026-12-19:** v0.2.0 at `2af52e2`, steps 1 to 7 on the owner's word ("start the checks and publish"), the first
release with a front door and with `Auster.dmg`. Before the release commit the gate asked for the newest Go of the front
door's line, go1.27.5, fetched with the owner's yes and its sha256 checked against go.dev's list; the front door was built
again with it. A reader of the most capable model read the section against the code and found, among seven faults, that it
did not say an Android device or another computer cannot pair after an update that cannot be undone, and that it spoke of the
iPhone and iPad app as if it were out; all were folded before the commit. Then the whole suite green (260 test files) and the
gate passing every question but the tag; then the tag, the gate passing every question. Step 5 on the development Mac, its
answers from a file (`AU_TTY`): a first run answering no showed that a game held the memory the server's check needs, so the
yes waited until the game was closed and the engine had started again, which took until some other programs were quit as
well (`SPEC.md`, "After v0.2.0"); then the programs from v0.1.4 to v0.2.0, nothing downloaded, and the server answered
through its front door at 75.1 tokens a second and refused a request with no credential. Then `main`, the tag and `release`
pushed; the release page made as a draft with the kept image, its sha256 the pin's, published (immutable), and the image
fetched again from the page as a browser would, with the same sha256.

**Cut on 2026-12-30:** v0.2.1 at `8b60986`, steps 1 to 7 on the owner's word ("Publish", and "Yes, do both" for the push), a person's
conversations kept on the Mac. The tag was made five times on the development Mac and only the fifth was pushed, because step 5 was held for the owner's own iPhone and iPad, and they
found what no test had: a device paired for another person showed the first person's conversations, and Auster's lines hid the top of the page (2026-12-23); the iPad's
clearing never ended (2026-12-29; `history.md`, section 10a). Work beside it found the chat page fetching addresses an answer named (2026-12-28), and an answer lost when two devices held one conversation (2026-12-30).
Each fix was followed by the whole suite, the mutants of what it touched, `phone/test`, the gate, and step 5 again. On `8b60986`: the suite green (279 test files); `phone/test` green on a simulated iPhone and iPad, the history rows on the fix's own commit;
the gate passing every question but the tag, then with it. Step 5, its answers from a file (`AU_TTY`): a first run answering no, to read the question (Auster's
own programs, nothing downloaded), then `yes`, since `y` is refused; the server check passed at 74.1 tokens a second, the installed programs were the tag's byte for byte, and `auster verify` passed. Then the iPad's session passed
(`history.md`, section 10). Then the gate once more, `main`, the tag and `release` pushed; the draft with the kept image, unchanged since v0.2.0, its sha256 the pin's, published (immutable), and fetched
again from the page with the same sha256. `hleave` on the simulated iPhone is a race known before this release; its mending waits on the app's update.
Step 9 the same day: the guide deployed by the owner from `18c7353`, which corrects one sentence on VPNs in `site/` alone, tagged
`site/prod-2026-12-30`; checked from outside, its 15 paths by the deploy itself, and the install page's link to v0.2.1's image by hand.

**v0.2.2, steps 1 to 3 on 2026-12-31** (owner: "Yes, get it ready"), neither tagged nor published. `## Unreleased` had named one of the
three changes `main` held; the release commit wrote the other two, and checking their words against the code found that `auster rollback`
took `no` and not `n`, put right first (T27, T27f). Then the whole suite green in four parts at once (279 test files), and the mutants of what the
release touches red. A reader of the most capable model found no false promise and five sentences of the changelog and the guide that said a little
too much; they were corrected in a commit of words alone, and the tests that read them run again. `phone/test` was not run again: the front door is the one it
passed with on 2026-12-30, byte for byte. The disk image stands. Left for the owner's "publish": the section's date set to the day of the tag, and
steps 3 to 9. Best once the app's 1.0.1 is in the App Store, since the guide's steps for Screen Time need it.

**The guide launched on 2026-12-20 (UTC)** at `auster.build`, from v0.2.0's commit `2af52e2`, with the owner's approval of
each deploy and apply in the website's repository; the outside check passed on 15 paths, and the tag is
`site/prod-2026-12-20`. Step 9 is that launch's deploy, from now on done at every release.

## What the gate asks

`tools/release-gate` prints its questions with `tools/release-gate` and no arguments, and its test is
`tests/t39-release-gate.sh` (T39). In short: the tag names the commit; no tag is named `release`; every other
`v` tag is older; the changelog's first heading is the tag's, in its one form, with every change opening with
a bold sentence; `AUSTER_SELF_VERSION` is the tag; the registry gate (`tools/check-registry`) passes with the
tag, the commit's assets and the release's registry; each model, vision part and engine a build uses is what its
publisher offers; no build uses an engine that no released build used, since the comparison of a new engine's
`--help` that D3.9 asks for is not part of the gate yet, nor a read of its source for request keys and answer fields that
tell how much of a question it kept, which the front door must take off or out before any build uses it
(`docs/plans/reuse-window.md`, section 4: `door/reuse.go`'s `reuseAsks` and `reuseTells`), and neither is the look for its words for a GPU that failed it
(`strings - libggml-metal.*.dylib`: `command buffer %d failed with status` and `backend is in error state`), which the engine's
job reads in its log (`docs/plans/give-way.md`, section 5) and no test with stand-ins can miss, nor a run of
`scripts/give-way/gm6.sh 2048`, whose eighth conversation must be found again (1 token read; the same plan, GM6); the front door's program is its sources', built again with a
Go still given security releases; and the disk image shown is the pin's, made from the commit's own sources, signed by the
identity given, stapled, and accepted by Gatekeeper. These last questions run macOS's own tools, so the gate is run on the
development Mac.
