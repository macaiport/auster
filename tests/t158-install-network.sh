# T158, the installer's half (docs/plans/home-network.md, 3.5 and section 5), by install_env and run_install, never
# job_install: a first install on a Mac whose VPN holds the default route asks its question with the home address,
# the router and the line that says where the server listens, and reads no default route; each of the three refusals
# is said for its network, and nothing is installed; and neither refusal of before the walk (a router Auster can see;
# turn the VPN off) appears in any output. Mutant: tests/mutants/T158d.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
PORTS='Wi-Fi=en0|Thunderbolt Bridge=bridge0|Thunderbolt 1=en1|Thunderbolt 2=en2'
plain_routes() { grep '^route ' "$STUB_LOG" | grep -v -e ' -ifscope ' | grep -c ' get ' | tr -d ' '; }
: > "$W/all"

: > "$STUB_LOG"
STUB_NET_DEFAULT=utun0 STUB_NET_SERVICES="Some VPN=|$PORTS" run_install $'no\nno\n' "$IR"
cat "$W/out" >> "$W/all"
same "$RC" 1 "a VPN holding the default route, the question answered no: exit 1"
says "Install for 4 people? Type yes, another number of people (1 to 4), or no:" "  ...the install came to its question"
says "  Address     an https:// address of Auster's own on the home network, at a port of its own" "  ...with the home address"
says "whose router is 00:00:5e:00:53:01. It listens nowhere else: not on another network, and not on a VPN this Mac uses." "  ...the router, and where the server listens"
same "$(plain_routes)" 0 "  ...and the default route was never read"

refused() { # LABEL SENTENCE VAR=VALUE...
  local l=$1 s=$2; shift 2
  printf 'no\nno\n' > "$W/answers"
  env "$@" HOME="$H" AU_TTY="$W/answers" /bin/bash -c "$(cat "$INSTALL_FX")" auster-install "$IR" > "$W/out" 2>&1; RC=$?
  cat "$W/out" >> "$W/all"
  [ "$RC" != 0 ] && ok "$l: the install is refused (exit $RC)" || bad "$l: exit 0"
  says "$s" "  ...in its sentence"
  grep -q 'Install for ' "$W/out" && bad "  ...yet it came to its question" || ok "  ...before any question of the install"
  [ -e "$DATA/builds" ] && bad "  ...yet builds/ was made" || ok "  ...and nothing was installed"
}
refused "no port with an address" \
  "This Mac has no network connection now. Auster serves only on the home network it is installed on: connect to it, then paste the line again." STUB_NET_IF=
refused "only a public address" \
  "This Mac's address on its Wi-Fi or wired network is not the kind a home router gives out (a private address). Auster serves only on a home network, so nothing was installed." STUB_NET_ADDR=203.0.113.7
refused "a router whose hardware address cannot be seen" \
  "This Mac cannot see its router's hardware address, which Auster records to know the home network. Nothing was installed." STUB_NET_ROUTER_MAC=
grep -q -e 'a router Auster can see' -e 'turn the VPN off' -e '(a VPN?)' "$W/all" && bad "a refusal of before the walk is still said" ||
  ok "neither refusal of before the walk is said anywhere"
done_
