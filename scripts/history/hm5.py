#!/usr/bin/python3 -I
"""HM5 of docs/plans/history.md: whether a tool can drive the engine's real page with no model.

    /usr/bin/python3 -I scripts/history/hm5.py mac|sim RUN

Through the committed front door's HTTPS listener, in front of the stub copy (stub-page.pl): the page starts; a tool
types into it, presses Send and reads the list of conversations; and the rows written after an answer streamed as the
stub has always streamed it (only delta.content) are compared with the rows after one streamed with the fields
b12359's llama-server adds (the stub's `full` and `reasoning` settings). RUN/hm5.json holds the rows' fields.
"""
import json, os, sys, time, uuid

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hmlib

ASK = '''await navOpen(); btn("New chat").click(); await S(500); await say(%s); await answered(); await S(800);
const id = location.hash.split("/").pop(); const s = await snap();
return {id, list: rows().map(r => txt(row(r))), shown: txt(document.querySelector("main") || document.body).slice(-200),
  conv: s.conversations.find(c => c.id === id), messages: s.messages.filter(m => m.convId === id)};'''


def fields(r):
    out = {'conversation': sorted(r['conv'])}
    for m in r['messages']:
        out.setdefault('%s/%s' % (m['type'], m['role']), sorted(m))
    return out


def main():
    kind, run = sys.argv[1], sys.argv[2]
    os.makedirs(run, exist_ok=True)
    mac = hmlib.TestMac(run)
    h = None
    try:
        person = mac.account('Test person')
        io = os.path.join(run, 'io')
        if kind == 'mac':
            h = hmlib.Mac(io, str(uuid.uuid4()), mac.code(person), mac)
        else:
            import hmsim
            h = hmsim.Phone(io, str(uuid.uuid4()), mac.code(person), mac)
        t0 = time.time()
        ok = h.wait_js('document.querySelector(".cm-content") && location.pathname === "/"', timeout=60, drive=False)
        res = {'started': bool(ok), 'start_s': round(time.time() - t0, 2),
               'title': h.js('return document.title;', drive=False)}
        plain = h.js(ASK % json.dumps('Plain stream'), timeout=120)
        mac.stub.set('full', '')
        mac.stub.set('reasoning', '3')
        full = h.js(ASK % json.dumps('Full stream'), timeout=120)
        mac.stub.set('full', None)
        mac.stub.set('reasoning', None)
        res.update(list=full['list'], plain=fields(plain), full=fields(full),
                   plain_assistant=[m for m in plain['messages'] if m['role'] == 'assistant'],
                   full_assistant=[m for m in full['messages'] if m['role'] == 'assistant'],
                   answered=[plain['shown'][-60:], full['shown'][-60:]])
        added = {k: sorted(set(v) - set(res['plain'].get(k, []))) for k, v in res['full'].items()}
        res['fields_added_by_full'] = added
        reqs = [r for r in mac.stub.requests() if r[2] == '/v1/chat/completions']
        res['chat_requests'] = len(reqs)
        json.dump(res, open(os.path.join(run, 'hm5.json'), 'w'), indent=1)
        print(json.dumps({k: res[k] for k in ('started', 'start_s', 'list', 'fields_added_by_full', 'chat_requests', 'answered')}, indent=1))
        for m in res['full_assistant']:
            print('full assistant row:', json.dumps({k: (v if len(json.dumps(v)) < 200 else '…') for k, v in m.items()}))
    finally:
        if h:
            try:
                h.cmd('quit', timeout=5)
            except Exception:
                pass
            h.kill()
        mac.stop()


if __name__ == '__main__':
    main()
