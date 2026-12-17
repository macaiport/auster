# T171: sessions, codes and re-pairing at the front door (docs/plans/front-door.md, section 15), the committed
# front door against the stub engine that listens.
# - Sessions: /trusted with a session that has no record, with an s that is not 11 base64url characters, or with
#   none, answers the image with Cache-Control: no-store, makes no file and marks nothing; a known session is
#   marked trusted.
# - A code used twice or late: a second use gets the "already used" answer; a use after its life is refused as
#   unknown; of two devices posting one code at once, one alone pairs; the first device still works.
# - Re-pairing: a browser with a good cookie that posts a code for the same account makes no device and the code
#   dies unused; one that posts a code for another account is asked first, and after its yes its old device's
#   record is gone and it has one device. A device that was revoked has no cookie the Mac knows: it is asked first all
#   the same when it says it was last paired for another account (docs/plans/app-store.md, AS15), and not when it was for
#   this one. Each answer names the account.
# Mutants: T171a (the session's file made from the request), T171b (an unknown session refused), T171c (the code
# read, not taken by rename), T171d (its end not compared), T171e (a new device for every code, cookie or not),
# T171f (the old device's record kept), T171g (what the device says it was paired for passed over), T171h (asked whoever it
# was paired for).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
files() { find "$DOOR/sessions" -type f | wc -l | tr -d ' '; }
devices() { ls "$DOOR/devices" | wc -l | tr -d ' '; }
post() { # JAR BODY [CURL ARGS] -> status, the answer in JAR.answer
  local j=$1 b=$2; shift 2
  dc /pair -o "$j.answer" -w '%{http_code}' -b "$j" -c "$j" -H 'Content-Type: application/json' "$@" -d "$b"
}
O_HDR="Origin: https://$DNAME:$HP"

# Sessions
n=$(files)
for s in AAAAAAAAAAA 'short' 'AAAAAAAAAA%2F' ''; do
  dc "/trusted?s=$s&n=1" -o "$DW/img" -D "$DW/h" -w '%{http_code} %{content_type}\n' > "$DW/st"
  same "$(cat "$DW/st")" "200 image/gif" "/trusted with s=[$s] answers the image"
  grep -qi '^cache-control: no-store' "$DW/h" && ok "with Cache-Control: no-store" || bad "no Cache-Control: no-store"
done
dc "/trusted" -o /dev/null -w '%{http_code}\n' > "$DW/st"
same "$(cat "$DW/st")" 200 "/trusted with no s answers the image"
same "$(files)" "$n" "and none of them makes a file"
S=$(door_session)
dc_trust "$S" > /dev/null
[ -f "$DOOR/sessions/$S.trusted" ] && ok "a session that auster pair made is marked trusted" || bad "the known session is not marked"
same "$(sed -n 1p "$DOOR/sessions/$S.trusted")" 'auster-record 1' "the mark is a record"

# A code used twice, late, and by two at once
c=$(door_code "$HA" - "$S")
same "$(post "$DW/j1" "{\"code\":\"$c\"}")" 200 "a code is taken once"
cred=$(dc_cred "$DW/j1")
same "$(post "$DW/j2" "{\"code\":\"$c\"}")" 409 "a second use is refused"
case "$(cat "$DW/j2.answer")" in *'"error":"used"'*) ok "with the already-used answer" ;; *) bad "its answer is $(cat "$DW/j2.answer")" ;; esac
same "$(dc_cred "$DW/j2")" "" "and no credential"
same "$(dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $cred")" 200 "the first device still works"
late=$(door_code "$HA" - "$(door_session)" -1)
same "$(post "$DW/j3" "{\"code\":\"$late\"}")" 403 "a code past its end is refused"
case "$(cat "$DW/j3.answer")" in *'"error":"unknown"'*) ok "as unknown" ;; *) bad "its answer is $(cat "$DW/j3.answer")" ;; esac
same "$(post "$DW/j4" "{\"code\":\"$($O rand -hex 16)\"}")" 403 "a code never drawn is refused as unknown"
before=$(devices)
r=$(door_code "$HA" - "$(door_session)")
for i in 1 2 3 4; do post "$DW/r$i" "{\"code\":\"$r\"}" > "$DW/r$i.status" & done
wait
same "$(cat "$DW/r"?.status | grep -c 200)" 1 "of four devices posting one code at once, one pairs"
same "$(devices)" $((before + 1)) "and one device is made"

# Re-pairing, the same account. The front door is started again first: the posts above spent this address's
# pairing allowance (T177), and a new process starts with it whole.
door_down && door_up || { bad "the front door did not start again"; done_; }
O_HDR="Origin: https://$DNAME:$HP"
before=$(devices)
s2=$(door_code "$HA" - "$(door_session)")
same "$(post "$DW/j1" "{\"code\":\"$s2\"}" -H "$O_HDR")" 200 "a paired browser posting a code for its own account goes on"
same "$(devices)" "$before" "and no device is made"
same "$(dc_cred "$DW/j1")" "$cred" "it keeps its credential"
[ ! -e "$DOOR/codes/$(hash_of "$s2")" ] && ok "the code died unused" || bad "the code is still there"
same "$(post "$DW/j5" "{\"code\":\"$s2\"}")" 403 "so it is unknown afterwards"

# Re-pairing, another account
E=$(door_account Ada)
e1=$(door_code "$E" - "$(door_session)")
same "$(post "$DW/j1" "{\"code\":\"$e1\"}" -H "$O_HDR")" 409 "a paired browser posting a code for another account is asked first"
case "$(cat "$DW/j1.answer")" in *'"error":"other-account"'*) ok "with the other-account answer" ;; *) bad "its answer is $(cat "$DW/j1.answer")" ;; esac
[ -f "$DOOR/codes/$(hash_of "$e1")" ] && ok "and the code is not taken" || bad "the code was taken"
same "$(devices)" "$before" "and no device is made"
# the body is made outside $(...): bash 3.2 brace-expands {a,b} in "$(...)", splitting it at the comma
yes="{\"code\":\"$e1\",\"replace\":true}"
same "$(post "$DW/j1" "$yes" -H "$O_HDR")" 200 "after its yes, the code is taken"
new=$(dc_cred "$DW/j1")
[ "$new" != "$cred" ] && [ -n "$new" ] && ok "with a new credential" || bad "the credential did not change"
[ ! -e "$DOOR/devices/$(hash_of "$cred")" ] && ok "the old device's record is gone" || bad "the old device's record is kept"
same "$(devices)" "$before" "the browser has one device"
same "$(sed -n 's/^account	//p' "$DOOR/devices/$(hash_of "$new")" 2> /dev/null)" "$E" "and it is the other account's"
same "$(dc /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $cred")" 401 "the old credential is refused"
grep -q "\"account\":\"$E\"" "$DW/j1.answer" && ok "the answer names the account" || bad "its answer is $(cat "$DW/j1.answer")"

# The same, the device revoked at the Mac first: its cookie says nothing any more
rm "$DOOR/devices/$(hash_of "$new")"
h1=$(door_code "$HA" - "$(door_session)")
was="{\"code\":\"$h1\",\"was\":\"$E\"}" yes="{\"code\":\"$h1\",\"was\":\"$E\",\"replace\":true}"
same "$(post "$DW/j1" "$was" -H "$O_HDR")" 409 "a revoked browser that was another account's is asked first too"
case "$(cat "$DW/j1.answer")" in *'"error":"other-account"'*) ok "with the other-account answer" ;; *) bad "its answer is $(cat "$DW/j1.answer")" ;; esac
[ -f "$DOOR/codes/$(hash_of "$h1")" ] && ok "and the code is not taken" || bad "the code was taken"
same "$(post "$DW/j1" "$yes" -H "$O_HDR")" 200 "after its yes, the code is taken"
same "$(sed -n 's/^account	//p' "$DOOR/devices/$(hash_of "$(dc_cred "$DW/j1")")" 2> /dev/null)" "$HA" "and it is the new account's"
rm "$DOOR/devices/$(hash_of "$(dc_cred "$DW/j1")")"
h2=$(door_code "$HA" - "$(door_session)")
was="{\"code\":\"$h2\",\"was\":\"$HA\"}"
same "$(post "$DW/j1" "$was" -H "$O_HDR")" 200 "a revoked browser that was this account's is paired with no question"
done_
