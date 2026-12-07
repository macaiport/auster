# T121 (docs/plans/report.md, sections 3 and 4): on an installed fixture with kept/, failed/ and hold, the check job's
# probe, and an update check that read the release, `auster report`, under umask 0, prints the report, a blank line and
# the words of rule 6, exactly, and nothing on standard error; ~/auster-report.txt holds the report alone, its bytes a
# prefix of standard output, mode 0600; every key is docs/report-fields.tsv's, in its order, each value matching its
# pattern; the values are the fixture's; the home folder changes by that file alone; with a live run holding the lock the
# same report is shown and the lock is unchanged; and the only programs it runs are the identity's (id, ps), sysctl,
# pmset, sw_vers, date and df.
# Mutants: tests/mutants/T121a to T121m.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
cmd_install
records_add || bad "the fixture's kept/, failed/ and hold could not be copied"
devices_n 1   # one device paired, beside Auster's own probe
release_says v0.1.1
check_job
export STUB_NOW=1795995000 STUB_MACOS=27.2.1   # Sunday 2026-11-29 23:30 UTC
week=$(/bin/date -u -r "$STUB_NOW" +%G-W%V)
F="$H/auster-report.txt"

snapshot "$H" > "$W/before"
umask 0
report
umask 022
same "$RC" 0 "auster report: exit 0"
[ -s "$W/err" ] && bad "standard error: $(cat "$W/err")" || ok "nothing on standard error"
conforms "$W/out" "every key is docs/report-fields.tsv's, in its order, each value matching its pattern"
{ rep "$W/out"; printf '\n%s\n' "$WORDS"; } > "$W/expect"
cmp -s "$W/expect" "$W/out" && ok "standard output: the report, a blank line and rule 6's words, exactly" \
  || bad "standard output is not the report, a blank line and the words: $(diff "$W/expect" "$W/out")"
rep "$W/out" > "$W/rep"
cmp -s "$W/rep" "$F" && ok "~/auster-report.txt holds the report alone" || bad "the file: $(diff "$W/rep" "$F" 2>&1)"
same "$(head -c "$(stat -f %z "$F")" "$W/out" | shasum)" "$(shasum < "$F")" "  ...its bytes a prefix of standard output"
same "$(stat -f %Lp "$F")" 600 "  ...mode 0600, under umask 0"
snapshot "$H" > "$W/after"
same "$(diff "$W/before" "$W/after" | grep '^[<>]' | cut -f3 | sort -u)" auster-report.txt \
  "the home folder, the data root within it, changed by ~/auster-report.txt alone"

same "$(val memory)" 64 "memory: 64 (64 GiB)"
same "$(val gpu-limit)" 81 "gpu-limit: 81 (53,084 MiB of 64 GiB)"
same "$(val speed)" 37 "speed: 37 (36.9 tokens a second)"
same "$(val macos)" 27 "macos: 27 (from 27.2.1)"
same "$(val week)" "$week" "week: the ISO week of STUB_NOW, in UTC ($week)"
same "$(val devices)" 1 "devices: 1 (the one paired, Auster's own probe passed over)"
same "$(val auster)" "v0.1.0 release" "auster: the stamp's version and line"
same "$(val newest-known)" v0.1.1 "newest-known: the version offer holds"
same "$(val recipe)" "$IR" "recipe: the installed recipe's id"
same "$(val build)" "$IB1" "build: the build serving names"
same "$(val setting)" "4 32768" "setting: people and context"
same "$(val kept)" 1 "kept: the one entry of the fixture"
same "$(val failed)" "1 bvuefucqhcs35@2026-W47" "failed: the entry's build and the ISO week of its name's date"
same "$(val held)" 1 "held: the hold's one build"
same "$(val unchecked-programs)" no "unchecked-programs: no jobs/previous"

calls=$(cut -d' ' -f1 "$STUB_LOG" | sort -u | tr '\n' ' ')
other=$(cut -d' ' -f1 "$STUB_LOG" | sort -u | grep -vxE 'id|ps|sysctl|pmset|sw_vers|date|df' | tr '\n' ' ')
same "$other" "" "it runs only id, ps, sysctl, pmset, sw_vers, date and df ($calls)"
for c in curl nc open osascript launchctl arp scutil networksetup route ipconfig caffeinate tmutil; do
  grep -q "^$c\( \|$\)" "$STUB_LOG" && bad "it ran $c"
done
ok "  ...no curl, nc, open, osascript, launchctl, arp, scutil, networksetup, route, ipconfig, caffeinate or tmutil"

stale_lock "$DATA/builds/updating" $$ "" "Thu Nov 26 09:00:00 2026"   # this shell, as the ps stub gives its start: live
lock=$(shasum < "$DATA/builds/updating")
report
same "$RC" 0 "with a live run holding the lock: exit 0"
cmp -s "$W/expect" "$W/out" && ok "  ...the same report and words" || bad "  ...it differs: $(diff "$W/expect" "$W/out")"
same "$(shasum < "$DATA/builds/updating")" "$lock" "  ...the lock file unchanged"
rm -f "$DATA/builds/updating"
done_
