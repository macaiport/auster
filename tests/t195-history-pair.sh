# T195: whose device, and the number, at the Mac (docs/plans/history.md, sections 5b, 6 and 8): `auster pair` and
# `auster device confirm` run as the household runs them against the committed front door and the stub engine; the
# device is the test client; the questions are answered on a pipe as AU_TTY, written when the test knows the answer.
# - `auster pair NAME` asks after the code's window closed. The right number confirms; so does `4 7 1 9` for `4719`;
#   `0471` for `0471` (through `auster device confirm`, which reads the number when it asks); `471` and `47190` do
#   not. Return alone, and the end of input, record declined, with the words. Three wrong ones end with the words on
#   revoking, the device still waiting, and exit 0. With two devices waiting, the other one's number is refused. A code
#   used by a waiting device of that account asks for its number. `auster device confirm` does the same later, for a
#   declined device too.
# - `auster pair NAME` with no account asks its yes before any code; on yes it makes the account and its folders and
#   tells who can read; a no, and the end of input, make no account, show no code and pair nothing; Return alone is
#   asked again (HD17). (A name that is no label, and the yes after every refusal, are T82's and T178's.) With
#   history/off, and with the engine's page not listed (history/page's `listed` 0), it pairs, says that no number is
#   asked, and asks none. (HD19's offer joins at step 7.)
# - `auster pair` with no name shows the code at once and asks nothing before a device has paired; then whose device,
#   with its sentence on leaving it shared. Return alone and the end of input leave it on the household account, no
#   moves file, no number. A person's number, or a new name after its yes, writes door/moves/<device id> with its end,
#   for this session's device; a no or the end of input at that yes makes no account and no moves file; digits are the
#   list's number even when an account's label is those digits. The words on waiting; once the client asks its state
#   the number is asked, and the right one confirms. With the state never asked, the words on opening Auster come
#   after the wait (AU_PAIR_MOVE_SECS) and the request stands until its end.
# - The number is in no log, `status` or `report`. No question of these commands reads the terminal but through au_ask
#   or au_yes.
# Mutants: T195a (any number taken), T195b (a number matched in part), T195c (the number compared as a number), T195d
# (another waiting device's number taken), T195e (the number logged), T195f (the question asked before a device
# paired), T195g (Return alone taken as the first person), T195h (the move written for another device), T195i (any
# session's device confirmed unasked), T195j (the number asked while history is off), T195k (the account made without
# its yes), T195l (Return alone taken as the yes), T195m (a no that still makes the account), T195n (a no to `auster
# pair NAME` that still shows a code), T195o (a no at the question that still writes the move), T195p (the number asked
# while the engine's page is not listed).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
trap 'kill $(jobs -p) 2> /dev/null; door_cleanup' EXIT
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
SAM=$(person Sam)
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
run() { # NAME TTY ARGS -> `auster ARGS` in the background, its questions read from TTY: output $DW/out.NAME, P
  local n=$1 t=$2; shift 2
  : > "$DW/screen.$n"
  HOME="$DH" AU_TTY="$t" AU_SCREEN="$DW/screen.$n" /usr/bin/perl -e '$SIG{INT} = "DEFAULT"; exec @ARGV' \
    /bin/bash "$ROOT/common/auster" "$@" > "$DW/out.$n" 2>&1 7>&- &   # the pipe's writer is the test's alone
  P=$!
}
pipe() { rm -f "$DW/tty"; mkfifo "$DW/tty"; exec 7<> "$DW/tty"; }   # the pipe, held open by the test
say() { printf '%s\n' "$1" >&7; }
shut() { exec 7>&-; }
new_session() {
  local i s
  for i in $(seq 100); do
    for s in $(ls "$DOOR/sessions" 2> /dev/null | grep -E '^[A-Za-z0-9_-]{11}$'); do
      grep -qx -- "$s" "$DW/seen" 2> /dev/null && continue
      echo "$s" >> "$DW/seen"; echo "$s"; return 0
    done
    sleep 0.1
  done
  return 1
}
wait_code() { local i c; for i in $(seq 100); do c=$(grep -Eo 'pair#[0-9a-f]{32}' "$DW/screen.$1" | tail -n 1 | cut -c6-); [ -n "$c" ] && { echo "$c"; return 0; }; sleep 0.1; done; return 1; }
wait_out() { local i; for i in $(seq "${3:-100}"); do grep -qF -- "$2" "$DW/out.$1" 2> /dev/null && return 0; sleep 0.1; done; return 1; }
ended() { local i; for i in $(seq 150); do kill -0 "$1" 2> /dev/null || { wait "$1"; return $?; }; sleep 0.1; done; kill "$1"; return 99; }
device() { # NAME JAR -> the device trusts and pairs with the code on NAME's screen: CRED, DEV, PIN (from its answer).
  # The front door lets ten pairings from one address through at once, then one each six seconds: busy is waited out
  local s c i st
  CRED= DEV= PIN= JAR=$2
  s=$(new_session) && [ "$(dc_trust "$s")" = 200 ] && c=$(wait_code "$1") || return 1
  for i in 1 2 3 4 5 6 7 8; do
    st=$(dc_pair "$c" "$2")
    [ "$st" = 429 ] || grep -q '"busy"' "$2.answer" 2> /dev/null || break
    sleep 2
  done
  [ "$st" = 200 ] || return 1
  PIN=$(sed -n 's/.*"pin":"\([0-9]*\)".*/\1/p' "$2.answer")
  CRED=$(dc_cred "$2")
  DEV=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$CRED")" 2> /dev/null)
}
outhas() { if grep -qF -- "$2" "$DW/out.$1"; then ok "$3"; else bad "$3: [$2] not in: $(head -c 2500 "$DW/out.$1")"; fi; }
outnot() { if grep -qF -- "$2" "$DW/out.$1"; then bad "$3: $(head -c 2500 "$DW/out.$1")"; else ok "$3"; fi; }
spaced() { printf '%s' "$1" | sed 's/./& /g'; }

# --- auster pair NAME: the right number, asked after the window closed
pipe; run r1 "$DW/tty" pair Sam
device r1 "$(mktemp "$DW/jar.XXXXXX")" || bad "the first device did not pair: $(cat "$DW/out.r1")"
[[ $PIN =~ ^[0-9]{4}$ ]] && ok "a device paired for Sam is given a number" || bad "no number: $(cat "$DW/out.r1")"
wait_out r1 "type the number it shows" && ok "auster pair asks for it" || bad "no question: $(cat "$DW/out.r1")"
p=$(grep -n -m 1 "^Paired with this Mac" "$DW/out.r1" | cut -d: -f1) q=$(grep -n -m 1 "type the number it shows" "$DW/out.r1" | cut -d: -f1)
[ -n "$p" ] && [ "$q" -gt "$p" ] && ok "  ...after the code's window closed and the device was named" || bad "  ...lines $p and $q"
outhas r1 "If the device in your hand shows no number, another device took the code" "  ...saying what no number on the device means"
say "$PIN"; ended "$P"; same "$?" 0 "the right number: auster pair ends, 0"
same "$(sed -n 's/^account	//p' "$DOOR/confirmed/$DEV")" "$SAM" "  ...door/confirmed/<its id> names Sam's account"
same "$(hreq "$CRED" GET state > /dev/null; ans state)" on "  ...and its state is on"
shut

# spaced
pipe; run r2 "$DW/tty" pair Sam
device r2 "$(mktemp "$DW/jar.XXXXXX")"; wait_out r2 "type the number it shows"
say "$(spaced "$PIN")"; ended "$P"
[ -f "$DOOR/confirmed/$DEV" ] && ok "the number typed spaced, $(spaced "$PIN"): confirmed" || bad "spaced not taken: $(cat "$DW/out.r2")"
shut

# Return alone; the end of input
pipe; run r4 "$DW/tty" pair Sam
device r4 "$(mktemp "$DW/jar.XXXXXX")"; wait_out r4 "type the number it shows"
say ""; ended "$P"; same "$?" 0 "Return alone: auster pair ends, 0"
[ -f "$DOOR/declined/$DEV" ] && [ ! -e "$DOOR/confirmed/$DEV" ] && ok "  ...door/declined/<its id>" || bad "  ...not declined"
outhas r4 "is paired without Sam's conversations. \`auster device confirm\` adds them later." "  ...Terminal says it is paired without them"
same "$(hreq "$CRED" GET state > /dev/null; ans state) $(ans code)" "off declined" "  ...its state off, declined"
D4=$DEV P4=$PIN
shut
: > "$DW/empty"
run r5 "$DW/empty" pair Sam
device r5 "$(mktemp "$DW/jar.XXXXXX")"; ended "$P"
[ -f "$DOOR/declined/$DEV" ] && ok "the end of input: declined" || bad "the end of input: not declined: $(cat "$DW/out.r5")"
outhas r5 "is paired without Sam's conversations" "  ...with the words"
D5=$DEV

# Three wrong
pipe; run r6 "$DW/tty" pair Sam
device r6 "$(mktemp "$DW/jar.XXXXXX")"; wait_out r6 "type the number it shows"
w=$(printf '%04d' $(( (10#$PIN + 1) % 10000 )))
say "$w"; say "$w"; say "$w"; ended "$P"; same "$?" 0 "three wrong numbers: auster pair ends, 0 (the device paired)"
outhas r6 "another device took the code: \`auster device revoke\` revokes the one that paired" "  ...with the words on revoking"
[ ! -e "$DOOR/confirmed/$DEV" ] && [ ! -e "$DOOR/declined/$DEV" ] && ok "  ...the device still waits" || bad "  ...it does not wait"
D6=$DEV J6=$JAR P6=$PIN
shut

# Two devices waiting: the other one's number refused
pipe; run r7 "$DW/tty" pair Sam
device r7 "$(mktemp "$DW/jar.XXXXXX")"; wait_out r7 "type the number it shows"
if [ "$P6" = "$PIN" ]; then rec "$DOOR/pins/$D6" pin "$(printf '%04d' $(( (10#$PIN + 5) % 10000 )))"; P6=$(sed -n 's/^pin	//p' "$DOOR/pins/$D6"); fi
say "$P6"; wait_out r7 "That is not the number." && ok "with two devices waiting, the other one's number: refused" || bad "the other's number taken: $(cat "$DW/out.r7")"
[ ! -e "$DOOR/confirmed/$D6" ] && ok "  ...and the other is not confirmed" || bad "  ...the other was confirmed"
say "$PIN"; ended "$P"
[ -f "$DOOR/confirmed/$DEV" ] && ok "  ...its own number confirms it" || bad "  ...its own number not taken"
shut

# A code used by a device that waits
pipe; run r8 "$DW/tty" pair Sam
s=$(new_session) && dc_trust "$s" > /dev/null && c=$(wait_code r8)
same "$(dc /pair -o "$J6.answer" -w '%{http_code}' -c "$J6" -b "$J6" -H 'Content-Type: application/json' -H "Origin: https://$DNAME:$HP" \
  -d "{\"code\":\"$c\"}")" 200 "a waiting device uses a new code for Sam (its cookie sent, so with the page's Origin)"
wait_out r8 "type the number it shows" && ok "  ...auster pair asks for the number it already shows" || bad "  ...not asked: $(cat "$DW/out.r8")"
outhas r8 "was already paired with this Mac for Sam" "  ...saying it was already paired"
say "$P6"; ended "$P"
[ -f "$DOOR/confirmed/$D6" ] && ok "  ...and its number confirms it" || bad "  ...not confirmed"
shut

# auster device confirm, for a declined device
rec "$DOOR/names/$D4" label "Phone four"; rec "$DOOR/names/$D6" label "Phone six"
pipe; run c1 "$DW/tty" device confirm
wait_out c1 "Which device?" && ok "auster device confirm lists the devices waiting or declined" || bad "auster device confirm: $(cat "$DW/out.c1")"
n=$(grep -E '^  [0-9]+\. Phone four ' "$DW/out.c1" | sed 's/^  \([0-9]*\)\..*/\1/')
[ -n "$n" ] && ok "  ...the declined one among them" || bad "  ...not listed: $(cat "$DW/out.c1")"
grep -qF "Phone six" "$DW/out.c1" && bad "  ...a confirmed one listed" || ok "  ...and no confirmed one"
say "$n"; wait_out c1 "type the number it shows"
[ ! -e "$DOOR/declined/$D4" ] && ok "  ...its declined file removed first" || bad "  ...still declined"
say "$P4"; ended "$P"; same "$?" 0 "  ...its number: 0"
[ -f "$DOOR/confirmed/$D4" ] && ok "  ...confirmed" || bad "  ...not confirmed: $(cat "$DW/out.c1")"
shut

# 0471, through auster device confirm, which reads the number as it asks: 471 and 47190 are not it
rec "$DOOR/names/$D5" label "Phone five"; rec "$DOOR/pins/$D5" pin 0471
pipe; run c2 "$DW/tty" device confirm
wait_out c2 "Which device?"
n=$(grep -E '^  [0-9]+\. Phone five ' "$DW/out.c2" | sed 's/^  \([0-9]*\)\..*/\1/')
say "$n"; wait_out c2 "type the number it shows"
say 471; say 47190; wait_out c2 "That is not the number." && sleep 0.5
same "$(grep -c '^That is not the number.$' "$DW/out.c2")" 2 "471 and 47190 for 0471: not the number, twice"
[ ! -e "$DOOR/confirmed/$D5" ] && ok "  ...and nothing confirmed" || bad "  ...confirmed"
say 0471; ended "$P"
[ -f "$DOOR/confirmed/$D5" ] && ok "0471 for 0471: confirmed" || bad "0471 not taken: $(cat "$DW/out.c2")"
shut

# --- auster pair NAME, no account by that name (HD17)
: > "$DW/empty"
n0=$(ls "$DOOR/sessions" | wc -l | tr -d ' ')
for a in no "" ; do
  if [ "$a" = no ]; then printf 'no\n' > "$DW/ans"; w="a no"; else : > "$DW/ans"; w="the end of input"; fi
  run h1 "$DW/ans" pair Bea; ended "$P"; same "$?" 1 "auster pair Bea, no account, $w: 1"
  outhas h1 "No account is named Bea." "  ...its yes was asked"
  outhas h1 "No account was made, and nothing was paired." "  ...no account, nothing paired"
  grep -rqx 'label	Bea' "$DOOR/names" && bad "  ...an account was made" || ok "  ...no account made"
  [ ! -s "$DW/screen.h1" ] && same "$(ls "$DOOR/sessions" | wc -l | tr -d ' ')" "$n0" "  ...no code shown, no session" || bad "  ...a code was shown"
done
printf '\nno\n' > "$DW/ans"
run h2 "$DW/ans" pair Bea; ended "$P"
same "$(grep -c 'No account is named Bea' "$DW/out.h2")" 2 "Return alone at that yes: asked again"
pipe; run h3 "$DW/tty" pair Bea
say yes
wait_out h3 "Bea's conversations will be kept on this Mac. Whoever uses this Mac's account can read them." &&
  ok "  ...a yes makes the account and tells who can read" || bad "  ...$(cat "$DW/out.h3")"
BEA=$(grep -lx 'label	Bea' "$DOOR"/names/a* | head -n 1); BEA=${BEA##*/}
[ -d "$DDATA/history/$BEA/c" ] && ok "  ...with its folders" || bad "  ...no folders"
q=$(grep -n -m 1 'No account is named Bea' "$DW/out.h3" | cut -d: -f1)
device h3 "$(mktemp "$DW/jar.XXXXXX")" && ok "  ...then the code, and a device pairs for Bea" || bad "  ...no pairing"
[ -s "$DW/screen.h3" ] && ok "  ...the code shown after the yes" || bad "  ...no code"
wait_out h3 "type the number it shows"; say "$PIN"; ended "$P"
same "$(sed -n 's/^account	//p' "$DOOR/confirmed/$DEV")" "$BEA" "  ...and its number confirms it for Bea"
shut

# --- history off
: > "$DDATA/history/off"
run o1 "$DW/empty" pair Sam
device o1 "$(mktemp "$DW/jar.XXXXXX")"; ended "$P"; same "$?" 0 "history off: auster pair Sam pairs, 0"
outhas o1 "Conversations are not being carried now, so no number is asked. Once they are, type \`auster device confirm\`." "  ...and says no number is asked"
outnot o1 "type the number it shows" "  ...and asks none"
[ ! -e "$DOOR/declined/$DEV" ] && [ ! -e "$DOOR/confirmed/$DEV" ] && ok "  ...nothing recorded for it" || bad "  ...a file was written"
rm -f "$DDATA/history/off"
rec "$DDATA/history/page" page "$(printf '%064d' 0 | tr 0 b)" listed 0   # as the front door writes it
run o2 "$DW/empty" pair Sam
device o2 "$(mktemp "$DW/jar.XXXXXX")"; ended "$P"; same "$?" 0 "the engine's page not listed: auster pair Sam pairs, 0"
outhas o2 "Conversations are not being carried now, so no number is asked. Once they are, type \`auster device confirm\`." "  ...and says no number is asked"
outnot o2 "type the number it shows" "  ...and asks none"
[ ! -e "$DOOR/declined/$DEV" ] && [ ! -e "$DOOR/confirmed/$DEV" ] && ok "  ...nothing recorded for it" || bad "  ...a file was written"
rm -f "$DDATA/history/page"

# --- auster pair, no name
pipe; run u1 "$DW/tty" pair
s=$(new_session) && dc_trust "$s" > /dev/null && c=$(wait_code u1) && ok "auster pair with no name shows the code at once" || bad "no code"
sleep 1
outnot u1 "Whose device" "  ...and asks nothing before a device has paired"
dc_pair "$c" "$DW/ju1" > /dev/null; CRED=$(dc_cred "$DW/ju1"); DEV=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$CRED")")
wait_out u1 "Whose device is" && ok "  ...then asks whose device it is" || bad "  ...not asked: $(cat "$DW/out.u1")"
outhas u1 "Return alone leaves it shared: nothing said on it is remembered or carried to other devices." "  ...with its sentence on leaving it shared"
say ""; ended "$P"; same "$?" 0 "  ...Return alone: 0"
[ ! -e "$DOOR/moves/$DEV" ] && [ ! -e "$DOOR/pins/$DEV" ] && ok "  ...no moves file, no number" || bad "  ...a moves file or a number"
outnot u1 "type the number it shows" "  ...and no number asked"
shut
run u2 "$DW/empty" pair
device u2 "$DW/ju2" || bad "u2: no pairing: $(cat "$DW/ju2.answer" 2> /dev/null)"; ended "$P"
[ ! -e "$DOOR/moves/$DEV" ] && ok "the end of input at whose device: no moves file" || bad "a moves file"

# a person's number; the wait; the state asked; the number
TWO=$(door_account 2)
pipe; run u3 "$DW/tty" pair
device u3 "$DW/ju3" || bad "u3: no pairing: $(cat "$DW/ju3.answer" 2> /dev/null)"
wait_out u3 "Whose device is"
same "$(grep -E '^  [0-9]+\. ' "$DW/out.u3" | tr -s ' ' | tr '\n' '|')" " 1. 2| 2. Bea| 3. Sam|" "the people listed by number, the account labelled 2 first"
say 2
wait_out u3 "to show its number" && ok "  ...digits 2: the words on waiting" || bad "  ...$(cat "$DW/out.u3")"
same "$(sed -n 's/^account	//p' "$DOOR/moves/$DEV")" "$BEA" "  ...the moves file names Bea, the list's 2, not the account labelled 2"
e=$(sed -n 's/^end	//p' "$DOOR/moves/$DEV"); now=$(date +%s)
[ $((e - now)) -ge 3590 ] && [ $((e - now)) -le 3601 ] && ok "  ...with its end an hour on" || bad "  ...end [$e]"
same "$(ls "$DOOR/moves")" "$DEV" "  ...for this session's device and no other"
hreq "$CRED" GET state > /dev/null
wait_out u3 "type the number it shows" && ok "  ...once the client asks its state, the number is asked" || bad "  ...$(cat "$DW/out.u3")"
PIN=$(sed -n 's/^pin	//p' "$DOOR/pins/$DEV")
say "$PIN"; ended "$P"; same "$?" 0 "  ...the right number: 0"
same "$(sed -n 's/^account	//p' "$DOOR/confirmed/$DEV")" "$BEA" "  ...confirmed for Bea"
same "$(hreq "$CRED" GET state > /dev/null; ans state) $(ans account)" "on $BEA" "  ...its state on, Bea's"
shut

# a new name: no, the end of input, yes
for a in no eof yes; do
  pipe; run "u$a" "$DW/tty" pair
  device "u$a" "$DW/j$a" || bad "u$a: no pairing: $(cat "$DW/j$a.answer" 2> /dev/null)"
  wait_out "u$a" "Whose device is"; say "Cy $a"
  wait_out "u$a" "No account is named Cy $a."
  case $a in no) say no ;; eof) shut ;; yes) say yes ;; esac
  if [ "$a" = yes ]; then
    wait_out "u$a" "to show its number"; kill "$P" 2> /dev/null; wait "$P" 2> /dev/null
    outhas "u$a" "Cy yes's conversations will be kept on this Mac. Whoever uses this Mac's account can read them." "a new name, yes: the account made, who can read"
    CY=$(grep -lx 'label	Cy yes' "$DOOR"/names/a* | head -n 1); CY=${CY##*/}
    same "$(sed -n 's/^account	//p' "$DOOR/moves/$DEV" 2> /dev/null)" "$CY" "  ...and the moves file names it"
  else
    ended "$P"
    grep -rqx "label	Cy $a" "$DOOR/names" && bad "a new name, $a at its yes: an account was made" || ok "a new name, $a at its yes: no account"
    [ ! -e "$DOOR/moves/$DEV" ] && ok "  ...no moves file" || bad "  ...a moves file"
    outhas "u$a" "stays shared" "  ...the device stays shared"
  fi
  [ "$a" = eof ] || shut
done

# the state never asked
export AU_PAIR_MOVE_SECS=2
pipe; run u9 "$DW/tty" pair
device u9 "$DW/ju9" || bad "u9: no pairing: $(cat "$DW/ju9.answer" 2> /dev/null)"
wait_out u9 "Whose device is"; say 2; ended "$P"; same "$?" 0 "the state never asked: auster pair ends, 0"
outhas u9 "Open Auster on" "  ...with the words on opening Auster on the device"
outhas u9 "then type \`auster device confirm\`." "  ...and on confirming later"
[ -f "$DOOR/moves/$DEV" ] && ok "  ...the request stands" || bad "  ...the moves file went"
unset AU_PAIR_MOVE_SECS
shut

# --- the number in no log, status or report
run z0 "$DW/empty" pair Sam
device z0 "$(mktemp "$DW/jar.XXXXXX")"; ended "$P"; P0=$PIN
rec "$DOOR/names/$DEV" label "Phone zed"; rec "$DOOR/pins/$DEV" pin 6917
pipe; run z1 "$DW/tty" device confirm
wait_out z1 "Which device?"
n=$(grep -E '^  [0-9]+\. Phone zed ' "$DW/out.z1" | sed 's/^  \([0-9]*\)\..*/\1/')
say "$n"; wait_out z1 "type the number it shows"; say 6917; ended "$P"
same "$(sed -n 's/^account	//p' "$DOOR/confirmed/$DEV")" "$SAM" "a device confirmed with 6917"
shut
grep -qw -- "$P0" "$DDATA/logs/door.log" "$DW/door.out" 2> /dev/null && bad "the number the pairing made ($P0) is in logs/door.log" ||
  ok "the number the pairing made is not in logs/door.log"
A status; st=$(cat "$DW/out"); A report; rp=$(cat "$DW/out")
for w in "logs/door.log:$(cat "$DDATA/logs/door.log" "$DW/door.out" 2> /dev/null)" "auster status:$st" "auster report:$rp" "auster device confirm:$(cat "$DW/out.z1")" "auster pair:$(cat "$DW/out.z0")"; do
  case "${w#*:}" in *6917*) bad "the number in ${w%%:*}" ;; *) ok "the number is not in ${w%%:*}" ;; esac
done

# --- every question through au_ask or au_yes
for f in au_cmd_pair au_number au_whose au_cmd_device_confirm; do
  body=$(sed -n "/^$f() {/,/^}/p" "$ROOT/common/auster")
  [ -n "$body" ] || bad "no $f in common/auster"
  printf '%s\n' "$body" | grep -v '^ *#' | grep -qE '(^|[^a-z_])read( |$)' && bad "$f reads the terminal itself" || ok "$f asks only through au_ask or au_yes"
done
done_
