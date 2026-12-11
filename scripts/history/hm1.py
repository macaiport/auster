#!/usr/bin/python3 -I
"""HM1 of docs/plans/history.md: whether a watcher in the page sees exactly what the page does to its store.

    /usr/bin/python3 -I scripts/history/hm1.py mac RUN       macOS's WebKit (the harness in harness/, built by hmlib)
    /usr/bin/python3 -I scripts/history/hm1.py sim RUN       the simulator's (hmsim.py's app, on a device of its own)
    /usr/bin/python3 -I scripts/history/hm1.py mac RUN big   only a conversation of 80 messages imported and deleted

HM_SIM=ipad in the environment makes the simulator's device an iPad: on the iPhone's narrow layout the page's menus are
not the ones drive.js finds, so rename, pin, the groups, the import and the deletes fail there as the driver's faults.

RUN is a new folder under ~/Library/Developer/Auster/phase-1/runs/. The page is b12359's own, from the committed front
door's HTTPS listener in front of the stub copy (stub-page.pl), with watch.js loaded by a <script src> after <head>.
Each action is done by the page's own buttons (drive.js); the three tables are read before and after, and each of the
watcher's three ways is reduced to (table, id, write or delete) and compared with the difference. RUN/hm1.json holds
every action's result; the table printed at the end is what docs/history.md cites.
"""
import json, os, sys, time, uuid

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hmlib

TABLES = ('conversations', 'messages', 'groups')


def truth(before, after):
    """{(table, id): 'write' | 'delete'} from two reads."""
    before, after = before or {}, after or {}
    out = {}
    for t in TABLES:
        b = {r['id']: r for r in before.get(t, [])}
        a = {r['id']: r for r in after.get(t, [])}
        for i, r in a.items():
            if b.get(i) != r:
                out[(t, i)] = 'write'
        for i in b:
            if i not in a:
                out[(t, i)] = 'delete'
    return out


def ids(snapshot, t):
    return {r['id'] for r in (snapshot or {}).get(t, [])}


def way_idb(evs, before=None):
    final, ops, aborted, unresolved = {}, {}, 0, 0
    for _, e in evs:
        if e.get('w') == 'deleteDatabase' and e.get('name') == 'LlamaUi':  # seen as a call, and taken as every row gone
            ops['deleteDatabase'] = ops.get('deleteDatabase', 0) + 1
            for t in TABLES:
                for k in ids(before, t):
                    final[(t, k)] = 'delete'
            continue
        if e.get('w') != 'idb':
            continue
        if e['ev'] == 'abort':
            aborted += 1
            continue
        for x in e['e']:
            t, op, key = x[0], x[1], x[2]
            ops[op] = ops.get(op, 0) + 1
            if op in ('put', 'add', 'cursor.update'):
                final[(t, key)] = 'write'
            elif op in ('delete', 'cursor.delete'):
                final[(t, key)] = 'delete'
            else:  # deleteRange, clear: the ids read in the same transaction before it
                if len(x) < 4:
                    unresolved += 1
                    continue
                for k in x[3]:
                    final[(t, k)] = 'delete'
    return final, {'ops': ops, 'aborted': aborted, 'unresolved': unresolved}


def keys_in(rs, pool):
    """The ids of `pool` that a list of Dexie ranges covers; a bound of null (an infinity in JSON) is open."""
    out = set()
    for r in rs:
        if len(r) == 1:
            out.update(k for k in pool if k == r[0])
        else:
            lo, hi = r
            out.update(k for k in pool if (lo is None or not isinstance(lo, str) or k >= lo)
                       and (hi is None or not isinstance(hi, str) or k <= hi))
    return out


def way_bc(evs, kind, before, after):
    """Dexie's parts, resolved by one read after: a write part covers ids in that read; ids it names that are gone are
    deletes; a :dels part covers ids the Mac held (before) that are gone."""
    final, parts, ranges = {}, set(), 0
    for _, e in evs:
        if e.get('w') != kind:
            continue
        for p, rs in e['d'].items():
            parts.add(p)
            pre = 'idb://LlamaUi/'
            if not p.startswith(pre):
                continue
            rest = p[len(pre):]
            t, _, tail = rest.partition('/')
            if t not in TABLES or tail not in ('', ':dels'):
                continue
            ranges += sum(1 for r in rs if len(r) > 1)
            a, b = ids(after, t), ids(before, t)
            if tail == '':
                for k in keys_in(rs, a):
                    final[(t, k)] = 'write'
                for r in rs:
                    if len(r) == 1 and r[0] not in a and r[0] in b:
                        final[(t, r[0])] = 'delete'
            else:
                for k in keys_in(rs, b - a):
                    final[(t, k)] = 'delete'
    return final, {'parts': sorted(parts), 'ranges': ranges}


def way_sum(evs):
    final = {}
    for _, e in evs:
        if e.get('w') == 'sum':
            for t, k, op in e['ch']:
                final[(t, k)] = op
    return final, {}


def compare(final, tr, before, after):
    """What a way got wrong against the difference."""
    a = {t: {r['id']: r for r in (after or {}).get(t, [])} for t in TABLES}
    b = {t: {r['id']: r for r in (before or {}).get(t, [])} for t in TABLES}
    missed = [k for k, op in tr.items() if final.get(k) != op]
    extra_delete = [k for k, op in final.items() if op == 'delete' and k[1] in a[k[0]]]
    same = [k for k, op in final.items() if op == 'write' and k not in tr and k[1] in a[k[0]] and b[k[0]].get(k[1]) == a[k[0]][k[1]]]
    gone = [k for k, op in final.items() if op == 'write' and k[1] not in a[k[0]] and k not in tr]
    return {'missed': missed, 'extraDelete': extra_delete, 'rewrittenSame': len(same), 'writeOfGone': gone,
            'pass': not missed and not extra_delete and not gone}


class Run:
    def __init__(self, kind, run):
        self.kind, self.run = kind, run
        os.makedirs(run, exist_ok=True)
        self.mac = hmlib.TestMac(run)
        st = self.mac.stub
        os.makedirs(os.path.join(st.dir, 'hm'), exist_ok=True)
        open(os.path.join(st.dir, 'hm', 'watch.js'), 'w').write(open(os.path.join(hmlib.HERE, 'watch.js')).read())
        st.set('inject', '<script src="/_app/hm/watch.js?sums=500"></script>')
        st.set('video', '')  # the page refuses a video unless the model is said to take one
        self.results = []
        self.person = self.mac.account('Test person')

    def open(self, label):
        """A fresh harness on a store of its own, paired with a new code; the page has started once when it returns."""
        store = str(uuid.uuid4())
        io = os.path.join(self.run, 'io-' + label)
        if self.kind == 'mac':
            self.h = hmlib.Mac(io, store, self.mac.code(self.person), self.mac)
        else:
            import hmsim
            self.h = hmsim.Phone(io, store, self.mac.code(self.person), self.mac)
        ok = self.h.wait_js('document.querySelector(".cm-content") && location.pathname === "/"', timeout=60, drive=False)
        if not ok:
            raise RuntimeError('page did not start: %s' % self.h.log()[-5:])
        return store

    def quiet(self, n, least=2.0, idle=2.0, cap=120):
        t0 = time.time()
        last, seen = time.time(), n
        while time.time() - t0 < cap:
            k = len(self.h.log())
            if k != seen:
                seen, last = k, time.time()
            if time.time() - t0 >= least and time.time() - last >= idle:
                return
            time.sleep(0.2)

    def snap(self):
        return self.h.js('return await snap();', timeout=180)

    def act(self, name, body=None, py=None, timeout=180, least=2.0):
        before = self.snap()
        n = len(self.h.log())
        t0 = time.time()
        res, err = None, None
        try:
            if body:
                res = self.h.js('await navOpen();\n' + body, timeout=timeout)
            if py:
                res = py()
        except Exception as e:  # recorded with the action, which then counts as not done
            err = str(e)
        took = time.time() - t0
        self.quiet(n, least=least)
        after = self.snap()
        evs = hmlib.events(self.h.log()[n:])
        tr = truth(before, after)
        r = {'action': name, 'took': round(took, 2), 'value': res, 'error': err,
             'difference': {'write': sum(1 for v in tr.values() if v == 'write'),
                            'delete': sum(1 for v in tr.values() if v == 'delete')},
             'rows': {t: len((after or {}).get(t, [])) for t in TABLES}, 'database': after is not None}
        for w, f in (('idb', lambda: way_idb(evs, before)), ('bc', lambda: way_bc(evs, 'bc', before, after)),
                     ('ev', lambda: way_bc(evs, 'ev', before, after)), ('sum', lambda: way_sum(evs))):
            final, extra = f()
            r[w] = dict(compare(final, tr, before, after), **extra)
        r['other'] = [e for _, e in evs if e.get('w') in ('open', 'upgrade', 'deleteDatabase', 'start')]
        r['events'] = [(t, e) for t, e in evs]
        self.results.append(r)
        self.save()
        print('%-22s diff w%-3d d%-3d  idb %s  bc %s  ev %s  sum %s%s' % (
            name, r['difference']['write'], r['difference']['delete'],
            *(verdict(r[w]) for w in ('idb', 'bc', 'ev', 'sum')), ('  ERROR ' + err) if err else ''), flush=True)
        return r

    def save(self):
        json.dump(self.results, open(os.path.join(self.run, 'hm1.json'), 'w'), indent=1, default=str)

    def stop(self):
        h = getattr(self, 'h', None)
        if h:
            try:
                h.cmd('quit', timeout=5)
            except Exception:
                pass
            if hasattr(h, 'kill'):
                h.kill()
            self.h = None
        if self.mac:
            self.mac.stop()
            self.mac = None


def verdict(w):
    if w['pass']:
        return 'pass' + ('(+%d same)' % w['rewrittenSame'] if w['rewrittenSame'] else '')
    return 'FAIL m%d x%d g%d' % (len(w['missed']), len(w['extraDelete']), len(w['writeOfGone']))


ASSISTANT_TIMES = '''
const s = await snap(); const conv = s.conversations.find(c => c.id === location.hash.split('/').pop());
return conv ? conv.currNode : null;'''

SETTINGS = '''btn("Settings").click(); await S(700); btn("Import/Export", dlg()).click(); await S(500);'''


def jsonl(conv_id, n=3):
    """A conversation in the page's export form (its serializeSessionToJsonl): a `session` line with the conversation's
    fields, then a `message` line for each message (a root and n turns)."""
    now = int(time.time() * 1000)
    root = str(uuid.uuid4())
    msgs = [{'id': root, 'convId': conv_id, 'type': 'root', 'role': 'system', 'content': '', 'parent': None,
             'children': [], 'timestamp': now}]
    parent = root
    for i in range(n):
        m = {'id': str(uuid.uuid4()), 'convId': conv_id, 'type': 'text', 'role': 'user' if i % 2 == 0 else 'assistant',
             'content': 'imported %d' % i, 'parent': parent, 'children': [], 'timestamp': now + i, 'toolCalls': '',
             'extra': []}
        msgs[-1]['children'] = [m['id']]
        msgs.append(m)
        parent = m['id']
    conv = {'harness': 'llama.app', 'type': 'session', 'id': conv_id, 'name': 'Imported one', 'currNode': parent,
            'lastModified': now}
    return '\n'.join([json.dumps(conv)] + [json.dumps({'type': 'message', 'message': m}) for m in msgs]) + '\n'


def main_actions(R, st):
    A = {}
    R.act('start (fresh)', 'return location.hash;', least=3)
    R.act('new conversation', 'btn("New chat").click(); await S(500); await say("First question"); await answered(); return location.hash;')
    A['a'] = R.h.js('return location.hash.split("/").pop();')
    R.act('second conversation', 'btn("New chat").click(); await S(500); await say("Second question"); await answered(); return location.hash;')
    A['b'] = R.h.js('return location.hash.split("/").pop();')
    R.act('open a conversation', 'row(%s).click(); await S(1500); return location.hash;' % json.dumps(A['a']))
    st.set('chunks', '40')
    st.set('gap', '500')
    r = R.act('answer as it is written', 'await say("A long answer, please"); await answered(90000); return location.hash;',
              timeout=150)
    st.set('chunks', None)
    st.set('gap', None)
    R.act('edit', '$$("button[aria-label=Edit]")[0].click(); await S(700); await say("First question, edited", $$(".cm-content")[0]); await answered(); return $$(".cm-content").length;')
    R.act('new try', '$$("button[aria-label=Regenerate]").pop().click(); await answered(); return 1;')
    R.act('rename', 'await ctx(%s); await item("Edit"); const d = dlg(); setv($$("input", d)[0], "Renamed question"); await S(200); btn("Save", d).click(); await S(600); return txt(row(%s));' % (json.dumps(A['a']), json.dumps(A['a'])))
    R.act('pin', 'await ctx(%s); await item("Pin"); await S(600); return 1;' % json.dumps(A['a']))
    R.act('new group', 'const b = $$("button").find(b => txt(b) === "Recent conversations actions"); b.focus(); b.dispatchEvent(new KeyboardEvent("keydown", {key: "Enter", bubbles: true, cancelable: true})); await S(400); await item("New group"); const d = dlg(); setv($$("input", d)[0], "Cooking"); await S(200); btn("Create group", d).click(); await S(700); return 1;')
    R.act('into a group', 'await ctx(%s); await sub("Move to group", "Cooking"); await S(600); return 1;' % json.dumps(A['a']))
    A['c'] = str(uuid.uuid4())
    R.act('import', 'choose(new File([%s], "imported.jsonl", {type: "application/jsonl"})); %s btn("Import conversations", dlg()).click(); await S(1200); const d = await until(() => $$("[role=dialog]").find(x => /Select Conversations to Import/.test(txt(x))), 5000); if (!d) return "no import dialog: " + $$("[role=dialog]").map(txt).join(" | ").slice(0, 300); $$("button", d).find(b => /^Import \(/.test(txt(b))).click(); await S(1500); await esc(); return 1;' % (json.dumps(jsonl(A['c'])), SETTINGS))
    R.act('one deleted', 'await esc(); await ctx(%s); await item("Delete"); const d = await until(() => $$("[role=alertdialog],[role=dialog]").find(x => /[Dd]elete/.test(txt(x))), 3000); const b = $$("button", d).filter(b => /^Delete/.test(txt(b))).pop(); b.click(); await S(1000); return txt(d).slice(0, 200);' % json.dumps(A['b']))
    return A


def guards(R, A):
    """Not the page's own: the driver's calls on the store from the page's world, to test the watcher's mechanics."""
    open_db = 'const db = await new Promise((ok, no) => { const r = indexedDB.open("LlamaUi"); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });'
    R.act('aborted transaction', open_db + ' const t = db.transaction(["messages"], "readwrite"); const done = new Promise(r => { t.onabort = () => r("aborted"); t.oncomplete = () => r("committed"); }); t.objectStore("messages").put({id: "hm-aborted", convId: "x", content: "never"}); t.objectStore("messages").delete(%s); t.abort(); const v = await done; db.close(); return v;' % json.dumps(A['a']))
    R.act('cursor update, delete', open_db + ' const t = db.transaction(["messages"], "readwrite"); const ix = t.objectStore("messages").index("convId"); let n = 0; await new Promise(ok => { const c = ix.openCursor(IDBKeyRange.only(%s)); c.onsuccess = () => { const cur = c.result; if (!cur) return ok(); if (n++ === 0) cur.update({...cur.value, content: cur.value.content + "!"}); else cur.delete(); cur.continue(); }; }); await new Promise(r => t.oncomplete = r); db.close(); return n;' % json.dumps(A['c']))
    R.act('delete by range', open_db + ' const t = db.transaction(["messages"], "readwrite"); const s = t.objectStore("messages"); const keys = (await new Promise(ok => { const r = s.getAllKeys(); r.onsuccess = () => ok(r.result); })).sort(); const lo = keys[1], hi = keys[3]; s.delete(IDBKeyRange.bound(lo, hi)); await new Promise(r => t.oncomplete = r); db.close(); return [lo, hi];')


def big(R):
    """M-10: Dexie lists a write's keys on its channel only under 50 values. A conversation of 80 messages imported,
    then deleted with the page's own delete (messages.where("convId").equals(id).delete(), 80 values at once)."""
    R.act('start (fresh)', 'return location.hash;', least=3)
    cid = str(uuid.uuid4())
    R.act('import (80 messages)', 'choose(new File([%s], "imported.jsonl", {type: "application/jsonl"})); %s btn("Import conversations", dlg()).click(); await S(1200); const d = await until(() => $$("[role=dialog]").find(x => /Select Conversations to Import/.test(txt(x))), 5000); if (!d) return "no import dialog"; $$("button", d).find(b => /^Import \(/.test(txt(b))).click(); await S(1500); await esc(); return 1;' % (json.dumps(jsonl(cid, n=79)), SETTINGS))
    R.act('one deleted (80 messages)', 'await esc(); await ctx(%s); await item("Delete"); const d = await until(() => $$("[role=alertdialog],[role=dialog]").find(x => /[Dd]elete/.test(txt(x))), 3000); const b = $$("button", d).filter(b => /^Delete/.test(txt(b))).pop(); b.click(); await S(1000); return txt(d).slice(0, 200);' % json.dumps(cid))


def main():
    kind, run = sys.argv[1], sys.argv[2]
    R = Run(kind, run)
    st = R.mac.stub
    if sys.argv[3:] == ['big']:
        try:
            R.open('main')
            big(R)
        finally:
            R.stop()
        return
    try:
        R.open('main')
        A = main_actions(R, st)
        guards(R, A)
        R.act('page loaded again', 'location.reload(); return 1;', least=4)
        R.h.wait_js('!!document.querySelector(".cm-content")', timeout=30, drive=False)
        video(R)
        R.act('all deleted', 'await esc(); %s btn("Delete all conversations", dlg()).click(); await S(800); const d = await until(() => $$("[role=alertdialog]").find(x => /[Dd]elete/.test(txt(x))) || $$("[role=dialog]").filter(x => /[Dd]elete all/.test(txt(x))).pop(), 3000); const b = $$("button", d).filter(b => /^Delete/.test(txt(b))).pop(); b.click(); await S(1500); await esc(); return txt(d).slice(0, 200);' % SETTINGS)
        R.act('new after all deleted', 'btn("New chat").click(); await S(500); await say("Third question"); await answered(); return 1;')
        R.act('clear', 'const db = await new Promise((ok, no) => { const r = indexedDB.open("LlamaUi"); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); }); const t = db.transaction(["conversations", "messages", "groups"], "readwrite"); for (const n of ["conversations", "messages", "groups"]) t.objectStore(n).clear(); await new Promise(r => t.oncomplete = r); db.close(); return 1;')
        R.act('page loaded again (2)', 'location.reload(); return 1;', least=4)
        R.h.wait_js('!!document.querySelector(".cm-content")', timeout=30, drive=False)
        R.act('new after clear', 'btn("New chat").click(); await S(500); await say("Fourth question"); await answered(); return 1;')
        R.act('deleteDatabase', 'await new Promise(ok => { const r = indexedDB.deleteDatabase("LlamaUi"); r.onsuccess = r.onerror = r.onblocked = () => ok(); setTimeout(ok, 3000); }); return (await indexedDB.databases()).map(d => d.name);', least=3)
        R.act('send after deleteDatabase', 'btn("New chat").click(); await S(500); await say("Fifth question"); await answered(); return (await indexedDB.databases()).map(d => d.name);')
        R.stop()
        old_start(kind, run)
    finally:
        try:
            R.stop()
        except Exception:
            pass


VIDEO_MB = (6, 12)  # the tries (M-18): one the front door passes, one over its 16 MiB once in base64


def video(R):
    """Issue 27627: a video attached, the store emptied. One try for each size in VIDEO_MB, and no more."""
    for i, mb in enumerate(VIDEO_MB):
        body = ('btn("New chat").click(); await S(500);'
                'const bytes = new Uint8Array(%d * 1024 * 1024); for (let i = 0; i < bytes.length; i += 4096) bytes[i] = i & 255;'
                'const f = new File([bytes], "clip%d.mp4", {type: "video/mp4"});'
                'const inp = $$("input[type=file]")[0]; const d = new DataTransfer(); d.items.add(f); inp.files = d.files; inp.dispatchEvent(new Event("change", {bubbles: true})); await S(2000);'
                'const shown = txt(document.body).includes("clip%d"); await say("What is in this video?"); await answered(); await S(1000);'
                'return {shown, said: txt(document.body).slice(-300)};') % (mb, i, i)
        r = R.act('video attached (%d MB)' % mb, body)
        if not r['database'] or r['difference']['delete'] > 0:
            return


def old_start(kind, run):
    """The start that copies LlamacppWebui (the page's earlier name) into an empty LlamaUi, and rewrites an old message."""
    R = Run(kind, os.path.join(run, 'old'))
    try:
        R.open('old')
        R.h.cmd('load', url=R.mac.url + '_app/version.json', timeout=30)
        conv = str(uuid.uuid4())
        seed = '''
await new Promise(ok => { const r = indexedDB.deleteDatabase("LlamaUi"); r.onsuccess = r.onerror = r.onblocked = () => ok(); });
for (const k of Object.keys(localStorage)) if (k.startsWith("LlamaUi.")) localStorage.removeItem(k);
localStorage.setItem("LlamaCppWebui.config", JSON.stringify({theme: "dark"}));
const db = await new Promise((ok, no) => { const r = indexedDB.open("LlamacppWebui", 10); r.onupgradeneeded = () => {
  const c = r.result.createObjectStore("conversations", {keyPath: "id"}); for (const i of ["lastModified", "currNode", "name"]) c.createIndex(i, i);
  const m = r.result.createObjectStore("messages", {keyPath: "id"}); for (const i of ["convId", "type", "role", "timestamp", "parent", "children"]) m.createIndex(i, i);
}; r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
const conv = %s, now = Date.now(), root = crypto.randomUUID(), u = crypto.randomUUID(), a = crypto.randomUUID();
const t = db.transaction(["conversations", "messages"], "readwrite");
t.objectStore("conversations").put({id: conv, name: "From before", currNode: a, lastModified: now});
t.objectStore("messages").put({id: root, convId: conv, type: "root", role: "system", content: "", parent: null, children: [u], timestamp: now});
t.objectStore("messages").put({id: u, convId: conv, type: "text", role: "user", content: "Old question", parent: root, children: [a], timestamp: now + 1});
t.objectStore("messages").put({id: a, convId: conv, type: "text", role: "assistant", content: "<<<reasoning_content_start>>>old thought<<<reasoning_content_end>>>Old answer", parent: u, children: [], timestamp: now + 2});
await new Promise(r => t.oncomplete = r); db.close();
return (await indexedDB.databases()).map(d => d.name + " " + d.version);''' % json.dumps(conv)
        print('seeded', R.h.js(seed, drive=True))
        before = None
        n = len(R.h.log())
        R.h.cmd('load', url=R.mac.url, timeout=60)
        R.h.wait_js('!!document.querySelector(".cm-content")', timeout=30, drive=False)
        R.quiet(n, least=4)
        after = R.snap()
        evs = hmlib.events(R.h.log()[n:])
        tr = truth(before, after)
        r = {'action': 'start (from LlamacppWebui)', 'difference': {'write': len(tr), 'delete': 0},
             'rows': {t: len((after or {}).get(t, [])) for t in TABLES}, 'after': after,
             'old': R.h.js('return [(await indexedDB.databases()).map(d => d.name), await snap("LlamacppWebui")];')}
        for w, f in (('idb', lambda: way_idb(evs, before)), ('bc', lambda: way_bc(evs, 'bc', before, after)),
                     ('ev', lambda: way_bc(evs, 'ev', before, after)), ('sum', lambda: way_sum(evs))):
            final, extra = f()
            r[w] = dict(compare(final, tr, before, after), **extra)
        r['other'] = [e for _, e in evs if e.get('w') in ('open', 'upgrade', 'deleteDatabase', 'start', 'ls')]
        r['events'] = evs
        R.results.append(r)
        R.save()
        print('%-22s diff w%-3d  idb %s  bc %s  ev %s  sum %s' % (r['action'], len(tr), *(verdict(r[w]) for w in ('idb', 'bc', 'ev', 'sum'))))
        R.act('start again', 'location.reload(); return 1;', least=4)
    finally:
        R.stop()


if __name__ == '__main__':
    main()
