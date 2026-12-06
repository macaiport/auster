# T161 (docs/plans/terminal.md, sections 3, 4 and 6; B6): the install and the line that lets Terminal find `auster`. The
# account above "Install for N people?" carries one Terminal line while ~/.zshrc lacks Auster's line, and no question of its
# own follows: the install's yes adds the line, though the answers hold nothing more than today's. With no ~/.zshrc the yes
# makes it, mode 0644, holding the line alone; a ~/.zshrc with no final newline gets one newline before the line, every
# other byte as it was and its mode kept; with the line there, the account shows no Terminal line and the file is as it
# was, byte for byte. A ~/.zshrc that is a link, one of mode 444, 000 or 200 and one that is a folder: the account's
# second form, each left byte for byte as it was (a link's target too), and the line printed after the yes. A no at the
# question makes no ~/.zshrc. ~/.zprofile is as it was in every case. `SHELL=/bin/bash` adds the sentence with the
# command's whole name in the data root's real path; SHELL unset, or /bin/zsh, does not.
# Mutants: tests/mutants/T161a (the add not called after the yes), T161b (a link rewritten), T161c (the account line shown
# though the line is there), T161d (the old question kept: no answer, so no line), T161e (the newline before the line
# dropped), T161f (the writable test dropped: a 444 file rewritten), T161g (the readable test dropped: a file of mode
# 200, writable but not readable, gets the first form, then "could not be changed"; a 000 file fails the writable test
# too).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
install_env --applications
cmd_hook
line='export PATH="$HOME/Library/Application Support/Auster/bin:$PATH"   # added by Auster; auster remove removes this line'
ACCOUNT="  Terminal    One line is added at the end of ~/.zshrc, the settings Terminal reads when it opens, so that"
ACCOUNT2="              Terminal finds the command auster."
LEFTACC="  Terminal    ~/.zshrc is a link, or not a file Auster may change, so it is left as it is. After the yes,"
LEFTACC2="              Auster shows one line to add to it yourself, so that Terminal finds the command auster."
OTHERSH="              Terminal on this account is set up differently from a new Mac's, and may not read that file."
OTHERSH2="              If Terminal does not find auster, type the command's whole name, as in"
OTHERSH3="              \"$H/Library/Application Support/Auster/bin/auster\" status"
ADDED="Added to ~/.zshrc, so that a new Terminal window finds auster: $line"
LEFT="~/.zshrc is a link, or not a file Auster may change, so Auster does not change it. For Terminal to find auster, add this line to it yourself:"
cp "$H/.zprofile" "$W/zprofile-before"

lacks() { # TEXT LABEL -> ok when the run's output does not hold TEXT
  if grep -qF -- "$1" "$W/out"; then bad "$2: [$1] is in: $(head -c 3000 "$W/out")"; else ok "$2"; fi
}
zprofile_same() { cmp -s "$H/.zprofile" "$W/zprofile-before" && ok "$1: ~/.zprofile as it was" || bad "$1: ~/.zprofile: $(cat "$H/.zprofile")"; }
left_alone() { # LABEL -> the install's account gave the second form, and the line was printed after the yes
  same "$RC" 0 "$1: the install, exit 0"
  says "$LEFTACC" "$1: the account's second form"
  says "$LEFTACC2" "$1: ...whole"
  lacks "$ACCOUNT" "$1: not the first form"
  says "$LEFT" "$1: after the yes, it says why it is left as it is"
  same "$(grep -cxF -- "$line" "$W/out")" 1 "$1: ...and prints the line"
  lacks "could not be changed" "$1: nothing failed"
  zprofile_same "$1"
}

# --- the account, answered no at "Install for N people?": nothing is installed, and ~/.zshrc is not made
home0=$(snapshot "$H")
run_install $'no\nno\n' "$IR"
says "$ACCOUNT" "no ~/.zshrc: the account shows the Terminal line"
says "$ACCOUNT2" "  ...whole"
lacks "differently from a new Mac's" "SHELL unset: no sentence about another shell"
[ -e "$H/.zshrc" ] && bad "a no made ~/.zshrc" || ok "a no at the install's question: no ~/.zshrc is made"
same "$(snapshot "$H")" "$home0" "a no: the home folder as it was"
SHELL=/bin/zsh run_install $'no\nno\n' "$IR"
says "$ACCOUNT" "SHELL=/bin/zsh: the account shows the Terminal line"
lacks "differently from a new Mac's" "SHELL=/bin/zsh: no sentence about another shell"
SHELL=/bin/bash run_install $'no\nno\n' "$IR"
says "$ACCOUNT" "SHELL=/bin/bash: the account shows the Terminal line"
says "$OTHERSH" "SHELL=/bin/bash: one sentence more, naming no shell"
says "$OTHERSH2" "  ...then how to run auster without the line"
says "$OTHERSH3" "  ...with the command's whole name in the data root's real path"
lacks "/bin/bash" "  ...and \$SHELL is never printed"
printf 'export A=1\n%s\n' "$line" > "$H/.zshrc"
run_install $'no\nno\n' "$IR"
lacks "  Terminal    " "the line in ~/.zshrc: no Terminal line in the account"
rm "$H/.zshrc"

# --- no ~/.zshrc: the yes makes it
SHELL=/bin/bash run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the install, no ~/.zshrc, the answers holding no more than today's: exit 0"
says "$ACCOUNT" "the account shows the Terminal line"
says "$ADDED" "it says the line was added"
printf '%s\n' "$line" > "$W/zshrc-expected"
cmp -s "$H/.zshrc" "$W/zshrc-expected" && ok "~/.zshrc is made, holding the line alone" || bad "~/.zshrc: $(cat "$H/.zshrc" 2>&1)"
same "$(stat -f %Lp "$H/.zshrc")" 644 "~/.zshrc is made with mode 0644"
same "$(ls -a "$H" | grep -c auster-new)" 0 "no copy is left beside it"
zprofile_same "no ~/.zshrc"
ANSWERS=$'yes\nyes\n' auster remove

# --- a ~/.zshrc with no final newline, mode 0600
printf 'export A=1\nexport B=2' > "$H/.zshrc"; chmod 600 "$H/.zshrc"
printf 'export A=1\nexport B=2\n%s\n' "$line" > "$W/zshrc-expected"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the install, a ~/.zshrc with no final newline: exit 0"
cmp -s "$H/.zshrc" "$W/zshrc-expected" && ok "one newline, then the line; every other byte as it was" || bad "~/.zshrc: $(cat "$H/.zshrc")"
same "$(stat -f %Lp "$H/.zshrc")" 600 "~/.zshrc keeps its mode"
zprofile_same "no final newline"
ANSWERS=$'yes\nyes\n' auster remove

# --- the line already there
printf 'export A=1\n%s\nexport B=2\n' "$line" > "$H/.zshrc"; chmod 640 "$H/.zshrc"
cp "$H/.zshrc" "$W/zshrc-expected"
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the install, the line already in ~/.zshrc: exit 0"
lacks "  Terminal    " "the line there: no Terminal line in the account"
lacks "Added to ~/.zshrc" "the line there: nothing said to be added"
cmp -s "$H/.zshrc" "$W/zshrc-expected" && ok "~/.zshrc is as it was, byte for byte" || bad "~/.zshrc: $(cat "$H/.zshrc")"
same "$(stat -f %Lp "$H/.zshrc")" 640 "~/.zshrc keeps its mode"
zprofile_same "the line there"
ANSWERS=$'yes\nyes\n' auster remove
rm -f "$H/.zshrc"

# --- a ~/.zshrc that is a link
printf '# a line the household wrote in zshrc\n' > "$W/zshrc-elsewhere"
ln -s "$W/zshrc-elsewhere" "$H/.zshrc"
cp "$W/zshrc-elsewhere" "$W/zshrc-target-before"
run_install $'no\nyes\nipad\n' "$IR"
left_alone "a link"
[ -L "$H/.zshrc" ] && same "$(readlink "$H/.zshrc")" "$W/zshrc-elsewhere" "a link: ~/.zshrc is still the same link" || bad "~/.zshrc is no longer a link"
cmp -s "$W/zshrc-elsewhere" "$W/zshrc-target-before" && ok "a link: its target is unchanged" || bad "the target changed: $(cat "$W/zshrc-elsewhere")"
ANSWERS=$'yes\nyes\n' auster remove
rm -f "$H/.zshrc"

# --- a ~/.zshrc of mode 444, 000 or 200, and one that is a folder
printf 'export A=1\n' > "$H/.zshrc"; chmod 444 "$H/.zshrc"; cp "$H/.zshrc" "$W/zshrc-expected"
run_install $'no\nyes\nipad\n' "$IR"
left_alone "mode 444"
cmp -s "$H/.zshrc" "$W/zshrc-expected" && ok "mode 444: byte for byte as it was" || bad "mode 444: $(cat "$H/.zshrc")"
same "$(stat -f %Lp "$H/.zshrc")" 444 "mode 444: its mode kept"
ANSWERS=$'yes\nyes\n' auster remove
rm -f "$H/.zshrc"
printf 'export A=1\n' > "$H/.zshrc"; chmod 000 "$H/.zshrc"
run_install $'no\nyes\nipad\n' "$IR"
left_alone "mode 000"
same "$(stat -f %Lp "$H/.zshrc")" 0 "mode 000: its mode kept"
chmod 600 "$H/.zshrc"
cmp -s "$H/.zshrc" "$W/zshrc-expected" && ok "mode 000: byte for byte as it was" || bad "mode 000: $(cat "$H/.zshrc")"
chmod 000 "$H/.zshrc"
ANSWERS=$'yes\nyes\n' auster remove
rm -f "$H/.zshrc"
printf 'export A=1\n' > "$H/.zshrc"; chmod 200 "$H/.zshrc"   # writable, not readable: the readable test's own case
run_install $'no\nyes\nipad\n' "$IR"
left_alone "mode 200"
same "$(stat -f %Lp "$H/.zshrc")" 200 "mode 200: its mode kept"
chmod 600 "$H/.zshrc"
cmp -s "$H/.zshrc" "$W/zshrc-expected" && ok "mode 200: byte for byte as it was" || bad "mode 200: $(cat "$H/.zshrc")"
ANSWERS=$'yes\nyes\n' auster remove
rm -f "$H/.zshrc"
mkdir "$H/.zshrc"; printf 'kept\n' > "$H/.zshrc/inside"
run_install $'no\nyes\nipad\n' "$IR"
left_alone "a folder"
same "$(ls -A "$H/.zshrc" | tr '\n' ' '):$(cat "$H/.zshrc/inside")" "inside :kept" "a folder: as it was"
same "$(ls -a "$H" | grep -c auster-new)" 0 "no copy is left in the home folder"
done_
