# T129 (docs/plans/app.md, sections 3 and 5): a first install writes ~/Applications/Auster.app. First an install whose
# server check fails (the stub front door set to answer a request with no credential, door_set open, as T107 stages an
# open server): exit 4, and no app, no .Auster.app.new.*, no ~/Applications. Then, after `auster remove`, an install
# that passes, on a Mac with no ~/Applications: the folder made, mode 0700; the app's four files byte for byte the
# tree's common/app/, in their places (Contents/Info.plist, Contents/PkgInfo, Contents/MacOS/Auster,
# Contents/Resources/Auster.icns); its Info.plist passing `plutil -lint`, naming the program and the icon the bundle
# holds, the identifier local.auster.app, an application, and LSUIElement; the program mode 0755 by stat; no file or
# folder of it carrying com.apple.quarantine; the data root's app/ holding the same four files, for `auster app`;
# written only after the server check passed through the front door, its sentence before the install's last line (the
# one that hands over to `auster pair`), and the question's App line before the yes. And the tree itself:
# common/app/Auster.icns equals the icon AP3 names, since 2026-12-14 docs/brand/app-icon-glass/Auster.icns; LSMinimumSystemVersion
# equals install.sh's AUSTER_MACOS_FLOOR by its major version; the app's files hold no address, `.local` name or
# 32-hex string.
# Mutants: tests/mutants/T129a (write it before the check), T129b (the program not executable), T129c (CFBundleIconFile
# naming another file), T129d (a floor that differs).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
A="$H/Applications" APP="$H/Applications/Auster.app" SRC="$ROOT/common/app"

# --- the tree's own files
cmp -s "$SRC/Auster.icns" "$ROOT/docs/brand/app-icon-glass/Auster.icns" && ok "common/app/Auster.icns is AP3's icon, app-icon-glass/Auster.icns" ||
  bad "common/app/Auster.icns differs from docs/brand/app-icon-glass/Auster.icns"
floor=$(sed -n 's/^AUSTER_MACOS_FLOOR=\([0-9]*\)$/\1/p' "$ROOT/install.sh")
min=$(plutil -extract LSMinimumSystemVersion raw -o - "$SRC/Info.plist" 2>/dev/null)
same "${min%%.*}" "$floor" "LSMinimumSystemVersion ($min) is install.sh's floor by its major version"
same "$(LC_ALL=C grep -a -l -E '([0-9]{1,3}\.){3}[0-9]{1,3}|\.local([^A-Za-z0-9]|$)|[0-9a-fA-F]{32}' "$SRC"/* 2>/dev/null)" "" \
  "the app's files hold no address, no .local name and no 32-hex string"

# --- an install whose server check fails: no app
door_set open
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 4 "an install whose server check finds the server open: exit 4"
[ -e "$A" ] || [ -L "$A" ] && bad "  ...~/Applications was made: $(ls -A "$A")" || ok "  ...no ~/Applications, so no app and no .Auster.app.new.*"
grep -q "An app named Auster is in the Applications folder" "$W/out" && bad "  ...it speaks of an app" || ok "  ...and no word of an app"
door_set ok
printf 'yes\nyes\n' > "$W/answers"
HOME="$H" AU_TTY="$W/answers" /bin/bash "$DATA/bin/auster" remove > "$W/remove.out" 2>&1
[ -e "$DATA" ] && bad "auster remove left the data root: $(tail -n 3 "$W/remove.out")" || ok "then auster remove, yes twice: the data root is gone"

# --- an install that passes
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "an install that passes: exit 0"
[ -d "$A" ] && [ ! -L "$A" ] && same "$(stat -f %Lp "$A")" 700 "  ...~/Applications made, mode 0700" || bad "  ...no ~/Applications"
for p in Info.plist:Contents/Info.plist PkgInfo:Contents/PkgInfo Auster:Contents/MacOS/Auster Auster.icns:Contents/Resources/Auster.icns; do
  f=${p#*:}
  [ -f "$APP/$f" ] && [ ! -L "$APP/$f" ] && cmp -s "$SRC/${p%%:*}" "$APP/$f" && ok "  ...$f is the tree's common/app/${p%%:*}, byte for byte" ||
    bad "  ...$f is not the tree's ${p%%:*}"
  cmp -s "$SRC/${p%%:*}" "$DATA/app/${p%%:*}" && ok "  ...and the data root's app/${p%%:*} is too" || bad "  ...the data root's app/${p%%:*} is not the tree's"
done
same "$(ls -A "$APP" | tr '\n' ' ')$(ls -A "$APP/Contents" | tr '\n' ' ')" "Contents Info.plist MacOS PkgInfo Resources " "  ...and nothing else in it"
plutil -lint "$APP/Contents/Info.plist" > /dev/null 2>&1 && ok "  ...its Info.plist passes plutil -lint" || bad "  ...its Info.plist fails plutil -lint"
key() { plutil -extract "$1" raw -o - "$APP/Contents/Info.plist" 2>/dev/null; }
same "$(key CFBundleIdentifier)" local.auster.app "  ...its identifier is local.auster.app"
same "$(key CFBundlePackageType)" APPL "  ...an application"
same "$(key LSUIElement)" true "  ...with LSUIElement"
[ -f "$APP/Contents/MacOS/$(key CFBundleExecutable)" ] && ok "  ...CFBundleExecutable names its program, $(key CFBundleExecutable)" || bad "  ...CFBundleExecutable names no file: $(key CFBundleExecutable)"
icon=$(key CFBundleIconFile); icon=${icon%.icns}
[ -n "$icon" ] && [ -f "$APP/Contents/Resources/$icon.icns" ] && ok "  ...CFBundleIconFile names its icon, $icon.icns" || bad "  ...CFBundleIconFile names no icon it holds: [$icon]"
same "$(head -c 8 "$APP/Contents/PkgInfo")" 'APPL????' "  ...PkgInfo says APPL????"
same "$(stat -f %Lp "$APP/Contents/MacOS/Auster")" 755 "  ...its program is mode 0755"
same "$(find "$APP" -exec xattr {} + 2>/dev/null | grep -c 'com.apple.quarantine')" 0 "  ...no file or folder of it carries com.apple.quarantine"
same "$(ls -A "$A" | tr '\n' ' ')" "Auster.app " "  ...nothing else in ~/Applications: no .Auster.app.new.*"
c=$(grep -n 'The server answered through its front door' "$W/out" | head -n 1 | cut -d: -f1)
a=$(grep -n 'An app named Auster is in the Applications folder of your home folder: double-clicked, it opens the chat page on this Mac.' "$W/out" | head -n 1 | cut -d: -f1)
e=$(grep -n 'Auster is installed. A device pairs once' "$W/out" | head -n 1 | cut -d: -f1)
[ -n "$c" ] && [ -n "$a" ] && [ -n "$e" ] && [ "$c" -lt "$a" ] && [ "$a" -lt "$e" ] &&
  ok "  ...written after the server check passed, and said before the install's last line" || bad "  ...the check at line $c, the app's sentence at $a, the last line at $e"
says "  App         The install adds an app named Auster in the Applications folder of your home folder, which" "  ...the question names the app"
q=$(grep -n '  App         ' "$W/out" | head -n 1 | cut -d: -f1); y=$(grep -n 'Install for 4 people' "$W/out" | head -n 1 | cut -d: -f1)
[ -n "$q" ] && [ -n "$y" ] && [ "$q" -lt "$y" ] && ok "  ...before the yes" || bad "  ...the App line at line $q, the yes at $y"
done_
