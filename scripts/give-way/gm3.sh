#!/bin/bash
# scripts/give-way/gm3.sh: GM3 (docs/plans/give-way.md, section 8). The engine's job of this tree, under launchd by a name of its
# own, on a data root made for it, with the real engine and the recipe's smaller model at 1 x 8,192; this tree's front door in
# front of it; and a program that sets GPU memory aside in steps, as a game does. To be run by hand on the development Mac,
# with the household's engine stopped first (it refuses while anything else holds more than 6,000 MiB).
#
#   gm3.sh          the steps, for each term of the line, each with a streamed question under way: a little under the line, a
#                   little over it, far over it in one step, and back. What happened, and when, on the screen
#
# Nothing here can fill the GPU: the program that holds memory is bounded, and no step is taken that would bring the whole
# above 40,000 MiB. The data root is made of clones (no space, no copying) and deleted at the end, with the job.
ROOT=$(cd "$(dirname "$0")/../.." && pwd -P) TESTS="$ROOT/tests"
W1="$HOME/Library/Developer/Auster/phase-1"
REAL="$HOME/Library/Application Support/Auster"
BUILD=b6nvnv5makm7y PEOPLE=1 CONTEXT=8192 ENGINE_PORT=18985
LABEL=local.auster.gm3
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
U=$(id -u)
HPID= APID=
finish() {
  exec 7>&-
  [ -z "$APID" ] || pkill -P "$APID" 2> /dev/null
  [ -z "$HPID" ] || kill "$HPID" 2> /dev/null
  launchctl bootout "gui/$U/$LABEL" 2> /dev/null
  for i in $(seq 100); do pgrep -f "$DDATA/engines" > /dev/null || break; sleep 0.1; done
  door_cleanup
}
trap finish EXIT
trap 'exit 1' INT TERM

figure() { ioreg -r -d 1 -w 0 -c IOAccelerator | sed -n 's/.*"PerformanceStatistics".*"Alloc system memory"=\([0-9]*\).*/\1/p' | awk '{ print int($1 / 1048576); exit }'; }
now() { /usr/bin/perl -MTime::HiRes=time -e 'printf "%.1f", time'; }
since() { echo "$1" "$(now)" | awk '{ printf "%.1f", $2 - $1 }'; }
field() { awk -F'\t' -v k="$1" '$1 == k { print $2 }' "$S/start" 2> /dev/null; }
pid_of() { pgrep -f "^$DDATA/engines/.*llama-server" | head -n 1; }
health() { dc /health -o "$DW/hb" -D "$DW/hh" -w '%{http_code}' 2> /dev/null; tr -d '\r' < "$DW/hh" 2> /dev/null | sed -n 's/^[Aa]uster-[Rr]eason: / /p'; }
hold() { # MIB
  local f; f=$(figure)
  [ $((f - HELD + $1)) -le 40000 ] || { echo "REFUSED: $1 MiB more would make $((f - HELD + $1))"; return 1; }
  echo "$1" >&7; HELD=$1
}
reach() { hold $((HELD + $1 - $(figure))); }   # MIB -> the whole at that figure, as near as 64 MiB goes
up() { # LABEL -> waits until the front door gives the engine's 200
  local t i; t=$(now)
  for i in $(seq 1200); do [ "$(health)" = 200 ] && { echo "$1: answers again after $(since "$t") s"; return 0; }; sleep 0.2; done
  echo "$1: no answer in $(since "$t") s; start says $(field code)"; tail -n 3 "$DDATA/logs/engine.log"; return 1
}
ask() { # a streamed question in the background, each line of its answer stamped, its end in $DW/asked
  ( dc /v1/chat/completions -N --max-time 240 -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
      -d '{"messages":[{"role":"user","content":"Write a story of at least 2,000 words about a lighthouse."}],"stream":true}' > "$DW/answer" 2> "$DW/asked.err"
    echo "curl $? at $(now)" > "$DW/asked" ) & APID=$!
  for i in $(seq 100); do [ "$(grep -c '^data:' "$DW/answer" 2> /dev/null)" -ge 20 ] && return; sleep 0.2; done
  echo "the question gets no answer: $(head -c 300 "$DW/answer")"
}
aside() { # LABEL MIB-OVER-THE-LINE -> a question under way, the whole taken there, and how long each thing took
  local t p i h
  rm -f "$DW/asked"; ask; p=$(pid_of); t=$(now)
  reach $((LINE + $2)) || return 1
  for i in $(seq 200); do kill -0 "$p" 2> /dev/null || break; sleep 0.05; done
  echo "$1: the engine is gone after $(since "$t") s, start says $(field code); the whole then $(figure) MiB, $HELD of it held"
  echo "  its job's words: $(grep 'steps aside' "$DDATA/logs/engine.log" | tail -n 1)"
  echo "  launchd's: $(launchctl print "gui/$U/$LABEL" | grep -E 'last (exit code|terminating signal)' | tr -s '\t\n' '  ')"
  for i in $(seq 50); do h=$(health); [ "$h" != 200 ] && break; sleep 0.1; done
  echo "  /health through the front door: $h"
  for i in $(seq 100); do [ -s "$DW/asked" ] && break; sleep 0.1; done
  echo "  the question under way: $(grep -c '^data:' "$DW/answer") pieces, then $(cat "$DW/asked") ($(cat "$DW/asked.err"))"
  echo "  a new question: $(dc /v1/chat/completions -w ' %{http_code}' -H "Authorization: Bearer $A" -H 'Content-Type: application/json' -d '{"messages":[{"role":"user","content":"Hello."}]}')"
}

base=$(figure)
echo "before: $base MiB held by every program together"
[ "$base" -le 6000 ] || { echo "Too much is held already: stop the household's engine first (auster stop), and close any game."; exit 1; }
door_fixture || exit 1
ENGINE=$(awk -F'\t' -v b="$BUILD" '$1 == "build" && $2 == b { print $3 }' "$ROOT/registry.tsv") MODEL=$(awk -F'\t' -v b="$BUILD" '$1 == "build" && $2 == b { print $4 }' "$ROOT/registry.tsv")
line_of() { awk -F'\t' -v k="$1" -v i="$2" '$1 == k && $2 == i { print; exit }' "$ROOT/registry.tsv"; }
at() { line_of "$1" "$2" | cut -f "$3"; }
esha=$(at engine "$ENGINE" 7)
list=$(awk -F'\t' '$1 == "launch" { print $5 }' "$REAL/builds/$RECIPE/serving")
S="$DDATA/builds/$RECIPE"
mkdir -p "$DDATA/jobs" "$S" "$DDATA/store" "$DDATA/engines/$esha"
cp "$ROOT/common/auster-engine" "$DDATA/jobs/"
cp -Rc "$REAL/engines/$esha/root" "$DDATA/engines/$esha/root"
cp -c "$W1/store/$(at model "$MODEL" 5)" "$DDATA/store/$(at model "$MODEL" 7)"
cp -c "$W1/store/mmproj-F16-Magistral-Small-2509.gguf" "$DDATA/store/$(at build "$BUILD" 19)"
cp "$ROOT/assets/mistralai-Ministral-3-14B-Reasoning-2512.jinja" "$DDATA/store/$(at build "$BUILD" 5)" 2> /dev/null
sha() { shasum -a 256 "$1" | cut -c1-64; }
[ "$(sha "$DDATA/store/$(at build "$BUILD" 5)")" = "$(at build "$BUILD" 5)" ] || { echo "the template is not the build's"; exit 1; }
cp "$REAL/store/$(at build "$BUILD" 6)" "$DDATA/store/"
printf 'auster-descriptor 1\n%s\n%s\n%s\nlaunch\t%s\t%s\t8484\t%s\t0\n' "$(line_of build "$BUILD")" "$(line_of engine "$ENGINE")" \
  "$(line_of model "$MODEL")" "$PEOPLE" "$CONTEXT" "$list" > "$S/serving"
rec "$DOOR/ports" https 18986 old 18987 engine "$ENGINE_PORT"
NEED=$(line_of build "$BUILD" | awk -F'\t' -v t=$((PEOPLE * CONTEXT)) '{ print $8 + $9 + int(($11 * t + 1048575) / 1048576) }')
limit() { # GPU-MIB -> builds/mac with it, and LINE
  sed -e "s/^gpu-mib	.*/gpu-mib	$1/" -e 's/^keep-awake	.*/keep-awake	no/' "$REAL/builds/mac" > "$DDATA/builds/mac"
  LINE=$((NEED + 5120)); [ "$1" -le "$LINE" ] || LINE=$1
}
find "$DDATA" -type d -exec chmod go-w {} +
swiftc -O -o "$DW/hold" "$ROOT/scripts/give-way/hold.swift" || exit 1
mkfifo "$DW/hold.in"; "$DW/hold" 20000 < "$DW/hold.in" > "$DW/hold.out" & HPID=$!
exec 7> "$DW/hold.in"; HELD=0
cat > "$DW/job.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>Label</key><string>$LABEL</string>
<key>ProgramArguments</key><array><string>/bin/bash</string><string>$(cd "$DDATA" && pwd -P)/jobs/auster-engine</string></array>
<key>KeepAlive</key><true/><key>ProcessType</key><string>Interactive</string><key>ThrottleInterval</key><integer>30</integer>
<key>StandardOutPath</key><string>$DDATA/logs/engine.log</string><key>StandardErrorPath</key><string>$DDATA/logs/engine.log</string>
<key>EnvironmentVariables</key><dict><key>PATH</key><string>/usr/bin:/bin:/usr/sbin:/sbin</string></dict></dict></plist>
P
EPORT=$ENGINE_PORT DOOR_MORE=(--boot "$(sysctl -n kern.bootsessionuuid)" --mac "Kitchen iMac")
DDATA=$(cd "$DDATA" && pwd -P)
door_up || exit 1
c=$(door_code "$HA" - "$(door_session)"); dc_pair "$c" "$DW/j" > /dev/null; A=$(dc_cred "$DW/j")

limit $((NEED + 8000))
launchctl bootstrap "gui/$U" "$DW/job.plist" || exit 1
echo "the build needs $NEED MiB by the sum; the limit is set at $((NEED + 8000)), so the line is $LINE and it starts at $((8000 - NEED / 50 - 1024)) or less"
up "the job loaded" || exit 1
sleep 2; ENGINE_HAS=$(( $(figure) - base )); echo "the engine holds $ENGINE_HAS MiB, $((ENGINE_HAS - NEED)) over its sum"
for case in limit need; do
  if [ "$case" = need ]; then
    [ "$base" -le 3072 ] || { echo "the line by the need is not tried: other programs held $base MiB before this, and such a Mac's engine starts at 3,072 or less"; continue; }
    limit $((NEED + 1024))
    launchctl kickstart -k "gui/$U/$LABEL"; sleep 3
    echo; echo "the limit is set at $((NEED + 1024)), so the line is the need and 5,120, $LINE, and it starts at 3,072 or less"
    up "the job started again" || { echo "(held by others now: $(figure))"; continue; }
  fi
  p=$(pid_of); ask; reach $((LINE - 130)); sleep 12
  echo "a little under the line: the whole at $(figure); $([ "$(pid_of)" = "$p" ] && echo 'the engine stays' || echo 'THE ENGINE WENT')"
  pkill -P "$APID"; wait "$APID"; hold 0; sleep 3   # this script's own question, and nothing else
  aside "a little over" 250; hold 0; up "the memory given back" || exit 1
  for k in 1 2 3; do aside "far over, in one step ($k)" 1500; hold 0; up "the memory given back" || exit 1; done
done
