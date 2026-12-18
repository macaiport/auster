# Sourced by test files after lib.sh (docs/plans/v0.1.md, D6): the stubs' set-up and the fixtures that
# are made at run time. The stubs themselves are described at the top of each file in tests/stubs/.

stub_env() { # puts the stubs first on PATH, with fresh state folders; stops stub engines on exit. AU_CURL
  # names the stub curl, so that common/updates.sh, which runs the system's curl by its full path, never
  # reaches the network from a test (the check job runs the deployed copy with the test's environment); AU_APPS_SYSTEM
  # an empty folder in place of /Applications
  case ":$PATH:" in ":$TESTS/stubs:"*) ;; *) PATH="$TESTS/stubs:$PATH" ;; esac
  STUB_DIR=$(mktemp -d "${TMPDIR%/}/stubs.XXXXXX")
  export PATH STUB_DIR
  export STUB_LOG="$STUB_DIR/log" STUB_CURL_DIR="$STUB_DIR/curl" STUB_ENGINE_DIR="$STUB_DIR/engine"
  export STUB_LAUNCHCTL_DIR="$STUB_DIR/launchctl" STUB_PS_TABLE="$STUB_DIR/ps-table"
  export STUB_NOTIFY_LOG="$STUB_DIR/notify" STUB_CMD_DIR="$STUB_DIR/cmd"
  export STUB_ALERT_LOG="$STUB_DIR/alert" STUB_CLIP="$STUB_DIR/clip"   # the app's alerts and clipboard (tests/stubs/osascript)
  export AU_CURL="$TESTS/stubs/curl" AU_OPEN="$TESTS/stubs/open"   # and AU_OPEN, so that no test opens Terminal (U4)
  export STUB_DIALOG="$STUB_DIR/dialog-answers" STUB_DIALOG_LOG="$STUB_DIR/dialog"   # the dialogs' answers and log (tests/stubs/osascript)
  # the Mac's Applications folder, which Auster's programs only read (docs/plans/mac-download.md, section 5): an empty
  # folder of the test's own, so that an app dragged into the real /Applications changes no test
  export AU_APPS_SYSTEM="$STUB_DIR/Applications"
  mkdir -p "$STUB_CURL_DIR" "$STUB_ENGINE_DIR" "$STUB_LAUNCHCTL_DIR" "$STUB_CMD_DIR" "$AU_APPS_SYSTEM"
  : > "$STUB_LOG"; : > "$STUB_CURL_DIR/routes"; : > "$STUB_PS_TABLE"; : > "$STUB_NOTIFY_LOG"; : > "$STUB_ALERT_LOG"
  : > "$STUB_DIALOG"; : > "$STUB_DIALOG_LOG"
  trap stub_cleanup EXIT
}

signing_guard() { # puts a guard right after the stubs on PATH for each of macOS's signing tools, so that one whose stub is
  # missing fails instead of running the real one, which signs, mounts or sends a file to Apple (docs/plans/mac-download.md,
  # section 13)
  local n
  mkdir "$STUB_DIR/guard"
  for n in codesign hdiutil xcrun notarytool stapler spctl security; do
    printf '#!/bin/bash\necho "%s: no stub answered, and the real one is never run in a test" >&2\nexit 98\n' "$n" > "$STUB_DIR/guard/$n"
  done
  chmod 755 "$STUB_DIR"/guard/*
  PATH="$TESTS/stubs:$STUB_DIR/guard:${PATH#"$TESTS/stubs:"}"
}

stub_cleanup() { # stops every stub engine still running, and lets go of what the hdiutil stub still has mounted, which is
  # read-only, so that the runner can remove it (the test's EXIT trap)
  local f
  [ ! -f "${STUB_DIR:-/nonexistent}/hdiutil-attached" ] || while IFS= read -r f; do
    [ -d "$f" ] && find "$f" ! -type l -exec chmod u+w {} + 2> /dev/null
  done < "$STUB_DIR/hdiutil-attached"
  for f in "${STUB_ENGINE_DIR:-/nonexistent}"/pids/*; do
    [ -f "$f" ] && kill "${f##*/}" 2>/dev/null
  done
  return 0
}

curl_route() { # METHOD URL STATUS BODYFILE [HEADER...] -> one line in the stub curl's routes
  local IFS=$'\t'
  printf '%s\n' "$*" >> "$STUB_CURL_DIR/routes"
}

engine_set() { # SELECTOR SETTING VALUE -> one line in the stub engine's config
  printf '%s\t%s\t%s\n' "$1" "$2" "$3" >> "$STUB_ENGINE_DIR/config"
}

door_set() { # BEHAVIOUR -> the stub front door's setting, STUB_ENGINE_DIR/door-behaviour (tests/stubs/frontdoor), which a
  # door reads at its start; ok, open and tells are also put on each door already running, so that a test need not
  # restart it
  local f o=0 t=0
  echo "$1" > "$STUB_ENGINE_DIR/door-behaviour"
  [ "$1" = open ] && o=1
  [ "$1" = tells ] && t=1
  case "$1" in ok|open|tells)
    for f in "$STUB_ENGINE_DIR"/doors/[0-9]*; do
      [ -f "$f" ] && sed -e "s/^open=.*/open=$o/" -e "s/^tells=.*/tells=$t/" "$f" > "$f.new" && mv "$f.new" "$f"
    done ;;
  esac
  return 0
}

engine_start() { # engine options... -> starts the stub engine in the background and prints its pid
  # once it has registered its port, decided not to (nolisten), or ended
  local port=8080 a prev= pid sd i
  for a in "$@"; do [ "$prev" = --port ] && port=$a; prev=$a; done
  "$TESTS/stubs/llama-server" "$@" >> "$STUB_ENGINE_DIR/output" 2>&1 &
  pid=$!
  for i in $(seq 100); do
    kill -0 "$pid" 2>/dev/null || break
    grep -qx "pid=$pid" "$STUB_ENGINE_DIR/ports/$port" 2>/dev/null && break
    sd=$(cat "$STUB_ENGINE_DIR/pids/$pid" 2>/dev/null)
    [ -n "$sd" ] && [ "$(cat "$sd/behaviour" 2>/dev/null)" = nolisten ] && break
    sleep 0.05
  done
  echo "$pid"
}

engine_live() { # PORT KEY VALUE -> changes a running stub engine's setting (what the stub curl reads)
  local pf="$STUB_ENGINE_DIR/ports/$1"
  awk -v k="$2" -v v="$3" 'index($0, k "=") == 1 { print k "=" v; next } { print }' "$pf" > "$pf.new" && mv "$pf.new" "$pf"
}

engine_program() { # DIR -> DIR/llama-server, a regular file that runs the stub engine with its state
  # folder and log passed as options, since the engine job starts it with an empty environment
  mkdir -p "$1"
  printf '#!/bin/bash\nexec %q --stub-dir %q --stub-log %q --stub-program "$0" "$@"\n' \
    "$TESTS/stubs/llama-server" "$STUB_ENGINE_DIR" "$STUB_LOG" > "$1/llama-server"
  chmod 755 "$1/llama-server"
}

make_home() { # PARENT [--zprofile-link] [--zshrc-link] [--data-root-link] [--applications] [--applications-link] [--app-link] ->
  # makes and prints a home folder whose path holds a space, an apostrophe and &, with Library and a two-line
  # ~/.zprofile, and no ~/.zshrc and no ~/Applications unless an option makes one.
  # --zprofile-link: ~/.zprofile is a link to PARENT/zprofile-elsewhere.
  # --zshrc-link: ~/.zshrc is a link to PARENT/zshrc-elsewhere, which holds one line of the household's.
  # --data-root-link: the data root (B1) is a link to PARENT/data-root-elsewhere, which holds the
  # data root's marker and a file named sentinel.
  # --applications: ~/Applications, mode 0755, empty.
  # --applications-link: ~/Applications is a link to PARENT/applications-elsewhere, which holds a file named sentinel.
  # --app-link: ~/Applications/Auster.app is a link to PARENT/app-elsewhere, a folder that looks like Auster's app (its
  # Contents/Info.plist the tree's) and holds a file named sentinel.
  # (Another's Auster.app, the plan's --app-foreign, is staged by T130 and T133 after their install, so is not here.)
  local parent=$1 h; shift
  h="$parent/the home's & more"
  mkdir -p "$h/Library/Application Support" "$h/Library/LaunchAgents"
  local zp=$'# a line the household wrote\nexport EXAMPLE_SETTING=1\n'
  while [ $# -gt 0 ]; do
    case "$1" in
      --zprofile-link) printf '%s' "$zp" > "$parent/zprofile-elsewhere"; ln -s "$parent/zprofile-elsewhere" "$h/.zprofile" ;;
      --zshrc-link) printf '# a line the household wrote in zshrc\n' > "$parent/zshrc-elsewhere"; ln -s "$parent/zshrc-elsewhere" "$h/.zshrc" ;;
      --data-root-link)
        mkdir -p "$parent/data-root-elsewhere"
        : > "$parent/data-root-elsewhere/.auster-data-root"; echo keep > "$parent/data-root-elsewhere/sentinel"
        ln -s "$parent/data-root-elsewhere" "$h/Library/Application Support/Auster" ;;
      --applications) mkdir -p -m 755 "$h/Applications" ;;
      --applications-link)
        mkdir -p "$parent/applications-elsewhere"; echo keep > "$parent/applications-elsewhere/sentinel"
        ln -s "$parent/applications-elsewhere" "$h/Applications" ;;
      --app-link)
        mkdir -p -m 755 "$h/Applications"; mkdir -p "$parent/app-elsewhere/Contents"; echo keep > "$parent/app-elsewhere/sentinel"
        cp "$ROOT/common/app/Info.plist" "$parent/app-elsewhere/Contents/Info.plist"
        ln -s "$parent/app-elsewhere" "$h/Applications/Auster.app" ;;
      *) echo "make_home: $1?" >&2; return 2 ;;
    esac
    shift
  done
  [ -e "$h/.zprofile" ] || [ -L "$h/.zprofile" ] || printf '%s' "$zp" > "$h/.zprofile"
  printf '%s\n' "$h"
}

app_run() { # -> the app's program, ~/Applications/Auster.app/Contents/MacOS/Auster, run as a double-click runs it: by its
  # own path, with an empty environment but HOME=$H, TMPDIR, the PATH of the stubs and the bare tools, and stub_env's
  # variables (STUB_ALERT_LOG, STUB_CLIP and the stub openssl's among them), standard input from /dev/null, so that no
  # real alert or browser is ever reached. Its output in $W/out, its exit code in RC
  env -i HOME="$H" PATH="$PATH" TMPDIR="$TMPDIR" STUB_DIR="$STUB_DIR" STUB_LOG="$STUB_LOG" STUB_CURL_DIR="$STUB_CURL_DIR" \
    STUB_ENGINE_DIR="$STUB_ENGINE_DIR" STUB_LAUNCHCTL_DIR="$STUB_LAUNCHCTL_DIR" STUB_PS_TABLE="$STUB_PS_TABLE" \
    STUB_NOTIFY_LOG="$STUB_NOTIFY_LOG" STUB_CMD_DIR="$STUB_CMD_DIR" STUB_ALERT_LOG="$STUB_ALERT_LOG" STUB_CLIP="$STUB_CLIP" \
    STUB_OPENSSL_RAND_COUNTER="${STUB_OPENSSL_RAND_COUNTER:-}" STUB_OPENSSL_RAND_HEX="${STUB_OPENSSL_RAND_HEX:-}" \
    STUB_OPENSSL_RAND_FILE="${STUB_OPENSSL_RAND_FILE:-}" \
    "$H/Applications/Auster.app/Contents/MacOS/Auster" > "$W/out" 2>&1 < /dev/null
  RC=$?
}

snapshot() { # DIR -> every path under it, sorted, one a line: mode (octal, with the file type), then
  # the sha256 (- for a folder, "-> target" for a link, "unreadable"), then the path from DIR.
  # Paths with a newline in their name are not supported.
  local root=$1 p h list=()
  while IFS= read -r -d '' p; do list+=("$p"); done < <(cd "$root" && find . -print0)
  (
    cd "$root" || exit 1
    for p in "${list[@]}"; do
      if [ -L "$p" ]; then h="-> $(readlink "$p")"
      elif [ -f "$p" ]; then h=$(shasum -a 256 < "$p" 2>/dev/null | cut -c1-64); [ -n "$h" ] || h=unreadable
      else h=-; fi
      printf '%s\t%s\t%s\n' "$(stat -f %p "$p")" "$h" "${p#./}"
    done
  ) | LC_ALL=C sort -t $'\t' -k3
}

# The model stand-ins: name, size, sha256. Their content is made below; the hashes are fixed here so
# that a registry fixture can name them, and model_standins refuses if what it made differs.
STANDINS="standin-a.gguf	3400	ab0f65eb5bf514fb809bbd19bffccfb65766c77e480d1651b6f35cc3c17135d7
standin-b.gguf	2040	e5cb32f318ff6f9b2ff9ae5762be574abe6c3bccfedfe76a15d51ecdfac86590
standin-a-wrong.gguf	3400	07081b3b4c85550947564d52caeb8561eadba7105e9c10192b731580e69674a3
standin-a-short.gguf	1700	12c3529cb3ab88892f6dfb676e10e8b1221ac8c9e018af79c39e388233df9b2a"

model_standins() { # DIR -> makes the stand-ins in DIR and prints their names, sizes and sha256s:
  # two models, one of A's size with other content (its last byte changed), and A cut short (half)
  local d=$1 i name size sha got
  mkdir -p "$d"
  for i in $(seq 100); do printf 'Auster model stand-in A, line %03d\n' "$i"; done > "$d/standin-a.gguf"
  for i in $(seq 60); do printf 'Auster model stand-in B, line %03d\n' "$i"; done > "$d/standin-b.gguf"
  { head -c 3399 "$d/standin-a.gguf"; printf 'X'; } > "$d/standin-a-wrong.gguf"
  head -c 1700 "$d/standin-a.gguf" > "$d/standin-a-short.gguf"
  while IFS=$'\t' read -r name size sha; do
    got=$(shasum -a 256 < "$d/$name" | cut -c1-64)
    if [ "$(stat -f %z "$d/$name")" != "$size" ] || [ "$got" != "$sha" ]; then
      echo "model_standins: $name came out as $(stat -f %z "$d/$name") bytes, $got" >&2; return 1
    fi
    printf '%s\t%s\t%s\n' "$name" "$size" "$sha"
  done <<< "$STANDINS"
}

stale_lock() { # FILE [PID [BOOT [START]]] -> a lock in the form D3.1 gives `updating`, by default left
  # by a process that is gone, in this boot (sysctl -n kern.bootsessionuuid), started at 08:00
  local pid=${2:-} boot=${3:-} start=${4:-Thu Nov 26 08:00:00 2026}
  if [ -z "$pid" ]; then /usr/bin/true & pid=$!; wait "$pid"; fi
  [ -n "$boot" ] || boot=$(sysctl -n kern.bootsessionuuid)
  printf 'auster-record 1\t%s\t%s\t%s\n' "$pid" "$boot" "$start" > "$1"
}

registry_sized() { # SRC BYTES OUT -> SRC with comment lines added (each at most 1,000 bytes) so that
  # OUT is exactly BYTES long: the 512 KiB, 512 KiB + 1 and over-1-MiB registries
  local need full last fill i
  need=$(( $2 - $(stat -f %z "$1") ))
  [ "$need" -ge 2 ] || { echo "registry_sized: $1 is already too large" >&2; return 1; }
  cp "$1" "$3"
  fill=$(printf '%0999d' 0 | tr 0 x)
  full=$(( (need - 2) / 1001 )); last=$(( need - full * 1001 ))
  for ((i = 0; i < full; i++)); do printf "#%s\n" "$fill"; done >> "$3"
  if [ "$last" -gt 1001 ]; then printf "#%s\n" "${fill:0:499}" >> "$3"; last=$((last - 501)); fi
  printf '#%s\n' "${fill:0:$((last - 2))}" >> "$3"
}

records_fixture() { # two|three DEST -> the records of two or three recipes (tests/fixtures/records/README) copied to
  # DEST, a data root's records, with the modes Auster gives them: every folder 0700 (and each recipe its kept/ and
  # failed/, which git does not keep when empty), every file 0600, every file in store/ 0444
  local src="$TESTS/fixtures/records/$1" r
  [ -d "$src" ] && mkdir -p "$2" && cp -R "$src/." "$2/" || return 1
  for r in "$2"/builds/r*; do mkdir -p "$r/kept" "$r/failed"; done
  find "$2" -type d -exec chmod 700 {} + && find "$2" -type f -exec chmod 600 {} + && chmod 444 "$2"/store/*
}
