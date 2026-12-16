# T268: the engine's store of earlier conversations is limited by this Mac's memory (docs/plans/v0.1.md, C3): `--cache-ram` is
# what the Mac has beside the build, in all, and the 12,288 MiB for the rest of the Mac, from 2,048 to 8,192 MiB. The
# development Mac, 64 GB with order 1 for four at 32,768: 7,628. A Mac of 32 GB with order 2 and its vision part, for four at
# 8,192, which has 58 MiB over: 2,048. Either side of both bounds; the memory rounded down to a MiB; fewer people leave more.
# A builds/mac that does not read gives 2,048, and the engine starts all the same.
# Mutants: tests/mutants/T268a (the option not passed), T268b (the rest of the Mac left out), T268c (the engine's memory
# outside the GPU left out), T268d (no least), T268e (no most), T268f (an unreadable builds/mac gives the most).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
install_registry "$FX/registry.tsv" v0.1.0 "$IB1" "$IBV" "$IB2"   # serving_put's lines, $IBV's among them
engine_set '*' behaviour ok
MIB=1048576

store() { # -> what the engine was started with after --cache-ram, or `none`; the job ended again
  engine_job; engine_wait
  if [ -n "$EJ_START" ]; then awk 'p { print; f = 1; exit } $0 == "--cache-ram" { p = 1 } END { if (!f) print "none" }' "$EJ_START/args"
  else echo "no start: $EJ_CODE"; fi > "$W/store.out"
  engine_job_end
}
on() { # LABEL BYTES WANT BUILD MODEL PEOPLE CONTEXT
  job_reset
  serving_put "$4" "$5" "$6" "$7"
  sed "s/^memory-bytes	.*/memory-bytes	$2/" "$DATA/builds/mac" > "$W/mac" && cat "$W/mac" > "$DATA/builds/mac"
  store
  same "$(cat "$W/store.out")" "$3" "$1"
}

on "64 GB, order 1 for four at 32,768: 7,628 MiB" $((65536 * MIB)) 7628 "$IB1" "$IMA" 4 32768
on "32 GB, order 2 with its part for four at 8,192: the least, 2,048" $((32768 * MIB)) 2048 "$IBV" "$IMB" 4 8192
# order 1 for four at 32,768 takes 45,620 in all, 57,908 with the rest of the Mac
on "2,047 over: 2,048" $((59955 * MIB)) 2048 "$IB1" "$IMA" 4 32768
on "2,049 over: 2,049" $((59957 * MIB)) 2049 "$IB1" "$IMA" 4 32768
on "a byte less than 2,050 over: 2,049" $((59958 * MIB - 1)) 2049 "$IB1" "$IMA" 4 32768
on "8,191 over: 8,191" $((66099 * MIB)) 8191 "$IB1" "$IMA" 4 32768
on "8,193 over: 8,192, the most" $((66101 * MIB)) 8192 "$IB1" "$IMA" 4 32768
on "two people instead of four, on 60 GB: 4,972 instead of 3,532" $((61440 * MIB)) 4972 "$IB1" "$IMA" 2 32768
on "  ...and four" $((61440 * MIB)) 3532 "$IB1" "$IMA" 4 32768

job_reset
serving_put "$IB1" "$IMA" 4 32768
printf 'auster-record 1\ngpu-mib\tmuch\n' > "$DATA/builds/mac"
printf 'auster-record 1\tany\n' > "$DATA/builds/network"
store
same "$(cat "$W/store.out")" 2048 "a builds/mac that does not read: the least, and the engine starts"
done_
