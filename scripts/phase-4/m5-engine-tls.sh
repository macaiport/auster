#!/bin/bash
# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M5): whether llama-server b12359 serves TLS
# itself, with the --ssl-key-file and --ssl-cert-file its --help lists. A test authority for a made-up `.local`
# name (test-authority.sh beside this file); the engine on the loopback address at a test port, on the CPU alone
# (--device none), so that it runs beside the household's engine without touching the GPU. In order:
#   1. /health over HTTPS, trusted with the test root alone: the TLS version and cipher curl reports;
#   2. the same port asked in plain HTTP, and over HTTPS trusting another root (each should fail);
#   3. a request without the key, over HTTPS (should be refused);
#   4. the chat page (GET /) over HTTPS;
#   5. a streamed answer over HTTPS, and when its chunks arrived (stream-times.py beside this file).
# Every key it makes is deleted when it ends; the certificates stay in the run folder. Development Mac only.
#
#   scripts/phase-4/m5-engine-tls.sh <model.gguf>
set -u
W="${AUSTER_P1:-$HOME/Library/Developer/Auster/phase-1}"
BIN="$W/engine/llama-b12359/llama-server"
P4="$HOME/Library/Developer/Auster/phase-4"
[ $# -eq 1 ] || { echo "usage: $0 <model.gguf>" >&2; exit 2; }
MODEL=$1
HERE=$(cd "$(dirname "$0")" && pwd)
NAME=auster-test.local
PORT=18943
RUN="$P4/runs/m5-$(date +%Y%m%d-%H%M%S)"
[ -f "$MODEL" ] || { echo "no such model: $MODEL" >&2; exit 2; }
if lsof -tiTCP:$PORT -sTCP:LISTEN > /dev/null 2>&1; then echo "port $PORT is in use" >&2; exit 2; fi
mkdir -p "$RUN/other"

say() { echo "$*" | tee -a "$RUN/summary.txt"; }
PID=""
finish() {
  [ -n "$PID" ] && kill "$PID" 2>/dev/null && wait "$PID" 2>/dev/null
  rm -f "$RUN/server.key" "$RUN/other/server.key" "$RUN/key"
}
trap finish EXIT

"$HERE/test-authority.sh" "$RUN" "$NAME" > /dev/null
"$HERE/test-authority.sh" "$RUN/other" "$NAME" > /dev/null
rm -f "$RUN/other/server.key"
(umask 077; openssl rand -hex 24 > "$RUN/key")

C=(/usr/bin/curl -s --max-time 30 --resolve "$NAME:$PORT:127.0.0.1")
H="https://$NAME:$PORT"
"$BIN" -m "$MODEL" -c 4096 -np 1 --device none -ngl 0 --host 127.0.0.1 --port "$PORT" --api-key-file "$RUN/key" \
  --offline --ssl-key-file "$RUN/server.key" --ssl-cert-file "$RUN/server.crt" > "$RUN/server.log" 2>&1 &
PID=$!
i=0
until [ "$("${C[@]}" -o /dev/null -w '%{http_code}' --cacert "$RUN/root.crt" "$H/health")" = 200 ]; do
  kill -0 "$PID" 2>/dev/null || { say "the engine exited: see $RUN/server.log"; tail -8 "$RUN/server.log"; exit 1; }
  i=$((i + 1)); [ $i -lt 600 ] || { say "no /health 200 over HTTPS after 600 s"; exit 1; }
  sleep 1
done
say "M5, $(date +%Y-%m-%d), llama-server b12359, on the CPU, at $H (the name resolved to 127.0.0.1)"
say "1. /health over HTTPS, the test root the only trust: 200, $("${C[@]}" -v -o /dev/null --cacert "$RUN/root.crt" \
  "$H/health" 2>&1 | sed -n 's/^\* SSL connection using //p' | head -1)"
"${C[@]}" -o /dev/null --max-time 5 "http://127.0.0.1:$PORT/health"; e1=$?
"${C[@]}" -o /dev/null --cacert "$RUN/other/root.crt" "$H/health"; e2=$?
say "2. plain HTTP on the same port: curl exit $e1; HTTPS trusting another root: curl exit $e2"
say "3. /v1/models with no key, over HTTPS: $("${C[@]}" -o /dev/null -w '%{http_code}' --cacert "$RUN/root.crt" \
  "$H/v1/models")"
say "4. the chat page over HTTPS, as a browser asks (gzip accepted): $("${C[@]}" --compressed -o /dev/null \
  -w '%{http_code}, %{content_type}, %{size_download} bytes' --cacert "$RUN/root.crt" "$H/"); without gzip: \
$("${C[@]}" -w ' (%{http_code})' --cacert "$RUN/root.crt" "$H/")"
say "5. $(/usr/bin/python3 "$HERE/stream-times.py" "https://127.0.0.1:$PORT" "$RUN/root.crt" "$RUN/key" "$NAME" \
  "a streamed answer over HTTPS")"
say "the engine's own lines on TLS and devices:"
grep -iE 'ssl|https|tls|listening|model buffer size|KV buffer size' "$RUN/server.log" | sort -u | sed 's/^/  /' \
  | tee -a "$RUN/summary.txt"
say "run folder: $RUN"
