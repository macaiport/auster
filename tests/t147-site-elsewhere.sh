# T147 (docs/plans/site.md, sections 6 and 8): nothing from elsewhere, in a production build and a preview build of
# the tree. No page holds <script, <style, <iframe, a style= attribute or an on...= attribute (a name that begins on,
# so data-obligation does not count); every src, srcset and <link> href is on the site; every other link that leaves
# it goes to https://github.com/macaiport/auster..., https://auster.works..., mailto: one of SD6's addresses
# (support@ and reports@ auster.build) or the Auster app's page in the App Store, its one address at Apple's, typed
# here (docs/plans/app-store.md, section 12, item 10), which Phones and iPads links to; style.css has no @import, no
# @font-face and no url( that leaves the site; every <pre> and <code> is printable ASCII. _headers' /* block is
# section 6's list exactly, typed here, and no line detaches a header (!); both builds carry the noindex of the two
# pages.dev host rules; a production build has no X-Robots-Tag under /*, no preview note and no robots meta; a preview
# has all three, and "Preview · " before every title.
# Mutants: tests/mutants/T147a (an image from another site), T147b (the CSP dropped), T147c (HSTS dropped), T147d (no
# noindex under a preview's /*), T147e (the preview note in a production build), T147f (another address at Apple's),
# T147g (the link to the app gone from Phones and iPads).
. "$TESTS/lib.sh"
. "$TESTS/site-helpers.sh"
site_tree
NOTE='<p class="preview">Preview, not the published guide: it describes work not yet released, and may change.</p>'
ROBOTS='<meta name="robots" content="noindex">'
NOINDEX='  X-Robots-Tag: noindex'
HEADERS=$(cat <<'EOF'
  Content-Security-Policy: default-src 'none'; img-src 'self'; style-src 'self'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'
  X-Content-Type-Options: nosniff
  X-Frame-Options: DENY
  Referrer-Policy: no-referrer
  Permissions-Policy: camera=(), microphone=(), geolocation=(), payment=()
  Cross-Origin-Opener-Policy: same-origin
  Cross-Origin-Resource-Policy: same-origin
  Strict-Transport-Security: max-age=31536000; includeSubDomains
EOF
)
ON_SITE='^/([^/]|$)'
STORE='https://apps.apple.com/app/id6848868374'
OFF_OK='^(https://github\.com/macaiport/auster(/.*)?|https://auster\.works(/.*)?|mailto:(support|reports)@auster\.build)$'
rule() { # FILE PATH-RULE -> the lines of _headers under that rule, comments and blank lines left out
  awk -v h="$2" '/^#/ { next } $0 == h { on = 1; next } on && /^[^ ]/ { on = 0 } on && NF { print }' "$1"
}

for mode in production preview; do
  O="$W/$mode"
  if [ "$mode" = preview ]; then site_build "$O" --preview; else site_build "$O"; fi
  site_built "the $mode build"
  for f in $(site_html "$O"); do
    n=${f#"$O"/}
    flat=$(tr '\n' ' ' < "$f")
    same "$(printf '%s' "$flat" | grep -Eoi '<(script|style|iframe)' | head -n 1)" "" "$mode $n: no <script, <style or <iframe"
    same "$(printf '%s' "$flat" | grep -Eoi '<[^>]*[[:space:]](style|on[a-z]*)=' | head -n 1)" "" \
      "  ...no style= or on...= attribute"
    away=
    while IFS= read -r v; do
      v=${v#*\"}; v=${v%\"}; v=${v%% *}
      [[ $v =~ $ON_SITE ]] || away="$away $v"
    done < <(printf '%s' "$flat" | grep -Eo '(src|srcset)="[^"]*"'; printf '%s' "$flat" | grep -Eo '<link [^>]*>' | grep -Eo 'href="[^"]*"')
    same "$away" "" "  ...every src, srcset and <link> href on the site"
    away=
    while IFS= read -r v; do
      v=${v#href=\"}; v=${v%\"}
      [[ $v =~ $ON_SITE ]] || [[ $v =~ ^# ]] || [[ $v =~ $OFF_OK ]] || [ "$v" = "$STORE" ] || away="$away $v"
    done < <(printf '%s' "$flat" | grep -Eo 'href="[^"]*"')
    same "$away" "" "  ...every link that leaves the site goes to Auster's repository, auster.works, an address of SD6 or the app's page in the App Store"
    same "$(awk '/<pre/ { p = 1 } p { print } /<\/pre>/ { p = 0 }' "$f" | LC_ALL=C grep -c '[^ -~]')" 0 \
      "  ...every <pre> is printable ASCII"
    same "$(grep -o '<code>[^<]*</code>' "$f" | LC_ALL=C grep -c '[^ -~]')|$(grep -o '<code' "$f" | grep -c .)" \
      "0|$(grep -o '<code>[^<]*</code>' "$f" | grep -c .)" "  ...every <code> is printable ASCII, and plain text on one line"
    if [ "$mode" = preview ]; then
      same "$(grep -cxF "$NOTE" "$f")|$(grep -cxF "$ROBOTS" "$f")|$(grep -c '^<title>Preview · ' "$f")" "1|1|1" \
        "  ...the preview note, the robots meta, and Preview · before its title"
    else
      same "$(grep -c 'class="preview"' "$f")|$(grep -c '<meta name="robots"' "$f")|$(grep -c 'Preview' "$f")" "0|0|0" \
        "  ...no preview note, no robots meta, no Preview"
    fi
  done
  same "$(grep -o "href=\"$STORE\"" "$O/devices/index.html" | grep -c .)" 1 "$mode /devices/ links to the app's page in the App Store"
  same "$(grep -Eio '@import|@font-face' "$O/style.css" | head -n 1)" "" "$mode style.css: no @import and no @font-face"
  away=$(grep -Eio 'url\([^)]*\)' "$O/style.css" | grep -Ev '^url\(["'\'']?/[^/]' | head -n 1)
  same "$away" "" "  ...and no url( that leaves the site"
  H="$O/_headers"
  same "$(grep -c '^[[:space:]]*!' "$H")" 0 "$mode _headers: no line detaches a header"
  for r in 'https://:project.pages.dev/*' 'https://:version.:project.pages.dev/*'; do
    same "$(rule "$H" "$r")" "$NOINDEX" "  ...$r carries the noindex"
  done
  if [ "$mode" = preview ]; then
    same "$(rule "$H" '/*' | grep -vxF "$NOINDEX")|$(rule "$H" '/*' | grep -cxF "$NOINDEX")" "$HEADERS|1" \
      "  .../* is section 6's list, and the noindex"
  else
    same "$(rule "$H" '/*')" "$HEADERS" "  .../* is section 6's list exactly, with no X-Robots-Tag"
  fi
done
done_
