# T192: by account (docs/plans/history.md, sections 5 and 8), the committed front door against the stub engine, the
# test client with /usr/bin/curl, the documents the shared fixture's (tests/fixtures/history/):
# - Two confirmed devices of one person's account and one of another's: a document the first puts, the second lists
#   and gets byte for byte, for c/ and for g/, each answer with its three headers.
# - The third lists nothing; its GET, its PUT on the first's number, its DELETE and its `changes` for those ids are
#   refused, with ?account= naming the first's account too, and the first's files are untouched.
# - A PUT with the cookie and no Origin is refused, as from another site; with the listener's own Origin it is taken.
# - A household device gets `off` (`household`), with the store's id and no account, and every path refused so.
# - On the loopback listener no history path answers, for a network device and for one paired there.
# - With the stub engine stopped, a PUT and `changes` still answer.
# Mutants: T192a (the store keyed by device), T192b (the account taken from the request), T192c (the paths on both
# listeners), T192d (a household device served), T192e (the history paths refused while the engine is away).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
door_fixture && history_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
SAM=$(person Sam) KIM=$(person Kim)
pair_to "$SAM" "$DW/j1"; C1=$CRED D1=$DEV
pair_to "$SAM" "$DW/j2"; C2=$CRED D2=$DEV
pair_to "$KIM" "$DW/j3"; C3=$CRED D3=$DEV
pair_to "$HA" "$DW/jh"; CH=$CRED
[ -n "$C1" ] && [ -n "$C2" ] && [ -n "$C3" ] && [ -n "$CH" ] && ok "four devices paired" || { bad "pairing failed"; done_; }
confirm "$D1" "$SAM"; confirm "$D2" "$SAM"; confirm "$D3" "$KIM"
CONV=11111111-2222-4333-8444-555555555555 GRP=66666666-7777-4888-8999-aaaaaaaaaaaa

same "$(hreq "$C1" GET state)" 200 "a confirmed device's state"
same "$(ans state) $(ans account) $(ans counter) $(ans id)" "on $SAM 0 $HID" "  ...on, its account, counter 0, the store's id"

hdoc "$CONV" > "$DW/d1"; hgroup "$GRP" > "$DW/g1"
same "$(hput "$C1" c "$CONV" 0 "$DW/d1")" 200 "the first device puts the fixture's conversation"
same "$(ans number)" 1 "  ...number 1"
same "$(hput "$C1" g "$GRP" 0 "$DW/g1")" 200 "and its group"
same "$(ans number)" 2 "  ...number 2"
same "$(hreq "$C2" GET 'changes?since=0')" 200 "the second lists the changes"
same "$(ans counter) $(ans changes.0.kind)/$(ans changes.0.id)/$(ans changes.0.number)/$(ans changes.0.deleted) $(ans changes.1.kind)/$(ans changes.1.id)/$(ans changes.1.number)" \
  "2 c/$CONV/1/false g/$GRP/2" "  ...both, with their ids and numbers, in order"
same "$(ans changes.0.name) $(ans changes.1.name)" "$(hash_of "$CONV") $(hash_of "$GRP")" "  ...each with its name, the sha256 of its id"
same "$(hreq "$C2" GET 'changes?since=1')" 200 "  ...and since 1"
same "$(ans changes.0.id) $(ans changes.1.id)" "$GRP " "  ...the group alone"
same "$(hreq "$C2" GET "c/$CONV")" 200 "the second gets the conversation"
cmp -s "$DW/hb" "$DW/d1" && ok "  ...byte for byte" || bad "  ...it differs: $(head -c 200 "$DW/hb")"
grep -qi '^Auster-History-Number: 1' "$DW/hh" && ok "  ...with Auster-History-Number" || bad "  ...headers: $(cat "$DW/hh")"
for h in 'Content-Type: application/json' 'X-Content-Type-Options: nosniff' 'Cache-Control: no-store'; do
  grep -qi "^$h" "$DW/hh" && ok "  ...$h" || bad "  ...no $h"
done
same "$(hreq "$C2" GET "g/$GRP")" 200 "the second gets the group"
cmp -s "$DW/hb" "$DW/g1" && ok "  ...byte for byte" || bad "  ...it differs"
same "$(hreq "$C2" GET 'changes?since=0')" 200 "a list's answer"
for h in 'Content-Type: application/json' 'X-Content-Type-Options: nosniff' 'Cache-Control: no-store'; do
  grep -qi "^$h" "$DW/hh" && ok "  ...$h" || bad "  ...no $h"
done
same "$(hreq "$C2" GET "c/$GRP")" 404 "a conversation by the group's id is another document: unknown"
same "$(hreq "$C1" GET state)" 200 "the state again"
same "$(ans counter)" 2 "  ...the counter is 2"

# Another account
same "$(hreq "$C3" GET 'changes?since=0')" 200 "the other account's device lists"
same "$(ans counter) $(ans changes)" "0 []" "  ...nothing"
snap() { ls -l "$DDATA/history/$SAM/c" "$DDATA/history/$SAM/g" "$DDATA/history/$SAM/x" "$DDATA/history/$SAM/k"; cat "$DDATA/history/$SAM"/c/* "$DDATA/history/$SAM"/g/*; }
before=$(snap)
for k in "c/$CONV" "g/$GRP"; do
  same "$(hreq "$C3" GET "$k")" 404 "its GET of ${k%%/*}/: unknown"
  same "$(ans error.type)" unknown "  ...as unknown"
  same "$(hreq "$C3" GET "$k?account=$SAM")" 404 "  ...and with ?account= naming the first's account"
  same "$(hreq "$C3" DELETE "$k")" 404 "  ...its DELETE"
  same "$(hreq "$C3" DELETE "$k?account=$SAM")" 404 "  ...with ?account="
done
same "$(hput "$C3" c "$CONV" 1 "$DW/d1")" 404 "  ...its PUT of the conversation on the first's number"
same "$(hput "$C3" g "$GRP" 2 "$DW/g1")" 404 "  ...and of the group"
same "$(hput "$C3" c "$CONV?account=$SAM" 1 "$DW/d1")" 404 "  ...with ?account="
same "$(hreq "$C3" GET "changes?since=0&account=$SAM")" 200 "  ...its changes with ?account="
same "$(ans changes)" "[]" "  ...still nothing"
same "$(snap)" "$before" "the first account's files are untouched"
[ -z "$(find "$DDATA/history/$KIM/c" "$DDATA/history/$KIM/g" "$DDATA/history/$KIM/x" "$DDATA/history/$KIM/k" -type f)" ] && ok "and the other account holds nothing" ||
  bad "the other account holds: $(ls -R "$DDATA/history/$KIM")"

# The cookie and no Origin
hdoc "$CONV" 'A second answer.' > "$DW/d2"
same "$(dc "/auster/v1/history/c/$CONV" -X PUT -b "$DW/j1" -H 'Content-Type: application/json' -H 'Auster-History-Base: 1' \
  -H "Auster-History-Page: $HP_PAGE" -H 'Auster-History-Db: 20' --data-binary "@$DW/d2" -o "$DW/hb" -w '%{http_code}')" 403 \
  "a PUT with the cookie and no Origin: refused"
same "$(ans error.type)" another_site "  ...as from another site"
same "$(snap)" "$before" "  ...and nothing written"
same "$(dc "/auster/v1/history/c/$CONV" -X PUT -b "$DW/j1" -H "Origin: https://$DNAME:$HP" -H 'Content-Type: application/json' \
  -H 'Auster-History-Base: 1' -H "Auster-History-Page: $HP_PAGE" -H 'Auster-History-Db: 20' --data-binary "@$DW/d2" -o "$DW/hb" \
  -w '%{http_code}')" 200 "with the listener's own Origin it is taken"
same "$(ans number)" 3 "  ...number 3"

# The household
before=$(snap)
same "$(hreq "$CH" GET state)" 200 "a household device's state"
same "$(ans state) $(ans code) $(ans id)" "off household $HID" "  ...off, household, with the store's id"
[ -z "$(ans account)$(ans counter)$(ans pin)" ] && ok "  ...and no account, counter or number" ||
  bad "  ...account [$(ans account)] counter [$(ans counter)] pin [$(ans pin)]"
for r in "GET changes?since=0" "GET c/$CONV" "DELETE c/$CONV" "GET g/$GRP" "DELETE g/$GRP"; do
  same "$(hreq "$CH" ${r% *} "${r#* }")" 403 "the household device's ${r%% *} ${r#* }: refused"
  same "$(ans error.type)" household "  ...household"
done
same "$(hput "$CH" c "$CONV" 3 "$DW/d1")" 403 "  ...and its PUT"
same "$(ans error.type)" household "  ...household"
same "$(snap)" "$before" "  ...the files as they were"

# The loopback listener
for r in state 'changes?since=0' "c/$CONV"; do
  same "$(dc_local "/auster/v1/history/$r" -H "Authorization: Bearer $C1" -o "$DW/hb" -w '%{http_code}')" 401 \
    "on the loopback listener a network device's $r is not answered"
done
lc=$(door_code "$SAM" - -)
same "$(dc_local /pair -o /dev/null -w '%{http_code}' -c "$DW/jl" -H 'Content-Type: application/json' -d "{\"code\":\"$lc\"}")" 200 \
  "a device paired on the loopback listener"
CL=$(awk -F'\t' '$6 == "auster-local" { print $7 }' "$DW/jl" | tail -n 1)
DL=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$CL")"); confirm "$DL" "$SAM"
for r in state 'changes?since=0' "c/$CONV"; do
  same "$(dc_local "/auster/v1/history/$r" -b "$DW/jl" -o "$DW/hb" -w '%{http_code}')" 401 "  ...its $r: not answered"
done

# The engine away
engine_down
same "$(hput "$C2" c "$CONV" 3 "$DW/d1")" 200 "with the stub engine stopped, a PUT is taken"
same "$(ans number)" 4 "  ...number 4"
same "$(hreq "$C1" GET 'changes?since=3')" 200 "  ...and changes answer"
same "$(ans changes.0.id) $(ans changes.0.number)" "$CONV 4" "  ...with it"
done_
