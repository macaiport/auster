# T64: `install.sh --check` runs B3's steps up to the question in a temporary folder that it deletes: it
# leaves the data root, ~/Library/LaunchAgents and ~/.zshrc and ~/.zprofile exactly as they were (snapshot), asks
# nothing, touches no job, fetches nothing from the model's host, and leaves no temporary folder. Once on a
# Mac with no Auster, whose account shows the Terminal line (with SHELL=/bin/bash, the command's whole name in the real
# data root, never the temporary one), once on a Mac where Auster serves, its front door and engine running, whose
# ~/.zshrc holds the line, so the account shows none. The question names the front door's address,
# https://<name>.local, and no port since the front door (docs/plans/front-door.md, section 10), so the clause on the
# port it would choose is gone (door/ports, which records the ports, is T181's and T184's). Mutant: tests/mutants/T64a.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
mkdir "$W/tmp"

checked() { # LABEL -> after the run: exit 0, what it says, nothing changed, nothing left in TMPDIR
  same "$RC" 0 "$1: exit 0"
  says "--check: this Mac can install household. Nothing was changed." "$1: it says the Mac can install it"
  says "The engine will hold 44.6 GB of this Mac's 64.0 GB of memory" "$1: it says what the question would"
  same "$(snapshot "$H")" "$before" "$1: the data root, ~/Library/LaunchAgents, ~/.zshrc and ~/.zprofile as they were"
  same "$(ls -A "$W/tmp")" "" "$1: no temporary folder is left"
  same "$(grep -c '^launchctl' "$STUB_LOG")" 0 "$1: no job was touched"
  same "$(requests huggingface.co)" "" "$1: nothing was asked of the model's host"
}

before=$(snapshot "$H")
SHELL=/bin/bash TMPDIR="$W/tmp/" run_install '' --check "$IR"
checked "no Auster on the Mac"
says "  Terminal    One line is added at the end of ~/.zshrc" "no Auster on the Mac: the account shows the Terminal line"
says "\"$H/Library/Application Support/Auster/bin/auster\" status" "  ...and the command's whole name in the real data root"
[ -e "$DATA" ] && bad "a data root exists" || ok "no Auster on the Mac: still no data root"
[ -e "$H/.zshrc" ] && bad "~/.zshrc was made" || ok "no Auster on the Mac: still no ~/.zshrc"

run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "then Auster is installed"
: > "$STUB_LOG"; rm -rf "$STUB_CURL_DIR/requests"
before=$(snapshot "$H")
TMPDIR="$W/tmp/" run_install '' --check "$IR"
checked "Auster serving"
grep -qF "  Terminal    " "$W/out" && bad "Auster serving: the account shows a Terminal line" || ok "Auster serving: the line in ~/.zshrc, no Terminal line"
says "  Address     an https:// address of Auster's own on the home network, at a port of its own" "Auster serving: it names the front door's address"
done_
