# T190: the codes as text need a window that holds them (docs/plans/front-door.md, section 7, "How both codes are shown";
# section 15, "The codes as text"): `auster pair` over SSH, its terminal's size given by the stub stty (STUB_STTY), which the
# test changes while it runs, as a person drags the window.
# - At Terminal's own 80 columns by 24 lines no code is drawn: the words say the size the window has, one that is enough, and
#   that the code appears by itself; over SSH, that the Mac itself shows it in a window.
# - Made exactly that size, the code appears and reads back (tests/qr-read.js); with one line fewer, it does not.
# - A window narrower than the code is named the code's own width: at that width it appears, one column under it does not.
# - Made small again, the words come back. The pairing code is held to the same.
# - At the Mac, where no window could be had, the words do not point to one.
# A size that cannot be read draws the code: every other test of the codes (T83, T178).
# Mutants: T190a (the width not compared), T190b (the height not compared), T190c (the size read once), T190d (the window at
# the Mac named there too).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand" STUB_STTY="$DW/size"
trap 'kill $(jobs -p) 2> /dev/null; door_cleanup' EXIT
door_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
: > "$DW/answers"
pair_bg() { # NAME -> `auster pair` in the background, its screen SCR, its output $DW/out.NAME, P its process
  SCR="$DW/screen.$1"
  : > "$SCR"
  HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$SCR" /bin/bash "$ROOT/common/auster" pair > "$DW/out.$1" 2>&1 &
  P=$!
}
now() { /usr/bin/perl -0777 -ne 's/.*\x1b\[H\x1b\[2J//s; print' "$SCR" > "$DW/now"; }   # $DW/now: what the screen shows
resize() { # LINES COLUMNS -> the window at that size, and $DW/now once `auster pair` has looked at it again
  printf '%s %s\n' "$1" "$2" > "$STUB_STTY.t" && mv "$STUB_STTY.t" "$STUB_STTY"
  sleep 1.5
  now
}
shown() { if grep -q $'\033\\[38;5;' "$DW/now"; then echo code; elif grep -q '^This window is too small for the code\.' "$DW/now"; then echo words; else echo neither; fi; }
enough() { sed -n 's/^This window is too small for the code\. It has [0-9]* columns and [0-9]* lines; \([0-9]*\) columns and \([0-9]*\) lines are enough\.$/\1 \2/p' "$DW/now"; }
holds() { osascript -l JavaScript "$TESTS/qr-read.js" "$DW/now"; }
ended() { local i; for i in $(seq 100); do kill -0 "$1" 2> /dev/null || { wait "$1"; return $?; }; sleep 0.1; done; return 99; }

printf '24 80\n' > "$STUB_STTY"
export SSH_CONNECTION='10.0.0.9 50111 10.0.0.5 22'
pair_bg ssh
for i in $(seq 100); do [ -s "$SCR" ] && break; sleep 0.1; done
now
same "$(shown)" words "at 80 columns and 24 lines, no code is drawn"
grep -q '^This window is too small for the code\. It has 80 columns and 24 lines; 80 columns and [0-9]* lines are enough\.$' "$DW/now" &&
  ok "the words name the window's size and one that is enough" || bad "the words: $(cat -v "$DW/now")"
grep -qxF "Make the window larger, or its text smaller, and the code appears by itself." "$DW/now" && ok "and say what to do" || bad "no word on what to do"
grep -qxF "At the Mac itself, \`auster pair\` shows the code in a window of its own." "$DW/now" && ok "and, over SSH, that the Mac has a window for it" ||
  bad "no word on the window at the Mac"
grep -q '#' "$DW/now" && bad "the link is on a screen too small for the code" || ok "and hold no link"
E=$(enough) L=${E#* }
[ -n "$L" ] || { bad "no size that is enough"; L=60; }
resize "$((L - 1))" 80; same "$(shown)" words "with one line fewer than it names, still no code"
resize "$L" 80; same "$(shown)" code "at exactly the size it names, the code appears by itself"
S=$(ls "$DOOR/sessions" | grep -E '^[A-Za-z0-9_-]{11}$' | head -n 1)
T=$(grep -a 'start#' "$DW/now")
case "$T" in "http://127.0.0.1:$LP/start#$S."*) ok "with its link" ;; *) bad "its link is [$T]" ;; esac
same "$(holds)" "$T" "and the code reads back as that link"
resize 90 30; same "$(shown)" words "narrower than the code, the words again"
E=$(enough) W=${E% *} L=${E#* }
[ -n "$E" ] && [ "$W" -gt 30 ] && ok "naming the code's own width" || { bad "they name [$E]"; W=45 L=60; }
resize 90 "$((W - 1))"; same "$(shown)" words "one column under it, still no code"
resize "$L" "$W"; same "$(shown)" code "at that width and the lines it names, the code"
same "$(holds)" "$T" "which reads back"
dc_trust "$S" > /dev/null
for i in $(seq 100); do now; grep -q 'pair#' "$DW/now" || [ "$(shown)" = words ] && break; sleep 0.1; done
same "$(shown)" words "the pairing code, which is larger, does not fit there"
E=$(enough)
resize "${E#* }" "${E% *}"; same "$(shown)" code "at the size its words name, it appears"
case "$(holds)" in "https://$DNAME:$HP/pair#"*) ok "and reads back" ;; *) bad "it reads as [$(holds)]" ;; esac
resize 24 80; same "$(shown)" words "made small again, the words come back"
kill -HUP "$P"; ended "$P" > /dev/null
unset SSH_CONNECTION

pair_bg mac
for i in $(seq 100); do [ -s "$SCR" ] && break; sleep 0.1; done
now
same "$(shown)" words "at the Mac with no window to be had, the same words"
grep -q 'window of its own' "$DW/now" && bad "they point to a window that could not be had" || ok "but not of a window of its own"
kill -HUP "$P"; ended "$P" > /dev/null
done_
