# T84: no credential and no key leaves the Mac (B7, as the front door has it: docs/plans/front-door.md, sections 7, 8,
# 10 and 15). The secrets are the devices' credentials and Auster's own (door/probe), which the front door asks for, and
# the engine's keys (door/engine.keys: the front door's and Auster's own probe key; and the install's test key), which
# only the engine asks for. The run: an install, whose last step is `auster pair`; two checks by the check job (its
# probes, the second of a front door that lets a request with no credential through, and a notification); two devices
# paired and one asking the front door with its credential; `auster pair Household ipad3`, which draws its trust code and
# gives up; `device revoke`, `device rename`, `status`, `auster open` and `auster open --app`; and two updates (U4:
# `auster update` over SSH, its question answered no; and, once no device is paired, a second paste that checks a server
# whose speed is 0 through its front door and, since it finished the install, runs `auster pair`). Then:
# - A credential is in no request the stub curl sent but to the front door's loopback listener or its HTTPS listener
#   (never to its trust listener, plain HTTP on the home network), and an engine key in none but to the engine's own
#   address on 127.0.0.1 or the test's; as positive controls, door/probe and a device's credential are in requests to the
#   front door, and Auster's own probe key in one to the engine.
# - No secret is in any stub's logged arguments (STUB_LOG: curl's, the drawing program's, open's), in logs/, in the check
#   job's output, in the notifier's or the alerts' arguments, in the address `auster open` opened, in what the install
#   and the commands printed or drew on the terminal, or in any file under the runs' own TMPDIR, which holds no folder of
#   Auster's after them.
# - Under the home folder only door/probe holds a credential and only door/engine.keys an engine key: a device's
#   credential is in no file.
# What it covered elsewhere now: `key copy` and the clipboard, gone with keys/ (T134); the pairing code in no argument,
# no log and no file (T83); the code `auster open` opens with (T131); no credential left outside door/ (T136); records
# named by the credential's hash (T170).
# Mutants: tests/mutants/T84a (door/probe's credential on curl's command line in the server check), T84b (the same, in
# the check job's probe of the front door), T84c (Auster's own probe key on curl's command line, in the check job's probe
# of the engine).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install   # TMPDIR is the runs' own, $W/tmp/: what they leave in it is searched below
cp "$W/out" "$W/printed"
P() { cat "$W/out" >> "$W/printed"; }
OP=$(awk -F'\t' '$1 == "old" { print $2 }' "$DATA/door/ports") HP=$(awk -F'\t' '$1 == "https" { print $2 }' "$DATA/door/ports")
engine_up
AU_CHECK_LIMIT=5 check_job
same "$(probe_field probe)" ok "the check job's probe: ok"
door_set open
AU_CHECK_LIMIT=5 check_job
same "$(probe_field probe)" open "the check job's probe of a front door that lets a request with no credential through: open"
same "$(notes)" 1 "and a notification"
door_set ok
K1=$(cred_of ipad) K2=$(cred_of ipad2)
same "$(ask_door "$K2")" 200 "a paired device asks the front door with its credential: 200"
auster pair Household ipad3
same "$RC" 1 "auster pair Household ipad3: no device pairing within its time, exit 1"
grep -qF 'start#' "$W/screen" && ok "  ...its trust code drawn" || bad "  ...no trust code drawn: $(head -n 3 "$W/out")"
P
auster device revoke ipad
same "$RC" 0 "device revoke ipad: passed"
P
auster device rename ipad2 "Hall iPad"
same "$RC" 0 "device rename ipad2: passed"
P
auster status
same "$RC" 0 "auster status: passed"
P
auster open
same "$RC" 0 "auster open: the chat page opened on this Mac"
P
auster open --app
same "$RC" 0 "auster open --app: the same, for the app"
P
waiting_b1
ANSWERS=$'no\n' SSH_CONNECTION='10.0.0.9 50111 10.0.0.5 22' auster update
same "$RC" 1 "auster update over SSH, its question answered no: exit 1"
P
auster device revoke "Hall iPad"
same "$RC" 0 "the last device revoked: no device is paired"
P
cp "$W/pristine/store/$SA" "$DATA/store/$SA"; cp "$W/pristine/builds/$IR/serving" "$DATA/builds/$IR/serving"
speed_set 0; rm -f "$DATA/_update/scripts"
repaste $'\n'
same "$RC" 0 "a second paste, serving's speed 0 and no stamp: its check passes"
grep -qF 'which starts now' "$W/out" && ok "  ...and, the install finished with no device paired, it runs auster pair" ||
  bad "  ...no pairing: $(tail -n 5 "$W/out")"
P

# The secrets, each on a line of its own: none empty, since an empty pattern would match everything
printf '%s\n' "$(cat "$DATA/door/probe")" "$K1" "$K2" | grep -E '^[0-9a-f]{64}$' | sort -u > "$W/creds-all"
same "$(wc -l < "$W/creds-all" | tr -d ' ')" 3 "three credentials: Auster's own (door/probe), ipad's and ipad2's"
cat "$DATA/door/engine.keys" "$STUB_ENGINE_DIR"/starts/*/keys 2> /dev/null | grep -E '^[0-9a-f]{32}$' | sort -u > "$W/ekeys"
same "$(wc -l < "$W/ekeys" | tr -d ' ')" 3 "three engine keys: the front door's, Auster's own probe key and the install's test key"
tk=$(grep -vxF -f "$DATA/door/engine.keys" "$W/ekeys")
[ -n "$tk" ] && grep -qxF "$tk" "$(start_on "$CPORT")/keys" 2> /dev/null && ok "  ...the third the test key, given to the candidate at $CPORT" ||
  bad "  ...the key not in door/engine.keys [$tk] is not the candidate's"
cat "$W/creds-all" "$W/ekeys" > "$W/secrets"

# Requests: a credential only to the front door's loopback or HTTPS listener, an engine key only to the engine
door=0 eng=0 other=0 hits=
for d in "$STUB_CURL_DIR"/requests/*; do
  u=$(cat "$d/url") to=other
  case "$u" in
    "http://127.0.0.1:$OP/"*|"https://test-mac.local:$HP/"*) to=door ;;
    "http://127.0.0.1:$EP/"*) to=engine ;;
    http://127.0.0.1:1[0-9][0-9][0-9][0-9]/*) p=${u#http://127.0.0.1:}; p=${p%%/*}
      [ "$p" -ge 18484 ] && [ "$p" -le 18583 ] && to=engine ;;
  esac
  case $to in door) door=$((door + 1)) ;; engine) eng=$((eng + 1)) ;; *) other=$((other + 1)) ;; esac
  [ "$to" = door ] || ! grep -qF -f "$W/creds-all" "$d/headers" "$d/body" "$d/url" 2> /dev/null || hits+=" a credential to $u;"
  [ "$to" = engine ] || ! grep -qF -f "$W/ekeys" "$d/headers" "$d/body" "$d/url" 2> /dev/null || hits+=" an engine key to $u;"
done
[ "$door" -gt 0 ] && [ "$eng" -gt 0 ] && [ "$other" -gt 0 ] &&
  ok "requests to search: $door to the front door, $eng to the engine, $other elsewhere" || bad "requests: $door door, $eng engine, $other other"
same "$hits" "" "no credential in a request but to the front door, no engine key in one but to the engine"
grep -lF "$(cat "$DATA/door/probe")" "$STUB_CURL_DIR"/requests/*/headers 2> /dev/null | grep -q . &&
  ok "the search can find them: door/probe is in requests to the front door" || bad "door/probe is in no request's headers"
grep -lF "$K2" "$STUB_CURL_DIR"/requests/*/headers 2> /dev/null | grep -q . && ok "  ...and a device's credential" ||
  bad "  ...ipad2's credential is in no request's headers"
grep -lF "$(sed -n 2p "$DATA/door/engine.keys")" "$STUB_CURL_DIR"/requests/*/headers 2> /dev/null | grep -q . &&
  ok "  ...and Auster's own probe key is in a request to the engine" || bad "  ...the probe key is in no request's headers"

# Everything else that could carry one
same "$(grep -F -f "$W/secrets" "$STUB_LOG" | cut -c1-200)" "" "no secret in any stub's logged arguments"
same "$(grep -lF -f "$W/secrets" "$DATA"/logs/* "$W/check.out" 2> /dev/null)" "" "no secret in logs/ or the check job's output"
same "$(grep -F -f "$W/secrets" "$STUB_NOTIFY_LOG")" "" "no secret in the notifier's arguments"
same "$(grep -F -f "$W/secrets" "$STUB_ALERT_LOG")" "" "no secret in any alert's arguments"
grep -qF "open http://127.0.0.1:$OP/pair#" "$STUB_LOG" && ok "auster open opened the chat page's address" || bad "auster open opened nothing"
same "$(grep -F 'open http' "$STUB_LOG" | grep -cF -f "$W/secrets")" 0 "  ...holding no secret"
same "$(grep -F -f "$W/secrets" "$W/printed" "$W/screen")" "" "no secret in what the install and the commands printed or drew"
same "$(grep -rlF -f "$W/creds-all" "$H" 2> /dev/null)" "$DATA/door/probe" "under the home folder, only door/probe holds a credential"
same "$(grep -rlF -f "$W/ekeys" "$H" 2> /dev/null)" "$DATA/door/engine.keys" "  ...and only door/engine.keys an engine key"
same "$(grep -rlF -f "$W/secrets" "$W/tmp" 2> /dev/null)" "" "no secret in any file under the runs' TMPDIR"
same "$(ls -A "$W/tmp" | grep '^auster-' | tr '\n' ' ')" "" "  ...and no folder of Auster's left in it"
done_
