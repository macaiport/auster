# T286, the server check's fifth outcome, tells (docs/plans/reuse-window.md, section 4, RW3), with the install's stand-ins: the
# stand-in front door cleans a chat's answer as the real one does (tests/stubs/curl, door_answer), and under door_set tells
# passes it uncleaned, as an old or broken front door might, its stub engine's answer carrying prompt_n and prompt_ms.
# - With the stand-in cleaning, as every other fixture: `auster restart` passes, as today.
# - Uncleaned, after a switch (`auster people 2`): exit 4, RW3's words, naming `auster rollback` and asking for no
#   report, not that the server did not answer; no speed written.
# - `auster start` (au_checked): RW3's words and the report asked for, without its `auster status` line; the check ends
#   long before its limit, no speed written, jobs/previous/ and keys/ left for `auster rollback`; the request with no
#   credential still sent and the engine's own port still tried: the open checks ran.
# - au_server_check called directly: tells, with no speed; and a front door both open and uncleaned is stopped as open.
# - A first install: exit 4, RW3's words and the report asked for, not that the jobs keep trying; removal named.
# Mutants: tests/mutants/T286a (the check not looking), T286b (the look after what a pass does), T286c (au_unanswered's old
# words for it).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
engine_up
TELLS="The server answered, but its answer still says how much of the question the engine had kept, which one person's devices must not see of another's. The front door did not take that out."
REPORT="$TELLS Please report this: \`auster report\`."
speed() { sed -n 5p "$DATA/builds/$IR/serving" | cut -f6; }
NAME=$(sed -n 's/^name	//p' "$DATA/door/start") HP=$(awk -F'\t' '$1 == "https" { print $2 }' "$DATA/door/ports")
CH=https://$NAME:$HP/v1/chat/completions
since() { # N -> the stub curl's requests from the Nth on: `METHOD URL credential|none` a line
  local d
  for d in "$STUB_CURL_DIR"/requests/*; do
    [ -d "$d" ] || continue
    printf '%s %s %s\n' "$(cat "$d/method")" "$(cat "$d/url")" "$(grep -qi '^authorization:' "$d/headers" && echo credential || echo none)"
  done | tail -n +"$1"
}
nreq() { ls "$STUB_CURL_DIR/requests" 2>/dev/null | wc -l | tr -d ' '; }

# --- the stand-in cleaning, as every fixture
auster restart
same "$RC" 0 "the stand-in front door cleaning: auster restart passes"
outsays "The server answered through its front door, at 36.9 tokens a second" "  ...as today"

# --- after a switch
door_set tells
ANSWERS=$'yes\n' auster people 2
same "$RC" 4 "the stand-in passing an answer uncleaned: a switch ends with exit 4"
outsays "$TELLS" "  ...with RW3's words"
outsays "Nothing switches back by itself: \`auster rollback\` goes back to what it served before, with no download." "  ...naming auster rollback"
says_not "Please report this" "  ...asking for no report, since rollback is the way on"
says_not "did not answer its check" "  ...and not that the server did not answer"
same "$(speed)" 0 "  ...no speed written"

# --- auster start
mkdir -p "$DATA/jobs/previous" "$DATA/keys"; echo kept > "$DATA/jobs/previous/marker"; echo kept > "$DATA/keys/marker"
auster stop
n=$(( $(nreq) + 1 )) t=$SECONDS
AU_SERVER_CHECK_SECS=90 auster start
t=$((SECONDS - t))
same "$RC" 4 "auster start, uncleaned: exit 4"
outsays "$REPORT" "  ...RW3's words, and a report asked for"
says_not "says how the engine's last start went" "  ...without its auster status line"
[ "$t" -lt 30 ] && ok "  ...in $t s, not the check's 90" || bad "  ...after $t s"
same "$(speed)" 0 "  ...no speed written"
[ -f "$DATA/jobs/previous/marker" ] && [ -f "$DATA/keys/marker" ] && ok "  ...jobs/previous and keys stay" || bad "  ...jobs/previous or keys deleted"
since "$n" > "$W/sent"
grep -qx "POST $CH none" "$W/sent" && ok "  ...the request with no credential was sent" || bad "  ...no request with no credential: $(cat "$W/sent")"
grep -q "^GET http://[0-9.]*:[0-9]*/health none\$" "$W/sent" && ok "  ...and the engine's own port tried" || bad "  ...the engine's port not tried: $(cat "$W/sent")"
[ -e "$DATA/builds/stopped" ] && bad "  ...builds/stopped written" || ok "  ...nothing stopped"

# --- au_server_check itself
f0=$FAILS
(
  . "$ROOT/common/auster"
  HOME=$H au_identity > /dev/null 2>&1
  t0=$(sed -n 's/^time	//p' "$DATA/builds/$IR/start")   # the engine's start in `auster start`
  AU_CHECK_SECS=60   # from it, rather than command-helpers.sh's 15
  au_server_check "$IR" "$t0" 0
  same "$AU_CHECK:$AU_CHECK_SPEED" "tells:" "au_server_check, uncleaned: tells, with no speed ($AU_CHECK_WHY)"
  for f in "$STUB_ENGINE_DIR"/doors/[0-9]*; do sed 's/^open=.*/open=1/' "$f" > "$f.new" && mv "$f.new" "$f"; done
  au_server_check "$IR" "$t0" 0
  same "$AU_CHECK" open "  ...a front door both open and uncleaned: open"
  same "$(cut -f2 "$DATA/builds/stopped" 2>/dev/null)" open "  ...and stopped"
  [ "$FAILS" = "$f0" ]
) || FAILS=$((FAILS + 1))
door_set ok
auster start
same "$RC:$(speed)" "0:36.9" "the stand-in cleaning again: auster start passes, its speed written"
[ -e "$DATA/jobs/previous" ] && bad "  ...jobs/previous is left" || ok "  ...jobs/previous deleted, as a pass does"

# --- a first install
ANSWERS=$'yes\nyes\n' auster remove
same "$RC" 0 "auster remove, everything deleted"
door_set tells
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 4 "a first install, uncleaned: exit 4"
says "$REPORT" "  ...RW3's words, and a report asked for"
says_not "so they keep trying" "  ...not that its jobs keep trying"
says "No device is paired yet, and the install is not finished" "  ...no device paired"
says "remove it with:" "  ...and removal named"
door_set ok
done_
