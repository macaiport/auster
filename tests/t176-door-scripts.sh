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
# - The trust page on an iPhone and an iPad, the iPad whose Safari calls itself a Mac included (docs/plans/phone-app.md,
#   section 8, change 1): its first words, before any state's, are "Get the Auster app", linked to the app's page in
#   the App Store, the address typed here, the one at Apple's on the page; shown in each of its eight states, with the
#   steps in Settings folded under "Without the app" and Safari not asked for. On a Mac and an Android phone, in each
#   state, no link to the app, the steps open and Safari asked for, as before. Every element the script reaches is on
#   the page once.
# - In a Mac's own WebKit (tests/webkit.js; docs/plans/phone-app.md, section 11): the pages' style, as served, gives
#   words of 17 px, code and the small print of 15 px and sides of 17 px, as before the words followed an iPhone's or
#   iPad's text size; and the question door/history.js asks of the browser before it does the same for its lines is
#   answered no. A Mac's WebKit knows the device's text by name, at 13 px, so each asks for more than that name.
# - The pairing page: with FxiOS it posts nothing, and says to get Auster AI from the App Store and scan the code
#   with it, before it says to make Safari the default; with Safari's user agent it clears the code from the address,
#   posts it as JSON to /pair, and goes to the chat page. On a device paired for someone else it says so, of the
#   device, since the Auster app shows this page too, and posts again only once its button is pressed. Its question
#   says that the conversations kept on the device are removed, and they are (docs/plans/app-store.md, AS15; history.md,
#   section 10a, F1): on the yes the page posts the Mac's check, and once the Mac says it would pair, every database
#   there is but the script's notes, then the notes, AusterHistory, then a look again that finds nothing, then the
#   page's settings and the tab's; only then the replace, and the chat page. Not for a first pairing; not when the Mac
#   refuses the check, which clears nothing; not when it answers that the device is already the code's account's, when
#   the pairing is posted with no check; and when a door that knows no check answers that it paired, cleared after it,
#   as v0.2.0 was. When the replace is refused after the clearing, no chat page, words that say what was removed, and
#   no account written; the words for a Mac it cannot reach when it cannot; the busy words for a refusal as busy, since the code is still good; and a replace with no
#   answer once cleared does not say it wasn't paired, since the Mac may pair it late. The script names no database. It keeps the account the Mac names, once paired, and sends it
#   with the next code: the one way the Mac learns, of a device that was revoked, that what it keeps is another person's.
# - No step waits for ever: one timer of 15 s from the yes, started again at each answer; a deletion, a listing or the
#   check with no answer stops the clearing with its words and no button, no pairing posted and the settings (whose it
#   was) kept, and a deletion that answers after that goes no further. A deletion another window holds waits past its
#   timer, with its words, and goes on, its timer started again. A database still listed when the device is looked at
#   again, or a look that fails, stops the page as a failed deletion does, and its Try again starts from the check.
# - Which way it is, the Mac says (docs/plans/history.md, HD18): a shared device and a person's code, the words for
#   making it that person's own, no check and nothing cleared; a person's device and the household's code, the words for
#   making it shared; person to person, a device the Mac no longer knows (`gone`), and a Mac that says nothing, v0.2.0's
#   words; each of these is checked and cleared. A database that cannot be deleted stops the page with its words and a
#   button that tries again, the notes and the settings kept and no pairing posted; the button starts again from the
#   check. A number in the pairing's answer is shown for two seconds, then the chat page; one that is not four digits is
#   not shown.
# Mutants: T176a (the session cached at load), T176b (the not-Safari branch left out), T176c (the pairing page posting
# whatever the browser), T176d (the device paired for another person without being asked), T176e (nothing cleared),
# T176f (no check: cleared before the Mac said it would pair), T176g (the pairing posted whether or not the clearing
# finished), T176h (the databases kept), T176i (the question without its sentence about the conversations), T176j (the
# account it was paired for not sent), T176k (the settings cleared once paired, and whose it is gone with them), T176l
# (kept on any `from` but household), T176m (the notes deleted first), T176n (a clearing that failed going on), T176o
# (the number not shown), T176p to T176w (the link to the app left out on an iPhone or iPad in one state each: checking,
# trusted, untrusted, noname, nosession, nosession-trusted, notsafari, standalone), T176x (another app's address), T176y
# (the pairing page's old words, which name Safari alone), T176z (the fold left out of the page, so that the script
# stops at it), T176aa (the clearing after the pairing), T176ab (the settings cleared first), T176ac (no time limit),
# T176ad (no look again), T176ae (a deletion another window holds stopped by the 15 s), T176af (going on on any 200
# to the check), T176ag (an answer after the 15 s not ignored), T176ah (the stall's words once cleared saying it wasn't
# paired), T176ai (busy once cleared given the words for a code run out), T176aj (a post that fails leaving the timer
# running).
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

WK() { CFFIXED_USER_HOME="$HOME" /usr/bin/osascript -l JavaScript "$TESTS/webkit.js" "$1" 2>&1; }
/usr/bin/perl -0ne 'print "<!doctype html><meta charset=\"utf-8\">$1" if /(<style>.*?<\/style>)/s' "$DW/pair.html" > "$DW/style.html"
cat >> "$DW/style.html" <<'PAGE'
<p id="when">x</p><p><code>x</code></p><div class="ios">x</div>
<script>onload = function () {
  function s(q, p) { return getComputedStyle(document.querySelector(q))[p]; }
  document.title = "R:" + [s("body", "fontSize"), s("body", "paddingLeft"), s("code", "fontSize"), s("#when", "fontSize"),
    s(".ios", "paddingLeft")].join(" ");
};</script>
PAGE
same "$(WK "$DW/style.html")" "17px 17px 15px 15px 17px" \
  "in a Mac's own WebKit the pages' words are 17 px, code and the small print 15 px, the sides 17 px: nothing follows a text size there"
asks=$(/usr/bin/perl -ne "print \$1 if /W\.CSS\.supports\('([^']*)'\)/" "$ROOT/door/history.js")
printf '<!doctype html><script>onload = function () { document.title = "R:" + CSS.supports("%s"); };</script>' "$asks" > "$DW/asks.html"
[ -n "$asks" ] && same "$(WK "$DW/asks.html")" false "  ...and what the history script asks, whether it is on an iPhone or iPad, is answered no" ||
  bad "the history script asks nothing of the browser"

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

# The trust page on an iPhone and an iPad, the iPad's Safari that calls itself a Mac included (docs/plans/phone-app.md,
# section 8, change 1): the link to the app first, in every state; other devices see the page as before
STORE='https://apps.apple.com/app/id6848868374'
tr '\n' ' ' < "$DW/start.html" > "$DW/start.flat"
same "$(sed 's/.*<h1>Auster<\/h1> *//; s/<p id="s-checking">.*//; s/ *$//' "$DW/start.flat")" \
  "<p id=\"app\" hidden><b><a href=\"$STORE\">Get the Auster app</a></b>. Open it and point it at the code on the Mac's screen.</p>" \
  "the trust page's first words, before any state's, link to the app's page in the App Store, and say what to do after"
same "$(grep -o 'https://apps\.apple\.com[^"]*' "$DW/start.flat" | tr '\n' ' ')" "$STORE " "  ...the one address at Apple's on the page"
same "$(sed 's/.*<section id="s-untrusted" hidden>//; s/<\/section>.*//' "$DW/start.flat" |
  sed -E 's/^(<details id="fold" open><summary id="without" hidden>Without the app<\/summary>) .*<ol>.*(<\/details>)$/\1 <ol> \2/')" \
  '<details id="fold" open><summary id="without" hidden>Without the app</summary> <ol> </details>' \
  "  ...the steps in Settings inside a fold whose label is \"Without the app\""
miss=
for id in app safari fold without when profile crt chat-trusted chat-nosession-trusted checking trusted untrusted noname nosession \
  nosession-trusted notsafari standalone; do
  case $id in app|safari|fold|without|when|profile|crt|chat-*) ;; *) id=s-$id ;; esac
  [ "$(grep -o " id=\"$id\"" "$DW/start.flat" | wc -l | tr -d ' ')" = 1 ] || miss="$miss $id"
done
same "$miss" "" "  ...and every element the script reaches is on the page once"
IPHONE='Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1'
IPAD='Mozilla/5.0 (iPad; CPU OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1'
MACUA='Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15'
ANDROID='Mozilla/5.0 (Linux; Android 15; Pixel 9) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/150.0.0.0 Mobile Safari/537.36'
for d in "an iPhone|5|$IPHONE" "an iPad|5|$IPAD" "an iPad whose Safari calls itself a Mac|5|$MACUA" "a Mac|0|$MACUA" \
  "an Android phone|5|$ANDROID"; do
  name=${d%%|*} touch=${d#*|}; touch=${touch%%|*} ua=${d#*|*|}
  case $name in
  *iP*) want='app shown|safari hidden|fold folded Without the app' say='the app first, the steps folded, Safari not asked for' ;;
  *) want='app hidden|safari shown|fold open -' say='as before: no app, the steps open, Safari asked for' ;;
  esac
  for st in "checking|$S|wait" "untrusted|$S|1/0" "trusted|$S|1/1" "noname|$S|0/0" "nosession|-|0/0" "nosession-trusted|-|0/1" \
    "notsafari|$S|wait|DuckDuckGo/7" "standalone|$S|standalone"; do
    IFS='|' read -r state sess ans extra <<< "$st"
    JS trust-at "$DW/trust.js" "$DW/cfg.json" "$ua${extra:+ $extra}" "$touch" "$sess" "$ans" > "$DW/a"
    same "$(grep -E '^(shown|app|safari|fold) ' "$DW/a" | tr '\n' '|')" "shown $state|$want|" "on $name, $state: $say"
  done
done

# The pairing page
code=$($O rand -hex 16)
JS pair "$DW/pair.js" 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) FxiOS/150.0 Mobile/15E148 Safari/605.1.15' "#$code" > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p")" 0 "the pairing page with FxiOS posts nothing"
same "$(grep '^msg ' "$DW/p")" "msg This browser can't keep a pairing with this Mac. Get Auster AI from the App Store and scan the code on the Mac's screen with it. Or make Safari this device's default browser in Settings, then scan the code again." \
  "and says why, naming the Auster app first"
grep -q '^replaceState /pair$' "$DW/p" && ok "the code is cleared from the address" || bad "the code stays in the address"
JS pair "$DW/pair.js" 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Mobile/15E148 Safari/604.1' "#$code" > "$DW/p"
same "$(grep '^fetch ' "$DW/p")" "fetch POST /pair {\"code\":\"$code\",\"touch\":true}" "with Safari's user agent it posts the code as JSON"
grep -q '^replaceState /pair$' "$DW/p" && ok "having cleared it from the address" || bad "the code stays in the address"
grep -q '^replace /$' "$DW/p" && ok "and goes to the chat page once paired" || bad "it does not go to the chat page"
same "$(grep -cE '^(storage|delete) ' "$DW/p")" 0 "clearing nothing"
same "$(grep '^keep ' "$DW/p")" "keep auster.account anew" "and keeps the account it is paired for"
IOS='Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148'
B="{\"code\":\"$code\",\"touch\":true" STALL="This device couldn't finish removing what it kept, so it wasn't paired. Close Auster and open it again, or in a browser close every page of it, then scan the code again, or ask whoever runs the Mac for a new one."
GONE="What this device kept was removed, but the code ran out or was used. Ask whoever runs the Mac for a new code."
STOP="Some of what this device kept could not be removed. Close Auster's other windows on this device, then try again."
JS pair "$DW/pair.js" "$IOS" "#$code" other-account > "$DW/p"
same "$(sed -n '/^msg /,$d;/^fetch /p' "$DW/p")" "fetch POST /pair $B}" "refused as another person's, it posts nothing more by itself"
grep -q '^msg This device was last paired with this Mac for someone else\. ' "$DW/p" && ok "says it of the device" || bad "its words are [$(grep '^msg' "$DW/p")]"
grep -q '^msg .* Any pairing it has now ends, and the conversations kept on this device are removed\.$' "$DW/p" &&
  ok "its question says what is removed" || bad "its question is [$(grep -m 1 '^msg' "$DW/p")]"
# On the yes (docs/plans/history.md, section 10a, F1): the Mac's check, the clearing, the look again, the settings, and
# only then the pairing. Two is held open by another window, and while it is held every timer set so far fires
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep -E '^(fetch|listed|storage|session|delete|blocked|keep|replace) ')" "fetch POST /pair $B,\"replace\":true,\"check\":true}
listed AusterHistory,One,Two
delete One
delete Two
blocked Close Auster's other windows on this device to go on.
delete AusterHistory
listed -
storage cleared
session cleared
fetch POST /pair $B,\"replace\":true}
keep auster.account anew
replace /" "once its button is pressed: the Mac's check, then all that was kept cleared, the notes, a look again, then the settings, and then the pairing and the chat page"
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep -cE '^timer 15000$') $(grep -cE '^timer ' "$DW/p")" "8 8" \
  "  ...one timer of 15 s from the yes, started again at each answer"
grep -qF "$STALL" "$DW/p" && bad "  ...and the deletion another window held stopped it" || ok "  ...and the deletion another window held waited past them"
same "$(sed -n '/^blocked /,/^delete AusterHistory/p' "$DW/p" | grep -c '^timer 15000$')" 1 "  ...and once it went on, its timer started again"
same "$(grep '^stored ' "$DW/p")" "stored auster.account=anew" "  ...and once paired, whose the device is now is kept"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,used > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p") $(grep -cE '^(listed|storage|session|delete|keep|replace) ' "$DW/p")" "2 0" "a check the Mac refuses, the code having run out: nothing is cleared, and no page is opened"
grep '^msg ' "$DW/p" | tail -n 1 | grep -q '^msg This code was already used' && ok "and its words say why" || bad "its words are [$(grep '^msg' "$DW/p")]"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,already > "$DW/p"
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep -E '^(fetch|listed|storage|session|delete|keep|replace) ')" "fetch POST /pair $B,\"replace\":true,\"check\":true}
fetch POST /pair $B,\"replace\":true}
keep auster.account anew
replace /" "a check answering already the code's account's: the pairing posted with no check, nothing removed, and the chat page"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,paired > "$DW/p"
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep -E '^(fetch|listed|storage|session|delete|keep|replace) ')" "fetch POST /pair $B,\"replace\":true,\"check\":true}
listed AusterHistory,One,Two
delete One
delete Two
delete AusterHistory
listed -
storage cleared
session cleared
keep auster.account anew
replace /" "a check answering paired, from a door that knows no check: cleared after the Mac's yes, as v0.2.0 was, then the chat page"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,-,unknown aold > "$DW/p"
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep -E '^(fetch|storage|keep|replace|end) ' | sed 's/ {.*//')" "fetch POST /pair
storage cleared
fetch POST /pair
end no button" "the code run out in the clearing's own moment: cleared, and not paired"
same "$(tail -n 3 "$DW/p")" "msg $GONE
end no button
stored -" "  ...its words say what was removed and to ask for a new code, and no account is written"
AFTER="What this device kept was removed, but the Mac didn't answer in time. Close Auster, or this page, and open it again: if the chat doesn't open, ask whoever runs the Mac for a new code."
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,-,hang aold > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p") $(grep -cE '^(keep|replace) ' "$DW/p") $(tail -n 3 "$DW/p" | tr '\n' '|')" \
  "3 0 msg $AFTER|end no button|stored -|" "the pairing with no answer once cleared: words that do not say it wasn't paired, since the Mac may pair it late"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,-,busy aold > "$DW/p"
same "$(tail -n 3 "$DW/p" | tr '\n' '|')" "msg Too many tries from this device. Wait a minute, then scan again.|end no button|stored -|" \
  "the pairing refused as busy once cleared: the busy words, since the code is still good"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,-,down aold > "$DW/p"
same "$(grep -cE '^(keep|replace) ' "$DW/p") $(tail -n 3 "$DW/p" | tr '\n' '|')" "0 msg This device couldn't reach the Mac. Scan the code again.|end no button|stored -|" \
  "the pairing that cannot reach the Mac once cleared: its words, no chat page, and no account written"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account aold > "$DW/p"
same "$(grep '^fetch ' "$DW/p")" "fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"was\":\"aold\"}
fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"was\":\"aold\",\"replace\":true,\"check\":true}
fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"was\":\"aold\",\"replace\":true}" "a device paired before says for whom, each time"
# No step waits for ever: a deletion, a listing or the check with no answer stops the clearing within 15 s, nothing
# paired, and whatever answers after that is ignored
for h in hang:One hang:list hang:look late:One; do
  JS pair "$DW/pair.js" "$IOS" "#$code" other-account aold - "$h" > "$DW/p"
  same "$(grep -c '^fetch ' "$DW/p") $(grep -cE '^(storage|session|keep|replace) ' "$DW/p")" "2 0" "$h, no answer in time: no pairing posted, and the settings not cleared"
  same "$(tail -n 3 "$DW/p")" "msg $STALL
end no button
stored auster.account=aold" "  ...once its 15 s are up, its words and no button, and whose the device was kept"
done
same "$(sed -n '/^late /,$p' "$DW/p" | grep -cE '^(delete|listed|fetch) ')" 0 "  ...and the deletion that answered late went no further"
JS pair "$DW/pair.js" "$IOS" "#$code" other-account,hang aold > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p") $(grep -cE '^(listed|storage|delete|keep|replace) ' "$DW/p") $(tail -n 3 "$DW/p" | tr '\n' '|')" \
  "2 0 msg $STALL|end no button|stored auster.account=aold|" "the check with no answer: nothing removed, and the same words"
# A database still there when the device is looked at again, or a look that fails: stopped as a failed deletion is
for w in stuck:Two/Two fail:look/failed; do
  h=${w%/*}
  JS pair "$DW/pair.js" "$IOS" "#$code" other-account aold - "$h" > "$DW/p"
  same "$(sed -n '/^button shown/,/^button Try again/p' "$DW/p" | grep -E '^(fetch|listed|storage|session|replace|msg) ' | sed 's/ {.*//')" "fetch POST /pair
listed AusterHistory,One,Two
listed ${w#*/}
msg $STOP" "$h: the page stops, the settings kept, and posts no pairing"
  same "$(sed -n '/^button Try again/,$p' "$DW/p" | grep -E '^(fetch|listed|keep|replace) ')" "fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"was\":\"aold\",\"replace\":true,\"check\":true}
listed -
listed -
fetch POST /pair {\"code\":\"$code\",\"touch\":true,\"was\":\"aold\",\"replace\":true}
keep auster.account anew
replace /" "  ...and its Try again starts from the Mac's check"
done
# Which way it is, from the Mac's answer (docs/plans/history.md, section 5 and HD18)
OLD="This device was last paired with this Mac for someone else. Pair it for the person this code is for instead? Any pairing it has now ends, and the conversations kept on this device are removed."
after() { sed -n '/^button shown/,$p' "$DW/p" | grep -E "^($1) " | sed 's/ {.*//'; }
JS pair "$DW/pair.js" "$IOS" "#$code" other-account/household/person > "$DW/p"
same "$(grep -m 1 '^msg ' "$DW/p")" "msg This device is shared now. Make it this person's own? Every conversation on it will then be kept on the Mac as theirs, where whoever runs the Mac can read them. The pairing it has now ends." \
  "a shared device and a person's code: the words for making it that person's own"
same "$(sed -n '/^button shown/,$p' "$DW/p" | grep -E '^(fetch|listed|storage|delete|keep|replace) ')" "fetch POST /pair $B,\"replace\":true}
keep auster.account anew
replace /" "  ...and once its button is pressed it is paired with no check and nothing cleared"
for w in "person/household:Make this a shared device? Any pairing it has now ends, and the conversations kept on this device are removed. Those already carried stay with their owner's other devices." \
  "person/person:$OLD" "gone/person:$OLD" "gone/household:$OLD"; do
  JS pair "$DW/pair.js" "$IOS" "#$code" "other-account/${w%%:*}" > "$DW/p"
  same "$(grep -m 1 '^msg ' "$DW/p")" "msg ${w#*:}" "from ${w%%:*}: its words"
  same "$(after 'fetch|storage|delete|keep|replace' | tr '\n' ',')" "fetch POST /pair,delete One,delete Two,delete AusterHistory,storage cleared,fetch POST /pair,keep auster.account anew,replace /," \
    "  ...and the Mac's check, then all that was kept cleared, the notes, then the settings, before the pairing and the chat page"
done
JS pair "$DW/pair.js" "$IOS" "#$code" other-account/person/person - - One > "$DW/p"
same "$(sed -n '/^button shown/,/^button Try again/p' "$DW/p" | grep -E '^(fetch|listed|storage|delete|failed|keep|replace|msg) ' | sed 's/ {.*//')" "fetch POST /pair
listed AusterHistory,One,Two
delete One
failed One
msg $STOP" \
  "a database that could not be deleted: the page stops there and says so, the notes and the settings kept and no pairing posted"
grep -q '^button Try again$' "$DW/p" && ok "  ...with a button that tries again" || bad "  ...no button: [$(grep '^button' "$DW/p")]"
same "$(sed -n '/^button Try again/,$p' "$DW/p" | grep -E '^(fetch|listed|storage|delete|failed|keep|replace) ')" "fetch POST /pair $B,\"replace\":true,\"check\":true}
listed AusterHistory,One,Two
delete One
delete Two
delete AusterHistory
listed -
storage cleared
fetch POST /pair $B,\"replace\":true}
keep auster.account anew
replace /" "  ...which starts again from the Mac's check, clears it all, the notes, a look again, then the settings last, and goes on to the chat page"
# The number in the pairing's answer (history.md, section 6)
JS pair "$DW/pair.js" "$IOS" "#$code" '' - 4719 > "$DW/p"
same "$(grep -E '^(timer|msg|replace) ' "$DW/p")" "timer 2000
msg Paired. Number for the Mac: 4 7 1 9
replace /" "a number in the answer is shown for two seconds, then the chat page"
JS pair "$DW/pair.js" "$IOS" "#$code" '' - 47190 > "$DW/p"
same "$(grep -E '^(timer|replace) ' "$DW/p")" "replace /" "  ...and one that is not four digits is not shown"
grep -qi 'llama' "$DW/pair.js" && bad "the script names the engine's database" || ok "the script names no database"
JS pair "$DW/pair.js" 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2 Safari/605.1.15' "#nothex" > "$DW/p"
same "$(grep -c '^fetch ' "$DW/p")" 0 "a link with no code posts nothing"
done_
