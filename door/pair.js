// The pairing page's script (docs/plans/front-door.md, section 7), served as it is by the front door at /pair, and
// run by the suite under osascript with stand-ins. The code travels only after `#`, so it is never in a request line,
// a log or a Referer; this script reads it, clears it from the address and posts it as JSON. In a browser that names
// itself as another than Safari it posts nothing, so the code is not spent where the pairing would not be kept. When
// the device was paired for someone else, what the chat page kept there is that person's, and goes before the new
// person's chat opens (docs/plans/app-store.md, AS15). Whose it was is remembered here, beside what was kept, since the
// Mac forgets a device that was revoked.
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
  // Every database there is, by what is there and not by name, and the page's settings; then on. A database another
  // window holds open goes once that window is closed. The script's own notes, AusterHistory, go last, once every
  // other is gone; and a clearing that does not finish, or cannot tell what there is, stops here with a button that
  // tries again, since the chat would otherwise open for the new person over what was left (docs/plans/history.md,
  // section 5, "The device's copy and the Mac's").
  function clear(then) {
    var left = 1, failed = false, notes = false;
    function drop(name, next) {
      var r = indexedDB.deleteDatabase(name);
      r.onsuccess = next;
      r.onerror = function () { failed = true; next(); };
      r.onblocked = function () { msg.textContent = 'Close Auster\'s other windows on this device to go on.'; };
    }
    function stop() {
      msg.textContent = 'Some of what this device kept could not be removed. Close Auster\'s other windows on this ' +
        'device, then try again.';
      var b = document.getElementById('replace');
      b.textContent = 'Try again';
      b.hidden = false;
      b.onclick = function () { b.hidden = true; clear(then); };
    }
    function done() {
      if (--left > 0) return;
      if (failed) stop();
      else if (notes) { notes = false; left = 1; drop('AusterHistory', done); }
      else then();
    }
    try {
      localStorage.clear();
      indexedDB.databases().then(function (all) {
        all.forEach(function (d) {
          if (d.name === 'AusterHistory') { notes = true; return; }
          left++;
          drop(d.name, done);
        });
        done();
      }, function () { failed = true; done(); });
    } catch (e) { failed = true; done(); }
  }
  function post(replace, keep) {
    var body = { code: code, touch: (navigator.maxTouchPoints || 0) > 1 };
    if (was) body.was = was;
    if (replace) body.replace = true;
    fetch('/pair', { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body) }).then(function (r) {
      return r.json().then(function (j) { return { ok: r.ok, j: j }; }, function () { return { ok: r.ok, j: {} }; });
    }).then(function (x) {
      var e = x.j && x.j.error;
      if (x.ok) {
        // The number the Mac asks for, when it gives one, shown for two seconds and no longer: nothing waits here on
        // the Mac (docs/plans/history.md, section 6)
        var home = function () {
          try { localStorage.setItem(MINE, x.j.account); } catch (e) {}
          var pin = String(x.j.pin || '');
          if (!/^[0-9]{4}$/.test(pin)) { location.replace('/'); return; }
          msg.textContent = 'Paired. Number for the Mac: ' + pin.split('').join(' ');
          setTimeout(function () { location.replace('/'); }, 2000);
        };
        if (replace && !keep) clear(home); else home();  // once the Mac has said yes, and not before
        return;
      }
      if (e === 'used') msg.textContent = 'This code was already used by another device. Tell whoever runs the Mac.';
      else if (e === 'other-account') {
        // Which way it is, the Mac says (HD18): a shared device made a person's own keeps what is on it; every other
        // way, and a Mac that says nothing of it, clears it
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
        b.onclick = function () { b.hidden = true; post(true, own); };
      } else if (e === 'busy') msg.textContent = 'Too many tries from this device. Wait a minute, then scan again.';
      else msg.textContent = 'This code isn\'t known. Scan the code on the Mac\'s screen again.';
    }, function () { msg.textContent = 'This device couldn\'t reach the Mac. Scan the code again.'; });
  }
  post(false);
})();
