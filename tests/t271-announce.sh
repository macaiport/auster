# T271: the announcement of Auster's own address (docs/plans/own-address.md, section 3). While it serves, the front door's
# program runs macOS's dns-sd (the stub, tests/stubs/dns-sd, which answers in macOS 27.3's words; never the real one) with
# the network device first, the name, its HTTPS port and the address it serves at, and door/bound's `announced` says what
# came of it. `yes`, after which its silence is no fault. `failed`: macOS refuses it; it ends; there is no dns-sd; and no word
# about the address in the time it has, whether it says its first lines, its service's, or nothing. `in-use`: told at the second in
# a row alone, the second asked some five seconds after the first; a yes between begins the count again; the program goes
# on serving, and takes the name when it is free. It starts dns-sd again when it ends, after the job's wait and not before.
# The child ends with the program: at TERM, INT and HUP, when it ends by itself (its address gone), and when a listener
# stops. A record that cannot be written any more is logged, and it serves on.
# Mutants: tests/mutants/T271a (the child left behind at a signal), T271b (no wait before the next start), T271c (dns-sd's
# words not read), T271d (the first "in use" told), T271e (the child left behind when the program ends by itself), T271f (its
# first lines taken for an answer), T271g (no limit to its silence), T271h (the count never begun again), T271i (asked
# again after 50 s), T271j (no network device), T271k (the device after -P), T271l (another address), T271m (the program
# ended by a record it cannot write), T271n (the service's line read for the address's), T271o (the child left behind at a
# fault), T271p (HUP not heard).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
. "$TESTS/own-address-helpers.sh"
own_fixture || { bad "the fixture did not start"; done_; }
printf 'auster-record 1\nname\tauster-abc234\n' > "$DOOR/name"
same "$(sed -n -e 's/^AGAIN_SECS=\([0-9]*\) .*/\1/p' -e 's/^SILENCE_SECS=\([0-9]*\) .*/\1/p' "$J/auster-door" | xargs)" "60 30" \
  "the job's waits: a minute between two announcements, half of one for the first word"
serves() { [ "$(/usr/bin/curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$(sed -n 's/^trust	//p' "$DOOR/bound")/")" = 200 ]; }
ends_soon() { local n=0; while kill -0 "$1" 2> /dev/null; do n=$((n + 1)); [ "$n" -le 20 ] || return 1; sleep 0.1; done; }   # within 2 s
behaves() { printf '%s\n' "$@" > "$A/behaviour"; }
go_tests 'TestWords|TestFailEndsTheChild'

secs 2 10 2
for sig in TERM INT HUP; do
  job
  until_said yes && ok "registered: door/bound says yes" || bad "door/bound says $(said): $(tail -n 3 "$DW/job.out")"
  if [ "$sig" = TERM ]; then
    same "$(cut -d' ' -f3- "$A/starts")" "-i en0 -P auster-abc234 _auster._tcp local $(sed -n 's/^https	//p' "$DOOR/bound") auster-abc234.local 127.0.0.1" \
      "dns-sd got the device, the name, the HTTPS port and the address"
    sleep 3
    same "$(said):$(ann_starts)" yes:1 "  ...its silence after the first word is no fault"
  fi
  c=$(ann_pid) p=$(sed -n 's/^pid	//p' "$DOOR/bound")
  kill -0 "$c" 2> /dev/null && ok "  ...and runs" || bad "  ...and does not run"
  kill "-$sig" "$p"
  ends_soon "$p" && ok "the program gets $sig: it ends" || { bad "the program runs on after $sig"; kill -KILL "$p"; }
  ends_soon "$c" && ok "  ...and its dns-sd with it" || { bad "  ...and its dns-sd runs on"; kill "$c"; }
done

behaves exit
secs 3 10
job
until_said failed 30 && ok "dns-sd ends by itself: failed" || bad "door/bound says $(said)"
sleep 1.5
same "$(ann_starts)" 1 "  ...not started again before the wait is over"
sleep 2.5
n=$(ann_starts); [ "$n" = 2 ] && ok "  ...and then started again" || bad "  ...started $n times in 5 s"

behaves error
job
until_said failed 20 && ok "macOS refuses the name: failed" || bad "a refusal: door/bound says $(said)"
ends_soon "$(ann_pid)" && ok "  ...and the dns-sd that announces nothing is ended" || bad "  ...and the dns-sd that announces nothing runs on"

secs 60 10 2
for b in header service mute; do
  behaves "$b"
  job
  c=$(ann_pid)
  sleep 1
  same "$(said):$(kill -0 "$c" 2> /dev/null && echo runs)" no:runs "dns-sd, $b: nothing is said of it at first"
  until_said failed 30 && ok "  ...and after its time: failed" || bad "  ...door/bound says $(said) after $(ann_starts) starts"
  ends_soon "$c" && ok "  ...and it is ended" || bad "  ...and it runs on"
done
cp "$J/auster-door" "$DW/job.kept"
sed -i '' 's/command -v dns-sd)/command -v dns-sd-gone)/' "$J/auster-door"
job
until_said failed 30 && ok "no dns-sd on the Mac: failed" || bad "no dns-sd: door/bound says $(said)"
cp "$DW/job.kept" "$J/auster-door"

behaves in-use
job
ann_pid > /dev/null; sleep 1
same "$(said)" no "another device has the name: the first refusal is not told"
serves && ok "  ...and the front door serves" || bad "  ...and the front door does not serve"
until_said in-use 90 && ok "  ...the second is: in-use" || bad "  ...door/bound says $(said) after $(ann_starts) claims"
set -- $(cut -d' ' -f1 "$A/starts"); d=$((${2:-0} - $1))
[ "$d" -ge 4 ] && [ "$d" -le 8 ] && ok "  ...asked $d s after the first" || bad "  ...asked $d s after the first"
serves && ok "  ...and the front door goes on serving" || bad "  ...and the front door does not serve"

secs 2 10
behaves in-use yes-then-in-use in-use ok
job
n=0; while [ "$(ann_starts)" -lt 3 ] && [ "$n" -lt 80 ]; do n=$((n + 1)); [ "$(said)" != in-use ] || break; sleep 0.1; done
same "$(ann_starts):$([ "$(said)" = in-use ] && [ "$(ann_starts)" -lt 3 ] && echo told)" 3: "the name ours between two refusals: the count begins again"
until_said in-use 30 && ok "  ...then refused again: in-use" || bad "  ...door/bound says $(said)"
until_said yes 60 && ok "  ...the other device gone: the name is taken over" || bad "  ...door/bound says $(said)"

# door/ no longer to be written in: logged, and served on
behaves exit
job
until_said yes 30
chmod 500 "$DOOR"
p=$(sed -n 's/^pid	//p' "$DOOR/bound")
log_has "door/bound: open " 60 && ok "a record that cannot be written: logged" || bad "nothing logged: $(tail -n 3 "$DDATA/logs/door.log")"
sleep 0.5
kill -0 "$p" 2> /dev/null && serves && ok "  ...and the front door serves on" || bad "  ...and the program ended"
chmod 700 "$DOOR"

# The program ending by itself: its address gone, at its second look
behaves ok
secs 3 1
echo "en0 127.0.0.1" > "$DW/addresses"
job
until_said yes; c=$(ann_pid) p=$(sed -n 's/^pid	//p' "$DOOR/bound")
echo "en0 10.0.0.9" > "$DW/addresses"
gone_pid "$p" && ok "the Mac's address changed: the program ends" || bad "the program runs on"
ends_soon "$c" && ok "  ...and its dns-sd with it" || { bad "  ...and dns-sd runs on"; kill "$c"; }
rm "$DW/addresses"

job_end
done_
