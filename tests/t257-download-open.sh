# T257 (docs/plans/mac-download.md, sections 4 and 13): download/open.sh, what the downloaded app does when opened, run
# directly as its launcher runs it (/bin/bash, input from /dev/null) with the stubs: osascript's dialogs answered from
# STUB_DIALOG, AU_CURL and AU_OPEN the stubs'. With the stamp and a bin/auster: exactly `bin/auster open --app` and
# nothing else, its exit code passed on for 0 and 1, and for 2 the script app's alert, its sentence an argument and
# never in the script, and exit 1; with the stamp and no runnable bin/auster (missing, or not executable), the same
# alert. With no stamp (none at all, or a data root whose install never finished): one dialog, its three sentences as
# its arguments and none of them in its script, Install and Not now its buttons; Not now, the dialog closed, osascript
# failing and no answer at all write nothing, open nothing and run nothing. Install writes `Install Auster.command`,
# mode 0700, in a folder of its own of mode 0700 in TMPDIR, holding as its constants the stub curl's path, release's
# install.sh address and the household recipe's id, and reading no variable of Auster's or the home; the stub open is
# asked once, with -a Terminal and that file. Terminal failing to open removes the folder and shows one alert.
# Mutants: tests/mutants/T257a (Terminal opened without Install), T257b (the install offered though the stamp is there),
# T257c (the file in a folder others can read), T257d (a sentence written into the script), T257e (a failed osascript
# read as Install), T257f (the command file reading AU_CURL when run).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
W=$(mktemp -d "${TMPDIR%/}/t257.XXXXXX")
H=$(make_home "$W")
DATA="$H/Library/Application Support/Auster"
T="$W/tmp"
mkdir -p "$T"
S1="Auster is not installed on this Mac yet."
S2="Installing opens a Terminal window that shows each step, says what it would download, and asks before anything large is downloaded or changed."
S3="If Auster is installed for another account on this Mac, choose Not now and open it there."
FAILED="Auster could not open its page. In Terminal, \`auster status\` says why."
URL=https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh
RECIPE=$(awk -F'\t' '$1 == "recipe" && $3 == "household-assistant" { print $2 }' "$ROOT/registry.tsv")

run_open() { # ANSWER... -> STUB_DIALOG holds the answers; open.sh run as its launcher runs it; output in $W/out, RC
  : > "$STUB_DIALOG"; : > "$STUB_DIALOG_LOG"; : > "$STUB_ALERT_LOG"; : > "$STUB_LOG"; rm -rf "$STUB_DIR/opened" "$W/ran"
  [ $# -eq 0 ] || printf '%s\n' "$@" > "$STUB_DIALOG"
  HOME="$H" TMPDIR="$T/" /bin/bash "$ROOT/download/open.sh" > "$W/out" 2>&1 < /dev/null
  RC=$?
}
auster_fake() { # CODE -> bin/auster in the data root: it writes its arguments and its input into $W/ran, and exits CODE
  mkdir -p "$DATA/bin"
  printf '#!/bin/bash\n{ printf "%%s\\n" "$#" "$@"; cat; } > %q\nexit %s\n' "$W/ran" "$1" > "$DATA/bin/auster"
  chmod 755 "$DATA/bin/auster"
}
count() { if [ -s "$1" ]; then wc -l < "$1" | tr -d ' '; else echo 0; fi; }
calls() { awk '{ print $1 }' "$STUB_LOG" | sort -u | tr '\n' ' '; }   # the stubs that were reached
folders() { ls -A "$T" | tr '\n' ' '; }
nothing() { # LABEL -> no folder, no file handed to open, no alert, no curl, and bin/auster not run
  same "$(folders)" "" "  ...nothing written in TMPDIR"
  same "$(ls "$STUB_DIR/opened" 2>/dev/null | wc -l | tr -d ' ')" 0 "  ...nothing handed to open"
  same "$(count "$STUB_ALERT_LOG")" 0 "  ...no alert"
  [ -e "$W/ran" ] && bad "  ...bin/auster was run" || ok "  ...and bin/auster not run"
}

# --- installed: the stamp and a bin/auster
mkdir -p "$DATA/_update"; printf 'auster-record 1\trelease\tv0.1.4\t%s\t2026-12-14T08:00:00Z\n' "$(printf '%040d' 0)" > "$DATA/_update/scripts"
for c in 0 1; do
  auster_fake "$c"
  run_open
  same "$RC" "$c" "installed, bin/auster exits $c: open.sh exits $c"
  same "$(cat "$W/ran" 2>/dev/null)" $'2\nopen\n--app' "  ...bin/auster ran with exactly open --app, and an empty input"
  same "$(calls)" "" "  ...and nothing else: no dialog, no alert, no curl, no open"
done
auster_fake 2
run_open
same "$RC" 1 "installed, bin/auster exits 2 (one too old for open): exit 1"
same "$(count "$STUB_ALERT_LOG")" 1 "  ...one alert"
same "$(cut -f2 "$STUB_ALERT_LOG")" "$FAILED" "  ...the script app's sentence, as its argument"
grep -qF 'could not open' <(cut -f1 "$STUB_ALERT_LOG") && bad "  ...the sentence is in the script" || ok "  ...and not in the script"
same "$(count "$STUB_DIALOG_LOG")" 0 "  ...no dialog"
chmod 644 "$DATA/bin/auster"
run_open
same "$RC:$(count "$STUB_ALERT_LOG"):$(cut -f2 "$STUB_ALERT_LOG")" "1:1:$FAILED" "installed, bin/auster not executable: the alert, exit 1"
[ -e "$W/ran" ] && bad "  ...it was run" || ok "  ...and it was not run"
rm -f "$DATA/bin/auster"
run_open
same "$RC:$(count "$STUB_ALERT_LOG"):$(cut -f2 "$STUB_ALERT_LOG")" "1:1:$FAILED" "installed, no bin/auster: the alert, exit 1"
same "$(count "$STUB_DIALOG_LOG")$(folders)" 0 "  ...and no install offered"

# --- not installed: the dialog, and every answer but Install
rm -rf "$DATA"
for a in 'Not now' closed fail none; do
  if [ "$a" = none ]; then run_open; else run_open "$a"; fi
  same "$RC" 0 "not installed, the dialog answered $a: exit 0"
  same "$(count "$STUB_DIALOG_LOG")" 1 "  ...one dialog"
  nothing
done
d=$(cat "$STUB_DIALOG_LOG")
same "$(printf '%s' "$d" | cut -f2- | tr '\t' '|')" "$S1|$S2|$S3" "the dialog's three sentences are its arguments, in order"
script=$(printf '%s' "$d" | cut -f1)
for s in "$S1" "$S2" "$S3"; do
  case "$script" in *"${s:0:30}"*) bad "  ...the script holds [${s:0:30}]" ;; *) ok "  ...the script holds none of [${s:0:30}...]" ;; esac
done
case "$script" in *'buttons {"Not now", "Install"}'*) ok "  ...its buttons are Not now and Install" ;; *) bad "  ...its buttons: $script" ;; esac
case "$script" in *'tell application'*) bad "  ...it tells an application" ;; *) ok "  ...and it tells no application, so no permission is asked" ;; esac
mkdir -p "$DATA/bin" "$DATA/_update"; auster_fake 0   # a data root whose install never finished: no stamp
run_open 'Not now'
same "$(count "$STUB_DIALOG_LOG"):$RC" 1:0 "a data root with no stamp: the dialog, answered Not now, exit 0"
nothing

# --- Install
run_open Install
same "$RC" 0 "Install: exit 0"
same "$(ls "$STUB_DIR/opened" 2>/dev/null | wc -l | tr -d ' ')" 1 "  ...one file handed to the stub open"
same "$(cat "$STUB_DIR"/opened/*/app 2>/dev/null)" Terminal "  ...with -a Terminal"
f=$(cat "$STUB_DIR"/opened/*/path 2>/dev/null)
same "$(grep -c '^open ' "$STUB_LOG")" 1 "  ...open asked once"
same "$(grep '^open ' "$STUB_LOG")" "open -a Terminal $f" "  ...its arguments -a Terminal, then the file, and nothing else"
same "${f##*/}" "Install Auster.command" "  ...named Install Auster.command"
case "${f%/*}" in "$T"/auster-install.*) ok "  ...in a folder of its own in TMPDIR" ;; *) bad "  ...in ${f%/*}" ;; esac
same "$(ls -A "$T" | wc -l | tr -d ' ')" 1 "  ...one folder made"
same "$(stat -f %Lp "$f" 2>/dev/null):$(stat -f %Lp "${f%/*}" 2>/dev/null)" 700:700 "  ...the file mode 0700, in a folder of mode 0700"
same "$(ls -A "${f%/*}")" "Install Auster.command" "  ...alone in it"
same "$(sed -n 2,4p "$f")" "CURL='$TESTS/stubs/curl'
URL='$URL'
RECIPE='$RECIPE'" "  ...its constants: the stub curl's path, release's install.sh, and the household recipe's id ($RECIPE)"
same "$(grep -c '^[A-Z]*=' "$f")" 5 "  ...and no other assignment but its own two (D, F)"
same "$(grep -cE 'AU_|HOME|STUB_' "$f")" 0 "  ...it reads no variable of Auster's, the home or the stubs'"
grep -qF "$H" "$f" && bad "  ...it names the home folder" || ok "  ...it names no home folder"
same "$(count "$STUB_ALERT_LOG")" 0 "  ...no alert"
same "$(grep -c '^curl' "$STUB_LOG")" 0 "  ...and nothing fetched yet"
[ -e "$W/ran" ] && bad "  ...bin/auster was run" || ok "  ...bin/auster not run"
rm -rf "${f%/*}"

# --- Terminal cannot be opened
AU_OPEN=/usr/bin/false run_open Install
same "$RC" 1 "Install, Terminal not opened: exit 1"
same "$(folders)" "" "  ...the folder removed"
same "$(count "$STUB_ALERT_LOG")" 1 "  ...one alert"
same "$(cut -f2 "$STUB_ALERT_LOG")" "Terminal could not be opened for the install, so nothing was installed. Open Auster again to try again." \
  "  ...saying so, as its argument"
done_
