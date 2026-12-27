# T197: deleted, kept and back (docs/plans/history.md, sections 5 and 8), the committed front door against the stub
# engine with its sweep each second (--history-test-limits tick=1), and `auster history restore` as the household runs
# it; the documents the shared fixture's.
# - A delete moves the file to k/ and leaves a mark in x/ that holds kind, sha256, number and the time of the deletion,
#   and no id. The change list gives `deleted` with a `name` and no `id`. A GET, a later PUT and a second DELETE of that
#   id get 410 with the mark's number; a DELETE of an id never seen gets 404.
# - A conversation and a group of the same id are deleted, kept and marked apart.
# - A document last written 40 days ago and deleted now is still kept. A kept document past its 30 days (its mark's
#   time put back 31 days, the front door started again) is removed, and its mark stays.
# - `auster history restore NAME` says how many, in the singular for one and naming only what is there, asks its yes, and on no writes nothing; on yes the documents still
#   kept, conversations and a group, are listed again with higher numbers, byte for byte, and their marks are gone.
# Mutants: T197a (the file left in c/), T197b (no mark), T197c (the mark holding the id), T197d (a kept document
# served), T197e (never removed), T197f (the age taken from the last write), T197g (no restore carried out), T197h (a
# document brought back with its old number in its file), T197i (the plural used at one), T197j (a second "(yes/no)" in
# the question), T197k (no conversations said where only a group is kept), T197l (are and them said of one).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
DOOR_MORE=(--history-test-limits tick=1)
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 2000 "$DW/out")"; fi; }
asks() { same "$(sed -n 1p "$DW/out")" "$1 [yes/no] " "$2"; }   # the whole question, as Terminal shows it
gone_file() { local n=0; while [ -e "$1" ]; do n=$((n + 1)); [ "$n" -le "${2:-60}" ] || return 1; sleep 0.1; done; }
SAM=$(person Sam)
pair_to "$SAM" "$DW/j1"; C1=$CRED; confirm "$DEV" "$SAM"
H=$DDATA/history/$SAM
ONE=01010101-1111-4111-8111-111111111111 TWO=02020202-2222-4222-8222-222222222222 BOTH=03030303-3333-4333-8333-333333333333
N1=$(hash_of "$ONE") N2=$(hash_of "$TWO") NB=$(hash_of "$BOTH")
hdoc "$ONE" 'An answer of long ago.' > "$DW/one"; hdoc "$TWO" > "$DW/two"; hdoc "$BOTH" > "$DW/bc"; hgroup "$BOTH" > "$DW/bg"
same "$(hput "$C1" c "$ONE" 0 "$DW/one")" 200 "a conversation taken"
touch -t "$(date -v-40d +%Y%m%d%H%M)" "$H/c/$N1"
same "$(hput "$C1" c "$TWO" 0 "$DW/two")" 200 "a second"
same "$(hput "$C1" g "$BOTH" 0 "$DW/bg")" 200 "a group"
same "$(hput "$C1" c "$BOTH" 0 "$DW/bc")" 200 "and a conversation of the group's id"
same "$(ans number)" 4 "  ...number 4"

# A delete
t0=$(date +%s)
same "$(hreq "$C1" DELETE "c/$ONE")" 200 "a delete"
same "$(ans number)" 5 "  ...number 5"
[ ! -e "$H/c/$N1" ] && ok "  ...the file is gone from c/" || bad "  ...the file is still in c/"
[ -f "$H/k/c-$N1" ] && ok "  ...and in k/ as c-<sha256>" || bad "  ...k/ holds: $(ls "$H/k")"
same "$(sed 1,2d "$H/k/c-$N1")" "$(cat "$DW/one")" "  ...the document as it was"
same "$(sed -n 1p "$H/x/c-$N1" 2> /dev/null)" "auster-record 1" "  ...a mark in x/, a record"
same "$(sed 1d "$H/x/c-$N1" | cut -f1 | sort | tr '\n' ' ')" "kind name number time " "  ...of four keys"
same "$(sed -n 's/^kind	//p;s/^name	//p;s/^number	//p' "$H/x/c-$N1" | tr '\n' ' ')" "c $N1 5 " "  ...kind, sha256 and number"
mt=$(sed -n 's/^time	//p' "$H/x/c-$N1")
[ "$mt" -ge "$t0" ] && [ "$mt" -le "$(date +%s)" ] && ok "  ...and the deletion's time" || bad "  ...time $mt, from $t0"
grep -rqF -- "$ONE" "$H/x" && bad "  ...the mark holds the id" || ok "  ...and no id"
same "$(hreq "$C1" GET 'changes?since=4')" 200 "the change list"
same "$(ans changes.0.kind) $(ans changes.0.name) $(ans changes.0.number) $(ans changes.0.deleted)" "c $N1 5 true" \
  "  ...gives it deleted, with its name"
same "$(ans changes.0.id)" "" "  ...and no id"
same "$(hreq "$C1" GET "c/$ONE")" 410 "a GET of it: 410"
same "$(ans error.type) $(ans error.number)" "deleted 5" "  ...deleted, with the mark's number"
same "$(hput "$C1" c "$ONE" 1 "$DW/one")" 410 "a later PUT on its old number: 410"
same "$(ans error.number)" 5 "  ...with the mark's number"
same "$(hput "$C1" c "$ONE" 0 "$DW/one")" 410 "  ...and one on 0"
same "$(hreq "$C1" DELETE "c/$ONE")" 410 "a second DELETE: 410"
same "$(ans error.number)" 5 "  ...with the mark's number"
same "$(hreq "$C1" DELETE c/04040404-4444-4444-8444-444444444444)" 404 "a DELETE of an id never seen: 404"
same "$(ans error.type)" unknown "  ...unknown"

# The same id, a group and a conversation
same "$(hreq "$C1" DELETE "g/$BOTH")" 200 "the group deleted"
same "$(ans number)" 6 "  ...number 6"
[ -f "$H/k/g-$NB" ] && [ -f "$H/x/g-$NB" ] && ok "  ...kept and marked as g-<sha256>" || bad "  ...k/: $(ls "$H/k"); x/: $(ls "$H/x")"
same "$(hreq "$C1" GET "c/$BOTH")" 200 "the conversation of its id is still served"
cmp -s "$DW/hb" "$DW/bc" && ok "  ...byte for byte" || bad "  ...it differs"
same "$(hreq "$C1" DELETE "c/$BOTH")" 200 "and deleted in its turn"
[ -f "$H/k/c-$NB" ] && [ -f "$H/k/g-$NB" ] && [ -f "$H/x/c-$NB" ] && [ -f "$H/x/g-$NB" ] && ok "  ...both kept and marked apart" ||
  bad "  ...k/: $(ls "$H/k"); x/: $(ls "$H/x")"
same "$(sed 1,2d "$H/k/g-$NB")" "$(cat "$DW/bg")" "  ...the group's kept file is the group"
same "$(hreq "$C1" DELETE "c/$TWO")" 200 "a fourth delete"
same "$(ans number)" 8 "  ...number 8"

# The days
sleep 2.5
[ -f "$H/k/c-$N1" ] && ok "after two sweeps, a document last written 40 days ago and deleted now is still kept" ||
  bad "the document last written 40 days ago is gone from k/"
[ -f "$H/k/c-$N2" ] && ok "  ...and so is another" || bad "  ...another is gone"
door_down
rec "$H/x/c-$N2" kind c name "$N2" number 8 time "$(($(date +%s) - 31 * 86400))"
door_up || { bad "the front door did not start again"; done_; }
same "$(hreq "$C1" GET state)" 200 "the front door started again"
gone_file "$H/k/c-$N2" && ok "a kept document whose deletion is 31 days old is removed" || bad "it is still kept"
[ -f "$H/x/c-$N2" ] && ok "  ...and its mark stays" || bad "  ...its mark is gone"
same "$(hreq "$C1" GET "c/$TWO")" 410 "  ...so it is still deleted"
sleep 1.5
[ -f "$H/k/c-$N1" ] && [ -f "$H/k/c-$NB" ] && [ -f "$H/k/g-$NB" ] && ok "  ...and the others are still kept" ||
  bad "  ...k/ holds: $(ls "$H/k")"

# Restore
ANSWERS=$'no\n' A history restore sam
same "$RC" 1 "auster history restore, answered no"
asks "2 conversations and 1 group of Sam's deleted in the last 30 days are still kept on this Mac. Bring them back to Sam's devices?" "  ...says how many, conversations and a group"
[ ! -e "$H/back" ] && ok "  ...and writes nothing" || bad "  ...it wrote back"
ANSWERS=$'yes\n' A history restore Sam
same "$RC" 0 "answered yes"
same "$(sed -n '1p;s/^time	[0-9]*$/time/p' "$H/back" 2> /dev/null | tr '\n' ' ')" "auster-record 1 time " "  ...it writes back, a record of its time"
gone_file "$H/back" 40 && ok "  ...which the front door unlinks within a sweep" || bad "  ...back is still there"
same "$(hreq "$C1" GET 'changes?since=8')" 200 "the change list since"
same "$(ans changes.0.kind)/$(ans changes.0.id)/$(ans changes.0.number)/$(ans changes.0.deleted) $(ans changes.1.kind)/$(ans changes.1.id)/$(ans changes.1.number) $(ans changes.2.kind)/$(ans changes.2.id)/$(ans changes.2.number) $(ans changes.3.number)" \
  "c/$ONE/9/false g/$BOTH/10 c/$BOTH/11 " "  ...the three again, in the order of their deletion, with higher numbers"
same "$(hreq "$C1" GET "c/$ONE")" 200 "the conversation is served again"
cmp -s "$DW/hb" "$DW/one" && ok "  ...byte for byte" || bad "  ...it differs"
grep -qi '^Auster-History-Number: 9' "$DW/hh" && ok "  ...with its new number" || bad "  ...headers: $(cat "$DW/hh")"
same "$(sed -n 2p "$H/c/$N1" | tr '\t' '\n' | sed -n '1,4p' | tr '\n' ' ')" "id $ONE number 9 " "  ...which its file's second line holds"
same "$(hreq "$C1" GET "g/$BOTH")" 200 "the group is served again"
cmp -s "$DW/hb" "$DW/bg" && ok "  ...byte for byte" || bad "  ...it differs"
[ ! -e "$H/x/c-$N1" ] && [ ! -e "$H/x/c-$NB" ] && [ ! -e "$H/x/g-$NB" ] && ok "their marks are gone" || bad "x/ holds: $(ls "$H/x")"
[ -z "$(ls -A "$H/k")" ] && ok "  ...and k/ is empty" || bad "  ...k/ holds: $(ls -A "$H/k")"
same "$(hreq "$C1" GET "c/$TWO")" 410 "the one removed after its days is still deleted"
same "$(hreq "$C1" GET state)" 200 "the state"
same "$(ans counter)" 11 "  ...counter 11"
door_down && door_up || { bad "the front door did not start again"; done_; }
same "$(hreq "$C1" GET 'changes?since=8')" 200 "after a restart, the change list"
same "$(ans changes.0.number) $(ans changes.1.number) $(ans changes.2.number) $(ans counter)" "9 10 11 11" "  ...is the same"
ANSWERS=$'yes\n' A history restore Sam
same "$RC" 0 "auster history restore with nothing kept"
outsays "Nothing of Sam's was deleted in the last 30 days." "  ...says so"
[ ! -e "$H/back" ] && ok "  ...and writes nothing" || bad "  ...it wrote back"

# The question's words
TWOG=05050505-5555-4555-8555-555555555555
hgroup "$TWOG" > "$DW/tg"
kept="deleted in the last 30 days"
same "$(hreq "$C1" DELETE "c/$ONE")" 200 "a conversation deleted again"
ANSWERS=$'no\n' A history restore Sam
asks "1 conversation of Sam's $kept is still kept on this Mac. Bring it back to Sam's devices?" "  ...one conversation, in the singular"
same "$(hreq "$C1" DELETE "c/$BOTH")" 200 "and the other"
ANSWERS=$'no\n' A history restore Sam
asks "2 conversations of Sam's $kept are still kept on this Mac. Bring them back to Sam's devices?" "  ...two, and no group named"
ANSWERS=$'yes\n' A history restore Sam
gone_file "$H/back" 40 && ok "  ...both brought back" || bad "  ...back is still there"
same "$(hreq "$C1" DELETE "g/$BOTH")" 200 "the group deleted again"
ANSWERS=$'no\n' A history restore Sam
asks "1 group of Sam's $kept is still kept on this Mac. Bring it back to Sam's devices?" "  ...one group alone, and no conversation named"
same "$(hput "$C1" g "$TWOG" 0 "$DW/tg"):$(hreq "$C1" DELETE "g/$TWOG"):$(hreq "$C1" DELETE "c/$ONE")" 200:200:200 "a second group taken and deleted, and a conversation"
ANSWERS=$'no\n' A history restore Sam
asks "1 conversation and 2 groups of Sam's $kept are still kept on this Mac. Bring them back to Sam's devices?" "  ...one conversation and two groups"

ANSWERS=$'yes\n' A history restore household
same "$RC" 1 "auster history restore for the household: refused"
A history restore Nobody
same "$RC" 1 "and for a name no account has"
done_
