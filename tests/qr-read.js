// tests/qr-read.js: reads back the QR codes common/auster draws as text (B7, AU_QR_JS), for V7's tests. Run as
//   osascript -l JavaScript tests/qr-read.js FILE
// FILE is what a test's AU_SCREEN received. Each run of lines that begin with the drawing's colors is one code. Each is
// made into the picture a terminal would show, and read by Core Image's CIDetector, as phase 2 read its code back
// (docs/phase-2.md, section 7): a character is eight pixels wide and sixteen high, a half block fills its half in the
// character's color, and the rest is its background. It is read twice, at a line spacing of 1 and of 1.3, the second with
// five pixels more above every character, in its background, as Terminal adds them (docs/phase-4.md). It prints one line
// for each code, in order: the text it holds, or `unreadable` unless both readings give the same text. Pure ASCII.
ObjC.import("AppKit");
ObjC.import("CoreImage");

var COLOURS = /^\u001b\[38;5;(16|231);48;5;(16|231)m/, RESET = "\u001b[0m";

function cells(l) {   // a line -> its characters, each [the character, its color is black, its background is black]
  var out = [], fg = false, bg = false, c;
  while (l !== "" && l !== RESET) {
    c = COLOURS.exec(l);
    if (c) { fg = c[1] === "16"; bg = c[2] === "16"; l = l.slice(c[0].length); continue; }
    out.push([l.charAt(0), fg, bg]);
    l = l.slice(1);
  }
  return out;
}

function black(cell, y, gap) {   // whether the row of pixels y of a character is black
  var c = cell[0], on = y >= gap && (c === "\u2588" || (c === "\u2580" && y < gap + 8) || (c === "\u2584" && y >= gap + 8));
  return on ? cell[1] : cell[2];
}

function decode(lines, gap) {
  var line = 16 + gap, w = lines[0].length * 8, h = lines.length * line, x, y, l;
  var rep = $.NSBitmapImageRep.alloc.initWithBitmapDataPlanesPixelsWidePixelsHighBitsPerSampleSamplesPerPixelHasAlphaIsPlanarColorSpaceNameBytesPerRowBitsPerPixel(
    null, w, h, 8, 1, false, false, $.NSDeviceWhiteColorSpace, 0, 0);
  var dark = $.NSColor.colorWithDeviceWhiteAlpha(0, 1), white = $.NSColor.colorWithDeviceWhiteAlpha(1, 1);
  for (y = 0; y < h; y++) {
    l = lines[Math.floor(y / line)];
    for (x = 0; x < w; x++) rep.setColorAtXY(black(l[Math.floor(x / 8)], y % line, gap) ? dark : white, x, y);
  }
  var image = $.CIImage.alloc.initWithBitmapImageRep(rep);
  var options = $.NSDictionary.dictionaryWithObjectForKey($.CIDetectorAccuracyHigh, $.CIDetectorAccuracy);
  var found = $.CIDetector.detectorOfTypeContextOptions($.CIDetectorTypeQRCode, $.CIContext.context, options).featuresInImage(image);
  if (Number(found.count) !== 1) return "unreadable";
  var text = ObjC.unwrap(found.objectAtIndex(0).messageString);
  return typeof text === "string" ? text : "unreadable";
}

function read(lines) {
  if (lines.some(function (l) { return l.length !== lines[0].length; })) return "unreadable";
  var one = decode(lines, 0);
  return one === decode(lines, 5) ? one : "unreadable";
}

function run(argv) {
  var d = $.NSData.dataWithContentsOfFile(argv[0]);
  if (d.isNil()) return "";
  var t = ObjC.unwrap($.NSString.alloc.initWithDataEncoding(d, $.NSUTF8StringEncoding));
  if (typeof t !== "string") return "";
  var lines = t.split("\n"), codes = [], code = null, i, l;
  for (i = 0; i <= lines.length; i++) {
    l = i < lines.length ? lines[i] : "";
    if (!COLOURS.test(l)) { if (code) codes.push(code); code = null; continue; }
    code = code || [];
    code.push(cells(l));
  }
  return codes.map(read).join("\n");
}
