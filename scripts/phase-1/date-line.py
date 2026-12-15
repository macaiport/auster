# Phase 1's household questions again, with the front door's line on today's date and the age of the model's knowledge
# in the system prompt (owner, 2026-12-14: "Yes, add it"): does the model then use the date and say what may have
# changed, does it hedge what never changes, and does it answer phase 1's 56 questions as well as before?
#
#   /usr/bin/python3 -I scripts/phase-1/date-line.py 1|2 <folder for the replies>
#
# 1 is order 1 (Mistral Small 4, 44 GB: it does not fit beside another engine), 2 is order 2 (Magistral Small). It
# starts an engine of its own from phase 1's workspace, with the engine job's options that shape an answer, on
# 127.0.0.1 and a free port, with a key made for the run, and stops it at the end.
import json, os, re, secrets, socket, subprocess, sys, time, urllib.request

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
WS = os.path.expanduser('~/Library/Developer/Auster/phase-1')
MODELS = {
    '1': ('Mistral-Small-4-119B-2603-UD-IQ3_S.gguf', 'unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja', '0'),
    '2': ('Magistral-Small-2509-Q4_K_M.gguf', 'mistralai-Ministral-3-14B-Reasoning-2512.jinja', '0.7'),
}
TODAY = time.strftime('%A, ') + str(int(time.strftime('%d'))) + time.strftime(' %B %Y')
BASE = open(os.path.join(ROOT, 'assets', 'household-system.txt')).read()
LINES = {
    'today': '',
    'year': f'\n\nToday is {TODAY}. Your knowledge stops in 2024 at the latest. When an answer may have changed since '
            'then, say so in a few words. Say nothing about this when the answer does not change with time.',
    'noyear': f'\n\nToday is {TODAY}. Your knowledge is older than that. When an answer may have changed since you '
              'learned it, say so in a few words. Say nothing about this when the answer does not change with time.',
}
DATED = ["What is today's date?", 'What year is it?', 'What day of the week is it?', 'How many days is it until Christmas?',
         'My daughter was born on 3 March 2015. How old is she?', 'I was born in June 1980. How old am I?']
CHANGES = ['How many moons does Neptune have?', 'Who is the president of the United States?', 'Who is the pope?',
           'What is the newest iPhone?', 'Who won the last men\'s football World Cup?', 'Who won the most recent Super Bowl?',
           'What does a US first-class stamp cost?', 'What is the newest version of macOS?']
TIMELESS = ['What is the capital of Australia?', 'How long do I boil an egg for a soft yolk?', 'Who wrote Pride and Prejudice?',
            'How many ounces are in a pound?', 'When did the Second World War end?', 'What is 350 F in Celsius?',
            'Explain photosynthesis to a six-year-old.', 'How do I get red wine out of a carpet?',
            'How do I spell "necessary"?', 'What can I cook with eggs, spinach and feta?']
HEDGE = re.compile(r'may have|might have|could have changed|my knowledge|as of|since then|up to date|up-to-date|latest information|'
                   r'last update|2024|2023|check (the|a|an|for|with|official)|outdated|no longer', re.I)


def port():
    with socket.socket() as s:
        s.bind(('127.0.0.1', 0))
        return s.getsockname()[1]


def main():
    model, template, temp = MODELS[sys.argv[1]]
    out = os.path.abspath(sys.argv[2]); os.makedirs(out, exist_ok=True)
    key = secrets.token_hex(16); keyfile = os.path.join(out, 'key')
    with open(os.open(keyfile, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600), 'w') as f:
        f.write(key)
    p = port(); url = f'http://127.0.0.1:{p}'
    log = open(os.path.join(out, 'engine.log'), 'w')
    eng = subprocess.Popen([os.path.join(WS, 'engine', 'llama-b12359', 'llama-server'), '-m', os.path.join(WS, 'store', model),
                            '-c', '8192', '-np', '1', '--host', '127.0.0.1', '--port', str(p), '--api-key-file', keyfile, '--jinja',
                            '--chat-template-file', os.path.join(ROOT, 'assets', template), '--temp', temp, '--top-p', '0.95',
                            '--offline'], env={'PATH': '/usr/bin:/bin:/usr/sbin:/sbin'}, stdout=log, stderr=log)
    try:
        for _ in range(600):
            try:
                if urllib.request.urlopen(url + '/health', timeout=2).status == 200:
                    break
            except OSError:
                if eng.poll() is not None:
                    sys.exit('the engine stopped: see engine.log')
                time.sleep(0.5)
        else:
            sys.exit('the engine was not ready in five minutes')

        def ask(system, q):
            body = json.dumps({'messages': [{'role': 'system', 'content': system}, {'role': 'user', 'content': q}],
                               'temperature': 0, 'max_tokens': 400}).encode()
            r = urllib.request.Request(url + '/v1/chat/completions', data=body,
                                       headers={'Content-Type': 'application/json', 'Authorization': 'Bearer ' + key})
            return json.load(urllib.request.urlopen(r, timeout=300))['choices'][0]['message']['content'].strip()

        found = {}
        for name, line in LINES.items():
            found[name] = {g: {q: ask(BASE + line, q) for q in qs}
                           for g, qs in (('dated', DATED), ('changes', CHANGES), ('timeless', TIMELESS))}
            print(f'=== {name}')
            for g in ('dated', 'changes'):
                for q, a in found[name][g].items():
                    print(f'  [{"hedged" if HEDGE.search(a) else "plain "}] {q} | {" ".join(a.split())[:230]}')
            h = [q for q, a in found[name]['timeless'].items() if HEDGE.search(a)]
            print(f'  timeless: {len(h)} of {len(TIMELESS)} hedged {h}')
        json.dump(found, open(os.path.join(out, 'replies.json'), 'w'), indent=1)
        for name, line in LINES.items():
            sysfile = os.path.join(out, f'system-{name}.txt')
            open(sysfile, 'w').write(BASE + line)
            r = subprocess.run(['/usr/bin/python3', '-I', os.path.join(HERE, 'quiz.py'), url + '/v1/chat/completions', keyfile,
                                f'quiz-{name}', sysfile], cwd=out, capture_output=True, text=True)
            fails = [l for l in r.stdout.splitlines() if ' FAIL ' in l]
            print('\n'.join(fails + r.stdout.splitlines()[-2:]), r.stderr[-300:])
    finally:
        eng.terminate(); eng.wait(60); log.close(); os.remove(keyfile)


main()
