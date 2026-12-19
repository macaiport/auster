# T283 (docs/plans/mac-download.md, section 8): how an install begun from the downloaded app, or by the line, ends and goes
# on. Once everything is done and the stamp written, it waits for Return before it shows the code the first device scans,
# since a code works for half an hour and the download may have taken hours: until then no pairing session, the display
# not kept awake, and the lock given back. Return goes on to `auster pair`; Control-C in its place ends the wait at once,
# pairs nothing, and says how to pair later. With a downloaded app in the Mac's Applications folder (AU_APPS_SYSTEM; a
# bundle of the identifier, signed by nothing), the sentences of an install that stopped say to open Auster again first, and
# to paste the line again only if that is how it began, since an app there does not say which it was (the second Mac,
# 2026-12-19), and the install says that the app opens the chat page from now on. T138 and T247 hold
# the line's words on a Mac with no downloaded app.
# Mutants: tests/mutants/T283a (no wait), T283b (the lock kept), T283c (paired after Control-C), T283d (the line's words
# whatever the Mac holds).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
WAITS="Take the phone or iPad that comes first, then press Return here to see the code it scans."
mkfifo "$W/tty"
start() { # -> an install, in a process group of its own as Terminal's window gives it, its answers typed into the fifo, at its wait
  local i
  exec 7<> "$W/tty"
  printf 'no\nyes\nipad\n' >&7
  set -m
  HOME="$H" AU_TTY="$W/tty" AU_PAIR_SECS=2 /bin/bash -c "$(cat "$INSTALL_FX")" auster-install "$IR" > "$W/out" 2>&1 < /dev/null 7>&- &
  P=$!
  set +m
  for i in $(seq 600); do grep -qF "$WAITS" "$W/out" && return 0; kill -0 "$P" 2> /dev/null || return 1; sleep 0.1; done
  return 1
}
ended() { local i; for i in $(seq 100); do kill -0 "$P" 2> /dev/null || return 0; sleep 0.1; done; kill -KILL -- "-$P"; return 1; }

# --- Return
start && ok "the install waits before the code" || bad "no wait: $(cat "$W/out")"
sleep 1
[ -f "$DATA/_update/scripts" ] && ok "  ...with everything done: the stamp is written" || bad "  ...no stamp"
same "$(ls "$DATA/door/sessions" 2> /dev/null)" "" "  ...no pairing session yet"
same "$(grep -c '^caffeinate -d' "$STUB_LOG")" 0 "  ...the display not kept awake"
[ -e "$DATA/builds/updating" ] && bad "  ...the lock is kept" || ok "  ...and the lock given back"
printf '\n' >&7
wait "$P"; same "$?" 0 "Return: the install ends with 0"
same "$(grep -c '^caffeinate -d' "$STUB_LOG")" 1 "  ...after auster pair ran"
exec 7>&-

# --- Control-C in its place
install_cleanup; rm -rf "$H/Library/LaunchAgents"/* "$DATA" "$STUB_LAUNCHCTL_DIR"/loaded/*; : > "$STUB_LOG"
start && ok "a second install waits" || bad "no wait: $(cat "$W/out")"
kill -INT -- "-$P"
ended && ok "Control-C: it ends at once" || bad "Control-C: still running"
wait "$P" 2> /dev/null
same "$(grep -c '^caffeinate -d' "$STUB_LOG")" 0 "  ...with nothing paired"
says "No device was paired now. \`auster pair\`, in Terminal at this Mac, pairs one whenever you like." "  ...and it says how to pair later"
[ -f "$DATA/_update/scripts" ] && ok "  ...the install itself is whole" || bad "  ...no stamp"
exec 7>&-

# --- the words, with a downloaded app
install_cleanup; rm -rf "$H/Library/LaunchAgents"/* "$H/Applications" "$DATA" "$STUB_LAUNCHCTL_DIR"/loaded/*
d="$AU_APPS_SYSTEM/Auster.app/Contents"
mkdir -p "$d/_CodeSignature"; cp "$ROOT/download/Info.plist" "$d/Info.plist"; : > "$d/_CodeSignature/CodeResources"
route_drop "$ENGINE_CDN"; curl_route GET "$ENGINE_CDN" 404 -
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 1 "with a downloaded app, the engine not fetched: exit 1"
says "Check the network, then open Auster again, or paste the line again if that is how you began." "  ...it says to open Auster again, or paste the line"
route_drop "$ENGINE_CDN"; curl_route GET "$ENGINE_CDN" 200 "$FX/engine.tar.gz"
route_drop https://cdn.example.test/a; curl_route GET https://cdn.example.test/a exit:56:1000 "$FX/models/standin-a.gguf"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 5 "the model cut short: exit 5"
says "at 1,000 bytes of 3,400 bytes. To resume it, open Auster again, or paste the line again if that is how you began." "  ...and here"
says "To go on from here, open Auster again, or paste the line again if that is how you began, or remove all of it with: \"$DATA/bin/auster\" remove" "  ...and here"
route_drop https://cdn.example.test/a; curl_route GET https://cdn.example.test/a 200 "$FX/models/standin-a.gguf"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "opened again: installed"
says "On this Mac, the app Auster opens the chat page from now on: open it again when this is done." "  ...and it says what the app does now"
unlink "$W/tty"   # the tests of one run share a folder for temporary files, and T189 looks for pipes in it
done_
