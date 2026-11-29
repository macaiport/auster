# T150 (docs/plans/site.md, section 11): the links. In a production build and a preview build of the tree, every
# link inside the site (an href, src or srcset that begins with one /) leads to a page or file the build made: / read
# as index.html, /x/ as x/index.html, a fragment or a query left off. A link to a fragment alone stays on its page, and
# links that leave the site are T147's.
# Mutants: tests/mutants/T150a (a link to a page not built), T150b (an image whose file was not copied).
. "$TESTS/lib.sh"
. "$TESTS/site-helpers.sh"
site_tree
for mode in production preview; do
  O="$W/$mode"
  if [ "$mode" = preview ]; then site_build "$O" --preview; else site_build "$O"; fi
  site_built "the $mode build"
  for f in $(site_html "$O"); do
    n=${f#"$O"/} links=0 lost=
    while IFS= read -r v; do
      v=${v#*\"}; v=${v%\"}; v=${v%% *}; v=${v%%#*}; v=${v%%\?*}
      case "$v" in /|/[!/]*) ;; *) continue ;; esac
      links=$((links + 1))
      t=${v#/}; case "$t" in ''|*/) t="${t}index.html" ;; esac
      [ -f "$O/$t" ] || lost="$lost $v"
    done < <(tr '\n' ' ' < "$f" | grep -Eo '(href|src|srcset)="[^"]*"')
    same "$lost" "" "$mode $n: each of its $links links inside the site leads to a page or file the build made"
  done
done
done_
