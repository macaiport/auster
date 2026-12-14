#!/bin/bash
# download/open.sh: what the downloaded app does each time it is opened (docs/plans/mac-download.md, section 4), as
# Contents/Resources/open.sh of the bundle tools/build-download makes. Its launcher (download/launcher/) runs it with
# /bin/bash as its child, standard input from /dev/null, and only HOME, USER, LOGNAME, TMPDIR, LANG and
# PATH=/usr/bin:/bin:/usr/sbin:/sbin. It holds no logic of Auster's, and one of three things happens:
#   1. Auster is installed (the stamp, the data root's _update/scripts, a regular file): the data root's bin/auster runs
#      `open --app`, exactly as the script app does (common/app/Auster), and the same alert is shown when it cannot be
#      run or exits with anything but 0 or 1.
#   2. It is not, or its install did not finish (no stamp): one dialog. Not now, the dialog closed, or osascript failing
#      ends there, with nothing written.
#   3. Install: `Install Auster.command`, mode 0700, written in a folder of its own made by mktemp -d and checked to be
#      0700, and handed to Terminal with `open -a Terminal`; when Terminal cannot be opened, one alert, and the folder
#      is removed.
# The command file is the update's (common/updates.sh, _auu_command) with an install's words. It holds constants only,
# written into it here: curl's path, release's install.sh address and the household recipe's id (registry.tsv's
# household-assistant, the guide's line's; ids are never reused, A1). It fetches install.sh into a file beside itself,
# never into a pipe, at most 1 MiB, HTTPS only and the person's curl settings ignored; runs it as the pasted line runs
# it, `bash -c "<install.sh>" auster-install <recipe id>`, only when GitHub answered 200; says one closing sentence by
# the installer's exit code, or why the fetch failed in plain words; and removes itself and its folder when it ends,
# when interrupted too.
# Every sentence of a dialog or an alert is passed to osascript as an argument, never written into its script, with no
# `tell application`, so that no permission is asked; osascript is run by name, on the launcher's PATH. Test variables,
# as common/updates.sh has them: AU_CURL, the curl written into the command file, and AU_OPEN, the open that hands it to
# Terminal, each an absolute path of plain characters, or nothing is fetched or opened. The launcher never passes them.
RECIPE=rmmsi4vdvxsr4
URL='https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh'
PROG='^/[A-Za-z0-9._/-]{1,250}$'

alert() { # SENTENCE -> one alert, as common/auster's au_alert
  osascript -e 'on run argv' -e 'display alert "Auster" message (item 1 of argv)' -e 'end run' "$1" > /dev/null 2>&1
}

data="${HOME:-}/Library/Application Support/Auster"
if [ -n "${HOME:-}" ] && [ -f "$data/_update/scripts" ] && [ ! -L "$data/_update/scripts" ]; then
  rc=2
  if [ -f "$data/bin/auster" ] && [ -x "$data/bin/auster" ]; then
    "$data/bin/auster" open --app < /dev/null > /dev/null 2>&1
    rc=$?
  fi
  case "$rc" in
    0|1) exit "$rc" ;;
  esac
  alert "Auster could not open its page. In Terminal, \`auster status\` says why."
  exit 1
fi

answer=$(osascript -e 'on run argv' -e 'set text item delimiters to (linefeed & linefeed)' \
  -e 'display dialog (argv as text) with title "Auster" buttons {"Not now", "Install"} default button "Install" cancel button "Not now"' \
  -e 'button returned of result' -e 'end run' \
  "Auster is not installed on this Mac yet." \
  "Installing opens a Terminal window that shows each step, says what it would download, and asks before anything large is downloaded or changed." \
  "If Auster is installed for another account on this Mac, choose Not now and open it there." 2> /dev/null) || exit 0
[ "$answer" = Install ] || exit 0

curl=/usr/bin/curl open=/usr/bin/open
if [ -n "${AU_CURL:-}" ]; then [[ $AU_CURL =~ $PROG ]] || exit 1; curl=$AU_CURL; fi
if [ -n "${AU_OPEN:-}" ]; then [[ $AU_OPEN =~ $PROG ]] || exit 1; open=$AU_OPEN; fi
t=${TMPDIR:-/tmp}
d=$(mktemp -d "${t%/}/auster-install.XXXXXX" 2> /dev/null) && [ "$(stat -f %Lp "$d" 2> /dev/null)" = 700 ] || {
  [ -z "$d" ] || rm -rf "$d"
  alert "Auster could not make a folder for its installer, so nothing was installed."
  exit 1
}
f="$d/Install Auster.command"
if ! { printf '#!/bin/bash\n'; printf "CURL='%s'\n" "$curl"; printf "URL='%s'\n" "$URL"; printf "RECIPE='%s'\n" "$RECIPE"; cat << 'EOS'
# Written by Auster's app (download/open.sh): the install (docs/plans/mac-download.md, section 4). It holds constants
# only. It fetches release's install.sh into a file beside itself, never into a pipe, runs it with the household recipe's
# id only when GitHub answered 200, says in one line what happened, and removes itself and its folder when it ends.
case "$0" in /*) ;; *) echo "Run this file by its full path."; exit 1 ;; esac
D=${0%/*}
F="$D/install.sh"
trap 'rm -f "$0" "$F"; rmdir "$D" 2>/dev/null' EXIT
echo "Fetching Auster's installer from github.com/macaiport/auster ..."
code=$("$CURL" -q --proto '=https' --proto-redir '=https' --tlsv1.2 -sS -L --max-time 60 --max-filesize 1048576 -o "$F" -w '%{http_code}' "$URL" 2>/dev/null)
rc=$?
if [ "$rc" = 0 ] && [ "$code" = 200 ] && [ -f "$F" ] && [ ! -L "$F" ]; then
  /bin/bash -c "$(cat "$F")" auster-install "$RECIPE"
  rc=$?
  echo
  case "$rc" in
    0) echo "Auster is installed. You can close this window." ;;
    1) echo "Nothing was installed. You can close this window." ;;
    *) echo "The install did not finish: the lines above say why. Open Auster again to try again. You can close this window." ;;
  esac
  exit "$rc"
fi
echo
[[ $code =~ ^[0-9]{1,3}$ ]] && [[ $code =~ [1-9] ]] || code=   # a code only once it is one: curl gives 000 for none
case "$rc:$code" in
  *:404) why="it has no installer on Auster's release line" ;;
  6:*|7:*) why="it could not be reached" ;;
  28:*) why="it did not answer in time" ;;
  18:*|56:*) why="its answer was cut short" ;;
  63:*|0:200) why="what it gave is not the installer Auster takes" ;;
  0:?*) why="it answered $code" ;;
  0:) why="it gave no answer this file can read" ;;
  *) why="the connection failed" ;;
esac
echo "Auster could not fetch its installer from GitHub: $why. Check the internet connection, then open Auster again."
exit 1
EOS
  } > "$f" 2> /dev/null || ! chmod 700 "$f" 2> /dev/null; then
  rm -rf "$d"
  alert "Auster could not write its installer's file, so nothing was installed."
  exit 1
fi
if ! "$open" -a Terminal "$f" > /dev/null 2>&1; then
  rm -rf "$d"
  alert "Terminal could not be opened for the install, so nothing was installed. Open Auster again to try again."
  exit 1
fi
exit 0
