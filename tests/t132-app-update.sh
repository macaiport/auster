# T132 (docs/plans/app.md, section 5, with the whole bundle replaced): the app's step in the update, and `auster app`.
# A second paste after an install that never finished (no stamp), with ~/Applications and the app removed, writes both,
# as a first install would, and hands over to `auster pair` as a first install's end does. An update with nothing of
# the app changed moves nothing: not the bundle's inode, not its mtime (set old beforehand with touch -t), not any
# file's inode. An update with only common/app/ changed asks no question (a yes is ready, and never read), leaves
# Auster.app a new bundle (another inode, its mtime moved) with every file equal to the new tree's, the data root's app/
# too, leaves no .Auster.app.new.* or .Auster.app.old.*, and makes no engine restart (the kickstarts counted). A
# replacement cut short between its two renames (no Auster.app, an Auster .Auster.app.old.<pid>) is put back, then
# updated. An update whose programs fail their server check leaves the app as it was, and jobs/previous/ holds only the
# programs (the front door's two among them), its auster byte for byte the old bin/auster; `auster rollback` of the
# programs leaves the app as it was too. An app the person removed is not put back by an update, and with
# ~/Applications removed too that is not made. `auster app` puts back a removed app from the data root's app/, making
# ~/Applications, with no quarantine mark even when those files carry one; it refuses when Auster is not installed,
# making no ~/Applications.
# Mutants: tests/mutants/T132a (count the app as a program: a question and a restart), T132b (put back an app the person
# removed), T132c (replace the bundle on every update), T132d (leave the old bundle behind), T132e (run the app's step
# only after a yes), T132f (do not put back a replacement cut short).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
engine_up
A="$H/Applications" APP="$H/Applications/Auster.app"
FILES="Info.plist:Contents/Info.plist PkgInfo:Contents/PkgInfo Auster:Contents/MacOS/Auster Auster.icns:Contents/Resources/Auster.icns"
ino() { stat -f %i "$1" 2>/dev/null; }
inodes() { local p; for p in $FILES; do printf '%s %s\n' "${p#*:}" "$(ino "$APP/${p#*:}")"; done; }
release() { release_at "$1" "$2"; T="$FX/tree-src-$2" TC=$2; }
pack() { tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"; }
leftovers() { ls -A "$A" 2>/dev/null | grep '^\.Auster\.app\.' | tr '\n' ' '; }
restarts() { case "$(job_calls "$1")" in *kickstart*|*bootstrap*) echo yes ;; *) echo no ;; esac; }
equal_to() { # DIR LABEL -> each of the app's four files a regular file equal to DIR's, the program mode 0755
  local p bad_=
  for p in $FILES; do
    [ -f "$APP/${p#*:}" ] && [ ! -L "$APP/${p#*:}" ] && cmp -s "$1/${p%%:*}" "$APP/${p#*:}" || bad_+=" ${p#*:}"
  done
  same "$bad_" "" "$2"
  same "$(stat -f %Lp "$APP/Contents/MacOS/Auster" 2>/dev/null)" 755 "  ...its program mode 0755"
}
equal_to "$ROOT/common/app" "after the install, the app is the tree's"

# --- a second paste after an install that never finished
rm -f "$DATA/_update/scripts"; rm -rf "$A"
repaste $'\n'
same "$RC" 0 "a second paste with no stamp, ~/Applications removed: exit 0"
says "Each device pairs once, with \`auster pair\`, which starts now" "  ...it finishes the install"
[ -d "$A" ] && same "$(stat -f %Lp "$A")" 700 "  ...~/Applications made, mode 0700" || bad "  ...no ~/Applications"
equal_to "$ROOT/common/app" "  ...and the app written"

# --- an update with nothing of the app changed
release v0.1.1 "$COMMIT2"
touch -t 202001010000 "$APP"; i0=$(ino "$APP"); m0=$(stat -f %m "$APP"); f0=$(inodes); n=$(wc -l < "$STUB_LOG")
update_run ''
same "$RC" 0 "v0.1.1, the app the same: exit 0"
same "$(ino "$APP")" "$i0" "  ...the bundle's inode does not move"
same "$(stat -f %m "$APP")" "$m0" "  ...nor its mtime"
same "$(inodes)" "$f0" "  ...nor any file's inode"
same "$(restarts "$n")" no "  ...no engine restart"
says_not "The app Auster in the Applications folder" "  ...and nothing said of it"

# --- an update with only common/app/ changed
release v0.1.2 1c1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
printf 'a new look' >> "$T/common/app/Auster.icns"; pack
touch -t 202001010000 "$APP"; i0=$(ino "$APP"); m0=$(stat -f %m "$APP"); n=$(wc -l < "$STUB_LOG")
update_run $'yes\n'
same "$RC" 0 "v0.1.2, only common/app/ changed: exit 0"
says_not "[yes/no]" "  ...no question asked"
[ -n "$(ino "$APP")" ] && [ "$(ino "$APP")" != "$i0" ] && ok "  ...Auster.app is a new bundle, another inode" || bad "  ...Auster.app's inode is $(ino "$APP"), as before ($i0)"
[ "$(stat -f %m "$APP" 2>/dev/null || echo 0)" -gt "$m0" ] && ok "  ...its mtime moved, so Finder shows the new icon" || bad "  ...its mtime did not move"
equal_to "$T/common/app" "  ...every file the new tree's"
d=; for p in $FILES; do cmp -s "$T/common/app/${p%%:*}" "$DATA/app/${p%%:*}" || d+=" ${p%%:*}"; done
same "$d" "" "  ...the data root's app/ the new tree's too"
same "$(leftovers)" "" "  ...no .Auster.app.new.* or .Auster.app.old.* left"
same "$(restarts "$n")" no "  ...no engine restart"
says "The app Auster in the Applications folder of your home folder is replaced by this version's." "  ...and it says so"

# --- a replacement cut short between its two renames
release v0.1.3 2c1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
printf 'another look' >> "$T/common/app/Auster.icns"; pack; T3=$T
mv "$APP" "$A/.Auster.app.old.12345"
update_run $'yes\n'
same "$RC" 0 "v0.1.3, no Auster.app and an Auster .Auster.app.old.12345: exit 0"
[ -d "$APP" ] && ok "  ...Auster.app is back, not taken for one the person removed" || bad "  ...no Auster.app"
equal_to "$T3/common/app" "  ...then updated: every file the new tree's"
same "$(leftovers)" "" "  ...and nothing left beside it"

# --- programs that fail their server check, then `auster rollback`
release v0.2.0 3c1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
printf '# a change in v0.2.0\n' >> "$T/common/auster"
awk '{ print } /^set -u$/ && !d { print "exit 1"; d = 1 }' "$ROOT/common/auster-engine" > "$T/common/auster-engine"; pack
cp -p "$DATA/bin/auster" "$W/old-auster"; i0=$(ino "$APP"); f0=$(inodes)
AU_SERVER_CHECK_SECS=4 update_run $'yes\n'
same "$RC" 4 "v0.2.0, whose engine job does not start the engine: exit 4"
same "$(ls "$DATA/jobs/previous" 2>/dev/null | tr '\n' ' ')" "auster auster-check auster-door auster-engine capability-lib.js capability.js clipboard.js frontdoor mint-id registry-lib.js registry.js " \
  "  ...jobs/previous holds the programs, and nothing of the app"
cmp -s "$DATA/jobs/previous/auster" "$W/old-auster" && ok "  ...its auster byte for byte the old bin/auster" || bad "  ...jobs/previous/auster is not the old bin/auster"
same "$(ino "$APP"):$(inodes)" "$i0:$f0" "  ...the app as it was"
ANSWERS= auster rollback
same "$RC" 0 "auster rollback of the programs: exit 0"
cmp -s "$DATA/bin/auster" "$W/old-auster" && ok "  ...the old bin/auster is back" || bad "  ...bin/auster is not the old one"
same "$(ino "$APP"):$(inodes)" "$i0:$f0" "  ...and the app as it was"

# --- an app the person removed
release v0.2.1 4c1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
printf 'a third look' >> "$T/common/app/Auster.icns"; pack
rm -rf "$APP"
update_run ''
same "$RC" 0 "an update with a new app, after the app was removed: exit 0"
[ -e "$APP" ] && bad "  ...the app was put back" || ok "  ...the app is not put back"
rm -rf "$A"
update_run ''
same "$RC" 0 "an update after ~/Applications was removed too: exit 0"
[ -e "$A" ] && bad "  ...~/Applications was made" || ok "  ...~/Applications is not made"

# --- auster app
xattr -w com.apple.quarantine '0081;00000000;Test;' "$DATA/app/Auster" && xattr -w com.apple.quarantine '0081;00000000;Test;' "$DATA/app/Auster.icns"
auster app
same "$RC" 0 "auster app, the app and ~/Applications removed: exit 0"
[ -d "$A" ] && same "$(stat -f %Lp "$A")" 700 "  ...~/Applications made, mode 0700" || bad "  ...no ~/Applications"
equal_to "$DATA/app" "  ...the app put back from the data root's app/"
outsays "The app Auster is in the Applications folder of your home folder: double-clicked, it opens the chat page on this Mac." "  ...and it says so"
same "$(find "$APP" -exec xattr {} + 2>/dev/null | grep -c 'com.apple.quarantine')" 0 "  ...with no quarantine mark, though its sources carry one"
mkdir -p "$W/bare home/Library/Application Support"; cp "$DATA/bin/auster" "$W/auster-copy"
HOME="$W/bare home" /bin/bash "$W/auster-copy" app > "$W/out" 2>&1; RC=$?
same "$RC:$(cat "$W/out")" "1:Auster is not installed on this Mac." "auster app where Auster is not installed: exit 1, and it says so"
[ -e "$W/bare home/Applications" ] && bad "  ...~/Applications was made" || ok "  ...and no ~/Applications is made"
done_
