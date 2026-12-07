# T114: `auster restart` restarts both jobs, the engine's and then the front door's (kickstart -k of each), makes the
# server check through the front door (B6, B3 step 13; docs/plans/front-door.md, section 10), and exits 0 when it
# passes and 4 otherwise. A front door that answers a request with no credential after it stops the engine and the
# front door as T107 says (disable, then bootout, each; builds/stopped says open) and names `auster start`; a keyed
# question not answered, by an engine or a front door that does not listen, names `auster status` and stops nothing.
# The launchctl calls are counted for each job. The key commands this test covered too (`auster key add` and `auster
# key revoke`) are gone with keys/: pairing and `auster device revoke` restart nothing and make no check (section 9a),
# which T179 tests.
# Mutants: tests/mutants/T114a (restart without the server check), T114b (restart the engine's job alone, not the front
# door's), T114c (exit 0 after a failed server check).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
engine_up
calls() { # N LABEL -> the stub launchctl's calls after line N of STUB_LOG that start, stop or change LABEL's job
  tail -n +$(($1 + 1)) "$STUB_LOG" | grep "^launchctl \(enable\|disable\|bootstrap\|bootout\|kickstart\) .*$2" |
    cut -d' ' -f1-2 | tr '\n' ' '
}

restarted() { # N LABEL: both jobs kickstarted once, and nothing else
  same "$(calls "$1" "$EJOB")" "launchctl kickstart " "$2: the engine's job restarted"
  same "$(calls "$1" "$DJOB")" "launchctl kickstart " "$2: then the front door's"
}
passed() { # LABEL: after the command, a passed check
  same "$RC" 0 "$1: exit 0"
  outsays "The server answered through its front door" "$1: the check passed"
  [ -e "$DATA/builds/stopped" ] && bad "$1: builds/stopped was written" || ok "$1: no builds/stopped"
  engine_alive && ok "$1: the engine runs" || bad "$1: no engine"
  loaded "$DJOB" && ok "$1: the front door's job is loaded" || bad "$1: the front door's job is not loaded"
}
open_() { # N LABEL: after the command, a request with no credential was answered
  same "$RC" 4 "$2, open: exit 4"
  outsays "the front door did not refuse a request that carried no credential" "$2, open: it says the front door was open"
  outsays '`auster start`, which starts it' "$2, open: it names auster start"
  same "$(cut -f1,2 "$DATA/builds/stopped" 2>/dev/null)" "auster-record 1	open" "$2, open: builds/stopped says open"
  same "$(override "$EJOB")" disabled "$2, open: the engine's label is disabled"
  loaded "$EJOB" && bad "$2, open: the engine's job is still loaded" || ok "$2, open: and booted out"
  engine_alive && bad "$2, open: the engine still runs" || ok "$2, open: the engine is stopped"
  same "$(override "$DJOB")" disabled "$2, open: the front door's label is disabled"
  loaded "$DJOB" && bad "$2, open: the front door's job is still loaded" || ok "$2, open: and booted out"
  same "$(calls "$1" "$EJOB")" "launchctl kickstart launchctl disable launchctl bootout " "$2, open: the engine restarted, then disabled, then booted out"
  same "$(calls "$1" "$DJOB")" "launchctl kickstart launchctl disable launchctl bootout " "$2, open: the front door the same"
  door_set ok
  auster start; same "$RC" 0 "$2, open: auster start, the front door refusing as it should, passes"
}
unanswered() { # N LABEL: after the command, the keyed question was not answered
  same "$RC" 4 "$2, not answered: exit 4"
  outsays '`auster status` says how' "$2, not answered: it names auster status"
  [ -e "$DATA/builds/stopped" ] && bad "$2, not answered: builds/stopped was written" || ok "$2, not answered: no builds/stopped"
  restarted "$1" "$2, not answered"
  same "$(override "$EJOB") $(override "$DJOB")" "enabled enabled" "$2, not answered: neither label is disabled"
  loaded "$EJOB" && loaded "$DJOB" && ok "$2, not answered: both jobs still loaded" || bad "$2, not answered: a job was booted out"
  engine_set '*' behaviour ok; door_set ok
  auster restart; same "$RC" 0 "$2, not answered: a restart, the engine and the front door answering as they should, passes"
}

n=$(wc -l < "$STUB_LOG") s=$(starts) d=$(ls "$STUB_ENGINE_DIR/door-starts" | wc -l)
auster restart; passed "restart"
restarted "$n" "restart"
same "$(starts)" $((s + 1)) "restart: the engine was started again"
same "$(ls "$STUB_ENGINE_DIR/door-starts" | wc -l | tr -d ' ')" $((d + 1)) "restart: and the front door"

door_set open; n=$(wc -l < "$STUB_LOG"); auster restart; open_ "$n" "restart"
engine_set '*' behaviour nolisten; n=$(wc -l < "$STUB_LOG"); AU_SERVER_CHECK_SECS=4 auster restart
unanswered "$n" "restart, the engine not listening"
door_set nolisten; n=$(wc -l < "$STUB_LOG"); AU_SERVER_CHECK_SECS=4 auster restart
unanswered "$n" "restart, the front door not listening"
done_
