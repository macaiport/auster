# Helpers for T270 to T272 (docs/plans/own-address.md): the door job run as launchd runs it, on the fixture of
# tests/door-helpers.sh, with the stubs first on PATH. Its program, jobs/frontdoor, is a stand-in that writes how it was
# started (DW/fd-args), then runs the committed program with the same arguments, its listeners moved to loopback ports
# the system picks, so that the address it serves at, announces and looks for is 127.0.0.1; with DW/addresses there,
# `<device> <address>` a line, the program looks in that file in place of the Mac's own addresses.
#   own_fixture          the fixture, and a dns-sd of the test's own first on PATH: the stub, with the state folder A
#   secs AGAIN LOOK [SILENCE]   the job's wait between two announcements, between two looks, and for an announcement's first
#                        word, in place of 60, 10 and 30 s
#   job [VAR=VALUE...]   the job started in the background; waits for door/start, and for door/bound when it serves
#   launchd              the job started again each time it ends, as launchd's KeepAlive does, with DW/net's settings
#   job_end              ends it
#   field KEY, arg OPTION, said   door/start's value, the program's argument, and door/bound's `announced`
#   ann_starts, ann_pid  how often dns-sd was started, and the last one's pid, waited for: the program says it serves
#                        before it starts dns-sd, so a test that looks at once may look too soon
#   log_has TEXT [TENTHS]   waits for a line of the program's log that holds TEXT
#   go_tests RE          the program's own tests whose names match RE, with the Go tools/build-frontdoor names; without it,
#                        left to the release gate, which runs them all
. "$TESTS/door-helpers.sh"
JPID=
job_end() {
  local p
  rm -f "$DW/keep"
  p=$(sed -n 's/^pid	//p' "$DOOR/bound" 2> /dev/null)
  [ -z "$p" ] || kill "$p" 2> /dev/null
  [ -z "$JPID" ] || { pkill -P "$JPID" 2> /dev/null; kill "$JPID" 2> /dev/null; wait "$JPID" 2> /dev/null; }
  JPID=
}
trap 'job_end; door_cleanup; stub_cleanup' EXIT
own_fixture() {
  door_fixture && engine_up || return 1
  J="$DDATA/jobs" A="$DW/ann"
  mkdir -p "$J" "$DDATA/builds/$RECIPE" "$A" "$DW/bin"
  : > "$DW/net"
  cp "$ROOT/common/auster-door" "$J/auster-door"
  : > "$DDATA/builds/$RECIPE/serving"
  printf 'auster-record 1\ngpu-mib\t49152\nmemory-bytes\t68719476736\nmacos\t27.2\nmeasured\t2026-12-01T00:00:00Z\nrouter\t00:00:5e:00:53:01\nkeep-awake\tno\n' \
    > "$DDATA/builds/mac"
  rec "$DOOR/ports" https 8485 old 8484 engine "$EPORT"
  cat > "$J/frontdoor" <<EOF
#!/bin/bash
printf '%s\n' "\$@" > '$DW/fd-args'
a=()
while [ \$# -gt 0 ]; do
  case "\$1" in
    --https) a+=(--https 127.0.0.1:0); shift 2 ;;
    --trust) if [ "\$2" = none ]; then a+=(--trust none); else a+=(--trust 127.0.0.1:0); fi; shift 2 ;;
    --loopback) a+=(--loopback 0); shift 2 ;;
    *) a+=("\$1"); shift ;;
  esac
done
[ ! -f '$DW/addresses' ] || a+=(--addresses '$DW/addresses')
exec '$FD' "\${a[@]}"
EOF
  chmod 755 "$J/frontdoor"
  printf '#!/bin/bash\nexec %q --stub-dir %q "$@"\n' "$TESTS/stubs/dns-sd" "$A" > "$DW/bin/dns-sd"
  chmod 755 "$DW/bin/dns-sd"
  export PATH="$DW/bin:$PATH"
}
secs() {
  sed -i '' -e "s/^AGAIN_SECS=[0-9]* /AGAIN_SECS=$1 /" -e "s/^LOOK_SECS=[0-9]* /LOOK_SECS=$2 /" \
    -e "s/^SILENCE_SECS=[0-9]* /SILENCE_SECS=${3:-30} /" "$J/auster-door"
}
log_has() { local n=0; while ! grep -qF -- "$1" "$DDATA/logs/door.log" 2> /dev/null; do n=$((n + 1)); [ "$n" -le "${2:-80}" ] || return 1; sleep 0.05; done; }
log_new() { : > "$DDATA/logs/door.log"; }
go_tests() {
  local home go
  home=$(eval echo "~$(/usr/bin/id -un)")
  go=$(HOME=$home "$ROOT/tools/build-frontdoor" --go 2> /dev/null) || { ok "no Go here: the program's own tests ($1) are the release gate's"; return 0; }
  if (cd "$ROOT/door" && HOME=$home GOTOOLCHAIN=local GOFLAGS=-count=1 GOPATH="${go%/go1*}/path" GOCACHE="${go%/go1*}/cache" "$go" test -run "$1" . ) > "$DW/go.out" 2>&1
  then ok "the program's own tests: $1"; else bad "the program's own tests, $1: $(grep -v '^FAIL' "$DW/go.out" | head -n 5)"; fi
}
fresh_start() { job_end; rm -f "$DOOR/start" "$DOOR/bound" "$DW/fd-args" "$A/starts"; }
job() {
  fresh_start
  env ${@+"$@"} /bin/bash "$J/auster-door" >> "$DW/job.out" 2>&1 &
  JPID=$!
  wait_file "$DOOR/start" 150 || return 1
  [ "$(field code)" != serving ] || wait_file "$DOOR/bound" 100
}
launchd() {
  fresh_start
  : > "$DW/keep"; : > "$DW/ends"
  ( while [ -e "$DW/keep" ]; do
      . "$DW/net"
      /bin/bash "$J/auster-door" >> "$DW/job.out" 2>&1
      echo ended >> "$DW/ends"
    done ) &
  JPID=$!
  wait_file "$DOOR/bound" 150
}
field() { sed -n "s/^$1	//p" "$DOOR/start" 2> /dev/null; }
arg() { awk -v o="$1" 'f { print; exit } $0 == o { f = 1 }' "$DW/fd-args" 2> /dev/null; }
said() { sed -n 's/^announced	//p' "$DOOR/bound" 2> /dev/null; }
until_said() { local n=0; while [ "$(said)" != "$1" ]; do n=$((n + 1)); [ "$n" -le "${2:-60}" ] || return 1; sleep 0.1; done; }   # WORD [TENTHS]
ann_starts() { [ -f "$A/starts" ] || { echo 0; return; }; wc -l < "$A/starts" | tr -d ' '; }
ann_pid() { wait_file "$A/starts" 50; tail -n 1 "$A/starts" 2> /dev/null | cut -d' ' -f2; }
