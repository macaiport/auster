# T84: no key leaves the Mac (B7). After an install, a check (the check job's probe, and a notification), a
# `key add`, a `key revoke` and two updates (U4: `auster update` over SSH, its question answered no; and a second
# paste that checks a server whose speed is 0 and shows the key of an install that never finished), every key any
# engine was given (the devices', Auster's own, the install's test key: each start's keys, as the stub engine
# recorded them) is searched for in every stub's logged arguments (STUB_LOG), in the headers and bodies of every
# request the stub curl sent anywhere but to the engine's own addresses, in logs/, in the check job's output, in
# the notifier's arguments, in what each command printed, in every file under the home folder but keys/, and (since the
# conventions' audit, 2026-11-28) in every file under the runs' own TMPDIR, which holds no folder of Auster's after them,
# and found nowhere. Since the app (2026-11-28, docs/plans/app.md, section 6): the run also has a `key copy`, `auster
# open` and `auster open --app`, the alerts' arguments and the address opened are searched too, and as a positive
# control STUB_CLIP, the stub's clipboard outside the home folder, holds a key; the clipboard itself is not a log or a
# file, so that no key leaves the Mac from it rests on the host-only option, which docs/plans/app.md section 8 measures.
# The app in ~/Applications is under the home folder, so searched. Mutant: tests/mutants/T84a.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
cmd_install
mkdir -p "$W/tmp" && export TMPDIR="$W/tmp/"   # the runs' own: what they leave in it is searched below
cp "$W/out" "$W/printed"
engine_up
AU_CHECK_LIMIT=5 check_job
same "$(probe_field probe)" ok "the check job's probe: ok"
engine_live 8484 open 1
AU_CHECK_LIMIT=5 check_job
same "$(probe_field probe)" open "the check job's probe of an open engine: open"
same "$(notes)" 1 "and a notification"
engine_live 8484 open 0
auster key add ipad2
same "$RC" 0 "key add: passed"
cat "$W/out" >> "$W/printed"
auster key revoke ipad
same "$RC" 0 "key revoke: passed"
cat "$W/out" >> "$W/printed"
ANSWERS=$'\n' auster key copy ipad2
same "$RC" 0 "key copy: the key on this Mac's clipboard (the stub's STUB_CLIP), then cleared"
cat "$W/out" >> "$W/printed"
auster open
same "$RC" 0 "auster open: the chat page opened on this Mac"
cat "$W/out" >> "$W/printed"
auster open --app
same "$RC" 0 "auster open --app: the same, for the app"
cat "$W/out" >> "$W/printed"
curl_route GET "$INSTALL_SH" 200 "$ROOT/install.sh"
waiting_b1
ANSWERS=$'no\n' SSH_CONNECTION='10.0.0.9 50111 10.0.0.5 22' auster update
same "$RC" 1 "auster update over SSH, its question answered no: exit 1"
cat "$W/out" >> "$W/printed"
cp "$W/pristine/store/$SA" "$DATA/store/$SA"; cp "$W/pristine/builds/$IR/serving" "$DATA/builds/$IR/serving"
speed_set 0; rm -f "$DATA/_update/scripts"
repaste $'\n'
same "$RC" 0 "a second paste, serving's speed 0 and no stamp: its check passes"
grep -q 'is shown now' "$W/out" && ok "  ...and it shows the device's key" || bad "  ...no key shown: $(tail -n 5 "$W/out")"
cat "$W/out" >> "$W/printed"

cat "$STUB_ENGINE_DIR"/starts/*/keys "$DATA"/keys/k* "$DATA/keys/probe" 2>/dev/null | grep -E '^[0-9a-f]{32}$' | sort -u > "$W/keys"
same "$(wc -l < "$W/keys" | tr -d ' ')" 4 "four keys were made: the test's, ipad's, ipad2's and Auster's own"
grep -qF -f "$W/keys" "$STUB_ENGINE_DIR"/starts/*/keys && ok "the search can find them (the engines' own records hold them)" || bad "the keys are not in the engines' records"
grep -qF -f "$W/keys" "$STUB_CLIP" && ok "  ...and the clipboard key copy wrote holds one (STUB_CLIP, outside the home folder)" || bad "  ...STUB_CLIP holds no key"

sent=0 hits=
for d in "$STUB_CURL_DIR"/requests/*; do
  case "$(cat "$d/url")" in http://10.0.0.5:8484/*|http://127.0.0.1:8484/*|http://127.0.0.1:184[0-9][0-9]/*) continue ;; esac
  sent=$((sent + 1))
  grep -qF -f "$W/keys" "$d/headers" "$d/body" "$d/url" 2>/dev/null && hits+=" $(cat "$d/url")"
done
[ "$sent" -gt 0 ] && ok "requests went to $sent other addresses" || bad "no request to search"
same "$hits" "" "no key in a request to anywhere but the engine"
same "$(grep -F -f "$W/keys" "$STUB_LOG" | cut -c1-200)" "" "no key in any stub's logged arguments or input"
same "$(grep -lF -f "$W/keys" "$DATA"/logs/* "$W/check.out" 2>/dev/null)" "" "no key in logs/ or the check job's output"
same "$(grep -F -f "$W/keys" "$STUB_NOTIFY_LOG")" "" "no key in the notifier's arguments"
same "$(grep -F -f "$W/keys" "$STUB_ALERT_LOG")" "" "no key in any alert's arguments"
same "$(grep -F 'open http' "$STUB_LOG" | grep -cF -f "$W/keys")" 0 "no key in the address auster open opened"
same "$(grep -F -f "$W/keys" "$W/printed")" "" "no key in what the install and the commands printed"
same "$(grep -rlF -f "$W/keys" --exclude-dir=keys "$H" 2>/dev/null)" "" "no key in any file under the home folder but keys/"
same "$(grep -rlF -f "$W/keys" "$W/tmp" 2>/dev/null)" "" "no key in any file under the runs' TMPDIR"
same "$(ls -A "$W/tmp" | grep '^auster-' | tr '\n' ' ')" "" "  ...and no folder of Auster's left in it"
done_
