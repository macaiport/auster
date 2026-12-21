# T174: only the page's paths, and what reaches the engine (docs/plans/front-door.md, section 15), the committed
# front door against the stub engine that listens, with a paired device's credential throughout.
# - /completion, /tokenize, /slots and /metrics, POST /props, POST /lora-adapters, POST /v1/chat/completions/control
#   and POST /v1/chat/completions/input_tokens are refused, and the stub engine sees none of them.
# - /, /_app/x.js, /manifest.webmanifest, /favicon.svg and /apple-splash-1.png pass. (/sw.js is the front door's own on
#   this listener since docs/plans/history.md, step 6a: T200.)
# - GET /props passes with no model_path in its answer, the stub engine having sent one; /v1/models names the recipe,
#   not the build, for a key; for the chat page, by its cookie, the engine's own name and not the recipe's id.
# - GET and POST /tools get the engine's 403 words, and the stub engine sees neither.
# - The stub engine receives no Cookie and no Origin, no Authorization but its own key, and no Accept-Encoding on
#   /props.
# Mutants: T174a (every path passed), T174b (Cookie passed on), T174c (/props passed as is), T174d (/tools passed to
# the engine), T174e (the API's paths matched by prefix), T174f (the transport asking the engine for gzip itself), T174g
# (the page's model list named by the recipe's id).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/j")" = 200 ] && A=$(dc_cred "$DW/j") && [ -n "$A" ] && ok "a device paired" ||
  { bad "pairing failed"; done_; }
K=$(sed -n 1p "$DOOR/engine.keys")
OWN="https://$DNAME:$HP"

# Refused
for mp in "GET /completion" "POST /completion" "GET /tokenize" "POST /tokenize" "GET /slots" "POST /slots" \
  "GET /metrics" "POST /props" "POST /lora-adapters" "POST /v1/chat/completions/control" \
  "POST /v1/chat/completions/input_tokens" "GET /v1/models/x" "GET /propsx" "GET /v1/streamx"; do
  set -- $mp
  st=$(dc "$2" -o /dev/null -w '%{http_code}' -X "$1" -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
    $([ "$1" = POST ] && echo "-d {}"))
  same "$st" 401 "$1 $2 is refused"
  same "$(requests_to "$2" | wc -l | tr -d ' ')" 0 "and the stub engine sees nothing of it"
done

# The page's own files
for p in / /_app/x.js /manifest.webmanifest /favicon.svg /apple-splash-1.png; do
  body=$(dc "$p" --compressed -w '\n%{http_code}' -b "__Host-auster=$A")
  same "$(echo "$body" | tail -n 1)" 200 "$p passes"
  case "$body" in *"stub page $p"*) ok "with the engine's file" ;; *) bad "$p came back as [$body]" ;; esac
done

# /props, /v1/models, /tools
props=$(dc /props -H "Authorization: Bearer $A" -H 'Accept-Encoding: gzip, br' -H "Origin: $OWN")
case "$props" in *total_slots*) ok "GET /props passes" ;; *) bad "GET /props came back as [$props]" ;; esac
case "$props" in *model_path*) bad "GET /props carries model_path" ;; *) ok "with no model_path, though the stub engine sent one" ;; esac
models=$(dc /v1/models -H "Authorization: Bearer $A")
case "$models" in *"\"$RECIPE\""*) ok "/v1/models names the recipe" ;; *) bad "/v1/models came back as [$models]" ;; esac
case "$models" in *bstubstubstub*) bad "/v1/models names the build" ;; *) ok "and not the build" ;; esac
models=$(dc /v1/models -b "__Host-auster=$A")
case "$models" in *'"id":"bstubstubstub"'*) ok "/v1/models for the chat page, by its cookie: the engine's own name, its --alias" ;; *) bad "/v1/models by the cookie came back as [$models]" ;; esac
case "$models" in *"$RECIPE"*) bad "  ...and the recipe's id, which the page would show people" ;; *) ok "  ...and not the recipe's id, which the page would show people" ;; esac
case "$models" in *model_path*|*'"path"'*) bad "  ...with a path" ;; *) ok "  ...with no path" ;; esac
for m in GET POST; do
  t=$(dc /tools -w '%{http_code}' -X "$m" -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
    $([ "$m" = POST ] && echo "-d {}"))
  same "$(echo $t)" '{"error":{"message":"this feature is disabled","type":"feature_disabled"}} 403' "$m /tools gets the engine's 403 words"
done
same "$(requests_to /tools | wc -l | tr -d ' ')" 0 "and the stub engine sees neither"

# What reaches the engine
all=$(cat "$ER"/req/*/headers | tr -d '\r')
n=$(ls "$ER/req" | wc -l | tr -d ' ')
[ "$n" -ge 8 ] && ok "the stub engine received $n requests" || bad "the stub engine received only $n requests"
same "$(echo "$all" | grep -ci '^cookie:')" 0 "none carries Cookie"
same "$(echo "$all" | grep -ci '^origin:')" 0 "none carries Origin"
same "$(echo "$all" | grep -i '^authorization:' | sort -u)" "Authorization: Bearer $K" "every Authorization is the engine's key"
same "$(echo "$all" | grep -ci '^authorization:')" "$n" "and every request carries it"
pr=$(requests_to /props | tail -n 1)
same "$(grep -ci '^accept-encoding:' "$pr/headers")" 0 "/props reaches the stub engine with no Accept-Encoding"
done_
