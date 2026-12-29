# T200: how `/` is served (docs/plans/history.md, sections 5 and 8), the committed front door against the stub engine,
# which serves the pinned engine's page (tests/fixtures/pages/b12359.html) from a folder of gzipped files as the engine
# keeps them, with a worker and a bundle of its own beside it.
# - Before the first `/` there is no history/page, and the state is on.
# - A listed page comes back with the script's line once, straight after <head>, naming the page's sha256; with one
#   Content-Security-Policy header, the whole of the page's (door/engine.go, pagePolicy); its Content-Length right;
#   gzipped again for a device that takes gzip, and as it is for one that does not; no ETag; no-cache. HEAD / has the
#   same headers; a conditional GET / gets 200 and the page, and the stub engine sees no If-None-Match for `/`. The page's
#   other files carry the same policy.
# - /sw.js on the HTTPS listener is door/sw.js byte for byte, with no-cache, for a listed page and one not listed, with
#   history on and off, and the stub engine is never asked for it; its text is its three steps in order (every cache
#   deleted, self.registration.unregister() alone on its line, with no await and no waitUntil of its own, then the
#   throw), with no skipWaiting, no clients.claim and no fetch handler. On the loopback listener it is the engine's.
# - history.js?p= gives door/history.js for the listed page, to a confirmed device and to a waiting one, and with history
#   off; the idle script, which posts `unfit` with code `page` and touches nothing, for another page, for the script's
#   own sha256 and with no `p`; no-store.
# - A page not listed comes back byte for byte, with the engine's ETag and the page's policy; the state is off (page),
#   and history/page names it as not listed; the listed page again puts both back. `/` with history off and `/` on the
#   loopback listener come back byte for byte. With the page not listed, `auster status` says the page's sentence
#   (au_status_history, the part of it that reads history/page, on the file as the door wrote it; the whole command's
#   words are T196's).
# - The two headers that choose a page's process (section 10a, "F1's cause") are the same, and there once, on every page
#   either listener shows: `/` listed and not listed, /pair, the page that says a device isn't paired and the one that
#   refuses another site, and on an answer that is no page, which a browser can be shown too; the trust step's page, on plain HTTP, has neither.
# Mutants: T200a (the line always put in), T200b (the engine's sw.js passed on), T200c (await put before the
# unregister), T200d (skipWaiting added), T200e (Auster's worker served on loopback), T200f (the list not read), T200g
# (the script served for any p), T200h (a 304 passed on), T200i (the photos plan's directives dropped from /), T200j
# (the page's sentence left out of `auster status`), T200k (the two headers not set by the door), T200l (the engine's own
# left beside them), T200m (none on /pair).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
POLICY="default-src 'self'; script-src 'self' 'unsafe-inline'; worker-src 'self' blob:; connect-src 'self'; "\
"style-src 'self' 'unsafe-inline'; font-src 'self' data:; img-src 'self' data: blob:; media-src 'self' data: blob:; "\
"object-src 'none'; base-uri 'none'; form-action 'self'; frame-ancestors 'none'"
FIX=$TESTS/fixtures/pages/b12359.html
P=$DW/listed P2=$DW/other
mkdir -p "$P/_app/immutable" "$P2"
gzip -c -9 < "$FIX" > "$P/index.html"
printf 'self.addEventListener("install", () => {}); // the engine'"'"'s worker, made up for T200\n' | gzip -c > "$P/sw.js"
printf 'console.log("a bundle made up for T200");' | gzip -c > "$P/_app/immutable/x.js"
cp -R "$P/." "$P2/"
{ cat "$FIX"; printf '<!-- another build of the page -->\n'; } > "$DW/other.html"
gzip -c -9 < "$DW/other.html" > "$P2/index.html"
OTHER=$(shasum -a 256 < "$DW/other.html" | cut -c1-64)
LINE="<script src=\"/auster/v1/history.js?p=$HP_PAGE\"></script>"
/usr/bin/perl -0777 -pe 'BEGIN { $l = shift } s/<head>/<head>\n$l/' "$LINE" < "$FIX" > "$DW/want"
door_fixture && history_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
printf '%s\n' "$P" > "$ER/pagedir"
SAM=$(person Sam)
pair_to "$SAM" "$DW/j1"; C1=$CRED; confirm "$DEV" "$SAM"
pair_to "$SAM" "$DW/j2"; C2=$CRED
get() { # CRED PATH [CURL ARGS] -> status; the body as sent in $DW/b, the headers in $DW/h
  local c=$1 p=$2; shift 2
  rm -f "$DW/b"; : > "$DW/b"
  dc "$p" -H "Authorization: Bearer $c" -o "$DW/b" -D "$DW/h" -w '%{http_code}' "$@"
}
local_get() { rm -f "$DW/b"; : > "$DW/b"; dc_local "$1" -H "Authorization: Bearer $C1" -H 'Accept-Encoding: gzip' -o "$DW/b" -w '%{http_code}'; }
hdr() { tr -d '\r' < "$DW/h" | sed -n "s/^$1: //Ip"; }
process() { # WHAT: the last answer's two headers that choose its page's process, each once
  same "$(hdr Cross-Origin-Opener-Policy)|$(hdr Cross-Origin-Embedder-Policy)" 'same-origin|require-corp' "$1: the two process headers, once"
}
heads() { tr -d '\r' < "$DW/h" | grep -iv '^date:' | sort; }
sha() { shasum -a 256 | cut -c1-64; }
page_rec() { sed -n 's/^page	//p;s/^listed	//p' "$DDATA/history/page" 2> /dev/null | tr '\n' ' '; }
worker_is_ours() { # WHAT
  same "$(get "$C1" /sw.js -H 'Accept-Encoding: gzip')" 200 "/sw.js, $1"
  cmp -s "$DW/b" "$ROOT/door/sw.js" && ok "  ...Auster's own worker, byte for byte door/sw.js" || bad "  ...not door/sw.js: [$(head -c 300 "$DW/b")]"
  same "$(hdr Cache-Control)" no-cache "  ...no-cache"
  same "$(requests_to /sw.js | wc -l | tr -d ' ')" 0 "  ...and the stub engine was never asked for it"
}

[ ! -e "$DDATA/history/page" ] && ok "before the first /, no history/page" || bad "history/page before the first /: [$(page_rec)]"
same "$(hreq "$C1" GET state)" 200 "the state before the first /"
same "$(ans state)" on "  ...on"

# A listed page
same "$(get "$C1" / -H 'Accept-Encoding: gzip, deflate, br')" 200 "GET / of the listed page, by a device that takes gzip"
same "$(hdr Content-Encoding)" gzip "  ...gzipped again"
gunzip -c < "$DW/b" > "$DW/page" 2> /dev/null && ok "  ...and it unpacks" || bad "  ...and it does not unpack"
cmp -s "$DW/page" "$DW/want" && ok "  ...the page with the script's line straight after <head>, naming its sha256" ||
  bad "  ...not the page with its line: $(diff "$DW/want" "$DW/page" | head -n 6)"
same "$(grep -c 'auster/v1/history.js' "$DW/page")" 1 "  ...the line once"
same "$(grep -ci '^content-security-policy:' "$DW/h")" 1 "  ...one Content-Security-Policy header"
same "$(hdr Content-Security-Policy)" "$POLICY" "  ...holding the whole of the page's policy"
same "$(hdr Content-Length)" "$(wc -c < "$DW/b" | tr -d ' ')" "  ...its Content-Length right"
same "$(hdr ETag)" "" "  ...no ETag"
same "$(hdr Cache-Control)" no-cache "  ...no-cache"
process "/, listed"
G=$(heads)
same "$(page_rec)" "$HP_PAGE 1 " "history/page: the page, listed"
same "$(get "$C1" / -I -H 'Accept-Encoding: gzip, deflate, br')" 200 "HEAD /"
same "$(heads)" "$G" "  ...the same headers as GET"
same "$(get "$C1" /)" 200 "GET / by a device that does not take gzip"
same "$(hdr Content-Encoding)" "" "  ...not gzipped"
cmp -s "$DW/b" "$DW/want" && ok "  ...the page with its line" || bad "  ...not the page with its line"
same "$(hdr Content-Length)" "$(wc -c < "$DW/want" | tr -d ' ')" "  ...its Content-Length right"
ET="\"$(sha < "$P/index.html")\""
same "$(get "$C1" / -H 'Accept-Encoding: gzip' -H "If-None-Match: $ET" -H 'If-Modified-Since: Tue, 01 Dec 2026 00:00:00 GMT')" 200 \
  "a conditional GET /, naming the engine's own ETag: 200, not 304"
gunzip -c < "$DW/b" 2> /dev/null | cmp -s - "$DW/want" && ok "  ...with the page and its line" || bad "  ...without the page"
same "$(for r in $(requests_to /); do tr -d '\r' < "$r/headers"; done | grep -ci '^if-none-match\|^if-modified-since')" 0 \
  "the stub engine was asked for / with no If-None-Match or If-Modified-Since"
for p in /_app/immutable/x.js /manifest.webmanifest; do
  get "$C1" "$p" -H 'Accept-Encoding: gzip' > /dev/null
  same "$(hdr Content-Security-Policy)" "$POLICY" "$p carries the same policy"
done

# sw.js
worker_is_ours "for a listed page, with history on"
same "$(hdr Content-Security-Policy)" "$POLICY" "  ...with the page's policy"
cp "$DW/b" "$DW/sw"
same "$(/usr/bin/perl -0777 -ne 'print /caches\.keys\(\).*caches\.delete\(k\);\n[ \t]*self\.registration\.unregister\(\);\n[ \t]*throw /s ? "in order" : "not"' "$DW/sw")" \
  "in order" "its text: every cache deleted, then the unregister, then the throw"
same "$(grep -cE '^[[:space:]]*self\.registration\.unregister\(\);[[:space:]]*$' "$DW/sw") $(grep -o waitUntil "$DW/sw" | wc -l | tr -d ' ')" \
  "1 1" "  ...the unregister alone on its line, with no await and no waitUntil but the install's"
same "$(grep -ciE 'skipWaiting|clients\.claim|fetch' "$DW/sw")" 0 "  ...no skipWaiting, no clients.claim, no fetch handler"
same "$(local_get /sw.js)" 200 "/sw.js on the loopback listener"
cmp -s "$DW/b" "$P/sw.js" && ok "  ...the engine's, byte for byte" || bad "  ...not the engine's: [$(head -c 300 "$DW/b")]"
same "$(requests_to /sw.js | wc -l | tr -d ' ')" 1 "  ...asked of the stub engine"
rm -rf "$ER"/req/*

# history.js
same "$(get "$C1" "/auster/v1/history.js?p=$HP_PAGE")" 200 "history.js for the listed page"
cmp -s "$DW/b" "$ROOT/door/history.js" && ok "  ...the script, byte for byte door/history.js" || bad "  ...not the script"
same "$(hdr Cache-Control)" no-store "  ...no-store"
same "$(get "$C2" "/auster/v1/history.js?p=$HP_PAGE")" 200 "  ...for a waiting device too"
cmp -s "$DW/b" "$ROOT/door/history.js" && ok "  ...the script" || bad "  ...not the script"
for q in "p=$OTHER" "p=$(sha < "$ROOT/door/history.js")" ""; do
  same "$(get "$C1" "/auster/v1/history.js?$q")" 200 "history.js?$q"
  ! cmp -s "$DW/b" "$ROOT/door/history.js" && [ "$(grep -c '"/auster/v1/history/unfit"' "$DW/b")" = 1 ] &&
    [ "$(grep -c 'code: "page"' "$DW/b")" = 1 ] && [ "$(grep -ciE 'indexedDB|localStorage|caches|serviceWorker' "$DW/b")" = 0 ] &&
    ok "  ...the idle script: it posts unfit with code page, and touches nothing" || bad "  ...not the idle script: [$(head -c 300 "$DW/b")]"
  same "$(hdr Cache-Control)" no-store "  ...no-store"
done

# A page not listed
printf '%s\n' "$P2" > "$ER/pagedir"
same "$(get "$C1" / -H 'Accept-Encoding: gzip')" 200 "GET / of a page not listed"
cmp -s "$DW/b" "$P2/index.html" && ok "  ...the engine's own, byte for byte" || bad "  ...not the engine's own"
same "$(hdr ETag)" "\"$(sha < "$P2/index.html")\"" "  ...with the engine's ETag"
process "/, not listed"
same "$(hdr Content-Security-Policy)" "$POLICY" "  ...and the page's policy"
same "$(page_rec)" "$OTHER 0 " "history/page: that page, not listed"
same "$(hreq "$C1" GET state)" 200 "the state"
same "$(ans state) $(ans code)" "off page" "  ...off, page"
same "$( . "$ROOT/common/auster"; AU_DATA=$DDATA; au_accounts; au_status_history )" \
  "Conversations are not being carried between devices: this engine's chat page is not one Auster has been tested with (page)." \
  "  ...and \`auster status\` says the page's sentence (au_status_history, on history/page as the door wrote it)"
worker_is_ours "for a page not listed"
printf '%s\n' "$P" > "$ER/pagedir"
get "$C1" / -H 'Accept-Encoding: gzip' > /dev/null
same "$(page_rec)" "$HP_PAGE 1 " "the listed page again: history/page says so"
same "$(hreq "$C1" GET state) $(ans state)" "200 on" "  ...and the state is on"

# History off, and the loopback listener
rec "$DDATA/history/off" time "$(date +%s)"
same "$(get "$C1" / -H 'Accept-Encoding: gzip')" 200 "GET / with history off"
cmp -s "$DW/b" "$P/index.html" && ok "  ...the engine's own, byte for byte" || bad "  ...not the engine's own"
worker_is_ours "with history off"
same "$(get "$C1" "/auster/v1/history.js?p=$HP_PAGE")" 200 "history.js with history off"
cmp -s "$DW/b" "$ROOT/door/history.js" && ok "  ...the script" || bad "  ...not the script"
rm -f "$DDATA/history/off"
same "$(local_get /)" 200 "GET / on the loopback listener"
cmp -s "$DW/b" "$P/index.html" && ok "  ...the engine's own, byte for byte" || bad "  ...not the engine's own"
# The two headers that choose a page's process, the same on every page a device can be shown
for l in dc dc_local; do
  [ $l = dc ] && w=HTTPS || w=loopback
  $l / -o /dev/null -D "$DW/h" -H "Authorization: Bearer $C1" -H 'Accept-Encoding: gzip'; process "$w: the chat page"
  same "$($l /pair -o /dev/null -D "$DW/h" -w '%{http_code}')" 200 "$w: the pairing page"; process "$w: the pairing page"
  same "$($l / -o /dev/null -D "$DW/h" -w '%{http_code}' -H 'Accept: text/html')" 401 "$w: a device not paired, asking for a page"
  process "$w: the page that says so"
  same "$($l / -o /dev/null -D "$DW/h" -w '%{http_code}' -H 'Accept: text/html' -H 'Origin: https://elsewhere.example')" 403 "$w: another site's request"
  process "$w: the page that refuses it"
  $l /auster/v1/whoami -o /dev/null -D "$DW/h" -H "Authorization: Bearer $C1"; process "$w: an answer that is not a page"
done
same "$("$C" -sS --max-time 20 --resolve "$DNAME:$TP:127.0.0.1" -o /dev/null -D "$DW/h" -w '%{http_code}' "http://$DNAME:$TP/start")" 200 "the trust step's page"
same "$(hdr Cross-Origin-Opener-Policy)|$(hdr Cross-Origin-Embedder-Policy)" '|' "  ...has neither, on plain HTTP"
done_
