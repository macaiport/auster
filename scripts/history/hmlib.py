# The history plan's measurements (docs/plans/history.md, section 3; docs/history.md): what the drivers share. A
# harness (harness/Harness.swift) is spoken to through its IO folder; the stub (stub-page.pl) through its folder of
# settings. Development Mac only: everything listens on 127.0.0.1, at ports the system picks.
#
# Before the drivers run: the page unpacked into PAGE by unpack-page.py, from the engine's library file, and the
# harnesses built, `python3 -I hmlib.py build` for the Mac's (runs/hm-build/HMMac.app) and `python3 -I hmsim.py build`
# for the simulator's.
import base64, hashlib, json, os, random, shutil, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
WS = os.path.expanduser('~/Library/Developer/Auster/phase-1')
PAGE = os.path.join(WS, 'runs', 'hm-page')


class Stub:
    """The stub copy, serving the unpacked page from DIR, no key asked."""

    def __init__(self, d, keyfile='-'):
        self.dir = d
        os.makedirs(d, exist_ok=True)
        self.set('pagedir', os.path.join(PAGE, 'gz'))
        for f in ('port', 'pid'):
            if os.path.exists(os.path.join(d, f)):
                os.remove(os.path.join(d, f))
        self.out = open(os.path.join(d, 'stub.out'), 'a')
        self.proc = subprocess.Popen(['/usr/bin/perl', os.path.join(HERE, 'stub-page.pl'), d, keyfile],
                                     stdout=self.out, stderr=self.out)
        for _ in range(100):
            if os.path.exists(os.path.join(d, 'port')):
                break
            time.sleep(0.05)
        self.port = int(open(os.path.join(d, 'port')).read())
        self.url = 'http://127.0.0.1:%d/' % self.port

    def set(self, name, text):
        p = os.path.join(self.dir, name)
        if text is None:
            if os.path.exists(p):
                os.remove(p)
            return
        open(p + '.t', 'w').write(text)
        os.rename(p + '.t', p)

    def requests(self, since=0):
        """[(n, method, path, query)] of the requests the stub took, numbered from 1, those after `since`."""
        r = os.path.join(self.dir, 'req')
        out = []
        for n in sorted(os.listdir(r)) if os.path.isdir(r) else []:
            if int(n) <= since:
                continue
            g = lambda f: (open(os.path.join(r, n, f)).read().strip() if os.path.exists(os.path.join(r, n, f)) else '')
            out.append((int(n), g('method'), g('path'), g('query')))
        return out

    def last(self):
        r = os.path.join(self.dir, 'req')
        return max([int(n) for n in os.listdir(r)] or [0]) if os.path.isdir(r) else 0

    def stop(self):
        self.proc.terminate()
        self.proc.wait()
        subprocess.run(['pkill', '-f', 'stub-page.pl %s ' % self.dir])


DRIVE = open(os.path.join(HERE, 'drive.js')).read()


def events(lines):
    """The watcher's lines in a harness log: (seconds, the parsed line)."""
    out = []
    for l in lines:
        t, _, rest = l.partition('\t')
        if rest.startswith('{'):
            try:
                out.append((float(t), json.loads(rest)))
            except ValueError:
                pass
    return out


class Harness:
    """One harness: on the Mac a process; in the simulator, the app's Documents/hm. `io` is its IO folder."""

    def __init__(self, io):
        self.io = io
        self.n = int(time.time() * 1000) % 1000000000

    def cmd(self, op, timeout=120, **kw):
        self.n += 1
        kw.update(id=self.n, op=op)
        t = os.path.join(self.io, 'cmd.t')
        open(t, 'w').write(json.dumps(kw))
        os.rename(t, os.path.join(self.io, 'cmd'))
        res = os.path.join(self.io, 'res-%d' % self.n)
        end = time.time() + timeout
        while time.time() < end:
            if os.path.exists(res):
                try:
                    v = json.load(open(res))
                except ValueError:
                    time.sleep(0.05)
                    continue
                os.remove(res)
                return v
            time.sleep(0.03)
        raise TimeoutError('%s: no answer in %d s' % (op, timeout))

    def js(self, body, timeout=120, drive=True):
        """The body of an async function in the page, after drive.js's helpers; its value comes back through JSON."""
        pre = DRIVE if drive else ''
        r = self.cmd('js', timeout=timeout, body='%s\nreturn JSON.stringify(await (async () => {\n%s\n})());' % (pre, body))
        if 'error' in r:
            raise RuntimeError(r['error'])
        v = r.get('value')
        return json.loads(v) if isinstance(v, str) else v

    def wait_js(self, cond, timeout=30, every=0.25, drive=True):
        """Until the expression `cond` is truthy in the page; its value, or None."""
        end = time.time() + timeout
        while time.time() < end:
            try:
                v = self.js('return (%s);' % cond, drive=drive)
            except RuntimeError:
                v = None
            if v:
                return v
            time.sleep(every)
        return None

    def log(self):
        p = os.path.join(self.io, 'log')
        return open(p).read().splitlines() if os.path.exists(p) else []


def config(store, url, mac):
    c = {'store': store}
    if url:
        c['url'] = url
    if mac:
        c.update(proxy=str(mac.proxy), pin=mac.pin)
    return c


class Mac(Harness):
    APP = os.path.join(WS, 'runs', 'hm-build', 'HMMac.app')

    @staticmethod
    def build(out):
        """HMMac.app in `out`, made from harness/; its data stores are WebKit's, under the bundle's identifier."""
        app = os.path.join(out, 'HMMac.app')
        os.makedirs(os.path.join(app, 'Contents', 'MacOS'), exist_ok=True)
        open(os.path.join(app, 'Contents', 'Info.plist'), 'w').write(PLIST % (
            'local.auster.hm.mac', 'HMMac', '<key>LSUIElement</key><true/>'))
        h = os.path.join(HERE, 'harness')
        subprocess.run(['xcrun', '-sdk', 'macosx', 'swiftc', '-parse-as-library', '-swift-version', '5', '-target',
                        'arm64-apple-macos14.0', '-o', os.path.join(app, 'Contents', 'MacOS', 'HMMac'),
                        os.path.join(h, 'Harness.swift'), os.path.join(h, 'Mac.swift')], check=True)
        subprocess.run(['codesign', '-s', '-', '--force', app], check=True, capture_output=True)
        Mac.APP = app
        return app

    def __init__(self, io, store, url=None, mac=None):
        Harness.__init__(self, io)
        os.makedirs(io, exist_ok=True)
        self.store = store
        json.dump(config(store, url, mac), open(os.path.join(io, 'config'), 'w'))
        self.out = open(os.path.join(io, 'out'), 'a')
        self.proc = subprocess.Popen([os.path.join(Mac.APP, 'Contents', 'MacOS', 'HMMac'), io],
                                     stdout=self.out, stderr=self.out)
        for _ in range(100):
            if any('harness up' in l for l in self.log()[-3:]):
                break
            time.sleep(0.05)

    def kill(self):
        """As an app ended: the process killed, not asked."""
        self.proc.kill()
        self.proc.wait()


PLIST = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>%s</string>
<key>CFBundleExecutable</key><string>%s</string>
<key>CFBundleName</key><string>HM</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleShortVersionString</key><string>1</string>
%s
</dict></plist>
'''


def rec(path, **kv):
    """A record as the front door and `auster` read it, by rename."""
    t = path + '.t'
    with open(t, 'w') as f:
        f.write('auster-record 1\n' + ''.join('%s\t%s\n' % (k, v) for k, v in kv.items()))
    os.rename(t, path)


def sha(text):
    return hashlib.sha256(text.encode()).hexdigest()


class TestMac:
    """The committed front door (common/frontdoor) on a data root of its own in RUN/data, in front of the stub copy,
    with phone/net.pl's CONNECT proxy leading NAME to 127.0.0.1, as tests/door-helpers.sh and phone/test set them up.
    Nothing here is the household's: every listener is on 127.0.0.1 at a port the system picks."""
    NAME = 'hm-test.local'
    RECIPE = 'rmmsi4vdvxsr4'

    def __init__(self, run):
        self.run = run
        self.data = os.path.join(run, 'data')
        self.door = os.path.join(self.data, 'door')
        os.makedirs(os.path.join(self.data, 'logs'), exist_ok=True)
        os.chmod(self.data, 0o700)
        open(os.path.join(self.data, '.auster-data-root'), 'w').close()
        os.makedirs(self.door, mode=0o700, exist_ok=True)
        for s in ('accounts', 'names', 'devices', 'codes', 'sessions', 'seen'):
            os.makedirs(os.path.join(self.door, s), mode=0o700, exist_ok=True)
        self.tls()
        keys = os.path.join(self.door, 'engine.keys')
        old = os.umask(0o077)
        open(keys, 'w').write('%s\n%s\n' % (os.urandom(16).hex(), os.urandom(16).hex()))
        os.umask(old)
        self.household = 'ahousehold234'
        rec(os.path.join(self.door, 'accounts', self.household), kind='household')
        rec(os.path.join(self.door, 'names', self.household), label='Household')
        self.stub = Stub(os.path.join(run, 'stub'), keys)
        self.up()
        pdir = os.path.join(run, 'proxy')
        os.makedirs(pdir, exist_ok=True)
        open(os.path.join(pdir, 'names'), 'w').write(self.NAME + '\n')
        open(os.path.join(pdir, 'mode'), 'w').write('ok\n')
        if os.path.exists(os.path.join(pdir, 'port')):
            os.remove(os.path.join(pdir, 'port'))
        self.net = subprocess.Popen(['/usr/bin/perl', os.path.join(REPO, 'phone', 'net.pl'), 'proxy', pdir, '0'],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        wait_file(os.path.join(pdir, 'port'))
        self.proxy = int(open(os.path.join(pdir, 'port')).read())
        self.url = 'https://%s:%d/' % (self.NAME, self.https)
        self.local = 'http://127.0.0.1:%d/' % self.loopback

    def tls(self):
        t = os.path.join(self.run, 'tls-make')
        os.makedirs(t, exist_ok=True)
        open(os.path.join(t, 'ca.cnf'), 'w').write(CA_CNF % self.NAME)
        o = '/usr/bin/openssl'
        ec = ['-algorithm', 'EC', '-pkeyopt', 'ec_paramgen_curve:P-256', '-pkeyopt', 'ec_param_enc:named_curve']
        steps = [[o, 'genpkey'] + ec + ['-out', 'root.key'],
                 [o, 'req', '-new', '-x509', '-sha256', '-key', 'root.key', '-days', '30', '-subj', '/CN=HM test root',
                  '-config', 'ca.cnf', '-extensions', 'root', '-out', 'root.crt'],
                 [o, 'genpkey'] + ec + ['-out', 'ca.key'],
                 [o, 'req', '-new', '-sha256', '-key', 'ca.key', '-subj', '/CN=HM test intermediate', '-config',
                  'ca.cnf', '-out', 'ca.csr'],
                 [o, 'x509', '-req', '-sha256', '-in', 'ca.csr', '-CA', 'root.crt', '-CAkey', 'root.key',
                  '-set_serial', '0x' + os.urandom(8).hex(), '-days', '30', '-extfile', 'ca.cnf', '-extensions',
                  'inter', '-out', 'ca.crt'],
                 [o, 'genpkey'] + ec + ['-out', 'server.key'],
                 [o, 'req', '-new', '-sha256', '-key', 'server.key', '-subj', '/CN=' + self.NAME, '-config', 'ca.cnf',
                  '-out', 'server.csr'],
                 [o, 'x509', '-req', '-sha256', '-in', 'server.csr', '-CA', 'ca.crt', '-CAkey', 'ca.key',
                  '-set_serial', '0x' + os.urandom(8).hex(), '-days', '30', '-extfile', 'ca.cnf', '-extensions',
                  'server', '-out', 'leaf.crt']]
        for s in steps:
            subprocess.run(s, cwd=t, check=True, capture_output=True)
        d = os.path.join(self.door, 'tls')
        os.makedirs(d, exist_ok=True)
        leaf = open(os.path.join(t, 'leaf.crt')).read()
        open(os.path.join(d, 'server.crt'), 'w').write(leaf + open(os.path.join(t, 'ca.crt')).read())
        for f in ('root.crt', 'ca.crt', 'ca.key', 'server.key'):
            shutil.copy(os.path.join(t, f), os.path.join(d, f))
        os.chmod(os.path.join(d, 'ca.key'), 0o600)
        os.chmod(os.path.join(d, 'server.key'), 0o600)
        der = subprocess.run([o, 'x509', '-in', os.path.join(t, 'leaf.crt'), '-outform', 'DER'], capture_output=True,
                             check=True).stdout
        self.pin = hashlib.sha256(der).hexdigest()
        shutil.rmtree(t)

    def up(self):
        b = os.path.join(self.run, 'bound')
        if os.path.exists(b):
            os.remove(b)
        self.doorout = open(os.path.join(self.run, 'door.out'), 'a')
        self.proc = subprocess.Popen([os.path.join(REPO, 'common', 'frontdoor'), '--data', self.data, '--name', self.NAME,
                                      '--https', '127.0.0.1:0', '--trust', '127.0.0.1:0', '--loopback', '0', '--engine',
                                      '127.0.0.1:%d' % self.stub.port, '--recipe', self.RECIPE, '--bound', b],
                                     stdout=self.doorout, stderr=self.doorout)
        wait_file(b)
        kv = dict(l.split('\t') for l in open(b).read().splitlines() if '\t' in l)
        self.https, self.loopback = int(kv['https']), int(kv['loopback'])

    def account(self, label):
        a = 'a' + ''.join(random.choice('abcdefghijklmnopqrstuvwxyz234567') for _ in range(12))
        rec(os.path.join(self.door, 'accounts', a), kind='person')
        rec(os.path.join(self.door, 'names', a), label=label)
        return a

    def code(self, account, loopback=False):
        """A pairing code as `auster pair` makes it (with a session, for the HTTPS listener), or as `auster open`
        makes it (loopback: no session); the link that spends it."""
        session = '-'
        if not loopback:
            session = base64.urlsafe_b64encode(os.urandom(8)).decode()[:11]
            rec(os.path.join(self.door, 'sessions', session), made=int(time.time()))
        c = os.urandom(16).hex()
        rec(os.path.join(self.door, 'codes', sha(c)), account=account, label='-', session=session,
            end=int(time.time()) + 600)
        return (self.local if loopback else self.url) + 'pair#' + c

    def stop(self):
        """Every process stopped, and the data root deleted with its keys (the test authority's, the server's, the
        engine's) and pairing records: a run keeps its logs and results, and no key."""
        for p in (self.proc, self.net):
            p.terminate()
            p.wait()
        self.stub.stop()
        shutil.rmtree(self.data)


def wait_file(p, secs=10):
    end = time.time() + secs
    while time.time() < end:
        if os.path.exists(p) and os.path.getsize(p) > 0:
            return True
        time.sleep(0.05)
    raise TimeoutError(p)


CA_CNF = '''[req]
distinguished_name = dn
[dn]
[root]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash
[inter]
basicConstraints = critical, CA:TRUE, pathlen:0
keyUsage = critical, keyCertSign, cRLSign
extendedKeyUsage = serverAuth
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
nameConstraints = critical, permitted;DNS:local, excluded;IP:0.0.0.0/0.0.0.0, excluded;IP:0:0:0:0:0:0:0:0/0:0:0:0:0:0:0:0
[server]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = serverAuth
subjectAltName = DNS:%s
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
'''


if __name__ == '__main__' and sys.argv[1:] == ['build']:
    Mac.build(os.path.dirname(Mac.APP))
