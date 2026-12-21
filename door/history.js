// The history script (docs/plans/history.md, section 5, "On the device: the script"), which the front door serves at
// /auster/v1/history.js for a page on door/history-pages. These are its pure parts, step 6b of that plan's section 9:
// making and reading a document, the joining rule, applying a pull, the start's compare, the store check with its
// marker and address, the watcher's reduction, whose device it is, and the decision to load the page again. Each is
// synchronous and reaches nothing but its arguments. Loaded in a page, the file does nothing at all: it defines them,
// and hands them to the suite's stand-ins (tests/door-js.js, T207) only when the suite has set its hook. What calls
// them (the Mac's paths, IndexedDB, timers and the lines shown) is step 6c's.
//
// The script's notes, as these parts read and write them: {store: the Mac's history/id, account: the account's id,
// counter: the last counter seen, kept: the documents kept from another account, never sent, docs: a note for each
// document carried, by `c/<id>` or `g/<id>`}. A conversation's note is {number: the Mac's, dirty: changes to send,
// ids: its messages' ids as of the last pull, lastModified: its row's as of the last pull, changed: the messages
// changed here since, row: whether its row was, deleted: deleted here and not yet sent}; a group's has no ids,
// lastModified or changed.
(function (hook) {
  'use strict';
  var DB = 'LlamaUi', VERSION = 20, TABLES = ['conversations', 'groups', 'messages'];   // each keyed by `id`
  var NOTES = 'AusterHistory', NOTES_VERSION = 1, MINE = 'auster.account', MARK = 'LlamaUi.migration-state';
  var MIGRATIONS = ['localstorage-prefix-v1', 'idxdb-database-v1', 'legacy-message-format-v2', 'theme-key-v1',
    'custom-json-key-v1', 'mcp-default-enabled-to-config-v1', 'config-type-normalization-v1', 'render-keys-unfold-v1',
    'model-org-name-key-v1', 'mcp-default-overrides-merge-v1', 'mcp-server-overrides-to-tool-policy-v1',
    'search-chats-default-disabled-v1'];   // b12359's twelve, as its marker names them (docs/history.md, HM1)
  var RE_ID = /^[A-Za-z0-9-]{1,64}$/;      // an id the Mac's store takes (section 5)

  function map() { return Object.create(null); }
  function has(o, k) { return !!o && Object.prototype.hasOwnProperty.call(o, k); }
  function obj(v) { return v !== null && typeof v === 'object' && !Array.isArray(v); }
  function set(list) { var s = map(); (list || []).forEach(function (k) { s[k] = true; }); return s; }
  function copy(o) { var r = {}; Object.keys(o).forEach(function (k) { r[k] = o[k]; }); return r; }
  function idOf(x) { return x.id; }
  function union(a, b) { var s = set(a); return (a || []).concat((b || []).filter(function (k) { return !s[k]; })); }
  function without(a, b) { var s = set(b.map(idOf)); return a.map(idOf).filter(function (k) { return !s[k]; }); }
  function kids(x) { return Array.isArray(x.children) ? x.children : []; }

  // --- the documents (section 5, "A document's shape, written out")

  // order: a conversation's messages in the tree's order: from each root, a message before its children, in the order
  // of its list; then any the tree does not reach, as they came. So the same rows make the same bytes, in whatever
  // order the page's store gives them.
  function order(messages) {
    var by = map(), seen = map(), out = [];
    messages.forEach(function (x) { by[x.id] = x; });
    function walk(x) {
      for (var stack = [x]; stack.length;) {
        var y = stack.pop();
        if (!y || seen[y.id]) continue;
        seen[y.id] = true;
        out.push(y);
        for (var k = kids(y), i = k.length - 1; i >= 0; i--) stack.push(by[k[i]]);
      }
    }
    messages.forEach(function (x) { if (x.parent == null || !by[x.parent]) walk(x); });
    messages.forEach(walk);
    return out;
  }

  // conversation: the document of the conversation whose row is CONV, from MESSAGES, its rows of the page's messages
  // table (those of another conversation are left out); group: a group's document, its row
  function conversation(conv, messages) {
    var mine = messages.filter(function (x) { return x.convId === conv.id; });
    return JSON.stringify({ conv: conv, messages: order(mine) });
  }
  function group(row) { return JSON.stringify(row); }

  // read: the rows of a document of KIND (`c` or `g`) whose id is ID, from its TEXT, or null when it is not one: the
  // Mac's identity check, keys matched exactly (door/history.go, identity). A conversation's is {conv, messages}.
  function read(kind, id, text) {
    var d;
    try { d = JSON.parse(text); } catch (e) { return null; }
    if (!obj(d)) return null;
    if (kind === 'g') return d.id === id ? d : null;
    if (!obj(d.conv) || d.conv.id !== id || !Array.isArray(d.messages)) return null;
    return d.messages.every(function (x) { return obj(x) && x.convId === id; }) ? d : null;
  }

  // --- two devices at once (section 5)

  // row: a conversation's or a group's row, of two: this device's when it changed it since its last pull, else the
  // Mac's
  function row(here, mac, note) { return note.row ? here : mac; }

  // join: a conversation this device has changed since its last pull, HERE, and the Mac's copy of it, MAC, each
  // {conv, messages}, by NOTE. A message one side alone has is kept, but for one in the notes' ids of the last pull
  // that is missing here (deleted here, and stays deleted), and one in those ids that the Mac lacks and that was not
  // changed here since (deleted on another device, and removed here). A message both have is this device's when it
  // changed it since, else the Mac's. A message's children are the two lists joined, each once, without a message that
  // is not kept. The row is row()'s, with this device's currNode, so that nobody's place moves under them; when that
  // message was not kept, the Mac's. Returns {conv, messages}.
  function join(here, mac, note) {
    var was = set(note.ids), mine = set(note.changed), h = map(), m = map(), keep = map(), ids = [];
    here.messages.forEach(function (x) { h[x.id] = x; });
    mac.messages.forEach(function (x) { m[x.id] = x; });
    here.messages.concat(mac.messages).forEach(function (y) {
      var id = y.id, a = h[id], b = m[id], x;
      if (id in keep) return;
      if (a && b) x = mine[id] ? a : b;
      else if (a) x = was[id] && !mine[id] ? null : a;
      else x = was[id] ? null : b;
      keep[id] = x;
      if (x) ids.push(id);
    });
    var messages = ids.map(function (id) {
      var x = copy(keep[id]), joined = [];
      [x, h[id], m[id]].forEach(function (y) {
        if (y) kids(y).forEach(function (k) { if (keep[k] && joined.indexOf(k) < 0) joined.push(k); });
      });
      x.children = joined;
      return x;
    });
    var conv = copy(row(here.conv, mac.conv, note));
    var place = keep[here.conv.currNode] ? here.conv : keep[mac.conv.currNode] ? mac.conv : conv;
    conv.currNode = place.currNode;
    return { conv: conv, messages: messages };
  }

  // apply: a document pulled from the Mac (section 5, "Applying a pulled document"): KIND and ID, its TEXT and the
  // Mac's NUMBER for it; HERE, the device's copy ({conv, messages} for a conversation, the row for a group), or null;
  // NOTE, the script's, or null; OWNER, for each of the document's message ids found in the page's store, the
  // conversation it is under. Not applied ({applied: false}): a document that fails the identity check; one with a
  // message that is here under another conversation, since the page's table is keyed by `id` alone and the write would
  // take it out of that one; and one deleted here and not yet sent, since a deletion wins. Else {applied: true; conv
  // and messages, or group, to write; del, the message ids to remove; send, when the result is to be sent on the Mac's
  // number; note, the note after it}. A document with changes here is joined, never overwritten; a row here that the
  // notes do not know was made here unseen, and is kept and marks the conversation as changed; otherwise the pull
  // removes only rows the document lacks, which are then all in the notes' ids.
  function apply(kind, id, text, number, here, note, owner) {
    var doc = read(kind, id, text), no = { applied: false };
    if (!doc || (!here && note && note.deleted)) return no;
    if (kind === 'g') {
      var g = here && (!note || note.dirty) ? note || { row: true } : null;
      return { applied: true, group: g ? row(here, doc, g) : doc, send: !!g,
        note: { number: number, dirty: !!g, row: !!g && !!g.row } };
    }
    if (doc.messages.some(function (x) { return has(owner, x.id) && owner[x.id] !== id; })) return no;
    var ids = doc.messages.map(idOf), mac = doc.conv.lastModified;
    var pulled = { number: number, dirty: false, ids: ids, lastModified: mac, changed: [], row: false };
    if (!here) return { applied: true, conv: doc.conv, messages: doc.messages, del: [], send: false, note: pulled };
    var n = note ? copy(note) : { ids: [], changed: here.messages.map(idOf), row: true, dirty: true };
    var was = set(n.ids), unknown = here.messages.map(idOf).filter(function (k) { return !was[k]; });
    if (unknown.length) { n.dirty = true; n.changed = union(n.changed, unknown); }
    if (n.dirty) {
      var j = join(here, doc, n);
      return { applied: true, conv: j.conv, messages: j.messages, del: without(here.messages, j.messages), send: true,
        note: { number: number, dirty: true, ids: ids, lastModified: mac, changed: n.changed, row: n.row } };
    }
    return { applied: true, conv: doc.conv, messages: doc.messages, del: without(here.messages, doc.messages),
      send: false, note: pulled };
  }

  // compare: what the watcher could not see, since no working script ran (section 5, "What it finds at its start"), at
  // the script's start and whenever the state turns `on`. NOTES as above; HERE, the page's conversations, by `c/<id>`,
  // each {lastModified: its row's, ids: its messages'}. A carried conversation with ids the notes lack is marked as
  // changed, those ids with it, and so is one whose row's lastModified is later than the notes'; one the notes hold and
  // the store lacks, with no watched delete, is to be pulled again from nothing, its note gone. Returns {notes, again}.
  function compare(notes, here) {
    var docs = {}, again = [];
    Object.keys(notes.docs).forEach(function (k) {
      var n = copy(notes.docs[k]), h = here[k];
      if (k.charAt(0) === 'c' && !h && !n.deleted) { again.push(k); return; }
      docs[k] = n;
      if (k.charAt(0) !== 'c' || !h) return;
      var known = set(n.ids), fresh = h.ids.filter(function (id) { return !known[id]; });
      if (fresh.length) { n.dirty = true; n.changed = union(n.changed, fresh); }
      if (h.lastModified > n.lastModified) { n.dirty = true; n.row = true; }
    });
    var out = copy(notes);
    out.docs = docs;
    return { notes: out, again: again };
  }

  // outbox: what the script sends next (section 5a): of the documents in the page's store, HERE (`c/<id>`, `g/<id>`),
  // those its notes mark as changed, and those it has no note of, but never those kept from another account
  function outbox(notes, here) {
    var kept = set(notes.kept);
    return here.filter(function (k) { return has(notes.docs, k) ? !!notes.docs[k].dirty : !kept[k]; });
  }

  // --- the store check (section 5, "It checks before it touches anything")

  // fit: the page's store as the script finds it, before it touches anything: DBS, what indexedDB.databases() gave,
  // and STORES, once it is open, each table's key path by its name (none before). '' when it is the store this script
  // was made for, else the code the script tells the Mac.
  function fit(dbs, stores) {
    var d = (dbs || []).filter(function (x) { return x && x.name === DB; })[0];
    if (!d) return 'db-missing';
    if (d.version !== VERSION) return 'db-version';
    if (!stores) return '';
    var names = Object.keys(stores).sort();
    if (names.join() !== TABLES.join()) return 'table';
    if (names.some(function (t) { return stores[t] !== 'id'; })) return 'key';
    return '';
  }

  // started: the page's own start, from its marker (localStorage LlamaUi.migration-state, TEXT, null when there is
  // none): true once each of its twelve migrations is under `completed` or `failed`, false before, and `start` for a
  // marker of another form or one that names a migration this script does not know
  function started(text) {
    if (text == null) return false;
    var mk;
    try { mk = JSON.parse(text); } catch (e) { return 'start'; }
    var strings = function (v) { return Array.isArray(v) && v.every(function (s) { return typeof s === 'string'; }); };
    if (!obj(mk) || !strings(mk.completed) || !strings(mk.failed)) return 'start';
    var seen = mk.completed.concat(mk.failed);
    if (seen.some(function (s) { return MIGRATIONS.indexOf(s) < 0; })) return 'start';
    return MIGRATIONS.every(function (s) { return seen.indexOf(s) >= 0; });
  }

  // opened: the conversation the page has open, from its address's HASH: its id for `#/chat/<id>`; '' for none, on
  // the page's start or its other pages (b12359's settings, models, search and MCP servers); null for a form this
  // script does not know, which it tells the Mac as `address`
  var CHAT = /^#\/chat\/(.*)$/, START = /^#?\/?(\?.*)?$/, PAGES = /^#\/(settings|models|search|mcp-servers)([/?].*)?$/;
  function opened(hash) {
    var h = String(hash || ''), c = CHAT.exec(h);
    if (c) return RE_ID.test(c[1]) ? c[1] : null;
    return START.test(h) || PAGES.test(h) ? '' : null;
  }

  // hold: a connection of the script's, to either database, closed when another open asks a higher version, so that
  // neither the page's upgrade nor a later release's open waits on a page left open
  function hold(db) {
    db.onversionchange = function () { db.close(); };
    return db;
  }

  // --- the watcher (section 5, "How it learns what changed")

  // reduce: what one transaction did to the page's three tables, from the calls the watcher saw in it. TX is {done:
  // whether it completed, calls: [{table, op, key}]}, op `put`, `add`, `delete` or a cursor's `update`; a range's
  // delete and a clear carry, as `keys`, the keys read in the same transaction before the call ran. A deleteDatabase of
  // the page's store is {done: true, calls: [{op: 'deleteDatabase', name}]}. Returns each row's last change, in the
  // order first touched, {table, id, op}: op `put`, `delete` (a person's), or `gone` (emptied, which no person asked:
  // nothing is deleted on the Mac for it); a deleteDatabase is [{op: 'gone'}]. An aborted transaction did nothing.
  function reduce(tx) {
    var out = [], at = map(), all = false;
    if (!tx || !tx.done) return out;
    function note(table, id, op) {
      if (id == null) return;
      var k = table + '\n' + id;
      if (!(k in at)) { at[k] = out.length; out.push({ table: table, id: id }); }
      out[at[k]].op = op;
    }
    tx.calls.forEach(function (c) {
      if (c.op === 'deleteDatabase') { all = all || c.name === DB; return; }
      if (TABLES.indexOf(c.table) < 0) return;
      if (c.op === 'put' || c.op === 'add' || c.op === 'update') note(c.table, c.key, 'put');
      else if (c.op === 'delete') (c.keys || [c.key]).forEach(function (k) { note(c.table, k, 'delete'); });
      else if (c.op === 'clear') (c.keys || []).forEach(function (k) { note(c.table, k, 'gone'); });
    });
    return all ? [{ op: 'gone' }] : out;
  }

  // --- whose device it is (section 5)

  // another: the notes, when the device is now of ACCOUNT (the household's among them) on the Mac's store STORE (the
  // state's id). Notes of this store and of another account: what they mark as carried, with nothing left to send, is
  // taken off the device (`drop`); what has changes not yet sent stays on it as its own, kept, and is never sent to the
  // new account. Notes of another store take nothing off. Returns {drop, notes}, the notes then: ACCOUNT's, with
  // nothing carried yet.
  function another(notes, store, account) {
    if (notes.store === store && notes.account === account) return { drop: [], notes: notes };
    var drop = [], kept = (notes.kept || []).slice();
    if (notes.store === store) Object.keys(notes.docs).forEach(function (k) {
      if (notes.docs[k].dirty) kept.push(k);
      else drop.push(k);
    });
    return { drop: drop, notes: { store: store, account: account, counter: 0, kept: kept, docs: {} } };
  }

  // stays: whether this tab's script goes on (section 5, "One tab, one account"). WAS is the account it started under
  // and NOW the device's at this round, each {account, household}: the same account goes on, and so does the
  // household's moved to a person's (section 6); any other change stops it, and it then sends and writes nothing
  function stays(was, now) {
    if (now.account === was.account) return true;
    return !!was.household && !now.household;
  }

  // mine: the pairing page's note of whose device this is (door/pair.js, MINE), in STORAGE, written as whoami's
  // ACCOUNT, its id, whenever it is missing or another; true when it was written
  function mine(storage, account) {
    if (!account || storage.getItem(MINE) === account) return false;
    storage.setItem(MINE, account);
    return true;
  }

  // again: what to do once a pull changed what the page shows (section 5, "Showing what arrived"), from S: {used: the
  // page used since it loaded or came to the front, writing: an answer being written, tapped: the line's tap, health:
  // the status of GET /health, asked before any load}. By itself only when the page was not used and no answer is
  // being written; at the tap whatever was; and in either case only once /health answers 200, since the history
  // paths answer while the engine is away and `/` does not. `load`; `line`, shown and waiting for its tap; or `wait`,
  // for the next round, the line as it is.
  function again(s) {
    if (!s.tapped && s.used) return 'line';
    if (!s.tapped && s.writing) return 'wait';
    return s.health === 200 ? 'load' : 'wait';
  }

  if (typeof hook === 'function') {
    hook({ DB: DB, VERSION: VERSION, NOTES: NOTES, NOTES_VERSION: NOTES_VERSION, MINE: MINE, MARK: MARK,
      conversation: conversation, group: group, read: read, join: join, apply: apply, compare: compare,
      outbox: outbox, fit: fit, started: started, opened: opened, hold: hold, reduce: reduce, another: another,
      stays: stays, mine: mine, again: again });
  }
})(typeof AusterHistoryTest === 'function' ? AusterHistoryTest : null);
