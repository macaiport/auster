# T108: install, `auster remove`, install again (B3 step 12, B8). An `auster stop` leaves the engine's label and the
# front door's disabled (both jobs stop, the door job after the engine) and builds/stopped; `auster remove` then leaves
# none of the three labels disabled in the stub launchctl's list (launchctl print-disabled) and builds/stopped gone.
# Labels left disabled from before (an `auster stop` whose data root was then deleted by hand) do not stop the second
# install: it loads the three jobs, enables both labels again, its server check passes through the front door, and the
# front door's loopback listener answers a device paired to it. Mutants: tests/mutants/T108a and T108b.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
engine_up
auster stop
same "$RC" 0 "auster stop"
same "$(override "$EJOB")" disabled "the engine's label is disabled"
same "$(override "$DJOB")" disabled "the front door's label is disabled"
[ -e "$DATA/builds/stopped" ] && ok "builds/stopped is written" || bad "no builds/stopped"

ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "remove, the files kept"
pd=$(launchctl print-disabled "gui/$UIDN")
printf '%s\n' "$pd" | grep -F -e "\"$EJOB\" => disabled" -e "\"$DJOB\" => disabled" -e "\"$CJOB\" => disabled" &&
  bad "a label is left disabled" || ok "after the remove, launchd's list holds none of the three labels as disabled"
[ -e "$DATA/builds/stopped" ] && bad "builds/stopped is left" || ok "builds/stopped is gone"
ANSWERS=$'yes\nyes\n' auster remove
same "$RC" 0 "remove, the files deleted"
[ -e "$DATA" ] && bad "the data root is left" || ok "the data root is gone"

launchctl disable "gui/$UIDN/$EJOB"   # left disabled from before, as `auster stop` leaves them
launchctl disable "gui/$UIDN/$DJOB"
rm -rf "$STUB_CURL_DIR/requests"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the second install passes"
loaded "$EJOB" && loaded "$DJOB" && loaded "$CJOB" && ok "it loads the three jobs" || bad "loaded: $(ls "$STUB_LAUNCHCTL_DIR/loaded")"
same "$(override "$EJOB")" enabled "the engine's label is enabled again"
same "$(override "$DJOB")" enabled "the front door's label is enabled again"
says "The server answered through its front door" "its server check passed"
same "$(ask_door "$(cred_of ipad)")" 200 "its front door answers a device paired to it"
done_
