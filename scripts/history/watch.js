// The history plan's HM1 (docs/plans/history.md, section 3; docs/history.md): a watcher in the page's own world,
// loaded by a <script src> straight after <head>, before any of the page's code. It changes nothing in the page's
// store, and reports each of three ways to webkit.messageHandlers.hm (the harness's log), each line JSON with `w`:
//   idb   IndexedDB's own calls on LlamaUi's three tables: put, add, delete (a key, or a range, which it turns into
//         ids with getAllKeys in the same transaction, before the delete), clear (the same), and a cursor's update
//         and delete; reported as one entry per transaction, `commit` or `abort`
//   bc    the BroadcastChannel `x-storagemutated-1`, on which Dexie announces committed changes; `ev` the same
//         parts as a window event of that name
//   sum   short sums of every row, read every SUMS ms (from the script's ?sums=, 0 for never), and what changed
//         between two reads
// and `open` (an IndexedDB database opened, by whom it cannot say), `ls` (a localStorage key the page set, with the
// migrations' marker in full), `start` (the moment section 5 waits for: the migrations' marker lists all twelve),
// `csp` (what the page's content rule refused) and `list` (when the list of conversations first shows).
(function () {
  'use strict';
  var DB = 'LlamaUi', TABLES = ['conversations', 'messages', 'groups'];
  var MIGRATIONS = ['localstorage-prefix-v1', 'idxdb-database-v1', 'legacy-message-format-v2', 'theme-key-v1',
    'custom-json-key-v1', 'mcp-default-enabled-to-config-v1', 'config-type-normalization-v1', 'render-keys-unfold-v1',
    'model-org-name-key-v1', 'mcp-default-overrides-merge-v1', 'mcp-server-overrides-to-tool-policy-v1',
    'search-chats-default-disabled-v1'];
  var MARK = DB + '.migration-state';
  var hm = window.__hm = { idb: [], bc: [], ev: [], sum: [], open: [], ls: [], start: null };
  function post(o) {
    o.t = Math.round(performance.now());
    try { window.webkit.messageHandlers.hm.postMessage(JSON.stringify(o)); } catch (e) { /* not in the harness */ }
  }
  function keep(list, o) { list.push(o); post(o); }

  // 1. IndexedDB's calls
  var txs = new WeakMap(), txn = 0;
  function entry(store, op, key) {
    var tx = store.transaction;
    if (tx.db.name !== DB || TABLES.indexOf(store.name) < 0) return null;
    var t = txs.get(tx);
    if (!t) {
      t = { n: ++txn, e: [] };
      txs.set(tx, t);
      tx.addEventListener('complete', function () { keep(hm.idb, { w: 'idb', ev: 'commit', tx: t.n, e: t.e }); });
      tx.addEventListener('abort', function () { keep(hm.idb, { w: 'idb', ev: 'abort', tx: t.n, e: t.e }); });
    }
    var x = [store.name, op, key];
    t.e.push(x);
    return x;
  }
  function keyOf(store, v, k) {
    if (k !== undefined) return k;
    return store.keyPath && v ? v[store.keyPath] : null;
  }
  var OS = IDBObjectStore.prototype, CU = IDBCursor.prototype;
  ['put', 'add'].forEach(function (m) {
    var f = OS[m];
    OS[m] = function (v, k) {
      var r = f.apply(this, arguments);
      entry(this, m, keyOf(this, v, k));
      return r;
    };
  });
  function ranged(store, op, range) {  // the ids a range or a clear will take, read first in the same transaction
    var x = entry(store, op, range ? [range.lower, range.upper, range.lowerOpen, range.upperOpen] : null);
    if (x) {
      var g = range ? store.getAllKeys(range) : store.getAllKeys();
      g.onsuccess = function () { x.push(g.result); };
    }
  }
  var del = OS.delete, clear = OS.clear;
  OS.delete = function (k) {
    if (k instanceof IDBKeyRange) {
      ranged(this, 'deleteRange', k);
      return del.apply(this, arguments);
    }
    var r = del.apply(this, arguments);
    entry(this, 'delete', k);
    return r;
  };
  OS.clear = function () {
    ranged(this, 'clear', null);
    return clear.apply(this, arguments);
  };
  function cursorStore(c) { return c.source instanceof IDBIndex ? c.source.objectStore : c.source; }
  var cupd = CU.update, cdel = CU.delete;
  CU.update = function (v) {
    var r = cupd.apply(this, arguments);
    entry(cursorStore(this), 'cursor.update', this.primaryKey);
    return r;
  };
  CU.delete = function () {
    var k = this.primaryKey, s = cursorStore(this);
    var r = cdel.apply(this, arguments);
    entry(s, 'cursor.delete', k);
    return r;
  };
  var fopen = IDBFactory.prototype.open, fdel = IDBFactory.prototype.deleteDatabase;
  IDBFactory.prototype.open = function (name, version) {
    var r = fopen.apply(this, arguments);
    var at = Math.round(performance.now());
    r.addEventListener('success', function () {
      keep(hm.open, { w: 'open', name: name, asked: version === undefined ? null : version, version: r.result.version, at: at });
    });
    r.addEventListener('upgradeneeded', function (e) {
      keep(hm.open, { w: 'upgrade', name: name, from: e.oldVersion, to: e.newVersion });
    });
    return r;
  };
  IDBFactory.prototype.deleteDatabase = function (name) {
    keep(hm.open, { w: 'deleteDatabase', name: name });
    return fdel.apply(this, arguments);
  };

  // 2. Dexie's announcements: parts like "idb://LlamaUi/messages/" and ".../messages/:dels", each a RangeSet tree
  function ranges(rs) {
    var out = [];
    (function walk(n) {
      if (!n || typeof n !== 'object') return;
      if (n.from !== undefined) out.push(n.from === n.to ? [n.from] : [n.from, n.to]);
      walk(n.l);
      walk(n.r);
    })(rs);
    return out;
  }
  function parts(d) {
    var o = {};
    Object.keys(d || {}).forEach(function (k) { o[k] = ranges(d[k]); });
    return o;
  }
  try {
    var bc = new BroadcastChannel('x-storagemutated-1');
    bc.onmessage = function (e) { keep(hm.bc, { w: 'bc', d: parts(e.data) }); };
  } catch (e) { post({ w: 'bc', error: String(e) }); }
  addEventListener('x-storagemutated-1', function (e) { keep(hm.ev, { w: 'ev', d: parts(e.detail) }); });

  // localStorage: the page's own keys, and the migrations' marker
  var setItem = Storage.prototype.setItem;
  function startDone() {
    if (hm.start) return;
    try {
      var m = JSON.parse(localStorage.getItem(MARK) || '{}');
      var seen = (m.completed || []).concat(m.failed || []);
      if (MIGRATIONS.every(function (id) { return seen.indexOf(id) >= 0; })) {
        hm.start = Math.round(performance.now());
        keep(hm.ls, { w: 'start', at: hm.start, failed: m.failed || [] });
      }
    } catch (e) { /* no marker yet */ }
  }
  Storage.prototype.setItem = function (k, v) {
    var r = setItem.apply(this, arguments);
    if (this === window.localStorage) {
      keep(hm.ls, { w: 'ls', k: k, v: k === MARK ? v : undefined });
      if (k === MARK) startDone();
    }
    return r;
  };
  startDone();

  // 3. sums of rows, read on their own connection, which closes for the page's upgrade
  var every = Number((/[?&]sums=(\d+)/.exec((document.currentScript || {}).src || '') || [0, 1000])[1]);
  function h32(s) {
    var h = 0x811c9dc5;
    for (var i = 0; i < s.length; i++) { h ^= s.charCodeAt(i); h = Math.imul(h, 0x01000193); }
    return (h >>> 0).toString(16);
  }
  var last = null;
  function read() {
    return indexedDB.databases().then(function (dbs) {
      if (!dbs.some(function (d) { return d.name === DB; })) return {};  // no store yet: every row that comes is news
      return new Promise(function (ok) {
        var r = fopen.call(indexedDB, DB);
        r.onerror = function () { ok(null); };
        r.onsuccess = function () {
          var db = r.result, out = {};
          db.onversionchange = function () { db.close(); };
          var names = TABLES.filter(function (t) { return db.objectStoreNames.contains(t); });
          if (!names.length) { db.close(); return ok(out); }
          var tx = db.transaction(names, 'readonly');
          names.forEach(function (t) {
            var g = tx.objectStore(t).getAll();
            g.onsuccess = function () {
              out[t] = {};
              g.result.forEach(function (row) { out[t][row.id] = h32(JSON.stringify(row)); });
            };
          });
          tx.oncomplete = function () { db.close(); ok(out); };
          tx.onabort = function () { db.close(); ok(null); };
        };
      });
    });
  }
  function round() {
    read().then(function (now) {
      if (now) {
        if (last) {
          var ch = [];
          TABLES.forEach(function (t) {
            var a = last[t] || {}, b = now[t] || {};
            Object.keys(b).forEach(function (id) { if (a[id] !== b[id]) ch.push([t, id, 'write']); });
            Object.keys(a).forEach(function (id) { if (!(id in b)) ch.push([t, id, 'delete']); });
          });
          if (ch.length) keep(hm.sum, { w: 'sum', ch: ch });
        }
        last = now;
      }
      setTimeout(round, every);
    }, function () { setTimeout(round, every); });
  }
  if (every > 0) round();  // the first read at once: a store not there yet is read as empty, so its first rows are news

  // For HM3: what the page's content rule refuses, and when the list of conversations first shows (ms since the
  // page's navigation began).
  document.addEventListener('securitypolicyviolation', function (e) {
    keep(hm.csp = hm.csp || [], { w: 'csp', directive: e.violatedDirective, blocked: e.blockedURI, source: e.sourceFile, line: e.lineNumber });
  });
  new MutationObserver(function (_, o) {
    if (document.querySelector('[data-conversation-row]')) {
      o.disconnect();
      post({ w: 'list', at: Math.round(performance.now()) });
    }
  }).observe(document, { childList: true, subtree: true });
  post({ w: 'up', sums: every });
})();
