# T187: the records under door/ (docs/plans/front-door.md, sections 9a and 15: Records), held to the rules T6 and T95
# hold the rest of the data root to. After an install:
# - Every file under door/ opens with `auster-record 1` and is mode 0600, but those section 9a exempts, as D3.1
#   exempts what the engine reads: engine.keys, probe and the PEM files of tls/, which carry no such line.
# - Ownership: door/devices writable by the group, door/tls by everyone, and a link to a folder in door/seen each stop
#   `auster account add` and `auster status`, naming the path, with nothing changed.
# - The newer-format rule: door/start, door/ports, an account's, a name's, a device's, a code's, a session's and a seen
#   record, each in `auster-record 2`, stop `auster account add`, which says how to update or remove, with nothing
#   changed; `auster status` names the record.
# - A device's record in `auster-record 2` beside one in format 1: `auster status` lists the first and not the second.
# door/bound, the program's record of the ports it bound and of its announcement, is a record too, but it is made anew at
# each start and nothing is written by it, so the newer-format rule passes over it.
# Mutants: tests/mutants/T187a (the format number not compared by au_rec_read), T187b (door/ left out of
# au_newer_records).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
install_env
cmd_hook
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "the install ends with exit 0"
D=$DATA/door
hh=$(grep -lx 'kind	household' "$D"/accounts/a* 2>/dev/null | head -n 1); hh=${hh##*/}
[ -n "$hh" ] && ok "the household's account is there" || bad "no household account in door/accounts"
rec() { local f=$1; shift; printf '%s\n' "$@" > "$f" && chmod 600 "$f"; }   # FILE LINE... -> a record planted
rec "$D/devices/$(printf '%064x' 1)" 'auster-record 1' 'id	daaaaaaaaaaab' "account	$hh" 'kind	iPad' 'paired	2026-12-01' 'probe	0' 'reach	network'
rec "$D/names/daaaaaaaaaaab" 'auster-record 1' 'label	Kitchen iPad'
rec "$D/seen/daaaaaaaaaaab" 'auster-record 1' 'day	2026-12-04'
rec "$D/codes/$(printf '%064x' 2)" 'auster-record 1' "account	$hh" 'label	Hall' 'session	-' "end	$(( $(date +%s) + 300 ))"
rec "$D/sessions/AAAAAAAAAAA" 'auster-record 1' "pid	$$" "time	$(date +%s)"

# --- the record line, and the files exempt from it
exempt=' engine.keys probe tls/root.crt tls/ca.crt tls/ca.key tls/server.crt tls/server.key '
n=0
while IFS= read -r f; do
  p=${f#"$D"/}; n=$((n + 1))
  case "$exempt" in
    *" $p "*) [ "$(head -c 13 "$f")" = 'auster-record' ] && bad "door/$p, exempt, opens with a record line" ;;
    *) [ "$(head -n 1 "$f")" = 'auster-record 1' ] || bad "door/$p does not open with auster-record 1: [$(head -n 1 "$f")]"
       same "$(stat -f %Lp "$f")" 600 "door/$p: mode 0600" ;;
  esac
done < <(find "$D" -type f ! -name '.*' | sort)
[ "$n" -ge 14 ] && ok "every file under door/ ($n) opens with auster-record 1 but the exempt ones" || bad "only $n files under door/"
for p in tls/root.crt tls/ca.crt tls/server.crt; do
  same "$(head -n 1 "$D/$p")" '-----BEGIN CERTIFICATE-----' "door/$p is PEM, with no record line"
done
for p in engine.keys probe; do
  grep -q 'auster-record' "$D/$p" && bad "door/$p holds a record line" || ok "door/$p holds no record line"
done

# --- ownership
data() { snapshot "$DATA" | awk -F'\t' -v OFS='\t' '$3 ~ /^logs\// { $2 = "-" } { print }'; }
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
chmod 770 "$D/devices"
refused "door/devices writable by the group" "$D/devices must be a folder that only tester owns and can write"
chmod 700 "$D/devices"
chmod 777 "$D/tls"
refused "door/tls writable by everyone" "$D/tls must be a folder that only tester owns and can write"
chmod 700 "$D/tls"
mkdir "$W/elsewhere"; ln -s "$W/elsewhere" "$D/seen/dbbbbbbbbbbbb"
refused "a link to a folder in door/seen" "$D/seen/dbbbbbbbbbbbb must be a folder that only tester owns and can write, and no link in the data root may lead to a folder"
rm "$D/seen/dbbbbbbbbbbbb"

# --- the newer-format rule
auster account add Studio
same "$RC" 0 "with door/ as the install left it, \`auster account add\` runs"
ANSWERS=$'yes\n' auster account remove Studio
newer() { # PATH -> door/PATH in format 2 stops `auster account add`, and `auster status` names it
  local f=$D/$1 d0
  cp -p "$f" "$W/kept"
  { printf 'auster-record 2\n'; tail -n +2 "$W/kept"; } > "$f"
  d0=$(data)
  auster account add Studio
  [ "$RC" != 0 ] && ok "door/$1 in format 2: \`auster account add\` refuses (exit $RC)" || bad "door/$1 in format 2: \`auster account add\` ran"
  outsays "$f was written by a newer version of Auster, so this one leaves it as it is." "  ...naming it"
  outsays "Paste the installer line from the guide to update, or remove Auster with:" "  ...saying how to update or remove"
  same "$(data)" "$d0" "  ...with nothing changed"
  auster status
  outsays "door/$1 was written by a newer version of Auster, which this one does not read." "  ...and \`auster status\` names it"
  cp -p "$W/kept" "$f"
}
for p in name start ports "accounts/$hh" names/daaaaaaaaaaab "devices/$(printf '%064x' 1)" "codes/$(printf '%064x' 2)" \
  sessions/AAAAAAAAAAA seen/daaaaaaaaaaab; do
  newer "$p"
done

# --- a device's record of a newer format is not read as this version's
rec "$D/devices/$(printf '%064x' 3)" 'auster-record 2' 'id	dcccccccccccc' "account	$hh" 'kind	iPhone' 'paired	2026-12-02' 'probe	0' 'reach	network'
rec "$D/names/dcccccccccccc" 'auster-record 1' 'label	Hall iPhone'
auster status
outsays "Kitchen iPad: iPad, paired 2026-12-01, last used 2026-12-04" "status lists the device whose record is format 1"
grep -q 'Hall iPhone' "$W/out" && bad "status lists the device whose record is format 2: $(grep 'Hall iPhone' "$W/out")" ||
  ok "  ...and not the one whose record is format 2"
done_
