#!/usr/bin/python3 -I
"""HM2 of docs/plans/history.md, as corrected (M-3 to M-9): a device that already holds b12359's service worker.

    /usr/bin/python3 -I scripts/history/hm2.py mac|app|safari RUN [cold|front|front-killed ...]
    /usr/bin/python3 -I scripts/history/hm2.py keeps RUN

mac: macOS's WebKit (the harness, a persistent store of its own), through the committed front door's HTTPS listener.
app: the harness in the simulator, its web view configured as the phone app's (a store by identifier, no app-bound
     domains); step 0 first: whether there is a worker at all.
safari: the simulator's MobileSafari, through the door's loopback listener (a secure context on 127.0.0.1), opened
     with `xcrun simctl openurl` and counted from the stub's log of requests.
keeps: M-8's confirming request, with no front door (it answers nothing under /auster/v1/history): which of the
     history paths, /v1 and /props the worker keeps.

The device first runs the unmodified page twice, so that its worker holds the page. Then the Mac's change is served
together (M-4): `/` with the script's line, and sw.js with the one revision beside `./` replaced. Openings of one kind
are counted until the device runs the page with the line (at most four). Kinds: cold (the app or browser ended, then
opened), front (sent behind and brought back, its web process alive), front after its web process was ended behind.
"""
import json, os, re, subprocess, sys, time, uuid

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hmlib
import hmsim

SAFARI = 'com.apple.mobilesafari'
OTHER = 'com.apple.Preferences'
TRIES = 4

HISTORY = 'try { webkit.messageHandlers.hm.postMessage(JSON.stringify({w: "new-page"})); } catch (e) {}\n'
STATE = '''const r = "serviceWorker" in navigator ? await navigator.serviceWorker.getRegistrations() : null;
return {sw: "serviceWorker" in navigator, regs: r ? r.map(x => ({active: !!x.active, waiting: !!x.waiting, installing: !!x.installing})) : null,
  controlled: !!(navigator.serviceWorker && navigator.serviceWorker.controller), newPage: !!document.querySelector('script[src="/_app/hm/history.js"]'),
  prompt: (txt(document.body).match(/Update available[^]{0,40}/) || [""])[0]};'''


def new_sw():
    raw = open(os.path.join(hmlib.PAGE, 'raw', 'sw.js')).read()
    old = re.search(r'\{url:"\./",revision:"([0-9a-f]+)"\}', raw)
    return raw.replace(old.group(0), '{url:"./",revision:"%s"}' % ('0' * 31 + '1')), old.group(1)


def change(st, on):
    """The Mac's change, both halves together, or the unmodified page."""
    if on:
        st.set('inject', '<script src="/_app/hm/history.js"></script>')
        st.set('sw', new_sw()[0])
    else:
        st.set('inject', None)
        st.set('sw', None)


class HarnessPlace:
    def __init__(self, kind, mac, run, person):
        self.kind, self.mac, self.run, self.person = kind, mac, run, person
        self.store = str(uuid.uuid4())
        self.n = 0
        self.h = None

    def start(self, url):
        self.n += 1
        io = os.path.join(self.run, 'io-%s-%d' % (self.store[:8], self.n))
        if self.kind == 'mac':
            self.h = hmlib.Mac(io, self.store, url, self.mac)
        else:
            self.h = hmsim.Phone(io, self.store, url, self.mac, fresh=(self.n == 1))
        self.h.wait_js('!!document.querySelector(".cm-content")', timeout=60, drive=False)
        time.sleep(3)

    def state(self):
        return self.h.js(STATE, timeout=60)

    def opening(self, how):
        if how == 'cold':
            self.h.kill()
            self.start(self.mac.url)
        elif self.kind == 'mac':
            self.h.cmd('hide')
            time.sleep(2)
            if how == 'front-killed':
                pid = self.h.cmd('webpid').get('value')
                subprocess.run(['kill', '-9', str(pid)])
                time.sleep(2)
            self.h.cmd('show')
            time.sleep(5)
        else:
            pid = self.h.cmd('webpid').get('value')
            hmsim.run('xcrun', 'simctl', 'launch', self.h.u, OTHER)
            time.sleep(3)
            if how == 'front-killed':
                subprocess.run(['kill', '-9', str(pid)])
                time.sleep(2)
            hmsim.run('xcrun', 'simctl', 'launch', self.h.u, hmsim.ID)
            time.sleep(6)
        return self.state()

    def stop(self):
        if self.h:
            try:
                self.h.cmd('quit', timeout=5)
            except Exception:
                pass
            self.h.kill()


def harness_place(kind, run):
    mac = hmlib.TestMac(run)
    st = mac.stub
    os.makedirs(os.path.join(st.dir, 'hm'), exist_ok=True)
    open(os.path.join(st.dir, 'hm', 'history.js'), 'w').write(HISTORY)
    person = mac.account('Test person')
    res = {'place': kind, 'kinds': {}}
    try:
        for how in KINDS:
            change(st, False)
            P = HarnessPlace(kind, mac, run, person)
            try:
                P.start(mac.code(person))
                first = P.state()
                P.opening('cold')
                held = P.state()
                if how == 'cold' and kind == 'app':
                    res['step0'] = {'first': first, 'second': held}
                    print('step 0', first, held, flush=True)
                change(st, True)
                since = st.last()
                seq = []
                for i in range(TRIES):
                    s = P.opening(how)
                    seq.append(s)
                    print(kind, how, i + 1, s, flush=True)
                    if s['newPage']:
                        break
                k = {'held': held, 'openings': seq, 'until_new': next((i + 1 for i, s in enumerate(seq) if s['newPage']), None),
                     'requests': [r[1:3] for r in st.requests(since) if r[2] in ('/', '/sw.js', '/_app/hm/history.js')]}
                if how == 'front' and not seq[-1]['newPage']:
                    k['prompt'] = prompt(P)
                res['kinds'][how] = k
            finally:
                P.stop()
    finally:
        json.dump(res, open(os.path.join(run, 'hm2.json'), 'w'), indent=1)
        mac.stop()


def prompt(P):
    """M-5: the old page left open past its update check (every 60 s); its prompt, and a tap on it while text is typed."""
    end = time.time() + 75
    s = P.state()
    while time.time() < end and not s['prompt']:
        time.sleep(5)
        s = P.state()
    out = {'shown_after_s': round(75 - (end - time.time())), 'state': s}
    if s['prompt']:
        out['words'] = P.h.js('const e = $$("*").find(e => e.children.length < 8 && /Update available/.test(txt(e)) && /Reload/.test(txt(e))); return e ? txt(e) : null;')
        P.h.js('const c = $$(".cm-content").pop(); c.focus(); document.execCommand("insertText", false, "Half a sentence typed"); return 1;')
        P.h.js('$$("button").find(b => txt(b) === "Reload").click(); return 1;')
        time.sleep(6)
        out['after_tap'] = P.state()
        out['typed_after_tap'] = P.h.js('return txt($$(".cm-content").pop());')
    return out


def safari(run):
    """Each kind on a front door of its own, so that its origin (the loopback listener's port) is new to Safari."""
    u = hmsim.boot()
    res = {'place': 'safari', 'kinds': {}}
    try:
        for how in ('cold', 'front'):
            mac = hmlib.TestMac(os.path.join(run, how))
            st = mac.stub
            try:
                os.makedirs(os.path.join(st.dir, 'hm'), exist_ok=True)
                open(os.path.join(st.dir, 'hm', 'history.js'), 'w').write(HISTORY)
                person = mac.account('Test person')

                def wanted(since):
                    return [r[1:3] for r in st.requests(since) if r[2] in ('/', '/sw.js', '/_app/hm/history.js')]

                def opening():
                    if how == 'cold':
                        subprocess.run(['xcrun', 'simctl', 'terminate', u, SAFARI], capture_output=True)
                        time.sleep(1)
                        hmsim.run('xcrun', 'simctl', 'openurl', u, mac.local)
                    else:
                        hmsim.run('xcrun', 'simctl', 'launch', u, OTHER)
                        time.sleep(3)
                        hmsim.run('xcrun', 'simctl', 'launch', u, SAFARI)
                    time.sleep(8)

                change(st, False)
                subprocess.run(['xcrun', 'simctl', 'terminate', u, SAFARI], capture_output=True)
                since0 = st.last()
                hmsim.run('xcrun', 'simctl', 'openurl', u, mac.code(person, loopback=True))
                time.sleep(10)
                subprocess.run(['xcrun', 'simctl', 'terminate', u, SAFARI], capture_output=True)
                hmsim.run('xcrun', 'simctl', 'openurl', u, mac.local)
                time.sleep(8)
                held = wanted(since0)
                change(st, True)
                seq = []
                for i in range(TRIES):
                    since = st.last()
                    opening()
                    got = wanted(since)
                    seq.append(got)
                    print('safari', how, i + 1, got, flush=True)
                    if any(p == '/_app/hm/history.js' for _, p in got):
                        break
                res['kinds'][how] = {'held': held, 'openings': seq,
                                     'until_new': next((i + 1 for i, g in enumerate(seq) if any(p == '/_app/hm/history.js' for _, p in g)), None)}
            finally:
                mac.stop()
    finally:
        subprocess.run(['xcrun', 'simctl', 'terminate', u, SAFARI], capture_output=True)
        json.dump(res, open(os.path.join(run, 'hm2.json'), 'w'), indent=1)


def keeps(run):
    """M-8: with no front door, the history paths fetched by the page's own world, then what the worker's caches hold."""
    os.makedirs(run, exist_ok=True)
    st = hmlib.Stub(os.path.join(run, 'stub'))
    st.set('history.js', HISTORY)
    url = 'http://127.0.0.1:%d/' % st.port
    h = hmlib.Mac(os.path.join(run, 'io'), str(uuid.uuid4()), url)
    try:
        h.wait_js('!!document.querySelector(".cm-content")', timeout=60, drive=False)
        time.sleep(3)
        h.cmd('reload', timeout=60)
        time.sleep(3)
        r = h.js('''const ctl = !!navigator.serviceWorker.controller;
for (const p of ["/auster/v1/history.js", "/auster/v1/history/abc", "/v1/models", "/props"]) await (await fetch(p)).text();
await say("A question"); await answered(); await S(1500);
const kept = []; for (const k of await caches.keys()) { const c = await caches.open(k); for (const q of await c.keys()) kept.push(k + " " + new URL(q.url).pathname); }
return {controlled: ctl, caches: await caches.keys(), entries: kept.length, auster: kept.filter(x => x.includes("/auster/")), v1: kept.filter(x => / \\/(v1|props|health|models|tools|slots)/.test(x))};''', timeout=120)
        r['precache_auster'] = len(re.findall(r'url:"[^"]*auster', open(os.path.join(hmlib.PAGE, 'raw', 'sw.js')).read()))
        r['precache_entries'] = len(re.findall(r'\{url:"', open(os.path.join(hmlib.PAGE, 'raw', 'sw.js')).read()))
        print(json.dumps(r, indent=1))
        json.dump(r, open(os.path.join(run, 'hm2-keeps.json'), 'w'), indent=1)
    finally:
        try:
            h.cmd('quit', timeout=5)
        except Exception:
            pass
        h.kill()
        st.stop()


if __name__ == '__main__':
    what, run = sys.argv[1], sys.argv[2]
    KINDS = sys.argv[3:] or ('cold', 'front', 'front-killed')
    os.makedirs(run, exist_ok=True)
    if what in ('mac', 'app'):
        harness_place(what, run)
    elif what == 'safari':
        safari(run)
    else:
        keeps(run)
