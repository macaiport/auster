# T261 (docs/plans/mac-download.md, sections 3, 9 and 13): download/, the downloaded app's sources, and what the tracked
# tree may never hold. download/Info.plist passes `plutil -lint`, names local.auster.app, a floor of install.sh's
# AUSTER_MACOS_FLOOR, and one version a.b.c in both CFBundleShortVersionString and CFBundleVersion (DL14), and is
# otherwise the script app's common/app/Info.plist. tools/build-download, with a Go stand-in through AUSTER_GO_HOME
# (never the development Mac's; it writes down how it was asked to build, and, as the real Go does without -trimpath,
# the path of the sources), makes in an empty folder exactly Auster.app's five files in their three folders: its
# Info.plist and open.sh download/'s, its icon and PkgInfo common/app/'s, byte for byte, the launcher built from
# download/launcher/ with the front door's flags and target, holding no /Users/ string and no path of the tree, mode
# 0755 and the rest 0644, none with a quarantine mark; and refuses a folder that holds anything, or no Go, writing
# nothing. `--src` hashes those six files alone: it does not change when download/pin.tsv is added or main_test.go
# changes, and does when any of the six does. The tracked tree (git's list; the copy's folders under --mutants) holds
# no signing identity (a Developer ID Application name, not a <placeholder>), no team in the form a certificate's name
# carries it (ten capitals and digits in parentheses), no argument to codesign's `-s` but "$AUSTER_SIGN_IDENTITY", `-` or
# a <placeholder>, none to `--keychain-profile` but "$AUSTER_NOTARY_PROFILE" or a <placeholder>, and no email address
# but Auster's own two and those of the reserved example domains. download/pin.tsv is one line of its form, and its
# version the Info.plist's; that its sources are the tree's own is the release gate's question (T39).
# Mutants: tests/mutants/T261a (another identifier), T261b (an identity written into tools/sign-download), T261c (a pin of
# eight fields), T261d (a team in a measurement record), T261e (-trimpath dropped), T261f (pin.tsv hashed by --src).
. "$TESTS/lib.sh"
W=$(mktemp -d "${TMPDIR%/}/t261.XXXXXX")
P="$ROOT/download/Info.plist"
key() { plutil -extract "$1" raw -o - "$P" 2>/dev/null; }

# --- Info.plist
plutil -lint "$P" > /dev/null 2>&1 && ok "download/Info.plist passes plutil -lint" || bad "download/Info.plist fails plutil -lint"
same "$(key CFBundleIdentifier)" local.auster.app "  ...its identifier is local.auster.app"
floor=$(sed -n 's/^AUSTER_MACOS_FLOOR=\([0-9]*\)$/\1/p' "$ROOT/install.sh")
same "$(key LSMinimumSystemVersion)" "$floor.0" "  ...its LSMinimumSystemVersion is install.sh's floor, $floor"
v=$(key CFBundleShortVersionString)
[[ $v =~ ^(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})$ ]] && ok "  ...its version, $v, is a.b.c" || bad "  ...its version is [$v]"
same "$(key CFBundleVersion)" "$v" "  ...and CFBundleVersion the same"
cp "$P" "$W/compare.plist"; plutil -remove CFBundleShortVersionString "$W/compare.plist"; plutil -remove CFBundleVersion "$W/compare.plist"
same "$(plutil -convert xml1 -o - "$W/compare.plist")" "$(plutil -convert xml1 -o - "$ROOT/common/app/Info.plist")" \
  "  ...and, but for those two, the script app's common/app/Info.plist"

# --- the pin
N="$ROOT/download/pin.tsv"
RE_PIN=$'^auster-download\t1\t([0-9]+\\.[0-9]+\\.[0-9]+)\tAuster\\.dmg\t[1-9][0-9]{0,11}\t[0-9a-f]{64}\t[0-9a-f]{64}\t[0-9a-f]{40}\t20[0-9]{2}-[01][0-9]-[0-3][0-9]$'
same "$(wc -l < "$N" 2>/dev/null | tr -d ' ')" 1 "download/pin.tsv is one line"
if [[ $(cat "$N" 2>/dev/null) =~ $RE_PIN ]]; then
  ok "  ...of its form"
  same "${BASH_REMATCH[1]}" "$v" "  ...and its version is the Info.plist's"
else bad "  ...not of its form"; fi

# --- tools/build-download, with a Go stand-in
export AUSTER_GO_HOME="$W/go"
mkdir -p "$W/go/go1.27.5/bin"
cat > "$W/go/go1.27.5/bin/go" <<'EOF'
#!/bin/bash
case "$1" in
  env) [ "$2" = GOVERSION ] && echo go1.27.5; exit 0 ;;
  build) ;;
  *) exit 2 ;;
esac
dir= out= trim=0 prev=
for a in "$@"; do
  case "$prev" in -C) dir=$a ;; -o) out=$a ;; esac
  [ "$a" = -trimpath ] && trim=1
  prev=$a
done
printf 'args %s\nenv CGO_ENABLED=%s GOOS=%s GOARCH=%s GOTOOLCHAIN=%s\n' "$*" "$CGO_ENABLED" "$GOOS" "$GOARCH" "$GOTOOLCHAIN" > "${0%/*}/../../asked"
{ echo 'launcher, a stand-in'; [ "$trim" = 1 ] || printf 'sources %s/main.go\n' "$dir"; } > "$out"
EOF
chmod 755 "$W/go/go1.27.5/bin/go"
B="$W/out"
"$ROOT/tools/build-download" "$B" > "$W/build.out" 2>&1
same "$?" 0 "tools/build-download OUT, OUT missing: exit 0"
same "$(cd "$B" && find . | LC_ALL=C sort | tr '\n' ' ')" \
  ". ./Auster.app ./Auster.app/Contents ./Auster.app/Contents/Info.plist ./Auster.app/Contents/MacOS ./Auster.app/Contents/MacOS/Auster ./Auster.app/Contents/PkgInfo ./Auster.app/Contents/Resources ./Auster.app/Contents/Resources/Auster.icns ./Auster.app/Contents/Resources/open.sh " \
  "  ...exactly Auster.app's five files in their three folders"
A="$B/Auster.app/Contents"
for p in download/Info.plist:Info.plist download/open.sh:Resources/open.sh common/app/Auster.icns:Resources/Auster.icns common/app/PkgInfo:PkgInfo; do
  cmp -s "$ROOT/${p%%:*}" "$A/${p#*:}" && ok "  ...Contents/${p#*:} is ${p%%:*}, byte for byte" || bad "  ...Contents/${p#*:} is not ${p%%:*}"
done
same "$(key CFBundleExecutable):$(key CFBundleIconFile)" "Auster:Auster" "  ...Info.plist names the program and the icon the bundle holds"
L="$A/MacOS/Auster"
case "$(sed -n 1p "$W/go/asked")" in "args build -C $(cd "$ROOT" && pwd -P)/download/launcher -trimpath -buildvcs=false -ldflags=-s -w -o "*" .") ok "  ...the launcher built from download/launcher/ with -trimpath -buildvcs=false -ldflags='-s -w'" ;;
  *) bad "  ...the launcher was built as [$(sed -n 1p "$W/go/asked")]" ;; esac
same "$(sed -n 2p "$W/go/asked")" "env CGO_ENABLED=0 GOOS=darwin GOARCH=arm64 GOTOOLCHAIN=local" "  ...for darwin and arm64, with no cgo and no other toolchain"
same "$(cat "$L")" "launcher, a stand-in" "  ...and it is what Go wrote"
grep -q '/Users/' "$L" && bad "  ...the launcher holds a /Users/ string" || ok "  ...the launcher holds no /Users/ string"
grep -qF "$ROOT" "$L" && bad "  ...the launcher holds the tree's path" || ok "  ...nor the tree's path"
same "$(stat -f %Lp "$L")" 755 "  ...the launcher mode 0755"
same "$(find "$A" -type f ! -path '*/MacOS/Auster' -exec stat -f %Lp {} + | sort -u | tr '\n' ' ')$(find "$B/Auster.app" -type d -exec stat -f %Lp {} + | sort -u | tr '\n' ' ')" \
  "644 755 " "  ...the other files 0644, the folders 0755"
same "$(find "$B" -exec xattr {} + 2>/dev/null | grep -c com.apple.quarantine)" 0 "  ...no quarantine mark"
before=$(find "$B" | LC_ALL=C sort)
"$ROOT/tools/build-download" "$B" > /dev/null 2>&1; rc=$?
same "$rc:$(find "$B" | LC_ALL=C sort)" "1:$before" "a folder that holds anything: exit 1, and it is untouched"
AUSTER_GO_HOME="$W/no-go" "$ROOT/tools/build-download" "$W/none" > /dev/null 2>&1; rc=$?
same "$rc:$(ls -A "$W/none" 2>/dev/null)" "1:" "no Go: exit 1, and nothing written"
same "$(ls -A "${TMPDIR%/}" | grep -c '^auster-build-download\.')" 0 "  ...and no temporary folder left"

# --- --src: the six files alone
SIX="download/Info.plist download/open.sh download/launcher/go.mod download/launcher/main.go common/app/Auster.icns common/app/PkgInfo"
for f in $SIX download/launcher/main_test.go; do mkdir -p "$W/tree/${f%/*}"; cp "$ROOT/$f" "$W/tree/$f"; done
s0=$("$ROOT/tools/build-download" --src "$W/tree")
[[ $s0 =~ ^[0-9a-f]{64}$ ]] && ok "--src prints a sha256" || bad "--src printed [$s0]"
same "$("$ROOT/tools/build-download" --src)" "$s0" "  ...the tree's own, with no folder named"
printf 'auster-download\t1\t0.2.0\tAuster.dmg\t1\t%s\n' "$s0" > "$W/tree/download/pin.tsv"
same "$("$ROOT/tools/build-download" --src "$W/tree")" "$s0" "  ...the same with download/pin.tsv added"
printf '// a change to the test alone\n' >> "$W/tree/download/launcher/main_test.go"
same "$("$ROOT/tools/build-download" --src "$W/tree")" "$s0" "  ...and with main_test.go changed"
for f in $SIX; do
  cp "$W/tree/$f" "$W/keep"; printf '\n' >> "$W/tree/$f"
  s=$("$ROOT/tools/build-download" --src "$W/tree")
  [ -n "$s" ] && [ "$s" != "$s0" ] && ok "  ...another with $f changed" || bad "  ...the same with $f changed"
  cp "$W/keep" "$W/tree/$f"
done
rm "$W/tree/download/open.sh"
"$ROOT/tools/build-download" --src "$W/tree" > /dev/null 2>&1 && bad "  ...a hash with download/open.sh missing" || ok "  ...and none with download/open.sh missing"

# --- the tracked tree: git's list of it (git is put back for this file alone, as T39 has it); under --mutants, the
# copy's folders, which hold no .git
if [ -e "$ROOT/.git" ]; then
  mkdir "$W/git-bin" && ln -s /usr/bin/git "$W/git-bin/git"
  PATH="$W/git-bin:$PATH" GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null git -C "$ROOT" ls-files -z > "$W/files"
else
  (cd "$ROOT" && find tools tests common door download assets docs site install.sh registry.tsv CHANGELOG.md README.md -type f -print0 2>/dev/null) > "$W/files"
fi
n=$(tr -cd '\0' < "$W/files" | wc -c | tr -d ' ')
[ "$n" -gt 100 ] && ok "the tracked tree: $n files" || bad "the tracked tree: only $n files"
scan() { (cd "$ROOT" && xargs -0 grep -nIoE -e "$1" < "$W/files" 2>/dev/null); }   # ERE -> file:line:match in its text files
same "$(scan 'Developer ID Application:[[:space:]]+[^<[:space:]].*')" "" "  ...no signing identity"
same "$(scan '\([A-Z0-9]{10}\)')" "" "  ...no team"
args() { # ERE OPTION -> each argument of OPTION on the lines that match ERE, file:line:argument
  (cd "$ROOT" && xargs -0 grep -nIE -e "$1" < "$W/files" 2>/dev/null) | awk -v o="$2" '{
    p = $0; sub(/^[^:]*:[0-9]+:/, "", p); w = substr($0, 1, length($0) - length(p))
    while (match(p, "(^|[ \t])" o "[ \t=]+[^ \t`]+")) {
      a = substr(p, RSTART, RLENGTH); sub("^[ \t]*" o "[ \t=]+", "", a); print w a; p = substr(p, RSTART + RLENGTH)
    }
  }'
}
# (the options are written as patterns, '-[s]', so that these lines are not among those they find)
same "$(args codesign '-[s]' | grep -vE ':("\$AUSTER_SIGN_IDENTITY"|-|<[^>]*>)$')" "" \
  "  ...no identity given to codesign but \"\$AUSTER_SIGN_IDENTITY\", - or a placeholder"
same "$(args keychain-profile '--keychain-profil[e]' | grep -vE ':("\$AUSTER_NOTARY_PROFILE"|<[^>]*>)$')" "" \
  "  ...no keychain profile named but \"\$AUSTER_NOTARY_PROFILE\" or a placeholder"
same "$(scan '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' | grep -vE ':((reports|support)@auster\.build|[^@:]+@example\.(com|org|net|invalid|test))$')" "" \
  "  ...and no email address but reports@ and support@auster.build and the example domains'"
done_
