# T176: the trust page's and the pairing page's scripts (docs/plans/front-door.md, section 15, "The trust page's
# script"), as the committed front door serves them, run under osascript -l JavaScript with the stand-ins of
# tests/door-js.js.
# - The scripts in the pages served at /start and /pair are door/trust.js and door/pair.js byte for byte, and the
#   trust page's settings name the Mac and its two ports.
# - The trust page: loaded with session S it probes /ping by the Mac's name and /trusted?s=S; while waiting it shows
#   the time of its last check; untrusted, it links the profile and the root; with the hash changed to T and no
#   hashchange fired, its next timed probe carries T; trusted, it links the chat page; with hashchange fired, a probe
#   with U comes at once. With a user agent holding FxiOS or CriOS it shows the not-Safari words, probes nothing and
#   makes no link to the profile.
# - The pairing page: with FxiOS it posts nothing; with Safari's user agent it clears the code from the address,
#   posts it as JSON to /pair, and goes to the chat page. On a device paired for someone else it says so, of the
#   device, since the Auster app shows this page too, and posts again with replace only once its button is pressed.
#   Its question says that the conversations kept on the device are removed, and they are (docs/plans/app-store.md,
#   AS15): every database there is and the page's settings, once the Mac has answered the replace and before the chat
#   page; not for a first pairing, and not when the Mac refuses the replace. The script names no database. It keeps the
#   account the Mac names, after the clearing, and sends it with the next code: the one way the Mac learns, of a device
#   that was revoked, that what it keeps is another person's.
# Mutants: T176a (the session cached at load), T176b (the not-Safari branch left out), T176c (the pairing page posting
# whatever the browser), T176d (the device paired for another person without being asked), T176e (nothing cleared),
# T176f (cleared before the post), T176g (the chat page opened before the databases are gone), T176h (the databases
# kept), T176i (the question without its sentence about the conversations), T176j (the account it was paired for not
# sent), T176k (the account kept before the clearing, and gone with it).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
JS() { /usr/bin/osascript -l JavaScript "$TESTS/door-js.js" "$@" 2>&1; }
S=Ab3_dE-fGh1 T=Tt0_tT-tTt2 U=Uu9-uU_uUu3

# The scripts as served
dc_trust_page /start > "$DW/start.html"
/usr/bin/perl -0ne 'print $1 if /<script>(?!window\.AUSTER)(.*?)<\/script>/s' "$DW/start.html" > "$DW/trust.js"
/usr/bin/perl -0ne 'print $1 if /<script>window\.AUSTER = (.*?);<\/script>/s' "$DW/start.html" > "$DW/cfg.json"
cmp -s "$DW/trust.js" "$ROOT/door/trust.js" && ok "the script served at /start is door/trust.js byte for byte" ||
  bad "the script served at /start is not door/trust.js"
same "$(cat "$DW/cfg.json")" "{\"httpsPort\":$HP,\"name\":\"$DNAME\",\"trustPort\":$TP}" "its settings name the Mac and its two ports"
dc /pair > "$DW/pair.html"
/usr/bin/perl -0ne 'print $1 if /<script>(.*?)<\/script>/s' "$DW/pair.html" > "$DW/pair.js"
cmp -s "$DW/pair.js" "$ROOT/door/pair.js" && ok "the script served at /pair is door/pair.js byte for byte" ||
  bad "the script served at /pair is not door/pair.js"

# The trust page, in Safari
JS trust "$DW/trust.js" "$DW/cfg.json" > "$DW/t"
probes=$(grep '^probe ' "$DW/t")
same "$(echo "$probes" | sed -n 1,2p)" "probe http://$DNAME:$TP/ping?n=1
probe https://$DNAME:$HP/trusted?s=$S&n=1" "loaded with session S, it probes /ping by the Mac's name and /trusted?s=S"
grep -q '^timer 3000$' "$DW/t" && ok "and checks again every 3 s" || bad "no timer of 3 s"
grep -Eq '^when Last checked at [0-9]{2}:[0-9]{2}:[0-9]{2}\.$' "$DW/t" && ok "while waiting it shows the time of its last check" ||
  bad "no time of the last check: $(grep '^when' "$DW/t")"
same "$(grep '^shown ' "$DW/t" | sed -n 1p)" "shown untrusted" "the Mac's name answering and /trusted not: untrusted"
grep -q '^href profile /auster.mobileconfig$' "$DW/t" && grep -q '^href crt /auster.crt$' "$DW/t" &&
  ok "which links the profile and the root" || bad "untrusted, it does not link the profile and the root"
same "$(echo "$probes" | sed -n 4p)" "probe https://$DNAME:$HP/trusted?s=$T&n=2" \
  "the hash changed to T with no hashchange: its next timed probe carries T"
same "$(grep '^shown ' "$DW/t" | sed -n 2p)" "shown trusted" "both answering: trusted"
grep -q "^href chat-trusted https://$DNAME:$HP/$" "$DW/t" && ok "which links the chat page" || bad "trusted, no link to the chat page"
same "$(echo "$probes" | sed -n 6p)" "probe https://$DNAME:$HP/trusted?s=$U&n=3" "hashchange fired: a probe with U at once"
same "$(echo "$probes" | wc -l | tr -d ' ')" 6 "and no other probe"

# The trust page, in another browser
for ua in 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) FxiOS/150.0 Mobile/15E148 Safari/605.1.15' \
  'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/150.0.0.0 Mobile/15E148 Safari/604.1'; do
  b=$(echo "$ua" | grep -o 'FxiOS\|CriOS')
  JS trust-ua "$DW/trust.js" "$DW/cfg.json" "$ua" > "$DW/u"
  same "$(grep '^shown ' "$DW/u")" "shown notsafari" "with $b it shows the not-Safari words"
  same "$(grep -c '^probe ' "$DW/u")" 0 "and probes nothing"
  grep -q '^href profile' "$DW/u" && bad "and links the profile" || ok "and makes no link to the profile"
done

# The pairing page
code=$($O rand -hex 16)
JS pair "$DW/pair.js" 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) FxiOS/150.0 Mobile/15E148 Safari/605.1.15' "#$code" > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p")" 0 "the pairing page with FxiOS posts nothing"
grep -q "^msg This browser can't keep a pairing" "$DW/p" && ok "and says why" || bad "its words are [$(grep '^msg' "$DW/p")]"
grep -q '^replaceState /pair$' "$DW/p" && ok "the code is cleared from the address" || bad "the code stays in the address"
JS pair "$DW/pair.js" 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1' "#$code" > "$DW/p"
same "$(grep '^fetch ' "$DW/p")" "fetch POST /pair {\"code\":\"$code\",\"touch\":true}" "with Safari's user agent it posts the code as JSON"
grep -q '^replaceState /pair$' "$DW/p" && ok "having cleared it from the address" || bad "the code stays in the address"
grep -q '^replace /$' "$DW/p" && ok "and goes to the chat page once paired" || bad "it does not go to the chat page"
same "$(grep -cE '^(storage|delete) ' "$DW/p")" 0 "clearing nothing"
same "$(grep '^keep ' "$DW/p")" "keep auster.account anew" "and keeps the account it is paired for"
JS pair "$DW/pair.js" 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148' "#$code" other-account > "$DW/p"
same "$(sed -n '/^msg /,$d;/^fetch /p' "$DW/p")" "fetch POST /pair {\"code\":\"$code\",\"touch\":true}" "refused as another person's, it posts nothing more by itself"
grep -q '^msg This device was last paired with this Mac for someone else\. ' "$DW/p" && ok "says it of the device" || bad "its words are [$(grep '^msg' "$DW/p")]"
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep '^fetch ')" "fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"replace\":true}" "and replaces the pairing once its button is pressed"
grep -q '^msg .* Any pairing it has now ends, and the conversations kept on this device are removed\.$' "$DW/p" &&
  ok "its question says what is removed" || bad "its question is [$(grep -m 1 '^msg' "$DW/p")]"
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep -E '^(fetch|storage|delete|blocked|keep|replace) ' | sed 's/ {.*//')" "fetch POST /pair
storage cleared
delete One
delete Two
blocked Close Auster's other windows on this device to go on.
keep auster.account anew
replace /" "then clears all that was kept, after the Mac's answer and before the chat page"
JS pair "$DW/pair.js" 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148' "#$code" other-account,used > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p") $(grep -cE '^(storage|delete|keep|replace) ' "$DW/p")" "2 0" "a code that has run out by then: nothing is cleared, and no page is opened"
grep '^msg ' "$DW/p" | tail -n 1 | grep -q '^msg This code was already used' && ok "and its words say why" || bad "its words are [$(grep '^msg' "$DW/p")]"
JS pair "$DW/pair.js" 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148' "#$code" other-account aold > "$DW/p"
same "$(grep '^fetch ' "$DW/p")" "fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"was\":\"aold\"}
fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"was\":\"aold\",\"replace\":true}" "a device paired before says for whom, each time"
grep -qi 'llama' "$DW/pair.js" && bad "the script names the engine's database" || ok "the script names no database"
JS pair "$DW/pair.js" 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15' "#nothex" > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p")" 0 "a link with no code posts nothing"
done_
