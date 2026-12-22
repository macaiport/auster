// Helpers for phone/test's history rows (docs/plans/history.md, section 8), put before each body the test sends by the
// test build's `js` way. They act as a person would, by the page's own buttons and menus, and read the page's store
// without writing it, since the page's own writing is what is under test. From scripts/history/drive.js (HM1).
const S = (ms) => new Promise((r) => setTimeout(r, ms));
const $$ = (s, root = document) => [...root.querySelectorAll(s)];
const txt = (e) => (e.innerText || e.textContent || '').trim().replace(/\s+/g, ' ');
const btn = (t, root = document) => $$('button,[role=menuitem],a', root).find((b) => txt(b) === t ||
  txt(b).startsWith(t + ' ') || b.getAttribute('aria-label') === t);
const until = async (f, ms = 10000) => {
  const end = Date.now() + ms;
  while (Date.now() < end) { const v = await f(); if (v) return v; await S(150); }
  return null;
};
// The three tables, read whole; null where the page's store is not there, which this makes no more than the script does
const snap = async () => {
  if (!(await indexedDB.databases()).some((d) => d.name === 'LlamaUi')) return null;
  const db = await new Promise((ok, no) => { const r = indexedDB.open('LlamaUi'); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  const out = {}, names = [...db.objectStoreNames];
  if (names.length) {
    const t = db.transaction(names, 'readonly');
    for (const s of names) out[s] = await new Promise((ok) => { const r = t.objectStore(s).getAll(); r.onsuccess = () => ok(r.result); });
  }
  db.close();
  return out;
};
// A conversation's messages in the tree's order, from its root along each last child: what the page shows
const thread = (all, id) => {
  const by = {}; all.messages.filter((m) => m.convId === id).forEach((m) => { by[m.id] = m; });
  const out = []; let m = Object.values(by).find((x) => !x.parent || !by[x.parent]);
  while (m) { out.push(m); m = by[(m.children || [])[(m.children || []).length - 1]]; }
  return out;
};
// What one line of the script's shows, or null
const line = (k) => { const e = document.getElementById('auster-line-' + k); return e ? e.textContent : null; };
// The list of conversations, unfolded if the page has it folded away (at a first start, or on a narrow screen)
const navOpen = async () => { const e = document.querySelector('[aria-label="Expand navigation"]'); if (e) { e.click(); await S(600); } };
const row = (id) => document.querySelector(`[data-conversation-row="${id}"]`);
// To conversation ID, or with none to a new chat, as a finger moves there: the page moves itself and is not loaded again,
// as it is when its address is set from outside (go), since b12359's hash router then loads it again -> the address
const walk = async (id) => {
  if (id) { await navOpen(); row(id).click(); } else ($$('[aria-label="New chat"]').pop() || $$('a[href="#/"]')[0]).click();
  await until(() => location.hash === (id ? '#/chat/' + id : '#/'), 5000);
  await S(1000);
  return location.hash;
};
// A conversation's menu, opened as a finger opens it, held for longer than the page's 450 ms, or, where the page takes
// no finger's hold (a wider screen), as a right click opens it
const menu = async (id) => {
  for (let i = 0; i < 3 && $$('[role=menuitem]').length; i++) {   // any menu still open, closed first
    document.dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true })); await S(400);
  }
  await navOpen();
  const b = await until(() => row(id), 5000);
  if (!b) throw new Error('no row for ' + id);
  const r = b.getBoundingClientRect(), at = { bubbles: true, cancelable: true, clientX: r.x + 10, clientY: r.y + 5 };
  const f = { ...at, pointerType: 'touch', isPrimary: true, pointerId: 7 };
  b.dispatchEvent(new PointerEvent('pointerdown', f)); await S(700); b.dispatchEvent(new PointerEvent('pointerup', f));
  if (!(await until(() => $$('[role=menuitem]').length, 1500))) b.dispatchEvent(new MouseEvent('contextmenu', { ...at, button: 2 }));
  if (!(await until(() => $$('[role=menuitem]').length, 3000))) throw new Error('no menu for ' + id);
};
// A menu's item, from the menu opened last (a menu left open would otherwise answer for another conversation)
const item = async (t) => {
  const m = await until(() => $$('[role=menuitem]').reverse().find((e) => txt(e).startsWith(t)), 3000);
  if (!m) throw new Error('no menu item ' + t + ' among ' + $$('[role=menuitem]').map(txt).join(', '));
  m.click(); await S(600);
};
const dlg = () => $$('[role=alertdialog],[role=dialog]').pop();
// Conversation ID moved into the group NAME, the group made when there is none: "Move to group" in its menu is a dialog
// on a narrow screen, whose search box makes the group with Return and moves the conversation into it, and a submenu on a
// wide one, which opens to a pointer's move or a key, not to a click, and whose "New group" (measured 2026-12-21) makes
// the group without moving the conversation, so the menu is opened again
const moveTo = async (id, name) => {
  // the submenu is the menu with the search box: a right click on a wide screen also opens the list's own menu, whose
  // one item is "New group" (measured 2026-12-21)
  const sub = () => $$('[role=menu]').find((m) => m.querySelector('input'));
  for (let tries = 0; tries < 2; tries++) {
    await menu(id);
    const t = await until(() => $$('[role=menuitem]').reverse().find((e) => txt(e).startsWith('Move to group')), 3000);
    if (!t) throw new Error('no Move to group among ' + $$('[role=menuitem]').map(txt).join(', '));
    t.click(); await S(600);
    if (!dlg() && !sub()) {
      const r = t.getBoundingClientRect(), at = { bubbles: true, clientX: r.x + 10, clientY: r.y + 5, pointerType: 'mouse' };
      t.dispatchEvent(new PointerEvent('pointermove', at)); t.focus();
      t.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true })); await S(600);
    }
    const where = await until(() => dlg() || sub(), 3000);
    if (!where) throw new Error('Move to group opened nothing');
    const there = $$('[role=menuitem],button', where).find((b) => txt(b) === name);
    if (there) { there.click(); await S(1000); return; }
    if (where === dlg()) {
      const box = $$('input', where)[0]; setv(box, name); await S(300);
      box.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', bubbles: true })); await S(1000); return;
    }
    $$('button', where).find((b) => txt(b) === 'New group').click();
    const d = await until(() => dlg(), 3000);
    if (!d) throw new Error('New group opened no dialog');
    setv($$('input', d)[0], name); await S(300); btn('Create group', d).click(); await S(1000);
  }
  throw new Error('the group ' + name + ' made, and still not offered');
};
const setv = (inp, v) => {
  Object.getOwnPropertyDescriptor(Object.getPrototypeOf(inp), 'value').set.call(inp, v);
  inp.dispatchEvent(new Event('input', { bubbles: true })); inp.dispatchEvent(new Event('change', { bubbles: true }));
};
// Typed into the message box (the last on the page, or the one given) and sent by its Send. It returns at once: a first
// message moves the page to its new conversation's address, and in this WebKit that ends the call that is waiting
const send = async (text, box) => {
  const c = box || $$('.cm-content').pop();
  c.focus(); await S(100);
  const r = document.createRange(); r.selectNodeContents(c); getSelection().removeAllRanges(); getSelection().addRange(r);
  document.execCommand('insertText', false, text); await S(300);
  if (txt(c) !== text) throw new Error('the box holds [' + txt(c) + ']');
  const sends = $$('button').filter((b) => txt(b) === 'Send' || b.getAttribute('aria-label') === 'Send');
  (box ? sends.find((b) => box.closest('form') && box.closest('form').contains(b)) || sends[0] : sends.pop()).click();
  return 1;
};
// -> true once no answer is being written
const idle = () => until(() => !$$('[aria-label=Stop],[aria-label="Stop generation"]').length &&
  $$('button').some((b) => txt(b) === 'Send'), 90000).then((v) => !!v);
// A photo of noise, as a camera's would be, as a File
const photo = async (w = 640, h = 480) => {
  const c = document.createElement('canvas'); c.width = w; c.height = h;
  const g = c.getContext('2d'), im = g.createImageData(w, h);
  for (let i = 0; i < im.data.length; i += 65536) crypto.getRandomValues(im.data.subarray(i, Math.min(i + 65536, im.data.length)));
  for (let i = 3; i < im.data.length; i += 4) im.data[i] = 255;
  g.putImageData(im, 0, 0);
  return new File([await new Promise((r) => c.toBlob(r, 'image/png'))], 'photo.png', { type: 'image/png' });
};
const chosen = async (file) => {   // given to the page's file input, as a person's choice would be
  const inp = $$('input[type=file]')[0];
  if (!inp) throw new Error('no file input');
  const imgs = $$('img').length, d = new DataTransfer(); d.items.add(file); inp.files = d.files;
  inp.dispatchEvent(new Event('change', { bubbles: true }));
  if (!(await until(() => txt(document.body).includes(file.name) || $$('img').length > imgs, 20000))) {
    throw new Error('the page did not take ' + file.name + ': ' + $$('input[type=file]').map((i) => i.accept).join(' | '));
  }
  await S(1000);
};
// The script's notes (AusterHistory's `notes`), read whole, or null where there are none: like snap, it makes no database
const notesOf = async () => {
  if (!(await indexedDB.databases()).some((d) => d.name === 'AusterHistory')) return null;
  const db = await new Promise((ok, no) => { const r = indexedDB.open('AusterHistory'); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  try {
    if (!db.objectStoreNames.contains('notes')) return null;
    return await new Promise((ok) => { const r = db.transaction('notes').objectStore('notes').get('notes'); r.onsuccess = () => ok(r.result || null); r.onerror = () => ok(null); });
  } finally { db.close(); }
};
// How many requests for a document the page made since it loaded, a send's or a pull's, by its resource timing
const docAsks = () => performance.getEntriesByType('resource').filter((e) => /\/auster\/v1\/history\/[cg]\//.test(e.name)).length;
// The conversations in the page's store, their ids sorted and joined by spaces: '' with none, 'none' with no store
const here = async () => { const s = await snap(); return s ? s.conversations.map((c) => c.id).sort().join(' ') : 'none'; };
// The page's store as the page makes it, its three tables at its version and no rows: a stand-in for a start that made
// its database and never finished
const madeDb = () => new Promise((ok, no) => {
  const r = indexedDB.open('LlamaUi', 20);
  r.onupgradeneeded = () => { for (const t of ['conversations', 'groups', 'messages']) r.result.createObjectStore(t, { keyPath: 'id' }); };
  r.onsuccess = () => { r.result.close(); ok(1); }; r.onerror = () => no(r.error);
});
const dropDb = (name) => new Promise((ok) => { const r = indexedDB.deleteDatabase(name); r.onsuccess = r.onerror = r.onblocked = () => ok(1); });
const dbNames = async () => (await indexedDB.databases()).map((d) => d.name).sort().join(' ');
// The old database, LlamacppWebui, with one conversation of ID, "From before", as scripts/history/hm1.py's fixture makes
// it, and its settings under the old prefix: what b12359's start copies into an empty LlamaUi
const oldDb = async (conv) => {
  localStorage.setItem('LlamaCppWebui.config', JSON.stringify({ theme: 'dark' }));
  const db = await new Promise((ok, no) => {
    const r = indexedDB.open('LlamacppWebui', 10);
    r.onupgradeneeded = () => {
      const c = r.result.createObjectStore('conversations', { keyPath: 'id' }); for (const i of ['lastModified', 'currNode', 'name']) c.createIndex(i, i);
      const m = r.result.createObjectStore('messages', { keyPath: 'id' }); for (const i of ['convId', 'type', 'role', 'timestamp', 'parent', 'children']) m.createIndex(i, i);
    };
    r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error);
  });
  const now = Date.now(), root = crypto.randomUUID(), u = crypto.randomUUID(), a = crypto.randomUUID();
  const t = db.transaction(['conversations', 'messages'], 'readwrite');
  t.objectStore('conversations').put({ id: conv, name: 'From before', currNode: a, lastModified: now });
  t.objectStore('messages').put({ id: root, convId: conv, type: 'root', role: 'system', content: '', parent: null, children: [u], timestamp: now });
  t.objectStore('messages').put({ id: u, convId: conv, type: 'text', role: 'user', content: 'Old question', parent: root, children: [a], timestamp: now + 1 });
  t.objectStore('messages').put({ id: a, convId: conv, type: 'text', role: 'assistant', content: '<<<reasoning_content_start>>>old thought<<<reasoning_content_end>>>Old answer', parent: u, children: [], timestamp: now + 2 });
  await new Promise((r) => { t.oncomplete = r; }); db.close();
  return 1;
};
// b12359's twelve migrations, as its marker names them
const TWELVE = ['localstorage-prefix-v1', 'idxdb-database-v1', 'legacy-message-format-v2', 'theme-key-v1', 'custom-json-key-v1',
  'mcp-default-enabled-to-config-v1', 'config-type-normalization-v1', 'render-keys-unfold-v1', 'model-org-name-key-v1',
  'mcp-default-overrides-merge-v1', 'mcp-server-overrides-to-tool-policy-v1', 'search-chats-default-disabled-v1'];
const marker = (completed) => localStorage.setItem('LlamaUi.migration-state', JSON.stringify({ version: 1, completed, failed: [], lastRun: '' }));
