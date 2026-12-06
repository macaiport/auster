# T184: the move from v0.1.3 (docs/plans/front-door.md, sections 13 and 15: The move from v0.1.3, Backups). A Mac
# installed by v0.1.3's own installer (tests/fixtures/v0.1.3/: keys/, the engine on the home address, two jobs, no
# door/) takes an update to this tree's programs, answered yes. door/ is made before anything in use changes: its
# exclusion from Time Machine comes before its first key, and both before the new bin/auster's trial run; the door job's
# file is written, and the door job loaded; the engine restarts on 127.0.0.1 at door/ports' engine port, with serving's
# port the old one; the server check runs through the front door; passed deletes jobs/previous/ and keys/, and the run
# ends by running `auster pair`. On a second such Mac, a copy of one program that fails (jobs/frontdoor, the last) ends
# the run with exit 5 and leaves no local.auster.door.plist.
# The question, before its yes, names the front door: each device pairs once, and a device's conversations stay in its
# browser at the old address, not shown at the new one, while this Mac's own browser keeps them (section 15: Words).
# Mutants: tests/mutants/T184a (the engine job changed before door/ is made), T184b (keys/ kept after a passed check),
# T184c (the door job's file written before the programs), T184d (the question's line on conversations left out).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
v013_mac
LA=$H/Library/LaunchAgents
[ -d "$DATA/keys" ] && [ ! -e "$DATA/door" ] && [ ! -e "$LA/local.auster.door.plist" ] && ok "v0.1.3's install: keys/, no door/, no door job" ||
  bad "not v0.1.3's install: $(ls "$DATA") / $(ls "$LA")"
same "$(sed -n 's/^hosts=//p' "$STUB_ENGINE_DIR/ports/8484" 2>/dev/null)" "127.0.0.1,10.0.0.5" "  ...its engine on the home address at 8484"

n=$(wc -l < "$STUB_LOG"); rm -rf "$STUB_CURL_DIR/requests"; : > "$W/screen"
update_run $'yes\n'
same "$RC" 0 "the update, answered yes: exit 0"
q=$(grep -n -m 1 -E 'now\? \[yes/no\]' "$W/out" | cut -d: -f1) f=$(grep -n -m 1 '  Front door  ' "$W/out" | cut -d: -f1)
[ -n "$f" ] && [ -n "$q" ] && [ "$f" -lt "$q" ] && ok "the question names the front door (line $f) before its yes (line $q)" ||
  bad "the front door's lines at ${f:-none}, the yes at ${q:-none}: $(cat "$W/out")"
says "              device pairs once, with \`auster pair\`, which starts here once the check has passed." "  ...that each device pairs once"
says "A device's conversations stay in its browser at the old" "  ...that a device's conversations stay at the old address"
says "              address and are not shown at the new one; this Mac's own browser keeps its address and its" \
  "  ...not shown at the new one, and this Mac's own browser keeps them"
after() { tail -n +$((n + 1)) "$STUB_LOG" | grep -n -- "$1" | head -n 1 | cut -d: -f1; }
tm=$(after '^tmutil addexclusion .*/\.door\.new\.[0-9]*$') g=$(after '^openssl genpkey') tr=$(after '^launchctl print-disabled')
[ -n "$tm" ] && [ -n "$g" ] && [ "$tm" -lt "$g" ] && ok "door/'s exclusion (line $tm) before its first key (line $g)" ||
  bad "the exclusion at ${tm:-none}, the first genpkey at ${g:-none}"
[ -n "$g" ] && [ -n "$tr" ] && [ "$g" -lt "$tr" ] && ok "door/ made before the new bin/auster's trial run (line $tr)" ||
  bad "the first genpkey at ${g:-none}, the trial run at ${tr:-none}"
au_ports() { awk -F'\t' -v k="$1" '$1 == k { print $2 }' "$DATA/door/ports"; }
same "$(au_ports old)" 8484 "door/ports: serving's port is the old one"
EP=$(au_ports engine)
[ -f "$LA/local.auster.door.plist" ] && ok "the door job's file is written" || bad "no local.auster.door.plist"
loaded local.auster.door && ok "  ...and the door job loaded" || bad "  ...the door job is not loaded"
same "$(sed -n 's/^hosts=//p' "$STUB_ENGINE_DIR/ports/$EP" 2>/dev/null)" 127.0.0.1 "the engine restarted on 127.0.0.1 at the engine's port ($EP)"
[ -n "$(requests test-mac.local:8485 | grep -F 'POST https://test-mac.local:8485/v1/chat/completions')" ] &&
  ok "the server check ran through the front door" || bad "no check through the front door: $(requests)"
says "Auster's programs pass." "  ...and passed"
[ -e "$DATA/jobs/previous" ] && bad "jobs/previous is left" || ok "jobs/previous is deleted"
[ -e "$DATA/keys" ] && bad "keys/ is left: $(ls "$DATA/keys")" || ok "keys/ is deleted"
says "Each device pairs once, with \`auster pair\`, which starts now" "the run ends by running \`auster pair\`"
says "Keep this window open until the device has paired." "  ...which runs"
[ -s "$W/screen" ] && ok "  ...which drew its code" || bad "  ...nothing drawn"

# --- a second Mac: the copy of the last program fails
install_cleanup
v013_mac
LA=$H/Library/LaunchAgents
mkdir "$DATA/jobs/frontdoor" && chmod 500 "$DATA/jobs/frontdoor"
update_run $'yes\n'
same "$RC" 5 "jobs/frontdoor cannot be written: exit 5"
says "jobs/frontdoor could not be put in place." "  ...naming it"
[ -e "$LA/local.auster.door.plist" ] && bad "  ...local.auster.door.plist is written" || ok "  ...and no local.auster.door.plist"
chmod 700 "$DATA/jobs/frontdoor"
done_
