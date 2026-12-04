# T124 (docs/plans/report.md, section 3 rules 5, 8 and 9): ~/auster-report.txt. An earlier report is replaced by rename,
# so a second hard link to it keeps the old bytes; a link at that name, to a file or to a folder, is replaced by a regular
# file and its target is untouched. A folder at that name, a home folder that fails au_dir_ok, a file that cannot be
# replaced (macOS's immutable flag) and a home folder that cannot be written in each give exit 3, the report shown in
# full, and rule 8's words with their reason, exactly; nothing is moved into the folder, and no temporary file is left.
# Mutants: tests/mutants/T124a to T124d.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
cmd_install
export STUB_NOW=1795995000
F="$H/auster-report.txt"
report
same "$RC" 0 "the first report: exit 0"
rep "$W/out" > "$W/rep"
left() { ls -A "$H" | grep -c '^\.auster-report\.txt\.' ; }   # the temporary files left in the home folder

printf 'an earlier report\n' > "$F"; ln "$F" "$H/old-link"
report
same "$RC" 0 "an earlier report: exit 0"
cmp -s "$W/rep" "$F" && ok "  ...replaced by the new one" || bad "  ...the file: $(head -c 200 "$F")"
same "$(cat "$H/old-link")" "an earlier report" "  ...by rename: a second hard link to the earlier one keeps its bytes"
rm -f "$F" "$H/old-link"

printf 'not a report\n' > "$W/target.txt"; ln -s "$W/target.txt" "$F"
report
{ [ "$RC" = 0 ] && [ -f "$F" ] && [ ! -L "$F" ] && cmp -s "$W/rep" "$F"; } && ok "a link to a file at that name: replaced by a regular file holding the report" \
  || bad "a link to a file at that name: exit $RC, $(ls -l "$F")"
same "$(cat "$W/target.txt")" "not a report" "  ...the file it named untouched"
rm -f "$F"

mkdir "$W/target-dir"; ln -s "$W/target-dir" "$F"
report
{ [ "$RC" = 0 ] && [ -f "$F" ] && [ ! -L "$F" ]; } && ok "a link to a folder at that name: replaced by a regular file" \
  || bad "a link to a folder at that name: exit $RC, $(ls -l "$F")"
same "$(ls -A "$W/target-dir")" "" "  ...nothing moved into the folder it named"
rm -f "$F"

failed_write() { # LABEL REASON -> exit 3, the report in full, a blank line and rule 8's words with REASON; no file, no temporary file
  { cat "$W/rep"; printf '\n%s\n' "$(notw "$2")"; } > "$W/expect"
  if [ "$RC" = 3 ] && cmp -s "$W/expect" "$W/out"; then ok "$1: exit 3, the report shown, rule 8's words exactly"
  else bad "$1: exit $RC: $(diff "$W/expect" "$W/out")"; fi
  same "$(left)" 0 "  ...no temporary file left"
}
mkdir "$F"
report
failed_write "a folder at that name" "a folder has that name"
same "$(ls -A "$F")" "" "  ...nothing moved into the folder"
rmdir "$F"

chmod g+w "$H"
report
failed_write "a home folder others may write in" "Auster does not write into this home folder"
[ -e "$F" ] && bad "  ...a file was written" || ok "  ...nothing written"
chmod g-w "$H"

report; same "$RC" 0 "a report written"
chflags uchg "$F"
report
failed_write "a file macOS will not let be replaced (its immutable flag)" "the file could not be written"
chflags nouchg "$F"; rm -f "$F"

chmod 500 "$H"
report
failed_write "a home folder that cannot be written in" "the file could not be written"
chmod 700 "$H"
[ -e "$F" ] && bad "  ...a file was written" || ok "  ...nothing written"
done_
