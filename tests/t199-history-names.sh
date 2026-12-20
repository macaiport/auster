# T199: names, sizes and identity (docs/plans/history.md, sections 5 and 8), the committed front door against the stub
# engine, the documents the shared fixture's (tests/fixtures/history/).
# - An id with a slash, dots, a percent escape or 65 characters is refused, and nothing written; a file's name is the
#   id's sha256.
# - Each gets its own refusal: no Content-Type and a body that is not JSON (415 not_json); a conversation row with
#   another id, a message with another convId, a group with another id, and a document missing `conv` or `messages`
#   (422 not_this_id); a group over 64 KiB, by its length and sent in chunks (413 too_large); `since`, a base or a
#   database's version that is not digits, and a page that is not a sha256 (400 invalid_request); a base of 3 for a
#   document that is not there (404 unknown).
# - A document taken has, in its second line, the page and the version its headers gave.
# - A waiting device's PUT is refused before its body is read: the test sends the headers and holds the body back.
# Mutants: T199a (the id as the file's name), T199b (no limit), T199c (identity not checked), T199d (the body read
# before the state), T199f (the page's header not checked).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
door_fixture && history_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
SAM=$(person Sam)
pair_to "$SAM" "$DW/j1"; C1=$CRED; confirm "$DEV" "$SAM"
H=$DDATA/history/$SAM
A=1a1a1a1a-aaaa-4aaa-8aaa-aaaaaaaaaaaa B=2b2b2b2b-bbbb-4bbb-8bbb-bbbbbbbbbbbb Z=9z9z9z9z-zzzz-4zzz-8zzz-zzzzzzzzzzzz
putx() { # CRED PATH BASE PAGE DB FILE [CURL ARGS] -> a PUT with the headers given, and a Content-Type
  local c=$1 p=$2 b=$3 pg=$4 db=$5 f=$6; shift 6
  hreq "$c" PUT "$p" -H 'Content-Type: application/json' -H "Auster-History-Base: $b" -H "Auster-History-Page: $pg" \
    -H "Auster-History-Db: $db" --data-binary "@$f" "$@"
}
files() { find "$H" -type f | sort; }

# Names
hdoc "$A" > "$DW/a"
same "$(hput "$C1" c "$A" 0 "$DW/a")" 200 "the fixture's conversation taken"
[ -f "$H/c/$(hash_of "$A")" ] && ok "  ...its file named by its id's sha256" || bad "  ...c/ holds: $(ls "$H/c")"
same "$(sed -n 2p "$H/c/$(hash_of "$A")" | tr '\t' '\n' | sed -n '9,12p' | tr '\n' ' ')" "page $HP_PAGE dbversion 20 " \
  "  ...its second line holds the page and the version its headers gave"
same "$(sed 1,2d "$H/c/$(hash_of "$A")")" "$(cat "$DW/a")" "  ...then the document, byte for byte"
before=$(files)
same "$(hreq "$C1" GET 'c/a/b')" 400 "an id with a slash: refused"
same "$(ans error.type)" invalid_request "  ...invalid_request"
same "$(putx "$C1" 'c/a.b' 0 "$HP_PAGE" 20 "$DW/a")" 400 "a PUT for an id with a dot: refused"
same "$(hreq "$C1" GET 'c/..' --path-as-is)" 400 "an id of two dots: refused"
same "$(putx "$C1" 'c/..' 0 "$HP_PAGE" 20 "$DW/a" --path-as-is)" 400 "  ...and a PUT for it"
same "$(hreq "$C1" GET 'c/a%2Fb')" 401 "an id with a percent escape: refused"
same "$(putx "$C1" 'c/a%41' 0 "$HP_PAGE" 20 "$DW/a")" 401 "  ...a PUT for one too"
same "$(hreq "$C1" GET "c/$(printf '%065d' 0)")" 400 "an id of 65 characters: refused"
same "$(hreq "$C1" GET "c/$(printf '%064d' 0)")" 404 "  ...where one of 64 is taken, and unknown"
same "$(files)" "$before" "  ...and nothing was written"

# Refusals, each its own
same "$(hreq "$C1" PUT "c/$B" -H 'Auster-History-Base: 0' -H "Auster-History-Page: $HP_PAGE" -H 'Auster-History-Db: 20' \
  --data-binary "@$DW/a")" 415 "no Content-Type: 415"
same "$(ans error.type)" not_json "  ...not_json"
printf 'not json' > "$DW/nj"
same "$(hput "$C1" c "$B" 0 "$DW/nj")" 415 "a body that is not JSON: 415"
same "$(ans error.type)" not_json "  ...not_json"
hdoc "$Z" > "$DW/z"
same "$(hput "$C1" c "$B" 0 "$DW/z")" 422 "the fixture's conversation under another id: 422"
same "$(ans error.type)" not_this_id "  ...not_this_id"
hdoc "$B" | /usr/bin/perl -pe "s/\"convId\":\"$B\"/\"convId\":\"$Z\"/" > "$DW/m"
[ "$(grep -o "\"convId\":\"$Z\"" "$DW/m" | wc -l | tr -d ' ')" = 1 ] || bad "the fixture has no message to change"
same "$(hput "$C1" c "$B" 0 "$DW/m")" 422 "one message with another convId: 422"
same "$(ans error.type)" not_this_id "  ...not_this_id"
hdoc "$B" | /usr/bin/perl -pe 's/^\{"conv":\{.*?\},/{/' > "$DW/noconv"
same "$(hput "$C1" c "$B" 0 "$DW/noconv")" 422 "a document missing conv: 422"
hdoc "$B" | /usr/bin/perl -pe 's/,"messages":\[.*\]\}$/}/' > "$DW/nomsg"
same "$(hput "$C1" c "$B" 0 "$DW/nomsg")" 422 "a document missing messages: 422"
hgroup "$Z" > "$DW/gz"
same "$(hput "$C1" g "$B" 0 "$DW/gz")" 422 "the fixture's group under another id: 422"
same "$(ans error.type)" not_this_id "  ...not_this_id"
hgroup "$B" | /usr/bin/perl -pe 's/"name":"Kitchen"/"name":"'"$(printf '%65600s' | tr ' ' x)"'"/' > "$DW/gbig"
same "$(hput "$C1" g "$B" 0 "$DW/gbig")" 413 "a group over 64 KiB: 413"
same "$(ans error.type)" too_large "  ...too_large"
same "$(putx "$C1" "g/$B" 0 "$HP_PAGE" 20 "$DW/gbig" -H 'Transfer-Encoding: chunked')" 413 "  ...and sent in chunks, with no length"
hgroup "$B" | /usr/bin/perl -pe 's/"name":"Kitchen"/"name":"'"$(printf '%65000s' | tr ' ' x)"'"/' > "$DW/gfit"
same "$(hput "$C1" g "$B" 0 "$DW/gfit")" 200 "  ...where one just under is taken"
for q in since=x 'since=-1' 'since=1e3' 'since=' 'since=1&since=2' ''; do
  same "$(hreq "$C1" GET "changes?$q")" 400 "changes?$q: invalid_request"
done
same "$(putx "$C1" "c/$B" x "$HP_PAGE" 20 "$DW/a")" 400 "a base that is not digits"
same "$(ans error.type)" invalid_request "  ...invalid_request"
same "$(putx "$C1" "c/$B" '' "$HP_PAGE" 20 "$DW/a")" 400 "no base"
same "$(putx "$C1" "c/$B" 0 "$HP_PAGE" 2x "$DW/a")" 400 "a database's version that is not digits"
same "$(putx "$C1" "c/$B" 0 b12359 20 "$DW/a")" 400 "a page that is not a sha256"
same "$(putx "$C1" "c/$B" 0 "$(printf '%s' "$HP_PAGE" | tr a-f A-F)" 20 "$DW/a")" 400 "  ...one in capitals"
hdoc "$B" > "$DW/b"
same "$(hput "$C1" c "$B" 3 "$DW/b")" 404 "a base of 3 for a document that is not there: 404"
same "$(ans error.type)" unknown "  ...unknown"
[ ! -e "$H/c/$(hash_of "$B")" ] && ok "none of these wrote the conversation" || bad "the conversation was written"

# A waiting device's body, held back
pair_to "$SAM" "$DW/j2"; C2=$CRED
# curl cannot hold a body back, so the request goes by openssl s_client over HTTP/1.1: the headers with a
# Content-Length and Expect: 100-continue, and no byte of the body. Without Expect, Go's server reads up to 256 KiB of
# a body the handler left before it writes any answer, whatever the handler does
mkfifo "$DW/held"
exec 8<> "$DW/held"
at=$DC_AT; case "$at" in *:*) at="[$at]" ;; esac
$O s_client -quiet -connect "$at:$HP" -servername "$DNAME" -CAfile "$DOOR/tls/root.crt" < "$DW/held" > "$DW/raw" 2> "$DW/rawerr" &
sp=$!
printf 'PUT /auster/v1/history/c/%s HTTP/1.1\r\nHost: %s:%s\r\nAuthorization: Bearer %s\r\nContent-Type: application/json\r\nAuster-History-Base: 0\r\nAuster-History-Page: %s\r\nAuster-History-Db: 20\r\nContent-Length: 1000\r\nExpect: 100-continue\r\n\r\n' \
  "$Z" "$DNAME" "$HP" "$C2" "$HP_PAGE" >&8
for i in $(seq 30); do grep -q '"type"' "$DW/raw" 2> /dev/null && break; sleep 0.1; done
kill "$sp" 2> /dev/null; wait "$sp" 2> /dev/null; exec 8>&-
case "$(head -n 1 "$DW/raw")" in
  "HTTP/1.1 403"*) ok "a waiting device's PUT, its body held back: refused at once, before any of it was read" ;;
  *) bad "a waiting device's PUT, its body held back: [$(head -c 300 "$DW/raw")] [$(head -c 600 "$DW/rawerr")]" ;;
esac
grep -q '"type":"waiting"' "$DW/raw" && ok "  ...waiting" || bad "  ...not waiting"
done_
