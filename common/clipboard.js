// jobs/clipboard.js: a device's key on this Mac's clipboard, and nowhere else (docs/plans/app.md, section 6), for
// `auster key copy <name>`. One of Auster's own programs (common/driver.sh's AU_PROGRAMS): copied byte for byte
// from the tree's common/clipboard.js, kept in jobs/previous/ and put back by `auster rollback` like the others.
//
//   osascript -l JavaScript jobs/clipboard.js write < key     the key on standard input: 32 hex characters, its
//                                                               trailing newline dropped, never an argument
//   osascript -l JavaScript jobs/clipboard.js clear <count>   clears the clipboard only if its change count is
//                                                               still <count>, the one `write` printed
//
// write prepares the general pasteboard with NSPasteboardContentsCurrentHostOnly, so that Universal Clipboard does not
// carry the key to the person's other Apple devices (pbcopy cannot ask for this), and writes the key as plain text,
// marked org.nspasteboard.ConcealedType and org.nspasteboard.TransientType, which clipboard managers that follow
// nspasteboard.org leave out of their history. It prints only the clipboard's change count, never the key. clear
// prints `cleared`, or `changed` when something else has been copied since, which it leaves as it is.
// Anything else, or a failure, throws: osascript exits 1, prints nothing on standard output, and nothing is claimed.
ObjC.import("AppKit");

function run(argv) {
  var pb = $.NSPasteboard.generalPasteboard, hostOnly, d, s;
  if (argv.length === 1 && argv[0] === "write") {
    hostOnly = Number($.NSPasteboardContentsCurrentHostOnly);
    if (hostOnly !== 1) throw new Error("the host-only option is not known");
    d = $.NSFileHandle.fileHandleWithStandardInput.readDataOfLength(34);
    s = ObjC.unwrap($.NSString.alloc.initWithDataEncoding(d, $.NSASCIIStringEncoding));
    if (typeof s !== "string") throw new Error("no key");
    s = s.replace(/\n$/, "");
    if (!/^[0-9a-f]{32}$/.test(s)) throw new Error("no key");
    pb.prepareForNewContentsWithOptions(hostOnly);
    if (!pb.setStringForType($(s), "public.utf8-plain-text") ||
        !pb.setStringForType($(""), "org.nspasteboard.ConcealedType") ||
        !pb.setStringForType($(""), "org.nspasteboard.TransientType")) {
      pb.clearContents;
      throw new Error("not written");
    }
    return String(Number(pb.changeCount));
  }
  if (argv.length === 2 && argv[0] === "clear" && /^(0|[1-9][0-9]{0,17})$/.test(argv[1])) {
    if (String(Number(pb.changeCount)) !== argv[1]) return "changed";
    pb.clearContents;
    return "cleared";
  }
  throw new Error("usage: clipboard.js write | clear <count>");
}
