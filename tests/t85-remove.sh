# T85: `auster remove` (B8), after an install that added its line to ~/.zshrc (B6), a file the install made. The household
# also has the line in ~/.zprofile, where earlier versions wrote it. Answered no at the second question, with the engine
# and the front door running, the check job switched off in Login Items and a builds/stopped left from before: the three
# jobs booted out, their disabled marks cleared (launchctl enable) and their files deleted, builds/stopped gone, the
# engine and the front door stopped, the marked line gone from ~/.zshrc and from ~/.zprofile with every other line byte
# for byte as it was (one of them names Auster too), the front door's two keys (door/tls/ca.key and server.key) deleted,
# the words saying that each device trusts the authority until its profile is removed, and the data root otherwise
# unchanged (docs/plans/front-door.md, section 15: Remove). No answer at the second question keeps the files too. A
# remove whose write fails (a file-size limit, its signal ignored, cutting the copy of ~/.zshrc inside its last kept
# line, where the line counts still agree) leaves ~/.zshrc byte for byte as it was, says it could not be rewritten,
# leaves no copy, and goes on. A ~/.zprofile of x, a NUL, y, a newline and the line comes out as those 4 bytes; one of
# mode 444 holding the line is kept, and the line printed. Answered yes, with ~/.zshrc left holding the line alone: the
# file is deleted, and the home folder equals its snapshot from before the install, the app taken out of
# ~/Applications, which was there before and stays (T133 has the app's own cases).
# Mutants: tests/mutants/T85a, T85b, T85c (~/.zshrc not passed to the remover), T85d (grep's status not read: the file
# cut short), T85e (grep without -a: the file replaced by grep's own sentence), T85f (the door job not unloaded) and
# T85g (the keys kept with the files).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
install_env --applications   # ~/Applications there before: Auster makes it when missing and never deletes it (docs/plans/app.md)
cmd_hook
printf '# my own note: Auster serves the family; type auster status to see it\n' >> "$H/.zprofile"
cp "$H/.zprofile" "$W/zprofile-before"; zm=$(stat -f %Lp "$H/.zprofile")
home0=$(snapshot "$H")
line='export PATH="$HOME/Library/Application Support/Auster/bin:$PATH"   # added by Auster; auster remove removes this line'

run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the install, its yes adding the line to ~/.zshrc"
printf '%s\n' "$line" > "$W/zshrc-with"
cmp -s "$H/.zshrc" "$W/zshrc-with" && ok "the install made ~/.zshrc, holding the line alone" || bad "~/.zshrc: $(cat "$H/.zshrc")"
cmp -s "$H/.zprofile" "$W/zprofile-before" && ok "~/.zprofile is as it was after the install" || bad "~/.zprofile: $(cat "$H/.zprofile")"
printf '%s\n' "$line" >> "$H/.zprofile"   # where an earlier version wrote it
{ printf '# my own note in zshrc\n'; cat "$W/zshrc-with"; } > "$H/.zshrc"
printf '# my own note in zshrc\n' > "$W/zshrc-before"
for i in $(seq 100); do engine_alive && break; sleep 0.1; done
engine_alive && ok "the engine runs" || bad "no engine runs"
epid=$(cat "$STUB_LAUNCHCTL_DIR/pids/$EJOB" 2>/dev/null)
dpid=$(sed -n 's/^pid=//p' "$STUB_ENGINE_DIR/doors/8484" 2>/dev/null)
[ -n "$dpid" ] && kill -0 "$dpid" 2>/dev/null && ok "the front door runs" || bad "no front door runs"
printf 'auster-record 1\thousehold\t2026-11-26T08:00:00Z\n' > "$DATA/builds/stopped"   # a stopped left from before
launchctl disable "gui/$UIDN/$CJOB"   # the check job switched off in Login Items, as macOS does it
data0=$(snapshot "$DATA" | grep -v -e '	builds/stopped$' -e '	door/tls/ca.key$' -e '	door/tls/server.key$' | awk -F'\t' -v OFS='\t' '$3 ~ /^logs\// { $2 = "-" } { print }')

ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "remove, no at the second question: exit 0"
outsays "The files are kept." "it says the files are kept"
outsays "What is left, in $DATA:" "it listed what is left"
loaded "$EJOB" || loaded "$DJOB" || loaded "$CJOB" && bad "a job is still loaded" || ok "the three jobs are booted out"
same "$(override "$EJOB") $(override "$DJOB") $(override "$CJOB")" "enabled enabled enabled" "no label is left disabled"
same "$(ls -A "$H/Library/LaunchAgents")" "" "the three job files are deleted"
[ -e "$DATA/builds/stopped" ] && bad "builds/stopped is left" || ok "builds/stopped is gone"
engine_alive && bad "the engine still runs" || ok "the engine is stopped"
[ -n "$epid" ] && kill -0 "$epid" 2>/dev/null && bad "the engine's process $epid is alive" || ok "its process is gone"
[ -n "$dpid" ] && kill -0 "$dpid" 2>/dev/null && bad "the front door's process $dpid is alive" || ok "the front door is stopped"
[ -e "$DATA/door/tls/ca.key" ] || [ -e "$DATA/door/tls/server.key" ] && bad "a key of the front door is kept with the files" ||
  ok "the front door's two keys are deleted, the files kept"
outsays "Each device that trusts this Mac keeps trusting its authority until its profile is removed" \
  "it says each device trusts the authority until its profile is removed"
cmp -s "$H/.zprofile" "$W/zprofile-before" && ok "~/.zprofile is as it was, byte for byte: the other line naming Auster kept" || bad "~/.zprofile: $(cat "$H/.zprofile")"
same "$(stat -f %Lp "$H/.zprofile")" "$(stat -f %Lp "$W/zprofile-before")" "~/.zprofile keeps its mode"
cmp -s "$H/.zshrc" "$W/zshrc-before" && ok "~/.zshrc has lost the line, every other line as it was" || bad "~/.zshrc: $(cat "$H/.zshrc")"
same "$(snapshot "$DATA" | awk -F'\t' -v OFS='\t' '$3 ~ /^logs\// { $2 = "-" } { print }')" "$data0" "the data root is otherwise unchanged"

# a write that fails: the copy cut at 1 MiB, inside the second of two lines of 600 KiB; the limit is far above what the
# run's output and the stubs write
long() { awk -v c="$1" 'BEGIN { s = c; while (length(s) < 614400) s = s s; print "# " substr(s, 1, 614400) }'; }
{ long a; printf '%s\n' "$line"; long b; } > "$H/.zshrc"
cp "$H/.zshrc" "$W/zshrc-long"
( ulimit -f 1024; trap '' XFSZ; ANSWERS=$'yes\nno\n' auster remove; exit "$RC" ); RC=$?
same "$RC" 0 "remove, its write of ~/.zshrc failing: exit 0"
outsays "~/.zshrc could not be rewritten. Remove this line from it yourself:" "  ...it says ~/.zshrc could not be rewritten"
outsays "The files are kept." "  ...and goes on"
cmp -s "$H/.zshrc" "$W/zshrc-long" && ok "  ...~/.zshrc is byte for byte as it was" || bad "  ...~/.zshrc changed: $(wc -c < "$H/.zshrc") bytes"
same "$(ls -a "$H" | grep -c auster-new)" 0 "  ...no copy is left"
rm "$H/.zshrc"

printf 'x\0y\n%s\n' "$line" > "$H/.zprofile"; printf 'x\0y\n' > "$W/zprofile-nul"
ANSWERS=$'yes\n' auster remove
same "$RC" 0 "remove, no answer at the second question: exit 0"
[ -f "$DATA/.auster-data-root" ] && ok "no answer keeps the files" || bad "no answer deleted the data root"
cmp -s "$H/.zprofile" "$W/zprofile-nul" && ok "a ~/.zprofile holding a NUL byte: the line taken out, the 4 bytes before it kept" ||
  bad "a ~/.zprofile holding a NUL byte: $(od -c "$H/.zprofile" | head -3)"

{ cat "$W/zprofile-before"; printf '%s\n' "$line"; } > "$H/.zprofile"; chmod 444 "$H/.zprofile"; cp "$H/.zprofile" "$W/zprofile-ro"
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "remove, a ~/.zprofile of mode 444 holding the line: exit 0"
outsays "~/.zprofile is a link, or not a file Auster may change, so Auster does not change it. Remove this line from it yourself:" "  ...it says why it is left"
same "$(grep -cxF -- "$line" "$W/out")" 1 "  ...and prints the line"
cmp -s "$H/.zprofile" "$W/zprofile-ro" && ok "  ...~/.zprofile is byte for byte as it was" || bad "  ...~/.zprofile: $(cat "$H/.zprofile")"
same "$(stat -f %Lp "$H/.zprofile")" 444 "  ...its mode kept"
chmod "$zm" "$H/.zprofile"; cat "$W/zprofile-before" > "$H/.zprofile"

cp "$W/zshrc-with" "$H/.zshrc"   # ~/.zshrc as the install made it: the line alone
ANSWERS=$'yes\nyes\n' auster remove
same "$RC" 0 "remove, yes twice: exit 0"
outsays "Auster is removed from this Mac." "it says Auster is removed"
[ -e "$H/.zshrc" ] && bad "~/.zshrc, left empty, is still there" || ok "~/.zshrc, left empty, is deleted"
same "$(snapshot "$H")" "$home0" "the home folder equals its snapshot from before the install"
done_
