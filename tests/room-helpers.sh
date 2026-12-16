# Sourced by the tests of the engine stepping aside (T264, T265; docs/plans/give-way.md, sections 4 and 5) after
# job-helpers.sh and job_install. Order 1 is served at four people and 32,768, whose need on the GPU by C2's sum is 45,136 MiB.
#   mac_gpu MIB        builds/mac with that limit (gpu-mib). 53084 is a Mac with room; 46160, the need and 1,024, one whose
#                      build just fits
#   figures F...       what the stub ioreg answers, one a look (tests/stubs/ioreg), then 2,081 for ever
#   started_before C [BOOT]  builds/<recipe>/start as an earlier start left it: the code C, of this boot or BOOT
#   job                the engine job in the background as launchd runs it, start left as it is; its output in $W/job.out,
#                      emptied first. EJ is its process, NSTARTS the stub engine's starts before it
#   waits              0 once the job waits with a `sleep 60` other than the last one seen (SL); 1 when it started the
#                      engine, ended, or did neither in ten seconds
#   next_look          that wait cut short, so that the job looks again
#   record             the start record's inode: another once it is written again
RD="$DATA/builds/$IR" SL=
export STUB_IOREG="$W/ioreg"
NEED=45136

mac_gpu() { sed "s/^gpu-mib	.*/gpu-mib	$1/" "$DATA/builds/mac" > "$W/mac" && cat "$W/mac" > "$DATA/builds/mac"; }
figures() { : > "$STUB_IOREG"; [ $# = 0 ] || printf '%s\n' "$@" > "$STUB_IOREG"; }
started_before() {
  printf 'auster-record 1\ncode\t%s\naddress\t-\nboot\t%s\ntime\t1790000000\n' "$1" "${2:-$(sysctl -n kern.bootsessionuuid)}" > "$RD/start"
}
job() {
  : > "$W/job.out"; SL=
  NSTARTS=$(starts)
  /bin/bash "$DATA/jobs/auster-engine" >> "$W/job.out" 2>&1 < /dev/null &
  EJ=$!
}
waits() {
  local i p
  for ((i = 0; i < 200; i++)); do
    p=$(pgrep -P "$EJ" -x sleep | head -n 1)
    if [ -n "$p" ] && [ "$p" != "$SL" ] && [ "$(/bin/ps -o command= -p "$p" 2>/dev/null)" = "sleep 60" ]; then SL=$p; return 0; fi
    [ "$(starts)" = "$NSTARTS" ] && kill -0 "$EJ" 2>/dev/null || return 1
    sleep 0.05
  done
  return 1
}
next_look() { kill "$SL" 2>/dev/null; }
record() { stat -f %i "$RD/start"; }
code() { sed -n 's/^code	//p' "$RD/start"; }
fresh() { # LABEL GPU-MIB -> the data root as installed, order 1 serving, that limit
  job_reset
  serving_put "$IB1" "$IMA" 4 32768
  mac_gpu "$2"
  rm -f "$RD/start"
  printf -- '-- %s\n' "$1"
}
