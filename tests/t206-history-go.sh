# T206: the store, in Go (docs/plans/history.md, sections 5 and 8): `go test` on door/ with the Go that
# tools/build-frontdoor names, found by tests/run.sh before it empties the environment (door/history_test.go): the
# file's name from an id and its second line; the number's comparison; the identity's keys matched exactly; the race,
# with a hook that holds one write between reading the number and the rename, so that of two writes at once one is
# refused; with the same hook, a device's second PUT while its first is read gets `busy`, and a device revoked while
# its write is under way is refused with nothing left; the counter rebuilt, and an interrupted write's unfinished file
# swept then; and T194's races: a revoke between the read of a device's record and the write of its number, and the
# same at its move, leave the device revoked and no file of its. (The script's line and /sw.js join at step 6.)
# Mutants: T206a (no lock for an account), T206b (two PUTs of one device read at once), T206c (the device not looked
# for again before the rename), T206d (a number's device not looked for again once its pins file is written), T206e (a
# moved device not looked for again after the rename).
. "$TESTS/lib.sh"
if [ -z "${AU_TEST_GO:-}" ] || [ ! -x "$AU_TEST_GO" ]; then
  bad "no Go: tools/build-frontdoor --go names none on this Mac"
  done_
fi
out=$(cd "$ROOT/door" && CGO_ENABLED=0 GOTOOLCHAIN=local GOFLAGS= GOPATH="$AU_TEST_GO_HOME/path" GOCACHE="$AU_TEST_GO_HOME/cache" \
  "$AU_TEST_GO" test -count=1 -v -run 'TestHistory' . 2>&1)
rc=$?
same "$rc" 0 "go test of the store and its races"
[ "$rc" = 0 ] || printf '%s\n' "$out" | grep -v '^=== RUN' | tail -n 20
for t in File Number Identity Race Busy RevokedMeanwhile Rebuild PinRevoked MoveRevoked; do
  case "$out" in *"--- PASS: TestHistory$t "*) ok "  ...TestHistory$t passed" ;; *) bad "  ...TestHistory$t did not pass" ;; esac
done
done_
