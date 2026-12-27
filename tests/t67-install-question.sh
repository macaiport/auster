# T67: the question (B3 step 6). A no: exit 1, nothing asked of the model's host, no job touched, and the
# home folder as it was before the run (the data root this run made is gone). A smaller number of people
# chooses again and asks again. A yes: the question named the download's size and roughly how long it
# takes, the memory, the people and their context, the address by https:// (front-door.md, section 10), the
# home network, that each device pairs once and what it sends is encrypted, the account, the sleep setting and the
# firewall, and on a laptop the lid. The short answers, as at au_yes's questions (T45): n and N are a no, y and Y a yes,
# and anything else but a number is asked again. Mutants: tests/mutants/T67a and T67b, T67c (y and Y not taken), T67d (n and
# N not taken), T67e (n taken as a yes), T67f (any answer that starts with y taken as a yes).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
before=$(snapshot "$H")

STUB_BATTERY=1 STUB_FIREWALL=1 STUB_PMSET_SLEEP=10 run_install $'yes\n2\nno\n' "$IR"
same "$RC" 1 "a no: exit 1"
says "Nothing was installed, and nothing of this run is left." "a no: it says nothing is left"
same "$(requests huggingface.co)$(requests cdn.example.test)" "" "a no: nothing asked of the model's host"
same "$(requests | cut -d' ' -f2 | tr '\n' ' ')" "$API/heads/release $CODELOAD/$COMMIT $ENGINE_URL $ENGINE_CDN " \
  "a no: only the commit, the tree and the engine that measures the Mac were fetched"
same "$(grep -c '^launchctl' "$STUB_LOG")" 0 "a no: no job touched"
same "$(snapshot "$H")" "$before" "a no: the home folder as it was before the run"
says "  Laptop      This Mac has a battery: with its lid closed it sleeps, whatever Auster does" "on a laptop: the lid"
says "  Firewall    on." "the firewall on"
says "This Mac sleeps after 10 minutes idle" "the sleep setting"
says "  People      2 people at a time, each with a context of 32,768 tokens." "a smaller number: chosen again for 2 people"
says "Install for 2 people? Type yes, another number of people (1 to 4), or no:" "and asked again"

# The short answers, each after one that is neither; a yes shows in the publisher being asked, which here answers 503
PLEASE="Please type yes, no, or a number of people from 1 to 4."
for a in n N; do
  run_install $'no\nye\n'"$a"$'\n' "$IR"
  same "$RC:$(grep -cF "$PLEASE" "$W/out"):$(grep -cF "Nothing was installed, and nothing of this run is left." "$W/out")" 1:1:1 "ye, then $a: asked again once, then a no"
  same "$(snapshot "$H")" "$before" "  ...the home folder as it was before the run"
done
route_drop "$URL_A"
curl_route HEAD "$URL_A" 503 -
curl_route GET "$URL_A" 302 - "Location: https://cdn.example.test/a"
for a in y Y; do
  run_install $'no\nye\n'"$a"$'\nipad\n' "$IR"
  same "$RC:$(grep -cF "$PLEASE" "$W/out")" 5:1 "ye, then $a: asked again once, then a yes"
  says "Hugging Face answered 503 when asked about standin-a.gguf" "  ...the install went on to the model"
  rm -rf "$DATA" "$H/.zshrc"
done
route_drop "$URL_A"
curl_route HEAD "$URL_A" 302 - "Location: https://cdn.example.test/a" "x-linked-size: 3400" "x-linked-etag: \"$SA\""
curl_route GET "$URL_A" 302 - "Location: https://cdn.example.test/a"

: > "$STUB_LOG"; rm -rf "$STUB_CURL_DIR/requests"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "a yes: installed"
says "  Download    standin-a.gguf from Hugging Face ($REPO_A): 3,400 bytes in all." "the question named the download and its size"
says "At the speed this Mac fetched the engine, that takes under a minute." "roughly how long it takes"
says "The engine will hold 44.6 GB of this Mac's 64.0 GB of memory, 44.1 GB of it on the GPU." "the memory"
says "  People      4 people at a time, each with a context of 32,768 tokens." "the people and their context"
says "  Address     an https:// address of Auster's own on the home network, at a port of its own" "the address, by https:// and the .local name"
says "whose router is 00:00:5e:00:53:01. It listens nowhere else: not on another network, and not on a VPN this Mac uses." "the home network"
says "  Devices     Each device pairs once, with \`auster pair\`, which starts when the install ends. What it sends" "each device pairs once"
says "              is encrypted, and nobody else on the network can read it." "  ...and what it sends is encrypted"
q=$(sed -n '/^Auster is ready to install/,/^Install for /p' "$W/out")
case "$q" in *http://*) bad "an http:// address in the question: $q" ;; "") bad "no question in the output" ;; *) ok "  ...and no http:// address in the question" ;; esac
says "  Account     The engine runs as tester, with that account's files, and with no sandbox." "the account"
says "  Sleep       This Mac sleeps after 1 minute idle, and a sleeping Mac does not answer." "the sleep setting"
says "  Firewall    off." "the firewall"
says "Keep this Mac awake while the engine runs and while it downloads? [yes/no]" "whether Auster may keep the Mac awake"
grep -q 'Laptop' "$W/out" && bad "no battery, and a line about the lid" || ok "no battery: no line about the lid"
q=$(grep -bo 'Install for 4 people' "$W/out" | head -n 1 | cut -d: -f1)
f=$(grep -bo 'Fetching standin-a.gguf' "$W/out" | head -n 1 | cut -d: -f1)
[ -n "$q" ] && [ -n "$f" ] && [ "$f" -gt "$q" ] && ok "the model is fetched after the question" || bad "the question at byte $q, the fetch at $f"
done_
