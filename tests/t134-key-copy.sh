# T134 (docs/plans/app.md, section 6): `auster key copy <name>`, with two devices (ipad from the install, mac from `key
# add`, whose words now end naming `auster key copy`). For each: STUB_CLIP (outside the test's home) equals that
# device's keys/<id> less its newline, byte for byte, and not the other's; clipboard.js got it on its standard input
# (STUB_CLIP is what the stub read there), and no argument of any stub, nothing printed and no log holds it; the words
# say it is on this Mac's clipboard only; after Return, `clipboard.js clear` is called with the count `write` printed,
# and the clipboard is said to be cleared. An unknown name, a revoked one and a name that is a path refuse, with nothing
# written and clipboard.js not run; over SSH (SSH_CONNECTION, then SSH_TTY) it refuses without running clipboard.js; a
# write that fails is said, exit 1, never claiming the key is there, and nothing is cleared. clipboard.js is one of
# Auster's programs (jobs/clipboard.js, byte for byte the tree's), and its source asks for the host-only pasteboard and
# marks the key concealed and transient. (T84's run gains `key copy` and `auster open`.)
# Mutants: tests/mutants/T134a (print the key), T134b (pass it as an argument), T134c (copy the wrong device's key),
# T134d (claim it is on the clipboard when the write failed), T134e (no host-only option, in clipboard.js's source),
# T134f (no clear on Return).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
engine_up
JS="$DATA/jobs/clipboard.js"
cmp -s "$JS" "$ROOT/common/clipboard.js" && ok "jobs/clipboard.js is the tree's common/clipboard.js, byte for byte" || bad "jobs/clipboard.js is not the tree's"
grep -qF 'prepareForNewContentsWithOptions(hostOnly)' "$ROOT/common/clipboard.js" &&
  grep -qF 'hostOnly = Number($.NSPasteboardContentsCurrentHostOnly)' "$ROOT/common/clipboard.js" &&
  ok "clipboard.js prepares the pasteboard for this Mac only (NSPasteboardContentsCurrentHostOnly)" || bad "clipboard.js asks for no host-only pasteboard"
for t in org.nspasteboard.ConcealedType org.nspasteboard.TransientType; do
  grep -qF "\"$t\"" "$ROOT/common/clipboard.js" && ok "  ...and marks the key $t" || bad "  ...no $t"
done

ANSWERS=$'\n' auster key add mac
same "$RC" 0 "auster key add mac: exit 0"
same "$(tail -n 1 "$W/out")" "For a browser on this Mac itself, \`auster key copy <name>\` puts the key on this Mac's clipboard instead." \
  "  ...its words end naming auster key copy"
cat "$DATA"/keys/k* "$DATA/keys/probe" 2>/dev/null | grep -E '^[0-9a-f]{32}$' > "$W/keys"
same "$(wc -l < "$W/keys" | tr -d ' ')" 3 "three keys to search for: ipad's, mac's and Auster's own"
mark() { N=$(wc -l < "$STUB_LOG"); rm -f "$STUB_CLIP"; }
since() { tail -n +$((N + 1)) "$STUB_LOG"; }
clipjs() { since | grep -F 'clipboard.js' || true; }
copied() { # NAME OTHER -> key copy NAME: exit 0, STUB_CLIP its key less the newline, cleared after Return with write's count
  local id oid
  id=$(id_of "$1"); oid=$(id_of "$2")
  mark; ANSWERS=$'\n' auster key copy "$1"
  same "$RC" 0 "auster key copy $1: exit 0"
  cmp -s "$STUB_CLIP" <(head -c 32 "$DATA/keys/$id") && ok "  ...the clipboard holds $1's key less its newline, byte for byte" || bad "  ...the clipboard holds [$(cat "$STUB_CLIP" 2>/dev/null | cut -c1-6)...]"
  cmp -s "$STUB_CLIP" <(head -c 32 "$DATA/keys/$oid") && bad "  ...it holds $2's key" || ok "  ...not $2's"
  same "$(clipjs | sed -n 1p)" "osascript -l JavaScript $JS write" "  ...clipboard.js write, the key on its standard input and in no argument"
  same "$(clipjs | sed -n 2p)" "osascript -l JavaScript $JS clear $(cat "$STUB_CLIP.count")" "  ...then clipboard.js clear, with the count write printed"
  same "$(clipjs | wc -l | tr -d ' ')" 2 "  ...and nothing else of clipboard.js"
  outsays "The key for $1 is on this Mac's clipboard only, not your other devices'. Paste it into the chat page's settings as its API key, then press Return here and it is cleared. Do not let the browser save it as a password." "  ...its words"
  same "$(tail -n 2 "$W/out" | sed 's/ *$//')" $'Press Return when it is pasted.\nThe clipboard is cleared.' "  ...and after Return, that it is cleared"
  same "$(grep -cF -f "$W/keys" "$W/out")" 0 "  ...no key printed"
  same "$(grep -cF -f "$W/keys" "$STUB_LOG")" 0 "  ...no key in any stub's logged arguments or input"
}
copied ipad mac
copied mac ipad

refused() { # LABEL CODE SENTENCE -> the run since the mark: exit CODE, SENTENCE said, nothing on the clipboard, clipboard.js not run
  same "$RC" "$2" "$1: exit $2"
  outsays "$3" "  ...it says so"
  [ -e "$STUB_CLIP" ] && bad "  ...something was put on the clipboard" || ok "  ...nothing put on the clipboard"
  same "$(clipjs)" "" "  ...clipboard.js not run"
}
mark; ANSWERS=$'\n' auster key copy tv
refused "an unknown name" 1 "No device named tv has a key. \`auster status\` lists the devices."
mark; ANSWERS=$'\n' auster key copy ../keys/probe
refused "a name that is a path" 2 "That is not a name Auster gives a device"
mark; ANSWERS=$'\n' SSH_CONNECTION='10.0.0.9 50111 10.0.0.5 22' auster key copy ipad
refused "over SSH (SSH_CONNECTION)" 1 "Over SSH, the key would go on the clipboard of this Mac, with nobody at it, so no key was copied."
mark; ANSWERS=$'\n' SSH_TTY=/dev/ttys009 auster key copy ipad
refused "over SSH (SSH_TTY)" 1 "Over SSH, the key would go on the clipboard of this Mac, with nobody at it, so no key was copied."

mark; ANSWERS=$'\n' STUB_CLIP_FAIL=1 auster key copy ipad
same "$RC" 1 "a write that fails: exit 1"
outsays "This Mac's clipboard could not be written, so the key for ipad is not on it." "  ...it says so"
grep -qF "is on this Mac's clipboard only" "$W/out" && bad "  ...it claims the key is there" || ok "  ...never claiming the key is there"
same "$(clipjs | grep -c ' clear ')" 0 "  ...and nothing is cleared"

ANSWERS= auster key revoke mac
same "$RC" 0 "auster key revoke mac: exit 0"
mark; ANSWERS=$'\n' auster key copy mac
refused "a revoked name" 1 "No device named mac has a key. \`auster status\` lists the devices."
done_
