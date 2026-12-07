// The pairing page's script (docs/plans/front-door.md, section 7), served as it is by the front door at /pair, and
// run by the suite under osascript with stand-ins. The code travels only after `#`, so it is never in a request line,
// a log or a Referer; this script reads it, clears it from the address and posts it as JSON. In a browser that names
// itself as another than Safari it posts nothing, so the code is not spent where the pairing would not be kept.
(function () {
  var msg = document.getElementById('msg');
  var code = String(location.hash || '').slice(1).split('.')[0];
  var hist = window.history;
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
  function post(replace) {
    var body = { code: code, touch: (navigator.maxTouchPoints || 0) > 1 };
    if (replace) body.replace = true;
    fetch('/pair', { method: 'POST', credentials: 'same-origin', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body) }).then(function (r) {
      return r.json().then(function (j) { return { ok: r.ok, j: j }; }, function () { return { ok: r.ok, j: {} }; });
    }).then(function (x) {
      var e = x.j && x.j.error;
      if (x.ok) { location.replace('/'); return; }
      if (e === 'used') msg.textContent = 'This code was already used by another device. Tell whoever runs the Mac.';
      else if (e === 'other-account') {
        msg.textContent = 'This browser is already paired with this Mac for someone else. Pair it for the person ' +
          'this code is for instead? The pairing it has now ends.';
        var b = document.getElementById('replace');
        b.hidden = false;
        b.onclick = function () { b.hidden = true; post(true); };
      } else if (e === 'busy') msg.textContent = 'Too many tries from this device. Wait a minute, then scan again.';
      else msg.textContent = 'This code isn\'t known. Scan the code on the Mac\'s screen again.';
    }, function () { msg.textContent = 'This device couldn\'t reach the Mac. Scan the code again.'; });
  }
  post(false);
})();
