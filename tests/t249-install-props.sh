# T249 (docs/plans/photos.md, section 5): the install's test asks the candidate's /props once, between /health and the
# recipe's test, for a build with a vision part. On a Mac where order 1 does not fit, offered $IBV: a candidate that takes
# the part and says vision false, gives no modalities, answers 401 or 500, or answers what is not JSON fails, each time
# with `vision fail <reason>` and `result fail` shown as the test's lines, the descriptor in failed/, the recipe's test
# not run (no chat request to the candidate), nothing serving, and exit 5. One whose /props says vision true passes: the
# driver says its Photos line and the recipe's test runs. The key reaches /props in a header read from a file, and is in
# no argument of any curl the runs made. After `auster remove`, a build without a part (order 1, on a 64 GB Mac) is not
# asked. Mutants: tests/mutants/T249a (the question left out), T249b (any answer taken), T249c (no modalities taken as a
# pass), T249d (every build asked), T249e (the key on the command line).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
install_env
install_registry "$FX/registry.tsv" v0.1.0 "$IB1" "$IBV" "$IB2"
install_tree "$FX/registry.tsv"
CP=18484   # the candidate's port (B3 step 10)
asked() { requests 127.0.0.1:$CP | grep -c "$1"; }   # PATH -> how many requests to the candidate asked PATH

fails() { # SETTING VALUE REASON -> the stub engine's /props set so, an install that fails its test for REASON
  grep -v "^port=$CP	" "$STUB_ENGINE_DIR/config" > "$W/config"; cat "$W/config" > "$STUB_ENGINE_DIR/config"
  engine_set "port=$CP" "$1" "$2"
  rm -rf "$STUB_CURL_DIR/requests" "$DATA/builds/$IR/failed"
  AU_GPU_MIB=27648 AU_RAM_BYTES=38654705664 run_install $'no\nyes\nipad\n' "$IR"
  same "$RC" 5 "/props $1 $2: exit 5"
  same "$(grep -x -A 1 "  vision fail $3" "$W/out")" "  vision fail $3
  result fail" "  ...the test's lines: vision fail $3, then result fail"
  same "$(asked '/props$')" 1 "  .../props asked once"
  same "$(asked /chat/completions)" 0 "  ...the recipe's test not run"
  says "The build did not pass the recipe's test on this Mac, so nothing is serving and nothing is loaded." "  ...the build failed"
  same "$(ls "$DATA/builds/$IR/failed" 2>/dev/null | sed 's/^.*Z-//')" "$IBV" "  ...its descriptor in failed/"
  [ -e "$DATA/builds/$IR/serving" ] && bad "  ...a build serves" || ok "  ...and nothing serves"
  says_not "Photos: the engine takes them." "  ...and no Photos line"
}
says_not() { if grep -qF -- "$1" "$W/out"; then bad "$2"; else ok "$2"; fi; }

fails vision false false
fails vision none no-modalities
fails props 401 "http 401"
fails props 500 "http 500"
fails props not-json not-json

# --- vision true: it passes, and says so
grep -v "^port=$CP	" "$STUB_ENGINE_DIR/config" > "$W/config"; cat "$W/config" > "$STUB_ENGINE_DIR/config"
rm -rf "$STUB_CURL_DIR/requests"
AU_GPU_MIB=27648 AU_RAM_BYTES=38654705664 run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "/props vision true: exit 0, installed"
says "  Photos: the engine takes them." "  ...the driver says the Photos line"
same "$(asked '/props$')" 1 "  .../props asked once"
[ "$(asked /chat/completions)" -gt 0 ] && ok "  ...the recipe's test ran" || bad "  ...the recipe's test did not run"
same "$(sed -n 2p "$DATA/builds/$IR/serving" | cut -f2)" "$IBV" "  ...and the build with the part serves"

# --- the key: in a header read from a file, never on a command line
n=0
for s in "$STUB_ENGINE_DIR"/starts/*; do
  [ "$(sed -n '/^--port$/{n;p;}' "$s/args")" = "$CP" ] || continue
  n=$((n + 1))
  grep -F -f "$s/keys" "$STUB_LOG" | grep -q '^curl' && bad "a candidate's key is in a curl argument: $(grep -F -f "$s/keys" "$STUB_LOG" | head -n 1)"
done
same "$n" 6 "six candidates started, one for each install"
grep '^curl' "$STUB_LOG" | grep -F "/props" | grep -qE -- '-H @[^ ]*/test-key/header' && ok "  .../props asked with the key's header read from a file in the test's folder" ||
  bad "  .../props not asked with a header file: $(grep '^curl' "$STUB_LOG" | grep -F /props | head -n 1)"

# --- a build without a part is not asked
ANSWERS=$'yes\nyes\n' auster remove
same "$RC" 0 "auster remove"
rm -rf "$STUB_CURL_DIR/requests"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "a first install on a 64 GB Mac, of order 1, which has no part: exit 0"
same "$(sed -n 2p "$DATA/builds/$IR/serving" | cut -f2)" "$IB1" "  ...order 1 serves"
same "$(asked '/props$')" 0 "  ...its candidate was not asked /props"
says_not "Photos" "  ...and no Photos line"
done_
