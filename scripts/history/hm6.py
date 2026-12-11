#!/usr/bin/python3 -I
"""HM6 of docs/plans/history.md (HD16): whether the front door's own sw.js, which takes the page's worker and its
copies away, itself shows the page's "Update available" prompt or loads the page again; either loses typed text.

    /usr/bin/python3 -I scripts/history/hm6.py mac|safari|app VARIANT RUN [short]

mac: macOS's WebKit (the harness, a persistent store of its own), through the committed front door's HTTPS listener.
safari: the simulator's MobileSafari (HM_SIM=ipad), through the door's loopback listener, opened with `xcrun simctl
     openurl`. app: the harness in the simulator, its web view configured as the phone app's (it has no worker).
VARIANT is a key of VARIANTS: the text the door would answer for sw.js.

The page is instrumented the same way in every place, since no tool reads Safari's page: `/` carries, from its first
load, `<script src="/_app/hm/probe.js?g=N">` straight after <head>, N changed whenever `/` is meant to change. So the
worker's own copy of `/` carries it too, and the page's g tells which `/` it runs: the worker's copy or the Mac's. The
probe (PROBE) reports the page's state every 3 s by GET /_app/hm/r.js?d=<JSON>, which the stub logs, and runs what
the driver puts in /_app/hm/cmd.js (drive.js's helpers, then a body), once, reporting its value the same way.

Steps, each variant on a new origin (a front door of its own) or a new store:
1. The starting state: the unmodified page twice, so that b12359's worker holds it and controls the page; two
   conversations, one with a picture; text typed in the message box, not sent.
2. The variant served as sw.js, and `/` changed (g=2). Watched for 135 s, past two of the page's checks (every 60 s).
3. The open page used: a message sent, the other conversation opened, the picture opened.
4. A cold opening: `/` from the Mac (g=2, and GET / in the stub's log), or the worker's copy (g=1).
5. Registrations and caches after one cold opening and after three; WebKit's own record of registrations; then the
   page loaded again in place, and a fourth cold opening.
6. An engine update: `/` changed again (g=3) with the page open, watched 70 s, then a cold opening.
7. The Mac out of reach: the front door stopped, then a cold opening (a screenshot in Safari).
short: steps 1 and 2, one cold opening with WebKit's record, then step 7 while that record stands.
"""
import json, os, subprocess, sys, time, urllib.parse, uuid

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hmlib
import hmsim

SAFARI = 'com.apple.mobilesafari'

VARIANTS = {
    # A: takes over at once and removes itself. No clients.claim, no navigation of clients.
    'A': '''self.addEventListener("install", () => self.skipWaiting());
self.addEventListener("activate", e => e.waitUntil((async () => {
  for (const k of await caches.keys()) await caches.delete(k);
  await self.registration.unregister();
})()));
''',
    # B: never installs. Its unregister is not awaited: install runs inside the registration's job, and the
    # unregister job waits behind it.
    'B': '''self.addEventListener("install", e => e.waitUntil((async () => {
  for (const k of await caches.keys()) await caches.delete(k);
  self.registration.unregister();
  throw new Error("no worker");
})()));
''',
    # Bw: B with its unregister awaited, to see whether install then waits on it.
    'Bw': '''self.addEventListener("install", e => e.waitUntil((async () => {
  for (const k of await caches.keys()) await caches.delete(k);
  await self.registration.unregister();
  throw new Error("no worker");
})()));
''',
    # C: no fetch handler, never caches, never takes control; stays registered.
    'C': '''self.addEventListener("install", () => {});
''',
}

PROBE = r'''(() => {
  const g = document.currentScript ? new URL(document.currentScript.src).searchParams.get("g") : "?";
  const L = Math.random().toString(36).slice(2, 8), t0 = Date.now();
  let seq = 0;
  const txt = e => ((e && e.innerText) || "").trim().replace(/\s+/g, " ");
  const send = o => { o.L = L; o.g = g; o.s = ++seq; o.at = Date.now() - t0;
    fetch("/_app/hm/r.js?d=" + encodeURIComponent(JSON.stringify(o)), {cache: "no-store"}).catch(() => {}); };
  const nav = (performance.getEntriesByType("navigation")[0] || {});
  send({k: "load", nav: nav.type, worker: nav.workerStart > 0, sw: "serviceWorker" in navigator,
        ctl: !!(navigator.serviceWorker && navigator.serviceWorker.controller)});
  if (navigator.serviceWorker) navigator.serviceWorker.addEventListener("controllerchange", () =>
    send({k: "controllerchange", ctl: !!navigator.serviceWorker.controller}));
  addEventListener("pagehide", () => send({k: "pagehide"}));
  const state = async () => {
    const o = {k: "state", vis: document.visibilityState};
    if (navigator.serviceWorker) {
      o.ctl = !!navigator.serviceWorker.controller;
      o.regs = (await navigator.serviceWorker.getRegistrations()).map(r =>
        [r.active ? r.active.state : "-", r.waiting ? "waiting" : "-", r.installing ? "installing" : "-"]);
    }
    try { o.caches = await caches.keys(); } catch (e) { o.caches = "error " + e.name; }
    const b = document.body ? txt(document.body) : "";
    o.prompt = /Update available/.test(b);
    o.offline = (b.match(/[^.]{0,40}offline[^.]{0,40}/i) || [""])[0];
    const box = [...document.querySelectorAll(".cm-content")].pop();
    o.typed = box ? txt(box) : null;
    o.hash = location.hash;
    return o;
  };
  setInterval(async () => { try { send(await state()); } catch (e) { send({k: "error", e: String(e)}); } }, 3000);
  setInterval(async () => {
    try {
      const t = await (await fetch("/_app/hm/cmd.js", {cache: "no-store"})).text();
      const m = t.match(/^\/\/id (\d+)/);
      if (!m || +m[1] <= +(localStorage.getItem("hm6.done") || 0) || window.__hmBusy) return;
      window.__hmBusy = true; localStorage.setItem("hm6.done", m[1]);
      try { send({k: "cmd", id: +m[1], v: await new (Object.getPrototypeOf(async function () {}).constructor)(t)()}); }
      catch (e) { send({k: "cmd", id: +m[1], error: String(e)}); }
      window.__hmBusy = false;
    } catch (e) {}
  }, 1500);
})();
'''

PNG = '''const cv = document.createElement("canvas"); cv.width = 64; cv.height = 64; const g2 = cv.getContext("2d");
const im = g2.createImageData(64, 64); for (let i = 0; i < im.data.length; i++) im.data[i] = (i * 2654435761 >>> 13) & 255; g2.putImageData(im, 0, 0);
const blob = await new Promise(r => cv.toBlob(r, "image/png"));
const inp = $$("input[type=file]")[0]; const dt = new DataTransfer(); dt.items.add(new File([blob], "small.png", {type: "image/png"}));
inp.files = dt.files; inp.dispatchEvent(new Event("change", {bubbles: true})); await until(() => txt(document.body).includes("small.png"), 15000); await S(800);'''

MAKE = '''await navOpen(); btn("New chat").click(); await S(500); await say("First conversation"); await answered(); await S(500);
const a = location.hash.split("/").pop();
btn("New chat").click(); await S(500); ''' + PNG + ''' await say("With a picture"); await answered(); await S(500);
return {a, b: location.hash.split("/").pop(), rows: rows().length};'''

TYPED = 'Half a sentence typed'
TYPE = '''const c = $$(".cm-content").pop(); c.focus(); document.execCommand("selectAll"); document.execCommand("insertText", false, %s);
await S(300); return {typed: txt(c), focused: document.activeElement === c || c.contains(document.activeElement)};''' % json.dumps(TYPED)

USE = '''const out = {typed: txt($$(".cm-content").pop())};
const before = $$("[data-conversation-row]").length;
await say("After the caches went"); out.answered = !!(await answered(30000)); await S(800);
await navOpen();
row(%(a)s).click(); await S(1500);
out.other = location.hash.endsWith(%(a)s) && txt(document.body).includes("First conversation");
await navOpen(); row(%(b)s).click(); await S(1500);
const im = $$("img").find(i => i.src.startsWith("data:") || i.src.startsWith("blob:"));
out.picture = im ? im.naturalWidth : null;
if (im) { im.click(); await S(1500); const d = dlg(); out.opened = d ? $$("img", d).map(i => i.naturalWidth) : null; await esc(); }
return out;'''

STATE = '''const out = {ctl: !!(navigator.serviceWorker && navigator.serviceWorker.controller), regs: null, caches: {}};
if (navigator.serviceWorker) out.regs = (await navigator.serviceWorker.getRegistrations()).map(r => ({scope: r.scope,
  active: r.active ? r.active.state : null, waiting: !!r.waiting, installing: !!r.installing}));
if (typeof caches !== "undefined") for (const k of await caches.keys()) out.caches[k] = (await (await caches.open(k)).keys()).length;
const b = txt(document.body); out.prompt = /Update available/.test(b); out.offline = (b.match(/[^.]{0,40}offline[^.]{0,40}/i) || [""])[0];
return out;'''


class Probe:
    """The stub's side of the probe: the scripts it serves, the commands put for it, its reports read back."""

    def __init__(self, st):
        self.st = st
        self.n = 0
        hm = os.path.join(st.dir, 'hm')
        os.makedirs(hm, exist_ok=True)
        open(os.path.join(hm, 'probe.js'), 'w').write(PROBE)
        open(os.path.join(hm, 'r.js'), 'w').write('')
        self.put('//id 0\n')
        self.gen(1)

    def put(self, text):
        p = os.path.join(self.st.dir, 'hm', 'cmd.js')
        open(p + '.t', 'w').write(text)
        os.rename(p + '.t', p)

    def gen(self, g):
        self.g = g
        self.st.set('inject', '<script src="/_app/hm/probe.js?g=%d"></script>' % g)

    def reports(self, since=0):
        out = []
        r = os.path.join(self.st.dir, 'req')
        for n, m, p, q in self.st.requests(since):
            if p == '/_app/hm/r.js' and q.startswith('d='):
                try:
                    d = json.loads(urllib.parse.unquote(q[2:]))
                except ValueError:
                    continue
                d['n'] = n
                d['t'] = os.path.getmtime(os.path.join(r, '%04d' % n))
                out.append(d)
        return out

    def requests(self, since=0):
        """The requests that are not the probe's own: (n, time, method, path)."""
        r = os.path.join(self.st.dir, 'req')
        return [(n, os.path.getmtime(os.path.join(r, '%04d' % n)), m, p) for n, m, p, q in self.st.requests(since)
                if not p.startswith('/_app/hm/')]

    def cmd(self, body, timeout=90):
        self.n += 1
        since = self.st.last()
        self.put('//id %d\n%s\nreturn await (async () => {\n%s\n})();\n' % (self.n, hmlib.DRIVE, body))
        end = time.time() + timeout
        while time.time() < end:
            for d in self.reports(since):
                if d.get('k') == 'cmd' and d.get('id') == self.n:
                    if 'error' in d:
                        raise RuntimeError(d['error'])
                    return d.get('v')
            time.sleep(0.5)
        raise TimeoutError('the probe ran no command %d in %d s' % (self.n, timeout))

    def wait_page(self, since, g=None, timeout=60):
        """Until a page that loaded after `since` reports its state (of `/` g, if given); that report."""
        end = time.time() + timeout
        while time.time() < end:
            for d in reversed(self.reports(since)):
                if d.get('k') == 'state' and d.get('vis') == 'visible' and (g is None or d.get('g') == str(g)):
                    return d
            time.sleep(0.5)
        return None


class Harnessed:
    """The page in the harness (mac or app): opened by starting it, a cold opening is the app killed and started."""

    def __init__(self, kind, mac, run):
        self.kind, self.mac, self.run = kind, mac, run
        self.store = str(uuid.uuid4())
        self.k = 0
        self.h = None

    def open(self, url):
        self.k += 1
        io = os.path.join(self.run, 'io-%d' % self.k)
        if self.kind == 'mac':
            self.h = hmlib.Mac(io, self.store, url, self.mac)
        else:
            self.h = hmsim.Phone(io, self.store, url, self.mac, fresh=(self.k == 1))

    def cold(self):
        self.h.kill()
        self.open(self.mac.url)

    def stop(self):
        if self.h:
            try:
                self.h.cmd('quit', timeout=5)
            except Exception:
                pass
            self.h.kill()

    def shot(self, name):
        if self.kind == 'app':
            subprocess.run(['xcrun', 'simctl', 'io', self.h.u, 'screenshot', os.path.join(self.run, name + '.png')],
                           capture_output=True)


class Safari:
    def __init__(self, mac, run):
        self.mac, self.run = mac, run
        self.u = hmsim.boot()
        subprocess.run(['xcrun', 'simctl', 'terminate', self.u, SAFARI], capture_output=True)

    def open(self, url):
        hmsim.run('xcrun', 'simctl', 'openurl', self.u, url)

    def cold(self):
        subprocess.run(['xcrun', 'simctl', 'terminate', self.u, SAFARI], capture_output=True)
        time.sleep(1)
        self.open(self.mac.local)

    def stop(self):
        subprocess.run(['xcrun', 'simctl', 'terminate', self.u, SAFARI], capture_output=True)

    def shot(self, name):
        subprocess.run(['xcrun', 'simctl', 'io', self.u, 'screenshot', os.path.join(self.run, name + '.png')],
                       capture_output=True)


def summary(P, since, t0):
    """What the reports after `since` say: each page instance (L), its g, when it first showed the prompt, what was
    typed at its last report, its controller changes; and the requests for /, sw.js."""
    rs = P.reports(since)
    pages = {}
    for d in rs:
        p = pages.setdefault(d['L'], {'g': d['g'], 'first': round(d['t'] - t0, 1), 'prompt_at': None, 'events': []})
        p['last'] = round(d['t'] - t0, 1)
        if d['k'] == 'state':
            p['typed'] = d.get('typed')
            p['ctl'] = d.get('ctl')
            p['regs'] = d.get('regs')
            p['caches'] = d.get('caches')
            p['vis'] = d.get('vis')
            if d.get('offline'):
                p['offline'] = d['offline']
            if d.get('prompt') and p['prompt_at'] is None:
                p['prompt_at'] = round(d['t'] - t0, 1)
        elif d['k'] == 'load':
            p['events'].append([round(d['t'] - t0, 1), 'load', d.get('nav'), 'controlled' if d.get('ctl') else '-',
                                'by a worker' if d.get('worker') else '-'])
        elif d['k'] in ('controllerchange', 'pagehide'):
            p['events'].append([round(d['t'] - t0, 1), d['k']])
    req = [[round(t - t0, 1), m, p] for n, t, m, p in P.requests(since) if p in ('/', '/sw.js')]
    return {'pages': pages, 'requests': req}


def records(where, dev, mac):
    """WebKit's own store of registrations for this run's origin: each record's origin and scope, and the sizes of
    the scripts kept beside it. On the Mac, the harness's store; in Safari, under the simulator device's data."""
    if where == 'mac':
        root = os.path.expanduser('~/Library/WebKit/local.auster.hm.mac/WebsiteDataStore/' + dev.store)
    elif where == 'safari':
        root = hmsim.run('xcrun', 'simctl', 'getenv', dev.u, 'HOME')
    else:
        return None
    port = str(mac.loopback if where == 'safari' else mac.https)
    out = []
    for d, _, fs in os.walk(root):
        for f in fs:
            if f.startswith('ServiceWorkerRegistrations') and f.endswith('.sqlite3'):
                q = subprocess.run(['/usr/bin/sqlite3', '-readonly', os.path.join(d, f),
                                    'select key from Records'], capture_output=True, text=True).stdout.split()
                q = [k for k in q if port in k]
                if q:
                    sizes = []
                    for d2, _, fs2 in os.walk(os.path.join(d, 'Scripts')):
                        sizes += [os.path.getsize(os.path.join(d2, x)) for x in fs2 if x != 'salt']
                    out.append({'records': len(q), 'scripts': sorted(sizes)})
    return out


def main(where, variant, run, short=False):
    os.makedirs(run, exist_ok=True)
    mac = hmlib.TestMac(run)
    st = mac.stub
    P = Probe(st)
    person = mac.account('Test person')
    dev = Safari(mac, run) if where == 'safari' else Harnessed(where, mac, run)
    res = {'place': where, 'variant': variant, 'sw': VARIANTS[variant]}

    def log(k, v):
        res[k] = v
        print(k, json.dumps(v)[:600], flush=True)
        json.dump(res, open(os.path.join(run, 'hm6.json'), 'w'), indent=1)

    try:
        # 1. The starting state.
        s0 = st.last()
        dev.open(mac.code(person, loopback=(where == 'safari')))
        first = P.wait_page(s0, timeout=90)
        time.sleep(5)
        s1 = st.last()
        dev.cold()
        held = P.wait_page(s1, timeout=90)
        time.sleep(3)
        log('start', {'first': first, 'held': held, 'state': P.cmd(STATE)})
        log('made', P.cmd(MAKE, timeout=120))
        log('typed', P.cmd(TYPE))
        time.sleep(4)

        # 2. The variant served, `/` changed; two of the page's checks.
        s2 = st.last()
        t0 = time.time()
        st.set('sw', VARIANTS[variant])
        P.gen(2)
        time.sleep(70)
        dev.shot('wait-70s')
        time.sleep(65)
        dev.shot('wait-135s')
        log('served', summary(P, s2, t0))

        log('state_open', P.cmd(STATE))
        if short:
            s = st.last()
            t = time.time()
            dev.cold()
            page = P.wait_page(s, timeout=90)
            time.sleep(8)
            log('cold1', {'page': page, 'state': P.cmd(STATE), 'seen': summary(P, s, t),
                          'records': records(where, dev, mac)})
            mac.proc.terminate()
            mac.proc.wait()
            dev.cold()
            time.sleep(12)
            dev.shot('out-of-reach')
            log('out_of_reach', {'log': [l for l in dev.h.log() if 'failed' in l or 'loaded' in l][-4:]}
                if where != 'safari' else {})
            return

        # 3. The open page used, its caches gone from under it.
        s3 = st.last()
        use = P.cmd(USE % {'a': json.dumps(res['made']['a']), 'b': json.dumps(res['made']['b'])}, timeout=120)
        use['chat_requests'] = sum(1 for r in P.requests(s3) if r[3] == '/v1/chat/completions')
        use['fetched'] = sorted(set(r[3] for r in P.requests(s3) if r[3].startswith('/_app/')))
        log('use', use)

        # 4 and 5. Cold openings.
        for i in (1, 2, 3):
            s = st.last()
            t = time.time()
            dev.cold()
            page = P.wait_page(s, timeout=90)
            time.sleep(8)
            log('cold%d' % i, {'page': page, 'state': P.cmd(STATE), 'seen': summary(P, s, t)})

        log('records3', records(where, dev, mac))

        # 5b. The page loaded again in place (its process kept), then a cold opening.
        s = st.last()
        t = time.time()
        P.cmd('setTimeout(() => location.reload(), 300); return 1;')
        time.sleep(2)
        page = P.wait_page(st.last(), timeout=60)
        time.sleep(5)
        log('in_place', {'page': page, 'state': P.cmd(STATE), 'seen': summary(P, s, t)})
        s = st.last()
        t = time.time()
        dev.cold()
        page = P.wait_page(s, timeout=90)
        time.sleep(5)
        log('cold4', {'page': page, 'state': P.cmd(STATE), 'seen': summary(P, s, t), 'records': records(where, dev, mac)})

        # 6. An engine update: `/` changed again with the page open.
        s6 = st.last()
        t6 = time.time()
        P.gen(3)
        time.sleep(70)
        log('update_open', summary(P, s6, t6))
        s = st.last()
        dev.cold()
        page = P.wait_page(s, timeout=90)
        time.sleep(5)
        log('update_cold', {'page': page, 'seen': summary(P, s, time.time())})

        # 7. The Mac out of reach.
        mac.proc.terminate()
        mac.proc.wait()
        dev.cold()
        time.sleep(12)
        dev.shot('out-of-reach')
        out = {}
        if where != 'safari':
            out['log'] = [l for l in dev.h.log() if 'failed' in l or 'loaded' in l][-4:]
        log('out_of_reach', out)
    finally:
        dev.stop()
        mac.stop()
        json.dump(res, open(os.path.join(run, 'hm6.json'), 'w'), indent=1)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:] == ['short'])
