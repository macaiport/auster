# T204: what the update does (docs/plans/history.md, sections 6, 7 and 8), step 4's clause, written first: from a door/
# as v0.2.0 made it (none of door/'s five new folders), with a person's paired device, an update whose programs change,
# answered yes, keeps tls/root.crt, accounts/ and devices/ byte for byte and the device paired, makes door/'s five
# folders, mode 0700, and confirms no device. A first install makes them too. (history/, its id, the account folders,
# section 5a's words and the restored folders are step 7's clauses.)
# Mutants: T204a (a device confirmed by the update), T204b (no folder made), T204c (the new folders added to
# AU_DOOR_DIRS).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
D=$DATA/door
for s in confirmed declined moves moved pins; do
  [ -d "$D/$s" ] && [ "$(stat -f %Lp "$D/$s")" = 700 ] && ok "a first install makes door/$s, mode 0700" || bad "a first install: no door/$s"
done
release() { # VERSION COMMIT -> release names COMMIT, its programs changed (T162's way)
  release_at "$1" "$2"; T="$FX/tree-src-$2" TC=$2
  printf '# a change in %s\n' "$1" >> "$T/common/auster"
  tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"
}

# door/ as v0.2.0 made it, with a person's account and its paired device
for s in confirmed declined moves moved pins; do rmdir "$D/$s"; done
rec() { local f=$1 t="$1.t$$"; shift; { echo 'auster-record 1'; while [ $# -ge 2 ]; do printf '%s\t%s\n' "$1" "$2"; shift 2; done; } > "$t" && chmod 600 "$t" && mv -f "$t" "$f"; }
PA=asamsamsamsam PDEV=dsamphoneone2 PC=$(printf 'p%.0s' $(seq 64) | tr p a)
PH=$(printf '%s' "$PC" | shasum -a 256 | cut -c1-64)
rec "$D/accounts/$PA" kind person; rec "$D/names/$PA" label Sam
rec "$D/devices/$PH" id "$PDEV" account "$PA" kind browser paired 2026-12-18 probe 0 reach network
rec "$D/names/$PDEV" label "Sam's iPhone"
before=$(snapshot "$D/accounts"; snapshot "$D/devices"; shasum "$D/tls/root.crt")
release v0.3.0 "$COMMIT2"
update_run $'yes\n'
same "$RC" 0 "an update whose programs change, from v0.2.0's door/, answered yes: exit 0"
[ "$RC" = 0 ] || tail -n 20 "$W/out"
same "$(snapshot "$D/accounts"; snapshot "$D/devices"; shasum "$D/tls/root.crt")" "$before" \
  "  ...tls/root.crt, accounts/ and devices/ are byte for byte as before"
for s in confirmed declined moves moved pins; do
  [ -d "$D/$s" ] && [ "$(stat -f %Lp "$D/$s")" = 700 ] && ok "  ...door/$s made, mode 0700" || bad "  ...no door/$s"
done
[ -z "$(ls -A "$D/confirmed" 2> /dev/null)" ] && [ -z "$(ls -A "$D/pins" 2> /dev/null)" ] && ok "  ...and no device confirmed" ||
  bad "  ...confirmed/: $(ls -A "$D/confirmed") pins/: $(ls -A "$D/pins")"
auster status
grep -qF "Sam's iPhone" "$W/out" && ok "  ...the device is still paired: auster status lists it" || bad "  ...status: $(cat "$W/out")"
done_
