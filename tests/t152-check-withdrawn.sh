# T152 (U8; B5 step 6, D3.5, D3.8; docs/plans/withdrawn.md, section 3): the check job's notification of a withdrawn
# build, with a stand-in rule file whose --refresh says it fetched or not and whose --recipes prints the line (as T20's
# does). (i) `security` with no build waiting: one notification, S_WD_SECURITY, the fixed script and one argument, and
# _update/withdrawn holds the build served and 1; (ii) the next run, not fetched: none; (iii) the next run that fetched:
# S_WD_SECURITY again, count 2; (iv) a third that fetched: none; (v) the word same and -: the record deleted, then
# withdrawn again: notified again (a stand-in sequence; no registry can lift a withdrawal); (vi) the word unknown, with -
# and with a code: nothing notified, the record unchanged; (vii) the line's build not serving's: nothing; (viii) each of
# the five alarming codes and `other` (and a code a newer rule file knows), with and without a build waiting, gives its
# sentence; (ix) a new version noted in the same run: the update's notification, then the withdrawal's; (x) no address,
# `.local` name, device name, key, path or build id in any notification; (xi) after the build served is told twice,
# serving another build withdrawn `security`: notified, and the record holds that build and 1; (xii) with builds/stopped
# there: nothing notified, the record unchanged, and once it is gone the count resumes where it was; (xiii) serving
# unreadable at its first line, and serving with a whole build line but a broken launch line, the rule file's line in
# both naming that build withdrawn `security`: nothing notified, the record unchanged, _update/engine still written, exit 0.
# Mutants: tests/mutants/T152a (notified at every run), T152b (the second at the next run, not at the next that fetched),
# T152c (the build's id in the sentence), T152d (the count kept for another build), T152e (a word not judged clears the
# record), T152f (notified while stopped), T152g (judged without serving).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
export AU_CHECK_LIMIT=5
U="$DATA/_update" S="$DATA/builds/$IR/serving"
engine_job; engine_wait
same "$EJ_CODE" starting "the engine runs"
same "$(sed -n 2p "$S" | cut -f2)" "$IB1" "the Mac serves order 1"
wd_standin
SCRIPT='on run argv\ndisplay notification (item 1 of argv) with title "Auster"\nend run'
W_SECURITY="The build Auster serves on this Mac has been withdrawn because a security problem was found in it (security). It keeps serving; auster stop stops the server, and auster status says more."
W_SECURITY_WAITING="The build Auster serves on this Mac has been withdrawn because a security problem was found in it (security). It keeps serving until auster update moves it to another build."
W_EGRESS="The build Auster serves on this Mac has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving; auster stop stops the server, and auster status says more."
W_EGRESS_WAITING="The build Auster serves on this Mac has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving until auster update moves it to another build."
W_QUALITY="The build Auster serves on this Mac has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving, and auster status says more."
W_QUALITY_WAITING="The build Auster serves on this Mac has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving until auster update moves it to another build."
W_LICENSE="The build Auster serves on this Mac has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving, and auster status says more."
W_LICENSE_WAITING="The build Auster serves on this Mac has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving until auster update moves it to another build."
W_PUBLISHER="The build Auster serves on this Mac has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving, and auster status says more."
W_PUBLISHER_WAITING="The build Auster serves on this Mac has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving until auster update moves it to another build."
W_OTHER="The build Auster serves on this Mac has been withdrawn. It keeps serving, and auster status says more."
W_OTHER_WAITING="The build Auster serves on this Mac has been withdrawn. It keeps serving until auster update moves it to another build."
: > "$W/all"
run() { # FETCHED LINE -> the check job once, the stand-in saying FETCHED and giving LINE; NEW, the withdrawal notifications
  # it sent, and every notification kept in $W/all for (x)
  : > "$STUB_NOTIFY_LOG"
  wd_says "$1" "$2"
  check_job
  NEW=$(wd_notes)
  cat "$STUB_NOTIFY_LOG" >> "$W/all"
}
rec() { printf 'auster-record 1\t%s\t%s' "$1" "$2"; }

# --- (i) to (iv)
rm -f "$U/withdrawn"
run yes "$(wd_line withdrawn security)"
same "$NEW:$(notes)" 1:1 "(i) security, no build waiting: one notification"
same "$(last_wd_note)" "$W_SECURITY" "  ...S_WD_SECURITY"
same "$(awk -F'\t' '{ print NF }' "$STUB_NOTIFY_LOG"):$(cut -f1 "$STUB_NOTIFY_LOG")" "2:$SCRIPT" "  ...the fixed script and one argument"
same "$(told)" "$(rec "$IB1" 1)" "  ...and _update/withdrawn holds the build and 1"
run no "$(wd_line withdrawn security)"
same "$NEW:$(told)" "0:$(rec "$IB1" 1)" "(ii) the next run, whose check did not fetch: none, the record as it was"
run yes "$(wd_line withdrawn security)"
same "$NEW:$(last_wd_note)" "1:$W_SECURITY" "(iii) the next run that fetched: S_WD_SECURITY again"
same "$(told)" "$(rec "$IB1" 2)" "  ...the record's count 2"
run yes "$(wd_line withdrawn security)"
same "$NEW:$(told)" "0:$(rec "$IB1" 2)" "(iv) a third that fetched: none"

# --- (v) to (vii)
run yes "$(wd_line same -)"
same "$NEW:$(told)" "0:none" "(v) the word same and -: nothing notified, the record deleted"
run no "$(wd_line withdrawn security)"
same "$NEW:$(last_wd_note):$(told)" "1:$W_SECURITY:$(rec "$IB1" 1)" "  ...then withdrawn again: notified again, from one"
run yes "$(wd_line unknown -)"
same "$NEW:$(told)" "0:$(rec "$IB1" 1)" "(vi) the word unknown and -: nothing notified, the record unchanged"
run yes "$(wd_line unknown security)"
same "$NEW:$(told)" "0:$(rec "$IB1" 1)" "  ...the word unknown with a code: nothing notified, the record unchanged"
rm -f "$U/withdrawn"
run yes "$(wd_line withdrawn security "$IB2")"
same "$NEW:$(told)" "0:none" "(vii) the line's build not the one serving names: nothing notified, nothing recorded"

# --- (viii) each code, with and without a build waiting
for c in security egress quality license publisher other stolen; do
  case "$c" in other|stolen) v=W_OTHER ;; *) v=W_$(printf '%s' "$c" | tr a-z A-Z) ;; esac
  for f in withdrawn waiting; do
    rm -f "$U/withdrawn"
    run no "$(wd_line "$f" "$c")"
    if [ "$f" = waiting ]; then want=$v"_WAITING"; else want=$v; fi
    same "$NEW:$(last_wd_note)" "1:${!want}" "(viii) $c, the word $f: $want"
  done
done

# --- (ix) a new version noted in the same run
rm -f "$U/withdrawn"; echo v0.2.0 > "$U/wd-noted"
run yes "$(wd_line withdrawn security)"
same "$(notes)" 2 "(ix) a new version noted in the same run: two notifications"
same "$(cut -f2 "$STUB_NOTIFY_LOG" | tr '\n' '|')" "Auster v0.2.0 is out. auster status says what would change, and auster update asks before changing anything.|$W_SECURITY|" \
  "  ...the update's first, then the withdrawal's"
: > "$U/wd-noted"

# --- (xii) builds/stopped
printf 'auster-record 1\thousehold\t2026-11-30T08:00:00Z\n' > "$DATA/builds/stopped"
run yes "$(wd_line withdrawn security)"
same "$NEW:$(told)" "0:$(rec "$IB1" 1)" "(xii) with builds/stopped there: nothing notified, the record unchanged"
run yes "$(wd_line waiting security)"
same "$NEW:$(told)" "0:$(rec "$IB1" 1)" "  ...beside a build waiting too"
rm -f "$DATA/builds/stopped"
run yes "$(wd_line withdrawn security)"
same "$NEW:$(last_wd_note):$(told)" "1:$W_SECURITY:$(rec "$IB1" 2)" "  ...once it is gone, the count resumes where it was: the second, and 2"

# --- (xi) another build, after the first was told twice
cp -p "$S" "$W/serving-b1"
serving_put "$IB2" "$IMB" 4 32768 36.9
run no "$(wd_line withdrawn security "$IB2")"
same "$NEW:$(last_wd_note)" "1:$W_SECURITY" "(xi) serving another build, withdrawn security, after the first was told twice: notified"
same "$(told)" "$(rec "$IB2" 1)" "  ...and the record holds that build and 1"
cp -p "$W/serving-b1" "$S"

# --- (x) nothing of the Mac's own in any notification
same "$(grep -c "on this Mac has been withdrawn" "$W/all")" 20 "(x) the withdrawals notified above: 20 in all"
leaks=
for k in $(cat "$DATA/keys/engine.keys"); do grep -qF "$k" "$W/all" && leaks+=" a key"; done
for x in 10.0.0.5 .local ipad / "$IB1" "$IB2" "$IR" "$H"; do cut -f2 "$W/all" | grep -qF -- "$x" && leaks+=" [$x]"; done
same "$leaks" "" "  ...none holds an address, a .local name, a device's name, a key, a path or a build id"

# --- (xiii) serving that cannot be read
for c in first launch; do
  cp -p "$W/serving-b1" "$S"
  if [ "$c" = first ]; then sed -i '' '1s/.*/auster-descriptor one/' "$S"; else sed -i '' '5s/^launch	.*/launch	4/' "$S"; fi
  printf 'auster-record 1\t%s\t1\n' "$IB1" > "$U/withdrawn"
  rm -f "$U/engine"
  : > "$STUB_NOTIFY_LOG"; wd_says yes "$(wd_line withdrawn security)"
  check_job; rc=$?
  case "$c" in first) l="serving unreadable at its first line" ;; *) l="serving with a whole build line and a broken launch line" ;; esac
  same "$(wd_notes):$(told)" "0:$(rec "$IB1" 1)" "(xiii) $l: nothing notified, the record unchanged"
  [ -f "$U/engine" ] && ok "  ...and _update/engine still written" || bad "  ..._update/engine was not written: $(tail -n 3 "$W/check.out")"
  same "$rc" 0 "  ...exit 0"
done
cp -p "$W/serving-b1" "$S"
done_
