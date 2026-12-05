#!/bin/bash
# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4: M1 to M4 with the devices, and M6's firewall
# half): the test front door (devices/ beside this file) on the Mac's home address, under launchd, in front of a test
# engine on the CPU alone (--device none), so that both run beside the household's engine without touching the GPU.
# Two launch agents, local.auster.test-p4-devices and local.auster.test-p4-engine.
#
#   devices.sh start <model.gguf> [--loopback]
#       Two authorities (m1-authority.sh), the program built, both jobs started; then what to scan and to send.
#       --loopback listens at 127.0.0.1 alone, for a dry run that reaches nothing on the network.
#   devices.sh codes     section 7's two codes, on this terminal: the trust code; then, once the device trusts the
#                        Mac, its pairing code; each step timed. Run it once a device.
#   devices.sh local     a pairing link for this Mac's own Safari, on the loopback listener (M3's cookie without Secure)
#   devices.sh rebuild   the program built again, a different binary, and its job restarted (does the firewall ask
#                        again?). Sessions and pairings live in the program's memory, so devices pair again after it.
#   devices.sh stop      both jobs stopped, every key deleted, the log's events and paths listed
#
# The firewall is the owner's setting: turned on in System Settings before `start` for M6's half, with someone
# watching the screen at `start` and at `rebuild`. This script never reads its state. After the session, the test
# profiles are removed from every device (Settings, General, VPN & Device Management) and that is recorded in
# docs/phase-4.md, with the run folder's summary. Development Mac only: it needs Go (CLAUDE.md, places outside the
# repo).
set -u
W="${AUSTER_P1:-$HOME/Library/Developer/Auster/phase-1}"
BIN="$W/engine/llama-b12359/llama-server"
P4="$HOME/Library/Developer/Auster/phase-4"
G="$HOME/Library/Developer/Auster/go"
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../.." && pwd)
EPORT=18950 TPORT=18951 SPORT=18952 APORT=18956
LABEL=local.auster.test-p4-devices ELABEL=local.auster.test-p4-engine
D="gui/$(id -u)"
CUR="$P4/runs/devices-current"
ADMIN="http://127.0.0.1:$APORT"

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

build() {  # $1 output: the program, its build stamp new each time, so that each build is a different binary
  CGO_ENABLED=0 GOTOOLCHAIN=local GOPATH="$G/path" GOCACHE="$G/cache" "$G/go1.27.4/bin/go" build -C "$HERE/devices" \
    -trimpath -buildvcs=false -ldflags="-s -w -X main.build=$(date +%Y%m%d-%H%M%S)" -o "$1" .
}

running() { [ -s "$CUR" ] || { echo "no run is going: $0 start first" >&2; exit 2; }; RUN=$(cat "$CUR"); }

draw() {  # $1 heading, $2 link: the link's QR code and the link itself, on the alternate screen
  local qr
  qr=$(printf '%s\n' "$2" | osascript -l JavaScript "$HERE/qr.js" 2> /dev/null)
  [ -n "$qr" ] || { echo "the code could not be drawn" >&2; return 1; }
  printf '\033[?1049h\033[H\033[2J%s\n\n%s\n\n%s\n\n' "$1" "$qr" "$2" > /dev/tty
}

case "${1:-}" in
start)
  [ $# -ge 2 ] && [ -f "$2" ] || { echo "usage: $0 start <model.gguf> [--loopback]" >&2; exit 2; }
  [ -e "$CUR" ] && { echo "a run is going: $(cat "$CUR"); $0 stop first" >&2; exit 2; }
  for p in $EPORT $TPORT $SPORT 18953 18954 18955 $APORT; do
    lsof -tiTCP:$p -sTCP:LISTEN > /dev/null 2>&1 && { echo "port $p is in use" >&2; exit 2; }
  done
  NAME="$(scutil --get LocalHostName).local"
  if [ "${3:-}" = --loopback ]; then
    ADDR=127.0.0.1
  else
    IF=$(route -n get default 2> /dev/null | awk '/interface:/ { print $2 }')
    ADDR=$(ipconfig getifaddr "$IF" 2> /dev/null)
    # When the default route's interface has no IPv4 address (a tunnel's, say): the first Ethernet or Wi-Fi
    # interface with a private one.
    if [ -z "$ADDR" ]; then
      for IF in $(ifconfig -l); do
        case $IF in en*) ;; *) continue ;; esac
        a=$(ipconfig getifaddr "$IF" 2> /dev/null)
        case $a in 10.* | 192.168.* | 172.1[6-9].* | 172.2[0-9].* | 172.3[01].*) ADDR=$a; break ;; esac
      done
    fi
    [ -n "$ADDR" ] || { echo "no home address found" >&2; exit 1; }
    echo "listening on $IF"
  fi
  RUN="$P4/runs/devices-$(date +%Y%m%d-%H%M%S)"
  mkdir -p "$RUN" && echo "$RUN" > "$CUR"
  say() { echo "$*" | tee -a "$RUN/summary.txt"; }
  "$HERE/m1-authority.sh" "$RUN" "$NAME" > /dev/null || exit 1
  (umask 077; openssl rand -hex 24 > "$RUN/key")
  sips -z 180 180 "$REPO/docs/brand/app-icon/app-icon-light-1024.png" --out "$RUN/icon.png" > /dev/null 2>&1 ||
    rm -f "$RUN/icon.png"
  build "$RUN/devices" || exit 1
  plist "$ELABEL" "$RUN/engine.log" "$BIN" -m "$2" -c 4096 -np 1 --device none -ngl 0 --host 127.0.0.1 \
    --port "$EPORT" --api-key-file "$RUN/key" --offline --no-slots > "$RUN/engine.plist"
  ICON=()
  [ -f "$RUN/icon.png" ] && ICON=(-icon "$RUN/icon.png")
  plist "$LABEL" "$RUN/devices.log" "$RUN/devices" -dir "$RUN" -name "$NAME" -addr "$ADDR" \
    -engine "http://127.0.0.1:$EPORT" -key "$RUN/key" ${ICON[@]+"${ICON[@]}"} > "$RUN/devices.plist"
  launchctl bootstrap "$D" "$RUN/engine.plist" || exit 1
  ready "http://127.0.0.1:$EPORT/health" || exit 1
  launchctl bootstrap "$D" "$RUN/devices.plist" || exit 1
  ready "http://$ADDR:$TPORT/ping" || exit 1
  say "devices, $(date '+%Y-%m-%d %H:%M'), built with $("$G/go1.27.4/bin/go" version | cut -d' ' -f3)," \
    "in front of llama-server b12359 on the CPU"
  say "signature: $(codesign -dvvv "$RUN/devices" 2>&1 | grep -E '^(Signature=|CodeDirectory |CDHash=)' | tr '\n' ' ')" \
    "quarantine: $(xattr -p com.apple.quarantine "$RUN/devices" 2> /dev/null || echo none)"
  say "launchd: $(launchctl print "$D/$LABEL" | grep -E '^\s*(state|pid) =' | tr -s ' \n' ' ')"
  say "the trust page: http://$ADDR:$TPORT/start   the HTTPS listener: https://$NAME:$SPORT/"
  echo "To send the profile by AirDrop (M2): $RUN/auster.mobileconfig"
  echo "Next: $0 codes, once a device; $0 local, for this Mac's Safari; $0 rebuild, for the firewall; $0 stop."
  ;;
codes)
  running
  read -r S TRUST < <(/usr/bin/curl -s -X POST "$ADMIN/session")
  [ -n "${TRUST:-}" ] || { echo "the test front door did not answer" >&2; exit 1; }
  trap 'printf "\033[?1049l" > /dev/tty' EXIT
  trap 'exit 130' INT
  t0=$(date +%s)
  draw "The trust code (M2, M4). Scan it with the device's Camera. Control-C stops." "$TRUST" || exit 1
  until [ "$(/usr/bin/curl -s "$ADMIN/session?s=$S" | cut -d' ' -f1)" = 1 ]; do sleep 1; done
  t1=$(date +%s)
  PAIR=$(/usr/bin/curl -s -X POST "$ADMIN/code?s=$S")
  draw "Trusted after $((t1 - t0)) s. The pairing code: scan it with the device whose page asked for it. If it shows a
warning about the connection, tap Go Back." "$PAIR" || exit 1
  until [ "$(/usr/bin/curl -s "$ADMIN/session?s=$S" | cut -d' ' -f2)" = 1 ]; do sleep 1; done
  t2=$(date +%s)
  printf '\033[?1049l' > /dev/tty
  trap - EXIT
  echo "session $S: trusted $((t1 - t0)) s after the trust code, paired $((t2 - t1)) s after the pairing code" |
    tee -a "$RUN/summary.txt"
  ;;
local)
  running
  LINK=$(/usr/bin/curl -s -X POST "$ADMIN/local")
  [ -n "$LINK" ] || { echo "the test front door did not answer" >&2; exit 1; }
  open -a Safari "$LINK"
  echo "opened a pairing link for this Mac's Safari on the loopback listener"
  ;;
rebuild)
  running
  build "$RUN/devices.new" || exit 1
  mv "$RUN/devices.new" "$RUN/devices"
  launchctl kickstart -k "$D/$LABEL" || exit 1
  ADDR=$(sed -n 's|.*the trust page: http://\([^:]*\):.*|\1|p' "$RUN/summary.txt" | tail -1)
  ready "http://$ADDR:$TPORT/ping" || exit 1
  echo "rebuilt and restarted, $(date +%H:%M:%S): $(codesign -dvvv "$RUN/devices" 2>&1 | grep '^CDHash=')" |
    tee -a "$RUN/summary.txt"
  ;;
stop)
  running
  for l in "$LABEL" "$ELABEL"; do
    launchctl bootout "$D/$l" 2> /dev/null
    i=0; while launchctl print "$D/$l" > /dev/null 2>&1 && [ $i -lt 20 ]; do sleep 0.5; i=$((i + 1)); done
    launchctl print "$D/$l" > /dev/null 2>&1 && echo "$l is still loaded" >&2
  done
  rm -f "$RUN/key" "$RUN/server-a.key" "$RUN/outside-a.key" "$RUN/server-b.key" "$CUR"
  { echo "events:"; grep ' event ' "$RUN/devices.log" | cut -d' ' -f2-
    echo "TLS handshakes refused, by listener (count, listener: reason):"
    grep 'TLS handshake error' "$RUN/devices.log" |
      sed -E 's/^[^ ]+ [^ ]+ ([a-z]+) http: TLS handshake error from [^ ]+ (.*)$/\1: \2/' | sort | uniq -c
    echo "paths the test front door served (listener, method, path: statuses and count):"
    awk '$3 ~ /^(trust|https|outside|b|local|admin)$/ && $4 ~ /^[A-Z]+$/ { print $3, $4, $5, $6 }' \
      "$RUN/devices.log" | sort | uniq -c | awk '{ printf "  %s %s %s: %s, %d times\n", $2, $3, $4, $5, $1 }'
  } | tee -a "$RUN/summary.txt"
  echo "stopped; keys deleted; run folder: $RUN"
  echo "Remove the test profiles from every device (Settings, General, VPN & Device Management)."
  ;;
*) echo "usage: $0 start <model.gguf> [--loopback] | codes | local | rebuild | stop" >&2; exit 2 ;;
esac
