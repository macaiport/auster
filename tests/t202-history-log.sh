# T202: the data root (docs/plans/history.md, sections 5, 6 and 8), the store's clauses that the front door holds, the
# committed front door against the stub engine, the documents the shared fixture's:
# - logs/door.log holds no id, name or text of a conversation, and no file's path: a write made to fail (its folder
#   made read-only) is answered 500 `failed` and logged with the account's id and nothing of the error's own words.
# - `unfit` answers any paired device, a household's and a waiting one among them, 204, and history/unfit keeps the
#   latest code for each; a code not on the list, free text, a second key and a body that is not JSON are refused and
#   written nowhere; a revoked device's line is gone from history/unfit at the next write.
# - A file of format 2 is answered `newer` to a GET, a PUT and a DELETE, is left out of the change list, and is left
#   as it is.
# (The clauses bash holds are t202-history-root.sh.)
# Mutants: T202b (an id logged), T202c (a failed write's path logged), T202d (any unfit text kept), T202e (a newer file
# written over), T202g (a revoked device's unfit line kept).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
door_fixture && history_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
SAM=$(person Sam)
pair_to "$SAM" "$DW/j1"; C1=$CRED; confirm "$DEV" "$SAM"
pair_to "$HA" "$DW/j2"; C2=$CRED D2=$DEV
pair_to "$SAM" "$DW/j3"; C3=$CRED D3=$DEV
H=$DDATA/history/$SAM LOG=$DDATA/logs/door.log
ONE=5a5a5a5a-1111-4111-8111-111111111111 TWO=5b5b5b5b-2222-4222-8222-222222222222 NEW=5c5c5c5c-3333-4333-8333-333333333333
WORDS='ZQ leek soup sentinel'
hdoc "$ONE" "$WORDS" > "$DW/one"; hdoc "$TWO" "$WORDS" > "$DW/two"
same "$(hput "$C1" c "$ONE" 0 "$DW/one")" 200 "a conversation taken"
same "$(hreq "$C1" GET "c/$ONE"):$(hreq "$C1" GET 'changes?since=0')" 200:200 "  ...served and listed"

# A write that fails
chmod 500 "$H/c"
same "$(hput "$C1" c "$TWO" 0 "$DW/two")" 500 "a write into a read-only c/"
same "$(ans error.type)" failed "  ...failed"
chmod 700 "$H/c"
[ -z "$(ls -A "$H/c" | grep -v "^$(hash_of "$ONE")$")" ] && ok "  ...and nothing of it is left" || bad "  ...c/ holds: $(ls -A "$H/c")"
grep -qF "a document could not be written for account $SAM" "$LOG" && ok "the log says a write failed, for the account's id" ||
  bad "the log: $(tail -n 5 "$LOG")"
for s in "$ONE" "$TWO" "$(hash_of "$ONE")" "$(hash_of "$TWO")" "$WORDS" "Soup for a cold evening" history/ .new. ermission; do
  grep -qF -- "$s" "$LOG" && bad "  ...the log holds [$s]: $(grep -F -- "$s" "$LOG" | head -n 2)" || ok "  ...the log holds no [$s]"
done

# unfit
uf=$DDATA/history/unfit
unfit() { hreq "$1" POST unfit -H 'Content-Type: application/json' -d "$2"; }
same "$(unfit "$C2" '{"code":"page"}')" 204 "unfit from a household device: 204"
same "$(sed -n 1p "$uf" 2> /dev/null)" "auster-unfit 1" "  ...history/unfit, its first line"
grep -qE "^$D2	page	[0-9]+$" "$uf" && ok "  ...a line of the device's id, the code and the time" || bad "  ...history/unfit: $(cat "$uf")"
same "$(unfit "$C3" '{"code":"start"}')" 204 "unfit from a waiting device: 204"
same "$(unfit "$C3" '{"code":"db-version"}')" 204 "  ...and again"
same "$(cut -f1,2 "$uf" | tail -n +2 | sort | tr '\n' ' ')" "$(printf '%s\n' "$D2	page" "$D3	db-version" | sort | tr '\n' ' ')" \
  "  ...the latest code for each device"
cp "$uf" "$DW/unfit.before"
for b in '{"code":"not-a-code"}' '{"code":"I could not load the soup"}' '{"code":"page","note":"free text"}' \
  '{"Code":"page"}' '["page"]' '"page"' 'page' '{"code":7}'; do
  same "$(unfit "$C3" "$b")" 400 "unfit $b: refused"
done
same "$(ans error.type)" invalid_request "  ...invalid_request"
cmp -s "$uf" "$DW/unfit.before" && ok "  ...and written nowhere" || bad "  ...history/unfit: $(cat "$uf")"
grep -rqF -e 'free text' -e 'load the soup' -e not-a-code "$DDATA/history" "$LOG" && bad "  ...the text is kept somewhere" ||
  ok "  ...its text is nowhere in history/ or the log"
rm -f "$DOOR/devices/$(hash_of "$C2")"
same "$(unfit "$C3" '{"code":"table"}')" 204 "the household device revoked, another's unfit"
grep -q "^$D2	" "$uf" && bad "  ...the revoked device's line is kept: $(cat "$uf")" || ok "  ...and the revoked device's line is gone"
grep -qE "^$D3	table	[0-9]+$" "$uf" && ok "  ...the other's is its latest" || bad "  ...history/unfit: $(cat "$uf")"

# A file of a newer format
F=$H/c/$(hash_of "$NEW")
printf 'auster-history 2\nsomething\tnew\n{"what":"a newer Auster wrote"}' > "$F"; chmod 600 "$F"; cp -p "$F" "$DW/newer"
door_down && door_up || { bad "the front door did not start again"; done_; }
hdoc "$NEW" > "$DW/new"
same "$(hreq "$C1" GET "c/$NEW")" 409 "a GET of a file of format 2: 409"
same "$(ans error.type)" newer "  ...newer"
same "$(hput "$C1" c "$NEW" 0 "$DW/new")" 409 "  ...a PUT on 0"
same "$(ans error.type)" newer "  ...newer"
same "$(hput "$C1" c "$NEW" 1 "$DW/new")" 409 "  ...and on 1"
same "$(hreq "$C1" DELETE "c/$NEW")" 409 "  ...a DELETE"
same "$(ans error.type)" newer "  ...newer"
cmp -s "$F" "$DW/newer" && ok "  ...and the file is as it was" || bad "  ...it was written over: $(head -c 200 "$F")"
[ ! -e "$H/k/c-$(hash_of "$NEW")" ] && [ ! -e "$H/x/c-$(hash_of "$NEW")" ] && ok "  ...neither kept nor marked" || bad "  ...k/ or x/ holds it"
same "$(hreq "$C1" GET 'changes?since=0')" 200 "the change list"
same "$(ans changes.0.id) $(ans changes.1.id) $(ans counter)" "$ONE  1" "  ...leaves it out"
done_
