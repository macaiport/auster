#!/bin/bash
# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M1 to M4): the two test authorities a session
# with the devices needs, for one `.local` name, made with the shipped `openssl` (LibreSSL 3.3.6).
#   A, as the plan's authority (FD13): a root that signs one intermediate carrying the name constraint (DNS `local`
#      permitted, every IPv4 and IPv6 address excluded, as M1 found it must be on macOS), the root's key deleted once
#      it has signed. Under the intermediate: a server certificate for the name, and one for the name and a name
#      outside the constraint, which every verifier must refuse for all its names; then the intermediate's key is
#      deleted too, since a test has nothing to renew.
#   B, M1's other case: a root carrying the constraint itself, signing a server certificate for the name.
# Every signing passes -sha256 (memory/gotchas.md). Each certificate lives two days. Development Mac only.
#
#   scripts/phase-4/m1-authority.sh <folder> <name.local>
#
# Leaves in <folder>: root-a.crt and root-b.crt, with .der copies for the profiles; server-a.crt and outside-a.crt,
# each followed by the intermediate, as a TLS server sends them; server-b.crt; and server-a.key, outside-a.key and
# server-b.key (0600), which the caller deletes when it ends. Then checks each chain with macOS's own verifier, the
# root its only anchor: A's and B's server certificates trusted, the outside one refused.
set -eu
[ $# -eq 2 ] || { echo "usage: $0 <folder> <name.local>" >&2; exit 2; }
D=$1 NAME=$2
case "$NAME" in *.local) ;; *) echo "the name must end in .local: $NAME" >&2; exit 2 ;; esac
cd "$D"
umask 077
NC='nameConstraints = critical, permitted;DNS:local, excluded;IP:0.0.0.0/0.0.0.0, excluded;IP:::/::'
cat > ca.cnf <<EOF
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
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
$NC
[rootnc]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash
$NC
[server]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = serverAuth
subjectAltName = DNS:$NAME
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
[outside]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = serverAuth
subjectAltName = DNS:$NAME, DNS:auster-test.example.com
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
EOF

key() { openssl ecparam -name prime256v1 -genkey -noout -out "$1.key"; }
root() { # NAME EXTENSIONS SUBJECT
  key "$1"
  openssl req -new -x509 -sha256 -key "$1.key" -days 2 -subj "/CN=$3" -config ca.cnf -extensions "$2" -out "$1.crt"
}
signed() { # NAME EXTENSIONS SUBJECT ISSUER
  key "$1"
  openssl req -new -sha256 -key "$1.key" -subj "/CN=$3" -config ca.cnf -out "$1.csr"
  openssl x509 -req -sha256 -in "$1.csr" -CA "$4.crt" -CAkey "$4.key" -set_serial "0x$(openssl rand -hex 8)" \
    -days 2 -extfile ca.cnf -extensions "$2" -out "$1.crt" 2> /dev/null
  rm -f "$1.csr"
}

root root-a root "Auster phase 4 test root A"
signed inter-a inter "Auster phase 4 test intermediate A" root-a
rm -f root-a.key
signed server-a server "$NAME" inter-a
signed outside-a outside "$NAME" inter-a
rm -f inter-a.key
root root-b rootnc "Auster phase 4 test root B, constrained"
signed server-b server "$NAME" root-b
rm -f root-b.key ca.cnf

for c in root-a root-b; do openssl x509 -in "$c.crt" -outform der -out "$c.der"; done
verify() { security verify-cert -q -N -L -p ssl -n "$NAME" "$@" > /dev/null 2>&1; }
verify -c server-a.crt -c inter-a.crt -r root-a.crt || { echo "macOS does not trust server-a" >&2; exit 1; }
verify -c server-b.crt -r root-b.crt || { echo "macOS does not trust server-b" >&2; exit 1; }
! verify -c outside-a.crt -c inter-a.crt -r root-a.crt || { echo "macOS trusts outside-a" >&2; exit 1; }
for c in server-a outside-a; do cat "$c.crt" inter-a.crt > "$c.chain" && mv "$c.chain" "$c.crt"; done
rm -f inter-a.crt
chmod 644 ./*.crt ./*.der
echo "authorities A and B for $NAME; roots' and the intermediate's keys deleted; macOS trusts server-a and server-b" \
  "and refuses outside-a"
