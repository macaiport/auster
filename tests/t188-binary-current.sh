# T188: the binary is current (docs/plans/front-door.md, sections 13a and 15: The binary is current). In a scratch tree
# holding tests/run.sh, tools/build-frontdoor, door/ and common/frontdoor.src as this tree has them, tests/run.sh goes
# past its comparison and runs the test asked for (a stand-in that says it ran). With one byte added to a file under
# door/, and again with a file added there, it stops with exit 1, saying to run tools/build-frontdoor, and runs no test.
# Mutants: tests/mutants/T188a (the comparison skipped).
. "$TESTS/lib.sh"
W=$(mktemp -d "${TMPDIR%/}/t188.XXXXXX")
trap 'rm -rf "$W"' EXIT
T=$W/tree
mkdir -p "$T/tests" "$T/tools" "$T/common"
cp "$ROOT/tests/run.sh" "$T/tests/" && cp "$ROOT/tools/build-frontdoor" "$T/tools/" && cp -R "$ROOT/door" "$T/" &&
  cp "$ROOT/common/frontdoor.src" "$T/common/" || { bad "the scratch tree could not be made"; done_; }
printf 'echo "the stand-in test ran"\n' > "$T/tests/t9999-standin.sh"
run() { /bin/bash "$T/tests/run.sh" 9999 > "$W/out" 2>&1; RC=$?; }
stopped() { # LABEL -> run.sh stopped at its comparison, with its words, and ran no test
  run
  same "$RC" 1 "$1: tests/run.sh stops (exit 1)"
  grep -qF "door/'s sources are not the ones common/frontdoor was built from (common/frontdoor.src); run tools/build-frontdoor" "$W/out" &&
    ok "  ...saying to run tools/build-frontdoor" || bad "  ...its words: $(cat "$W/out")"
  grep -q 'stand-in test ran' "$W/out" && bad "  ...and the test ran anyway" || ok "  ...and runs no test"
}

run
same "$RC" 0 "door/ as common/frontdoor.src has it: tests/run.sh runs"
grep -qx 'the stand-in test ran' "$W/out" && ok "  ...the test asked for" || bad "  ...the test did not run: $(cat "$W/out")"

cp "$T/door/main.go" "$W/main.go"
printf '\n' >> "$T/door/main.go"
stopped "one byte added to door/main.go"
cp "$W/main.go" "$T/door/main.go"

printf 'x\n' > "$T/door/extra.txt"
stopped "a file added under door/"
done_
