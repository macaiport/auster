# The photos plan's measurements PH3a and PH3b (docs/plans/photos.md, section 11): what ph3a.py and ph3b.py share.
# Development Mac only. The test engine runs beside the household's, on 127.0.0.1 at a port of its own, and never
# touches the household's data root; everything a run makes is in its folder under
# ~/Library/Developer/Auster/phase-1/runs/, and what holds a key is deleted when the run ends.
#
#   Engine(RUN)    order 2's build of the repo's registry.tsv with its vision part, started as the engine job starts it
#                  (common/auster-engine, step 8): every file named by its sha256 in a store of links, the three-key UI
#                  config written by the job's own JavaScript, a key file of its own; one person at 8,192 tokens
#   StandIn(RUN)   in Engine's place, the suite's stub engine: no model, nothing on the GPU
#   Proxy(RUN, N)  scripts/photos/proxy.py in front of a port
#   Browser(RUN)   a headless Chromium with a profile made for the run (PH_BROWSER, else the newest
#                  chrome-headless-shell Playwright keeps in ~/Library/Caches), driven over its DevTools pipe; it
#                  resolves no name but 127.0.0.1 and the test front door's, so nothing leaves the Mac
#   WebKit(RUN)    Playwright's WebKit (PH_WEBKIT, else the newest pw_run.sh in the same cache), headless, the engine
#                  the iPhone and iPad app uses; a context kept in memory, a home of its own in the run folder, and
#                  Nowhere as its proxy for every address but 127.0.0.1. Its tab has the Chromium tab's methods
import fcntl, glob, hashlib, json, os, shutil, socket, struct, subprocess, threading, time, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
WS = os.path.expanduser('~/Library/Developer/Auster/phase-1')
BIN = os.path.join(WS, 'engine', 'llama-b12359', 'llama-server')
VISION = os.path.join(WS, 'store', 'mmproj-F16-Magistral-Small-2509.gguf')
VISION_SHA = '88a9f83a'  # first and last characters, from section 2 of the plan
VISION_END = '090eb2'


def sha256(path):
    h = hashlib.sha256()
    with open(path, 'rb') as f:
        for b in iter(lambda: f.read(1 << 22), b''):
            h.update(b)
    return h.hexdigest()


def order2():
    """Order 2 of the household recipe's last order line, from the repo's registry.tsv."""
    lines = [l.rstrip('\n').split('\t') for l in open(os.path.join(REPO, 'registry.tsv')) if not l.startswith('#')]
    order = [l for l in lines if l[0] == 'order'][-1]
    build = [l for l in lines if l[0] == 'build' and l[1] == order[3]][0]
    model = [l for l in lines if l[0] == 'model' and l[1] == build[3]][0]
    return {'build': build[1], 'model_sha': model[6], 'model_file': model[4], 'model_size': int(model[5]),
            'template': build[4], 'system': build[5], 'temp': build[11], 'top_p': build[12]}


def free_port():
    s = socket.socket()
    s.bind(('127.0.0.1', 0))
    p = s.getsockname()[1]
    s.close()
    return p


def wait(f, secs, what):
    end = time.time() + secs
    while time.time() < end:
        v = f()
        if v:
            return v
        time.sleep(0.2)
    raise RuntimeError('timed out: ' + what)


class Engine:
    """KEY, when given, is the key file the engine takes (the test front door's engine.keys); otherwise one is made."""

    def __init__(self, run, key=None, ctx=8192, people=1):
        b = order2()
        self.run, self.build = run, b['build']
        st = os.path.join(run, 'store')
        os.makedirs(st)
        model = os.path.join(WS, 'store', b['model_file'])
        if os.path.getsize(model) != b['model_size']:
            raise RuntimeError('the model in the workspace is not the size the registry names')
        vsha = sha256(VISION)
        if not (vsha.startswith(VISION_SHA) and vsha.endswith(VISION_END)):
            raise RuntimeError('the vision part in the workspace is not the one the plan measured')
        assets = {sha256(p): p for p in glob.glob(os.path.join(REPO, 'assets', '*')) if os.path.isfile(p)}
        for sha, src in ((b['model_sha'], model), (vsha, VISION), (b['template'], assets[b['template']]),
                         (b['system'], assets[b['system']])):
            os.symlink(src, os.path.join(st, sha))
        self.key, self.own_key = key or os.path.join(run, 'engine.keys'), not key
        if self.own_key:
            with os.fdopen(os.open(self.key, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'w') as f:
                f.write(os.urandom(16).hex() + '\n')
        ui = os.path.join(run, 'ui-config.json')
        js = ('function run(a) { var d = $.NSData.dataWithContentsOfFile(a[0]); if (d.isNil()) return "";'
              ' var s = $.NSString.alloc.initWithDataEncoding(d, $.NSUTF8StringEncoding); if (s.isNil()) return "";'
              ' return JSON.stringify({ systemMessage: ObjC.unwrap(s), customJson: "{\\"tools\\":[]}", maxImageMPixels: 1 }); }')
        out = subprocess.run(['osascript', '-l', 'JavaScript', '-e', js, os.path.join(st, b['system'])],
                             capture_output=True, check=True).stdout
        open(ui, 'wb').write(out.rstrip(b'\n'))
        self.port = free_port()
        self.log = open(os.path.join(run, 'engine.log'), 'ab')
        args = [BIN, '-m', b['model_sha'], '--mmproj', vsha, '--alias', b['build'], '-c', str(ctx * people),
                '-np', str(people), '--host', '127.0.0.1', '--port', str(self.port), '--api-key-file', self.key,
                '--offline', '--no-slots', '--no-webui-mcp-proxy', '--cors-origins', 'http://127.0.0.1:%d' % self.port,
                '--jinja', '--chat-template-file', b['template'], '--ui-config-file', ui, '--temp', b['temp'],
                '--top-p', b['top_p'], '--fit', 'off', '-ngl', 'all']
        open(os.path.join(run, 'engine.args'), 'w').write(' '.join(args) + '\n')
        self.proc = subprocess.Popen(args, cwd=st, env={'PATH': '/usr/bin:/bin:/usr/sbin:/sbin'},
                                     stdout=self.log, stderr=self.log)
        wait(self.healthy, 300, 'the test engine to answer /health')

    def healthy(self):
        if self.proc.poll() is not None:
            raise RuntimeError('the test engine stopped; see engine.log')
        try:
            return urllib.request.urlopen('http://127.0.0.1:%d/health' % self.port, timeout=2).status == 200
        except OSError:
            return False

    def props(self):
        r = urllib.request.Request('http://127.0.0.1:%d/props' % self.port,
                                   headers={'Authorization': 'Bearer ' + open(self.key).read().split()[0]})
        return json.loads(urllib.request.urlopen(r, timeout=10).read())

    def stop(self):
        if self.proc.poll() is None:
            self.proc.terminate()
            try:
                self.proc.wait(30)
            except subprocess.TimeoutExpired:
                self.proc.kill()
                self.proc.wait()
        if self.own_key:
            os.remove(self.key)


class StandIn:
    """In Engine's place, with no model and nothing on the GPU, so beside the household's engine: the suite's stub
    engine (tests/stub-engine.pl), which serves the pinned engine's own page (phone/page.pl) and says what DIR/answer
    holds. What a request held is in the proxy's record; nothing here reads a picture."""

    def __init__(self, run):
        self.dir, self.build = os.path.join(run, 'stub'), 'bstubstubstub'
        page = os.path.join(self.dir, 'pagedir')
        os.makedirs(os.path.join(run, 'page'))
        os.makedirs(self.dir)
        subprocess.run(['/usr/bin/perl', os.path.join(REPO, 'phone', 'page.pl'),
                        os.path.join(os.path.dirname(BIN), 'libllama-server-impl.dylib'), os.path.join(run, 'page')],
                       check=True, capture_output=True)
        open(page, 'w').write(os.path.join(run, 'page'))
        self.key = os.path.join(run, 'engine.keys')
        with os.fdopen(os.open(self.key, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'w') as f:
            f.write(os.urandom(16).hex() + '\n')
        json.dump({'model_alias': self.build, 'total_slots': 1, 'modalities': {'vision': True, 'video': False, 'audio': False},
                   'chat_template': '', 'default_generation_settings': {'n_ctx': 8192, 'params': {}},
                   'ui_settings': {'systemMessage': '', 'customJson': '{"tools":[]}', 'maxImageMPixels': 1}},
                  open(os.path.join(self.dir, 'props'), 'w'))
        self.log = open(os.path.join(run, 'engine.log'), 'ab')
        self.proc = subprocess.Popen(['/usr/bin/perl', os.path.join(REPO, 'tests', 'stub-engine.pl'), self.dir, self.key],
                                     stdout=self.log, stderr=self.log)
        p = os.path.join(self.dir, 'port')
        self.port = int(wait(lambda: os.path.exists(p) and open(p).read(), 20, 'the stub engine to listen'))

    def say(self, words):
        p = os.path.join(self.dir, 'answer')
        open(p + '.t', 'w').write(words)
        os.rename(p + '.t', p)

    def props(self):
        return json.load(open(os.path.join(self.dir, 'props')))

    def stop(self):
        self.proc.terminate()
        self.proc.wait()
        os.remove(self.key)


class Proxy:
    def __init__(self, d, port, policy=None, key=None):
        self.dir = d
        os.makedirs(d)
        if key:
            shutil.copy(key, os.path.join(d, 'key'))
            os.chmod(os.path.join(d, 'key'), 0o600)
        self.set_policy(policy)
        self.out = open(os.path.join(d, 'proxy.out'), 'ab')
        self.proc = subprocess.Popen(['/usr/bin/python3', '-I', os.path.join(HERE, 'proxy.py'), d, str(port)],
                                     stdout=self.out, stderr=self.out)
        p = os.path.join(d, 'port')
        self.port = int(wait(lambda: os.path.exists(p) and open(p).read(), 20, 'the proxy to listen'))

    def set_policy(self, policy):
        p = os.path.join(self.dir, 'policy')
        open(p + '.t', 'w').write(policy or '')
        os.rename(p + '.t', p)

    def log(self):
        p = os.path.join(self.dir, 'log')
        return [json.loads(l) for l in open(p)] if os.path.exists(p) else []

    def stop(self):
        self.proc.terminate()
        self.proc.wait()
        k = os.path.join(self.dir, 'key')
        if os.path.exists(k):
            os.remove(k)


def browser_path():
    if os.environ.get('PH_BROWSER'):
        return os.environ['PH_BROWSER']
    c = glob.glob(os.path.expanduser('~/Library/Caches/ms-playwright/chromium_headless_shell-*/'
                                     'chrome-headless-shell-mac-arm64/chrome-headless-shell'))
    if not c:
        raise RuntimeError('no headless browser: set PH_BROWSER')
    return sorted(c, key=lambda p: int(p.split('chromium_headless_shell-')[1].split('/')[0]))[-1]


class Browser:
    """A headless Chromium over --remote-debugging-pipe: messages are JSON, each ended by a NUL, the browser reading
    on its descriptor 3 and writing on 4."""

    def __init__(self, run, name, rules='', args=()):
        self.profile = os.path.join(run, 'profile-' + name)
        os.makedirs(self.profile)
        r_in, w_in = os.pipe()   # we write, the browser reads on 3
        r_out, w_out = os.pipe()  # the browser writes on 4, we read

        def fds():  # run before the child closes what pass_fds does not name
            a, b = fcntl.fcntl(r_in, fcntl.F_DUPFD, 10), fcntl.fcntl(w_out, fcntl.F_DUPFD, 10)
            os.dup2(a, 3)
            os.dup2(b, 4)
        rules = (rules + ', ' if rules else '') + 'MAP * ~NOTFOUND, EXCLUDE 127.0.0.1'
        cmd = [browser_path(), '--headless', '--remote-debugging-pipe', '--user-data-dir=' + self.profile,
               '--no-first-run', '--no-default-browser-check', '--disable-background-networking', '--disable-sync',
               '--disable-component-update', '--disable-domain-reliability', '--metrics-recording-only',
               '--host-resolver-rules=' + rules, '--window-size=1100,900'] + list(args) + ['about:blank']
        self.err = open(os.path.join(run, 'browser-%s.err' % name), 'ab')
        self.proc = subprocess.Popen(cmd, preexec_fn=fds, pass_fds=(3, 4), stdout=self.err, stderr=self.err,
                                     close_fds=True)
        os.close(r_in)
        os.close(w_out)
        self.w, self.r = os.fdopen(w_in, 'wb', 0), os.fdopen(r_out, 'rb', 0)
        self.n, self.pending, self.events, self.lock = 0, {}, [], threading.Lock()
        threading.Thread(target=self._read, daemon=True).start()
        self.version = self.call('Browser.getVersion')['product']

    def _read(self):
        buf = b''
        while True:
            b = self.r.read(1 << 16)
            if not b:
                return
            buf += b
            while b'\0' in buf:
                m, buf = buf.split(b'\0', 1)
                msg = json.loads(m)
                if 'id' in msg:
                    with self.lock:
                        ev = self.pending.pop(msg['id'], None)
                    if ev:
                        ev[1] = msg
                        ev[0].set()
                else:
                    self.events.append(msg)

    def call(self, method, params=None, session=None, timeout=60):
        with self.lock:
            self.n += 1
            i = self.n
            ev = self.pending[i] = [threading.Event(), None]
        m = {'id': i, 'method': method, 'params': params or {}}
        if session:
            m['sessionId'] = session
        self.w.write(json.dumps(m).encode() + b'\0')
        if not ev[0].wait(timeout):
            raise RuntimeError('no answer to ' + method)
        if 'error' in ev[1]:
            raise RuntimeError('%s: %s' % (method, ev[1]['error']))
        return ev[1]['result']

    def tab(self):
        t = self.call('Target.createTarget', {'url': 'about:blank'})['targetId']
        return Tab(self, self.call('Target.attachToTarget', {'targetId': t, 'flatten': True})['sessionId'])

    def close(self):
        try:
            self.call('Browser.close', timeout=10)
        except RuntimeError:
            pass
        try:
            self.proc.wait(10)
        except subprocess.TimeoutExpired:
            self.proc.kill()
            self.proc.wait()
        shutil.rmtree(self.profile, ignore_errors=True)


# Put before the page's own scripts in every document: the policy's refusals and the console's errors, kept where the
# driver reads them, and a file chooser that takes the driver's file (window.__phFile, a path) when the page opens one.
WATCH = r'''
window.__phV = [];
document.addEventListener('securitypolicyviolation', e => window.__phV.push({directive: e.violatedDirective,
  blocked: e.blockedURI, disposition: e.disposition, sample: (e.sample || '').slice(0, 80), source: (e.sourceFile || '').slice(-60),
  line: e.lineNumber}));
'''


DRIVE = open(os.path.join(REPO, 'scripts', 'history', 'drive.js')).read()


class Tab:
    """A page in the browser. Its JavaScript (js) runs after scripts/history/drive.js, the history plan's helpers for
    this engine's page (say, answered, txt, $$, S, until)."""

    def __init__(self, b, session):
        self.b, self.s = b, session
        for d in ('Page', 'Runtime', 'Network', 'Log'):
            self.call(d + '.enable')
        self.call('Page.addScriptToEvaluateOnNewDocument', {'source': WATCH})
        self.call('Page.setInterceptFileChooserDialog', {'enabled': True})
        self.chosen = 0

    def call(self, method, params=None, timeout=60):
        return self.b.call(method, params, self.s, timeout)

    def go(self, url):
        self.call('Page.navigate', {'url': url})

    def js(self, body, timeout=120):
        """The body of an async function, run in the page; its return value, by JSON."""
        r = self.call('Runtime.evaluate', {'expression': '(async () => {\n%s\n%s})()' % (DRIVE, body), 'awaitPromise': True,
                                           'userGesture': True, 'returnByValue': True, 'timeout': timeout * 1000},
                      timeout + 5)
        if 'exceptionDetails' in r:
            raise RuntimeError('page: ' + json.dumps(r['exceptionDetails'])[:600])
        return r['result'].get('value')

    def events(self, method):
        return [e['params'] for e in self.b.events if e.get('sessionId') == self.s and e.get('method') == method]

    def tap(self, find):
        """A press and release of the mouse at the middle of what FIND (a JavaScript expression) finds, as a person
        taps it: the page's menus answer pointer events, and a file chooser opens only on a real gesture."""
        r = self.js('const e = %s; if (!e) return null; const r = e.getBoundingClientRect();'
                    ' return [r.x + r.width / 2, r.y + r.height / 2];' % find)
        if not r:
            raise RuntimeError('nothing to tap: ' + find)
        for ty in ('mouseMoved', 'mousePressed', 'mouseReleased'):
            self.call('Input.dispatchMouseEvent', {'type': ty, 'x': r[0], 'y': r[1], 'button': 'left', 'clickCount': 1})
        time.sleep(0.8)

    def pick(self, path, timeout=20):
        """The page's "+", then "Add files", and the file chooser that opens answered with PATH."""
        self.tap("$$('button').find(b => txt(b).startsWith('Add files'))")
        self.tap("$$('[role=menuitem]').find(e => txt(e) === 'Add files')")
        e = wait(lambda: self.events('Page.fileChooserOpened')[self.chosen:], timeout, 'a file chooser')[0]
        self.chosen += 1
        self.call('DOM.setFileInputFiles', {'files': [path], 'backendNodeId': e['backendNodeId']})

    def console(self):
        """The console's messages so far, as (level, text)."""
        return [(e['type'], ' '.join(str(a.get('value', a.get('description', '')))[:160] for a in e['args']))
                for e in self.events('Runtime.consoleAPICalled')]

    def exceptions(self):
        return [e['exceptionDetails'].get('exception', {}).get('description', '')[:200]
                for e in self.events('Runtime.exceptionThrown')]


class Nowhere:
    """A dead end on 127.0.0.1, the proxy of WebKit's pages for every address but 127.0.0.1: it answers each
    request 403, CONNECT included, and keeps its first line, so that whatever the page tries to fetch from beyond
    the Mac is seen and goes nowhere. WebKit has no resolver rules as Chromium has; this stands in for them."""

    def __init__(self):
        self.seen = []
        self.sock = socket.socket()
        self.sock.bind(('127.0.0.1', 0))
        self.sock.listen(16)
        self.port = self.sock.getsockname()[1]
        threading.Thread(target=self._serve, daemon=True).start()

    def _serve(self):
        while True:
            try:
                c, _ = self.sock.accept()
            except OSError:
                return
            try:
                c.settimeout(5)
                self.seen.append(c.recv(4096).split(b'\r\n', 1)[0].decode('latin-1'))
                c.sendall(b'HTTP/1.1 403 Forbidden\r\nContent-Length: 0\r\nConnection: close\r\n\r\n')
            except OSError:
                pass
            finally:
                c.close()

    def stop(self):
        self.sock.close()


def webkit_path():
    if os.environ.get('PH_WEBKIT'):
        return os.environ['PH_WEBKIT']
    c = glob.glob(os.path.expanduser('~/Library/Caches/ms-playwright/webkit-*/pw_run.sh'))
    if not c:
        raise RuntimeError('no WebKit: set PH_WEBKIT to its pw_run.sh')
    return sorted(c, key=lambda p: int(p.split('/webkit-')[1].split('/')[0]))[-1]


class WebKit:
    """Playwright's WebKit, headless, over --inspector-pipe: JSON messages ended by a NUL, as Chromium's, the browser
    reading on its descriptor 3 and writing on 4; Playwright's own domain makes a context kept in memory and its pages
    (Playwright.createContext, createPage). A page's target is reached through its page proxy, by
    Target.sendMessageToTarget, and answers by Target.dispatchMessageFromTarget; a navigation to another process makes a
    provisional target, set up the same way, which becomes the page's once committed. The browser is given a home of
    its own in the run folder (HOME and CFFIXED_USER_HOME), and its context's proxy is Nowhere."""

    def __init__(self, run, name):
        self.home = os.path.join(run, 'home-' + name)
        os.makedirs(self.home)
        self.nowhere = Nowhere()
        r_in, w_in = os.pipe()
        r_out, w_out = os.pipe()

        def fds():
            a, b = fcntl.fcntl(r_in, fcntl.F_DUPFD, 10), fcntl.fcntl(w_out, fcntl.F_DUPFD, 10)
            os.dup2(a, 3)
            os.dup2(b, 4)
        env = dict(os.environ, HOME=self.home, CFFIXED_USER_HOME=self.home)
        self.path = webkit_path()
        self.err = open(os.path.join(run, 'browser-%s.err' % name), 'ab')
        self.proc = subprocess.Popen(['/bin/bash', self.path, '--inspector-pipe', '--headless', '--no-startup-window'],
                                     preexec_fn=fds, pass_fds=(3, 4), stdout=self.err, stderr=self.err, env=env,
                                     close_fds=True)
        os.close(r_in)
        os.close(w_out)
        self.w, self.r = os.fdopen(w_in, 'wb', 0), os.fdopen(r_out, 'rb', 0)
        self.n, self.pending, self.events, self.lock = 0, {}, [], threading.Lock()
        self.current, self.owner = {}, {}  # page proxy -> its committed target; target -> its page proxy
        threading.Thread(target=self._read, daemon=True).start()
        self.call('Playwright.enable')
        self.version = 'Playwright WebKit ' + self.path.split('/webkit-')[1].split('/')[0]
        self.ctx = self.call('Playwright.createContext', {'proxyServer': 'http://127.0.0.1:%d' % self.nowhere.port,
                                                         'proxyBypassList': '127.0.0.1'})['browserContextId']

    def _read(self):
        buf = b''
        while True:
            b = self.r.read(1 << 16)
            if not b:
                return
            buf += b
            while b'\0' in buf:
                m, buf = buf.split(b'\0', 1)
                msg = json.loads(m)
                if msg.get('method') == 'Target.dispatchMessageFromTarget':
                    tid = msg['params']['targetId']
                    msg = json.loads(msg['params']['message'])
                    if 'id' not in msg:
                        self.events.append({'target': tid, 'proxy': self.owner.get(tid), 'method': msg['method'],
                                            'params': msg.get('params', {})})
                        continue
                if 'id' in msg:
                    with self.lock:
                        ev = self.pending.pop(msg['id'], None)
                    if ev:
                        ev[1] = msg
                        ev[0].set()
                    continue
                pp, prm = msg.get('pageProxyId'), msg.get('params', {})
                self.events.append({'proxy': pp, 'method': msg['method'], 'params': prm})
                if msg['method'] == 'Target.targetCreated':
                    self.owner[prm['targetInfo']['targetId']] = pp
                    threading.Thread(target=self._set_up, args=(pp, prm['targetInfo']), daemon=True).start()
                elif msg['method'] == 'Target.didCommitProvisionalTarget':
                    self.current[pp] = prm['newTargetId']

    def call(self, method, params=None, proxy=None, target=None, timeout=60):
        with self.lock:
            self.n += 1
            i = self.n
            ev = self.pending[i] = [threading.Event(), None]
            if target:
                self.n += 1
        m = {'id': i, 'method': method, 'params': params or {}}
        if target:
            m = {'id': i + 1, 'method': 'Target.sendMessageToTarget',
                 'params': {'targetId': target, 'message': json.dumps(m)}}
        if proxy:
            m['pageProxyId'] = proxy
        self.w.write(json.dumps(m).encode() + b'\0')
        if not ev[0].wait(timeout):
            with self.lock:
                self.pending.pop(i, None)
            raise RuntimeError('no answer to ' + method)
        if 'error' in ev[1]:
            raise RuntimeError('%s: %s' % (method, ev[1]['error']))
        return ev[1]['result']

    def _set_up(self, proxy, info):
        """A page's target, provisional or not, set up as Playwright sets one up, then let go if it waits."""
        t = info['targetId']
        try:
            if info['type'] == 'page':
                for m in ('Page.enable', 'Runtime.enable', 'Network.enable', 'Console.enable'):
                    self.call(m, proxy=proxy, target=t)
                self.call('Page.setBootstrapScript', {'source': WATCH}, proxy=proxy, target=t)
                self.call('Page.setInterceptFileChooserDialog', {'enabled': True}, proxy=proxy, target=t)
                if not info.get('isProvisional'):
                    self.current[proxy] = t
        except RuntimeError:
            pass
        if info.get('isPaused'):
            try:
                self.call('Target.resume', {'targetId': t}, proxy=proxy)
            except RuntimeError:
                pass

    def tab(self):
        p = self.call('Playwright.createPage', {'browserContextId': self.ctx})['pageProxyId']
        wait(lambda: self.current.get(p), 20, 'the page\'s target')
        self.call('Emulation.setActiveAndFocused', {'active': True}, proxy=p)
        self.call('Emulation.setDeviceMetricsOverride', {'width': 1100, 'height': 900, 'fixedLayout': False,
                                                         'deviceScaleFactor': 1}, proxy=p)
        return WKTab(self, p)

    def close(self):
        try:
            self.call('Playwright.close', timeout=10)
        except RuntimeError:
            pass
        try:
            self.proc.wait(15)
        except subprocess.TimeoutExpired:
            self.proc.kill()
            self.proc.wait()
        self.nowhere.stop()
        shutil.rmtree(self.home, ignore_errors=True)


class WKTab:
    """A page in WebKit, with Tab's methods: its JavaScript runs after scripts/history/drive.js."""

    def __init__(self, b, proxy):
        self.b, self.p = b, proxy
        self.chosen = 0

    def call(self, method, params=None, timeout=60):
        return self.b.call(method, params, self.p, self.b.current[self.p], timeout)

    def go(self, url):
        """Navigates, and returns once a document's load event has fired."""
        n = len(self.events('Page.loadEventFired'))
        self.b.call('Playwright.navigate', {'url': url, 'pageProxyId': self.p})
        wait(lambda: len(self.events('Page.loadEventFired')) > n, 30, 'the page to load')

    def js(self, body, timeout=120):
        r = self.call('Runtime.evaluate', {'expression': '(async () => {\n%s\n%s})()' % (DRIVE, body),
                                           'emulateUserGesture': True}, 20)
        if r.get('wasThrown'):
            raise RuntimeError('page: ' + json.dumps(r['result'])[:600])
        r = self.call('Runtime.awaitPromise', {'promiseObjectId': r['result']['objectId'], 'returnByValue': True},
                      timeout + 5)
        if r.get('wasThrown'):
            raise RuntimeError('page: ' + json.dumps(r['result'])[:600])
        return r['result'].get('value')

    def events(self, method):
        return [e['params'] for e in self.b.events if e.get('proxy') == self.p and e['method'] == method]

    def tap(self, find):
        r = self.js('const e = %s; if (!e) return null; const r = e.getBoundingClientRect();'
                    ' return [r.x + r.width / 2, r.y + r.height / 2];' % find)
        if not r:
            raise RuntimeError('nothing to tap: ' + find)
        x, y = int(r[0]), int(r[1])
        for ty, bs in (('move', 0), ('down', 1), ('up', 0)):
            self.b.call('Input.dispatchMouseEvent', {'type': ty, 'x': x, 'y': y, 'button': 'left', 'buttons': bs,
                                                     'clickCount': 1}, proxy=self.p)
        time.sleep(0.8)

    def pick(self, path, timeout=20):
        self.tap("$$('button').find(b => txt(b).startsWith('Add files'))")
        self.tap("$$('[role=menuitem]').find(e => txt(e) === 'Add files')")
        e = wait(lambda: self.events('Page.fileChooserOpened')[self.chosen:], timeout, 'a file chooser')[0]
        self.chosen += 1
        self.b.call('Playwright.grantFileReadAccess', {'pageProxyId': self.p, 'paths': [path]})
        self.call('DOM.setInputFiles', {'objectId': e['element']['objectId'], 'paths': [path]})

    def console(self):
        return [(e['message']['level'], e['message']['text'][:300]) for e in self.events('Console.messageAdded')]

    def exceptions(self):
        return [e['message']['text'][:200] for e in self.events('Console.messageAdded')
                if e['message']['level'] == 'error' and e['message'].get('source') == 'javascript']


def make_jpeg(path, w, h):
    """A JPEG of W by H: a red disc and a yellow square on a blue ground that grows lighter downwards, with a little
    noise so that it weighs what a phone's photo weighs. Drawn as a BMP, then made a JPEG by sips."""
    bmp = path + '.bmp'
    row = (w * 3 + 3) & ~3
    with open(bmp, 'wb') as f:
        f.write(b'BM' + struct.pack('<IHHI', 54 + row * h, 0, 0, 54) +
                struct.pack('<IiiHHIIiiII', 40, w, h, 1, 24, 0, row * h, 2835, 2835, 0, 0))
        cx, cy, r2 = w * 0.33, h * 0.5, (min(w, h) * 0.25) ** 2
        sx0, sx1, sy0, sy1 = int(w * 0.6), int(w * 0.85), int(h * 0.3), int(h * 0.7)
        noise = os.urandom(row * 2)
        for y in range(h - 1, -1, -1):  # a BMP's rows go bottom up
            blue = bytearray((min(255, 120 + 100 * y // h), 60 + 60 * y // h, 20) * w)
            dy2 = (y - cy) ** 2
            if dy2 < r2:
                half = int((r2 - dy2) ** 0.5)
                a, b = max(0, int(cx) - half), min(w, int(cx) + half)
                blue[a * 3:b * 3] = b'\x20\x20\xd8' * (b - a)
            if sy0 <= y < sy1:
                blue[sx0 * 3:sx1 * 3] = b'\x10\xd8\xf0' * (sx1 - sx0)
            off = (y * 7919) % row
            n = noise[off:off + w * 3]
            f.write(bytes(((v + (m & 15)) & 255) for v, m in zip(blue, n)) + b'\0' * (row - w * 3))
    subprocess.run(['sips', '-s', 'format', 'jpeg', '-s', 'formatOptions', '90', bmp, '--out', path],
                   check=True, capture_output=True)
    os.remove(bmp)


def make_heic(src, path):
    subprocess.run(['sips', '-s', 'format', 'heic', src, '--out', path], check=True, capture_output=True)


def picture_size(path):
    o = subprocess.run(['sips', '-g', 'pixelWidth', '-g', 'pixelHeight', path], capture_output=True, text=True).stdout
    v = [int(l.split(':')[1]) for l in o.splitlines() if 'pixel' in l]
    return tuple(v)


def make_pdf(path, text):
    """A PDF of one page holding TEXT in Helvetica, written by hand: what the page reads with pdf.js and its worker."""
    stream = ('BT /F1 18 Tf 72 720 Td (%s) Tj ET' % text.replace('\\', '\\\\').replace('(', '\\(').replace(')', '\\)'))
    objs = ['<< /Type /Catalog /Pages 2 0 R >>', '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
            '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] /Contents 4 0 R'
            ' /Resources << /Font << /F1 5 0 R >> >> >>',
            '<< /Length %d >>\nstream\n%s\nendstream' % (len(stream), stream),
            '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>']
    out, offs = b'%PDF-1.4\n', []
    for i, o in enumerate(objs, 1):
        offs.append(len(out))
        out += ('%d 0 obj\n%s\nendobj\n' % (i, o)).encode()
    x = len(out)
    out += ('xref\n0 %d\n0000000000 65535 f \n' % (len(objs) + 1)).encode()
    out += b''.join(('%010d 00000 n \n' % o).encode() for o in offs)
    out += ('trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n' % (len(objs) + 1, x)).encode()
    open(path, 'wb').write(out)


def make_video(path):
    """Two seconds of a film macOS ships, made into an MP4 or a QuickTime film (by PATH's ending) by avconvert."""
    src = '/System/Library/CoreServices/ControlCenter.app/Contents/Resources/BentoGalleryIntroduction.mov'
    subprocess.run(['avconvert', '-s', src, '-p', 'Preset640x480', '-o', path, '--duration', '2', '--replace'],
                   check=True, capture_output=True)
