# T287: the question's list in a small Terminal window (docs/phase-4.md, "The second Mac installed from nothing": in 80 x 24
# words broke and the list's top was gone). Where the size reads, the window is asked to grow to 45 lines of 100 columns, and
# the list is folded between words to the width the window has: here the stub stty keeps 24 x 80, as a Terminal that does not
# grow would, so every line fits 80, and the words are those of the list unfolded. A window as large is not asked to grow,
# and with no size, nothing is folded. Mutants: tests/mutants/T287a to T287d.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
list() { sed -n '/^Auster is ready to install/,/^Keep this Mac awake/p' "$W/out"; }

run_install $'no\nno\n' "$IR"
plain=$(list | tr -s ' \n' '  ')
[ -n "$plain" ] && ok "no size: the list is there" || bad "no size: no list"
[ -s "$AU_SCREEN" ] && bad "no size, and the screen was written to: $(od -c "$AU_SCREEN" | head -n 2)" || ok "  ...and no window asked to grow"
[ "$(list | awk 'length($0) > 80' | wc -l | tr -d ' ')" -gt 0 ] && ok "  ...and lines longer than 80 left as they are" ||
  bad "no size, and no line longer than 80: the test shows nothing"

export STUB_STTY="$W/size"
printf '24 80\n' > "$STUB_STTY"; : > "$AU_SCREEN"
run_install $'no\nno\n' "$IR"
same "$(cat "$AU_SCREEN")" $'\033[8;45;100t' "24 x 80: the window is asked to grow to 45 lines of 100 columns"
same "$(list | awk 'length($0) > 80')" "" "  ...it stays 80 wide, and every line of the list fits"
same "$(list | tr -s ' \n' '  ')" "$plain" "  ...with the words of the list unfolded, in order"
long=$(list | awk 'length($0) > 66 && /^  [A-Z][a-z]+ +[^ ]/ { print; exit }')
next=$(list | awk -v l="$long" 'p { print; exit } $0 == l { p = 1 }')
case "$next" in "              "[!\ ]*) ok "  ...a folded line goes on under the label's text" ;; *) bad "after \"$long\" came \"$next\"" ;; esac

printf '50 130\n' > "$STUB_STTY"; : > "$AU_SCREEN"
run_install $'no\nno\n' "$IR"
[ -s "$AU_SCREEN" ] && bad "50 x 130, and the window was asked to change" || ok "50 x 130: the window is not asked to change"
same "$(list | awk 'length($0) > 130')" "" "  ...and the list fits 130"
same "$(list | tr -s ' \n' '  ')" "$plain" "  ...with the same words"
done_
