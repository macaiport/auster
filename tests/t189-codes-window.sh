# T189: the window `auster pair` shows its codes in at the Mac (docs/plans/front-door.md, section 7, "How both codes are
# shown"; section 15, "The codes' window"), against the committed front door and the stub engine that listens; the window's
# program is the stub osascript (STUB_WINDOW), which keeps what it is sent, and no window opens.
# - One program is sent the trust code's words and link, the pairing code's once the device is trusted, and a fresh code when
#   one expires. Terminal's words say where the code is, and the terminal's own screen gets nothing.
# - The pairing code is in no argument and no source (STUB_LOG), no output, and no file under the home folder; no pipe is left.
# - The program has ended once the device paired, after a give-up, and after INT, HUP and TERM.
# - Closed by hand: exit 1 with its words, the session and the code deleted. A code sent to a program that has just ended:
#   refused, with no link in any output, and bash lives.
# - Over SSH, where the program ends at once, and where it never answers (it is then ended), the codes are text.
# - AU_WIN_JS's own picture of each link, drawn off screen at eight and at four points a module, reads back; a link that is
#   not Auster's gives none; a module is eight points on a tall screen, fewer on a short one, never under four.
# What it cannot do, open the real window, scripts/phase-4/codes.sh does by hand.
# Mutants: T189a (the link in the program's source), T189b (the program left running), T189c (the window over SSH), T189d (a
# closed window not noticed), T189e (no text when there is no window), T189f (a program for each code), T189g (every other
# row of the picture left out), T189h (the pipe open for writing alone).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
trap 'kill $(jobs -p) $(cat "$DW"/win.*.pids) 2> /dev/null; door_cleanup' EXIT   # neither a pairing nor a stub window outlives the test
door_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
: > "$DW/answers"
FP=$($O x509 -in "$DOOR/tls/server.crt" -noout -pubkey | $O pkey -pubin -outform DER | $O dgst -sha256 -binary | base64 | tr '+/' '-_' | tr -d '=')
pair_bg() { # NAME -> `auster pair` in the background, SIGINT not ignored (as T178); its screen $DW/screen.NAME, its output
  # $DW/out.NAME, its window's record $DW/win.NAME (NOWIN=1: none can be had), P its process
  : > "$DW/screen.$1"; : > "$DW/win.$1"; : > "$DW/win.$1.pids"
  STUB_WINDOW=$([ "${NOWIN:-0}" = 1 ] || echo "$DW/win.$1") HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen.$1" \
    /usr/bin/perl -e '$SIG{INT} = "DEFAULT"; exec @ARGV' /bin/bash "$ROOT/common/auster" pair > "$DW/out.$1" 2>&1 &
  P=$!
}
wait_in() { # FILE PATTERN [NOT] -> the last match of PATTERN in FILE, once there is one other than NOT, within 15 s
  local i m
  for i in $(seq 150); do m=$(grep -aEo -- "$2" "$1" | tail -n 1); [ -n "$m" ] && [ "$m" != "${3:-}" ] && { echo "$m"; return 0; }; sleep 0.1; done
  return 1
}
session_in() { local l; l=$(wait_in "$1" 'start#[A-Za-z0-9_-]{11}') && echo "${l#start#}"; }
code_in() { local l; l=$(wait_in "$1" 'pair#[0-9a-f]{32}' ${2:+"pair#$2"}) && echo "${l#pair#}"; }
ended() { local i; for i in $(seq 100); do kill -0 "$1" 2> /dev/null || { wait "$1"; return $?; }; sleep 0.1; done; return 99; }
win_gone() { # NAME WHEN -> the stub window of NAME had one program, and it has ended
  local p; p=$(cat "$DW/win.$1.pids")
  same "$(printf '%s\n' "$p" | grep -c .)" 1 "$2: one program was started"
  kill -0 $p 2> /dev/null && bad "$2: the window is still open" || ok "$2: and it has ended"
}

# At the Mac, from the trust code to a paired device, with a code that expires on the way
AU_PAIR_CODE_SECS=3 pair_bg one
S=$(session_in "$DW/win.one") || bad "the window was sent no trust code: $(cat "$DW/out.one")"
grep -qxF "http://127.0.0.1:$LP/start#$S.$FP" "$DW/win.one" && ok "the window is sent the trust code's link" || bad "it was sent: $(cat "$DW/win.one")"
grep -q "^Pairing a device for Household\. " "$DW/win.one" && grep -q "^On the device, point the Auster app at this code and hold it there\. No app? " "$DW/win.one" && ok "with its words" ||
  bad "its words: $(cat "$DW/win.one")"
wait_in "$DW/out.one" "window of its own" > /dev/null
same "$(cat "$DW/out.one")" "The code is in a window of its own on this Mac's screen. Keep both windows open until the device has paired." \
  "Terminal says where the code is, and to keep both windows open"
same "$(dc_trust "$S")" 200 "the device's probe of /trusted"
C1=$(code_in "$DW/win.one") && ok "trusted, the window is sent the pairing code" || bad "no pairing code was sent"
grep -qxF "https://$DNAME:$HP/pair#$C1.$FP" "$DW/win.one" && ok "its link" || bad "its link: $(grep 'pair#' "$DW/win.one")"
grep -q "^The device trusts this Mac\. Now point the same device at this code\." "$DW/win.one" && ok "with its words" || bad "its words: $(cat "$DW/win.one")"
C2=$(code_in "$DW/win.one" "$C1") && ok "and a fresh one when it expires" || bad "the expired code was not replaced"
[ -n "$(cat "$DW/win.one.pids")" ] && kill -0 $(tail -n 1 "$DW/win.one.pids") 2> /dev/null && ok "the window stays open while it waits" || bad "the window ended early"
same "$(find "$TMPDIR" "$DH" -type p 2> /dev/null)" "" "no pipe is left under a name"
same "$(dc_pair "$C2" "$DW/jar1")" 200 "the device pairs with it"
ended "$P"; same "$?" 0 "and auster pair ends by itself"
win_gone one "paired"
grep -q "^Paired with this Mac, for Household: " "$DW/out.one" && ok "naming the device" || bad "it said: $(cat "$DW/out.one")"
same "$(wc -c < "$DW/screen.one" | tr -d ' ')" 0 "nothing was drawn on the terminal's screen"
grep -q '^osascript.*NSWindow' "$STUB_LOG" && ok "the window's program ran" || bad "no window's program in STUB_LOG"
for c in "$C1" "$C2"; do
  same "$(grep -F -- "$c" "$STUB_LOG" | cut -c1-200)" "" "the code is in no argument and no source"
  same "$(grep -lF -- "$c" "$DW/out.one")$(grep -rlF -- "$c" "$DH" "$TMPDIR"/auster-* 2> /dev/null)" "" "nor in what was printed, nor in a file of Auster's"
done
grep -qF -- "$S.$FP" "$STUB_LOG" && bad "the trust link is in an argument or a source" || ok "nor is the trust link in one"

# Given up, and interrupted
AU_PAIR_SECS=2 pair_bg limit
ended "$P"; same "$?" 1 "no device within the limit: exit 1"
win_gone limit "given up"
for sig in INT HUP TERM; do
  pair_bg "$sig"
  session_in "$DW/win.$sig" > /dev/null || bad "the run to be ended by $sig showed no code"
  wait_in "$DW/out.$sig" "window of its own" > /dev/null
  kill -"$sig" "$P"
  ended "$P" > /dev/null
  win_gone "$sig" "$sig"
done
same "$(ls -d "$TMPDIR"/auster-codes.* 2> /dev/null)" "" "no temporary folder is left"

# Closed by hand
pair_bg closed
S=$(session_in "$DW/win.closed"); dc_trust "$S" > /dev/null
K=$(code_in "$DW/win.closed") || bad "the run whose window is closed was sent no pairing code"
: > "$DW/win.closed.close"
ended "$P"; same "$?" 1 "the window closed by hand: exit 1"
same "$(tail -n 1 "$DW/out.closed")" "The window with the code was closed, so its codes no longer work. \`auster pair\` starts again." "saying so"
[ ! -e "$DOOR/sessions/$S" ] && [ ! -e "$DOOR/codes/$(hash_of "$K")" ] && ok "its session and its code are deleted" || bad "its session or its code is left"
same "$(dc_pair "$K" "$DW/jarc")" 403 "and the code is unknown"

# A code sent to a program that has just ended: kill -0 is told once that it is alive
: > "$DW/win.late"; : > "$DW/win.late.pids"
cat > "$DW/late.sh" <<'L'
set -u
. "$ROOT/common/auster"
trap 'au_qr_leave; au_tmp_clean' EXIT
au_win_open
au_win_send "http://127.0.0.1:1/start#AAAAAAAAAAA.first" "words" || echo "the first was not shown"
builtin kill -9 "$AU_WIN_PID"; wait "$AU_WIN_PID" 2> /dev/null
told=0
kill() { if [ "$1" = -0 ] && [ "$told" = 0 ]; then told=1; return 0; fi; builtin kill "$@"; }
au_win_send "https://x.local:1/pair#SECRET.late" "words"
echo "rc=$?"
echo "still here"
L
STUB_WINDOW="$DW/win.late" HOME="$DH" /bin/bash "$DW/late.sh" > "$DW/out.late" 2>&1
same "$(tr '\n' ' ' < "$DW/out.late")" "rc=1 still here " "a code sent to a window that has just gone is refused, and is in no output"

# Text: over SSH, with no window to be had, and with one that never answers
n=$(wc -l < "$STUB_LOG")
for v in SSH_CONNECTION SSH_TTY; do
  export "$v=10.0.0.9 50111 10.0.0.5 22"
  pair_bg "$v"
  unset "$v"
  wait_in "$DW/screen.$v" 'start#[A-Za-z0-9_-]{11}' > /dev/null && ok "over SSH ($v), the code is text on that terminal" || bad "over SSH ($v), no text: $(cat "$DW/out.$v")"
  same "$(cat "$DW/out.$v")" "Keep this window open until the device has paired." "  ...and its words are of this window"
  kill -HUP "$P"; ended "$P" > /dev/null
done
same "$(tail -n +$((n + 1)) "$STUB_LOG" | grep -c '^osascript.*NSWindow' | tr -d ' ')" 0 "and no window's program ran"
NOWIN=1 pair_bg none
wait_in "$DW/screen.none" 'start#[A-Za-z0-9_-]{11}' > /dev/null && ok "where no window can be had, the code is text" || bad "no window, and no text: $(cat "$DW/out.none")"
same "$(cat "$DW/out.none")" "Keep this window open until the device has paired." "  ...and its words are of this window"
kill -HUP "$P"; ended "$P" > /dev/null
STUB_WINDOW_SILENT=1 pair_bg silent
wait_in "$DW/screen.silent" 'start#[A-Za-z0-9_-]{11}' > /dev/null && ok "where the window never answers, the code is text" || bad "a silent window, and no text: $(cat "$DW/out.silent")"
win_gone silent "never answering"
kill -HUP "$P"; ended "$P" > /dev/null

# The picture itself, off screen: AU_WIN_JS with a run of the test's own, from a file, which the stub osascript passes on
( . "$ROOT/common/auster"; printf '%s\n' "$AU_WIN_JS" ) > "$DW/picture.js"
cat >> "$DW/picture.js" <<'J'
function run(a) {
  if (a[0] === "points") return [2000, 700, 300].map(function (h) { return points(53, 300, h); }).join(" ");
  var m = modules(a[0]);
  if (!m) return "none";
  var o = $.NSDictionary.dictionaryWithObjectForKey($.CIDetectorAccuracyHigh, $.CIDetectorAccuracy);
  var f = $.CIDetector.detectorOfTypeContextOptions($.CIDetectorTypeQRCode, $.CIContext.context, o)
    .featuresInImage($.CIImage.imageWithData(picture(m, Number(a[1])).TIFFRepresentation));
  return Number(f.count) === 1 ? ObjC.unwrap(f.objectAtIndex(0).messageString) : "unreadable";
}
J
for l in "http://127.0.0.1:$LP/start#AAAAAAAAAAA.$FP" "https://$DNAME:$HP/pair#0123456789abcdef0123456789abcdef.$FP"; do
  for p in 8 4; do same "$(osascript -l JavaScript "$DW/picture.js" "$l" "$p")" "$l" "the picture at $p points a module holds the link"; done
done
same "$(osascript -l JavaScript "$DW/picture.js" "https://example.com/" 8)" none "a link that is not Auster's gives no picture"
same "$(osascript -l JavaScript "$DW/picture.js" points)" "8 7 4" "a module is 8 points on a tall screen, 7 on a short one, and never under 4"
done_
