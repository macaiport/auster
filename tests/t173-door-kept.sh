# T173: kept answers, each device's own (docs/plans/front-door.md, section 15), the committed front door against the
# stub engine that listens. The engine keeps an answer asked with X-Conversation-Id running after its client leaves,
# and serves it again by that id; the front door prefixes every id with the asking device's, so that no device
# reaches another's.
# - Device A streams with X-Conversation-Id: talk and again with talk::m; the stub engine records <A>.talk and
#   <A>.talk::m. Device B's lookup of talk, and of <A>.talk, answers nothing, and reaches the stub engine prefixed with
#   B's id; B's GET /v1/stream?conv_id=<A>.talk reaches it as <B>.<A>.talk; B's DELETE of <A>.talk leaves A's answer
#   running, and A's own DELETE of talk reaches it as <A>.talk and stops it. A's lookup of talk answers talk and
#   talk::m, with no prefix; an entry the stub engine gives without A's prefix is left out.
# - A request with two X-Conversation-Id headers, or one named in lower case, reaches the stub engine with exactly
#   one, prefixed; a lookup body that does not parse is refused and the stub engine sees nothing.
# Mutants: T173a (the header passed as is), T173b (the lookup's answer passed with the prefix), T173c (conv_id passed
# as is on DELETE), T173d (answers outside the prefix passed), T173e (the lookup's body passed as is), T173f (the
# header added, not set).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
pair_as() { # ACCOUNT JAR -> the credential
  local c; c=$(door_code "$1" - "$(door_session)")
  [ "$(dc_pair "$c" "$2")" = 200 ] && dc_cred "$2"
}
id_of() { sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$1")"; }
hexid() { printf '%s' "$1" | od -An -tx1 | tr -d ' \n'; }
running() { [ -f "$ER/running/$(hexid "$1")" ]; }
lookup() { # CRED BODY -> the answer; the status in $DW/lst
  dc /v1/streams/lookup -w '\n%{http_code}' -H "Authorization: Bearer $1" -H 'Content-Type: application/json' -d "$2" > "$DW/lk"
  tail -n 1 "$DW/lk" > "$DW/lst"; sed '$d' "$DW/lk"
}
last_to() { requests_to "$1" | tail -n 1; }
A=$(pair_as "$HA" "$DW/ja") B=$(pair_as "$HA" "$DW/jb")
dA=$(id_of "$A") dB=$(id_of "$B")
[ -n "$dA" ] && [ -n "$dB" ] && ok "two devices paired" || { bad "pairing failed"; done_; }

# A's two kept answers, left running by their client
echo 100 > "$ER/chunks"; echo 200 > "$ER/gap"
for c in talk talk::m; do
  dc /v1/chat/completions -N --max-time 1 -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
    -H "X-Conversation-Id: $c" -d '{"messages":[{"role":"user","content":"Keep this."}],"stream":true}' > /dev/null 2>&1 &
done
wait
running "$dA.talk" && ok "the stub engine keeps <A>.talk running" || bad "<A>.talk is not running"
running "$dA.talk::m" && ok "and <A>.talk::m" || bad "<A>.talk::m is not running"
heads=$(for r in $(requests_to /v1/chat/completions); do grep -i '^x-conversation-id:' "$r/headers"; done | tr -d '\r' | sort)
same "$heads" "$(printf 'X-Conversation-Id: %s\nX-Conversation-Id: %s' "$dA.talk" "$dA.talk::m")" \
  "the stub engine received each id prefixed with A's"

# B reaches none of it
same "$(lookup "$B" '{"conversation_ids":["talk"]}')" '[]' "B's lookup of talk answers nothing"
same "$(cat "$DW/lst")" 200 "with 200"
same "$(lookup "$B" "{\"conversation_ids\":[\"$dA.talk\"]}")" '[]' "B's lookup of <A>.talk answers nothing"
same "$(cat "$(last_to /v1/streams/lookup)/body")" "{\"conversation_ids\":[\"$dB.$dA.talk\"]}" \
  "and reaches the stub engine prefixed with B's id"
dc "/v1/stream?conv_id=$dA.talk" -o /dev/null -H "Authorization: Bearer $B"
same "$(cat "$(last_to /v1/stream)/query")" "conv_id=$dB.$dA.talk" "B's GET /v1/stream of <A>.talk reaches it as <B>.<A>.talk"
dc "/v1/stream?conv_id=$dA.talk" -o /dev/null -X DELETE -H "Authorization: Bearer $B"
r=$(last_to /v1/stream)
same "$(cat "$r/method") $(cat "$r/query")" "DELETE conv_id=$dB.$dA.talk" "B's DELETE of <A>.talk reaches it as <B>.<A>.talk"
running "$dA.talk" && ok "and A's answer goes on" || bad "B's DELETE stopped A's answer"

# A's own
touch "$ER/extra"
ans=$(lookup "$A" '{"conversation_ids":["talk"]}')
same "$(echo "$ans" | grep -o '"conversation_id":"[^"]*"' | sort | tr '\n' ' ')" \
  '"conversation_id":"talk" "conversation_id":"talk::m" ' "A's lookup of talk answers talk and talk::m, with no prefix"
case "$ans" in *'"conversation_id":"X"'*) bad "an entry without A's prefix was passed" ;; *) ok "the stub engine's entry without A's prefix is left out" ;; esac
rm -f "$ER/extra"
same "$(dc "/v1/stream?conv_id=talk" -o /dev/null -w '%{http_code}' -X DELETE -H "Authorization: Bearer $A")" 204 \
  "A deletes its own answer"
r=$(last_to /v1/stream)
same "$(cat "$r/method") $(cat "$r/query")" "DELETE conv_id=$dA.talk" "and it reaches the stub engine as <A>.talk"
running "$dA.talk" && bad "A's answer is still running" || ok "which stops it"
running "$dA.talk::m" && ok "and leaves talk::m running" || bad "talk::m stopped too"

# One header, prefixed, however it came
for how in two lower; do
  case "$how" in
    two) h=(-H 'X-Conversation-Id: one' -H 'X-Conversation-Id: two') ;;
    lower) h=(--http1.1 -H 'x-conversation-id: one') ;;
  esac
  dc /v1/chat/completions -o /dev/null -H "Authorization: Bearer $A" -H 'Content-Type: application/json' "${h[@]}" \
    -d '{"messages":[{"role":"user","content":"Once."}]}'
  got=$(grep -i '^x-conversation-id:' "$(last_to /v1/chat/completions)/headers" | tr -d '\r')
  same "$got" "X-Conversation-Id: $dA.one" "a request with $how X-Conversation-Id reaches the stub engine with one, prefixed"
done

# A lookup body that does not parse
n=$(requests_to /v1/streams/lookup | wc -l | tr -d ' ')
for body in 'not json' '{"conversation_ids":"talk"}' '{}'; do
  lookup "$A" "$body" > /dev/null
  same "$(cat "$DW/lst")" 400 "a lookup body of [$body] is refused"
done
same "$(requests_to /v1/streams/lookup | wc -l | tr -d ' ')" "$n" "and the stub engine sees none of them"
done_
