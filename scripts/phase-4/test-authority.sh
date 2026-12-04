#!/bin/bash
# Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4): a test authority for one made-up `.local`
# name, made with the shipped `openssl` (LibreSSL 3.3.6). A root that lives a day, a server certificate for the
# name under it, and the root's key deleted once it has signed, as the plan's authority deletes its root's key.
# Every signing passes -sha256: with an EC key, LibreSSL's `x509 -req` otherwise signs with SHA-1, which macOS
# refuses (memory/gotchas.md). Development Mac only.
#
#   scripts/phase-4/test-authority.sh <folder> <name>
#
# Leaves in <folder>: root.crt, server.crt and server.key (0600). The caller deletes server.key when it ends.
set -eu
[ $# -eq 2 ] || { echo "usage: $0 <folder> <name>" >&2; exit 2; }
D=$1 NAME=$2
cd "$D"
umask 077
cat > ca.cnf <<EOF
[req]
distinguished_name = dn
[dn]
[root]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash
[server]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = serverAuth
subjectAltName = DNS:$NAME
subjectKeyIdentifier = hash
authorityKeyIdentifier = keyid
EOF
openssl ecparam -name prime256v1 -genkey -noout -out root.key
openssl req -new -x509 -sha256 -key root.key -days 1 -subj "/CN=Auster phase 4 test root" \
  -config ca.cnf -extensions root -out root.crt
openssl ecparam -name prime256v1 -genkey -noout -out server.key
openssl req -new -sha256 -key server.key -subj "/CN=$NAME" -config ca.cnf -out server.csr
openssl x509 -req -sha256 -in server.csr -CA root.crt -CAkey root.key -set_serial "0x$(openssl rand -hex 8)" \
  -days 1 -extfile ca.cnf -extensions server -out server.crt 2> /dev/null
rm -f root.key server.csr ca.cnf
chmod 644 root.crt server.crt
openssl verify -CAfile root.crt server.crt > /dev/null
echo "test authority for $NAME: root.crt, server.crt, server.key (root's key deleted)"
