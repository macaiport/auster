# T251 (docs/plans/photos.md, section 5): repair, verify and cleanup of a build with a vision part. On a Mac where order 1
# does not fit (36 GB, a GPU limit of 27,648 MiB) serving $IBV (order 2's model and the stand-in part V): with the part
# changed at the same size, `auster verify` names it. With a release whose registry names order 1 and order 2 but not
# $IBV, and order 2 held, `auster update` names the changed part, fetches it alone, from the address in serving's own
# build line, and runs no test (no candidate); a part missing is fetched alone the same way. A failed build that names
# the part and a model file of its own, removed by `auster cleanup` with no disk free, leaves the part, which serving
# names. With both builds on the Mac ($IBV serving, order 2 kept, as T250's update leaves them), the `desc` line of $IBV
# has eleven fields, the part's sha256 last, and order 2's ten, from both copies of the disk holdings; cleanup lists a
# file no build names, and neither the part nor the model the two builds share. After `auster rollback` to order 2, with
# $IBV's entry removed from kept/, cleanup lists the part as named by no build.
# Mutants: tests/mutants/T251a (the part left out of the files checked), T251b (the address taken from the tree),
# T251c (auCapFilesOf without the part, so cleanup deletes it), T251d (a ten-field desc line read for a build that
# writes eleven), T251e (au_builds_remove's awk without the part), T251f (the writer giving eleven fields to a build
# without a part).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
. "$TESTS/rollback-helpers.sh"
BF=bmvx4kq7tz2ra   # a failed build that names the part and a model file of its own (minted for T251)
update_install
export AU_GPU_MIB=27648 AU_RAM_BYTES=38654705664
install_registry "$FX/registry.tsv" v0.1.0 "$IB1" "$IBV" "$IB2"
serving_put "$IBV" "$IMB" 4 15360 36.9
engine_up
S="$DATA/builds/$IR/serving" K="$DATA/builds/$IR/kept" F="$DATA/builds/$IR/failed"
sha_of() { shasum -a 256 < "$1" | cut -c1-64; }
same_size() { # FILE -> its middle byte changed, at the same size, read-only as store/ keeps it
  local f=$1 n
  n=$(stat -f %z "$f")
  { head -c $((n / 2)) "$f"; printf 'X'; tail -c +$((n / 2 + 2)) "$f"; } > "$W/changed"
  chmod 644 "$f"; cat "$W/changed" > "$f"; chmod 444 "$f"
}
blob() { # BYTES TAG -> a file of BYTES bytes in store/, named by its sha256, which is printed; read-only
  { printf '%s\n' "$2"; head -c "$1" /dev/zero | tr '\0' x; } | head -c "$1" > "$W/blob"
  local s; s=$(sha_of "$W/blob")
  mv "$W/blob" "$DATA/store/$s"; chmod 444 "$DATA/store/$s"; printf '%s' "$s"
}
models() { requests | grep -E 'huggingface|cdn\.example' | tr '\n' ' '; }
candidates() { ls -d "$STUB_ENGINE_DIR"/starts/* 2>/dev/null | tail -n +$((C0 + 1)) | while read -r st; do [ "$(arg_of "$st" --port)" = "$CPORT" ] && echo "$st"; done | wc -l | tr -d ' '; }
mark() { rm -rf "$STUB_CURL_DIR/requests"; C0=$(ls -d "$STUB_ENGINE_DIR"/starts/* 2>/dev/null | wc -l); }
fields() { # -> each desc line's build id and number of fields, from au_holdings, then the same from the rule file's copy
  ( . "$ROOT/common/auster"; AU_DATA=$DATA; au_holdings ) | awk -F'\t' '$1 == "desc" { printf "%s:%s ", $5, NF }'
  printf '| '
  ( AU_UPDATE_DIR="$DATA/_update"; . "$ROOT/common/updates.sh"; _auu_holdings "$W/h2" && awk -F'\t' '$1 == "desc" { printf "%s:%s ", $5, NF }' "$W/h2" )
}
PART="store/$SV (1,050 bytes), which no build names;"

# --- verify names a changed part
same_size "$DATA/store/$SV"
auster verify
[ "$RC" != 0 ] && ok "auster verify, the part changed: exit $RC" || bad "auster verify, the part changed: exit 0"
outsays "  CHANGED   the model's vision part (store/$SV)" "  ...it names the part"
outsays "  same      the model" "  ...and the model the same"

# --- update: the changed part fetched alone, from serving's own line, the tree's registry naming another build
release_at v0.2.0 "$COMMIT2"   # order 1, then order 2: no $IBV
printf 'auster-record 1\n%s\n' "$IB2" > "$DATA/builds/$IR/hold"; chmod 600 "$DATA/builds/$IR/hold"
mark
update_run $'yes\n'
same "$RC" 0 "auster update, the part changed, the release naming order 1 and order 2 (held): exit 0"
says "the model's vision part standin-v.gguf, which has changed: 1,050 bytes from Hugging Face ($REPO_V)" "  ...the question names the part"
same "$(models)" "HEAD $URL_V HEAD $URL_V GET $URL_V GET https://cdn.example.test/v " \
  "  ...the part alone asked of the publisher and fetched, at the address in serving's build line"
same "$(sha_of "$DATA/store/$SV"):$(stat -f %Lp "$DATA/store/$SV")" "$SV:444" "  ...the part whole again, read-only"
same "$(candidates)" 0 "  ...no candidate started: no test"
same "$(sed -n 2p "$S" | cut -f2)" "$IBV" "  ...$IBV still serves"

# --- a part missing, fetched alone the same way
chmod 644 "$DATA/store/$SV"; rm -f "$DATA/store/$SV"
mark
update_run $'yes\n'
same "$RC" 0 "auster update, the part missing: exit 0"
says "the model's vision part standin-v.gguf, which is missing: 1,050 bytes from Hugging Face ($REPO_V)" "  ...the question names the part"
same "$(models)" "HEAD $URL_V HEAD $URL_V GET $URL_V GET https://cdn.example.test/v " "  ...the part alone fetched, from the same address"
same "$(sha_of "$DATA/store/$SV" 2>/dev/null)" "$SV" "  ...the part in store/ again"
same "$(candidates)" 0 "  ...and no test"

# --- a failed build sharing the part, removed with no disk free: the part stays
Y=$(blob 500 'a failed model file')
mkdir -p -m 700 "$F"
awk -F'\t' -v OFS='\t' -v b="$BF" -v m="$Y" 'NR == 2 { $2 = b } NR == 4 { $7 = m } { print }' "$S" > "$F/2026-11-21T10:00:00Z-$BF"
chmod 600 "$F"/*
AU_DISK_FREE_BYTES=0 ANSWERS=$'yes\n' auster cleanup
same "$RC" 0 "auster cleanup with no disk free, a failed build naming the part, answered yes: exit 0"
outsays "Removed build $BF, which failed its test here on 2026-11-21, to make room." "  ...it removes the failed build"
[ -e "$DATA/store/$Y" ] && bad "  ...its own model file is left" || ok "  ...and its own model file"
same "$(sha_of "$DATA/store/$SV" 2>/dev/null)" "$SV" "  ...the part, which serving names, stays"

# --- both builds on the Mac: eleven fields and ten
kept_put "$IB2" "$IMB" 4 15360 36.9
same "$(fields)" "$IBV:11 $IB2:10 | $IBV:11 $IB2:10 " "both builds on the Mac: $IBV's desc line has eleven fields, order 2's ten, from both copies"
same "$( ( . "$ROOT/common/auster"; AU_DATA=$DATA; au_holdings ) | awk -F'\t' -v b="$IBV" '$1 == "desc" && $5 == b { print $11 }')" "$SV" \
  "  ...the eleventh, the part's sha256"
X=$(blob 300 'a file no build names')
ANSWERS=$'no\n' auster cleanup
outsays "  store/$X (300 bytes), which no build names;" "auster cleanup: it lists a file no build names"
grep -qF -e "store/$SV" -e "store/$SB" "$W/out" && bad "  ...it lists the part or the shared model: $(cat "$W/out")" ||
  ok "  ...and neither the part nor the model the two builds share"

# --- after the rollback, with the new build's entry removed
ANSWERS=$'1\n' auster rollback
same "$RC:$(sed -n 2p "$S" | cut -f2)" "0:$IB2" "auster rollback: exit 0, order 2 serves"
rm -f "$K"/*-"$IBV"
ANSWERS=$'no\n' auster cleanup
outsays "  $PART" "  ...with $IBV's entry removed from kept/, cleanup lists the part, named by no build"
grep -qF "store/$SB" "$W/out" && bad "  ...it lists the model order 2 serves" || ok "  ...and not the model order 2 serves"
done_
