# T159, the two jobs and the words under the rule `any` (docs/plans/home-network.md, 2.2, 3.1 to 3.4, 3.8), the
# record written by hand. The engine job, its engine on 127.0.0.1 alone since the front door (docs/plans/front-door.md,
# section 7): at home `start` holds the home address, also when an earlier port in the order is on another network with
# a router; behind another router it holds that port's address, a VPN holding the default route or not, the router's
# hardware address seen or not, and with a builds/mac that does not read; with only a port that has a private address
# and no route of its own, or whose route names another device, or only a public address, `start` says not-home, and the
# job's log says 3.4's sentence; with no address, no-network. The default route is never read.
# The words while the last start says not-home: `auster status` says 3.1's two lines for `any` (no "starts by
# itself" while stopped, and never the line for a new router), `auster open`, plain and --app, 3.3's one sentence for
# either code in the door job's start, and `auster restart`, its check not answered, 3.2's reason for the door job,
# after saying that it checks the server on the network this Mac is on. `auster start`, behind another router, says the
# same of its check, which passes there.
# The check job finds the address by the same rule; a changed address sends S_ADDRESS_ANY and an open front door
# (door_set) S_OPEN_ANY, each once; and a server not found, the last start not-home, gets today's sentence and never the
# one that says the Mac is not on its home network.
# Mutants: tests/mutants/T159f (under `any` the home network not looked for first), T159g (the fallback takes a port
# with no route of its own), T159m (`auster start` says that it checks the server on the home network).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
export AU_CHECK_LIMIT=3
N="$DATA/builds/network"
START="$DATA/builds/$IR/start" STOPPED="$DATA/builds/stopped"
BOOT=$(sysctl -n kern.bootsessionuuid)
printf 'auster-record 1\tany\n' > "$N"; chmod 600 "$N"
cp -p "$N" "$W/pristine/builds/network"   # job_reset puts the data root back with the setting on
ELSE=(STUB_NET_ADDR=192.168.7.20 STUB_NET_GATEWAY=192.168.7.1 STUB_NET_ROUTER_MAC=0:0:5e:0:53:99)   # not the home network
plain_routes() { grep '^route ' "$STUB_LOG" | grep -v -e ' -ifscope ' | grep -c ' get ' | tr -d ' '; }

# --- the engine job
starts_on() { # LABEL ADDRESS VAR=VALUE...
  local l=$1 a=$2; shift 2
  : > "$STUB_LOG"
  engine_job "$@"; engine_wait
  same "$EJ_CODE" starting "$l: start says starting"
  same "$(sed -n 's/^address	//p' "$START")" "$a" "  ...and holds $a"
  if [ -n "$EJ_START" ]; then
    same "$(sed -n '/^--host$/{n;p;}' "$EJ_START/args")" 127.0.0.1 "  ...the engine listens on 127.0.0.1 only: $a is where the front door serves"
  else
    bad "  ...no engine started"
  fi
  same "$(plain_routes)" 0 "  ...the default route is never read"
  engine_job_end
}
stays_down() { # CODE LABEL VAR=VALUE...
  local c=$1 l=$2; shift 2
  : > "$STUB_LOG"
  engine_job "$@"; engine_wait
  same "$EJ_CODE" "$c" "$l: start says $c"
  same "$(sed -n 's/^address	//p' "$START")" - "  ...and holds no address"
  same "$(starts)" "$NSTARTS" "  ...no engine started"
  same "$(plain_routes)" 0 "  ...the default route is never read"
  engine_job_end
}
starts_on "at home" 10.0.0.5
starts_on "at home on the second port, the first behind another router" 192.168.1.20 STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 \
  STUB_NET2=en1,192.168.1.20,192.168.1.1,0:0:5e:0:53:1
starts_on "behind another router" 192.168.7.20 "${ELSE[@]}"
starts_on "behind another router, a VPN holding the default route" 192.168.7.20 "${ELSE[@]}" STUB_NET_DEFAULT=utun0
starts_on "behind a router whose hardware address cannot be seen" 192.168.7.20 "${ELSE[@]}" STUB_NET_ROUTER_MAC=
starts_on "two ports behind other routers: the first in the order" 192.168.7.20 "${ELSE[@]}" STUB_NET2=en1,192.168.9.4,192.168.9.1,0:0:5e:0:53:77
starts_on "the first port with no route of its own, the second behind another router" 192.168.9.4 STUB_NET_GATEWAY= \
  STUB_NET2=en1,192.168.9.4,192.168.9.1,0:0:5e:0:53:77
printf 'more\tthan it holds\n' >> "$DATA/builds/mac"
starts_on "behind another router, with a builds/mac that does not read" 192.168.7.20 "${ELSE[@]}"
job_reset

: > "$W/engine-job.out"
stays_down not-home "a private address and no route of the port's own" STUB_NET_GATEWAY=
grep -qF 'not-home: this Mac has no Wi-Fi or wired network the engine can listen on. It waits' "$W/engine-job.out" &&
  ok "  ...the job's log says 3.4's sentence for the rule any" || bad "  ...the job said: $(tail -n 1 "$W/engine-job.out")"
grep -q 'home network Auster was installed on' "$W/engine-job.out" && bad "  ...and the home rule's sentence too" || ok "  ...and not the home rule's"
stays_down not-home "a port whose own route names another device" STUB_NET_ROUTE_IF=en5
stays_down not-home "only a public address" STUB_NET_ADDR=203.0.113.7
stays_down no-network "no port with an address" STUB_NET_IF=

# --- the words, the last start not-home
start_is() { printf 'auster-record 1\ncode\t%s\naddress\t-\nboot\t%s\ntime\t%s\n' "$1" "$BOOT" "$(date +%s)" > "$START"; }
L1="The engine job's last start: this Mac had no Wi-Fi or wired network that the server could answer on, so it did not start the engine (not-home)."
L2="The server starts by itself, within about a minute, once this Mac is on one."
LN="The engine job's last start: this Mac had no network connection, so it did not start the engine (no-network)."
start_is not-home
auster status < /dev/null
same "$(grep -xF -A1 -- "$L1" "$W/out")" "$L1
$L2" "status, the last start not-home, the rule any: its sentence with the code, then that the server starts by itself"
same "$(grep -c -e 'If the router at home is new' -e 'home network Auster was installed on' "$W/out" | tr -d ' ')" 0 "  ...and nothing of the home rule's lines"
printf 'auster-record 1\thousehold\t2026-11-28T09:15:00Z\n' > "$STOPPED"
auster status < /dev/null
outsays "$L1" "status, not-home while stopped: the sentence"
same "$(grep -c 'starts by itself' "$W/out" | tr -d ' ')" 0 "  ...and no \"starts by itself\""
rm -f "$STOPPED"
start_is no-network
auster status < /dev/null
outsays "$LN" "status, the last start no-network, the rule any: its sentence, as under the home rule"
same "$(grep -c 'starts by itself' "$W/out" | tr -d ' ')" 0 "  ...and no line after it"

OPEN="Auster's server is not running: this Mac had no Wi-Fi or wired network that it could answer on. It starts by itself, within about a minute, once this Mac is on one."
mark() { M=$(wc -l < "$STUB_LOG"); : > "$STUB_ALERT_LOG"; }
opens() { tail -n +$((M + 1)) "$STUB_LOG" | grep '^open ' || true; }
cp -p "$DATA/door/start" "$W/door-start"
for c in not-home no-network; do
  start_is "$c"
  printf "auster-record 1\ncode\t%s\naddress\t-\ntrust\t-\nname\t-\nboot\t%s\ntime\t%s\n" "$c" "$BOOT" "$(date +%s)" > "$DATA/door/start"   # auster open reads the door job's start
  mark; auster open
  same "$RC:$(cat "$W/out")" "1:$OPEN" "open, the last start $c, the rule any: exit 1 and 3.3's one sentence"
  same "$(opens)" "" "  ...opens nothing"
  mark; auster open --app
  same "$RC:$(cat "$W/out")" "1:" "open --app, the last start $c: exit 1, nothing printed"
  same "$(wc -l < "$STUB_ALERT_LOG" | tr -d ' '):$(cut -f2- "$STUB_ALERT_LOG")" "1:$OPEN" "  ...one alert, its argument the sentence"
  same "$(opens)" "" "  ...opens nothing"
done
rm -f "$START"
cp -p "$W/door-start" "$DATA/door/start"

# --- the check job
S_ADDRESS_ANY="This Mac's network address has changed, so devices cannot reach Auster's server. auster restart moves the server to the new address, on whichever network this Mac is on now."
S_OPEN_ANY="Auster's server on this Mac did not refuse a request that carried no credential, so anyone on its network may be able to use it. auster restart checks it again, and stops it if it is still open."
S_FAILED="Auster's server on this Mac did not answer its check twice in a row. auster status says how the engine's last start went."
fresh() { job_reset; : > "$STUB_NOTIFY_LOG"; }
door_at() { sed "s/^address	.*/address	$1/" "$DATA/door/start" > "$W/door-start" && cat "$W/door-start" > "$DATA/door/start"; }   # ADDRESS -> the front door serves there

fresh
engine_job "${ELSE[@]}"; engine_wait; door_at 192.168.7.20
same "$EJ_CODE" starting "behind another router, the rule any: the engine runs"
check_job "${ELSE[@]}"
same "$(probe_field probe)" ok "  ...the check job's probe is answered there"
same "$(probe_field address)" 192.168.7.20 "  ...at the address the same rule finds"
same "$(notes)" 0 "  ...and nothing is notified"
check_job
same "$(notes):$(last_note)" "1:$S_ADDRESS_ANY" "the Mac then at home, the front door still on the other address: one notification, S_ADDRESS_ANY"
check_job
same "$(notes)" 1 "  ...and once only"
engine_job_end

fresh
engine_job; engine_wait; door_at 10.0.0.5
check_job
same "$(probe_field probe):$(probe_field address):$(notes)" ok:10.0.0.5:0 "at home, the rule any: the probe answered at the home address, nothing notified"
check_job "${ELSE[@]}"
same "$(notes):$(last_note)" "1:$S_ADDRESS_ANY" "the Mac then behind another router: one notification, S_ADDRESS_ANY"
: > "$STUB_NOTIFY_LOG"; rm -f "$DATA/_update/engine"
door_set open
check_job
same "$(probe_field probe)" open "a front door that answers a request with no credential: open"
same "$(notes):$(last_note)" "1:$S_OPEN_ANY" "  ...one notification, S_OPEN_ANY"
check_job
same "$(notes)" 1 "  ...and once only"
door_set ok
engine_job_end

fresh
engine_job STUB_NET_GATEWAY=; engine_wait
same "$EJ_CODE" not-home "no route of the port's own, the rule any: the engine job says not-home"
engine_job_end
check_job STUB_NET_GATEWAY=
same "$(probe_field probe):$(probe_field address)" down:- "the check job finds no server, and no address"
same "$(notes)" 0 "  ...the first check that finds none: no notification"
check_job STUB_NET_GATEWAY=
same "$(notes):$(last_note)" "1:$S_FAILED" "  ...the second: today's sentence, and not the one for a Mac away from home"
fresh
start_is not-home
check_job STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 STUB_NET_GATEWAY=; check_job STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 STUB_NET_GATEWAY=
same "$(notes):$(last_note)" "1:$S_FAILED" "a start that says not-home, the Mac behind another router with no route: today's sentence again"
grep -q 'not on its home network' "$STUB_NOTIFY_LOG" && bad "the sentence for a Mac away from home was sent under the rule any" ||
  ok "the sentence for a Mac away from home is never sent under the rule any"

# --- auster restart, its check not answered
fresh
engine_up
STUB_NET_GATEWAY= AU_SERVER_CHECK_SECS=15 auster restart   # the door job looks for a router for 8 s
same "$RC" 4 "auster restart with no network the server can answer on, the rule any: exit 4"
outsays "Auster's server is restarting. Checking it on the network this Mac is on..." "  ...its first line says where the check is made, and not \"on the home network\""
same "$(grep -c 'on the home network\.\.\.' "$W/out" | tr -d ' ')" 0 "  ...the home rule's line is not said"
outsays "The server did not answer its check within 15 s: this Mac had no Wi-Fi or wired network that the server could answer on, so the door job did not start the front door (not-home)." \
  "  ...3.2's reason for the rule any, the code after it"
outsays "\`auster status\` says how the engine's last start went." "  ...and it names auster status"

# --- auster start, behind another router
fresh
STUB_NET_ADDR=192.168.7.20 STUB_NET_GATEWAY=192.168.7.1 STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 auster start
same "$RC" 0 "auster start behind another router, the rule any: exit 0 after a passed check"
outsays "Auster's server is starting. Checking it on the network this Mac is on..." "  ...its first line says where the check is made"
same "$(grep -c 'on the home network\.\.\.' "$W/out" | tr -d ' ')" 0 "  ...the home rule's line is not said"
same "$(sed -n 's/^address	//p' "$START")" 192.168.7.20 "  ...and the server answers at that network's address"
done_
