# T179: `auster device` and `auster account` (docs/plans/front-door.md, sections 8 and 15: Pair, rename and revoke by
# number, Revoke at once, Revoke racing pairings, Remove an account, The probe), run as the household runs them
# against the committed front door and the stub engine that listens; devices pair with codes as `auster pair` draws
# them, through the test client.
# - `auster device revoke` and `rename` with no label list the devices by number, Auster's own probe passed over, and
#   act on the device whose number was chosen; with a label, on the device so labelled. A label Auster does not take
#   is refused.
# - A revoked device is refused at its next request, with no restart: no launchctl at all.
# - Fifty pairings while five devices are revoked one after another: each revoked device stays revoked, and each of
#   the fifty works.
# - `auster account add` makes a person's account, refusing a label another account has; `auster account remove`, on
#   a yes, deletes the account and every one of its devices' records, so that they are refused while the household's
#   are not; a code for it is refused after; the household account is never removed.
# - `auster status` lists each account's devices, and not the probe.
# Mutants: T179a (revoke restarts the engine), T179b (the list off by one), T179c (revoke rebuilds door/devices/ from
# a listing less the device and renames it over), T179d (only the first device of an account deleted), T179e (the
# probe listed by `auster device`).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
door_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 2000 "$DW/out")"; fi; }
pair() { # ACCOUNT LABEL -> a device paired with a code for ACCOUNT labelled LABEL, drawn in a session as `auster pair`
  # draws it, in a browser of its own (a cookie jar); prints its credential
  local j
  j=$(mktemp "$DW/jar.XXXXXX")
  [ "$(dc_pair "$(door_code "$1" "$2" "$(door_session)")" "$j")" = 200 ] && dc_cred "$j"
}
models() { dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $1"; }
id_of() { local f; for f in "$DOOR"/names/d*; do [ "$(sed -n 's/^label	//p' "$f")" = "$1" ] && { echo "${f##*/}"; return; }; done; }
dev_of() { grep -l "^id	$1$" "$DOOR"/devices/* 2> /dev/null; }

SAM=$(door_account Sam)
K1=$(pair "$HA" "Kitchen iPad") K2=$(pair "$HA" "Hall Mac") K3=$(pair "$SAM" "Sam's iPhone")
[ -n "$K1" ] && [ -n "$K2" ] && [ -n "$K3" ] || bad "the three devices did not pair"

# By number
HALL=$(id_of "Hall Mac")
: > "$STUB_LOG"
ANSWERS=$'1\n' A device revoke
same "$RC" 0 "auster device revoke with no label"
outsays "  1. Hall Mac (browser, Household, paired " "lists the devices by number, with each one's kind and account"
outsays "  2. Kitchen iPad (" "in the order of the accounts, the household first, then the day each paired and its label"
outsays "  3. Sam's iPhone (browser, Sam, paired " "then the other accounts"
[ "$(grep -c '^  [0-9]\. ' "$DW/out")" = 3 ] && ok "and nothing else, Auster's own probe passed over" || bad "it lists [$(grep '^  [0-9]' "$DW/out")]"
[ -n "$HALL" ] && [ -z "$(dev_of "$HALL")" ] && [ ! -e "$DOOR/names/$HALL" ] && ok "it revokes the device whose number was chosen" ||
  bad "Hall Mac is still paired: $(ls "$DOOR/devices")"
same "$(models "$K2"):$(models "$K1"):$(models "$K3")" 401:200:200 "which is refused at its next request, and the others are not"
grep -q '^launchctl' "$STUB_LOG" && bad "and the engine was restarted: $(grep launchctl "$STUB_LOG")" || ok "with no restart"
ANSWERS=$'1\nKitchen iPad, upstairs\n' A device rename
same "$RC:$(sed -n 's/^label	//p' "$DOOR/names/$(id_of "Kitchen iPad, upstairs")")" "0:Kitchen iPad, upstairs" \
  "auster device rename with no label renames the device whose number was chosen"
same "$(models "$K1")" 200 "which still works"
A device rename "kitchen ipad, UPSTAIRS" "Hall iPad"
same "$RC:$(ls "$DOOR/names" | grep -c "$(id_of "Hall iPad")")" 0:1 "and with a label, whatever its case"
A device rename "Hall iPad" $'Bad\033]0;x\a'
same "$RC" 2 "a label Auster does not take is refused"
ANSWERS=$'0\n7\nx\n' A device revoke
same "$RC:$(ls "$DOOR/devices" | wc -l | tr -d ' ')" 1:3 "a number not in the list revokes nothing"

# Revoke racing pairings
for v in V1 V2 V3 V4 V5; do eval "C_$v=\$(pair \"\$HA\" \"\$v\")"; done
door_down; door_up || bad "the front door did not start again"
( for v in V1 V2 V3 V4 V5; do A device revoke "$v"; echo "$v $RC"; done > "$DW/revoked" ) &
RP=$!
: > "$DW/fifty"
for b in 1 2 3 4 5; do
  for i in 1 2 3 4 5 6 7 8 9 10; do
    j=$(mktemp "$DW/jar.XXXXXX"); s=$(dc_pair "$(door_code "$HA" "Racer $b$i" "$(door_session)")" "$j")
    printf '%s %s %s\n' "$b$i" "$s" "$j" >> "$DW/fifty"
  done
  door_down; door_up || bad "the front door did not start again"   # its limit of 10 pairings an address
done
wait "$RP"
same "$(grep -c ' 0$' "$DW/revoked")" 5 "five revokes while fifty devices pair"
r=0; for v in V1 V2 V3 V4 V5; do eval "c=\$C_$v"; [ "$(models "$c")" = 401 ] && r=$((r + 1)); done
same "$r" 5 "each revoked device stays revoked"
w=0; while read -r name s j; do [ "$s" = 200 ] && [ "$(models "$(dc_cred "$j")")" = 200 ] && w=$((w + 1)); done < "$DW/fifty"
same "$w" 50 "and each of the fifty works"

# Accounts
A account add Robin
ROBIN=$(for f in "$DOOR"/names/a*; do [ "$(sed -n 's/^label	//p' "$f")" = Robin ] && echo "${f##*/}"; done)
same "$RC:$(sed -n 's/^kind	//p' "$DOOR/accounts/$ROBIN" 2> /dev/null)" 0:person "auster account add makes a person's account"
A account add robin
same "$RC:$(ls "$DOOR/accounts" | wc -l | tr -d ' ')" 1:3 "a label another account has, whatever its case, is refused"
A account add $'x\ty'
same "$RC" 2 "a label Auster does not take is refused"
K4=$(pair "$SAM" "Sam's iPad") K5=$(pair "$SAM" "Sam's Mac")
late=$(door_code "$SAM" - "$(door_session)")
ANSWERS=$'no\n' A account remove Sam
same "$RC:$(ls "$DOOR/accounts" | grep -c "$SAM")" 1:1 "auster account remove, answered no, removes nothing"
ANSWERS=$'yes\n' A account remove Sam
same "$RC" 0 "answered yes"
[ ! -e "$DOOR/accounts/$SAM" ] && [ ! -e "$DOOR/names/$SAM" ] && ok "it deletes the account" || bad "Sam's account is left"
same "$(grep -l "^account	$SAM$" "$DOOR"/devices/* 2> /dev/null | wc -l | tr -d ' ')" 0 "and every one of its devices' records"
same "$(models "$K3"):$(models "$K4"):$(models "$K5")" 401:401:401 "so that each is refused"
same "$(models "$K1")" 200 "while the household's are not"
same "$(dc_pair "$late" "$(mktemp "$DW/jar.XXXXXX")")" 403 "a code for it is refused after"
ANSWERS=$'yes\n' A account remove household
same "$RC" 1 "the household account is not removed"
outsays "The household account is not removed" "saying why"
ANSWERS=$'1\nyes\n' A account remove
same "$RC:$(ls "$DOOR/accounts" | grep -c "$HA")" 1:1 "nor when chosen by its number"

# Status
A status
outsays "Household (the household):" "auster status lists the household's account"
outsays "  Hall iPad: browser, paired " "with its devices"
outsays "Robin:" "and a person's account"
outsays "  no device paired" "with none"
grep -q 'Auster probe' "$DW/out" && bad "and lists the probe" || ok "passing over the probe"
done_
