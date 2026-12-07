# T65 (U4; B3, D3.6): a second paste is an update. After a full install, with the engine serving on 127.0.0.1 at the
# engine's port and the front door on the old port (docs/plans/front-door.md, section 9a), pasting the line again prints
# OK for the recipe and changes nothing but logs/: no job loaded, booted out, kickstarted, enabled or disabled, the
# engine's process and start the same and the front door's too, door/'s keys, credentials and certificates byte for byte
# as they were, no QR code shown, and serving's port kept though the stub says something answers there (our own front
# door); nothing is fetched but GitHub's API and the tree. While the engine is stopped (`auster stop`), a paste refuses
# and names `auster start` (B6). Then, after `auster remove`, an install whose server check is not answered (exit 4: no
# device paired, the install not finished, no stamp), and the line pasted again with the engine answering: the run
# checks the server through its front door (its serving has a speed of 0), writes the stamp, and since it finished the
# install and no device is paired, ends by running `auster pair`, whose trust code is the QR code drawn (section 7).
# Mutants: tests/mutants/T65a (rewrite and reload the jobs), T65b (make door/ again), T65c (choose the port again),
# T65d (pair only at a first install's own end: none), T65e (update while stopped).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
engine_up
OP=$(awk -F'\t' '$1 == "old" { print $2 }' "$DATA/door/ports")
same "$(sed -n 5p "$DATA/builds/$IR/serving" | cut -f4)" "$OP" "serving's port is the old port, the front door's"
before=$(data_snap); agents=$(snapshot "$H/Library/LaunchAgents"); zp=$(cat "$H/.zprofile" "$H/.zshrc")
pid=$(engine_pid); port=$(cat "$STUB_ENGINE_DIR/ports/$EP"); door=$(cat "$STUB_ENGINE_DIR/doors/$OP" 2>/dev/null)
n=$(wc -l < "$STUB_LOG"); rm -rf "$STUB_CURL_DIR/requests"; : > "$W/screen"
nc -z 127.0.0.1 "$OP" && ok "the stub says something answers on $OP (the front door's loopback listener)" || bad "nothing answers on $OP"
repaste ''
same "$RC" 0 "a second paste after a full install: exit 0"
says "The recipe household: OK. Build $IB1 serves it, for 4 people at 32,768 tokens each." "it prints OK for the recipe"
same "$(data_snap)" "$before" "nothing in the data root changed but logs/ (serving's port, door/ports and door/'s keys among it)"
same "$(snapshot "$H/Library/LaunchAgents"):$(cat "$H/.zprofile" "$H/.zshrc")" "$agents:$zp" "the job files, ~/.zprofile and ~/.zshrc as they were"
same "$(job_calls "$n")" "" "no job loaded, booted out, kickstarted, enabled or disabled"
same "$(engine_pid)" "$pid" "the engine's process is the same"
same "$(cat "$STUB_ENGINE_DIR/ports/$EP" 2>/dev/null)" "$port" "  ...with the same start"
same "$(cat "$STUB_ENGINE_DIR/doors/$OP" 2>/dev/null)" "$door" "the front door's process and start are the same"
same "$(wc -c < "$W/screen" | tr -d ' ')" 0 "no QR code shown"
says_not "Testing the build" "no test run"
says_not "auster pair" "  ...and no pairing started"
same "$(requests | cut -d' ' -f2 | sed -E 's|/[^/]*$||' | sort -u)" "https://api.github.com/repos/macaiport/auster/commits/heads
https://codeload.github.com/macaiport/auster/tar.gz" "nothing fetched but GitHub's API and the tree"
auster stop
before=$(data_snap)
repaste ''
same "$RC" 1 "a second paste while the engine is stopped: exit 1"
says '`auster start` starts it' "  ...it names auster start"
says_not "OK." "  ...and judges no recipe"
same "$(data_snap)" "$before" "  ...the data root as it was but logs/"
auster start
same "$RC" 0 "auster start"

# --- a re-paste after a first install's exit 4
ANSWERS=$'yes\nyes\n' auster remove
same "$RC" 0 "auster remove, everything deleted"
engine_set "port=$EP" behaviour nolisten
rm -rf "$STUB_ENGINE_DIR/ports/$EP"; : > "$W/screen"
printf '%s' $'no\nyes\nipad\n' > "$W/answers"
HOME="$H" AU_TTY="$W/answers" AU_SERVER_CHECK_SECS=4 /bin/bash -c "$(cat "$INSTALL_FX")" auster-install "$IR" > "$W/out" 2>&1; RC=$?
same "$RC" 4 "an install whose server check is not answered: exit 4"
same "$(awk -F'\t' '$1 == "engine" { print $2 }' "$DATA/door/ports")" "$EP" "  ...the engine's port the same as the first install's"
says "No device is paired yet, and the install is not finished: paste the line again to check again and finish" \
  "  ...no device is paired, and the install is not finished"
same "$(wc -c < "$W/screen" | tr -d ' ')" 0 "  ...and no QR code is drawn"
[ -e "$DATA/_update/scripts" ] && bad "  ...a stamp was written" || ok "  ...and no stamp"
same "$(sed -n 5p "$DATA/builds/$IR/serving" | cut -f6)" 0 "  ...serving's speed is 0"
same "$(ls "$DATA/door/devices" | wc -l | tr -d ' ')" 1 "  ...door/devices holds Auster's own probe alone"
probe=$(cat "$DATA/door/probe") keys=$(cat "$DATA/door/engine.keys")
engine_set "port=$EP" behaviour ok
repaste $'\n'
same "$RC" 0 "the line pasted again, the engine answering: exit 0"
says "The recipe household: OK." "  ...it prints OK for the recipe"
says "The server answered through its front door, at 36.9 tokens a second, and refused a request with no credential." \
  "  ...it checks the server through its front door, since serving's speed was 0"
says "Each device pairs once, with \`auster pair\`, which starts now; after that it opens https://test-mac.local:8485/" \
  "  ...it says the install is finished and pairing starts"
fp=$(/usr/bin/openssl x509 -in "$DATA/door/tls/server.crt" -noout -pubkey | /usr/bin/openssl pkey -pubin -outform DER |
  /usr/bin/openssl dgst -sha256 -binary | base64 | tr '+/' '-_' | tr -d '=')
case "$(qr_texts "$W/screen")" in
  "http://10.0.0.5:$OP/start#"???????????".$fp") ok "  ...and the QR code drawn is auster pair's trust code, and nothing else" ;;
  *) bad "  ...the QR code drawn holds: $(qr_texts "$W/screen")" ;;
esac
says "No device was paired now. \`auster pair\`, in Terminal at this Mac, pairs one whenever you like." \
  "  ...and, none pairing within its time, it says how to pair later"
same "$(cut -f1,2,3 "$DATA/_update/scripts" 2>/dev/null)" "auster-record 1	release	v0.1.0" "  ...and the stamp is written"
same "$(sed -n 5p "$DATA/builds/$IR/serving" | cut -f6)" 36.9 "  ...with the speed in serving"
same "$(cat "$DATA/door/probe"):$(cat "$DATA/door/engine.keys")" "$probe:$keys" "  ...Auster's own credential and the engine's keys the same"
done_
