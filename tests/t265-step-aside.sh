# T265: the watcher beside the engine (docs/plans/give-way.md, section 5), against the stub ioreg and the stub engine. The
# engine steps aside when all programs' GPU memory is over the line at two looks in a row, or at one by more than 1,024 MiB;
# not at the line, nor at one look a little over it. The line is the limit, or on a Mac whose build just fits the need and
# 5,120. Stepping aside is SIGTERM to the engine, with `start` at no-room when it comes, and SIGKILL to one still there after
# a second. Each of the engine's two phrases for a GPU that failed it does the same with the figure low, with 20,000
# bytes of log after it and after the log is cut short; the same words from before this start do nothing. The watcher looks
# every second, and is gone once the engine is. Mutants: tests/mutants/T265a (one look enough near the line), T265b (the
# log's older lines read), T265c (no SIGKILL), T265d (the watcher left behind), T265e (a second look asked for however far
# over), T265f (the line is the limit alone), T265g (a look every 2 s), T265h (start written after the signal), T265i (five seconds
# given to end).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
. "$TESTS/room-helpers.sh"
engine_set '*' behaviour ok
LOGF="$DATA/logs/engine.log"
WP=
trap '[ -z "$WP" ] || kill $WP 2>/dev/null; engine_job_end; install_cleanup' EXIT

serve() { # -> the engine serving, and WP, the watcher
  job; engine_wait
  [ "$EJ_CODE" = starting ] && [ -n "$EJ_START" ] || { bad "the engine did not start: $(cat "$W/job.out")"; done_; }
  WP=$(pgrep -P "$EJ" -f auster-engine | head -n 1)
}
used() { # -> once every figure has been taken, and the look that took the last is over
  local i
  for ((i = 0; i < 150; i++)); do [ -s "$STUB_IOREG" ] || break; [ ! -f "$EJ_START/stopped" ] || break; sleep 0.1; done
  sleep 0.6
}
stays() { [ ! -f "$EJ_START/stopped" ] && kill -0 "$EJ" 2>/dev/null && ok "$1" || bad "$1: it went: $(tail -n 1 "$W/job.out")"; }
goes() { # LABEL LOG-WORDS -> the engine ended by SIGTERM within four seconds, start at no-room when it came, the log's reason
  local i rc
  for ((i = 0; i < 40; i++)); do [ -f "$EJ_START/stopped" ] && break; sleep 0.1; done
  if [ ! -f "$EJ_START/stopped" ]; then bad "$1: the engine stays"; engine_job_end; return; fi
  wait "$EJ"; rc=$?
  same "$rc $(sed 's/^[0-9]* //' "$EJ_START/stopped")" "143 TERM" "$1: the engine is told to end"
  same "$(sed -n 's/^code	//p' "$EJ_START/at-term")" no-room "  ...with start at no-room by then"
  grep -q " auster-engine: no-room: $2, so the engine steps aside\.\$" "$W/job.out" && ok "  ...and the log says why" || bad "  ...the log says: $(cat "$W/job.out")"
  EJ=
}

fresh "near the line" 53084
figures 5000 53584 5000 54108 5000 53084 53084
serve; used
stays "500 over at one look, 1,024 over at one look, and at the line at two: the engine stays"
c=
for ((i = 0; i < 60; i++)); do
  c=$(/bin/ps -o command= -p "$(pgrep -P "$WP" -x sleep | head -n 1)" 2>/dev/null); [ -z "$c" ] || break; sleep 0.05
done
same "$c" "sleep 1" "the watcher waits a second between looks"
figures 53085 53085
goes "1 over at two looks" "all programs hold 53085 MiB of GPU memory, over the line of 53084 MiB"

fresh "far over" 53084
figures 5000 54109
serve
goes "1,025 over at one look" "all programs hold 54109 MiB of GPU memory, over the line of 53084 MiB"

fresh "a Mac whose build just fits" $((NEED + 1024))
figures 3000 50256 50256 50256 50256 50256
serve; used
stays "the need and 5,120 at five looks: the engine stays"
figures 50257 50257
goes "1 over that at two looks" "all programs hold 50257 MiB of GPU memory, over the line of 50256 MiB"

fresh "an engine that does not end" 53084
engine_set '*' term ignore
figures 5000 60000
serve
for ((i = 0; i < 100; i++)); do [ -e "$EJ_START/at-term" ] && break; sleep 0.1; done; t=$(date +%s)
for ((i = 0; i < 100; i++)); do case "$(/bin/ps -o stat= -p "$EJ" 2>/dev/null)" in Z*|'') break ;; esac; sleep 0.1; done; t=$(($(date +%s) - t))
same "$(sed -n 's/^code	//p' "$EJ_START/at-term" 2>/dev/null)" no-room "it was told to end first"
case "$(/bin/ps -o stat= -p "$EJ" 2>/dev/null)" in
  Z*|'') wait "$EJ"; same "$?" 137 "still there after a second: it is killed"; EJ=
    [ "$t" -le 3 ] && ok "  ...and not kept on for longer" || bad "it was killed only $t s after it was told to end" ;;
  *) bad "still there after a second: it lives on"; kill -KILL "$EJ"; wait "$EJ" 2>/dev/null; EJ= ;;
esac
sed '/	term	/d' "$STUB_ENGINE_DIR/config" > "$W/config" && cat "$W/config" > "$STUB_ENGINE_DIR/config"

P1='ggml_metal_synchronize: error: command buffer 3 failed with status 5'
P2='ggml_metal_graph_compute: backend is in error state from a previous command buffer failure - recreate the backend to recover'
filler() { head -c "$1" /dev/zero | tr '\0' 'x' | fold -w 100; echo; }
for P in "$P1" "$P2"; do
  fresh "the engine's words: ${P#*: }" 53084
  { printf '%s\n' "$P1" "$P2"; filler 3000; } > "$LOGF"   # an earlier engine's
  figures
  serve; sleep 2.5
  printf 'srv  log_server_r: done request\n' >> "$LOGF"; sleep 1.5
  stays "the same words from before this start do nothing"
  { printf '%s\n' "$P"; filler 20000; } > "$W/more" && cat "$W/more" >> "$LOGF"
  goes "the words, with 20,000 bytes after them" "the GPU failed the engine, which does not recover"
done

fresh "the log cut short by the check job" 53084
filler 30000 > "$LOGF"
figures
serve; sleep 1.5
: > "$LOGF"; printf '%s\n' "$P1" >> "$LOGF"
goes "the words in the log begun again" "the GPU failed the engine, which does not recover"

fresh "the engine ended by someone else" 53084
figures
serve; sleep 1
[ -n "$WP" ] && kill -0 "$WP" 2>/dev/null && ok "the watcher runs beside the engine" || bad "no watcher runs"
kill "$EJ"; wait "$EJ" 2>/dev/null; EJ=
for ((i = 0; i < 30; i++)); do kill -0 "$WP" 2>/dev/null || break; sleep 0.1; done
kill -0 "$WP" 2>/dev/null && bad "the watcher stays once the engine is gone" || ok "the watcher is gone once the engine is"
same "$(code)" starting "  ...and it wrote nothing in start"
done_
