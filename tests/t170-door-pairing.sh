# T170: pairing, the cookie, labels, and nothing kept in the clear (docs/plans/front-door.md, section 15), the
# committed front door against the stub engine that listens, with the test client.
# - Pairing, happy path: the test client opens the trust step, is marked trusted, posts the pairing code, gets a
#   credential, and a streamed answer arrives over TLS chunk by chunk; an unknown credential gets nothing.
# - The cookie: __Host-auster with Secure, HttpOnly, SameSite=Lax, Path=/ and a Max-Age of 34560000, set again on a
#   request when the device's door/seen is missing or an hour old, and not on the next; auster-local on the loopback
#   listener with HttpOnly, SameSite=Lax and Path=/, without Secure; a credential paired there is good there alone
#   (every server on 127.0.0.1 receives that cookie, RFC 6265 section 8.5).
# - Labels: a User-Agent holding escape sequences gives a label from the fixed list and the time; an admin's label
#   is kept; every label written matches AU_RE_LABEL.
# - Nothing kept in the clear: after pairing and chatting, no code or credential is in any record or log under the
#   data root but door/probe, which holds Auster's own; credentials are there as hashes.
# Mutants: T170a (an unknown credential taken as a device), T170b (the answer flushed only at its end), T170c (no
# Max-Age), T170d (Secure on the loopback cookie), T170e (SameSite=Strict), T170f (the cookie set on every request),
# T170g (the User-Agent stored as the label), T170h (the credential written as is),
# T170i (a loopback credential good on every listener).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
RE_LABEL="^[A-Za-z0-9][A-Za-z0-9 ,:'.-]{0,39}$"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }

# The trust step, then the pairing code
S=$(door_session)
case "$(dc_trust_page /start)" in *'id="s-checking"'*) ok "the trust page is served by the Mac's name" ;; *) bad "no trust page" ;; esac
same "$(dc_trust "$S")" 200 "/trusted answers over TLS, trusting the Mac's root alone"
[ -f "$DOOR/sessions/$S.trusted" ] && ok "the session is marked trusted" || bad "the session is not marked trusted"
code=$(door_code "$HA" - "$S")
J="$DW/jar"
same "$(dc_pair "$code" "$J")" 200 "the pairing code is taken"
cred=$(dc_cred "$J")
[[ $cred =~ ^[0-9a-f]{64}$ ]] && ok "a credential of 256 bits comes back in the cookie" || bad "no credential: [$cred]"
dev=$(sed -n 's/^device	//p' "$DOOR/sessions/$S.paired" 2> /dev/null)
[[ $dev =~ ^d[a-z2-7]{12}$ ]] && ok "the session is marked paired with the new device's id" || bad "no paired mark: [$dev]"
[ -f "$DOOR/devices/$(hash_of "$cred")" ] && ok "the device's record is named by the credential's hash" ||
  bad "no record under the credential's hash"
same "$(sed -n 's/^account	//p' "$DOOR/devices/$(hash_of "$cred")" 2> /dev/null)" "$HA" "the device belongs to the household"

# A streamed answer, chunk by chunk
dc_chat "$cred" > "$DW/chat"
same "$(grep -c 'word[0-9]' "$DW/chat")" 5 "five chunks arrive"
grep -q '\[DONE\]' "$DW/chat" && ok "the answer ends with [DONE]" || bad "no [DONE]"
first=$(grep 'word1 ' "$DW/chat" | cut -d' ' -f1) last=$(grep 'word5 ' "$DW/chat" | cut -d' ' -f1)
if [ -n "$first" ] && [ -n "$last" ] && [ $((last - first)) -ge 500 ]; then ok "the chunks arrive one by one ($((last - first)) ms apart)"
else bad "the chunks arrived together: first at ${first:-?} ms, last at ${last:-?} ms"; fi
n=$(requests_to /v1/chat/completions | wc -l | tr -d ' ')
same "$(dc /v1/chat/completions -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $($O rand -hex 32)" \
  -H 'Content-Type: application/json' -d '{"messages":[]}')" 401 "an unknown credential is refused"
same "$(requests_to /v1/chat/completions | wc -l | tr -d ' ')" "$n" "and the engine sees nothing of it"

# The cookie
dc /pair -o /dev/null -D "$DW/h1" -H 'Content-Type: application/json' -d "{\"code\":\"$(door_code "$HA" - "$(door_session)")\"}"
c1=$(grep -i '^set-cookie:' "$DW/h1" | tr -d '\r')
case "$c1" in
  'set-cookie: __Host-auster='*'; Path=/; Max-Age=34560000; Secure; HttpOnly; SameSite=Lax'|'Set-Cookie: __Host-auster='*'; Path=/; Max-Age=34560000; Secure; HttpOnly; SameSite=Lax')
    ok "the cookie is __Host-auster, Secure, HttpOnly, SameSite=Lax, Path=/, Max-Age 34560000" ;;
  *) bad "the cookie is [$c1]" ;;
esac
cookie() { dc "$1" -o /dev/null -D "$DW/h" -b "__Host-auster=$cred"; grep -ci '^set-cookie:' "$DW/h"; }
same "$(cookie /v1/models)" 0 "a request soon after pairing sets no cookie"
touch -t "$(date -v-2H +%Y%m%d%H%M)" "$DOOR/seen/$dev"
same "$(cookie /v1/models)" 1 "door/seen an hour old: the cookie is set again"
same "$(cookie /v1/models)" 0 "and not on the next request"
rm -f "$DOOR/seen/$dev"
same "$(cookie /v1/models)" 1 "door/seen missing: the cookie is set again"
same "$(sed -n 1p "$DOOR/seen/$dev")" 'auster-record 1' "door/seen is a record"
lc=$(door_code "$HA")
"$C" -sS -o /dev/null -D "$DW/h2" -H 'Content-Type: application/json' -d "{\"code\":\"$lc\"}" "http://127.0.0.1:$LP/pair"
c2=$(grep -i '^set-cookie:' "$DW/h2" | tr -d '\r' | cut -d' ' -f2-)
case "$c2" in
  'auster-local='*'; Path=/; Max-Age=34560000; HttpOnly; SameSite=Lax') ok "the loopback cookie is auster-local, HttpOnly, SameSite=Lax, Path=/, without Secure" ;;
  *) bad "the loopback cookie is [$c2]" ;;
esac
lcred=$(echo "$c2" | sed -n "s/^auster-local=\([0-9a-f]*\);.*/\1/p")
same "$(sed -n "s/^reach	//p" "$DOOR/devices/$(hash_of "$lcred")" 2> /dev/null)" loopback "a device paired on the loopback listener is recorded as reaching it alone"
same "$(sed -n "s/^reach	//p" "$DOOR/devices/$(hash_of "$cred")")" network "a device paired over HTTPS reaches every listener"
same "$(dc_local /v1/models -o /dev/null -w "%{http_code}" -b "auster-local=$lcred")" 200 "the loopback credential is good on the loopback listener"
same "$(dc /v1/models -o /dev/null -w "%{http_code}" -H "Authorization: Bearer $lcred")" 401 "and refused on HTTPS, since every server on 127.0.0.1 receives its cookie"

# Labels
same "$(sed -n 's/^label	//p' "$DOOR/names/$dev")" "A browser, paired $(date '+%-d %B') $(sed -n 's/^label	A browser, paired [0-9]* [A-Za-z]* //p' "$DOOR/names/$dev")" \
  "a device with no label from the admin is labelled by its kind and the time"
S2=$(door_session); c3=$(door_code "$HA" - "$S2")
dc /pair -o /dev/null --http1.1 -A $'Evil\033[2J\007 phone' -H 'Content-Type: application/json' -d "{\"code\":\"$c3\"}" 2> /dev/null
[ ! -f "$DOOR/sessions/$S2.paired" ] && [ -f "$DOOR/codes/$(hash_of "$c3")" ] &&
  ok "a User-Agent holding escape sequences is refused before pairing, and the code is not spent" ||
  bad "a User-Agent holding escape sequences paired, or spent the code"
dc /pair -o /dev/null -A "Evil'; rm -rf / <script>alert(1)</script> phone" -H 'Content-Type: application/json' -d "{\"code\":\"$c3\"}"
d3=$(sed -n 's/^device	//p' "$DOOR/sessions/$S2.paired" 2> /dev/null)
l3=$(sed -n 's/^label	//p' "$DOOR/names/$d3" 2> /dev/null)
case "$l3" in 'A browser, paired '*) ok "a User-Agent of any other text gives the kind and the time: [$l3]" ;; *) bad "its label is [$l3]" ;; esac
S3=$(door_session); c4=$(door_code "$HA" 'Kitchen iPad' "$S3")
dc /pair -o /dev/null -A 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X)' -H 'Content-Type: application/json' -d "{\"code\":\"$c4\"}"
d4=$(sed -n 's/^device	//p' "$DOOR/sessions/$S3.paired" 2> /dev/null)
same "$(sed -n 's/^label	//p' "$DOOR/names/$d4" 2> /dev/null)" 'Kitchen iPad' "the admin's label is kept"
same "$(sed -n 's/^kind	//p' "$DOOR/devices/"* | grep -c '^iPhone$')" 1 "an iPhone's kind comes from its User-Agent"
badl=0
for f in "$DOOR"/names/*; do l=$(sed -n 's/^label	//p' "$f"); [[ $l =~ $RE_LABEL ]] || { badl=1; bad "a label not matching AU_RE_LABEL: [$l]"; }; done
[ "$badl" = 0 ] && ok "every label written matches AU_RE_LABEL"

# Nothing kept in the clear
clear=0
for secret in "$cred" "$code" "$c3" "$c4" "$lc"; do
  if grep -rlF -- "$secret" "$DDATA" > /dev/null 2>&1; then clear=1; bad "a code or credential is in the clear: $(grep -rlF -- "$secret" "$DDATA" | head -1)"; fi
done
[ "$clear" = 0 ] && ok "no code or credential is kept in the clear under the data root"
grep -q "paired: device $dev" "$DDATA/logs/door.log" && ok "the log names the pairing by the device's id" || bad "the log has no pairing"
done_
