# T13 (U8; B5 step 6, D3.8, AD9; docs/plans/withdrawn.md, section 3): a build withdrawn while the server runs. On an
# installed Mac serving order 1, the engine job running it, release v0.2.0's registry is the earlier one plus exactly one
# `withdraw` line (order 1, `security`), fetched by the real `updates.sh --refresh` from the stub host. With order 2 held
# on this Mac, so that no other build is offered: the next check notifies the new version and then S_WD_SECURITY, and
# `auster status` says section 2.1's sentence and the held sentence; with the hold gone, the next check that fetches (a
# day later) notifies S_WD_SECURITY_WAITING, and `auster status` says section 2.2's sentence. All along: the build's own
# registry line (in _update/registry, as fetched) and `serving` are byte for byte as before; the stub engine answers
# /health after each check; builds/stopped is never made; the stub launchctl's log gains no bootout and no kickstart.
# Mutants: tests/mutants/T13a (the check job writes builds/stopped on a withdrawal), T13b (the withdrawal never judged).
# The v0.1 plan's (b) "read withdrawals only at start" and (c) "a flag on the build line" guard designs the code does not
# have; the byte-for-byte and next-check clauses here hold them.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
job_install
export AU_CHECK_LIMIT=10
U="$DATA/_update" S="$DATA/builds/$IR/serving" T0=1800000000 DAY=86400
engine_job; engine_wait
same "$EJ_CODE" starting "the engine runs"
same "$(sed -n 2p "$S" | cut -f2)" "$IB1" "the Mac serves order 1"
B1LINE=$(grep "^build	$IB1	" "$FX/registry.tsv")
install_registry "$FX/registry-v0.2.0.tsv" v0.2.0
printf 'withdraw\t%s\tsecurity\n' "$IB1" >> "$FX/registry-v0.2.0.tsv"
same "$(diff "$FX/registry.tsv" "$FX/registry-v0.2.0.tsv" | grep '^[<>]' | tr '\t\n' ' |')" \
  "< auster-registry 1 v0.1.0|> auster-registry 1 v0.2.0|> withdraw $IB1 security|" "release's registry: the earlier one, its version risen, plus exactly one withdraw line"
printf '# Changelog\n\n## v0.2.0 (2026-12-01)\n\nOrder 1 withdrawn.\n' > "$FX/changelog-v0.2.0.md"
route_drop "$CHANGELOG"; route_drop "$REGISTRY"
curl_route GET "$CHANGELOG" 200 "$FX/changelog-v0.2.0.md"; curl_route GET "$REGISTRY" 200 "$FX/registry-v0.2.0.tsv"
S0=$(cat "$S") N=$(wc -l < "$STUB_LOG")
health() { curl -q -s --max-time 5 -o /dev/null -w '%{http_code}' http://127.0.0.1:8484/health; }
kept_as_was() { # LABEL -> nothing of the server touched
  same "$(cat "$S")" "$S0" "$1: serving byte for byte as before"
  same "$(grep "^build	$IB1	" "$U/registry")" "$B1LINE" "  ...the build's own registry line, as fetched, byte for byte as before"
  same "$(health)" 200 "  ...the stub engine answers /health"
  [ -e "$DATA/builds/stopped" ] || [ -L "$DATA/builds/stopped" ] && bad "  ...builds/stopped was made" || ok "  ...builds/stopped never made"
  same "$(tail -n +$((N + 1)) "$STUB_LOG" | grep -cE '^launchctl (bootout|kickstart)')" 0 "  ...the stub launchctl's log gains no bootout and no kickstart"
}

# --- no other build offered: order 2 held on this Mac
printf 'auster-record 1\n%s\n' "$IB2" > "$DATA/builds/$IR/hold"
check_job AU_UPDATE_NOW=$T0
same "$(cut -f2 "$STUB_NOTIFY_LOG" | tr '\n' '|')" "Auster v0.2.0 is out. auster status says what would change, and auster update asks before changing anything.|The build Auster serves on this Mac has been withdrawn because a security problem was found in it (security). It keeps serving; auster stop stops the server, and auster status says more.|" \
  "the check that fetched the withdrawal, no other build offered: the new version, then S_WD_SECURITY"
auster status
outsays "The recipe household: withdrawn, and no other build is offered for this Mac now (withdrawn, held). The build it serves, $IB1, has been withdrawn because a security problem was found in it (security). It keeps serving: \`auster stop\` stops the server meanwhile, and \`auster start\` starts it again." \
  "  ...auster status: section 2.1's sentence"
outsays "A build held on this Mac is not offered: \`auster unhold\` lets it back." "  ...and the held sentence"
kept_as_was "no other build offered"

# --- a build waiting, a day later
rm -f "$DATA/builds/$IR/hold"
: > "$STUB_NOTIFY_LOG"
check_job AU_UPDATE_NOW=$((T0 + DAY))
same "$(last_wd_note)" "The build Auster serves on this Mac has been withdrawn because a security problem was found in it (security). It keeps serving until auster update moves it to another build." \
  "the next check that fetched, order 2 waiting: S_WD_SECURITY_WAITING"
same "$(wd_notes):$(told)" "1:auster-record 1	$IB1	2" "  ...once, the second for this build"
auster status
outsays "The build it serves now, $IB1, has been withdrawn because a security problem was found in it (security). It keeps serving until the update above is made." \
  "  ...auster status: section 2.2's sentence"
kept_as_was "a build waiting"
done_
