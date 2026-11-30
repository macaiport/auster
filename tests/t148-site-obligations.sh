# T148 (docs/plans/site.md, sections 4, 9 and 11): the obligations. Section 9's table is read from docs/plans/site.md
# itself, one row per source: its id, its file, a phrase copied from that file, its page and a word. Each row's phrase
# is on exactly one line of its file. site/pages.tsv declares for each page exactly the ids section 9 gives it, both
# ways. In a build of the tree, with a changelog typed here that names a release and with one that names none, each
# row's id is marked once in the whole site, by an element with data-obligation="<id>" on the row's page, opened and
# closed on one line, holding text and the row's word; no page marks an id that section 9 does not have. Every line of
# docs/plans/*.md but site.md that matches "the guide says|the guide asks|said in the guide|the guide never", case
# ignored, holds the phrase of a row of that file. A failure names the id and the file (for a line that no row covers,
# the file and the line), since a re-wrapped line in a plan is the likeliest cause.
# Mutants: tests/mutants/T148a (the check-off marker deleted from site/pages/updates.html), T148b (a line in
# docs/plans/backup.md that no row covers), T148c (no-news's phrase reworded in docs/plans/v0.1.md).
. "$TESTS/lib.sh"
. "$TESTS/site-helpers.sh"
site_tree
PLAN="$ROOT/docs/plans/site.md"
PAGES_TSV="$ROOT/site/pages.tsv"
GUIDE='the guide says|the guide asks|said in the guide|the guide never'
RE_ID='^[a-z][a-z-]*$'
RE_FILE='^docs/plans/[a-z0-9.-]+\.md$'
RE_PAGE='^/([a-z0-9-]+/)*$'

# --- section 9's table, from the plan: id, file, phrase, page and word, a tab between each; the file's and the page's
# backticks taken off. A row that is not five cells is BAD and its line number
TABLE=$(awk '
  /^## / { in9 = ($0 ~ /^## 9\./); t = 0; next }
  !in9 { next }
  $0 == "| id | File | Phrase | Page | Word |" { t = 1; next }
  t && /^\|---/ { next }
  t && /^\|/ {
    n = split($0, c, "|")
    if (n != 7 || c[1] != "" || c[7] != "") { print "BAD\t" NR; next }
    for (i = 2; i <= 6; i++) { sub(/^ +/, "", c[i]); sub(/ +$/, "", c[i]) }
    for (i = 3; i <= 5; i += 2) if (c[i] ~ /^`[^`]+`$/) c[i] = substr(c[i], 2, length(c[i]) - 2)
    print c[2] "\t" c[3] "\t" c[4] "\t" c[5] "\t" c[6]
    next
  }
  t { t = 0 }' "$PLAN")
IDS=() FILES=() PHRASES=() PAGES=() WORDS=() n=0
while IFS=$'\t' read -r id file phrase page word; do
  [ -n "$id" ] || continue
  if [ "$id" = BAD ]; then bad "section 9 of docs/plans/site.md: line $file is not a row of five cells"; continue; fi
  if ! [[ $id =~ $RE_ID ]] || ! [[ $file =~ $RE_FILE ]] || ! [[ $page =~ $RE_PAGE ]] || [ -z "$phrase" ] || [ -z "$word" ]; then
    bad "section 9 of docs/plans/site.md: the row for [$id] is not an id, a plan, a phrase, a page and a word"
    continue
  fi
  IDS[n]=$id FILES[n]=$file PHRASES[n]=$phrase PAGES[n]=$page WORDS[n]=$word; n=$((n + 1))
done <<< "$TABLE"
[ "$n" -gt 0 ] && ok "section 9 of docs/plans/site.md has $n rows" || bad "section 9 of docs/plans/site.md has no row that can be read"

# --- each row's phrase, on exactly one line of its file
for ((i = 0; i < n; i++)); do
  f="$ROOT/${FILES[$i]}"
  if [ ! -f "$f" ]; then bad "${IDS[$i]}: its file, ${FILES[$i]}, is missing"; continue; fi
  same "$(grep -cF -- "${PHRASES[$i]}" "$f")" 1 "${IDS[$i]}: its phrase is on exactly one line of ${FILES[$i]}"
done

# --- site/pages.tsv's ids for each page are section 9's, both ways, for every page either names
pages=$( { awk -F'\t' '!/^#/ && NF { print $1 }' "$PAGES_TSV"
  for ((i = 0; i < n; i++)); do printf '%s\n' "${PAGES[$i]}"; done; } | sort -u)
for p in $pages; do
  declared=$(awk -F'\t' -v p="$p" '!/^#/ && $1 == p { print $5 }' "$PAGES_TSV" | tr ',' '\n' | grep -vx -- '-' | sort -u | tr '\n' ' ')
  given=$(for ((i = 0; i < n; i++)); do [ "${PAGES[$i]}" != "$p" ] || printf '%s\n' "${IDS[$i]}"; done | sort -u | tr '\n' ' ')
  same "$declared" "$given" "$p: site/pages.tsv declares the ids that section 9 of docs/plans/site.md gives it"
done

# --- the marked elements, in a build with a release and one with none
changelog() { # HEADING -> the tree's CHANGELOG.md with one section under HEADING
  printf '# Changelog\n\n%s\n\n**A change a household notices.** It says so.\n' "$1" > "$X/CHANGELOG.md"
}
k=0
for c in '## v0.4.2 (2026-12-01)' '## Unreleased'; do
  changelog "$c"
  k=$((k + 1)); O="$W/b-$k"
  site_build "$O"
  site_built "the build with a changelog whose first heading is $c"
  html=$(site_html "$O")
  for m in $(grep -ho 'data-obligation="[^"]*"' $html | sed 's/^data-obligation="//; s/"$//' | sort -u); do
    known=0
    for ((i = 0; i < n; i++)); do [ "${IDS[$i]}" != "$m" ] || known=1; done
    [ "$known" = 1 ] || bad "  ...[$m] is marked on $(grep -lF "data-obligation=\"$m\"" $html | sed "s|^$O||" | tr '\n' ' ')and section 9 of docs/plans/site.md has no such id"
  done
  for ((i = 0; i < n; i++)); do
    id=${IDS[$i]} p=${PAGES[$i]} word=${WORDS[$i]}
    body=$(awk -F'\t' -v p="$p" '!/^#/ && $1 == p { print $4 }' "$PAGES_TSV")
    where="$id (${FILES[$i]}), on $p from site/pages/${body:-nothing}"
    t=${p#/}index.html
    if [ ! -f "$O/$t" ]; then bad "  ...$where: the page is not built"; continue; fi
    mk="data-obligation=\"$id\""
    all=$(grep -hoF "$mk" $html | grep -c .)
    here=$(grep -oF "$mk" "$O/$t" | grep -c .)
    if [ "$here|$all" != "1|1" ]; then bad "  ...$where: marked $here times on its page and $all in the whole site, not once"; continue; fi
    line=$(grep -F "$mk" "$O/$t")
    tag=$(printf '%s\n' "$line" | sed -n "s/.*<\([a-z][a-z0-9]*\)[^>]* $mk[^>]*>.*/\1/p")
    rest=${line#*"$mk"}; rest=${rest#*>}
    case "$tag:$rest" in
      :*) bad "  ...$where: the marker is not an attribute of an element"; continue ;;
      *"</$tag>"*) ;;
      *) bad "  ...$where: its <$tag> is not closed on the line it opens on"; continue ;;
    esac
    text=$(printf '%s' "${rest%%"</$tag>"*}" | sed 's/<[^>]*>//g')
    case "$text" in
      *[![:space:]]*) ;;
      *) bad "  ...$where: its <$tag> holds no text"; continue ;;
    esac
    case "$text" in
      *"$word"*) ok "  ...$where: marked once in the site, by a <$tag> that holds \"$word\"" ;;
      *) bad "  ...$where: its <$tag> does not hold \"$word\": ${text:0:120}" ;;
    esac
  done
done

# --- every line of the other plans that says what the guide says, asks or never does, covered by a row of its file
lines=0
for f in "$ROOT"/docs/plans/*.md; do
  rel=docs/plans/${f##*/}
  [ "$rel" != docs/plans/site.md ] || continue
  while IFS= read -r l; do
    [ -n "$l" ] || continue
    num=${l%%:*} text=${l#*:} held=
    lines=$((lines + 1))
    for ((i = 0; i < n; i++)); do
      [ "${FILES[$i]}" = "$rel" ] || continue
      case "$text" in *"${PHRASES[$i]}"*) held=${IDS[$i]}; break ;; esac
    done
    if [ -n "$held" ]; then ok "$rel:$num says what the guide says, and holds the phrase of a row for $held"
    else bad "$rel:$num says what the guide says, and holds no phrase of section 9 of docs/plans/site.md (a new obligation, or a line re-wrapped): ${text:0:120}"; fi
  done < <(grep -inE "$GUIDE" "$f")
done
[ "$lines" -gt 0 ] && ok "docs/plans: $lines lines say what the guide says, asks or never does" ||
  bad "docs/plans: no line says what the guide says, so this check reads nothing"
done_
