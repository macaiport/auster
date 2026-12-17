# T100, the update's half (U4; B3 step 4, D3.6, BD9): an update does not record the home network's
# router again; only a first install and `auster network` do. With the Mac now behind another router and under another name, an update that changes nothing (a second paste) and one answered no each leave
# builds/mac byte for byte as it was. A yes to a change of build (fetched, tested and switched
# to) and a yes to a change of setting each write `mac` once (U5), with the GPU limit measured (50,000 MiB by the test
# variable for the setting) and the router and keep-awake of the install; after
# either switch the door job and the engine job each find the Mac off its home network (door/start and the engine's
# start say other-router and not-home) and the server check is not answered (exit 4), giving the door job's other-router in words, until
# `auster network` records the new router. Mutants: tests/mutants/T100a (record the router at every update), T100b
# (write the router the Mac is behind now into `mac` after the yes).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
mac=$(cat "$DATA/builds/mac");
same "$(sed -n 6p "$DATA/builds/mac")" "router	00:00:5e:00:53:01" "the install recorded the router"
export STUB_NET_ROUTER_MAC=0:0:5e:0:53:2 STUB_LOCALHOSTNAME=other-mac
off_home() { # LABEL: both jobs found the Mac off its home network
  same "$(sed -n 's/^code	//p' "$DATA/door/start")" other-router "$1: door/start says other-router"
  same "$(sed -n 's/^code	//p' "$DATA/builds/$IR/start")" not-home "  ...and the engine's start says not-home"
}
kept() { # LABEL
  same "$(cat "$DATA/builds/mac")" "$mac" "$1: builds/mac as it was, the router of the install"
}
repaste ''
same "$RC" 0 "behind another router, a second paste that changes nothing: exit 0"
kept "a second paste"
waiting_b1
update_run $'no\n'
same "$RC" 1 "an update answered no: exit 1"
kept "answered no"
AU_SERVER_CHECK_SECS=4 update_run $'yes\n'
same "$RC" 4 "an update answered yes to a change of build, behind another router: exit 4, the engine off its home network"
says "this Mac is on a network Auster doesn't know, so the door job did not start the front door (other-router)." "  ...the switch's server check: the door job says other-router, in words"
off_home "  ...after the switch"
same "$(sed -n 6,7p "$DATA/builds/mac")" "$(printf '%s\n' "$mac" | sed -n 6,7p)" "  ...builds/mac's router and keep-awake those of the install"
[ -f "$DATA/store/$SA" ] || cp "$W/pristine/store/$SA" "$DATA/store/$SA"   # the yes above fetched it
serving_put "$IB1" "$IMA" 4 16384 36.9
AU_GPU_MIB=50000 AU_SERVER_CHECK_SECS=4 update_run $'yes\n'
same "$RC" 4 "a change of setting answered yes, behind another router: exit 4, the engine off its home network"
says "this Mac is on a network Auster doesn't know, so the door job did not start the front door (other-router)." "  ...the door job says other-router, in words"
off_home "  ...after the change of setting"
same "$(sed -n 2p "$DATA/builds/mac")" "gpu-mib	50000" "  ...builds/mac written with the GPU limit this run measured"
same "$(sed -n 6,7p "$DATA/builds/mac")" "$(printf '%s\n' "$mac" | sed -n 6,7p)" "  ...and the router and keep-awake of the install"
done_
