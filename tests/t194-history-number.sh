# T194: not confirmed, and moved (docs/plans/history.md, sections 6 and 8): the committed front door against the stub
# engine, with `auster device revoke` and `auster account remove` run as the household runs them.
# - A device paired for a person: `waiting` with its `pin`, from the pairing's answer, which is in door/pins/<its id>
#   and in no record; every history path refused; a chat answered. A confirmed file that names another account
#   confirms nothing. Declined: `off` (`declined`), its pins file still there, and with the declined file taken away
#   the same number shows again. Confirmed: `on`, the pins file gone, no `pin`; with a declined file too, `off`
#   (`declined`). A person's device with no pins file, as before this release, gets one at its first state, and the
#   same at the next. The probe and a household device never get one. Revoked: its confirmed, declined, moves, moved
#   and pins files gone, and both its seen files. After each of these the device's record is byte for byte what
#   pairing wrote.
# - Moved: a household device with door/moves/<its id> naming a person's account is, at its next whoami or state, of
#   that account, `waiting` with a `pin`, and the file is in moved/; whoami names the new account. With the household's
#   id, an unknown id, a file past its end, another device's file, or a device already on a person's account, it stays
#   as it was and the file is gone. A moved device whose person's account has no record is refused; it never falls
#   back to the household's. The person's account removed with `auster account remove`: the moved device counted,
#   refused at its next request, and its five files gone.
# - POST /pair's `other-account` answer says `from` and `to` (HD18): a household device and a person's code, household
#   and person; a person's device and another person's code, person and person; a person's device and the household's
#   code, person and household; a moved device, its record still the household's, with another person's code, person
#   and person; a code with no record behind the cookie and a `was` naming a person's account that exists, gone.
# (The races of a revoke with the number and with the move, and a revoke while a write is under way, are T206's, in Go;
# the `self` clauses are mac-app.md's, T240.)
# Mutants: T194a (the paths open before the number), T194b (the file left behind), T194c (a move with no pin), T194d
# (a move to an account that is gone), T194e (the record written a second time), T194f (a move acted on past its end),
# T194g (a confirmed file for another account honoured), T194h (a moved device falling back to the household account),
# T194i (a moved device's `from` read from its record), T194j (`from` taken from `was`). "The device not looked for
# again before the rename" is T206c.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 2000 "$DW/out")"; fi; }
recsum() { shasum "$DOOR/devices/$(hash_of "$1")" | cut -c1-40; }
state() { hreq "$1" GET state > /dev/null; printf '%s %s %s' "$(ans state)" "$(ans code)$(ans pin)" "$(ans account)"; }
who() { dc /auster/v1/whoami -H "Authorization: Bearer $1" -o "$DW/hb" -w '%{http_code}'; }
again() { # JAR CODE [WAS] -> POST /pair with JAR's cookie, as the pairing page sends it (with its Origin), the limiter's
  # busy waited out: prints the status, the answer in $DW/hb
  local body="{\"code\":\"$2\"${3:+,\"was\":\"$3\"}}" i st
  for i in 1 2 3 4 5 6 7 8; do
    st=$(dc /pair -o "$DW/hb" -w '%{http_code}' -b "$1" -H 'Content-Type: application/json' -H "Origin: https://$DNAME:$HP" -d "$body")
    [ "$st" = 429 ] || break
    sleep 2
  done
  printf '%s' "$st"
}
SAM=$(person Sam) KIM=$(person Kim) LEE=$(person Lee)

# Waiting
pair_to "$SAM" "$DW/j1"; C1=$CRED D1=$DEV P1=$PIN
R1=$(recsum "$C1")
[[ $P1 =~ ^[0-9]{4}$ ]] && ok "a device paired for Sam: the pairing's answer carries a number of four digits" || bad "the pairing's answer: $(cat "$DW/j1.answer")"
same "$(sed -n 's/^pin	//p' "$DOOR/pins/$D1")" "$P1" "  ...which is in door/pins/<its id>"
grep -rqF "pin" "$DOOR/devices" "$DOOR/names" "$DOOR/accounts" "$DOOR/sessions" && bad "  ...and in a record" || ok "  ...and in no record"
same "$(state "$C1")" "waiting $P1 " "its state: waiting, with its number"
for r in "GET changes?since=0" "GET c/conv-1" "DELETE c/conv-1"; do
  same "$(hreq "$C1" ${r% *} "${r#* }")" 403 "  ...its ${r}: refused"
done
hdoc conv-1 > "$DW/a"
same "$(hput "$C1" c conv-1 0 "$DW/a"):$(ans error.type)" 403:waiting "  ...its PUT: refused, waiting"
dc_chat "$C1" > "$DW/chat"
grep -q 'data:' "$DW/chat" && ok "  ...and a chat is answered" || bad "  ...no chat answer"
same "$(recsum "$C1")" "$R1" "  ...its record is byte for byte what pairing wrote"

# Another account's confirmed file; declined; confirmed
confirm "$D1" "$KIM"
same "$(state "$C1")" "waiting $P1 " "a confirmed file naming another account confirms nothing"
rm -f "$DOOR/confirmed/$D1"
decline "$D1"
same "$(state "$C1")" "off declined " "declined: off, declined"
same "$(sed -n 's/^pin	//p' "$DOOR/pins/$D1" 2> /dev/null)" "$P1" "  ...its pins file still there"
rm -f "$DOOR/declined/$D1"
same "$(state "$C1")" "waiting $P1 " "  ...and with the declined file taken away, the same number shows again"
confirm "$D1" "$SAM"
same "$(state "$C1")" "on  $SAM" "confirmed: on, no number"
[ ! -e "$DOOR/pins/$D1" ] && ok "  ...the pins file gone" || bad "  ...the pins file stays"
decline "$D1"
same "$(state "$C1")" "off declined " "with both files there: off, declined"
same "$(recsum "$C1")" "$R1" "  ...its record still byte for byte what pairing wrote"

# A device paired before this release: no pins file
pair_to "$SAM" "$DW/j2"; C2=$CRED D2=$DEV
R2=$(recsum "$C2")
rm -f "$DOOR/pins/$D2"
st=$(state "$C2")
case "$st" in "waiting "[0-9][0-9][0-9][0-9]" ") ok "a person's device with no pins file gets one at its first state" ;; *) bad "its state: [$st]" ;; esac
P2=$(sed -n 's/^pin	//p' "$DOOR/pins/$D2" 2> /dev/null)
same "$st" "waiting $P2 " "  ...written in door/pins/<its id>"
same "$(state "$C2")" "waiting $P2 " "  ...and the same number at the next"
same "$(recsum "$C2")" "$R2" "  ...its record unchanged"

# The probe, a household device
same "$(state "$PROBE")" "off household " "the probe: off, household"
[ ! -e "$DOOR/pins/$PD" ] && ok "  ...it never gets a number" || bad "  ...it has one"
pair_to "$HA" "$DW/j3"; C3=$CRED D3=$DEV
R3=$(recsum "$C3")
[ -z "$PIN" ] && [ ! -e "$DOOR/pins/$D3" ] && ok "a household device gets no number at pairing" || bad "a household device: pin [$PIN]"
same "$(state "$C3")" "off household " "  ...nor at its state"
[ ! -e "$DOOR/pins/$D3" ] && ok "  ...no pins file" || bad "  ...a pins file"

# Revoked
rec "$DOOR/moves/$D2" account "$SAM" end 9999999999; rec "$DOOR/moved/$D2" account "$SAM"
confirm "$D2" "$SAM"; decline "$D2"
rec "$DDATA/history/$SAM/seen/$D2" day 2026-12-20
rec "$DOOR/names/$D2" label "Phone two"
A device revoke "Phone two"
same "$RC" 0 "auster device revoke"
for s in confirmed declined moves moved pins seen; do
  [ ! -e "$DOOR/$s/$D2" ] && ok "  ...its door/$s file gone" || bad "  ...its door/$s file stays"
done
[ ! -e "$DDATA/history/$SAM/seen/$D2" ] && ok "  ...and its seen file in Sam's history" || bad "  ...its seen file in Sam's history stays"
same "$(hreq "$C2" GET state)" 401 "  ...and it is refused"

# Moved
rec "$DOOR/moves/$D3" account "$SAM" end $(( $(date +%s) + 600 ))
same "$(who "$C3")" 200 "a household device with a moves file naming Sam's account: its whoami"
same "$(ans account.id)" "$SAM" "  ...names Sam's account"
[ ! -e "$DOOR/moves/$D3" ] && [ -f "$DOOR/moved/$D3" ] && ok "  ...the file is in moved/" || bad "  ...moves/: $(ls "$DOOR/moves") moved/: $(ls "$DOOR/moved")"
P3=$(sed -n 's/^pin	//p' "$DOOR/pins/$D3" 2> /dev/null)
[[ $P3 =~ ^[0-9]{4}$ ]] && ok "  ...and it has a number" || bad "  ...no number"
same "$(state "$C3")" "waiting $P3 " "  ...its state: waiting, with that number"
same "$(recsum "$C3")" "$R3" "  ...its record is byte for byte what pairing wrote"
confirm "$D3" "$SAM"
same "$(state "$C3")" "on  $SAM" "  ...confirmed for Sam's account: on"
pair_to "$HA" "$DW/j4"; C4=$CRED D4=$DEV
rec "$DOOR/moves/$D4" account "$SAM" end $(( $(date +%s) + 600 ))
st=$(state "$C4")
case "$st" in "waiting "[0-9][0-9][0-9][0-9]" ") ok "another, moved at its state: waiting, with a number" ;; *) bad "its state: [$st]" ;; esac
[ -f "$DOOR/moved/$D4" ] && ok "  ...the file in moved/" || bad "  ...not moved"

# Moves that are not taken
mv_case() { # LABEL ACCOUNT END [DEVICE-OF-FILE] -> a fresh household device, the moves file, its state and whoami
  pair_to "$HA" "$(mktemp "$DW/jm.XXXXXX")"; local c=$CRED d=$DEV f=${4:-$DEV} r
  r=$(recsum "$c")
  rec "$DOOR/moves/$f" account "$2" end "$3"
  same "$(state "$c")" "off household " "$1: the device stays the household's"
  same "$(who "$c") $(ans account.id)" "200 $HA" "  ...whoami names the household"
  [ ! -e "$DOOR/moved/$d" ] && [ ! -e "$DOOR/pins/$d" ] && ok "  ...nothing in moved/ or pins/" || bad "  ...moved/: $(ls "$DOOR/moved")"
  if [ "$f" = "$d" ]; then [ ! -e "$DOOR/moves/$f" ] && ok "  ...and the file is gone" || bad "  ...the file stays"; fi
  same "$(recsum "$c")" "$r" "  ...its record unchanged"
}
later=$(( $(date +%s) + 600 ))
mv_case "a move to the household's id" "$HA" "$later"
mv_case "a move to an unknown id" asixsixsixsix "$later"
mv_case "a move past its end" "$SAM" $(( $(date +%s) - 1 ))
mv_case "another device's file" "$SAM" "$later" dotherdevice2
pair_to "$KIM" "$DW/jk"; CK=$CRED DK=$DEV; confirm "$DK" "$KIM"
rec "$DOOR/moves/$DK" account "$SAM" end "$later"
same "$(state "$CK")" "on  $KIM" "a device already on a person's account stays on it"
[ ! -e "$DOOR/moves/$DK" ] && [ ! -e "$DOOR/moved/$DK" ] && ok "  ...and its file is gone" || bad "  ...its file stays"

# POST /pair's from and to
same "$(again "$DW/j4" "$(door_code "$KIM" - "$(door_session)")")" 409 "a moved device (its record the household's) with Kim's code: other-account"
same "$(ans from) $(ans to)" "person person" "  ...from person, to person"
same "$(again "$DW/jk" "$(door_code "$HA" - "$(door_session)")")" 409 "a person's device with the household's code"
same "$(ans from) $(ans to)" "person household" "  ...from person, to household"
same "$(again "$DW/j1" "$(door_code "$KIM" - "$(door_session)")")" 409 "a person's device with another person's code"
same "$(ans from) $(ans to)" "person person" "  ...from person, to person"
pair_to "$HA" "$DW/j5"; C5=$CRED D5=$DEV
same "$(again "$DW/j5" "$(door_code "$KIM" - "$(door_session)")")" 409 "a household device with a person's code"
same "$(ans from) $(ans to)" "household person" "  ...from household, to person"
rec "$DOOR/names/$D5" label "Hall five"
A device revoke "Hall five"
same "$(again "$DW/j5" "$(door_code "$HA" - "$(door_session)")" "$KIM")" 409 "a code with no record behind the cookie, and a was naming Kim's account"
same "$(ans from) $(ans to)" "gone household" "  ...from gone"

# A moved device whose account has no record
pair_to "$HA" "$DW/j6"; C6=$CRED D6=$DEV
rec "$DOOR/moves/$D6" account "$LEE" end "$later"
same "$(who "$C6") $(ans account.id)" "200 $LEE" "a device moved to Lee"
mv "$DOOR/accounts/$LEE" "$DW/lee"
same "$(who "$C6")" 401 "  ...Lee's account record gone: refused, not taken back by the household"
same "$(hreq "$C6" GET state)" 401 "  ...at its state too"
mv "$DW/lee" "$DOOR/accounts/$LEE"

# Sam's account removed
ANSWERS=$'yes\n' A account remove Sam
same "$RC" 0 "Sam's account removed"
outsays "Its 3 paired devices are refused from their next request" "  ...auster account remove counted the moved devices with Sam's own"
same "$(who "$C3")" 401 "  ...the moved device is refused at its next request"
for s in confirmed declined moves moved pins; do
  [ ! -e "$DOOR/$s/$D3" ] && ok "  ...its $s file gone" || bad "  ...its $s file stays"
done
done_
