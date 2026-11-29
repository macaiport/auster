# T145 (docs/plans/site.md, sections 5, 6 and 11): the build, site/build, on a copy of the tree. Every page that
# site/pages.tsv names is built at its path (/ as index.html, /x/ as x/index.html, /404.html as itself) and no other
# page is; each is inside site/frame.html (the doctype first, its header, its main and its footer) with its own
# <title>: "Auster, the guide" for /, "<title> · Auster, the guide" for the rest, and "Preview · " before it in a
# preview; no {{ is left; the skip link comes first in <body>, after the preview note in a preview; exactly one
# aria-current="page" marks the page's own link (none on 404.html, which nothing links to). Nothing is written outside
# <out>: the tree, the home folder and $TMPDIR are as they were. A missing <out> is made; an <out> that holds a file,
# a hidden one included, is refused and left as it was; a page in pages.tsv with no body fails the build, with
# site/build: on standard error, and writes nothing.
# Mutants: tests/mutants/T145a (one page built without the frame), T145b (an <out> that holds a file is not refused),
# T145c (a placeholder left, and the check for a leftover {{ gone), T145d (the home link marked current on every page).
. "$TESTS/lib.sh"
. "$TESTS/site-helpers.sh"
site_tree
SKIP='<a class="skip" href="#main">Skip to the text</a>'
NOTE='<p class="preview">Preview, not the published guide: it describes work not yet released, and may change.</p>'

# --- a production build into a missing <out>, with $TMPDIR a folder of its own
O="$W/p/out"
mkdir "$W/p" "$W/t" && : > "$W/mark"
TMPDIR="$W/t/" /bin/bash "$X/site/build" "$O" > "$W/build.out" 2> "$W/build.err"; RC=$?
ERR=$(cat "$W/build.err"); SAID=$(cat "$W/build.out")
site_built "the build of the tree exits 0 and says nothing"
[ -d "$O" ] && ok "  ...and makes the missing <out>" || bad "  ...and makes no <out>"
same "$(find "$X" "$HOME" -newer "$W/mark" | tr '\n' ' ')" "" "  ...and writes nothing in the tree or the home folder"
same "$(ls -A "$W/t")$(ls -A "$W/p")" "out" "  ...nor in \$TMPDIR, whose folder it deleted, nor beside <out>"

O2="$W/preview"
site_build "$O2" --preview
site_built "the preview build exits 0 and says nothing"

expected=
while IFS=$'\t' read -r p t v b o; do
  case "$p" in ''|'#'*) continue ;; esac
  f=${p#/}; case "$f" in ''|*/) f="${f}index.html" ;; esac
  expected="$expected$O/$f
"
  [ "$p" = / ] && title='Auster, the guide' || title="$t · Auster, the guide"
  if [ ! -f "$O/$f" ]; then bad "$p is not built at $f"; continue; fi
  page=$(cat "$O/$f")
  first=$(sed -n 1p "$O/$f") last=$(sed -n '$p' "$O/$f")
  frame=0
  for s in '<header class="site">' '<main id="main">' '<footer class="site">' '<nav aria-label="Every page">'; do
    [ "$(grep -cxF "$s" "$O/$f")" = 1 ] && frame=$((frame + 1))
  done
  same "$first|$last|$frame" "<!doctype html>|</html>|4" "$p is built at $f, inside the frame"
  same "$(grep -c '<title>' "$O/$f")|$(grep -cxF "<title>$title</title>" "$O/$f")" "1|1" "  ...with its title, $title"
  same "$(sed -n '/^<body>$/{n;p;}' "$O/$f")" "$SKIP" "  ...the skip link first in <body>"
  case "$page" in *'{{'*) bad "  ...a {{ is left in it: $(grep -o '{{[^}]*}*' "$O/$f" | head -n 1)" ;; *) ok "  ...no {{ is left" ;; esac
  cur=$(grep -o '<a [^>]*aria-current="page"[^>]*>' "$O/$f")
  case "$p" in
    */) same "$(printf '%s\n' "$cur" | grep -c .)|$(printf '%s\n' "$cur" | grep -c " href=\"$p\"")" "1|1" \
          "  ...one aria-current=\"page\", on its own link" ;;
    *) same "$cur" "" "  ...no aria-current=\"page\": nothing links to it" ;;
  esac
  [ -f "$O2/$f" ] && same "$(grep -cxF "<title>Preview · $title</title>" "$O2/$f")|$(sed -n '/^<body>$/{n;p;n;p;}' "$O2/$f")" \
    "1|$NOTE
$SKIP" "  ...in the preview: Preview · before its title, then the note and the skip link first in <body>" ||
    bad "  ...the preview has no $f"
done < "$X/site/pages.tsv"
same "$(site_html "$O")" "$(printf '%s' "$expected" | sort)" "no page is built that pages.tsv does not name"
[ -f "$O/404.html" ] && ok "404.html is built" || bad "404.html is not built"
case "$(cat "$O"/*.html "$O"/*/*.html "$O2"/*.html "$O2"/*/*.html)" in
  *'{{'*) bad "a {{ is left somewhere" ;; *) ok "no {{ is left in either build" ;;
esac

# --- an <out> that holds a file
mkdir "$W/full" && printf 'keep\n' > "$W/full/keep"
site_build "$W/full"
case "$RC:$ERR" in "1:site/build: "*) ok "an <out> that holds a file is refused ($ERR)" ;; *) bad "an <out> that holds a file: exit $RC, said [$ERR]" ;; esac
same "$(ls -A "$W/full" | tr '\n' ' ')|$(cat "$W/full/keep")" "keep |keep" "  ...and left as it was"
mkdir "$W/hidden" && : > "$W/hidden/.keep"
site_build "$W/hidden"
same "$RC|$(ls -A "$W/hidden" | tr '\n' ' ')" "1|.keep " "an <out> that holds only a hidden file is refused and left as it was"
mkdir "$W/empty"
site_build "$W/empty"
same "$RC|$(ls "$W/empty/install")" "0|index.html" "an empty <out> is taken"

# --- a page with no body
printf '/gone/\tGone\tGone\tgone.html\t-\n' >> "$X/site/pages.tsv"
site_build "$W/nobody"
site_refused "$W/nobody" "a page in pages.tsv with no body fails the build"
done_
