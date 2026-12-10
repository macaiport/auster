// Stand-ins for the trust page's and the pairing page's scripts (docs/plans/front-door.md, section 15, "The trust
// page's script"): location, window, document, navigator, Image, setTimeout, setInterval and fetch, under JavaScript
// for Automation, which has none of them. Pure computation: nothing is shown and nothing leaves the process.
//
//   osascript -l JavaScript tests/door-js.js trust SCRIPT CONFIG
//       the trust page with Safari's user agent: loaded with session S, it probes; ping loads and /trusted does not;
//       the hash becomes T with no hashchange and the timer fires; both load; the hash becomes U and hashchange fires
//   osascript -l JavaScript tests/door-js.js trust-ua SCRIPT CONFIG USER-AGENT
//       the trust page loaded with session S in another browser, its probes left unanswered
//   osascript -l JavaScript tests/door-js.js pair SCRIPT USER-AGENT HASH [ERROR]
//       the pairing page loaded at /pair with HASH; the post answered {"paired":true}, or the first one refused with
//       ERROR and, where the page then offers its button, the button pressed
//
// It prints what the script did, a line each: `probe URL`, `shown STATE` (the one s-* section not hidden), `when
// TEXT`, `href ID URL`, `timer MS`, `fetch METHOD URL BODY`, `replaceState URL`, `replace URL`, `msg TEXT` and
// `button shown`.
ObjC.import('Foundation');
var S = 'Ab3_dE-fGh1', T = 'Tt0_tT-tTt2', U = 'Uu9-uU_uUu3';
var SAFARI = 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) ' +
  'Version/27.2 Mobile/15E148 Safari/604.1';

function read(p) { return $.NSString.stringWithContentsOfFileEncodingError(p, $.NSUTF8StringEncoding, null).js; }

// thenable: a promise that settles at once, since JavaScript for Automation runs no event loop for the script.
function thenable(v) {
  return { then: function (ok) { var r = ok ? ok(v) : v; return r && typeof r.then === 'function' ? r : thenable(r); } };
}

function run(argv) {
  var out = [];
  function say() { out.push(Array.prototype.join.call(arguments, ' ')); }
  var mode = argv[0], src = read(argv[1]);
  var els = {}, winOn = {}, docOn = {}, timers = [], images = [], seen = 0, refusal;
  function el(id) {
    if (!els[id]) els[id] = { id: id, hidden: true, href: undefined, textContent: '', onclick: null };
    return els[id];
  }
  var loc = { hash: '', pathname: '/start', replace: function (u) { say('replace', u); } };
  globalThis.location = loc;
  globalThis.navigator = { userAgent: SAFARI, standalone: false, maxTouchPoints: 5 };
  globalThis.window = { AUSTER: null, addEventListener: function (t, f) { winOn[t] = f; },
    history: { replaceState: function (s, t, u) { say('replaceState', u); } } };
  globalThis.document = { hidden: false, getElementById: el, addEventListener: function (t, f) { docOn[t] = f; } };
  globalThis.Image = function () { images.push(this); };
  globalThis.setInterval = function (f, ms) { timers.push(f); say('timer', ms); return timers.length; };
  globalThis.setTimeout = function (f, ms) { timers.push(f); say('timer', ms); return timers.length; };
  globalThis.fetch = function (url, o) {
    say('fetch', o.method, url, o.body);
    var e = refusal;
    refusal = undefined;
    return thenable({ ok: !e, json: function () { return thenable(e ? { error: e } : { paired: true }); } });
  };
  function probes() { for (; seen < images.length; seen++) say('probe', images[seen].src); }
  function answer(ping, trusted) {
    images.forEach(function (img) {
      if (img.answered) return;
      img.answered = true;
      var ok = /\/ping\?/.test(img.src) ? ping : trusted;
      (ok ? img.onload : img.onerror)();
    });
  }
  function state() {
    var shown = Object.keys(els).filter(function (k) { return /^s-/.test(k) && els[k].hidden === false; });
    say('shown', shown.map(function (k) { return k.slice(2); }).join(','));
    if (els.when) say('when', els.when.textContent);
    ['profile', 'crt', 'chat-trusted', 'chat-nosession-trusted'].forEach(function (id) {
      if (els[id] && els[id].href !== undefined) say('href', id, els[id].href);
    });
  }

  if (mode === 'trust' || mode === 'trust-ua') {
    window.AUSTER = JSON.parse(read(argv[2]));
    if (mode === 'trust-ua') navigator.userAgent = argv[3];
    loc.hash = '#' + S;
    (0, eval)(src);
    probes();
    if (mode === 'trust-ua') { state(); return out.join('\n'); }
    answer(true, false);
    state();
    loc.hash = '#' + T;
    timers[0]();
    probes();
    answer(true, true);
    state();
    loc.hash = '#' + U;
    winOn.hashchange();
    probes();
  } else if (mode === 'pair') {
    navigator.userAgent = argv[2];
    loc.pathname = '/pair';
    loc.hash = argv[3];
    refusal = argv[4];
    (0, eval)(src);
    say('msg', el('msg').textContent);
    if (el('replace').onclick) { say('button', el('replace').hidden ? 'hidden' : 'shown'); el('replace').onclick(); }
  }
  return out.join('\n');
}
