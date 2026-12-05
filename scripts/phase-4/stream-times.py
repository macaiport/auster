# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M5 and M6): one streamed chat answer, and when
# each of its chunks arrived, to see whether anything between the client and the engine holds them back.
#
#   stream-times.py <base URL> <root.crt, or - for plain HTTP> <key file, or -> [<TLS name>] [<label>]
#
# Over HTTPS the root given is the only one trusted, and <TLS name> is the name checked (the connection itself goes
# to the URL's address). The key file's first line is the key; it goes in a header and is never printed. Prints
# one line: the label, the TLS version, the status, the time to the first chunk, the number of chunks, and their
# gaps: the median, the largest, and how many came within 5 ms of the one before, which a buffering proxy makes many.
# CUT=<seconds> in the environment closes the connection that long after the request instead, as a client that
# goes away does, and asks for a long answer; the engine should then stop writing it. CONV=<id> sends the id as
# X-Conversation-Id, as the chat page does, which asks the engine to keep the answer going after the client leaves.
import http.client, json, os, socket, ssl, sys, time, urllib.parse

url, cafile, keyfile = sys.argv[1:4]
name = sys.argv[4] if len(sys.argv) > 4 and sys.argv[4] != "-" else None
label = sys.argv[5] if len(sys.argv) > 5 else url
u = urllib.parse.urlsplit(url)
sock = socket.create_connection((u.hostname, u.port), timeout=600)
tls = "plain HTTP"
if u.scheme == "https":
    ctx = ssl.create_default_context(cafile=cafile)
    sock = ctx.wrap_socket(sock, server_hostname=name or u.hostname)
    tls = "%s %s" % (sock.version(), sock.cipher()[0])
conn = http.client.HTTPConnection(u.hostname, u.port, timeout=600)
conn.sock = sock
headers = {"Content-Type": "application/json"}
if keyfile != "-":
    headers["Authorization"] = "Bearer " + open(keyfile).readline().strip()
if os.environ.get("CONV"):
    headers["X-Conversation-Id"] = os.environ["CONV"]
body = {"messages": [{"role": "user", "content": "Count from one to thirty in words, separated by commas."}],
        "max_tokens": 100, "temperature": 0, "stream": True}
cut = float(os.environ.get("CUT", "0"))
if cut:
    body["max_tokens"] = 600
    body["messages"][0]["content"] = "Count from one to three hundred in words, separated by commas."
t0 = time.time()
conn.request("POST", "/v1/chat/completions", json.dumps(body), headers)
r = conn.getresponse()
times = []
while True:
    line = r.readline()
    if not line:
        break
    if line.startswith(b"data:") and b"[DONE]" not in line:
        times.append(time.time())
    if cut and time.time() - t0 > cut:
        sock.close()
        print("%s: %s, status %d, closed by the client after %.2f s and %d chunks" % (
            label, tls, r.status, time.time() - t0, len(times)))
        sys.exit(0)
gaps = sorted(1000 * (b - a) for a, b in zip(times, times[1:]))
if not times:
    print("%s: %s, status %d, no chunks" % (label, tls, r.status))
    sys.exit(1)
print("%s: %s, status %d, %s, first chunk after %.2f s, %d chunks over %.2f s, gaps median %.0f ms, "
      "largest %.0f ms, %d of %d within 5 ms" % (
          label, tls, r.status, r.getheader("Content-Type"), times[0] - t0, len(times), times[-1] - times[0],
          gaps[len(gaps) // 2] if gaps else 0, gaps[-1] if gaps else 0, sum(g < 5 for g in gaps), len(gaps)))
