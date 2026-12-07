# T80: the check job never stops, starts or restarts the engine, nor the front door (B5, D2.2; docs/plans/front-door.md,
# section 10: the check job probes the engine at the engine's port, then the front door's loopback listener). A gate on
# the source: its program and everything it loads (capability.js and the two files that file loads, updates.sh, and
# registry.js, which updates.sh runs for each recipe's line since U3) hold no launchctl, kill or pkill; the copies in
# jobs/ are the tree's. And the engine, started by launchd (the stub launchctl and its hook) on 127.0.0.1 at the
# engine's port, and the front door the install left running keep their processes after every probe: one that answers,
# one after the address changed, one while the engine answers HTTP 500, one while the engine is open, one while the
# front door is open, and one while the front door cannot be asked (door); no engine or front door is started, and the
# stub launchctl logs no call from the check job. Mutant: tests/mutants/T80a.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
export AU_CHECK_LIMIT=3
for f in common/auster-check common/capability.js common/capability-lib.js common/registry-lib.js common/registry.js common/updates.sh; do
  [ -f "$ROOT/$f" ] || continue
  hits=$(grep -n -w -E 'launchctl|kill|pkill' "$ROOT/$f")
  same "$hits" "" "$f holds no launchctl, kill or pkill"
done
for f in auster-check capability.js capability-lib.js registry-lib.js registry.js; do
  case "$f" in auster-check) src=$ROOT/common/auster-check ;; *) src=$ROOT/common/$f ;; esac
  cmp -s "$src" "$DATA/jobs/$f" && ok "jobs/$f is the tree's" || bad "jobs/$f differs from the tree's"
done

OP=$(awk -F'\t' '$1 == "old" { print $2 }' "$DATA/door/ports")   # the front door's loopback listener
door_starts() { ls "$STUB_ENGINE_DIR/door-starts" 2>/dev/null | wc -l | tr -d ' '; }
launchctl bootstrap "gui/$UIDN" "$H/Library/LaunchAgents/local.auster.engine.plist"
for i in $(seq 100); do grep -q '^pid=' "$STUB_ENGINE_DIR/ports/$EP" 2>/dev/null && break; sleep 0.1; done
pid=$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/ports/$EP")
[ -n "$pid" ] && ok "launchd started the engine (process $pid)" || bad "no engine: $(tail -n 5 "$DATA/logs/engine.log")"
dpid=$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/doors/$OP" 2>/dev/null)
[ -n "$dpid" ] && ok "the install left the front door running (process $dpid)" || bad "no front door: $(tail -n 5 "$DATA/logs/door.log")"
n=$(starts) dn=$(door_starts) calls=$(grep -c '^launchctl' "$STUB_LOG")

unchanged() { # LABEL
  same "$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/ports/$EP")" "$pid" "$1: the engine's process is the same"
  kill -0 "$pid" 2>/dev/null && ok "$1: and alive" || bad "$1: the engine is gone"
  same "$(starts)" "$n" "$1: no engine started"
  same "$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/doors/$OP" 2>/dev/null)" "$dpid" "$1: the front door's process is the same"
  kill -0 "$dpid" 2>/dev/null && ok "$1: and alive" || bad "$1: the front door is gone"
  same "$(door_starts)" "$dn" "$1: no front door started"
  same "$(grep -c '^launchctl' "$STUB_LOG")" "$calls" "$1: no launchctl call"
}
check_job; same "$(probe_field probe)" ok "a probe that answers: ok"; unchanged "a probe that answers"
check_job STUB_NET_ADDR=10.0.0.6; same "$(notes)" 1 "the address changed: notified"; unchanged "after the address changed"
engine_live "$EP" behaviour http500
check_job; same "$(probe_field probe)" broken "the engine's HTTP 500: broken"; unchanged "while the engine answers HTTP 500"
engine_live "$EP" behaviour ok; engine_live "$EP" open 1
check_job; same "$(probe_field probe)" open "the engine open: open"; unchanged "while the engine is open"
engine_live "$EP" open 0; door_set open
check_job; same "$(probe_field probe)" open "the front door open: open"; unchanged "while the front door is open"
door_set ok; mv "$DATA/door/probe" "$W/probe-away"
check_job; same "$(probe_field probe)" door "no credential of Auster's own for the front door: door"
unchanged "while the front door cannot be asked"
mv "$W/probe-away" "$DATA/door/probe"
done_
