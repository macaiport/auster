# T196: what `auster status` says of conversations (docs/plans/history.md, sections 5 and 7 item 4, and 8), run as the
# household runs it against the committed front door and the stub engine.
# - A household-only Mac, with a device: nothing of numbers, confirming or a person's conversations.
# - A person's account: that its conversations are carried. Its confirmed device, with the day it last carried any (its
#   seen file); a waiting one; a declined one; and a household device waiting to be moved to it: each said so. A device
#   whose move has ended says nothing of it.
# - An unfit line for a device: the sentence for its code, with its day; none for a code not on the list.
# - history/off: that it is switched off, and that the account's are not carried now; history/page not listed: the
#   page's sentence (section 5).
# - history/restored/ with two folders, one with a name and one without: the sentence, the one name, a count of two.
#   With a name that is no label Auster prints (one with an escape in it, one with a slash), and one an account already
#   has: counted, not named. Two folders of one name: named once.
# - No number, id or name of a conversation, and no account's or device's id, is in what it prints.
# Mutants: T196a (a waiting device said confirmed), T196b (the restored sentence left out), T196c (a `name` printed
# unchecked), T196d (the number printed).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 3000 "$DW/out")"; fi; }
outnot() { if grep -qF -- "$1" "$DW/out"; then bad "$2: [$1] in: $(head -c 3000 "$DW/out")"; else ok "$2"; fi; }
HI=$DDATA/history
named() { pair_to "$1" "$DW/j$2" || bad "no pairing for $2"; rec "$DOOR/names/$DEV" label "$2"; }   # ACCOUNT LABEL

# --- the household alone
named "$HA" "Shared pad"; SHARED=$DEV
A status
same "$RC" 0 "a household-only Mac: auster status, 0"
outsays "  Shared pad: browser, paired" "  ...lists its device"
for w in number confirm "conversations"; do outnot "$w" "  ...and says nothing with \"$w\" in it"; done

# --- a person's account and its devices
SAM=$(person Sam); rec "$HI/$SAM/name" label Sam
named "$SAM" "Phone one"; D1=$DEV C1=$CRED; confirm "$D1" "$SAM"
named "$SAM" "Phone two"; D2=$DEV; rec "$DOOR/pins/$D2" pin 6917
named "$SAM" "Phone three"; D3=$DEV; decline "$D3"
CONV=13131313-2222-4333-8444-555555555555
hdoc "$CONV" "Zebra tulip answer words." > "$DW/d1"
same "$(hput "$C1" c "$CONV" 0 "$DW/d1")" 200 "Phone one puts a conversation"
rec "$HI/$SAM/seen/$D1" day 2026-12-20
rec "$DOOR/moves/$SHARED" account "$SAM" end $(( $(date +%s) + 3600 ))
A status
same "$RC" 0 "auster status with a person's account: 0"
grep -A1 '^Sam:$' "$DW/out" | grep -qx '  Its conversations are carried between its confirmed devices.' && ok "  ...Sam's conversations are carried, under Sam" ||
  bad "  ...not under Sam: $(cat "$DW/out")"
outsays "  Phone one: browser, paired $(date -u +%F), last used" "  ...Phone one listed"
grep -F "  Phone one:" "$DW/out" | grep -qF "; confirmed, last carried conversations 2026-12-20" && ok "  ...confirmed, with the day it last carried any" ||
  bad "  ...Phone one: $(grep -F 'Phone one' "$DW/out")"
grep -F "  Phone two:" "$DW/out" | grep -qF "; waiting for the number it shows to be typed: \`auster device confirm\`" && ok "  ...Phone two waiting" ||
  bad "  ...Phone two: $(grep -F 'Phone two' "$DW/out")"
grep -F "  Phone three:" "$DW/out" | grep -qF "; paired without its person's conversations: \`auster device confirm\` adds them" &&
  ok "  ...Phone three declined" || bad "  ...Phone three: $(grep -F 'Phone three' "$DW/out")"
grep -F "  Shared pad:" "$DW/out" | grep -qF "; waiting to be moved to Sam: open Auster on it, and once it shows a number, \`auster device confirm\`" &&
  ok "  ...the household's Shared pad waiting to be moved to Sam" || bad "  ...Shared pad: $(grep -F 'Shared pad' "$DW/out")"
leak() { # LABEL -> nothing of the number, an id, or a conversation in what auster status printed
  local w
  for w in 6917 "$CONV" "$(hash_of "$CONV")" "Zebra tulip" "$SAM" "$HA" "$D1" "$D2" "$D3" "$SHARED" "$HID"; do
    grep -qF -- "$w" "$DW/out" && bad "$1: [$w] is in what it prints"
  done
  ok "$1: no number, id or conversation in what it prints"
}
leak "  ...and"
rec "$DOOR/moves/$SHARED" account "$SAM" end $(( $(date +%s) - 10 ))
A status
grep -F "  Shared pad:" "$DW/out" | grep -qF "moved" && bad "a move that has ended: still said: $(grep -F 'Shared pad' "$DW/out")" ||
  ok "a move that has ended: nothing said of it"
rm -f "$DOOR/moves/$SHARED"

# --- unfit
t=$(date -j -f '%Y-%m-%d %H:%M:%S' '2026-12-19 12:00:00' +%s)
printf 'auster-unfit 1\n%s\tdb-missing\t%s\n%s\tbogus\t%s\n' "$D1" "$t" "$D2" "$t" > "$HI/unfit"
A status
grep -A1 -F "  Phone one:" "$DW/out" | grep -qxF "    On 2026-12-19 it could not carry conversations: the chat page's own store of conversations never appeared on it (db-missing)." &&
  ok "an unfit line for Phone one: the sentence for its code, with its day, under it" || bad "  ...$(cat "$DW/out")"
same "$(grep -c 'could not carry conversations' "$DW/out")" 1 "  ...and none for a code not on the list"
outnot bogus "  ...which is not printed"
for c in page db-version table key too-large start address; do
  printf 'auster-unfit 1\n%s\t%s\t%s\n' "$D1" "$c" "$t" > "$HI/unfit"
  A status
  grep -A1 -F "  Phone one:" "$DW/out" | grep -qE "^    On 2026-12-19 it could not carry conversations: [a-z].* \($c\)\.\$" && ok "  ...$c has its sentence" ||
    bad "  ...$c: $(grep -A1 -F 'Phone one' "$DW/out")"
done
rm -f "$HI/unfit"

# --- off; a page not listed
: > "$HI/off"
A status
outsays "Conversations are not being carried between devices: they were switched off with \`auster history off\` (switched-off). \`auster history on\` carries them again." \
  "history/off: switched off, with its code"
grep -A1 '^Sam:$' "$DW/out" | grep -qx '  Its conversations are not being carried between its devices now.' && ok "  ...and Sam's not carried now" ||
  bad "  ...$(cat "$DW/out")"
rm -f "$HI/off"
rec "$HI/page" page "$(printf '%064d' 0 | tr 0 b)" listed 0
A status
outsays "Conversations are not being carried between devices: this engine's chat page is not one Auster has been tested with (page)." \
  "history/page not listed: the page's sentence"
rm -f "$HI/page"

# --- history/restored
R=$HI/restored
mkdir -m 700 "$R" "$R/aalexalexalex" "$R/anonamenoname"
rec "$R/aalexalexalex/name" label Alex
A status
outsays "Conversations of 2 earlier accounts are kept on this Mac, in history/restored: Alex. Making an account with one of those names offers that person's back. Deleting history/restored in Finder removes all of them." \
  "two folders in history/restored/, one named: the sentence, the one name, a count of two"
mkdir -m 700 "$R/aescescescesc" "$R/aslashslashsl" "$R/asamsamsamsam" "$R/azalexagainal"
rec "$R/aescescescesc/name" label "$(printf 'Ev\033[31mil')"; rec "$R/aslashslashsl/name" label "../x"
rec "$R/asamsamsamsam/name" label sam; rec "$R/azalexagainal/name" label ALEX
A status
outsays "Conversations of 6 earlier accounts are kept on this Mac, in history/restored: Alex. Making an account" \
  "a name no label, one with a slash, one an account has, and Alex again: counted, not named"
grep -q "$(printf '\033')" "$DW/out" && bad "  ...an escape printed" || ok "  ...no escape printed"
outnot "../x" "  ...nor the slash"
leak "  ...and"
done_
