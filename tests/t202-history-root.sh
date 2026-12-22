# T202: the data root (docs/plans/history.md, sections 6, 7 item 6, and 8), the store's clauses that bash holds, after
# an install, with what the program and `auster account add` leave in history/ planted in the one the install made:
# - Time Machine (HD5): the install makes history/, and no tmutil call names it, or the data root that holds it, so it
#   is in the backup (each update's calls are T204's).
# - `au_root_check` refuses a `history` that is not a folder of this account's, and an account's folder in it that
#   another may write: `auster account add` and `auster status` refuse, naming the path, with nothing changed.
# - history/id, history/off, an account's name and back, a seen file, a mark, and a name under history/restored/, each
#   of record format 2, stop `auster account add` with `au_newer_records`' words, with nothing changed.
# - `auster report` holds no id, name or text of a conversation, and no label of an account's history.
# - `auster remove` lists history and its question tells of everyone's conversations; answered no, all is kept.
# - From step 4, `au_root_check` refuses a door/moves and a door/pins that is not a folder (a file in its place), and a
#   door/pins file and a door/confirmed file of record format 2 stop `auster account add` with the same words.
# (The log's clauses are t202-history-log.sh.)
# Mutants: T202a (`history` left out of the list's message), T202f (history's records left off au_newer_records' list),
# T202h (door/'s five left out of the list's message), T202i (door/'s records left off au_newer_records' list), T202j
# (history/ left out of Time Machine when it is made).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
install_env
cmd_hook
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the install ends with exit 0"
HI=$DATA/history A1=asentinelzqzq DV=dsentinelzqzq
[ -d "$HI" ] && ok "the install makes history/" || bad "the install made no history/"
tm_named() { grep '^tmutil' "$STUB_LOG" | while IFS= read -r l; do case "$l" in *"$HI"*|*" $DATA "*|*" $DATA") echo "$l" ;; esac; done; }
[ -n "$(grep '^tmutil' "$STUB_LOG")" ] && same "$(tm_named)" "" \
  "  ...and no tmutil call names it, or the data root that holds it: history/ is in Time Machine's backup (HD5)" || bad "  ...no tmutil call logged"
CID=7a7a7a7a-1111-4111-8111-sentinelzqzq WORDS="ZQ soup sentinel words" LABEL="ZQ History Sentinel"
rec() { local f=$1; shift; printf '%s\n' "$@" > "$f" && chmod 600 "$f"; }   # FILE LINE... -> a record planted
NAME=$(printf '%s' "$CID" | shasum -a 256 | cut -c1-64)
mkdir -m 700 "$HI/$A1" "$HI/$A1/c" "$HI/$A1/g" "$HI/$A1/x" "$HI/$A1/k" "$HI/$A1/seen" "$HI/restored" "$HI/restored/$A1"
rec "$HI/id" 'auster-record 1' 'id	hsentinelzqzq'
rec "$HI/$A1/name" 'auster-record 1' "label	$LABEL"
rec "$HI/restored/$A1/name" 'auster-record 1' "label	$LABEL"
rec "$HI/$A1/seen/$DV" 'auster-record 1' 'day	2026-12-20'
rec "$HI/$A1/back" 'auster-record 1' 'time	1797100000'
rec "$HI/off" 'auster-record 1' 'time	1797100000'
rec "$HI/$A1/x/g-$NAME" 'auster-record 1' 'kind	g' "name	$NAME" 'number	2' 'time	1797100000'
printf 'auster-history 1\nid\t%s\tnumber\t1\tdevice\t%s\ttime\t1797100000\tpage\t%064d\tdbversion\t20\n{"conv":{"id":"%s","name":"%s"},"messages":[]}' \
  "$CID" "$DV" 0 "$CID" "$WORDS" > "$HI/$A1/c/$NAME"
chmod 600 "$HI/$A1/c/$NAME"
data() { snapshot "$DATA" | awk -F'\t' -v OFS='\t' '$3 ~ /^logs\// { $2 = "-" } { print }'; }

# --- ownership
refused() { # LABEL PATH-WORDS -> `auster account add` and `auster status` refuse, naming the path, with nothing changed
  local d0
  d0=$(data)
  auster account add Studio
  [ "$RC" != 0 ] && ok "$1: \`auster account add\` refuses (exit $RC)" || bad "$1: \`auster account add\` ran"
  outsays "$2" "  ...naming it"
  same "$(data)" "$d0" "  ...with nothing changed"
  auster status
  [ "$RC" != 0 ] && ok "  ...and \`auster status\` refuses (exit $RC)" || bad "  ...\`auster status\` ran"
  outsays "$2" "  ...naming it too"
}
mv "$HI" "$W/history.d"; printf 'x\n' > "$HI"
refused "a history that is a file" "$HI must be a folder that only tester owns and can write; nothing was changed."
rm "$HI"; mv "$W/history.d" "$HI"
chmod 770 "$HI/$A1/k"
refused "an account's k/ writable by the group" "$HI/$A1/k must be a folder that only tester owns and can write"
chmod 700 "$HI/$A1/k"
for s in moves pins; do
  mv "$DATA/door/$s" "$W/door-$s.d"; printf 'x\n' > "$DATA/door/$s"
  refused "a door/$s that is a file" "$DATA/door/$s must be a folder that only tester owns and can write; nothing was changed."
  rm "$DATA/door/$s"; mv "$W/door-$s.d" "$DATA/door/$s"
done
auster account add Studio
same "$RC" 0 "with history/ as the program leaves it, \`auster account add\` runs"
ANSWERS=$'yes\n' auster account remove Studio
same "$RC" 0 "  ...and \`auster account remove\`"

# --- the newer-format rule
newer() { # PATH -> PATH under the data root in format 2 stops `auster account add`, with nothing changed
  local f=$DATA/$1 d0
  cp -p "$f" "$W/kept"
  { printf 'auster-record 2\n'; tail -n +2 "$W/kept"; } > "$f"
  d0=$(data)
  auster account add Studio
  [ "$RC" != 0 ] && ok "$1 in format 2: \`auster account add\` refuses (exit $RC)" || bad "$1 in format 2: \`auster account add\` ran"
  outsays "$f was written by a newer version of Auster, so this one leaves it as it is." "  ...naming it"
  outsays "Paste the installer line from the guide to update, or remove Auster with:" "  ...saying how to update or remove"
  same "$(data)" "$d0" "  ...with nothing changed"
  cp -p "$W/kept" "$f"
}
for p in id off "$A1/name" "$A1/back" "$A1/seen/$DV" "$A1/x/g-$NAME" "restored/$A1/name"; do newer "history/$p"; done
rec "$DATA/door/pins/$DV" 'auster-record 1' 'pin	4719'
rec "$DATA/door/confirmed/$DV" 'auster-record 1' "account	$A1"
for p in pins confirmed; do newer "door/$p/$DV"; done
rm "$DATA/door/pins/$DV" "$DATA/door/confirmed/$DV"

# --- the report
report
same "$RC" 0 "auster report with a history planted: exit 0"
for s in "$CID" "$NAME" "$WORDS" "$LABEL" "$A1" "$DV" hsentinelzqzq; do
  grep -qF -- "$s" "$W/out" "$W/err" "$H/auster-report.txt" && bad "the report holds [$s]" || ok "the report holds no [$s]"
done

# --- remove
ANSWERS=$'yes\nno\n' auster remove
same "$RC" 0 "auster remove, answered no at the files"
grep -qE '^  history +' "$W/out" && ok "  ...it lists history" || bad "  ...history is not listed: $(cat "$W/out")"
outsays "Delete all of it, the models and everyone's conversations kept on this Mac included?" "  ...and its question tells of everyone's conversations"
[ -f "$HI/$A1/c/$NAME" ] && ok "  ...and the conversation is kept" || bad "  ...the conversation is gone"
done_
