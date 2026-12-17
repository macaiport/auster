# T282 (docs/plans/mac-download.md, section 8): a model's download says how far it is. An install whose model arrives in
# six parts, a second apart (the stub curl's slow:6), with the first line asked for after a second (AU_FETCH_FAR_SECS, a
# minute otherwise): the window is said to say now and then how far it is, then at least one line gives the bytes that
# have arrived, fewer than the whole, and roughly how long is left; then that all of it has arrived and is checked; and
# the install passes. Then au_fetch_far by itself, with sizes made up: after the first line it says one at each tenth, not
# at each look; and after a resume its time left is worked out from what this run fetched, not from what was there.
# Mutants: tests/mutants/T282a (nothing said), T282b (a line at each look), T282c (the time left from the whole).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
route_drop https://cdn.example.test/a; curl_route GET https://cdn.example.test/a slow:6 "$FX/models/standin-a.gguf"
AU_FETCH_FAR_SECS=1 run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "a model that arrives in six seconds: installed"
at() { grep -n -- "$1" "$W/out" | head -n 1 | cut -d: -f1; }
f=$(at '^Fetching standin-a.gguf') k=$(at '^This window says now and then how far it is. Keep it open; the Mac can be used meanwhile.$')
l=$(at '^  [0-9,]* bytes of 3,400 bytes so far, under a minute left.$') d=$(at '^All of it has arrived. Checking it...$')
[ -n "$f" ] && [ -n "$k" ] && [ -n "$l" ] && [ -n "$d" ] && [ "$f" -lt "$k" ] && [ "$k" -lt "$l" ] && [ "$l" -lt "$d" ] &&
  ok "Fetching, that it will say how far it is, how far, and that all of it has arrived, in that order" || bad "lines [$f] [$k] [$l] [$d]: $(cat "$W/out")"
n=$(sed -n "${l:-1}s/^  \([0-9,]*\) bytes of.*/\1/p" "$W/out" | tr -d ,)
[ -n "$n" ] && [ "$n" -gt 0 ] && [ "$n" -lt 3400 ] && ok "  ...with what had arrived by then, $n bytes" || bad "  ...[$n]"

# au_fetch_far alone: au_size gives the next line of $W/sizes each time it is asked, and the curl it watches ends with them
. "$ROOT/common/auster"
sed -n -e '/^au_fetch_far() {/,/^}/p' -e '/^au_duration() {/,/^}/p' "$ROOT/common/driver.sh" > "$W/functions"
. "$W/functions"
au_size() { local v; v=$(head -n 1 "$W/sizes"); sed -i '' 1d "$W/sizes"; [ -s "$W/sizes" ] || kill "$(cat "$W/watched")"; printf '%s\n' "$v"; }
far() { # BYTES SIZE... -> what au_fetch_far says of a file of BYTES that is found at each SIZE in turn
  local b=$1; shift
  printf '%s\n' "$@" > "$W/sizes"
  /bin/sleep 60 & printf '%s\n' "$!" > "$W/watched"
  AU_FETCH_FAR_SECS=1 au_fetch_far "$!" "$W/part" "$b" > "$W/far"
  wait "$!" 2> /dev/null
}
far 1000000000 0 50000000 60000000 70000000 120000000 130000000 210000000 220000000
same "$(sed 's/ so far.*//' "$W/far" | tr '\n' ';')" "  50.0 MB of 1.0 GB;  120.0 MB of 1.0 GB;  210.0 MB of 1.0 GB;" "after the first line, one at each tenth"
far 44400000000 30000000000 30100000000 30200000000
grep -qE '^  30\.1 GB of 44\.4 GB so far, about [0-9]+ minutes left\.$' "$W/far" &&
  ok "after a resume, the time left is worked out from what this run fetched" || bad "after a resume: $(cat "$W/far")"
done_
