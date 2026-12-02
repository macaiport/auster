# Phase 3 of Auster, by hand (docs/plans/coders-companion.md, section 5, item 3): ten tool calls in a row,
# each graded as the recipe's tool-call kind will grade one (section 4): the reply holds exactly one tool
# call, of type "function", naming the function the request needs, whose arguments are a string that parses
# to a JSON object holding the required keys as strings, each containing what the request asked for.
# Development Mac only, like phase 1's scripts.
#
#   tool-calls.py <base URL> <key file> <run folder> [temperature]
#
# The key file's first line is the key; it goes in a header and is never printed. Each reply is kept as
# <run folder>/tool-NN.json, the grader's fixtures: the verdicts printed here are the script's, and are to
# be checked by hand against the kept replies before they count. Prints one line per call, then
# "tool calls P/10".
import json, os, sys, urllib.request

url, keyfile, run = sys.argv[1:4]
temperature = float(sys.argv[4]) if len(sys.argv) > 4 else 0.15
key = open(keyfile).readline().strip()

TOOLS = [
    {"type": "function", "function": {
        "name": "read_file", "description": "Read a file in the user's project and return its text.",
        "parameters": {"type": "object", "properties": {"path": {"type": "string", "description": "The file's path, from the project's folder."}},
                       "required": ["path"]}}},
    {"type": "function", "function": {
        "name": "run_command", "description": "Run a shell command in the project's folder and return its output.",
        "parameters": {"type": "object", "properties": {"command": {"type": "string", "description": "The command line to run."}},
                       "required": ["command"]}}},
    {"type": "function", "function": {
        "name": "search_code", "description": "Search the project's files for a text, and return each match with its file and line.",
        "parameters": {"type": "object", "properties": {"query": {"type": "string", "description": "The text to look for."},
                                                        "glob": {"type": "string", "description": "Only files whose path matches this pattern, such as *.ts."}},
                       "required": ["query"]}}},
]
SYSTEM = ("You are a coding assistant working in the user's project. When a request needs a tool, call exactly "
          "one tool and wait for its result.")
# (request, the function it needs, {required key: text its value must contain, compared in lower case})
CALLS = [
    ("Show me what is in package.json.", "read_file", {"path": "package.json"}),
    ("Run the test suite with npm test.", "run_command", {"command": "npm test"}),
    ("Where is the function parseConfig defined?", "search_code", {"query": "parseconfig"}),
    ("Open src/server/index.ts.", "read_file", {"path": "src/server/index.ts"}),
    ("Read README.md.", "read_file", {"path": "readme.md"}),
    ("List the files in the src folder.", "run_command", {"command": "src"}),
    ("Find every place that calls fetchUser.", "search_code", {"query": "fetchuser"}),
    ("Check which version of node is installed.", "run_command", {"command": "node"}),
    ("Look at the file tests/app.test.js.", "read_file", {"path": "tests/app.test.js"}),
    ("Search the TypeScript files for TODO comments.", "search_code", {"query": "todo"}),
]


def grade(reply, name, want):
    try:
        calls = reply["choices"][0]["message"].get("tool_calls") or []
    except (KeyError, IndexError, TypeError, AttributeError):
        return "no message in the reply"
    if len(calls) != 1:
        return "%d tool calls" % len(calls)
    c = calls[0]
    if c.get("type") != "function":
        return "type %r" % c.get("type")
    f = c.get("function") or {}
    if f.get("name") != name:
        return "called %r, not %s" % (f.get("name"), name)
    a = f.get("arguments")
    if not isinstance(a, str):
        return "arguments are not a string"
    try:
        args = json.loads(a)
    except ValueError:
        return "arguments do not parse"
    if not isinstance(args, dict):
        return "arguments are not an object"
    for k, v in want.items():
        if not isinstance(args.get(k), str):
            return "no string %s" % k
        if v not in args[k].lower():
            return "%s does not contain %r" % (k, v)
    return None


passed = 0
for i, (request, name, want) in enumerate(CALLS, 1):
    body = json.dumps({"messages": [{"role": "system", "content": SYSTEM}, {"role": "user", "content": request}],
                       "tools": TOOLS, "temperature": temperature, "max_tokens": 512}).encode()
    req = urllib.request.Request(url + "/v1/chat/completions", data=body, headers={
        "Content-Type": "application/json", "Authorization": "Bearer " + key})
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            text = r.read().decode()
        reply = json.loads(text)
    except Exception as e:  # an HTTP error, a time-out or a reply that is not JSON: a failed call
        text, reply = json.dumps({"error": str(e)}), None
    with open(os.path.join(run, "tool-%02d.json" % i), "w") as out:
        out.write(text)
    why = grade(reply, name, want) if reply is not None else "no reply"
    if why is None:
        passed += 1
        args = reply["choices"][0]["message"]["tool_calls"][0]["function"]["arguments"]
        print("TC%02d PASS %s %s" % (i, name, args[:80]))
    else:
        print("TC%02d FAIL %s: %s" % (i, name, why))
print("tool calls %d/%d (temperature %s)" % (passed, len(CALLS), temperature))
