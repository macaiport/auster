# T260 (docs/plans/mac-download.md, sections 7 and 13): `auster remove` with a downloaded app, a bundle of the
# identifier local.auster.app holding a Contents/_CodeSignature/CodeResources file, signed by nothing. The Mac's
# Applications folder is AU_APPS_SYSTEM, an empty folder of the test's own (stub_env). A downloaded app at home is
# left, every byte, with the sentence that names the Trash, once; the sentence before the first yes names the three
# jobs and the line and no app; the line after it says the jobs are removed and not the app; and the list of what is
# left names no app. With the script app at home and a downloaded app in /Applications, the script app goes at the
# first yes as in T133, both sentences name it, the downloaded app is left with the Trash's sentence, and the list
# names no app after it. With a downloaded app in both places, removed whole at the second yes, both are left.
# Mutants: tests/mutants/T260a (the downloaded app deleted), T260b (nothing said), T260c (the home app named when none was
# removed).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
A="$H/Applications" APP="$H/Applications/Auster.app" SYS="$AU_APPS_SYSTEM"
TRASH="The app Auster in the Applications folder was not removed: Auster did not put it there. Move it to the Trash yourself."
NAMES="This stops Auster's server on this Mac, removes its three background jobs, its line in ~/.zshrc or ~/.zprofile and the app Auster in the Applications folder of your home folder."
SHORT="This stops Auster's server on this Mac, removes its three background jobs and its line in ~/.zshrc or ~/.zprofile."
GONE="Auster's server is stopped, and its jobs and its app are removed."
JOBS="Auster's server is stopped, and its jobs are removed."
LEFT="And the app Auster, in the Applications folder of your home folder."
downloaded() { # DIR -> DIR/Auster.app, a downloaded app: download/Info.plist, the script app's PkgInfo and icon, a program,
  # and a CodeResources file
  local d="$1/Auster.app"
  mkdir -p "$d/Contents/MacOS" "$d/Contents/Resources" "$d/Contents/_CodeSignature"
  cp "$ROOT/download/Info.plist" "$d/Contents/Info.plist"
  cp "$ROOT/common/app/PkgInfo" "$d/Contents/PkgInfo"; cp "$ROOT/common/app/Auster.icns" "$d/Contents/Resources/Auster.icns"
  printf 'a launcher, signed by nothing\n' > "$d/Contents/MacOS/Auster"; chmod 755 "$d/Contents/MacOS/Auster"
  printf '<plist version="1.0"><dict/></plist>\n' > "$d/Contents/_CodeSignature/CodeResources"
}
line() { grep -nF -- "$1" "$W/out" | head -n 1 | cut -d: -f1; }

# --- a downloaded app at home, none in /Applications
rm -rf "$APP"; downloaded "$A"; h0=$(snapshot "$A")
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "auster remove, a downloaded app at home, yes then no: exit 0"
same "$(snapshot "$A")" "$h0" "  ...the downloaded app is left, every byte"
same "$(grep -cF "$TRASH" "$W/out")" 1 "  ...the sentence that names the Trash, once"
outsays "$SHORT" "  ...the sentence before the first yes names no app"
grep -qF "$NAMES" "$W/out" && bad "  ...it names the home folder's app" || ok "  ...not the home folder's app"
outsays "$JOBS" "  ...the jobs are said removed"
grep -qF "$GONE" "$W/out" && bad "  ...and the app too" || ok "  ...and not the app"
outsays "What is left, in" "  ...what is left is listed"
grep -qF "$LEFT" "$W/out" && bad "  ...and the list names the app" || ok "  ...and the list names no app"

# --- the script app at home, a downloaded app in /Applications
rm -rf "$APP"
auster app
same "$RC" 0 "auster app, with none in /Applications, writes the script app at home"
downloaded "$SYS"; s0=$(snapshot "$SYS")
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "auster remove, the script app at home and a downloaded app in /Applications, yes then no: exit 0"
outsays "$NAMES" "  ...the sentence before the first yes names the home folder's app"
q=$(line "$NAMES"); y=$(line 'Remove Auster? [yes/no]')
[ -n "$q" ] && [ -n "$y" ] && [ "$q" -le "$y" ] && ok "  ...before that yes" || bad "  ...the sentence at line $q, the question at $y"
[ -e "$APP" ] || [ -L "$APP" ] && bad "  ...the script app is still there" || ok "  ...the script app is gone after the first yes"
outsays "$GONE" "  ...the jobs and the app are said removed"
same "$(snapshot "$SYS")" "$s0" "  ...the downloaded app in /Applications is left, every byte"
same "$(grep -cF "$TRASH" "$W/out")" 1 "  ...with the sentence that names the Trash, once"
grep -qF "$LEFT" "$W/out" && bad "  ...and the list names the app" || ok "  ...and the list of what is left names no app"
[ -d "$A" ] && [ ! -L "$A" ] && same "$(ls -A "$A")" "" "  ...~/Applications is left, empty" || bad "  ...~/Applications was deleted"

# --- a downloaded app in both places, removed whole
downloaded "$A"; h0=$(snapshot "$A")
ANSWERS=$'yes\nyes\n' auster remove
same "$RC" 0 "auster remove, a downloaded app in both places, yes twice: exit 0"
outsays "Auster is removed from this Mac." "  ...Auster is removed"
same "$(snapshot "$A")" "$h0" "  ...the downloaded app at home is left, every byte"
same "$(snapshot "$SYS")" "$s0" "  ...and the one in /Applications"
same "$(grep -cF "$TRASH" "$W/out")" 1 "  ...the sentence that names the Trash, once"
done_
