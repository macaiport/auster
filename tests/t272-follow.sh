# T272: the front door follows the Mac from one network connection to another (docs/plans/own-address.md, section 3). The
# program looks every ten seconds whether the Mac still has the IP address it serves at. Gone at one look, or at two not in
# a row: it goes on. Gone at two in a row with a private address at a port the job walks, the same port's new one or another
# port's: it ends, and the job, started again as launchd does, serves at that address, announced on that port's device,
# under the same name with the same certificate, launchd asked nothing. Gone with no other address, or with one
# of a virtual machine's bridge or a tunnel alone: it goes on, and is there when the address comes back. Another
# port gaining an address: it goes on.
# A port whose router is not seen yet, just after the cable is in: the job looks again, eight times at most, whatever another
# port shows, and before the rule `any` takes a first address, so the home network is served as home.
# Behind another router: `other-router`, nothing served, written before the check job is asked to look, which it is
# once for that network and this boot. Behind none: `not-home`, and it is not asked.
# Mutants: tests/mutants/T272a (one look is enough), T272b (it never ends), T272c (another port's address ends it),
# T272d (it ends with no other address there), T272e (seven looks for the router), T272f (the check job not asked), T272g
# (asked each time), T272h (two looks ever, not in a row), T272i (the same port's new address not counted), T272j (a
# bridge counted), T272k (another router believed at once), T272l (`any` takes the first address at once), T272m (the check
# job asked before the record is written).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
. "$TESTS/own-address-helpers.sh"
own_fixture || { bad "the fixture did not start"; done_; }
printf 'auster-record 1\nname\tauster-abc234\n' > "$DOOR/name"
same "$(sed -n 's/^LOOK_SECS=\([0-9]*\) .*/\1/p' "$J/auster-door")" 10 "the job's wait between two looks is ten seconds"
go_tests 'TestLook|TestAddresses'
# Each case waits 1 s for a look in place of 10, and goes by the program's log; the file DW/addresses holds the Mac's
# addresses, 127.0.0.1 the one served at
secs 60 1
has() { printf '%s\n' "$@" > "$DW/addresses.new"; mv "$DW/addresses.new" "$DW/addresses"; }
pid() { sed -n 's/^pid	//p' "$DOOR/bound" 2> /dev/null; }
runs() { kill -0 "$1" 2> /dev/null; }
back() { has "en0 127.0.0.1"; log_has "addresses again"; log_new; }
WIFI='STUB_NET2=' CABLE='STUB_NET_ADDR=; STUB_NET2=en1,10.0.0.77,10.0.0.1,0:0:5e:0:53:1'
net() { echo "export STUB_NET_ADDR=10.0.0.5 STUB_NET_ROUTER_MAC=0:0:5e:0:53:1 STUB_NET2=; $1" > "$DW/net"; }

net "$WIFI"; has "en0 127.0.0.1"
launchd
same "$(field code):$(field address):$(arg --device)" serving:10.0.0.5:en0 "on Wi-Fi: serving at its address, and announced there"
cp "$DOOR/tls/server.crt" "$DW/before.crt"
p=$(pid)
has "en0 127.0.0.1" "en1 10.0.0.77"; sleep 2.6
runs "$p" && ok "a cable put in beside Wi-Fi: it goes on" || bad "a second port's address ended it"
p=$(pid); log_new
has "en1 10.0.0.77"; log_has "look 1"; back
runs "$p" && ok "its address gone at one look: it goes on" || bad "one look was enough to end it"
p=$(pid)
has "en1 10.0.0.77"; log_has "look 1"; back
runs "$p" && ok "  ...and at another, not in a row" || bad "two looks not in a row ended it"
p=$(pid)
has "en0 169.254.7.7"; log_has "look 3" 120
runs "$p" && ok "its address gone and no other there: it goes on" || bad "it ended with nowhere to go"
back; p=$(pid)
has "bridge100 192.168.64.1" "utun4 10.2.0.2"; log_has "look 3" 120
runs "$p" && ok "only a virtual machine's bridge and a tunnel there: it goes on" || bad "it ended for an address the job does not walk"
back

moves() { # LABEL NET ADDRESSES ADDRESS DEVICE
  local n=0
  p=$(pid)
  net "$2"; : > "$STUB_LOG"; log_new; has "$3"
  gone_pid "$p" && ok "$1: it ends" || bad "$1: it never ended"
  has "$5 127.0.0.1"
  while [ "$(field address)" != "$4" ] || [ "$(pid)" = "$p" ] || [ -z "$(pid)" ]; do n=$((n + 1)); [ "$n" -le 100 ] || break; sleep 0.1; done
  same "$(field code):$(field address):$(field name)" "serving:$4:auster-abc234.local" "  ...and the job serves at the new address, under the same name"
  same "$(arg --https):$(arg --name):$(arg --device)" "$4:8485:auster-abc234.local:$5" "  ...as the program is told"
  cmp -s "$DW/before.crt" "$DOOR/tls/server.crt" && ok "  ...with the same certificate" || bad "  ...with another certificate"
  grep -q '^launchctl' "$STUB_LOG" && bad "  ...and launchd was asked something: $(grep '^launchctl' "$STUB_LOG")" || ok "  ...and launchd is asked nothing"
}
moves "a new address on the same port" "STUB_NET_ADDR=10.0.0.9" "en0 10.0.0.9" 10.0.0.9 en0
moves "Wi-Fi off, a cable in" "$CABLE" "en1 10.0.0.77" 10.0.0.77 en1
job_end; rm -f "$DW/addresses"

# The home port's router, seen only at the Nth look at it, while Wi-Fi shows another router
mkdir "$DW/late"
cat > "$DW/late/arp" <<EOF
#!/bin/bash
case "\$*" in *' en1 '*)
  n=\$((\$(cat '$DW/late/n' 2> /dev/null || echo 0) + 1)); echo \$n > '$DW/late/n'
  [ "\$n" -ge "\$(cat '$DW/late/at')" ] || { echo '? (10.0.1.1) at (incomplete) on en1 ifscope [ethernet]'; exit 0; } ;;
esac
exec '$TESTS/stubs/arp' "\$@"
EOF
chmod 755 "$DW/late/arp"
late() { rm -f "$DW/late/n"; echo "$1" > "$DW/late/at"; job PATH="$DW/late:$PATH" STUB_NET_ROUTER_MAC=0:0:5e:0:53:2 STUB_NET2=en1,10.0.1.7,10.0.1.1,0:0:5e:0:53:1; }
late 8
same "$(field code):$(field address):$(arg --device)" serving:10.0.1.7:en1 "the home network's router seen at the eighth look, another port's all along: served at home"
job_end
printf 'auster-record 1\tany\n' > "$DDATA/builds/network"
late 3
same "$(field code):$(field address):$(arg --trust)" serving:10.0.1.7:10.0.1.7:8484 "  ...under the rule any too, with its trust page"
job_end; rm "$DDATA/builds/network"

# Behind another router, and behind none
rm -f "$DOOR/start"
export STUB_LAUNCHCTL_DIR="$DW/launchctl"
mkdir "$DW/kick"
cat > "$DW/kick/launchctl" <<EOF
#!/bin/bash
case "\$*" in "kickstart gui/$(id -u)/local.auster.check") echo "\$(sed -n 's/^code	//p' '$DOOR/start' 2> /dev/null)" >> '$DW/kick/seen' ;; esac
exec '$TESTS/stubs/launchctl' "\$@"
EOF
chmod 755 "$DW/kick/launchctl"
kicks() { cat "$DW/kick/seen" 2> /dev/null | xargs; }
again() { # ROUTER -> the job's next try behind it, door/start left as it is but for its time
  local n=0
  pkill -P "$JPID" 2> /dev/null; kill "$JPID" 2> /dev/null; wait "$JPID" 2> /dev/null
  sed -i '' 's/^time	.*/time	1/' "$DOOR/start"
  env PATH="$DW/kick:$PATH" STUB_NET_ROUTER_MAC="$1" /bin/bash "$J/auster-door" >> "$DW/job.out" 2>&1 & JPID=$!
  while grep -q '^time	1$' "$DOOR/start"; do n=$((n + 1)); [ "$n" -le 150 ] || break; sleep 0.1; done
  sleep 0.5
}
job PATH="$DW/kick:$PATH" STUB_NET_ROUTER_MAC=0:0:5e:0:53:2
sleep 0.5
same "$(field code):$(field address):$(field trust)" other-router:-:- "behind another router: other-router"
[ -e "$DW/fd-args" ] && bad "  ...and the program started" || ok "  ...and no program"
same "$(kicks)" other-router "  ...and the check job is asked to look, after that is written"
again 0:0:5e:0:53:2
same "$(field code):$(kicks)" other-router:other-router "  ...once, not again at the job's next try"
sed -i '' 's/^boot	.*/boot	00000000-0000-0000-0000-000000000000/' "$DOOR/start"
again 0:0:5e:0:53:2
same "$(kicks)" "other-router other-router" "  ...and once more after the Mac has started anew"
again ''
same "$(field code):$(kicks)" "not-home:other-router other-router" "no router seen: not-home, and the check job is not asked"
job_end
done_
