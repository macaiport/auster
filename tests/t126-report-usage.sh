# T126 (docs/plans/report.md, section 3 rule 9): `auster report` takes no argument: with one it exits 2 with au_usage's
# text on standard error, which names report, and runs nothing it would read (no pmset, df, sw_vers or date); and it
# works while builds/stopped exists, saying household.
# Mutant: tests/mutants/T126a.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
cmd_install
for args in x "x y" --all; do
  report $args
  same "$RC" 2 "auster report $args: exit 2"
  grep -qF 'usage: auster status | report | update' "$W/err" && ok "  ...au_usage's text on standard error, naming report" \
    || bad "  ...standard error: $(cat "$W/err")"
  same "$(grep -cE '^(pmset|df|sw_vers|date)( |$)' "$STUB_LOG")" 0 "  ...nothing read: no pmset, df, sw_vers or date"
  [ -e "$H/auster-report.txt" ] && bad "  ...a file was written" || ok "  ...nothing written"
done
rec "$DATA/builds/stopped" "auster-record 1	household	2026-11-25T08:41:37Z"
report
same "$RC" 0 "auster report while builds/stopped exists: exit 0"
same "$(val stopped)" household "  ...the report says household"
done_
