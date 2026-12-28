#!/usr/bin/python3 -I
# The photos plan's PH3b (docs/plans/photos.md, section 11): through the built front door (common/frontdoor), a video
# set on the page's input, and a chat request with an https image address. Development Mac only; beside the
# household's engine and front door, which it does not touch.
#
#   /usr/bin/python3 -I scripts/photos/ph3b.py
#
# A test front door, run as its own tests run it (tests/door-helpers.sh, door_fixture and door_up): a data root of its
# own in the run folder, a test authority made for the name test-mac.local, the HTTPS listener on 127.0.0.1 at a port
# the system picks. Behind it scripts/photos/proxy.py, which records every request the door passes, and behind that
# the test engine with order 2 and its vision part (ph3lib.Engine), which takes the door's engine.keys. A device is
# paired by curl with a code made as `auster pair` makes one; the headless browser is given its credential as a
# cookie, takes the test authority's certificate by the DevTools' own switch, and resolves test-mac.local to
# 127.0.0.1 and no other name.
#
#   1. The page through the door: its policy header, and /props as the page reads it (video false, vision true).
#   2. A video set on the page's input, through "+", Add files: an MP4 (video/mp4) and a QuickTime film (.mov, which
#      an iPhone's camera makes); what the page says; then a question, and whether any request, as the browser sent
#      it and as the engine got it, holds input_video.
#   3. A photo set on the input and asked about: a picture carried in the request passes the door and is answered.
#   4. By curl with the device's credential: a chat request whose image is an https address, refused with the door's
#      words and the engine seeing nothing; and the same request with the picture inside it, answered.
#   5. A control, without the door: the page in front of the engine alone (proxy.py with the key and the policy, as in
#      PH3a), where /props says video true, and the same MP4 set on its input.
#
# Writes runs/ph3b-<time>/: report.txt, results.json, the proxies' logs (proxy-door/ behind the door, proxy-page/
# the control's), door.log, engine.log. The test authority, the door's keys, records and cookie jar, and the
# browsers' profiles are deleted at the end.
import base64, hashlib, json, os, re, shutil, subprocess, sys, time, traceback

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ph3lib

NAME = 'test-mac.local'
FD = os.path.join(ph3lib.REPO, 'common', 'frontdoor')
O = '/usr/bin/openssl'
HA = 'ahousehold234'
WORDS = 'Only text and pictures sent inside the request are taken.'
# the page's policy as the front door sets it, read from its source
DOOR_POLICY = ''.join(re.findall(r'"([^"]*)"', re.search(
    r'^const pagePolicy = (".*?")$', open(os.path.join(ph3lib.REPO, 'door', 'engine.go')).read(), re.M | re.S).group(1)))


def rec(path, *kv):
    """A record as the front door reads it (tests/door-helpers.sh, rec), by rename."""
    with open(path + '.t', 'w') as f:
        f.write('auster-record 1\n' + ''.join('%s\t%s\n' % (kv[i], kv[i + 1]) for i in range(0, len(kv), 2)))
    os.rename(path + '.t', path)


def hexkey(n):
    return os.urandom(n).hex()


def sha(s):
    return hashlib.sha256(s.encode()).hexdigest()


def door_tls(door):
    """The authority as the installer makes it, for NAME: tests/door-helpers.sh, door_tls, line for line."""
    t = os.path.join(door, 'tls-make')
    os.makedirs(t, 0o700)
    open(os.path.join(t, 'ca.cnf'), 'w').write('''[req]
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
''' % NAME)
    ec = ['-algorithm', 'EC', '-pkeyopt', 'ec_paramgen_curve:P-256', '-pkeyopt', 'ec_param_enc:named_curve']
    serial = lambda: '0x' + hexkey(8)
    for cmd in ([O, 'genpkey'] + ec + ['-out', 'root.key'],
                [O, 'req', '-new', '-x509', '-sha256', '-key', 'root.key', '-days', '3650', '-subj',
                 '/CN=Auster test root', '-config', 'ca.cnf', '-extensions', 'root', '-out', 'root.crt'],
                [O, 'genpkey'] + ec + ['-out', 'ca.key'],
                [O, 'req', '-new', '-sha256', '-key', 'ca.key', '-subj', '/CN=Auster test intermediate', '-config',
                 'ca.cnf', '-out', 'ca.csr'],
                [O, 'x509', '-req', '-sha256', '-in', 'ca.csr', '-CA', 'root.crt', '-CAkey', 'root.key', '-set_serial',
                 serial(), '-days', '3650', '-extfile', 'ca.cnf', '-extensions', 'inter', '-out', 'ca.crt'],
                [O, 'genpkey'] + ec + ['-out', 'server.key'],
                [O, 'req', '-new', '-sha256', '-key', 'server.key', '-subj', '/CN=' + NAME, '-config', 'ca.cnf',
                 '-out', 'server.csr'],
                [O, 'x509', '-req', '-sha256', '-in', 'server.csr', '-CA', 'ca.crt', '-CAkey', 'ca.key', '-set_serial',
                 serial(), '-days', '397', '-extfile', 'ca.cnf', '-extensions', 'server', '-out', 'leaf.crt']):
        subprocess.run(cmd, cwd=t, check=True, capture_output=True)
    tls = os.path.join(door, 'tls')
    os.makedirs(tls)
    open(os.path.join(t, 'server.crt'), 'wb').write(open(os.path.join(t, 'leaf.crt'), 'rb').read() +
                                                    open(os.path.join(t, 'ca.crt'), 'rb').read())
    for f in ('root.crt', 'ca.crt', 'ca.key', 'server.crt', 'server.key'):
        shutil.copy(os.path.join(t, f), tls)
    os.chmod(os.path.join(tls, 'ca.key'), 0o600)
    os.chmod(os.path.join(tls, 'server.key'), 0o600)
    shutil.rmtree(t)


def door_fixture(data):
    """A data root with logs/ and door/ as the installer makes it: tests/door-helpers.sh, door_fixture."""
    door = os.path.join(data, 'door')
    os.makedirs(os.path.join(data, 'logs'))
    os.chmod(data, 0o700)
    open(os.path.join(data, '.auster-data-root'), 'w').close()
    os.mkdir(door, 0o700)
    for s in ('accounts', 'names', 'devices', 'codes', 'sessions', 'seen'):
        os.mkdir(os.path.join(door, s), 0o700)
    door_tls(door)
    with os.fdopen(os.open(os.path.join(door, 'engine.keys'), os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'w') as f:
        f.write('%s\n%s\n' % (hexkey(16), hexkey(16)))
    rec(os.path.join(door, 'accounts', HA), 'kind', 'household')
    rec(os.path.join(door, 'names', HA), 'label', 'Household')
    probe = hexkey(32)
    with os.fdopen(os.open(os.path.join(door, 'probe'), os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600), 'w') as f:
        f.write(probe + '\n')
    rec(os.path.join(door, 'devices', sha(probe)), 'id', 'dprobeprobe23', 'account', HA, 'kind', 'auster', 'paired',
        '2026-12-05', 'probe', '1', 'reach', 'network')
    rec(os.path.join(door, 'names', 'dprobeprobe23'), 'label', 'Auster probe')
    return door


class Door:
    def __init__(self, run, data, engine_port, recipe):
        self.run, self.data, self.door = run, data, os.path.join(data, 'door')
        bound = os.path.join(run, 'bound')
        self.out = open(os.path.join(run, 'door.out'), 'ab')
        self.proc = subprocess.Popen([FD, '--data', data, '--name', NAME, '--https', '127.0.0.1:0', '--trust',
                                      '127.0.0.1:0', '--loopback', '0', '--engine', '127.0.0.1:%d' % engine_port,
                                      '--recipe', recipe, '--bound', bound], stdout=self.out, stderr=self.out)
        ph3lib.wait(lambda: os.path.exists(bound) and 'https\t' in open(bound).read(), 20, 'the front door to start')
        self.hp = int([l.split('\t')[1] for l in open(bound).read().splitlines() if l.startswith('https\t')][0])
        self.base = 'https://%s:%d' % (NAME, self.hp)

    def curl(self, path, *args):
        """tests/door-client.sh, dc: the name pinned to 127.0.0.1, the test authority as the only trust."""
        r = subprocess.run(['/usr/bin/curl', '-sS', '--max-time', '120', '--resolve', '%s:%d:127.0.0.1' % (NAME, self.hp),
                            '--cacert', os.path.join(self.door, 'tls', 'root.crt')] + list(args) + [self.base + path],
                           capture_output=True)
        return r.stdout

    def pair(self):
        """A person's account, a code for it as `auster pair` makes one, and the pairing as tests/door-client.sh,
        dc_pair, makes it; the credential from the cookie jar."""
        acct = 'a' + ''.join('abcdefghijklmnopqrstuvwxyz234567'[b % 32] for b in os.urandom(12))
        rec(os.path.join(self.door, 'accounts', acct), 'kind', 'person')
        rec(os.path.join(self.door, 'names', acct), 'label', 'Tester')
        code = hexkey(16)
        session = base64.urlsafe_b64encode(os.urandom(8)).decode().rstrip('=')  # `auster pair`'s: HTTPS only
        rec(os.path.join(self.door, 'codes', sha(code)), 'account', acct, 'label', '-', 'session', session, 'end',
            str(int(time.time()) + 300))
        jar = os.path.join(self.data, 'jar')
        self.curl('/pair', '-o', '/dev/null')
        st = self.curl('/pair', '-o', '/dev/null', '-w', '%{http_code}', '-c', jar, '-b', jar, '-H',
                       'Content-Type: application/json', '-d', json.dumps({'code': code}))
        cred = [l.split('\t')[6] for l in open(jar).read().splitlines() if l.count('\t') == 6
                and l.split('\t')[5] == '__Host-auster']
        if st != b'200' or not cred:
            raise RuntimeError('pairing failed: %s' % st)
        return cred[-1]

    def stop(self):
        self.proc.terminate()
        self.proc.wait()


def video_step(t, path, name, proxy, out):
    """A video set on the page's input; what the page says; then a question; whether input_video was sent."""
    since_p, since_b = len(proxy.log()), len(t.events('Network.requestWillBeSent'))
    t.pick(path)
    time.sleep(4)
    out['shown'] = t.js("return document.body.innerText.replace(/\\s+/g, ' ')")
    out['refusal'] = 'Video files require a video-capable model' in out['shown']
    out['attached'] = t.js("return $$('video').length > 0 || [...document.querySelectorAll('[class]')].some("
                           "e => (e.innerText || '').trim() === %s && e.closest('form'))" % json.dumps(name))
    out['toasts'] = t.js("return $$('[data-sonner-toast],[role=dialog],[role=alertdialog]').map(txt)")
    t.js("for (const b of $$('button')) if (['OK', 'Close', 'Cancel', 'Got it'].includes(txt(b))) b.click(); return 1")
    t.js("await esc(); return 1")
    t.js("await say('Is a video attached to this message? Answer yes or no.'); return 1")
    out['answered'] = t.js('return !!(await answered(120000))', timeout=130)
    sent = [e for e in t.events('Network.requestWillBeSent')[since_b:]
            if e['request']['url'].endswith('/v1/chat/completions') and e['request']['method'] == 'POST']
    bodies = []
    for e in sent:
        try:
            bodies.append(t.call('Network.getRequestPostData', {'requestId': e['requestId']})['postData'])
        except RuntimeError:
            bodies.append(e['request'].get('postData', ''))
    out['browser_chat_requests'] = len(sent)
    out['browser_sent_input_video'] = any('input_video' in b for b in bodies)
    got = [r for r in proxy.log()[since_p:] if r['path'] == '/v1/chat/completions']
    out['engine_chat_requests'] = len(got)
    out['engine_got_input_video'] = 'input_video' in json.dumps(got)
    out['engine_got'] = [r.get('messages') for r in got]
    out['engine_status'] = [r.get('status') for r in got]
    out['answer'] = got[-1].get('answer', '') if got else ''


def main():
    run = os.path.join(ph3lib.WS, 'runs', 'ph3b-' + time.strftime('%Y%m%d-%H%M%S'))
    os.makedirs(os.path.join(run, 'pics'))
    pics = {k: os.path.join(run, 'pics', f) for k, f in
            (('mp4', 'clip.mp4'), ('mov', 'clip.mov'), ('jpeg', 'photo-12mp.jpg'))}
    ph3lib.make_video(pics['mp4'])
    ph3lib.make_video(pics['mov'])
    ph3lib.make_jpeg(pics['jpeg'], 4032, 3024)
    data = os.path.join(run, 'data')
    recipe = [l.split('\t')[1] for l in open(os.path.join(ph3lib.REPO, 'registry.tsv')) if l.startswith('recipe\t')][0]
    res = {'started': time.strftime('%Y-%m-%d %H:%M')}
    engine = proxy = door = page_proxy = None
    browsers = []
    try:
        door_dir = door_fixture(data)
        engine = ph3lib.Engine(run, key=os.path.join(door_dir, 'engine.keys'))
        proxy = ph3lib.Proxy(os.path.join(run, 'proxy-door'), engine.port)
        door = Door(run, data, proxy.port, recipe)
        cred = door.pair()

        # 1. The page's header and /props, by curl through the door.
        hdr = door.curl('/', '-o', '/dev/null', '-D', '-', '-H', 'Accept-Encoding: gzip', '-H',
                        'Authorization: Bearer ' + cred).decode()
        res['page_status'] = hdr.split('\r\n')[0]
        res['page_policy'] = [l.split(':', 1)[1].strip() for l in hdr.split('\r\n')
                              if l.lower().startswith('content-security-policy:')]
        props = json.loads(door.curl('/props', '-H', 'Authorization: Bearer ' + cred))
        res['props_modalities_through_door'] = props.get('modalities')
        res['props_model_path_through_door'] = 'model_path' in json.dumps(props)
        res['props_modalities_at_engine'] = engine.props().get('modalities')

        # 2 and 3. The browser through the door.
        b = ph3lib.Browser(run, 'door', rules='MAP %s 127.0.0.1' % NAME)
        browsers.append(b)
        res['browser'] = b.version
        b.call('Security.setIgnoreCertificateErrors', {'ignore': True})
        t = b.tab()
        t.call('Network.setCookie', {'name': '__Host-auster', 'value': cred, 'url': door.base + '/', 'path': '/',
                                     'secure': True, 'httpOnly': True, 'sameSite': 'Lax'})
        t.go(door.base + '/')
        res['page_loaded'] = bool(ph3lib.wait(lambda: t.js("return $$('button').some(b => txt(b) === 'Send')"), 30,
                                              'the page through the door'))
        res['page_props'] = t.js("return (await (await fetch('/props')).json()).modalities")
        res['mp4'], res['mov'], res['photo'] = {}, {}, {}
        for k in ('mp4', 'mov'):
            try:
                video_step(t, pics[k], os.path.basename(pics[k]), proxy, res[k])
            except Exception:
                res[k]['error'] = traceback.format_exc()[-1200:]
        since = len(proxy.log())
        t.pick(pics['jpeg'])
        ph3lib.wait(lambda: t.js("return $$('img').some(i => i.alt === 'photo-12mp.jpg' && i.naturalWidth > 0)"), 15,
                    'the preview')
        t.js("await say('What shapes and colours are in this picture? One sentence.'); return 1")
        res['photo']['answered'] = t.js('return !!(await answered(120000))', timeout=130)
        got = [r for r in proxy.log()[since:] if r['path'] == '/v1/chat/completions']
        res['photo']['engine_got'] = got[-1].get('messages') if got else None
        res['photo']['answer'] = got[-1].get('answer', '') if got else ''
        res['violations_through_door'] = t.js('return window.__phV')

        # 4. The https address, by curl, and the same picture inside the request.
        img = 'data:image/jpeg;base64,' + base64.b64encode(
            open([os.path.join(proxy.dir, f) for f in sorted(os.listdir(proxy.dir)) if f.startswith('img-')][-1],
                 'rb').read()).decode()
        for k, url in (('https', 'https://example.com/photo.jpg'), ('inside', img)):
            body = json.dumps({'messages': [{'role': 'user', 'content': [
                {'type': 'text', 'text': 'What is in this picture? One sentence.'},
                {'type': 'image_url', 'image_url': {'url': url}}]}], 'max_tokens': 400})
            before = len(proxy.log())
            out = door.curl('/v1/chat/completions', '-w', '\n%{http_code}', '-H', 'Authorization: Bearer ' + cred,
                            '-H', 'Content-Type: application/json', '--data-binary', body)
            text, code = out.decode().rsplit('\n', 1)
            time.sleep(1)
            after = proxy.log()[before:]
            res['curl_' + k] = {'status': code, 'body': text[:400], 'engine_saw': len(after),
                                'engine_got': [r.get('messages') for r in after]}

        # 5. The control: the page in front of the engine alone, which says video true.
        page_proxy = ph3lib.Proxy(os.path.join(run, 'proxy-page'), engine.port, policy=DOOR_POLICY,
                                  key=os.path.join(door_dir, 'engine.keys'))
        c = ph3lib.Browser(run, 'control')
        browsers.append(c)
        ct = c.tab()
        ct.go('http://127.0.0.1:%d/' % page_proxy.port)
        ph3lib.wait(lambda: ct.js("return $$('button').some(b => txt(b) === 'Send')"), 30, 'the control page')
        res['control'] = {'page_props': ct.js("return (await (await fetch('/props')).json()).modalities")}
        try:
            video_step(ct, pics['mp4'], 'clip.mp4', page_proxy, res['control'])
        except Exception:
            res['control']['error'] = traceback.format_exc()[-1200:]
    except Exception:
        res['error'] = traceback.format_exc()[-2000:]
    finally:
        for b in browsers:
            b.close()
        for p in (page_proxy, door, proxy, engine):
            if p:
                p.stop()
        el = os.path.join(run, 'engine.log')
        if os.path.exists(el):
            res['engine_on_video'] = [l.strip()[:200] for l in open(el, errors='replace')
                                      if 'ffprobe' in l or 'failed to decode' in l]
        log = os.path.join(data, 'logs', 'door.log')
        if os.path.exists(log):
            shutil.copy(log, os.path.join(run, 'door.log'))
        shutil.rmtree(data, ignore_errors=True)  # the test authority, the door's keys, records and cookie jar
    json.dump(res, open(os.path.join(run, 'results.json'), 'w'), indent=1)
    write_report(run, res)


def write_report(run, r):
    v = lambda k: r.get(k, {})
    passes = {
        'the page refuses the MP4': v('mp4').get('refusal') and not v('mp4').get('attached'),
        'no input_video sent (MP4), by the browser': v('mp4').get('browser_chat_requests', 0) > 0
        and not v('mp4').get('browser_sent_input_video'),
        'no input_video reached the engine (MP4)': v('mp4').get('engine_chat_requests', 0) > 0
        and not v('mp4').get('engine_got_input_video'),
        'the door refuses the https address': v('curl_https').get('status') == '400' and WORDS in v('curl_https').get(
            'body', ''),
        'the engine saw nothing of it': v('curl_https').get('engine_saw') == 0,
    }
    with open(os.path.join(run, 'report.txt'), 'w') as f:
        f.write('PH3b, %s, common/frontdoor as committed, llama-server b12359, order 2 with its vision part; %s\n'
                % (r.get('started'), r.get('browser')))
        for k, ok in passes.items():
            f.write('  %-46s %s\n' % (k, 'yes' if ok else 'NO'))
        if r.get('error'):
            f.write('error: %s\n' % r['error'])
        f.write('\nthe page through the door: %s; policy %s\n' % (r.get('page_status'), r.get('page_policy')))
        f.write('/props modalities: at the engine %s; through the door %s (model_path there: %s); as the page read it '
                '%s\n' % (r.get('props_modalities_at_engine'), r.get('props_modalities_through_door'),
                          r.get('props_model_path_through_door'), r.get('page_props')))
        for k in ('mp4', 'mov'):
            x = v(k)
            f.write('\n%s: the page says "Video files require a video-capable model": %s; attached %s; dialogs and '
                    'toasts %s\n' % (k, x.get('refusal'), x.get('attached'), x.get('toasts')))
            f.write('  the next question: chat requests by the browser %s, input_video in them %s; at the engine %s, '
                    'input_video %s, its answers %s\n  the engine got %s\n  answer: %s\n'
                    % (x.get('browser_chat_requests'), x.get('browser_sent_input_video'), x.get('engine_chat_requests'),
                       x.get('engine_got_input_video'), x.get('engine_status'),
                       json.dumps((x.get('engine_got') or [None])[-1:]),
                       (x.get('answer') or '').strip()[:200]))
            if x.get('error'):
                f.write('  error: %s\n' % x['error'])
        p = v('photo')
        f.write('\nphoto through the door: answered %s; the engine got %s\n  answer: %s\n'
                % (p.get('answered'), json.dumps(p.get('engine_got', [])[-1:] if p.get('engine_got') else None),
                   (p.get('answer') or '').strip()[:200]))
        f.write('refusals by the policy through the door: %s\n' % json.dumps(r.get('violations_through_door')))
        for k in ('curl_https', 'curl_inside'):
            x = v(k)
            f.write('\n%s: status %s, body %s\n  requests the engine saw: %s %s\n'
                    % (k, x.get('status'), x.get('body'), x.get('engine_saw'), json.dumps(x.get('engine_got'))[:400]))
        c = v('control')
        f.write('\ncontrol, without the door: /props as the page read it %s\n  the MP4: refused %s, attached %s; chat '
                'requests by the browser %s with input_video %s; at the engine %s with input_video %s, its answers %s\n'
                '  the engine got %s\n  the engine\'s log on it: %s\n'
                % (c.get('page_props'), c.get('refusal'), c.get('attached'), c.get('browser_chat_requests'),
                   c.get('browser_sent_input_video'), c.get('engine_chat_requests'), c.get('engine_got_input_video'),
                   c.get('engine_status'), json.dumps(c.get('engine_got'))[:600], r.get('engine_on_video')))
        if c.get('error'):
            f.write('  error: %s\n' % c['error'])
    print(open(os.path.join(run, 'report.txt')).read())
    print('run folder:', run)


main()
