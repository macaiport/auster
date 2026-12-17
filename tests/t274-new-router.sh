# T274: a new router is one question at the Mac (docs/plans/own-address.md, sections 3 and 4, OA4). Behind another router
# the door job serves nowhere, and stays so until the question is answered yes. The app (`auster open --app`) asks whether this
# is the home network, by one dialog whose default button is No. No, the dialog closed, one that fails, a router that is
# another by the time of the answer, and a yes while another run of Auster is under way each record nothing. Yes records the
# router it was asked about, under the lock, and the next try of the door job serves. With the recorded router back by then the app
# says so; with no router seen, and under the rule `any`, nothing is asked. `auster open`, typed, asks nothing and gives the way on.
# Mutants: tests/mutants/T274a (no answer taken for yes), T274b (asked under `any` as well), T274c (the router not
# compared with the one asked about), T274d (the yes not recorded), T274e (recorded without the lock), T274f (served before the
# answer), T274g (Yes the default button).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
MAC=$DATA/builds/mac START=$DATA/door/start
dialogs() { wc -l < "$STUB_DIALOG_LOG" | tr -d ' '; }
app() { # [ANSWER] -> `auster open --app`, the dialog answered with ANSWER
  : > "$STUB_DIALOG"; : > "$STUB_DIALOG_LOG"; : > "$STUB_ALERT_LOG"
  [ $# -eq 0 ] || printf '%s\n' "$1" > "$STUB_DIALOG"
  auster open --app
}
door_again() { # -> the door job run once, as launchd's next try; its code
  rm -f "$START"
  /bin/bash "$DATA/jobs/auster-door" >> "$W/door.out" 2>&1 & DJ=$!
  local n=0; while [ ! -s "$START" ] && [ "$n" -lt 150 ]; do n=$((n + 1)); sleep 0.1; done
  sed -n 's/^code	//p' "$START"
}
door_off() { local p; pkill -P "$DJ" 2> /dev/null; kill "$DJ" 2> /dev/null; wait "$DJ" 2> /dev/null; }
launchctl bootout "gui/$UIDN/local.auster.door"
sleep 0.5
was=$(cat "$MAC")
export STUB_NET_ROUTER_MAC=0:0:5e:0:53:99
door_again > "$W/code"; same "$(cat "$W/code")" other-router "behind another router the door job serves nowhere"; door_off
WAY="This Mac is on a network Auster doesn't know, and Auster only runs at home. If this is home with a new router, open the Auster app on this Mac and choose Yes, this is home; or run \`auster network\`."

auster open
same "$RC:$(dialogs)" 1:0 "\`auster open\` asks nothing"
outsays "$WAY" "  ...and gives the way on"
for a in No closed fail; do
  app "$a"
  same "$(dialogs):$(cat "$MAC" | shasum)" "1:$(printf '%s\n' "$was" | shasum)" "the app asks once; answered [$a]: nothing recorded"
  same "$(cat "$STUB_ALERT_LOG")" "" "  ...and nothing more said"
done
grep -qF 'buttons {"Yes, this is home", "No"} default button "No" cancel button "No"' "$STUB_DIALOG_LOG" && ok "the default button is No" || bad "the dialog: $(cat "$STUB_DIALOG_LOG")"
grep -qF "Auster is waiting, because this Mac is on a network it doesn't know. Is this your home network?" "$STUB_DIALOG_LOG" &&
  grep -qF "Choose Yes only at home, after a new router or a move: Auster then answers your devices on this network, and no longer on the old one. Anywhere else, choose No: Auster starts by itself when this Mac is home again." "$STUB_DIALOG_LOG" &&
  ok "  ...and the question is whether this is home, with what each answer does" || bad "the dialog: $(cat "$STUB_DIALOG_LOG")"
door_again > "$W/code"; same "$(cat "$W/code")" other-router "  ...and the door job still serves nowhere"; door_off

# the network another one by the time of the answer
mkdir "$W/late"
cat > "$W/late/osascript" <<EOF
#!/bin/bash
case "\$*" in *'display dialog'*) touch '$W/late/moved' ;; esac
exec '$TESTS/stubs/osascript' "\$@"
EOF
cat > "$W/late/arp" <<EOF
#!/bin/bash
[ ! -e '$W/late/moved' ] || export STUB_NET_ROUTER_MAC=0:0:5e:0:53:77
exec '$TESTS/stubs/arp' "\$@"
EOF
chmod 755 "$W/late/osascript" "$W/late/arp"
P=$PATH; PATH="$W/late:$PATH"; app "Yes, this is home"; PATH=$P
same "$(cat "$MAC")" "$was" "another network by the time of the yes: nothing recorded"
grep -q 'could not be recorded, so nothing was changed' "$STUB_ALERT_LOG" && ok "  ...and the alert says so" || bad "  ...the alert: $(cat "$STUB_ALERT_LOG")"

# another run of Auster under way
/bin/sleep 60 & other=$!
printf 'auster-record 1\t%s\t%s\t%s\n' "$other" "$(sysctl -n kern.bootsessionuuid)" "$(ps -p "$other" -o lstart= | sed 's/ *$//')" > "$DATA/builds/updating"
app "Yes, this is home"
same "$(dialogs):$(cat "$MAC")" "1:$was" "a yes while an update is under way: nothing recorded"
grep -q 'could not be recorded, so nothing was changed' "$STUB_ALERT_LOG" && ok "  ...and the alert says so" || bad "  ...the alert: $(cat "$STUB_ALERT_LOG")"
kill "$other"; wait "$other" 2> /dev/null; rm -f "$DATA/builds/updating"

cp "$START" "$W/start.kept"
printf 'auster-record 1\tany\n' > "$DATA/builds/network"
printf 'auster-record 1\ncode\tnot-home\naddress\t-\ntrust\t-\nname\t-\nboot\t-\ntime\t%s\n' "$(date +%s)" > "$START"
app "Yes, this is home"
same "$(dialogs):$(cat "$MAC")" "0:$was" "under the rule any: nothing asked, nothing recorded"
rm "$DATA/builds/network"; cp "$W/start.kept" "$START"
export STUB_NET_ROUTER_MAC=
app "Yes, this is home"; same "$(dialogs):$(cat "$MAC")" "0:$was" "no router seen now: nothing asked"
same "$(cut -f2 "$STUB_ALERT_LOG")" "$WAY" "  ...and the way on is said"
export STUB_NET_ROUTER_MAC=0:0:5e:0:53:1
app "Yes, this is home"; same "$(dialogs):$(cat "$MAC")" "0:$was" "the recorded router back: nothing asked"
same "$(cut -f2 "$STUB_ALERT_LOG")" "This Mac is home again, and Auster is starting. Try again in a minute." "  ...and that is said"
export STUB_NET_ROUTER_MAC=0:0:5e:0:53:99

app "Yes, this is home"
same "$(dialogs)" 1 "a yes"
same "$(sed -n 's/^router	//p' "$MAC")" 00:00:5e:00:53:99 "  ...records the router"
same "$(grep -v '^router' "$MAC")" "$(printf '%s\n' "$was" | grep -v '^router')" "  ...and nothing else"
same "$(cut -f2 "$STUB_ALERT_LOG")" "Auster is starting on this network. Your devices find it again by themselves, in a minute or two. Nothing needs pairing again." "  ...and says what comes of it"
[ ! -e "$DATA/builds/updating" ] && ok "  ...and the lock is let go" || bad "  ...builds/updating is left"
door_again > "$W/code"; same "$(cat "$W/code")" serving "  ...and the door job's next try serves"
launchctl bootout "gui/$UIDN/local.auster.door" 2> /dev/null; door_off
done_
