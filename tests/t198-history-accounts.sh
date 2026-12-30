# T198: with its account (docs/plans/history.md, sections 5, 6 and 8), `auster account` and `auster device revoke` as
# the household runs them, against the committed front door and the stub engine.
# - `auster account add` makes the account's five folders and its `name`, a record whose `label` is the account's, and
#   says once that the account's conversations are kept on this Mac, where whoever uses its account can read them. With
#   no history/ (before the update that makes it) it makes no folder and does not say so.
# - A folder the program does not know inside an account's (`s/`) changes no answer, and goes with the account.
# - `auster device revoke` says what a person's device still holds; a household device's revoke does not.
# - `auster account remove`'s question tells that the account's conversations kept on this Mac are deleted, those
#   deleted in the last 30 days with them, that they cannot be brought back, and what its devices still hold. It counts
#   the account's devices: none, one in the singular, or several. On no,
#   nothing goes; on yes, that account's folder goes whole and no other account's, and nothing of it is in
#   history/restored/. The household's is refused.
# - A PUT, and the state, for an account whose folder is gone get 500 `failed`, and no folder is made.
# - A household device moved to an account (door/moved/<its id>, its record still the household's) is counted with it,
#   listed under it by `auster status`, and forgotten with it: refused, its five files and its seen files gone.
# Mutants: T198a (the folder left), T198b (every account's deleted), T198c (the program making the folder), T198d (no
# `name` written), T198e (a moved device counted under its record's account), T198f (a moved device not forgotten with
# the account it was moved to), T198g (the plural used at one), T198h (a second "(yes/no)" in the question), T198i (no
# device counted as "0 paired devices").
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 2000 "$DW/out")"; fi; }
outnot() { if grep -qF -- "$1" "$DW/out"; then bad "$2: [$1] in: $(head -c 2000 "$DW/out")"; else ok "$2"; fi; }
id_of() { local f; for f in "$DOOR"/names/a*; do [ "$(sed -n 's/^label	//p' "$f")" = "$1" ] && echo "${f##*/}"; done; }
labelled() { # ACCOUNT LABEL JAR -> a device paired for ACCOUNT with LABEL; its credential in CRED, its id in DEV
  [ "$(dc_pair "$(door_code "$1" "$2" "$(door_session)")" "$3")" = 200 ] || return 1
  CRED=$(dc_cred "$3") DEV=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$CRED")")
}
HI=$DDATA/history

# Made with the account
A account add Robin
ROBIN=$(id_of Robin)
same "$RC" 0 "auster account add Robin"
for s in c g x k seen; do
  [ -d "$HI/$ROBIN/$s" ] && [ ! -L "$HI/$ROBIN/$s" ] && same "$(stat -f %Lp "$HI/$ROBIN/$s")" 700 "  ...its folder $s/, mode 700" ||
    bad "  ...no folder $s/"
done
same "$(stat -f %Lp "$HI/$ROBIN" 2> /dev/null)" 700 "  ...in its own, mode 700"
same "$(cat "$HI/$ROBIN/name" 2> /dev/null)" "auster-record 1
label	Robin" "  ...and its name, a record of its label"
same "$(stat -f %Lp "$HI/$ROBIN/name" 2> /dev/null)" 600 "  ...mode 600"
outsays "Robin's conversations will be kept on this Mac. Whoever uses this Mac's account can read them." "  ...saying who can read them"
A account add Sam
SAM=$(id_of Sam)
[ -d "$HI/$SAM/c" ] && same "$(sed -n 's/^label	//p' "$HI/$SAM/name")" Sam "a second account, with its own folders and name" ||
  bad "Sam's folders: $(ls "$HI")"

# Devices, documents, and a folder the program does not know
labelled "$ROBIN" "Robin's iPad" "$DW/j1"; C1=$CRED; confirm "$DEV" "$ROBIN"
labelled "$ROBIN" "Robin's Mac" "$DW/j2"; C2=$CRED; confirm "$DEV" "$ROBIN"
labelled "$SAM" "Sam's iPhone" "$DW/j3"; C3=$CRED; confirm "$DEV" "$SAM"
labelled "$HA" "Hall Mac" "$DW/j4"; C4=$CRED
[ -n "$C1" ] && [ -n "$C2" ] && [ -n "$C3" ] && [ -n "$C4" ] && ok "four devices paired" || { bad "pairing failed"; done_; }
R1=0c0c0c0c-1111-4111-8111-111111111111 R2=0d0d0d0d-2222-4222-8222-222222222222 S1=0e0e0e0e-3333-4333-8333-333333333333
hdoc "$R1" > "$DW/r1"; hdoc "$R2" > "$DW/r2"; hdoc "$S1" > "$DW/s1"
same "$(hput "$C1" c "$R1" 0 "$DW/r1"):$(hput "$C1" c "$R2" 0 "$DW/r2"):$(hput "$C3" c "$S1" 0 "$DW/s1")" 200:200:200 "three documents taken"
same "$(hreq "$C1" DELETE "c/$R2")" 200 "one of Robin's deleted, and kept"
same "$(hreq "$C1" GET 'changes?since=0')" 200 "Robin's change list"
cp "$DW/hb" "$DW/before"
mkdir -m 700 "$HI/$ROBIN/s" && printf 'a summary\n' > "$HI/$ROBIN/s/one"
door_down && door_up || { bad "the front door did not start again"; done_; }
same "$(hreq "$C1" GET 'changes?since=0')" 200 "with s/ in Robin's folder and the front door started again, the change list"
cmp -s "$DW/hb" "$DW/before" && ok "  ...is the same" || bad "  ...differs: $(cat "$DW/hb")"
same "$(hreq "$C1" GET "c/$R1")" 200 "  ...and a document is served"

# Revoke
A device revoke "Robin's Mac"
same "$RC" 0 "auster device revoke of a person's device"
outsays "It still holds every conversation of Robin's that had reached it, until the app or its data is deleted on it." "  ...says what it still holds"
A device revoke "Hall Mac"
same "$RC" 0 "auster device revoke of a household device"
outnot "still holds" "  ...says nothing of conversations"

# A household device moved to Robin
labelled "$HA" "Hall iPad" "$DW/j5"; C5=$CRED D5=$DEV
rec "$DOOR/moves/$D5" account "$ROBIN" end $(( $(date +%s) + 600 ))
same "$(dc /auster/v1/whoami -H "Authorization: Bearer $C5" -o "$DW/hb" -w '%{http_code}') $(ans account.id)" "200 $ROBIN" \
  "a household device moved to Robin"
rec "$HI/$ROBIN/seen/$D5" day 2026-12-20
A status
same "$(awk '/^[^ ]/ { a = $0 } /^  Hall iPad:/ { print a }' "$DW/out")" "Robin:" "  ...auster status lists it under Robin"

# Remove
sam_before=$(cd "$HI/$SAM" && find . | sort && cat c/*)
ANSWERS=$'no\n' A account remove Robin
same "$RC" 1 "auster account remove Robin, answered no"
outsays "Remove the account Robin? Its 2 paired devices are refused from their next request, and Robin's conversations kept on this Mac are deleted, those deleted in the last 30 days with them. They cannot be brought back." \
  "  ...its question tells that its conversations go, the kept ones too, beyond recall"
outsays "Its devices still hold every conversation that had reached them, until the app or its data is deleted on them. [yes/no] " "  ...and what its devices still hold, then [yes/no], once"
[ -f "$HI/$ROBIN/c/$(hash_of "$R1")" ] && [ -f "$HI/$ROBIN/s/one" ] && ok "  ...and nothing goes" || bad "  ...Robin's folder: $(ls -R "$HI/$ROBIN")"
ANSWERS=$'yes\n' A account remove Robin
same "$RC" 0 "answered yes"
[ ! -e "$HI/$ROBIN" ] && ok "  ...Robin's folder is gone, s/ and the kept document with it" || bad "  ...left: $(ls -R "$HI/$ROBIN")"
same "$(cd "$HI/$SAM" && find . | sort && cat c/*)" "$sam_before" "  ...and Sam's is as it was"
[ ! -e "$HI/restored" ] && ok "  ...nothing set aside in history/restored/" || bad "  ...history/restored holds: $(ls -R "$HI/restored")"
same "$(hreq "$C1" GET 'changes?since=0')" 401 "  ...and Robin's device is refused"
same "$(dc /auster/v1/whoami -H "Authorization: Bearer $C5" -o /dev/null -w '%{http_code}')" 401 "  ...and the device moved to Robin"
for s in confirmed declined moves moved pins seen; do
  [ ! -e "$DOOR/$s/$D5" ] && ok "  ...its door/$s file gone" || bad "  ...its door/$s file stays"
done
[ ! -e "$DOOR/devices/$(hash_of "$C5")" ] && ok "  ...and its record" || bad "  ...its record stays"
same "$(hreq "$C3" GET "c/$S1")" 200 "Sam's device is served still"
ANSWERS=$'no\n' A account remove Sam
outsays "Remove the account Sam? Its 1 paired device is refused from its next request, and Sam's conversations kept on this Mac are deleted," "auster account remove Sam: one device, in the singular"
ANSWERS=$'yes\n' A account remove household
same "$RC" 1 "the household's account is not removed"

# A folder gone
rm -rf "$HI/$SAM"
same "$(hput "$C3" c "$S1" 1 "$DW/s1")" 500 "a PUT for an account whose folder is gone"
same "$(ans error.type)" failed "  ...failed"
same "$(hreq "$C3" GET state)" 500 "  ...and the state"
same "$(hreq "$C3" GET 'changes?since=0')" 500 "  ...and the change list"
[ ! -e "$HI/$SAM" ] && ok "  ...and no folder is made" || bad "  ...a folder is made: $(ls -R "$HI/$SAM")"

# No history/ yet
mv "$HI" "$DDATA/history.away"
A account add Kim
KIM=$(id_of Kim)
same "$RC" 0 "with no history/, auster account add Kim"
[ ! -e "$HI" ] && [ ! -e "$DDATA/history.away/$KIM" ] && ok "  ...makes no folder" || bad "  ...made: $(ls "$DDATA")"
outnot "conversations will be kept" "  ...and says nothing of conversations"
ANSWERS=$'no\n' A account remove Kim
outsays "Remove the account Kim? No device is paired for it. [yes/no] " "auster account remove Kim: no device, and no conversations to tell of"
mv "$DDATA/history.away" "$HI"
done_
