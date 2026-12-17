# T191: the front door's own program on the door/ the installer makes (docs/plans/front-door.md, sections 9a, 10 and 15:
# The probe). Every other test has one half of it: the installer's, with a stand-in for the program (tests/stubs/curl), or
# the program's, with a door/ the test makes (tests/door-helpers.sh). On 2026-12-09 the first real move failed between
# them: the installer recorded Auster's own credential as good on the loopback listener alone, the server check sends it
# over HTTPS, and the program refused it, which the stand-in did not.
# After an install, common/frontdoor runs on that data root, with the stub engine that listens behind it and the real curl:
# - The server check's request, a question over HTTPS to the .local name, trusting door/tls/root.crt alone, with
#   door/probe's credential: 200, and the engine was asked with the front door's key, not the credential.
# - The check job's, GET /v1/models on the loopback listener with the same credential: 200.
# - Each with no credential: 401.
# Mutants: tests/mutants/T191a (the probe's device recorded as good on the loopback listener alone).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
. "$TESTS/door-helpers.sh"
trap 'door_cleanup; engine_job_end; install_cleanup' EXIT
DDATA=$DATA DOOR=$DATA/door DNAME=$(own_name)
mkdir -p "$ER"
engine_up && door_up || { bad "the program did not start on the installer's door/: $(cat "$DW/door.out" 2>/dev/null)"; done_; }
ok "the program starts on the door/ the installer made"
IFS= read -r PROBE < "$DOOR/probe"
Q='{"messages":[{"role":"user","content":"Say hello."}],"max_tokens":8}'
same "$(dc /v1/chat/completions -o "$DW/a" -w '%{http_code}' -H "Authorization: Bearer $PROBE" -H 'Content-Type: application/json' -d "$Q")" 200 \
  "the server check's question over HTTPS with Auster's own credential: answered"
r=$(requests_to /v1/chat/completions | tail -n 1)
[ -n "$r" ] && grep -rqF "$(head -n 1 "$DOOR/engine.keys")" "$r" && ! grep -rqF "$PROBE" "$r" &&
  ok "  ...by the engine, asked with the front door's key and not the credential" || bad "  ...the engine's record: ${r:-none}"
same "$(dc_local /v1/models -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $PROBE")" 200 "the check job's, on the loopback listener: answered"
same "$(dc /v1/chat/completions -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' -d "$Q")" 401 "over HTTPS with no credential: refused"
same "$(dc_local /v1/models -o /dev/null -w '%{http_code}')" 401 "on the loopback listener with no credential: refused"
done_
