# T263: the day, told to the model (owner, 2026-12-14: "Yes, add it"), the committed front door against the stub engine
# that listens, with a paired device's credential. A model knows neither the day nor how old its knowledge is, and the
# chat page reads its instruction once, at a browser's first visit, so the front door adds both to each chat request.
# - A request that opens with a system message reaches the stub engine with that message's text whole, then the line:
#   today's date as the Mac has it, and that the knowledge stops in 2024. Every other message is as it was sent.
# - A system message given as a list of parts keeps them, and gets the line as one more text part.
# - A request with no system message, or with one further on, reaches it with no line and no message more.
# - registry.tsv offers no model but the two the line's year was set for: another needs its own year looked up.
# Mutants: T263a (the line left out), T263b (a day that stands still), T263c (the line put on whatever comes first),
# T263d (a list of parts left without it).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/j")" = 200 ] && A=$(dc_cred "$DW/j") && [ -n "$A" ] && ok "a device paired" ||
  { bad "pairing failed"; done_; }
got() { # BODY -> the messages the stub engine was sent, keys in order
  printf '%s' "$1" > "$DW/q"
  [ "$(dc /v1/chat/completions -o "$DW/a" -w '%{http_code}' -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
    --data-binary @"$DW/q")" = 200 ] || { echo refused; return; }
  /usr/bin/perl -MJSON::PP -e 'local $/; print JSON::PP->new->canonical->encode(decode_json(<STDIN>)->{messages})' \
    < "$(requests_to /v1/chat/completions | tail -n 1)/body"
}
day() { LC_ALL=C date '+%A, %-d %B %Y'; }
line() { printf '\\n\\nToday is %s. Your knowledge stops in 2024 at the latest. When an answer may have changed since then, say so in a few words. Say nothing about this when the answer does not change with time.' "$1"; }
dated() { # LABEL BODY BEFORE AFTER -> the messages are BEFORE, the line, AFTER; asked again if midnight fell between
  local d g; d=$(day); g=$(got "$2"); [ "$d" = "$(day)" ] || { d=$(day); g=$(got "$2"); }
  same "$g" "$3$(line "$d")$4" "$1"
}

dated "a system message keeps its text and gets the day and the year its knowledge stops" \
  '{"messages":[{"role":"system","content":"Be brief."},{"role":"user","content":"Hi."},{"role":"assistant","content":"Hello."},{"role":"user","content":"What day is it?"}]}' \
  '[{"content":"Be brief.' '","role":"system"},{"content":"Hi.","role":"user"},{"content":"Hello.","role":"assistant"},{"content":"What day is it?","role":"user"}]'
dated "a system message given as parts keeps them, and gets the line as one more" \
  '{"messages":[{"role":"system","content":[{"type":"text","text":"Be brief."}]},{"role":"user","content":"Hi."}]}' \
  '[{"content":[{"text":"Be brief.","type":"text"},{"text":"' '","type":"text"}],"role":"system"},{"content":"Hi.","role":"user"}]'
same "$(got '{"messages":[{"role":"user","content":"Hi."}]}')" '[{"content":"Hi.","role":"user"}]' \
  "a request with no system message gets no line, and no message more"
same "$(got '{"messages":[{"role":"user","content":"Hi."},{"role":"system","content":"Be brief."}]}')" \
  '[{"content":"Hi.","role":"user"},{"content":"Be brief.","role":"system"}]' "one whose system message is not the first gets none"
same "$(got '{"messages":[]}')" '[]' "one with no messages goes on as it is"

same "$(awk -F '\t' '$1 == "model" { print $3 }' "$ROOT/registry.tsv" | sort | tr '\n' ' ')" \
  "mistralai/Magistral-Small-2509-GGUF unsloth/Mistral-Small-4-119B-2603-GGUF " \
  "registry.tsv offers the two models the line's 2024 is true of (another: look up when its knowledge stops, and see dateLine in door/engine.go)"
done_
