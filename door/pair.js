// The pairing page's script (docs/plans/front-door.md, section 7), served as it is by the front door at /pair, and
// run by the suite under osascript with stand-ins. The code travels only after `#`, so it is never in a request line,
// a log or a Referer; this script reads it, clears it from the address and posts it as JSON. In a browser that names
// itself as another than Safari it posts nothing, so the code is not spent where the pairing would not be kept. When
// the device was paired for someone else, what the chat page kept there is that person's, and goes before the new
// person's chat opens (docs/plans/app-store.md, AS15): once the Mac has said it would pair the device, and before it
// does, so that the Mac pairs only a device this page has found empty (docs/plans/history.md, section 10a, F1).
// Whose it was is remembered here, beside what was kept, since the Mac forgets a device that was revoked.
(function () {
  var msg = document.getElementById('msg');
  var code = String(location.hash || '').slice(1).split('.')[0];
  var hist = window.history, MINE = 'auster.account', was = null;
  if (hist && hist.replaceState) hist.replaceState(null, '', location.pathname);
  // The Auster app named before Safari (docs/plans/app-store.md, section 12, item 9)
  if (/CriOS|FxiOS|EdgiOS|OPiOS|OPT\/|GSA\/|DuckDuckGo|YaBrowser|Brave/.test(navigator.userAgent || '')) {
    msg.textContent = 'This browser can\'t keep a pairing with this Mac. Get Auster AI from the App Store and scan ' +
      'the code on the Mac\'s screen with it. Or make Safari this device\'s default browser in Settings, then scan ' +
      'the code again.';
    return;
  }
  if (!/^[0-9a-f]{32}$/.test(code)) {
    msg.textContent = 'There is no pairing code in this link. Scan the code on the Mac\'s screen again.';
    return;
  }
  try { was = localStorage.getItem(MINE); } catch (e) {}
  // A run of the yes: the Mac's check, the clearing, the pairing. One timer of 15 s runs from the yes and starts again
  // at each answer (`go`); when it runs out with a step unanswered, the run stops for good, and whatever answers later
  // is ignored, since a deletion cannot be called back. A deletion another window holds waits for that window, as the
  // page says, with no timer (`hold`) until it goes on.
  function begin() {
    var run = { over: false, n: 0 };
    run.go = function () {
      if (run.over) return false;
      var k = ++run.n;
      setTimeout(function () {
        if (k !== run.n || run.over) return;
        run.over = true;
        // once the clearing is done the Mac may yet pair it, late, so its words say only what is sure
        if (run.cleared) msg.textContent = 'What this device kept was removed, but the Mac didn\'t answer in time. ' +
          'Close Auster, or this page, and open it again: if the chat doesn\'t open, ask whoever runs the Mac for a ' +
          'new code.';
        // In a browser every page of it closed, and none opened before the scan: a chat in another tab may be suspended,
        // and a deletion waits for it (history.md, section 10a, "F1's cause")
        else msg.textContent = 'This device couldn\'t finish removing what it kept, so it wasn\'t paired. Close ' +
          'Auster and open it again, or in a browser close every page of it, then scan the code again, or ask ' +
          'whoever runs the Mac for a new one.';
      }, 15000);
      return true;
    };
    run.hold = function () { run.n++; };
    run.end = function () { run.over = true; };
    run.go();
    return run;
  }
  // The clearing, one step at a time: every database there is but the script's notes, by what is there and not by
  // name; then the notes, AusterHistory; then a look again, which must find nothing; and only then the page's
  // settings, which say whose the device was, so that a page loaded again before then is asked again; then `then`. A
  // deletion that fails, a database still there, or a listing that fails, stops it with a button that tries again
  // (`again`).
  function clear(run, then, again) {
    function stop() {
      if (run.over) return;
      run.end();
      msg.textContent = 'Some of what this device kept could not be removed. Close Auster\'s other windows on this ' +
        'device, then try again.';
      var b = document.getElementById('replace');
      b.textContent = 'Try again';
      b.hidden = false;
      b.onclick = function () { b.hidden = true; again(); };
    }
    function list(next) {
      indexedDB.databases().then(function (all) { if (run.go()) next(all); }, stop);
    }
    function drop(names, next) {
      if (!names.length) { next(); return; }
      var r = indexedDB.deleteDatabase(names.shift());
      r.onsuccess = function () { if (run.go()) drop(names, next); };
      r.onerror = stop;
      r.onblocked = function () {
        if (run.over) return;
        run.hold();
        msg.textContent = 'Close Auster\'s other windows on this device to go on.';
      };
    }
    try {
      list(function (all) {
        var names = [], notes = false;
        all.forEach(function (d) {
          if (d.name === 'AusterHistory') { notes = true; return; }
          names.push(d.name);
        });
        if (notes) names.push('AusterHistory');
        drop(names, function () {
          list(function (left) {
            if (left.length) { stop(); return; }
            try { localStorage.clear(); sessionStorage.clear(); } catch (e) { stop(); return; }
            then();
          });
        });
      });
    } catch (e) { stop(); }
  }
  // The number the Mac asks for, when it gives one, shown for two seconds and no longer: nothing waits here on the Mac
  // (docs/plans/history.md, section 6)
  function home(j) {
    try { localStorage.setItem(MINE, j.account); } catch (e) {}
    var pin = String(j.pin || '');
    if (!/^[0-9]{4}$/.test(pin)) { location.replace('/'); return; }
    msg.textContent = 'Paired. Number for the Mac: ' + pin.split('').join(' ');
    setTimeout(function () { location.replace('/'); }, 2000);
  }
  // check: the Mac's look before the clearing, which pairs nothing and spends nothing. RUN: the yes's run, whose timer
  // each answer starts again. CLEARED: what was kept is gone, so a refusal says so
  function post(replace, check, run, cleared) {
    var body = { code: code, touch: (navigator.maxTouchPoints || 0) > 1 };
    if (was) body.was = was;
    if (replace) body.replace = true;
    if (check) body.check = true;
    fetch('/pair', { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body) }).then(function (r) {
      return r.json().then(function (j) { return { ok: r.ok, j: j }; }, function () { return { ok: r.ok, j: {} }; });
    }).then(function (x) {
      if (run && !run.go()) return;
      var e = x.j && x.j.error;
      if (x.ok && check && x.j.ok === true) {
        // the Mac would pair it: cleared now, and paired once nothing is left, not before
        clear(run, function () { run.cleared = true; post(true, false, run, true); }, yes);
        return;
      }
      if (x.ok && check && x.j.already === true) { post(true, false, run); return; }   // already the code's account's
      if (x.ok && check && x.j.paired === true) {
        // a door that does not know `check` paired it at once: cleared after the Mac's yes, as v0.2.0 did
        var after = function (r) { clear(r, function () { r.end(); home(x.j); }, function () { after(begin()); }); };
        after(run);
        return;
      }
      if (run) run.end();
      if (x.ok && !check) home(x.j);
      else if (cleared && e !== 'busy') msg.textContent = 'What this device kept was removed, but the code ran out ' +
        'or was used. Ask whoever runs the Mac for a new code.';
      else if (e === 'used') msg.textContent = 'This code was already used by another device. Tell whoever runs the ' +
        'Mac.';
      else if (e === 'other-account') {
        // Which way it is, the Mac says (HD18): a shared device made a person's own keeps what is on it, and is paired
        // with no check; every other way, and a Mac that says nothing of it, is checked, cleared, then paired
        var own = x.j.from === 'household' && x.j.to === 'person';
        if (own) msg.textContent = 'This device is shared now. Make it this person\'s own? Every conversation on ' +
          'it will then be kept on the Mac as theirs, where whoever runs the Mac can read them. The pairing it has ' +
          'now ends.';
        else if (x.j.from === 'person' && x.j.to === 'household') msg.textContent = 'Make this a shared device? ' +
          'Any pairing it has now ends, and the conversations kept on this device are removed. Those already ' +
          'carried stay with their owner\'s other devices.';
        else msg.textContent = 'This device was last paired with this Mac for someone else. Pair it for the person ' +
          'this code is for instead? Any pairing it has now ends, and the conversations kept on this device are ' +
          'removed.';
        var b = document.getElementById('replace');
        b.hidden = false;
        b.onclick = function () { b.hidden = true; if (own) post(true); else yes(); };
      } else if (e === 'busy') msg.textContent = 'Too many tries from this device. Wait a minute, then scan again.';
      else msg.textContent = 'This code isn\'t known. Scan the code on the Mac\'s screen again.';
    }, function () {
      if (run && run.over) return;
      if (run) run.end();
      msg.textContent = 'This device couldn\'t reach the Mac. Scan the code again.';
    });
  }
  function yes() { post(true, true, begin()); }
  post(false);
})();
