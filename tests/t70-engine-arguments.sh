# T70: the engine's arguments equal a list written here, for order 2 at two people and 32,768 (B4 step 8):
# `-c 65536 -np 2`, `--host 127.0.0.1` and `--port` the engine's port from door/ports, with `--api-key-file
# ../door/engine.keys`, off the network behind the front door (docs/plans/front-door.md, sections 10 and 15: The
# engine off the network), the fixed options (`--fit off -ngl all` among them, and the two of the store, T268), `--cors-origins` its own loopback
# origin alone, `http://127.0.0.1:<the engine's port>` (the front door strips Origin, section 9a),
# `--temp 0.7 --top-p 0.95`, `--alias` the assistant's name and not the build's id, relative paths, and none of the options it must never pass, `--mmproj` among
# them for this build, which has no vision part (docs/plans/photos.md, section 6; T248 holds a build with one). A
# descriptor trying to add options through any field gives the same list or no start at all (engine-hash); a field 15
# alone is a vision part cut short, and no start. A field 22, after seven `-` for no part, is one the Mac keeps and does
# not read: the start says starting, with the same list, and serving's build line still holds it. The engine's
# environment holds only PATH. The home's path holds a space, an apostrophe and &. The UI config holds the system
# prompt, showMessageStats false (no token count, time or speed under an answer), customJson emptying the chat page's tools (docs/phase-2.md, section 16), and maxImageMPixels, the number 1
# (docs/plans/photos.md, section 7): four keys. Mutants: tests/mutants/T70a to T70c, T70d (an origin of the network
# kept), T70e (the chat page's tools left on), T70f (`--host` as v0.1's, with the home address),
# T70g (the build's id as the name), T70h (the token count, time and speed left on) and T70i (the engine's copies of open conversations left on).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
t2=$(shasum -a 256 < "$FX/assets/order-2.jinja" | cut -c1-64)
expected=$(printf '%s\n' -m "$SB" --alias "Assistant" -c 65536 -np 2 --host 127.0.0.1 --port "$EP" \
  --api-key-file ../door/engine.keys --offline --no-slots --no-webui-mcp-proxy \
  --cors-origins "http://127.0.0.1:$EP" --jinja --chat-template-file "$t2" \
  --ui-config-file "../builds/$IR/ui-config.json" --temp 0.7 --top-p 0.95 --fit off -ngl all --no-cache-idle-slots --cache-ram 8192)

serving_put "$IB2" "$IMB" 2 32768
engine_job; engine_wait
same "$EJ_CODE" starting "order 2 at two people: start says starting"
if [ -n "$EJ_START" ]; then
  ok "the engine started"
  same "$(cat "$EJ_START/args")" "$expected" "the engine's arguments are the list, in order"
  for o in --tools --mcp-config --mcp-server --media-path --mmproj --connect --props --slot-save-path; do
    if grep -qx -- "$o" "$EJ_START/args"; then bad "it passes $o"; else ok "it never passes $o"; fi
  done
  same "$(cat "$EJ_START/env")" "PATH=/usr/bin:/bin:/usr/sbin:/sbin" "the engine's environment holds only PATH"
  same "$(cat "$EJ_START/cwd")" "$(cd "$DATA/store" && pwd -P)" "its working folder is store/"
  same "$(cat "$EJ_START/program")" "$ED/root/llama-stub/llama-server" "its program is the installed engine's, by its whole path"
  same "$(cat "$DATA/builds/$IR/ui-config.json")" \
    '{"systemMessage":"You are the household assistant for a family. Answer briefly and plainly.\n","showMessageStats":false,"customJson":"{\"tools\":[]}","maxImageMPixels":1}' \
    "the UI config holds the system prompt, showMessageStats false, customJson that empties the chat page's tools, and maxImageMPixels 1"
else
  bad "the engine did not start: $(tail -n 5 "$W/engine-job.out")"
fi

# A descriptor whose field carries an option. LABEL LINE FIELD VALUE: that field of that line of serving
inject() {
  local n
  job_reset
  serving_put "$IB2" "$IMB" 2 32768
  awk -F'\t' -v OFS='\t' -v l="$2" -v f="$3" -v v="$4" 'NR == l { $f = v } { print }' "$DATA/builds/$IR/serving" > "$W/s" &&
    cat "$W/s" > "$DATA/builds/$IR/serving"
  engine_job; engine_wait
  if [ "$EJ_CODE" = starting ] && [ -n "$EJ_START" ]; then
    same "$(cat "$EJ_START/args")" "$expected" "$1: the engine started with the same list"
  else
    same "$EJ_CODE" engine-hash "$1: not started, and start says engine-hash"
    same "$(starts)" "$NSTARTS" "$1: no engine started"
  fi
  engine_job_end
}
inject "the build id" 2 2 "$IB2 --tools x"
inject "the temperature" 2 12 "0.7 --tools x"
inject "the top-p" 2 13 "0.95 --mcp-config /tmp/x"
inject "the template" 2 5 "$t2 --props"
inject "the model's sha256" 4 7 "$SB --connect http://x"
inject "the people" 5 2 "2 --tools"
inject "the context" 5 3 "-np"
inject "the port" 5 4 "8484 --slot-save-path /tmp"
inject "a field 15, a vision part cut short" 2 15 "--tools x"

# A field 22 after seven `-` for no vision part: kept and not read (A3; docs/plans/photos.md, section 4)
job_reset
serving_put "$IB2" "$IMB" 2 32768
awk -F'\t' -v OFS='\t' 'NR == 2 { $0 = $0 OFS "-" OFS "-" OFS "-" OFS "-" OFS "-" OFS "-" OFS "-" OFS "--tools x" } { print }' \
  "$DATA/builds/$IR/serving" > "$W/s" && cat "$W/s" > "$DATA/builds/$IR/serving"
engine_job; engine_wait
same "$EJ_CODE" starting "a field 22 after seven -, which the Mac keeps and does not read: start says starting"
if [ -n "$EJ_START" ]; then same "$(cat "$EJ_START/args")" "$expected" "  ...the engine started with the same list"
else bad "  ...the engine did not start: $(tail -n 5 "$W/engine-job.out")"; fi
same "$(sed -n 2p "$DATA/builds/$IR/serving" | cut -f22)" "--tools x" "  ...and serving's build line still holds that field 22"
engine_job_end
done_
