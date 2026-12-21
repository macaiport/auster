# T178: `auster pair` at the Mac (docs/plans/front-door.md, sections 7 and 15: Sessions, A code used twice, late or
# after `auster pair` ends, Two pairings at once, The trust listener, Pair by number, `auster pair` at the Mac), run
# as the household runs it, common/auster with HOME set, against the committed front door and the stub engine that
# listens; the device is the test client.
# - With no account it pairs to the household. It runs `caffeinate -d -w` on its own process, says to keep the window
#   open, takes no lock, and makes its session's record: 11 base64url characters.
# - The trust code is http://<the trust address>:<the old port>/start#<session>.<fingerprint>, the fingerprint the
#   base64url sha256 of the front door's public key, as its QR code holds it too; it holds no pairing code, and no
#   code is drawn until the session is marked trusted.
# - Marked trusted, it draws the pairing code, https://<name>.local:<https port>/pair#<code>.<fingerprint>, kept only
#   as its hash, ending five minutes on; the device pairs with it, and `auster pair` ends by itself, naming the device
#   and how to revoke it. The code used again gets the front door's "used" answer.
# - Two runs at once: two sessions, two codes, two devices, each named, each for its own account and label.
# - Interrupted (INT or HUP), it deletes its session, its marks and its code, which is then unknown.
# - A code past its life (AU_PAIR_CODE_SECS) is replaced on screen, the old one deleted and unknown; the new one pairs.
# - Refused, making no session: a label Auster does not take, an unknown account whose yes is not given (the end of
#   input; docs/plans/history.md, HD17), with no account made, away from home under --any (no trust listener), not home,
#   and while keys/ exists. Not home, `auster pair` with an unknown account is refused before its yes is asked.
# Mutants: T178a (the code drawn before the session is marked), T178b (the exit trap leaves the code's record), T178c
# (one session file for every run), T178d (the code added to the trust link), T178e (the account required), T178f
# (caffeinate left out), T178g (run with no trust listener, away from home under --any), T178h (the yes asked before
# what refuses the command).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
trap 'kill $(jobs -p) 2> /dev/null; door_cleanup' EXIT   # no `auster pair` outlives the test, whatever a mutant does
door_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
: > "$DW/answers"
A() { HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen.$1" /bin/bash "$ROOT/common/auster" "${@:2}"; }
pair_bg() { # NAME [ARGS] -> `auster pair ARGS` in the background, as a Terminal runs it in the foreground: SIGINT not
  # ignored, as a background job's is (perl puts it back); its screen $DW/screen.NAME, its output $DW/out.NAME, P_NAME
  local n=$1
  shift
  : > "$DW/screen.$n"
  HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen.$n" /usr/bin/perl -e '$SIG{INT} = "DEFAULT"; exec @ARGV' \
    /bin/bash "$ROOT/common/auster" pair "$@" > "$DW/out.$n" 2>&1 &
  eval "P_$n=\$!"
}
new_session() { # -> a session that no earlier call gave (they are kept in $DW/seen), once it exists
  local i s k
  for i in $(seq 100); do
    for s in $(ls "$DOOR/sessions" 2> /dev/null | grep -E '^[A-Za-z0-9_-]{11}$'); do
      grep -qx -- "$s" "$DW/seen" 2> /dev/null && continue
      echo "$s" >> "$DW/seen"
      echo "$s"; return 0
    done
    sleep 0.1
  done
  return 1
}
screen_code() { grep -Eo 'pair#[0-9a-f]{32}' "$DW/screen.$1" | tail -n 1 | cut -c6-; }
wait_code() { # NAME [NOT] -> the pairing code on NAME's screen, once there is one other than NOT
  local i c
  for i in $(seq 100); do c=$(screen_code "$1"); [ -n "$c" ] && [ "$c" != "${2:-}" ] && { echo "$c"; return 0; }; sleep 0.1; done
  return 1
}
qr_texts() { [ -s "$1" ] || return 0; osascript -l JavaScript "$TESTS/qr-read.js" "$1"; }   # as tests/command-helpers.sh has it
ended() { local i; for i in $(seq 100); do kill -0 "$1" 2> /dev/null || { wait "$1"; return $?; }; sleep 0.1; done; return 99; }
FP=$($O x509 -in "$DOOR/tls/server.crt" -noout -pubkey | $O pkey -pubin -outform DER | $O dgst -sha256 -binary | base64 | tr '+/' '-_' | tr -d '=')

# One run, to the household
pair_bg one
S1=$(new_session) && ok "auster pair makes its session's record" || bad "no session was made: $(cat "$DW/out.one")"
[[ $S1 =~ ^[A-Za-z0-9_-]{11}$ ]] && ok "named by 11 base64url characters" || bad "the session is [$S1]"
sleep 0.6
grep -qx "Keep this window open until the device has paired." "$DW/out.one" && ok "it says to keep the window open" ||
  bad "its words are [$(cat "$DW/out.one")]"
grep -qx "caffeinate -d -w $P_one" "$STUB_LOG" && ok "it runs caffeinate -d -w on its own process" ||
  bad "no caffeinate -d -w $P_one: $(grep caffeinate "$STUB_LOG")"
[ ! -e "$DDATA/builds/updating" ] && ok "it takes no lock" || bad "it took the lock"
link="http://127.0.0.1:$LP/start#$S1.$FP"
grep -qxF "$link" "$DW/screen.one" && ok "the trust code is the trust address, the old port, the session and the fingerprint" ||
  bad "the trust code is not $link: $(grep -a 'start#' "$DW/screen.one")"
same "$(qr_texts "$DW/screen.one" | head -n 1)" "$link" "and its QR code holds the same link"
grep -aEq '[0-9a-f]{32}' "$DW/screen.one" && bad "the trust code's screen holds a pairing code" || ok "the trust code holds no pairing code"
same "$(ls "$DOOR/codes" | wc -l | tr -d ' ')" 0 "no code is drawn before the session is marked trusted"
t0=$(date +%s)
same "$(dc_trust "$S1")" 200 "the device's probe of /trusted"
C1=$(wait_code one) && ok "marked trusted, it draws the pairing code" || bad "no pairing code was drawn"
grep -qxF "https://$DNAME:$HP/pair#$C1.$FP" "$DW/screen.one" && ok "https://<name>.local:<https port>/pair#<code>.<fingerprint>" ||
  bad "the pairing code's link is $(grep -a 'pair#' "$DW/screen.one")"
same "$(qr_texts "$DW/screen.one" | tail -n 1)" "https://$DNAME:$HP/pair#$C1.$FP" "and its QR code holds the same link"
H1=$(hash_of "$C1")
[ -f "$DOOR/codes/$H1" ] && ok "the code is kept as its hash" || bad "no record codes/<its hash>"
grep -rqF "$C1" "$DDATA" && bad "the code is kept in the clear under the data root" || ok "and nowhere in the clear"
end=$(sed -n 's/^end	//p' "$DOOR/codes/$H1")
[ "$((end - t0))" -ge 299 ] && [ "$((end - t0))" -le 303 ] && ok "it ends five minutes on" || bad "it ends $((end - t0)) s on"
same "$(sed -n 's/^account	//p;s/^session	//p;s/^label	//p' "$DOOR/codes/$H1" | tr '\n' ' ')" "$HA - $S1 " "for the household, with no label, and this session"
same "$(dc_pair "$C1" "$DW/jar1")" 200 "the device pairs with it"
ended "$P_one"; same "$?" 0 "and auster pair ends by itself"
label1=$(for f in "$DOOR"/devices/*; do grep -q "^account	$HA$" "$f" && grep -q '^probe	0$' "$f" && sed -n 's/^id	//p' "$f"; done)
label1=$(sed -n 's/^label	//p' "$DOOR/names/$label1")
grep -qxF "Paired with this Mac, for Household: $label1." "$DW/out.one" && ok "naming the device" || bad "its words are [$(cat "$DW/out.one")]"
grep -qF '`auster device revoke` revokes it' "$DW/out.one" && ok "and how to revoke it" || bad "it does not say how to revoke it"
same "$(dc_pair "$C1" "$DW/jar1b")" 409 "the code used again gets the front door's used answer"
same "$(ls -a "$DOOR/sessions" | grep -c "$S1")" 0 "its session and its marks are deleted"

# Two at once
SAM=$(door_account Sam)
pair_bg two
S2=$(new_session) || bad "the second run made no session"
pair_bg three Sam "Sam's iPad"
S3=$(new_session) || bad "the third run made no session"
[ -n "$S2" ] && [ -n "$S3" ] && [ "$S2" != "$S3" ] && ok "two runs at once, two sessions" || bad "the sessions are [$S2] and [$S3]"
dc_trust "$S2" > /dev/null; dc_trust "$S3" > /dev/null
C2=$(wait_code two); C3=$(wait_code three)
[ -n "$C2" ] && [ -n "$C3" ] && [ "$C2" != "$C3" ] && ok "two codes" || bad "the codes are [$C2] and [$C3]"
same "$(sed -n 's/^account	//p;s/^label	//p' "$DOOR/codes/$(hash_of "$C3")" | tr '\n' ' ')" "$SAM Sam's iPad " "the third for Sam, labelled"
same "$(dc_pair "$C3" "$DW/jar3")" 200 "the third's device pairs"
ended "$P_three"; same "$?" 0 "and the third run ends"
grep -qxF "Paired with this Mac, for Sam: Sam's iPad." "$DW/out.three" && ok "naming its device" || bad "its words are [$(cat "$DW/out.three")]"
kill -0 "$P_two" 2> /dev/null && ok "while the second waits" || bad "the second ended: $(cat "$DW/out.two")"
same "$(dc_pair "$C2" "$DW/jar2")" 200 "the second's device pairs"
ended "$P_two"; same "$?" 0 "and the second run ends"
grep -q "^Paired with this Mac, for Household: " "$DW/out.two" && ok "naming its own device" || bad "its words are [$(cat "$DW/out.two")]"
n=$(grep -l '^probe	0$' "$DOOR"/devices/* | wc -l | tr -d ' ')
same "$n" 3 "three devices are paired"

# Interrupted
for sig in INT HUP; do
  pair_bg "$sig"
  eval "p=\$P_$sig"
  s=$(new_session) || bad "the run to be interrupted made no session"
  dc_trust "$s" > /dev/null
  c=$(wait_code "$sig") || bad "it drew no code"
  kill -"$sig" "$p"
  ended "$p" > /dev/null
  [ ! -e "$DOOR/sessions/$s" ] && [ ! -e "$DOOR/sessions/$s.trusted" ] && ok "interrupted by $sig, its session and marks are deleted" ||
    bad "after $sig, its session is left: $(ls "$DOOR/sessions")"
  [ ! -e "$DOOR/codes/$(hash_of "$c")" ] && ok "and its code" || bad "after $sig, its code's record is left"
  same "$(dc_pair "$c" "$DW/jar.$sig")" 403 "which is then unknown"
done

# A code past its life
export AU_PAIR_CODE_SECS=2
pair_bg late
unset AU_PAIR_CODE_SECS
s=$(new_session) || bad "the run with codes of 2 s made no session"
dc_trust "$s" > /dev/null
c=$(wait_code late)
n=$(wait_code late "$c") && ok "a code past its life is replaced on screen" || bad "the code was not replaced"
[ ! -e "$DOOR/codes/$(hash_of "$c")" ] && ok "the old one deleted" || bad "the old code's record is left"
same "$(dc_pair "$c" "$DW/jarl")" 403 "and unknown"
same "$(dc_pair "$n" "$DW/jarl2")" 200 "the new one pairs"
ended "$P_late"; same "$?" 0 "and that run ends"

# Refused
before=$(ls "$DOOR/sessions" | wc -l | tr -d ' ')
A x pair Household $'bad\033[31m' > "$DW/out.x" 2>&1; rc=$?
same "$rc" 2 "a label Auster does not take is refused"
grep -q $'\033' "$DW/out.x" && bad "and echoed" || ok "and not echoed"
A x pair Nobody > "$DW/out.x" 2>&1
same "$?:$(grep -c 'No account is named Nobody' "$DW/out.x")" 1:1 "an unknown account: its yes is asked, and with no yes it is refused"
grep -qF 'No account was made, and nothing was paired.' "$DW/out.x" && ok "  ...saying so" || bad "  ...its words are [$(cat "$DW/out.x")]"
grep -rqx 'label	Nobody' "$DOOR/names" && bad "  ...an account was made" || ok "  ...and no account was made"
door_bash_records -
AU_PAIR_SECS=2 A x pair > "$DW/out.x" 2>&1   # bounded, should a mutant let it wait for a device
same "$?" 1 "away from home under --any, with no trust listener, it is refused"
grep -qF 'pairing waits for home' "$DW/out.x" && ok "saying why" || bad "its words are [$(cat "$DW/out.x")]"
rec "$DOOR/start" code not-home address - trust - name "$DNAME" boot - time "$(date +%s)"
AU_PAIR_SECS=2 A x pair > "$DW/out.x" 2>&1   # bounded, should a mutant let it wait for a device
same "$?:$(grep -c 'not on its home network' "$DW/out.x")" 1:1 "not home, it is refused"
AU_PAIR_SECS=2 A x pair Nobody > "$DW/out.x" 2>&1
same "$?:$(grep -c 'not on its home network' "$DW/out.x"):$(grep -c 'No account is named' "$DW/out.x")" 1:1:0 \
  "  ...and \`auster pair\` with an unknown account is refused before its yes is asked"
door_bash_records
mkdir -m 700 "$DDATA/keys"
AU_PAIR_SECS=2 A x pair > "$DW/out.x" 2>&1   # bounded, should a mutant let it wait for a device
same "$?:$(grep -c 'has not finished moving to its front door' "$DW/out.x")" 1:1 "while keys/ exists, it is refused"
rmdir "$DDATA/keys"
same "$(ls "$DOOR/sessions" | wc -l | tr -d ' ')" "$before" "and none of them made a session"
done_
