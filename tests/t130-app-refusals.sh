# T130 (docs/plans/app.md, section 5): what the app's step leaves alone. Each staged before an install, a second paste
# (an update) or `auster app`, and each left as it is, with one sentence, the install and the second paste going on to
# their end: ~/Applications a link to a folder holding a sentinel (the install); a link at Auster.app to a folder that
# looks like Auster's app and holds a sentinel (a second paste); an Auster.app whose identifier is another's (`auster
# app`); an Auster.app whose Contents/Info.plist is a link to a genuine Auster plist elsewhere (`auster app`);
# ~/Applications group-writable, holding an Auster app that differs from the tree's (a second paste), and holding none
# (`auster app`). Leftovers, at the start of `auster app`: an Auster .Auster.app.new.<pid> and .Auster.app.old.<pid>
# are deleted; a .Auster.app.new.<pid> that is not Auster's, and one that is a link, are left, the link's target too.
# Mutants: tests/mutants/T130a (replace an app that is not Auster's), T130b (follow the link), T130c (accept a
# group-writable folder, or a link), T130d (trust a linked Info.plist).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
cmd_install --applications-link   # the install, with ~/Applications a link; its output in $W/out
A="$H/Applications" APP="$H/Applications/Auster.app"
LEFT="Auster.app in the Applications folder of your home folder is not Auster's own app, so it was left as it is."
FOLDER="The Applications folder of your home folder is a link, or not yours alone to write, so the app Auster was not written in it."
one() { # TEXT FILE LABEL -> TEXT said exactly once in FILE
  same "$(grep -cF -- "$1" "$2")" 1 "$3"
}

# --- the install: ~/Applications a link
one "$FOLDER" "$W/out" "the install, ~/Applications a link: it says, once, that the folder is a link or not the account's alone"
[ -L "$A" ] && same "$(readlink "$A")" "$W/applications-elsewhere" "  ...the link is left as it was" || bad "  ...~/Applications is no longer the link"
same "$(ls -A "$W/applications-elsewhere" | tr '\n' ' ')" "sentinel " "  ...nothing written through it, its sentinel kept"
says "Auster is installed. A device pairs once, with \`auster pair\`, which starts now" "  ...and the install goes on to its end"
engine_up

# --- a second paste: a link at Auster.app
rm "$A"; mkdir -m 755 "$A"
mkdir -p "$W/app-elsewhere/Contents"; cp "$ROOT/common/app/Info.plist" "$W/app-elsewhere/Contents/Info.plist"
echo keep > "$W/app-elsewhere/sentinel"; ln -s "$W/app-elsewhere" "$APP"
t0=$(snapshot "$W/app-elsewhere")
repaste ''
same "$RC" 0 "a second paste, a link at Auster.app to a folder that looks like Auster's app: exit 0"
one "$LEFT" "$W/out" "  ...it says, once, that it is not Auster's app"
[ -L "$APP" ] && same "$(readlink "$APP")" "$W/app-elsewhere" "  ...the link is left as it was" || bad "  ...Auster.app is no longer the link"
same "$(snapshot "$W/app-elsewhere")" "$t0" "  ...nothing written in its target, its sentinel kept"
says "Auster v0.1.0 is on this Mac" "  ...and it goes on to its end"

# --- auster app: an Auster.app whose identifier is another's
rm "$APP"; mkdir -p "$APP/Contents"
sed 's/local\.auster\.app/com.example.other/' "$ROOT/common/app/Info.plist" > "$APP/Contents/Info.plist"; echo keep > "$APP/Contents/sentinel"
before=$(snapshot "$A")
auster app
same "$RC" 1 "auster app, another's Auster.app: exit 1"
one "$LEFT" "$W/out" "  ...it says, once, that it is not Auster's app"
same "$(snapshot "$A")" "$before" "  ...~/Applications as it was, the sentinel too"

# --- auster app: Contents/Info.plist a link to a genuine Auster plist elsewhere
rm -rf "$APP"; mkdir -p "$APP/Contents" "$W/genuine"; cp "$ROOT/common/app/Info.plist" "$W/genuine/Info.plist"
ln -s "$W/genuine/Info.plist" "$APP/Contents/Info.plist"
before=$(snapshot "$A")
auster app
same "$RC" 1 "auster app, Contents/Info.plist a link to Auster's own plist: exit 1"
one "$LEFT" "$W/out" "  ...it says, once, that it is not Auster's app"
same "$(snapshot "$A")" "$before" "  ...~/Applications as it was: the linked plist not trusted"
rm -rf "$APP"

# --- group-writable ~/Applications: a second paste with Auster's app in it, and `auster app` with none
auster app
same "$RC" 0 "auster app, ~/Applications as it should be: exit 0, the app written"
printf 'a changed icon' >> "$APP/Contents/Resources/Auster.icns"
chmod 775 "$A"
before=$(snapshot "$A")
repaste ''
same "$RC" 0 "a second paste, ~/Applications group-writable, holding an Auster app that differs: exit 0"
one "$FOLDER" "$W/out" "  ...it says, once, that the folder is a link or not the account's alone"
same "$(snapshot "$A")" "$before" "  ...the app left as it was, not replaced"
rm -rf "$APP"
auster app
same "$RC" 1 "auster app, ~/Applications group-writable and empty: exit 1"
one "$FOLDER" "$W/out" "  ...it says so, once"
same "$(ls -A "$A")" "" "  ...nothing written"
chmod 755 "$A"

# --- leftovers, at the start of `auster app`
auster app
same "$RC" 0 "auster app writes the app again: exit 0"
mkdir -p "$A/.Auster.app.new.11111/Contents" "$A/.Auster.app.new.22222/Contents" "$A/.Auster.app.old.44444/Contents" "$W/new-elsewhere/Contents"
cp "$ROOT/common/app/Info.plist" "$A/.Auster.app.new.11111/Contents/Info.plist"
cp "$ROOT/common/app/Info.plist" "$A/.Auster.app.old.44444/Contents/Info.plist"
sed 's/local\.auster\.app/com.example.other/' "$ROOT/common/app/Info.plist" > "$A/.Auster.app.new.22222/Contents/Info.plist"
cp "$ROOT/common/app/Info.plist" "$W/new-elsewhere/Contents/Info.plist"; echo keep > "$W/new-elsewhere/sentinel"
ln -s "$W/new-elsewhere" "$A/.Auster.app.new.33333"
auster app
same "$RC" 0 "auster app, with leftovers beside the app: exit 0"
same "$(ls -A "$A" | tr '\n' ' ')" ".Auster.app.new.22222 .Auster.app.new.33333 Auster.app " \
  "  ...Auster's .new and .old deleted; another's, and a link, left"
[ -L "$A/.Auster.app.new.33333" ] && same "$(cat "$W/new-elsewhere/sentinel")" keep "  ...the link's target and its sentinel kept" || bad "  ...the link is gone"
done_
