#!/bin/bash
# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M6): the prototype front door (proto/ beside this
# file), built with the development Mac's Go and run under launchd, in front of a test engine on the CPU alone
# (--device none), so that both run beside the household's engine without touching the GPU. Each is a launch agent
# of its own, labelled local.auster.test-m6 and local.auster.test-m6-engine.
#
#   m6-proto.sh start <model.gguf>   builds it, starts both jobs, and measures:
#     1. the binary's signature as Go's linker leaves it, and whether it carries a quarantine attribute;
#     2. the prototype's job as launchd reports it;
#     3. a streamed answer straight from the engine, then through the prototype in plain HTTP and over HTTPS:
#        whether the chunks arrive as the engine writes them;
#     4. a client that goes away mid-answer, then a short answer straight from the engine, which has one slot and
#        so waits while it still writes for the client that left: first with no proxy, as the control, then with
#        the client going away from the prototype.
#   Then the chat page is driven by hand at the plain HTTP address, which the prototype's log records.
#   m6-proto.sh stop   stops both jobs, lists the paths and statuses the log holds, and deletes every key.
#
# Loopback addresses only: the firewall's half of M6 needs a listener on the home network and someone at the screen.
# Development Mac only: it needs Go (CLAUDE.md, places outside the repo) and python3.
set -u
W="${AUSTER_P1:-$HOME/Library/Developer/Auster/phase-1}"
BIN="$W/engine/llama-b12359/llama-server"
P4="$HOME/Library/Developer/Auster/phase-4"
G="$HOME/Library/Developer/Auster/go"
HERE=$(cd "$(dirname "$0")" && pwd)
NAME=auster-test.local EPORT=18944 SPORT=18945 HPORT=18946
LABEL=local.auster.test-m6 ELABEL=local.auster.test-m6-engine
D="gui/$(id -u)"
CUR="$P4/runs/m6-current"

plist() {  # $1 label, $2 log file, then the program and its arguments
  local label=$1 log=$2 a; shift 2
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' \
    '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
    '<plist version="1.0">' '<dict>' "<key>Label</key><string>$label</string>" '<key>ProgramArguments</key><array>'
  for a in "$@"; do printf '<string>%s</string>\n' "$a"; done
  printf '%s\n' '</array>' '<key>RunAtLoad</key><true/>' "<key>StandardOutPath</key><string>$log</string>" \
    "<key>StandardErrorPath</key><string>$log</string>" '</dict>' '</plist>'
}

ready() {  # $1 URL: waits for 200, up to 600 s
  local i=0
  until [ "$(/usr/bin/curl -s -o /dev/null -w '%{http_code}' --max-time 2 "$1")" = 200 ]; do
    i=$((i + 1)); [ $i -lt 600 ] || { echo "no 200 from $1 after 600 s" >&2; return 1; }
    sleep 1
  done
}

case "${1:-}" in
start)
  [ $# -eq 2 ] && [ -f "$2" ] || { echo "usage: $0 start <model.gguf>" >&2; exit 2; }
  [ -e "$CUR" ] && { echo "a run is going: $(cat "$CUR"); $0 stop first" >&2; exit 2; }
  for p in $EPORT $SPORT $HPORT; do
    lsof -tiTCP:$p -sTCP:LISTEN > /dev/null 2>&1 && { echo "port $p is in use" >&2; exit 2; }
  done
  RUN="$P4/runs/m6-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$RUN" && echo "$RUN" > "$CUR"
  say() { echo "$*" | tee -a "$RUN/summary.txt"; }
  "$HERE/test-authority.sh" "$RUN" "$NAME" > /dev/null || exit 1
  (umask 077; openssl rand -hex 24 > "$RUN/key")
  CGO_ENABLED=0 GOTOOLCHAIN=local GOPATH="$G/path" GOCACHE="$G/cache" "$G/go1.27.4/bin/go" build -C "$HERE/proto" \
    -trimpath -buildvcs=false -ldflags='-s -w' -o "$RUN/frontdoor" . || exit 1
  plist "$ELABEL" "$RUN/engine.log" "$BIN" -m "$2" -c 4096 -np 1 --device none -ngl 0 --host 127.0.0.1 \
    --port "$EPORT" --api-key-file "$RUN/key" --offline > "$RUN/engine.plist"
  plist "$LABEL" "$RUN/proto.log" "$RUN/frontdoor" -engine "http://127.0.0.1:$EPORT" -key "$RUN/key" \
    -http "127.0.0.1:$HPORT" -https "127.0.0.1:$SPORT" -cert "$RUN/server.crt" -tlskey "$RUN/server.key" \
    > "$RUN/proto.plist"
  launchctl bootstrap "$D" "$RUN/engine.plist" || exit 1
  ready "http://127.0.0.1:$EPORT/health" || exit 1
  launchctl bootstrap "$D" "$RUN/proto.plist" || exit 1
  ready "http://127.0.0.1:$HPORT/health" || exit 1
  say "M6, $(date +%Y-%m-%d), the prototype built with $("$G/go1.27.4/bin/go" version | cut -d' ' -f3), in front of" \
    "llama-server b12359 on the CPU"
  say "1. $(codesign -dv "$RUN/frontdoor" 2>&1 | grep -E '^(Signature|CodeDirectory)' | tr '\n' ' ')" \
    "quarantine: $(xattr -p com.apple.quarantine "$RUN/frontdoor" 2>/dev/null || echo none)"
  say "2. launchd: $(launchctl print "$D/$LABEL" | grep -E '^\s*(state|pid) =' | tr -s ' \n' ' ')"
  S="$HERE/stream-times.py"
  say "3. $(/usr/bin/python3 "$S" "http://127.0.0.1:$EPORT" - "$RUN/key" - "straight from the engine")"
  say "   $(/usr/bin/python3 "$S" "http://127.0.0.1:$HPORT" - - - "through the prototype, plain HTTP")"
  say "   $(/usr/bin/python3 "$S" "https://127.0.0.1:$SPORT" "$RUN/root.crt" - "$NAME" "through the prototype, HTTPS")"
  say "4. $(CUT=2 /usr/bin/python3 "$S" "http://127.0.0.1:$EPORT" - "$RUN/key" - "control, a client that leaves the engine")"
  say "   $(/usr/bin/python3 "$S" "http://127.0.0.1:$EPORT" - "$RUN/key" - "the next answer, straight from the engine")"
  say "   $(CUT=2 /usr/bin/python3 "$S" "http://127.0.0.1:$HPORT" - - - "a client that leaves the prototype")"
  say "   $(/usr/bin/python3 "$S" "http://127.0.0.1:$EPORT" - "$RUN/key" - "the next answer, straight from the engine")"
  say "the chat page, to drive by hand: http://127.0.0.1:$HPORT/ (then $0 stop)"
  ;;
stop)
  [ -s "$CUR" ] || { echo "no run is going" >&2; exit 2; }
  RUN=$(cat "$CUR")
  launchctl bootout "$D/$LABEL" 2>/dev/null
  launchctl bootout "$D/$ELABEL" 2>/dev/null
  rm -f "$RUN/key" "$RUN/server.key" "$CUR"
  echo "paths the prototype passed (listener, method, path: statuses and count):" | tee -a "$RUN/summary.txt"
  awk '{ print $3, $4, $5, $6 }' "$RUN/proto.log" | sort | uniq -c \
    | awk '{ printf "  %s %s %s: %s, %d times\n", $2, $3, $4, $5, $1 }' | tee -a "$RUN/summary.txt"
  echo "stopped; keys deleted; run folder: $RUN"
  ;;
*) echo "usage: $0 start <model.gguf> | stop" >&2; exit 2 ;;
esac
