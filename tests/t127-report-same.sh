# T127 (docs/plans/report.md, section 5): no id made to join reports. Two Macs with the same figures and every private
# value different give byte-identical reports: the devices' names and keys, the .local name, the router, the start
# record's address, boot session and time, the probe record's addresses, a log line, mac's measured time, the days and
# times within one ISO week in kept/'s and failed/'s names, in tried and in stopped, the stubs' names, router and boot
# session, the home folder's path, and the account's name (by STUB_USER alone: STUB_UID stays the files' owner). One
# Mac reported twice in the same week gives the same report too.
# Mutants: tests/mutants/T127a to T127d.
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
. "$TESTS/report-helpers.sh"
cmd_install
records_add || bad "the fixture's kept/, failed/ and hold could not be copied"
release_says v0.1.1
check_job
export STUB_NOW=1795995000   # Sunday 2026-11-29 23:30 UTC, in 2026-W48
private() { # DATA KEY-NAME KEY ADDR BOOT TIME ROUTER MEASURED KEPT-DAY FAILED-DAY TRIED STOPPED -> one Mac's private values
  local d=$1 b="$1/builds/$IR" id
  id=$(ls "$d"/keys/k*.name | head -n 1); printf '%s\n' "$2" > "$id"; printf '%s\n' "$3" > "${id%.name}"
  rec "$d/builds/local-name" "auster-record 1	name-$2	$8"
  rec "$b/start" "auster-record 1" "code	starting" "address	$4" "boot	$5" "time	$6"
  rec "$d/_update/engine" "auster-record 1" "probe	ok	36.9	$6" "failures	0" "address	$4" "told-probe	-" "told-address	$4" "told-fit	no"
  rec "$d/builds/mac" "auster-record 1" "gpu-mib	53084" "memory-bytes	68719476736" "macos	27.2.1" "measured	$8" "router	$7" "keep-awake	no"
  printf 'a log line for %s at %s\n' "$4" "$6" >> "$d/logs/engine.log"
  mv "$b"/kept/* "$b/kept/$9-byvlad4zog2kq"; mv "$b"/failed/* "$b/failed/${10}-bvuefucqhcs35"
  rec "$d/_update/tried" "auster-record 1	${11}"
  rec "$d/builds/stopped" "auster-record 1	household	${12}"
}
private "$DATA" ipad 0123456789abcdef0123456789abcdef 10.0.0.5 5E1A2B3C-0D4E-4F60-8A7B-9C0D1E2F3A4B 1795900000 \
  0a:1b:2c:3d:4e:5f 2026-11-26T15:04:05Z 2026-11-16T00:00:01Z 2026-11-17T08:00:00Z 1795392001 2026-11-23T09:15:00Z
H1=$H DATA1=$DATA
report
same "$RC" 0 "the first Mac: exit 0"
cp "$W/out" "$W/first"; cp "$H/auster-report.txt" "$W/first-file"

H2="$W/another person's home"
cp -Rp "$H1" "$H2"
H=$H2 DATA="$H2/Library/Application Support/Auster"
rm -f "$H/auster-report.txt"
private "$DATA" kitchen-tablet fedcba9876543210fedcba9876543210 192.168.7.23 0F1E2D3C-4B5A-4978-8695-A4B3C2D1E0FF 1795993000 \
  02:00:5e:10:20:30 2031-07-19T21:43:17Z 2026-11-22T23:59:59Z 2026-11-21T19:30:00Z 1795993200 2026-11-28T22:01:02Z
export STUB_LOCALHOSTNAME=another-mac STUB_COMPUTERNAME="Another Mac" STUB_NET_ROUTER_MAC=2:0:5e:10:20:30
export STUB_NET_GATEWAY=192.168.7.1 STUB_NET_ADDR=192.168.7.23 STUB_BOOT_SESSION=0F1E2D3C-4B5A-4978-8695-A4B3C2D1E0FF
export STUB_USER=another-person
report
same "$RC" 0 "the second Mac, its private values all different: exit 0"
cmp -s "$W/first" "$W/out" && ok "  ...standard output byte-identical to the first Mac's" || bad "  ...it differs: $(diff "$W/first" "$W/out")"
cmp -s "$W/first-file" "$H/auster-report.txt" && ok "  ...and so is the file" || bad "  ...the files differ"

H=$H1 DATA=$DATA1
unset STUB_LOCALHOSTNAME STUB_COMPUTERNAME STUB_NET_ROUTER_MAC STUB_NET_GATEWAY STUB_NET_ADDR STUB_BOOT_SESSION STUB_USER
STUB_NOW=1795392001 report   # Monday of the same week
same "$RC" 0 "the first Mac again, earlier in the same week: exit 0"
cmp -s "$W/first" "$W/out" && ok "  ...the same report" || bad "  ...it differs: $(diff "$W/first" "$W/out")"
done_
