#!/usr/bin/python3 -I
"""HM4 of docs/plans/history.md on a real iPhone: the size of a conversation's whole document, and its cost there.

    /usr/bin/python3 -I scripts/history/hm4-phone.py RUN

The simulator and the Mac's WebKit answered HM4 provisionally (hm4.py, docs/history.md): they have the Mac's processor
and memory, and sent over the loopback address. What is left is the phone's own: its processor, its memory and the
home Wi-Fi. Those are the same for any page in iOS's WebKit, so this is a page of its own in Safari, opened from the
address this prints, with no front door, no engine and no pairing: plain HTTP on the home network, to this program.
The page writes rows of the page's shape into a database of its own, as hm4.py's cases have them: a conversation
with a photo of about 10 MB (a 2000 by 1440 PNG of random pixels, kept whole as the page keeps it, in base64); a second
branch with a second photo, about 27 MB; ten short messages after them, each followed by a save; and a third branch,
about 40 MB, which the store's limit refuses. Each save is made as a history script would make it: the rows read in one
transaction, one JSON.stringify of {conv, messages}, one PUT to this program, which counts the bytes and keeps none. A
timer every 4 ms gives the main thread's longest block; the delay of the next animation frame after each send stands
for a tap. Each step is reported before it starts, so a page whose process was ended says where. At the end the page
deletes its database. Development Mac only; RUN is a folder outside the repo (results.jsonl, report.txt). The address
with ?auto starts at once, which is how the simulator's Safari tries the page first (xcrun simctl openurl).
"""
import json, os, subprocess, sys, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PAGE = r'''<!doctype html><html><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>HM4</title><style>body{font:17px -apple-system,sans-serif;margin:24px}button{font-size:22px;padding:14px 28px}
#s{margin-top:20px;white-space:pre-wrap}</style></head><body>
<p>A measurement of Auster's. Keep this page in front, with the screen on, until it says Done.</p>
<button id="go">Start</button><div id="s"></div>
<script>
const S = ms => new Promise(r => setTimeout(r, ms));
const say = t => { document.getElementById("s").textContent = t; };
const post = (p, o) => fetch(p, {method: "POST", headers: {"Content-Type": "application/json"}, body: JSON.stringify(o)});
const beat = {last: performance.now(), max: 0};
setInterval(() => { const n = performance.now(); if (n - beat.last > beat.max) beat.max = n - beat.last; beat.last = n; }, 4);
const req = r => new Promise((ok, no) => { r.onsuccess = () => ok(r.result); r.onerror = () => no(r.error); });
const done = t => new Promise((ok, no) => { t.oncomplete = ok; t.onabort = t.onerror = () => no(t.error); });
const DB = "HM4Phone";
async function open() {
  const r = indexedDB.open(DB, 1);
  r.onupgradeneeded = () => { const d = r.result; d.createObjectStore("conversations", {keyPath: "id"});
    d.createObjectStore("messages", {keyPath: "id"}).createIndex("convId", "convId"); };
  return req(r);
}
async function photo() {
  const w = 2000, h = 1440, c = document.createElement("canvas"); c.width = w; c.height = h;
  const g = c.getContext("2d"), im = g.createImageData(w, h);
  for (let i = 0; i < im.data.length; i += 65536) crypto.getRandomValues(im.data.subarray(i, Math.min(i + 65536, im.data.length)));
  for (let i = 3; i < im.data.length; i += 4) im.data[i] = 255;
  g.putImageData(im, 0, 0);
  const blob = await new Promise(r => c.toBlob(r, "image/png"));
  const url = await new Promise(r => { const f = new FileReader(); f.onload = () => r(f.result); f.readAsDataURL(blob); });
  return {url, bytes: blob.size};
}
const uid = () => ([1e7]+-1e3+-4e3+-8e3+-1e11).replace(/[018]/g, c => (c ^ crypto.getRandomValues(new Uint8Array(1))[0] & 15 >> c / 4).toString(16));
let t0 = 0, cid = uid(), rootId = uid(), sysId = uid(), firstQ = null;
function msg(o) { return Object.assign({convId: cid, timestamp: ++t0, children: [], toolCalls: "", extra: []}, o); }
async function put(rows, conv) {
  const d = await open(), t = d.transaction(["conversations", "messages"], "readwrite");
  for (const r of rows) t.objectStore("messages").put(r);
  if (conv) t.objectStore("conversations").put(conv);
  await done(t); d.close();
}
async function get(id) {
  const d = await open(), t = d.transaction(["messages"], "readonly"), r = await req(t.objectStore("messages").get(id));
  d.close(); return r;
}
async function branch(p, n) {
  const q = msg({id: uid(), type: "text", role: "user", content: "What is in this picture? (" + n + ")", parent: sysId,
    extra: [{type: "imageFile", name: "photo-" + n + ".png", base64Url: p.url}]});
  const a = msg({id: uid(), type: "text", role: "assistant", content: "Coloured noise, nothing more.", parent: q.id,
    model: "Magistral-Small-2509", timings: {predicted_ms: 310.2, predicted_n: 14, predicted_per_second: 45.13, predicted_per_token_ms: 22.157}});
  q.children = [a.id];
  const sys = await get(sysId); sys.children.push(q.id);
  await put([q, a, sys], {id: cid, name: "A photo", lastModified: t0, currNode: a.id});
  return a.id;
}
async function save(step) {
  await post("/log", {step: "save " + step});
  await S(300); beat.max = 0;
  const a = performance.now(), d = await open(), t = d.transaction(["conversations", "messages"], "readonly");
  const conv = await req(t.objectStore("conversations").get(cid));
  const messages = await req(t.objectStore("messages").index("convId").getAll(cid));
  d.close();
  const b = performance.now(), text = JSON.stringify({conv, messages}), c = performance.now();
  const blockRead = beat.max; beat.max = 0;
  const body = new Blob([text], {type: "application/json"});
  let status = 0; try { const r = await fetch("/doc/" + step, {method: "PUT", body}); status = r.status; await r.text(); } catch (e) { status = String(e); }
  const e = performance.now(), blockSend = beat.max;
  const f0 = performance.now(); await new Promise(r => requestAnimationFrame(r)); const frame = performance.now() - f0;
  const out = {step, bytes: body.size, messages: messages.length, readMs: Math.round(b - a), jsonMs: Math.round(c - b),
    sendMs: Math.round(e - c), mbPerS: +(body.size / 1e6 / ((e - c) / 1000)).toFixed(1), status,
    blockRead: Math.round(blockRead), blockSend: Math.round(blockSend), frameMs: Math.round(frame)};
  await post("/result", out); return out;
}
async function run() {
  document.getElementById("go").disabled = true;
  const info = {step: "device", ua: navigator.userAgent, cores: navigator.hardwareConcurrency, screen: [screen.width, screen.height, devicePixelRatio],
    restarted: sessionStorage.getItem("hm4") || null};
  sessionStorage.setItem("hm4", "started");
  await post("/result", info);
  await new Promise(r => { const q = indexedDB.deleteDatabase(DB); q.onsuccess = q.onerror = q.onblocked = r; });
  const small = new Blob([new Uint8Array(4e6)]); let w = performance.now();
  await fetch("/doc/wifi", {method: "PUT", body: small}); w = performance.now() - w;
  await post("/result", {step: "wifi", bytes: 4e6, sendMs: Math.round(w), mbPerS: +(4 / (w / 1000)).toFixed(1)});
  say("Making the first photo…"); await post("/log", {step: "photo 1"});
  const p1 = await photo();
  await put([msg({id: rootId, type: "root", role: "system", content: "", parent: null, children: [sysId]}),
             msg({id: sysId, type: "system", role: "system", content: "You help a family in its kitchen. Answer in a few words.", parent: rootId})],
            {id: cid, name: "A photo", lastModified: t0, currNode: sysId});
  let leaf = await branch(p1, 1);
  say("One photo: saving…"); await save("one photo");
  say("Second photo…"); await post("/log", {step: "photo 2"});
  const p2 = await photo(); leaf = await branch(p2, 2);
  say("Two photos: saving…"); await save("two photos");
  for (let i = 1; i <= 10; i++) {
    const q = msg({id: uid(), type: "text", role: "user", content: "Short message " + i, parent: leaf});
    const a = msg({id: uid(), type: "text", role: "assistant", content: "A short answer.", parent: q.id});
    q.children = [a.id]; const prev = await get(leaf); prev.children.push(q.id);
    await put([prev, q, a], {id: cid, name: "A photo", lastModified: t0, currNode: a.id}); leaf = a.id;
    say("Ten messages after them: " + i + " of 10…"); await save("message " + i);
  }
  say("Third photo…"); await post("/log", {step: "photo 3"});
  const p3 = await photo(); await branch(p3, 3);
  say("Three photos: saving…"); await save("three photos");
  await new Promise(r => { const q = indexedDB.deleteDatabase(DB); q.onsuccess = q.onerror = q.onblocked = r; });
  sessionStorage.removeItem("hm4");
  await post("/result", {step: "done", photoBytes: [p1.bytes, p2.bytes, p3.bytes]});
  say("Done. You can close this tab.");
}
document.getElementById("go").onclick = () => run().catch(e => { post("/result", {step: "error", error: String(e)}); say("Stopped: " + e); });
if (sessionStorage.getItem("hm4")) post("/result", {step: "reloaded", after: sessionStorage.getItem("hm4")});
if (location.search === "?auto") document.getElementById("go").click();
</script></body></html>'''.encode()

RUN = sys.argv[1]
os.makedirs(RUN, exist_ok=True)
lock = threading.Lock()
finished = threading.Event()


def note(kind, o):
    o = dict(o, kind=kind, at=time.strftime('%H:%M:%S'))
    with lock, open(os.path.join(RUN, 'results.jsonl'), 'a') as f:
        f.write(json.dumps(o) + '\n')
    print(json.dumps(o), flush=True)
    if o.get('step') in ('done', 'error'):
        finished.set()


class H(BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def answer(self, code, body=b'', kind='application/json'):
        self.send_response(code)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)

    def body(self):
        n, left, t = 0, int(self.headers.get('Content-Length') or 0), time.time()
        while left:
            b = self.rfile.read(min(left, 1 << 20))
            if not b:
                break
            n += len(b)
            left -= len(b)
        return n, round((time.time() - t) * 1000)

    def do_GET(self):
        self.answer(200, PAGE, 'text/html; charset=utf-8') if self.path.split('?')[0] == '/' else self.answer(404)

    def do_PUT(self):
        n, ms = self.body()
        if self.path.startswith('/doc/'):
            note('received', {'path': self.path, 'bytes': n, 'readMs': ms})
        self.answer(200, json.dumps({'bytes': n}).encode())

    def do_POST(self):
        n = int(self.headers.get('Content-Length') or 0)
        if n > 65536:
            return self.answer(413)
        o = json.loads(self.rfile.read(n) or b'{}')
        note({'/result': 'result', '/log': 'log'}.get(self.path, 'other'), o)
        self.answer(204)


def address():
    """The Mac's address on its own network (en0, else en1): the route a socket would pick can be a tunnel's."""
    for i in ('en0', 'en1'):
        a = subprocess.run(['/usr/sbin/ipconfig', 'getifaddr', i], capture_output=True, text=True).stdout.strip()
        if a:
            return a
    return '<this Mac>'


srv = ThreadingHTTPServer(('0.0.0.0', 8460), H)
threading.Thread(target=srv.serve_forever, daemon=True).start()
print('open on the iPhone, in Safari, on the home Wi-Fi:  http://%s:8460' % address(), flush=True)
finished.wait(int(os.environ.get('HM4_WAIT', '3600')))
srv.shutdown()
rows = [json.loads(l) for l in open(os.path.join(RUN, 'results.jsonl'))] if os.path.exists(
    os.path.join(RUN, 'results.jsonl')) else []
with open(os.path.join(RUN, 'report.txt'), 'w') as f:
    for r in rows:
        if r['kind'] == 'result':
            f.write(json.dumps({k: v for k, v in r.items() if k not in ('kind', 'at')}) + '\n')
print(open(os.path.join(RUN, 'report.txt')).read())
