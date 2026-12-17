# T159, the installer's half (docs/plans/home-network.md, 3.5): a first install's path on a Mac whose data root holds
# builds/network (its `serving` gone, a repair) says in its question that the server also answers on other networks,
# and not that it listens nowhere else; the question answered no, the record is as it was. With no record, and with
# one that does not read as `any`, the question's line is the home rule's.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
mkdir -m 700 "$DATA" "$DATA/builds"
: > "$DATA/.auster-data-root"
N="$DATA/builds/network"
ANY="whose router is 00:00:5e:00:53:01. The server is also set to answer on other Wi-Fi and wired networks this Mac joins, for the devices already paired there; pairing waits for home (\`auster network --home\` ends that)."
HOME_LINE="whose router is 00:00:5e:00:53:01. It listens nowhere else: not on another network, and not on a VPN this Mac uses."

printf 'auster-record 1\tany\n' > "$N"; chmod 600 "$N"; was=$(shasum -a 256 < "$N")
run_install $'no\nno\n' "$IR"
says "Install for 4 people? Type yes, another number of people (1 to 4), or no:" "the record there: the install came to its question"
says "  Address     an https:// address of Auster's own on the home network, at a port of its own" "  ...with the home address"
says "              $ANY" "  ...and the line that says it also answers on other networks"
grep -qF 'It listens nowhere else' "$W/out" && bad "  ...yet it says it listens nowhere else" || ok "  ...and not that it listens nowhere else"
same "$(shasum -a 256 < "$N" 2>/dev/null)" "$was" "  ...the question answered no: the record is as it was"

printf 'auster-record 1\tAny\n' > "$N"
run_install $'no\nno\n' "$IR"
says "              $HOME_LINE" "a record that does not read as any: the home rule's line"
grep -qF -e '--any' -e '--home' -e 'also set to answer' "$W/out" && bad "  ...yet the setting is named" || ok "  ...and the setting is named nowhere"
rm -f "$N"
run_install $'no\nno\n' "$IR"
says "              $HOME_LINE" "no record: the home rule's line"
done_
