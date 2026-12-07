# T106: `auster status` (B6) reports a job that `launchctl print-disabled` lists as disabled (switched off in
# Login Items, as macOS does it), the engine's, the front door's or the check's, apart from the engine stopped by
# Auster itself, whose reason it gives from builds/stopped: household, open, or one that cannot be read. With nothing
# switched off it says nothing of the kind, and it gives the check job's last probe and names the household's account
# with its devices (front-door.md, section 8): none paired after the install, whose `auster pair` gave up, Auster's own
# probe passed over; then a device paired by the records `auster pair` leaves (cred_of), by its label, kind and day.
# Mutant: tests/mutants/T106a.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
auster start
same "$RC" 0 "the engine started"
AU_CHECK_LIMIT=5 check_job
OFF="switched off (System Settings, General, Login Items"

auster status
same "$RC" 0 "status: exit 0"
grep -qF "$OFF" "$W/out" && bad "with nothing switched off, status says a job is: $(cat "$W/out")" || ok "with nothing switched off, status says none is"
outsays "Household (the household):" "it names the household's account"
outsays "  no device paired" "  ...with no device paired yet (the install's \`auster pair\` gave up)"
grep -qF "Auster probe" "$W/out" && bad "  ...it lists Auster's own probe as a device" || ok "  ...and passes over Auster's own probe"
outsays "The check job's last probe: the server answered, at 36.9 tokens a second (ok)." "it gives the check job's last probe"
cred_of ipad > /dev/null
auster status
outsays "  ipad: iPad, paired 2026-12-01, last used not yet" "a device paired: it names the device, its kind and the day it paired"

launchctl disable "gui/$UIDN/$CJOB"
auster status
outsays "macOS has Auster's check job $OFF" "the check job switched off: status says so"
launchctl enable "gui/$UIDN/$CJOB"

launchctl disable "gui/$UIDN/$DJOB"
auster status
outsays "macOS has Auster's door job $OFF" "the door job switched off by macOS: status says so"
grep -qF "engine job $OFF" "$W/out" && bad "  ...it reports the engine job switched off too" || ok "  ...and not the engine job"
launchctl enable "gui/$UIDN/$DJOB"

launchctl disable "gui/$UIDN/$EJOB"
auster status
outsays "macOS has Auster's engine job $OFF" "the engine job switched off by macOS: status says so"
outsays '`auster start` switches it on again' "and that auster start switches it on"
grep -qF "The engine is stopped" "$W/out" && bad "it calls that a stop of Auster's" || ok "it does not call that a stop of Auster's"

auster start
same "$RC" 0 "started again"
auster stop
same "$RC" 0 "auster stop"
auster status
outsays "The engine is stopped: the household stopped it (auster stop)" "Auster's own stop: status gives the reason household"
grep -qF "engine job $OFF" "$W/out" && bad "Auster's own stop is reported as switched off by macOS" || ok "and does not report it as switched off by macOS"

printf 'auster-record 1\topen\t2026-11-26T08:00:00Z\n' > "$DATA/builds/stopped"
auster status
outsays "because it answered a request that carried no credential" "stopped as open: status gives the reason open"
grep -qF "engine job $OFF" "$W/out" && bad "the open stop is reported as switched off by macOS" || ok "and does not report it as switched off by macOS"

rm -f "$DATA/builds/stopped"; mkdir "$DATA/builds/stopped"
auster status
outsays "The engine is stopped, for a reason that cannot be read" "stopped, unreadable: status says the reason cannot be read"
grep -qF "engine job $OFF" "$W/out" && bad "the unreadable stop is reported as switched off by macOS" || ok "and does not report it as switched off by macOS"
done_
