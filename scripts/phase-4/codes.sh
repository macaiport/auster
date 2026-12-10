#!/bin/bash
# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 7, "How both codes are shown"): the codes of `auster pair`
# as they are on the screen, which no test may open (T189 and T190 have the rest). It runs common/auster's own functions
# with made-up links, takes pictures of the windows, and reads them with Core Image's reader and Vision's. Run it at the Mac
# when AU_WIN_JS or AU_QR_JS changes.
#
#   codes.sh window   both codes in the real window, read back from its picture; the app in front stays in front; the
#                     window gone once its process ends, once it is killed, and once its own button closes it
#   codes.sh full     the window over a full-screen app, this script's own, which takes the screen for a few seconds
#   codes.sh text     both codes as text, each in a new Terminal window with whatever profile is Terminal's default, read
#                     back; the windows may stay open, as that profile has it
#
# A folder named after any of them gets a copy of its pictures.
#
# It needs Screen Recording for the app it runs from. Everything it makes is in a temporary folder that it deletes; it
# reads and writes nothing of an installed Auster's. What it found is in docs/phase-4.md.
set -u
export LC_ALL=C
REPO=$(cd "$(dirname "$0")/../.." && pwd)
FP=BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
TRUST="http://192.0.2.5:8484/start#AAAAAAAAAAA.$FP"
PAIR="https://test-mac.local:8485/pair#0123456789abcdef0123456789abcdef.$FP"
WORDS1=("Pairing a device for Household. Keep this window open until the device has paired."
  "On the device, open the Camera, point it at this code, and tap the link it shows. Its page walks the rest.")
WORDS2=("The device trusts this Mac. Now scan this code with the device whose page asked for it."
  "If it shows a warning about the connection, tap Go Back. Keep this window open until the device has paired."
  "To check the profile on the device: Settings shows this Mac's certificate's SHA-256 as 0123 4567 89AB CDEF 0123 4567 89AB CDEF 0123 4567 89AB CDEF 0123 4567 89AB CDEF.")

# WINDOW: the number of the first window on the screen of process $1, or, with -, of Terminal and with $2 in its title
WINDOW_JS='ObjC.import("CoreGraphics");
ObjC.import("Foundation");
function run(a) {
  var r = ObjC.deepUnwrap(ObjC.castRefToObject($.CGWindowListCopyWindowInfo(17, 0))).filter(function (w) {
    return a[0] === "-" ? w.kCGWindowOwnerName === "Terminal" && String(w.kCGWindowName || "").indexOf(a[1]) >= 0 : w.kCGWindowOwnerPID === Number(a[0]);
  });
  return r.length ? String(r[0].kCGWindowNumber) : "";
}'
# READ: what each reader finds in the picture $1, a line each
READ_JS='ObjC.import("AppKit");
ObjC.import("CoreImage");
ObjC.import("Vision");
function run(a) {
  var i = $.CIImage.imageWithContentsOfURL($.NSURL.fileURLWithPath(a[0])), out = [], f, r;
  f = $.CIDetector.detectorOfTypeContextOptions($.CIDetectorTypeQRCode, $.CIContext.context,
    $.NSDictionary.dictionaryWithObjectForKey($.CIDetectorAccuracyHigh, $.CIDetectorAccuracy)).featuresInImage(i);
  out.push(Number(f.count) === 1 ? ObjC.unwrap(f.objectAtIndex(0).messageString) : "unreadable");
  r = $.VNDetectBarcodesRequest.alloc.init;
  r.symbologies = $.NSArray.arrayWithObject($.VNBarcodeSymbologyQR);
  $.VNImageRequestHandler.alloc.initWithCIImageOptions(i, $.NSDictionary.dictionary).performRequestsError($.NSArray.arrayWithObject(r), null);
  out.push(Number(r.results.count) === 1 ? ObjC.unwrap(r.results.objectAtIndex(0).payloadStringValue) : "unreadable");
  return out.join("\n");
}'
# FULL: a full-screen window of this script's own, for 8 seconds
FULL_JS='ObjC.import("AppKit");
function run() {
  var app = $.NSApplication.sharedApplication, w;
  app.setActivationPolicy($.NSApplicationActivationPolicyRegular);
  w = $.NSWindow.alloc.initWithContentRectStyleMaskBackingDefer($.NSMakeRect(100, 100, 600, 400), 15, 2, false);
  w.title = $("Auster: full-screen trial");
  w.collectionBehavior = $.NSWindowCollectionBehaviorFullScreenPrimary;
  w.makeKeyAndOrderFront(null);
  app.activateIgnoringOtherApps(true);
  w.performSelectorWithObjectAfterDelay("toggleFullScreen:", $(), 0.5);
  app.performSelectorWithObjectAfterDelay("terminate:", $(), 8);
  app.run;
}'
# FILLS: whether a window of process $1 that is on the screen covers the whole of it, its menu bar's place included
FILLS_JS='ObjC.import("AppKit");
ObjC.import("CoreGraphics");
function run(a) {
  var s = $.NSScreen.screens.objectAtIndex(0).frame.size;
  return ObjC.deepUnwrap(ObjC.castRefToObject($.CGWindowListCopyWindowInfo(17, 0))).some(function (w) {
    var b = w.kCGWindowBounds;
    return w.kCGWindowOwnerPID === Number(a[0]) && Number(b.Width) >= s.width && Number(b.Height) >= s.height && Number(b.Y) <= 0;
  });
}'
LOCKED_JS='ObjC.import("CoreGraphics"); ObjC.import("Foundation");
!!ObjC.deepUnwrap(ObjC.castRefToObject($.CGSessionCopyCurrentDictionary())).CGSSessionScreenIsLocked'
FRONT_JS='ObjC.import("AppKit"); ObjC.unwrap($.NSWorkspace.sharedWorkspace.frontmostApplication.localizedName)'

bad=0
say() { if [ "$1" = "$2" ]; then echo "ok    $3"; else echo "FAIL  $3: [$1], not [$2]"; bad=1; fi; }
picture() { # WINDOW FILE -> a picture of the window numbered WINDOW
  [ -n "$1" ] && screencapture -x -o -l"$1" "$2" && [ -s "$2" ] || { echo "FAIL  no picture of the window [$1]"; bad=1; }
}
reads() { # PICTURE LINK WHAT
  local r; [ -s "$1" ] || { echo "FAIL  $3: no picture"; bad=1; return; }
  r=$(osascript -l JavaScript -e "$READ_JS" "$1")
  say "$(printf '%s\n' "$r" | sed -n 1p)" "$2" "$3: Core Image's reader"
  say "$(printf '%s\n' "$r" | sed -n 2p)" "$2" "$3: Vision's reader"
}
gone() { local i; for i in $(seq 30); do kill -0 "$1" 2>/dev/null || { echo gone; return; }; sleep 0.1; done; echo open; }
start() { # -> a bash of its own that shows the trust code and, once $T/next exists, the pairing code, until $T/end does
  rm -f "$T"/next "$T"/end "$T"/pid "$T"/second
  printf '%s\n' 'set -u; . "$REPO/common/auster"; trap "au_qr_leave; au_tmp_clean" EXIT; trap "exit 143" TERM; unset SSH_CONNECTION SSH_TTY' \
    "$(declare -p TRUST PAIR WORDS1 WORDS2)" \
    'AU_CODE_HOW=; au_code_show "$TRUST" "${WORDS1[@]}"; echo "$AU_CODE_HOW ${AU_WIN_PID:-none}" > "$T/pid"' \
    'while [ ! -e "$T/next" ] && [ ! -e "$T/end" ]; do sleep 0.1; done' \
    '[ -e "$T/end" ] || { au_code_show "$PAIR" "${WORDS2[@]}" && : > "$T/second"; }' \
    'while [ ! -e "$T/end" ]; do sleep 0.1; done' > "$T/show.sh"
  REPO="$REPO" T="$T" TMPDIR="$T" /bin/bash "$T/show.sh" > "$T/out" 2>&1 &
  SHOW=$!
  for i in $(seq 120); do [ -s "$T/pid" ] && break; sleep 0.1; done
  read -r how WIN < "$T/pid"
  say "$how" window "the code came in a window"
}

case "${1:-}" in window|full|text)
  if [ "$(osascript -l JavaScript -e "$LOCKED_JS")" = true ]; then echo "the screen is locked, so nothing on it can be read; unlock it first" >&2; exit 2; fi ;;
esac
T=$(mktemp -d "${TMPDIR:-/tmp}/auster-codes-by-hand.XXXXXX") || exit 1
trap ': > "$T/end"; sleep 0.5; rm -rf "$T"' EXIT
case "${1:-}" in
  window)
    front=$(osascript -l JavaScript -e "$FRONT_JS")
    start
    say "$(osascript -l JavaScript -e "$FRONT_JS")" "$front" "the app in front stays in front"
    n=$(osascript -l JavaScript -e "$WINDOW_JS" "$WIN")
    picture "$n" "$T/1.png"; reads "$T/1.png" "$TRUST" "the trust code"
    : > "$T/next"; for i in $(seq 120); do [ -e "$T/second" ] && break; sleep 0.1; done
    say "$(osascript -l JavaScript -e "$WINDOW_JS" "$WIN")" "$n" "the pairing code is in the same window"
    picture "$n" "$T/2.png"; reads "$T/2.png" "$PAIR" "the pairing code"
    [ -z "${2:-}" ] || cp "$T/1.png" "$T/2.png" "$2"/
    : > "$T/end"; say "$(gone "$WIN")" gone "it closes when its process ends"
    start
    { kill -9 "$SHOW"; wait "$SHOW"; } 2>/dev/null
    say "$(gone "$WIN")" gone "it closes when its process is killed"
    # its own button, pressed from inside: the same program with a timer that presses it
    ( . "$REPO/common/auster"; printf '%s\n' "${AU_WIN_JS/  app.run;/  \$.NSTimer.scheduledTimerWithTimeIntervalTargetSelectorUserInfoRepeats(1.5, win, \"performClose:\", \$(), false);
  app.run;}" ) > "$T/close.js"
    { printf '%s\n' "Closing by itself." "$TRUST"; sleep 4; } | osascript -l JavaScript "$T/close.js" > "$T/up"
    say "$? $(cat "$T/up")" "3 up" "its close button ends it" ;;
  full)
    osascript -l JavaScript -e "$FULL_JS" > /dev/null 2>&1 & F=$!
    sleep 3
    start
    sleep 0.5
    say "$(osascript -l JavaScript -e "$FILLS_JS" "$F")" true "the app behind it fills the screen"
    screencapture -x -m "$T/full.png"
    say "$(osascript -l JavaScript -e "$FILLS_JS" "$F")" true "and still does once the picture is taken"
    [ -z "${2:-}" ] || cp "$T/full.png" "$2"/
    reads "$T/full.png" "$TRUST" "over a full-screen app, from a picture of the whole screen"
    : > "$T/end"; wait "$F" 2>/dev/null ;;
  text)
    for k in TRUST PAIR; do
      w=WORDS1; [ "$k" = TRUST ] || w=WORDS2
      printf '%s\n' '#!/bin/bash' 'export LC_ALL=C SSH_TTY=by-hand' "$(declare -p TRUST PAIR WORDS1 WORDS2)" ". '$REPO/common/auster'" \
        "printf '\\033]0;auster-codes-$k\\007'" "trap au_qr_leave EXIT" "printf '\\033[8;60;100t'; sleep 0.5" \
        "au_link_draw \"\$$k\" \"\${$w[@]}\"; stty size > '$T/size'" 'for i in 1 2 3 4 5 6 7 8 9 10; do sleep 0.5; au_text_fit; done' > "$T/$k.command"
      chmod 700 "$T/$k.command"
      rm -f "$T/size"
      open -a Terminal "$T/$k.command"
      for i in $(seq 100); do [ -s "$T/size" ] && break; sleep 0.1; done
      sleep 1
      n=$(osascript -l JavaScript -e "$WINDOW_JS" - "auster-codes-$k")
      if [ "$k" = TRUST ]; then l=$TRUST; else l=$PAIR; fi
      echo "      Terminal's window, lines and columns: $(cat "$T/size")"
      picture "$n" "$T/$k.png"; reads "$T/$k.png" "$l" "as text in Terminal, $k"
      [ -z "${2:-}" ] || cp "$T/$k.png" "$2"/
      sleep 5
    done ;;
  *) sed -n '2,17s/^# \{0,1\}//p' "$0"; exit 2 ;;
esac
exit "$bad"
