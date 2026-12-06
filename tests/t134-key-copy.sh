# T134 (docs/plans/app.md, section 6; docs/plans/front-door.md, section 7): `auster key copy` went with the front door;
# a browser on this Mac now pairs through `auster open` and the loopback listener (T131). What stays of it:
# jobs/clipboard.js is still one of Auster's programs, byte for byte the tree's, so that a rollback to v0.1.3 finds
# each program v0.1.3 had (common/driver.sh, AU_PROGRAMS), and its source still asks for the host-only pasteboard and
# marks what it writes concealed and transient. `auster key copy ipad`, ipad paired, is refused as a command Auster no
# longer has (exit 2, the usage): clipboard.js is not run, nothing reaches the clipboard, and no credential is printed.
# Mutants: tests/mutants/T134e (no host-only option, in clipboard.js's source), T134g (clipboard.js dropped from
# Auster's programs).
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
  grep -qF "\"$t\"" "$ROOT/common/clipboard.js" && ok "  ...and marks what it writes $t" || bad "  ...no $t"
done

C=$(cred_of ipad)
N=$(wc -l < "$STUB_LOG"); rm -f "$STUB_CLIP"
ANSWERS=$'\n' auster key copy ipad
same "$RC" 2 "auster key copy ipad: exit 2, a command Auster no longer has"
grep -q '^usage: auster ' "$W/out" && ok "  ...the usage said" || bad "  ...said: $(head -n 3 "$W/out")"
grep -qF 'key copy' "$W/out" && bad "  ...the usage still names key copy" || ok "  ...which names no key copy"
same "$(tail -n +$((N + 1)) "$STUB_LOG" | grep -cF 'clipboard.js' | tr -d ' ')" 0 "  ...clipboard.js not run"
[ -e "$STUB_CLIP" ] && bad "  ...something was put on the clipboard" || ok "  ...nothing put on the clipboard"
grep -qF "$C" "$W/out" && bad "  ...ipad's credential printed" || ok "  ...no credential printed"
done_
