# T273: what is said on the Mac about Auster's own address (docs/plans/own-address.md, section 4): `auster status`, an alert
# before the page when Auster is opened there, and the check job's notification, once for each thing that happens and not
# at every run. Another device with the address (door/bound says in-use), and macOS not announcing it (failed): all three
# say it, it ends when the address is announced again, and a second time is said again. An announcement not
# answered yet (no): nothing. Nor while the front door does not serve, the program door/bound names is gone, or the address it
# serves at has left the Mac, as in a router's outage. The Mac renamed, and the front door gone by itself to another port's
# address while the engine's job still names the old one: nothing. The front door still at an address the Mac has
# no longer: said as before. door/name unreadable: no sentence of its own, and `auster status` gives the reason.
# On another router (door/start's other-router): said at the first look, the engine up or down, with no probe made, once, and
# no other sentence on the server after it; with a battery, not at a look ten minutes later, but at one three hours later, and
# a time at home between begins that again. Not of an earlier boot's record, under the rule `any`, or while stopped.
# `auster network --any` says that the address is announced on other networks too.
# Mutants: tests/mutants/T273a (in-use not notified), T273b (failed not notified), T273c (said at every run), T273d
# (status without the two), T273e (the address compared with the engine's, not the front door's), T273f (a program gone
# believed), T273g (read when the front door does not serve), T273h (said in an outage), T273i (no alert before the page),
# T273j (another router said at the next look only), T273k (said at once with a battery), T273l (at any second look), T273m
# (said again as the engine's), T273n (said of an earlier boot's record), T273o (status believes a program gone), T273p
# (a time at home between forgotten).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
job_install
export AU_CHECK_LIMIT=3
DOOR=$DATA/door
fresh() { rm -f "$DATA/_update/engine"; : > "$STUB_NOTIFY_LOG"; }
told() { # LABEL N [SENTENCE-PART] -> N notifications so far, the last holding SENTENCE-PART
  same "$(notes)" "$2" "$1: $2 notifications so far"
  [ -z "${3:-}" ] || case "$(last_note)" in *"$3"*) ok "  ...it says: $3" ;; *) bad "  ...the notification: $(last_note)" ;; esac
}
bound() { # WORD -> door/bound with that word for its announcement
  sed "s/^announced	.*/announced	$1/" "$DOOR/bound" > "$W/bound" && cat "$W/bound" > "$DOOR/bound"
}
start() { # CODE [ADDRESS] -> door/start as the door job writes it
  printf 'auster-record 1\ncode\t%s\naddress\t%s\ntrust\t-\nname\t%s\nboot\t%s\ntime\t%s\n' "$1" "${2:-10.0.0.5}" "$(own_name)" \
    "$(sysctl -n kern.bootsessionuuid)" "$(date +%s)" > "$DOOR/start.new" && mv "$DOOR/start.new" "$DOOR/start"
}
quiet() { # LABEL -> status says neither sentence on the announcement nor that the address changed
  auster status
  grep -q -e "using Auster's address" -e "can't find Auster" -e 'address has changed' -e 'network name' "$W/out" && bad "$1: status says: $(grep -e "Auster's address" -e "can't find" -e 'has changed' -e 'network name' "$W/out")" ||
    ok "$1: status says nothing of it"
}
engine_job; engine_wait
same "$EJ_CODE:$(sed -n 's/^announced	//p' "$DOOR/bound")" starting:yes "the engine runs, and the address is announced"

fresh; check_job
told "all well" 0; quiet "all well"
bound no; check_job
told "the announcement not answered yet" 0; quiet "  ...the same"

IN_USE="Another device on this network is using Auster's address, so your devices can't find this Mac. If Auster was moved here from another Mac, shut that Mac down, or run auster stop there. Auster tries again every minute."
FAILED="Your devices can't find Auster, because macOS is not announcing its address. Auster tries again every minute. If this goes on for more than a few minutes, restart this Mac."
opened() { # SENTENCE -> `open --app`: one alert, SENTENCE, none when it is empty, and the page opened all the same
  : > "$STUB_ALERT_LOG"; : > "$STUB_LOG"
  auster open --app
  same "$(cut -f2 "$STUB_ALERT_LOG")" "$1" "  ...opened on the Mac: $([ -n "$1" ] && echo "an alert says it" || echo "no alert")"
  grep -q '^open http://127.0.0.1:8484/pair#' "$STUB_LOG" && ok "  ...and the page opens" || bad "  ...the page did not open: $(grep '^open' "$STUB_LOG")"
}
bound in-use; check_job
same "$(probe_field probe 1)" ok "another device has the address: the server itself answers"
told "  ...told at the first run" 1 "$IN_USE"
check_job; told "  ...and not at the next" 1
auster status
outsays "Its address on the network (in-use): Another device on this network is using Auster's address, so your devices can't find this Mac. If Auster was moved here from another Mac, shut that Mac down, or run \`auster stop\` there. Auster tries again every minute." "  ...status says it"
opened "Another device on this network is using Auster's address, so your devices can't find this Mac. If Auster was moved here from another Mac, shut that Mac down, or run \`auster stop\` there. Auster tries again every minute."
bound yes; check_job; told "  ...the other one off" 1; quiet "  ...the other one off"; opened ""
bound in-use; check_job; told "  ...on again" 2 "$IN_USE"

fresh; bound failed; check_job
told "macOS does not announce it" 1 "$FAILED"
check_job; told "  ...and not at the next run" 1
auster status
outsays "Its address on the network (failed): $FAILED" "  ...status says it"
opened "$FAILED"

# the record of a program that is gone, and an address that has left the Mac
fresh; cp "$DOOR/bound" "$W/bound.kept"
/usr/bin/true & gone=$!; wait "$gone"
sed "s/^pid	.*/pid	$gone/" "$W/bound.kept" > "$W/bound"; cat "$W/bound" > "$DOOR/bound"
check_job; told "the program door/bound names is gone" 0; quiet "  ...the same"
cat "$W/bound.kept" > "$DOOR/bound"
export STUB_NET_ADDR=
check_job; told "the router off, the address gone with it" 0; quiet "  ...the same"
export STUB_NET_ADDR=10.0.0.5
cp "$DOOR/start" "$W/start.kept"
start cert; check_job; quiet "the front door not serving"
same "$(grep -c "can't find Auster" "$STUB_NOTIFY_LOG")" 0 "  ...and no notification of it"
cp "$W/start.kept" "$DOOR/start"
unset STUB_NET_ADDR
bound yes

fresh; export STUB_LOCALHOSTNAME=kitchen STUB_COMPUTERNAME="Kitchen Mac"
check_job; told "the Mac renamed" 0; quiet "the Mac renamed"
unset STUB_LOCALHOSTNAME STUB_COMPUTERNAME

# Wi-Fi off and a cable in: the door job serves at the cable's address, the engine's job has not run again
export STUB_NET_ADDR= STUB_NET2=en1,10.0.0.77,10.0.0.1,0:0:5e:0:53:1
start serving 10.0.0.77
check_job; told "the front door gone to the cable's address by itself" 0; quiet "  ...the same"
start serving 10.0.0.5
check_job; told "the front door still at the address that is gone" 1 "address on the home network has changed"
check_job; told "  ...once" 1
export STUB_NET_ADDR=10.0.0.5 STUB_NET2=en1,10.0.0.77,10.0.0.1,0:0:5e:0:53:1
fresh; start serving 10.0.0.77; check_job; told "both ports up, the front door at the second" 0
unset STUB_NET_ADDR STUB_NET2

# The front door down, the engine up
launchctl bootout "gui/$UIDN/local.auster.door"
for i in $(seq 100); do p=$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/doors/8484" 2>/dev/null); [ -n "$p" ] && kill -0 "$p" 2>/dev/null || break; sleep 0.1; done
fresh; start name -; check_job
told "door/name unreadable, the first run" 0
check_job; told "  ...the second, in the general words" 1 "Auster's front door on this Mac did not answer its check twice in a row"
auster status
outsays "The door job's last start: the record of the front door's address (door/name) cannot be read, so it did not start the front door (name)." "  ...status says it"

# Another router
NEW="Auster is waiting, because this Mac is on a network it doesn't know. If you have a new router, open Auster on this Mac and choose Yes, this is home."
probe_told() { sed -n 's/^told-probe	//p' "$DATA/_update/engine"; }
ago() { # SECONDS -> the first look at this router put back by so many
  sed -i '' "s/^told-probe	other-[0-9]*$/told-probe	other-$(($(date +%s) - $1))/" "$DATA/_update/engine"
}
export STUB_NET_ROUTER_MAC=0:0:5e:0:53:2
fresh; start other-router -; check_job
told "on another router, the engine up: the first look" 1 "$NEW"
check_job; told "  ...once" 1
auster status
outsays "The door job's last start (other-router): This Mac is on a network Auster doesn't know, and Auster only runs at home. If this is home with a new router, open the Auster app on this Mac and choose Yes, this is home; or run \`auster network\`." "  ...status gives the way on"
engine_job_end
check_job; check_job; check_job
told "  ...and nothing more once the engine is down" 1
fresh; check_job
told "the engine down: the first look" 1 "$NEW"
fresh; printf 'auster-record 1\thousehold\t2026-11-28T08:00:00Z\n' > "$DATA/builds/stopped"; check_job
told "the server stopped" 0; rm "$DATA/builds/stopped"
fresh; printf 'auster-record 1\tany\n' > "$DATA/builds/network"; check_job
told "under the rule any" 0; rm "$DATA/builds/network"
fresh; sed -i '' 's/^boot	.*/boot	00000000-0000-0000-0000-000000000000/' "$DOOR/start"; check_job
told "an earlier boot's record" 0
start other-router -

export STUB_BATTERY=1
fresh; check_job
told "a Mac with a battery, the first look" 0
ago 600; check_job; told "  ...ten minutes later" 0
[[ $(probe_told) =~ ^other-[0-9]+$ ]] && ok "  ...noted since when" || bad "  ...told-probe is $(probe_told)"
ago 10900; start serving; unset STUB_NET_ROUTER_MAC; check_job
export STUB_NET_ROUTER_MAC=0:0:5e:0:53:2; start other-router -; check_job
told "  ...home in between: it begins again" 0
ago 10900; check_job; told "  ...three hours later" 1 "$NEW"
check_job; told "  ...once" 1
unset STUB_BATTERY STUB_NET_ROUTER_MAC

auster_yes() { printf 'no\n' | auster network --any; }
auster_yes
outsays "Auster's address is announced there too, so anyone on it can see that Auster runs on this Mac." "\`network --any\` says what is seen there"
engine_job_end
done_
