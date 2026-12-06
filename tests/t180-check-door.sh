# T180: the check job and the front door (docs/plans/front-door.md, sections 9a, 10 and 15: The engine's port, The check
# job). After an install, with the engine started by its job on 127.0.0.1 at the engine's port and the front door
# running: the check job asks the engine at the engine's port, then the front door's loopback listener, 127.0.0.1 at the
# old port, with door/probe, and gives ok; it sends nothing to the home address. With the front door stopped and the
# engine up: door, notified on the second run in a row and not the first, and once only, in the sentence door/start's
# code chooses (cert, ports, or any other); `auster status` names the front door and the door job's last start. With
# door/probe missing: door. With the engine stopped as well: down, which names the engine, never the front door. A front
# door that answers a request with no credential: open.
# Mutants: tests/mutants/T180a (the probe through the front door skipped), T180b (the probe's record written with no
# account: door/probe answered as a device of the household account, section 15: The probe).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
job_install
export AU_CHECK_LIMIT=3
DOOR=$DATA/door
fresh() { rm -f "$DATA/_update/engine"; : > "$STUB_NOTIFY_LOG"; rm -rf "$STUB_CURL_DIR/requests"; }
told() { # LABEL N [SENTENCE-PART] -> N notifications so far, the last holding SENTENCE-PART
  same "$(notes)" "$2" "$1: $2 notifications so far"
  [ -z "${3:-}" ] || case "$(last_note)" in *"$3"*) ok "$1: the notification says: $3" ;; *) bad "$1: the notification: $(last_note)" ;; esac
}
door_start() { # CODE -> door/start as the door job writes it
  printf 'auster-record 1\ncode\t%s\naddress\t10.0.0.5\ntrust\t10.0.0.5\nname\ttest-mac.local\nboot\t%s\ntime\t%s\n' "$1" \
    "$(sysctl -n kern.bootsessionuuid)" "$(date +%s)" > "$DOOR/start.new" && mv "$DOOR/start.new" "$DOOR/start"
}
door_alive() { local p; p=$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/doors/8484" 2>/dev/null); [ -n "$p" ] && kill -0 "$p" 2>/dev/null; }

door_alive && ok "the install left the front door running" || bad "no front door after the install: $(tail -n 5 "$DATA/logs/door.log")"
engine_job; engine_wait
same "$EJ_CODE" starting "the engine runs"
same "$(sed -n 's/^hosts=//p' "$STUB_ENGINE_DIR/ports/$EP")" 127.0.0.1 "the engine listens on 127.0.0.1 alone"

fresh; check_job
same "$(probe_field probe 1)" ok "engine and front door up: ok"
r=$(requests "127.0.0.1:$EP" | wc -l | tr -d ' ')
[ "$r" -ge 1 ] && ok "the engine was asked at its own port ($r requests)" || bad "nothing asked of 127.0.0.1:$EP: $(requests)"
same "$(requests 127.0.0.1:8484 | sort -u)" "GET http://127.0.0.1:8484/v1/models" "the front door was asked at its loopback listener, at the old port"
same "$(requests 10.0.0.5:8484; requests 10.0.0.5:8485; requests test-mac.local:8485)" "" "nothing was sent to the home address or the .local name"
told "up" 0

launchctl bootout "gui/$UIDN/local.auster.door"
for i in $(seq 100); do door_alive || break; sleep 0.1; done
door_alive && bad "the front door did not stop"
door_start cert
fresh; check_job
same "$(probe_field probe 1)" door "front door down, engine up: door"
told "door, the first run" 0
check_job
told "door, the second run in a row" 1 "its certificate could not be made"
check_job
told "door, the third run" 1
auster status
outsays "the engine answered, but the front door did not (door)" "status names the front door"
outsays "The door job's last start: the front door's certificate could not be made" "status gives the door job's last start"

door_start ports
fresh; check_job; check_job
told "door with ports" 1 "its ports are not recorded as it needs them"
door_start serving
fresh; check_job; check_job
told "door, serving recorded" 1 "did not answer its check twice in a row, though its engine did"

launchctl bootstrap "gui/$UIDN" "$H/Library/LaunchAgents/local.auster.door.plist"
for i in $(seq 100); do door_alive && break; sleep 0.1; done
door_alive && ok "the front door started again" || bad "the front door did not start again"
fresh; check_job
same "$(probe_field probe 1)" ok "front door up again: ok"
mv "$DOOR/probe" "$W/probe"
fresh; check_job
same "$(probe_field probe 1)" door "door/probe missing: door"
mv "$W/probe" "$DOOR/probe"

sed 's/^open=0$/open=1/' "$STUB_ENGINE_DIR/doors/8484" > "$W/door-open" && mv "$W/door-open" "$STUB_ENGINE_DIR/doors/8484"
fresh; check_job
same "$(probe_field probe 1)" open "a front door that answers with no credential: open"
told "open" 1 ""
sed 's/^open=1$/open=0/' "$STUB_ENGINE_DIR/doors/8484" > "$W/door-shut" && mv "$W/door-shut" "$STUB_ENGINE_DIR/doors/8484"

engine_job_end
for i in $(seq 100); do [ -f "$STUB_ENGINE_DIR/ports/$EP" ] || break; sleep 0.1; done
launchctl bootout "gui/$UIDN/local.auster.door"
fresh; check_job
same "$(probe_field probe 1)" down "engine and front door down: down"
check_job
case "$(last_note)" in *"front door"*) bad "the engine's sentence names the front door: $(last_note)" ;; *) ok "down names the engine, not the front door" ;; esac
done_
