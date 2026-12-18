#!/usr/bin/perl
# A stub engine that listens (docs/plans/front-door.md, section 13a), for the front door's tests: on 127.0.0.1 at a
# free port, it answers as llama-server b12359 does, as far as section 15 asks of it, and records what it received.
# The other stubs listen nowhere; this one is for the tests that run the committed front door.
#
#   /usr/bin/perl tests/stub-engine.pl DIR KEYFILE [ARGUMENT ...]
#
# DIR holds its records and settings. It writes DIR/port once it listens, DIR/pid, and DIR/args (the ARGUMENTs, one
# a line). Each request gets DIR/req/NNNN/ with method, path, query, headers (as received, one a line) and body;
# `closed` is added there when its client went away during an answer, and `done` when the answer ended. A kept
# answer (a request with X-Conversation-Id, as the engine keeps it running after its client leaves) is
# DIR/running/<id in hex> while it runs, and a DELETE /v1/stream removes it, which stops it.
# Settings, read at each request: DIR/chunks (chunks in a streamed answer, 5 by default), DIR/gap (milliseconds
# between them, 200), DIR/page (when present, what `/` answers), DIR/extra (when present, the lookup answers an extra entry whose id is `X`, carrying no
# device's prefix), DIR/props (when present, what `/props` answers, byte for byte, as JSON: docs/plans/photos.md,
# section 11). Every request but /health must carry `Authorization: Bearer <KEYFILE's first line>`.
# DIR/reuse (when present; docs/plans/reuse-window.md, section 6): a chat's answers carry what b12359 writes of its
# reuse, as it writes it when a request asks for all of it (verbose, return_progress, timings_per_token): on every
# chunk `timings` (with predicted_per_second, and a key no engine has, `later`), on the first `prompt_progress` and
# `__verbose` (id_slot, tokens_cached), on the last `usage` with prompt_tokens_details.cached_tokens; a whole answer the
# same; a ping, `:` and a blank line, between chunks; each chunk's text with an emoji, `<`, `&` and U+2028. A kept
# answer's bytes are kept (DIR/kept/<id in hex>, and .done once it ends) and replayed from the query's `from`, by
# bytes, as the engine does, until its `data: [DONE]`, also once it has ended; a replay of none is a 404. And while
# DIR/split, the second chunk comes in two writes 100 ms apart; DIR/event, an `event:` line after the first chunk;
# DIR/error, the answer ends after its first chunk with a `data: {"error":...}` line; DIR/refuse (400 or 404), a chat
# gets that status; DIR/garble, a whole answer of 200 that is not JSON. Each error body carries id_slot, its keys out of
# order. Without DIR/reuse it answers as before.
#
# Routes: GET /health; GET /props, with a model_path; GET /v1/models, naming the model by the build; POST
# /v1/chat/completions, streamed or not; POST /v1/streams/lookup, an entry for each running answer whose id equals
# a requested one or begins with it and `::`; GET /v1/stream (a running answer, replayed) and DELETE /v1/stream; the
# page's files (/, /_app/..., a path of one segment with the page's endings), gzipped only, as the engine serves
# them (M5); anything else answers {"reached": <path>}, so that a test sees a path that should not have passed.
use strict;
use warnings;
use IO::Socket::INET;
use IO::Select;
use IO::Compress::Gzip qw(gzip);
use JSON::PP;
use Time::HiRes qw(sleep);
use POSIX ();

my ($dir, $keyfile, @args) = @ARGV;
die "usage: stub-engine.pl DIR KEYFILE [ARGUMENT ...]\n" unless defined $keyfile && -d $dir;
open my $kf, '<', $keyfile or die "stub-engine: $keyfile: $!\n";
my $key = <$kf>;
close $kf;
chomp $key;
my $alias = 'bstubstubstub';
$SIG{PIPE} = 'IGNORE';
$SIG{CHLD} = 'IGNORE';
mkdir "$dir/req";
mkdir "$dir/running";
mkdir "$dir/kept";
my $J = JSON::PP->new->utf8->canonical;
my $TEXT = " \x{1F600} <&> \x{2028} ";

sub put { my ($path, $text) = @_; open my $f, '>', "$path.tmp" or return; print $f $text; close $f; rename "$path.tmp", $path; }
sub slurp { my $p = shift; open my $f, '<', $p or return undef; local $/; my $t = <$f>; close $f; return $t; }
sub setting { my ($n, $d) = @_; my $v = slurp("$dir/$n"); return $d unless defined $v; $v =~ s/\s+//g; return $v =~ /^\d+$/ ? $v : $d; }
sub hexid { return unpack 'H*', shift; }
sub unhex { return pack 'H*', shift; }
sub udecode { my $s = shift; $s =~ tr/+/ /; $s =~ s/%([0-9A-Fa-f]{2})/chr(hex $1)/ge; return $s; }

my $srv = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => 0, Listen => 64, ReuseAddr => 1, Proto => 'tcp')
  or die "stub-engine: cannot listen: $!\n";
put("$dir/args", join('', map { "$_\n" } @args));
put("$dir/pid", "$$\n");
put("$dir/port", $srv->sockport . "\n");

while (1) {
  my $c = $srv->accept or next;
  my $pid = fork;
  if (!defined $pid) { close $c; next; }
  if ($pid == 0) { close $srv; serve($c); exit 0; }
  close $c;
}

sub newreq {
  for (my $n = 1; ; $n++) {
    my $d = sprintf "%s/req/%04d", $dir, $n;
    return $d if mkdir $d;
  }
}

# gone: the client closed its side (a read gives end of file) or the socket fails.
sub gone {
  my $c = shift;
  my $sel = IO::Select->new($c);
  return 0 unless $sel->can_read(0);
  my $buf;
  my $n = sysread $c, $buf, 1;
  return !defined $n || $n == 0;
}

sub send_all {
  my ($c, $data) = @_;
  while (length $data) {
    my $n = syswrite $c, $data;
    return 0 unless defined $n && $n > 0;
    substr($data, 0, $n) = '';
  }
  return 1;
}

sub answer {
  my ($c, $status, $type, $body, @extra) = @_;
  my %text = (200 => 'OK', 204 => 'No Content', 401 => 'Unauthorized', 404 => 'Not Found');
  my $h = "HTTP/1.1 $status " . ($text{$status} // 'Status') . "\r\nConnection: close\r\n";
  $h .= "Content-Type: $type\r\n" if $type;
  $h .= "$_\r\n" for @extra;
  $h .= 'Content-Length: ' . length($body) . "\r\n\r\n";
  send_all($c, $h . $body);
}

sub json_answer { my ($c, $status, $v) = @_; answer($c, $status, 'application/json; charset=utf-8', JSON::PP->new->canonical->encode($v)); }

# What b12359 writes of its reuse (DIR/reuse), and an error as the engine might give one, its keys out of order.
sub timings { return {cache_n => 4, prompt_n => 5, prompt_ms => 1.5, prompt_per_token_ms => 0.3, prompt_per_second => 3333.33,
  predicted_n => $_[0], predicted_ms => 54.2, predicted_per_token_ms => 27.1, predicted_per_second => 36.9, later => 7}; }
sub usage { return {completion_tokens => $_[0], prompt_tokens => 9, total_tokens => $_[0] + 9, prompt_tokens_details => {cached_tokens => 4}}; }
sub verbose { return {id_slot => 0, tokens_cached => 4, tokens_evaluated => 9, timings => timings($_[0])}; }
sub odd_error { my $s = shift; return qq({"error":{"type":"x_error","message":"stub $s","id_slot":0,"code":$s}}); }
sub reuse_chunk { # I N -> the Ith of N chunks' line, or the last's (I = N + 1)
  my ($i, $n) = @_;
  my %c = (created => 1796502242, id => 'chatcmpl-stub', model => $alias, object => 'chat.completion.chunk',
    system_fingerprint => 'b12359-stub', timings => timings($i > $n ? $n : $i));
  if ($i > $n) { $c{choices} = [{delta => {}, finish_reason => 'stop', index => 0}]; $c{usage} = usage($n); }
  else { $c{choices} = [{delta => {content => "word$i$TEXT"}, finish_reason => undef, index => 0}]; }
  if ($i == 1) { $c{prompt_progress} = {total => 9, cache => 4, processed => 9, time_ms => 2}; $c{__verbose} = verbose($i); }
  return 'data: ' . $J->encode(\%c) . "\n\n";
}

# stream: an answer in server-sent events, chunk by chunk. A kept answer (id) goes on after its client leaves, as
# the engine's does, until its chunks are spent or a DELETE removes it; any other stops when its client leaves.
sub stream {
  my ($c, $req, $id) = @_;
  my $chunks = setting('chunks', 5);
  my $gap = setting('gap', 200) / 1000;
  my $run = defined $id ? "$dir/running/" . hexid($id) : undef;
  put($run, "$id\n") if $run;
  return reuse_stream($c, $req, $id, $run, $chunks, $gap) if -e "$dir/reuse";
  my $open = send_all($c, "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n");
  for my $i (1 .. $chunks) {
    if ($run && !-e $run) { put("$req/evicted", ''); last; }
    if ($open && (gone($c) || !send_all($c, "data: {\"choices\":[{\"index\":0,\"delta\":{\"content\":\"word$i \"}}]}\n\n"))) {
      $open = 0;
      put("$req/closed", '');
    }
    last if !$open && !$run;
    sleep $gap if $i < $chunks;
  }
  if ($open) {
    if (gone($c) || !send_all($c, "data: [DONE]\n\n")) { put("$req/closed", ''); }
  }
  unlink $run if $run && -e $run;
  put("$req/done", '');
}

# reuse_stream: stream's answer with DIR/reuse, each write also kept for a replay when the answer is kept (id), as the
# engine writes each to both.
sub reuse_stream {
  my ($c, $req, $id, $run, $chunks, $gap) = @_;
  my $kept = defined $id ? "$dir/kept/" . hexid($id) : undef;
  if ($kept) { unlink "$kept.done"; put($kept, ''); }
  my $open = send_all($c, "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nCache-Control: no-cache\r\nConnection: close\r\n\r\n");
  my $out = sub { # BYTES -> kept, and sent while the client is there
    my $b = shift;
    if ($kept && open my $f, '>>', $kept) { print $f $b; close $f; }
    if ($open && (gone($c) || !send_all($c, $b))) { $open = 0; put("$req/closed", ''); }
  };
  for my $i (1 .. $chunks) {
    if ($run && !-e $run) { put("$req/evicted", ''); last; }
    my $line = reuse_chunk($i, $chunks);
    if ($i == 2 && -e "$dir/split") { $out->(substr($line, 0, 20)); sleep 0.1; $out->(substr($line, 20)); }
    else { $out->($line); }
    if ($i == 1 && -e "$dir/event") { $out->("event: message\n"); }
    if ($i == 1 && -e "$dir/error") { $out->('data: ' . odd_error(500) . "\n\n"); last; }
    last if !$open && !$run;
    if ($i < $chunks) { sleep $gap; $out->(":\n\n"); }
  }
  $out->(reuse_chunk($chunks + 1, $chunks) . "data: [DONE]\n\n") unless -e "$dir/error";
  unlink $run if $run && -e $run;
  put("$kept.done", '') if $kept;
  put("$req/done", '');
}

# reuse_replay: a kept answer's bytes from FROM, then each byte as it comes, until the answer has ended.
sub reuse_replay {
  my ($c, $req, $id, $from) = @_;
  my $kept = "$dir/kept/" . hexid($id);
  if (!-e $kept) { answer($c, 404, 'application/json; charset=utf-8', odd_error(404)); return; }
  send_all($c, "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nConnection: close\r\n\r\n");
  my $pos = $from;
  while (1) {
    my $done = -e "$kept.done";
    my $all = slurp($kept) // '';
    if (length($all) > $pos) {
      if (gone($c) || !send_all($c, substr($all, $pos))) { put("$req/closed", ''); last; }
      $pos = length $all;
    }
    last if $done || !-e $kept;
    sleep 0.05;
  }
  put("$req/done", '');
}

sub page_file {
  my $p = shift;
  return 1 if $p eq '/' || $p =~ m{^/(_app|recommended-mcp)/};
  return $p =~ m{^/[^/]+\.(js|json|webmanifest|png|svg|ico)$};
}

sub serve {
  my $c = shift;
  my $req = newreq();
  local $/ = "\r\n";
  my $line = <$c>;
  return unless defined $line;
  $line =~ s/\r\n$//;
  my ($method, $target) = split / /, $line;
  my ($path, $query) = split /\?/, $target, 2;
  $query //= '';
  my (@raw, %hdr);
  while (defined(my $h = <$c>)) {
    $h =~ s/\r\n$//;
    last if $h eq '';
    push @raw, $h;
    my ($k, $v) = split /:\s*/, $h, 2;
    $hdr{lc $k} = $v;
  }
  my $body = '';
  if (($hdr{'transfer-encoding'} // '') =~ /chunked/i) {
    while (defined(my $sz = <$c>)) {
      $sz =~ s/\r\n$//;
      my $n = hex $sz;
      last if $n == 0;
      read $c, my $part, $n;
      $body .= $part;
      <$c>;
    }
  } elsif (my $len = $hdr{'content-length'}) {
    read $c, $body, $len;
  }
  put("$req/method", "$method\n");
  put("$req/path", "$path\n");
  put("$req/query", "$query\n");
  put("$req/headers", join('', map { "$_\n" } @raw));
  put("$req/body", $body);

  if ($path eq '/health') { json_answer($c, 200, {status => 'ok'}); return; }
  if (($hdr{authorization} // '') ne "Bearer $key") {
    json_answer($c, 401, {error => {code => 401, message => 'Invalid API Key', type => 'authentication_error'}});
    return;
  }
  my %q = map { my ($k, $v) = split /=/, $_, 2; (udecode($k) => udecode($v // '')) } grep { length } split /&/, $query;
  if ($method eq 'GET' && $path eq '/props' && defined(my $props = slurp("$dir/props"))) {
    answer($c, 200, 'application/json; charset=utf-8', $props);
  } elsif ($method eq 'GET' && $path eq '/props') {
    json_answer($c, 200, {model_path => '/Users/someone/Library/Application Support/Auster/store/stub.gguf',
      model_alias => $alias, total_slots => 1, default_generation_settings => {n_ctx => 4096}});
  } elsif ($method eq 'GET' && $path eq '/v1/models') {
    json_answer($c, 200, {object => 'list', models => [{name => $alias, model => $alias}],
      data => [{id => $alias, object => 'model', owned_by => 'llamacpp', meta => {n_params => 1}}]});
  } elsif ($method eq 'POST' && $path eq '/v1/chat/completions' && -e "$dir/reuse" && setting('refuse', 0) =~ /^(400|404)$/) {
    answer($c, $1, 'application/json; charset=utf-8', odd_error($1));
  } elsif ($method eq 'POST' && $path eq '/v1/chat/completions') {
    my $conv = $hdr{'x-conversation-id'};
    if ($body =~ /"stream"\s*:\s*true/) { stream($c, $req, $conv); }
    elsif (-e "$dir/reuse" && -e "$dir/garble") { answer($c, 200, 'application/json; charset=utf-8', 'not json'); put("$req/done", ''); }
    elsif (-e "$dir/reuse") {
      answer($c, 200, 'application/json; charset=utf-8', $J->encode({choices => [{finish_reason => 'stop', index => 0,
        message => {role => 'assistant', content => "stub answer$TEXT"}}], created => 1796502242, id => 'chatcmpl-stub',
        model => $alias, object => 'chat.completion', system_fingerprint => 'b12359-stub', usage => usage(2),
        timings => timings(2), __verbose => verbose(2)}));
      put("$req/done", '');
    }
    else { json_answer($c, 200, {choices => [{index => 0, message => {role => 'assistant', content => 'stub answer'}}]}); put("$req/done", ''); }
  } elsif ($method eq 'POST' && $path eq '/v1/streams/lookup') {
    my $in = eval { decode_json($body) } // {};
    my @running;
    if (opendir my $d, "$dir/running") { @running = map { unhex($_) } grep { !/^\./ && !/\.tmp$/ } readdir $d; closedir $d; }
    my @out;
    for my $want (@{$in->{conversation_ids} // []}) {
      for my $r (@running) {
        push @out, {conversation_id => $r, is_done => JSON::PP::false, total_bytes => 10, started_at => 1796502242,
          completed_at => 0} if $r eq $want || index($r, "$want\::") == 0;
      }
    }
    push @out, {conversation_id => 'X', is_done => JSON::PP::false, total_bytes => 10, started_at => 1796502242,
      completed_at => 0} if -e "$dir/extra";
    json_answer($c, 200, \@out);
  } elsif ($path eq '/v1/stream' && ($method eq 'GET' || $method eq 'DELETE')) {
    my $id = $q{conv_id} // '';
    my $run = "$dir/running/" . hexid($id);
    if ($method eq 'DELETE') { unlink $run, "$dir/kept/" . hexid($id), "$dir/kept/" . hexid($id) . '.done'; answer($c, 204, '', ''); return; }
    if (-e "$dir/reuse") { my $f = $q{from} // ''; reuse_replay($c, $req, $id, $f =~ /^(\d+)/ ? $1 : 0); return; }
    if (!-e $run) { json_answer($c, 404, {error => {code => 404, message => 'not found', type => 'not_found_error'}}); return; }
    my $chunks = setting('chunks', 5);
    my $gap = setting('gap', 200) / 1000;
    send_all($c, "HTTP/1.1 200 OK\r\nContent-Type: text/event-stream\r\nConnection: close\r\n\r\n");
    for my $i (1 .. $chunks) {
      last unless -e $run;
      if (gone($c) || !send_all($c, "data: {\"choices\":[{\"index\":0,\"delta\":{\"content\":\"again$i \"}}]}\n\n")) {
        put("$req/closed", '');
        last;
      }
      sleep $gap;
    }
    put("$req/done", '');
  } elsif (($method eq 'GET' || $method eq 'HEAD') && page_file($path)) {
    my $type = $path =~ /\.js$/ ? 'application/javascript' : $path =~ /\.json$|\.webmanifest$/ ? 'application/json'
      : $path =~ /\.png$/ ? 'image/png' : $path =~ /\.svg$/ ? 'image/svg+xml' : $path =~ /\.ico$/ ? 'image/x-icon'
      : 'text/html; charset=utf-8';
    my $html = ($path eq '/' ? slurp("$dir/page") : undef) // "<!doctype html><title>stub page $path</title>";
    gzip \$html => \my $gz;
    answer($c, 200, $type, $method eq 'HEAD' ? '' : $gz, 'Content-Encoding: gzip');
  } else {
    json_answer($c, 200, {reached => $path});
  }
}
