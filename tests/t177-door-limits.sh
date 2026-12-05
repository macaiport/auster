# T177: limits (docs/plans/front-door.md, section 15), the committed front door against the stub engine that listens,
# its HTTPS listener on [::1] and its loopback listener on 127.0.0.1, so that the two are two addresses.
# - A burst of pairing attempts from one address is slowed after 10, and a pairing attempt from the other address is
#   not; a burst of /trusted is slowed after 30. (The buckets' refill is door/door_test.go's.)
# - The connection cap holds before plain HTTP is sorted from TLS: with 256 connections open to the HTTPS port that
#   send nothing, the next request is not answered while the loopback listener still is; once they close, it is.
# - The log stops at its cap of 1 MiB, ending on a whole line, and the front door goes on answering.
# Mutants: T177a (one limit for everyone), T177b (the connection cap after the sort), T177c (no cap on the log).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
CAP=1048576
door_fixture || { bad "no fixture"; done_; }
/usr/bin/perl -e 'my $n = shift; my $l = ("x" x 99) . "\n"; print $l x int($n / 100); print "y" x ($n % 100 - 1), "\n" if $n % 100;' \
  $((CAP - 400)) > "$DDATA/logs/door.log"
engine_up && door_up --https '[::1]:0' || { bad "the front door did not start"; done_; }
urls() { local i; for ((i = 1; i <= $2; i++)); do echo "-o /dev/null https://$DNAME:$HP$1$i"; done; } # -o is per URL
burst() { # PATH-PREFIX COUNT [CURL ARGS] -> each status, a line each, over one connection
  local p=$1 n=$2; shift 2
  "$C" -sS --max-time 30 --resolve "$DNAME:$HP:[::1]" --cacert "$DOOR/tls/root.crt" -w '%{http_code}\n' \
    "$@" $(urls "$p" "$n")
}

# Pairing, by address
burst "/pair?n=" 14 -H 'Content-Type: application/json' -d "{\"code\":\"$($O rand -hex 16)\"}" > "$DW/b"
same "$(grep -c '^403$' "$DW/b")" 10 "of 14 pairing attempts from one address, 10 are heard"
same "$(grep -c '^429$' "$DW/b")" 4 "and the rest are slowed"
same "$(dc_local /pair -o /dev/null -w '%{http_code}' -H 'Content-Type: application/json' -d "{\"code\":\"$($O rand -hex 16)\"}")" 403 \
  "a pairing attempt from another address is heard"

# /trusted
burst "/trusted?s=AAAAAAAAAAA&n=" 40 > "$DW/b"
t=$(grep -c '^200$' "$DW/b")
[ "$t" -ge 30 ] && [ "$t" -le 31 ] && ok "of 40 requests of /trusted from one address, $t are answered" ||
  bad "of 40 requests of /trusted, $t were answered"
[ "$(grep -c '^429$' "$DW/b")" -ge 9 ] && ok "and the rest are slowed" || bad "the rest were not slowed: $(sort "$DW/b" | uniq -c | tr '\n' ' ')"

# The connection cap
/usr/bin/perl -MIO::Socket::IP -e '
  my ($port, $n, $ready) = @ARGV; my @s;
  for (1 .. $n) { push @s, IO::Socket::IP->new(PeerHost => "::1", PeerPort => $port, Proto => "tcp") or die "connect: $!\n"; }
  open my $f, ">", $ready or die; print $f scalar(@s), "\n"; close $f; sleep 60;' "$HP" 256 "$DW/held" 2> "$DW/held.err" &
HOLD=$!
wait_file "$DW/held" 100 && ok "256 connections open to the HTTPS port, sending nothing" || bad "the connections did not open: $(cat "$DW/held.err")"
sleep 0.5
same "$(dc /health -o /dev/null -w '%{http_code}' --max-time 3 2> /dev/null)" 000 "the next request is not answered"
same "$(dc_local /health -o /dev/null -w '%{http_code}')" 200 "while the loopback listener answers"
kill "$HOLD" 2> /dev/null; wait "$HOLD" 2> /dev/null
same "$(dc /health -o /dev/null -w '%{http_code}' --max-time 5)" 200 "once they close, the HTTPS listener answers again"

# The log's cap
dc_local /pair -o /dev/null -H 'Content-Type: application/json' -d '{"code":"nothex"}'
for i in 1 2 3 4 5 6 7 8; do dc_local /pair -o /dev/null -H 'Content-Type: application/json' -d '{"code":"nothex"}'; done
size=$(wc -c < "$DDATA/logs/door.log" | tr -d ' ')
[ "$size" -le "$CAP" ] && ok "the log stops at its cap ($size bytes)" || bad "the log grew past its cap: $size bytes"
[ "$size" -gt $((CAP - 400)) ] && ok "having written up to it" || bad "the log wrote nothing: $size bytes"
same "$(tail -c 1 "$DDATA/logs/door.log" | od -An -c | tr -d ' ')" '\n' "and ends on a whole line"
same "$(dc_local /health -o /dev/null -w '%{http_code}')" 200 "the front door goes on answering"
done_
