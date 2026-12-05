# T131 (docs/plans/app.md, section 4; docs/plans/front-door.md, sections 7 and 15: `auster open`): `auster open`,
# `auster open --app`, and the app's program (app_run, as a double-click runs it). While the front door's loopback
# listener answers /health: each opens exactly http://127.0.0.1:<the old port>/pair#<code> (once, the code only after
# `#`, nothing in a query, no key) and nothing else, exit 0; the code is the household account's, its record in
# door/codes/ under its sha256, good for a minute, and the code itself is in no file under the data root; the plain
# command says so, --app and the app print nothing, and none shows an alert. Not installed (no data root, and a data
# root that is not whole, whose own words would name the home folder's path), not moved to the front door (keys/ still
# there), stopped (builds/stopped, the engine still answering), not-home and no-network (the door job's last start,
# door/start), and not answering (the front door stopped): each opens nothing, makes no code, and exits 1;
# the plain command prints its one fixed sentence and nothing else, and never alerts; --app and the app show it as one
# alert, the sentence passed as the alert's argument and not written into its script, and print nothing. Over SSH
# (SSH_CONNECTION, then SSH_TTY) nothing is opened, no code is made, and the address is given. The app's own alert, with bin/auster
# missing and with one that does not know `open` (exit 2); and with au_identity failing (a home that is not an absolute
# path), `--app` shows one alert and prints nothing.
# A browser already paired making no new device with such a code is the front door's (T171).
# Mutants: tests/mutants/T131a (the home address in place of 127.0.0.1), T131b (open while stopped), T131c (open while
# not-home), T131d (the code put in the query), T131e (the alert from the plain command), T131f (the words printed from the
# app), T131g (the sentence written into the script), T131h (au_ready's own words shown).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
engine_up
URL=http://127.0.0.1:8484/
DOOR=$DATA/door
FAILED="Auster could not open its page. In Terminal, \`auster status\` says why."
S=$DOOR/start
codes() { ls "$DOOR/codes" | wc -l | tr -d ' '; }
mark() { N=$(wc -l < "$STUB_LOG"); : > "$STUB_ALERT_LOG"; }
opens() { tail -n +$((N + 1)) "$STUB_LOG" | grep '^open ' || true; }   # the `open` calls since the mark
alert_is() { # SENTENCE LABEL -> exactly one alert since the mark, its argument SENTENCE, and its script not holding it
  same "$(wc -l < "$STUB_ALERT_LOG" | tr -d ' ')" 1 "$2: one alert"
  same "$(cut -f2- "$STUB_ALERT_LOG")" "$1" "  ...its argument is the sentence"
  cut -f1 "$STUB_ALERT_LOG" | grep -qF -- "$1" && bad "  ...the sentence is written into its script" || ok "  ...and its script does not hold it"
}
quiet() { same "$(cat "$W/out")" "" "$1"; }
refuses() { # LABEL SENTENCE -> the plain command, --app and the app's program each refuse with SENTENCE, opening nothing
  mark; auster open
  same "$RC" 1 "$1: auster open, exit 1"
  same "$(cat "$W/out")" "$2" "  ...it prints its one sentence and nothing else"
  same "$(codes)" 0 "  ...makes no code"
  same "$(opens)" "" "  ...opens nothing"
  same "$(cat "$STUB_ALERT_LOG")" "" "  ...and shows no alert"
  mark; auster open --app
  same "$RC" 1 "$1: auster open --app, exit 1"
  quiet "  ...prints nothing"
  alert_is "$2" "  ..."
  same "$(opens)" "" "  ...opens nothing"
  mark; app_run
  same "$RC" 1 "$1: the app, exit 1"
  quiet "  ...prints nothing"
  alert_is "$2" "  ..."
  same "$(opens)" "" "  ...opens nothing"
}
opened() { # LABEL -> exit 0, exactly the address and a code opened, once, the code's record as written, no alert
  local o c h
  same "$RC" 0 "$1: exit 0"
  o=$(opens)
  case "$o" in "open ${URL}pair#"*) ok "  ...it opens ${URL}pair#<code>" ;; *) bad "  ...it opened: [$o]" ;; esac
  same "$(printf '%s\n' "$o" | grep -c .)" 1 "  ...once"
  c=${o#"open ${URL}pair#"}
  [[ $c =~ ^[A-Za-z0-9_-]{8,64}$ ]] && ok "  ...the code after # alone, nothing in a query" || bad "  ...what follows the address: [$c]"
  h=$(printf '%s' "$c" | shasum -a 256 | cut -c1-64)
  if [ -f "$DOOR/codes/$h" ]; then
    ok "  ...its record is in door/codes/ under its sha256"
    same "$(awk -F'\t' '$1 == "account" { print $2 }' "$DOOR/codes/$h")" "$(ls "$DOOR/accounts")" "  ...for the household account"
    e=$(awk -F'\t' '$1 == "end" { print $2 }' "$DOOR/codes/$h") n=$(date +%s)
    [ -n "$e" ] && [ "$e" -gt "$n" ] && [ "$e" -le $((n + 60)) ] && ok "  ...good for a minute" || bad "  ...its end: [$e], now $n"
  else bad "  ...no record door/codes/$h: $(ls "$DOOR/codes")"; fi
  [ -n "$c" ] && same "$(grep -rlF -- "$c" "$DATA" 2>/dev/null)" "" "  ...the code itself is in no file under the data root"
  same "$(cat "$STUB_ALERT_LOG")" "" "  ...and shows no alert"
  rm -f "$DOOR"/codes/*
}

# --- the server answering
mark; auster open
opened "auster open"
same "$(cat "$W/out")" "The chat page opens in this Mac's browser, at $URL" "  ...and says so"
mark; auster open --app
opened "auster open --app"
quiet "  ...prints nothing"
mark; app_run
opened "the app"
quiet "  ...prints nothing"

# --- not installed: no data root, and a data root that is not whole
mkdir -p "$W/empty home/Library/Application Support"; cp "$DATA/bin/auster" "$W/auster-copy"
mark; HOME="$W/empty home" /bin/bash "$W/auster-copy" open > "$W/out" 2>&1; RC=$?
same "$RC:$(cat "$W/out")" "1:Auster is not installed on this Mac." "no data root: auster open, exit 1 and its one sentence"
mark; HOME="$W/empty home" /bin/bash "$W/auster-copy" open --app > "$W/out" 2>&1; RC=$?
same "$RC" 1 "no data root: auster open --app, exit 1"
quiet "  ...prints nothing"
alert_is "Auster is not installed on this Mac." "  ..."
chmod 755 "$DATA"
refuses "a data root that is not whole" "Auster is not installed on this Mac."
chmod 700 "$DATA"

# --- not moved to the front door: keys/ still there
mkdir "$DATA/keys"
refuses "keys/ still there" "Auster has not finished moving to its front door. In Terminal, \`auster status\` says where it stands."
rmdir "$DATA/keys"

# --- stopped, the engine still answering
printf 'auster-record 1\thousehold\t2026-11-28T08:00:00Z\n' > "$DATA/builds/stopped"
refuses "builds/stopped" "Auster's server is stopped. In Terminal, \`auster start\` starts it."
rm -f "$DATA/builds/stopped"

# --- the door job's last start not-home or no-network (door/start)
cp -p "$S" "$W/start"
for code in not-home no-network; do
  printf 'auster-record 1\ncode\t%s\naddress\t-\ntrust\t-\nname\ttest-mac.local\nboot\t%s\ntime\t%s\n' "$code" \
    "$(sysctl -n kern.bootsessionuuid)" "$(date +%s)" > "$S"
  words="This Mac is not on its home network, and Auster's server only runs there."
  [ "$code" != not-home ] || words="$words If the router at home is new, \`auster network\`, run in Terminal at home, records it."
  refuses "$code" "$words"
done
cp -p "$W/start" "$S"

# --- not answering: the front door stopped
door_alive() { local p; p=$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/doors/8484" 2>/dev/null); [ -n "$p" ] && kill -0 "$p" 2>/dev/null; }
launchctl bootout "gui/$UIDN/local.auster.door"
for i in $(seq 100); do door_alive || break; sleep 0.1; done
refuses "the front door stopped" "Auster's server is not answering, or is still starting. In Terminal, \`auster status\` says why."
launchctl bootstrap "gui/$UIDN" "$H/Library/LaunchAgents/local.auster.door.plist"
for i in $(seq 100); do door_alive && break; sleep 0.1; done

# --- over SSH
mark; SSH_CONNECTION='10.0.0.9 50111 10.0.0.5 22' auster open
same "$RC:$(cat "$W/out")" "1:Open $URL in a browser at this Mac." "over SSH (SSH_CONNECTION): exit 1, and the address is given"
same "$(opens)" "" "  ...nothing is opened"
same "$(codes)" 0 "  ...no code is made"
mark; SSH_TTY=/dev/ttys009 auster open
same "$RC:$(cat "$W/out")" "1:Open $URL in a browser at this Mac." "over SSH (SSH_TTY): exit 1, and the address is given"
same "$(opens)" "" "  ...nothing is opened"

# --- the app's own alert: bin/auster missing, and one that does not know `open`
mv "$DATA/bin/auster" "$W/auster-real"
mark; app_run
same "$RC" 1 "the app, bin/auster missing: exit 1"
quiet "  ...prints nothing"
alert_is "$FAILED" "  ...the app's own"
printf '#!/bin/bash\necho "usage: auster status | stop | start" >&2\nexit 2\n' > "$DATA/bin/auster"; chmod 755 "$DATA/bin/auster"
mark; app_run
same "$RC" 1 "the app, a bin/auster that does not know open (exit 2): exit 1"
quiet "  ...prints nothing"
alert_is "$FAILED" "  ...the app's own"
mv -f "$W/auster-real" "$DATA/bin/auster"

# --- au_identity failing under --app
mark; HOME="not an absolute path" /bin/bash "$DATA/bin/auster" open --app > "$W/out" 2>&1; RC=$?
same "$RC" 1 "au_identity failing, auster open --app: exit 1"
quiet "  ...prints nothing"
alert_is "$FAILED" "  ..."
same "$(opens)" "" "  ...opens nothing"
done_
