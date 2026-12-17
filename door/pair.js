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
  if (/CriOS|FxiOS|EdgiOS|OPiOS|OPT\/|GSA\/|DuckDuckGo|YaBrowser|Brave/.test(navigator.userAgent || '')) {
    msg.textContent = 'This browser can\'t keep a pairing with this Mac. Make Safari this device\'s default ' +
      'browser in Settings, then scan the code on the Mac\'s screen again.';
    return;
  }
  if (!/^[0-9a-f]{32}$/.test(code)) {
    msg.textContent = 'There is no pairing code in this link. Scan the code on the Mac\'s screen again.';
    return;
  }
  try { was = localStorage.getItem(MINE); } catch (e) {}
  // Every database there is, by what is there and not by name, and the page's settings; then on. A database another
  // window holds open goes once that window is closed.
  function clear(then) {
    var left = 1;
    function done() { if (--left === 0) then(); }
    try {
      localStorage.clear();
      indexedDB.databases().then(function (all) {
        all.forEach(function (d) {
          left++;
          var r = indexedDB.deleteDatabase(d.name);
          r.onsuccess = r.onerror = done;
          r.onblocked = function () { msg.textContent = 'Close Auster\'s other windows on this device to go on.'; };
        });
        done();
      }, done);
    } catch (e) { done(); }
  }
  function post(replace) {
    var body = { code: code, touch: (navigator.maxTouchPoints || 0) > 1 };
    if (was) body.was = was;
    if (replace) body.replace = true;
    fetch('/pair', { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body) }).then(function (r) {
      return r.json().then(function (j) { return { ok: r.ok, j: j }; }, function () { return { ok: r.ok, j: {} }; });
    }).then(function (x) {
      var e = x.j && x.j.error;
      if (x.ok) {
        var home = function () {
          try { localStorage.setItem(MINE, x.j.account); } catch (e) {}
          location.replace('/');
        };
        if (replace) clear(home); else home();  // once the Mac has said yes, and not before
        return;
      }
      if (e === 'used') msg.textContent = 'This code was already used by another device. Tell whoever runs the Mac.';
      else if (e === 'other-account') {
        msg.textContent = 'This device was last paired with this Mac for someone else. Pair it for the person ' +
          'this code is for instead? Any pairing it has now ends, and the conversations kept on this device are ' +
          'removed.';
        var b = document.getElementById('replace');
        b.hidden = false;
        b.onclick = function () { b.hidden = true; post(true); };
      } else if (e === 'busy') msg.textContent = 'Too many tries from this device. Wait a minute, then scan again.';
      else msg.textContent = 'This code isn\'t known. Scan the code on the Mac\'s screen again.';
    }, function () { msg.textContent = 'This device couldn\'t reach the Mac. Scan the code again.'; });
  }
  post(false);
})();
