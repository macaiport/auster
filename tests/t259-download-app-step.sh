# T259 (docs/plans/mac-download.md, sections 5 and 13): the app's step (au_app_put: an update that reaches its stamp,
# `auster app`, a first install) with a downloaded app, which here is a bundle of the identifier local.auster.app holding a
# Contents/_CodeSignature/CodeResources file, signed by nothing. The Mac's Applications folder is AU_APPS_SYSTEM, an empty
# folder of the test's own (stub_env), and nothing in it is ever written. With a downloaded app there and the script app
# at home, an update with a new app removes the script app with its sentence, writes none and leaves ~/Applications;
# with nothing at home, an update and `auster app` write nothing and make no ~/Applications. A downloaded app at home
# keeps its inode and every byte through an update whose tree's app differs, and nothing is said of it; with one in both
# places, the one at home stays. A link named Auster.app there, to a downloaded app, and an app there of another
# identifier count as none: `auster app` writes the script app as in T129. `auster app` with a downloaded app writes
# nothing and says so. The install's question has its App line say which.
# Mutants: tests/mutants/T259a (a downloaded app at home replaced), T259b (both copies left), T259c (a link or a foreign
# app trusted), T259d (~/Applications made), T259e (the home downloaded app deleted while one is in /Applications).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
A="$H/Applications" APP="$H/Applications/Auster.app" SYS="$AU_APPS_SYSTEM"
REMOVED="The app Auster in the Applications folder of your home folder was removed: the one in this Mac's Applications folder takes its place."
NOTHING="The app Auster is already in an Applications folder, so nothing was written."
FILES="Info.plist:Contents/Info.plist PkgInfo:Contents/PkgInfo Auster:Contents/MacOS/Auster Auster.icns:Contents/Resources/Auster.icns"
release() { release_at "$1" "$2"; T="$FX/tree-src-$2" TC=$2; }
pack() { tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"; }
downloaded() { # DIR [IDENTIFIER] -> DIR/Auster.app, a downloaded app: download/Info.plist (with IDENTIFIER, if given), the
  # script app's PkgInfo and icon, a program, and a CodeResources file
  local d="$1/Auster.app"
  mkdir -p "$d/Contents/MacOS" "$d/Contents/Resources" "$d/Contents/_CodeSignature"
  sed "s/local\\.auster\\.app/${2:-local.auster.app}/" "$ROOT/download/Info.plist" > "$d/Contents/Info.plist"
  cp "$ROOT/common/app/PkgInfo" "$d/Contents/PkgInfo"; cp "$ROOT/common/app/Auster.icns" "$d/Contents/Resources/Auster.icns"
  printf 'a launcher, signed by nothing\n' > "$d/Contents/MacOS/Auster"; chmod 755 "$d/Contents/MacOS/Auster"
  printf '<plist version="1.0"><dict/></plist>\n' > "$d/Contents/_CodeSignature/CodeResources"
}
script_app() { # LABEL -> ok when APP is the script app, each file equal to the data root's app/
  local p d=
  [ -d "$APP" ] && [ ! -L "$APP" ] && [ ! -e "$APP/Contents/_CodeSignature" ] || { bad "$1: [$(ls -A "$APP" 2>&1)]"; return; }
  for p in $FILES; do cmp -s "$DATA/app/${p%%:*}" "$APP/${p#*:}" || d+=" ${p#*:}"; done
  same "$d" "" "$1"
}
new_app() { # VERSION COMMIT -> release names a tree whose common/app/ differs from the one before
  release "$1" "$2"; printf '%s' "$1" >> "$T/common/app/Auster.icns"; pack
}
script_app "after the install, the script app is at home"

# --- the install's question, first, while release names the install's own tree: removed with both yeses, then installed
# again with a downloaded app in /Applications, the fixture's way (job_install), the real engine job put back after it
printf 'yes\nyes\n' > "$W/answers"
HOME="$H" AU_TTY="$W/answers" /bin/bash "$DATA/bin/auster" remove > "$W/remove.out" 2>&1
[ -e "$DATA" ] && bad "auster remove, yes twice, left the data root: $(tail -n 3 "$W/remove.out")" || ok "auster remove, yes twice"
rm -rf "$A"; downloaded "$SYS"
fixture_hook
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "a first install, a downloaded app in /Applications: exit 0"
q=$(grep -n '^  App         ' "$W/out" | head -n 1 | cut -d: -f1)
same "$(sed -n "${q:-0}p" "$W/out" 2>/dev/null)
$(sed -n "$((${q:-0} + 1))p" "$W/out" 2>/dev/null)" "  App         Auster, in an Applications folder, opens the chat page on this Mac.
              The install adds no other app." "  ...the question's App line says the install adds no other app"
says_not "The install adds an app named Auster" "  ...not that it adds one"
says_not "An app named Auster is in the Applications folder" "  ...and the install's end speaks of no app it wrote"
[ -e "$A" ] || [ -L "$A" ] && bad "  ...~/Applications was made" || ok "  ...no ~/Applications is made, so no app"
EP=$(awk -F'\t' '$1 == "engine" { print $2 }' "$DATA/door/ports")
launchctl bootout "gui/$UIDN/local.auster.engine"
for i in $(seq 100); do [ -f "$STUB_ENGINE_DIR/ports/$EP" ] || break; sleep 0.1; done
launchd_hook; cmd_hook
rm -rf "$SYS/Auster.app"
auster app
script_app "then, with none in /Applications, auster app writes the script app at home"
engine_up

# --- a downloaded app in the Mac's Applications folder, the script app at home: an update removes the script app
downloaded "$SYS"; s0=$(snapshot "$SYS")
new_app v0.1.1 1d1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
update_run ''
same "$RC" 0 "an update with a new app, a downloaded app in /Applications and the script app at home: exit 0"
[ -e "$APP" ] || [ -L "$APP" ] && bad "  ...the script app is still there" || ok "  ...the script app is removed"
same "$(grep -cF "$REMOVED" "$W/out")" 1 "  ...with its sentence, once"
says_not "is replaced by this version's" "  ...and no app is written"
[ -d "$A" ] && same "$(ls -A "$A")" "" "  ...~/Applications is left, empty" || bad "  ...~/Applications is gone"
same "$(snapshot "$SYS")" "$s0" "  ...and the downloaded app is as it was"

# --- a downloaded app in the Mac's Applications folder, nothing at home
rm -rf "$A"
auster app
same "$RC" 0 "auster app, a downloaded app in /Applications and no ~/Applications: exit 0"
outsays "$NOTHING" "  ...it says nothing was written"
[ -e "$A" ] || [ -L "$A" ] && bad "  ...~/Applications was made" || ok "  ...and no ~/Applications is made"
new_app v0.1.2 2d1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
update_run ''
same "$RC" 0 "an update with a new app, the same Mac: exit 0"
[ -e "$A" ] || [ -L "$A" ] && bad "  ...~/Applications was made" || ok "  ...no ~/Applications is made"
says_not "Applications folder" "  ...and nothing is said of an app"
same "$(snapshot "$SYS")" "$s0" "  ...the downloaded app as it was"

# --- a downloaded app at home, none in the Mac's Applications folder
rm -rf "$SYS/Auster.app"
mkdir -m 700 "$A"; downloaded "$A"; i0=$(stat -f %i "$APP"); h0=$(snapshot "$A")
new_app v0.1.3 3d1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
update_run ''
same "$RC" 0 "an update with a new app, a downloaded app at home: exit 0"
same "$(stat -f %i "$APP")" "$i0" "  ...the downloaded app keeps its inode"
same "$(snapshot "$A")" "$h0" "  ...and every byte, though the tree's app differs"
says_not "Applications folder" "  ...and nothing is said of it"
auster app
same "$RC" 0 "auster app, a downloaded app at home: exit 0"
outsays "$NOTHING" "  ...it says nothing was written"
same "$(snapshot "$A")" "$h0" "  ...and nothing was"

# --- a downloaded app in both places
downloaded "$SYS"; s0=$(snapshot "$SYS")
new_app v0.1.4 4d1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
update_run ''
same "$RC" 0 "an update with a new app, a downloaded app in both places: exit 0"
same "$(snapshot "$A")" "$h0" "  ...the one at home stays, every byte"
same "$(snapshot "$SYS")" "$s0" "  ...and the one in /Applications"
says_not "Applications folder" "  ...and nothing is said"
auster app
same "$RC:$(snapshot "$A")" "0:$h0" "auster app, a downloaded app in both places: exit 0, and the one at home stays"
outsays "$NOTHING" "  ...it says nothing was written"

# --- a link, or another identifier, at the Mac's Applications folder: none there
rm -rf "$SYS/Auster.app" "$APP"
downloaded "$W/elsewhere"; ln -s "$W/elsewhere/Auster.app" "$SYS/Auster.app"
auster app
same "$RC" 0 "auster app, /Applications/Auster.app a link to a downloaded app: exit 0"
script_app "  ...the script app is written, as in T129"
outsays "The app Auster is in the Applications folder of your home folder: double-clicked, it opens the chat page on this Mac." "  ...and it says so"
[ -L "$SYS/Auster.app" ] && same "$(readlink "$SYS/Auster.app")" "$W/elsewhere/Auster.app" "  ...the link left as it is" || bad "  ...the link is gone"
rm -f "$SYS/Auster.app"; rm -rf "$APP"
downloaded "$SYS" com.example.other
auster app
same "$RC" 0 "auster app, /Applications/Auster.app of another identifier: exit 0"
script_app "  ...the script app is written, as in T129"
[ -d "$SYS/Auster.app" ] && ok "  ...and the other app is left" || bad "  ...the other app is gone"
rm -rf "$SYS/Auster.app"

done_
