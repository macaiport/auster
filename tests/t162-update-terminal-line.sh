# T162 (docs/plans/terminal.md, sections 3 and 6; B6): an update and the line that lets Terminal find `auster`, on a Mac
# installed with no line in ~/.zshrc. `auster people 2` answered yes: its question shows no Terminal line, and no ~/.zshrc
# is made. Auster's programs alone change: the question's account shows the Terminal line (and, with SHELL=/bin/bash, the
# sentence more), a no adds nothing and makes no ~/.zshrc, and a yes adds the line once, a file of one line. A recipe's
# change of build, with the line missing again: the question shows it too, a no adds nothing, and a yes adds it once.
# With the line there, the question does not show it and ~/.zshrc is as it was, byte for byte. Auster's programs failing
# their check (exit 4) after a yes: the account showed the line, and no ~/.zshrc is made. (Several recipes' questions in
# one run, the line said once, are T24's, which has the recipes.)
# Mutants: tests/mutants/T162a (the line added before the yes), T162b (the account line missing from the programs-only
# question), T162d (the line shown in the `people` question), T162e (the line added before Auster's programs are checked).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/update-run-helpers.sh"
update_install
engine_up
line='export PATH="$HOME/Library/Application Support/Auster/bin:$PATH"   # added by Auster; auster remove removes this line'
ACCOUNT="  Terminal    One line is added at the end of ~/.zshrc, the settings Terminal reads when it opens, so that"
OTHERSH="              Terminal on this account is set up differently from a new Mac's, and may not read that file."
ADDED="Added to ~/.zshrc, so that a new Terminal window finds auster: $line"
count() { grep -cxF -- "$line" "$H/.zshrc" 2>/dev/null; }
release() { # VERSION COMMIT -> release names COMMIT, whose tree is $ROOT's, its programs changed: bin/auster differs
  release_at "$1" "$2"; T="$FX/tree-src-$2" TC=$2
  printf '# a change in %s\n' "$1" >> "$T/common/auster"
  tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"
}
rm -f "$H/.zshrc"   # a Mac installed before the install added the line

# --- auster people 2, a newer release waiting: no Terminal line, and nothing added
release v0.2.0 "$COMMIT2"
ANSWERS=$'yes\n' auster people 2
same "$RC" 0 "auster people 2, answered yes: exit 0"
outsays "  People      2 people at a time, as asked, in place of 4." "  ...the question names the change"
says_not "  Terminal    " "  ...and shows no Terminal line"
[ -e "$H/.zshrc" ] && bad "  ...its yes made ~/.zshrc" || ok "  ...its yes makes no ~/.zshrc"

# --- the programs alone change, no line in ~/.zshrc
release v0.3.0 2a1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
SHELL=/bin/bash update_run $'no\n'
same "$RC" 1 "the programs alone change, answered no: exit 1"
says "to v0.3.0), and no recipe on this Mac changes." "the question is about the programs alone"
says "$ACCOUNT" "  ...it shows the Terminal line"
says "$OTHERSH" "  ...with SHELL=/bin/bash, the sentence more"
[ -e "$H/.zshrc" ] && bad "  ...a no made ~/.zshrc" || ok "  ...a no adds nothing: no ~/.zshrc"
update_run $'yes\n'
same "$RC" 0 "  ...answered yes: exit 0"
says "$ACCOUNT" "  ...it shows the Terminal line"
says_not "differently from a new Mac's" "  ...SHELL unset: no sentence more"
same "$(count):$(wc -l < "$H/.zshrc" | tr -d ' ')" "1:1" "  ...a yes makes ~/.zshrc, holding the line once, alone"
says "$ADDED" "  ...and says so"

# --- a recipe's change of build, the line missing again
rm -f "$H/.zshrc"
waiting_b1
update_run $'no\n'
same "$RC" 1 "a recipe's change of build, answered no: exit 1"
says "$ACCOUNT" "  ...the question shows the Terminal line"
[ -e "$H/.zshrc" ] && bad "  ...a no made ~/.zshrc" || ok "  ...a no adds nothing"
update_run $'yes\n'
same "$RC" 0 "  ...answered yes: exit 0"
same "$(count)" 1 "  ...a yes adds the line once"
same "$(grep -cF "Added to ~/.zshrc" "$W/out")" 1 "  ...said once"

# --- the line there: the question does not show it, and the file is as it was
printf '# the household'"'"'s own line\n' >> "$H/.zshrc"
cp "$H/.zshrc" "$W/zshrc-before"
release v0.4.0 0f1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
update_run $'no\n'
same "$RC" 1 "the programs alone change again, the line there, answered no: exit 1"
says_not "  Terminal    " "  ...no Terminal line in the question"
update_run $'yes\n'
same "$RC" 0 "  ...answered yes: exit 0"
says_not "  Terminal    " "  ...no Terminal line in the question"
says_not "Added to ~/.zshrc" "  ...nothing said to be added"
cmp -s "$H/.zshrc" "$W/zshrc-before" && ok "  ...~/.zshrc as it was, byte for byte" || bad "  ...~/.zshrc: $(cat "$H/.zshrc")"

# --- Auster's programs failing their check after the yes (exit 4): nothing added
rm -f "$H/.zshrc"
release v0.5.0 3b1e3a5c7e9f1b3d5f7a9c1e3b5d7f9a1c3e5b7d
awk '{ print } /^set -u$/ && !d { print "exit 1"; d = 1 }' "$ROOT/common/auster-engine" > "$T/common/auster-engine"
tree_archive "$T" "auster-$TC" "$TC" "$FX/tree-$TC.tar.gz"
AU_SERVER_CHECK_SECS=4 update_run $'yes\n'
same "$RC" 4 "programs whose engine job does not start the engine, answered yes: exit 4"
says "$ACCOUNT" "  ...the question showed the Terminal line"
[ -e "$H/.zshrc" ] && bad "  ...the line was added though the programs failed" || ok "  ...no ~/.zshrc is made"
done_
