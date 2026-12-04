# T123 (docs/plans/report.md, section 3 rules 1 and 2, section 4): each record absent, then unreadable (a sentinel in
# its bytes), then of a newer format, in turn and then all at once: serving, mac, start, stopped, _update/engine, the
# stamp, offer, tried, _update/withdrawn, hold, a kept/ entry and a failed/ entry. Each field gives the value section 4
# names for that state, the rest of the report is as before, and the sentinel never appears. Hostile values (an escape
# sequence, a value past its bound, a link to a file or a folder in a record's place, no final newline) give unreadable;
# a failed/ name with a month of 13 counts as unreadable, and an unreadable entry before a readable one stops nothing. A
# link to a folder in the data root, or a file in place of kept/, fails au_root_check: exit 1, nothing read or written;
# so does a data root of the wrong mode; and with no data root at all, exit 1 and the fixed sentence, nothing written.
# Mutants: tests/mutants/T123a to T123c.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
cmd_install
records_add || bad "the fixture's kept/, failed/ and hold could not be copied"
release_says v0.1.1
check_job
B="$DATA/builds/$IR"
KEPT="$B/kept/2026-11-20T10:00:00Z-byvlad4zog2kq" FAILED="$B/failed/2026-11-22T10:00:00Z-bvuefucqhcs35"
rec "$DATA/_update/withdrawn" "auster-record 1	b7adwcqnfap56	1"
rec "$DATA/builds/stopped" "auster-record 1	household	2026-11-25T08:41:37Z"
export STUB_NOW=1795995000
F="$H/auster-report.txt"

report
same "$RC" 0 "the baseline: exit 0"
rep "$W/out" > "$W/base"
same "$(val withdrawn-told) / $(val stopped)" "b7adwcqnfap56 1 / household" "  ...withdrawn-told and stopped read from their records"

want() { # KEY=VALUE... -> the baseline report with those keys' values replaced
  printf '%s\n' "$@" > "$W/subs"
  awk -F'\t' 'NR == FNR { k = $0; sub(/=.*/, "", k); v = $0; sub(/^[^=]*=/, "", v); if (k != "") m[k] = v; next }
    ($1 in m) { print $1 "\t" m[$1]; next } { print }' "$W/subs" "$W/base"
}
check() { # LABEL KEY=VALUE... -> exit 0, and the report is the baseline with those values; no sentinel anywhere
  local label=$1; shift
  rm -f "$F"
  report
  want "$@" > "$W/want"; rep "$W/out" > "$W/got"
  if [ "$RC" = 0 ] && cmp -s "$W/want" "$W/got"; then ok "$label"; else bad "$label: exit $RC: $(diff "$W/want" "$W/got")"; fi
  if grep -qF zqsentinel "$W/out" "$W/err" "$F" 2>/dev/null; then bad "  ...a record's bytes appear"; fi
}
refused() { # LABEL -> exit 1, no report on standard output, and no file written
  local label=$1
  rm -f "$F"
  report
  if [ "$RC" = 1 ] && ! grep -q '^report	' "$W/out" && [ ! -e "$F" ]; then ok "$label"; else bad "$label: exit $RC, file $( [ -e "$F" ] && echo written || echo absent ): $(head -c 300 "$W/out")"; fi
}

NAMES="serving mac start stopped engine scripts offer tried withdrawn hold kept failed"
path_of() {
  case "$1" in
    serving|start|hold) echo "$B/$1" ;; mac|stopped) echo "$DATA/builds/$1" ;; engine) echo "$DATA/_update/engine" ;;
    scripts|offer|tried|withdrawn) echo "$DATA/_update/$1" ;; kept) echo "$KEPT" ;; failed) echo "$FAILED" ;;
  esac
}
fields_of() {
  case "$1" in
    serving) echo build setting speed ;; mac) echo memory gpu-limit keep-awake ;; start) echo start ;; stopped) echo stopped ;;
    engine) echo probe ;; scripts) echo auster ;; offer) echo newest-known ;; tried) echo last-check ;;
    withdrawn) echo withdrawn-told ;; hold) echo held ;; kept) echo kept ;; failed) echo failed ;;
  esac
}
value_of() { # NAME STATE -> what section 4 gives that record's fields in that state
  case "$1:$2" in
    stopped:absent) echo no ;; kept:absent|failed:absent) echo 0 ;; *:absent) echo none ;;
    kept:unreadable|failed:unreadable) echo "0, 1 unreadable" ;; *:unreadable) echo unreadable ;;
    kept:newer|failed:newer) echo "0, 1 newer" ;; *:newer) echo newer ;;
  esac
}
put_state() { # NAME STATE -> the record absent, unreadable (a sentinel in its bytes) or of a newer format
  local f; f=$(path_of "$1")
  rm -f "$f"
  case "$1:$2" in
    *:absent) ;;
    serving:unreadable|kept:unreadable|failed:unreadable) printf 'auster-descriptor 1\nzqsentinel\n' > "$f" ;;
    serving:newer|kept:newer|failed:newer) printf 'auster-descriptor 2\nzqsentinel\n' > "$f" ;;
    *:unreadable) printf 'auster-record 1\tzqsentinel\n' > "$f" ;;
    *:newer) printf 'auster-record 2\tzqsentinel\n' > "$f" ;;
  esac
  [ ! -e "$f" ] || chmod 600 "$f"
}
mkdir -p "$W/orig"
for n in $NAMES; do cp -p "$(path_of "$n")" "$W/orig/$n"; done
restore() { local n; for n in $NAMES; do rm -rf "$(path_of "$n")"; cp -p "$W/orig/$n" "$(path_of "$n")"; done; }

for state in absent unreadable newer; do
  for n in $NAMES; do
    put_state "$n" "$state"
    subs=(); for k in $(fields_of "$n"); do subs+=("$k=$(value_of "$n" "$state")"); done
    check "$n $state: ${subs[*]}" "${subs[@]}"
    restore
  done
  subs=()
  for n in $NAMES; do
    put_state "$n" "$state"
    for k in $(fields_of "$n"); do subs+=("$k=$(value_of "$n" "$state")"); done
  done
  check "every record $state at once" "${subs[@]}"
  restore
done

printf 'auster-record 1\tv0.1.1\033[31mzqsentinel\t1796000000\n' > "$DATA/_update/offer"
check "an offer whose version holds an escape sequence: unreadable" newest-known=unreadable
restore
rec "$DATA/_update/tried" "auster-record 1	253402300800"
check "a tried past the end of the year 9999: unreadable" last-check=unreadable
restore
rec "$W/offer-elsewhere" "auster-record 1	v0.1.1	1796000000"
rm -f "$DATA/_update/offer"; ln -s "$W/offer-elsewhere" "$DATA/_update/offer"
check "a link to a file in offer's place: unreadable" newest-known=unreadable
restore
rm -f "$DATA/_update/offer"; mkdir -m 700 "$DATA/_update/offer"
check "a folder in offer's place: unreadable" newest-known=unreadable
rmdir "$DATA/_update/offer"; restore
head -c "$(($(stat -f %z "$DATA/builds/mac") - 1))" "$W/orig/mac" > "$DATA/builds/mac"
check "a mac with no final newline: unreadable" memory=unreadable gpu-limit=unreadable keep-awake=unreadable
restore
cp -p "$FAILED" "$B/failed/2026-13-02T10:00:00Z-bvuefucqhcs35"
check "a failed/ name with a month of 13: counted as unreadable" "failed=1, 1 unreadable bvuefucqhcs35@2026-W47"
rm -f "$B/failed/2026-13-02T10:00:00Z-bvuefucqhcs35"
printf 'auster-descriptor 1\nzqsentinel\n' > "$B/kept/2026-11-01T00:00:00Z-byvlad4zog2kq"; chmod 600 "$B/kept/2026-11-01T00:00:00Z-byvlad4zog2kq"
check "an unreadable kept/ entry before a readable one: both counted" "kept=1, 1 unreadable"
rm -f "$B/kept/2026-11-01T00:00:00Z-byvlad4zog2kq"

mkdir -m 700 "$W/a folder"; rm -f "$DATA/_update/offer"; ln -s "$W/a folder" "$DATA/_update/offer"
refused "a link to a folder in offer's place: au_root_check refuses, exit 1, nothing written"
rm -f "$DATA/_update/offer"; restore
mv "$B/kept" "$W/kept-aside"; : > "$B/kept"; chmod 600 "$B/kept"
refused "a file in place of kept/: exit 1, nothing written"
rm -f "$B/kept"; mv "$W/kept-aside" "$B/kept"
chmod 750 "$DATA"
refused "a data root of mode 0750: exit 1, nothing written"
chmod 700 "$DATA"
report
same "$RC" 0 "  ...and with the data root put right, exit 0 again"
cp "$DATA/bin/auster" "$W/auster-copy"
rm -rf "$DATA"; rm -f "$F"
: > "$STUB_LOG"
HOME="$H" /bin/bash "$W/auster-copy" report > "$W/out" 2> "$W/err"; RC=$?
same "$RC" 1 "no data root: exit 1"
same "$(cat "$W/out")" "Auster is not installed on this Mac, so there is nothing to report." "  ...the fixed sentence alone"
[ -e "$F" ] && bad "  ...a file was written" || ok "  ...nothing written"
done_
