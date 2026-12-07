# T87: `auster stop` and `auster start` (B6), over both jobs since the front door (docs/plans/front-door.md, section 10:
# the door job after the engine's; the launchctl calls are counted for each label). Stop is launchctl disable, then
# bootout, of the engine's job and then of the front door's, so that it lasts across a simulated login, and
# builds/stopped says household. While stopped, `update`, `restart`, `people` and `pair` refuse, name `auster start`, and
# leave both jobs stopped and door/'s devices, names and accounts as they were; `status`, `verify`, `network` (in its three
# forms) and `rollback` are not refused for it. `pair` refuses because the front door stops with the engine; the device
# commands start no job (front-door.md, section 9a), so the `key add` and `key revoke` that refused here are gone:
# `device rename`, `device revoke` and `account add` do their work while stopped, and both jobs stay stopped. Start is
# enable, then bootstrap (kickstart for a job still loaded), the engine's job first; it deletes builds/stopped and makes
# the server check, and a start whose check is not answered leaves no stopped behind (exit 4, naming `auster status`).
# Mutants: tests/mutants/T87a (no disable), T87b (update starts the engine while stopped), T87c (builds/stopped deleted
# only on a pass), T87d (stop leaves the front door running), T87e (start starts the engine's job alone) and T87f (pair
# draws its codes while stopped, for a front door that is not running).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
OP=$(awk -F'\t' '$1 == "old" { print $2 }' "$DATA/door/ports")
calls() { # N LABEL -> the launchctl calls after line N of STUB_LOG that start, stop or change LABEL's job
  tail -n +$(($1 + 1)) "$STUB_LOG" | grep "^launchctl \(enable\|disable\|bootstrap\|bootout\|kickstart\) .*$2" | cut -d' ' -f1-2 | tr '\n' ' '
}
first_after() { # N LABEL -> the line of STUB_LOG, after line N, of LABEL's first launchctl call
  tail -n +$(($1 + 1)) "$STUB_LOG" | grep -n "^launchctl .*$2" | head -n 1 | cut -d: -f1
}
last_after() { tail -n +$(($1 + 1)) "$STUB_LOG" | grep -n "^launchctl .*$2" | tail -n 1 | cut -d: -f1; }
door_after_engine() { # N LABEL: the front door's first call comes after the engine's last
  local e d
  e=$(last_after "$1" "$EJOB") d=$(first_after "$1" "$DJOB")
  [ -n "$e" ] && [ -n "$d" ] && [ "$d" -gt "$e" ] && ok "$2: the front door's job after the engine's" ||
    bad "$2: the order: $(tail -n +$(($1 + 1)) "$STUB_LOG" | grep '^launchctl' | tr '\n' '|')"
}
door_alive() { # -> 0 while the front door the door job started is alive and listening on the old port
  local p
  p=$(cat "$STUB_LAUNCHCTL_DIR/pids/$DJOB" 2>/dev/null)
  [ -n "$p" ] && kill -0 "$p" 2>/dev/null && grep -qx "pid=$p" "$STUB_ENGINE_DIR/doors/$OP" 2>/dev/null
}
both_stopped() { # LABEL
  loaded "$EJOB" || engine_alive && bad "$1: the engine was started" || ok "$1: the engine stays stopped"
  loaded "$DJOB" || door_alive && bad "$1: the front door was started" || ok "$1: the front door stays stopped"
}
door_snap() { snapshot "$DATA/door" | grep -E $'\t(devices|names|accounts)(/|$)'; }

n=$(wc -l < "$STUB_LOG")
auster start
same "$RC" 0 "start: exit 0 after a passed check"
outsays "Auster's server is starting. Checking it on the home network..." "start: its first line says where the check is made, the home rule's words"
same "$(calls "$n" "$EJOB")" "launchctl enable launchctl bootstrap " "start: the engine's job: enable, then bootstrap"
same "$(calls "$n" "$DJOB")" "launchctl enable launchctl kickstart " "start: the front door's job, loaded since the install: enable, then kickstart"
door_after_engine "$n" start
engine_alive && ok "start: the engine runs" || bad "start: no engine"
door_alive && ok "start: the front door runs" || bad "start: no front door"

n=$(wc -l < "$STUB_LOG")
auster stop
same "$RC" 0 "stop: exit 0"
same "$(calls "$n" "$EJOB")" "launchctl disable launchctl bootout " "stop: the engine's job: disable, then bootout"
same "$(calls "$n" "$DJOB")" "launchctl disable launchctl bootout " "stop: the front door's job: disable, then bootout"
door_after_engine "$n" stop
same "$(override "$EJOB")" disabled "stop: the engine's label is disabled"
same "$(override "$DJOB")" disabled "stop: the front door's label is disabled"
loaded "$EJOB" && bad "stop: the engine's job is still loaded" || ok "stop: the engine's job is booted out"
loaded "$DJOB" && bad "stop: the front door's job is still loaded" || ok "stop: the front door's job is booted out"
engine_alive && bad "stop: the engine still runs" || ok "stop: the engine is stopped"
door_alive && bad "stop: the front door still runs" || ok "stop: the front door is stopped"
same "$(cut -f1,2 "$DATA/builds/stopped")" "auster-record 1	household" "stop: builds/stopped says household"
login
both_stopped "a simulated login"
loaded "$CJOB" && ok "and the check job loaded" || bad "the check job is not loaded"

cp "$DATA/builds/stopped" "$W/stopped"
door0=$(door_snap)
for c in update restart 'people 2' pair; do
  auster $c
  same "$RC" 1 "while stopped, $c: refused"
  outsays '`auster start` starts it' "while stopped, $c: it names auster start"
  both_stopped "while stopped, $c"
  cmp -s "$DATA/builds/stopped" "$W/stopped" && ok "while stopped, $c: builds/stopped as it was" || bad "while stopped, $c: builds/stopped changed"
done
same "$(door_snap)" "$door0" "while stopped: door/'s devices, names and accounts as they were"
for c in status verify network 'network --any' 'network --home' rollback; do
  auster $c
  grep -q 'Nothing is done while it is stopped' "$W/out" && bad "while stopped, $c: refused" || ok "while stopped, $c: not refused for it"
done
auster status; same "$RC" 0 "while stopped, status: exit 0"
auster verify; same "$RC" 0 "while stopped, verify: exit 0, every file the registry's"
auster network; same "$RC" 0 "while stopped, network: exit 0"
same "$(sed -n 6p "$DATA/builds/mac")" "router	00:00:5e:00:53:01" "network: the router recorded, in the record's form"

# the device commands while stopped: each does its work and starts nothing (no restart, front-door.md, section 9a)
cred_of ipad2 > /dev/null
n=$(wc -l < "$STUB_LOG")
auster device rename ipad2 'Hall iPad'
same "$RC" 0 "while stopped, device rename: done"
auster device revoke 'Hall iPad'
same "$RC" 0 "while stopped, device revoke: done"
grep -rqxF $'label\tHall iPad' "$DATA/door/names" && bad "while stopped, device revoke: its label is left" || ok "while stopped, device revoke: the device is gone"
auster account add Sam
same "$RC" 0 "while stopped, account add: done"
same "$(calls "$n" 'local\.auster\.\(engine\|door\)')" "" "while stopped, the device commands: no launchctl call for either job"
both_stopped "while stopped, the device commands"
cmp -s "$DATA/builds/stopped" "$W/stopped" && ok "while stopped, the device commands: builds/stopped as it was" || bad "builds/stopped changed"

n=$(wc -l < "$STUB_LOG")
auster start
same "$RC" 0 "start: exit 0"
same "$(calls "$n" "$EJOB")" "launchctl enable launchctl bootstrap " "start: the engine's job: enable, then bootstrap"
same "$(calls "$n" "$DJOB")" "launchctl enable launchctl bootstrap " "start: the front door's job: enable, then bootstrap"
door_after_engine "$n" "start again"
[ -e "$DATA/builds/stopped" ] && bad "start: builds/stopped is left" || ok "start: builds/stopped is deleted"
engine_alive && ok "start: the engine runs" || bad "start: no engine"
door_alive && ok "start: the front door runs" || bad "start: no front door"

auster stop
same "$RC" 0 "stopped again"
engine_set '*' behaviour nolisten
AU_SERVER_CHECK_SECS=4 auster start
same "$RC" 4 "a start whose check is not answered: exit 4"
outsays '`auster status` says how' "it names auster status"
[ -e "$DATA/builds/stopped" ] && bad "a failed start left builds/stopped: $(cat "$DATA/builds/stopped")" || ok "a failed start leaves no builds/stopped"
engine_set '*' behaviour ok
done_
