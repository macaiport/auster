# T193: a stale write (docs/plans/history.md, sections 5 and 8), the committed front door against the stub engine,
# the documents the shared fixture's. A write based on an old number gets 409 `stale` with the Mac's number and
# changes nothing, and so does one based on a number above the Mac's; on the right number it is taken. Three writes,
# the front door restarted, and the fourth gets number 4: the counter is rebuilt from the files.
# Mutants: T193a (the number not compared), T193b (the counter only in memory and not rebuilt).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
door_fixture && history_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
SAM=$(person Sam)
pair_to "$SAM" "$DW/j1"; C1=$CRED; confirm "$DEV" "$SAM"
pair_to "$SAM" "$DW/j2"; C2=$CRED; confirm "$DEV" "$SAM"
ONE=0a0a0a0a-1111-4111-8111-111111111111 TWO=0b0b0b0b-2222-4222-8222-222222222222
F=$DDATA/history/$SAM/c/$(hash_of "$ONE")
hdoc "$ONE" 'The first answer.' > "$DW/a"; hdoc "$ONE" 'The second answer.' > "$DW/b"; hdoc "$ONE" 'The third answer.' > "$DW/c"
same "$(hput "$C1" c "$ONE" 0 "$DW/a")" 200 "the first write, on 0"
same "$(ans number)" 1 "  ...number 1"
before=$(cat "$F")
same "$(hput "$C2" c "$ONE" 0 "$DW/b")" 409 "another device's write on 0: refused"
same "$(ans error.type) $(ans error.number)" "stale 1" "  ...stale, with the Mac's number"
same "$(cat "$F")" "$before" "  ...and the file is as it was"
same "$(hput "$C2" c "$ONE" 7 "$DW/b")" 409 "a write on 7, above the Mac's number: refused"
same "$(ans error.type) $(ans error.number)" "stale 1" "  ...stale, with the Mac's number"
same "$(cat "$F")" "$before" "  ...and the file is as it was"
same "$(hput "$C2" c "$ONE" 1 "$DW/b")" 200 "on the right number it is taken"
same "$(ans number)" 2 "  ...number 2"
same "$(hput "$C1" c "$ONE" 1 "$DW/c")" 409 "the first device's write on its old number 1: refused"
same "$(ans error.type) $(ans error.number)" "stale 2" "  ...stale, the Mac's number 2"
same "$(hreq "$C1" GET "c/$ONE")" 200 "the Mac's document"
cmp -s "$DW/hb" "$DW/b" && ok "  ...is the second device's" || bad "  ...is not the second device's"
hdoc "$TWO" > "$DW/d"
same "$(hput "$C1" c "$TWO" 0 "$DW/d")" 200 "a third write, another conversation"
same "$(ans number)" 3 "  ...number 3"
door_down && door_up || { bad "the front door did not start again"; done_; }
same "$(hreq "$C1" GET state)" 200 "the front door restarted: the state"
same "$(ans counter)" 3 "  ...counter 3"
same "$(hput "$C1" c "$ONE" 1 "$DW/c")" 409 "after the restart a write on 1: still stale"
same "$(ans error.number)" 2 "  ...the Mac's number 2"
same "$(hput "$C1" c "$ONE" 2 "$DW/c")" 200 "the fourth write, on 2"
same "$(ans number)" 4 "  ...gets number 4"
same "$(sed -n 2p "$F" | cut -f3,4)" "number	4" "  ...which its file's second line holds"
done_
