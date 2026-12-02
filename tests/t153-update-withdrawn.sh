# T153 (U8; D3.6, D3.8; docs/plans/withdrawn.md, section 2.5): the update's words for a withdrawn build. On a Mac that
# installed order 1 and serves it, each run's tree a release newer than the stamp, whose registry withdraws order 1 for
# one code (each of A3's seven and `stolen` in turn): with nothing else offered (the order naming order 1 alone), the
# judge says section 2.5's sentence, names no `stolen`, and the run exits as today (3: not everything was updated); with
# a move to order 2 offered, the question carries section 2.5's line (wrapped at a word under its column when it is
# longer than 120 characters), and a no changes nothing (exit 1).
# Mutants: tests/mutants/T153a (the judge's sentence without its reason), T153b (the question's line without its reason).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
engine_up
REL=0
release_wd() { # CODE ORDER... -> release names a new commit, of version v0.2.<n>, whose registry has ORDER and withdraws
  # order 1 for CODE
  local c=$1 r
  shift
  REL=$((REL + 1)) TC=$(printf '%040x' $((16384 + REL)))
  r="$FX/registry-v0.2.$REL.tsv"
  install_registry "$r" "v0.2.$REL" "$@"
  printf 'withdraw\t%s\t%s\n' "$IB1" "$c" >> "$r"
  install_tree "$r" "$TC"
  route_drop "$API/heads/release"; commit_route heads/release "$TC"
}
N="The recipe household"
STOP='It keeps serving: `auster stop` stops the server meanwhile, and `auster start` starts it again.'
while IFS=$'\t' read -r c judge question <&3; do
  release_wd "$c" "$IB1"
  update_run ''
  same "$RC" 3 "$c, nothing else offered: exit 3, as today"
  judge=${judge//@N@/$N}; judge=${judge//@B@/$IB1}; judge=${judge//@STOP@/$STOP}
  says "$judge" "  ...the judge says section 2.5's sentence"
  says_not stolen "  ...and names no code it does not know"
  release_wd "$c" "$IB1" "$IB2"
  update_run $'no\n'
  same "$RC" 1 "$c, a move to order 2 offered, answered no: exit 1"
  says "  After       build $IB2 (standin-b.gguf)" "  ...the move is the question's"
  printf '%b\n' "$question" > "$W/question"
  if [ "$(wc -l < "$W/question" | tr -d ' ')" = 1 ]; then says "$(cat "$W/question")" "  ...and it carries section 2.5's line"
  else
    grep -A1 -xF -- "$(head -n 1 "$W/question")" "$W/out" > "$W/got"
    same "$(cat "$W/got")" "$(cat "$W/question")" "  ...and it carries section 2.5's line, wrapped at a word under its column"
  fi
  awk 'length($0) > 120' "$W/question" | grep -q . && bad "  ...a line over 120 characters" || ok "  ...no line of it over 120 characters"
  says_not stolen "  ...and names no code it does not know"
done 3<<'EOF'
security	@N@: the build it serves, @B@, has been withdrawn because a security problem was found in it (security). No other build is offered for this Mac; it keeps serving: `auster stop` stops the server meanwhile, and `auster start` starts it again.	  Withdrawn   The build it serves now has been withdrawn because a security problem was found in it (security).
egress	@N@: the build it serves, @B@, has been withdrawn because it was found to connect to the internet by itself (egress). No other build is offered for this Mac; it keeps serving: `auster stop` stops the server meanwhile, and `auster start` starts it again.	  Withdrawn   The build it serves now has been withdrawn because it was found to connect to the internet\n              by itself (egress).
quality	@N@: the build it serves, @B@, has been withdrawn because it was found to give poor or wrong answers (quality). No other build is offered for this Mac; it keeps serving.	  Withdrawn   The build it serves now has been withdrawn because it was found to give poor or wrong answers (quality).
license	@N@: the build it serves, @B@, has been withdrawn because its license no longer lets Auster offer it (license). No other build is offered for this Mac; it keeps serving.	  Withdrawn   The build it serves now has been withdrawn because its license no longer lets Auster offer it (license).
publisher	@N@: the build it serves, @B@, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). No other build is offered for this Mac; it keeps serving.	  Withdrawn   The build it serves now has been withdrawn because a file it is made from is no longer offered by its\n              publisher (publisher).
stolen	@N@: the build it serves, @B@, has been withdrawn, and no other build is offered for this Mac; it keeps serving.	  Withdrawn   The build it serves now has been withdrawn.
superseded	@N@: the build it serves, @B@, has been replaced by a newer build (superseded). No other build is offered for this Mac; it keeps serving, and nothing needs doing.	  Replaced    The build it serves now has been replaced by a newer build (superseded).
corrected	@N@: the build it serves, @B@, has been replaced by the same files with corrected figures (corrected). No other build is offered for this Mac; it keeps serving, and nothing needs doing.	  Replaced    The build it serves now has been replaced by the same files with corrected figures (corrected).
EOF
done_
