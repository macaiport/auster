# T267: the front door while the engine waits for room (docs/plans/give-way.md, section 6), the committed program against the
# stub engine that listens, and a start record that the engine's own job wrote. With the engine away and `start` at no-room,
# of this boot, /health with no credential, a question and /props get 503, the header Auster-Reason: no_room, and the
# sentence. With another code, another boot's record, no record, a link or a folder in its place, a record too long, and a
# door job that gave no session, they get 502 as before, and no such header. While the engine answers, `start` decides
# nothing, and a request with no credential is refused all the same. whoami gives a paired device the Mac's name, a curly
# apostrophe, an accent and a space in it; none when it is 41 characters or has a line break; and the name is in no header
# and no 503. That the door job hands over both is T181's.
# Mutants: tests/mutants/T267a (another boot's record believed), T267b (the record read in place of asking the engine), T267c
# (no header), T267d (the rule for names not applied); T181f and T181g are the job's (it hands over no session, no name).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
NAME='Someone’s Mac é'
WORDS='Another program on the Mac, such as a game, is using the memory Auster needs. Auster comes back by itself, a few minutes after that program is closed.'
( # the engine's job, against the stubs, with a game open: the record it leaves
  trap - EXIT
  . "$TESTS/helpers.sh"
  . "$TESTS/install-helpers.sh"
  . "$TESTS/job-helpers.sh"
  job_install
  . "$TESTS/room-helpers.sh"
  fresh "a game is open" 53084
  yes 60000 | head -n 99 > "$STUB_IOREG"
  job; waits
  cp "$RD/start" "$DW/job-start"
  kill "$EJ" 2>/dev/null; next_look ) > "$DW/job.out" 2>&1
BOOT=$(sed -n 's/^boot	//p' "$DW/job-start" 2>/dev/null)
same "$(sed -n 's/^code	//p' "$DW/job-start" 2>/dev/null) ${#BOOT}" "no-room 36" "the engine's job, with a game open, writes no-room and its boot" || cat "$DW/job.out"
DOOR_MORE=(--boot "$BOOT" --mac "$NAME")
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/j")" = 200 ] && A=$(dc_cred "$DW/j") && [ -n "$A" ] && ok "a device paired" || { bad "pairing failed"; done_; }
S="$DDATA/builds/$RECIPE/start"
mkdir -p "${S%/*}"
Q=(-H 'Content-Type: application/json' -d '{"messages":[{"role":"user","content":"Say hello."}]}')
ask() { # WHAT [CURL ARGS] -> ST, REASON (the header's value) and the body in $DW/b
  local p=$1; shift
  ST=$(dc "$p" -o "$DW/b" -D "$DW/h" -w '%{http_code}' "$@")
  REASON=$(tr -d '\r' < "$DW/h" | sed -n 's/^[Aa]uster-[Rr]eason: //p')
}
all() { # STATUS REASON LABEL -> /health with no credential, a question and /props
  ask /health; same "$ST $REASON" "$1 $2" "$3: /health"
  ask /v1/chat/completions -H "Authorization: Bearer $A" "${Q[@]}"; same "$ST $REASON" "$1 $2" "  ...a question"
  ask /props -H "Authorization: Bearer $A"; same "$ST $REASON" "$1 $2" "  ...and /props"
}
word() { plutil -extract "$1" raw -o - "$DW/b" 2>/dev/null; }
whoami() { dc /auster/v1/whoami -o "$DW/b" -H "Authorization: Bearer $A"; word mac; }

# --- the engine answers
cp "$DW/job-start" "$S"
all 200 "" "the engine answers, whatever start says"
same "$(whoami)" "$NAME" "whoami gives the Mac's name"
tr -d '\r' < "$DW/h" | grep -q Someone && bad "  ...the name is in a header" || ok "  ...and no header has it"

# --- the engine is away
engine_down
all 503 no_room "another program holds the memory"
same "$(word error.type) $(word error.code)" "no_room 503" "  ...the body's type and code"
same "$(word error.message)" "$WORDS" "  ...and its words"
grep -q Someone "$DW/b" "$DW/h" && bad "  ...the Mac's name is in it" || ok "  ...without the Mac's name"
ask /health -I; same "$ST $REASON" "503 no_room" "  ...HEAD /health the same"
ask /props; same "$ST $REASON" "401 " "  ...a request with no credential is refused as ever"
same "$(whoami)" "$NAME" "  ...and whoami still gives the name"
sed 's/^code	no-room/code	starting/' "$DW/job-start" > "$S"; all 502 "" "start says starting"
same "$(word error.type)" engine_unavailable "  ...in today's words"
sed 's/^boot	.*/boot	00000000-0000-0000-0000-000000000000/' "$DW/job-start" > "$S"; all 502 "" "another boot's no-room"
{ cat "$DW/job-start"; printf 'more	%05120d\n' 0; } > "$S"; all 502 "" "a record of 5 KiB"
rm "$S"; ln -s "$DW/job-start" "$S"; all 502 "" "a link in the record's place"
rm "$S"; mkdir "$S"; all 502 "" "a folder in its place"
rmdir "$S"; all 502 "" "no record"
cp "$DW/job-start" "$S"
sed 's/^boot	.*/boot	-/' "$DW/job-start" > "$DW/noboot"

# --- no session from the door job, and the names it may be given
again() { door_down; DOOR_MORE=("$@"); door_up || bad "the front door did not start with: $*"; }
again; all 502 "" "a door job that gives no session"
same "$(whoami)" "" "  ...nor a name: whoami gives none"
cp "$DW/noboot" "$S"; again --boot ""; all 502 "" "no session on either side"
again --mac "0123456789012345678901234567890123456789"; same "$(whoami)" 0123456789012345678901234567890123456789 "a name of 40 characters"
again --mac "01234567890123456789012345678901234567890"; same "$(whoami)" "" "one of 41 is not given"
again --mac $'Kitchen\niMac'; same "$(whoami)" "" "nor one with a line break"
same "$(word device.kind)" browser "  ...the rest of whoami as before"
done_
