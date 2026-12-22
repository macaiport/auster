# T204: what the update and the install do (docs/plans/history.md, sections 5, 5a, 6, 7 item 9, and 8).
# - A first install makes door/'s five new folders, mode 0700, and history/, mode 0700, with history/id, a record whose
#   id is a minted `h` id; no account folder (the household's account has none) and no history/restored/.
# - From a door/ as v0.2.0 made it (none of door/'s five, no history/), with a person's paired device, an update whose
#   programs change, answered yes: tls/root.crt, accounts/ and devices/ byte for byte and the device still paired;
#   door/'s five made, mode 0700, and no device confirmed; history/, its id, and the person's folder with its five,
#   mode 0700, and its `name`, a record whose label is the account's; none for the household; section 5a's words,
#   once.
# - An update with door/ whole: a folder whose account has no record goes into history/restored/ whole (every file
#   byte for byte and by its own inode, so by rename and not by copy), the person's stays as it was, history/id stays,
#   and section 5a's words are not said again.
# - door/ deleted whole with history/ kept, and the update's step run (a restored Mac, T289's way): every account folder
#   is in history/restored/, with its name and documents, byte for byte and by its own inode; none is left in
#   history/; history/id is another; `auster status` says section 5's sentence, with the three names.
# - A stop part way: three account folders, door/ deleted, the second one's mode 0500 so that it cannot be renamed:
#   the update stops (exit 3) saying why, and each folder is whole in one place, history/ or history/restored/, byte
#   for byte, with history/id as it was; the mode put back, the next update moves the rest, exit 0, and writes another
#   id.
# - Time Machine is never asked to leave out history/ (HD5), nor the data root that holds it.
# (The rest of `auster status`'s words are T196's; the offer once an account is made again is t204-history-offer.sh's.)
# Mutants: T204a (a device confirmed by the update), T204b (no folder made), T204c (the new folders added to
# AU_DOOR_DIRS), T204d (`history/id` kept when `door/` is new), T204e (a folder moved whose account has its record),
# T204f (a restored folder's `name` lost in the move), T204g (a folder set aside by a copy and a delete), T204h (a
# folder that cannot be moved deleted), T204i (section 5a's words at every update that prepares door/).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
D=$DATA/door HI=$DATA/history
RE_ID='^auster-record 1
id	h[a-z2-7]{12}$'
WORDS="Conversations now carry between a person's devices. Devices paired for the household stay as they are: each keeps its own. To give someone their own, type \`auster pair\` and their name here, once for each of their devices. Each shared device now says so in a line at its top."
for s in confirmed declined moves moved pins; do
  [ -d "$D/$s" ] && [ "$(stat -f %Lp "$D/$s")" = 700 ] && ok "a first install makes door/$s, mode 0700" || bad "a first install: no door/$s"
done
[ -d "$HI" ] && [ "$(stat -f %Lp "$HI")" = 700 ] && ok "a first install makes history/, mode 0700" || bad "a first install: no history/"
[[ $(cat "$HI/id" 2> /dev/null) =~ $RE_ID ]] && same "$(stat -f %Lp "$HI/id")" 600 "  ...and history/id, a minted h id, mode 0600" ||
  bad "  ...history/id: [$(cat "$HI/id" 2>&1)]"
same "$(ls -A "$HI")" id "  ...and nothing else in it: no account folder, no restored/"
release() { # VERSION COMMIT -> release names COMMIT, its programs changed (T162's way)
  release_at "$1" "$2"; T="$FX/tree-src-$2" TC=$2
  printf '# a change in %s\n' "$1" >> "$T/common/auster"
  tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"
}
inodes() { (cd "$1" && find . -exec stat -f '%i %N' {} + | sort -k 2); }   # DIR -> every path's inode, by path
whole() { snapshot "$1"; inodes "$1"; }   # DIR -> its files byte for byte, and which they are
plant() { # ID LABEL -> history/ID/ as the store and `auster account add` leave it: a conversation, a kept one with its
  # mark, a device's seen file, and the name
  local h=$HI/$1 n
  mkdir -m 700 "$h" "$h/c" "$h/g" "$h/x" "$h/k" "$h/seen"
  n=$(printf 'c-%s' "$1" | shasum -a 256 | cut -c1-64)
  printf 'auster-history 1\nid\tc-%s\tnumber\t1\n{"conv":{"id":"c-%s"},"messages":[]}' "$1" "$1" > "$h/c/$n"
  printf 'auster-history 1\nid\tk-%s\tnumber\t2\n{"conv":{"id":"k-%s"},"messages":[]}' "$1" "$1" > "$h/k/c-$n"
  rec "$h/x/c-$n" kind c name "$n" number 3 time 1797100000
  rec "$h/seen/dseenseenseen" day 2026-12-20
  rec "$h/name" label "$2"
  chmod 600 "$h"/c/* "$h"/k/*
}

# --- door/ as v0.2.0 made it, with a person's account and its paired device, and no history/
for s in confirmed declined moves moved pins; do rmdir "$D/$s"; done
rm -rf "$HI"
rec() { local f=$1 t="$1.t$$"; shift; { echo 'auster-record 1'; while [ $# -ge 2 ]; do printf '%s\t%s\n' "$1" "$2"; shift 2; done; } > "$t" && chmod 600 "$t" && mv -f "$t" "$f"; }
PA=asamsamsamsam PDEV=dsamphoneone2 PC=$(printf 'p%.0s' $(seq 64) | tr p a)
PH=$(printf '%s' "$PC" | shasum -a 256 | cut -c1-64)
HH=$(grep -lx 'kind	household' "$D"/accounts/a* | head -n 1); HH=${HH##*/}
rec "$D/accounts/$PA" kind person; rec "$D/names/$PA" label Sam
rec "$D/devices/$PH" id "$PDEV" account "$PA" kind browser paired 2026-12-18 probe 0 reach network
rec "$D/names/$PDEV" label "Sam's iPhone"
before=$(snapshot "$D/accounts"; snapshot "$D/devices"; shasum "$D/tls/root.crt")
release v0.3.0 "$COMMIT2"
update_run $'yes\n'
same "$RC" 0 "an update whose programs change, from v0.2.0's door/, answered yes: exit 0"
[ "$RC" = 0 ] || tail -n 20 "$W/out"
same "$(snapshot "$D/accounts"; snapshot "$D/devices"; shasum "$D/tls/root.crt")" "$before" \
  "  ...tls/root.crt, accounts/ and devices/ are byte for byte as before"
for s in confirmed declined moves moved pins; do
  [ -d "$D/$s" ] && [ "$(stat -f %Lp "$D/$s")" = 700 ] && ok "  ...door/$s made, mode 0700" || bad "  ...no door/$s"
done
[ -z "$(ls -A "$D/confirmed" 2> /dev/null)" ] && [ -z "$(ls -A "$D/pins" 2> /dev/null)" ] && ok "  ...and no device confirmed" ||
  bad "  ...confirmed/: $(ls -A "$D/confirmed") pins/: $(ls -A "$D/pins")"
[ -d "$HI" ] && [ "$(stat -f %Lp "$HI")" = 700 ] && [[ $(cat "$HI/id" 2> /dev/null) =~ $RE_ID ]] &&
  ok "  ...history/ made, mode 0700, with its id" || bad "  ...history/: $(ls -lA "$HI" 2>&1)"
for s in "" /c /g /x /k /seen; do
  [ -d "$HI/$PA$s" ] && [ "$(stat -f %Lp "$HI/$PA$s")" = 700 ] && ok "  ...Sam's history/<id>$s, mode 0700" || bad "  ...no history/<Sam>$s"
done
same "$(cat "$HI/$PA/name" 2>&1)" $'auster-record 1\nlabel\tSam' "  ...and its name, a record of Sam's label"
same "$(ls -A "$HI" | tr '\n' ' ')" "$PA id " "  ...nothing for the household's account ($HH), and no restored/"
same "$(grep -cF -- "$WORDS" "$W/out")" 1 "  ...and it says section 5a's words, once"
auster status
grep -qF "Sam's iPhone" "$W/out" && ok "  ...the device is still paired: auster status lists it" || bad "  ...status: $(cat "$W/out")"

# --- an update with door/ whole: a folder whose account has no record set aside; the others stay; the id stays
OA=aorphanorphan
plant "$OA" "Old Ann"
n=$(printf 'c-%s' "$PA" | shasum -a 256 | cut -c1-64)
printf 'auster-history 1\nid\tc-sam\tnumber\t1\n{"conv":{"id":"c-sam"},"messages":[]}' > "$HI/$PA/c/$n"; chmod 600 "$HI/$PA/c/$n"
w_oa=$(whole "$HI/$OA") w_pa=$(whole "$HI/$PA") id0=$(cat "$HI/id")
C3=1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c
release v0.3.1 "$C3"
update_run $'yes\n'
same "$RC" 0 "an update with door/ whole, a folder of an account that has no record: exit 0"
[ ! -e "$HI/$OA" ] && same "$(whole "$HI/restored/$OA" 2>&1)" "$w_oa" "  ...that folder is in history/restored/, whole, by rename" ||
  bad "  ...it is still in history/"
same "$(stat -f %Lp "$HI/restored" 2> /dev/null)" 700 "  ...history/restored/, mode 0700"
same "$(whole "$HI/$PA")" "$w_pa" "  ...Sam's stays as it was"
same "$(cat "$HI/id")" "$id0" "  ...and history/id stays"
same "$(grep -cF -- "$WORDS" "$W/out")" 0 "  ...section 5a's words are not said again"

# --- door/ deleted whole with history/ kept: every account folder set aside, and another id
BA=abeabeabebea2
plant "$BA" Bea
w_pa=$(whole "$HI/$PA") w_ba=$(whole "$HI/$BA") id0=$(cat "$HI/id")
rm -rf "$DATA/store" "$DATA/engines" "$D"   # what a Mac restored from a backup lacks (T289)
update_run $'yes\n'
same "$RC" 0 "store/, engines/ and door/ deleted with history/ kept (a Mac restored from a backup), an update answered yes: exit 0"
[ "$RC" = 0 ] || tail -n 20 "$W/out"
same "$(whole "$HI/restored/$PA" 2>&1)" "$w_pa" "  ...Sam's folder is in history/restored/, whole, its name with it, by rename"
same "$(whole "$HI/restored/$BA" 2>&1)" "$w_ba" "  ...and Bea's"
same "$(whole "$HI/restored/$OA" 2>&1)" "$w_oa" "  ...and the one set aside before stays"
same "$(ls -A "$HI" | tr '\n' ' ')" "id restored " "  ...no account folder is left in history/"
id1=$(cat "$HI/id")
[[ $id1 =~ $RE_ID ]] && [ "$id1" != "$id0" ] && ok "  ...and history/id is another" || bad "  ...history/id: [$id0] then [$id1]"
auster status
grep -qxF "Conversations of 3 earlier accounts are kept on this Mac, in history/restored: Bea, Old Ann, Sam. Making an account with one of those names offers that person's back. Deleting history/restored in Finder removes all of them." "$W/out" &&
  ok "  ...and \`auster status\` says its sentence, with the names" || bad "  ...status: $(cat "$W/out")"

# --- a stop part way, and the next update
X1=apartaaaaaaaa X2=apartbbbbbbbb X3=apartcccccccc
for x in $X1 $X2 $X3; do plant "$x" "Part $x"; done
chmod 500 "$HI/$X2"
w1=$(whole "$HI/$X1") w2=$(whole "$HI/$X2") w3=$(whole "$HI/$X3") id0=$(cat "$HI/id")
rm -rf "$DATA/store" "$DATA/engines" "$D"
update_run $'yes\n'
same "$RC" 3 "a folder that cannot be renamed (mode 0500), on a Mac restored: the update stops, exit 3"
says "the conversations of an account that is gone could not be set aside in history/restored" "  ...saying why"
one_place() { # ID WHOLE -> the folder is whole in history/ or in history/restored/, and not in both
  if [ -e "$HI/$1" ] && [ -e "$HI/restored/$1" ]; then bad "  ...$1 is in both places"
  elif [ -e "$HI/$1" ]; then same "$(whole "$HI/$1")" "$2" "  ...$1 whole, in history/"
  else same "$(whole "$HI/restored/$1" 2>&1)" "$2" "  ...$1 whole, in history/restored/"; fi
}
one_place $X1 "$w1"; one_place $X2 "$w2"; one_place $X3 "$w3"
same "$(cat "$HI/id")" "$id0" "  ...and history/id as it was"
chmod 700 "$HI/$X2" "$HI/restored/$X2" 2> /dev/null; w2=$(whole "$HI/$X2" 2>&1)   # either way, so that the test's folder can be deleted
release v0.3.2 2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d   # the next update that prepares door/ (only one that changes something does)
update_run $'yes\n'
same "$RC" 0 "its mode put back, the next update whose programs change: exit 0"
same "$(whole "$HI/restored/$X1" 2>&1):$(whole "$HI/restored/$X2" 2>&1):$(whole "$HI/restored/$X3" 2>&1)" "$w1:$w2:$w3" \
  "  ...every one of the three is in history/restored/, whole"
same "$(ls -A "$HI" | tr '\n' ' ')" "id restored " "  ...none is left in history/"
id1=$(cat "$HI/id")
[[ $id1 =~ $RE_ID ]] && [ "$id1" != "$id0" ] && ok "  ...and history/id is another" || bad "  ...history/id: [$id0] then [$id1]"

# --- Time Machine (HD5): history/ is in the backup
tm_named() { grep '^tmutil' "$STUB_LOG" | while IFS= read -r l; do case "$l" in *"$HI"*|*" $DATA "*|*" $DATA") echo "$l" ;; esac; done; }
[ -n "$(grep '^tmutil' "$STUB_LOG")" ] && same "$(tm_named)" "" \
  "no tmutil call of the install's or the updates' names history/, or the data root that holds it" || bad "no tmutil call logged"
done_
