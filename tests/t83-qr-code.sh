# T83: the codes as text (B7, as the front door has it: docs/plans/front-door.md, section 7, and common/auster's
# AU_QR_JS), the trust code and the pairing code, links, where v0.1 drew a device's key: what `auster pair` draws over
# SSH, and here, where the stub osascript has no window for it (T189 has the window, T190 the size of the terminal's).
# After an install, whose last step runs `auster pair`, and an `auster pair Household ipad` at the Mac (the stub front
# door: the test makes the marks the program makes beside its session, trusted and then paired):
# - The codes go to the terminal (AU_SCREEN) only, on its alternate screen, never to standard output: the install's
#   standard output and `auster pair`'s hold no code.
# - The trust code reads back (tests/qr-read.js, at a line spacing of 1 and of 1.3) as http://<address>:<old
#   port>/start#<session>.<fingerprint>, the session the one `auster pair` made and the fingerprint the front door's
#   public key's; once the session is marked trusted, the pairing code reads back as https://<name>.local:<https
#   port>/pair#<code>.<fingerprint>. Each link is also on the screen as text, on a line of its own below its code;
#   beside the pairing code, the words to scan it with the device whose page asked for it and to tap Go Back at a
#   warning, and the authority's sha256 in groups of four, as the device's Settings show it for the profile (FD14).
# - The drawing program gets the link on its input: the pairing code is in none of its arguments and not in its source
#   (STUB_LOG), not in what any command printed, not in logs/, and in no file under the home folder, where door/codes
#   holds only its sha256.
# - Nothing is erased while `auster pair` waits for the device; once the device has paired, the screen is erased, the
#   alternate screen left and the scrollback erased, and so they are when the install's pairing gives up and when
#   `auster pair` is ended by a closed window (HUP).
# - `auster key show ipad`, gone with keys/, is refused as a command Auster no longer has (exit 2, the usage): nothing
#   is drawn and the drawing program does not run.
# What it covered elsewhere now: the trust code holding no pairing code, codes drawn only once the session is trusted,
# a code replaced when it expires, and the session's and the code's records (T178).
# Mutants: tests/mutants/T83a (the link in the drawing program's source, as well as on its input), T83b (the screen
# erased and left as soon as a code is drawn), T83c (no link as text: the screen holds the code only), T83d (the codes
# drawn on standard output as well as on the terminal), T83e (the half blocks as before, unreadable at a line spacing
# above 1).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
trap 'kill $(jobs -p) 2> /dev/null; engine_job_end; install_cleanup' EXIT   # no `auster pair` outlives the test
cp "$W/out" "$W/install-out"; cp "$W/screen" "$W/install-screen"
ESC=$'\033' COLOURS=$'\033[38;5;231;48;5;231m' LEAVE=$'\033[H\033[2J\033[?1049l\033[3J'
O=/usr/bin/openssl SS="$DATA/door/sessions"
FP=$($O x509 -in "$DATA/door/tls/server.crt" -noout -pubkey | $O pkey -pubin -outform DER | $O dgst -sha256 -binary | base64 |
  tr '+/' '-_' | tr -d '=')
RFP=$($O x509 -in "$DATA/door/tls/root.crt" -outform DER | shasum -a 256 | cut -c1-64 | tr 'a-f' 'A-F' | sed 's/..../& /g; s/ $//')
: > "$W/answers"
pair_bg() { # SCREEN OUT -> `auster pair Household ipad` in the background, as at the Mac, drawing on SCREEN; PID
  : > "$1"
  HOME="$H" AU_PAIR_SECS=60 AU_TTY="$W/answers" AU_SCREEN="$1" /bin/bash "$DATA/bin/auster" pair Household ipad > "$2" 2>&1 &
  PID=$!
}
session() { local i s; for i in $(seq 100); do s=$(ls "$SS" | grep -E '^[A-Za-z0-9_-]{11}$' | head -n 1); [ -n "$s" ] && { echo "$s"; return 0; }; sleep 0.1; done; return 1; }
on_screen() { local i; for i in $(seq 100); do grep -aqF -- "$2" "$1" && return 0; sleep 0.1; done; return 1; }
ended() { local i; for i in $(seq 100); do kill -0 "$1" 2> /dev/null || { wait "$1"; return $?; }; sleep 0.1; done; return 99; }
mark() { # SESSION KIND KEY VALUE -> the mark the front door makes beside a session (door/routes.go), by rename
  printf 'auster-record 1\n%s\t%s\n' "$3" "$4" > "$SS/.$1.$2.t" && mv "$SS/.$1.$2.t" "$SS/$1.$2"
}

# The install's last step: `auster pair`, which drew the trust code and gave up after a second (AU_PAIR_SECS)
grep -qF "$COLOURS" "$W/install-out" && bad "the install printed a code on its standard output" || ok "the install's standard output holds no code"
link=$(qr_texts "$W/install-screen")
[[ $link =~ ^http://10\.0\.0\.5:8484/start#[A-Za-z0-9_-]{11}\.$FP$ ]] &&
  ok "the install drew the trust code, reading back as http://<address>:<old port>/start#<session>.<fingerprint>" || bad "the install drew [$link]"
grep -qF "$ESC[?1049h" "$W/install-screen" && ok "on the alternate screen" || bad "install screen: $(head -c 200 "$W/install-screen" | cat -v)"
[ "$(tail -c ${#LEAVE} "$W/install-screen")" = "$LEAVE" ] && ok "erased and left, the scrollback erased, when it gave up" ||
  bad "the end of the install's screen: $(tail -c 64 "$W/install-screen" | cat -v)"

# `auster pair Household ipad`: the trust code
pair_bg "$W/scr" "$W/pair-out"
S=$(session) || bad "auster pair made no session: $(cat "$W/pair-out")"
TL="http://10.0.0.5:8484/start#$S.$FP"
on_screen "$W/scr" "$TL" || bad "no trust code on the screen: $(cat -v "$W/scr" | head -5)"
grep -qF "$ESC[?1049h" "$W/scr" && ok "auster pair: the code is on the alternate screen" || bad "auster pair: no alternate screen"
same "$(qr_texts "$W/scr")" "$TL" "the trust code reads back as the link, with this run's session and the front door's fingerprint"
grep -qxF "$TL" "$W/scr" && ok "the link is on the screen as text, on a line of its own" || bad "no line holding the trust link alone"
ql=$(grep -anF "$COLOURS" "$W/scr" | tail -n 1 | cut -d: -f1) ll=$(grep -anxF "$TL" "$W/scr" | head -n 1 | cut -d: -f1)
[ -n "$ql" ] && [ -n "$ll" ] && [ "$ql" -lt "$ll" ] && ok "  ...below its code" || bad "  ...not below its code (code to line $ql, link at $ll)"
grep -qF "On the device, point the Auster app at this code and hold it there. No app? Point the Camera at it, and tap the link it shows." "$W/scr" && ok "with the words to scan it" ||
  bad "the trust code's words: $(grep -av "$COLOURS" "$W/scr" | head -4 | cat -v)"

# Marked trusted: the pairing code
mark "$S" trusted time "$(date +%s)"
on_screen "$W/scr" 'pair#' || bad "no pairing code was drawn once the session was marked trusted"
C=$(grep -aEo 'pair#[0-9a-f]{32}' "$W/scr" | tail -n 1 | cut -c6-) PL=
[ -n "$C" ] && PL="https://test-mac.local:8485/pair#$C.$FP"
same "$(qr_texts "$W/scr" | tail -n 1)" "$PL" "the pairing code reads back as https://<name>.local:<https port>/pair#<code>.<fingerprint>"
grep -qxF "$PL" "$W/scr" && ok "its link is on the screen as text, on a line of its own" || bad "no line holding the pairing link alone"
grep -qF "Now point the same device at this code." "$W/scr" &&
  grep -qF "If it shows a warning about the connection, tap Go Back." "$W/scr" &&
  ok "the words say to scan it with the device whose page asked, and to tap Go Back at a warning" || bad "the pairing code's words: $(grep -av "$COLOURS" "$W/scr" | tail -n 8 | cat -v)"
grep -qF "Settings shows this Mac's certificate's SHA-256 as $RFP." "$W/scr" &&
  ok "and the authority's sha256 in groups of four, as the device's Settings show it" || bad "no sha256 of the authority, $RFP"
sleep 0.5
kill -0 "$PID" 2> /dev/null && ok "auster pair waits for the device" || bad "auster pair did not wait: $(cat "$W/pair-out")"
grep -qF "$ESC[3J" "$W/scr" && bad "the scrollback was erased before the device paired" || ok "nothing is erased while it waits"
grep -qF "$ESC[?1049l" "$W/scr" && bad "it left the alternate screen before the device paired" || ok "it stays on the alternate screen while it waits"
[ -f "$DATA/door/codes/$(printf '%s' "$C" | shasum -a 256 | cut -c1-64)" ] && ok "the code is kept as its sha256" || bad "no door/codes/<its sha256>"
grep '^osascript' "$STUB_LOG" | grep -q 'CIQRCodeGenerator' && ok "the drawing program ran" || bad "no drawing program in STUB_LOG"
same "$(grep -F -- "$C" "$STUB_LOG" | cut -c1-200)" "" "the code is in no stub's arguments: not the drawing program's, nor its source"
same "$(grep -lF -- "$C" "$W/pair-out" "$W/install-out" "$DATA"/logs/* 2> /dev/null)" "" "nor in what was printed, nor in logs/"
same "$(grep -rlF -- "$C" "$H" 2> /dev/null)" "" "nor in any file under the home folder"

# Paired: the screen erased
DEV=dqrcodetest23
printf 'auster-record 1\nlabel\tipad\n' > "$DATA/door/names/$DEV"
mark "$S" paired device "$DEV"
ended "$PID"; same "$?" 0 "auster pair: exit 0 once the device paired"
[ "$(tail -c ${#LEAVE} "$W/scr")" = "$LEAVE" ] && ok "then the screen erased, the alternate screen left and the scrollback erased" ||
  bad "the end of the screen: $(tail -c 64 "$W/scr" | cat -v)"
grep -qxF "Paired with this Mac, for Household: ipad." "$W/pair-out" && ok "naming the device" || bad "it said: $(cat "$W/pair-out")"
grep -qF "$COLOURS" "$W/pair-out" && bad "auster pair printed a code on its standard output" || ok "its standard output holds no code"
grep -qF -e "$TL" -e "$PL" "$W/pair-out" && bad "auster pair printed a link" || ok "and no link"

# A closed window
pair_bg "$W/scr2" "$W/pair-out2"
S2=$(session) || bad "the second run made no session"
on_screen "$W/scr2" "start#$S2." || bad "the second run drew no trust code"
kill -HUP "$PID"
ended "$PID" > /dev/null
[ "$(tail -c ${#LEAVE} "$W/scr2")" = "$LEAVE" ] && ok "ended by a closed window (HUP), it erases the screen and leaves it" ||
  bad "after HUP, the end of the screen: $(tail -c 64 "$W/scr2" | cat -v)"

# `auster key show`, gone
n=$(wc -l < "$STUB_LOG"); : > "$W/screen"
auster key show ipad
same "$RC" 2 "auster key show ipad: exit 2, a command Auster no longer has"
grep -q '^usage: auster ' "$W/out" && ! grep -qF 'key ' "$W/out" && ok "  ...the usage said, naming no key command" ||
  bad "  ...said: $(head -n 3 "$W/out")"
same "$(wc -c < "$W/screen" | tr -d ' ')" 0 "  ...nothing drawn"
same "$(tail -n +$((n + 1)) "$STUB_LOG" | grep -c '^osascript' | tr -d ' ')" 0 "  ...and the drawing program not run"
done_
