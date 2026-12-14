# T258 (docs/plans/mac-download.md, sections 4 and 13): `Install Auster.command`, the file the downloaded app hands to
# Terminal, made by download/open.sh answered Install and run as Terminal runs it (by its full path, HOME the test's)
# with the stub curl, and with AU_CURL in its environment naming another program, which it must not read. Release's
# install.sh is a stand-in served by the stub curl that writes down how it was run. It is fetched once, into a file
# install.sh beside the command file, never into a pipe: curl -q first (the person's curl settings ignored), HTTPS only
# for the request and its redirects, TLS 1.2 at least, at most 1 MiB; and run as the pasted line runs it,
# `bash -c "<install.sh>" auster-install <recipe id>`, only after a 200. Each of the installer's exit codes (0, 1, and
# another) has its closing sentence, and the file's exit code is the installer's. A 404 (whose body would run), a 503,
# GitHub unreachable, no answer in time, a code that is no number, and an answer over 1 MiB run nothing and say why in
# plain words, never curl's exit code (as T139). The file and its folder are gone at the end of every case, a window
# closed while it fetches (SIGHUP) included. Its address is common/updates.sh's _AUU_INSTALL_URL and the one in
# install.sh's header; its curl line and its check of GitHub's answer are the update's, byte for byte; its recipe id is
# registry.tsv's household-assistant, which site/build puts in the guide's line.
# Mutants: tests/mutants/T258a (a 404's body run), T258b (fetched into a pipe), T258c (another recipe's id), T258d (the
# file left behind), T258e (plain HTTP allowed), T258f (-q dropped), T258g (--proto-redir dropped), T258h (--tlsv1.2
# dropped).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
W=$(mktemp -d "${TMPDIR%/}/t258.XXXXXX")
H=$(make_home "$W")
T="$W/tmp"
mkdir -p "$T"
URL=https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh
RECIPE=$(awk -F'\t' '$1 == "recipe" && $3 == "household-assistant" { print $2 }' "$ROOT/registry.tsv")
printf '{ printf "%%s\\n" "$0" "$#" "$@"; cat; } > %q\nexit "$(cat %q)"\n' "$W/ran" "$W/code" > "$W/install.sh"
FETCH="Auster could not fetch its installer from GitHub:"
AGAIN="Check the internet connection, then open Auster again."

fresh() { # -> F, a new Install Auster.command, from open.sh answered Install
  printf 'Install\n' > "$STUB_DIALOG"; rm -rf "$STUB_DIR/opened"
  HOME="$H" TMPDIR="$T/" /bin/bash "$ROOT/download/open.sh" > /dev/null 2>&1 < /dev/null
  F=$(cat "$STUB_DIR"/opened/*/path 2>/dev/null)
  [ -f "$F" ] || bad "open.sh made no command file"
}
serve() { # STATUS BODY [HEADER...] -> release's install.sh answered so, and nothing else routed
  : > "$STUB_CURL_DIR/routes"; curl_route GET "$URL" "$@"
}
run_file() { # -> a fresh command file run as Terminal runs it; output in $W/out, RC
  fresh
  rm -f "$W/ran"; : > "$STUB_LOG"; rm -rf "$STUB_CURL_DIR/requests"
  HOME="$H" AU_CURL=/usr/bin/false /bin/bash "$F" > "$W/out" 2>&1 < /dev/null
  RC=$?
}
gone() { [ -e "$F" ] || [ -e "${F%/*}" ] && bad "  ...the file or its folder is left" || ok "  ...neither the file nor its folder is left"; }
last() { same "$(tail -n 1 "$W/out")" "$1" "$2"; }
plain() { # LABEL -> neither curl's exit code nor a code that is no number in what it printed
  grep -qiE 'curl exit|exit code|2OO' "$W/out" && bad "$1: it says $(cat "$W/out")" || ok "$1: in plain words"
}

# --- what it holds, against the update's file and the guide
fresh
same "$(sed -n "s/^URL='\(.*\)'$/\1/p" "$F")" "$(sed -n "s/^_AUU_INSTALL_URL='\(.*\)'$/\1/p" "$ROOT/common/updates.sh")" \
  "its address is common/updates.sh's _AUU_INSTALL_URL"
case "$(sed -n 4p "$ROOT/install.sh")" in *"-fsSL $URL)\" auster-install <recipe id>") ok "  ...and the one in install.sh's header" ;;
  *) bad "  ...install.sh's header names another: $(sed -n 4p "$ROOT/install.sh")" ;; esac
same "$(grep '^code=\$("\$CURL" ' "$F")" "$(grep '^code=\$("\$CURL" ' "$ROOT/common/updates.sh")" "its curl line is the update's, byte for byte"
same "$(grep '^if \[ "\$rc" = 0 \] && \[ "\$code" = 200 \]' "$F")" "$(grep '^if \[ "\$rc" = 0 \] && \[ "\$code" = 200 \]' "$ROOT/common/updates.sh")" \
  "  ...and its check of GitHub's answer"
[ -n "$RECIPE" ] && same "$(sed -n "s/^RECIPE='\(.*\)'$/\1/p" "$F")" "$RECIPE" "its recipe id is registry.tsv's household-assistant, $RECIPE" ||
  bad "registry.tsv has no household-assistant recipe"
rm -rf "${F%/*}"

# --- the installer's exit codes
serve 200 "$W/install.sh"
for c in 0 1 5; do
  echo "$c" > "$W/code"
  run_file
  same "$RC" "$c" "installer exit $c: the file exits $c"
  case "$c" in
    0) last "Auster is installed. You can close this window." "  ...Auster is installed" ;;
    1) last "Nothing was installed. You can close this window." "  ...nothing was installed" ;;
    *) last "The install did not finish: the lines above say why. Open Auster again to try again. You can close this window." "  ...it did not finish" ;;
  esac
  gone
done
same "$(cat "$W/ran" 2>/dev/null)" "auster-install
1
$RECIPE" "the installer ran as the pasted line runs it: auster-install <recipe id>, its input empty"
same "$(sed -n 1p "$W/out")" "Fetching Auster's installer from github.com/macaiport/auster ..." "  ...after saying it fetches it"
same "$(ls "$STUB_CURL_DIR/requests" 2>/dev/null | wc -l | tr -d ' ')" 1 "  ...one request"
same "$(cat "$STUB_CURL_DIR"/requests/*/method 2>/dev/null) $(cat "$STUB_CURL_DIR"/requests/*/url 2>/dev/null)" "GET $URL" "  ...for release's install.sh"
c=$(grep '^curl ' "$STUB_LOG")
same "$(printf '%s\n' "$c" | grep -c .)" 1 "  ...by one curl"
case "$c" in "curl -q "*) ok "  ...-q first, so the person's curl settings are ignored" ;; *) bad "  ...-q is not first: $c" ;; esac
for a in "--proto =https " "--proto-redir =https " "--tlsv1.2 " "--max-filesize 1048576 " "-o ${F%/*}/install.sh "; do
  case "$c" in *" $a"*) ok "  ...$a" ;; *) bad "  ...no [$a]: $c" ;; esac
done
case "$c" in *'|'*|*' -o -'*|*' -o /dev/'*) bad "  ...into a pipe" ;; *) ok "  ...into the file install.sh beside it, never a pipe" ;; esac

# --- GitHub's failures: nothing run, in plain words
fails() { # LABEL REASON STATUS BODY [HEADER...] -> the file run against that answer: exit 1, the reason, nothing run
  local label=$1 why=$2; shift 2
  serve "$@"
  run_file
  same "$RC" 1 "$label: exit 1"
  last "$FETCH $why. $AGAIN" "  ...it says why"
  [ -e "$W/ran" ] && bad "  ...the installer ran" || ok "  ...nothing run"
  plain "  ...$label"
  gone
}
echo 0 > "$W/code"
fails "a 404, whose body would install" "it has no installer on Auster's release line" 404 "$W/install.sh"
fails "a 503" "it answered 503" 503 -
fails "GitHub unreachable" "it could not be reached" exit:7 -
fails "no answer in time" "it did not answer in time" exit:28 -
fails "a 200 whose code is no number" "it gave no answer this file can read" 200 "$W/install.sh" "X-Stub-Code: 2OO"
{ cat "$W/install.sh"; head -c 1048576 /dev/zero | tr '\0' '#'; } > "$W/big.sh"
fails "an answer over 1 MiB" "what it gave is not the installer Auster takes" 200 "$W/big.sh"

# --- the window closed while it fetches: Terminal sends SIGHUP to the window's process group, here the file's own
serve hang -
fresh; rm -rf "$STUB_CURL_DIR/requests"
{
  set -m   # a process group of its own, as Terminal's window gives it
  HOME="$H" /bin/bash "$F" > "$W/out" 2>&1 < /dev/null &
  P=$!
  set +m
  for i in $(seq 100); do [ -s "$STUB_CURL_DIR/requests/0001/pid" ] && break; sleep 0.1; done
  kill -HUP -- "-$P"
  for i in $(seq 50); do kill -0 "$P" || break; sleep 0.1; done
  if kill -0 "$P"; then bad "the window closed while it fetches (SIGHUP): it is still running"; kill -KILL -- "-$P"
  else ok "the window closed while it fetches (SIGHUP): it ends"; fi
  wait "$P"
  kill "$(cat "$STUB_CURL_DIR/requests/0001/pid")"
} 2>/dev/null
gone
same "$(ls -A "$T")" "" "nothing left in TMPDIR after every case"
done_
