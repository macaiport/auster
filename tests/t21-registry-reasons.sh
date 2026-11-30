# T21 (U8; A3, D3.8; docs/plans/withdrawn.md, sections 2 and 3): a withdrawal's reason. With
# tests/fixtures/registry/reasons.tsv: registry.js gives order 1 the verdict `withdrawn` and the withdrawal `other` for
# `stolen` (a code not in A3's list, which still withdraws), passes over the `Security` and escape-sequence lines (lines 10
# and 11), and order 2 is chosen; tools/check-registry fails the file and names both lines. On a Mac serving order 1,
# release v0.2.0's registry with the fixture's three `withdraw` lines (naming this Mac's builds): the check job, which
# fetches it, notifies S_WD_OTHER_WAITING; `auster status` says section 2.2's `other` sentence; the update's question says
# the `other` line; `stolen` appears in none of their output, nor in the stub notifier's log, and no escape sequence is
# printed. With order 1 withdrawn `superseded`, and then `corrected`, each typed in here as T52 types its registries
# (`extend` with `rec withdraw`): no withdrawal notified and no record written over three runs that fetch. Rollback's
# half is T27's.
# Mutants: tests/mutants/T21a (registry.js prints the reason as it came), T21b (capability.js's line gives it as it came,
# so the rule file refuses the line and the recipe reads `unknown`), T21c (a withdrawal of an unknown reason passed over),
# T21d (notify on `superseded`).
. "$TESTS/lib.sh"
. "$TESTS/registry-helpers.sh"
F="$REG/reasons.tsv"
o=$(reader "$F" "$HH")
same "$(kind "$o" build | cut -f2-5 | tr '\t\n' ' |')" "1 withdrawn other $B1|2 ok - $B2|" \
  "registry.js: order 1 withdrawn, its reason other; order 2 ok"
same "$(passed_lines "$o")" "10,11" "  ...the Security and escape-sequence lines passed over"
same "$(taken "$o")" "$B2" "  ...and order 2 is chosen"
printf '%s\n' "$o" | grep -q stolen && bad "  ...stolen printed" || ok "  ...stolen printed nowhere"
g=$(gate "$F" 2>&1); rc=$?
[ "$rc" != 0 ] && ok "tools/check-registry fails the file" || bad "tools/check-registry passed it"
printf '%s\n' "$g" | grep -q '^line 10: ' && printf '%s\n' "$g" | grep -q '^line 11: ' && ok "  ...naming both lines" || bad "  ...$g"

# --- on a Mac serving order 1
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
export AU_CHECK_LIMIT=10
U="$DATA/_update" T0=1800000000 DAY=86400
engine_job; engine_wait
same "$EJ_CODE" starting "the engine runs"
same "$(sed -n 2p "$DATA/builds/$IR/serving" | cut -f2)" "$IB1" "the Mac serves order 1"
R="$FX/registry-v0.2.0.tsv"
install_registry "$R" v0.2.0
grep '^withdraw	' "$F" | sed "s/	$B1	/	$IB1	/; s/	$B2	/	$IB2	/" >> "$R"
same "$(grep -c '^withdraw	' "$R")" 3 "release v0.2.0's registry holds the fixture's three withdraw lines"
release() { # VERSION REGISTRY -> release's changelog names VERSION and its registry is REGISTRY, as the check fetches them
  printf '# Changelog\n\n## %s (2026-12-01)\n\nA withdrawal.\n' "$1" > "$FX/changelog-$1.md"
  route_drop "$CHANGELOG"; route_drop "$REGISTRY"
  curl_route GET "$CHANGELOG" 200 "$FX/changelog-$1.md"; curl_route GET "$REGISTRY" 200 "$2"
}
release v0.2.0 "$R"
check_job AU_UPDATE_NOW=$T0
same "$(last_wd_note)" "The build Auster serves on this Mac has been withdrawn. It keeps serving until auster update moves it to another build." \
  "the check that fetched it: S_WD_OTHER_WAITING"
grep -q stolen "$STUB_NOTIFY_LOG" && bad "  ...stolen in the stub notifier's log" || ok "  ...stolen nowhere in the stub notifier's log"
auster status
outsays "The build it serves now, $IB1, has been withdrawn. It keeps serving until the update above is made." "auster status: section 2.2's other sentence"
says_not stolen "  ...stolen nowhere in its output"
grep -q $'\033' "$W/out" && bad "  ...an escape sequence printed" || ok "  ...and no escape sequence"
install_tree "$R" "$COMMIT2"
route_drop "$API/heads/release"; commit_route heads/release "$COMMIT2"
update_run $'no\n'
same "$RC" 1 "the update, answered no: exit 1"
says "  Withdrawn   The build it serves now has been withdrawn." "  ...the question says the other line"
says_not stolen "  ...stolen nowhere in its output"
grep -q $'\033' "$W/out" && bad "  ...an escape sequence printed" || ok "  ...and no escape sequence"

# --- the calm codes: nothing notified, nothing recorded, over three runs that fetch
rm -f "$U/withdrawn"
d=0 v=2
for c in superseded corrected; do
  install_registry "$FX/good.tsv" "v0.$((v + 1)).0"
  extend "$FX/good.tsv" "$FX/calm-$c.tsv" "$(rec withdraw "$IB1" "$c")"
  : > "$STUB_NOTIFY_LOG"
  for i in 1 2 3; do
    v=$((v + 1)) d=$((d + 1))
    sed "1s/.*/auster-registry	1	v0.$v.0/" "$FX/calm-$c.tsv" > "$FX/calm-$c-$v.tsv"
    release "v0.$v.0" "$FX/calm-$c-$v.tsv"
    check_job AU_UPDATE_NOW=$((T0 + d * DAY))
  done
  same "$(grep -c '^withdraw	' "$U/registry")" 1 "order 1 withdrawn $c: the last check fetched its registry"
  same "$(update_notes):$(wd_notes):$(told)" "3:0:none" "  ...three runs that fetched: each version told, no withdrawal notified, no record"
done
done_
