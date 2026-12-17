# T181: the door job (docs/plans/front-door.md, sections 6, 9 and 15: Renewal, Away from home and `--any`, The old
# address), run directly as launchd runs it, with the stubs first on PATH for the network, the name and the clock. Its
# program, jobs/frontdoor, is a stand-in that records how it was started and then runs the committed program with the
# same arguments, its listeners moved to loopback addresses at ports the system picks.
# - On the home network: door/start says serving, with the address, the trust listener's address and the .local name;
#   the program gets the HTTPS listener at the home address and the HTTPS port, the trust listener at the home address
#   and the old port, the loopback listener at the old port, the engine at 127.0.0.1 at its port from door/ports, the
#   recipe, the data root, door/bound, this boot's session and the Mac's name, and an environment of PATH alone; it starts, and the trust page answers on its
#   trust listener. A certificate that is current is left as it is.
# - Away from home: other-router (docs/plans/own-address.md, section 3), or no-network, and no program; under `--any` away from home, serving with no trust
#   listener (`--trust none`, and the program's bound record says none); under `--any` at home, the trust listener.
# - Ports that do not read, or that repeat, give `ports`; the address, door/name, is T270's.
# - Renewal: another address in door/name, or 29 days left, gives a new certificate for the name alone, with the same key, signed with
#   sha256 for 397 days, followed by the intermediate, which the root verifies; 31 days left keeps it. One that cannot
#   be made gives `cert`, and the old certificate stays.
# - door/ of another mode, or nothing serving: nothing written.
# - logs/door.log at its cap is set aside as logs/door.log.old, and the job and the program write a new one.
# Mutants: T181a (no renewal), T181b (a new key at renewal), T181c (the network check skipped: any network served),
# T181d (the old port left closed), T181e (the program given the job's whole environment), T181f (this boot's session not
# handed over), T181g (the Mac's name not handed over).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
. "$TESTS/door-helpers.sh"
JPID=
job_end() {
  [ -z "$JPID" ] || { pkill -P "$JPID" 2> /dev/null; kill "$JPID" 2> /dev/null; wait "$JPID" 2> /dev/null; }
  JPID=
}
trap 'job_end; door_cleanup; stub_cleanup' EXIT
door_fixture && engine_up || { bad "the fixture did not start"; done_; }
J="$DDATA/jobs"
mkdir -p "$J" "$DDATA/builds/$RECIPE"
cp "$ROOT/common/auster-door" "$J/auster-door"
: > "$DDATA/builds/$RECIPE/serving"
printf 'auster-record 1\ngpu-mib\t49152\nmemory-bytes\t68719476736\nmacos\t27.2\nmeasured\t2026-12-01T00:00:00Z\nrouter\t00:00:5e:00:53:01\nkeep-awake\tno\n' \
  > "$DDATA/builds/mac"
rec "$DOOR/ports" https 8485 old 8484 engine "$EPORT"
cat > "$J/frontdoor" <<EOF
#!/bin/bash
printf '%s\n' "\$@" > '$DW/fd-args'
env > '$DW/fd-env'
a=()
while [ \$# -gt 0 ]; do
  case "\$1" in
    --https) a+=(--https 127.0.0.1:0); shift 2 ;;
    --trust) if [ "\$2" = none ]; then a+=(--trust none); else a+=(--trust 127.0.0.1:0); fi; shift 2 ;;
    --loopback) a+=(--loopback 0); shift 2 ;;
    *) a+=("\$1"); shift ;;
  esac
done
exec '$FD' "\${a[@]}"
EOF
chmod 755 "$J/frontdoor"

job() { # [VAR=VALUE...] -> the door job in the background, as launchd runs it; waits for door/start, and for door/bound
  # when it says serving
  job_end
  rm -f "$DOOR/start" "$DOOR/bound" "$DW/fd-args" "$DW/fd-env"
  env "$@" /bin/bash "$J/auster-door" >> "$DW/job.out" 2>&1 &
  JPID=$!
  wait_file "$DOOR/start" 150 || return 1
  [ "$(field code)" != serving ] || wait_file "$DOOR/bound" 100
}
field() { sed -n "s/^$1	//p" "$DOOR/start" 2> /dev/null; }
arg() { awk -v o="$1" 'f { print; exit } $0 == o { f = 1 }' "$DW/fd-args" 2> /dev/null; }
crt() { $O x509 -in "$DOOR/tls/server.crt" -noout "$@" 2> /dev/null; }
san() { crt -text | awk '/X509v3 Subject Alternative Name/ { getline; gsub(/^ +| +$/, ""); print; exit }'; }
pub() { crt -pubkey; }
second() { awk 'n { print } /END CERTIFICATE/ { n = 1 }' "$DOOR/tls/server.crt"; }
short_cert() { # DAYS NAME -> door/tls/server.crt for NAME, DAYS long, with the key it has, as the installer makes it
  local t; t=$(mktemp -d "$DW/c.XXXXXX")
  printf '%s\n' '[req]' 'distinguished_name = dn' '[dn]' '[s]' 'basicConstraints = critical, CA:FALSE' \
    'extendedKeyUsage = serverAuth' "subjectAltName = DNS:$2" > "$t/c.cnf"
  $O req -new -sha256 -key "$DOOR/tls/server.key" -subj "/CN=$2" -config "$t/c.cnf" -out "$t/c.csr" &&
    $O x509 -req -sha256 -in "$t/c.csr" -CA "$DOOR/tls/ca.crt" -CAkey "$DOOR/tls/ca.key" -set_serial 7 -days "$1" \
      -extfile "$t/c.cnf" -extensions s -out "$t/leaf.crt" 2> /dev/null && cat "$t/leaf.crt" "$DOOR/tls/ca.crt" > "$DOOR/tls/server.crt"
  rm -rf "$t"
}
KEYPUB=$($O pkey -in "$DOOR/tls/server.key" -pubout 2> /dev/null)
RD=$(cd "$DDATA" && pwd -P)

# On the home network
cp "$DOOR/tls/server.crt" "$DW/before.crt"
job STUB_COMPUTERNAME='Someone’s  Mac é'
same "$(field code):$(field address):$(field trust):$(field name)" serving:10.0.0.5:10.0.0.5:test-mac.local \
  "on the home network door/start says serving, at the home address, the trust listener there, and the .local name"
same "$(arg --https) $(arg --trust) $(arg --loopback) $(arg --engine)" "10.0.0.5:8485 10.0.0.5:8484 8484 127.0.0.1:$EPORT" \
  "the program gets HTTPS at the home address and port, the trust page at the home address and the old port, loopback at the old port, and the engine's port"
same "$(arg --data)|$(arg --name)|$(arg --recipe)|$(arg --bound)" "$RD|test-mac.local|$RECIPE|$RD/door/bound" \
  "and the data root, the name, the recipe and door/bound"
same "$(arg --boot)|$(arg --mac)" "$(field boot)|Someone’s  Mac é" "and this boot's session, and the name in System Settings as it stands there"
[[ $(field boot) =~ ^[0-9A-Fa-f-]{36}$ ]] && ok "  ...a session, as door/start has it" || bad "  ...door/start has no boot session: $(field boot)"
same "$(grep -v '^_=' "$DW/fd-env" | grep -v '^SHLVL=\|^PWD=\|^OLDPWD=')" "PATH=/usr/bin:/bin:/usr/sbin:/sbin" "with an environment of PATH alone"
TP=$(sed -n 's/^trust	//p' "$DOOR/bound")
case "$TP" in
  [1-9]*) s=$(/usr/bin/curl -s -o "$DW/page" -w '%{http_code}' "http://127.0.0.1:$TP/")
    [ "$s" = 200 ] && grep -qi 'auster' "$DW/page" && ok "the program starts, and its trust listener serves the trust page" ||
      bad "the trust listener answered $s: $(head -c 300 "$DW/page")" ;;
  *) bad "the program did not start with a trust listener: $(cat "$DOOR/bound" 2> /dev/null) $(tail -n 3 "$DW/job.out")" ;;
esac
cmp -s "$DW/before.crt" "$DOOR/tls/server.crt" && ok "a certificate that is current is kept" || bad "a current certificate was made again"
job_end

# Away from home, and --any
job STUB_NET_ROUTER_MAC=0:0:5e:0:53:2
same "$(field code):$(field address):$(field trust)" other-router:-:- "on another network: other-router"
sleep 0.3; [ -e "$DW/fd-args" ] && bad "and the program started" || ok "and no program"
job STUB_NET_ADDR=
same "$(field code):$(field address)" no-network:- "with no network: no-network"
printf 'auster-record 1\tany\n' > "$DDATA/builds/network"
job STUB_NET_ROUTER_MAC=0:0:5e:0:53:2
same "$(field code):$(field address):$(field trust)" serving:10.0.0.5:- "under --any away from home: serving, with no trust listener"
same "$(arg --https):$(arg --trust)" 10.0.0.5:8485:none "the program gets the network's address, and --trust none"
same "$(sed -n 's/^trust	//p' "$DOOR/bound")" - "and opens no trust listener"
job
same "$(field trust):$(arg --trust)" 10.0.0.5:10.0.0.5:8484 "under --any at home, the trust listener"
rm -f "$DDATA/builds/network"

# Ports
cp "$DOOR/ports" "$DW/ports"
rm "$DOOR/ports"
job
same "$(field code)" ports "no door/ports: ports"
rec "$DOOR/ports" https 8485 old 8485 engine "$EPORT"
job
same "$(field code)" ports "ports that repeat: ports"
printf 'auster-record 2\nhttps\t8485\nold\t8484\nengine\t%s\n' "$EPORT" > "$DOOR/ports"
job
same "$(field code)" ports "ports of a newer format: ports"
cp "$DW/ports" "$DOOR/ports"

# Renewal
is_named() { printf 'auster-record 1\nname\t%s\n' "$1" > "$DOOR/name"; }
is_named other-mac
job
same "$(field code):$(field name):$(arg --name)" serving:other-mac.local:other-mac.local "another address: serving under it"
same "$(san)" DNS:other-mac.local "with a new certificate for that name alone"
same "$(pub)" "$KEYPUB" "with the same key"
crt -text | grep -q 'Signature Algorithm: ecdsa-with-SHA256' && ok "signed with sha256" || bad "not signed with sha256"
crt -text | grep -A1 'Extended Key Usage' | grep -q 'TLS Web Server Authentication' && ok "for serverAuth" || bad "not for serverAuth"
crt -checkend $((396 * 86400)) > /dev/null && ! crt -checkend $((398 * 86400)) > /dev/null && ok "for 397 days" ||
  bad "not for 397 days: $(crt -enddate)"
same "$(second)" "$(cat "$DOOR/tls/ca.crt")" "followed by the intermediate"
$O verify -CAfile "$DOOR/tls/root.crt" -untrusted "$DOOR/tls/ca.crt" -purpose sslserver "$DOOR/tls/server.crt" > /dev/null 2>&1 &&
  ok "which the root verifies" || bad "which the root does not verify"
job_end
is_named test-mac
short_cert 29 test-mac.local
job
crt -checkend $((396 * 86400)) > /dev/null && same "$(san):$(pub)" "DNS:test-mac.local:$KEYPUB" "29 days left: a new certificate, with the same key" ||
  bad "29 days left, and it was kept: $(crt -enddate)"
short_cert 31 test-mac.local
cp "$DOOR/tls/server.crt" "$DW/before.crt"
job
cmp -s "$DW/before.crt" "$DOOR/tls/server.crt" && ok "31 days left: kept" || bad "31 days left, and it was made again"
mv "$DOOR/tls/ca.key" "$DW/ca.key"
is_named third-mac
job
same "$(field code)" cert "a certificate that cannot be made: cert"
cmp -s "$DW/before.crt" "$DOOR/tls/server.crt" && ok "and the old one stays" || bad "and the old one changed"
ls -a "$DOOR" | grep -q '^\.renew' && bad "and its folder is left in door/" || ok "with nothing left in door/"
mv "$DW/ca.key" "$DOOR/tls/ca.key"
is_named test-mac

# Nothing written
chmod 755 "$DOOR"
job_end; rm -f "$DOOR/start"
/bin/bash "$J/auster-door" > "$DW/own.out" 2>&1 & JPID=$!
sleep 1.5
[ ! -e "$DOOR/start" ] && grep -q 'mode 0700' "$DW/own.out" && ok "door/ of another mode: nothing written, and the job says why" ||
  bad "door/ of mode 0755: $(cat "$DW/own.out")"
chmod 700 "$DOOR"
job_end
mv "$DDATA/builds/$RECIPE/serving" "$DW/serving"
/bin/bash "$J/auster-door" > "$DW/own.out" 2>&1 & JPID=$!
sleep 1.5
[ ! -e "$DOOR/start" ] && grep -q 'nothing is serving' "$DW/own.out" && ok "nothing serving: nothing written" || bad "nothing serving: $(cat "$DW/own.out")"
job_end
mv "$DW/serving" "$DDATA/builds/$RECIPE/serving"

# The log
head -c 1048576 /dev/zero | tr '\0' x > "$DDATA/logs/door.log"
job
same "$(stat -f %z "$DDATA/logs/door.log.old" 2> /dev/null)" 1048576 "logs/door.log at its cap is set aside as logs/door.log.old"
grep -q 'auster-door: starting the front door' "$DDATA/logs/door.log" && grep -q 'frontdoor: listening' "$DDATA/logs/door.log" &&
  ok "and the job and the program write a new one" || bad "the new log holds: $(head -c 500 "$DDATA/logs/door.log")"
job_end
done_
