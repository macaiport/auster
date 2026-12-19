# T149 (docs/plans/site.md, section 5): the version. With a CHANGELOG.md typed here whose first heading is
# ## v0.4.2 (2026-12-01), the home page's status says "Version v0.4.2 of 2026-12-01", and a page's released
# blocks are kept and its unreleased blocks dropped, markers and all. With ## Unreleased only, or a first heading of
# another form (## v0.1 (2026-12-01), or a version with no date), the status says "Nothing is released yet", the blocks
# go the other way. A preview reads the version heading below an ## Unreleased, which a production build does not. A
# block left open fails the build. No built page, no file in site/pages/, nor site/frame.html, holds "alpha" in any
# case (owner, 2026-12-19, of the App Store's review: "change the guide to remove the word alpha").
# Mutants: tests/mutants/T149a ("alpha" in a hand-written page), T149b (the version from registry.tsv's first line),
# T149c (the status says "an alpha" again).
. "$TESTS/lib.sh"
. "$TESTS/site-helpers.sh"
site_tree
cat >> "$X/site/pages/measured.html" <<'EOF'
<!--released-->
<p>T149: released, {{version}} of {{date}}</p>
<!--/released-->
<!--unreleased-->
<p>T149: unreleased</p>
<!--/unreleased-->
EOF
changelog() { # HEADING... -> the tree's CHANGELOG.md with a section under each heading, in order
  local h
  { printf '# Changelog\n\nOne section per release, newest first.\n'
    for h in "$@"; do printf '\n%s\n\n**A change a household notices.** It says so.\n' "$h"; done
  } > "$X/CHANGELOG.md"
}
says() { # OUT TEXT -> how many of OUT's pages hold TEXT
  grep -lF -- "$2" $(site_html "$1") | grep -c .
}
k=0
build() { # [--preview] -> B, a build of the tree as it now is
  k=$((k + 1)); B="$W/b-$k"; site_build "$B" "$@"
}

changelog '## v0.4.2 (2026-12-01)' '## v0.4.1 (2026-11-30)'
build
site_built "a changelog whose first heading is ## v0.4.2 (2026-12-01) builds"
same "$(says "$B" 'Version v0.4.2 of 2026-12-01')" 1 "  ...and the home page says Version v0.4.2 of 2026-12-01"
same "$(grep -c 'Version v0.4.2 of 2026-12-01' "$B/index.html")" 1 "  ...on the home page"
same "$(grep -ril alpha "$B")" "" "  ...and no built page holds alpha, in any case"
same "$(grep -c 'T149: released, v0.4.2 of 2026-12-01' "$B/measured/index.html")|$(grep -c 'T149: unreleased' "$B/measured/index.html")" \
  "1|0" "  ...the released block kept, with the version and date, and the unreleased one dropped"
same "$(grep -c 'released-->' $(site_html "$B") | grep -vc ':0$')" 0 "  ...and no marker is left on any page"

for c in '## Unreleased' '## v0.1 (2026-12-01)' '## v0.4.2'; do
  changelog "$c"
  build
  site_built "a changelog whose first heading is $c builds"
  same "$(grep -c 'Nothing is released yet' "$B/index.html")|$(grep -ril alpha "$B" | grep -c .)" "1|0" \
    "  ...the home page says Nothing is released yet, and no page holds alpha"
  same "$(grep -c 'T149: released' "$B/measured/index.html")|$(grep -c 'T149: unreleased' "$B/measured/index.html")" \
    "0|1" "  ...the unreleased block kept and the released one dropped"
done

changelog '## Unreleased' '## v0.4.2 (2026-12-01)'
build --preview
same "$RC|$(grep -c 'Version v0.4.2 of 2026-12-01' "$B/index.html")" "0|1" \
  "a preview reads the version heading below ## Unreleased"
build
same "$RC|$(grep -c 'Nothing is released yet' "$B/index.html")" "0|1" "  ...and a production build does not"

printf '<!--released-->\n<p>left open</p>\n' >> "$X/site/pages/measured.html"
build
site_refused "$B" "a released block left open fails the build"

same "$(grep -ril alpha "$ROOT/site/pages" "$ROOT/site/frame.html")" "" "no hand-written page holds alpha, in any case"
done_
