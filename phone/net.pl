#!/usr/bin/perl
# The network of the phone app's tests (docs/plans/phone-app.md, section 11), all of it on 127.0.0.1.
#
#   net.pl proxy DIR PORT    a CONNECT proxy: a name in DIR/names leads to 127.0.0.1 at the port asked for, and any other
#                            place is refused. Each place asked for is a line of DIR/asked. With DIR/mode `hang` it takes
#                            every request and answers none; with `refuse` it refuses them all; with `slow` each new
#                            connection waits 4 s before it is made.
#   net.pl serve DIR PORT    a web server: every path answers DIR/page as HTML. Each request's line is added to DIR/got.
#
# PORT 0 is one the system picks; the port is written to DIR/port once it listens.
use strict;
use warnings;
use IO::Select;
use IO::Socket::INET;

my ($what, $dir, $port) = @ARGV;
die "usage: net.pl proxy|serve DIR PORT\n" unless defined $port && $what =~ /^(proxy|serve)$/ && -d $dir;
$SIG{PIPE} = 'IGNORE';
$SIG{CHLD} = 'IGNORE';
setpgrp;
$SIG{TERM} = sub { $SIG{TERM} = 'DEFAULT'; kill TERM => -$$; exit 0 };
my $srv = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => $port, Listen => 64, ReuseAddr => 1, Proto => 'tcp')
  or die "net.pl: cannot listen: $!\n";
sub slurp { my $p = shift; open my $f, '<', $p or return ''; local $/; my $t = <$f>; close $f; return $t // ''; }
sub add { my ($n, $t) = @_; open my $f, '>>', "$dir/$n" or return; syswrite $f, "$t\n"; close $f; }
open my $pf, '>', "$dir/port.t" or die; print $pf $srv->sockport . "\n"; close $pf; rename "$dir/port.t", "$dir/port";

while (1) {
  my $c = $srv->accept or next;
  my $pid = fork;
  if (defined $pid && $pid == 0) { $SIG{TERM} = 'DEFAULT'; close $srv; $what eq 'proxy' ? proxy($c) : serve($c); exit 0; }
  close $c;
}

sub head { my $c = shift; my $h = ''; while ($h !~ /\r\n\r\n/) { sysread($c, $h, 4096, length $h) or return ''; } return $h; }

sub proxy {
  my $c = shift;
  my ($host, $p) = head($c) =~ /^CONNECT ([^ ]+):(\d+) / or return;
  add('asked', "$host:$p");
  my $mode = slurp("$dir/mode");
  if ($mode =~ /hang/) { sleep 3600; return; }
  sleep 4 if $mode =~ /slow/;
  my $known = grep { lc $host eq lc $_ } split /\n/, slurp("$dir/names");
  my $s = $known && $mode !~ /refuse/ ? IO::Socket::INET->new(PeerAddr => '127.0.0.1', PeerPort => $p, Proto => 'tcp') : undef;
  if (!$s) { syswrite $c, "HTTP/1.1 502 Bad Gateway\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"; return; }
  syswrite $c, "HTTP/1.1 200 Connection established\r\n\r\n";
  my $sel = IO::Select->new($c, $s);
  while (1) {
    for my $r ($sel->can_read) {
      my $w = $r == $c ? $s : $c;
      my $n = sysread $r, my $buf, 65536;
      return unless $n;
      while (length $buf) { my $m = syswrite $w, $buf; return unless $m; substr($buf, 0, $m) = ''; }
    }
  }
}

sub serve {
  my $c = shift;
  my ($line) = head($c) =~ /^([^\r]*)/;
  add('got', $line // '');
  my $b = slurp("$dir/page");
  syswrite $c, "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nCache-Control: no-store\r\nConnection: close\r\n"
    . 'Content-Length: ' . length($b) . "\r\n\r\n$b";
}
