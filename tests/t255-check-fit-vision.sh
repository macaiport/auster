# T255 (docs/plans/photos.md, section 5; B5 step 4): the check job's fit for a build with a vision part. Serving $IBV,
# whose model is `publisher` and whose part is `endorsed`, for four people at 32,768: with 32 GB it no longer fits, and
# the check notifies once (told-fit yes); with 64 GB it fits at its setting, which clears the state (told-fit no), as only
# a fit of yes does. For order 2, the same model with no part, it is as today: the same two answers. The fit registry's
# recipe line keeps the model's tier alone: the check asks with --keep-build, which takes the build served whatever its
# tiers (common/capability-lib.js, auCapChoose), so the part's tier would change nothing there.
# Mutant: tests/mutants/T255a (the check job's reader without the part: the fit is unknown, and nothing is told).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
export AU_CHECK_LIMIT=3
install_registry "$FX/registry.tsv" v0.1.0 "$IB1" "$IBV" "$IB2"
fits() { grep -c 'no longer fits' "$STUB_NOTIFY_LOG"; }

for b in "$IBV" "$IB2"; do
  case "$b" in "$IBV") what="$IBV (model publisher, part endorsed)" ;; *) what="order 2 (no part)" ;; esac
  serving_put "$b" "$IMB" 4 32768 36.9
  : > "$STUB_NOTIFY_LOG"
  check_job AU_RAM_BYTES=34359738368
  same "$(probe_field told-fit):$(fits)" "yes:1" "$what at 4 x 32,768 with 32 GB: no longer fits, told once"
  check_job
  same "$(probe_field told-fit)" no "  ...with 64 GB it fits at its setting: yes, and the state cleared"
done
done_
