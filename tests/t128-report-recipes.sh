# T128 (docs/plans/report.md, section 4, each recipe's block): a first install whose test failed, which leaves failed/ and
# no serving, start or key, still gets its recipe's block: build none, failed naming the build, and devices 0. With
# several recipes (records_fixture three, staged in a test home's data root, the one au_identity sets), one block each, in
# the order of their ids, after the Mac's block, which comes once.
# Mutants: tests/mutants/T128a and T128b.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
cmd_install
export STUB_NOW=1795995000
B="$DATA/builds/$IR"
rm -f "$B/serving" "$B/start" "$DATA"/keys/k*
mkdir -p -m 700 "$B/failed"
cp "$TESTS/fixtures/records/two/builds/rapdsanqlj2eu/failed/2026-11-22T10:00:00Z-bvuefucqhcs35" "$B/failed/"
chmod 600 "$B/failed/2026-11-22T10:00:00Z-bvuefucqhcs35"
report
same "$RC" 0 "a first install whose test failed: exit 0"
conforms "$W/out" "  ...the report held to the field list"
same "$(val recipe)" "$IR" "  ...the recipe's block is there"
same "$(val build) / $(val setting) / $(val speed) / $(val start)" "none / none / none / none" "  ...build, setting, speed and start none"
same "$(val failed)" "1 bvuefucqhcs35@2026-W47" "  ...failed names the build"
same "$(val devices)" 0 "  ...devices 0"

AUSTER="$DATA/bin/auster"
mkdir "$W/three"; H=$(make_home "$W/three"); DATA="$H/Library/Application Support/Auster"
records_fixture three "$DATA" || bad "records_fixture three"
: > "$DATA/.auster-data-root"; chmod 600 "$DATA/.auster-data-root"; chmod 700 "$DATA"
: > "$STUB_LOG"
HOME="$H" /bin/bash "$AUSTER" report > "$W/out" 2> "$W/err"; RC=$?
same "$RC" 0 "three recipes: exit 0"
conforms "$W/out" "  ...the report held to the field list"
same "$(rep "$W/out" | grep -c '^report	')" 1 "  ...the Mac's block once"
same "$(rep "$W/out" | awk -F'\t' '$1 == "recipe" { print $2 }' | tr '\n' ' ')" "r6xnosrsvgruc rapdsanqlj2eu rkfbt7hbg4kzw " \
  "  ...one block for each recipe, in the order of their ids"
same "$(val build 1) $(val build 2) $(val build 3)" "bx33a5rua3kky bm4smkutoesko bjhl5vv2hfgyg" "  ...each its own build"
done_
