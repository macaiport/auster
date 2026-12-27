// tests/webkit.js: what a Mac's own WebKit makes of a page, for T176. Run as
//   CFFIXED_USER_HOME="$HOME" osascript -l JavaScript tests/webkit.js FILE
// FILE is a page. It is loaded into a WKWebView that is in no window and keeps no data, at no address, and the page
// answers by setting its title to "R:" and the answer. Prints the answer, or `no answer` after 20 seconds.
// WebKit makes folders of its own in the home folder Core Foundation names, which is the account's whatever HOME says,
// unless CFFIXED_USER_HOME names another: a test names its own (measured 2026-12-27, macOS 27.3). Pure ASCII.
ObjC.import("WebKit");

function run(argv) {
  var html = $.NSString.stringWithContentsOfFileEncodingError(argv[0], $.NSUTF8StringEncoding, null);
  var cfg = $.WKWebViewConfiguration.alloc.init;
  cfg.websiteDataStore = $.WKWebsiteDataStore.nonPersistentDataStore;
  var view = $.WKWebView.alloc.initWithFrameConfiguration($.NSMakeRect(0, 0, 400, 600), cfg);
  view.loadHTMLStringBaseURL(html, $.NSURL.URLWithString("about:blank"));
  for (var n = 0; n < 200; n++) {
    $.NSRunLoop.currentRunLoop.runUntilDate($.NSDate.dateWithTimeIntervalSinceNow(0.1));
    var title = view.title.js;
    if (title && title.indexOf("R:") === 0) return title.slice(2);
  }
  return "no answer";
}
