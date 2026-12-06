# T159, the record builds/network through T6's table (docs/plans/home-network.md, 2.2; tests/records-helpers.sh),
# for its three readers: common/auster's au_network_read, the engine job's network_any and the check job's. Its good
# form reads as `any` in each. A link, a folder, a record beyond its bound, a line more, a field more, and
# `a[$(touch f)]` in either field read as absent in each, and `f` is never made; so do this record's own rows: the
# value `Any`, no newline at its end, `auster-record 0`, an empty file, and `auster-record 2` (a newer format, which
# no reader rewrites). Then on an installed Mac, for each of those rows: the engine job behind another router says
# not-home, and `auster status` holds no line of the setting; and with the good record the engine job starts there,
# and status says 3.7's line.
# Mutants: tests/mutants/T159a (the engine job reads any record as `any`), T159b (the same in the check job), T159k
# (au_network_read without au_nl_end: red at the row with no final newline).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/records-helpers.sh"
records_env
p=$(path_of network)
READERS=$(readers_of network)
same "$READERS" "auster.network engine.network check.network" "the record has three readers"
own() { # ROW FILE -> FILE as one of this record's own rows
  rm -rf "$2"
  case "$1" in
    value-Any) printf 'auster-record 1\tAny\n' ;;
    no-newline) printf 'auster-record 1\tany' ;;
    format-0) printf 'auster-record 0\tany\n' ;;
    empty) : ;;
    format-2) printf 'auster-record 2\tany\n' ;;
  esac > "$2"
}
OWN="value-Any no-newline format-0 empty format-2"

for r in $READERS; do
  good network "$p"
  same "$(read_with "$r" "$p")" ok "network, $r: its good form reads as any"
done
for c in $(cases_of network); do
  make_case network "$c" "$p"
  for r in $READERS; do same "$(read_with "$r" "$p")" absent "network, $c, $r: absent"; done
  rm -rf "$p"
  [ -e "$RUN/f" ] && { bad "network, $c: f was made"; rm -f "$RUN/f"; }
done
[ -e "$RUN/f" ] && bad "f exists" || ok "f was never made"
for c in $OWN; do
  own "$c" "$p"; was=$(shasum -a 256 < "$p")
  for r in $READERS; do same "$(read_with "$r" "$p")" absent "network, $c, $r: absent"; done
  same "$(shasum -a 256 < "$p")" "$was" "network, $c: left as it was"
done
rm -f "$p"
for r in $READERS; do same "$(read_with "$r" "$p")" absent "no record at all, $r: absent"; done
cd "$W" || exit 1

# --- on an installed Mac: what each row does
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
N="$DATA/builds/network"
ELSE=(STUB_NET_ADDR=192.168.7.20 STUB_NET_GATEWAY=192.168.7.1 STUB_NET_ROUTER_MAC=0:0:5e:0:53:99)
S37="The server is set to answer on other Wi-Fi and wired networks this Mac joins too, not only at home, for the devices already paired there; pairing waits for home. \`auster network --home\` goes back to the home network alone."
good network "$N"
engine_job "${ELSE[@]}"; engine_wait
same "$EJ_CODE" starting "the good record: the engine job starts behind another router"
engine_job_end
auster status < /dev/null
same "$(grep -c -xF -- "$S37" "$W/out" | tr -d ' ')" 1 "  ...and status says 3.7's line"
D=$DATA   # make_case's good copy for a link goes to $W/elsewhere
for c in link folder big line field value-Any no-newline format-0 empty format-2; do
  case "$c" in value-Any|no-newline|format-0|empty|format-2) own "$c" "$N" ;; *) make_case network "$c" "$N" ;; esac
  engine_job "${ELSE[@]}"; engine_wait
  same "$EJ_CODE" not-home "$c: the engine job behind another router says not-home"
  engine_job_end
  check_job "${ELSE[@]}"
  same "$(probe_field address)" - "  ...the check job finds no address there"
  auster status < /dev/null
  same "$(grep -c -F -e "$S37" -e 'is set to answer on other' "$W/out" | tr -d ' ')" 0 "  ...and status holds no line of the setting"
  rm -rf "$N"
done
done_
