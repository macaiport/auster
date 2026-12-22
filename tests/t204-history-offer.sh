# T204 (its clause on `auster account add`): history set aside, then offered back by name (docs/plans/history.md,
# section 5, "A Mac whose door/ was made anew"; HD19), against the committed front door and the stub engine, the test
# client with /usr/bin/curl.
# - A person's account whose confirmed device put two conversations and a group and deleted one; its account then gone
#   from door/ (as from a door/ made anew), and the update's step run (au_history_prepare): its folder is in
#   history/restored/. `auster account add` with that label in other case: the offer, with the name and the day of the
#   newest file in c/; on yes the folder is the new account's, the same folder whole (each document byte for byte, by
#   its own inode), its seen/ empty, its name the new label, and nothing of it left in restored/. A device paired and
#   confirmed for it lists every document, the deleted one as deleted, and gets each byte for byte.
# - Two folders set aside under one label: the newest is offered, by its day; on no the account gets an empty folder,
#   both stay whole, and Terminal names the newest's folder.
# - An account that cannot be made after the yes (door/accounts made read-only): nothing is made, and the folder is
#   back in history/restored/, the same folder, every document byte for byte.
# (The answers other than yes, and `auster pair`'s two ways to it, are T195's, t195-history-offer.sh.)
# Mutants: T204j (an account that cannot be made deletes the folder it was given), T204k (the given folder's seen/
# kept), T204l (the first folder offered, not the newest), T204m (the restored folder's marks dropped, so that a
# deleted conversation shows again: phone/test's row "The Mac went back" names it, where the device arrives empty
# and cannot show it).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 2000 "$DW/out")"; fi; }
id_of() { local f; for f in "$DOOR"/names/a*; do [ "$(sed -n 's/^label	//p' "$f")" = "$1" ] && echo "${f##*/}"; done; }
HI=$DDATA/history
listing() { /usr/bin/perl -MJSON::PP -e 'local $/; my $j = decode_json(<STDIN>);
  print join " ", sort map { "$_->{kind}/" . ($_->{deleted} ? "$_->{name}/deleted" : "$_->{id}/kept") } @{$j->{changes}}' < "$DW/hb"; }
prepare() { ( HOME=$DH; . "$ROOT/common/auster"; au_identity && au_history_prepare "$DOOR" 0 ); }   # the update's step, door/ whole
docs() { # DIR -> every file but seen/'s and the name, byte for byte and by its inode, and the folder's own inode
  (cd "$1" && find . -type f ! -path './seen/*' ! -name name -exec stat -f '%i %N' {} + | sort -k 2 &&
    find . -type f ! -path './seen/*' ! -name name -exec shasum -a 256 {} + | sort -k 2 && stat -f '%i' .)
}
plant() { # ID LABEL DAY -> history/restored/ID/ as the update leaves a folder: a conversation of DAY, a seen file, a name
  local h=$HI/restored/$1
  mkdir -p -m 700 "$HI/restored"; mkdir -m 700 "$h" "$h/c" "$h/g" "$h/x" "$h/k" "$h/seen"
  hdoc "00000000-1111-4111-8111-${1:1:12}" > "$h/c/$(hash_of "c-$1")"
  chmod 600 "$h/c/"*; touch -t "${3}1200" "$h/c/"*
  rec "$h/seen/dgonegonegone" day 2026-12-01
  rec "$h/name" label "$2"
}

# --- a person's account, its documents, and the account gone from door/
OLD=$(person Sam); rec "$HI/$OLD/name" label Sam   # as `auster account add` and the update write it
pair_to "$OLD" "$DW/j1"; C1=$CRED D1=$DEV
confirm "$D1" "$OLD"
ONE=11111111-2222-4333-8444-555555555555 TWO=22222222-3333-4444-8555-666666666666 GRP=66666666-7777-4888-8999-aaaaaaaaaaaa
hdoc "$ONE" > "$DW/d1"; hdoc "$TWO" "Another answer." > "$DW/d2"; hgroup "$GRP" > "$DW/g1"
same "$(hput "$C1" c "$ONE" 0 "$DW/d1") $(hput "$C1" c "$TWO" 0 "$DW/d2") $(hput "$C1" g "$GRP" 0 "$DW/g1")" "200 200 200" \
  "Sam's device puts two conversations and a group"
same "$(hreq "$C1" DELETE "c/$TWO")" 200 "  ...and deletes one"
same "$(hreq "$C1" GET 'changes?since=0')" 200 "  ...and lists them"
want=$(listing)
same "$want" "c/$ONE/kept c/$(hash_of "$TWO")/deleted g/$GRP/kept" "  ...the deleted one as deleted"
[ -n "$(ls "$HI/$OLD/seen")" ] && ok "  ...and its folder has a seen file" || bad "  ...no seen file"
touch -t 202612101200 "$HI/$OLD/c/"*; touch -t 202612181200 "$HI/$OLD/c/$(hash_of "$ONE")"
rm -f "$DOOR/accounts/$OLD" "$DOOR/names/$OLD" "$DOOR/devices/$(hash_of "$C1")" "$DOOR/confirmed/$D1" "$DOOR/names/$D1"
prepare
[ ! -e "$HI/$OLD" ] && [ -d "$HI/restored/$OLD" ] && ok "its account gone from door/, the update's step sets its folder aside" ||
  bad "not set aside: $(ls -A "$HI" "$HI/restored" 2>&1)"
before=$(docs "$HI/restored/$OLD")

# --- auster account add sam: the offer, yes
ANSWERS=$'yes\n' A account add sam
same "$RC" 0 "auster account add sam, the offer answered yes: 0"
outsays "Conversations kept under the name Sam are on this Mac from an earlier account, last added to on 2026-12-18. Give them to this account? Whoever uses sam's devices will then see them. [yes/no]" \
  "  ...the offer, with the name as kept and the day of the newest conversation"
NEW=$(id_of sam)
[ ! -e "$HI/restored/$OLD" ] && ok "  ...nothing of it left in history/restored/" || bad "  ...still in restored/"
same "$(docs "$HI/$NEW" 2>&1)" "$before" "  ...the same folder is the new account's, whole: each document byte for byte, by its own inode"
same "$(ls -A "$HI/$NEW/seen" 2>&1)" "" "  ...its seen/ empty"
same "$(cat "$HI/$NEW/name")" $'auster-record 1\nlabel\tsam' "  ...its name the new label"
for s in c g x k seen; do [ -d "$HI/$NEW/$s" ] || bad "  ...no $s/"; done
pair_to "$NEW" "$DW/j2"; C2=$CRED; confirm "$DEV" "$NEW"
same "$(hreq "$C2" GET 'changes?since=0')" 200 "a device paired and confirmed for sam lists"
same "$(listing)" "$want" "  ...every document, the deleted one still deleted"
same "$(hreq "$C2" GET "c/$ONE")" 200 "  ...and gets the conversation"
cmp -s "$DW/hb" "$DW/d1" && ok "    ...byte for byte" || bad "    ...it differs"
same "$(hreq "$C2" GET "g/$GRP")" 200 "  ...and the group"
cmp -s "$DW/hb" "$DW/g1" && ok "    ...byte for byte" || bad "    ...it differs"

# --- two folders under one label: the newest offered; no
K1=akitkitkitki2 K2=akitkitkitki3
plant "$K1" Kit 20261210; plant "$K2" Kit 20261215
b1=$(docs "$HI/restored/$K1"; cat "$HI/restored/$K1/name"; ls "$HI/restored/$K1/seen") b2=$(docs "$HI/restored/$K2"; cat "$HI/restored/$K2/name"; ls "$HI/restored/$K2/seen")
ANSWERS=$'no\n' A account add Kit
same "$RC" 0 "two folders set aside under Kit, auster account add Kit answered no: 0"
outsays "from an earlier account, last added to on 2026-12-15. Give them" "  ...the newest offered, by its day"
outsays "They stay on this Mac, in history/restored/$K2. Delete that folder in Finder to remove them." "  ...Terminal names the newest's folder"
KIT=$(id_of Kit)
same "$(ls -A "$HI/$KIT/c" 2>&1)" "" "  ...the account's folder is empty"
same "$(docs "$HI/restored/$K1"; cat "$HI/restored/$K1/name"; ls "$HI/restored/$K1/seen"):$(docs "$HI/restored/$K2"; cat "$HI/restored/$K2/name"; ls "$HI/restored/$K2/seen")" "$b1:$b2" \
  "  ...and both stay whole in history/restored/"

# --- an account that cannot be made after the yes
AN=aannannannan2
plant "$AN" Ann 20261212
b=$(docs "$HI/restored/$AN"; cat "$HI/restored/$AN/name") n0=$(ls "$HI" | tr '\n' ' ')
chmod 500 "$DOOR/accounts"
ANSWERS=$'yes\n' A account add Ann
chmod 700 "$DOOR/accounts"
same "$RC" 1 "door/accounts read-only, auster account add Ann answered yes: 1"
outsays "The account could not be made, so nothing was changed." "  ...saying so"
same "$(docs "$HI/restored/$AN" 2>&1; cat "$HI/restored/$AN/name" 2>&1)" "$b" "  ...the folder is back in history/restored/, the same folder, whole"
same "$(ls "$HI" | tr '\n' ' ')" "$n0" "  ...and no folder is left in history/"
[ -z "$(id_of Ann | while read -r a; do [ -e "$DOOR/accounts/$a" ] && echo "$a"; done)" ] && ok "  ...and no account Ann" ||
  bad "  ...an account Ann"
done_
