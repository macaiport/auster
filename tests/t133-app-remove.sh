# T133 (docs/plans/app.md, section 5; B8): `auster remove` takes Auster's app out of ~/Applications at its first yes,
# with the three jobs (the front door's among them), and the sentence before that yes names the app and the three jobs;
# answered no at the second question, the app is gone and the files kept. ~/Applications is never deleted, even when
# that leaves it empty. A link named Auster.app (to a folder that looks like Auster's app and holds a sentinel, there
# before the install) and another's Auster.app are left as they are, the link's target and its sentinel too, with one
# sentence. A missing app is no error. Removed whole at last, ~/Applications is still there.
# Mutants: tests/mutants/T133a (delete an app that is not Auster's), T133b (delete ~/Applications when it is left
# empty), T133c (delete the app only at the second yes).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install --app-link   # the install leaves the link as it is (T130)
A="$H/Applications" APP="$H/Applications/Auster.app"
LEFT="Auster.app in the Applications folder of your home folder is not Auster's own app, so it was left as it is."
NAMES="This stops Auster's server on this Mac, removes its three background jobs, its line in ~/.zshrc or ~/.zprofile and the app Auster in the Applications folder of your home folder."

# --- a link named Auster.app
t0=$(snapshot "$W/app-elsewhere")
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "auster remove, a link named Auster.app, yes then no: exit 0"
same "$(grep -cF "$LEFT" "$W/out")" 1 "  ...it says, once, that it is not Auster's app"
[ -L "$APP" ] && same "$(readlink "$APP")" "$W/app-elsewhere" "  ...the link is left" || bad "  ...the link is gone"
same "$(snapshot "$W/app-elsewhere")" "$t0" "  ...its target as it was, the sentinel too"

# --- another's Auster.app
rm "$APP"; mkdir -p "$APP/Contents"; sed 's/local\.auster\.app/com.example.other/' "$ROOT/common/app/Info.plist" > "$APP/Contents/Info.plist"
echo keep > "$APP/Contents/sentinel"
before=$(snapshot "$A")
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "auster remove, another's Auster.app: exit 0"
same "$(grep -cF "$LEFT" "$W/out")" 1 "  ...it says, once, that it is not Auster's app"
same "$(snapshot "$A")" "$before" "  ...and leaves it as it is, its sentinel too"

# --- Auster's app, at the first yes
rm -rf "$APP"
auster app
same "$RC" 0 "auster app writes Auster's app"
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "auster remove, Auster's app, yes then no: exit 0"
outsays "$NAMES" "  ...the sentence before the first yes names the app"
q=$(grep -nF "$NAMES" "$W/out" | head -n 1 | cut -d: -f1); y=$(grep -n 'Remove Auster? \[yes/no\]' "$W/out" | head -n 1 | cut -d: -f1)
[ -n "$q" ] && [ -n "$y" ] && [ "$q" -le "$y" ] && ok "  ...before that yes" || bad "  ...the sentence at line $q, the question at $y"
[ -e "$APP" ] || [ -L "$APP" ] && bad "  ...the app is still there" || ok "  ...the app is gone after the first yes"
outsays "The files are kept." "  ...and the files kept at the no"
[ -d "$A" ] && [ ! -L "$A" ] && same "$(ls -A "$A")" "" "  ...~/Applications is left, empty" || bad "  ...~/Applications was deleted"
same "$(stat -f %Lp "$A" 2>/dev/null)" 755 "  ...with its mode"

# --- no app at all
ANSWERS=$'yes\nyes\n' auster remove
same "$RC" 0 "auster remove, yes twice, no app: exit 0"
outsays "Auster is removed from this Mac." "  ...Auster is removed"
grep -qF "Applications folder of your home folder is" "$W/out" && bad "  ...it speaks of a missing app" || ok "  ...a missing app is no error, and nothing is said of it"
[ -d "$A" ] && ok "  ...~/Applications is still there" || bad "  ...~/Applications was deleted"
done_
