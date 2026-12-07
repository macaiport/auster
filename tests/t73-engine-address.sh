# T73: the home address (B4 step 5, BD9; docs/plans/home-network.md, 2.1). The engine job walks the Mac's Wi-Fi and
# wired ports in macOS's service order, each by its own address, route and router, and never reads the default
# route: a VPN that holds it changes nothing. On the home network `start` holds the home address, where the front door
# serves, also on a second port in the order, and on the first of two; arp may write the router's address with
# capitals and leading zeros. The engine itself listens on 127.0.0.1 alone, at the engine's port from door/ports, with
# its own loopback origin as its one CORS origin (docs/plans/front-door.md, sections 9a and 10; the row "The engine off
# the network" is T70's, mutant T70f). A port with a public address or one in 172.32/16, a router that is not the one
# recorded in builds/mac, no ARP entry or one not resolved, a route that names another device, or no route of the
# port's own: `start` says not-home and no engine is started. A device the service order names that is no hardware
# port is no port at all: no-network. A device whose name does not fit the pattern is never asked about.
# Mutants: tests/mutants/T73a to T73h (T73c: the engine on every address).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
same "$(sed -n 's/^router	//p' "$DATA/builds/mac")" 00:00:5e:00:53:01 "builds/mac records the router of the install"

arg_() { sed -n "/^$2\$/{n;p;}" "$1/args"; }   # START OPTION -> the value the engine of that start was given
plain_routes() { grep '^route ' "$STUB_LOG" | grep -v -e ' -ifscope ' | grep -c ' get ' | tr -d ' '; }
PORTS='Wi-Fi=en0|Thunderbolt Bridge=bridge0|Thunderbolt 1=en1|Thunderbolt 2=en2'

away() { # CODE LABEL VAR=VALUE...
  local c=$1 l=$2; shift 2
  : > "$STUB_LOG"
  engine_job "$@"; engine_wait
  same "$EJ_CODE" "$c" "$l: start says $c"
  same "$(sed -n 's/^address	//p' "$DATA/builds/$IR/start")" - "$l: start holds no address"
  same "$(starts)" "$NSTARTS" "$l: no engine started"
  same "$(plain_routes)" 0 "$l: the default route is never read"
  engine_job_end
}
away not-home "a public address" STUB_NET_ADDR=203.0.113.7
away not-home "an address in 172.32/16" STUB_NET_ADDR=172.32.0.9
away not-home "another router" STUB_NET_ROUTER_MAC=0:0:5e:0:53:99
grep -qF 'not-home: this Mac is not on the home network Auster was installed on, and the engine listens nowhere else. It waits' "$W/engine-job.out" &&
  ok "another router: the job's own sentence, as it was" || bad "another router: the job said $(tail -1 "$W/engine-job.out")"
away not-home "no arp entry for the router" STUB_NET_ROUTER_MAC=
away not-home "an arp entry not yet resolved" 'STUB_NET_ROUTER_MAC=(incomplete)'
away not-home "a hardware address of five parts" STUB_NET_ROUTER_MAC=0:0:5e:0:53
away not-home "a port whose own route names another device" STUB_NET_ROUTE_IF=en5
away not-home "a gateway that is no IPv4 address" 'STUB_NET_GATEWAY=link#12'
away not-home "no route of the port's own" STUB_NET_GATEWAY=
away no-network "the home network on a device that is no hardware port" STUB_NET_IF=en7 "STUB_NET_SERVICES=Ghost=en7|$PORTS"
away no-network "an address with a part over 255" STUB_NET_ADDR=999.1.1.1

: > "$STUB_LOG"
engine_job STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 "STUB_NET_SERVICES=Wi-Fi=en0|Wi-Fi again=en0|Thunderbolt 1=en1"; engine_wait
same "$EJ_CODE" not-home "a device named twice: start says not-home"
same "$(grep -c '^ipconfig getifaddr en0$' "$STUB_LOG" | tr -d ' ')" 1 "a device named twice: asked about once"
engine_job_end

home() { # LABEL ADDRESS VAR=VALUE...
  local l=$1 a=$2; shift 2
  : > "$STUB_LOG"
  engine_job "$@"; engine_wait
  same "$EJ_CODE" starting "$l: start says starting"
  same "$(sed -n 's/^address	//p' "$DATA/builds/$IR/start")" "$a" "$l: start holds the home address"
  if [ -n "$EJ_START" ]; then
    same "$(arg_ "$EJ_START" --host)" 127.0.0.1 "$l: it listens on 127.0.0.1 alone, not on $a, where the front door serves"
    same "$(arg_ "$EJ_START" --port)" "$EP" "$l: at the engine's port from door/ports"
    same "$(arg_ "$EJ_START" --cors-origins)" "http://127.0.0.1:$EP" "$l: its one CORS origin is its own loopback origin"
  else
    bad "$l: no engine started"
  fi
  same "$(plain_routes)" 0 "$l: the default route is never read"
  engine_job_end
}
home "the home network" 10.0.0.5
home "arp with capitals and leading zeros" 10.0.0.5 STUB_NET_ROUTER_MAC=00:00:5E:00:53:01
home "a home network in 172.16/12" 172.20.1.2 STUB_NET_ADDR=172.20.1.2
home "a VPN holding the default route" 10.0.0.5 STUB_NET_DEFAULT=utun0
home "a VPN's service first in the order" 10.0.0.5 STUB_NET_DEFAULT=utun0 "STUB_NET_SERVICES=Some VPN=|$PORTS"
home "the home network on the second port, the first behind another router" 192.168.1.20 STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 \
  STUB_NET2=en1,192.168.1.20,192.168.1.1,0:0:5e:0:53:1
home "two ports on the home network: the first in the service order, though the hardware ports list it second" 10.0.0.9 \
  "STUB_NET_SERVICES=Thunderbolt 1=en1|Wi-Fi=en0" STUB_NET2=en1,10.0.0.9,10.0.0.1,0:0:5e:0:53:1

# Names: each odd device is in the hardware ports' list too, so that the pattern alone keeps it out
ODD="Capitals=EN0|Long=abcdefghijklmnopq|Shell=\$(touch $W/made)"
home "odd device names in the service order" 10.0.0.5 "STUB_NET_SERVICES=$ODD|$PORTS" "STUB_NET_PORTS=$ODD|$PORTS"
grep -q -e 'EN0' -e 'abcdefghijklmnopq' -e 'touch' "$STUB_LOG" && bad "odd device names: one was asked about: $(grep -e EN0 -e abcdefghijklmnopq -e touch "$STUB_LOG" | head -1)" ||
  ok "odd device names: none is asked about"
[ -e "$W/made" ] && bad "odd device names: a name was run as a command" || ok "odd device names: none is run"
done_
