# T151 (U8; B6, D3.8; docs/plans/withdrawn.md, sections 2.1 to 2.3): `auster status` for every code under each of the
# words withdrawn, waiting and passed-over, from a stand-in rule file whose --recipes prints the lines (as T20's does),
# with the server running and with builds/stopped there: each of the 48 sentences byte for byte (eight codes, `other`
# among them, a recipe line each, each with a build and a label of its own), and none of the stopped ones says "keeps
# serving". The word withdrawn with the reasons withdrawn,held says (withdrawn, held) and then the held sentence, and with
# the reasons withdrawn alone no held sentence. The word same with a code, and the word unknown with a code, say no
# withdrawal line; a withdrawal field of `Security`, of 21 letters, or holding an escape sequence says no withdrawal line
# (the word waiting), and a code a newer rule file knows says `other`'s words. A code appears only in parentheses
# directly after the words of its reason, and ends its sentence.
# Mutants: tests/mutants/T151a (every code said as an unknown one), T151b (a field out of form taken as `other`), T151c
# (no withdrawal line beside a build waiting), T151d (the held sentence never said), T151e (the stopped forms never chosen).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
U="$DATA/_update"
cat > "$U/updates.sh" <<'UPD'
# T151's stand-in for the rule file: --recipes prints the file beside it; with no option, its first line
d=${0%/*}
case "${1:-}" in --recipes) cat "$d/t151-recipes" ;; *) head -n 1 "$d/t151-recipes" ;; esac
UPD
bid() { printf 'b%s' "$(printf '%012d' "$1" | tr 0-9 a-j)"; }   # N -> a build id of its own for line N
T=$'\t'
CODES="security egress quality license publisher other superseded corrected"
line() { # N WORD REASONS CODE LABEL -> a recipe line for this Mac's recipe, its build bid N
  case "$2" in
    waiting) printf 'recipe\t%s\twaiting\t%s\t%s\t%s\t%s\t2040\t4\t32768\t45000\t46000\t%s\tstandin-b.gguf\t2026-12-01\n' "$IR" "$3" "$(bid "$1")" "$4" "$IB2" "$5" ;;
    *) printf 'recipe\t%s\t%s\t%s\t%s\t%s\t-\t-\t-\t-\t-\t-\t%s\t-\t2026-12-01\n' "$IR" "$2" "$3" "$(bid "$1")" "$4" "$5" ;;
  esac
}
{ printf 'ready\tv0.1.0\tv0.2.0\t-\n'
  n=0
  for c in $CODES; do
    n=$((n + 1)); line "$n" withdrawn withdrawn,fit "$c" "w-$c"
    n=$((n + 1)); line "$n" waiting - "$c" "a-$c"
    n=$((n + 1)); line "$n" passed-over room "$c" "p-$c"
  done
  line 101 withdrawn withdrawn,held security held-one
  line 102 withdrawn withdrawn quality alone-one
  line 103 same - security same-one
  line 104 unknown - security unknown-one
  line 105 waiting - Security upper-one
  line 106 waiting - abcdefghijklmnopqrstu long-one
  line 107 waiting - $'\033[31mred' escape-one
  line 108 waiting - stolen newer-one
} > "$U/t151-recipes"

# The 48 sentences, as docs/plans/withdrawn.md's tables give them, with the backticks Terminal shows: PLACE, STOPPED,
# CODE, the sentence, <name> written @N@, <reasons> @R@, <b> @B@
cat > "$W/sentences" <<'EOF'
withdrawn	no	security	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because a security problem was found in it (security). It keeps serving: `auster stop` stops the server meanwhile, and `auster start` starts it again.
withdrawn	yes	security	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because a security problem was found in it (security). The server is stopped (above).
withdrawn	no	egress	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving: `auster stop` stops the server meanwhile, and `auster start` starts it again.
withdrawn	yes	egress	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because it was found to connect to the internet by itself (egress). The server is stopped (above).
withdrawn	no	quality	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving, and `auster status` says when another build is offered.
withdrawn	yes	quality	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because it was found to give poor or wrong answers (quality). The server is stopped (above).
withdrawn	no	license	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving, and `auster status` says when another build is offered.
withdrawn	yes	license	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because its license no longer lets Auster offer it (license). The server is stopped (above).
withdrawn	no	publisher	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving, and `auster status` says when another build is offered.
withdrawn	yes	publisher	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). The server is stopped (above).
withdrawn	no	other	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn. It keeps serving, and `auster status` says when another build is offered.
withdrawn	yes	other	@N@: withdrawn, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been withdrawn. The server is stopped (above).
withdrawn	no	superseded	@N@: replaced, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been replaced by a newer build (superseded). It keeps serving, and nothing needs doing.
withdrawn	yes	superseded	@N@: replaced, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been replaced by a newer build (superseded). The server is stopped (above).
withdrawn	no	corrected	@N@: replaced, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been replaced by the same files with corrected figures (corrected). It keeps serving, and nothing needs doing.
withdrawn	yes	corrected	@N@: replaced, and no other build is offered for this Mac now (@R@). The build it serves, @B@, has been replaced by the same files with corrected figures (corrected). The server is stopped (above).
waiting	no	security	The build it serves now, @B@, has been withdrawn because a security problem was found in it (security). It keeps serving until the update above is made.
waiting	yes	security	The build it serves now, @B@, has been withdrawn because a security problem was found in it (security). The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
waiting	no	egress	The build it serves now, @B@, has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving until the update above is made.
waiting	yes	egress	The build it serves now, @B@, has been withdrawn because it was found to connect to the internet by itself (egress). The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
waiting	no	quality	The build it serves now, @B@, has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving until the update above is made.
waiting	yes	quality	The build it serves now, @B@, has been withdrawn because it was found to give poor or wrong answers (quality). The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
waiting	no	license	The build it serves now, @B@, has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving until the update above is made.
waiting	yes	license	The build it serves now, @B@, has been withdrawn because its license no longer lets Auster offer it (license). The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
waiting	no	publisher	The build it serves now, @B@, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving until the update above is made.
waiting	yes	publisher	The build it serves now, @B@, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
waiting	no	other	The build it serves now, @B@, has been withdrawn. It keeps serving until the update above is made.
waiting	yes	other	The build it serves now, @B@, has been withdrawn. The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
waiting	no	superseded	The build it serves now, @B@, has been replaced by a newer build (superseded). Nothing needs doing before the update above.
waiting	yes	superseded	The build it serves now, @B@, has been replaced by a newer build (superseded). The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
waiting	no	corrected	The build it serves now, @B@, has been replaced by the same files with corrected figures (corrected). Nothing needs doing before the update above.
waiting	yes	corrected	The build it serves now, @B@, has been replaced by the same files with corrected figures (corrected). The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.
passed-over	no	security	The build it serves, @B@, has been withdrawn because a security problem was found in it (security). It keeps serving: `auster stop` stops the server meanwhile, and `auster start` starts it again.
passed-over	yes	security	The build it serves, @B@, has been withdrawn because a security problem was found in it (security). The server is stopped (above).
passed-over	no	egress	The build it serves, @B@, has been withdrawn because it was found to connect to the internet by itself (egress). It keeps serving: `auster stop` stops the server meanwhile, and `auster start` starts it again.
passed-over	yes	egress	The build it serves, @B@, has been withdrawn because it was found to connect to the internet by itself (egress). The server is stopped (above).
passed-over	no	quality	The build it serves, @B@, has been withdrawn because it was found to give poor or wrong answers (quality). It keeps serving.
passed-over	yes	quality	The build it serves, @B@, has been withdrawn because it was found to give poor or wrong answers (quality). The server is stopped (above).
passed-over	no	license	The build it serves, @B@, has been withdrawn because its license no longer lets Auster offer it (license). It keeps serving.
passed-over	yes	license	The build it serves, @B@, has been withdrawn because its license no longer lets Auster offer it (license). The server is stopped (above).
passed-over	no	publisher	The build it serves, @B@, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). It keeps serving.
passed-over	yes	publisher	The build it serves, @B@, has been withdrawn because a file it is made from is no longer offered by its publisher (publisher). The server is stopped (above).
passed-over	no	other	The build it serves, @B@, has been withdrawn. It keeps serving.
passed-over	yes	other	The build it serves, @B@, has been withdrawn. The server is stopped (above).
passed-over	no	superseded	The build it serves, @B@, has been replaced by a newer build (superseded). It keeps serving, and nothing needs doing.
passed-over	yes	superseded	The build it serves, @B@, has been replaced by a newer build (superseded). The server is stopped (above).
passed-over	no	corrected	The build it serves, @B@, has been replaced by the same files with corrected figures (corrected). It keeps serving, and nothing needs doing.
passed-over	yes	corrected	The build it serves, @B@, has been replaced by the same files with corrected figures (corrected). The server is stopped (above).
EOF
same "$(wc -l < "$W/sentences" | tr -d ' ')" 48 "the plan's sentences: 48"
nth() { # WORD CODE -> the number of that line in t151-recipes
  local i=0 c k=0
  for c in $CODES; do
    i=$((i + 1))
    [ "$c" = "$2" ] || continue
    case "$1" in withdrawn) k=$((3 * i - 2)) ;; waiting) k=$((3 * i - 1)) ;; passed-over) k=$((3 * i)) ;; esac
  done
  printf '%s' "$k"
}
label() { case "$1" in withdrawn) printf 'w-%s' "$2" ;; waiting) printf 'a-%s' "$2" ;; *) printf 'p-%s' "$2" ;; esac; }
HELD='A build held on this Mac is not offered: `auster unhold` lets it back.'
no_line() { # BUILD LABEL -> ok when no line of the output gives BUILD a withdrawal
  if grep -qF "$1, has been" "$W/out"; then bad "$2: $(grep -F "$1, has been" "$W/out")"; else ok "$2"; fi
}

for stopped in no yes; do
  if [ "$stopped" = yes ]; then printf 'auster-record 1\thousehold\t2026-11-30T08:00:00Z\n' > "$DATA/builds/stopped"; st="builds/stopped there"
  else rm -f "$DATA/builds/stopped"; st="the server running"; fi
  auster status
  same "$RC" 0 "$st: status exits 0"
  while IFS="$T" read -r word s code text; do
    [ "$s" = "$stopped" ] || continue
    k=$(nth "$word" "$code") b=$(bid "$(nth "$word" "$code")")
    text=${text//@N@/The recipe $(label "$word" "$code")}; text=${text//@R@/withdrawn, does not fit}; text=${text//@B@/$b}
    if grep -qxF -- "$text" "$W/out"; then ok "$st, $word, $code: the plan's sentence"
    else bad "$st, $word, $code: [$text] not in: $(grep -F "$b" "$W/out")"; fi
    if [ "$word" = waiting ]; then   # after the waiting lines, whose last says nothing changes until auster update asks
      same "$(grep -B1 -xF -- "$text" "$W/out" | head -n 1)" 'Nothing is fetched or changed until `auster update` asks and is answered yes.' "  ...after the waiting lines"
    elif [ "$word" = passed-over ]; then
      same "$(grep -B1 -xF -- "$text" "$W/out" | head -n 1)" "The recipe $(label "$word" "$code"): passed over (no room). No update is offered for it." "  ...after the passed-over line"
    fi
  done < "$W/sentences"
  if [ "$stopped" = yes ]; then
    same "$(grep -c 'keeps serving' "$W/out")" 0 "$st: no sentence says that it keeps serving"
  fi
  same "$(grep -c -xF -- "$HELD" "$W/out")" 1 "$st: the held sentence, once"
  same "$(grep -A1 -F 'The recipe held-one: ' "$W/out" | sed -n 2p)" "$HELD" "  ...straight after the line whose reasons are withdrawn,held"
  grep -qF "The recipe held-one: withdrawn, and no other build is offered for this Mac now (withdrawn, held). " "$W/out" &&
    ok "  ...which says (withdrawn, held)" || bad "  ...$(grep -F held-one "$W/out")"
  grep -qF "The recipe alone-one: withdrawn, and no other build is offered for this Mac now (withdrawn). " "$W/out" &&
    ok "$st: the reasons withdrawn alone: (withdrawn), and no held sentence after it" || bad "$st: $(grep -F alone-one "$W/out")"
  no_line "$(bid 103)" "$st: the word same with a code: no withdrawal line"
  no_line "$(bid 104)" "$st: the word unknown with a code: no withdrawal line"
  no_line "$(bid 105)" "$st: a withdrawal field of Security: no withdrawal line"
  no_line "$(bid 106)" "$st: a withdrawal field of 21 letters: no withdrawal line"
  no_line "$(bid 107)" "$st: a withdrawal field holding an escape sequence: no withdrawal line"
  grep -q $'\033' "$W/out" && bad "$st: an escape sequence was printed" || ok "  ...and no escape sequence printed"
  grep -qxF "The build it serves now, $(bid 108), has been withdrawn.$( [ "$stopped" = yes ] && printf ' The server is stopped (above). `auster start` starts it, and `auster update` then moves it to the build above.' || printf ' It keeps serving until the update above is made.')" "$W/out" &&
    ok "$st: a code a newer rule file knows: other's words" || bad "$st: $(grep -F "$(bid 108)" "$W/out")"
  grep -q stolen "$W/out" && bad "  ...stolen was printed" || ok "  ...and the code is not printed"
  # a code only in parentheses, directly after the words of its reason, and ending its sentence
  wrong=0
  for c in security egress quality license publisher superseded corrected; do
    case "$c" in
      security) r='a security problem was found in it' ;; egress) r='it was found to connect to the internet by itself' ;;
      quality) r='it was found to give poor or wrong answers' ;; license) r='its license no longer lets Auster offer it' ;;
      publisher) r='a file it is made from is no longer offered by its publisher' ;; superseded) r='a newer build' ;;
      corrected) r='the same files with corrected figures' ;;
    esac
    all=$(grep -o "($c)" "$W/out" | grep -c .)
    right=$(grep -oE "$r \\($c\\)\\.( |\$)" "$W/out" | grep -c .)
    [ "$all" -gt 0 ] && [ "$all" = "$right" ] || { bad "$st, ($c): $all in parentheses, $right after the words of its reason and ending its sentence"; wrong=1; }
  done
  [ "$wrong" = 1 ] || ok "$st: each code only in parentheses, after the words of its reason, ending its sentence"
done
done_
