# T252: /props and the page through the door (docs/plans/photos.md, sections 7 and 11), the committed front door against
# the stub engine that listens, its /props set by the test (DIR/props).
# - A /props with modalities {vision: true, video: true, audio: false} and model_path at the top and inside another
#   object reaches the device with video false, vision and audio as they were, no model_path, and the rest as sent;
#   the same when the device sent Accept-Encoding: gzip. No absolute path is anywhere in it.
# - One with no modalities comes through as today: no model_path, nothing added. One that is not JSON is answered as
#   today, 502 engine_unavailable.
# - The chat page's files (/, a file under /_app/, /sw.js, the manifest, an icon), asked with GET and HEAD, carry the
#   page's Content-Security-Policy, scripts from 'self', no eval of either kind, no host named, and the page's requests
#   to the Mac alone (connect-src 'self', docs/plans/history.md, step 6), and nothing an answer names fetched from
#   another address (docs/plans/photos.md, section 7); /props, /v1/models, a chat answer and
#   /auster/v1/whoami carry none.
# Mutants: T252a (the rewrite of video left out), T252b (vision set false too), T252c (the policy left out), T252d (the
# policy naming another host), T252e (the policy allowing eval again), T252f (the page's requests let out of the Mac),
# T252g (a picture from any address again), T252h (what the policy does not name let through again).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
POLICY="default-src 'self'; script-src 'self' 'unsafe-inline'; worker-src 'self' blob:; connect-src 'self'; "\
"style-src 'self' 'unsafe-inline'; font-src 'self' data:; img-src 'self' data: blob:; media-src 'self' data: blob:; "\
"object-src 'none'; base-uri 'none'; form-action 'self'; frame-ancestors 'none'"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/j")" = 200 ] && A=$(dc_cred "$DW/j") && [ -n "$A" ] && ok "a device paired" ||
  { bad "pairing failed"; done_; }
canon() { /usr/bin/perl -MJSON::PP -e 'local $/; my $v = eval { decode_json(<STDIN>) }; print defined $v ? JSON::PP->new->canonical->encode($v) : "not json"'; }
props() { dc /props -o "$DW/p" -w '%{http_code}' -H "Authorization: Bearer $A" "$@"; }

# /props with modalities
printf '%s' '{"model_path":"/Users/someone/Library/Application Support/Auster/store/m.gguf","model_alias":"bstubstubstub",'\
'"modalities":{"vision":true,"video":true,"audio":false},"total_slots":4,'\
'"default_generation_settings":{"n_ctx":8192,"model_path":"/Users/someone/x.gguf","params":{"temperature":0.15}}}' > "$ER/props"
WANT='{"default_generation_settings":{"n_ctx":8192,"params":{"temperature":0.15}},"modalities":{"audio":false,"video":false,"vision":true},"model_alias":"bstubstubstub","total_slots":4}'
for how in plain gzip; do
  if [ "$how" = gzip ]; then st=$(props -H 'Accept-Encoding: gzip'); else st=$(props); fi
  same "$st" 200 "/props ($how) passes"
  same "$(canon < "$DW/p")" "$WANT" "  ...video false, vision and audio as the engine said, no model_path, the rest as sent"
  grep -q '"/' "$DW/p" && bad "  ...an absolute path is in it: $(cat "$DW/p")" || ok "  ...no absolute path anywhere in it"
done
pr=$(requests_to /props | tail -n 1)
same "$(grep -ci '^accept-encoding:' "$pr/headers")" 0 "the stub engine was asked with no Accept-Encoding"

# /props without modalities, and not JSON
printf '%s' '{"model_path":"/Users/someone/m.gguf","total_slots":1,"default_generation_settings":{"n_ctx":4096}}' > "$ER/props"
same "$(props)" 200 "/props with no modalities passes"
same "$(canon < "$DW/p")" '{"default_generation_settings":{"n_ctx":4096},"total_slots":1}' "  ...as today: no model_path, nothing added"
printf 'not json' > "$ER/props"
same "$(props)" 502 "/props that is not JSON is answered as today"
case "$(cat "$DW/p")" in *'"engine_unavailable"'*) ok "  ...engine_unavailable" ;; *) bad "  ...with [$(cat "$DW/p")]" ;; esac
rm -f "$ER/props"

# The page's policy
csp() { tr -d '\r' < "$1" | sed -n 's/^[Cc]ontent-[Ss]ecurity-[Pp]olicy: //p'; }
for p in / /_app/immutable/x.js /sw.js /manifest.webmanifest /favicon.svg; do
  st=$(dc "$p" -o /dev/null -D "$DW/h" -w '%{http_code}' -H 'Accept-Encoding: gzip' -b "__Host-auster=$A")
  same "$st" 200 "GET $p passes"
  same "$(csp "$DW/h")" "$POLICY" "  ...with the page's Content-Security-Policy"
done
st=$(dc / -I -o /dev/null -D "$DW/h" -w '%{http_code}' -H 'Accept-Encoding: gzip' -b "__Host-auster=$A")
same "$st" 200 "HEAD / passes"
same "$(csp "$DW/h")" "$POLICY" "  ...with the policy"
GOT=$(csp "$DW/h") bad_src=
for s in $(printf '%s' "$GOT" | tr ';' '\n' | sed 's/^ *[a-z-]* //'); do
  case "$s" in "'self'" | "'unsafe-inline'" | "'none'" | blob: | data:) ;; *) bad_src="$bad_src $s" ;; esac
done
same "${bad_src:-none}" none "the policy names no host and allows no eval: its sources are 'self', 'unsafe-inline', blob:, data: and none alone"
same "$(printf '%s' "$GOT" | tr ';' '\n' | sed 's/^ //' | grep '^\(default\|script\|worker\|connect\)-src' | grep -c 'data:')" 0 \
  "  ...with data: for a font, a picture and a sound, never for a script, a worker or a request"
printf '%s' "$GOT" | grep -q "script-src 'self'" && ok "  ...scripts from 'self'" || bad "  ...scripts not from 'self'"
for p in /props /v1/models /auster/v1/whoami; do
  dc "$p" -o /dev/null -D "$DW/h" -H "Authorization: Bearer $A"
  same "$(csp "$DW/h")" "" "$p carries no policy"
done
dc /v1/chat/completions -o /dev/null -D "$DW/h" -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
  -d '{"messages":[{"role":"user","content":"Say hello."}]}'
same "$(tr -d '\r' < "$DW/h" | sed -n 's/^HTTP\/[0-9.]* \([0-9]*\).*/\1/p')" 200 "a chat answer passes"
same "$(csp "$DW/h")" "" "  ...and carries no policy"
done_
