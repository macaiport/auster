#!/bin/bash
# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M9): whether an app does away with the trust step. The
# throwaway app is app/ beside this file; this script gives it something to pair with: the committed front door
# (common/frontdoor) and the real `auster pair`, on a data root of their own in a scratch home folder, in front of a
# test engine on the CPU alone (--device none), beside the household's server without touching it or the GPU. The
# authority is made by the installer's own function (au_door_authority, common/driver.sh). Two launch agents,
# local.auster.test-p4-m9-door and local.auster.test-p4-m9-engine.
#
#   m9.sh start <model.gguf>   the data root, the authority, both jobs
#   m9.sh mac                  the app's shared half on this Mac, through the real `auster pair`: paired; opened again;
#                              another key refused; no pin, so the system's own answer; another key with the page
#                              already stored. macOS asks whether M9Mac may reach the local network, which is the
#                              owner's to answer; exit 3 in a case means the Mac was not reached. Built only when its
#                              sources changed, so that the answer stands for the next run
#   m9.sh ask                  on the owner's word: macOS's question about M9Mac and the local network, asked anew. macOS
#                              keeps the answer by the app's identifier, so this builds M9Mac with a new one
#   m9.sh app                  a copy of app/ in the run folder, opened in Xcode, so that the team chosen there for
#                              signing never reaches the repo
#   m9.sh install              that copy built and put on the connected iPhone, signed with the team chosen in Xcode, or
#                              with the only team of the account signed in there (Xcode, Settings, Accounts)
#   m9.sh pair [pictures]      `auster pair` on this terminal, for the iPhone (pictures: each code it draws opened as a
#                              picture instead, for a terminal whose line spacing or width breaks the drawn codes)
#   m9.sh log [reset]          the app's log from the iPhone, after opening it again for the timed check (reset: the app
#                              made to forget the Mac instead); the iPhone connected and unlocked
#   m9.sh stop                 the app taken off the iPhone when it is connected, both jobs stopped, every key and the
#                              web view's data deleted
#
# The run folder is under ~/Library/Developer/Auster/phase-4/runs/, which Time Machine leaves out. Nothing here reads
# the firewall's state. Development Mac only. What it found is in docs/phase-4.md.
set -u
BIN="${AUSTER_P1:-$HOME/Library/Developer/Auster/phase-1}/engine/llama-b12359/llama-server"
P4="$HOME/Library/Developer/Auster/phase-4"
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(cd "$HERE/../.." && pwd)
EPORT=18960 TPORT=18961 SPORT=18962
LABEL=local.auster.test-p4-m9-door ELABEL=local.auster.test-p4-m9-engine BUNDLE=local.auster.m9
D="gui/$(id -u)"
CUR="$P4/runs/m9-current"

plist() {  # $1 label, $2 log file, then the program and its arguments
  local label=$1 log=$2 a; shift 2
  printf '%s\n' '<?xml version="1.0" encoding="UTF-8"?>' \
    '<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">' \
    '<plist version="1.0">' '<dict>' "<key>Label</key><string>$label</string>" '<key>ProgramArguments</key><array>'
  for a in "$@"; do printf '<string>%s</string>\n' "$a"; done
  printf '%s\n' '</array>' '<key>RunAtLoad</key><true/>' "<key>StandardOutPath</key><string>$log</string>" \
    "<key>StandardErrorPath</key><string>$log</string>" '</dict>' '</plist>'
}

rec() {  # FILE KEY VALUE ...: a record, as the front door and `auster` read it
  local f=$1; shift
  { echo 'auster-record 1'; while [ $# -ge 2 ]; do printf '%s\t%s\n' "$1" "$2"; shift 2; done; } > "$f"
}

home_address() {  # the Mac's address on its home network: the first Wi-Fi or wired port with a private one
  local i a
  for i in $(ifconfig -l); do
    case $i in en*) ;; *) continue ;; esac
    a=$(ipconfig getifaddr "$i" 2> /dev/null)
    case $a in 10.* | 192.168.* | 172.1[6-9].* | 172.2[0-9].* | 172.3[01].*) echo "$a"; return ;; esac
  done
  return 1
}

running() {
  [ -s "$CUR" ] || { echo "no run is going: $0 start first" >&2; exit 2; }
  RUN=$(cat "$CUR") H="$RUN/home"
  DOOR="$H/Library/Application Support/Auster/door"
  NAME=$(sed -n 's/^name	//p' "$DOOR/start")
}

fp_of() {  # a certificate's key's fingerprint, as `auster pair` makes it
  openssl x509 -in "$1" -noout -pubkey | openssl pkey -pubin -outform DER | openssl dgst -sha256 -binary |
    base64 | tr '+/' '-_' | tr -d '='
}

wait_link() {  # $1 the screen's file, $2 the link's start: the last such link drawn, within 60 s
  local i l
  for i in $(seq 300); do
    l=$(LC_ALL=C grep -ao "$2[!-~]*" "$1" 2> /dev/null | tail -n 1)
    [ -n "$l" ] && { echo "$l"; return; }
    sleep 0.2
  done
  return 1
}

phone() {  # -> DEV and UDID, the first iPhone connected to this Mac, as devicectl and as xcodebuild name it
  xcrun devicectl list devices --json-output "$RUN/devices.json" > /dev/null 2>&1
  read -r DEV UDID <<< "$(/usr/bin/python3 -c 'import json, sys
for d in json.load(open(sys.argv[1]))["result"]["devices"]:
    if d["hardwareProperties"].get("deviceType") == "iPhone" and d["connectionProperties"].get("pairingState") == "paired":
        print(d["identifier"], d["hardwareProperties"]["udid"]); break' "$RUN/devices.json" 2> /dev/null)"
  rm -f "$RUN/devices.json"
  [ -n "$DEV" ] || { echo "no iPhone is connected and paired with this Mac" >&2; return 1; }
}

build_mac() {  # $A, M9Mac, when it is missing or its sources changed; its identifier ends in $RUN/mac-id's number
  local id m="$A/Contents/MacOS/M9Mac"
  id="$BUNDLE.mac$(cat "$RUN/mac-id" 2> /dev/null)"
  [ -x "$m" ] && [ -z "$(find "$HERE/app/Sources/Door.swift" "$HERE/app/Mac" "$HERE/app/Info.plist" -newer "$m" -type f)" ] &&
    return
  mkdir -p "$A/Contents/MacOS"
  cp "$HERE/app/Info.plist" "$A/Contents/Info.plist"
  plutil -insert CFBundleIdentifier -string "$id" "$A/Contents/Info.plist" &&
    plutil -insert CFBundleExecutable -string M9Mac "$A/Contents/Info.plist" &&
    plutil -insert CFBundleName -string M9Mac "$A/Contents/Info.plist" &&
    plutil -insert CFBundlePackageType -string APPL "$A/Contents/Info.plist" &&
    xcrun -sdk macosx swiftc -parse-as-library -swift-version 5 -target arm64-apple-macos14.0 \
      -o "$m" "$HERE/app/Sources/Door.swift" "$HERE/app/Mac/Mac.swift" &&
    codesign -s - --force "$A" 2> /dev/null || { echo "the harness did not build" >&2; exit 1; }
}

mac() {  # ARGS: M9Mac run as an app of its own, then what it printed
  : > "$RUN/mac.out"
  open -n -W --stdout "$RUN/mac.out" --stderr "$RUN/mac.out" "$A" --args "$@"
  cat "$RUN/mac.out"
}

# The QR code of the text on standard input, as a PNG at the path given, each module 16 pixels with a quiet zone of four
PICTURE_JS='ObjC.import("AppKit");
ObjC.import("CoreImage");
function run(a) {
  var f = $.CIFilter.filterWithName("CIQRCodeGenerator");
  f.setValueForKey($.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile, "inputMessage");
  f.setValueForKey($("M"), "inputCorrectionLevel");
  var c = $.NSBitmapImageRep.alloc.initWithCIImage(f.outputImage), n = Number(c.pixelsWide), k = 16, s = (n + 6) * k;
  var r = $.NSBitmapImageRep.alloc.initWithBitmapDataPlanesPixelsWidePixelsHighBitsPerSampleSamplesPerPixelHasAlphaIsPlanarColorSpaceNameBytesPerRowBitsPerPixel(null, s, s, 8, 4, true, false, $.NSDeviceRGBColorSpace, 0, 0);
  var g = $.NSGraphicsContext.graphicsContextWithBitmapImageRep(r);
  $.NSGraphicsContext.setCurrentContext(g);
  g.imageInterpolation = $.NSImageInterpolationNone;
  $.NSColor.whiteColor.setFill;
  $.NSRectFill($.NSMakeRect(0, 0, s, s));
  c.drawInRect($.NSMakeRect(3 * k, 3 * k, n * k, n * k));
  g.flushGraphics;
  if (!r.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $()).writeToFileAtomically(a[0], true)) throw new Error("not written");
}'

case "${1:-}" in
start)
  [ $# -eq 2 ] && [ -f "$2" ] || { echo "usage: $0 start <model.gguf>" >&2; exit 2; }
  [ -e "$CUR" ] && { echo "a run is going: $0 stop first" >&2; exit 2; }
  for p in $EPORT $TPORT $SPORT; do
    lsof -tiTCP:$p -sTCP:LISTEN > /dev/null 2>&1 && { echo "port $p is in use" >&2; exit 2; }
  done
  ADDR=$(home_address) || { echo "no home address found" >&2; exit 1; }
  NAME="$(scutil --get LocalHostName).local"
  umask 077
  RUN="$P4/runs/m9-$(date +%Y%m%d-%H%M%S)"
  DATA="$RUN/home/Library/Application Support/Auster" DOOR="$RUN/home/Library/Application Support/Auster/door"
  mkdir -p "$DATA/logs" "$DOOR" && echo "$RUN" > "$CUR" && : > "$DATA/.auster-data-root"
  for s in tls accounts names devices codes sessions seen; do mkdir "$DOOR/$s"; done
  eval "$(sed -n '/^au_door_authority() {/,/^}/p' "$REPO/common/driver.sh")"
  au_door_authority "$DOOR/tls" "$NAME" || { echo "the authority could not be made" >&2; exit 1; }
  printf '%s\n%s\n' "$(openssl rand -hex 16)" "$(openssl rand -hex 16)" > "$DOOR/engine.keys"
  rec "$DOOR/accounts/ahousehold234" kind household
  rec "$DOOR/names/ahousehold234" label Household
  rec "$DOOR/ports" https $SPORT old $TPORT engine $EPORT
  rec "$DOOR/start" code serving address "$ADDR" trust "$ADDR" name "$NAME" boot - time "$(date +%s)"
  # the chat page's own tools off, as in the household's UI config (common/auster-engine)
  printf '%s\n' '{"customJson":"{\"tools\":[]}"}' > "$RUN/ui-config.json"
  plist "$ELABEL" "$RUN/engine.log" "$BIN" -m "$2" -c 4096 -np 1 --device none -ngl 0 --host 127.0.0.1 \
    --port $EPORT --api-key-file "$DOOR/engine.keys" --offline --no-slots \
    --ui-config-file "$RUN/ui-config.json" > "$RUN/engine.plist"
  plist "$LABEL" "$RUN/door.out" "$REPO/common/frontdoor" --data "$DATA" --name "$NAME" --https "$ADDR:$SPORT" \
    --trust "$ADDR:$TPORT" --loopback $TPORT --engine 127.0.0.1:$EPORT --recipe rmmsi4vdvxsr4 \
    --bound "$RUN/bound" > "$RUN/door.plist"
  launchctl bootstrap "$D" "$RUN/engine.plist" && launchctl bootstrap "$D" "$RUN/door.plist" || exit 1
  i=0
  until [ "$(/usr/bin/curl -s -o /dev/null -w '%{http_code}' --max-time 2 --cacert "$DOOR/tls/root.crt" \
    --resolve "$NAME:$SPORT:$ADDR" "https://$NAME:$SPORT/health")" = 200 ]; do
    i=$((i + 1)); [ $i -lt 300 ] || { echo "no answer through the front door after 300 tries" >&2; exit 1; }
    sleep 1
  done
  echo "m9, $(date '+%Y-%m-%d %H:%M'), common/frontdoor at $(git -C "$REPO" rev-parse --short HEAD), llama-server" \
    "b12359 on the CPU" | tee "$RUN/summary.txt"
  ;;
mac)
  running
  A="$RUN/M9Mac.app" FP=$(fp_of "$DOOR/tls/server.crt") HOMEURL="https://$NAME:$SPORT/"
  build_mac
  mkdir -p "$RUN/other"
  eval "$(sed -n '/^au_door_authority() {/,/^}/p' "$REPO/common/driver.sh")"
  au_door_authority "$RUN/other" "$NAME" && OTHER=$(fp_of "$RUN/other/server.crt") && rm -f "$RUN/other"/*.key || exit 1
  rm -f "$RUN/screen" "$RUN/pair-link"
  : > "$RUN/screen"
  HOME="$H" AU_SCREEN="$RUN/screen" /bin/bash "$REPO/common/auster" pair > "$RUN/pair.out" 2>&1 &
  PAIR=$!
  T=$(wait_link "$RUN/screen" 'http://') || { echo "no trust code drawn: $(cat "$RUN/pair.out")" >&2; kill $PAIR; exit 1; }
  ( L=$(wait_link "$RUN/screen" 'https://') && (umask 077; echo "$L" > "$RUN/pair-link.t") &&
    mv "$RUN/pair-link.t" "$RUN/pair-link" ) &
  {
    echo "== paired through the two codes"; mac pair "$T" "$RUN/pair-link"
    sleep 1; kill $PAIR 2> /dev/null; wait $PAIR 2> /dev/null
    echo "auster pair said:"; cat "$RUN/pair.out"
    echo "== opened again, a new process"; mac again "$HOMEURL" "$FP"
    echo "== another key's fingerprint"; mac refused "$HOMEURL" "$OTHER"
    echo "== no pin: the system's own answer"; mac refused "$HOMEURL" -
    echo "== another key's fingerprint, with what the first case stored"; mac cached "$HOMEURL" "$OTHER"
  } 2>&1 | tee -a "$RUN/summary.txt"
  rm -f "$RUN/pair-link" "$RUN/screen"
  ;;
ask)
  running
  A="$RUN/M9Mac.app"
  echo $(($(cat "$RUN/mac-id" 2> /dev/null || echo 1) + 1)) > "$RUN/mac-id"
  rm -rf "$A"
  build_mac
  mac ask "https://$NAME:$SPORT/" "$(fp_of "$DOOR/tls/server.crt")"
  ;;
app)
  running
  rm -rf "$RUN/app"
  cp -R "$HERE/app" "$RUN/app" && open -a Xcode "$RUN/app/M9.xcodeproj"
  ;;
install)
  running
  TEAM=$(sed -n 's/.*DEVELOPMENT_TEAM = "*\([A-Z0-9]*\)"*;.*/\1/p' "$RUN/app/M9.xcodeproj/project.pbxproj" 2> /dev/null | head -n 1)
  [ -n "$TEAM" ] || TEAM=$(defaults read com.apple.dt.Xcode IDEProvisioningTeamByIdentifier 2> /dev/null |
    sed -n 's/.*teamID = "*\([A-Z0-9]*\)"*;.*/\1/p' | sort -u)
  case $TEAM in
  '') echo "no team: sign in to Xcode (Settings, Accounts)" >&2; exit 1 ;;
  *[!A-Z0-9]*) echo "more than one team: $0 app, then Signing & Capabilities, Team" >&2; exit 1 ;;
  esac
  phone || exit 1
  # built for this iPhone by name, which is what registers it with the team
  ( cd "$RUN/app" && xcodebuild -project M9.xcodeproj -scheme M9 -destination "platform=iOS,id=$UDID" \
    -derivedDataPath "$RUN/build" -allowProvisioningUpdates -allowProvisioningDeviceRegistration \
    DEVELOPMENT_TEAM="$TEAM" build ) > "$RUN/build.log" 2>&1 ||
    { grep 'error:' "$RUN/build.log" | sort -u; exit 1; }
  xcrun devicectl device install app --device "$DEV" "$RUN/build/Build/Products/Debug-iphoneos/Auster test.app" > "$RUN/install.log" 2>&1 ||
    { grep -i error "$RUN/install.log"; exit 1; }
  echo "Auster test is on the iPhone"
  ;;
pair)
  running
  [ "${2:-}" = pictures ] || { HOME="$H" /bin/bash "$REPO/common/auster" pair; exit; }
  umask 077
  : > "$RUN/screen"
  HOME="$H" AU_SCREEN="$RUN/screen" /bin/bash "$REPO/common/auster" pair > "$RUN/pair.out" 2>&1 &
  PAIR=$! n=0 last=
  while kill -0 $PAIR 2> /dev/null; do
    l=$(LC_ALL=C grep -aoE 'https?://[!-~]*' "$RUN/screen" | tail -n 1)
    if [ -n "$l" ] && [ "$l" != "$last" ]; then
      last=$l n=$((n + 1))
      printf %s "$l" | osascript -l JavaScript -e "$PICTURE_JS" "$H/code-$n.png" && open -a Preview "$H/code-$n.png" &&
        echo "$(date +%T) code $n shown: ${l%%:*}"
    fi
    sleep 0.3
  done
  rm -f "$RUN/screen"
  cat "$RUN/pair.out"
  ;;
log)
  running
  phone || exit 1
  if [ "${2:-}" = reset ]; then set -- -reset YES; else set -- -check YES; fi
  xcrun devicectl device process launch --terminate-existing --device "$DEV" $BUNDLE "$@" > /dev/null || exit 1
  sleep 30
  xcrun devicectl device copy from --device "$DEV" --domain-type appDataContainer --domain-identifier $BUNDLE \
    --source Documents/m9.log --destination "$RUN/phone.log" > /dev/null && cat "$RUN/phone.log"
  ;;
stop)
  running
  if [ -d "$RUN/build" ]; then
    phone 2> /dev/null && xcrun devicectl device uninstall app --device "$DEV" $BUNDLE > /dev/null 2>&1 &&
      echo "Auster test is off the iPhone" || echo "On the iPhone, delete the app Auster test."
  fi
  for l in "$LABEL" "$ELABEL"; do
    launchctl bootout "$D/$l" 2> /dev/null
    i=0; while launchctl print "$D/$l" > /dev/null 2>&1 && [ $i -lt 40 ]; do sleep 0.5; i=$((i + 1)); done
    launchctl print "$D/$l" > /dev/null 2>&1 && echo "$l is still loaded" >&2
  done
  A="$RUN/M9Mac.app"
  [ -d "$A" ] && mac forget
  rm -rf "$H" "$RUN/app" "$RUN/build" "$RUN/M9Mac.app"
  rm -f "$CUR"
  echo "stopped; the test data root, its keys and the copies deleted; run folder: $RUN"
  ;;
*) echo "usage: $0 start <model.gguf> | mac | ask | app | install | pair | log [reset] | stop" >&2; exit 2 ;;
esac
