#!/bin/bash
# Runs Auster's tests (docs/plans/v0.1.md, D6) under /bin/bash 3.2 with an empty environment and a PATH
# of what macOS ships, less the tools macOS 14 lacks or a household Mac may not have (T98).
#
#   tests/run.sh                  every test file
#   tests/run.sh 47 98            the test files for T47 and T98
#   tests/run.sh --mutants [47]   each mutant (tests/mutants/T<n><letter>) applied to a copy of the
#                                 source; its test must turn red. T98's mutants run the whole suite.
#                                 A mutant of a file under door/ builds the copy's common/frontdoor with
#                                 the Go that tools/build-frontdoor names, and fails when it is missing.
# Every run first compares door/'s sources with common/frontdoor.src (docs/plans/front-door.md, section 13a) and
# stops when they differ, so that no test runs a front door built from other sources.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
DENY="timeout jq git brew base32 dns-sd"   # and every python3*; dns-sd is the stub's alone
WORK=$(mktemp -d "${TMPDIR:-/tmp}/auster-tests.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
src_now=$("$ROOT/tools/build-frontdoor" --src "$ROOT") src_built=$(cat "$ROOT/common/frontdoor.src" 2> /dev/null)
if [ "$src_now" != "$src_built" ]; then
  echo "door/'s sources are not the ones common/frontdoor was built from (common/frontdoor.src); run tools/build-frontdoor" >&2
  exit 1
fi

BARE="$WORK/bin"; mkdir "$BARE"
for d in /usr/bin /bin /usr/sbin /sbin; do
  for f in "$d"/*; do
    n=${f##*/}
    case " $DENY " in *" $n "*) continue ;; esac
    case "$n" in python3*) continue ;; esac
    [ -e "$BARE/$n" ] || ln -s "$f" "$BARE/$n"
  done
done

# The Go that tools/build-frontdoor names, found before the environment is emptied, for T206's `go test` of door/
# (docs/plans/history.md, section 8); empty where there is none, and T206 says so
AU_TEST_GO=$("$ROOT/tools/build-frontdoor" --go 2> /dev/null) AU_TEST_GO_HOME=${AUSTER_GO_HOME:-$HOME/Library/Developer/Auster/go}

# A run begun in the background by a shell (`tests/run.sh &`) ignores Control-C, and so does all it starts, which no bash
# below it can take back; perl can, so that a test may send one (T283).
run_file() { # root, test file -> exit code of the test
  mkdir -p "$WORK/home"
  env -i HOME="$WORK/home" TMPDIR="$WORK/" PATH="$BARE" ROOT="$1" TESTS="$1/tests" \
    AU_TEST_GO="$AU_TEST_GO" AU_TEST_GO_HOME="$AU_TEST_GO_HOME" \
    /usr/bin/perl -e '$SIG{INT} = $SIG{QUIT} = "DEFAULT"; exec @ARGV or die "exec: $!\n"' /bin/bash "$2"
}

files_for() { # root, numbers... -> test files
  local r=$1; shift
  if [ $# -eq 0 ]; then ls "$r"/tests/t[0-9]*.sh; return; fi
  for n in "$@"; do ls "$r"/tests/t"$n"-*.sh "$r"/tests/t0"$n"-*.sh 2>/dev/null; done   # t00 is T0
}

for n in "$@"; do   # a list passed as one word would otherwise run nothing of it, and end green
  [ "$n" = --mutants ] || [ -n "$(files_for "$ROOT" "$n")" ] || { echo "no test file for [$n]" >&2; exit 2; }
done

if [ "${1:-}" = --mutants ]; then
  shift; red=0; other=0
  for m in "$ROOT"/tests/mutants/T*; do
    id=${m##*/}; num=${id#T}; num=${num%%[a-z]*}
    if [ $# -gt 0 ]; then case " $* " in *" $num "*) ;; *) continue ;; esac; fi
    file=$(sed -n 's/^# file: //p' "$m" | head -1)
    copy="$WORK/m-$id"; mkdir "$copy"
    for p in tools tests common door download assets install.sh registry.tsv site CHANGELOG.md README.md; do
      [ -e "$ROOT/$p" ] && cp -R "$ROOT/$p" "$copy/"
    done
    mkdir -p "$copy/docs" && cp -R "$ROOT/docs/brand" "$ROOT/docs/plans" "$ROOT/docs/report-fields.tsv" "$ROOT/docs/phase-4.md" "$copy/docs/"   # T129's icon, the site's mark, the plans T148 reads, the report's fields (T121 to T128), a record T261 reads
    sed -f "$m" "$copy/$file" > "$copy/$file.new" && cat "$copy/$file.new" > "$copy/$file" && rm "$copy/$file.new"
    if cmp -s "$ROOT/$file" "$copy/$file"; then echo "REFUSED  $id: it no longer applies to $file"; other=$((other + 1)); continue; fi
    case "$file" in door/*)
      if ! "$copy/tools/build-frontdoor" > "$copy/build.out" 2>&1; then
        echo "UNBUILT  $id: $(tail -n 1 "$copy/build.out")"; other=$((other + 1)); continue
      fi ;;
    esac
    if [ "$num" = 98 ]; then tf=$(files_for "$copy"); else tf=$(files_for "$copy" "$num"); fi
    rc=0; for t in $tf; do run_file "$copy" "$t" > "$copy/out" 2>&1 || rc=1; done
    if [ "$rc" -ne 0 ]; then echo "red      $id ($(sed -n 2p "$m" | sed 's/^# //'))"; red=$((red + 1))
    else echo "SURVIVED $id ($(sed -n 2p "$m" | sed 's/^# //'))"; other=$((other + 1)); fi
  done
  echo "mutants: $red red, $other not"
  [ "$other" -eq 0 ]; exit $?
fi

fails=0
for t in $(files_for "$ROOT" "$@"); do
  echo "== ${t##*/}"
  run_file "$ROOT" "$t" || fails=$((fails + 1))
done
echo "test files failed: $fails"
[ "$fails" -eq 0 ]
