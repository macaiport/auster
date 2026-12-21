// The trust page's script (docs/plans/front-door.md, section 7), served as it is by the front door at /start, and run
// by the suite under osascript with stand-ins. It reads window.AUSTER (the Mac's .local name and its two ports) and
// the session from location.hash at every probe, never once at load: a second trust code opened in a tab already on
// this page changes only the fragment. Two probes, each an image: /ping by the Mac's name over plain HTTP, and
// /trusted over HTTPS, which loads only if this device trusts the Mac.
(function () {
  var cfg = window.AUSTER;
  var states = ['checking', 'trusted', 'untrusted', 'noname', 'nosession', 'nosession-trusted', 'notsafari',
    'standalone'];
  var n = 0;
  var ua = navigator.userAgent || '';
  var notSafari = /CriOS|FxiOS|EdgiOS|OPiOS|OPT\/|GSA\/|DuckDuckGo|YaBrowser|Brave/.test(ua);
  // An iPhone or an iPad, whose Safari may call itself a Mac but has a touch screen: the Auster app comes first
  // there, in every state, the steps in Settings fold under "Without the app", and Safari is not asked for
  // (docs/plans/phone-app.md, section 8, change 1). Other devices see the page as it was.
  var ios = /iPhone|iPad|iPod/.test(ua) || (/Macintosh/.test(ua) && (navigator.maxTouchPoints || 0) > 1);

  function el(id) { return document.getElementById(id); }
  function session() {
    var s = String(location.hash || '').slice(1).split('.')[0];
    return /^[A-Za-z0-9_-]{11}$/.test(s) ? s : '';
  }
  function two(v) { return (v < 10 ? '0' : '') + v; }
  function show(state) {
    for (var i = 0; i < states.length; i++) el('s-' + states[i]).hidden = states[i] !== state;
    el('app').hidden = !ios;
    if (state === 'trusted' || state === 'nosession-trusted') {
      el('chat-' + state).href = 'https://' + cfg.name + ':' + cfg.httpsPort + '/';
    }
    if (state === 'untrusted') {
      el('profile').href = '/auster.mobileconfig';
      el('crt').href = '/auster.crt';
    }
  }
  function probe(url, done) {
    var img = new Image();
    img.onload = function () { done(true); };
    img.onerror = function () { done(false); };
    img.src = url;
  }
  function check() {
    if (navigator.standalone) { show('standalone'); return; }
    if (notSafari) { show('notsafari'); return; }
    var s = session(), k = ++n, got = 0, ping = false, trusted = false;
    function decide() {
      if (++got < 2) return;
      var d = new Date();
      el('when').textContent = 'Last checked at ' + two(d.getHours()) + ':' + two(d.getMinutes()) + ':' +
        two(d.getSeconds()) + '.';
      if (!s) show(trusted ? 'nosession-trusted' : 'nosession');
      else show(trusted ? 'trusted' : ping ? 'untrusted' : 'noname');
    }
    probe('http://' + cfg.name + ':' + cfg.trustPort + '/ping?n=' + k, function (ok) { ping = ok; decide(); });
    probe('https://' + cfg.name + ':' + cfg.httpsPort + '/trusted?s=' + encodeURIComponent(s) + '&n=' + k,
      function (ok) { trusted = ok; decide(); });
  }
  el('safari').hidden = ios;
  el('fold').open = !ios;
  el('without').hidden = !ios;
  show('checking');
  check();
  setInterval(check, 3000);
  window.addEventListener('hashchange', check);
  document.addEventListener('visibilitychange', function () { if (!document.hidden) check(); });
})();
