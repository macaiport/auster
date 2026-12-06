# T160: the words when the Mac is not on its home network (docs/plans/home-network.md, 3.1, 3.3, 3.6 and 3.8).
# `auster status`: after the engine job's last start `not-home`, its three lines, byte for byte and in order, the code
# ending the first, and when the door job's last start (door/start) says `not-home` too, as it does away from home, its
# sentence right after them, "starts by itself" said once; with builds/stopped there, no "starts by itself";
# `no-network` says nothing after its sentence; and `--any` appears nowhere. `auster open`, plain and --app, which reads
# the door job's last start (docs/plans/front-door.md, section 10): one sentence for `not-home`, which names `auster
# network`, run at home, and today's for `no-network`. `auster network` at a public address: its one sentence, exit 1,
# builds/mac as it was.
# The check job, behind another router: the first check that finds no server sends nothing, the second says that the
# Mac is not on its home network and not that the server failed its check, the third nothing; a build that has not
# passed a check, with an entry in kept/, gets the same sentence at the first check and not the one that names
# `auster rollback`. With the code `no-network`, with a `start` of another boot or of none (`-`), with a builds/mac that
# does not read, and at home with a `start` that still says `not-home` (the engine job switched off; the check job's own
# walk finds the home address), today's sentence. The notification is the fixed script and one argument, and holds no
# address, name or path.
# Mutants: tests/mutants/T160a (status says no way on), T160b (the failed check's sentence sent though the code is
# not-home), T160c ("starts by itself" said while stopped), T160d (a `start` of another boot believed), T160e (the
# sentence sent though the check job's own walk found the home address), T160f (builds/mac not asked for).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
export AU_CHECK_LIMIT=3
START="$DATA/builds/$IR/start" STOPPED="$DATA/builds/stopped" DSTART="$DATA/door/start"
BOOT=$(sysctl -n kern.bootsessionuuid)
OTHER=STUB_NET_ROUTER_MAC=0:0:5e:0:53:99
start_is() { # CODE [BOOT] -> builds/<recipe>/start as the engine job writes it for a start that started nothing
  printf 'auster-record 1\ncode\t%s\naddress\t-\nboot\t%s\ntime\t%s\n' "$1" "${2:-$BOOT}" "$(date +%s)" > "$START"
}
door_start_is() { # CODE -> door/start as the door job writes it for a start that started nothing (common/auster-door's
  # fault)
  ( umask 077
    printf 'auster-record 1\ncode\t%s\naddress\t-\ntrust\t-\nname\t-\nboot\t%s\ntime\t%s\n' "$1" "$BOOT" "$(date +%s)" > "$DSTART" )
}
cp -p "$DSTART" "$W/door-start"   # the door job's own, serving

# --- auster status
L1="The engine job's last start: this Mac is not on the home network Auster was installed on, so it did not start the engine (not-home)."
L2="The server starts by itself, within about a minute, once this Mac is on its home network again."
L3="If the router at home is new, \`auster network\`, run at home, records it."
LN="The engine job's last start: this Mac had no network connection, so it did not start the engine (no-network)."
start_is not-home
auster status < /dev/null
same "$RC" 0 "status, the last start not-home: exit 0"
same "$(grep -xF -A2 -- "$L1" "$W/out")" "$L1
$L2
$L3" "  ...its three lines, in order: the sentence with its code, that the server starts by itself, and the way for a new router"
same "$(grep -c -- '--any' "$W/out")" 0 "  ...and --any nowhere"
next=$(grep -xF -A1 -- "$L3" "$W/out" | sed -n 2p)
DL="The door job's last start: this Mac is not on the home network Auster was installed on, so it did not start the front door (not-home)."
door_start_is not-home   # away from home, both jobs say not-home
auster status < /dev/null
same "$(grep -xF -A3 -- "$L1" "$W/out")" "$L1
$L2
$L3
$DL" "status, both jobs' last starts not-home: the engine's three lines, then the door job's sentence"
same "$(grep -c 'starts by itself' "$W/out")" 1 "  ...and \"starts by itself\" said once"
cp -p "$W/door-start" "$DSTART"

printf 'auster-record 1\thousehold\t2026-11-28T09:15:00Z\n' > "$STOPPED"
auster status < /dev/null
same "$(grep -xF -A1 -- "$L1" "$W/out")" "$L1
$L3" "status, not-home while stopped: the sentence, then the way for a new router"
same "$(grep -c 'starts by itself' "$W/out")" 0 "  ...and no \"starts by itself\""
same "$(grep -c -- '--any' "$W/out")" 0 "  ...and --any nowhere"
rm -f "$STOPPED"

start_is no-network
auster status < /dev/null
outsays "$LN" "status, the last start no-network: its sentence"
same "$(grep -c -e 'starts by itself' -e 'If the router at home is new' "$W/out")" 0 "  ...and neither line after it"
same "$(grep -xF -A1 -- "$LN" "$W/out" | sed -n 2p)" "$next" "  ...the next line is what status says next in any case"
same "$(grep -c -- '--any' "$W/out")" 0 "  ...and --any nowhere"

# --- auster open, plain and --app
mark() { N=$(wc -l < "$STUB_LOG"); : > "$STUB_ALERT_LOG"; }
opens() { tail -n +$((N + 1)) "$STUB_LOG" | grep '^open ' || true; }
refuses() { # CODE SENTENCE
  door_start_is "$1"
  mark; auster open
  same "$RC:$(cat "$W/out")" "1:$2" "open, the door job's last start $1: exit 1 and its one sentence"
  same "$(opens)" "" "  ...opens nothing"
  mark; auster open --app
  same "$RC:$(cat "$W/out")" "1:" "open --app, the door job's last start $1: exit 1, nothing printed"
  same "$(wc -l < "$STUB_ALERT_LOG" | tr -d ' '):$(cut -f2- "$STUB_ALERT_LOG")" "1:$2" "  ...one alert, its argument the sentence"
  same "$(opens)" "" "  ...opens nothing"
}
refuses not-home "This Mac is not on its home network, and Auster's server only runs there. If the router at home is new, \`auster network\`, run in Terminal at home, records it."
refuses no-network "This Mac is not on its home network, and Auster's server only runs there."
rm -f "$START"; cp -p "$W/door-start" "$DSTART"

# --- auster network, at an address that is not a home network's
mac=$(cat "$DATA/builds/mac")
STUB_NET_ADDR=203.0.113.7 auster network
same "$RC:$(cat "$W/out")" "1:This Mac's address on its Wi-Fi or wired network is not the kind a home router gives out (a private address), so nothing was recorded." \
  "network, at a public address: exit 1 and its one sentence"
same "$(cat "$DATA/builds/mac")" "$mac" "  ...and builds/mac as it was"

# --- the check job
SCRIPT='on run argv\ndisplay notification (item 1 of argv) with title "Auster"\nend run'
S_NOT_HOME="Auster's server on this Mac is not running, because the Mac is not on its home network. It starts by itself once the Mac is back. If the router at home is new, auster network records it there."
S_FAILED="Auster's server on this Mac did not answer its check twice in a row. auster status says how the engine's last start went."
S_NEW_KEPT="Auster's server on this Mac has not answered since its last change, which has not passed a check yet. auster rollback goes back to what it served before."
fresh() { job_reset; : > "$STUB_NOTIFY_LOG"; }
one_note() { # SENTENCE LABEL -> one notification so far: the fixed script, and SENTENCE as its one argument
  same "$(notes)" 1 "$2: one notification"
  same "$(awk -F'\t' '{ print NF }' "$STUB_NOTIFY_LOG")" 2 "  ...the fixed script and one argument"
  same "$(cut -f1 "$STUB_NOTIFY_LOG")" "$SCRIPT" "  ...the script is the fixed one, with no value in it"
  same "$(cut -f2 "$STUB_NOTIFY_LOG")" "$1" "  ...its argument is the sentence"
}

fresh
engine_job "$OTHER"; engine_wait
same "$EJ_CODE" not-home "behind another router: the engine job says not-home"
engine_job_end
check_job "$OTHER"
same "$(probe_field probe)" down "the check job finds no server (down)"
same "$(probe_field address)" - "  ...and no home address"
same "$(notes)" 0 "the first check that finds no server: no notification"
check_job "$OTHER"
one_note "$S_NOT_HOME" "the second"
grep -q -e '10\.0\.0\.' -e "$H" -e 'test-mac' -e '00:00:5e' "$STUB_NOTIFY_LOG" && bad "  ...it holds an address, a name or a path" || ok "  ...and it holds no address, name or path"
check_job "$OTHER"
same "$(notes)" 1 "the third: no more"

fresh
speed_set 0
cp "$DATA/builds/$IR/serving" "$DATA/builds/$IR/kept/2026-11-26T00:00:00Z-$IB2"
engine_job "$OTHER"; engine_wait
same "$EJ_CODE" not-home "a build that has not passed a check, an entry in kept/, behind another router: not-home"
engine_job_end
check_job "$OTHER"
one_note "$S_NOT_HOME" "its first check that finds no server"

today() { # LABEL SENTENCE [check_job's VAR=VALUE...] -> two checks that find no server send SENTENCE, today's
  local l=$1 s=$2; shift 2
  check_job "$@"; check_job "$@"
  same "$(probe_field probe)" down "$l: no server (down)"
  one_note "$s" "  ...after two checks"
}
fresh
engine_job STUB_NET_IF=; engine_wait
same "$EJ_CODE" no-network "no port with an address: the engine job says no-network"
engine_job_end
today "the last start no-network" "$S_FAILED" STUB_NET_IF=
fresh; start_is not-home 5E1A2B3C-0D4E-4F60-8A7B-000000000000
today "not-home, in a start of another boot" "$S_FAILED" "$OTHER"
fresh; start_is not-home -
today "not-home, in a start that names no boot" "$S_FAILED" "$OTHER"
fresh; start_is not-home
printf 'more\tthan it holds\n' >> "$DATA/builds/mac"
today "not-home, with a builds/mac that does not read" "$S_FAILED" "$OTHER"
fresh; start_is not-home
today "at home, with a start that still says not-home" "$S_FAILED"
same "$(probe_field address)" 10.0.0.5 "  ...the check job's own walk found the home address"
done_
