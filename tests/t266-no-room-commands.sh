# T266, the commands' half and an update's (the check job's is tests/t266-check-no-room.sh; docs/plans/give-way.md, sections 6
# and 7). While another program holds the GPU's memory: `auster start` and `auster restart` end in under ten seconds with exit 4
# and the sentence, not after the server check's 180 s; `auster status` says it too, but not of a server the household
# stopped, nor from a record of another boot; `auster report` gives no-room. An update and `auster people` say in their
# question that the memory is in use: a no changes nothing, and a yes goes on (an update may be the cure), says the sentence
# with exit 4, and that the fault is not known to be the new programs'; the programs before stay in jobs/previous/. With the
# engine's job not loaded the question says nothing of it. `auster rollback` goes back all the same, the programs' and a
# build's. With the memory free again `auster restart` passes.
# Mutants: tests/mutants/T266c (no-room not taken by au_start_read), T266f (the server check's 180 s waited out), T266g (the
# question says nothing of the memory), T266i (status says it of a stopped server), T266j (the fault laid on the new
# programs).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
. "$TESTS/rollback-helpers.sh"
update_install
. "$TESTS/room-helpers.sh"
SAYS="Another program on this Mac is using the memory Auster needs, so the engine is waiting (no-room). It comes back by itself, a few minutes after that program is closed."
ASKS="  Memory      Another program on this Mac, such as a game, is using the memory Auster needs. Close it before you"
game() { yes 60000 | head -n 400 > "$STUB_IOREG"; }   # every look while it is open
game_closed() { : > "$STUB_IOREG"; rm -f "$RD/start"; }   # and the record gone, so that the engine need not wait for its second look
quick() { # LABEL COMMAND... -> it ends in under ten seconds with exit 4 and the sentence, though its check may take 40
  local l=$1 t=$SECONDS
  shift
  AU_SERVER_CHECK_SECS=40 "$@"
  same "$RC" 4 "$l: exit 4"
  [ $((SECONDS - t)) -lt 10 ] && ok "  ...in $((SECONDS - t)) s" || bad "  ...after $((SECONDS - t)) s"
  outsays "$SAYS" "  ...with the sentence"
  says_not "did not answer its check" "  ...and not that the server did not answer"
}
engine_up; game
for i in $(seq 100); do [ "$(code 2>/dev/null)" = no-room ] && break; sleep 0.1; done
same "$(code)" no-room "a game is open, and the engine waits"

quick "auster start" auster start
quick "auster restart" auster restart
auster status; outsays "$SAYS" "auster status says it"
ANSWERS=$'no\n' auster report; outsays "start	no-room" "auster report gives it"
started_before no-room 00000000-0000-0000-0000-000000000000
auster status; says_not "$SAYS" "auster status: nothing of another boot's"
started_before no-room

# --- an update of Auster's own programs
release_at v0.2.0 "$COMMIT2"
T="$FX/tree-src-$COMMIT2"
printf '# a change in v0.2.0\n' >> "$T/common/auster"; tree_archive "$T" "auster-$COMMIT2" "$COMMIT2" "$FX/tree-$COMMIT2.tar.gz"
progs() { snapshot "$DATA/bin"; snapshot "$DATA/jobs"; }
p0=$(progs) s0=$(cat "$RD/serving")
update_run $'no\n'
same "$RC" 1 "an update met by it, answered no: exit 1"
says "$ASKS" "  ...the question says that the memory is in use"
same "$(progs) $(cat "$RD/serving")" "$p0 $s0" "  ...and nothing changed"
AU_SERVER_CHECK_SECS=40 update_run $'yes\n'
same "$RC" 4 "answered yes: exit 4"
says "$SAYS" "  ...with the sentence"
says "So Auster's new programs are not checked yet: \`auster restart\` checks them once that program is closed." "  ...and the way on"
says "If no other program is open, \`auster rollback\` puts the previous programs back, with no download." "  ...and the way back"
says_not "the fault is theirs" "  ...the fault is not laid on the new programs"
[ -f "$DATA/jobs/previous/auster" ] && ok "  ...the programs before are in jobs/previous" || bad "  ...no jobs/previous"
AU_SERVER_CHECK_SECS=40 auster rollback
same "$RC" 4 "auster rollback while the game is open: exit 4, its check's"
same "$(progs)" "$p0" "  ...the programs before are back all the same"
AU_SERVER_CHECK_SECS=40 update_run $'yes\n'
same "$RC" 4 "the update again"
game_closed
AU_SERVER_CHECK_SECS=40 auster restart
same "$RC" 0 "the game closed: auster restart passes"
[ -e "$DATA/jobs/previous" ] && bad "  ...jobs/previous is left" || ok "  ...and jobs/previous is gone"

# --- a change of setting, and back
game; auster stop; auster start
ANSWERS=$'no\n' auster people 2
same "$RC" 1 "auster people, answered no: exit 1"
outsays "$ASKS" "  ...its question says that the memory is in use"
ANSWERS=$'yes\n' auster people 2
same "$RC" 4 "answered yes: exit 4"
outsays "$SAYS" "  ...with the sentence"
outsays "\`auster restart\` checks the server once that program is closed. If no other program is open, \`auster rollback\` goes back to what it served before, with no download." "  ...and both ways"
ANSWERS=$'1\n' auster rollback
same "$RC" 4 "auster rollback while the game is open: exit 4, its check's"
same "$(sed -n 5p "$RD/serving" | cut -f2)" 4 "  ...four people again all the same"

# --- the engine's job not loaded, and a server stopped
launchctl bootout "gui/$UIDN/$EJOB"; started_before no-room
ANSWERS=$'no\n' auster people 2
outsays "Nothing was changed." "the engine's job not loaded: the question comes"
says_not "$ASKS" "  ...and says nothing of the memory"
auster stop; started_before no-room
auster status
says_not "$SAYS" "auster status of a stopped server does not say it"
outsays "The engine is stopped: the household stopped it" "  ...it says who stopped it"
done_
