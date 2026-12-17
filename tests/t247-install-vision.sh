# T247 (docs/plans/photos.md, sections 5 and 6): a first install of a build with a vision part. On a Mac where order 1
# does not fit (36 GB, a GPU limit of 27,648 MiB), offered order 2's model with the stand-in part V ($IBV): the question's
# download is the model's and the part's together. The publisher is asked about the part (a HEAD) and it is fetched from
# the address that names its commit. A part whose sha256 differs is deleted, and the install stops with exit 5; one cut
# short is kept, and the next paste resumes it from where it stopped, from the same address. The part is read-only in
# store/ under its sha256, the candidate's arguments hold `--mmproj` and that sha256 straight after the model, and
# `serving` is five lines, its build line the registry's byte for byte.
# Mutants: tests/mutants/T247a (the part left out of the download's size), T247b (its sha256 not checked), T247c (the
# candidate started without it), T247d (the part fetched from the branch's address), T247e (the part left writable).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
export AU_GPU_MIB=27648 AU_RAM_BYTES=38654705664   # order 1 does not fit: order 2 with its part is offered
install_registry "$FX/registry.tsv" v0.1.0 "$IB1" "$IBV" "$IB2"
install_tree "$FX/registry.tsv"
CDN=https://cdn.example.test/v P="$DATA/store/$SV.part"
cdn() { route_drop "$CDN"; curl_route GET "$CDN" "$@"; }   # STATUS BODY -> the CDN's answer for the part, anew
first_get() { # -> the first GET of this run for the part, and the Range it asked for
  local d
  for d in "$STUB_CURL_DIR"/requests/*; do
    [ "$(cat "$d/method")" = GET ] || continue
    case "$(cat "$d/url")" in *standin-v.gguf|"$CDN") printf '%s %s' "$(cat "$d/url")" "$(sed -n 's/^Range: //p' "$d/headers")"; return ;; esac
  done
}
{ head -c 1049 "$FX/models/standin-v.gguf"; printf 'X'; } > "$W/wrong-v"   # the part's size, another sha256

# --- the part that arrives is not the registry's
cdn 200 "$W/wrong-v"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 5 "a part whose sha256 differs: exit 5"
says "  Download    standin-b.gguf from Hugging Face ($REPO_B), and its vision part standin-v.gguf ($REPO_V): 3,090 bytes in all." \
  "  ...the question's download is the model's and the part's together"
same "$(requests huggingface.co | grep -cxF "HEAD $URL_V")" 1 "  ...the publisher asked about the part, with a HEAD"
same "$(first_get)" "$URL_V " "  ...the part fetched from the address that names its commit"
says "Fetching the model's vision part, standin-v.gguf (1,050 bytes)..." "  ...said as the model's vision part"
says "The model's vision part that arrived is not the file the registry names (its sha256 differs), so it was deleted." \
  "  ...it says why it stopped"
[ -e "$DATA/store/$SV" ] || [ -e "$P" ] && bad "  ...the part is left in store/: $(ls "$DATA/store")" || ok "  ...and it was deleted"
same "$(shasum -a 256 < "$DATA/store/$SB" | cut -c1-64)" "$SB" "  ...the model, fetched first, is whole in store/"

# --- cut short, and resumed by the next paste
cdn exit:18:500 "$FX/models/standin-v.gguf"
rm -rf "$STUB_CURL_DIR/requests"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 5 "the part's download cut off at 500 bytes: exit 5"
says "The model is already on this Mac, and still the file the registry names." "  ...the model not fetched again"
says "The model's vision part's download stopped (it answered 200, then the connection was cut) at 500 bytes of 1,050 bytes. To resume it, paste the line again." \
  "  ...it says where it stopped"
same "$(stat -f %z "$P" 2>/dev/null)" 500 "  ...the part kept in store/ for a resume"
cdn 200 "$FX/models/standin-v.gguf"
rm -rf "$STUB_CURL_DIR/requests"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the next paste: exit 0, installed"
same "$(first_get)" "$URL_V bytes=500-" "  ...it resumed from 500, asking the address that names the commit again"
same "$(shasum -a 256 < "$DATA/store/$SV" 2>/dev/null | cut -c1-64)" "$SV" "  ...the part whole in store/, under its sha256"
same "$(stat -f %Lp "$DATA/store/$SV" 2>/dev/null)" 444 "  ...read-only"
[ -e "$P" ] && bad "  ...the cut-short download is left" || ok "  ...and nothing of the download is left"

# --- the candidate, and serving
c=
for s in $(ls -d "$STUB_ENGINE_DIR"/starts/* | sort -r); do
  [ "$(sed -n '/^--port$/{n;p;}' "$s/args")" = 18484 ] && { c=$s; break; }
done
same "$(sed -n '/^-m$/,/^--alias$/p' "$c/args" 2>/dev/null | tr '\n' ' ')" "-m $SB --mmproj $SV --alias " \
  "the candidate was started with --mmproj and the part's sha256, straight after the model"
S="$DATA/builds/$IR/serving"
same "$(wc -l < "$S" | tr -d ' ')" 5 "serving: five lines"
awk -F'\t' -v b="$IBV" '$1 == "build" && $2 == b' "$FX/registry.tsv" > "$W/want"
sed -n 2p "$S" > "$W/got"
cmp -s "$W/got" "$W/want" && ok "  ...its build line the registry's, byte for byte, the part's seven fields with it" ||
  bad "  ...its build line: got [$(cat "$W/got")], expected [$(cat "$W/want")]"
done_
