# Sourced by the site's tests after lib.sh (docs/plans/site.md, section 11; T145 to T150): a copy of the files the
# build reads, made in the test's own folder, and the build run on it. Nothing here works out what a page should
# hold: each test types its own expectations.

site_tree() { # -> W, the test's folder; X, a copy in it of site/, docs/brand/, install.sh, registry.tsv, CHANGELOG.md
  # and download/pin.tsv
  W=$(mktemp -d "${TMPDIR%/}/site.XXXXXX")
  X="$W/tree"
  mkdir -p "$X/docs" "$X/download"
  cp -R "$ROOT/site" "$X/" && cp -R "$ROOT/docs/brand" "$X/docs/" &&
    cp "$ROOT/install.sh" "$ROOT/registry.tsv" "$ROOT/CHANGELOG.md" "$X/" && cp "$ROOT/download/pin.tsv" "$X/download/"
}

site_build() { # OUT [--preview] -> RC, the build's exit code; ERR, its standard error; SAID, its standard output
  /bin/bash "$X/site/build" "$@" > "$W/build.out" 2> "$W/build.err"; RC=$?
  ERR=$(cat "$W/build.err"); SAID=$(cat "$W/build.out")
}

site_built() { # LABEL -> a check that the last build exited 0 and said nothing
  same "$RC:$ERR$SAID" 0: "$1"
}

site_refused() { # OUT LABEL -> a check that the last build, into OUT, exited 1 with a reason that begins site/build:,
  # and wrote nothing: OUT, missing before, is still missing
  case "$RC:$ERR" in
    "1:site/build: "*) ok "$2 ($ERR)" ;;
    *) bad "$2: exit $RC, said [$ERR]" ;;
  esac
  [ -e "$1" ] && bad "  ...and it made $1: $(ls -A "$1" | tr '\n' ' ')" || ok "  ...and wrote nothing"
}

site_html() { # OUT -> every .html file the build made, one to a line
  find "$1" -type f -name '*.html' | sort
}
