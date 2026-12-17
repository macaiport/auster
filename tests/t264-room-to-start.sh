# T264: the engine's job looks at the GPU's memory before it starts the engine (docs/plans/give-way.md, sections 4 and 5),
# against the stub ioreg. Room, and the engine starts. No room at three looks: `start` says no-room, nothing is started and
# the wait is `sleep 60`. High at the first look alone is no no-room. After no-room, of this start or the last one of this
# boot, one look with room is not enough and two in a row are, and between them the record is not written again, or `auster
# start` would blame a program that is closed. A look that fails during the wait is no room. The edges: with the development
# Mac's numbers 6,022 MiB starts and 6,023 does not; with the smaller model on a Mac of 32 GB, 5,067 and 5,068; on a Mac whose
# build just fits, 3,072 and 3,073. Each is given for all three looks, since the stub ioreg answers 2,081 after its list, which
# is room. A figure that cannot be had at the start, and a builds/mac that does not read, start as before this change; after
# the first, figures over the line still step aside. After 30 waits the job exits. Mutants: tests/mutants/T264a (no room taken
# for room), T264b (one look with room enough), T264c (the 3,072 left out), T264d (an unreadable figure at the start taken for no room), T264e (a failed look in the wait starts the
# engine), T264f (one look enough for no room), T264g (no-room written at a look with room), T264h (no line when the first
# figure failed), T264i (it waits for ever), T264j (every build allowed what the larger model takes over its sum), T264k (no
# way left between starting and stepping aside).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
. "$TESTS/room-helpers.sh"
engine_set '*' behaviour ok

still_waits() { # LABEL -> the job waits again, and no engine has started
  if waits; then ok "$1"; else bad "$1: $(tail -n 3 "$W/job.out")"; fi
  same "$(starts)" "$NSTARTS" "  ...and nothing is started"
}
starts_now() { # LABEL -> the engine starts; a no-room from before is waited out, since engine_wait takes the first record it finds
  local i
  for ((i = 0; i < 100; i++)); do [ "$(code 2>/dev/null)" = no-room ] && kill -0 "$EJ" 2>/dev/null || break; sleep 0.1; done
  engine_wait
  same "$EJ_CODE $([ -n "$EJ_START" ] && echo engine)" "starting engine" "$1"
}

fresh "a Mac with room" 53084
figures 6022 6022 6022
job; starts_now "6,022 MiB held by others: the engine starts"
grep -q 'no-room' "$W/job.out" && bad "  ...and the log speaks of no-room" || ok "  ...and the log says nothing of room"
engine_job_end

fresh "no room, then room" 53084
figures 6023 6023 6023
job
if waits; then ok "6,023 at three looks: the job waits with sleep 60"; else bad "6,023 at three looks: no wait: $(cat "$W/job.out")"; fi
same "$(code)" no-room "  ...start says no-room"
same "$(sed -n 's/^address	//p' "$RD/start")" - "  ...with - for its address"
same "$(starts)" "$NSTARTS" "  ...and nothing is started"
grep -q ' auster-engine: no-room: other programs hold 6023 MiB of GPU memory, and the engine starts at 6022 MiB or less\. It looks again every 60 s\.$' "$W/job.out" &&
  ok "  ...and the log has both numbers" || bad "  ...the log says: $(cat "$W/job.out")"
was=$(record)
figures 6022; next_look; still_waits "one look with room: it waits for a second"
same "$(record)" "$was" "  ...and the record is not written again"
figures 6023; next_look; still_waits "then one with none: it waits"
figures 6022; next_look; still_waits "  ...and the count begins again"
figures 6022; next_look; starts_now "two looks with room in a row: the engine starts"
same "$(grep -c 'no-room: other programs hold' "$W/job.out")" 1 "the wait is logged once"
engine_job_end

fresh "high at the first look alone" 53084
figures 48000 5000
job; starts_now "an engine that is going, counted at the first look: the engine starts"
grep -q 'no-room' "$W/job.out" && bad "  ...and it said no-room: $(cat "$W/job.out")" || ok "  ...with no no-room"
engine_job_end

fresh "a look that fails during the wait" 53084
figures 12000 12000 12000
job; waits && ok "a game is open: it waits" || bad "it does not wait: $(cat "$W/job.out")"
figures fail; next_look; still_waits "a look that fails is no room"
figures 5000; next_look; still_waits "one look with room"
figures fail; next_look; still_waits "  ...and one that fails after it"
figures 5000; next_look; still_waits "  ...begin the count again"
figures 5000; next_look; starts_now "two looks with room in a row: the engine starts"
engine_job_end

fresh "the last start of this boot was no-room" 53084
started_before no-room
was=$(record)
figures 5000
job; still_waits "room at the first look: it waits for a second"
same "$(record)" "$was" "  ...and the record is not written again, so nothing is blamed for a closed program"
grep -q ' auster-engine: there is room again: the engine starts if there still is in 60 s\.$' "$W/job.out" && ok "  ...and the log says so" || bad "  ...the log says: $(cat "$W/job.out")"
figures 5000; next_look; starts_now "room at the second: the engine starts"
engine_job_end

fresh "another boot's no-room" 53084
started_before no-room 00000000-0000-0000-0000-000000000000
figures 5000
job; starts_now "a no-room of another boot holds nothing back"
engine_job_end

# order 2 without a part, for four at 8,192: 19,087 by the sum, a fiftieth of it 381
small() { fresh "$1" 25559; serving_put "$IB2" "$IMB" 4 8192; }
small "the smaller model on a Mac of 32 GB"
figures 5067 5067 5067
job; starts_now "5,067 MiB held by others: the engine starts"
engine_job_end
small "the same Mac, one more"
figures 5068 5068 5068
job; still_waits "5,068: it waits"
engine_job_end

fresh "a Mac whose build just fits" $((NEED + 1024))
figures 3072 3072 3072
job; starts_now "3,072 MiB held by others: the engine starts"
engine_job_end
fresh "the same Mac, one more" $((NEED + 1024))
figures 3073 3073 3073
job; still_waits "3,073: it waits"
engine_job_end

fresh "no room for half an hour" 53084
figures $(yes 12000 | head -n 40)
job; waits || bad "it does not wait: $(cat "$W/job.out")"
n=0; while kill -0 "$EJ" 2>/dev/null && [ "$n" -lt 35 ]; do next_look; n=$((n + 1)); waits || break; done
if kill -0 "$EJ" 2>/dev/null; then bad "after $n waits it still waits"; engine_job_end
else wait "$EJ"; same "$? $n" "1 30" "after 30 waits it exits, so that launchd starts it on the programs of the day"; fi
same "$(starts) $(code)" "$NSTARTS no-room" "  ...with nothing started, and start at no-room"
EJ=

for f in fail two bare; do
  fresh "a figure that cannot be had ($f)" 53084
  figures "$f" "$f" "$f" "$f" "$f"
  job; starts_now "$f: the engine starts as before"
  figures $((53084 + 5000))
  for i in $(seq 40); do [ -f "$EJ_START/stopped" ] && break; sleep 0.1; done
  same "$(sed 's/^[0-9]* //' "$EJ_START/stopped" 2>/dev/null) $(code)" "TERM no-room" "  ...and figures over the line, once they come, still step aside"
  engine_job_end
done

fresh "a builds/mac that does not read" 53084
printf 'auster-record 1\ngpu-mib\tmuch\n' > "$DATA/builds/mac"
printf 'auster-record 1\tany\n' > "$DATA/builds/network"
figures 60000 60000 60000 60000 60000
job; starts_now "no limit to go by: the engine starts as before"
sleep 2.5
[ -f "$EJ_START/stopped" ] && bad "  ...and it was stopped" || ok "  ...and nothing watches the sum"
engine_job_end
done_
