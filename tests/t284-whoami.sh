# T284 (docs/plans/app-store.md, section 14): what /auster/v1/whoami tells a device, which the phone app's Settings show
# as they come: the committed front door against the stub engine that listens.
# - With two people on the Mac and a device of each, each device is told its own account's label, its own label and its
#   own kind, and nothing of the other's, by name or by id.
# - A device paired anew for the other person is told that person's label at once; the pairing it had leaves no label
#   behind, and its old credential is told nothing.
# Mutants: T284a (the account's label looked up by the device's id), T284b (the old device's label kept).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
IPHONE='Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X)' O_HDR="Origin: https://$DNAME:$HP"
pair_as() { # ACCOUNT LABEL JAR [BODY-END] -> status
  local b="{\"code\":\"$(door_code "$1" "$2" "$(door_session)")\"${4:-}}"
  dc /pair -o "$3.answer" -w '%{http_code}' -A "$IPHONE" -b "$3" -c "$3" -H "$O_HDR" -H 'Content-Type: application/json' -d "$b"
}
who() { dc /auster/v1/whoami -o "$DW/who" -w '%{http_code}' -H "Authorization: Bearer $1"; }   # CREDENTIAL -> status; the answer in $DW/who
told() { plutil -extract "$1" raw -o - "$DW/who" 2> /dev/null; }
A=$(door_account Ann) B=$(door_account Bob)
same "$(pair_as "$A" "Ann's iPhone" "$DW/a") $(pair_as "$B" "Bob's iPhone" "$DW/b")" "200 200" "a device of each person is paired"
a=$(dc_cred "$DW/a") b=$(dc_cred "$DW/b") da=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$(dc_cred "$DW/a")")")

same "$(who "$a")" 200 "the first device asks who it is"
same "$(told account.label)|$(told device.label)|$(told device.kind)" "Ann|Ann's iPhone|iPhone" "and is told its own person, its own label and its kind"
grep -q "Bob\|$B" "$DW/who" && bad "and something of the other person: $(cat "$DW/who")" || ok "and nothing of the other person"
same "$(who "$b")" 200 "the second asks"
same "$(told account.label)|$(told device.label)|$(told device.kind)" "Bob|Bob's iPhone|iPhone" "and is told its own"
grep -q "Ann\|$A" "$DW/who" && bad "and something of the other person: $(cat "$DW/who")" || ok "and nothing of the other person"

same "$(pair_as "$B" "Bob's old iPhone" "$DW/a" ',"replace":true')" 200 "the first device is paired anew, for the second person"
same "$(who "$(dc_cred "$DW/a")")" 200 "and asks again"
same "$(told account.label)|$(told device.label)" "Bob|Bob's old iPhone" "it is told the new person and the new label"
[ ! -e "$DOOR/names/$da" ] && ok "the label it had is gone" || bad "the label it had is still there"
same "$(who "$a")" 401 "and its old credential is refused"
grep -q "Ann" "$DW/who" && bad "with a name: $(cat "$DW/who")" || ok "with nobody's name"
done_
