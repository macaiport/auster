# T256 (docs/plans/photos.md, sections 4 to 6): older programs and a new descriptor. On a Mac where order 1 does not fit
# (36 GB, a GPU limit of 27,648 MiB) serving $IBV, with v0.1.4's programs put over it (tests/fixtures/v0.1.4/: bin/auster,
# the rule file and section C's and the registry's JavaScript; v0.1.3's engine job, which v0.1.4's is byte for byte) and
# the engine key file they read (keys/engine.keys): v0.1.4's engine job starts $IBV without --mmproj, its arguments those
# it gives order 2 (the same model, no part) but for the alias; its `auster cleanup` lists the part as named by no build,
# and on a yes removes it. With the new programs back, the engine job says `engine-hash` for the missing part and starts
# nothing; then `auster update` names the part missing, fetches it alone, runs no test, and the engine starts with
# --mmproj and the part's sha256.
# Mutant: tests/mutants/T256a (vision left out of the files an update checks, so the part is not fetched again).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
V3=$TESTS/fixtures/v0.1.3/common V4=$TESTS/fixtures/v0.1.4/common
update_install
export AU_GPU_MIB=27648 AU_RAM_BYTES=38654705664
install_registry "$FX/registry.tsv" v0.1.0 "$IB1" "$IBV" "$IB2"
install_tree "$FX/registry.tsv"
S="$DATA/builds/$IR/serving"
NEW="bin/auster jobs/auster-engine jobs/registry-lib.js jobs/registry.js jobs/capability-lib.js jobs/capability.js _update/updates.sh"
cp -Rp "$DATA" "$W/new"
old() { # -> v0.1.4's programs over the data root, and the key file its engine job reads
  local f
  cp "$V4/auster" "$DATA/bin/auster"
  cp "$V3/auster-engine" "$DATA/jobs/auster-engine"
  for f in registry-lib.js registry.js capability-lib.js capability.js; do cp "$V4/$f" "$DATA/jobs/$f"; done
  cp "$V4/updates.sh" "$DATA/_update/updates.sh"
  mkdir -p -m 700 "$DATA/keys"; head -n 1 "$DATA/door/engine.keys" > "$DATA/keys/engine.keys"; chmod 600 "$DATA/keys/engine.keys"
}
args() { # -> the arguments of the engine job's start, with the alias left out
  awk 'p { p = 0; next } $0 == "--alias" { p = 1; next } { printf "%s ", $0 }' "$EJ_START/args"
}

# --- v0.1.4's engine job: order 2's arguments, and $IBV's without --mmproj
old
serving_put "$IB2" "$IMB" 4 15360 36.9
engine_job; engine_wait
same "$EJ_CODE" starting "v0.1.4's engine job, serving order 2: starting"
a2=$(args)
engine_job_end
serving_put "$IBV" "$IMB" 4 15360 36.9
engine_job; engine_wait
same "$EJ_CODE" starting "v0.1.4's engine job, serving $IBV: starting"
same "$(arg_of "$EJ_START" --alias)" "$IBV" "  ...$IBV"
grep -qx -- --mmproj "$EJ_START/args" && bad "  ...with --mmproj: $(tr '\n' ' ' < "$EJ_START/args")" || ok "  ...without --mmproj"
same "$(args)" "$a2" "  ...and nothing else differs from its arguments for order 2"
engine_job_end

# --- v0.1.4's cleanup lists the part, and on a yes removes it
ANSWERS=$'no\n' auster cleanup
same "$RC" 1 "v0.1.4's auster cleanup, answered no: exit 1"
outsays "  store/$SV (1,050 bytes), which no build names;" "  ...it lists the part as named by no build"
ANSWERS=$'yes\n' auster cleanup
same "$RC" 0 "v0.1.4's auster cleanup, answered yes: exit 0"
outsays "Removed store/$SV, which no build names." "  ...it removes the part"
[ -e "$DATA/store/$SV" ] && bad "  ...the part is still in store/" || ok "  ...and the part is gone"

# --- the new programs back: engine-hash, nothing started
for f in $NEW; do cp -p "$W/new/$f" "$DATA/$f"; done
rm -rf "$DATA/keys"
: > "$W/engine-job.out"
n0=$(starts)
engine_job; engine_wait
same "$EJ_CODE" engine-hash "the new programs back: the engine job says engine-hash"
for i in 1 2 3 4 5 6 7 8 9 10; do   # the job writes its record, which engine_wait sees, a moment before its words
  grep -qF engine-hash: "$W/engine-job.out" && break; sleep 0.3
done
grep -qF "engine-hash: the model's vision part is missing." "$W/engine-job.out" && ok "  ...for the missing part" ||
  bad "  ...its words: $(cat "$W/engine-job.out")"
same "$(starts)" "$n0" "  ...and starts nothing"
engine_job_end

# --- auster update names the part missing and fetches it alone; the engine starts with --mmproj
launchctl bootstrap "gui/$UIDN" "$H/Library/LaunchAgents/$EJOB.plist"   # loaded, as launchd keeps it: its start waits on engine-hash
rm -rf "$STUB_CURL_DIR/requests"
c0=$(ls -d "$STUB_ENGINE_DIR"/starts/* | wc -l)
update_run $'yes\n'
same "$RC" 0 "auster update, the part missing: exit 0"
says "the model's vision part standin-v.gguf, which is missing: 1,050 bytes from Hugging Face ($REPO_V)" "  ...it names the part missing"
same "$(requests | grep -E 'huggingface|cdn\.example' | tr '\n' ' ')" "HEAD $URL_V HEAD $URL_V GET $URL_V GET https://cdn.example.test/v " \
  "  ...and fetches it alone"
same "$(shasum -a 256 < "$DATA/store/$SV" 2>/dev/null | cut -c1-64)" "$SV" "  ...the part in store/ again"
same "$(ls -d "$STUB_ENGINE_DIR"/starts/* | tail -n +$((c0 + 1)) | while read -r st; do arg_of "$st" --port; done | grep -cx "$CPORT")" 0 \
  "  ...no candidate: no test"
same "$(build_of "$(start_on "$EP")"):$(arg_of "$(start_on "$EP")" --mmproj)" "$IBV:$SV" \
  "  ...and the engine started on $IBV with --mmproj and the part's sha256"
done_
