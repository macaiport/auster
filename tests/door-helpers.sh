# Sourced by the front door's own tests (docs/plans/front-door.md, section 15): the committed binary
# (common/frontdoor) against the stub engine that listens (tests/stub-engine.pl), with the test client
# (tests/door-client.sh). Every listener is on a loopback address at a port the system picks; the .local name is
# given to curl with --resolve. Real openssl, curl and perl, by their paths: nothing here goes through the stubs.
#
#   (DOOR_HOME=1 set before sourcing puts the data root in a home folder, $DH, as Auster's own commands find it:
#   $DH/Library/Application Support/Auster, the home's path holding a space, an apostrophe and &)
#   door_fixture             a data root ($DDATA) with logs/ and door/ as the installer makes it: the authority
#                            (the root's key deleted), the certificate for $DNAME, door/engine.keys, the household
#                            account ($HA) and the probe ($PROBE, its device $PD)
#   door_account LABEL       a person's account; prints its id
#   door_session             a session as `auster pair` makes it; prints it
#   door_code ACCOUNT [LABEL] [SESSION] [LIFE]
#                            a code as `auster pair` (with a session) or `auster open` (with -) makes it, LIFE
#                            seconds long (300); prints the code
#   engine_up / door_up [ARGS]  start the stub engine ($EPORT, its records in $ER; with DOOR_REUSE=1 its `reuse` file
#                            in place, docs/plans/reuse-window.md, section 6) / the front door ($HP, $TP, $LP);
#                            door_up's ARGS replace its listeners' defaults, e.g. --trust none; what DOOR_MORE, an
#                            array, holds is given to the program as it is
#   door_down, engine_down   stop them; both are stopped when the test ends
#   requests_to PATH         the stub engine's request folders for PATH, oldest first
#   door_bash_records [TRUST-ADDRESS]   door/start and door/ports as the door job and the installer write them for the
#                            front door door_up started: serving at 127.0.0.1, the trust listener on TRUST-ADDRESS (-
#                            for none), the old port the loopback listener's
. "$TESTS/door-client.sh"
DW=$(mktemp -d "${TMPDIR:-/tmp}/door.XXXXXX")
DDATA="$DW/data" DOOR="$DW/data/door"
if [ "${DOOR_HOME:-0}" = 1 ]; then
  DH="$DW/the home's & more" DDATA="$DW/the home's & more/Library/Application Support/Auster"
  DOOR="$DDATA/door"
  mkdir -p "$DH/Library/LaunchAgents"
fi
ER="$DW/engine" DNAME=test-mac.local
FD="$ROOT/common/frontdoor"
O=/usr/bin/openssl
HA=ahousehold234 PD=dprobeprobe23 RECIPE=rmmsi4vdvxsr4
EPID= DPID= EPORT= HP= TP= LP=
door_cleanup() {
  [ -z "$DPID" ] || kill "$DPID" 2> /dev/null
  [ -z "$EPID" ] || kill "$EPID" 2> /dev/null
  pkill -f "stub-engine.pl $ER " 2> /dev/null
  rm -rf "$DW"
}
trap door_cleanup EXIT

rec() { # FILE KEY VALUE ... -> a record, by rename
  local f=$1 t="$1.t$$"; shift
  { echo 'auster-record 1'; while [ $# -ge 2 ]; do printf '%s\t%s\n' "$1" "$2"; shift 2; done; } > "$t" && mv -f "$t" "$f"
}
hash_of() { printf '%s' "$1" | shasum -a 256 | cut -c1-64; }

door_tls() { # the authority as the installer makes it (FD13), for $DNAME
  local t; t=$(mktemp -d "$DW/tls.XXXXXX")
  cat > "$t/ca.cnf" <<EOF
[req]
distinguished_name = dn
[dn]
[root]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash
[inter]
basicConstraints = critical, CA:TRUE, pathlen:0
keyUsage = critical, keyCertSign, cRLSign
extendedKeyUsage = serverAuth
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
nameConstraints = critical, permitted;DNS:local, excluded;IP:0.0.0.0/0.0.0.0, excluded;IP:0:0:0:0:0:0:0:0/0:0:0:0:0:0:0:0
[server]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = serverAuth
subjectAltName = DNS:$DNAME
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
EOF
  ( cd "$t" && umask 077 &&
    $O genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -pkeyopt ec_param_enc:named_curve -out root.key 2> /dev/null &&
    $O req -new -x509 -sha256 -key root.key -days 3650 -subj "/CN=Auster test root" -config ca.cnf -extensions root -out root.crt &&
    $O genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -pkeyopt ec_param_enc:named_curve -out ca.key 2> /dev/null &&
    $O req -new -sha256 -key ca.key -subj "/CN=Auster test intermediate" -config ca.cnf -out ca.csr &&
    $O x509 -req -sha256 -in ca.csr -CA root.crt -CAkey root.key -set_serial "0x$($O rand -hex 8)" -days 3650 \
      -extfile ca.cnf -extensions inter -out ca.crt 2> /dev/null &&
    $O genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -pkeyopt ec_param_enc:named_curve -out server.key 2> /dev/null &&
    $O req -new -sha256 -key server.key -subj "/CN=$DNAME" -config ca.cnf -out server.csr &&
    $O x509 -req -sha256 -in server.csr -CA ca.crt -CAkey ca.key -set_serial "0x$($O rand -hex 8)" -days 397 \
      -extfile ca.cnf -extensions server -out leaf.crt 2> /dev/null &&
    cat leaf.crt ca.crt > server.crt ) || { echo "door_tls: openssl failed" >&2; return 1; }
  mkdir -p "$DOOR/tls"
  cp "$t/root.crt" "$t/ca.crt" "$t/ca.key" "$t/server.crt" "$t/server.key" "$DOOR/tls/"
  chmod 600 "$DOOR/tls/ca.key" "$DOOR/tls/server.key"
  rm -rf "$t"
}

door_fixture() {
  mkdir -p "$DDATA/logs" "$ER" && chmod 700 "$DDATA" && : > "$DDATA/.auster-data-root"
  mkdir -m 700 "$DOOR"
  for s in accounts names devices codes sessions seen confirmed declined moves moved pins; do mkdir -m 700 "$DOOR/$s"; done
  door_tls || return 1
  ( umask 077; printf '%s\n%s\n' "$($O rand -hex 16)" "$($O rand -hex 16)" > "$DOOR/engine.keys" )
  rec "$DOOR/accounts/$HA" kind household
  rec "$DOOR/names/$HA" label Household
  PROBE=$($O rand -hex 32)
  ( umask 077; printf '%s\n' "$PROBE" > "$DOOR/probe"; printf 'auster-record 1\nname\t%s\n' "${DNAME%.local}" > "$DOOR/name" )
  rec "$DOOR/devices/$(hash_of "$PROBE")" id "$PD" account "$HA" kind auster paired 2026-12-05 probe 1 reach network
  rec "$DOOR/names/$PD" label 'Auster probe'
}

door_account() { # LABEL -> the new account's id
  local id; id=a$(LC_ALL=C tr -dc 'a-z2-7' < /dev/urandom | head -c 12)
  rec "$DOOR/accounts/$id" kind person
  rec "$DOOR/names/$id" label "$1"
  echo "$id"
}

door_session() { # -> a session as `auster pair` makes it: 11 base64url characters
  local s; s=$($O rand -base64 8 | tr '+/' '-_' | cut -c1-11)
  rec "$DOOR/sessions/$s" made "$(date +%s)"
  echo "$s"
}

door_code() { # ACCOUNT [LABEL] [SESSION] [LIFE] -> a pairing code
  local c; c=$($O rand -hex 16)
  rec "$DOOR/codes/$(hash_of "$c")" account "$1" label "${2:--}" session "${3:--}" end $(( $(date +%s) + ${4:-300} ))
  echo "$c"
}

wait_file() { # FILE [TENTHS] -> 0 once it exists
  local n=0
  while [ ! -s "$1" ]; do n=$((n + 1)); [ "$n" -le "${2:-100}" ] || return 1; sleep 0.1; done
}

engine_up() {
  rm -f "$ER/port"
  [ "${DOOR_REUSE:-0}" != 1 ] || : > "$ER/reuse"
  /usr/bin/perl "$TESTS/stub-engine.pl" "$ER" "$DOOR/engine.keys" "$@" > "$DW/engine.out" 2>&1 &
  EPID=$!
  disown "$EPID"
  wait_file "$ER/port" || { echo "engine_up: the stub engine did not listen: $(cat "$DW/engine.out")" >&2; return 1; }
  EPORT=$(cat "$ER/port")
}
engine_down() { [ -z "$EPID" ] || { kill "$EPID" 2> /dev/null; gone_pid "$EPID"; }; pkill -f "stub-engine.pl $ER " 2> /dev/null; EPID=; }

door_up() { # [ARGS] -> HP, TP, LP
  local trust=127.0.0.1:0 https=127.0.0.1:0
  while [ $# -gt 0 ]; do
    case "$1" in --trust) trust=$2; shift 2 ;; --https) https=$2; shift 2 ;; *) break ;; esac
  done
  rm -f "$DW/bound"
  "$FD" --data "$DDATA" --name "$DNAME" --https "$https" --trust "$trust" --loopback 0 \
    --engine "127.0.0.1:$EPORT" --recipe "$RECIPE" --bound "$DW/bound" ${DOOR_MORE[@]+"${DOOR_MORE[@]}"} > "$DW/door.out" 2>&1 &
  DPID=$!
  disown "$DPID"
  wait_file "$DW/bound" || { echo "door_up: the front door did not start: $(cat "$DW/door.out")" >&2; return 1; }
  HP=$(sed -n 's/^https	//p' "$DW/bound") TP=$(sed -n 's/^trust	//p' "$DW/bound") LP=$(sed -n 's/^loopback	//p' "$DW/bound")
  case "$https" in \[*) DC_AT=${https#\[}; DC_AT=${DC_AT%%]*} ;; *) DC_AT=${https%:*} ;; esac
}
gone_pid() { local n=0; while kill -0 "$1" 2> /dev/null; do n=$((n + 1)); [ "$n" -le 50 ] || return 1; sleep 0.1; done; }
door_down() { [ -z "$DPID" ] || { kill "$DPID" 2> /dev/null; gone_pid "$DPID"; }; DPID=; }

door_bash_records() { # [TRUST-ADDRESS]
  rec "$DOOR/start" code serving address 127.0.0.1 trust "${1:-127.0.0.1}" name "$DNAME" boot - time "$(date +%s)"
  rec "$DOOR/ports" https "$HP" old "$LP" engine "$EPORT"
}

requests_to() { # PATH -> the stub engine's request folders for it, oldest first
  local r
  for r in "$ER"/req/*; do [ "$(cat "$r/path" 2> /dev/null)" = "$1" ] && echo "$r"; done
}
