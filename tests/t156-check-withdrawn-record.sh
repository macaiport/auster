# T156 (U8; docs/plans/withdrawn.md, section 3; D3.1): the check job's record of a withdrawal told, _update/withdrawn,
# through T6's table (tests/records-helpers.sh, which T6 and T95 also run it through): absent; the build with 1 and with
# 2; a link; 4,097 bytes; a second line; two fields and four; a first field other than `auster-record 1` that is not a
# newer format's, `auster-record 0` among them; a build out of its pattern; counts 0 and 3: each damaged one reads as
# told nothing. A newer format (`auster-record 2`) reads as newer, and common/auster's au_newer_records names it (T95's
# row). Then on an installed Mac, with a stand-in rule file whose --recipes names the build served withdrawn `security`:
# a folder in the record's place reads as told nothing, its write is refused and nothing is notified, at every run; a
# record of a newer format is left byte for byte, never deleted by a clear (the word same and -), and no withdrawal is
# notified while it is there, though the probe's notifications still are (the address changed).
# Mutants: tests/mutants/T156a (a newer record read as absent), T156b (the record missing from au_newer_records), T156c
# (a folder in the record's place written into: notified at every run).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/records-helpers.sh"
records_env
P=$(path_of withdrawn)
put() { printf "$1" > "$P"; }   # FORMAT -> the record holds it, the format given as printf's
reads() { # WANT LABEL -> the check job's reader on the record as it is
  same "$(read_with check.withdrawn "$P")" "$1" "$2"
}
rm -f "$P"; reads absent "absent: told nothing"
put "auster-record 1\t$IB1\t1\n"; reads ok "the build, told once: read"
( . "$W/check-readers.sh"; DATA=$D; printf 'auster-record 1\t%s\t2\n' "$IB1" > "$P"; withdrawn_read; printf '%s %s' "$WD_BUILD" "$WD_COUNT" ) > "$W/two" 2>&1
same "$(cat "$W/two")" "$IB1 2" "the build, told twice: read, with its count"
good withdrawn "$W/elsewhere"; rm -f "$P"; ln -s "$W/elsewhere" "$P"; reads absent "a link: told nothing"; rm -f "$P"
{ printf 'auster-record 1\t%s\t1' "$IB1"; head -c 4065 /dev/zero | tr '\0' ' '; printf '\n'; } > "$P"
same "$(stat -f %z "$P")" 4097 "  (the record of 4,097 bytes is 4,097 bytes)"
reads absent "4,097 bytes: told nothing"
put "auster-record 1\t$IB1\t1\nauster-record 1\t$IB1\t1\n"; reads absent "a second line: told nothing"
put "auster-record 1\t$IB1\n"; reads absent "two fields: told nothing"
put "auster-record 1\t$IB1\t1\tmore\n"; reads absent "four fields: told nothing"
put "auster-record 0\t$IB1\t1\n"; reads absent "auster-record 0: told nothing, not a newer format"
put "auster-recorded 1\t$IB1\t1\n"; reads absent "another first field: told nothing"
put "auster-record x\t$IB1\t1\n"; reads absent "auster-record and no number: told nothing"
put "auster-record 1\tB${IB1#b}\t1\n"; reads absent "a build out of its pattern: told nothing"
put "auster-record 1\t$IB1\t0\n"; reads absent "count 0: told nothing"
put "auster-record 1\t$IB1\t3\n"; reads absent "count 3: told nothing"
put "auster-record 2\t$IB1\t1\n"; reads newer "auster-record 2: a newer format's"
au_newer_records
same "${AU_NEWER[*]:-}" "$P" "au_newer_records names _update/withdrawn of a newer format, and nothing else (T95's row)"
rm -f "$P"
cd "$W" || exit 1

# --- on an installed Mac
. "$TESTS/job-helpers.sh"
job_install
export AU_CHECK_LIMIT=5
U="$DATA/_update"
engine_job; engine_wait
same "$EJ_CODE" starting "the engine runs"
wd_standin
wd_says yes "$(wd_line withdrawn security)"
mkdir "$U/withdrawn"
for i in 1 2; do
  : > "$STUB_NOTIFY_LOG"
  check_job
  same "$(notes)" 0 "a folder in the record's place, run $i: nothing notified"
  same "$(ls -A "$U/withdrawn" | wc -l | tr -d ' ')" 0 "  ...and nothing written into it"
done
[ -d "$U/withdrawn" ] && ok "  ...the folder left as it is" || bad "  ...the folder is gone"
rmdir "$U/withdrawn"
: > "$STUB_NOTIFY_LOG"; check_job
same "$(wd_notes):$(told)" "1:auster-record 1	$IB1	1" "the folder gone: the next run notifies, and writes the record"
rm -f "$U/withdrawn"

printf 'auster-record 2\t%s\t1\n' "$IB1" > "$U/withdrawn"
was=$(shasum -a 256 < "$U/withdrawn")
: > "$STUB_NOTIFY_LOG"
check_job STUB_NET_ADDR=10.0.0.6
same "$(wd_notes)" 0 "a newer record, the build served withdrawn: no withdrawal notified"
same "$(notes):$(last_note)" "1:This Mac's address on the home network has changed, so devices cannot reach Auster's server. auster restart moves the server to the new address." \
  "  ...while the probe's notifications still are (the address changed)"
same "$(shasum -a 256 < "$U/withdrawn")" "$was" "  ...and the record byte for byte as it was"
wd_says yes "$(wd_line same -)"
check_job
same "$(shasum -a 256 < "$U/withdrawn" 2>/dev/null)" "$was" "a newer record, the word same and -: never deleted by a clear"
wd_says no "$(wd_line withdrawn security)"
: > "$STUB_NOTIFY_LOG"; check_job
same "$(wd_notes):$(shasum -a 256 < "$U/withdrawn")" "0:$was" "  ...and still nothing notified, the record as it was"
done_
