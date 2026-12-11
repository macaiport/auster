#!/usr/bin/python3 -I
"""HM3 of docs/plans/history.md: rows written from outside the page, then the page loaded again.

    /usr/bin/python3 -I scripts/history/hm3.py mac|sim RUN
    /usr/bin/python3 -I scripts/history/hm3.py mac|sim RUN control    only the check that the policy is in force

Through the committed front door's HTTPS listener, with `Content-Security-Policy: connect-src 'self'` on `/` from the
start. Device A (a store of its own) makes five conversations with the page's own buttons: plain, with a picture, with
two branches, in a group, pinned; the branched one's currNode is moved to the older branch in the rows B is given, off
the page's default leaf. Device B (a new store) is where a history script would bring
them: probe.js, loaded before the page as the script would be, records what databases exist before the page makes one;
then A's rows are written into B's store in one transaction, as a pull would, and the page is loaded again. Each kind is
opened and takes a new message. Then three pulls into the conversation that is open, with no load, each followed by one
of the page's own changes (a new message, an edit, a delete); the tree is checked after a load. Then the page's other
features once each, with what the content rule refused. RUN/hm3.json holds it all.
"""
import json, os, sys, time, uuid

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hmlib

PROBE = '''// HM3's stand-in for the history script's first look: what databases exist before the page runs, and, with ?open=1,
// what a careless script would do (open LlamaUi with no version where there is none).
(function () {
  var open = /[?&]open=1/.test((document.currentScript || {}).src || '');
  function post(o) { o.t = Math.round(performance.now()); try { webkit.messageHandlers.hm.postMessage(JSON.stringify(o)); } catch (e) {} }
  indexedDB.databases().then(function (d) {
    var names = d.map(function (x) { return x.name + ' ' + x.version; });
    post({ w: 'probe', names: names });
    if (open && !d.some(function (x) { return x.name === 'LlamaUi'; })) {
      var r = indexedDB.open('LlamaUi');
      r.onsuccess = function () { post({ w: 'probe-opened', version: r.result.version }); r.result.close(); };
    }
  });
})();
'''

PNG = '''const c = document.createElement("canvas"); c.width = %d; c.height = %d; const g = c.getContext("2d");
const im = g.createImageData(c.width, c.height); for (let i = 0; i < im.data.length; i++) im.data[i] = (i * 2654435761 >>> 13) & 255; g.putImageData(im, 0, 0);
const blob = await new Promise(r => c.toBlob(r, "image/png"));'''

ATTACH = '''const inp = $$("input[type=file]")[0]; const d = new DataTransfer(); d.items.add(new File([blob], %s, {type: "image/png"})); inp.files = d.files; inp.dispatchEvent(new Event("change", {bubbles: true})); await until(() => txt(document.body).includes(%s), 15000); await S(800);'''

NEW = 'await navOpen(); btn("New chat").click(); await S(500); await say(%s); await answered(); await S(500); return location.hash.split("/").pop();'

TREE = '''const s = await snap(); const conv = s.conversations.find(c => c.id === %s); const ms = s.messages.filter(m => m.convId === %s);
const by = Object.fromEntries(ms.map(m => [m.id, m])); const root = ms.find(m => m.type === "root");
const seen = new Set(); const bad = []; const walk = id => { if (seen.has(id)) return; seen.add(id); const m = by[id]; if (!m) { bad.push("missing " + id); return; } for (const k of m.children || []) { if (by[k] && by[k].parent !== id) bad.push("child " + k + " names another parent"); walk(k); } };
if (root) walk(root.id); else bad.push("no root");
const orphans = ms.filter(m => !seen.has(m.id)).map(m => m.id + " " + m.role + " " + (m.content || "").slice(0, 30));
for (const m of ms) if (m.parent && by[m.parent] && !(by[m.parent].children || []).includes(m.id)) bad.push("parent " + m.parent.slice(0, 8) + " lacks child " + m.id.slice(0, 8) + " (" + (m.content || "").slice(0, 30) + ")");
return {currNode: conv && conv.currNode, currNodeExists: !!(conv && by[conv.currNode]), messages: ms.length, orphans, bad};'''


class Device:
    def __init__(self, kind, mac, run, label, person):
        self.kind = kind
        io = os.path.join(run, 'io-' + label)
        self.store = str(uuid.uuid4())
        if kind == 'mac':
            self.h = hmlib.Mac(io, self.store, mac.code(person), mac)
        else:
            import hmsim
            self.h = hmsim.Phone(io, self.store, mac.code(person), mac)
        if not self.h.wait_js('document.querySelector(".cm-content") && location.pathname === "/"', timeout=60, drive=False):
            raise RuntimeError('page did not start')

    def js(self, body, timeout=120):
        return self.h.js(body, timeout=timeout)

    def events(self, since=0):
        return [e for _, e in hmlib.events(self.h.log()[since:])]

    def reload_timed(self):
        n = len(self.h.log())
        self.h.cmd('reload', timeout=60)
        end = time.time() + 30
        while time.time() < end:
            ev = [e for e in self.events(n) if e.get('w') == 'list']
            if ev:
                return ev[0]['at']
            time.sleep(0.1)
        return None

    def stop(self):
        try:
            self.h.cmd('quit', timeout=5)
        except Exception:
            pass
        self.h.kill()


def step(res, name, f):
    try:
        res[name] = f()
    except Exception as e:  # a step that failed is recorded as such, and the run goes on
        res[name] = {'error': str(e)[:500]}
    print(name, json.dumps(res[name])[:300], flush=True)


def device_a(kind, mac, run, person, res):
    A = Device(kind, mac, run, 'a', person)
    ids = {}
    try:
        ids['plain'] = A.js(NEW % json.dumps('Plain one'))
        ids['picture'] = A.js('await navOpen(); btn("New chat").click(); await S(500); ' + PNG % (64, 64) + ATTACH % (json.dumps('small.png'), json.dumps('small.png')) + ' await say("With a picture"); await answered(); await S(500); return location.hash.split("/").pop();')
        ids['branch'] = A.js(NEW % json.dumps('Branch question'))
        A.js('$$("button[aria-label=Edit]")[0].click(); await S(700); await say("Branch question, second", $$(".cm-content")[0]); await answered(); await S(500); return 1;')
        ids['group'] = A.js(NEW % json.dumps('Grouped one'))
        A.js('const b = $$("button").find(b => txt(b) === "Recent conversations actions"); b.focus(); b.dispatchEvent(new KeyboardEvent("keydown", {key: "Enter", bubbles: true, cancelable: true})); await S(400); await item("New group"); const d = dlg(); setv($$("input", d)[0], "Cooking"); await S(200); btn("Create group", d).click(); await S(700); await ctx(%s); await sub("Move to group", "Cooking"); await S(500); return 1;' % json.dumps(ids['group']))
        ids['pin'] = A.js(NEW % json.dumps('Pinned one'))
        A.js('await ctx(%s); await item("Pin"); await S(500); return 1;' % json.dumps(ids['pin']))
        rows = A.js('return await snap();')
        res['a_csp'] = [e for e in A.events() if e.get('w') == 'csp']
    finally:
        A.stop()
    return ids, rows


def write_rows(rows):
    return 'const rows = %s; const db = await new Promise((ok, no) => { const r = indexedDB.open("LlamaUi"); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); }); const t = db.transaction(["conversations", "messages", "groups"], "readwrite"); for (const n of ["conversations", "messages", "groups"]) for (const r of rows[n] || []) t.objectStore(n).put(r); await new Promise((ok, no) => { t.oncomplete = ok; t.onabort = () => no(t.error); }); db.close(); return Object.fromEntries(Object.entries(rows).map(([k, v]) => [k, v.length]));' % json.dumps(rows)


def pull_into_open(conv_id):
    """As a pull from another device: a question and its answer after the conversation's current leaf, the leaf's
    children and the conversation's currNode brought up to date, in one transaction, with the page not loaded again."""
    return '''const id = %s; const s = await snap(); const conv = s.conversations.find(c => c.id === id); const leaf = s.messages.find(m => m.id === conv.currNode);
const now = Date.now(), u = crypto.randomUUID(), a = crypto.randomUUID();
const db = await new Promise((ok, no) => { const r = indexedDB.open("LlamaUi"); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
const t = db.transaction(["conversations", "messages"], "readwrite"); const m = t.objectStore("messages");
m.put({...leaf, children: [...leaf.children, u]});
m.put({id: u, convId: id, type: "text", role: "user", content: "Pulled question", parent: leaf.id, children: [a], timestamp: now, toolCalls: "", extra: []});
m.put({id: a, convId: id, type: "text", role: "assistant", content: "Pulled answer", parent: u, children: [], timestamp: now + 1, toolCalls: "", model: null});
t.objectStore("conversations").put({...conv, currNode: a, lastModified: now + 1});
await new Promise(r => t.oncomplete = r); db.close(); return {leaf: leaf.id, u, a};''' % json.dumps(conv_id)


def device_b(kind, mac, run, person, ids, rows, res):
    B = Device(kind, mac, run, 'b', person)
    try:
        ev = B.events()
        res['b_probe_before_page'] = [e for e in ev if e.get('w') == 'probe']
        res['b_after_start'] = B.js('return {dbs: (await indexedDB.databases()).map(d => d.name + " " + d.version), rows: Object.fromEntries(Object.entries(await snap() || {}).map(([k, v]) => [k, v.length]))};')
        step(res, 'b_written', lambda: B.js(write_rows(rows)))
        step(res, 'b_shown_before_load', lambda: B.js('await navOpen(); return rows().map(r => txt(row(r)));'))
        res['b_list_ms_load_1'] = B.reload_timed()
        res['b_list_ms_load_2'] = B.reload_timed()
        step(res, 'b_list', lambda: B.js('await navOpen(); return rows().map(r => txt(row(r)));'))
        shown = {}
        for k, cid in ids.items():
            def one(k=k, cid=cid):
                out = B.js('''await navOpen(); row(%s).click(); await S(1200); const main = document.querySelector("main") || document.body;
const out = {text: txt(main).slice(0, 400), imgs: $$("img", main).filter(i => i.src.startsWith("data:") || i.src.startsWith("blob:")).length,
  pinned: txt(document.body).includes("Pinned"), group: txt(document.body).includes("Cooking"), branchShown: (txt(main).match(/\\b\\d\\/\\d\\b/) || [""])[0]};
await say("New message in %s"); await answered(); await S(600); return out;''' % (json.dumps(cid), k))
                out['tree'] = B.js(TREE % (json.dumps(cid), json.dumps(cid)))
                out['newParent'] = B.js('const s = await snap(); const m = s.messages.find(m => m.content === %s); return m && m.parent;' % json.dumps('New message in %s' % k))
                out['currNodeBefore'] = next(c['currNode'] for c in rows['conversations'] if c['id'] == cid)
                out['followsCurrNode'] = out['newParent'] == out['currNodeBefore']
                return out
            step(shown, k, one)
        res['b_each'] = shown
        res['b_branch_rows'] = [{'id': m['id'][:8], 'role': m['role'], 'content': m['content'][:30], 'children': len(m['children'])}
                                for m in rows['messages'] if m['convId'] == ids['branch']]
        res['b_branch_currnode'] = [c['currNode'][:8] for c in rows['conversations'] if c['id'] == ids['branch']]
        # three pulls into the open conversation, each followed by one of the page's own changes
        unreloaded = {}
        for k, action in (('plain', 'await say("Typed after the pull"); await answered();'),
                          ('group', '$$("button[aria-label=Edit]")[0].click(); await S(700); await say("Edited after the pull", $$(".cm-content")[0]); await answered();'),
                          ('pin', 'const d = $$("button[aria-label=Delete]"); d[d.length - 1].click(); await S(600); const x = await until(() => $$("[role=alertdialog],[role=dialog]").find(x => /[Dd]elete/.test(txt(x))), 3000); if (x) $$("button", x).filter(b => /^Delete/.test(txt(b))).pop().click(); await S(800);')):
            cid = ids[k]

            def one(k=k, cid=cid, action=action):
                B.js('await navOpen(); row(%s).click(); await S(1200); return 1;' % json.dumps(cid))
                pulled = B.js(pull_into_open(cid))
                B.js(action + ' return 1;', timeout=120)
                B.h.cmd('reload', timeout=60)
                B.h.wait_js('!!document.querySelector(".cm-content")', timeout=30, drive=False)
                tree = B.js(TREE % (json.dumps(cid), json.dumps(cid)))
                return {'pulled': pulled, 'tree': tree, 'shown': B.js('await navOpen(); row(%s).click(); await S(1200); return txt(document.querySelector("main") || document.body).slice(0, 300);' % json.dumps(cid))}
            step(unreloaded, k, one)
        res['b_unreloaded'] = unreloaded
        res['b_features'] = features(B)
        res['b_csp'] = [e for e in B.events() if e.get('w') == 'csp']
    finally:
        B.stop()


def features(B):
    """The page's other features, once each, under the content rule."""
    out = {}
    tries = {
        'search': 'await navOpen(); btn("Search").click(); await S(600); document.execCommand("insertText", false, "Plain"); await S(800); const r = txt(dlg() || document.body).slice(0, 200); await esc(); return r;',
        'models': 'await navOpen(); btn("Models").click(); await S(1000); const r = txt(dlg() || document.body).slice(0, 200); await esc(); return r;',
        'mcp': 'await navOpen(); btn("MCP").click(); await S(1500); const r = txt(dlg() || document.body).slice(0, 200); await esc(); return r;',
        'settings export': 'await navOpen(); btn("Settings").click(); await S(700); btn("Import/Export", dlg()).click(); await S(500); btn("Export settings", dlg()).click(); await S(1000); await esc(); return 1;',
        'conversation export': 'await navOpen(); const id = rows()[0]; await ctx(id); await item("Export"); await S(1200); await esc(); return 1;',
        'fork': 'await navOpen(); row(rows()[0]).click(); await S(1000); $$("button[aria-label=\\"Fork conversation\\"]")[0].click(); await S(1200); const d = dlg(); if (d) { const b = $$("button", d).filter(b => !/Cancel|Close/.test(txt(b))).pop(); b && b.click(); await S(1000); } return rows().length;',
        'copy': 'await navOpen(); row(rows()[0]).click(); await S(800); $$("button[aria-label=Copy]")[0].click(); await S(500); return 1;',
        'regenerate': 'await navOpen(); row(rows()[0]).click(); await S(800); $$("button[aria-label=Regenerate]").pop().click(); await answered(); return 1;',
        'text file': 'await navOpen(); btn("New chat").click(); await S(500); const inp = $$("input[type=file]")[0]; const d = new DataTransfer(); d.items.add(new File(["a line of text\\n"], "note.txt", {type: "text/plain"})); inp.files = d.files; inp.dispatchEvent(new Event("change", {bubbles: true})); await S(1200); await say("Read the note"); await answered(); return 1;',
    }
    for name, body in tries.items():
        n = len(B.h.log())
        try:
            v = B.js(body, timeout=120)
            out[name] = {'value': v}
        except Exception as e:
            out[name] = {'error': str(e)[:300]}
        time.sleep(0.5)
        out[name]['csp'] = [e for e in B.events(n) if e.get('w') == 'csp']
        print('feature', name, json.dumps(out[name])[:250], flush=True)
    return out


def careless(kind, mac, run, person, res):
    """The counter-case: a script that opens LlamaUi with no version before the page has made it."""
    mac.stub.set('inject', '<script src="/_app/hm/probe.js?open=1"></script><script src="/_app/hm/watch.js?sums=0"></script>')
    C = Device(kind, mac, run, 'c', person)
    try:
        time.sleep(2)
        res['careless'] = {'events': [e for e in C.events() if e.get('w') in ('probe', 'probe-opened', 'open', 'upgrade')],
                           'after': C.js('return {dbs: (await indexedDB.databases()).map(d => d.name + " " + d.version), rows: Object.fromEntries(Object.entries(await snap() || {}).map(([k, v]) => [k, v.length]))};'),
                           'sends': C.js(NEW % json.dumps('After a careless open')),
                           'stores': C.js('return Object.fromEntries(Object.entries(await snap() || {}).map(([k, v]) => [k, v.length]));'),
                           'harness': [l for l in C.h.log() if 'alert' in l or 'ended' in l]}
    finally:
        C.stop()


def control(kind, run):
    """That the policy is in force and the watcher hears what it refuses: the page's own world fetches another origin
    (the stub's own listener on 127.0.0.1), once with connect-src 'self' and once with no policy."""
    mac = hmlib.TestMac(run)
    res = {'kind': kind}
    try:
        st = mac.stub
        os.makedirs(os.path.join(st.dir, 'hm'), exist_ok=True)
        open(os.path.join(st.dir, 'hm', 'watch.js'), 'w').write(open(os.path.join(hmlib.HERE, 'watch.js')).read())
        st.set('inject', '<script src="/_app/hm/watch.js?sums=0"></script>')
        person = mac.account('Test person')
        other = 'http://127.0.0.1:%d/props' % st.port
        for name, policy in (('with policy', "connect-src 'self'"), ('without', None)):
            st.set('csp', policy)
            n0 = st.last()
            D = Device(kind, mac, run, 'control-' + name.split()[0], person)
            try:
                n = len(D.h.log())
                got = D.js('try { const r = await fetch(%s); return "fetched " + r.status; } catch (e) { return "refused: " + e; }' % json.dumps(other))
                time.sleep(1)
                res[name] = {'fetch': got, 'csp': [e for e in D.events(n) if e.get('w') == 'csp'],
                             'policy_on_slash': [r[1:3] for r in st.requests(n0) if r[2] == '/'][:1]}
            finally:
                D.stop()
            print(name, json.dumps(res[name]), flush=True)
    finally:
        json.dump(res, open(os.path.join(run, 'hm3-control.json'), 'w'), indent=1, default=str)
        mac.stop()


def main():
    kind, run = sys.argv[1], sys.argv[2]
    os.makedirs(run, exist_ok=True)
    if sys.argv[3:] == ['control']:
        return control(kind, run)
    mac = hmlib.TestMac(run)
    res = {'kind': kind}
    try:
        st = mac.stub
        os.makedirs(os.path.join(st.dir, 'hm'), exist_ok=True)
        open(os.path.join(st.dir, 'hm', 'watch.js'), 'w').write(open(os.path.join(hmlib.HERE, 'watch.js')).read())
        open(os.path.join(st.dir, 'hm', 'probe.js'), 'w').write(PROBE)
        st.set('csp', "connect-src 'self'")
        st.set('inject', '<script src="/_app/hm/probe.js"></script><script src="/_app/hm/watch.js?sums=0"></script>')
        person = mac.account('Test person')
        ids, rows = device_a(kind, mac, run, person, res)
        # the branch left on its first answer: the page's own arrows were not found by the driver, so the conversation's
        # currNode is set, in the rows the pull writes, to the older branch's answer (the page's default is the newest)
        ms = [m for m in rows['messages'] if m['convId'] == ids['branch']]
        root = next(m for m in ms if m['type'] == 'root')
        first = min((m for m in ms if m['parent'] == root['id']), key=lambda m: m['timestamp'])
        older = next(m for m in ms if m['parent'] == first['id'])
        for c in rows['conversations']:
            if c['id'] == ids['branch']:
                res['branch_currnode'] = {'was': c['currNode'], 'set': older['id'], 'branches': len(root['children'])}
                c['currNode'] = older['id']
        res['ids'] = ids
        res['a_rows'] = {k: len(v) for k, v in rows.items()}
        json.dump(rows, open(os.path.join(run, 'rows-a.json'), 'w'))
        device_b(kind, mac, run, person, ids, rows, res)
        careless(kind, mac, run, person, res)
        res['csp_header_seen'] = [l for l in open(os.path.join(st.dir, 'csp')).read().splitlines()]
    finally:
        json.dump(res, open(os.path.join(run, 'hm3.json'), 'w'), indent=1, default=str)
        mac.stop()


if __name__ == '__main__':
    main()
