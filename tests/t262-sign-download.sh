# T262 (docs/plans/mac-download.md, sections 9 and 13): tools/sign-download, against the stubs of macOS's signing tools
# (tests/stubs/codesign, hdiutil, xcrun and spctl; behind them signing_guard, so that none of the real ones is ever run)
# and a Go stand-in through AUSTER_GO_HOME, in a scratch repo with an origin of its own. The image is made from a
# `git archive` copy of a commit on origin's main, origin/main by default, never from the working tree: the app signed
# with the hardened runtime and a timestamp and without --deep, before the image is made; the image signed with its own
# identifier and a timestamp; the notary given a keychain profile's name and no other credential, and its answer waited
# for; stapled only once accepted; then mounted read-only, the app in it verified, its signer and the image's compared
# with the identity given, and unmounted; its ticket and Gatekeeper's answer checked. The image is moved to the kept
# folder as Auster.dmg, and one pin line, the whole of standard output, is printed from that file. With no identity
# (or one not of a Developer ID Application certificate's whole name), no profile, a commit not on origin's main, a kept
# folder that is a link, or over SSH, it stops before anything is signed; with a submission refused (the notary's log
# printed) or not answered, or any check failing, it stops: no pin, no folder of its own and nothing mounted left, and
# the image kept before left as it was. An image the system holds busy is unmounted by force. The repo's tree is
# unchanged after every case, and every one of the four tools was reached through its stub.
# git: as T39 has it, /usr/bin/git for this file alone, with no system or global settings.
# Mutants: tests/mutants/T262a (no runtime option), T262b (stapled after a refusal), T262c (a password as an argument),
# T262d (a pin printed for an image not stapled), T262e (the pin written into the tree), T262f (no timestamp on the app),
# T262g (--deep added), T262h (built from the working tree), T262i (the signer not compared), T262j (the image left mounted).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env; signing_guard
W=$(mktemp -d "${TMPDIR%/}/t262.XXXXXX")
mkdir "$W/git-bin" && ln -s /usr/bin/git "$W/git-bin/git"; PATH="$W/git-bin:$PATH"
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid \
  GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
export HOME="$W/home" STUB_NOW=1797249600   # 2026-12-14, noon UTC
mkdir -p "$HOME"
K="$HOME/Library/Developer/Auster/download"
KIND='Developer ID Application' TEAM=$(printf 'ABCDE%s' 12345)
export AUSTER_SIGN_IDENTITY="$KIND: Example Signer ($TEAM)" AUSTER_NOTARY_PROFILE=stand-in-profile
export AUSTER_GO_HOME="$W/go"
mkdir -p "$W/go/go1.27.4/bin"
cat > "$W/go/go1.27.4/bin/go" <<'EOF'
#!/bin/bash
out= prev=
[ "$1 $2" = "env GOVERSION" ] && { echo go1.27.4; exit 0; }
[ "$1" = build ] || exit 2
for a in "$@"; do [ "$prev" = -o ] && out=$a; prev=$a; done
echo 'launcher, a stand-in' > "$out"
EOF
chmod 755 "$W/go/go1.27.4/bin/go"

S="$W/repo" O="$W/origin.git"
git init -q --bare "$O"; git init -q -b main "$S"
g() { git -C "$S" "$@"; }
g remote add origin "$O"
mkdir -p "$S/common"; cp -R "$ROOT/tools" "$ROOT/download" "$S/"; cp -R "$ROOT/common/app" "$S/common/"; rm -f "$S/download/pin.tsv"
g add -A; g commit -qm first; C1=$(g rev-parse HEAD)
printf '# the second commit\n' >> "$S/download/open.sh"; g commit -qam second; C2=$(g rev-parse HEAD); g push -q origin main
printf '# not committed\n' >> "$S/download/open.sh"   # the working tree, which no image is made from
tree0=$(g status --porcelain --ignored --untracked-files=all)

run() { # ARG... -> tools/sign-download, its output in $W/out and $W/err, its exit code in RC; the tree checked after it
  : > "$STUB_LOG"
  "$S/tools/sign-download" "$@" > "$W/out" 2> "$W/err" < /dev/null; RC=$?
  cat "$STUB_LOG" >> "$W/log-all"
  same "$(g status --porcelain --ignored --untracked-files=all)" "$tree0" "  ...the repo's tree is as it was"
  same "$(ls -A "$TMPDIR" | grep -c '^auster-sign-download\.') $(cat "$STUB_DIR/hdiutil-attached" 2> /dev/null | wc -l | tr -d ' ')" "0 0" \
    "  ...no folder of the tool's left, and nothing mounted"
}
tools_called() { # -> each call of the four tools, in order, its folder as T and the identity and profile as placeholders
  grep -E '^(codesign|hdiutil|xcrun|spctl) ' "$STUB_LOG" |
    sed -e 's|[^ ]*/auster-sign-download\.[A-Za-z0-9]*/|T/|g' -e "s|$AUSTER_SIGN_IDENTITY|<identity>|" -e "s|$AUSTER_NOTARY_PROFILE|<profile>|"
}
look() { # -> what the kept image holds, in $W/look
  rm -rf "$W/look"; mkdir "$W/look"
  hdiutil attach -nobrowse -readonly -mountpoint "$W/look" "$K/Auster.dmg" > /dev/null
  rm -rf "$W/seen"; mkdir "$W/seen"; cp -R "$W/look/" "$W/seen/"; find "$W/seen" ! -type l -exec chmod u+w {} +
  hdiutil detach "$W/look" > /dev/null
}
stopped() { # LABEL REASON -> the last run failed, saying REASON, printed no pin, and left the kept image as it was
  same "$RC:$(cat "$W/out")" "1:" "$1: stops, and prints no pin"
  grep -qF "$2" "$W/err" && ok "  ...saying: $2" || bad "  ...without saying: $2"
  same "$(shasum -a 256 < "$K/Auster.dmg" 2> /dev/null)" "$KEPT" "  ...the image kept before is as it was"
}

# --- the stubs are what stands between this test and macOS's own tools
for t in codesign hdiutil xcrun spctl; do same "$(command -v "$t")" "$TESTS/stubs/$t" "$t is the stub"; done

# --- the good run, on origin/main
run; same "$RC" 0 "origin/main: signed, notarized, stapled, checked and kept"
[ "$RC" = 0 ] || cat "$W/err"
same "$(tools_called)" "codesign -f --timestamp -o runtime -s <identity> T/build/Auster.app
hdiutil create -volname Auster -srcfolder T/image -format UDZO T/Auster.dmg
codesign --timestamp -s <identity> -i local.auster.app.dmg T/Auster.dmg
xcrun notarytool submit T/Auster.dmg --keychain-profile <profile> --wait --output-format json
xcrun stapler staple T/Auster.dmg
hdiutil attach -nobrowse -readonly -mountpoint T/mnt T/Auster.dmg
codesign --verify --strict T/mnt/Auster.app
codesign -dvv T/mnt/Auster.app
hdiutil detach T/mnt
xcrun stapler validate T/Auster.dmg
spctl -a -t open --context context:primary-signature T/Auster.dmg
codesign -dvv T/Auster.dmg" "  ...by these calls, in this order"
same "$(ls -A "$K")" Auster.dmg "  ...the kept folder holds Auster.dmg alone"
mkdir "$W/c2"; g archive "$C2" | tar -x -C "$W/c2"; cp "$W/c2/download/open.sh" "$W/open.sh"
V=$(plutil -extract CFBundleShortVersionString raw -o - "$W/c2/download/Info.plist")
same "$(cat "$W/out")" "auster-download	1	$V	Auster.dmg	$(stat -f %z "$K/Auster.dmg")	$(shasum -a 256 < "$K/Auster.dmg" | cut -c1-64)	$("$W/c2/tools/build-download" --src)	$C2	2026-12-14" \
  "  ...and prints one line alone, the pin: the app's version, the kept file's size and sha256, the sources' sha256, the commit and the date"
look
cmp -s "$W/seen/Auster.app/Contents/Resources/open.sh" "$W/open.sh" && ok "  ...the app holds the commit's open.sh, not the working tree's" || bad "  ...the app's open.sh is not the commit's"
same "$(readlink "$W/seen/Applications")" /Applications "  ...beside it, a link to /Applications"
same "$(ls -A "$W/seen" | tr '\n' ' ')" "Applications Auster.app " "  ...and nothing else"
xcrun stapler validate "$K/Auster.dmg" 2> /dev/null && ok "  ...the kept image holds its ticket" || bad "  ...the kept image holds no ticket"
printf x >> "$W/seen/Auster.app/Contents/Resources/open.sh"
codesign --verify --strict "$W/seen/Auster.app" 2> /dev/null && bad "  ...the stub codesign passed a changed app" || ok "  ...and the stub codesign refuses the app once changed"
KEPT=$(shasum -a 256 < "$K/Auster.dmg")

# --- a commit by name, older than origin's main
run "$C1"; same "$RC:$(cut -f 8 "$W/out")" "0:$C1" "a commit named, an older one on origin's main: its image, its commit in the pin"
look; g show "$C1:download/open.sh" > "$W/open.sh"
cmp -s "$W/seen/Auster.app/Contents/Resources/open.sh" "$W/open.sh" && ok "  ...made from that commit's files" || bad "  ...not made from that commit's files"
KEPT=$(shasum -a 256 < "$K/Auster.dmg")

# --- stopped before anything is signed
refused() { # LABEL REASON ARG... -> the tool stops before any of the four tools is called
  local l=$1 why=$2; shift 2
  run "$@"; stopped "$l" "$why"; same "$(tools_called)" "" "  ...before any signing tool is run"
}
g checkout -q -b local-work; g commit -q --allow-empty -m "never pushed"; LOCAL=$(g rev-parse HEAD); g checkout -q main
refused "a commit not on origin's main" "commit $LOCAL is not on origin's main" "$LOCAL"
refused "something that is not a commit" "no-such-commit is not a commit" no-such-commit
AUSTER_SIGN_IDENTITY= refused "no identity" "AUSTER_SIGN_IDENTITY is not the whole name"
AUSTER_SIGN_IDENTITY=- refused "an ad hoc identity" "AUSTER_SIGN_IDENTITY is not the whole name"
AUSTER_SIGN_IDENTITY="$KIND: Example Signer" refused "an identity that is not a certificate's whole name" "AUSTER_SIGN_IDENTITY is not the whole name"
AUSTER_NOTARY_PROFILE= refused "no keychain profile" "AUSTER_NOTARY_PROFILE is not the name of a keychain profile"
SSH_CONNECTION="192.0.2.1 50000 192.0.2.2 22" refused "over SSH" "run it at this Mac's own screen"
mv "$K" "$W/kept-elsewhere"; ln -s "$W/kept-elsewhere" "$K"
run; same "$RC:$(cat "$W/out")" "1:" "a kept folder that is a link: stops, and prints no pin"
grep -qF "is not a folder" "$W/err" && ok "  ...saying so" || bad "  ...without saying so"
same "$(tools_called)" "" "  ...before any signing tool is run"
rm "$K"; mv "$W/kept-elsewhere" "$K"
run one two; same "$RC:$(cat "$W/out")" "2:" "two arguments: usage, exit 2"

# --- stopped part way: the notary, the ticket, the checks
STUB_NOTARY=invalid run; stopped "a submission the notary refuses" "the notary did not accept the image (exit 0, status Invalid)"
cat > "$W/want" <<'EOF'
xcrun notarytool submit T/Auster.dmg --keychain-profile <profile> --wait --output-format json
xcrun notarytool log 00000000-0000-4000-8000-000000000003 --keychain-profile <profile>
EOF
same "$(tools_called | sed -n '4,$p')" "$(cat "$W/want")" "  ...after asking for the notary's log, with nothing stapled"
grep -q 'The stand-in notary was told to refuse it' "$W/err" && ok "  ...the log printed" || bad "  ...the log not printed"
STUB_NOTARY=unreachable run; stopped "a notary that cannot be reached" "the notary did not accept the image (exit 1, status none)"
same "$(tools_called | sed -n '5,$p')" "" "  ...with nothing stapled, and no log asked for"
STUB_STAPLER_FAIL=staple run; stopped "a ticket that is not stapled" "the notary's ticket could not be stapled"
same "$(tools_called | grep -cE '^(hdiutil attach|spctl)')" 0 "  ...and nothing after it is run"
STUB_STAPLER_FAIL=validate run; stopped "an image with no ticket of its own" "the image holds no ticket of its own"
STUB_CODESIGN_VERIFY_FAIL=1 run; stopped "an app that fails codesign --verify --strict" "the app in the image fails codesign --verify --strict"
STUB_CODESIGN_APP_AUTHORITY="$KIND: Someone Else ($TEAM)" run
stopped "an app of another signer's" "the app in the image is signed by [$KIND: Someone Else ($TEAM)], not the identity given"
STUB_CODESIGN_IMAGE_AUTHORITY="$KIND: Someone Else ($TEAM)" run
stopped "an image of another signer's" "the image is signed by [$KIND: Someone Else ($TEAM)], not the identity given"
STUB_SPCTL_FAIL=1 run; stopped "an image Gatekeeper refuses" "Gatekeeper does not accept the image"

# --- an image the system holds busy
STUB_HDIUTIL_BUSY=1 run; same "$RC" 0 "an image held busy: unmounted by force, and kept"
same "$(tools_called | grep '^hdiutil detach')" "hdiutil detach T/mnt
hdiutil detach -force T/mnt" "  ...after a plain detach was refused"

# --- every one of the four was reached through its stub, over the whole run
for t in codesign hdiutil xcrun spctl; do
  [ "$(grep -c "^$t " "$W/log-all")" -gt 0 ] && ok "$t was reached through its stub" || bad "$t was never reached through its stub"
done
done_
