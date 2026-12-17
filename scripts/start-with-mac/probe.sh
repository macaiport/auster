#!/bin/bash
# scripts/start-with-mac/probe.sh: STM1 to STM5 (docs/plans/start-with-mac.md, section 6), by hand, on a Mac that has Auster and
# whose restart its owner has agreed to. What an engine, the network and launchd do when the Mac has started and the account that
# installed Auster has not logged in. Copied to that Mac, then, from the account that installed Auster:
#
#   sudo /bin/bash probe.sh install   writes two job files for the whole Mac, which start nothing before the next restart. Then
#                                     restart, leave the Mac at its login window for ten minutes, and log in. (FileVault on: unlock
#                                     it with another account, or with this one and log out again, then the ten minutes)
#   /bin/bash probe.sh read           what was found, for whoever keeps the measurements
#   sudo /bin/bash probe.sh remove    both job files deleted at once; they go by themselves twenty minutes after the restart
#
# and on the development Mac, meanwhile:
#
#   probe.sh listen                   each time the made-up name is heard on the home network, until Control-C
#
# The first job, local.auster-probe.run, runs this file as that account, never as root, and writes in one folder of its own,
# ~/Library/Application Support/Auster-probe. Auster's own folder is only read. Its engine is Auster's, on 127.0.0.1 at a port of its
# own, and is never in memory beside Auster's: it starts only while the account has no session and no program of its Auster
# runs, and is looked after every second and ended the moment either is no longer so. The second, local.auster-probe.clean, is
# root's, holds one fixed line and no file, and takes both job files away.
# The log names no account, address, network or Mac, and holds no key and no conversation. PROBE_DIR, PROBE_DATA, PROBE_DOMAIN and
# PROBE_ALONE are for trying it out with stand-ins.
set -u
export LC_ALL=C PATH=/usr/bin:/bin:/usr/sbin:/sbin
RUN=local.auster-probe.run CLEAN=local.auster-probe.clean
RUN_FILE=/Library/LaunchDaemons/local.auster-probe.run.plist CLEAN_FILE=/Library/LaunchDaemons/local.auster-probe.clean.plist
TYPE=_auster-probe._tcp NAME=auster-probe.local
PORT=18997 EVERY=10 LONGEST=1500 FIRST=300   # seconds: between two lines; how long after the Mac's start it goes on; the latest STM4
ROOM=4096                                    # MiB of GPU memory in use above which its engine does not start
die() { echo "$*" >&2; exit 1; }

# --- as root, at the owner's hand
xml() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }
plist() { # LABEL USER-OR-NOTHING ARG... -> a job file that starts with the Mac
  local label=$1 user=$2 a; shift 2
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' \
    '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
    '<plist version="1.0">' '<dict>' '	<key>Label</key>' "	<string>$label</string>" '	<key>ProgramArguments</key>' '	<array>'
  for a in "$@"; do printf '		<string>%s</string>\n' "$(xml "$a")"; done
  printf '%s\n' '	</array>' '	<key>RunAtLoad</key>' '	<true/>'
  [ -z "$user" ] || printf '%s\n' '	<key>UserName</key>' "	<string>$(xml "$user")</string>" '	<key>KeepAlive</key>' '	<true/>' \
    '	<key>ThrottleInterval</key>' '	<integer>30</integer>' '	<key>ProcessType</key>' '	<string>Interactive</string>'
  printf '%s\n' '</dict>' '</plist>'
}
delete_files() { rm -f /Library/LaunchDaemons/local.auster-probe.run.plist /Library/LaunchDaemons/local.auster-probe.clean.plist; }
CLEAN_LINE='sleep 1200; rm -f /Library/LaunchDaemons/local.auster-probe.run.plist /Library/LaunchDaemons/local.auster-probe.clean.plist; launchctl bootout system/local.auster-probe.run; launchctl bootout system/local.auster-probe.clean'
install_jobs() {
  local user home dir f
  [ "$(id -u)" = 0 ] || die "It needs sudo: sudo /bin/bash \"$0\" install"
  user=${SUDO_USER:-}
  [ -n "$user" ] && [ "$user" != root ] || die "Run it with sudo, from the account that installed Auster."
  home=$(dscl . -read "/Users/$user" NFSHomeDirectory | sed -n 's/^NFSHomeDirectory: //p')
  [ -f "$home/Library/Application Support/Auster/jobs/auster-engine" ] || die "This account has no Auster installed, so there is nothing to measure. Nothing was written."
  for f in "$RUN_FILE" "$CLEAN_FILE"; do [ ! -e "$f" ] || die "$f is there already. Take it away with: sudo /bin/bash \"$0\" remove"; done
  dir="$home/Library/Application Support/Auster-probe"
  # root writes nothing in the account's own folders: the account does
  sudo -u "$user" /bin/bash -c '[ ! -L "$1" ] && mkdir -p -m 700 "$1" && cp "$2" "$1/probe.sh"' _ "$dir" "$0" || die "$dir could not be made."
  umask 022
  plist "$RUN" "$user" /bin/bash "$dir/probe.sh" run > "$RUN_FILE" && plist "$CLEAN" "" /bin/bash -c "$CLEAN_LINE" > "$CLEAN_FILE" &&
    plutil -lint "$RUN_FILE" "$CLEAN_FILE" > /dev/null || { delete_files; die "The job files could not be written. Nothing is left of them."; }
  echo "Ready. Nothing runs before the next restart. Restart this Mac, leave it at the login window for ten minutes, then log in."
  if fdesetup status 2> /dev/null | grep -q 'FileVault is On'; then
    echo "FileVault is on: unlock the Mac with another account if it has one; otherwise with this one, then log out and leave it for the ten minutes."
  fi
}
remove_jobs() {
  [ "$(id -u)" = 0 ] || die "It needs sudo: sudo /bin/bash \"$0\" remove"
  delete_files
  launchctl bootout "system/$RUN" 2> /dev/null; launchctl bootout "system/$CLEAN" 2> /dev/null
  echo "Both jobs are gone. The folder Auster-probe, in this account's Library/Application Support, holds the log; delete it once it has been read."
}

# --- the first job, as the account
P=${PROBE_DIR:-${HOME:-$(dscl . -read "/Users/$(id -un)" NFSHomeDirectory | sed -n 's/^NFSHomeDirectory: //p')}/Library/Application Support/Auster-probe}
DATA=${PROBE_DATA:-${P%/Auster-probe}/Auster}
DOMAIN=${PROBE_DOMAIN:-system}
ME=$(id -u)
up() { # -> seconds since the Mac started
  echo $(($(date +%s) - $(sysctl -n kern.boottime | sed 's/^{ sec = \([0-9]*\).*/\1/')))
}
line() { printf '%s up=%s %s\n' "$(date +%H:%M:%S)" "$(up)" "$*" >> "$P/log"; }
figure() { ioreg -r -d 1 -w 0 -c IOAccelerator | sed -n 's/.*"PerformanceStatistics".*"Alloc system memory"=\([0-9]*\).*/\1/p' | awk '{ print int($1 / 1048576); exit }'; }
room() { local f; f=$(figure); [ -n "$f" ] && [ "$f" -le "$ROOM" ]; }   # -> 0 when so little of the GPU's memory is in use that the engine fits
alone() { # -> 0 while the account has no session and nothing of its Auster runs; EPID is the engine of this script's own
  [ -z "${PROBE_ALONE:-}" ] || { [ -e "$PROBE_ALONE" ]; return; }
  ! pgrep -u "$ME" -x loginwindow > /dev/null && ! pgrep -u "$ME" -f "$DATA/jobs/auster-engine" > /dev/null &&
    ! pgrep -u "$ME" -f "$DATA/engines/.*llama-server" | grep -qvx "${EPID:-0}"
}
screen() { # -> whose session has the screen, with no name: nobody, this (the account's) or another
  case "$(stat -f %u /dev/console)" in 0) echo nobody ;; "$ME") echo this ;; *) echo another ;; esac
}
ports() { # -> the hardware ports that have an address, by kind
  networksetup -listallhardwareports | awk -F': ' '/^Hardware Port/ { p = $2 } /^Device/ { print $2 "\t" p }' | while IFS=$'\t' read -r d p; do
    [ -z "$(ipconfig getifaddr "$d" 2> /dev/null)" ] || printf '%s,' "$p" | tr ' ' '-'
  done
}
tick() { # a line every EVERY seconds: STM2 and STM5
  local gui=no
  launchctl print "gui/$ME" > /dev/null 2>&1 && gui=yes
  line "tick screen=$(screen) gui=$gui alone=$(alone && echo yes || echo no) room=$(room && echo yes || echo no) ports=$(ports) gpu=$(figure)" \
    "$(pmset -g assertions | awk '$1 == "PreventUserIdleSystemSleep" || $1 == "PreventSystemSleep" { printf "%s=%s ", $1, $2 }')"
}
trial() { # STM1: the engine's devices, one short answer, osascript's JSON and a name on the network, while the account is out
  local r engine model prog i code t0 ask= EPID=
  r=$(cat "$DATA"/builds/r*/serving 2> /dev/null)
  engine=$(printf '%s\n' "$r" | awk -F'\t' '$1 == "engine" { print $7; exit }')
  model=$(printf '%s\n' "$r" | awk -F'\t' '$1 == "model" { print $7; exit }')
  prog=$(find "$DATA/engines/$engine/root" -type f -name llama-server | head -n 1)
  [ -n "$prog" ] && [ -f "$DATA/store/$model" ] || { line "trial: Auster's engine or model was not found"; return 1; }
  line "trial: begins, $(figure) MiB of GPU memory in use"
  line "osascript: $(osascript -l JavaScript -e 'JSON.stringify({ a: [1, "two"] })' 2>&1 | head -n 1)"
  dns-sd -P "Auster probe" "$TYPE" local 9 "$NAME" 192.0.2.1 > /dev/null 2>&1 & i=$!
  ( sleep 60; kill "$i" 2> /dev/null ) &
  line "announced: $NAME, for a minute"
  env -i PATH="$PATH" "$prog" --list-devices 2>&1 | sed -n '/^Available devices/,$p' | while IFS= read -r i; do line "device: $i"; done
  alone || { line "trial: the account is back, so no engine was started"; return 1; }
  t0=$SECONDS
  env -i PATH="$PATH" "$prog" -m "$DATA/store/$model" -c 2048 -np 1 --host 127.0.0.1 --port "$PORT" --offline --no-slots \
    --fit off -ngl all --cache-ram 0 > "$P/engine.out" 2>&1 & EPID=$!
  while :; do
    alone || { kill -KILL "$EPID"; wait "$EPID" 2> /dev/null; [ -z "$ask" ] || kill "$ask" 2> /dev/null; line "trial: the account is back, its engine was ended"; return 1; }
    kill -0 "$EPID" 2> /dev/null || { line "trial: the engine ended by itself: $(tail -n 1 "$P/engine.out" | sed "s|$DATA|DATA|g")"; return 1; }
    [ $((SECONDS - t0)) -lt 300 ] || { kill -KILL "$EPID"; line "trial: no answer in 300 s"; return 1; }
    if [ -z "$ask" ]; then
      code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 1 "http://127.0.0.1:$PORT/health")
      if [ "$code" = 200 ]; then
        line "engine: ready $((SECONDS - t0)) s after its start, $(figure) MiB of GPU memory in use"
        curl -s --max-time 200 -H 'Content-Type: application/json' -d '{"prompt":"The lighthouse keeper wrote:","n_predict":64,"ignore_eos":true}' \
          "http://127.0.0.1:$PORT/completion" > "$P/answer" & ask=$!
      fi
    elif ! kill -0 "$ask" 2> /dev/null; then
      i=$(plutil -extract timings.predicted_per_second raw -o - "$P/answer" 2> /dev/null) &&
        line "answer: $((SECONDS - t0)) s after the engine's start, $(plutil -extract timings.predicted_n raw -o - "$P/answer") tokens at $i a second" ||
        line "answer: not one: $(head -c 200 "$P/answer")"
      kill -TERM "$EPID"; for i in $(seq 100); do kill -0 "$EPID" 2> /dev/null || break; sleep 0.1; done; kill -KILL "$EPID" 2> /dev/null; wait "$EPID" 2> /dev/null
      grep -iE 'GPU name|offloaded .* layers' "$P/engine.out" | head -n 4 | while IFS= read -r i; do line "engine said: $i"; done
      : > "$P/answered-$BOOT"
      return 0
    fi
    sleep 1
  done
}
end_once() { # STM4: the account ends its own job's process, with a child beside it, by what launchctl says its number is
  local p
  sleep 900 & echo $! > "$P/child"
  p=$(launchctl print "$DOMAIN/$RUN" 2> /dev/null | sed -n 's/^[[:space:]]*pid = \([0-9]*\)$/\1/p' | head -n 1)
  line "ends itself: $([ "$p" = "$$" ] && echo "launchctl gives its own number" || echo "launchctl gives [$p], and it is $$")"
  date +%s > "$P/ended-$BOOT"
  [ "$p" = "$$" ] || return
  kill -TERM "$p"; sleep 5; line "STM4: still here five seconds after the signal"
}
run_job() {
  local t= c
  umask 077; cd "$P" || exit 1
  exec < /dev/null >> "$P/errors" 2>&1
  BOOT=$(sysctl -n kern.bootsessionuuid)
  c=unset; [ -z "${TMPDIR:-}" ] || { [ -w "$TMPDIR" ] && c=writable || c=not-writable; }
  line "start screen=$(screen) group=$(id -gn) HOME=$([ "${HOME:-}/Library/Application Support/Auster-probe" = "$P" ] && echo its-own || echo "${HOME:+another}") TMPDIR=$c $(fdesetup status 2>&1 | head -n 1)"
  if [ -f "$P/ended-$BOOT" ] && [ ! -f "$P/back-$BOOT" ]; then
    : > "$P/back-$BOOT"; c=$(cat "$P/child")
    line "STM4: started again $(($(date +%s) - $(cat "$P/ended-$BOOT"))) s after it ended itself; the child it left is $(kill -0 "$c" 2> /dev/null && echo 'still there' || echo gone)"
  else
    line "pmset: $(pmset -g | awk '$1 ~ /^(sleep|displaysleep|standby|powernap|womp)$/ { printf "%s=%s ", $1, $2 }')"
  fi
  caffeinate -i -w $$ &
  while [ "$(up)" -lt "$LONGEST" ]; do
    tick
    if [ -z "$t" ] || ! kill -0 "$t" 2> /dev/null; then
      t=
      if [ ! -f "$P/ended-$BOOT" ] && { [ -f "$P/answered-$BOOT" ] || [ "$(up)" -ge "$FIRST" ]; }; then end_once; fi
      if [ ! -f "$P/answered-$BOOT" ] && alone && room; then trial & t=$!; fi
    fi
    sleep "$EVERY"
  done
  line "done"
  while :; do sleep 3600; done   # if it ended, launchd would start it again; the second job takes it away
}

read_log() {
  [ -f "$P/log" ] || die "There is no log: the Mac has not been restarted since the job files were written, or they did not run."
  grep -v ' tick ' "$P/log"
  echo "--- the session and the network, at each change"
  awk '/ tick / { k = $4 " " $5 " " $6 " " $7 " " $8; if (k != last) print $1, $2, k; last = k }' "$P/log"
  echo "--- sleep: lines more than $((EVERY * 2)) s apart"
  awk -v most=$((EVERY * 2)) '/ start / { split($2, u, "="); was = u[2] } / tick / { split($2, u, "="); if (n && u[2] > was && u[2] - was > most) { print $1, u[2] - was " s without a line"; gaps++ } was = u[2]; n++ } END { print n + 0 " lines, " gaps + 0 " gaps" }' "$P/log"
  echo "--- what holds it awake, at the last line"; grep ' tick ' "$P/log" | tail -n 1 | sed 's/.* gpu=[0-9]* //'
  [ ! -s "$P/errors" ] || { echo "--- errors"; head -n 20 "$P/errors" | sed "s|${P%/Library/Application Support/*}|HOME|g"; }
}

case "${1:-}" in
  install) install_jobs ;;
  remove) remove_jobs ;;
  run) run_job ;;
  read) read_log ;;
  listen) echo "Listening for $NAME. Control-C ends it."; dns-sd -G v4 "$NAME" & trap 'kill %1 2> /dev/null' EXIT; dns-sd -B "$TYPE" local ;;
  *) sed -n '2,14s/^# \{0,1\}//p' "$0"; exit 2 ;;
esac
