# T154 (U8; D3.6, D3.8; docs/plans/withdrawn.md, section 2.4): `auster rollback` for every code. On a Mac serving order
# 1 with order 2 in kept/, and _update/registry withdrawing order 2 by each of A3's seven codes and `stolen` in turn: the
# list's mark is section 2.4's, the last of the entry's marks, and `stolen` is printed nowhere. For `superseded` and
# `corrected` it goes back without the flag, saying its `back` sentence (exit 0), and order 2 serves. For each of the five
# alarming codes and `stolen` the refusal without the flag is section 2.4's and nothing changes (exit 1); and with
# --withdrawn-ok it says section 2.4's sentence for the flag before it checks the entry's files, which here fail (order
# 2's model changed at the same size), so that nothing changes either (exit 1).
# Mutants: tests/mutants/T154a (every entry marked ", withdrawn"), T154b (a calm code refused without the flag).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
. "$TESTS/rollback-helpers.sh"
update_install
engine_up
S="$DATA/builds/$IR/serving" K="$DATA/builds/$IR/kept"
kept_put "$IB2" "$IMB" 4 32768 36.9 2026-11-20T10:00:00Z
build() { sed -n 2p "$S" | cut -f2; }
while IFS=$'\t' read -r c mark said flagged <&3; do
  case "$c:$(ls "$W/changed-b" 2>/dev/null)" in   # once the calm codes are done: order 2's model changed at the same size
    superseded:*|corrected:*|*:"$W/changed-b") ;;
    *) chmod 644 "$DATA/store/$SB"; { head -c 2039 "$FX/models/standin-b.gguf"; printf 'X'; } > "$DATA/store/$SB"; : > "$W/changed-b" ;;
  esac
  { cat "$FX/registry.tsv"; printf 'withdraw\t%s\t%s\n' "$IB2" "$c"; } > "$DATA/_update/registry"
  said=${said//@N@/$IB2} flagged=${flagged//@N@/$IB2}
  s0=$(cat "$S") k0=$(ls "$K") n=$(wc -l < "$STUB_LOG")
  ANSWERS=$'1\n' auster rollback
  line=$(grep -F "  1  build $IB2 (standin-b.gguf), 4 people at 32,768 tokens each, served until " "$W/out")
  case "$line" in
    *" UTC$mark") ok "$c: the entry marked [$mark], its last mark" ;;
    *) bad "$c: the entry's line: [$line]" ;;
  esac
  outsays "$said" "  ...and the plan's sentence"
  says_not stolen "  ...naming no code it does not know"
  case "$c" in
    superseded|corrected)
      same "$RC" 0 "  ...no flag needed: exit 0"
      same "$(build)" "$IB2" "  ...order 2 serves"
      ANSWERS=$'1\n' auster rollback   # back onto order 1 for the next code, order 2 in kept/ again
      same "$RC:$(build)" "0:$IB1" "  ...(and back onto order 1)" ;;
    *)
      same "$RC" 1 "  ...without --withdrawn-ok: exit 1"
      same "$(cat "$S"):$(ls "$K"):$(job_calls "$n")" "$s0:$k0:" "  ...and nothing changed: serving and kept/ as they were, no job touched"
      ANSWERS=$'1\n' auster rollback --withdrawn-ok
      outsays "$flagged" "  with --withdrawn-ok: the plan's sentence for the flag"
      outsays "The model (store/$SB) is missing or has changed since it was checked." "  ...then the entry's files checked, and its model refused"
      says_not stolen "  ...naming no code it does not know"
      same "$RC:$(cat "$S"):$(ls "$K"):$(job_calls "$n")" "1:$s0:$k0:" "  ...exit 1, and nothing changed" ;;
  esac
done 3<<'EOF'
superseded	, replaced by a newer build (superseded)	Build @N@ has been replaced by a newer build (superseded). Going back to it needs no --withdrawn-ok.	-
corrected	, replaced by the same files with corrected figures (corrected)	Build @N@ has been replaced by the same files with corrected figures (corrected). Going back to it needs no --withdrawn-ok.	-
security	, withdrawn: a security problem was found in it (security)	Build @N@ has been withdrawn because a security problem was found in it (security). Auster goes back to it only when told so: `auster rollback --withdrawn-ok`. Nothing was changed.	Build @N@ has been withdrawn because a security problem was found in it (security). Auster goes back to it because --withdrawn-ok says so.
egress	, withdrawn: it connects to the internet by itself (egress)	Build @N@ has been withdrawn because it was found to connect to the internet by itself (egress). Auster goes back to it only when told so: `auster rollback --withdrawn-ok`. Nothing was changed.	Build @N@ has been withdrawn because it was found to connect to the internet by itself (egress). Auster goes back to it because --withdrawn-ok says so.
quality	, withdrawn: it gives poor or wrong answers (quality)	Build @N@ has been withdrawn because it was found to give poor or wrong answers (quality). Auster goes back to it only when told so: `auster rollback --withdrawn-ok`. Nothing was changed.	Build @N@ has been withdrawn because it was found to give poor or wrong answers (quality). Auster goes back to it because --withdrawn-ok says so.
license	, withdrawn: its license no longer lets Auster offer it (license)	Build @N@ has been withdrawn because its license no longer lets Auster offer it (license). Auster goes back to it only when told so: `auster rollback --withdrawn-ok`. Nothing was changed.	Build @N@ has been withdrawn because its license no longer lets Auster offer it (license). Auster goes back to it because --withdrawn-ok says so.
publisher	, withdrawn: a file it is made from is no longer offered by its publisher (publisher)	Build @N@ has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). Auster goes back to it only when told so: `auster rollback --withdrawn-ok`. Nothing was changed.	Build @N@ has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). Auster goes back to it because --withdrawn-ok says so.
stolen	, withdrawn	Build @N@ has been withdrawn, so Auster goes back to it only when told so: `auster rollback --withdrawn-ok`. Nothing was changed.	Build @N@ has been withdrawn; Auster goes back to it because --withdrawn-ok says so.
EOF
done_
