# T155 (U8; D3.6, "A known limit"; docs/plans/withdrawn.md, section 4, O1): the repair's words when the publisher no longer
# offers a file of the build in use. On a Mac that installed order 1 and serves it, its model changed at the same size and
# each run's tree a release newer than the stamp: (i) the publisher's HEAD answering 404, kept/ empty, Auster's programs
# changing too: the publisher's sentence with the new `keep` ("<name> stays on build <b>, and nothing was fetched."), then
# the `auster remove` sentence, never "Pasting the installer line again fetches it again.", exit 3, nothing fetched,
# nothing restarted, no program changed; (ii) 404, kept/ holding an entry: the rollback sentence, and with jobs/previous/
# its "run it twice"; (iii) kept/ holding an entry withdrawn `security` in _update/registry: "(it may ask for
# --withdrawn-ok)", before "run it twice" when both apply, and none for an entry withdrawn `superseded`; (iv) a size other
# than the registry's: as (i); (v) 404 with order 1 withdrawn `publisher` and order 2 waiting: the "cannot move it to
# build <p>" sentence first; (vi) the host not reached: today's words after the new `keep`. And the guide's Updates page
# (site/pages/updates.html) holds section 4's sentence for the guide.
# Mutants: tests/mutants/T155a (AU_RP_GONE never set), T155b (set for a host not reached too), T155c (the old keep).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
. "$TESTS/rollback-helpers.sh"
update_install
engine_up
S="$DATA/builds/$IR/serving" K="$DATA/builds/$IR/kept" ST="$DATA/_update/scripts" P="$DATA/jobs/previous"
REL=0
fresh() { # [CODE] -> release names a new commit, of version v0.2.<n>, whose tree is $ROOT's, its registry withdrawing order 1
  # for CODE when one is given; TC its commit, T its source folder
  local r
  REL=$((REL + 1)) TC=$(printf '%040x' $((20480 + REL)))
  r="$FX/registry-v0.2.$REL.tsv"
  install_registry "$r" "v0.2.$REL"
  [ -z "${1:-}" ] || printf 'withdraw\t%s\t%s\n' "$IB1" "$1" >> "$r"
  install_tree "$r" "$TC"
  route_drop "$API/heads/release"; commit_route heads/release "$TC"
  T="$FX/tree-src-$TC"
}
new_programs() { printf '# a change in v0.2.%s\n' "$REL" >> "$T/common/auster-check"; tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"; }
previous_put() { mkdir -m 700 "$P"; cp -p "$DATA/bin/auster" "$DATA"/jobs/auster-* "$DATA"/jobs/*.js "$DATA/jobs/mint-id" "$P/"; }
progs() { snapshot "$DATA/bin"; snapshot "$DATA/jobs"; }
kicks() { job_calls "$1" | grep -o 'launchctl kickstart' | wc -l | tr -d ' '; }
hosts() { requests | grep -E 'huggingface|cdn\.example|github\.com/ggml|objects\.example' | tr '\n' ' '; }
mark() { N=$(wc -l < "$STUB_LOG"); rm -rf "$STUB_CURL_DIR/requests"; S0=$(cat "$S"); ST0=$(cat "$ST"); PR0=$(progs); }
head_a() { route_drop "$URL_A"; curl_route HEAD "$URL_A" "$@"; curl_route GET "$URL_A" 302 - "Location: https://cdn.example.test/a"; }
n=$(stat -f %z "$DATA/store/$SA")
{ head -c $((n / 2)) "$DATA/store/$SA"; printf 'X'; tail -c +$((n / 2 + 2)) "$DATA/store/$SA"; } > "$W/changed"
chmod 644 "$DATA/store/$SA"; cat "$W/changed" > "$DATA/store/$SA"; chmod 444 "$DATA/store/$SA"
CHANGED=$(shasum -a 256 < "$DATA/store/$SA")
KEEP="The recipe household stays on build $IB1, and nothing was fetched."
NOT='Pasting the installer line again will not fetch it either.'
REMOVE='`auster remove`, answering yes to both its questions, then the installer line from the guide, installs the build offered now from the start, and every device then needs a new key.'
BACK='`auster rollback` goes back to what it served before, with no download'
WHOLE=", if that build's files are still whole on this Mac, and the next paste moves on from there; otherwise $REMOVE"
TWICE=" (run it twice: the first time puts Auster's previous programs back)"
FLAG=' (it may ask for --withdrawn-ok)'
untouched() { # LABEL -> exit 3, nothing fetched but the publisher's HEAD, nothing restarted, serving, the stamp and the model
  same "$RC" 3 "$1: exit 3"
  [ "$1" = "(vi) Hugging Face not reached" ] || says_not "Pasting the installer line again fetches it again." "  ...never \"fetches it again\""
  same "$(kicks "$N"):$(job_calls "$N")" "0:" "  ...nothing restarted"
  same "$(cat "$S"):$(cat "$ST"):$(shasum -a 256 < "$DATA/store/$SA")" "$S0:$ST0:$CHANGED" "  ...serving, the stamp and the changed model as they were"
}

# --- (i) 404, kept/ empty, the programs changing too
fresh; new_programs
head_a 404 -
mark
update_run $'yes\n'
untouched "(i) 404, kept/ empty"
says "The publisher no longer offers standin-a.gguf, so it cannot be fetched again. $KEEP" "  ...the publisher's sentence, with the new keep"
says "$NOT $REMOVE" "  ...then the auster remove sentence"
same "$(hosts)" "HEAD $URL_A " "  ...nothing fetched: the publisher's HEAD alone"
same "$(progs)" "$PR0" "  ...no program changed"
says "Auster's own programs of v0.2.$REL are not put in place while a file of the build this Mac serves cannot be fetched again." "  ...and it says so"

# --- (ii) 404, kept/ holding an entry; then with jobs/previous/
kept_put "$IB2" "$IMB" 4 32768 36.9
fresh
mark
update_run $'yes\n'
untouched "(ii) 404, kept/ holding an entry"
says "$NOT $BACK$WHOLE" "  ...the rollback sentence"
previous_put
fresh
mark
update_run $'yes\n'
untouched "  with jobs/previous/ there"
says "$NOT $BACK$TWICE$WHOLE" "  ...the rollback sentence, with run it twice"
rm -rf "$P"

# --- (iii) kept/'s entry withdrawn in _update/registry
{ cat "$FX/registry.tsv"; printf 'withdraw\t%s\tsecurity\n' "$IB2"; } > "$DATA/_update/registry"
fresh
mark
update_run $'yes\n'
untouched "(iii) kept/'s entry withdrawn security"
says "$NOT $BACK$FLAG$WHOLE" "  ...it may ask for --withdrawn-ok"
previous_put
fresh
mark
update_run $'yes\n'
says "$NOT $BACK$FLAG$TWICE$WHOLE" "  with jobs/previous/ there too: the flag's parenthesis, then run it twice"
rm -rf "$P"
{ cat "$FX/registry.tsv"; printf 'withdraw\t%s\tsuperseded\n' "$IB2"; } > "$DATA/_update/registry"
fresh
mark
update_run $'yes\n'
says "$NOT $BACK$WHOLE" "  kept/'s entry withdrawn superseded: no flag named"
cp "$FX/registry.tsv" "$DATA/_update/registry"
rm -f "$K"/*

# --- (iv) a size other than the registry's
head_a 302 - "Location: https://cdn.example.test/a" "x-linked-size: 3401" "x-linked-etag: \"$SA\""
fresh
mark
update_run $'yes\n'
untouched "(iv) a size other than the registry's, kept/ empty"
says "The publisher reports a size for standin-a.gguf other than the registry's, so it cannot be fetched again. $KEEP" "  ...the publisher's sentence, with the new keep"
says "$NOT $REMOVE" "  ...then the auster remove sentence"

# --- (v) 404, order 1 withdrawn publisher, order 2 waiting
head_a 404 -
fresh publisher
mark
update_run $'yes\n'
untouched "(v) 404, order 1 withdrawn publisher and order 2 waiting"
says "So the update cannot move it to build $IB2 either: the build it serves is made whole before anything restarts it. $NOT $REMOVE" \
  "  ...the cannot-move sentence first"
says_not "Update household now?" "  ...and no question"

# --- (vi) the host not reached
head_a exit:6 -
fresh
mark
update_run $'yes\n'
untouched "(vi) Hugging Face not reached"
says "Hugging Face could not be reached to ask about standin-a.gguf, so it cannot be fetched again. $KEEP" "  ...its sentence, with the new keep"
grep -qxF "Pasting the installer line again fetches it again." "$W/out" && ok "  ...then today's words" || bad "  ...$(tail -n 6 "$W/out")"
says_not "$NOT" "  ...and not \"will not fetch it either\""

# --- the guide's Updates page states the limit, in section 4's words
GUIDE="When the publisher of a build no longer offers one of its files, and that file is missing or changed on a Mac (a Mac restored from Time Machine has none of its model files), an update cannot repair it or move past it. auster rollback goes back to an earlier build whose files are whole; otherwise auster remove, answering yes to both its questions, and a fresh install, after which every device needs a new key."
same "$(sed 's/<[^>]*>//g' "$ROOT/site/pages/updates.html" | grep -cxF -- "$GUIDE")" 1 "the guide's Updates page holds section 4's sentence, once"
done_
