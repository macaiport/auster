# T157 (docs/plans/withdrawn.md, as built): the registry gate fails a registry in which a build that an order named is
# withdrawn and no longer in its recipe's latest order, and names the withdraw line, the build, the recipe and the
# order's line; a withdrawn build left in the order, first or not, passes. A Mac's rollback sees a withdrawal only for
# a build in the order it reads (registry.js reports the order's builds), and a Mac's reader cannot be changed once it
# has shipped, so the gate keeps the withdrawn build in the order for every version. Mutant: tests/mutants/T157a
# (the rule removed).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/registry-helpers.sh"
W=$(mktemp -d "${TMPDIR%/}/t157.XXXXXX")

extend "$REG/good-v0.1.0.tsv" "$W/dropped.tsv" "withdraw	$B1	security" "order	$HH	$B2"
g=$(gate "$W/dropped.tsv"); same $? 1 "a withdrawn build dropped from its recipe's latest order: the gate fails"
printf '%s\n' "$g" | grep -qxF "line 9: build $B1 is withdrawn, and the latest order of recipe $HH (line 10) no longer names it: a withdrawn build stays in its order" &&
  ok "  ...and names the withdraw line, the build, the recipe and the order's line" || bad "  ...no such line in [$g]"

extend "$REG/good-v0.1.0.tsv" "$W/kept.tsv" "withdraw	$B1	security"
g=$(gate "$W/kept.tsv"); same $? 0 "a withdrawn build left in the order: the gate passes"

extend "$REG/good-v0.1.0.tsv" "$W/moved.tsv" "withdraw	$B1	license" "order	$HH	$B2	$B1"
g=$(gate "$W/moved.tsv"); same $? 0 "a withdrawn build moved to the end of a new order: the gate passes"
done_
