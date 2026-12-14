# T254: the door's guard (docs/plans/photos.md, sections 7 and 11), the committed front door against the stub engine
# that listens, with a paired device's credential. The engine fetches an image's http(s) address itself, and takes
# video and audio; the front door passes only text and pictures carried in the request, and sends the engine a body
# it made.
# - A chat request whose part is an image_url with an https://, an http:// or a file:// address, an input_video, an
#   input_audio, a video_url, a part with no type, or a part that is not an object is refused 400 invalid_request
#   with the door's words, and the stub engine sees nothing.
# - A data:image/jpeg part arrives with its string byte for byte, beside a text part and a message whose content is a
#   string.
# - A body that gives messages twice: with the first clean and the second holding an https address it is refused
#   (Go's reader keeps the last); with the first holding the address and the second clean it reaches the stub engine
#   with one messages, the clean one, and no address.
# - A message with no content, or a null one, passes; a content that is a number, an object or true is refused 400.
# - A body with bytes after its JSON object, a body that is two objects, one that is a list, and one that is not JSON
#   are each refused 400, and the stub engine sees none of them.
# Mutants: T254a (the check left out), T254b (http allowed), T254c (the body passed as it came), T254d (bytes after
# the object let through), T254e (a content of any type passed).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
PARTS="Only text and pictures sent inside the request are taken."
NOTOBJ="The body is not one JSON object."
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/j")" = 200 ] && A=$(dc_cred "$DW/j") && [ -n "$A" ] && ok "a device paired" ||
  { bad "pairing failed"; done_; }
chat() { # BODY -> the status; the answer in $DW/a
  printf '%s' "$1" > "$DW/q"
  dc /v1/chat/completions -o "$DW/a" -w '%{http_code}' -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
    --data-binary @"$DW/q"
}
seen() { requests_to /v1/chat/completions | wc -l | tr -d ' '; }
last() { requests_to /v1/chat/completions | tail -n 1; }
refused() { # LABEL BODY WORDS
  local n; n=$(seen)
  same "$(chat "$2")" 400 "$1 is refused"
  same "$(/usr/bin/perl -MJSON::PP -e 'local $/; my $e = eval { decode_json(<STDIN>)->{error} } || {}; print "$e->{type}: $e->{message}"' < "$DW/a")" \
    "invalid_request: $3" "  ...invalid_request, with the door's words"
  same "$(seen)" "$n" "  ...and the stub engine sees nothing"
}
passes() { # LABEL BODY
  local n; n=$(seen)
  same "$(chat "$2")" 200 "$1 passes"
  same "$(seen)" $((n + 1)) "  ...to the stub engine"
}
img() { printf '{"messages":[{"role":"user","content":[{"type":"text","text":"What is it?"},{"type":"image_url","image_url":{"url":"%s"}}]}]}' "$1"; }
part() { printf '{"messages":[{"role":"user","content":[{"type":"text","text":"What is it?"},%s]}]}' "$1"; }

# Parts that are not text or a picture carried in the request
refused "an image_url with an https:// address" "$(img https://example.com/a.jpg)" "$PARTS"
refused "an image_url with an http:// address" "$(img http://example.com/a.jpg)" "$PARTS"
refused "an image_url with a file:// address" "$(img file:///etc/hosts)" "$PARTS"
refused "an input_video" "$(part '{"type":"input_video","input_video":{"data":"AAAA","format":"mp4"}}')" "$PARTS"
refused "an input_audio" "$(part '{"type":"input_audio","input_audio":{"data":"AAAA","format":"wav"}}')" "$PARTS"
refused "a video_url" "$(part '{"type":"video_url","video_url":{"url":"data:video/mp4;base64,AAAA"}}')" "$PARTS"
refused "a part with no type" "$(part '{"image_url":{"url":"https://example.com/a.jpg"}}')" "$PARTS"
refused "a part that is a string" "$(part '"https://example.com/a.jpg"')" "$PARTS"
refused "an image_url whose url is an object" "$(part '{"type":"image_url","image_url":{"url":{"href":"https://example.com/a.jpg"}}}')" "$PARTS"

# A picture carried in the request
PIC='data:image/jpeg;base64,/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHR8eHR0aHBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/wAALCAABAAEBAREA/8QAFAABAAAAAAAAAAAAAAAAAAAACf/EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEAAD8AKp//2Q=='
passes "a data:image/jpeg part, beside text and a string content" \
  '{"messages":[{"role":"system","content":"Be brief."},{"role":"user","content":[{"type":"text","text":"What is it?"},{"type":"image_url","image_url":{"url":"'"$PIC"'"}}]}],"stream":false}'
grep -qF "\"$PIC\"" "$(last)/body" && ok "  ...its string byte for byte" || bad "  ...its string changed: $(cat "$(last)/body")"

# A key given twice
refused "messages twice, the second holding an https address" \
  '{"messages":[{"role":"user","content":"Hello."}],"messages":[{"role":"user","content":[{"type":"image_url","image_url":{"url":"https://example.com/a.jpg"}}]}]}' "$PARTS"
passes "messages twice, the first holding an https address" \
  '{"messages":[{"role":"user","content":[{"type":"image_url","image_url":{"url":"https://example.com/a.jpg"}}]}],"messages":[{"role":"user","content":"Hello."}]}'
same "$(grep -o '"messages"' "$(last)/body" | wc -l | tr -d ' ')" 1 "  ...with one messages"
same "$(/usr/bin/perl -MJSON::PP -e 'local $/; print JSON::PP->new->canonical->encode(decode_json(<STDIN>)->{messages})' < "$(last)/body")" \
  '[{"content":"Hello.","role":"user"}]' "  ...the clean one"
grep -q 'example.com' "$(last)/body" && bad "  ...and the address reached the engine" || ok "  ...and no address"

# content: absent, null, and other types
passes "a message with no content" '{"messages":[{"role":"user","content":"Hi."},{"role":"assistant","tool_calls":[]}]}'
passes "a message whose content is null" '{"messages":[{"role":"user","content":"Hi."},{"role":"assistant","content":null}]}'
refused "a content that is a number" '{"messages":[{"role":"user","content":7}]}' "$PARTS"
refused "a content that is an object" '{"messages":[{"role":"user","content":{"type":"image_url","image_url":{"url":"https://example.com/a.jpg"}}}]}' "$PARTS"
refused "a content that is true" '{"messages":[{"role":"user","content":true}]}' "$PARTS"

# Bodies that are not one JSON object
refused "a body with bytes after its JSON object" '{"messages":[{"role":"user","content":"Hi."}]}x' "$NOTOBJ"
refused "a body that is two JSON objects" '{"messages":[{"role":"user","content":"Hi."}]} {"messages":[]}' "$NOTOBJ"
refused "a body with a brace after its JSON object" '{"messages":[{"role":"user","content":"Hi."}]}}' "$NOTOBJ"
refused "a body that is a JSON list" '[{"role":"user","content":"Hi."}]' "$NOTOBJ"
refused "a body that is not JSON" 'messages: hello' "$NOTOBJ"
passes "a body with white space after its JSON object" "$(printf '{"messages":[{"role":"user","content":"Hi."}]}\n \t\n')"
done_
