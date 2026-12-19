# T289 (docs/plans/front-door.md, FD3: "A Mac restored from a backup has no authority and makes a new one"; T135): a Mac
# restored from a backup at the version it had, so with Auster's programs unchanged, lacks store/, engines/ and door/,
# which the install leaves out of Time Machine. An update answered yes fetches the model and the engine again, and makes
# the front door again: its question says that new keys are made and every device pairs again; the new folder is left out
# of Time Machine before its keys are written; the server is checked through it and passes, exit 0; and `auster pair`
# starts. A second update then finds nothing to do, and says nothing of the front door. Until 2026-12-19 the update made
# door/ only when the programs changed, so a restored Mac's check failed for want of door/ports, and again at each paste
# (found by the guide's fact-check). A Mac restored while a newer version is out, so that the programs change too, gets
# the same words, not those of the move from v0.1.
# Mutants: tests/mutants/T289a (door/ made again only when the programs change), T289b (no pairing after), T289c (the
# question silent about the front door), T289d (the move's words for a restored Mac whose programs change).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
OLD=$(cat "$DATA/door/start" 2>/dev/null | shasum -a 256)
rm -rf "$DATA/store" "$DATA/engines" "$DATA/door"
N=$(wc -l < "$STUB_LOG")
update_run $'yes\n'
same "$RC" 0 "a restored Mac, store/, engines/ and door/ missing, an update answered yes: exit 0"
says "  Front door  Its keys are not on this Mac, as after a restore from a backup, which leaves them out: new ones" "  ...its question says new keys are made"
says "              are made, and every device pairs again, with \`auster pair\`, which starts here once the check has passed." "  ...and that every device pairs again"
[ -d "$DATA/door" ] && [ -s "$DATA/door/engine.keys" ] && [ -s "$DATA/door/ports" ] && same "$(stat -f %Lp "$DATA/door")" 700 "  ...door/ made again, with its keys and ports, mode 0700" ||
  bad "  ...door/ not made again: $(ls "$DATA/door" 2>&1 | head -n 3)"
same "$(tail -n +$((N + 1)) "$STUB_LOG" | grep -c "^tmutil addexclusion $DATA/\.door\.new\.[0-9][0-9]*\$")" 1 "  ...left out of Time Machine under its temporary name, before its keys"
[ "$(cat "$DATA/door/start" 2>/dev/null | shasum -a 256)" != "$OLD" ] && ok "  ...a new front door, not the old one" || bad "  ...door/start is the old one"
says "Auster's front door is made again, with new keys, since its own were not on this Mac. The server restarts once to check it..." "  ...it says so"
says "The server answered through its front door, at 36.9 tokens a second, and refused a request with no credential" "  ...and the server check passed through it"
says "Each device pairs once, with \`auster pair\`, which starts now" "  ...then pairing starts"
update_run ''
same "$RC" 0 "a second update: exit 0"
says_not "Front door" "  ...nothing said of the front door"
says_not "made again" "  ...and nothing made again"

# --- a second Mac, restored while a newer version is out, so Auster's programs change with the same update: the same
# words, not the move from v0.1's (no keys/ of v0.1 is on it)
install_cleanup
v013_mac
rm -rf "$DATA/keys" "$DATA/store" "$DATA/engines"
update_run $'yes\n'
same "$RC" 0 "a restored Mac with a newer version out, an update answered yes: exit 0"
says "  Front door  Its keys are not on this Mac, as after a restore from a backup, which leaves them out: new ones" "  ...its question says new keys are made"
says_not "The old keys" "  ...and not that old keys stop working"
[ -s "$DATA/door/engine.keys" ] && [ -s "$DATA/door/ports" ] && ok "  ...door/ made" || bad "  ...no door/: $(ls "$DATA" 2>&1)"
says "Each device pairs once, with \`auster pair\`, which starts now" "  ...then pairing starts"
done_
