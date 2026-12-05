// Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M4): the QR code of one line of ASCII on
// standard input (a link, up to 400 characters), drawn as lines of half-block characters, black on white, with a
// quiet zone of three modules beside Core Image's one. Taken from Auster's own (AU_QR_JS in common/auster), which
// takes only a key; this one takes the trust and pairing links of section 7.
//
//   printf '%s\n' "$LINK" | osascript -l JavaScript scripts/phase-4/qr.js
ObjC.import("AppKit");
ObjC.import("CoreImage");
function run() {
  var d = $.NSFileHandle.fileHandleWithStandardInput.readDataOfLength(402);
  var s = ObjC.unwrap($.NSString.alloc.initWithDataEncoding(d, $.NSASCIIStringEncoding));
  if (typeof s !== "string" || !/^[!-~]{1,400}\n$/.test(s)) return "";
  var f = $.CIFilter.filterWithName("CIQRCodeGenerator");
  f.setValueForKey($(s.slice(0, -1)).dataUsingEncoding($.NSASCIIStringEncoding), "inputMessage");
  f.setValueForKey($("M"), "inputCorrectionLevel");
  var rep = $.NSBitmapImageRep.alloc.initWithCIImage(f.outputImage);
  var n = Number(rep.pixelsWide), g = $.NSColorSpace.genericGrayColorSpace, q = 3, m = [], out = [], x, y, r, l;
  if (!(n >= 21 && n <= 200) || n !== Number(rep.pixelsHigh)) return "";
  for (y = -q; y < n + q + 1; y++) {
    r = [];
    for (x = -q; x < n + q; x++) r.push(y >= 0 && y < n && x >= 0 && x < n && rep.colorAtXY(x, y).colorUsingColorSpace(g).whiteComponent < 0.5);
    m.push(r);
  }
  for (y = 0; y + 1 < m.length; y += 2) {
    l = "\u001b[38;5;16;48;5;231m";
    for (x = 0; x < m[y].length; x++) l += m[y][x] ? (m[y + 1][x] ? "█" : "▀") : (m[y + 1][x] ? "▄" : " ");
    out.push(l + "\u001b[0m");
  }
  return out.join("\n");
}
