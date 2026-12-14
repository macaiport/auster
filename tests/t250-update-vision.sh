# T250 (docs/plans/photos.md, sections 5 and 6): an update to a build that sees. On a Mac where order 1 does not fit (36
# GB, a GPU limit of 27,648 MiB), serving today's order 2, with a release whose order is order 1, then $IBV (order 2's model
# and the stand-in part V), then order 2: the question names the part alone as the download, with its bytes; the yes
# does not fetch the model again, fetches the part, switches to $IBV, whose engine is started with --mmproj and the
# part's sha256, and keeps order 2 in kept/. `auster rollback` then goes back to order 2 with no download, its engine
# started without --mmproj, and holds $IBV. After the rollback the update check (updates.sh --recipes, with the release's
# order of three) calls the recipe the same, and `auster status` offers no update.
# Mutants: tests/mutants/T250a (the model fetched again), T250b (the part's bytes left out of the question), T250c (the
# old arguments kept after going back), T250d (the hold not given to the check, so the new build is offered again).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
. "$TESTS/rollback-helpers.sh"
update_install
export AU_GPU_MIB=27648 AU_RAM_BYTES=38654705664
serving_put "$IB2" "$IMB" 4 15360 36.9
engine_up
release_at v0.2.0 "$COMMIT2" "$IB1" "$IBV" "$IB2"
S="$DATA/builds/$IR/serving"
build() { sed -n 2p "$S" | cut -f2; }
mmproj() { arg_of "$(start_on "$EP")" --mmproj; }   # -> the --mmproj of the engine's newest start, or nothing
s0=$(cat "$S")

rm -rf "$STUB_CURL_DIR/requests"
update_run $'yes\n'
same "$RC" 0 "36 GB, serving order 2, $IBV waiting, answered yes: exit 0"
says "  After       build $IBV (standin-b.gguf)," "  ...the question offers the build with the part"
says "  Download    1,050 bytes: the model's vision part standin-v.gguf from Hugging Face ($REPO_V)." \
  "  ...its download is the part alone, with its bytes"
says "The model is already on this Mac, and still the file the registry names." "  ...the model is not fetched again"
same "$(requests | grep -c -e "GET $URL_B" -e 'cdn.example.test/b')" 0 "  ...no request for the model's file"
same "$(requests | grep -cxF "GET $URL_V")" 1 "  ...the part fetched from the address that names its commit"
same "$(shasum -a 256 < "$DATA/store/$SV" 2>/dev/null | cut -c1-64)" "$SV" "  ...the part in store/"
same "$(build)" "$IBV" "  ...$IBV serves"
same "$(mmproj)" "$SV" "  ...its engine started with --mmproj and the part's sha256"
same "$(cat "$DATA"/builds/$IR/kept/*)" "$s0" "  ...order 2 in kept/"

rm -rf "$STUB_CURL_DIR/requests"
ANSWERS=$'1\n' auster rollback
same "$RC:$(build)" "0:$IB2" "auster rollback: exit 0, order 2 serves"
same "$(requests | grep -c -e huggingface.co -e cdn.example.test)" 0 "  ...with no download"
same "$(arg_of "$(start_on "$EP")" --alias):$(mmproj)" "$IB2:" "  ...its engine started for order 2, without --mmproj"
same "$(hold_ids)" "$IBV" "  ...$IBV held"

cp "$FX/registry-v0.2.0.tsv" "$DATA/_update/registry"   # the release's order of three, as a check leaves it
same "$(AU_UPDATE_DIR="$DATA/_update" /bin/bash "$DATA/_update/updates.sh" --recipes | awk -F'\t' '$1 == "recipe" { print $3 }')" same \
  "after the rollback the update check calls the recipe the same, with the release's order of three"
auster status
outsays "The recipe household: the same, serving build $IB2" "auster status: the recipe the same"
grep -q 'an update is waiting' "$W/out" && bad "  ...it offers an update: $(cat "$W/out")" || ok "  ...and offers no update"
done_
