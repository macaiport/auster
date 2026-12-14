#!/usr/bin/python3 -I
# The photos plan's measurements (docs/plans/photos.md, section 11, PH3a and PH3b): a proxy of a few lines in front of
# the test engine, on 127.0.0.1 at a port the system picks, written to DIR/port.
#
#   /usr/bin/python3 -I scripts/photos/proxy.py DIR ENGINE-PORT
#
# PH3a puts it between the browser and the engine, where the front door would be: it sets the page's policy on the
# chat page's files (door/routes.go, pageFile) from DIR/policy, read at each request (absent or empty: no header), and,
# when DIR/key exists, takes off what the front door takes off (door/engine.go, newEngine) and gives the engine's key.
# PH3b puts it between the built front door and the engine, with no policy and no key: it changes nothing there.
# Either way it records each request it passed in DIR/log, one JSON object a line once the answer is passed: its
# number, method, path, status and body's length; and for POST /v1/chat/completions the parts of each message, a
# picture as its type, its width and height read from its own bytes, and its length, the picture itself kept as
# DIR/img-<n>-<i>.<ext>, and the answer's words. A request the front door refused never reaches it.
import base64, http.client, http.server, json, os, socketserver, sys, threading

DIR, EPORT = sys.argv[1], int(sys.argv[2])
STRIP = ('cookie', 'authorization', 'origin', 'proxy-authorization', 'forwarded', 'x-forwarded-for',
         'x-forwarded-host', 'x-forwarded-proto', 'referer')
HOP = ('connection', 'keep-alive', 'transfer-encoding', 'te', 'trailer', 'upgrade', 'proxy-connection')
lock = threading.Lock()
count = [0]


def page_file(p):
    """door/routes.go, pageFile: /, anything under /_app/ or /recommended-mcp/, a path of one segment with an ending."""
    if p == '/':
        return True
    if os.path.normpath(p) != p:
        return False
    if p.startswith('/_app/') or p.startswith('/recommended-mcp/'):
        return True
    seg = p[1:]
    return '/' not in seg and any(seg.endswith(e) and len(seg) > len(e)
                                  for e in ('.js', '.json', '.webmanifest', '.png', '.svg', '.ico'))


def size_of(b):
    """A picture's width and height from its own bytes: PNG, JPEG, GIF, WebP; None for anything else."""
    if b[:8] == b'\x89PNG\r\n\x1a\n':
        return int.from_bytes(b[16:20], 'big'), int.from_bytes(b[20:24], 'big')
    if b[:6] in (b'GIF87a', b'GIF89a'):
        return int.from_bytes(b[6:8], 'little'), int.from_bytes(b[8:10], 'little')
    if b[:4] == b'RIFF' and b[8:12] == b'WEBP' and b[12:16] == b'VP8X':
        return 1 + int.from_bytes(b[24:27], 'little'), 1 + int.from_bytes(b[27:30], 'little')
    if b[:2] == b'\xff\xd8':
        i = 2
        while i + 9 < len(b):
            if b[i] != 0xff:
                return None
            m, n = b[i + 1], int.from_bytes(b[i + 2:i + 4], 'big')
            if 0xc0 <= m <= 0xcf and m not in (0xc4, 0xc8, 0xcc):
                return int.from_bytes(b[i + 7:i + 9], 'big'), int.from_bytes(b[i + 5:i + 7], 'big')
            i += 2 + n
    return None


def chat_parts(body, n):
    try:
        msgs = json.loads(body).get('messages') or []
    except (ValueError, AttributeError):
        return 'not json'
    out, k = [], 0
    for m in msgs:
        c = m.get('content') if isinstance(m, dict) else None
        if not isinstance(c, list):
            out.append({'role': m.get('role') if isinstance(m, dict) else None, 'content': type(c).__name__})
            continue
        parts = []
        for p in c:
            t = p.get('type') if isinstance(p, dict) else None
            e = {'type': t}
            if t == 'text':
                e['chars'], e['head'] = len(p.get('text') or ''), (p.get('text') or '')[:160]
            elif t == 'image_url':
                u = (p.get('image_url') or {}).get('url') or ''
                e['url'] = u[:40]
                if u.startswith('data:') and ';base64,' in u:
                    raw = base64.b64decode(u.split(',', 1)[1])
                    k += 1
                    ext = u[5:u.index(';')].split('/')[-1]
                    open(os.path.join(DIR, 'img-%d-%d.%s' % (n, k, ext)), 'wb').write(raw)
                    e.update(mime=u[5:u.index(';')], bytes=len(raw), size=size_of(raw))
            elif t:
                e['keys'] = sorted(p)
            parts.append(e)
        out.append({'role': m.get('role'), 'parts': parts})
    return out


def answer_of(b):
    """The answer's words: the content of each streamed event, or of the one answer when not streamed."""
    out = []
    for line in b.decode('utf-8', 'replace').splitlines():
        line = line.strip()
        try:
            d = json.loads(line[5:] if line.startswith('data:') else line)
        except ValueError:
            continue
        for ch in d.get('choices') or [] if isinstance(d, dict) else []:
            out.append((ch.get('delta') or ch.get('message') or {}).get('content') or '')
    return ''.join(out)


class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def go(self):
        with lock:
            count[0] += 1
            n = count[0]
        ln = int(self.headers.get('Content-Length') or 0)
        body = self.rfile.read(ln) if ln else None
        path = self.path.split('?', 1)[0]
        key = os.path.join(DIR, 'key')
        h = {k: v for k, v in self.headers.items() if k.lower() not in HOP}
        if os.path.exists(key):
            h = {k: v for k, v in h.items() if k.lower() not in STRIP}
            h['Authorization'] = 'Bearer ' + open(key).read().split()[0]
        rec = {'n': n, 'method': self.command, 'path': path, 'length': ln}
        if self.command == 'POST' and path == '/v1/chat/completions' and body:
            rec['messages'] = chat_parts(body, n)
        c = http.client.HTTPConnection('127.0.0.1', EPORT, timeout=600)
        c.request(self.command, self.path, body=body, headers=h)
        r = c.getresponse()
        rec['status'] = r.status
        self.send_response_only(r.status, r.reason)
        for k, v in r.getheaders():
            if k.lower() not in HOP and k.lower() != 'content-security-policy':
                self.send_header(k, v)
        pol = os.path.join(DIR, 'policy')
        policy = open(pol).read().strip() if os.path.exists(pol) else ''
        if policy and page_file(path):
            self.send_header('Content-Security-Policy', policy)
        self.send_header('Connection', 'close')
        self.end_headers()
        seen = b''
        while True:
            b = r.read1(65536) if hasattr(r, 'read1') else r.read(65536)
            if not b:
                break
            if 'messages' in rec:
                seen += b
            self.wfile.write(b)
            self.wfile.flush()
        c.close()
        if 'messages' in rec:
            rec['answer'] = answer_of(seen)
        with lock:
            with open(os.path.join(DIR, 'log'), 'a') as f:
                f.write(json.dumps(rec) + '\n')

    do_GET = do_POST = do_DELETE = do_HEAD = do_OPTIONS = go


class S(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True


s = S(('127.0.0.1', 0), H)
with open(os.path.join(DIR, 'port.t'), 'w') as f:
    f.write(str(s.server_address[1]))
os.rename(os.path.join(DIR, 'port.t'), os.path.join(DIR, 'port'))
s.serve_forever()
