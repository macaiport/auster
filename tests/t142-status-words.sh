# T142 (the conventions' audit, 2026-11-28; docs/conventions.md section 2, "Plain words"; B6): `auster status` says its
# records in plain words, and `auster remove` its sizes as Finder gives them. Status's serving line gives the people at a
# time and each one's context in tokens, with commas; the engine job's last start (each of the five codes, written into
# builds/<recipe>/start), the check job's last probe (each of its eight results, written into _update/engine) and the door
# job's last start (each of the five codes of door/start) each get a fixed sentence, the code after it in parentheses and
# never alone; each account is listed, the household first, with its devices' labels, kinds, the days they paired and
# were last used, and not Auster's own probe (docs/plans/front-door.md, sections 8 and 15: Words), with what history
# adds (docs/plans/history.md, section 7, item 4: T196 holds its words); the time the engine
# was stopped (builds/stopped, for the household and for open) is given as `2026-11-28 09:15:00 UTC`, not in the
# record's own form. `auster remove`, answered yes and then no, lists what is left with each size as au_bytes gives it
# (du's KiB times 1,024), never in KB.
# Mutants: tests/mutants/T142a (the context printed raw, without tokens), T142b (a start code printed alone), T142c (a
# probe result printed alone), T142d (the stopped time in the record's form), T142e (remove's sizes in KB), T142f (a door
# job's code printed alone), T142g (every device listed under every account).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
START="$DATA/builds/$IR/start" PROBE="$DATA/_update/engine" STOPPED="$DATA/builds/stopped"

auster status
same "$RC" 0 "status: exit 0"
outsays "Serving build $IB1 for 4 people at a time, each with a context of 32,768 tokens, on port 8484." "  ...its serving line, in tokens with commas"

# --- the engine job's last start, each code
start_is() { printf 'auster-record 1\ncode\t%s\naddress\t-\nboot\t-\ntime\t1764300000\n' "$1" > "$START"; }
while IFS='|' read -r code words; do
  start_is "$code"
  auster status < /dev/null
  outsays "The engine job's last start: $words ($code)." "start $code: in a sentence, the code after it"
  grep -q "last start: $code\.$" "$W/out" && bad "  ...the code alone" || ok "  ...not the code alone"
done <<'EOF'
starting|it started the engine
keys|the engine's key file (door/engine.keys) or its port (door/ports) cannot be used, so it did not start the engine
engine-hash|a check it makes at every start failed
not-home|this Mac is not on the home network Auster was installed on, so it did not start the engine
no-network|this Mac had no network connection, so it did not start the engine
EOF
rm -f "$START"

# --- the check job's last probe, each result
probe_is() { printf 'auster-record 1\nprobe\t%s\t%s\t1764300000\nfailures\t0\naddress\t10.0.0.5\ntold-probe\t-\ntold-address\t10.0.0.5\ntold-fit\tno\n' "$1" "$2" > "$PROBE"; }
while IFS='|' read -r result speed words; do
  probe_is "$result" "$speed"
  auster status < /dev/null
  outsays "The check job's last probe: $words ($result)." "probe $result: in a sentence, the result after it"
  grep -q "last probe: $result[.,]" "$W/out" && bad "  ...the result alone" || ok "  ...not the result alone"
done <<'EOF'
ok|36.9|the server answered, at 36.9 tokens a second
slow|12.5|the server answered slowly, at 12.5 tokens a second, below half the speed its server check measured
open|-|the server answered a request that carried no credential
broken|-|the server is up, but failed to answer a question
failed|-|the server did not answer a question as it should
down|-|nothing was listening on the server's address
door|-|the engine answered, but the front door did not
stopped|-|none was made, since the server is stopped
EOF
rm -f "$PROBE"

# --- the door job's last start, each code (front-door.md, section 9a) but other-router, which is T273's
DSTART="$DATA/door/start"; cp "$DSTART" "$W/door-start"
door_is() { printf 'auster-record 1\ncode\t%s\naddress\t-\ntrust\t-\nname\ttest-mac.local\nboot\t-\ntime\t1764300000\n' "$1" > "$DSTART"; }
while IFS='|' read -r code words; do
  door_is "$code"
  auster status < /dev/null
  outsays "The door job's last start: $words ($code)" "door $code: in a sentence, the code after it"
  grep -q "last start: $code\.\$" "$W/out" && bad "  ...the code alone" || ok "  ...not the code alone"
done <<'EOF'
serving|it started the front door
cert|the front door's certificate could not be made, so it did not start the front door
ports|the front door's ports (door/ports) are not recorded as it needs them, so it did not start the front door
not-home|this Mac is not on the home network Auster was installed on, so it did not start the front door
no-network|this Mac had no network connection, so it did not start the front door
name|the record of the front door's address (door/name) cannot be read, so it did not start the front door
EOF
cp "$W/door-start" "$DSTART"

# --- the accounts and their devices (front-door.md, section 8): each account, the household first, then each of its
# devices with its label, kind, the day it paired and the day it was last used; Auster's own probe passed over
D=$DATA/door
hh=$(grep -lx 'kind	household' "$D"/accounts/a* | head -n 1); hh=${hh##*/}
rec() { local f=$1; shift; printf '%s\n' "$@" > "$f" && chmod 600 "$f"; }
rec "$D/accounts/abbbbbbbbbbbb" 'auster-record 1' 'kind	person'
rec "$D/names/abbbbbbbbbbbb" 'auster-record 1' 'label	Alex'
rec "$D/devices/$(printf '%064x' 1)" 'auster-record 1' 'id	daaaaaaaaaaab' "account	$hh" 'kind	iPad' 'paired	2026-12-01' 'probe	0' 'reach	network'
rec "$D/names/daaaaaaaaaaab" 'auster-record 1' 'label	Kitchen iPad'
rec "$D/seen/daaaaaaaaaaab" 'auster-record 1' 'day	2026-12-04'
rec "$D/devices/$(printf '%064x' 2)" 'auster-record 1' 'id	daaaaaaaaaaac' 'account	abbbbbbbbbbbb' 'kind	iPhone' 'paired	2026-12-02' 'probe	0' 'reach	network'
rec "$D/names/daaaaaaaaaaac" 'auster-record 1' "label	Alex's iPhone"
for s in c g x k seen; do mkdir -p -m 700 "$DATA/history/abbbbbbbbbbbb/$s"; done   # as `auster account add` makes them,
chmod 700 "$DATA/history/abbbbbbbbbbbb"                                            # since the install makes history/
rec "$DATA/history/abbbbbbbbbbbb/name" 'auster-record 1' 'label	Alex'
auster status
printf '%s\n' "Household (the household):" "  Kitchen iPad: iPad, paired 2026-12-01, last used 2026-12-04" "Alex:" \
  "  Its conversations are carried between its confirmed devices." \
  "  Alex's iPhone: iPhone, paired 2026-12-02, last used not yet; waiting for the number it shows to be typed: \`auster device confirm\`" > "$W/list"
grep -A 4 -x 'Household (the household):' "$W/out" > "$W/got"
cmp -s "$W/list" "$W/got" && ok "status lists each account, the household first, with its devices' labels, kinds and days" ||
  bad "the accounts' list: $(cat "$W/got")"
grep -q 'Auster probe' "$W/out" && bad "  ...the probe listed" || ok "  ...Auster's own probe passed over"

# --- the time the engine was stopped
printf 'auster-record 1\thousehold\t2026-11-28T09:15:00Z\n' > "$STOPPED"
auster status
outsays "The engine is stopped: the household stopped it (auster stop) at 2026-11-28 09:15:00 UTC." "stopped by the household: the time as status gives a time"
grep -q '2026-11-28T09:15:00Z' "$W/out" && bad "  ...in the record's form" || ok "  ...not in the record's form"
printf 'auster-record 1\topen\t2026-11-28T09:16:30Z\n' > "$STOPPED"
auster status
outsays "The engine is stopped: Auster stopped it at 2026-11-28 09:16:30 UTC, because it answered a request that carried no credential." "stopped as open: the time as status gives a time"
rm -f "$STOPPED"

# --- remove: what is left, with sizes as Finder gives them
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "remove, answered yes then no: exit 0"
outsays "What is left, in $DATA:" "  ...it lists what is left"
k=$(du -sk "$DATA/store" | cut -f1)
size=$( . "$DATA/bin/auster"; au_bytes $((k * 1024)) )
grep -qE "^  store +$size\$" "$W/out" && ok "  ...store/ with its size from du, as au_bytes gives it ($size)" || bad "  ...store/ is not given as $size: $(cat "$W/out")"
grep -q ' KB$' "$W/out" && bad "  ...a size in KB" || ok "  ...no size in KB"
same "$(sed -n '/^What is left/,$p' "$W/out" | grep '^  ' | grep -cvE ' [0-9][0-9,.]* (bytes|MB|GB)$')" 0 "  ...every size in bytes, MB or GB"
done_
