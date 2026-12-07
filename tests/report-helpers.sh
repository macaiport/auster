# Sourced by the report's tests (T121 to T128; docs/plans/report.md, section 8) after lib.sh, helpers.sh,
# install-helpers.sh, job-helpers.sh and command-helpers.sh. The report's keys and the patterns of their values are
# read from docs/report-fields.tsv, never restated in a test:
#   report [ARG...]      `auster report` as the household runs it (HOME=$H, the stubs first on PATH): standard output in
#                        $W/out, standard error in $W/err, the exit code in RC; STUB_LOG emptied first
#   rep FILE             the report FILE holds: its lines up to the first empty one
#   val KEY [N]          the value of the Nth line (1 by default) of KEY in the report of $W/out
#   conforms FILE LABEL  ok when the report FILE holds is docs/report-fields.tsv's Mac block, every key in its order, then
#                        recipe blocks, each every key in its order, and each value matches its key's pattern whole;
#                        CONFORM_WHY says why not
#   records_add          kept/, failed/ and hold of tests/fixtures/records/two/'s recipe A copied into the installed
#                        recipe's folder ($IR), with the modes Auster gives them (records_fixture)
#   WORDS                the words of section 3, rule 6, after the blank line; NOTW, rule 8's, with its reason
#   rec FILE LINE...     FILE written with those lines, each ended by a newline, mode 0600 (a record planted)
#   devices_n N          the devices made N exactly: every device's record but Auster's own probe removed, then N made,
#                        of the household account, with fixed ids, as the program writes them at pairing
FIELDS="$ROOT/docs/report-fields.tsv"
# the field list first, with its own message, so that a red from a missing file is never read as a mutant's
[ -f "$FIELDS" ] || { bad "docs/report-fields.tsv is missing, so the report cannot be checked against it"; done_; }
WORDS="Nothing was sent. The report above is in the file auster-report.txt in your home folder (in Finder: Go, Home). If you want to share it with the Auster project, read it first, then email that file to reports@auster.build. It holds only the lines above."
MK=() MP=() RK=() RP=()
while IFS=$'\t' read -r b k p; do
  case "$b" in mac) MK+=("$k"); MP+=("$p") ;; recipe) RK+=("$k"); RP+=("$p") ;; esac
done < "$FIELDS"

report() {
  : > "$STUB_LOG"
  HOME="$H" AU_TTY=/dev/null /bin/bash "$DATA/bin/auster" report "$@" > "$W/out" 2> "$W/err"
  RC=$?
}

rep() { awk '$0 == "" { exit } { print }' "$1"; }

val() { rep "$W/out" | awk -F'\t' -v k="$1" -v n="${2:-1}" '$1 == k && ++c == n { print substr($0, length(k) + 2); exit }'; }

conforms() {
  local lines=() l i=0 j n
  CONFORM_WHY=
  while IFS= read -r l; do lines+=("$l"); done < <(rep "$1")
  n=${#lines[@]}
  for ((j = 0; j < ${#MK[@]}; j++, i++)); do
    [ "$i" -lt "$n" ] || { CONFORM_WHY="the Mac's block ends before ${MK[$j]}"; break; }
    [ "${lines[$i]%%$'\t'*}" = "${MK[$j]}" ] || { CONFORM_WHY="line $((i + 1)) is [${lines[$i]}], not ${MK[$j]}"; break; }
    [[ ${lines[$i]#*$'\t'} =~ ${MP[$j]} ]] || { CONFORM_WHY="${MK[$j]}'s value [${lines[$i]#*$'\t'}] does not match"; break; }
  done
  while [ -z "$CONFORM_WHY" ] && [ "$i" -lt "$n" ]; do
    for ((j = 0; j < ${#RK[@]}; j++, i++)); do
      [ "$i" -lt "$n" ] || { CONFORM_WHY="a recipe's block ends before ${RK[$j]}"; break; }
      [ "${lines[$i]%%$'\t'*}" = "${RK[$j]}" ] || { CONFORM_WHY="line $((i + 1)) is [${lines[$i]}], not ${RK[$j]}"; break; }
      [[ ${lines[$i]#*$'\t'} =~ ${RP[$j]} ]] || { CONFORM_WHY="${RK[$j]}'s value [${lines[$i]#*$'\t'}] does not match"; break; }
    done
  done
  if [ -z "$CONFORM_WHY" ]; then ok "$2"; else bad "$2: $CONFORM_WHY"; fi
}

records_add() {
  local src="$TESTS/fixtures/records/two/builds/rapdsanqlj2eu" d="$DATA/builds/$IR"
  mkdir -p "$d/kept" "$d/failed"
  cp "$src"/kept/* "$d/kept/" && cp "$src"/failed/* "$d/failed/" && cp "$src/hold" "$d/hold" || return 1
  chmod 600 "$d"/kept/* "$d"/failed/* "$d/hold"; chmod 700 "$d/kept" "$d/failed"
}

notw() { printf 'Nothing was sent, and the report could not be written to the file auster-report.txt in your home folder: %s. If you want to share it with the Auster project, copy the lines above into an email to reports@auster.build.' "$1"; }

rec() {
  local f=$1; shift
  printf '%s\n' "$@" > "$f" && chmod 600 "$f"
}

devices_n() {
  local i hh f ids=(daaaaaaaaaaab daaaaaaaaaaac daaaaaaaaaaad daaaaaaaaaaae daaaaaaaaaaaf daaaaaaaaaaag daaaaaaaaaaah daaaaaaaaaaai daaaaaaaaaaaj)
  hh=$(grep -lx 'kind	household' "$DATA"/door/accounts/a* | head -n 1); hh=${hh##*/}
  for f in "$DATA"/door/devices/*; do grep -qx 'probe	1' "$f" || rm -f "$f"; done
  for ((i = 0; i < $1; i++)); do
    rec "$DATA/door/devices/$(printf '%064x' "$((i + 1))")" 'auster-record 1' "id	${ids[$i]}" "account	$hh" 'kind	iPad' \
      'paired	2026-12-01' 'probe	0' 'reach	network'
    rec "$DATA/door/names/${ids[$i]}" 'auster-record 1' "label	device $i"
  done
}
