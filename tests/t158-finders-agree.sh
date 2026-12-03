# T158: the three finders agree (docs/plans/home-network.md, 2.1 and section 5). One table of networks, each run
# through the engine job (`start`'s code and address), the check job (the address in _update/engine) and `auster
# network` in a data root put back first (the router recorded and the address said, or its sentence for the outcome).
# The two jobs give the same answer in every row. The recorder differs from them in two rows, by design: behind
# another router, and with the home network on the second port, it records the first port's router and says that
# port's address, since a recorder stops at the first port whose router it can see. No program reads the default
# route. The installer's half is tests/t158-install-network.sh. Mutants: tests/mutants/T158a to T158c.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
job_install
export AU_CHECK_LIMIT=3
PORTS='Wi-Fi=en0|Thunderbolt Bridge=bridge0|Thunderbolt 1=en1|Thunderbolt 2=en2'
HOME_ROUTER=00:00:5e:00:53:01 OTHER_ROUTER=00:00:5e:00:53:99
NO_ADDRESS="This Mac has no network connection now, so no home network was recorded."
NO_PRIVATE="This Mac's address on its Wi-Fi or wired network is not the kind a home router gives out (a private address), so nothing was recorded."
NO_ROUTER="This Mac cannot see its router's hardware address, so nothing was recorded."
plain_routes() { grep '^route ' "$STUB_LOG" | grep -v -e ' -ifscope ' | grep -c ' get ' | tr -d ' '; }

row() { # LABEL CODE ADDRESS RECORDED VAR=VALUE... -> CODE and ADDRESS are the engine job's (the check job's address
  # is the same); RECORDED is "<router> <address>" when `auster network` records, or its sentence when it does not
  local l=$1 code=$2 addr=$3 rec=$4 mac; shift 4
  job_reset
  : > "$STUB_LOG"
  engine_job "$@"; engine_wait
  same "$EJ_CODE" "$code" "$l: the engine job says $code"
  same "$(sed -n 's/^address	//p' "$DATA/builds/$IR/start")" "$addr" "  ...its address: $addr"
  engine_job_end
  check_job "$@"
  same "$(probe_field address)" "$addr" "  ...the check job's address is the same"
  mac=$(cat "$DATA/builds/mac")
  : > "$W/answers"
  env "$@" HOME="$H" AU_TTY="$W/answers" /bin/bash "$DATA/bin/auster" network > "$W/out" 2>&1; RC=$?
  case "$rec" in
    [0-9a-f][0-9a-f]:*)
      same "$RC" 0 "  ...auster network: exit 0"
      same "$(sed -n 's/^router	//p' "$DATA/builds/mac")" "${rec% *}" "  ...it records the router ${rec% *}"
      outsays "The home network is now the one whose router is ${rec% *}, where this Mac is ${rec#* }." "  ...and says the address ${rec#* }" ;;
    *)
      same "$RC" 1 "  ...auster network: exit 1"
      same "$(sed -n 1p "$W/out")" "$rec" "  ...its sentence for the outcome"
      same "$(cat "$DATA/builds/mac")" "$mac" "  ...and builds/mac as it was" ;;
  esac
  same "$(plain_routes)" 0 "  ...and none of the three read the default route"
}

row "the home network" starting 10.0.0.5 "$HOME_ROUTER 10.0.0.5"
row "a VPN holding the default route" starting 10.0.0.5 "$HOME_ROUTER 10.0.0.5" STUB_NET_DEFAULT=utun0 "STUB_NET_SERVICES=Some VPN=|$PORTS"
row "another router" not-home - "$OTHER_ROUTER 10.0.0.5" STUB_NET_ROUTER_MAC=0:0:5e:0:53:99
row "the home network on the second port" starting 192.168.1.20 "$OTHER_ROUTER 10.0.0.5" STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 \
  STUB_NET2=en1,192.168.1.20,192.168.1.1,0:0:5e:0:53:1
row "a public address" not-home - "$NO_PRIVATE" STUB_NET_ADDR=203.0.113.7
row "no address" no-network - "$NO_ADDRESS" STUB_NET_IF=
row "only a self-assigned address" no-network - "$NO_ADDRESS" STUB_NET_ADDR=169.254.10.20
row "no ARP entry for the router" not-home - "$NO_ROUTER" STUB_NET_ROUTER_MAC=
row "an ARP entry not yet resolved" not-home - "$NO_ROUTER" 'STUB_NET_ROUTER_MAC=(incomplete)'
row "no route of the port's own" not-home - "$NO_ROUTER" STUB_NET_GATEWAY=
done_
