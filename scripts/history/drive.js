// Helpers for driving the engine's page, put before each piece of JavaScript the drivers send through the harness
// (hmlib.Harness.js). They act as a person would, by the page's own buttons and menus, and read the store; they are not
// the watcher (watch.js), which is loaded by the page itself.
const S = ms => new Promise(r => setTimeout(r, ms));
const $$ = (s, root = document) => [...root.querySelectorAll(s)];
const txt = e => (e.innerText || '').trim().replace(/\s+/g, ' ');
const btn = (t, root = document) => $$('button,[role=menuitem],[role=tab],a', root).find(b => txt(b) === t || txt(b).startsWith(t + ' ') || b.getAttribute('aria-label') === t);
const until = async (f, ms = 10000) => { const end = Date.now() + ms; while (Date.now() < end) { const v = await f(); if (v) return v; await S(100); } return null; };
const row = id => document.querySelector(`[data-conversation-row="${id}"]`);
const rows = () => $$('[data-conversation-row]').map(b => b.dataset.conversationRow);
const ctx = async id => { const b = row(id); const r = b.getBoundingClientRect(); b.dispatchEvent(new MouseEvent('contextmenu', { bubbles: true, cancelable: true, clientX: r.x + 10, clientY: r.y + 5, button: 2 })); await S(400); };
const item = async t => { const m = await until(() => $$('[role=menuitem]').find(e => txt(e).startsWith(t)), 3000); if (!m) throw new Error('no menu item ' + t); m.click(); await S(400); };
const dlg = () => document.querySelector('[role=alertdialog],[role=dialog]');
const setv = (inp, v) => { const d = Object.getOwnPropertyDescriptor(Object.getPrototypeOf(inp), 'value'); d.set.call(inp, v); inp.dispatchEvent(new Event('input', { bubbles: true })); inp.dispatchEvent(new Event('change', { bubbles: true })); };
const esc = async () => { for (let i = 0; i < 3; i++) { (document.activeElement || document.body).dispatchEvent(new KeyboardEvent('keydown', { key: 'Escape', bubbles: true })); await S(150); } };
const sub = async (t, choice) => {
  const st = $$('[role=menuitem]').find(e => txt(e).startsWith(t)); if (!st) throw new Error('no sub ' + t);
  const r = st.getBoundingClientRect();
  for (const e of ['pointerenter', 'pointerover', 'pointermove']) st.dispatchEvent(new PointerEvent(e, { bubbles: e !== 'pointerenter', pointerType: 'mouse', clientX: r.x + 20, clientY: r.y + 5 }));
  const b = await until(() => $$('[data-slot=context-menu-sub-content] button').find(b => txt(b) === choice), 3000);
  if (!b) throw new Error('no choice ' + choice); b.click(); await S(500);
};
const busy = () => !$$('button').some(b => txt(b) === 'Send');
// Type into the message box (the last CodeMirror on the page, or the one given) and press its Send.
const say = async (text, box) => {
  const c = box || $$('.cm-content').pop(); c.focus(); document.execCommand('selectAll'); document.execCommand('insertText', false, text); await S(200);
  const send = box ? $$('button').find(b => txt(b) === 'Send' && box.closest('form,div').contains(b)) || $$('button').filter(b => txt(b) === 'Send')[0] : $$('button').filter(b => txt(b) === 'Send').pop();
  send.click();
};
const answered = async (ms = 60000) => { await S(300); return await until(() => !$$('[aria-label=Stop],[aria-label="Stop generation"]').length && $$('button').some(b => txt(b) === 'Send'), ms); };
// A file chosen as a person would choose it: the page's file input, on its click, gets this file instead of a panel.
const choose = file => {
  window.__hmFile = file;
  if (window.__hmClick) return;
  const c = HTMLInputElement.prototype.click; window.__hmClick = c;
  HTMLInputElement.prototype.click = function () {
    if (this.type === 'file' && window.__hmFile) { const d = new DataTransfer(); d.items.add(window.__hmFile); window.__hmFile = null; this.files = d.files; this.dispatchEvent(new Event('change', { bubbles: true })); return; }
    return c.apply(this, arguments);
  };
};
// The three tables, read whole; makes no database where there is none.
const snap = async (name = 'LlamaUi') => {
  if (!(await indexedDB.databases()).some(d => d.name === name)) return null;
  const db = await new Promise((ok, no) => { const r = indexedDB.open(name); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
  const out = {}; const names = [...db.objectStoreNames];
  if (names.length) { const t = db.transaction(names, 'readonly'); for (const s of names) out[s] = await new Promise(ok => { const r = t.objectStore(s).getAll(); r.onsuccess = () => ok(r.result); }); }
  db.close(); return out;
};
// The list of conversations, opened if the page has it folded away (as at a first start, or on a narrow screen).
const navOpen = async () => { const e = document.querySelector('[aria-label="Expand navigation"]'); if (e) { e.click(); await S(600); } };
