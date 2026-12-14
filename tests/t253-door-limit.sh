# T253: the 16 MiB (docs/plans/photos.md, sections 7 and 11), the committed front door against the stub engine that
# listens, with a paired device's credential.
# - A chat request of 16 MiB less one byte, holding a picture, reaches the stub engine with the picture's string
#   unchanged (its sha256) and the body equal as JSON to the one sent.
# - A request within the limit sent chunked, with no Content-Length, arrives whole, with a Content-Length that is its
#   size and no Transfer-Encoding. Chunked is HTTP/1.1's: over HTTP/2, curl would put the chunks' framing in the body.
# - One of 16 MiB and one byte is refused 413 too_large, sent with a Content-Length and sent chunked without one, and
#   the stub engine sees nothing of either.
# Mutants: T253a (the limit not applied), T253b (the limit applied only to a declared length), T253c (a chunked
# request passed on chunked).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
MAX=16777216
door_fixture && engine_up && door_up || { bad "the front door did not start"; done_; }
c=$(door_code "$HA" - "$(door_session)")
[ "$(dc_pair "$c" "$DW/j")" = 200 ] && A=$(dc_cred "$DW/j") && [ -n "$A" ] && ok "a device paired" ||
  { bad "pairing failed"; done_; }
body() { # SIZE FILE -> a chat request of exactly SIZE bytes, a picture padding it out
  /usr/bin/perl -e 'my ($n, $f) = @ARGV;
    my $head = q({"messages":[{"role":"user","content":[{"type":"text","text":"What is this?"},{"type":"image_url","image_url":{"url":"data:image/jpeg;base64,);
    my $tail = q("}}]}],"stream":false,"max_tokens":8,"temperature":0.15});
    my $pad = $n - length($head) - length($tail);
    my @c = ("A" .. "Z", "a" .. "z", 0 .. 9, "+", "/");
    my $img = join "", map { $c[$_ % 64] } 0 .. $pad - 1;
    open my $o, ">", $f or die; print $o $head, $img, $tail; close $o;' "$1" "$2"
}
picture() { /usr/bin/perl -ne 'print $1 if /"url":"(data:image\/[^"]*)"/' "$1" | shasum -a 256 | cut -c1-64; }
asjson() { # FILE -> its JSON, canonical, with the picture's string set aside (JSON::PP reads 16 MiB slowly)
  /usr/bin/perl -MJSON::PP -e 'local $/; my $t = <STDIN>; $t =~ s/"data:image\/[^"]*"/"PICTURE"/;
    my $v = eval { decode_json($t) }; print defined $v ? JSON::PP->new->canonical->encode($v) : "not json"' < "$1"
}
chat() { # FILE [CURL ARGS] -> the status
  local f=$1; shift
  dc /v1/chat/completions -o "$DW/a" -w '%{http_code}' -H "Authorization: Bearer $A" -H 'Content-Type: application/json' \
    --data-binary @"$f" "$@"
}
seen() { requests_to /v1/chat/completions | wc -l | tr -d ' '; }

# 16 MiB less one byte
body $((MAX - 1)) "$DW/under"
same "$(wc -c < "$DW/under" | tr -d ' ')" $((MAX - 1)) "the request is 16 MiB less one byte"
same "$(chat "$DW/under")" 200 "  ...and is answered"
r=$(requests_to /v1/chat/completions | tail -n 1)
[ -n "$r" ] && same "$(picture "$r/body")" "$(picture "$DW/under")" "  ...the picture's string reached the stub engine unchanged" ||
  bad "  ...the stub engine saw nothing"
same "$(asjson "$r/body")" "$(asjson "$DW/under")" "  ...in a body equal as JSON to the one sent"
same "$(grep -ci '^content-length:' "$r/headers")" 1 "  ...with a Content-Length"

# chunked, within the limit
n=$(seen)
same "$(chat "$DW/under" --http1.1 -H 'Transfer-Encoding: chunked')" 200 "the same sent chunked, with no Content-Length, is answered"
same "$(seen)" $((n + 1)) "  ...reaching the stub engine once"
r=$(requests_to /v1/chat/completions | tail -n 1)
same "$(asjson "$r/body")" "$(asjson "$DW/under")" "  ...whole"
same "$(picture "$r/body")" "$(picture "$DW/under")" "  ...its picture unchanged"
same "$(tr -d '\r' < "$r/headers" | sed -n 's/^[Cc]ontent-[Ll]ength: //p')" "$(wc -c < "$r/body" | tr -d ' ')" \
  "  ...with a Content-Length that is its size"
same "$(grep -ci '^transfer-encoding:' "$r/headers")" 0 "  ...and no Transfer-Encoding"

# 16 MiB and one byte
body $((MAX + 1)) "$DW/over"
n=$(seen)
same "$(chat "$DW/over")" 413 "a request of 16 MiB and one byte with a Content-Length is refused"
case "$(cat "$DW/a")" in *'"too_large"'*) ok "  ...too_large" ;; *) bad "  ...with [$(cat "$DW/a")]" ;; esac
same "$(chat "$DW/over" --http1.1 -H 'Transfer-Encoding: chunked')" 413 "the same sent chunked, with no Content-Length, is refused"
case "$(cat "$DW/a")" in *'"too_large"'*) ok "  ...too_large" ;; *) bad "  ...with [$(cat "$DW/a")]" ;; esac
same "$(seen)" "$n" "the stub engine sees nothing of either"
done_
