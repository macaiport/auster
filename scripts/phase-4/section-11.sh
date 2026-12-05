#!/bin/bash
# Phase 4 of Auster, by tool (docs/plans/front-door.md, section 11, "Two measurements by tool before the build's
# first commit"): a test engine, llama-server b12359 on the CPU alone (--device none) under launchd as
# local.auster.test-s11-engine, beside the household's engine, then:
#   1. whether DELETE /v1/stream frees the engine's one slot (-np 1) from an answer kept with X-Conversation-Id:
#      a long answer whose client leaves after 2 s, then the time to the first chunk of a short answer, for
#      (a) no X-Conversation-Id, the control, (b) kept and not deleted, (c) kept, then deleted; and the lookup's
#      answer for the deleted id;
#   2. the chat page's files, listed from the page the engine serves (its index, its manifest, and the precache
#      list in sw.js), each fetched and matched against section 11's patterns.
# The engine is stopped and its key deleted at the end, whatever happened.
#
#   section-11.sh <model.gguf>
#
# Loopback address only. Development Mac only: it needs python3.
set -u
[ $# -eq 1 ] && [ -f "$1" ] || { echo "usage: $0 <model.gguf>" >&2; exit 2; }
W="${AUSTER_P1:-$HOME/Library/Developer/Auster/phase-1}"
BIN="$W/engine/llama-b12359/llama-server"
P4="$HOME/Library/Developer/Auster/phase-4"
HERE=$(cd "$(dirname "$0")" && pwd)
EPORT=18950 ELABEL=local.auster.test-s11-engine
D="gui/$(id -u)"
E="http://127.0.0.1:$EPORT"
lsof -tiTCP:$EPORT -sTCP:LISTEN > /dev/null 2>&1 && { echo "port $EPORT is in use" >&2; exit 2; }
RUN="$P4/runs/s11-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$RUN" || exit 1
say() { echo "$*" | tee -a "$RUN/summary.txt"; }
end() {
  launchctl bootout "$D/$ELABEL" 2> /dev/null
  rm -f "$RUN/key" "$RUN/auth"
  echo "engine stopped; key deleted; run folder: $RUN"
}
trap end EXIT
(umask 077; openssl rand -hex 24 > "$RUN/key" && printf 'Authorization: Bearer %s\n' "$(cat "$RUN/key")" > "$RUN/auth")

printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' \
  '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
  '<plist version="1.0">' '<dict>' "<key>Label</key><string>$ELABEL</string>" '<key>ProgramArguments</key><array>' \
  > "$RUN/engine.plist"
for a in "$BIN" -m "$1" -c 4096 -np 1 --device none -ngl 0 --host 127.0.0.1 --port "$EPORT" \
  --api-key-file "$RUN/key" --offline --no-slots; do
  printf '<string>%s</string>\n' "$a" >> "$RUN/engine.plist"
done
printf '%s\n' '</array>' '<key>RunAtLoad</key><true/>' "<key>StandardOutPath</key><string>$RUN/engine.log</string>" \
  "<key>StandardErrorPath</key><string>$RUN/engine.log</string>" '</dict>' '</plist>' >> "$RUN/engine.plist"
launchctl bootstrap "$D" "$RUN/engine.plist" || exit 1
i=0
until [ "$(/usr/bin/curl -s -o /dev/null -w '%{http_code}' --max-time 2 "$E/health")" = 200 ]; do
  i=$((i + 1)); [ $i -lt 600 ] || { echo "no 200 from $E/health after 600 s" >&2; exit 1; }
  sleep 1
done

say "Section 11's two measurements, $(date +%Y-%m-%d), llama-server b12359 on the CPU, one slot"
S="$HERE/stream-times.py"
st() { /usr/bin/python3 "$S" "$E" - "$RUN/key" - "$1"; }
say "1(a) $(CUT=2 st 'no X-Conversation-Id, the client leaves')"
say "     $(st 'the next answer')"
say "1(b) $(CONV=s11-kept CUT=2 st 'kept, the client leaves')"
say "     lookup while it runs: $(/usr/bin/curl -s -H @"$RUN/auth" -H 'Content-Type: application/json' \
  -d '{"conversation_ids":["s11-kept"]}' "$E/v1/streams/lookup" | tr -d '\n' | cut -c1-200)"
say "     $(st 'the next answer, nothing deleted')"
say "1(c) $(CONV=s11-deleted CUT=2 st 'kept, the client leaves')"
say "     DELETE: $(/usr/bin/curl -s -o /dev/null -w '%{http_code} after %{time_total} s' -X DELETE \
  -H @"$RUN/auth" "$E/v1/stream?conv_id=s11-deleted")"
say "     $(st 'the next answer, after the delete')"
say "     lookup after the delete: $(/usr/bin/curl -s -H @"$RUN/auth" -H 'Content-Type: application/json' \
  -d '{"conversation_ids":["s11-deleted"]}' "$E/v1/streams/lookup" | tr -d '\n' | cut -c1-200)"

g() { /usr/bin/curl -s --compressed -H @"$RUN/auth" "$E$1"; }
g / > "$RUN/index.html"
g /sw.js > "$RUN/sw.js"
g /manifest.webmanifest > "$RUN/manifest.webmanifest"
{
  echo /
  grep -oE '(href|src)="[^"#?]+' "$RUN/index.html" | sed -E 's/^(href|src)="//'
  grep -oE 'url:"[^"]+"' "$RUN/sw.js" | sed -E 's/^url:"//; s/"$//'
  grep -oE '"url":"[^"]+"' "$RUN/sw.js" | sed -E 's/^"url":"//; s/"$//'
  grep -oE '"src": *"[^"]+"' "$RUN/manifest.webmanifest" | sed -E 's/^"src": *"//; s/"$//'
} | grep -vE '^(https?:|data:|//)' | sed -E 's#^\./#/#; s#^([^/])#/\1#' | sort -u > "$RUN/page-files.txt"
matches() {
  case "$1" in
    /) return 0 ;;
    /_app/* | /recommended-mcp/*) return 0 ;;
    /*/*) return 1 ;;
    *.js | *.json | *.webmanifest | *.png | *.ico) return 0 ;;
  esac
  return 1
}
n=0 m=0 miss=""
while read -r p; do
  n=$((n + 1))
  c=$(/usr/bin/curl -s -o /dev/null -w '%{http_code}' --compressed -H @"$RUN/auth" "$E$p")
  if matches "$p"; then m=$((m + 1)); else miss="$miss $p($c)"; fi
  printf '%s %s\n' "$c" "$p" >> "$RUN/page-files-status.txt"
done < "$RUN/page-files.txt"
say "2. the page's files: $n listed (index $(wc -c < "$RUN/index.html" | tr -d ' ') bytes, sw.js" \
  "$(wc -c < "$RUN/sw.js" | tr -d ' ') bytes, manifest $(wc -c < "$RUN/manifest.webmanifest" | tr -d ' ') bytes);" \
  "$m match the patterns; statuses: $(awk '{print $1}' "$RUN/page-files-status.txt" | sort | uniq -c | tr -s ' \n' ' ')"
say "   not matching:${miss:- none}"
