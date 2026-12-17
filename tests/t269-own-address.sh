# T269: Auster's own address on the home network (docs/plans/own-address.md, section 3). The installer writes door/name
# once: `auster-record 1`, then `name` and `auster-` with six characters, whatever the Mac is called, on a Mac that has no
# local name at all too. The certificate is for that name alone, and the addresses that the install and `auster pair`
# say have it. A second paste, an update that changes Auster's programs and one on a Mac with a new name all leave it
# byte for byte; another install has another. An update and a second paste on a Mac whose door/ is whole but for a door/name
# that reads are refused with nothing changed, its devices and its authority kept, never made anew, and the two ways on said.
# Mutants: tests/mutants/T269a (made again at an update), T269b (made from the Mac's name), T269c (a door/ without its
# name counted as not whole, so made anew), T269d (not refused).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
export STUB_LOCALHOSTNAME='not a name'
update_install
engine_up
N=$DATA/door/name
same "$(wc -l < "$N" | tr -d ' '):$(stat -f %Lp "$N")" 2:600 "door/name: two lines, mode 0600"
grep -qE $'^name\tauster-[a-z2-7]{6}$' "$N" && ok "  ...auster- and six characters" || bad "  ...it holds $(cat "$N")"
name=$(own_name)
same "$(openssl x509 -in "$DATA/door/tls/server.crt" -noout -text | awk '/Subject Alternative Name/ { getline; print $1 }')" "DNS:$name" "the certificate is for it alone"
same "$(sed -n 's/^name	//p' "$DATA/door/start")" "$name" "the door job starts under it"
[ -e "$DATA/builds/local-name" ] && bad "the Mac's own name is recorded" || ok "the Mac's own name is recorded nowhere"
says "after that it opens https://$name:8485/" "the install's last words give the address"
was=$(cat "$N") crt=$(shasum < "$DATA/door/tls/root.crt")

repaste ''
same "$RC:$(cat "$N")" "0:$was" "a second paste leaves it"
refused() { # LABEL
  same "$RC" 1 "$1: refused"
  says "door/name, is missing or cannot be read, and this Mac's devices know Auster by that address. Nothing was changed." "  ...saying why"
  says "Put that file back, if you have a copy. Or remove Auster and install it again, after which every device pairs again:" "  ...and the two ways on"
  same "$(snapshot "$DATA/door")" "$before" "  ...door/ as it was, its devices and its authority kept"
  same "$(snapshot "$DATA/bin")" "$progs" "  ...and the programs"
}
mv "$N" "$W/name"; before=$(snapshot "$DATA/door") progs=$(snapshot "$DATA/bin")
repaste ''; refused "a second paste with door/name missing"
printf 'auster-record 1\nname\tnot a name\n' > "$N"; chmod 600 "$N"; before=$(snapshot "$DATA/door")
repaste ''; refused "a second paste with a door/name that does not read"
mv "$W/name" "$N"
release() { release_at "$1" "$2"; T="$FX/tree-src-$2" TC=$2; printf '# a change in %s\n' "$1" >> "$T/common/auster"; tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"; }
release v0.2.0 "$COMMIT2"
printf 'auster-record 1\ttest-mac\t2026-12-01T00:00:00Z\n' > "$DATA/builds/local-name"
STUB_LOCALHOSTNAME=renamed update_run $'yes\n'
same "$RC:$(cat "$N")" "0:$was" "an update of Auster's programs, on a Mac with another name, leaves it"
same "$(shasum < "$DATA/door/tls/root.crt")" "$crt" "  ...and the authority"
[ -e "$DATA/builds/local-name" ] && bad "  ...and an older version's record of the Mac's name is left" || ok "  ...and deletes an older version's record of the Mac's name"

release v0.3.0 0f1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
mv "$N" "$W/name"
before=$(snapshot "$DATA/door") progs=$(snapshot "$DATA/bin")
update_run $'yes\n'
refused "an update with door/name missing"

install_cleanup
install_env
echo 500 > "$W/rand"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "another Mac's install"
[ "$(cat "$DATA/door/name")" != "$was" ] && ok "  ...has another address" || bad "  ...has the same address: $was"
done_
