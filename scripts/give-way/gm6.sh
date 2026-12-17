#!/bin/bash
# scripts/give-way/gm6.sh: GM6 (docs/plans/give-way.md, section 8). The engine's store of earlier conversations, which it keeps in
# the Mac's ordinary memory up to --cache-ram: how much it takes, whether the limit holds, what a whole conversation takes, what
# going back to one costs with it and without, and what the engine holds of the GPU's memory, idle and after use (GW13). The real engine, started as its job starts it on the 32 GB Mac (the recipe's
# smaller model with its vision part, 4 x 8,192), at a port of its own. To be run by hand on the development Mac, with the
# household's engine stopped first (it refuses while anything else holds more than 6,000 MiB).
#
#   gm6.sh LIMIT[c]...  for each limit in MiB (8192 is the engine's own), and with `c` the engine's own copies of the
#                       conversations it has open, which the job turns off (--no-cache-idle-slots): twelve made-up conversations of about 5,500 tokens, one
#                       after another, then back to the last, to the newest the store can hold, and to the first
ROOT=$(cd "$(dirname "$0")/../.." && pwd -P)
S="$HOME/Library/Developer/Auster/phase-1/store"
REAL="$HOME/Library/Application Support/Auster"
BUILD=b6nvnv5makm7y PORT=18988
W=$(mktemp -d "${TMPDIR%/}/gm6.XXXXXX") || exit 1
EPID=
finish() { [ -z "$EPID" ] || { kill "$EPID" 2> /dev/null; wait "$EPID" 2> /dev/null; }; rm -rf "$W"; }
trap finish EXIT
trap 'exit 1' INT TERM
figure() { ioreg -r -d 1 -w 0 -c IOAccelerator | sed -n 's/.*"PerformanceStatistics".*"Alloc system memory"=\([0-9]*\).*/\1/p' | awk '{ print int($1 / 1048576); exit }'; }
base=$(figure)
echo "before: $base MiB of GPU memory held by every program together"
[ "$base" -le 6000 ] || { echo "Too much is held already: stop the household's engine first (auster stop), and close any game."; exit 1; }
at() { awk -F'\t' -v k="$1" -v i="$2" -v f="$3" '$1 == k && $2 == i { print $f; exit }' "$ROOT/registry.tsv"; }
esha=$(at engine "$(at build "$BUILD" 3)" 7)
ENGINE=$(find "$REAL/engines/$esha/root" -name llama-server -type f)
TEMPLATE="$REAL/store/$(at build "$BUILD" 5)"; [ -f "$TEMPLATE" ] || TEMPLATE="$ROOT/assets/mistralai-Ministral-3-14B-Reasoning-2512.jinja"
/usr/bin/perl -e 'srand 7; open my $f, "<", "/usr/share/dict/words"; chomp(my @w = grep { /^[a-z]{4,7}$/ } <$f>);
  for my $n (1 .. 12) { open my $o, ">", "$ARGV[0]/q$n.json";
    print $o q({"messages":[{"role":"user","content":"), join(" ", map { $w[rand @w] } 1 .. 2600), q( What is the first word?"}],"max_tokens":8,"temperature":0}) }' "$W"
ask() { # N -> "prompt tokens, read again, ms"
  [ "$(figure)" -le 40000 ] || { echo "the whole passed 40,000 MiB: stopped"; exit 1; }
  curl -s --max-time 300 -H 'Content-Type: application/json' -d @"$W/q$1.json" "http://127.0.0.1:$PORT/v1/chat/completions" > "$W/a"
  osascript -l JavaScript -e 'function run(a) { var t = JSON.parse(ObjC.unwrap($.NSString.stringWithContentsOfFileEncodingError(a[0], 4, null))).timings;
    return (t.cache_n + t.prompt_n) + " tokens, " + t.prompt_n + " of them read, in " + Math.round(t.prompt_ms) + " ms"; }' "$W/a"
}
foot() { footprint -p "$EPID" 2> /dev/null | sed -n 's/.*Footprint: \([0-9.]* [KMG]B\).*/\1/p'; }
for a in "$@"; do
  base=$(figure)
  limit=${a%c} copies=(--no-cache-idle-slots); [ "$limit" = "$a" ] || copies=(--cache-idle-slots)
  env -i PATH=/usr/bin:/bin "$ENGINE" -m "$S/Magistral-Small-2509-Q4_K_M.gguf" --mmproj "$S/mmproj-F16-Magistral-Small-2509.gguf" -c 32768 -np 4 \
    --host 127.0.0.1 --port "$PORT" --offline --no-slots --jinja --chat-template-file "$TEMPLATE" --fit off -ngl all \
    --cache-ram "$limit" "${copies[@]}" -lv 4 > "$W/log" 2>&1 & EPID=$!
  for i in $(seq 600); do [ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/health")" = 200 ] && break; sleep 0.2; done
  echo; echo "--cache-ram $limit ${copies[*]}: started, its ordinary memory $(foot), of the GPU's $(($(figure) - base)) MiB more than the $base held just before"
  for n in 1 2 3 4 5 6 7 8 9 10 11 12; do r=$(ask "$n"); [ "$n" != 1 ] && [ "$n" != 12 ] || echo "  conversation $n: $r; its ordinary memory $(foot)"; done
  echo "  the store: $(grep -o 'cache state: .*' "$W/log" | tail -n 1)"
  echo "  one of them: $(grep -o 'tokens, checkpoints: .*' "$W/log" | tail -n 1); left out as too large: $(grep -c 'exceeds cache size limit' "$W/log")"
  echo "  back to conversation 12, still in its place: $(ask 12)"
  echo "  back to conversation 8, in the store if it holds two: $(ask 8)"
  echo "  back to conversation 1: $(ask 1)"
  echo "  without one memory for all: $(grep -o 'idle slots will be .*' "$W/log" | head -n 1)"
  had=$(figure)
  echo "  at the end: its ordinary memory $(foot), of the GPU's $((had - base)) MiB more than before"
  kill "$EPID"; wait "$EPID" 2> /dev/null; EPID=
  sleep 2; echo "  once it has gone: $(figure) MiB held, so it had $((had - $(figure)))"
done
