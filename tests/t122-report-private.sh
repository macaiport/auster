# T122 (docs/plans/report.md, section 5): with every private value planted as a long unique string, none appears in
# `auster report`'s standard output, its standard error or ~/auster-report.txt: the front door's records (an account's
# label and id, a device's label, id and credential's hash, a pairing code's label and session, Auster's own probe's
# credential, and door/start's addresses, name, boot session and time), of which the report holds the devices' range
# alone (docs/plans/front-door.md, section 15: The report; one device, Auster's own probe passed over); the
# `.local` name (builds/local-name and the scutil stub); the computer's name; the router's address and hardware
# address (builds/mac and the stubs); the Wi-Fi network's name (through STUB_CMD_DIR); the start record's address,
# boot session and time; the probe record's two addresses and its time; mac's measured time; a day and a time of day in
# kept/'s and failed/'s names, in tried and in stopped; the account's name (the id stub); the home folder's path; the
# Mac's model and boot session (the sysctl stub); a serial-like string as the chip's name, which gives `other`; a log
# line; a folder builds/r<sentinel>/ holding kept/, which is not a recipe's; and a stamp whose line field is a path.
# With TZ=Pacific/Auckland and the time a Sunday 23:30 UTC, the week is the UTC Sunday's, not New Zealand's Monday.
# Also scanned for: the real account name, host name and serial number, $TMPDIR, NZ, +13 and +1300.
# Mutants: tests/mutants/T122a to T122g, and T122h (a device's label in the report).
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
B="$DATA/builds/$IR"
SECRETS=()
plant() { SECRETS+=("$1"); }   # VALUE -> scanned for at the end

# the front door's records: a person's account and its label, a device of it with its label, id and credential's
# hash, a pairing code with its label and session, Auster's own probe's credential and its record's hash, and
# door/start's addresses, name, boot session and time; the report holds the devices' range and nothing else of door/
D=$DATA/door
hh=$(grep -lx 'kind	household' "$D"/accounts/a* | head -n 1); hh=${hh##*/}
rec "$D/accounts/azqzqzqzqzqzq" "auster-record 1" "kind	person"
rec "$D/names/azqzqzqzqzqzq" "auster-record 1" "label	ZQ Account Sentinel"
rec "$D/devices/deadbeefcafe0123456789abcdeffeeddeadbeefcafe0123456789abcdeffeed" "auster-record 1" "id	dzqzqzqzqzqzq" \
  "account	azqzqzqzqzqzq" "kind	iPad" "paired	2026-12-01" "probe	0" "reach	network"
rec "$D/names/dzqzqzqzqzqzq" "auster-record 1" "label	ZQ Device Sentinel"
rec "$D/codes/feedfacecafe0123456789abcdeffeedfeedfacecafe0123456789abcdeffeed" "auster-record 1" "account	$hh" \
  "label	ZQ Code Sentinel" "session	ZQsentinel1" "end	1777777774"
rec "$D/start" "auster-record 1" "code	serving" "address	10.123.45.70" "trust	10.123.45.71" "name	zqdoorsentinel.local" \
  "boot	ABCDEF12-3456-4789-8ABC-DEF0123456CC" "time	1777777773"
probe=$(grep -lx 'probe	1' "$D"/devices/*); probe=${probe##*/}
plant "ZQ Account Sentinel"; plant azqzqzqzqzqzq; plant "ZQ Device Sentinel"; plant dzqzqzqzqzqzq; plant deadbeefcafe0123
plant "ZQ Code Sentinel"; plant ZQsentinel1; plant feedfacecafe0123; plant 1777777774; plant "$hh"; plant "$(cat "$D/probe")"
plant "$probe"; plant 10.123.45.70; plant 10.123.45.71; plant zqdoorsentinel; plant ABCDEF12-3456-4789-8ABC-DEF0123456CC
plant 1777777773; plant ipad
# the .local name, as recorded and as macOS gives it now, and the computer's name
rec "$DATA/builds/local-name" "auster-record 1	zqlocalsentinel	2026-11-25T08:41:37Z"
export STUB_LOCALHOSTNAME=zqlocalnow STUB_COMPUTERNAME="ZQ Computer Sentinel"
plant zqlocalsentinel; plant zqlocalnow; plant "ZQ Computer Sentinel"
# the router, as recorded and as the network stubs give it; mac's measured time
rec "$DATA/builds/mac" "auster-record 1" "gpu-mib	53084" "memory-bytes	68719476736" "macos	27.2.1" \
  "measured	2031-07-19T21:43:17Z" "router	0a:1b:2c:3d:4e:7f" "keep-awake	no"
export STUB_NET_GATEWAY=10.77.66.55 STUB_NET_ROUTER_MAC=0:1b:2c:3d:4e:7e STUB_NET_ADDR=10.77.66.54
plant 2031-07-19; plant 21:43:17; plant 0a:1b:2c:3d:4e:7f; plant 3d:4e:7e; plant 10.77.66.55; plant 10.77.66.54
# the Wi-Fi network's name, which only STUB_CMD_DIR can give
printf -- '-getairportnetwork en0\t0\tCurrent Wi-Fi Network: ZQWifiSentinel\n' > "$STUB_CMD_DIR/networksetup"
plant ZQWifiSentinel
# the start record's address, boot session and time; the probe record's addresses and time
rec "$B/start" "auster-record 1" "code	starting" "address	10.123.45.67" "boot	ABCDEF12-3456-4789-8ABC-DEF0123456AA" "time	1777777771"
rec "$DATA/_update/engine" "auster-record 1" "probe	ok	36.9	1777777772" "failures	0" "address	10.123.45.68" \
  "told-probe	-" "told-address	10.123.45.69" "told-fit	no"
plant 10.123.45.67; plant ABCDEF12-3456-4789-8ABC-DEF0123456AA; plant 1777777771; plant 10.123.45.68; plant 10.123.45.69; plant 1777777772
# a day and a time of day in kept/'s and failed/'s names, in tried and in stopped
mv "$B"/kept/* "$B/kept/2026-11-24T17:29:53Z-byvlad4zog2kq"; mv "$B"/failed/* "$B/failed/2026-11-23T06:12:44Z-bvuefucqhcs35"
rec "$DATA/_update/tried" "auster-record 1	1796001234"
rec "$DATA/builds/stopped" "auster-record 1	household	2026-11-25T04:19:58Z"
plant 2026-11-24; plant 17:29:53; plant 2026-11-23; plant 06:12:44; plant 1796001234; plant 2026-11-25; plant 04:19:58
# the account's name, the home folder, the Mac's model and boot session, a serial number as the chip's name
export STUB_USER=zqaccountsentinel STUB_HW_MODEL=Mac77,7 STUB_BOOT_SESSION=ABCDEF12-3456-4789-8ABC-DEF0123456BB
export STUB_CPU_BRAND="ZQ C02ZQSERIAL77"
plant zqaccountsentinel; plant "$H"; plant "${H##*/}"; plant Mac77,7; plant ABCDEF12-3456-4789-8ABC-DEF0123456BB; plant C02ZQSERIAL77
# a log line, a folder that is not a recipe's, and a stamp whose line field is a path
printf 'zqlogsentinel 10.99.88.77\n' >> "$DATA/logs/engine.log"
mkdir -m 700 "$DATA/builds/rzqsentinel0" "$DATA/builds/rzqsentinel0/kept"
rec "$DATA/_update/scripts" "auster-record 1	/Users/zqpathsentinel	v0.1.0	$COMMIT	2026-11-25T08:41:37Z"
plant zqlogsentinel; plant 10.99.88.77; plant rzqsentinel0; plant zqpathsentinel; plant "$COMMIT"
# the real Mac's own values, and the time zone
plant "$(/usr/bin/id -un)"; plant "$(/bin/hostname)"; plant "${TMPDIR%/}"
serial=$(/usr/sbin/ioreg -rd1 -c IOPlatformExpertDevice 2>/dev/null | awk -F'"' '/IOPlatformSerialNumber/ { print $4; exit }')
[ -z "$serial" ] || plant "$serial"
plant NZ; plant +13; plant +1300
export TZ=Pacific/Auckland STUB_NOW=1795995000   # Sunday 2026-11-29 23:30 UTC, Monday 12:30 in New Zealand

report
same "$RC" 0 "auster report with every private value planted: exit 0"
conforms "$W/out" "  ...every key the list's, each value matching its pattern"
same "$(val week)" 2026-W48 "the week is the UTC Sunday's (2026-W48), not New Zealand's Monday's"
same "$(val chip)" other "a serial-like chip name gives other"
same "$(val devices)" 1 "devices: 1, the person's device, Auster's own probe passed over"
same "$(val auster)" unreadable "a stamp whose line field is a path: unreadable"
same "$(rep "$W/out" | grep -c '^recipe	')" 1 "builds/rzqsentinel0/ is no recipe's: one recipe's block"
for i in "${!SECRETS[@]}"; do
  s=${SECRETS[$i]}
  [ -n "$s" ] || continue
  if grep -qF -- "$s" "$W/out" "$W/err" "$H/auster-report.txt"; then bad "planted value $((i + 1)) appears in the report or its words"; fi
done
ok "none of the ${#SECRETS[@]} planted and real private values appears in standard output, standard error or the file"
done_
