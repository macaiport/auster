# T270: the door job and Auster's own address (docs/plans/own-address.md, section 3). The certificate is for door/name's
# name, made again when that changes, as by hand. With any name of the Mac's, or with
# none, the job starts under door/name, with the certificate it had, byte for byte, and never asks macOS for the Mac's
# local name. With no door/name, one that holds no name a certificate can name, one of a line more and one of a newer
# format: `name`, no program, and nothing but door/start written; `name` is read by the server check, `auster status` and the rest
# (T143, T273). The name written by hand for a Mac whose devices paired before, with capitals, is served as it is.
# Mutants: tests/mutants/T270a (the Mac's name read in place of door/name), T270b (the certificate made again at every
# start), T270d (never made again for another name), T270c (a door/name that does not read passed over, for the Mac's own name).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
. "$TESTS/own-address-helpers.sh"
own_fixture || { bad "the fixture did not start"; done_; }
printf 'auster-record 1\nname\tauster-abc234\n' > "$DOOR/name"
job
same "$(field code):$(field name):$(arg --name)" serving:auster-abc234.local:auster-abc234.local "the job serves under door/name"
certified() { openssl x509 -in "$DOOR/tls/server.crt" -noout -text | awk '/Subject Alternative Name/ { getline; print $1 }'; }
same "$(certified)" DNS:auster-abc234.local "  ...and the certificate is for it alone"
cp "$DOOR/tls/server.crt" "$DW/before.crt"
: > "$STUB_LOG"
for m in other-mac 'not a name'; do
  job STUB_LOCALHOSTNAME="$m"
  same "$(field code):$(field name)" serving:auster-abc234.local "the Mac named [$m]: the same address"
  cmp -s "$DW/before.crt" "$DOOR/tls/server.crt" && ok "  ...and the same certificate" || bad "  ...the certificate was made again"
done
grep -q 'scutil --get LocalHostName' "$STUB_LOG" && bad "the job asks for the Mac's local name" || ok "the job never asks for the Mac's local name"
no_name() { # LABEL
  job
  same "$(field code):$(field name)" name:- "$1: name"
  sleep 0.3; [ -e "$DW/fd-args" ] && bad "  ...and the program started" || ok "  ...and no program"
  cmp -s "$DW/before.crt" "$DOOR/tls/server.crt" && ok "  ...the certificate as it was" || bad "  ...the certificate was made again"
}
rm "$DOOR/name"; no_name "no door/name"
[ -e "$DOOR/name" ] && bad "  ...one was written" || ok "  ...and none written"
printf 'auster-record 1\nname\tnot a name\n' > "$DOOR/name"; no_name "a door/name no certificate can name"
printf 'auster-record 1\nname\tauster-abc234\nmore\n' > "$DOOR/name"; no_name "a door/name of a line more"
printf 'auster-record 2\nname\tauster-abc234\n' > "$DOOR/name"; no_name "a door/name of a newer format"
printf 'auster-record 1\nname\tKitchen-Mac\n' > "$DOOR/name"; job
same "$(field code):$(field name)" serving:Kitchen-Mac.local "a name written by hand, with capitals"
same "$(certified)" DNS:Kitchen-Mac.local "  ...the certificate made again for it"
until_said yes && ok "  ...is announced" || bad "  ...door/bound says $(said)"
job_end
done_
