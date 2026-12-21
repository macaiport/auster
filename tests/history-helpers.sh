# Sourced by the tests of a person's history kept on the Mac (docs/plans/history.md, section 8), after
# tests/door-helpers.sh: the committed front door against the stub engine, the test client with /usr/bin/curl.
# door_fixture makes door/'s five new folders, as the install and the update do from step 4; until step 7 of the plan's
# section 9 makes them, the tests make history/, history/id and each person's folders themselves.
#
#   history_fixture          history/ and history/id ($HID), on door_fixture's data root
#   history_folders ACCOUNT  history/<account>/ and its five folders, as `auster account add` makes them
#   person LABEL             a person's account (door_account) with its history folders; prints its id
#   pair_to ACCOUNT JAR      a device paired with a code of `auster pair` for ACCOUNT: its credential in CRED, its
#                            id in DEV, the number in the pairing's answer in PIN (empty for none); the front door's
#                            limit (ten pairings at once, then one each six seconds) waited out
#   confirm DEVICE ACCOUNT   door/confirmed/<device>, as `auster pair` writes it once the number is typed
#   decline DEVICE           door/declined/<device>
#   hreq CRED METHOD PATH [CURL ARGS]   a history request by Bearer; prints the status, the body in $DW/hb, the
#                            headers in $DW/hh
#   hput CRED KIND ID BASE FILE   a PUT of FILE as a document, with the three headers; prints the status
#   hdoc ID [WORDS]          the shared fixture's conversation (tests/fixtures/history/) with ID in place of its id,
#                            and WORDS in place of its answer when given
#   hgroup ID                the shared fixture's group with ID in place of its id
#   ans KEY                  a key's value from $DW/hb's JSON (perl), KEY's parts joined by dots
HP_PAGE=$(shasum -a 256 < "$TESTS/fixtures/pages/b12359.html" | cut -c1-64)   # the pinned engine's page, on door/history-pages
HF="$TESTS/fixtures/history"
HF_CONV=be2409ff-cb77-4d9c-8a1c-18fcddd4d872 HF_GROUP=486da8c5-b610-4d84-a2f3-41d20372c7b4
HF_ANSWER='Leeks, a potato, stock and a little butter.'

history_fixture() {
  mkdir -m 700 "$DDATA/history" || return 1
  HID=$("$ROOT/tools/mint-id" h) && rec "$DDATA/history/id" id "$HID"
}

history_folders() {
  local s
  mkdir -m 700 "$DDATA/history/$1" || return 1
  for s in c g x k seen; do mkdir -m 700 "$DDATA/history/$1/$s" || return 1; done
}

person() { local id; id=$(door_account "$1") && history_folders "$id" && echo "$id"; }

pair_to() {
  local c out i; c=$(door_code "$1" - "$(door_session)")
  CRED= DEV= PIN=
  for i in 1 2 3 4 5 6 7 8; do
    out=$(dc_pair "$c" "$2")
    [ "$out" = 429 ] || break
    sleep 2
  done
  [ "$out" = 200 ] || return 1
  PIN=$(sed -n 's/.*"pin":"\([0-9]*\)".*/\1/p' "$2.answer")
  CRED=$(dc_cred "$2")
  DEV=$(sed -n 's/^id	//p' "$DOOR/devices/$(hash_of "$CRED")")
}

confirm() { rec "$DOOR/confirmed/$1" account "$2"; }
decline() { rec "$DOOR/declined/$1" time "$(date +%s)"; }

hreq() {
  local cred=$1 m=$2 p=$3; shift 3
  dc "/auster/v1/history/$p" -X "$m" -H "Authorization: Bearer $cred" -o "$DW/hb" -D "$DW/hh" -w '%{http_code}' "$@"
}

hput() {
  hreq "$1" PUT "$2/$3" -H 'Content-Type: application/json' -H "Auster-History-Base: $4" \
    -H "Auster-History-Page: $HP_PAGE" -H 'Auster-History-Db: 20' --data-binary "@$5"
}

hdoc() {
  /usr/bin/perl -pe 'BEGIN { ($from, $to, $was, $words) = splice @ARGV, 0, 4 } s/\Q$from\E/$to/g; s/\Q$was\E/$words/ if $words ne ""' \
    "$HF_CONV" "$1" "$HF_ANSWER" "${2:-}" "$HF/conversation.json"
}

hgroup() { /usr/bin/perl -pe 'BEGIN { ($from, $to) = splice @ARGV, 0, 2 } s/\Q$from\E/$to/g' "$HF_GROUP" "$1" "$HF/group.json"; }

ans() {
  /usr/bin/perl -MJSON::PP -e 'local $/; open my $f, "<", $ARGV[0] or exit; my $j = eval { decode_json(<$f>) } or exit;
    for my $k (split /\./, $ARGV[1]) { $j = ref $j eq "HASH" ? $j->{$k} : ref $j eq "ARRAY" ? $j->[$k] : undef }
    print ref $j ? JSON::PP->new->canonical->encode($j) : JSON::PP::is_bool($j) ? ($j ? "true" : "false") : $j // ""' "$DW/hb" "$1"; }
