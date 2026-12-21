// Stand-ins for the trust page's and the pairing page's scripts (docs/plans/front-door.md, section 15, "The trust
// page's script"): location, window, document, navigator, Image, setTimeout, setInterval and fetch, under JavaScript
// for Automation, which has none of them. Pure computation: nothing is shown and nothing leaves the process.
//
//   osascript -l JavaScript tests/door-js.js trust SCRIPT CONFIG
//       the trust page with Safari's user agent: loaded with session S, it probes; ping loads and /trusted does not;
//       the hash becomes T with no hashchange and the timer fires; both load; the hash becomes U and hashchange fires
//   osascript -l JavaScript tests/door-js.js trust-ua SCRIPT CONFIG USER-AGENT
//       the trust page loaded with session S in another browser, its probes left unanswered
//   osascript -l JavaScript tests/door-js.js pair SCRIPT USER-AGENT HASH [ERROR [WAS [PIN [FAIL]]]]
//       the pairing page loaded at /pair with HASH, on a device last paired for WAS where it is given; the post
//       answered {"paired":true,"account":"anew"}, with "pin":PIN where it is given, or the first one refused with
//       ERROR and, where the page then offers its button, the button pressed. What the chat page kept is there to be
//       cleared: the script's notes, AusterHistory, listed first, then two databases, One and Two, the second held
//       open by another window until the script has said so; FAIL names one whose first deletion fails, and the
//       button the page then offers is pressed too. ERROR `other-account,used` refuses the button's post too, as a
//       code that has run out does; `other-account/FROM/TO` is the refusal with its "from" and "to" (history.md,
//       HD18). `-` stands for a WAS or PIN not given. Timers the script set fire once all else is done
//
// It prints what the script did, a line each: `probe URL`, `shown STATE` (the one s-* section not hidden), `when
// TEXT`, `href ID URL`, `timer MS`, `fetch METHOD URL BODY`, `replaceState URL`, `replace URL`, `msg TEXT`, `button
// shown`, `storage cleared`, `delete DATABASE`, for the one held open `blocked MSG`, `failed DATABASE` for FAIL's first
// deletion, and `keep KEY VALUE` for a setting written.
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
  var els = {}, winOn = {}, docOn = {}, timers = [], images = [], seen = 0, refusals = [], pin = '', fail = '';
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
    var e = refusals.shift(), w = (e || '').split('/'), j = { paired: true, account: 'anew' };
    if (e) j = w.length === 3 ? { error: w[0], from: w[1], to: w[2] } : { error: e };
    else if (pin) j.pin = pin;
    return thenable({ ok: !e, json: function () { return thenable(j); } });
  };
  var kept = {};
  globalThis.localStorage = { clear: function () { kept = {}; say('storage cleared'); },
    getItem: function (k) { return k in kept ? kept[k] : null; },
    setItem: function (k, v) { kept[k] = String(v); say('keep', k, v); } };
  var asked = [];   // the databases asked to go, each settled once the script has set what it waits for
  globalThis.indexedDB = {
    databases: function () {
      return thenable([{ name: 'AusterHistory', version: 1 }, { name: 'One', version: 1 }, { name: 'Two', version: 1 }]);
    },
    deleteDatabase: function (n) { var r = { name: n }; say('delete', n); asked.push(r); return r; }
  };
  function settle() {   // those asked while it runs too, as the notes are once the others are gone
    for (var i = 0; i < asked.length; i++) {
      var r = asked[i];
      if (r.settled) continue;
      r.settled = true;
      if (r.name === 'Two') { r.onblocked(); say('blocked', el('msg').textContent); }
      if (r.name === fail) { fail = ''; say('failed', r.name); r.onerror(); } else r.onsuccess();
    }
  }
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
    refusals = (argv[4] || '').split(',').filter(Boolean);
    if (argv[5] && argv[5] !== '-') kept['auster.account'] = argv[5];
    if (argv[6] && argv[6] !== '-') pin = argv[6];
    fail = argv[7] || '';
    (0, eval)(src);
    say('msg', el('msg').textContent);
    if (el('replace').onclick) { say('button', el('replace').hidden ? 'hidden' : 'shown'); el('replace').onclick(); settle(); }
    if (argv[4]) say('msg', el('msg').textContent);
    if (argv[7] && !el('replace').hidden) {
      say('button', el('replace').textContent);
      el('replace').onclick();
      settle();
    }
    for (var t = 0; t < timers.length; t++) timers[t]();
  }
  return out.join('\n');
}
