#!/bin/bash
# Phase 2 of Auster, by hand (D12; docs/phase-2.md, "Still open"): the speeds and start time of the engine
# Auster installed, running under launchd with ProcessType Interactive, against phase 1's figures for the
# same model from a shell. It sends the requests scripts/phase-1/measure-server.sh sent, word for word, to
# the installed engine on 127.0.0.1, with Auster's own probe key. It starts no engine of its own.
#
#   scripts/phase-2/measure-launchd.sh [--restart]
#
# --restart first runs `auster restart` (launchd's kickstart, then Auster's server check) and times the
# engine from the command to /health 200. Without it the engine is not touched. Run over SSH, it also shows
# whether launchctl works there (D12).
#
# The probe key is read from the data root's keys/probe and written only into a header file in a private
# temporary folder, removed on any exit; it is never printed. The development Mac only: it needs python3.
# AUSTER_DATA overrides the data root, for trying the script against a stand-in.
#
# Phase 1's figures for this model from a shell (Mistral Small 4, UD-IQ3_S, context 131072, four slots,
# 2026-11-26): ready 2.4 s after a start and 2.6 s after a restart, with the file in memory; a ~1K prompt
# read at 1473 tok/s and 128 tokens written at 77.9; a ~8K prompt read at 977 and 128 written at 62.3; two
# at once 59.6 tok/s each, both done in 4.6 s.
set -u
RESTART=no
case "${1:-}" in
  --restart) RESTART=yes ;;
  '') ;;
  *) echo "usage: $0 [--restart]" >&2; exit 2 ;;
esac
DATA="${AUSTER_DATA:-$HOME/Library/Application Support/Auster}"
LABEL=local.auster.engine
W="${AUSTER_P1:-$HOME/Library/Developer/Auster/phase-1}"
RUN="$W/runs/$(date +%Y%m%d-%H%M%S)-launchd"
PY=/usr/bin/python3
HERE=$(cd "$(dirname "$0")" && pwd)

[ -x "$PY" ] || { echo "$PY is missing: this script is for the development Mac" >&2; exit 2; }
[ -f "$DATA/keys/probe" ] || { echo "no probe key in $DATA/keys: is Auster installed for this account?" >&2; exit 2; }
IFS= read -r key < "$DATA/keys/probe"
[[ $key =~ ^[0-9a-f]{32}$ ]] || { echo "keys/probe does not hold a key of Auster's form" >&2; exit 2; }
T=$(mktemp -d "${TMPDIR:-/tmp}/auster-measure.XXXXXX") || exit 2
trap 'rm -rf "$T"' EXIT
trap 'exit 130' INT TERM
( umask 077; printf 'Authorization: Bearer %s\n' "$key" > "$T/h" )
key=
mkdir -p "$RUN"

now() { perl -MTime::HiRes=time -e 'printf "%.3f\n", time'; }
say() { echo "$*" | tee -a "$RUN/summary.txt"; }
json() { $PY -c "import json,sys; d=json.load(open(sys.argv[1])); print($2)" "$1" 2>/dev/null || echo "?"; }
health() { curl -s -o /dev/null -w '%{http_code}' --max-time 2 "$URL/health"; }
post() {  # $1 path, $2 body file, $3 output file; prints the HTTP code
  curl -s -o "$3" -w '%{http_code}' --max-time 900 -H @"$T/h" -H 'Content-Type: application/json' -d @"$2" "$URL$1"
}
engine() {  # -> PID, PPID_, PORT, CTX, NP, BUILD of the engine job's process, read from launchd and ps. The job is
  # found in the gui domain by `launchctl print`, as Auster's own commands find it (au_job_loaded), so that a run
  # over SSH sees what `auster restart` sees
  local p
  p=$(launchctl print "gui/$(id -u)/$LABEL" 2>&1) || { LAUNCHCTL_SAYS=$(echo "$p" | head -2 | tr '\n' ' '); return 2; }
  PID=$(echo "$p" | sed -n 's/^[[:space:]]pid = \([0-9][0-9]*\)$/\1/p' | head -1)
  [ -n "$PID" ] || return 1
  local a; a=" $(ps -o args= -p "$PID") "
  PPID_=$(ps -o ppid= -p "$PID" | tr -d ' ')
  PORT=$(echo "$a" | sed -n 's/.* --port \([0-9][0-9]*\) .*/\1/p')
  CTX=$(echo "$a" | sed -n 's/.* -c \([0-9][0-9]*\) .*/\1/p')
  NP=$(echo "$a" | sed -n 's/.* -np \([0-9][0-9]*\) .*/\1/p')
  BUILD=$(echo "$a" | sed -n 's/.* --alias \([^ ]*\) .*/\1/p')
  [ -n "$PORT" ]
}

engine; rc=$?
case $rc in
  0) ;;
  2) echo "launchctl print gui/$(id -u)/$LABEL failed$( [ -n "${SSH_CONNECTION:-}" ] && echo ' over SSH'): $LAUNCHCTL_SAYS" >&2; exit 1 ;;
  *) echo "launchd knows the job $LABEL but shows no running engine process for it" >&2; exit 1 ;;
esac
URL="http://127.0.0.1:$PORT"
PT=$(/usr/libexec/PlistBuddy -c 'Print :ProcessType' "$HOME/Library/LaunchAgents/$LABEL.plist" 2>/dev/null)

say "== the installed engine under launchd, $(date '+%F %T')"
say "job: process $PID, its parent $PPID_ ($( [ "$PPID_" = 1 ] && echo launchd || echo 'not launchd')), ProcessType ${PT:-not set}; build $BUILD, context $CTX, slots $NP; over SSH: $( [ -n "${SSH_CONNECTION:-}" ] && echo yes || echo no)"
say "conditions: CPU idle $(top -l 2 -n 0 | grep 'CPU usage' | tail -1 | sed -E 's/.* ([0-9.]+)% idle.*/\1/')%, GPU $(ioreg -r -d 1 -w 0 -c IOAccelerator | grep -o '"Device Utilization %"=[0-9]*' | head -1 | cut -d= -f2)% busy, game or model processes $(pgrep -f 'wineserver|wine64|steam_osx|llama-server' | wc -l | tr -d ' ') (the engine included)"
[ "$(health)" = 200 ] || { say "the engine does not answer /health with 200 now; nothing measured"; exit 1; }

if [ "$RESTART" = yes ]; then
  OLD=$PID
  t0=$(now)
  "$DATA/bin/auster" restart > "$RUN/restart.out" 2>&1 & RP=$!
  i=0; down=no
  while [ $i -lt 150 ]; do  # up to 15 s for the old engine to stop answering
    [ "$(health)" = 200 ] || { down=yes; break; }
    i=$((i + 1)); sleep 0.1
  done
  if [ "$down" = no ]; then
    wait "$RP"; rc=$?
    say "restart: the engine still answered 15 s after \`auster restart\` (exit $rc): $(tr '\n' ' ' < "$RUN/restart.out")"
    exit 1
  fi
  i=0
  until [ "$(health)" = 200 ]; do
    i=$((i + 1)); [ $i -lt 6000 ] || { say "restart: no /health 200 within 600 s; see $RUN/restart.out and Auster's logs/engine.log"; exit 1; }
    sleep 0.1
  done
  t1=$(now)
  wait "$RP"; rc=$?
  engine || { say "restart: launchd shows no running engine afterwards"; exit 1; }
  say "restart: $(echo "$t1 - $t0" | bc) s from \`auster restart\` to /health 200 (a new process: $( [ "$PID" != "$OLD" ] && echo yes || echo no)); auster restart exit $rc: $(tr '\n' ' ' < "$RUN/restart.out")"
  say "first answer: $($PY "$HERE/../phase-1/chat.py" "$URL/v1/chat/completions" "$DATA/keys/probe" - "Say hello in five words." | head -1)"
fi

# Prompt and generation speed at each prompt size (no prompt cache, fixed length of answer), as phase 1
for n in 1024 8192; do
  $PY - "$n" > "$RUN/p$n.json" <<'EOF'
import json, sys
n = int(sys.argv[1])
words = ("The household keeps its notes in one place so that anyone can find the list for the week, "
         "the times of the school run, the numbers for the plumber and the plan for the garden. ").split()
text = " ".join(f"{words[i % len(words)]}{'' if i % 37 else ' (' + str(i) + ')'}" for i in range(int(n * 0.8)))
print(json.dumps({"prompt": text + "\n\nSummarise the notes above in one sentence.", "n_predict": 128,
                  "cache_prompt": False, "temperature": 0, "ignore_eos": True}))
EOF
  code=$(post /completion "$RUN/p$n.json" "$RUN/p$n.out")
  say "prompt ~$n: code $code, $(json "$RUN/p$n.out" "'%d tokens read at %.0f tok/s; %d written at %.1f tok/s' % (d['timings']['prompt_n'], d['timings']['prompt_per_second'], d['timings']['predicted_n'], d['timings']['predicted_per_second'])")"
done

# Two people at once
if [ "${NP:-1}" -ge 2 ]; then
  M="marker-$(openssl rand -hex 6)"
  for n in a b; do
    printf '{"prompt":"Write a short story about a lighthouse keeper (%s %s).","n_predict":256,"cache_prompt":false,"ignore_eos":true}' "$n" "$M" > "$RUN/two-$n.json"
  done
  t0=$(now)
  post /completion "$RUN/two-a.json" "$RUN/two-a.out" > "$RUN/two-a.code" & PA=$!
  post /completion "$RUN/two-b.json" "$RUN/two-b.out" > "$RUN/two-b.code" & PB=$!
  wait "$PA" "$PB"
  t1=$(now)
  say "two at once: a $(json "$RUN/two-a.out" "'%.1f tok/s' % d['timings']['predicted_per_second']"), b $(json "$RUN/two-b.out" "'%.1f tok/s' % d['timings']['predicted_per_second']"), both done in $(echo "$t1 - $t0" | bc) s"
fi
say "run folder: $RUN"
