// The history script (docs/plans/history.md, section 5, "On the device: the script"), which the front door serves at
// /auster/v1/history.js for a page on door/history-pages. Its pure parts come first (step 6b of that plan's section 9):
// making and reading a document, the joining rule, applying a pull, the start's compare, the store check with its
// marker and address, the watcher's reduction, whose device it is, and the decision to load the page again. Each is
// synchronous and reaches nothing but its arguments, and the suite's stand-ins reach them through one hook
// (tests/door-js.js, T207); with the hook set, that is all the file does. Then the wiring (step 6c), which runs in the
// page: it asks the Mac's state first and touches no store until the state is `on`, watches the page's own IndexedDB
// calls and its chat request, keeps its notes in a database of its own, pulls and sends, and shows its lines.
//
// The script's notes, as these parts read and write them: {store: the Mac's history/id, account: the account's id,
// counter: the last counter seen, kept: the documents kept from another account, never sent, docs: a note for each
// document carried, by `c/<id>` or `g/<id>`, and household: true where a household device wrote them}. A
// conversation's note is {number: the Mac's, dirty: changes to send, ids: its messages' ids as of the last pull,
// lastModified: its row's as of the last pull, changed: the messages changed here since, links: those of them of which
// only the list of children changed, empty: its answers with nothing in them as of the last pull or send (either of the
// two may be missing: none), row: whether its row was, deleted: deleted here and not yet sent, text: its row as sent}; a
// group's has no ids, lastModified, changed, links or empty.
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
  // relinked: whether two rows of a message differ in their lists of children alone: the page writes a message's row
  // again for each message put under it
  function relinked(a, b) {
    return obj(a) && obj(b) && Object.keys(a).concat(Object.keys(b)).every(function (k) {
      return k === 'children' || a[k] === b[k] || JSON.stringify(a[k]) === JSON.stringify(b[k]);
    });
  }

  // touched: the note N with the message ID as changed here, or, by LINKS, as given only new children; a write of
  // anything else makes it changed whatever came before or after
  function touched(n, id, links) {
    var r = copy(n), before = (n.changed || []).indexOf(id) >= 0;
    if (!links) r.links = (n.links || []).filter(function (k) { return k !== id; });
    else if (!before) r.links = union(n.links, [id]);
    r.changed = union(n.changed, [id]);
    return r;
  }
  // emptier: whether A is an answer with nothing in it where B, the same message, has words
  function emptier(a, b) { return !!a && !!b && a.role === 'assistant' && !a.content && !!b.content; }
  function empties(messages) {
    return messages.filter(function (x) { return x.role === 'assistant' && !x.content; }).map(idOf);
  }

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
  // changed it since, else the Mac's; and the Mac's too when all that changed here is its children, since what it says
  // may have been finished meanwhile where it was asked. An answer with nothing in it never stands for one with words,
  // whoever changed it. A message's children are the two lists joined, each once, without a message that is not kept.
  // The row is row()'s, with this device's currNode, so that nobody's place moves under them; when that message was not
  // kept, the Mac's. Returns {conv, messages}.
  function join(here, mac, note) {
    var was = set(note.ids), mine = set(note.changed), links = set(note.links);
    var h = map(), m = map(), keep = map(), ids = [];
    here.messages.forEach(function (x) { h[x.id] = x; });
    mac.messages.forEach(function (x) { m[x.id] = x; });
    here.messages.concat(mac.messages).forEach(function (y) {
      var id = y.id, a = h[id], b = m[id], x;
      if (id in keep) return;
      if (a && b) {
        x = mine[id] && !links[id] ? a : b;
        if (emptier(x, x === a ? b : a)) x = x === a ? b : a;
      } else if (a) x = was[id] && !mine[id] ? null : a;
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
    var pulled = { number: number, dirty: false, ids: ids, lastModified: mac, changed: [], empty: empties(doc.messages),
      row: false };
    if (!here) return { applied: true, conv: doc.conv, messages: doc.messages, del: [], send: false, note: pulled };
    var n = note ? copy(note) : { ids: [], changed: here.messages.map(idOf), row: true, dirty: true };
    var was = set(n.ids), unknown = here.messages.map(idOf).filter(function (k) { return !was[k]; });
    if (unknown.length) { n.dirty = true; n.changed = union(n.changed, unknown); }
    var held = map();   // an answer with words here and none in the document, though the notes know of no change
    here.messages.forEach(function (x) { held[x.id] = x; });
    if (doc.messages.some(function (x) { return emptier(x, held[x.id]); })) n.dirty = true;
    if (n.dirty) {
      var j = join(here, doc, n);
      return { applied: true, conv: j.conv, messages: j.messages, del: without(here.messages, j.messages), send: true,
        note: { number: number, dirty: true, ids: ids, lastModified: mac, changed: n.changed, links: n.links || [],
          empty: empties(doc.messages), row: n.row } };
    }
    return { applied: true, conv: doc.conv, messages: doc.messages, del: without(here.messages, doc.messages),
      send: false, note: pulled };
  }

  // compare: what the watcher could not see, since no working script ran (section 5, "What it finds at its start"), at
  // the script's start and whenever the state turns `on`. NOTES as above; HERE, the page's conversations, by `c/<id>`,
  // each {lastModified: its row's, ids: its messages', filled: the answers empty by the notes that have words now}. A
  // carried conversation with ids the notes lack is marked as changed, those ids with it, and so is one with an answer
  // filled (the page moves no lastModified for it), and one whose row's lastModified is later than the notes'; one the
  // notes hold and the store lacks, with no watched delete, is to be pulled again from nothing, its note gone. Returns
  // {notes, again}.
  function compare(notes, here) {
    var docs = {}, again = [];
    Object.keys(notes.docs).forEach(function (k) {
      var n = copy(notes.docs[k]), h = here[k];
      if (k.charAt(0) === 'c' && !h && !n.deleted) { again.push(k); return; }
      docs[k] = n;
      if (!h) return;
      // a row changed with no later lastModified (b12359 moves a conversation into a group so), seen only now because
      // the page was loaded again before the watcher's round: its text against the note's
      if (typeof n.text === 'string' && typeof h.row === 'string' && h.row !== n.text) { n.dirty = true; n.row = true; }
      if (k.charAt(0) !== 'c') return;
      var known = set(n.ids), fresh = h.ids.filter(function (id) { return !known[id]; });
      fresh = fresh.concat(h.filled || []);
      if (fresh.length) { n.dirty = true; n.changed = union(n.changed, fresh); }
      if (h.lastModified > n.lastModified) { n.dirty = true; n.row = true; }
    });
    var out = copy(notes);
    out.docs = docs;
    return { notes: out, again: again };
  }

  // outbox: what the script sends next (section 5a): of the documents in the page's store, HERE (`c/<id>`, `g/<id>`),
  // those its notes mark as changed, and those it has no note of, but never those kept from another account. The
  // changed ones first, so that what was just written does not wait behind a move; each in HERE's order (section 10b)
  function outbox(notes, here) {
    var kept = set(notes.kept);
    return here.filter(function (k) { return has(notes.docs, k) && !!notes.docs[k].dirty; })
      .concat(here.filter(function (k) { return !has(notes.docs, k) && !kept[k]; }));
  }

  // arrange: the changes the Mac names, in the order the script takes them (section 10b): deletions, then groups, so
  // that a conversation finds its group here, each as the Mac has them, then conversations from the highest number down
  function arrange(changes) {
    var rank = function (x) { return x.deleted ? 0 : x.kind === 'g' ? 1 : 2; };
    return changes.slice().sort(function (a, b) {
      return rank(a) - rank(b) || (rank(a) === 2 ? b.number - a.number : a.number - b.number);
    });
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
  // order first touched, {table, id, op}, with `links` when every write of it changed its children alone (the call's
  // own `links`): op `put`, `delete` (a person's), or `gone` (emptied, which no person asked: nothing is deleted on the
  // Mac for it); a deleteDatabase is [{op: 'gone'}]. An aborted transaction did nothing.
  function reduce(tx) {
    var out = [], at = map(), all = false;
    if (!tx || !tx.done) return out;
    function note(table, id, op, links) {
      if (id == null) return;
      var k = table + '\n' + id, first = !(k in at), x;
      if (first) { at[k] = out.length; out.push({ table: table, id: id }); }
      x = out[at[k]];
      if (links && (first || x.links)) x.links = true;
      else delete x.links;
      x.op = op;
    }
    tx.calls.forEach(function (c) {
      if (c.op === 'deleteDatabase') { all = all || c.name === DB; return; }
      if (TABLES.indexOf(c.table) < 0) return;
      if (c.op === 'put' || c.op === 'add' || c.op === 'update') note(c.table, c.key, 'put', c.links);
      else if (c.op === 'delete') (c.keys || [c.key]).forEach(function (k) { note(c.table, k, 'delete'); });
      else if (c.op === 'clear') (c.keys || []).forEach(function (k) { note(c.table, k, 'gone'); });
    });
    return all ? [{ op: 'gone' }] : out;
  }

  // --- whose device it is (section 5)

  // another: the notes, when the device is now of ACCOUNT (the household's among them) on the Mac's store STORE (the
  // state's id), and HERE, the `c/` and `g/` keys the device holds. Notes of this store and of another account: what
  // they mark as carried, with nothing left to send, is taken off the device (`drop`); every other document on it stays
  // as its own, kept, and is never sent to the new account: those with changes not yet sent, and those the notes do not
  // know (made in the moments before the pairing). Notes a household device wrote are the one exception: they hold
  // back only what they name, and the rest is the household's, which goes to the person (section 5b, HD18). Notes of
  // another store take nothing off. Returns {drop, notes}, the notes then: ACCOUNT's, with nothing carried yet; or null
  // when the state names no store, which is not another store: then nothing is decided, and the notes stay as they are.
  function another(notes, store, account, here) {
    if (!store) return null;
    if (notes.store === store && notes.account === account) return { drop: [], notes: notes };
    var drop = [], kept = (notes.kept || []).slice();
    if (notes.store === store) {
      Object.keys(notes.docs).forEach(function (k) {
        if (notes.docs[k].dirty) kept.push(k);
        else drop.push(k);
      });
      if (!notes.household) (here || []).forEach(function (k) { if (!has(notes.docs, k)) kept.push(k); });
    }
    kept = kept.filter(function (k, i) { return kept.indexOf(k) === i; });
    return { drop: drop, notes: { store: store, account: account, counter: 0, kept: kept, docs: {} } };
  }

  // household: the notes on a household device (section 5, "On a household device"), from its notes N, the Mac's store
  // STORE, the household's ACCOUNT and HERE, the device's `c/` and `g/` keys. What was carried is taken off (`drop`),
  // as another() has it; the notes then name only what stays, every other conversation of before, which is never sent,
  // and are marked as a household device's; null when nothing stays, and the notes are deleted. Returns {drop, notes},
  // or null when the state names no store: whose notes these are cannot be told, and they are kept as they are.
  function household(n, store, account, here) {
    if (!store) return null;
    var a = another(n, store, account, here), on = set(here || []);
    var kept = a.notes.kept.filter(function (k) { return on[k] && a.drop.indexOf(k) < 0; });
    if (!kept.length) return { drop: a.drop, notes: null };
    return { drop: a.drop, notes: { store: store, account: account, household: true, counter: 0, kept: kept,
      docs: {} } };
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

  // bare: whether the page may load again under someone who has used it, since it shows no conversation and holds
  // nothing they could lose (section 10b), from S: {first: what came came on this load's first pull, from a counter of
  // 0, hash: the address, typed, box: the message's own box was touched, where a photo, a recording or a model is
  // chosen by taps alone, writing: an answer being written, held and pend: how many documents wait for an open
  // conversation, and how many changes of the page's to be noted, ids: the conversations in the page's store, null
  // when it was not read, brought: those the script itself put there since the page loaded}
  function bare(s) {
    if (!s.first || !START.test(String(s.hash || ''))) return false;
    if (s.typed || s.box || s.writing || s.held || s.pend) return false;
    return !!s.ids && s.ids.every(function (id) { return !!s.brought[id]; });
  }

  // again: what to do once a pull changed what the page shows (section 5, "Showing what arrived"), from S: {used: the
  // page used since it loaded or came to the front, bare: as above, writing: an answer being written, tapped: the
  // line's tap, health: the status of GET /health, asked before any load}. By itself only when the page was not used,
  // or is bare, and no answer is being written; at the tap whatever was; and in either case only once /health answers
  // 200, since the history paths answer while the engine is away and `/` does not. `load`; `line`, shown and waiting
  // for its tap; or `wait`, for the next round, the line as it is.
  function again(s) {
    if (!s.tapped && s.used && !s.bare) return 'line';
    if (!s.tapped && s.writing) return 'wait';
    return s.health === 200 ? 'load' : 'wait';
  }

  // pause: how long until the next round, in ms, from S: {quick: this one stopped on its way, state and code: the
  // Mac's, away: what the first pull brought waits for the engine alone, or the Mac did not give it a conversation,
  // eager: the ms since the number first showed, that wait began or the page came to the front, loaded: since the page
  // loaded}. Every two seconds for the first five minutes while someone is looking at a number or at an empty list
  // (section 10b), else as section 5 has it
  function pause(s) {
    if (s.quick) return 1000;
    if ((s.state === 'waiting' || s.away) && s.eager < 300000) return 2000;
    return s.state === 'off' && s.code === 'household' && s.loaded < 120000 ? 5000 : 30000;
  }

  // --- the wiring (step 6c): what calls the parts above, in the page

  var API = '/auster/v1/history/', DAY = 'AusterHistory.shared', KEEPALIVE = 60 * 1024;
  var WORDS = {   // given whole for the word pass (section 12)
    shared: 'Shared device: Auster won\'t remember anything said here. Why?',
    arrived: 'Changes from your other devices. Tap to show them. Text you have typed and not sent will be lost.',
    here: 'Conversations from the Mac are here. Tap to show them. Text you have typed and not sent will be lost.',
    fetching: 'Fetching your conversations from the Mac.',
    unfit: 'Conversations aren\'t being carried to your other devices. Tell whoever runs the Mac.',
    large: 'One conversation is too large to carry to your other devices. It stays on this device.',
    why: ['This device is shared, so Auster keeps nothing said on it: no conversation is kept on the Mac or carried ' +
      'to another device, and nothing here is remembered.',
      'With an account of your own, your conversations are kept on the Mac and carried to each of your devices, and ' +
      'later Auster will remember what you tell it. Whoever runs the Mac can read what is kept there.',
      'If this is your own device: ask whoever runs the Mac to type [auster pair] and your name, then scan the code ' +
      'it shows. In the Auster app, touch and hold its icon on the Home Screen and choose Scan a code; in a browser, ' +
      'point the Camera at the code. The conversations on this device then go to your account.',
      'If several people use this device, leave it shared: every conversation on it would go to that one person.'],
    close: 'Close'
  };
  // waiting: the number's line (section 6); told: the line shown once a device is on
  function waiting(name, pin) {
    return (name ? name + ', the' : 'The') + ' conversations on this device, and new ones, will be kept on the Mac. ' +
      'Whoever runs the Mac can read them. To carry them between your devices, the Mac needs this number: ' +
      pin.split('').join(' ') + '. If the Mac is not asking for it, type [auster device confirm] there.';
  }
  function told(name) {
    return name ? name + '\'s conversations are now kept on the Mac and carried to ' + name + '\'s other devices. ' +
      'Whoever runs the Mac can read them.' : 'Your conversations are now kept on the Mac and carried to your other ' +
      'devices. Whoever runs the Mac can read them.';
  }

  function wire(W) {
    var doc = W.document, P = /[?&]p=([0-9a-f]{64})(?:&|$)/.exec(String(doc.currentScript.src));
    if (!P) return;
    P = P[1];
    var F = W.fetch, loadedAt = Date.now();
    var st = null, first = null, stopped = false, busy = false, rerun = 0, tapNext = false, timer = null, quick = false;
    var owed = false;   // the start's compare, until a round that pulls reaches it (not one that stopped before the store)
    var used = false, typed = false, writing = 0, shown = false, cleaned = false, unfitCode = '', auto = false;
    var pend = [], ours = new WeakSet(), txs = new WeakMap(), reported = map(), large = map(), hashes = map();
    var pdb = null, ndb = null, notes = null, held = map(), owned = null, box = null, lines = map(), why = null;
    // Section 10b. pulled: this load's first pull is over; opening: it is under way, and from a counter of 0; early: it
    // brought a conversation; cut: the Mac did not give it one, which is asked for again soon; brought: the
    // conversations the script put in the page's store since the load; boxed: the message's box was touched; away: what
    // came waits for the engine alone; eager: when someone began to look; going: the page is being loaded again
    var pulled = false, opening = false, early = false, cut = false, brought = map(), boxed = false, away = false;
    var eager = loadedAt, going = false;

    // --- requests to the Mac, by the page's own credential and never through the wrapped fetch
    function ask(path, o) {
      o = o || {};
      return F.call(W, path, { method: o.method || 'GET', headers: o.headers, body: o.body, keepalive: !!o.keepalive,
        cache: 'no-store', credentials: 'same-origin' }).then(function (r) {
        return r.text().then(function (t) { return { status: r.status, text: t, headers: r.headers }; });
      }).catch(function () { return { status: 0, text: '', headers: null }; });
    }
    function parsed(r) { try { return JSON.parse(r.text); } catch (e) { return null; } }
    function report(code) {   // `unfit`, once a code for each load of the page
      if (reported[code]) return;
      reported[code] = true;
      ask(API + 'unfit', { method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ code: code }) });
    }
    function unfit(code) { unfitCode = code; report(code); line('unfit', WORDS.unfit); }

    // --- IndexedDB, as promises
    function req(r) {
      return new Promise(function (ok, no) {
        r.onsuccess = function () { ok(r.result); };
        r.onerror = function (e) { e.preventDefault(); no(r.error); };
      });
    }
    function done(t) {
      return new Promise(function (ok, no) {
        t.oncomplete = function () { ok(); };
        t.onabort = function () { no(t.error); };
      });
    }
    function quiet(r) {   // a request of the script's in the page's transaction: its failure never reaches the page's
      r.addEventListener('error', function (e) { e.preventDefault(); e.stopPropagation(); });
      return r;
    }
    function keep(d, forget) {   // hold(), and the script forgets a connection once it is closed
      hold(d);
      d.addEventListener('versionchange', forget);
      d.addEventListener('close', forget);
      return d;
    }

    // --- its notes: AusterHistory, at its fixed version, `notes` (the notes, and `told`) and `held` (section 5)
    function notesDb() {
      if (ndb) return Promise.resolve(ndb);
      return new Promise(function (ok, no) {
        var r = W.indexedDB.open(NOTES, NOTES_VERSION);
        r.onupgradeneeded = function () {
          ['notes', 'held'].forEach(function (s) {
            if (!r.result.objectStoreNames.contains(s)) r.result.createObjectStore(s);
          });
        };
        r.onsuccess = function () {
          var d = r.result;
          ok(ndb = keep(d, function () { if (ndb === d) ndb = null; }));
        };
        r.onerror = function (e) { e.preventDefault(); no(r.error); };
      });   // blocked, it waits: nothing is done until it opens, and that is not `unfit` (section 5)
    }
    function nget(s, k) { return notesDb().then(function (d) { return req(d.transaction(s).objectStore(s).get(k)); }); }
    function nput(s, k, v) {
      return notesDb().then(function (d) {
        var t = d.transaction(s, 'readwrite');
        if (v === undefined) t.objectStore(s).delete(k); else t.objectStore(s).put(v, k);
        return done(t);
      });
    }
    function nclear() {   // in one transaction, never by deleteDatabase, which another tab would hold up
      return notesDb().then(function (d) {
        var t = d.transaction(['notes', 'held'], 'readwrite');
        t.objectStore('notes').clear();
        t.objectStore('held').clear();
        return done(t);
      });
    }
    function nkeep(v) {   // the notes V, and nothing held, in one transaction
      return notesDb().then(function (d) {
        var t = d.transaction(['notes', 'held'], 'readwrite');
        t.objectStore('notes').put(v, 'notes');
        t.objectStore('held').clear();
        return done(t);
      });
    }
    function nheld() {
      return notesDb().then(function (d) {
        return new Promise(function (ok, no) {
          var out = map(), r = d.transaction('held').objectStore('held').openCursor();
          r.onsuccess = function () { var c = r.result; if (!c) return ok(out); out[c.key] = c.value; c.continue(); };
          r.onerror = function (e) { e.preventDefault(); no(r.error); };
        });
      });
    }
    function hold1(k, v) { held[k] = v; return nput('held', k, v); }
    function unhold(k) { delete held[k]; return nput('held', k); }

    // --- the page's store: checked before it is opened, opened with no version, never made (section 5)
    function pageDb() {
      if (pdb) return Promise.resolve(pdb);
      return new Promise(function (ok) {
        var r = W.indexedDB.open(DB), made = false;
        r.onupgradeneeded = function () { made = true; r.transaction.abort(); };
        r.onsuccess = function () { ok(r.result); };
        r.onerror = function (e) { e.preventDefault(); ok(made ? 'db-missing' : null); };
      }).then(function (d) {
        if (!d || typeof d === 'string') return d;
        var names = Array.prototype.slice.call(d.objectStoreNames), ks = {};
        var t = names.length ? d.transaction(names) : null;
        names.forEach(function (n) { ks[n] = t.objectStore(n).keyPath; });
        var f = fit([{ name: d.name, version: d.version }], ks);
        if (f) { d.close(); return f; }
        return (pdb = keep(d, function () { if (pdb === d) pdb = null; }));
      });
    }
    function tx(stores, write) {   // a transaction of the script's own, which the watcher passes over
      var t = pdb.transaction(stores, write ? 'readwrite' : 'readonly');
      ours.add(t);
      return t;
    }
    function pairs() {   // [message id, its conversation's id], keys alone, so that no attachment is read
      return new Promise(function (ok, no) {
        var s = tx('messages').objectStore('messages'), out = [], ix = s.indexNames.contains('convId');
        var r = ix ? s.index('convId').openKeyCursor() : s.openCursor();
        r.onsuccess = function () {
          var c = r.result;
          if (!c) return ok(out);
          out.push(ix ? [c.primaryKey, c.key] : [c.primaryKey, c.value && c.value.convId]);
          c.continue();
        };
        r.onerror = function (e) { e.preventDefault(); no(r.error); };
      });
    }
    function owners() {   // each message's conversation, for apply's OWNER; made again after the script writes
      if (owned) return Promise.resolve(owned);
      return pairs().then(function (ps) {
        owned = map();
        ps.forEach(function (p) { owned[p[0]] = p[1]; });
        return owned;
      });
    }
    function getConv(id) {   // {conv, messages}, or null with no row
      var t = tx(['conversations', 'messages']), m = t.objectStore('messages');
      var b = m.indexNames.contains('convId') ? req(m.index('convId').getAll(id)) : req(m.getAll()).then(function (a) {
        return a.filter(function (x) { return x.convId === id; });
      });
      return Promise.all([req(t.objectStore('conversations').get(id)), b]).then(function (x) {
        return x[0] ? { conv: x[0], messages: x[1] } : null;
      });
    }
    function getGroup(id) {
      return req(tx('groups').objectStore('groups').get(id)).then(function (g) { return g || null; });
    }
    function convs() {   // the conversations' ids, the least recently changed first, any its index lacks after them
      var s = tx(['conversations']).objectStore('conversations'), by = s.indexNames.contains('lastModified');
      return Promise.all([by ? req(s.index('lastModified').getAllKeys()) : [], req(s.getAllKeys())]).then(function (x) {
        return union(x[0], x[1]);
      });
    }
    function local() {   // `c/<id>` and `g/<id>` of what the page holds, in the order they are sent
      return Promise.all([convs(), req(tx(['groups']).objectStore('groups').getAllKeys())]).then(function (x) {
        return x[0].map(function (k) { return 'c/' + k; }).concat(x[1].map(function (k) { return 'g/' + k; }));
      });
    }
    function shape() {   // compare's HERE
      var t = tx(TABLES), empty = [];
      Object.keys(notes.docs).forEach(function (k) { empty = empty.concat(notes.docs[k].empty || []); });
      return Promise.all([req(t.objectStore('conversations').getAll()), pairs(), req(t.objectStore('groups').getAll()),
        Promise.all(empty.map(function (id) { return req(t.objectStore('messages').get(id)); }))]).then(function (x) {
        var here = {};
        x[0].forEach(function (c) {
          here['c/' + c.id] = { lastModified: c.lastModified, ids: [], row: JSON.stringify(c) };
        });
        x[1].forEach(function (p) { if (here['c/' + p[1]]) here['c/' + p[1]].ids.push(p[0]); });
        x[2].forEach(function (g) { here['g/' + g.id] = { row: JSON.stringify(g) }; });
        x[3].forEach(function (y) {
          var h = y && y.content && here['c/' + y.convId];
          if (h) h.filled = (h.filled || []).concat(y.id);
        });
        return here;
      });
    }
    function write(kind, r) {   // a pull's or a join's rows, in a transaction of the script's own: no change here
      var t = tx(TABLES, true);
      owned = null;
      if (kind === 'g') t.objectStore('groups').put(r.group);
      else {
        t.objectStore('conversations').put(r.conv);
        r.messages.forEach(function (x) { t.objectStore('messages').put(x); });
        r.del.forEach(function (k) { t.objectStore('messages').delete(k); });
      }
      return done(t);
    }
    function remove(keys) {   // conversations and groups taken off the device, a conversation's messages with it
      if (!keys.length) return Promise.resolve();
      return pairs().then(function (ps) {
        var t = tx(TABLES, true), convs = map();
        owned = null;
        keys.forEach(function (k) {
          if (k.charAt(0) === 'c') { convs[k.slice(2)] = true; t.objectStore('conversations').delete(k.slice(2)); }
          else t.objectStore('groups').delete(k.slice(2));
        });
        ps.forEach(function (p) { if (convs[p[1]]) t.objectStore('messages').delete(p[0]); });
        return done(t);
      });
    }
    function sha(id) {   // a deletion's `name`
      if (hashes[id]) return Promise.resolve(hashes[id]);
      return W.crypto.subtle.digest('SHA-256', new TextEncoder().encode(id)).then(function (b) {
        var hex = function (x) { return (x < 16 ? '0' : '') + x.toString(16); };
        return (hashes[id] = Array.prototype.map.call(new Uint8Array(b), hex).join(''));
      });
    }

    // --- the watcher (section 5, "How it learns what changed"): it only observes
    function watching() { return !!st && st.state === 'on' && !stopped; }
    function track(s) {
      var t = s.transaction;
      if (!t || ours.has(t) || t.db.name !== DB || TABLES.indexOf(s.name) < 0) return null;
      var w = txs.get(t);
      if (!w) {
        w = { done: false, calls: [] };
        txs.set(t, w);
        t.addEventListener('complete', function () {
          try {
            w.done = true;
            var conv = map();
            w.calls.forEach(function (c) { if (c.table === 'messages' && c.conv) conv[c.key] = c.conv; });
            reduce(w).forEach(function (c) { c.conv = conv[c.id]; pend.push(c); });
            soon(3000);
          } catch (e) {}
        });
      }
      return w;
    }
    function inline(s, v, k) { return s.keyPath && v && typeof v === 'object' ? v[s.keyPath] : k; }
    function isRange(q) { return !!W.IDBKeyRange && q instanceof W.IDBKeyRange; }
    function storeOf(c) { var s = c.source; return s && s.objectStore ? s.objectStore : s; }
    function wrap(proto, name, before) {
      var orig = proto && proto[name];
      if (typeof orig !== 'function') return;
      proto[name] = function () {
        try { if (watching()) before(this, arguments); } catch (e) {}
        return orig.apply(this, arguments);
      };
    }
    function written(op) {
      return function (s, a) {
        var w = track(s), c, now, g;
        if (!w) return;
        c = { table: s.name, op: op, key: inline(s, a[0], a[1]), conv: a[0] && a[0].convId };
        w.calls.push(c);
        if (op !== 'put' || s.name !== 'messages') return;
        now = copy(a[0]);
        g = quiet(s.get(c.key));   // its row as it was, read before the write runs
        g.addEventListener('success', function () { c.links = relinked(g.result, now); });
      };
    }
    var OS = W.IDBObjectStore && W.IDBObjectStore.prototype, CU = W.IDBCursor && W.IDBCursor.prototype;
    wrap(OS, 'put', written('put'));
    wrap(OS, 'add', written('add'));
    wrap(OS, 'delete', function (s, a) {
      var w = track(s), c, r, g;
      if (!w) return;
      c = { table: s.name, op: 'delete' };
      if (isRange(a[0])) {   // its keys, read before the delete runs
        r = quiet(s.getAllKeys(a[0]));
        r.addEventListener('success', function () { c.keys = r.result; });
        c.keys = [];
      } else {
        c.key = a[0];
        if (s.name === 'messages') {   // its conversation, read before the delete runs
          g = quiet(s.get(a[0]));
          g.addEventListener('success', function () { c.conv = g.result && g.result.convId; });
        }
      }
      w.calls.push(c);
    });
    wrap(OS, 'clear', function (s) {
      var w = track(s), c, r;
      if (!w) return;
      c = { table: s.name, op: 'clear', keys: [] };
      r = quiet(s.getAllKeys());
      r.addEventListener('success', function () { c.keys = r.result; });
      w.calls.push(c);
    });
    wrap(CU, 'update', function (cur, a) {
      var s = storeOf(cur), w = s && track(s);
      if (w) w.calls.push({ table: s.name, op: 'update', key: cur.primaryKey, conv: a[0] && a[0].convId });
    });
    wrap(CU, 'delete', function (cur) {
      var s = storeOf(cur), w = s && track(s);
      if (w) w.calls.push({ table: s.name, op: 'delete', key: cur.primaryKey, conv: cur.value && cur.value.convId });
    });
    wrap(W.IDBFactory && W.IDBFactory.prototype, 'deleteDatabase', function (f, a) {
      if (a[0] === DB) pend.push({ op: 'gone' });   // never a person's delete (section 5)
    });
    // An answer is being written from the page's request until its stream ends; read through a clone alone
    W.fetch = function (input) {
      var p = F.apply(this, arguments);
      try {
        var init = arguments[1], at = input && input.url !== undefined ? input.url : String(input);
        var u = new W.URL(at, W.location.href);
        var m = String((init && init.method) || (input && input.method) || 'GET').toUpperCase();
        if (u.origin === W.location.origin && ((u.pathname === '/v1/chat/completions' && m === 'POST') ||
          (u.pathname === '/v1/stream' && m === 'GET'))) {
          if (u.pathname === '/v1/chat/completions') typed = false;   // what was typed is sent
          writing++;
          var ended = false, end = function () { if (!ended) { ended = true; writing--; } };
          p.then(function (r) {
            try {
              var b = r.clone().body, rd;
              if (!b) return end();
              rd = b.getReader();
              (function pump() { rd.read().then(function (x) { if (x.done) end(); else pump(); }, end); })();
            } catch (e) { end(); }
          }, end);
        }
      } catch (e) {}
      return p;
    };

    // --- what was changed here, into the notes
    function mark(c) {
      var k, n, id;
      if (c.op === 'gone' || isKept(c.table === 'groups' ? 'g/' + c.id : 'c/' + c.id)) return;
      if (c.table === 'messages') {
        id = c.conv;
        if (!id) Object.keys(notes.docs).some(function (d) {   // a delete whose row was not read: by the notes' ids
          return (notes.docs[d].ids || []).indexOf(c.id) >= 0 && (id = d.slice(2));
        });
        if (!id) return;
        k = 'c/' + id;
      } else k = (c.table === 'groups' ? 'g/' : 'c/') + c.id;
      n = notes.docs[k];
      if (!n) return;   // never carried: it is sent as it is (outbox)
      n.dirty = true;
      if (c.table === 'messages') {
        if (c.op === 'put') notes.docs[k] = touched(n, c.id, c.links);
      } else if (c.op === 'delete') n.deleted = true;
      else n.row = true;
    }
    function isKept(k) { return !!notes && (notes.kept || []).indexOf(k) >= 0; }
    function blank() { return { store: null, account: null, counter: 0, kept: [], docs: {} }; }
    function clean(kind, here, number) {   // the note once the Mac holds what is here
      return kind === 'g' ? { number: number, dirty: false, row: false, text: JSON.stringify(here) } : { number: number,
        dirty: false, ids: here.messages.map(idOf), lastModified: here.conv.lastModified, changed: [],
        empty: empties(here.messages), row: false, text: JSON.stringify(here.conv) };
    }
    function text(kind, x) { return kind === 'g' ? group(x) : conversation(x.conv, x.messages); }
    function blocked(id) {   // its conversation is the open one, or the address is of a form not known: held
      var o = opened(W.location.hash);
      if (o === null) report('address');
      return o === null || o === id;
    }

    // --- a pulled document: held while its conversation is open (HM3), else applied
    function take(k, t, number) {
      if (k.charAt(0) === 'c' && blocked(k.slice(2))) { shown = true; return hold1(k, { text: t, number: number }); }
      return place(k, t, number);
    }
    function place(k, t, number) {
      var kind = k.charAt(0), id = k.slice(2);
      var both = [kind === 'c' ? getConv(id) : getGroup(id), kind === 'c' ? owners() : null];
      return Promise.all(both).then(function (x) {
        var here = x[0], r = apply(kind, id, t, number, here, notes.docs[k] || null, x[1]);
        if (!r.applied) return;
        notes.docs[k] = r.note;
        if (here && kind === 'c' && !r.del.length && text('c', here) === text('c', r)) return;
        if (here && kind === 'g' && group(here) === group(r.group)) return;
        shown = true;
        return write(kind, r).then(function () {
          if (here || kind !== 'c') return;
          brought[id] = true;
          if (opening) early = true;
        });
      });
    }
    function gone(k) {   // deleted on the Mac
      if (k.charAt(0) === 'c' && blocked(k.slice(2))) { shown = true; return hold1(k, { deleted: true }); }
      delete notes.docs[k];
      shown = true;
      return remove([k]);
    }
    async function flush(all) {   // what is held, for every conversation no longer open; ALL, just before a load
      var open = opened(W.location.hash);
      for (var k of Object.keys(held)) {
        if (!all && k.charAt(0) === 'c' && (open === null || open === k.slice(2))) continue;
        var h = held[k], n = notes.docs[k];
        if (h.deleted) { delete notes.docs[k]; shown = true; await remove([k]); }
        else if (!n || h.number >= n.number) await place(k, h.text, h.number);
        await unhold(k);
      }
    }

    // --- one round: the state, then what it allows (section 5, "When it works")
    function later() {
      clearTimeout(timer);
      timer = null;
      if (stopped || doc.hidden) return;
      var now = Date.now(), ms = pause({ quick: quick, state: st && st.state, code: st && st.code, away: away || cut,
        eager: now - eager, loaded: now - loadedAt });
      timer = setTimeout(function () { round(false); }, ms);
    }
    function soon(ms) {
      if (busy) { rerun = Math.max(rerun, 1); return; }
      clearTimeout(timer);
      timer = setTimeout(function () { round(false); }, ms);
    }
    async function round(leaving) {
      if (busy) { rerun = leaving ? 2 : Math.max(rerun, 1); return; }
      busy = true;
      clearTimeout(timer);
      timer = null;
      quick = false;
      owned = null;
      try { await step(leaving); } catch (e) {}
      if (tapNext) { tapNext = false; try { await show(true); } catch (e) {} }
      opening = false;
      if (cut && (!watching() || Date.now() - eager >= 300000)) { cut = false; pulled = true; }   // given up on
      if (!cut && !going) line('fetching', null);
      busy = false;
      if (rerun && !stopped) { var l = rerun === 2; rerun = 0; return round(l); }
      later();
    }
    async function step(leaving) {
      var r = await ask(API + 'state'), s = r.status === 200 && parsed(r);
      if (!s || typeof s.state !== 'string') return;
      var w = await ask('/auster/v1/whoami'), who = w.status === 200 && parsed(w);
      var me = who && who.account && typeof who.account.id === 'string' ? who.account.id : '';
      var name = who && who.account && typeof who.account.label === 'string' ? who.account.label : '';
      if (me) { try { mine(W.localStorage, me); } catch (e) {} }
      var household = s.state === 'off' && s.code === 'household';
      var now = { account: s.state === 'on' ? s.account : me, household: household };
      if (now.account) {   // one tab, one account (section 5)
        if (!first) first = now;
        else if (!stays(first, now)) return stop();
        else if (first.household && !household) first = now;
      }
      var was = st;
      st = s;
      if (s.state === 'waiting' && (!was || was.state !== 'waiting')) eager = Date.now();
      if (household) return shared(s, me);
      line('shared', null);
      panel(false);
      line('number', s.state === 'waiting' && /^[0-9]{4}$/.test(s.pin || '') ? waiting(name, s.pin) : null);
      if (s.state !== 'on') { line('told', null); line('unfit', null); return; }
      if (!was || was.state !== 'on') owed = true;
      await work(s, leaving, name);
    }
    function stop() {   // another account in this tab: it sends and writes nothing more, and the page is loaded again
      stopped = true;
      ['shared', 'number', 'told', 'unfit', 'large'].forEach(function (k) { line(k, null); });
      panel(false);
      shown = true;
      return show(false);
    }
    async function work(s, leaving, name) {
      var fresh = owed;
      if (unfitCode) return line('unfit', WORDS.unfit);
      var t = await nget('notes', 'told');
      line('told', t === s.account ? null : told(name), function () {
        line('told', null);
        nput('notes', 'told', s.account);
      });
      var dbs = await W.indexedDB.databases(), f = fit(dbs);   // before any open
      if (f === 'db-missing') { if (Date.now() - loadedAt >= 30000) unfit(f); else quick = true; return; }
      if (f) return unfit(f);
      var mk = started(W.localStorage.getItem(MARK));   // nothing is written before the page's own start has finished
      if (mk !== true) {
        if (mk === 'start' || Date.now() - loadedAt >= 30000) unfit('start'); else quick = true;
        return;
      }
      var d = await pageDb();
      if (typeof d === 'string') return d === 'db-missing' ? (quick = true) : unfit(d);
      if (!d) return;
      notes = (await nget('notes', 'notes')) || null;
      held = await nheld();
      var a = another(notes || blank(), s.id || '', s.account, await local());
      if (!a) return;   // no store named: nothing touched, and the next round asks again
      if (a.notes !== notes) {   // notes of another account or store, or none
        if (a.drop.length) { shown = true; await remove(a.drop); }
        notes = a.notes;
        await nput('notes', 'notes', notes);
        for (var k of Object.keys(held)) await unhold(k);
        fresh = true;
      }
      if (typeof s.counter === 'number' && s.counter < notes.counter) {   // the Mac's history/ went back: from nothing
        var docs = {};
        Object.keys(notes.docs).forEach(function (k) { if (notes.docs[k].deleted) docs[k] = notes.docs[k]; });
        notes.docs = docs;
        notes.counter = 0;
        Object.keys(held).forEach(function (k) { held[k].number = 0; });
        fresh = true;
      }
      var seen = pend;
      pend = [];
      seen.forEach(mark);
      if (seen.length) await nput('notes', 'notes', notes);   // kept, whatever happens to this round
      var refetch = [], kept = null;
      if (fresh && !leaving) {   // what is to be pulled again keeps its note until it has arrived
        var c = compare(notes, await shape());
        kept = map();
        c.again.forEach(function (k) { kept[k] = notes.docs[k]; });
        notes = c.notes;
        refetch = c.again;
        owed = true;
      }
      if (!leaving) await pull(refetch);
      if (kept) {   // the round stopped before some arrived: their notes back, and the compare owed to the next round
        refetch.forEach(function (k) { notes.docs[k] = kept[k]; });
        owed = refetch.length > 0;
      }
      await flush(false);
      await nput('notes', 'notes', notes);
      if (!stopped) await sendAll(leaving);
      await nput('notes', 'notes', notes);
      if (shown && (early || !cut)) await show(false);   // a group alone, its conversations still to come, waits
    }
    async function pull(refetch) {   // first what changed on the Mac; REFETCH keeps what did not arrive
      while (refetch.length) { if (!(await fetched(refetch[0], 0))) return; refetch.shift(); }
      var r = await ask(API + 'changes?since=' + notes.counter), c = r.status === 200 && parsed(r), names = null;
      if (!c || !Array.isArray(c.changes)) return;
      opening = !pulled && notes.counter === 0;
      for (var x of arrange(c.changes)) {
        if (x.kind !== 'c' && x.kind !== 'g') continue;
        if (x.deleted) {
          if (!names) names = await named();
          var id = names[x.kind + '/' + x.name];
          if (id && !isKept(x.kind + '/' + id)) await gone(x.kind + '/' + id);
          continue;
        }
        var key = x.kind + '/' + x.id, n = notes.docs[key];
        if (isKept(key) || (n && n.number >= x.number)) continue;
        if (opening && x.kind === 'c') {
          line('fetching', WORDS.fetching);
          // ten written and more to come: these are shown first, and the counter stays, so that the next round goes on
          if (Object.keys(brought).length >= 10 && empty(await convs(), true)) { pulled = quick = true; return; }
        }
        if (!(await fetched(key, x.number))) {
          if (opening) { if (!cut) eager = Date.now(); cut = true; pulled = early; }   // the line stays
          return;
        }
      }
      pulled = true;
      cut = false;
      if (typeof c.counter === 'number') notes.counter = Math.max(notes.counter, c.counter);
    }
    async function fetched(k, number) {   // false when the round is to stop here
      var r = await ask(API + k);
      if (r.status === 410) { await gone(k); return true; }
      if (r.status === 404) return true;
      if (r.status !== 200) return false;
      await take(k, r.text, Number(r.headers.get('Auster-History-Number')) || number);
      return true;
    }
    async function named() {   // sha256 of each id here, by kind
      var out = map(), ids = (await local()).concat(Object.keys(notes.docs), Object.keys(held));
      for (var k of ids) out[k.charAt(0) + '/' + (await sha(k.slice(2)))] = k.slice(2);
      return out;
    }
    async function sendAll(leaving) {   // then what changed here
      for (var k of Object.keys(notes.docs)) {
        if (!notes.docs[k].deleted) continue;
        var r = await ask(API + k, { method: 'DELETE' });
        if (r.status === 200 || r.status === 404 || r.status === 410) delete notes.docs[k];
        else return;
      }
      for (var o of outbox(notes, await local())) {
        if (large[o] || (held[o] && held[o].deleted)) continue;
        if (opening && !cut) line('fetching', null);   // nothing is fetched any more
        if ((await send(o, leaving)) === false) return;
      }
    }
    function put(k, t, base, leaving) {
      var small = leaving && t.length < KEEPALIVE && new TextEncoder().encode(t).length < KEEPALIVE;
      return ask(API + k, { method: 'PUT', body: t, keepalive: small, headers: { 'Content-Type': 'application/json',
        'Auster-History-Base': String(base), 'Auster-History-Page': P, 'Auster-History-Db': String(VERSION) } });
    }
    async function send(k, leaving) {   // false when the round is to stop here
      var kind = k.charAt(0), id = k.slice(2), n = notes.docs[k] || null, h = held[k], mine1, base, owner;
      var here = kind === 'c' ? await getConv(id) : await getGroup(id);
      if (!here) return true;
      if (kind === 'c') owner = await owners();
      mine1 = here;
      base = n ? n.number : 0;
      if (h && !h.deleted) {   // what waits for the open conversation goes with it
        var j = apply(kind, id, h.text, h.number, here, n, owner);
        if (j.applied) { mine1 = kind === 'g' ? j.group : j; base = h.number; }
      }
      var t = text(kind, mine1), r = await put(k, t, base, leaving), e = (parsed(r) || {}).error || {};
      if (r.status === 404 && base > 0) {   // the Mac has none of it: sent as new
        base = 0;
        r = await put(k, t, 0, leaving);
        e = (parsed(r) || {}).error || {};
      }
      if (r.status === 409 && e.type === 'stale') {   // two devices at once: the Mac's, joined, on its number
        var g = await ask(API + k);
        if (g.status === 410) { await gone(k); return true; }
        if (g.status !== 200) return false;
        var m = Number(g.headers.get('Auster-History-Number'));
        var jj = apply(kind, id, g.text, m, mine1, n, owner);
        if (!jj.applied) return true;
        if (kind === 'c') jj.del = without(here.messages, jj.messages);   // what this device's store holds now
        t = text(kind, kind === 'g' ? jj.group : jj);
        r = await put(k, t, m, leaving);
        if (r.status !== 200) return r.status === 409;
        var num = (parsed(r) || {}).number;
        if (kind === 'c' && blocked(id)) {
          notes.docs[k] = clean(kind, here, num);
          await hold1(k, { text: t, number: num });
        } else {
          await write(kind, jj);
          notes.docs[k] = clean(kind, kind === 'g' ? jj.group : jj, num);
          if (held[k]) await unhold(k);
          shown = true;
        }
        return true;
      }
      if (r.status === 200) {
        var no = (parsed(r) || {}).number;
        notes.docs[k] = clean(kind, here, no);
        if (mine1 !== here) await hold1(k, { text: t, number: no });
        return true;
      }
      if (r.status === 410) { await gone(k); return true; }   // deleted on another device: it stays deleted
      if (r.status === 413) {
        large[k] = true;
        report('too-large');
        line('large', WORDS.large, function () { line('large', null); });
        return true;
      }
      return false;   // refused while not on, busy, away, or full: still to send, and not counted as sent
    }

    // --- showing what arrived (section 5)
    function empty(ids, now) {   // bare(), of the page as it is, IDS its conversations; NOW, in the first pull itself
      return bare({ first: now || (early && !stopped), hash: W.location.hash, typed: typed, box: boxed,
        writing: writing > 0, held: Object.keys(held).length, pend: pend.length, ids: ids, brought: brought });
    }
    function sight(tapped, ids, health) {   // again()'s S, of the page as it is
      var open = opened(W.location.hash), anyHeld = Object.keys(held).length > 0;
      return { used: used || (open !== '' && anyHeld && (open === null || !!held['c/' + open])), bare: empty(ids),
        writing: writing > 0, tapped: !!tapped, health: health };
    }
    async function show(tapped) {
      var ids = !tapped && early && !stopped ? await convs() : null, waits = away, s, a;
      away = false;
      a = again(sight(tapped, ids, 0));
      if (a !== 'line') {   // looked at again once /health has answered: it may have been used meanwhile
        s = sight(tapped, ids, (await ask('/health')).status);
        a = again(s);
      }
      if (a === 'wait' && s.health !== 200 && !s.writing && early && !stopped) {   // here, and only the engine is away
        away = true;
        if (!waits) eager = Date.now();
      }
      if (a === 'line' || away) return line('arrived', early && !stopped ? WORDS.here : WORDS.arrived, tap);
      if (a !== 'load') return;
      if (!s.bare) {   // bare, nothing is held or to be noted: the load comes with nothing between it and that look
        if (!stopped && pdb) await flush(true);
        if (!stopped && notes && pend.length) {   // what the watcher saw since the round, kept for the next load
          pend.splice(0).forEach(mark);
          await nput('notes', 'notes', notes);
        }
      }
      going = true;   // the line stays until the page goes
      W.location.reload();
    }
    function tap() {   // the line's tap, between rounds
      if (busy) { tapNext = true; return; }
      busy = true;
      show(true).catch(function () {}).then(function () {
        busy = false;
        if (rerun && !stopped) { var l = rerun === 2; rerun = 0; round(l); } else later();
      });
    }

    // --- a household device (section 5b)
    async function shared(s, me) {
      ['number', 'told', 'unfit', 'large'].forEach(function (k) { line(k, null); });
      line('shared', WORDS.shared, function () { panel(true); });
      daily();
      if (cleaned) return;
      var dbs = await W.indexedDB.databases();
      if (!dbs.some(function (d) { return d && d.name === NOTES; })) { cleaned = true; return; }
      var n = await nget('notes', 'notes');
      if (n && n.docs) {   // carried, with nothing left to send: taken off; what stays is named, and never sent
        if (fit(dbs) || started(W.localStorage.getItem(MARK)) !== true) return;
        var d = await pageDb();
        if (!d) return;
        if (typeof d === 'string') { cleaned = true; return; }   // a store it cannot check: left as it is
        var h = household(n, s.id || '', me, await local());
        if (!h) { cleaned = true; return; }   // no store named: the notes left as they are
        if (h.drop.length) { shown = true; await remove(h.drop); }
        if (h.notes) {
          await nkeep(h.notes);
          cleaned = true;
          if (shown) await show(false);
          return;
        }
      }
      await nclear();
      cleaned = true;
      if (shown) await show(false);
    }
    function today() { var d = new Date(); return d.getFullYear() + '-' + (d.getMonth() + 1) + '-' + d.getDate(); }
    function daily() {   // the message, by itself, at the first new conversation of a day
      var o = opened(W.location.hash), k = {};
      if (!o) return;
      try { k = JSON.parse(W.localStorage.getItem(DAY)) || {}; } catch (e) {}
      var seen = Array.isArray(k.seen) ? k.seen : [];
      if (seen.indexOf(o) >= 0) return;
      seen.push(o);
      try { W.localStorage.setItem(DAY, JSON.stringify({ day: today(), seen: seen.slice(-500) })); } catch (e) {}
      if (k.day !== today()) { panel(true); auto = true; }
    }

    // --- its lines over the page, and the household's message: drawn, never written into the page's store
    function ready(f) {
      if (doc.body) f(); else doc.addEventListener('DOMContentLoaded', f, { once: true });
    }
    function words(el, w) {   // [a command] shown as one
      el.textContent = '';
      w.split(/\[([^\]]+)\]/).forEach(function (p, i) {
        var c = doc.createElement(i % 2 ? 'code' : 'span');
        c.textContent = p;
        if (i % 2) c.style.cssText = 'font:inherit;font-family:ui-monospace,Menlo,monospace;';
        el.appendChild(c);
      });
    }
    // Its words' size. On an iPhone or iPad, the one the device's own text size gives: a line is a pixel under iOS's
    // body text, so 16 px at the setting iOS starts with, where it was 14 px and the owner found it small
    // (2026-12-23), and it follows the setting as it changes, with no load between. iOS's WebKit knows the body text
    // by name and knows no "callout": that name left the words at the page's own size at every setting (the
    // simulator, 2026-12-27). A line stops growing at 24 px, for now: it stays over the chat, and at iOS's largest
    // sizes three lines would leave the chat no room; the message, which scrolls, is the body text with no limit.
    // Elsewhere, 14 px for a line and 15 px for the message, as before. The condition is the one in pages.go: a Mac's
    // Safari knows the body text too, at a smaller size.
    var OWN = !!(W.CSS && W.CSS.supports &&
      W.CSS.supports('(font:-apple-system-body) and (-webkit-touch-callout:none)'));
    function face(px) {
      return OWN ? 'font:-apple-system-body;' : 'font:' + px + 'px -apple-system,system-ui,sans-serif;';
    }
    var LINE = OWN ? 'font-size:min(calc(1em - 1px),24px);' : '';
    function line(kind, w, onTap) {
      ready(function () {
        var el = lines[kind];
        if (w == null) { if (el) { el.remove(); delete lines[kind]; } return; }
        if (!box) {
          box = doc.createElement('div');
          box.id = 'auster-lines';
          box.style.cssText = 'position:fixed;top:0;left:0;right:0;z-index:2147483647;pointer-events:none;' +
            'padding-top:env(safe-area-inset-top);' + face(14);
        }
        if (!box.isConnected) doc.documentElement.appendChild(box);
        if (!el || el.tagName !== (onTap ? 'BUTTON' : 'DIV')) {
          if (el) el.remove();
          el = doc.createElement(onTap ? 'button' : 'div');
          el.id = 'auster-line-' + kind;
          if (!onTap) el.setAttribute('role', 'status');
          el.style.cssText = 'display:block;width:100%;box-sizing:border-box;margin:0;border:0;' +
            'border-bottom:1px solid #444;background:#1c1c1e;color:#fff;font:inherit;' + LINE +
            'line-height:1.35;text-align:center;padding:6px 12px;pointer-events:auto;-webkit-appearance:none;' +
            'appearance:none;';
          box.appendChild(el);
          lines[kind] = el;
        }
        if (el.getAttribute('data-words') !== w) {
          el.setAttribute('data-words', w);
          words(el, w);
          if (kind === 'fetching') {   // a wheel that turns, for the eye alone (WHEEL)
            var i = doc.createElement('span');
            i.setAttribute('aria-hidden', 'true');
            el.insertBefore(i, el.firstChild);
          }
        }
        el.onclick = onTap ? function (e) { e.preventDefault(); onTap(); } : null;
      });
      ready(lift);
    }
    // the page's top below the lines while any shows, and as the engine made it after the last (docs/plans/history.md,
    // section 10a, F2): its narrow layout hangs from --safe-area-top; its wide one's sidebar and tabs are sticky and
    // read nothing, so a style of its own moves them (safe, since the script runs only on a page it was tested with)
    var FIT = '@media (min-width:768px){html[data-auster-lines] body{padding-top:var(--auster-lines)!important}' +
      'html[data-auster-lines] nav[aria-label="Open conversations"]{top:var(--auster-lines)!important}' +
      'html[data-auster-lines] aside.md\\:sticky{top:calc(var(--auster-lines) + .5rem)!important;' +
      'height:calc(100dvh - 1.125rem - var(--auster-lines))!important}}';
    var WHEEL = '@keyframes auster-turn{to{transform:rotate(360deg)}}#auster-line-fetching [aria-hidden]{' +
      'display:inline-block;box-sizing:border-box;width:.85em;height:.85em;margin-right:.55em;vertical-align:-.08em;' +
      'border:2px solid #636366;border-top-color:#fff;border-radius:50%;animation:auster-turn 1s linear infinite}' +
      '@media (prefers-reduced-motion:reduce){#auster-line-fetching [aria-hidden]{animation:none}}';
    var fitted = 0, sheet = null, watch = null;
    function lift() {
      var root = doc.documentElement, h = box && box.childElementCount ? Math.ceil(box.getBoundingClientRect().height) : 0;
      if (box && !watch && W.ResizeObserver) { watch = new W.ResizeObserver(lift); watch.observe(box); }
      if (h === fitted) return;
      fitted = h;
      if (!h) {
        root.style.removeProperty('--safe-area-top');
        root.style.removeProperty('--auster-lines');
        root.removeAttribute('data-auster-lines');
        return;
      }
      if (!sheet) {
        sheet = doc.createElement('style');
        sheet.id = 'auster-lines-fit';
        sheet.textContent = FIT + WHEEL;
      }
      if (!sheet.isConnected) root.appendChild(sheet);
      root.style.setProperty('--safe-area-top', h + 'px');
      root.style.setProperty('--auster-lines', h + 'px');
      root.setAttribute('data-auster-lines', '');
    }
    function panel(open) {
      ready(function () {
        if (!open) { if (why) { why.remove(); why = null; } auto = false; return; }
        if (why) return;
        why = doc.createElement('div');
        why.id = 'auster-why';
        why.setAttribute('role', 'dialog');
        why.setAttribute('aria-modal', 'true');
        why.style.cssText = 'position:fixed;inset:0;z-index:2147483647;background:rgba(0,0,0,.5);display:flex;' +
          'align-items:center;justify-content:center;padding:16px;box-sizing:border-box;';
        var card = doc.createElement('div');
        card.style.cssText = 'background:#fff;color:#111;max-width:34em;max-height:90%;overflow:auto;' +
          'border-radius:12px;padding:16px 18px;' + face(15) + 'line-height:1.45;text-align:left;';
        WORDS.why.forEach(function (w) {
          var p = doc.createElement('p');
          p.style.margin = '0 0 10px';
          words(p, w);
          card.appendChild(p);
        });
        var b = doc.createElement('button');
        b.id = 'auster-why-close';
        b.textContent = WORDS.close;
        b.style.cssText = 'font:inherit;font-weight:600;padding:8px 16px;border-radius:8px;border:1px solid #888;' +
          'background:#f2f2f2;color:#111;';
        b.onclick = function () { panel(false); };
        card.appendChild(b);
        why.appendChild(card);
        why.onclick = function (e) { if (e.target === why) panel(false); };
        doc.documentElement.appendChild(why);
        b.focus();
      });
    }

    // --- use, the front, the address
    function use(e) {
      used = true;
      if (e.type !== 'pointerdown') { typed = true; if (auto) panel(false); }
      else if (e.target && e.target.closest && e.target.closest('form')) boxed = true;   // the start page's one form
    }
    // a file chosen, a picture pasted and one dropped make no `input` that reaches the window for certain
    ['pointerdown', 'keydown', 'input', 'change', 'paste', 'drop'].forEach(function (t) {
      W.addEventListener(t, use, { capture: true, passive: true });
    });
    doc.addEventListener('visibilitychange', function () {
      if (doc.hidden) { clearTimeout(timer); round(true); }   // sending on leaving: an ordinary send
      else { used = typed; eager = Date.now(); round(false); }
    });
    W.addEventListener('hashchange', function () {
      if (st && st.state === 'off' && st.code === 'household') daily();
      if (Object.keys(held).length) soon(0);
    });
    round(false);
  }

  if (typeof hook === 'function') {
    hook({ DB: DB, VERSION: VERSION, NOTES: NOTES, NOTES_VERSION: NOTES_VERSION, MINE: MINE, MARK: MARK,
      conversation: conversation, group: group, read: read, join: join, apply: apply, compare: compare,
      outbox: outbox, fit: fit, started: started, opened: opened, hold: hold, reduce: reduce, relinked: relinked,
      touched: touched, another: another, stays: stays, mine: mine, again: again, household: household, bare: bare,
      arrange: arrange, pause: pause });
    return;
  }
  try { wire(window); } catch (e) {}
})(typeof AusterHistoryTest === 'function' ? AusterHistoryTest : null);
