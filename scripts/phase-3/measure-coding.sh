#!/bin/bash
# Phase 3 of Auster, by hand (docs/plans/coders-companion.md, section 5): one coding candidate, for one person,
# on the loopback address only, with phase 1's engine build and keys. In order:
#   1. section C's figures from the engine's own report at each context (32K, 128K, then 64K, which stays up):
#      weights, cache and working buffers, and the time to /health 200;
#   2. speeds: a prompt of about 8K and of about 32K read, and 128 tokens written after each;
#   3. ten tool calls (tool-calls.py beside this file), their replies kept as the grader's fixtures;
#   4. the coding test (coding-test.json beside this file) twice, at temperature 0, by common/recipe-test.js,
#      and whether the two runs gave the same verdicts;
#   6. the engine's connections (lsof) after each of 3 and 4: it should only accept them, on its port.
# (Item 5, the household's own build as a control, is this script run on its model file.)
#
#   scripts/phase-3/measure-coding.sh <model.gguf> <label> [tool-call temperature, default 0.15]
#
# LONG=1 measures the context range instead (added 2026-12-04): the engine at 128K, the speeds at prompts of
# about 64K and 120K, and long-context.py beside this file at about 32K, 64K and 120K.
# FIGURES_ONLY=1 stops after item 1. The engine runs with -lv 4, as phase 1 measured: at its default verbosity
# b12359 does not print its buffer sizes (the first runs of 2026-12-02 lacked them for that reason).
#
# The household's engine must be stopped first (`auster stop`, the owner's): two engines over the GPU limit
# break both (docs/phase-2.md, section 6). The script refuses while any llama-server runs. The model's own
# chat template is taken out of its file (scripts/phase-2/gguf-template.py) and passed pinned, with --jinja
# for tool calls; its sha256 is in the summary. Keys come from the workspace's keys/, made as phase 1 made
# them, and are never printed. Development Mac only: it needs python3.
set -u
W="${AUSTER_P1:-$HOME/Library/Developer/Auster/phase-1}"
BIN="$W/engine/llama-b12359"
[ $# -ge 2 ] || { echo "usage: $0 <model.gguf> <label> [tool-call temperature]" >&2; exit 2; }
MODEL=$1 LABEL=$2 TEMP=${3:-0.15}
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
PORT=18932
URL="http://127.0.0.1:$PORT"
RUN="$W/runs/p3-$(date +%Y%m%d-%H%M%S)-$LABEL"
K="$W/keys"
PY=/usr/bin/python3
[ -f "$MODEL" ] || { echo "no such model: $MODEL" >&2; exit 2; }
if pgrep -x llama-server > /dev/null; then
  echo "an engine is running: stop the household's first (auster stop), and any other" >&2; exit 2
fi
if lsof -tiTCP:$PORT -sTCP:LISTEN > /dev/null 2>&1; then echo "port $PORT is in use" >&2; exit 2; fi
mkdir -p "$RUN"

umask 077
[ -s "$K/a" ] || openssl rand -hex 24 > "$K/a"
cp "$K/a" "$RUN/keys.txt"
umask 022

now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }
say() { echo "$*" | tee -a "$RUN/summary.txt"; }
json() { $PY -c "import json,sys; d=json.load(open(sys.argv[1])); print($2)" "$1" 2>/dev/null || echo "?"; }

PID=""
stop() { [ -n "$PID" ] && kill "$PID" 2>/dev/null && wait "$PID" 2>/dev/null; PID=""; }
finish() { stop; rm -f "$RUN/keys.txt" "$RUN/ha"; }
trap finish EXIT

start() {  # $1 context. Sets PID and LOAD (seconds from start to /health 200)
  local t0 i=0 code
  t0=$(now)
  "$BIN/llama-server" -m "$MODEL" -c "$1" -np 1 --host 127.0.0.1 --port "$PORT" --api-key-file "$RUN/keys.txt" \
    --offline --no-webui -lv 4 --jinja --chat-template-file "$RUN/template.jinja" > "$RUN/server-$1.log" 2>&1 &
  PID=$!
  while :; do
    code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 2 "$URL/health")
    [ "$code" = 200 ] && break
    kill -0 "$PID" 2>/dev/null || { say "the engine exited while loading at context $1; see $RUN/server-$1.log"; tail -15 "$RUN/server-$1.log"; exit 1; }
    i=$((i + 1)); [ $i -lt 3000 ] || { say "not ready after 600 s at context $1"; exit 1; }
    sleep 0.2
  done
  LOAD=$(echo "$(now) - $t0" | bc)
}

figures() {  # $1 context: the engine's own lines on its buffers
  say "context $1: ${LOAD} s to /health 200"
  grep -E 'model buffer size|KV buffer size|compute buffer size|n_ctx_seq|n_ctx +=' "$RUN/server-$1.log" \
    | sed -E 's/^.*(llama_|srv|load_tensors|init).{0,20}: +//' | sort -u | sed 's/^/  /' | tee -a "$RUN/summary.txt"
}

connections() {  # $1 when: the engine's sockets; any not on its own port is a connection it opened
  lsof -nP -a -p "$PID" -i > "$RUN/lsof-$1.txt" 2>/dev/null
  say "connections after $1: $(($(wc -l < "$RUN/lsof-$1.txt") - 1)) sockets, $(tail -n +2 "$RUN/lsof-$1.txt" | grep -v -c "127.0.0.1:$PORT") not on 127.0.0.1:$PORT"
}

say "== $LABEL: $(basename "$MODEL"), engine b12359, one person, $(date '+%F %T')"
say "template: $($PY "$ROOT/scripts/phase-2/gguf-template.py" "$MODEL" "$RUN/template.jinja" | tr '\n' ' ')"
[ -s "$RUN/template.jinja" ] || { say "the model file carries no chat template"; exit 1; }

speeds() {  # each $n: a prompt of about n tokens read, as phase 1 measured (no prompt cache, 128 tokens written)
printf 'Authorization: Bearer %s\n' "$(cat "$RUN/keys.txt")" > "$RUN/ha"; chmod 600 "$RUN/ha"
for n in "$@"; do
  $PY - "$n" > "$RUN/p$n.json" <<'EOF'
import json, sys
n = int(sys.argv[1])
words = ("def handle(request):\n    user = load_user(request.user_id)\n    if not user.active:\n        return error(403)\n"
         "    items = [item for item in user.cart if item.in_stock]\n    return render('cart.html', items=items)\n\n").split(" ")
text = " ".join(words[i % len(words)] for i in range(int(n * 0.77)))
print(json.dumps({"prompt": text + "\n\nSummarise what this code does in one sentence.", "n_predict": 128,
                  "cache_prompt": False, "temperature": 0, "ignore_eos": True}))
EOF
  code=$(curl -s -o "$RUN/p$n.out" -w '%{http_code}' --max-time 900 -H @"$RUN/ha" -H 'Content-Type: application/json' -d @"$RUN/p$n.json" "$URL/completion")
  say "prompt ~$n: code $code, $(json "$RUN/p$n.out" "'%d tokens read at %.0f tok/s; %d written at %.1f tok/s' % (d['timings']['prompt_n'], d['timings']['prompt_per_second'], d['timings']['predicted_n'], d['timings']['predicted_per_second'])")"
done
}

if [ "${LONG:-}" = 1 ]; then
  start 131072; figures 131072
  speeds 65536 122880
  $PY "$HERE/long-context.py" "$URL" "$RUN/keys.txt" "$RUN" 32768 65536 122880 | tee -a "$RUN/summary.txt"
  connections long-context
  stop; say "run folder: $RUN"; exit 0
fi

# 1. Figures at 32K and 128K, then 64K, which stays up for the rest
for c in 32768 131072; do start $c; figures $c; stop; done
start 65536; figures 65536
[ "${FIGURES_ONLY:-}" = 1 ] && { stop; say "figures only; run folder: $RUN"; exit 0; }

# 2. Speeds
speeds 8192 32768

# 3. Ten tool calls
$PY "$HERE/tool-calls.py" "$URL" "$RUN/keys.txt" "$RUN" "$TEMP" | tee -a "$RUN/summary.txt"
connections tool-calls

# 4. The coding test, twice
for r in 1 2; do
  osascript -l JavaScript "$ROOT/common/recipe-test.js" "$HERE/coding-test.json" "$URL" "$RUN/keys.txt" > "$RUN/coding-$r.txt" 2>&1
  say "coding test run $r: exit $?, $(tail -1 "$RUN/coding-$r.txt")"
done
grep '^Q' "$RUN/coding-1.txt" | cut -d: -f1 > "$RUN/v1"; grep '^Q' "$RUN/coding-2.txt" | cut -d: -f1 > "$RUN/v2"
if cmp -s "$RUN/v1" "$RUN/v2"; then say "the two runs gave the same verdicts"; else say "the two runs differ:"; diff "$RUN/v1" "$RUN/v2" | tee -a "$RUN/summary.txt"; fi
rm -f "$RUN/v1" "$RUN/v2"
connections coding-test

stop
say "run folder: $RUN"
