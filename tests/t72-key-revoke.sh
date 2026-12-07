# T72, its revoke clause (B7, as the front door has it: docs/plans/front-door.md, sections 8 and 9a), run as the household
# runs it against the committed front door and the stub engine that listens; devices pair with codes as `auster pair`
# draws them, through the test client. The front door never meets a record half written: Bash makes or deletes whole
# files and never rewrites one in place. `auster device revoke ipad` unlinks ipad's record and nothing else: door/devices/
# is the same folder, ipad2's record and the probe's the same files, byte for byte, and door/engine.keys, the engine's key
# file, as it was (the same file, mode 0600, its two keys: the front door's and Auster's own probe key), since no device's
# key is in it any more; no temporary file is left in door/, nothing is restarted (no launchctl at all), ipad is refused
# and ipad2 answered. `auster device rename` writes the label as a new file renamed into place, mode 0600, and leaves no
# temporary file. Revoking the last device is not refused, as `auster key revoke` refused it: the plan keeps no such
# rule, since the engine's key file holds no device's key and so is never left empty; after it, door/engine.keys is still
# as it was, door/devices/ holds the probe's record alone, door/probe (Auster's own credential, a device of the household
# that `auster device` passes over) is still answered, so the server keeps a credential to answer its own checks, and
# `auster device revoke` then has no device to offer.
# What it covered elsewhere now: a revoke under way while devices pair (T179, T179c), a revoked device refused at once
# (T172, T179), and the probe never listed (T179e). Mutant: tests/mutants/T72b (a record that exists written in place).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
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
temps() { find "$DOOR" -name '.*' | sed "s|^$DOOR/||" | tr '\n' ' '; }
kf="$DOOR/engine.keys"

K1=$(pair ipad) K2=$(pair ipad2)
[ -n "$K1" ] && [ -n "$K2" ] || bad "the two devices did not pair"
D1="$DOOR/devices/$(hash_of "$K1")" D2="$DOOR/devices/$(hash_of "$K2")" DP="$DOOR/devices/$(hash_of "$PROBE")"
cp "$kf" "$DW/keys-before"; cp "$D2" "$DW/d2-before"; cp "$DP" "$DW/dp-before"
ino=$(stat -f %i "$kf") dino=$(stat -f %i "$DOOR/devices") i2=$(stat -f %i "$D2") ip=$(stat -f %i "$DP")
: > "$STUB_LOG"

A device revoke ipad
same "$RC" 0 "ipad revoked"
[ ! -e "$D1" ] && ok "its record is unlinked" || bad "its record is left"
same "$(stat -f %i "$DOOR/devices")" "$dino" "door/devices is the same folder: never rebuilt and renamed over"
cmp -s "$D2" "$DW/d2-before" && [ "$(stat -f %i "$D2")" = "$i2" ] && ok "ipad2's record is the same file, byte for byte" ||
  bad "ipad2's record was rewritten"
cmp -s "$DP" "$DW/dp-before" && [ "$(stat -f %i "$DP")" = "$ip" ] && ok "and the probe's" || bad "the probe's record was rewritten"
cmp -s "$kf" "$DW/keys-before" && [ "$(stat -f %i "$kf")" = "$ino" ] && ok "door/engine.keys is the same file, as it was" ||
  bad "door/engine.keys was written: inode $(stat -f %i "$kf"), was $ino"
same "$(stat -f '%Lp' "$kf") $(wc -l < "$kf" | tr -d ' ')" "600 2" "mode 0600, two keys: the front door's and Auster's own"
same "$(temps)" "" "no temporary file is left in door/"
same "$(models "$K1"):$(models "$K2")" 401:200 "ipad is refused, ipad2 answered"

ID2=$(id_of ipad2) nino=$(stat -f %i "$DOOR/names/$(id_of ipad2)")
A device rename ipad2 "Hall iPad"
same "$RC" 0 "ipad2 relabelled Hall iPad"
same "$(cat "$DOOR/names/$ID2")" "auster-record 1
label	Hall iPad" "its label record holds the new label"
[ "$(stat -f %i "$DOOR/names/$ID2")" != "$nino" ] && ok "a new file, renamed into place: never the old one rewritten" ||
  bad "the label was rewritten in place (inode $nino)"
same "$(stat -f %Lp "$DOOR/names/$ID2")" 600 "mode 0600"
same "$(temps)" "" "no temporary file is left in door/"

A device revoke "Hall iPad"
same "$RC" 0 "revoking the last device: not refused, since the engine's key file holds no device's key"
outsays "Hall iPad is revoked" "it says so"
cmp -s "$kf" "$DW/keys-before" && [ "$(stat -f %i "$kf")" = "$ino" ] && ok "door/engine.keys is still as it was, not empty" ||
  bad "door/engine.keys changed: $(wc -l < "$kf" | tr -d ' ') lines"
same "$(ls "$DOOR/devices")" "$(hash_of "$PROBE")" "door/devices holds the probe's record alone"
same "$(models "$K2")" 401 "the last device is refused"
same "$(local_models "$PROBE")" 200 "Auster's own credential, door/probe, is still answered: the server keeps one for its checks"
same "$(grep -c '^launchctl' "$STUB_LOG" | tr -d ' ')" 0 "nothing was restarted: no launchctl at all"
A device revoke
same "$RC" 1 "auster device revoke with no device left: refused"
outsays "No device is paired with this Mac" "it has no device to offer, the probe passed over"
done_
