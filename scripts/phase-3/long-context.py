# Phase 3 of Auster, by hand (docs/plans/coders-companion.md, section 5): the coding recipe's context range.
# For each size, a Python file of about that many tokens, made of numbered functions, with one line planted in
# the function halfway through; the question at the end asks which function sets it and to what. The engine's
# own chat template applies (/v1/chat/completions), as an editor's coding agent would meet it. Passes when the
# answer names both the function and the value. Development Mac only, like phase 1's scripts.
#
#   long-context.py <base URL> <key file> <run folder> <tokens> [<tokens> ...]
#
# The key file's first line is the key; it goes in a header and is never printed. Each reply is kept as
# <run folder>/long-<tokens>.json; the prompt is not kept, since this script makes it the same way each time.
# Prints one line per size, then "long context P/N".
import json, sys, urllib.request

url, keyfile, run = sys.argv[1:4]
sizes = [int(s) for s in sys.argv[4:]]
key = open(keyfile).readline().strip()
VALUE = "7413"


def post(path, body, timeout=900):
    req = urllib.request.Request(url + path, data=json.dumps(body).encode(), method="POST",
                                 headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.load(r)


def function(i, planted=False):
    lines = ["def handle_order_%d(request):" % i,
             "    user = load_user(request.user_id)",
             "    if not user.active:",
             "        return error(403)"]
    if planted:
        lines.append("    INVOICE_RETRY_LIMIT = %s" % VALUE)
    lines += ["    items = [item for item in user.cart if item.in_stock and item.region == %d]" % (i % 17),
              "    total = sum(item.price * item.quantity for item in items)",
              "    return render('order_%d.html', items=items, total=total)" % i,
              "", ""]
    return "\n".join(lines)


QUESTION = ("Which function in this file sets INVOICE_RETRY_LIMIT, and to what value? Answer in one line: "
            "the function's name, then the value.")
per = len(post("/tokenize", {"content": "".join(function(i) for i in range(1000, 1040))})["tokens"]) / 40.0
passed = 0
for n in sizes:
    count = int((n - 300) / per)
    mid = count // 2
    code = "".join(function(i, i == mid) for i in range(count))
    body = {"messages": [
                {"role": "system", "content": "You are a coding assistant working in the user's project."},
                {"role": "user", "content": "Here is a file from my project, orders.py:\n```python\n" + code
                                            + "```\n\n" + QUESTION}],
            "temperature": 0, "max_tokens": 64, "cache_prompt": False}
    try:
        reply = post("/v1/chat/completions", body)
    except Exception as e:
        print("~%d tokens: no reply (%s)" % (n, e))
        continue
    json.dump(reply, open("%s/long-%d.json" % (run, n), "w"), indent=1)
    answer = (reply.get("choices") or [{}])[0].get("message", {}).get("content") or ""
    t = reply.get("timings", {})
    ok = ("handle_order_%d" % mid) in answer and VALUE in answer
    passed += ok
    print("~%d tokens: %d read at %.0f tok/s (%.0f s), planted in function %d of %d: %s, %r" % (
        n, t.get("prompt_n", 0), t.get("prompt_per_second", 0), t.get("prompt_ms", 0) / 1000.0, mid, count,
        "found" if ok else "MISSED", " ".join(answer.split())[:100]))
print("long context %d/%d" % (passed, len(sizes)))
