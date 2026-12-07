# T125 (docs/plans/report.md, section 4): the arithmetic and the bands, each at its edges. The chip's name matched
# whole; the memory as the nearest size sold (a tie goes up), other below 6 GB and above 768 GB; the GPU limit rounded
# half up, unreadable at 0 and above the memory; the speed half up and at least 1, unchecked only for the string 0, and a
# probe's speed of 0 giving 1; sw_vers, pmset and df failing (STUB_CMD_DIR) give unreadable; tried at and past the end of
# the year 9999; the disk bands from STUB_DF_KB one below, at and one above each edge; the devices at 0, 1, 2, 3, 4, 7
# and 8; and the week of 2027-01-01, which is 2026-W53.
# Mutants: tests/mutants/T125a to T125e.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
cmd_install
export STUB_NOW=1795995000
is() { # KEY WANT LABEL -> the report's KEY is WANT; the report run first, and held to the field list
  report
  if [ "$RC" != 0 ]; then bad "$3: exit $RC: $(head -c 300 "$W/out")"; return; fi
  same "$(val "$1")" "$2" "$3"
}
mac_rec() { rec "$DATA/builds/mac" "auster-record 1" "gpu-mib	$1" "memory-bytes	$2" "macos	27.2.1" \
  "measured	2026-11-26T15:04:05Z" "router	0a:1b:2c:3d:4e:5f" "keep-awake	no"; }

for b in "Apple M5 Max" "Apple M1" "Apple M10" "Apple M3 Pro" "Apple M2 Ultra"; do STUB_CPU_BRAND=$b is chip "$b" "chip: $b"; done
for b in "Apple M0" "Apple M100" "Apple M5 Max (Virtual)" "Apple M5	Max" "Intel(R) Core(TM) i9"; do STUB_CPU_BRAND=$b is chip other "chip: [$b] gives other"; done
STUB_CPU_BRAND= is chip other "chip: no such name (an unknown oid) gives other"

G=1073741824
mac_rec 53084 17179869184; is memory 16 "memory: 16 GiB gives 16"
mac_rec 53084 17178820608; is memory 16 "memory: 1 MiB less than 16 GiB gives 16"
mac_rec 53084 38654705664; is memory 36 "memory: 36 GiB gives 36"
mac_rec 53084 $((17 * G)); is memory 18 "memory: 17 GiB, as near 16 as 18, goes up to 18"
mac_rec 1024 $((6 * G)); is memory 8 "memory: 6 GiB, the lowest not other, gives 8"
mac_rec 1024 $((6 * G - 1)); is memory other "memory: a byte under 6 GiB gives other"
mac_rec 1024 $((4 * G)); is memory other "memory: 4 GiB gives other"
mac_rec 53084 $((768 * G)); is memory 512 "memory: 768 GiB, the highest not other, gives 512"
mac_rec 53084 $((1024 * G)); is memory other "memory: 1 TiB gives other"
mac_rec 53084 68719476736; is gpu-limit 81 "gpu-limit: 53,084 MiB of 64 GiB gives 81"
mac_rec 32768 68719476736; is gpu-limit 50 "gpu-limit: exactly half gives 50"
mac_rec 655 68719476736; is gpu-limit 1 "gpu-limit: 655 MiB of 64 GiB (0.9995 %) rounds up to 1"
mac_rec 0 68719476736; is gpu-limit unreadable "gpu-limit: 0 gives unreadable"
mac_rec 70000 68719476736; is gpu-limit unreadable "gpu-limit: above the memory gives unreadable"
mac_rec 65536 68719476736; is gpu-limit 100 "gpu-limit: equal to the memory gives 100"
mac_rec 53084 0; is gpu-limit unreadable "gpu-limit: a memory of 0 gives unreadable"
mac_rec 53084 68719476736

for s in 0.4:1 0.0:1 0.5:1 1.5:2 36.49:36 36.5:37 36.999:37 0:unchecked 120:120; do
  speed_set "${s%%:*}"; is speed "${s#*:}" "speed: ${s%%:*} gives ${s#*:}"
done
speed_set 36.9
rec "$DATA/_update/engine" "auster-record 1" "probe	ok	0	1777777772" "failures	0" "address	-" "told-probe	-" "told-address	-" "told-fit	no"
is probe "ok 1" "probe: a speed of 0 gives 1, never unchecked"
rec "$DATA/_update/engine" "auster-record 1" "probe	slow	12.5	1777777772" "failures	0" "address	-" "told-probe	-" "told-address	-" "told-fit	no"
is probe "slow 13" "probe: 12.5 rounds half up to 13"
rec "$DATA/_update/engine" "auster-record 1" "probe	down	-	1777777772" "failures	0" "address	-" "told-probe	-" "told-address	-" "told-fit	no"
is probe down "probe: no speed gives the result alone"
rec "$DATA/_update/engine" "auster-record 1" "probe	-	-	-" "failures	0" "address	-" "told-probe	-" "told-address	-" "told-fit	no"
is probe none "probe: a result of - gives none"

printf -- '-productVersion\t1\t\n' > "$STUB_CMD_DIR/sw_vers"; is macos unreadable "sw_vers failing: macos unreadable"
printf -- '-productVersion\t0\t27.2.1 (a)\n' > "$STUB_CMD_DIR/sw_vers"; is macos unreadable "sw_vers answering what is no version: unreadable"
rm -f "$STUB_CMD_DIR/sw_vers"
printf -- '-g batt\t1\t\n-g\t1\t\n' > "$STUB_CMD_DIR/pmset"
is mac unreadable "pmset failing: mac unreadable"; same "$(val sleep)" unreadable "  ...and sleep unreadable"
rm -f "$STUB_CMD_DIR/pmset"
STUB_BATTERY=1 is mac laptop "a Mac with an internal battery: laptop"
is mac desktop "without one: desktop"
STUB_PMSET_SLEEP=0 is sleep never "sleep 0: never"
STUB_PMSET_SLEEP=10 is sleep allowed "sleep 10: allowed"
printf -- '-k %s\t1\t\n' "$DATA" > "$STUB_CMD_DIR/df"; is disk-free unreadable "df failing: disk-free unreadable"
printf -- '-k %s\t0\tFilesystem 1024-blocks Used Available Capacity Mounted on\n' "$DATA" > "$STUB_CMD_DIR/df"
is disk-free unreadable "df giving its header alone: unreadable"
rm -f "$STUB_CMD_DIR/df"

rec "$DATA/_update/tried" "auster-record 1	253402300799"; is last-check 9999-W52 "tried at the end of the year 9999: 9999-W52"
rec "$DATA/_update/tried" "auster-record 1	253402300800"; is last-check unreadable "tried a second later: unreadable"
rec "$DATA/_update/tried" "auster-record 1	0"; is last-check 1970-W01 "tried at 0: 1970-W01"

for e in 48828125:'under 50 GB':'50 to 99 GB' 97656250:'50 to 99 GB':'100 to 249 GB' 244140625:'100 to 249 GB':'250 GB or more'; do
  k=${e%%:*} lo=${e#*:}; lo=${lo%%:*} hi=${e##*:}
  STUB_DF_KB=$((k - 1)) is disk-free "$lo" "disk-free: $((k - 1)) KiB, a KiB under the edge: $lo"
  STUB_DF_KB=$k is disk-free "$hi" "disk-free: $k KiB, at the edge: $hi"
  STUB_DF_KB=$((k + 1)) is disk-free "$hi" "disk-free: $((k + 1)) KiB, over the edge: $hi"
done
STUB_DF_KB=0 is disk-free "under 50 GB" "disk-free: 0 KiB: under 50 GB"

for d in 0:0 1:1 2:'2 to 3' 3:'2 to 3' 4:'4 to 7' 7:'4 to 7' 8:'8 or more' 9:'8 or more'; do
  devices_n "${d%%:*}"; is devices "${d#*:}" "devices: ${d%%:*} gives ${d#*:}"
done

STUB_NOW=1798804800 is week 2026-W53 "the week of 2027-01-01: 2026-W53, by the ISO year"
done_
