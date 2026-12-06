# T81: a device paired with `auster pair`, which took the place of `auster key add` (B7; docs/plans/front-door.md,
# sections 7, 8 and 15), run as the household runs it against the committed front door and the stub engine that
# listens; the device is the test client, trusting the Mac and pairing with the code `auster pair` draws.
# - `auster pair Household ipad2` pairs a second device: exit 0; the credential the front door gave it is answered at
#   once and the first device's still is; its record, door/devices/<sha256 of the credential>, is mode 0600 in a folder
#   of mode 0700, and its label, ipad2, is in door/names/<its id>, mode 0600.
# - Pairing writes nothing the engine reads and restarts nothing: door/engine.keys is the same file, as it was, and no
#   launchctl runs, where `key add` rewrote the engine's key file and restarted the engine.
# - Two credentials are never equal, and a credential is not derived from the label: a device revoked and paired again
#   under the same label gets another credential and another id; the old credential is refused, the new one answered.
# - `auster key add ipad3`, gone with keys/, is refused as a command Auster no longer has (exit 2, the usage): door/ is
#   as it was and no code is drawn.
# What it covered elsewhere now: the credential's 256 bits, its record named by its hash, an unknown credential refused
# and the label the program writes (T170); the pairing code, its life and its QR code (T178, T83); the engine asked with
# its own key alone (T174); every record's form and mode (T187); and the server check, which asks with Auster's own
# credential, never a device's (T107, T180).
# Mutants: tests/mutants/T81a (the credential derived from the account and the label, door/records.go), T81b (a pairing
# restarts the engine, as `key add` did).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
export AU_PAIR_SECS=30   # bounded, should a mutant keep `auster pair` waiting
trap 'kill $(jobs -p) 2> /dev/null; door_cleanup' EXIT   # no `auster pair` outlives the test, whatever a mutant does
door_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
: > "$DW/answers"
A() { HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
pair() { # LABEL -> `auster pair Household LABEL` at the Mac, the device trusting the Mac and pairing with the code it draws,
  # in a browser of its own: CRED, the device's credential (empty when it did not pair), and P_RC, auster pair's exit code
  local s= c= i p j
  CRED= P_RC=
  : > "$DW/screen"
  HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" pair Household "$1" > "$DW/pair.out" 2>&1 &
  p=$!
  for i in $(seq 100); do s=$(ls "$DOOR/sessions" | grep -E '^[A-Za-z0-9_-]{11}$' | head -n 1); [ -n "$s" ] && break; sleep 0.1; done
  [ -n "$s" ] && dc_trust "$s" > /dev/null
  for i in $(seq 100); do c=$(grep -aEo 'pair#[0-9a-f]{32}' "$DW/screen" | tail -n 1 | cut -c6-); [ -n "$c" ] && break; sleep 0.1; done
  j=$(mktemp "$DW/jar.XXXXXX")
  if [ -z "$c" ] || [ "$(dc_pair "$c" "$j")" != 200 ]; then kill "$p" 2> /dev/null; wait "$p"; P_RC=99; return 1; fi
  wait "$p"; P_RC=$?
  CRED=$(dc_cred "$j")
}
models() { dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $1"; }
id_of_cred() { sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$1")" 2> /dev/null; }

pair ipad; K1=$CRED
[ -n "$K1" ] && [ "$P_RC" = 0 ] || bad "the first device did not pair: $(cat "$DW/pair.out")"
cp "$DOOR/engine.keys" "$DW/keys-before"; ino=$(stat -f %i "$DOOR/engine.keys")
: > "$STUB_LOG"

pair ipad2; K2=$CRED
same "$P_RC" 0 "auster pair Household ipad2: exit 0 once the device paired"
[ -n "$K2" ] || bad "no credential came back: $(cat "$DW/pair.out")"
same "$(models "$K2")" 200 "the new credential is answered at once"
same "$(models "$K1")" 200 "the first device's still is"
f="$DOOR/devices/$(hash_of "$K2")" id2=$(id_of_cred "$K2")
same "$(stat -f %Lp "$f" 2> /dev/null) $(stat -f %Lp "$DOOR/devices")" "600 700" "its record has mode 0600, in a folder of mode 0700"
same "$(sed -n 's/^label	//p' "$DOOR/names/$id2" 2> /dev/null) $(stat -f %Lp "$DOOR/names/$id2" 2> /dev/null)" "ipad2 600" \
  "its label beside it, in door/names/<its id>, mode 0600"
cmp -s "$DOOR/engine.keys" "$DW/keys-before" && [ "$(stat -f %i "$DOOR/engine.keys")" = "$ino" ] &&
  ok "nothing the engine reads was written: door/engine.keys is the same file, as it was" || bad "door/engine.keys was written"
same "$(grep '^launchctl' "$STUB_LOG")" "" "nothing was restarted: no launchctl at all"

same "$(printf '%s\n' "$K1" "$K2" "$PROBE" | sort -u | wc -l | tr -d ' ')" 3 "two credentials are never equal"
A device revoke ipad2
same "$RC" 0 "ipad2 revoked"
pair ipad2; K3=$CRED
same "$P_RC" 0 "ipad2 paired again"
id3=$(id_of_cred "$K3")
[ -n "$K3" ] && [ "$K3" != "$K2" ] && ok "paired again under the same label, it has another credential: a credential is not derived from the label" ||
  bad "the same label gave the same credential: $K3"
[ -n "$id3" ] && [ "$id3" != "$id2" ] && ok "and another id" || bad "the same id again: $id3"
same "$(models "$K2")" 401 "the old credential of that label is refused"
same "$(models "$K3")" 200 "its new one is answered"

door0=$(snapshot "$DOOR"); : > "$DW/screen"
A key add ipad3
same "$RC" 2 "auster key add ipad3: exit 2, a command Auster no longer has"
grep -q '^usage: auster ' "$DW/out" && ! grep -qF 'key ' "$DW/out" && ok "  ...the usage said, naming no key command" ||
  bad "  ...said: $(head -n 3 "$DW/out")"
same "$(snapshot "$DOOR")" "$door0" "  ...door/ as it was"
same "$(wc -c < "$DW/screen" | tr -d ' ')" 0 "  ...and no code drawn"
done_
