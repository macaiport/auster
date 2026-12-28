#!/usr/bin/python3 -I
# The photos plan's PH3a (docs/plans/photos.md, section 11): the engine's page opened fresh in a headless browser,
# against a test engine with order 2, its vision part and the three-key UI config (ph3lib.Engine), behind
# scripts/photos/proxy.py, which sets the page's policy on the page's files as the front door does (door/engine.go,
# pagePolicy). Development Mac only; beside the household's engine, which it does not touch.
#
#   /usr/bin/python3 -I scripts/photos/ph3a.py [--webkit] [--stand-in] [POLICY ...]
#
# --stand-in puts the suite's stub engine in the model's place (ph3lib.StandIn), so nothing goes on the GPU: the photo
# and the PDFs are then judged by what the request held, and the answer, always the word, says only that the page shows
# one.
# --webkit runs it in Playwright's WebKit (ph3lib.WebKit), the engine the iPhone and iPad app uses, and never with
# the policy none; POLICY names limit it to those policies.
#
# For each policy below, a browser with a profile of its own, which is a first visit:
#   - the page loads: its Send button and the model's name are there;
#   - the stored setting maxImageMPixels, from the page's own store (localStorage LlamaUi.config);
#   - a 12-megapixel JPEG (4032 by 3024) picked through "+", Add files, and asked about: the picture as the engine got
#     it, by the proxy's record, and the answer as the page shows it;
#   - a HEIC of the same picture picked the same way: whether the page imports its converter from the CDN, and what
#     the next question sends;
#   - a PDF picked the same way, its text read by pdf.js in its worker, and asked about; then, with the setting the
#     page offers turned on (pdfAsImage), a second PDF, whose page pdf.js draws and the page sends as a picture;
#   - every refusal by the policy (securitypolicyviolation), and the browser's errors.
# The policies: none, as a control; the front door's as step 6 built it; 'unsafe-eval' given way to
# 'wasm-unsafe-eval'; neither (the front door's since); the inline start script named by its sha256 in place of
# 'unsafe-inline'; worker-src without blob:; the front door's with connect-src 'self' joined (docs/plans/history.md,
# section 5, measured before its step 6); and closed, which refuses whatever it does not name (scripts/photos/outside.py).
# Chromium resolves no name but 127.0.0.1, so the CDN is never reached, with or without a policy: without one, the
# import fails as a name not found; with one, the policy refuses it before any request. WebKit's pages have a dead end
# as their proxy (ph3lib.Nowhere), shown to be in the way by a probe before the HEIC is given; what reaches it is
# reported, and the CDN import does not pass if it did.
#
# Writes runs/ph3a-<time>/: report.txt (what passed, each policy), results.json, the proxy's log and the pictures the
# engine got (proxy/), engine.log. The engine's key and the browsers' profiles are deleted at the end.
import base64, gzip, hashlib, json, os, re, sys, time, traceback, urllib.request

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ph3lib

BUILT = "script-src 'self' 'unsafe-inline' 'unsafe-eval'; worker-src 'self' blob:"
WORD = 'PELICAN'
Q_PHOTO = 'What shapes and colours are in this picture? One sentence.'
Q_HEIC = 'Is a picture attached to this message? Answer yes or no, then say what you see if one is.'
Q_PDF = 'What is the secret word in the attached document? Answer with the word.'


def inline_hash(port):
    r = urllib.request.Request('http://127.0.0.1:%d/' % port, headers={'Accept-Encoding': 'gzip'})
    html = gzip.decompress(urllib.request.urlopen(r, timeout=10).read()).decode()
    s = re.findall(r'<script>(.*?)</script>', html, re.S)
    if len(s) != 1:
        raise RuntimeError('the page has %d inline scripts' % len(s))
    return "'sha256-%s'" % base64.b64encode(hashlib.sha256(s[0].encode()).digest()).decode()


def policies(h):
    return [('none', ''),
            ('built', BUILT),
            ('wasm', "script-src 'self' 'unsafe-inline' 'wasm-unsafe-eval'; worker-src 'self' blob:"),
            ('noeval', "script-src 'self' 'unsafe-inline'; worker-src 'self' blob:"),
            ('hash', "script-src 'self' %s; worker-src 'self' blob:" % h),
            ('noblob', "script-src 'self' 'unsafe-inline'; worker-src 'self'"),
            ('connect', "script-src 'self' 'unsafe-inline'; worker-src 'self' blob:; connect-src 'self'"),
            ('closed', "default-src 'self'; script-src 'self' 'unsafe-inline'; worker-src 'self' blob:; connect-src 'self'; "
                       "style-src 'self' 'unsafe-inline'; font-src 'self' data:; img-src 'self' data: blob:; media-src 'self' "
                       "data: blob:; object-src 'none'; base-uri 'none'; form-action 'self'; frame-ancestors 'none'")]


def chats(proxy, since):
    return [r for r in proxy.log()[since:] if r['path'] == '/v1/chat/completions']


def shown(t, answer):
    """Whether the page shows the answer: its first words, white space made single, in the page's text."""
    words = ' '.join(answer.split()[:8]).replace('*', '')
    return bool(words) and t.js('return document.body.innerText.replace(/\\s+/g, " ").includes(%s)'
                                % json.dumps(words))


def ask(t, proxy, q, secs=180):
    since = len(proxy.log())
    t.js('await say(%s); return 1' % json.dumps(q))
    ok = t.js('return !!(await answered(%d))' % (secs * 1000), timeout=secs + 10)
    time.sleep(0.5)
    c = chats(proxy, since)
    last = c[-1] if c else {}
    return {'answered': ok, 'requests': len(c), 'messages': last.get('messages'), 'status': last.get('status'),
            'answer': last.get('answer', ''), 'shown': shown(t, last.get('answer', '')) if last else False}


def one(run, proxy, name, pics, webkit):
    out = {'policy': name}
    b = ph3lib.WebKit(run, name) if webkit else ph3lib.Browser(run, name)
    out['browser'] = b.version
    try:
        t = b.tab()
        url = 'http://127.0.0.1:%d/' % proxy.port
        t.go(url)
        out['loaded'] = bool(ph3lib.wait(lambda: t.js(
            "return $$('button').some(b => txt(b) === 'Send') && document.body.innerText.includes(%s)"
            % json.dumps(proxy.build)), 30, 'the page to load'))
        out['ua'] = t.js('return navigator.userAgent')
        if webkit:  # the dead end must be in the way before the page is given a HEIC
            out['probe'] = t.js("try { await fetch('http://ph3-probe.invalid/'); return 'fetched' }"
                                " catch (e) { return String(e) }")
            if not any('ph3-probe.invalid' in l for l in b.nowhere.seen):  # connect-src 'self' refuses the fetch
                out['probe'] += '; then a picture: ' + t.js(
                    "return await new Promise(r => { const i = new Image(); i.onload = () => r('loaded');"
                    " i.onerror = () => r('failed'); i.src = 'http://ph3-probe.invalid/p.png' })")
            if not any('ph3-probe.invalid' in l for l in b.nowhere.seen):  # and img-src the picture: a page of its own
                out['probe'] += '; then a page of its own'
                b.tab().go('http://ph3-probe.invalid/')
            if not any('ph3-probe.invalid' in l for l in b.nowhere.seen):
                raise RuntimeError('the probe did not reach the dead end: stopped before the HEIC')
        doc = [e for e in t.events('Network.responseReceived') if e['response']['url'] == url]
        out['policy_header'] = {k.lower(): v for k, v in doc[0]['response']['headers'].items()}.get(
            'content-security-policy') if doc else None
        out['setting'] = t.js("return JSON.parse(localStorage.getItem('LlamaUi.config') || '{}').maxImageMPixels")

        t.pick(pics['jpeg'])
        out['photo_attached'] = bool(ph3lib.wait(lambda: t.js(
            "return $$('img').some(i => i.alt === 'photo-12mp.jpg' && i.naturalWidth > 0)"), 15, 'the preview'))
        out['photo'] = ask(t, proxy, Q_PHOTO)

        n_err = len(t.console())
        n_req = len(t.events('Network.requestWillBeSent'))
        n_fail = len(t.events('Network.loadingFailed'))
        t.pick(pics['heic'])
        time.sleep(5)
        out['heic_attached'] = t.js("return document.body.innerText.includes('photo-12mp.heic') ||"
                                    " $$('img').some(i => i.alt === 'photo-12mp.heic')")
        out['heic_console'] = [text for level, text in t.console()[n_err:] if level in ('error', 'warning')]
        reqs = {e['requestId']: e['request']['url'] for e in t.events('Network.requestWillBeSent')[n_req:]}
        out['heic_cdn_requests'] = [u for u in reqs.values() if 'jsdelivr' in u]
        out['heic_cdn_failures'] = [{'url': reqs.get(e['requestId']), 'error': e.get('errorText'),
                                     'blocked': e.get('blockedReason')}
                                    for e in t.events('Network.loadingFailed')[n_fail:]
                                    if 'jsdelivr' in (reqs.get(e['requestId']) or '')]
        out['heic_toasts'] = t.js("return $$('[data-sonner-toast]').map(txt)")
        out['heic_next'] = ask(t, proxy, Q_HEIC)

        offer = "return $$('button').some(b => txt(b) === 'Enable PDF as Images')"
        t.pick(pics['pdf'])
        out['pdf_attached'] = bool(ph3lib.wait(lambda: t.js(
            "return document.body.innerText.includes('note.pdf')"), 15, 'the PDF'))
        # The page offers, for 8 s after a PDF is added, to send its pages as pictures: left alone the first time.
        out['pdf_offer'] = bool(ph3lib.wait(lambda: t.js(offer), 6, 'the offer'))
        out['pdf'] = ask(t, proxy, Q_PDF)
        out['pdf']['text_has_word'] = WORD in json.dumps(out['pdf'].get('messages'))
        # Then the setting the offer turns on (pdfAsImage, the offer is made once), set as the settings dialog sets
        # it, the page opened again, and a second PDF: the page draws each page with pdf.js, in its worker, and
        # sends the pages as pictures.
        seen = t.js('return window.__phV')
        t.js("const c = JSON.parse(localStorage.getItem('LlamaUi.config')); c.pdfAsImage = true; "
             "localStorage.setItem('LlamaUi.config', JSON.stringify(c)); return 1")
        t.go(url)
        ph3lib.wait(lambda: t.js("return $$('button').some(b => txt(b) === 'Send')"), 30, 'the page again')
        out['pdfimg_setting'] = t.js("return JSON.parse(localStorage.getItem('LlamaUi.config')).pdfAsImage")
        t.pick(pics['pdf2'])
        try:
            ph3lib.wait(lambda: t.js("return $$('img').some(i => i.alt === 'note-2.pdf' && i.naturalWidth > 0)"), 15,
                        'the page drawn')
        except RuntimeError:
            pass
        out['pdfimg'] = ask(t, proxy, Q_PDF)
        out['pdfimg_drawn'] = bool(last_pictures(out['pdfimg']))
        out['violations'] = seen + t.js('return window.__phV')
        out['exceptions'] = t.exceptions()
    except Exception:
        out['error'] = traceback.format_exc()[-1500:]
    finally:
        out['nowhere'] = [l for l in getattr(getattr(b, 'nowhere', None), 'seen', []) if 'ph3-probe' not in l]
        b.close()
    return out


def verdict(r):
    """PH3a's pass condition (section 11), for one policy."""
    p = r.get('photo') or {}
    imgs = [part for m in (p.get('messages') or []) for part in (m.get('parts') or []) if part['type'] == 'image_url']
    small = bool(imgs) and all(i.get('size') and i['size'][0] * i['size'][1] <= 1_000_000 for i in imgs)
    cdn_refused = ((bool(r.get('heic_cdn_failures')) and all(f['blocked'] == 'csp' for f in r['heic_cdn_failures'])) or (
        any('jsdelivr' in v.get('blocked', '') for v in r.get('violations') or []) and not r.get('heic_cdn_requests'))) \
        and not any('jsdelivr' in l for l in r.get('nowhere') or [])
    return {'setting is 1': r.get('setting') == 1, 'loads': bool(r.get('loaded')),
            'picture sent at 1 MP or less': small, 'answered and shown': bool(p.get('answered') and p.get('shown')),
            'CDN import refused by the policy': cdn_refused,
            'PDF read and answered': bool((r.get('pdf') or {}).get('answered') and r['pdf'].get('text_has_word')
                                          and WORD in (r['pdf'].get('answer') or '').upper()),
            'PDF as pictures, answered': bool((r.get('pdfimg') or {}).get('answered') and last_pictures(r['pdfimg'])
                                              and WORD in (r['pdfimg'].get('answer') or '').upper())}


def last_pictures(a):
    """The pictures in the last message of a request, as the proxy saw them."""
    m = (a.get('messages') or [{}])[-1]
    return [p for p in m.get('parts') or [] if p['type'] == 'image_url']


def kinds(a):
    """Each message of a request: its role and its parts' types, or the type of its content."""
    return [(m.get('role'), [p['type'] for p in m['parts']] if 'parts' in m else m.get('content'))
            for m in a.get('messages') or []]


def main():
    webkit = '--webkit' in sys.argv[1:]
    stand_in = '--stand-in' in sys.argv[1:]
    names = [a for a in sys.argv[1:] if a not in ('--webkit', '--stand-in')]
    run = os.path.join(ph3lib.WS, 'runs', ('ph3a-webkit-' if webkit else 'ph3a-') + time.strftime('%Y%m%d-%H%M%S'))
    os.makedirs(os.path.join(run, 'pics'))
    pics = {'jpeg': os.path.join(run, 'pics', 'photo-12mp.jpg'), 'heic': os.path.join(run, 'pics', 'photo-12mp.heic'),
            'pdf': os.path.join(run, 'pics', 'note.pdf'), 'pdf2': os.path.join(run, 'pics', 'note-2.pdf')}
    ph3lib.make_jpeg(pics['jpeg'], 4032, 3024)
    ph3lib.make_heic(pics['jpeg'], pics['heic'])
    ph3lib.make_pdf(pics['pdf'], 'The secret word is %s.' % WORD)
    ph3lib.make_pdf(pics['pdf2'], 'The secret word is %s.' % WORD)
    engine = proxy = None
    results = []
    try:
        engine = ph3lib.StandIn(run) if stand_in else ph3lib.Engine(run)
        if stand_in:
            engine.say(WORD)
        proxy = ph3lib.Proxy(os.path.join(run, 'proxy'), engine.port, key=engine.key)
        proxy.build = engine.build
        props = engine.props()
        for name, pol in policies(inline_hash(proxy.port)):
            # WebKit is never given the page without a policy: it has no resolver rules, and the dead end alone
            # would stand between the page and the CDN.
            if (names and name not in names) or (webkit and not pol):
                continue
            proxy.set_policy(pol)
            r = one(run, proxy, name, pics, webkit)
            r['policy_text'] = pol
            r['pass'] = verdict(r)
            results.append(r)
            print(name, json.dumps(r['pass']), flush=True)
    finally:
        if proxy:
            proxy.stop()
        if engine:
            engine.stop()
    json.dump({'props_modalities': props.get('modalities'), 'pictures': {k: ph3lib.picture_size(v) if not k.startswith('pdf') else
                                                                          None for k, v in pics.items()},
               'results': results}, open(os.path.join(run, 'results.json'), 'w'), indent=1)
    with open(os.path.join(run, 'report.txt'), 'w') as f:
        f.write('PH3a, %s, llama-server b12359\'s page, %s; %s\n'
                % (time.strftime('%Y-%m-%d %H:%M'), 'a stand-in for the model' if stand_in else
                   'build %s with its vision part' % engine.build, results[0].get('browser') if results else '-'))
        f.write('the engine\'s /props modalities: %s\n' % json.dumps(props.get('modalities')))
        for r in results:
            f.write('\n== %s: %s\n' % (r['policy'], r['policy_text'] or '(no policy)'))
            for k, v in r['pass'].items():
                f.write('  %-34s %s\n' % (k, 'yes' if v else 'NO'))
            if r.get('error'):
                f.write('  error: %s\n' % r['error'])
                continue
            p = r['photo']
            f.write('  setting %s; header %s; user agent %s\n' % (r['setting'], r['policy_header'], r.get('ua')))
            if r.get('probe'):
                f.write('  the dead end: a probe to ph3-probe.invalid reached it (%s); what else reached it: %s\n'
                        % (r['probe'], r['nowhere']))
            f.write('  photo: sent %s; answer: %s\n' % (json.dumps([pt for m in p['messages'] or [] for pt in
                                                                    m.get('parts', []) if pt['type'] != 'text']),
                                                         p['answer'].strip()))
            f.write('  HEIC: attached %s; CDN requests %s; CDN failures %s; console %s; toasts %s\n'
                    % (r['heic_attached'], r['heic_cdn_requests'], r['heic_cdn_failures'], r['heic_console'],
                       r['heic_toasts']))
            f.write('  the question after the HEIC: the request held %s; answer: %s\n'
                    % (json.dumps(kinds(r['heic_next'])), r['heic_next']['answer'].strip()[:200]))
            f.write('  PDF: attached %s; offer to send pages as pictures %s; sent %s; answer: %s\n'
                    % (r['pdf_attached'], r['pdf_offer'],
                       json.dumps(r['pdf']['messages'][-1:] if r['pdf']['messages'] else None),
                       r['pdf']['answer'].strip()[:200]))
            f.write('  PDF as pictures (setting %s, drawn %s): its message held %s; answer: %s\n'
                    % (r['pdfimg_setting'], r['pdfimg_drawn'], json.dumps(last_pictures(r['pdfimg']) or kinds(r['pdfimg'])[-1:]),
                       r['pdfimg']['answer'].strip()[:200]))
            f.write('  refusals by the policy: %s\n' % json.dumps(r['violations']))
            f.write('  exceptions: %s\n' % json.dumps(r['exceptions']))
    print(open(os.path.join(run, 'report.txt')).read())
    print('run folder:', run)


main()
