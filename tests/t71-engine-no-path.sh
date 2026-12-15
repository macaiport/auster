# T71: /props and /v1/models from the stub engine, started as the engine job starts it, show no path: the
# model is named by its sha256 relative to store/, and the models list by the assistant's name (B4 step 8, --alias),
# so neither shows /Users/, the home folder or the account's name. Since the front door (docs/plans/front-door.md,
# section 10) the engine is asked where it listens, 127.0.0.1 at the engine's port from door/ports, with Auster's own
# probe key, line 2 of door/engine.keys; that the front door also strips model_path from /props is T174's.
# Mutant: tests/mutants/T71a.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
engine_job; engine_wait
same "$EJ_CODE" starting "the engine job starts the engine"
key=$(sed -n 2p "$DATA/door/engine.keys")
printf 'Authorization: Bearer %s\n' "$key" > "$W/h"
curl -s -o "$W/props" -H @"$W/h" "http://127.0.0.1:$EP/props"
curl -s -o "$W/models" -H @"$W/h" "http://127.0.0.1:$EP/v1/models"
rm -f "$W/h"
same "$(plutil -extract model_path raw -o - "$W/props")" "$SA" "/props names the model by its sha256 alone"
same "$(plutil -extract data.0.id raw -o - "$W/models")" "Assistant" "/v1/models names it by the assistant's name"
for f in props models; do
  for s in /Users/ "$H" "$DATA" tester; do
    if grep -qF -- "$s" "$W/$f"; then bad "$f shows $s"; else ok "$f does not show $s"; fi
  done
  if grep -q '"/' "$W/$f"; then bad "$f holds a path: $(cat "$W/$f")"; else ok "$f holds no path"; fi
done
engine_job_end
done_
