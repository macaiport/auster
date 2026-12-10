# T185: the move from v0.1.3 failing, and again (docs/plans/front-door.md, sections 13 and 15: The move failing, and
# again). On a Mac installed by v0.1.3's own installer (tests/fixtures/v0.1.3/), an update to this tree's programs:
# - A front door that cannot be prepared (Time Machine refusing door/): exit 3, naming why, and v0.1.3 untouched: no
#   door/ and nothing of it left, the programs, keys/ and the job files as they were, the same engine still serving.
# - A front door that fails the check (it starts and never listens): exit 4 naming `auster rollback`; keys/ kept byte
#   for byte; `auster pair` refuses while keys/ exists. `auster rollback` unloads the door job, deletes its file, puts
#   v0.1.3's programs back and takes the front door's out of jobs/, says that every device's old key works again,
#   and v0.1.3's engine starts on the home address with keys/, where the device's old key is answered; door/ stays.
# - The next try reuses the door/ left behind (its authority the same), and fails again the same way; after another
#   rollback, a door/ whose probe is good on the loopback listener alone is made anew; and after one more, so is a door/
#   that is no longer whole, with nothing nested inside it, and the move then passes.
# Mutants: tests/mutants/T185a (the door job left loaded by the rollback), T185b (keys/ deleted before the check), T185c
# (the rename made onto an existing door/), T185d (a door/ left behind judged whole whatever its probe's reach).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
v013_mac
LA=$H/Library/LaunchAgents DOOR=$DATA/door FXC=$TESTS/fixtures/v0.1.3/common
KEY=$(v013_key ipad)
keys0=$(snapshot "$DATA/keys") jobs0=$(snapshot "$LA")
epid() { sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/ports/8484" 2>/dev/null; }
e0=$(epid)
v013_programs() { # LABEL -> bin/auster and the engine and check jobs' programs are v0.1.3's
  cmp -s "$DATA/bin/auster" "$FXC/auster" && cmp -s "$DATA/jobs/auster-engine" "$FXC/auster-engine" &&
    cmp -s "$DATA/jobs/auster-check" "$FXC/auster-check" && ok "$1: v0.1.3's programs" || bad "$1: the programs are not v0.1.3's"
}
[ -n "$KEY" ] && [ -n "$e0" ] && ok "v0.1.3's install: the device ipad, the engine serving" || bad "no device or no engine after v0.1.3's install"

# --- a front door that cannot be prepared
STUB_TMUTIL_FAIL=1 update_run $'yes\n'
same "$RC" 3 "Time Machine refusing door/: exit 3"
says "Auster's front door could not be prepared: Time Machine could not be told to leave out the folder that is to hold its keys." "  ...naming why"
[ -e "$DOOR" ] && bad "  ...door/ is left" || ok "  ...no door/"
same "$(ls -A "$DATA" | grep '^\.door')" "" "  ...and nothing of it left"
v013_programs "  ..."
[ -e "$DATA/jobs/previous" ] && bad "  ...jobs/previous was made" || ok "  ...no jobs/previous"
same "$(snapshot "$DATA/keys")" "$keys0" "  ...keys/ as it was"
same "$(snapshot "$LA")" "$jobs0" "  ...the job files as they were"
same "$(epid)" "$e0" "  ...the same engine still serving"

# --- a front door that fails the check
echo nolisten > "$STUB_ENGINE_DIR/door-behaviour"
AU_SERVER_CHECK_SECS=4 update_run $'yes\n'
same "$RC" 4 "a front door that never listens: exit 4"
says "\`auster rollback\` puts the previous programs back" "  ...naming \`auster rollback\`"
same "$(snapshot "$DATA/keys")" "$keys0" "  ...keys/ kept byte for byte"
cp "$DOOR/tls/root.crt" "$W/root-1"
auster pair
[ "$RC" != 0 ] && ok "\`auster pair\` refuses while keys/ exists (exit $RC)" || bad "\`auster pair\` ran: $(cat "$W/out")"
outsays "Auster has not finished moving to its front door" "  ...saying why"
back() { # LABEL -> `auster rollback` puts v0.1.3 back and serves with keys/
  rm -f "$STUB_ENGINE_DIR/door-behaviour"
  auster rollback
  same "$RC" 0 "$1: auster rollback, exit 0"
  outsays "every device's old key works again" "  ...saying that every device's old key works again"
  loaded local.auster.door && bad "  ...the door job is still loaded" || ok "  ...the door job unloaded"
  [ -e "$LA/local.auster.door.plist" ] && bad "  ...local.auster.door.plist is left" || ok "  ...its file deleted"
  v013_programs "  ..."
  same "$(sed -n 's/^hosts=//p' "$STUB_ENGINE_DIR/ports/8484" 2>/dev/null)" "127.0.0.1,10.0.0.5" "  ...v0.1.3's engine on the home address"
  same "$(v013_ask "$KEY")" 200 "  ...where the device's old key is answered"
  [ -e "$DATA/jobs/auster-door" ] || [ -e "$DATA/jobs/frontdoor" ] && bad "  ...the front door's programs left in jobs/" || ok "  ...and its programs taken out of jobs/"
  [ -d "$DOOR" ] && ok "  ...door/ stays" || bad "  ...door/ is gone"
}
back "after the failed check"

# --- the next try reuses door/, and fails the same way
echo nolisten > "$STUB_ENGINE_DIR/door-behaviour"
AU_SERVER_CHECK_SECS=4 update_run $'yes\n'
same "$RC" 4 "the next try, the front door still not listening: exit 4"
cmp -s "$DOOR/tls/root.crt" "$W/root-1" && ok "  ...door/ reused: its authority the same" || bad "  ...door/ was made anew"
back "after the second failed check"

# --- a door/ whose probe is good on the loopback listener alone, as main made it until 2026-12-09, is made anew: the server
# check asks over HTTPS, so reusing it would fail every try
f=$(grep -lx 'probe	1' "$DOOR"/devices/*)
sed 's/^reach	network$/reach	loopback/' "$f" > "$W/probe-rec" && cat "$W/probe-rec" > "$f"
grep -qx 'reach	loopback' "$f" && ok "door/ with a probe of the loopback listener alone" || bad "the probe's record was not changed: $(cat "$f")"
echo nolisten > "$STUB_ENGINE_DIR/door-behaviour"
AU_SERVER_CHECK_SECS=4 update_run $'yes\n'
same "$RC" 4 "  ...the next try, the front door not listening: exit 4"
cmp -s "$DOOR/tls/root.crt" "$W/root-1" && bad "  ...door/ was reused" || ok "  ...door/ made anew"
same "$(grep -lx 'probe	1' "$DOOR"/devices/* | while IFS= read -r f; do grep '^reach	' "$f"; done)" "reach	network" "  ...its probe good on the network"
cp "$DOOR/tls/root.crt" "$W/root-1"
back "after that failed check"

# --- a door/ no longer whole is made anew, nothing nested in it, and the move passes
rm -f "$DOOR/probe"
update_run $'yes\n'
same "$RC" 0 "door/ not whole, the front door listening: exit 0"
says "Auster's programs pass." "  ...the move passed"
[ -f "$DOOR/probe" ] && ok "  ...door/ whole again" || bad "  ...no door/probe"
cmp -s "$DOOR/tls/root.crt" "$W/root-1" && bad "  ...the old authority kept" || ok "  ...made anew"
same "$(find "$DOOR" -mindepth 1 \( -name '.door.new*' -o -name door \) | wc -l | tr -d ' ')" 0 "  ...with nothing nested inside it"
[ -e "$DATA/keys" ] && bad "  ...keys/ is left" || ok "  ...keys/ deleted"
done_
