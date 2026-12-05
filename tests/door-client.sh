# The test client (docs/plans/front-door.md, section 11; exit criterion 4): bash and /usr/bin/curl by its path, with
# the Mac's root as its only trust, using only what docs/api.md says. It opens the trust step, pairs, keeps its
# credential, chats over TLS with an answer streamed, and is refused once its device is revoked. Sourced by
# tests/door-helpers.sh, which sets DNAME, HP (the HTTPS port), TP (the trust listener's), LP (the loopback
# listener's), DC_AT (the address the HTTPS listener is at) and DOOR (whose tls/root.crt is the one trust).
#
#   dc PATH [CURL ARGS]        a request to the HTTPS listener, https://$DNAME:$HP, the name pinned to $DC_AT
#   dc_trust_page [PATH]       the trust listener, by the Mac's name
#   dc_trust SESSION           the trust page's probe of /trusted; prints the status
#   dc_pair CODE JAR           the pairing page, then POST /pair with the code; prints the status. The credential
#                              lands in the cookie jar JAR, as a browser keeps it
#   dc_cred JAR                the credential in JAR, which a client that is not a browser sends as Bearer
#   dc_chat CRED [CONV]        a streamed chat answer, each event line stamped with its arrival in milliseconds
#   dc_local PATH [CURL ARGS]  the loopback listener, http://127.0.0.1:$LP
C=/usr/bin/curl

dc() {
  local p=$1 at=$DC_AT; shift
  case "$at" in *:*) at="[$at]" ;; esac
  "$C" -sS --max-time 20 --resolve "$DNAME:$HP:$at" --cacert "$DOOR/tls/root.crt" "$@" "https://$DNAME:$HP$p"
}

dc_trust_page() { "$C" -sS --max-time 20 --resolve "$DNAME:$TP:127.0.0.1" "http://$DNAME:$TP${1:-/start}"; }

dc_trust() { dc "/trusted?s=$1&n=1" -o /dev/null -w '%{http_code}'; }

dc_pair() {
  dc /pair -o /dev/null || return 1
  dc /pair -o "$2.answer" -w '%{http_code}' -c "$2" -b "$2" -H 'Content-Type: application/json' \
    -d "{\"code\":\"$1\"}"
}

dc_cred() { awk -F'\t' '$6 == "__Host-auster" { print $7 }' "$1" 2> /dev/null | tail -n 1; }

dc_stamp() { /usr/bin/perl -MTime::HiRes=time -ne 'BEGIN { $| = 1; $t0 = time } printf "%d %s", (time - $t0) * 1000, $_ if /^data:/'; }

dc_chat() {
  local conv=()
  [ -z "${2:-}" ] || conv=(-H "X-Conversation-Id: $2")
  dc /v1/chat/completions -N -H "Authorization: Bearer $1" -H 'Content-Type: application/json' ${conv[@]+"${conv[@]}"} \
    -d '{"messages":[{"role":"user","content":"Say hello."}],"stream":true}' | dc_stamp
}

dc_local() { local p=$1; shift; "$C" -sS --max-time 20 "$@" "http://127.0.0.1:$LP$p"; }
