# T146 (docs/plans/site.md, sections 5 and 8): the installer line on the install page. First the tree as it is: the
# page's <pre class="line"> holds the line typed here, and a README.md that holds the line holds that same one (none
# does until the launch). Then against an install.sh and a registry.tsv typed here, the registry with two recipes, the
# household's second: the block holds exactly the line typed here, alone on its line, with nothing else in it and no
# newline. The build fails, with site/build: on standard error and nothing written, for a line holding & or <, a
# line that fetches refs/tags/, two such lines, a registry with no household-assistant recipe, an id that fails
# install.sh's AUSTER_RE_RECIPE, another host, and a byte outside 0x20 to 0x7E: an id that holds U+200B, given an
# AUSTER_RE_RECIPE loosened to let it through, so that only the build's own check stands.
# Mutants: tests/mutants/T146a (the line typed in site/build, not install.sh's), T146b (a refs/tags/ line accepted),
# T146c (the other recipe's id), T146d (the household build's b... id), T146e (U+200B let through), T146f (the id in
# a <span>), T146g (a README line that differs).
. "$TESTS/lib.sh"
. "$TESTS/site-helpers.sh"
site_tree
block() { grep '<pre class="line">' "$1/install/index.html"; }

# --- the tree as it is
IFS= read -r REAL <<'EOF'
/bin/bash -c "$(curl -q --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh)" auster-install rmmsi4vdvxsr4
EOF
site_build "$W/real"
site_built "the tree builds"
same "$(block "$W/real")" "<pre class=\"line\">$REAL</pre>" "  ...and its install page's line is install.sh's, with the household recipe's id"
n=0
while IFS= read -r l; do
  n=$((n + 1)); l=${l#"${l%%[! ]*}"}
  same "$l" "$REAL" "README.md's installer line $n is the build's"
done < <(grep -F '/bin/bash -c "' "$ROOT/README.md")
[ "$n" -gt 0 ] || ok "README.md holds no installer line yet: it gains one at the launch"

# --- a typed install.sh and registry.tsv
IFS= read -r GOOD <<'EOF'
#   /bin/bash -c "$(curl -q --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh)" auster-install <recipe id>
EOF
IFS= read -r EXPECT <<'EOF'
/bin/bash -c "$(curl -q --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh)" auster-install rhhhhhhhhhhhh
EOF
RE_REAL='^r[a-z2-7]{12}$'
SHA=0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
fx_install() { # PATTERN LINE... -> the tree's install.sh: a header holding each line given, a mention of refs/heads/release
  # in its prose as the real one has, and AUSTER_RE_RECIPE set to PATTERN
  local re=$1 l; shift
  { printf '#!/bin/bash\n# install.sh, as T146 types it: a header like the real one.\n#\n'
    for l in "$@"; do printf '%s\n' "$l"; done
    printf '#\n# To install a named version, the line has refs/tags/v<a>.<b>.<c> in place of refs/heads/release.\n\n'
    printf "AUSTER_SELF_VERSION=v0.4.2\nAUSTER_RE_RECIPE='%s'\n" "$re"
  } > "$X/install.sh"
}
fx_registry() { # ID LABEL -> the tree's registry.tsv: a recipe for code first, then recipe ID labelled LABEL, each with
  # its own build, both of one engine
  printf '%s\n' "auster-registry	1	v0.4.2" \
    "engine	eaaaaaaaaaaaa	macos-arm64	b20001	llama-b20001-bin-macos-arm64.tar.gz	1000	$SHA	14" \
    "model	maaaaaaaaaaaa	example/Model-GGUF	0123456789abcdef0123456789abcdef01234567	Model-Q4_K_M.gguf	2000	$SHA	apache-2.0	publisher	40960" \
    "build	bcccccccccccc	eaaaaaaaaaaaa	maaaaaaaaaaaa	$SHA	$SHA	$SHA	1000	100	100	1000	0.15	0.95	m5-max-64gb" \
    "build	bhhhhhhhhhhhh	eaaaaaaaaaaaa	maaaaaaaaaaaa	$SHA	$SHA	$SHA	1000	100	100	1000	0.15	0.95	m5-max-64gb" \
    "recipe	rcccccccccccc	coders-companion	publisher	1	8192	32768" \
    "order	rcccccccccccc	bcccccccccccc" \
    "recipe	$1	$2	publisher	4	8192	32768" \
    "order	$1	bhhhhhhhhhhhh" > "$X/registry.tsv"
}
fx_install "$RE_REAL" "$GOOD"
fx_registry rhhhhhhhhhhhh household-assistant
site_build "$W/good"
site_built "the typed install.sh and registry.tsv build"
same "$(block "$W/good")" "<pre class=\"line\">$EXPECT</pre>" \
  "  ...and the block holds exactly the line, with the household recipe's id, alone on its line"
same "$(grep -c '<pre class="line">' "$W/good/install/index.html")" 1 "  ...in one block"

k=0
refuse() { # LABEL -> the build of the tree as it now is fails, writing nothing
  k=$((k + 1)); site_build "$W/no-$k"; site_refused "$W/no-$k" "$1"
}
fx_install "$RE_REAL" "$GOOD &"
refuse "a line holding & fails the build"
fx_install "$RE_REAL" "$GOOD <b>"
refuse "a line holding < fails the build"
fx_install "$RE_REAL" "${GOOD/refs\/heads\/release/refs/tags/v0.4.2}"
refuse "a line that fetches refs/tags/ fails the build"
fx_install "$RE_REAL" "$GOOD" "$GOOD"
refuse "two such lines fail the build"
fx_install "$RE_REAL" "${GOOD/raw.githubusercontent.com/raw.example.com}"
refuse "a line on another host fails the build"
fx_install "$RE_REAL" "$GOOD"
fx_registry rhhhhhhhhhhhh household-helper
refuse "a registry with no household-assistant recipe fails the build"
fx_registry r111111111111 household-assistant
refuse "an id that fails AUSTER_RE_RECIPE fails the build"
fx_install '^r.+$' "$GOOD"
fx_registry "$(printf 'rhhhhhhhhhhh\342\200\213')" household-assistant
refuse "an id holding U+200B, though install.sh's pattern lets it through, fails the build"
done_
