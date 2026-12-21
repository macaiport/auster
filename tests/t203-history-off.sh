# T203: off and on (docs/plans/history.md, sections 8 and 10), `auster history off` and `on` as the household runs
# them, against the committed front door and the stub engine, its sweep each second and a deleted document kept two:
# - Off: history/off is written; the state is `off` (`switched-off`), with no account or counter; every path but the
#   state's is refused 403 `switched-off`; `/`, the pinned engine's page (tests/fixtures/pages/), comes as the stub
#   engine sends it, byte for byte, without the script's line; history/ is left as it is, a kept document past its days
#   among it, and no history/page written.
# - On: history/off is gone, the state is `on` with the counter as it was, the documents are served byte for byte,
#   `/` comes with the script's line again, and the sweep goes on.
# Mutants: T203a (off deleting the files), T203b (off leaving the paths open), T203c (the sweep while off), T203d (the
# line put in while off).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
DOOR_MORE=(--history-test-limits days=2,tick=1)
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
mkdir "$DW/pagedir" && gzip -c -9 < "$TESTS/fixtures/pages/b12359.html" > "$DW/pagedir/index.html" &&
  printf '%s\n' "$DW/pagedir" > "$ER/pagedir"
root() { dc / -H "Authorization: Bearer $1" -H 'Accept-Encoding: gzip' -o "$DW/root" -w '%{http_code}'; }
LINE="<script src=\"/auster/v1/history.js?p=$HP_PAGE\"></script>"
A() { printf '%s' "${ANSWERS:-}" > "$DW/answers"; HOME="$DH" AU_TTY="$DW/answers" AU_SCREEN="$DW/screen" /bin/bash "$ROOT/common/auster" "$@" > "$DW/out" 2>&1; RC=$?; }
outsays() { if grep -qF -- "$1" "$DW/out"; then ok "$2"; else bad "$2: [$1] not in: $(head -c 2000 "$DW/out")"; fi; }
gone_file() { local n=0; while [ -e "$1" ]; do n=$((n + 1)); [ "$n" -le "${2:-60}" ] || return 1; sleep 0.1; done; }
snap() { (cd "$DDATA/history" && find . ! -name off | sort && find . -type f ! -name off | sort | xargs shasum); }
SAM=$(person Sam)
pair_to "$SAM" "$DW/j1"; C1=$CRED; confirm "$DEV" "$SAM"
H=$DDATA/history/$SAM
ONE=6a6a6a6a-1111-4111-8111-111111111111 TWO=6b6b6b6b-2222-4222-8222-222222222222
hdoc "$ONE" > "$DW/one"; hdoc "$TWO" > "$DW/two"
same "$(hput "$C1" c "$ONE" 0 "$DW/one"):$(hput "$C1" c "$TWO" 0 "$DW/two")" 200:200 "two conversations taken"
same "$(hreq "$C1" DELETE "c/$TWO")" 200 "one deleted, and kept"
before=$(snap)

A history off
same "$RC" 0 "auster history off"
same "$(sed -n '1p;s/^time	[0-9]*$/time/p' "$DDATA/history/off" 2> /dev/null | tr '\n' ' ')" "auster-record 1 time " "  ...writes history/off"
outsays "\`auster history on\` carries them again." "  ...saying how to undo it"
same "$(hreq "$C1" GET state)" 200 "the state"
same "$(ans state) $(ans code)" "off switched-off" "  ...off, switched-off"
[ -z "$(ans account)$(ans counter)" ] && ok "  ...with no account or counter" || bad "  ...account [$(ans account)] counter [$(ans counter)]"
for r in "GET changes?since=0" "GET c/$ONE" "DELETE c/$ONE" "GET g/$ONE"; do
  same "$(hreq "$C1" ${r% *} "${r#* }")" 403 "${r%% *} ${r#* }: refused"
  same "$(ans error.type)" switched-off "  ...switched-off"
done
same "$(hput "$C1" c "$ONE" 1 "$DW/one")" 403 "a PUT: refused"
same "$(root "$C1")" 200 "/ while off"
cmp -s "$DW/root" "$DW/pagedir/index.html" && ok "  ...the engine's page, byte for byte, without the script's line" ||
  bad "  ...not the engine's page: $(gunzip -c < "$DW/root" 2> /dev/null | grep -c 'auster/v1/history.js') lines name the script"
sleep 3
same "$(snap)" "$before" "after three sweeps, history/ is as it was, the kept document past its days with it"
A history off
same "$RC" 0 "auster history off again"
outsays "already" "  ...says it is already off"

A history on
same "$RC" 0 "auster history on"
[ ! -e "$DDATA/history/off" ] && ok "  ...history/off is gone" || bad "  ...history/off is left"
same "$(hreq "$C1" GET state)" 200 "the state"
same "$(ans state) $(ans counter)" "on 3" "  ...on, the counter as it was"
same "$(root "$C1")" 200 "/ once on"
same "$(gunzip -c < "$DW/root" | grep -cF "$LINE")" 1 "  ...with the script's line"
same "$(hreq "$C1" GET "c/$ONE")" 200 "the conversation is served"
cmp -s "$DW/hb" "$DW/one" && ok "  ...byte for byte" || bad "  ...it differs"
gone_file "$H/k/c-$(hash_of "$TWO")" && ok "and the sweep goes on: the kept document past its days is removed" ||
  bad "the kept document is still there"
A history on
same "$RC" 0 "auster history on again"
outsays "already carried" "  ...says it is already on"
done_
