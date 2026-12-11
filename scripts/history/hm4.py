#!/usr/bin/python3 -I
"""HM4 of docs/plans/history.md, as corrected (M-1, M-2): the size of a conversation's whole document, and its cost.

    /usr/bin/python3 -I scripts/history/hm4.py mac|sim RUN

The page is the stub copy's (stub-page.pl) at http://127.0.0.1, with no front door: the door forwards no POST but a
chat request, capped at 16 MiB, so a document of 27 MB has no path through it today, while what is measured here is
the device's side: reading a conversation's rows, making the document, and sending it (to the stub's throwaway
/auster/v1/history/ path). Photos of about 10 MB are random pixels in a PNG, attached with the page's own file input.
The second branch, and the third, are written beside the first in the form the page gave the first (the page's edit
does not take a new picture); each chat request's size is read from what the stub received. RUN/hm4.json holds it.
"""
import json, os, sys, time, uuid

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hmlib

BEAT = '''if (!window.__beat) { window.__beat = {last: performance.now(), max: 0}; setInterval(() => { const n = performance.now(); const g = n - __beat.last; if (g > __beat.max) __beat.max = g; __beat.last = n; }, 4); } return 1;'''

PHOTO = '''const w = 2000, h = 1440; const c = document.createElement("canvas"); c.width = w; c.height = h; const g = c.getContext("2d");
const im = g.createImageData(w, h); for (let i = 0; i < im.data.length; i += 65536) crypto.getRandomValues(im.data.subarray(i, Math.min(i + 65536, im.data.length)));
for (let i = 3; i < im.data.length; i += 4) im.data[i] = 255; g.putImageData(im, 0, 0);
const blob = await new Promise(r => c.toBlob(r, "image/png"));'''

# The document as a history script would make it: the conversation's rows read in one transaction, then one JSON text,
# sent as one request. The heartbeat's longest gap while it is made is the longest block of the page's main thread.
DOC = '''const id = %s; const out = {};
await S(300); __beat.max = 0; const t0 = performance.now();
const db = await new Promise((ok, no) => { const r = indexedDB.open("LlamaUi"); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
const t = db.transaction(["conversations", "messages"], "readonly");
const conv = await new Promise(ok => { const r = t.objectStore("conversations").get(id); r.onsuccess = () => ok(r.result); });
const messages = await new Promise(ok => { const r = t.objectStore("messages").index("convId").getAll(id); r.onsuccess = () => ok(r.result); });
db.close(); const t1 = performance.now();
const text = JSON.stringify({rev: 1, conv, messages}); const t2 = performance.now();
out.blockRead = Math.round(__beat.max); __beat.max = 0;
const body = new Blob([text], {type: "application/json"}); out.bytes = body.size; out.messages = messages.length;
let status = 0; try { const r = await fetch("/auster/v1/history/" + id, {method: "PUT", body}); status = r.status; await r.text(); } catch (e) { status = String(e); }
const t3 = performance.now(); await S(50);
Object.assign(out, {readMs: Math.round(t1 - t0), jsonMs: Math.round(t2 - t1), sendMs: Math.round(t3 - t2), status, blockAfterRead: Math.round(__beat.max)});
const tap0 = performance.now(); btn("Search").click(); await until(() => dlg(), 5000); out.tapMs = Math.round(performance.now() - tap0); await esc();
return out;'''

BRANCH = '''// another branch beside the first: its question a copy of the first's with a new picture, and an answer
const id = %s; %s
const url = await new Promise(r => { const f = new FileReader(); f.onload = () => r(f.result); f.readAsDataURL(blob); });
const db = await new Promise((ok, no) => { const r = indexedDB.open("LlamaUi"); r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
const t = db.transaction(["conversations", "messages"], "readwrite"); const m = t.objectStore("messages");
const all = await new Promise(ok => { const r = m.index("convId").getAll(id); r.onsuccess = () => ok(r.result); });
const root = all.find(x => x.type === "root"); const first = all.find(x => x.parent === root.id);
const u = crypto.randomUUID(), a = crypto.randomUUID(), now = Date.now();
const extra = first.extra.map(e => e.base64Url ? {...e, base64Url: url, name: "photo-" + u.slice(0, 4) + ".png"} : e);
m.put({...first, id: u, extra, children: [a], timestamp: now, content: first.content + " (another)"});
m.put({id: a, convId: id, type: "text", role: "assistant", content: "word1", parent: u, children: [], timestamp: now + 1, toolCalls: "", model: null});
m.put({...root, children: [...root.children, u]});
const conv = await new Promise(ok => { const r = t.objectStore("conversations").get(id); r.onsuccess = () => ok(r.result); });
t.objectStore("conversations").put({...conv, currNode: a, lastModified: now + 1});
await new Promise(r => t.oncomplete = r); db.close(); return {extraKeys: Object.keys(first.extra[0] || {}), photoChars: url.length};'''


def chat_sizes(st, since):
    out = []
    for n, m, p, q in st.requests(since):
        if p == '/v1/chat/completions':
            out.append(os.path.getsize(os.path.join(st.dir, 'req', '%04d' % n, 'body')))
    return out


def main():
    kind, run = sys.argv[1], sys.argv[2]
    os.makedirs(run, exist_ok=True)
    st = hmlib.Stub(os.path.join(run, 'stub'))
    st.set('history.js', '// none')
    url = 'http://127.0.0.1:%d/' % st.port
    res = {'kind': kind, 'url': 'http://127.0.0.1:<port>/'}
    h = None
    try:
        io = os.path.join(run, 'io')
        if kind == 'mac':
            h = hmlib.Mac(io, str(uuid.uuid4()), url)
        else:
            import hmsim
            h = hmsim.Phone(io, str(uuid.uuid4()), url)
        if not h.wait_js('!!document.querySelector(".cm-content")', timeout=60, drive=False):
            raise RuntimeError('page did not start: %s %s' % (h.log()[-4:], h.js('return [location.href, document.readyState, txt(document.body).slice(0, 300)];', timeout=20)))
        h.js(BEAT)
        res['shrink_setting'] = h.js('const c = JSON.parse(localStorage.getItem("LlamaUi.config") || "{}"); return {maxImageMPixels: c.maxImageMPixels ?? null};')
        n0 = st.last()
        t0 = time.time()
        conv = h.js('await navOpen(); btn("New chat").click(); await S(500); ' + PHOTO + ' const inp = $$("input[type=file]")[0]; const d = new DataTransfer(); d.items.add(new File([blob], "photo.png", {type: "image/png"})); inp.files = d.files; inp.dispatchEvent(new Event("change", {bubbles: true})); await until(() => txt(document.body).includes("photo.png"), 20000); await S(1500); await say("Photo one"); await answered(120000); await S(500); return {id: location.hash.split("/").pop(), photoBytes: blob.size};', timeout=240)
        res['photo'] = conv
        res['send_with_photo_s'] = round(time.time() - t0, 1)
        res['chat_request_bytes_1'] = chat_sizes(st, n0)
        cid = conv['id']
        res['row'] = h.js('const s = await snap(); return s.messages.filter(m => m.convId === %s).map(m => ({role: m.role, chars: JSON.stringify(m).length, extra: (m.extra || []).map(e => Object.keys(e).join(","))}));' % json.dumps(cid))
        res['case1'] = h.js(DOC % json.dumps(cid), timeout=180)
        print('case 1', res['case1'], flush=True)
        res['branch2'] = h.js(BRANCH % (json.dumps(cid), PHOTO), timeout=180)
        h.cmd('reload', timeout=60)
        h.wait_js('!!document.querySelector(".cm-content")', timeout=30, drive=False)
        h.js(BEAT)
        res['case2'] = h.js(DOC % json.dumps(cid), timeout=180)
        print('case 2', res['case2'], flush=True)
        ten = []
        n1 = st.last()
        h.js('await navOpen(); row(%s).click(); await S(1500); return 1;' % json.dumps(cid))
        for i in range(10):
            t = time.time()
            h.js('await say(%s); await answered(120000); return 1;' % json.dumps('Short message %d' % (i + 1)), timeout=180)
            took = round(time.time() - t, 2)
            d = h.js(DOC % json.dumps(cid), timeout=180)
            d['chatS'] = took
            ten.append(d)
            print('message', i + 1, d, flush=True)
        res['ten'] = ten
        res['chat_request_bytes_ten'] = chat_sizes(st, n1)
        res['branch3'] = h.js(BRANCH % (json.dumps(cid), PHOTO), timeout=180)
        res['case3'] = h.js(DOC % json.dumps(cid), timeout=240)
        print('case 3', res['case3'], flush=True)
        res['process_ended'] = [l for l in h.log() if 'ended' in l]
        res['documents_received'] = [os.path.getsize(os.path.join(st.dir, 'req', '%04d' % n, 'body'))
                                     for n, m, p, q in st.requests() if p.startswith('/auster/v1/history/')]
    finally:
        json.dump(res, open(os.path.join(run, 'hm4.json'), 'w'), indent=1, default=str)
        if h:
            try:
                h.cmd('quit', timeout=5)
            except Exception:
                pass
            h.kill()
        st.stop()
        req = os.path.join(st.dir, 'req')
        for n in os.listdir(req) if os.path.isdir(req) else []:  # the bodies are the photos and documents, 10 to 40 MB each
            b = os.path.join(req, n, 'body')
            if os.path.exists(b) and os.path.getsize(b) > 1 << 20:
                os.remove(b)


if __name__ == '__main__':
    main()
