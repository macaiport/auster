# T104: with no port that has an address the engine job writes no-network, not not-home, and starts no engine;
# `auster status` says which. A port with only a self-assigned address (169.254) has none. With a port that has a
# public address it is not-home, and status says that (a VPN is T73's). Mutants: tests/mutants/T104a, T104b.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install

engine_job STUB_NET_IF=; engine_wait
same "$EJ_CODE" no-network "no port with an address: start says no-network"
same "$(starts)" "$NSTARTS" "no port with an address: no engine started"
engine_job_end
HOME="$H" /bin/bash "$DATA/bin/auster" status > "$W/status" 2>&1
grep -qF "The engine job's last start: this Mac had no network connection, so it did not start the engine (no-network)." "$W/status" && ok "auster status says no-network" || bad "auster status: $(cat "$W/status")"
grep -q 'not-home' "$W/status" && bad "auster status says not-home" || ok "auster status does not say not-home"

engine_job STUB_NET_ADDR=169.254.10.20; engine_wait
same "$EJ_CODE" no-network "only a self-assigned address: start says no-network"
same "$(starts)" "$NSTARTS" "only a self-assigned address: no engine started"
engine_job_end

engine_job STUB_NET_ADDR=203.0.113.7; engine_wait
same "$EJ_CODE" not-home "a public address: start says not-home"
engine_job_end
HOME="$H" /bin/bash "$DATA/bin/auster" status > "$W/status" 2>&1
grep -qF "The engine job's last start: this Mac is not on the home network Auster was installed on, so it did not start the engine (not-home)." "$W/status" && ok "auster status says not-home" || bad "auster status: $(cat "$W/status")"
done_
