# T82: `auster device revoke`, which took the place of `auster key revoke` (B7; docs/plans/front-door.md, sections 8,
# 9a and 15), and labels that are never paths, run as the household runs it against the committed front door and the
# stub engine that listens; devices pair with codes as `auster pair` draws them, through the test client.
# - Once `auster device revoke ipad` returns, ipad's credential is refused, and ipad2's and Auster's own (door/probe, on
#   the loopback listener, where it reaches) are answered: ipad's record, its label and its last use (door/seen) are
#   deleted, nothing is restarted, and files outside door/ survive.
# - Auster's own credential cannot be revoked: `auster device revoke "Auster probe"`, the probe's label, names no device.
# - Labels such as ../x, -rf, $(touch f), one holding a tab or an escape sequence, and one of 41 characters are refused,
#   unechoed, as `auster pair`'s label, `auster device rename`'s new label and `auster account add`'s name (exit 2; an
#   empty name too); as a label for `device revoke` and `device rename` they name nothing (exit 1); as an account for
#   `pair` they are refused as labels, with no question asked (exit 2; docs/plans/history.md, HD17); an account's label
#   taken again is refused (exit 1). None of them changes door/, byte for byte; a file outside
#   door/ survives, and f is never made.
# - `auster key revoke ipad` and `auster key show ipad`, gone with keys/, are refused as commands Auster no longer has
#   (exit 2, the usage), changing nothing.
# What it covered elsewhere now: revoke by number, a revoked device refused at its next request and no launchctl (T179),
# a code drawn for a removed account (T179), and the probe never listed (T179e).
# Mutants: tests/mutants/T82a (revoke deletes the device's label and last use but leaves its record), T82b (a label
# Auster does not take, taken), T82c (the yes asked for an account's name that is no label).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
export AU_PAIR_SECS=2   # bounded, should a mutant let `auster pair` wait for a device
door_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 2000 "$DW/out")"; fi; }
pair() { # LABEL -> a device of the household paired with a code labelled LABEL, in a browser of its own; prints its credential
  local j
  j=$(mktemp "$DW/jar.XXXXXX")
  [ "$(dc_pair "$(door_code "$HA" "$1" "$(door_session)")" "$j")" = 200 ] && dc_cred "$j"
}
models() { dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $1"; }
local_models() { dc_local /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $1"; }
id_of() { local f; for f in "$DOOR"/names/d*; do [ "$(sed -n 's/^label	//p' "$f")" = "$1" ] && { echo "${f##*/}"; return; }; done; }
door_account Sam > /dev/null
K1=$(pair ipad) K2=$(pair ipad2)
[ -n "$K1" ] && [ -n "$K2" ] || bad "the two devices did not pair"
ID1=$(id_of ipad)
[ -f "$DOOR/seen/$ID1" ] || bad "the front door wrote no door/seen for ipad at pairing"
mkdir -p "$DW/cwd"; cd "$DW/cwd" || exit 1
echo keep > "$DDATA/x"; echo keep > "$DDATA/keep-too"; echo keep > "$DW/x"
door0=$(snapshot "$DOOR")
: > "$DW/screen"

long=$(printf 'a%.0s' $(seq 41))
for label in '../x' '-rf' '$(touch f)' $'a\tb' $'Bad\033[31m' "$long"; do
  shown=$(printf '%q' "$label")
  for c in "pair Household" "device rename ipad" "account add"; do
    A $c "$label"
    same "$RC" 2 "$c $shown: refused as a usage error"
    outsays "That is not a label Auster takes" "$c $shown: it says why"
    grep -qF -- "$label" "$DW/out" && bad "$c $shown: echoed" || ok "$c $shown: not echoed"
  done
done
A account add ''
same "$RC" 2 "account add with an empty name: refused as a usage error"
for label in '../x' '-rf' '$(touch f)'; do
  A device revoke "$label"
  same "$RC" 1 "device revoke [$label]: no device has that label"
  outsays "No device has that label" "device revoke [$label]: it says so"
  A device rename "$label" "Good label"
  same "$RC" 1 "device rename [$label]: no device has that label"
  A pair "$label"
  same "$RC" 2 "pair [$label]: refused as a label"
  outsays "That is not a label Auster takes" "pair [$label]: it says why"
  grep -qF "No account is named" "$DW/out" && bad "pair [$label]: a yes was asked" || ok "pair [$label]: no question asked"
done
A account add Sam
same "$RC" 1 "account add of a label an account has: refused"
A device revoke "Auster probe"
same "$RC" 1 "device revoke \"Auster probe\": Auster's own credential is no device's"
for c in revoke show; do
  A key "$c" ipad
  same "$RC" 2 "key $c ipad: exit 2, a command Auster no longer has"
  grep -q '^usage: auster ' "$DW/out" && ! grep -qF 'key ' "$DW/out" && ok "  ...the usage said, naming no key command" ||
    bad "  ...said: $(head -n 3 "$DW/out")"
done
same "$(snapshot "$DOOR")" "$door0" "door/ is as it was, byte for byte"
same "$(cat "$DDATA/x" "$DDATA/keep-too" "$DW/x")" "keep
keep
keep" "the files outside door/ survive"
made=
for d in "$DW/cwd" "$DDATA" "$DOOR" "$DOOR/names" "$DOOR/devices" "$DW"; do [ -e "$d/f" ] && made+=" $d"; done
same "$made" "" "no f was made"
same "$(local_models "$PROBE"):$(models "$K1"):$(models "$K2")" 200:200:200 "Auster's own credential and both devices' are answered"
same "$(wc -c < "$DW/screen" | tr -d ' ')" 0 "no code was drawn"

: > "$STUB_LOG"
A device revoke ipad
same "$RC" 0 "device revoke ipad: exit 0"
outsays "ipad is revoked" "it says so"
[ -e "$DOOR/devices/$(hash_of "$K1")" ] || [ -e "$DOOR/names/$ID1" ] || [ -e "$DOOR/seen/$ID1" ] &&
  bad "ipad's files are left: $(ls "$DOOR/devices" "$DOOR/names" "$DOOR/seen" | tr '\n' ' ')" || ok "ipad's record, its label and its last use are deleted"
same "$(models "$K1")" 401 "ipad's credential is refused once the command returns"
same "$(models "$K2")" 200 "ipad2's is answered"
same "$(local_models "$PROBE")" 200 "Auster's own is answered, on the loopback listener"
same "$(grep -c '^launchctl' "$STUB_LOG" | tr -d ' ')" 0 "nothing was restarted"
same "$(cat "$DDATA/x" "$DDATA/keep-too")" "keep
keep" "the files outside door/ still survive"
done_
