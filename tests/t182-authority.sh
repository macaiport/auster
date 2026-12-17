# T182: the Mac's authority and the front door's certificate, and Time Machine (docs/plans/front-door.md, sections 9a and
# 15: The authority, Backups; FD4, FD13). After a first install, in door/tls/: the root's key is absent, here and anywhere
# under door/, and no folder of the authority's making is left; the intermediate carries a critical name constraint
# (permitted DNS local, every IPv4 and IPv6 address excluded, which `openssl x509 -text` names), CA with path length 0,
# and serverAuth, and is signed by the root with sha256; the certificate is signed with sha256, names only
# Auster's own address, door/name, with serverAuth, lasts 397 days, and is followed in server.crt by the intermediate, byte for byte.
# `openssl verify`, with the root as its only trust, accepts it and refuses a certificate the intermediate signs for a
# name outside .local, and one for an address. The stub tmutil's log shows door/'s exclusion, asked of the folder before
# its rename, before the stub openssl's first genpkey; au_step3_root's own call names store/ and engines/ alone, and
# the install says nothing of Time Machine failing.
# Mutants: tests/mutants/T182a (the root's key kept), T182b (the constraint left off the intermediate), T182c (the
# excluded addresses left off), T182d (-sha256 left off the x509 -req lines), T182e (door/'s exclusion asked after the
# keys), T182f (door/ added to store/ and engines/'s call).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the install ends with exit 0"
T=$DATA/door/tls
for f in root.crt ca.crt ca.key server.crt server.key; do [ -f "$T/$f" ] && ok "door/tls/$f" || bad "no door/tls/$f"; done
same "$(find "$DATA/door" -name 'root.key*' | wc -l | tr -d ' ')" 0 "the root's key is nowhere under door/"
same "$(find "$DATA/door" -name '.authority.*' | wc -l | tr -d ' ')" 0 "no folder of the authority's making is left"

text() { openssl x509 -in "$1" -noout -text 2> /dev/null; }
has() { # FILE TEXT LABEL
  if text "$1" | grep -qF -- "$2"; then ok "$3"; else bad "$3: [$2] not in: $(text "$1" | head -c 2500)"; fi
}
has "$T/ca.crt" "X509v3 Name Constraints: critical" "the intermediate's name constraint is critical"
has "$T/ca.crt" "DNS:local" "it permits names under local"
has "$T/ca.crt" "IP:0.0.0.0/0.0.0.0" "it excludes every IPv4 address"
has "$T/ca.crt" "IP:0:0:0:0:0:0:0:0/0:0:0:0:0:0:0:0" "it excludes every IPv6 address"
if text "$T/ca.crt" | grep -A 3 'Name Constraints' | grep -qF 'Excluded:'; then ok "the constraint names its exclusions"; else bad "no Excluded: in the constraint"; fi
has "$T/ca.crt" "CA:TRUE, pathlen:0" "the intermediate is a CA with path length 0"
has "$T/ca.crt" "TLS Web Server Authentication" "the intermediate carries serverAuth"
same "$(text "$T/ca.crt" | grep -c 'Signature Algorithm: ecdsa-with-SHA256')" 2 "the intermediate is signed with sha256"

awk '/BEGIN CERT/ { n++ } { print > ("'"$W"'/cert-" n ".pem") }' "$T/server.crt"
same "$(ls "$W" | grep -c '^cert-')" 2 "server.crt holds two certificates"
cmp -s "$W/cert-2.pem" "$T/ca.crt" && ok "the second is the intermediate, byte for byte" || bad "the second is not ca.crt"
L=$W/cert-1.pem
same "$(text "$L" | grep -c 'Signature Algorithm: ecdsa-with-SHA256')" 2 "the certificate is signed with sha256"
same "$(text "$L" | grep -A 1 'Subject Alternative Name' | tail -n 1 | tr -d ' ')" "DNS:$(own_name)" "it names Auster's own address alone"
has "$L" "TLS Web Server Authentication" "it carries serverAuth"
d0=$(openssl x509 -in "$L" -noout -startdate | sed 's/^notBefore=//') d1=$(openssl x509 -in "$L" -noout -enddate | sed 's/^notAfter=//')
e0=$(/bin/date -j -u -f '%b %e %T %Y GMT' "$d0" +%s) e1=$(/bin/date -j -u -f '%b %e %T %Y GMT' "$d1" +%s)
same "$(( (e1 - e0) / 86400 ))" 397 "it lasts 397 days"

v=$(openssl verify -CAfile "$T/root.crt" -untrusted "$T/ca.crt" -purpose sslserver "$L" 2>&1)
case "$v" in *": OK") ok "the root alone accepts it" ;; *) bad "verify: $v" ;; esac
foreign() { # SAN LABEL -> a certificate the intermediate signs for SAN, refused
  local x=$W/foreign
  rm -rf "$x"; mkdir "$x"
  printf '[req]\ndistinguished_name = dn\n[dn]\n[s]\nbasicConstraints = critical, CA:FALSE\nextendedKeyUsage = serverAuth\nsubjectAltName = %s\n' "$1" > "$x/c.cnf"
  openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$x/k" 2> /dev/null &&
    openssl req -new -sha256 -key "$x/k" -subj /CN=foreign -config "$x/c.cnf" -out "$x/r" 2> /dev/null &&
    openssl x509 -req -sha256 -in "$x/r" -CA "$T/ca.crt" -CAkey "$T/ca.key" -set_serial 7 -days 1 -extfile "$x/c.cnf" \
      -extensions s -out "$x/c" 2> /dev/null || { bad "$2: the certificate could not be made"; return; }
  v=$(openssl verify -CAfile "$T/root.crt" -untrusted "$T/ca.crt" -purpose sslserver "$x/c" 2>&1)
  case "$v" in *": OK") bad "$2: accepted" ;; *) ok "$2: refused" ;; esac
}
foreign DNS:example.com "a certificate for a name outside .local"
foreign IP:10.0.0.5 "a certificate for an address"

tm=$(grep -n '^tmutil addexclusion .*/\.door\.new\.[0-9]*$' "$STUB_LOG" | head -n 1 | cut -d: -f1)
g=$(grep -n '^openssl genpkey' "$STUB_LOG" | head -n 1 | cut -d: -f1)
[ -n "$tm" ] && ok "door/ was left out of Time Machine before its rename" || bad "no exclusion of .door.new: $(grep '^tmutil' "$STUB_LOG")"
[ -n "$tm" ] && [ -n "$g" ] && [ "$tm" -lt "$g" ] && ok "the exclusion (line $tm) came before the first genpkey (line $g)" ||
  bad "the exclusion at line ${tm:-none}, the first genpkey at ${g:-none}"
same "$(grep '^tmutil addexclusion .*/store ' "$STUB_LOG")" "tmutil addexclusion $DATA/store $DATA/engines" \
  "au_step3_root's call names store/ and engines/ alone"
grep -q 'Time Machine could not be told' "$W/out" && bad "the install warned of Time Machine: $(grep 'Time Machine' "$W/out")" ||
  ok "the install says nothing of Time Machine failing"
done_
