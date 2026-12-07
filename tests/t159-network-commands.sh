# T159, the commands (docs/plans/home-network.md, 2.2, 3.6 and 3.7). `auster network --any` says what it opens, asks,
# and on a yes writes builds/network: `auster-record 1`, a tab, `any` and a newline, mode 600. A no, and no terminal to
# ask at, say "Nothing was changed.", exit 1, and write nothing. The yes is given behind another router: builds/mac and
# builds/local-name stay byte for byte, and no launchctl call is made. It works with no network at all; a second
# `--any` says "already" and asks nothing; while stopped it does not say that the server starts by itself. `auster status` then says 3.7's line, once, and plain `auster network`
# records the router, leaves the record, and says after every outcome that the setting is still on.
# `auster network --home` removes the record and says its two sentences, with no network too, and the engine job's
# next start behind another router says not-home; with no record, over a record whose value is `Any`, and over a
# link, it says "already", exits 0, and leaves nothing there; a folder is left, and `--any` then says the record
# could not be written (exit 1); with the record made unremovable (chflags uchg, cleared at once), "could not be
# removed", exit 1, and the record still read as `any`.
# A record of a newer format (`auster-record 2`) is left byte for byte: all three forms refuse, and the engine job
# reads it as absent. With the lock held each form is refused as other commands are. `auster network --all` is a
# usage error (exit 2). While stopped no form is refused for it.
# Mutants: tests/mutants/T159c (`--any` rewrites builds/mac), T159d (`--any` writes without asking), T159e
# (builds/network missing from au_newer_records), T159h (`--home` leaves the record), T159i (exit 0 though the record
# could not be written), T159j (`--home` exits 0 though the record is still there), T159l (`--any` says "starts by
# itself" while the server is stopped).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
N="$DATA/builds/network"
OTHER=STUB_NET_ROUTER_MAC=0:0:5e:0:53:99
A1="This lets Auster's server answer on other Wi-Fi and wired networks this Mac joins, not only at home."
A2="There, the devices already paired are served, and nobody on such a network can read what they send; anyone on it can still see that a server runs. Pairing waits for home: \`auster pair\` works only on the home network."
AQ="Let the server answer on other networks too? [yes/no] "
A_NO="Nothing was changed."
A_Y1="It takes hold when the server next starts: \`auster restart\` does that now (\`auster start\` if it is stopped)."
A_Y1B="A server that is not running because this Mac is away from home starts by itself within about a minute."
A_Y2="\`auster network --home\` goes back to the home network alone."
A_ALREADY="Auster's server is already set to answer on other networks. \`auster network --home\` goes back to the home network alone."
A_FAIL="builds/network could not be written, so nothing was changed."
H1="Auster's server will answer on its home network alone, from its next start: \`auster restart\` does that now (\`auster start\` if it is stopped)."
H2="Until then, a server that is running keeps answering where it is."
H_ALREADY="Auster's server is already set to answer on its home network alone. A server that started on another network keeps answering there until \`auster restart\`."
H_FAIL="builds/network could not be removed, so the server is still set to answer on other networks. \`auster stop\` stops the server until \`auster start\`."
P_STILL="The server is still set to answer on other networks too: \`auster network --home\` ends that."
S37="The server is set to answer on other Wi-Fi and wired networks this Mac joins too, not only at home, for the devices already paired there; pairing waits for home. \`auster network --home\` goes back to the home network alone."
record() { printf 'auster-record 1\tany\n' > "$N"; chmod 600 "$N"; }
is_any() { [ -f "$N" ] && [ ! -L "$N" ] && printf 'auster-record 1\tany\n' | cmp -s - "$N"; }
nothing_there() { [ ! -e "$N" ] && [ ! -L "$N" ]; }
temps() { ls -A "$DATA/builds" | grep -c '^\.network' | tr -d ' '; }
mac=$(cat "$DATA/builds/mac") name=$(cat "$DATA/builds/local-name")

# --- an argument it does not know
auster network --all
same "$RC" 2 "network --all: a usage error, exit 2"
outsays "network [--any | --home]" "  ...the usage line names the two forms"
nothing_there && ok "  ...and nothing was written" || bad "  ...yet builds/network is there"

# --- --any: a no, and no terminal
ANSWERS=$'no\n' auster network --any
same "$RC:$(cat "$W/out")" "1:$A1
$A2
$AQ
$A_NO" "network --any, answered no: what it opens, the question, \"Nothing was changed.\", exit 1"
nothing_there && ok "  ...and nothing was written" || bad "  ...yet builds/network is there"
HOME="$H" AU_TTY="$W/no-terminal" /bin/bash "$DATA/bin/auster" network --any > "$W/out" 2>&1; RC=$?
same "$RC" 1 "network --any, with no terminal to ask at: exit 1"
outsays "$A1" "  ...it still says what it opens"
same "$(tail -n 1 "$W/out")" "$A_NO" "  ...and ends with \"Nothing was changed.\""
nothing_there && ok "  ...and nothing was written" || bad "  ...yet builds/network is there"

# --- --any: a yes, behind another router
: > "$STUB_LOG"
ANSWERS=$'yes\n' STUB_NET_ROUTER_MAC=0:0:5e:0:53:99 auster network --any
same "$RC:$(cat "$W/out")" "0:$A1
$A2
$AQ
$A_Y1
$A_Y1B
$A_Y2" "network --any, answered yes behind another router: exit 0, and when it takes hold, that a server away from home starts by itself, and the way back"
is_any && ok "  ...builds/network is auster-record 1, a tab, any and a newline" || bad "  ...builds/network holds: $(od -c "$N" 2>&1 | head -3)"
same "$(stat -f %Lp "$N")" 600 "  ...its mode is 600"
same "$(cat "$DATA/builds/mac")" "$mac" "  ...builds/mac is as it was"
same "$(cat "$DATA/builds/local-name")" "$name" "  ...builds/local-name is as it was"
same "$(grep -c '^launchctl' "$STUB_LOG" | tr -d ' ')" 0 "  ...and no launchctl call was made"
same "$(temps)" 0 "  ...and no temporary file is left in builds/"

ANSWERS= auster network --any
same "$RC:$(cat "$W/out")" "0:$A_ALREADY" "a second network --any: \"already\", exit 0, nothing asked"
is_any && ok "  ...the record is as it was" || bad "  ...the record changed"

# --- status, and plain `auster network`, while the setting is any
auster status < /dev/null
same "$(grep -c -xF -- "$S37" "$W/out" | tr -d ' ')" 1 "status, the setting any: 3.7's line, once"
auster network
same "$RC" 0 "plain network, the setting any: exit 0"
outsays "The home network is now the one whose router is 00:00:5e:00:53:01, where this Mac is 10.0.0.5." "  ...it records the router"
same "$(tail -n 1 "$W/out")" "$P_STILL" "  ...and its last line says the setting is still on"
is_any && ok "  ...the record is left" || bad "  ...the record changed"
STUB_NET_IF= auster network
same "$RC:$(cat "$W/out")" "1:This Mac has no network connection now, so no home network was recorded.
$P_STILL" "plain network with no network, the setting any: its refusal, exit 1, then that the setting is still on"
same "$(cat "$DATA/builds/mac")" "$mac" "  ...builds/mac is as it was"

# --- --home
STUB_NET_IF= auster network --home
same "$RC:$(cat "$W/out")" "0:$H1
$H2" "network --home, with no network: its two sentences, exit 0"
nothing_there && ok "  ...the record is gone" || bad "  ...builds/network is still there"
same "$(cat "$DATA/builds/mac")" "$mac" "  ...builds/mac is as it was"
engine_job "$OTHER"; engine_wait
same "$EJ_CODE" not-home "  ...and the engine job's next start behind another router says not-home"
engine_job_end
auster status < /dev/null
same "$(grep -c -F -- "--home" "$W/out" | tr -d ' ')" 0 "status, the setting home again: no line of the setting"
auster network
same "$RC:$(grep -c 'still set to answer' "$W/out" | tr -d ' ')" 0:0 "plain network, the setting home: nothing of the setting said"
auster network --home
same "$RC:$(cat "$W/out")" "0:$H_ALREADY" "network --home with no record: \"already\", exit 0"

ANSWERS=$'yes\n' STUB_NET_IF= auster network --any
same "$RC" 0 "network --any, answered yes with no network at all: exit 0"
is_any && ok "  ...the record is written" || bad "  ...no record"
auster network --home
same "$RC" 0 "network --home: exit 0"

printf 'auster-record 1\tAny\n' > "$N"
auster network --home
same "$RC:$(cat "$W/out")" "0:$H_ALREADY" "network --home over a record whose value is Any: \"already\", exit 0"
nothing_there && ok "  ...and nothing is left there" || bad "  ...builds/network is still there"
printf 'auster-record 1\tany\n' > "$W/elsewhere"; ln -s "$W/elsewhere" "$N"
auster network --home
same "$RC:$(cat "$W/out")" "0:$H_ALREADY" "network --home over a link: \"already\", exit 0"
nothing_there && ok "  ...and nothing is left there" || bad "  ...builds/network is still there"
[ -f "$W/elsewhere" ] && ok "  ...what the link named is not touched" || bad "  ...what the link named is gone"

# --- a link, and a folder, where --any writes
ln -s "$W/elsewhere" "$N"; : > "$W/elsewhere"
ANSWERS=$'yes\n' auster network --any
same "$RC" 0 "network --any over a link: exit 0"
is_any && ok "  ...the link is replaced by the record" || bad "  ...builds/network is not the record"
same "$(wc -c < "$W/elsewhere" | tr -d ' ')" 0 "  ...and what the link named was not written to"
auster network --home
mkdir "$N"
ANSWERS=$'yes\n' auster network --any
same "$RC" 1 "network --any with a folder in the record's place: exit 1"
same "$(tail -n 1 "$W/out")" "$A_FAIL" "  ...it says the record could not be written"
[ -d "$N" ] && [ -z "$(ls -A "$N")" ] && ok "  ...the folder is left, and empty" || bad "  ...the folder changed"
same "$(temps)" 0 "  ...and no temporary file is left in builds/"
auster network --home
same "$RC:$(cat "$W/out")" "0:$H_ALREADY" "network --home with a folder there: \"already\", exit 0"
[ -d "$N" ] && ok "  ...and the folder is left" || bad "  ...the folder is gone"
rmdir "$N"

# --- a record that cannot be removed
record
chflags uchg "$N"
auster network --home; rc=$RC; out=$(cat "$W/out")
auster status < /dev/null; told=$(grep -c -xF -- "$S37" "$W/out" | tr -d ' ')
chflags nouchg "$N"
same "$rc:$out" "1:$H_FAIL" "network --home, the record unremovable: \"could not be removed\", exit 1"
is_any && ok "  ...the record is still there" || bad "  ...the record is gone or changed"
same "$told" 1 "  ...and status still says the setting is on"
rm -f "$N"

# --- a record of a newer format
printf 'auster-record 2\tany\n' > "$N"; was=$(shasum -a 256 < "$N")
for c in network 'network --any' 'network --home'; do
  ANSWERS=$'yes\n' auster $c
  same "$RC" 1 "a record of a newer format, $c: refused"
  outsays "$N was written by a newer version of Auster, so this one leaves it as it is." "  ...it names the record"
  same "$(shasum -a 256 < "$N")" "$was" "  ...and leaves it byte for byte"
done
engine_job "$OTHER"; engine_wait
same "$EJ_CODE" not-home "a record of a newer format: the engine job reads it as absent (not-home behind another router)"
engine_job_end
rm -f "$N"

# --- the lock held by a live run
sleep 300 & live=$!
printf '%s\tThu Nov 20 10:00:00 2026\tsleep 300\n' "$live" > "$STUB_PS_TABLE"
stale_lock "$DATA/builds/updating" "$live" "$(sysctl -n kern.bootsessionuuid)" "Thu Nov 20 10:00:00 2026"
for c in network 'network --any' 'network --home'; do
  ANSWERS=$'yes\n' auster $c
  same "$RC" 1 "the lock held, $c: exit 1"
  outsays "Another run of Auster (process $live) is installing, updating or changing the server." "  ...it names the run that holds it"
done
nothing_there && ok "  ...and no record was written" || bad "  ...builds/network is there"
record
auster network --home
same "$RC" 1 "the lock held, network --home over a record: exit 1"
is_any && ok "  ...and the record is left" || bad "  ...the record is gone"
kill "$live" 2>/dev/null; wait "$live" 2>/dev/null
rm -f "$DATA/builds/updating" "$N"
: > "$STUB_PS_TABLE"

# --- while stopped (T87's rule)
printf 'auster-record 1\thousehold\t2026-11-28T09:15:00Z\n' > "$DATA/builds/stopped"
ANSWERS=$'yes\n' auster network --any
same "$RC" 0 "while stopped, network --any: not refused, exit 0"
is_any && ok "  ...the record is written" || bad "  ...no record"
same "$(tail -n 2 "$W/out")" "$A_Y1
$A_Y2" "  ...it says when it takes hold and the way back"
same "$(grep -c 'starts by itself' "$W/out" | tr -d ' ')" 0 "  ...and no \"starts by itself\": nothing starts a stopped server"
auster network
same "$RC" 0 "while stopped, plain network: exit 0"
auster network --home
same "$RC:$(cat "$W/out")" "0:$H1
$H2" "while stopped, network --home: its two sentences, exit 0"
same "$(cat "$DATA/builds/stopped")" "auster-record 1	household	2026-11-28T09:15:00Z" "  ...and builds/stopped is as it was"
done_
