# T199: names, sizes and identity (docs/plans/history.md, sections 5 and 8), the committed front door against the stub
# engine, the documents the shared fixture's (tests/fixtures/history/); its limits then set by --history-test-limits.
# - An id with a slash, dots, a percent escape or 65 characters is refused, and nothing written; a file's name is the
#   id's sha256.
# - Each gets its own refusal: no Content-Type and a body that is not JSON (415 not_json); a conversation row with
#   another id, a message with another convId, a group with another id, and a document missing `conv` or `messages`
#   (422 not_this_id); a group over 64 KiB, by its length and sent in chunks, and a conversation over its limit (413
#   too_large); an account over its count, groups counted with conversations and kept documents among them, and over
#   its bytes, kept documents counted in them too (507 account_full); the disk under its floor (507 disk_low);
#   `since`, a base or a database's version that is not digits, and a page that is not a sha256 (400
#   invalid_request); a page that is not the first field of a line of door/history-pages, the second field of
#   b12359's line among them (422 not_this_page); a base of 3 for a document that is not there (404 unknown); an
#   `unfit` body over 4,096 bytes, and one with a second key (400, written nowhere).
# - A document taken has, in its second line, the page and the version its headers gave.
# - A waiting device's PUT is refused before its body is read: the test sends the headers and holds the body back.
# - With two documents and one kept, at a limit of three, a new document is refused, and an update of one there and a
#   delete are taken. A delete is taken with the account at its limits and with the disk under its floor; past the
#   marks' limit the oldest mark with no kept document is dropped.
# - A key the flag does not know stops the front door at its start; the flag is in no launchd file and no command.
# Mutants: T199a (the id as the file's name), T199b (no limit), T199c (identity not checked), T199d (the body read
# before the state), T199e (a delete refused for a limit), T199f (the page's header not checked), T199g (kept
# documents not counted in the bytes), T199h (no mark dropped), T199i (a key the flag does not know passed over), T199j
# (kept documents not counted among the documents), T199k (a page not on the list taken).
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
same "$(putx "$C1" "c/$B" 0 "$(printf 'another page' | shasum -a 256 | cut -c1-64)" 20 "$DW/a")" 422 "a page not on the list"
same "$(ans error.type)" not_this_page "  ...not_this_page"
same "$(putx "$C1" "c/$B" 0 "$(shasum -a 256 < "$ROOT/door/history.js" | cut -c1-64)" 20 "$DW/a")" 422 \
  "  ...and the script's sha256, the second field of the page's line"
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

# The limits, with the test flag: a conversation of 4,000 bytes, an account of 6,000 bytes and three documents, and
# deleted documents kept as long as they are by default
door_down
DOOR_MORE=(--history-test-limits conv=4000,account=6000,docs=3,tick=1)
door_up || { bad "the front door did not start with its test limits"; done_; }
KIM=$(person Kim)
pair_to "$KIM" "$DW/j3"; C3=$CRED; confirm "$DEV" "$KIM"
HK=$DDATA/history/$KIM
K1=0f0f0f0f-1111-4111-8111-111111111111 K2=0f0f0f0f-2222-4222-8222-222222222222 K3=0f0f0f0f-3333-4333-8333-333333333333
G1=0f0f0f0f-4444-4444-8444-444444444444 G2=0f0f0f0f-5555-4555-8555-555555555555
pad() { hdoc "$1" "$(printf "%$2s" | tr ' ' x)"; }   # ID N -> the fixture's conversation, its answer N bytes of x
gone_file() { local n=0; while [ -e "$1" ]; do n=$((n + 1)); [ "$n" -le "${2:-80}" ] || return 1; sleep 0.1; done; }
pad "$K1" 2800 > "$DW/big"
same "$(hput "$C3" c "$K1" 0 "$DW/big")" 413 "a conversation over its limit: 413"
same "$(ans error.type)" too_large "  ...too_large"
hdoc "$K1" > "$DW/k1"; hdoc "$K2" > "$DW/k2"; hdoc "$K3" > "$DW/k3"; hgroup "$G1" > "$DW/g1"; hgroup "$G2" > "$DW/g2"
same "$(hput "$C3" c "$K1" 0 "$DW/k1"):$(hput "$C3" c "$K2" 0 "$DW/k2"):$(hput "$C3" g "$G1" 0 "$DW/g1")" 200:200:200 \
  "two conversations and a group: the account's three documents"
same "$(hput "$C3" c "$K3" 0 "$DW/k3")" 507 "a fourth document: 507"
same "$(ans error.type)" account_full "  ...account_full"
same "$(hput "$C3" g "$G2" 0 "$DW/g2")" 507 "  ...a group as the fourth too, groups counted with conversations"
same "$(hreq "$C3" DELETE "c/$K1")" 200 "a delete with the account at its three documents: taken"
[ -e "$HK/k/c-$(hash_of "$K1")" ] && ok "  ...and the document kept" || bad "  ...k/: $(ls "$HK/k")"
same "$(hput "$C3" c "$K3" 0 "$DW/k3")" 507 "two documents and one kept, at the limit of three: a new one refused, 507"
same "$(ans error.type)" account_full "  ...account_full, the kept one counted among the documents"
hdoc "$K2" 'An answer made anew.' > "$DW/k2n"
same "$(hput "$C3" c "$K2" 2 "$DW/k2n")" 200 "  ...an update of a document there is taken"
same "$(hreq "$C3" DELETE "g/$G1")" 200 "  ...and a delete is taken: one document and two kept"
same "$(hput "$C3" c "$K3" 0 "$DW/k3")" 507 "  ...and a new document is still refused"

# The account's bytes, kept documents counted in them, and the marks: two marks, and a deleted document kept three
# seconds
door_down
DOOR_MORE=(--history-test-limits conv=4000,account=6000,marks=2,days=3,tick=1)
door_up || { bad "the front door did not start with its test limits"; done_; }
LEE=$(person Lee)
pair_to "$LEE" "$DW/j4"; C4=$CRED; confirm "$DEV" "$LEE"
HL=$DDATA/history/$LEE
L1=0e0e0e0e-1111-4111-8111-111111111111 L2=0e0e0e0e-2222-4222-8222-222222222222 L3=0e0e0e0e-3333-4333-8333-333333333333
pad "$L1" 1800 > "$DW/l1"; hdoc "$L2" > "$DW/l2"; hdoc "$L3" > "$DW/l3"
same "$(hput "$C4" c "$L1" 0 "$DW/l1"):$(hput "$C4" c "$L2" 0 "$DW/l2")" 200:200 "two conversations, one of them large"
pad "$L2" 1800 > "$DW/l2b"
same "$(hput "$C4" c "$L2" 2 "$DW/l2b")" 507 "the other made larger, past 6,000 bytes: 507"
same "$(ans error.type)" account_full "  ...account_full"
pad "$L2" 500 > "$DW/l2c"
same "$(hput "$C4" c "$L2" 2 "$DW/l2c")" 200 "  ...and made larger within 6,000 bytes: taken"
same "$(hreq "$C4" DELETE "c/$L1")" 200 "the large one deleted"
same "$(hput "$C4" c "$L3" 0 "$DW/l3")" 507 \
  "a document that fits beside the other but not beside the kept one: 507, kept documents counted in the bytes"
gone_file "$HL/k/c-$(hash_of "$L1")" && ok "  ...the kept one is removed after its three seconds" ||
  bad "  ...it is still kept"
same "$(hput "$C4" c "$L3" 0 "$DW/l3")" 200 "  ...and then the document is taken"
same "$(hreq "$C4" DELETE "c/$L2")" 200 "a second delete: two marks"
gone_file "$HL/k/c-$(hash_of "$L2")"
same "$(hreq "$C4" DELETE "c/$L3")" 200 "a third, past the marks' limit of two: taken"
[ ! -e "$HL/x/c-$(hash_of "$L1")" ] && ok "  ...the oldest mark whose kept document is gone is dropped" ||
  bad "  ...x/: $(ls "$HL/x")"
[ -e "$HL/x/c-$(hash_of "$L2")" ] && [ -e "$HL/x/c-$(hash_of "$L3")" ] && ok "  ...and the two later marks stay" ||
  bad "  ...x/: $(ls "$HL/x")"
printf '{"code":"page","pad":"%s"}' "$(printf '%4100s' | tr ' ' x)" > "$DW/unfit"
same "$(hreq "$C4" POST unfit -H 'Content-Type: application/json' --data-binary "@$DW/unfit")" 400 \
  "an unfit body over 4,096 bytes: refused"
same "$(hreq "$C4" POST unfit -H 'Content-Type: application/json' -d '{"code":"page","more":"page"}')" 400 \
  "  ...and one with a second key"
same "$(ans error.type)" invalid_request "  ...invalid_request"
[ ! -e "$DDATA/history/unfit" ] && ok "  ...written nowhere" || bad "  ...history/unfit: $(cat "$DDATA/history/unfit")"

# The disk's floor
door_down
DOOR_MORE=(--history-test-limits floor=999999999999999999)
door_up || { bad "the front door did not start with a floor"; done_; }
hdoc 0f0f0f0f-6666-4666-8666-666666666666 > "$DW/k4"
same "$(hput "$C3" c 0f0f0f0f-6666-4666-8666-666666666666 0 "$DW/k4")" 507 "with the disk under its floor, a PUT: 507"
same "$(ans error.type)" disk_low "  ...disk_low"
same "$(hreq "$C3" DELETE "c/$K2")" 200 "  ...and a delete is taken"

# The flag
door_down
"$FD" --data "$DDATA" --name "$DNAME" --https 127.0.0.1:0 --trust 127.0.0.1:0 --loopback 0 --engine "127.0.0.1:$EPORT" \
  --recipe "$RECIPE" --bound "$DW/bound2" --history-test-limits conv=4000,pages=2 > "$DW/flag.out" 2>&1 &
fp=$!
gone_pid "$fp"; alive=$?
kill "$fp" 2> /dev/null; wait "$fp" 2> /dev/null
[ "$alive" = 0 ] && [ ! -e "$DW/bound2" ] && ok "a key the flag does not know stops the front door at its start" ||
  bad "the front door ran with an unknown key"
n=$(grep -rl -- 'history-test-limits' "$ROOT/common" "$ROOT/install.sh" 2> /dev/null | grep -v '/frontdoor$' | wc -l |
  tr -d ' ')
same "$n" 0 "the test flag is in no launchd file and no command of Auster's"
done_
