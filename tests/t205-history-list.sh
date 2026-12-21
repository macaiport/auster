# T205: the list (docs/plans/history.md, sections 5 and 8), door/history-pages beside what it names:
# - Every line is two sha256s, two spaces between them, and its second is the sha256 of door/history.js as it is: a line
#   left for the script before would make its page not listed, and its devices would carry nothing.
# - Every engine registry.tsv pins (each `engine` line: a fact line is never removed once released, so it is also every
#   engine a household may still run) has its page in tests/fixtures/pages/, named by its build, and a line whose first
#   field is that page's sha256. (The registry's `page` lines are step 7's, and so is their clause.)
# Mutants: T205a (the line kept for the script before: the second field not compared), T205b (an engine pinned whose
# page has no line).
. "$TESTS/lib.sh"
L=$ROOT/door/history-pages
S=$(shasum -a 256 < "$ROOT/door/history.js" | cut -c1-64)
H='[0-9a-f]\{64\}'
same "$(grep -c . "$L")" "$(wc -l < "$L" | tr -d ' ')" "the list: no empty line, and every line ended"
same "$(grep -vc "^$H  $H\$" "$L")" 0 "  ...each line two sha256s, two spaces between them"
same "$(grep -vc "  $S\$" "$L")" 0 "  ...and each line's second the sha256 of door/history.js as it is"
same "$(cut -c1-64 "$L" | sort | uniq -d)" "" "  ...and no page with two lines"
n=0
while IFS='	' read -r kind _ _ build _; do
  [ "$kind" = engine ] || continue
  n=$((n + 1))
  p=$TESTS/fixtures/pages/$build.html
  if [ ! -f "$p" ]; then bad "engine $build: no page in tests/fixtures/pages"; continue; fi
  same "$(grep -c "^$(shasum -a 256 < "$p" | cut -c1-64)  $S\$" "$L")" 1 "engine $build: its page has its line, with the script as it is"
done < "$ROOT/registry.tsv"
[ "$n" -gt 0 ] && ok "the registry pins $n engine(s)" || bad "the registry pins no engine"
done_
