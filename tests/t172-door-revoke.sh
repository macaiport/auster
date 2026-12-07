# T172: the same refusal, revoke at once, and removing an account, as the front door sees them
# (docs/plans/front-door.md, section 15), the committed front door against the stub engine that listens. A device is
# revoked here as `auster device revoke` leaves it, its record gone from door/devices/; an account is removed as
# `auster account remove` leaves it, its file gone from door/accounts/ (T179 tests the commands).
# - The same refusal: no credential, an unknown one and a revoked one get the same status and words, and the stub
#   engine sees none of them; a document request with none gets Auster's unpaired page, which on the loopback listener
#   points to the Auster app and `auster open`; /health answers with none.
# - Revoke, at once: a revoked device is refused at its next request with no engine restart; its streamed answers end
#   within 3 s, the stub engine seeing the connection closed, and for an answer asked with X-Conversation-Id and for
#   one followed by GET /v1/stream, a DELETE /v1/stream with the device's prefixed id; another device's answer
#   finishes. The stub engine waits 4 s between chunks, so only the watch can end an answer that soon.
# - Remove an account: every device of that account is refused, the household's are not, and a pairing with a code
#   drawn before the removal is refused.
# Mutants: T172a (a revoked credential gets its own words), T172b (/health behind the check), T172c (the network's
# words on the loopback listener), T172d (the device's file looked at only when a request begins), T172e (no cancel on
# revoke), T172f (no DELETE for a kept answer), T172g (the account's file not looked at).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
ms() { /usr/bin/perl -MTime::HiRes=time -e 'printf "%d\n", time * 1000'; }
pair_as() { # ACCOUNT JAR -> the credential
  local c; c=$(door_code "$1" - "$(door_session)")
  [ "$(dc_pair "$c" "$2")" = 200 ] && dc_cred "$2"
}
chat() { # CRED TAG OUT [CONV]: a streamed answer to OUT, stamped; OUT.end gets the time it ended
  local body conv=()
  [ -z "${4:-}" ] || conv=(-H "X-Conversation-Id: $4")
  body=$(printf '{"messages":[{"role":"user","content":"%s"}],"stream":true}' "$2")
  dc /v1/chat/completions -N -H "Authorization: Bearer $1" -H 'Content-Type: application/json' \
    ${conv[@]+"${conv[@]}"} -d "$body" 2> /dev/null | dc_stamp > "$3"
  ms > "$3.end"
}
req_with() { grep -l -- "$1" "$ER"/req/*/body 2> /dev/null | head -1 | xargs dirname 2> /dev/null; }
deletes_of() { # CONV -> how many DELETE /v1/stream the stub engine received for it
  local r n=0
  for r in $(requests_to /v1/stream); do
    [ "$(cat "$r/method")" = DELETE ] && [ "$(cat "$r/query")" = "conv_id=$1" ] && n=$((n + 1))
  done
  echo "$n"
}
A=$(pair_as "$HA" "$DW/ja") B=$(pair_as "$HA" "$DW/jb")
dA=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$A")")
[ -n "$A" ] && [ -n "$B" ] && [ -n "$dA" ] && ok "two devices paired" || { bad "pairing failed"; done_; }

# The same refusal
n=$(requests_to /v1/models | wc -l | tr -d ' ')
same "$(dc /v1/models -o "$DW/r-none" -w '%{http_code} %{content_type}')" "401 application/json" "no credential: refused"
same "$(dc /v1/models -o "$DW/r-unknown" -w '%{http_code} %{content_type}' -H "Authorization: Bearer $($O rand -hex 32)")" \
  "401 application/json" "an unknown credential: refused"
case "$(dc / -H 'Accept: text/html')" in
  *"paired with this Mac"*"auster pair"*) ok "a document request with none gets Auster's unpaired page" ;;
  *) bad "the unpaired page is not served" ;;
esac
local_page=$(dc_local / -H 'Accept: text/html')
case "$local_page" in
  *"Auster app"*"auster open"*) ok "on the loopback listener it points to the Auster app and auster open" ;;
  *) bad "the loopback listener's unpaired page is [$local_page]" ;;
esac
case "$local_page" in *"auster pair"*) bad "the loopback listener's page names auster pair" ;; esac
same "$(dc /health -o /dev/null -w '%{http_code}')" 200 "/health answers with no credential"
same "$(dc_local /health -o /dev/null -w '%{http_code}')" 200 "and on the loopback listener"

# Revoke, at once: A's plain answer, A's kept answer, A's replay of a kept answer, and B's answer
echo 3 > "$ER/chunks"; echo 4000 > "$ER/gap"
chat "$A" "Say A1." "$DW/a1" &
chat "$A" "Say A2." "$DW/a2" keep2 &
chat "$B" "Say B1." "$DW/b1" &
dc /v1/chat/completions -N --max-time 1 -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
  -H 'X-Conversation-Id: keep3' -d '{"messages":[{"role":"user","content":"Say A3."}],"stream":true}' > /dev/null 2>&1
dc "/v1/stream?conv_id=keep3" -N -H "Authorization: Bearer $A" 2> /dev/null | dc_stamp > "$DW/a3" && ms > "$DW/a3.end" &
wait_file "$DW/a3" 30 && wait_file "$DW/a1" 30 && wait_file "$DW/a2" 30 && wait_file "$DW/b1" 30 ||
  bad "the answers did not begin"
epid=$(cat "$ER/pid")
t0=$(ms)
rm "$DOOR/devices/$(hash_of "$A")"
wait
for a in a1 a2 a3; do
  e=$(cat "$DW/$a.end" 2> /dev/null)
  if [ -n "$e" ] && [ $((e - t0)) -le 3000 ]; then ok "$a: the revoked device's answer ends $((e - t0)) ms after the revoke"
  else bad "$a: the revoked device's answer ended ${e:+$((e - t0)) ms after the revoke}"; fi
done
r1=$(req_with "Say A1.")
[ -n "$r1" ] && [ -f "$r1/closed" ] && ok "the stub engine saw the plain answer's connection closed" ||
  bad "the stub engine did not see the plain answer's connection closed"
same "$(deletes_of "$dA.keep2")" 1 "a kept answer of the revoked device gets a DELETE /v1/stream with its prefixed id"
same "$(deletes_of "$dA.keep3")" 1 "so does a kept answer it was replaying"
same "$(grep -c 'word[0-9]' "$DW/b1")" 3 "another device's answer gets every chunk"
grep -q '\[DONE\]' "$DW/b1" && ok "and finishes" || bad "another device's answer did not finish"
n=$(requests_to /v1/models | wc -l | tr -d ' ')
same "$(dc /v1/models -o "$DW/r-revoked" -w '%{http_code}' -H "Authorization: Bearer $A")" 401 \
  "the revoked device is refused at its next request"
same "$(cat "$ER/pid")" "$epid" "with no engine restart"
kill -0 "$epid" 2> /dev/null && ok "the engine is still running" || bad "the engine stopped"
cmp -s "$DW/r-none" "$DW/r-unknown" && cmp -s "$DW/r-none" "$DW/r-revoked" &&
  ok "no credential, an unknown one and a revoked one get the same words" || bad "the refusals differ"
same "$(requests_to /v1/models | wc -l | tr -d ' ')" "$n" "the stub engine sees none of them"
same "$(dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $B")" 200 "the other device still works"
grep -q "revoked device $dA cut off" "$DDATA/logs/door.log" && ok "the log names the revoked device" ||
  bad "the log does not name the revoked device"

# Remove an account
rm -f "$ER/chunks" "$ER/gap"
E=$(door_account Erin)
E1=$(pair_as "$E" "$DW/je1")
late=$(door_code "$E" - "$(door_session)")
same "$(dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $E1")" 200 "the account's device works"
rm "$DOOR/accounts/$E"
same "$(dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $E1")" 401 \
  "once the account is removed, its device is refused"
same "$(dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $B")" 200 "the household's is not"
same "$(dc_pair "$late" "$DW/je2")" 403 "a code drawn before the removal is refused"
same "$(dc_cred "$DW/je2")" "" "and gives no credential"
done_
