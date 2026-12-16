# T266, the check job's half (the commands' and an update's are tests/t266-no-room-commands.sh; docs/plans/give-way.md,
# section 7): with `start` at no-room, of this boot, an engine that is down is `no-room` and not `down`, and neither is a
# question that fails, an engine answering HTTP 500, or a front door with no engine behind it; it is told at the second run
# in a row and once, while the build's speed is 0 too, and an engine that answers again clears it. An engine that goes in
# the middle of the check's question, so that the request with no credential gets no answer at all, is `no-room` too, and no
# notification says that anyone may use the server; a server that answers such a request is `open` whatever `start` says,
# and with another code in `start` no answer is `open`, as before. Another boot's no-room counts for nothing. The record
# reads again at the next run, its count and what was told kept.
# Mutants: tests/mutants/T266a (told at the first run), T266b (told at every run), T266d (no-room not taken by the check's
# start_read), T266e (no-room believed over an answer), T266h (another boot's believed).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
. "$TESTS/room-helpers.sh"
export AU_CHECK_LIMIT=3
CH=http://127.0.0.1:$EP/v1/chat/completions
WORDS="Auster has been waiting for a while. Another program on this Mac is using the memory it needs. Close what you don't need, or restart this Mac, and Auster comes back by itself."
printf '{"choices":[{"message":{"role":"assistant","content":"1"}}],"timings":{"predicted_per_second":36.9}}' > "$W/answer.json"
printf '{"status":"ok"}' > "$W/health.json"
fresh_check() { rm -f "$DATA/_update/engine"; : > "$STUB_NOTIFY_LOG"; }
run() { # LABEL RESULT NOTIFICATIONS -> the check job run once
  check_job
  same "$(probe_field probe 1) $(notes)" "$2 $3" "$1: $2, with $3 notifications so far"
}
routes() { # HEALTH POSTS -> no engine, its port answered from routes: /health, and each POST in turn (T77)
  rm -f "$STUB_CURL_DIR"/.count-*
  route_drop "$CH"; route_drop "http://127.0.0.1:$EP/health"; route_drop "http://127.0.0.1:$EP/v1/models"
  curl_route GET "http://127.0.0.1:$EP/v1/models" "${3:-200}" "$W/health.json"
  curl_route GET "http://127.0.0.1:$EP/health" "$1" "$W/health.json"
  curl_route POST "$CH" "$2" "$W/answer.json"
}
speed_set 20

started_before no-room; fresh_check
run "the engine waits for room" no-room 0
same "$(probe_field failures)" 1 "  ...counted"
run "a second run" no-room 1
same "$(last_note)" "$WORDS" "  ...in its words"
same "$(probe_field failures) $(probe_field told-probe)" "2 no-room" "  ...and the record is read again, with what was told"
run "a third" no-room 1
engine_job; engine_wait
run "the engine is back" ok 1
same "$(probe_field told-probe)" - "  ...and what was told is cleared"
engine_job_end

speed_set 0; started_before no-room; fresh_check
run "with a speed of 0" no-room 0
run "with a speed of 0, again" no-room 1
speed_set 20

started_before no-room 00000000-0000-0000-0000-000000000000; fresh_check
run "another boot's no-room" down 0

started_before no-room; routes 200 'sleep:30,401'; fresh_check
run "the question not answered in time" no-room 0
routes 200 '500,401'; fresh_check
run "an engine that answers every question with an error" no-room 0
routes 200 '200,401' 502; fresh_check
run "the front door with no engine behind it" no-room 0
routes 200 '200,exit:7'; fresh_check
run "the engine goes before the request with no credential" no-room 0
run "  ...and again" no-room 1
same "$(grep -c 'anyone' "$STUB_NOTIFY_LOG")" 0 "  ...no notification says that anyone may use the server"
routes 200 'exit:52,exit:7'; fresh_check
run "the engine goes in the middle of the question" no-room 0
for c in 200 500; do
  routes 200 "200,$c"; fresh_check
  run "a request with no credential answered $c" open 1
done
started_before starting; routes 200 '200,exit:7'; fresh_check
run "no answer, and start says starting" open 1
done_
