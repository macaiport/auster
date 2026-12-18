# T285: the engine's reuse, hidden from other accounts (docs/plans/reuse-window.md, sections 3 and 6), the committed front
# door against the stub engine that listens, its `reuse` file in place, with a paired device, as T263 does. The engine
# keeps each request's prompt and reuses its opening for the next; its answers say how much, and a request can name its
# slot or ask for counts. The front door takes both off.
# - The request: a chat with the seven keys (id_slot, cache_prompt, n_cache_reuse, return_progress, verbose,
#   response_fields, timings_per_token), temperature, stream and messages reaches the stub engine without the seven and
#   with the rest, the date line and the prefixed X-Conversation-Id as before, and no Accept-Encoding.
# - A whole answer reaches the device with none of the ten keys (cache_n, prompt_n, prompt_ms, prompt_per_token_ms,
#   prompt_per_second, cached_tokens, prompt_progress, __verbose, tokens_cached, id_slot) at any depth, no key in
#   timings but the writing speed's, no prompt_tokens_details left empty; the writing speed, the prompt's length and
#   the text (an emoji, <, & and U+2028) as the stub sent them. The stub's own answer carries all ten.
# - A streamed answer: every data: line one JSON object without the ten, the words in order, [DONE] and the pings
#   unchanged, the writing speed on every chunk; a data: {"error":...} line arrives cleaned; a line in two writes arrives
#   as one cleaned line; an event: line ends the answer and nothing after it arrives, the door's log saying why.
# - It still streams: the stub's three chunks 4 s apart, the device has word1 within 3 s (T172's way).
# - A replayed answer, while it runs and after: cleaned as a stream; a live answer and its replay agree byte for byte;
#   `from` at several offsets, one inside a line of the stub's raw bytes and one inside the cleaned stream's second chunk,
#   gives exactly the cleaned stream's bytes from there, the engine asked from 0 with no Accept-Encoding; from -1, 12abc
#   and 19 digits are refused 400 invalid_request, an empty one is 0.
# - Other statuses: the stub's 400 and 404, to a chat and to a replay, arrive byte for byte.
# - The lookup has no total_bytes. au_rate (common/auster) reads the writing speed from the whole answer.
# - A whole answer that is not JSON gets 502 engine_unavailable, logged as an answer refused and not as the engine
#   unreachable, with no no_room while the engine's start says no-room.
# - T172, revocation, run again with the stub's `reuse` file in place: revocation holds on the cleaned path.
# Mutants: T285a (one of the seven kept), T285b (whole answers not cleaned), T285c (only the top level cleaned), T285d
# (timings cleaned by name only), T285e (streams not cleaned), T285f (cleaning per read, not per line), T285g (the line
# passed on), T285h (the stream read whole before it is passed), T285i (/v1/stream left alone), T285j (from passed to the
# engine), T285k (errors cleaned too), T285l (total_bytes kept), T285m (predicted_* removed too), T285n (from counted in
# the engine's raw bytes, not the door's cleaned ones), T285o (a cleaning's failure said as the engine unreachable).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
BOOT=01234567-89ab-cdef-0123-456789abcdef
DOOR_MORE=(--boot "$BOOT")
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/jar")" = 200 ] && A=$(dc_cred "$DW/jar") && [ -n "$A" ] && ok "a device paired" ||
  { bad "pairing failed"; done_; }
dA=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$A")")
touch "$ER/reuse"

cat > "$DW/j.pl" <<'EOF'
# j.pl MODE [PATH] FILE: a whole answer's JSON value, or each data: line's of a stream. keys: every key at any depth, by
# its path; get PATH: the value at PATH of each; top: the first's keys; ok: whether each line is one the door may pass.
use strict; use warnings; use JSON::PP;
binmode STDOUT, ':utf8';
my ($mode, @a) = @ARGV;
my $file = pop @a;
open my $f, '<:raw', $file or die "$file: $!"; local $/; my $t = <$f>; close $f;
my $j = JSON::PP->new->utf8->allow_nonref;
my (@v, $bad);
if ($t =~ /\A(data: |:)/) {
  for my $l (split /\n/, $t) {
    next if $l eq '' || $l eq ':' || $l eq 'data: [DONE]';
    if ($l =~ /^data: (\{.*)$/ && defined(my $x = eval { $j->decode($1) })) { push @v, $x; } else { $bad = 1; }
  }
} else { my $x = eval { $j->decode($t) }; if (defined $x) { push @v, $x } else { $bad = 1 } }
sub walk { my ($x, $p) = @_;
  if (ref $x eq 'HASH') { for (sort keys %$x) { print "$p$_\n"; walk($x->{$_}, "$p$_.") } }
  elsif (ref $x eq 'ARRAY') { walk($_, $p) for @$x } }
sub at { my ($x, @p) = @_; for (@p) { return undef unless ref $x; $x = ref $x eq 'ARRAY' ? $x->[$_] : $x->{$_}; } return $x; }
if ($mode eq 'ok') { print $bad || !@v ? "bad\n" : "ok\n"; }
elsif ($mode eq 'keys') { walk($_, '') for @v; }
elsif ($mode eq 'top') { print join(' ', sort keys %{$v[0]}), "\n" if @v; }
elsif ($mode eq 'get') { for (@v) { my $x = at($_, split /\./, $a[0]); print defined $x ? (ref $x ? JSON::PP->new->canonical->encode($x) : $x) : '', "\n"; } }
EOF
j() { /usr/bin/perl "$DW/j.pl" "$@"; }
TELLS='cache_n|prompt_n|prompt_ms|prompt_per_token_ms|prompt_per_second|cached_tokens|prompt_progress|__verbose|tokens_cached|id_slot'
tells() { j keys "$1" | grep -E "(^|\.)($TELLS)\$" | sed 's/.*\.//' | sort -u | tr '\n' ' '; }
ALL_TELLS="$(printf '%s\n' ${TELLS//|/ } | sort | tr '\n' ' ')"
TEXT=" "$'\xf0\x9f\x98\x80'" <&> "$'\xe2\x80\xa8'" "
ask() { # BODY OUT [CURL ARGS] -> a chat through the front door, the answer to OUT; prints the status
  local b=$1 o=$2; shift 2
  dc /v1/chat/completions -N -o "$o" -w '%{http_code}' -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
    "$@" -d "$b" 2> /dev/null
}
replay() { # QUERY OUT [CURL ARGS] -> GET /v1/stream?QUERY through the front door; prints the status
  local q=$1 o=$2; shift 2
  dc "/v1/stream?$q" -N -o "$o" -w '%{http_code}' -H "Authorization: Bearer $A" "$@" 2> /dev/null
}
engine() { # BODY OUT -> a chat asked of the stub engine itself
  /usr/bin/curl -s --max-time 20 -o "$2" -H "Authorization: Bearer $(head -n 1 "$DOOR/engine.keys")" -d "$1" \
    "http://127.0.0.1:$EPORT/v1/chat/completions"
}
last_to() { requests_to "$1" | tail -n 1; }
running() { [ -f "$ER/running/$(printf '%s' "$1" | od -An -tx1 | tr -d ' \n')" ]; }
STREAM='{"stream":true,"messages":[{"role":"user","content":"Hi."}]}'

# --- the stub's own answers tell: what follows is not vacuous
engine '{"messages":[]}' "$DW/own-whole"; engine "$STREAM" "$DW/own-stream"
same "$(tells "$DW/own-whole")" "$(printf '%s' "$ALL_TELLS" | sed 's/prompt_progress //')" \
  "the stub engine's own whole answer carries all ten keys but prompt_progress, which only a stream has"
same "$(tells "$DW/own-stream")" "$ALL_TELLS" "  ...and its stream"
same "$(j keys "$DW/own-whole" | grep -cx 'timings\.later')" 1 "  ...and a key in timings that no engine has"

# --- the request, and a whole answer
ST=$(ask '{"id_slot":0,"cache_prompt":true,"n_cache_reuse":1,"return_progress":true,"verbose":true,"response_fields":["timings/cache_n"],"timings_per_token":true,"temperature":0.2,"stream":false,"messages":[{"role":"system","content":"Be brief."},{"role":"user","content":"Hi."}]}' \
  "$DW/whole" -H 'X-Conversation-Id: one' -H 'Accept-Encoding: gzip, deflate, br')
same "$ST" 200 "a chat with the seven keys is answered"
r=$(last_to /v1/chat/completions)
same "$(j top "$r/body")" "messages stream temperature" "  ...it reaches the stub engine without the seven, with the rest"
case "$(j get messages.0.content "$r/body")" in "Be brief."$'\n\n'"Today is "*) ok "  ...and the date line" ;; *) bad "  ...no date line: $(cat "$r/body")" ;; esac
same "$(grep -i '^x-conversation-id:' "$r/headers" | tr -d '\r')" "X-Conversation-Id: $dA.one" "  ...the conversation's id prefixed"
same "$(grep -ci '^accept-encoding:' "$r/headers")" 0 "  ...and no Accept-Encoding"
same "$(tells "$DW/whole")" "" "a whole answer reaches the device with none of the ten keys, at any depth"
same "$(j keys "$DW/whole" | grep '^timings\.' | tr '\n' ' ')" \
  "timings.predicted_ms timings.predicted_n timings.predicted_per_second timings.predicted_per_token_ms " \
  "  ...nothing in timings but the writing speed"
same "$(j keys "$DW/whole" | grep -c prompt_tokens_details)" 0 "  ...no prompt_tokens_details left empty"
same "$(j get timings.predicted_per_second "$DW/whole") $(j get usage.prompt_tokens "$DW/whole")" "36.9 9" \
  "  ...the writing speed and the prompt's length as the stub sent them"
same "$(j get choices.0.message.content "$DW/whole")" "stub answer$TEXT" "  ...and the text, an emoji, <, & and U+2028 in it"
same "$( . "$ROOT/common/auster" && au_rate "$DW/whole")" 36.9 "au_rate reads the writing speed from it"

# --- a streamed answer
same "$(ask "$STREAM" "$DW/s1")" 200 "a streamed answer"
same "$(j ok "$DW/s1")" ok "  ...every data: line one JSON object"
same "$(tells "$DW/s1")" "" "  ...with none of the ten keys"
same "$(j get choices.0.delta.content "$DW/s1" | grep -o 'word[0-9]' | tr '\n' ' ')" "word1 word2 word3 word4 word5 " "  ...the words in order"
same "$(j get choices.0.delta.content "$DW/s1" | head -n 1)" "word1$TEXT" "  ...and the text"
same "$(grep -cx ':' "$DW/s1") $(grep -cx 'data: \[DONE\]' "$DW/s1")" "4 1" "  ...the pings and [DONE] unchanged"
same "$(j get timings.predicted_per_second "$DW/s1" | tr '\n' ' ')" "36.9 36.9 36.9 36.9 36.9 36.9 " \
  "  ...the writing speed on every chunk, where the stub put it"
touch "$ER/error"; ask "$STREAM" "$DW/s2" > /dev/null; rm "$ER/error"
same "$(grep '^data: {"error"' "$DW/s2")" 'data: {"error":{"code":500,"message":"stub 500","type":"x_error"}}' \
  "a data: {\"error\":...} line arrives cleaned"
touch "$ER/split"; ask "$STREAM" "$DW/s3" > /dev/null; rm "$ER/split"
same "$(j ok "$DW/s3") $(tells "$DW/s3")" "ok " "a line that came in two writes arrives as one cleaned line"
same "$(j get choices.0.delta.content "$DW/s3" | grep -o 'word[0-9]' | tr '\n' ' ')" "word1 word2 word3 word4 word5 " "  ...with every word"
touch "$ER/event"; ask "$STREAM" "$DW/s4" > /dev/null; rm "$ER/event"
same "$(grep -o 'word[0-9]' "$DW/s4" | tr '\n' ' ')" "word1 " "an event: line ends the answer: the chunk before it arrives"
grep -qE 'event|DONE' "$DW/s4" && bad "  ...and something after it: $(cat "$DW/s4")" || ok "  ...and nothing after it"
grep -q 'a streamed answer was cut off: a line of a streamed answer that the front door does not know' "$DDATA/logs/door.log" &&
  ok "  ...the door's log says why" || bad "  ...the door's log does not say why: $(tail -n 3 "$DDATA/logs/door.log")"

# --- it still streams
echo 3 > "$ER/chunks"; echo 4000 > "$ER/gap"
dc /v1/chat/completions -N --max-time 5 -H "Authorization: Bearer $A" -H 'Content-Type: application/json' -d "$STREAM" \
  2> /dev/null | dc_stamp > "$DW/s5"
t=$(head -n 1 "$DW/s5" | cut -d' ' -f1)
case "$(head -n 1 "$DW/s5")" in
  *word1*) [ "$t" -le 3000 ] && ok "chunks 4 s apart: the device has word1 within 3 s ($t ms)" || bad "word1 came after $t ms" ;;
  *) bad "no word1 within 5 s: [$(cat "$DW/s5")]" ;;
esac

# --- a replayed answer, while it runs and after
echo 6 > "$ER/chunks"; echo 500 > "$ER/gap"
dc /v1/chat/completions -N --max-time 1 -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
  -H 'X-Conversation-Id: talk' -d "$STREAM" > /dev/null 2>&1
running "$dA.talk" && ok "a kept answer runs after its device left" || bad "the kept answer is not running"
same "$(replay conv_id=talk "$DW/r0" -H 'Accept-Encoding: gzip')" 200 "  ...replayed while it runs"
r=$(last_to /v1/stream)
same "$(cat "$r/query")" "conv_id=$dA.talk" "  ...the engine asked with no from"
same "$(grep -ci '^accept-encoding:' "$r/headers")" 0 "  ...and no Accept-Encoding"
same "$(j ok "$DW/r0") $(tells "$DW/r0")" "ok " "  ...cleaned as a stream"
same "$(j get choices.0.delta.content "$DW/r0" | grep -o 'word[0-9]' | tr '\n' ' ')" "word1 word2 word3 word4 word5 word6 " "  ...every word"
same "$(tail -n 2 "$DW/r0" | head -n 1)" "data: [DONE]" "  ...to its [DONE]"
replay conv_id=talk "$DW/r1" > /dev/null
cmp -s "$DW/r0" "$DW/r1" && ok "  ...and again once it has ended, the same bytes" || bad "  ...again, other bytes"
echo 3 > "$ER/chunks"; echo 100 > "$ER/gap"
same "$(ask "$STREAM" "$DW/live" -H 'X-Conversation-Id: talk2')" 200 "a kept answer, read whole as it comes"
replay conv_id=talk2 "$DW/R" > /dev/null
cmp -s "$DW/live" "$DW/R" && ok "  ...and its replay: the same bytes" || bad "  ...its replay differs: $(wc -c < "$DW/live") and $(wc -c < "$DW/R") bytes"
n=$(wc -c < "$DW/R" | tr -d ' ') l1=$(head -n 1 "$DW/R" | wc -c | tr -d ' ')
for k in 1 100 $((l1 + 5)) $((n / 2)) $((n - 1)) "$n" $((n + 7)); do
  replay "conv_id=talk2&from=$k" "$DW/rk" > /dev/null
  tail -c +$((k + 1)) "$DW/R" > "$DW/want"
  cmp -s "$DW/rk" "$DW/want" && ok "  ...from=$k gives the cleaned stream's bytes from $k" ||
    bad "  ...from=$k gives $(wc -c < "$DW/rk" | tr -d ' ') bytes, not the $(wc -c < "$DW/want" | tr -d ' ') from $k"
done
same "$(cat "$(last_to /v1/stream)/query")" "conv_id=$dA.talk2" "  ...the engine always asked with no from"
replay "conv_id=talk2&from=" "$DW/rk" > /dev/null
cmp -s "$DW/rk" "$DW/R" && ok "  ...an empty from is 0" || bad "  ...an empty from is not 0"
n=$(requests_to /v1/stream | wc -l | tr -d ' ')
for f in -1 12abc 1234567890123456789; do
  same "$(replay "conv_id=talk2&from=$f" "$DW/rk") $(j get error.type "$DW/rk")" "400 invalid_request" "  ...from=$f is refused"
done
same "$(requests_to /v1/stream | wc -l | tr -d ' ')" "$n" "  ...and the engine sees none of them"
same "$(tells "$DW/R")" "" "  ...none of the ten keys anywhere in a replay"

# --- other statuses
echo 400 > "$ER/refuse"
same "$(ask "$STREAM" "$DW/e")" 400 "the stub's 400 to a chat"
same "$(cat "$DW/e")" '{"error":{"type":"x_error","message":"stub 400","id_slot":0,"code":400}}' "  ...arrives byte for byte"
echo 404 > "$ER/refuse"
same "$(ask '{"messages":[]}' "$DW/e")" 404 "the stub's 404 to a chat"
same "$(cat "$DW/e")" '{"error":{"type":"x_error","message":"stub 404","id_slot":0,"code":404}}' "  ...arrives byte for byte"
rm "$ER/refuse"
same "$(replay conv_id=none "$DW/e")" 404 "the stub's 404 to a replay"
same "$(cat "$DW/e")" '{"error":{"type":"x_error","message":"stub 404","id_slot":0,"code":404}}' "  ...arrives byte for byte"

# --- the lookup
echo 100 > "$ER/chunks"; echo 200 > "$ER/gap"
dc /v1/chat/completions -N --max-time 1 -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
  -H 'X-Conversation-Id: look' -d "$STREAM" > /dev/null 2>&1
look=$(dc /v1/streams/lookup -H "Authorization: Bearer $A" -H 'Content-Type: application/json' -d '{"conversation_ids":["look"]}')
case "$look" in *'"conversation_id":"look"'*) ok "the lookup names the kept answer" ;; *) bad "the lookup gave [$look]" ;; esac
case "$look" in *total_bytes*) bad "  ...with total_bytes: $look" ;; *) ok "  ...without total_bytes" ;; esac
dc "/v1/stream?conv_id=look" -o /dev/null -X DELETE -H "Authorization: Bearer $A"
rm -f "$ER/chunks" "$ER/gap"

# --- a whole answer that is not JSON
mkdir -p "$DDATA/builds/$RECIPE"
rec "$DDATA/builds/$RECIPE/start" code no-room boot "$BOOT" time "$(date +%s)"
touch "$ER/garble"
same "$(dc /v1/chat/completions -o "$DW/g" -D "$DW/gh" -w '%{http_code}' -H "Authorization: Bearer $A" -d '{"messages":[]}') $(j get error.type "$DW/g")" \
  "502 engine_unavailable" "a whole answer that is not JSON gets 502 engine_unavailable, while the engine's start says no-room"
grep -qi '^auster-reason:' "$DW/gh" && bad "  ...with Auster-Reason" || ok "  ...with no Auster-Reason"
grep -q "an answer of the engine's was refused: an answer that is not one JSON value" "$DDATA/logs/door.log" &&
  ok "  ...logged as an answer refused" || bad "  ...not logged as refused: $(tail -n 3 "$DDATA/logs/door.log")"
grep -q 'engine unreachable' "$DDATA/logs/door.log" && bad "  ...logged as the engine unreachable" || ok "  ...not as the engine unreachable"
rm "$ER/garble" "$DDATA/builds/$RECIPE/start"

# --- T172, revocation, on the cleaned path
DOOR_REUSE=1 /bin/bash "$TESTS/t172-door-revoke.sh" > "$DW/t172.out" 2>&1
rc=$?
same "$rc $(grep -c '^FAIL' "$DW/t172.out")" "0 0" "T172 passes with the stub engine's reuse file in place ($(grep -c '^ok' "$DW/t172.out") checks)"
[ "$rc" = 0 ] || grep '^FAIL' "$DW/t172.out"
done_
