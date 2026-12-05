# T175: plain HTTP on the HTTPS port, another site and another name, no HSTS, and the trust listener
# (docs/plans/front-door.md, section 15), the committed front door against the stub engine that listens.
# - Plain HTTP on the HTTPS port: a GET with a Host of the listener's, in any case, gets a 308 to
#   https://<name>.local:<https port> with the same path and query, the name as the front door has it; with a foreign
#   Host, a refusal; a POST, and a GET carrying Authorization, a refusal whose words say to use https://; the stub
#   engine sees nothing.
# - Another site, another name: a foreign Host is refused on each of the three listeners; a request from another
#   origin (another port of the same host included) or with null is refused; a request other than GET or HEAD that
#   carries the cookie, and a POST /pair that carries one, is refused with no Origin; a Bearer POST of
#   /v1/chat/completions with no Origin and no cookie is answered; a navigation with Sec-Fetch-Site: none and no
#   Origin, carrying the cookie, gets the chat page; a same-origin GET of /v1/models with no Origin passes; a GET
#   carrying the cookie with Sec-Fetch-Site: cross-site that is not a navigation is refused; no permissive CORS header.
# - No HSTS: no response on any listener carries Strict-Transport-Security.
# - The trust listener serves /, /start, /ping, the profile and /auster.crt and nothing of the API; the profile holds
#   the root and a Web Clip to https://<name>.local:<https port>/ with FullScreen false; the trust page holds no
#   pairing code and links nowhere to /pair.
# Mutants: T175a (the Location built from the request's Host), T175b (a POST redirected), T175c (a GET with
# Authorization redirected), T175d (the Host check removed), T175e (the Origin check removed), T175f
# (Access-Control-Allow-Origin: *), T175g (Origin required on GET), T175h (Origin required with Bearer), T175i (HSTS
# sent), T175j (the API reachable on the trust listener), T175k (the Web Clip's FullScreen true).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/j")" = 200 ] && A=$(dc_cred "$DW/j") && [ -n "$A" ] && ok "a device paired" ||
  { bad "pairing failed"; done_; }
H="$DW/heads" OWN="https://$DNAME:$HP" CK="__Host-auster=$A"
: > "$H"
st() { "$@" -o /dev/null -D "$DW/h1" -w '%{http_code}'; cat "$DW/h1" >> "$H"; }
plain() { "$C" -sS --max-time 20 --resolve "$DNAME:$HP:127.0.0.1" "$@"; }
reqs() { ls "$ER/req" | wc -l | tr -d ' '; }

# Plain HTTP on the HTTPS port
n=$(reqs)
plain -o /dev/null -D "$DW/h" -w '%{http_code}' -H "Host: TEST-MAC.local:$HP" "http://$DNAME:$HP/some/where?q=1&r=2" > "$DW/s"
cat "$DW/h" >> "$H"
same "$(cat "$DW/s")" 308 "a plain HTTP GET to the HTTPS port gets a 308"
same "$(grep -i '^location:' "$DW/h" | tr -d '\r')" "Location: https://$DNAME:$HP/some/where?q=1&r=2" \
  "to https://<name>.local:<port>, the same path and query, the name as the front door has it"
same "$(plain -o "$DW/b" -w '%{http_code}' -H "Host: evil.example:$HP" "http://$DNAME:$HP/")" 400 "with a foreign Host, a refusal"
grep -q Refused "$DW/b" && ok "saying so" || bad "the foreign Host's refusal says [$(cat "$DW/b")]"
same "$(plain -o "$DW/b" -w '%{http_code}' -X POST -d x "http://$DNAME:$HP/v1/chat/completions")" 400 "a plain HTTP POST is refused"
grep -q 'https://' "$DW/b" && ok "with words that say to use https://" || bad "its words are [$(cat "$DW/b")]"
same "$(plain -o "$DW/b" -w '%{http_code}' -H "Authorization: Bearer $A" "http://$DNAME:$HP/v1/models")" 400 \
  "a plain HTTP GET carrying Authorization is refused"
grep -q 'https://' "$DW/b" && ok "with the same words" || bad "its words are [$(cat "$DW/b")]"
same "$(reqs)" "$n" "and the stub engine sees nothing"

# Another name
same "$(st dc /v1/models -H "Authorization: Bearer $A" -H "Host: evil.local:$HP")" 421 "a foreign Host is refused over HTTPS"
same "$(st "$C" -sS "http://127.0.0.1:$TP/start" -H 'Host: evil.local')" 421 "on the trust listener"
same "$(st "$C" -sS "http://127.0.0.1:$LP/health" -H "Host: localhost:$LP")" 421 "and on the loopback listener"
same "$(reqs)" "$n" "and the stub engine sees none of them"

# Another site
for o in "https://$DNAME:9" "https://evil.example" null; do
  same "$(st dc /v1/models -H "Authorization: Bearer $A" -H "Origin: $o")" 403 "a request from Origin $o is refused"
done
same "$(st dc /v1/models -H "Authorization: Bearer $A" -H "Origin: $OWN" -H "Origin: $OWN")" 403 "two Origins are refused"
same "$(st dc /v1/chat/completions -b "$CK" -H 'Content-Type: application/json' -d '{"messages":[]}')" 403 \
  "a POST carrying the cookie with no Origin is refused"
pc=$(door_code "$HA" - "$(door_session)")
same "$(st dc /pair -b "$CK" -H 'Content-Type: application/json' -d "{\"code\":\"$pc\"}")" 403 \
  "a POST /pair carrying the cookie with no Origin is refused"
[ -f "$DOOR/codes/$(hash_of "$pc")" ] && ok "and its code is not spent" || bad "its code was spent"
same "$(reqs)" "$n" "the stub engine sees none of them"
same "$(st dc /v1/chat/completions -H "Authorization: Bearer $A" -H 'Content-Type: application/json' -d '{"messages":[]}')" 200 \
  "a Bearer POST with no Origin and no cookie is answered"
same "$(st dc /v1/chat/completions -b "$CK" -H "Origin: $OWN" -H 'Content-Type: application/json' -d '{"messages":[]}')" 200 \
  "a POST carrying the cookie and the front door's own Origin is answered"
same "$(st dc / -b "$CK" -H 'Sec-Fetch-Site: none' -H 'Sec-Fetch-Mode: navigate' -H 'Sec-Fetch-Dest: document')" 200 \
  "a navigation with Sec-Fetch-Site: none and no Origin, carrying the cookie, gets the chat page"
same "$(st dc / -b "$CK" -H 'Sec-Fetch-Site: cross-site' -H 'Sec-Fetch-Mode: navigate' -H 'Sec-Fetch-Dest: document')" 200 \
  "so does a navigation from another site"
same "$(st dc /v1/models -b "$CK" -H 'Sec-Fetch-Site: same-origin' -H 'Sec-Fetch-Mode: cors' -H 'Sec-Fetch-Dest: empty')" 200 \
  "a same-origin GET of /v1/models with no Origin passes"
same "$(st dc /v1/models -b "$CK" -H 'Sec-Fetch-Site: cross-site' -H 'Sec-Fetch-Mode: no-cors' -H 'Sec-Fetch-Dest: image')" 403 \
  "a GET carrying the cookie from another site that is not a navigation is refused"
same "$(st dc /v1/models -b "$CK" -H 'Sec-Fetch-Site: same-site' -H 'Sec-Fetch-Mode: cors' -H 'Sec-Fetch-Dest: empty')" 403 \
  "and from the same site, another name"

# The trust listener
tl() { local p=$1; shift; "$C" -sS --max-time 20 --resolve "$DNAME:$TP:127.0.0.1" "$@" "http://$DNAME:$TP$p"; }
for p in / /start; do
  page=$(tl "$p" -D "$DW/h"); cat "$DW/h" >> "$H"
  case "$page" in *'id="s-checking"'*) ok "the trust listener serves $p" ;; *) bad "the trust listener's $p is [$page]" ;; esac
done
case "$page" in *'/pair'*) bad "the trust page links to /pair" ;; *) ok "the trust page links nowhere to /pair" ;; esac
echo "$page" | grep -Eq '[0-9a-f]{32}' && bad "the trust page holds a 32-hex string" || ok "and holds no pairing code"
same "$(tl /ping -o /dev/null -D "$DW/h" -w '%{http_code} %{content_type}')" "200 image/gif" "it serves /ping"
cat "$DW/h" >> "$H"
same "$(tl /auster.mobileconfig -o "$DW/p.mobileconfig" -D "$DW/h" -w '%{http_code} %{content_type}')" \
  "200 application/x-apple-aspen-config" "it serves the profile"
cat "$DW/h" >> "$H"
same "$(plutil -extract PayloadContent.1.URL raw -o - "$DW/p.mobileconfig")" "https://$DNAME:$HP/" \
  "the profile's Web Clip opens https://<name>.local:<https port>/"
same "$(plutil -extract PayloadContent.1.FullScreen raw -o - "$DW/p.mobileconfig")" false "with FullScreen false"
same "$(plutil -extract PayloadContent.0.PayloadType raw -o - "$DW/p.mobileconfig")" com.apple.security.root \
  "the profile's first payload is a root"
same "$(plutil -extract PayloadContent.0.PayloadContent raw -o - "$DW/p.mobileconfig")" \
  "$($O x509 -in "$DOOR/tls/root.crt" -outform DER | base64)" "and it holds the Mac's root"
tl /auster.crt -o "$DW/root.der" -D "$DW/h" > /dev/null; cat "$DW/h" >> "$H"
$O x509 -in "$DOOR/tls/root.crt" -outform DER | cmp -s - "$DW/root.der" && ok "it serves /auster.crt, the root" ||
  bad "/auster.crt is not the root"
n=$(reqs)
for p in /v1/models /props /health /pair /trusted /auster/v1/whoami /_app/x.js /sw.js; do
  same "$(st tl "$p" -H "Authorization: Bearer $A")" 404 "the trust listener serves nothing of the API: $p"
done
same "$(st tl /pair -X POST -H 'Content-Type: application/json' -d "{\"code\":\"$pc\"}")" 405 "nor POST /pair"
same "$(st tl /v1/chat/completions -X POST -H "Authorization: Bearer $A" -d '{}')" 405 "nor POST /v1/chat/completions"
same "$(reqs)" "$n" "and the stub engine sees none of them"

# No HSTS, no permissive CORS
st dc /health > /dev/null; st "$C" -sS "http://127.0.0.1:$LP/health" > /dev/null
k=$(grep -ci '^HTTP/' "$H")
[ "$k" -ge 30 ] && ok "$k responses from the three listeners collected" || bad "only $k responses collected"
same "$(grep -ci '^strict-transport-security:' "$H")" 0 "none carries Strict-Transport-Security"
same "$(grep -ci '^access-control-allow-origin:' "$H")" 0 "none carries Access-Control-Allow-Origin"
done_
