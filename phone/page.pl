#!/usr/bin/perl
# The engine's own chat page for phone/test (docs/plans/history.md, section 7, "Where the page comes from"), taken out of
# the engine's server library, where llama-server keeps each of the page's files gzipped beside an ETag that is the
# sha256 of the gzipped bytes. The method is scripts/history/unpack-page.py's (HM5), here in perl, which phone/test
# already uses, so that no Python is needed.
#
#   /usr/bin/perl phone/page.pl LIBRARY OUT
#
# LIBRARY is the build's libllama-server-impl.dylib; OUT an empty folder. Every gzip stream in the library is unpacked,
# and kept when the sha256 of its gzipped bytes is one of the library's quoted ETags, so only the page's own files are
# taken. Each is named by what the page says of it: sw.js's list of what it keeps gives a name for each md5 it lists,
# and the rest (sw.js, its workbox file, index.html, the manifest, build.json, the bundle's JavaScript and CSS) are
# named by their own content. Written to OUT/<path> byte for byte as the engine sends it, gzipped, `/` as index.html,
# which is what tests/stub-engine.pl serves from DIR/pagedir. Prints a line for each file: its path, the sha256 of the
# gzipped bytes (the engine's ETag) and its size unpacked, with tabs between; and the count of files on stderr.
use strict;
use warnings;
use Compress::Raw::Zlib;
use Digest::MD5 ();
use Digest::SHA ();

my ($lib, $out) = @ARGV;
die "usage: page.pl LIBRARY OUT\n" unless defined $out && -f $lib && -d $out;
my $data = do { open my $f, '<:raw', $lib or die "page.pl: $lib: $!\n"; local $/; <$f> };
my %etag = map { $_ => 1 } $data =~ /"([0-9a-f]{64})"/g;
my @found;   # [raw, gz]
my $i = 0;
while (($i = index($data, "\x1f\x8b\x08", $i)) >= 0) {
  my ($z) = Compress::Raw::Zlib::Inflate->new(-WindowBits => WANT_GZIP, -ConsumeInput => 1, -LimitOutput => 0);
  my $in = substr($data, $i);
  my $all = length $in;
  my $raw = '';
  my $st = $z->inflate($in, $raw);
  if ($st == Z_STREAM_END) {
    my $gz = substr($data, $i, $all - length $in);
    if ($etag{Digest::SHA::sha256_hex($gz)}) { push @found, [$raw, $gz]; $i += length $gz; next; }
  }
  $i++;
}
sub starts { my ($r, $s) = @_; (my $t = $r) =~ s/^\s+//; return substr($t, 0, length $s) eq $s; }
my ($sw) = grep { starts($_->[0], 'if(!self.define)') } @found;
die "page.pl: no sw.js among the page's files\n" unless $sw;
my %listed;
$listed{$2} = $1 while $sw->[0] =~ /\{url:"([^"]+)",revision:"([0-9a-f]{32})"\}/g;
my ($workbox) = $sw->[0] =~ /define\(\["\.\/(workbox-[0-9a-f]+)"\]/;
my @names;
for my $f (@found) {
  my ($raw) = @$f;
  my $md5 = Digest::MD5::md5_hex($raw);
  my $n;
  if ($f == $sw) { $n = 'sw.js' }
  elsif ($listed{$md5}) { $n = $listed{$md5} eq './' ? 'index.html' : $listed{$md5} }
  elsif ($workbox && starts($raw, 'define(["exports"]')) { $n = "$workbox.js" }
  elsif (lc(substr($raw, 0, 400)) =~ /<!doctype html>/) { $n = 'index.html' }   # its md5 is not the list's: a comment is put above it after
  elsif (starts($raw, '{"name":"llama-ui"')) { $n = 'manifest.webmanifest' }   # nor is the manifest's
  elsif (starts($raw, '{"version":"b')) { $n = 'build.json' }
  push @names, $n;
}
my ($index) = map { $found[$_][0] } grep { ($names[$_] // '') eq 'index.html' } 0 .. $#found;
die "page.pl: no index.html among the page's files\n" unless defined $index;
for my $k (0 .. $#found) {   # the bundle's two files, which the list gives without an md5
  next if defined $names[$k];
  my $ext = starts($found[$k][0], '@layer') ? 'css' : 'js';
  my %m = map { $_ => 1 } $index =~ /(_app\/immutable\/[^"]+\.$ext)"/g;
  $names[$k] = (keys %m)[0] if keys %m == 1;
}
my %seen;
my @bad = grep { !defined $_ || $seen{$_}++ } @names;
die sprintf("page.pl: %d of %d files without a name, or a name twice\n", scalar @bad, scalar @found) if @bad;
for my $k (sort { $names[$a] cmp $names[$b] } 0 .. $#found) {
  my $p = "$out/$names[$k]";
  (my $d = $p) =~ s{/[^/]+$}{};
  system('/bin/mkdir', '-p', $d) == 0 or die "page.pl: $d\n";
  open my $f, '>:raw', $p or die "page.pl: $p: $!\n";
  print $f $found[$k][1];
  close $f or die "page.pl: $p: $!\n";
  printf "%s\t%s\t%d\n", $names[$k], Digest::SHA::sha256_hex($found[$k][1]), length $found[$k][0];
}
printf STDERR "%d files, %d ETags in the library\n", scalar @found, scalar keys %etag;
