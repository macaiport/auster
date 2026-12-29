# T290 (docs/plans/history.md, section 9, step 5): the suite's stub engine stands in for the engine as phone/test needs it,
# asked directly on 127.0.0.1 with the engine's key.
# - With DIR/pagedir, a folder of gzipped files made here as phone/page.pl lays out the engine's own page: each path that
#   names a file gets that file's bytes as they are, byte for byte, with Content-Encoding gzip, an ETag that is the
#   sha256 of those bytes, and Cache-Control no-cache for `/`, sw.js, the manifest, _app/version.json and build.json, a year
#   and immutable for the rest; `/` alone with Cross-Origin-Opener-Policy same-origin and Cross-Origin-Embedder-Policy
#   require-corp, as the engine sends its page; 304 with no body to an If-None-Match that names the ETag, 200 to another; 415 asked without
#   gzip; HEAD with the same headers and no body. A path it does not name, a name with a dot first and one that climbs out
#   get the stand-in, and so does `/` without DIR/pagedir.
# - /health answers 200, 503 with the engine's words while DIR/away is there, and 200 once it is gone.
# - With DIR/full and DIR/reasoning, a streamed answer's chunks are b12359's: one id for all, the model, the object, the
#   time and the build on each; the role first, the reasoning, then the answer, and a last chunk with finish_reason,
#   usage and timings; timings on every chunk when asked timings_per_token, and on the last alone when not. Without
#   DIR/full the stream is as it was.
# Mutants: T290a (the ETag of the bytes unpacked), T290b (no 304), T290c (no 415), T290d (every file no-cache), T290e
# (/health 200 while away), T290f (no id in the chunks), T290g (no reasoning_content), T290h (no timings on the last
# chunk), T290i (the page's bytes gzipped again), T290j (/ without its two headers), T290k (every file with them).
. "$TESTS/lib.sh"
. "$TESTS/door-helpers.sh"
door_fixture && engine_up || { bad "the stub engine did not start"; done_; }
KEY=$(head -n 1 "$DOOR/engine.keys")
get() { # PATH [CURL ARGS] -> status; the body in $DW/b, the headers in $DW/h
  local p=$1; shift
  rm -f "$DW/b"; : > "$DW/b"   # curl writes no file for an answer with no body
  /usr/bin/curl -sS --max-time 20 -o "$DW/b" -D "$DW/h" -w '%{http_code}' -H "Authorization: Bearer $KEY" "$@" "http://127.0.0.1:$EPORT$p"
}
hdr() { tr -d '\r' < "$DW/h" | sed -n "s/^$1: //Ip"; }
sha() { shasum -a 256 ${1:+"$1"} | cut -c1-64; }   # [FILE], or what comes in

P="$DW/page"
mkdir -p "$P/_app/immutable/assets"
printf '<!doctype html><html><head><title>A page made up for T290</title></head><body>%s</body></html>' "$(printf 'x%.0s' $(seq 300))" > "$DW/index"
printf 'self.addEventListener("install", () => {});' > "$DW/sw"
printf 'console.log("a bundle made up for T290");' > "$DW/bundle"
printf '{"version":"stub"}' > "$DW/version"
printf '@layer base { body { color: #000; } }' > "$DW/css"
gzip -c -9 < "$DW/index" > "$P/index.html"
gzip -c -9 < "$DW/sw" > "$P/sw.js"
gzip -c -1 < "$DW/bundle" > "$P/_app/immutable/bundle.Made-up1.js"
gzip -c < "$DW/version" > "$P/_app/version.json"
gzip -c < "$DW/css" > "$P/_app/immutable/assets/bundle.Made-up2.css"
gzip -c < "$DW/sw" > "$P/.hidden.js"
printf 'secret' > "$DW/climb.js"

same "$(get / -H 'Accept-Encoding: gzip')" 200 "without DIR/pagedir, / answers"
cmp -s "$DW/b" "$P/index.html" && bad "with the folder's index before the folder is named" || ok "with the stand-in"
printf '%s\n' "$P" > "$ER/pagedir"

for f in index.html:/:no-cache:text/html sw.js:/sw.js:no-cache:application/javascript \
  _app/version.json:/_app/version.json:no-cache:application/json \
  _app/immutable/bundle.Made-up1.js:/_app/immutable/bundle.Made-up1.js:'public, max-age=31536000, immutable':application/javascript \
  _app/immutable/assets/bundle.Made-up2.css:/_app/immutable/assets/bundle.Made-up2.css:'public, max-age=31536000, immutable':text/css; do
  n=${f%%:*} rest=${f#*:}; p=${rest%%:*} rest=${rest#*:}; cc=${rest%%:*} type=${rest#*:}
  same "$(get "$p" -H 'Accept-Encoding: gzip, deflate, br')" 200 "$p answers"
  cmp -s "$DW/b" "$P/$n" && ok "  ...with the folder's $n, byte for byte" || bad "  ...not $n byte for byte"
  same "$(hdr ETag)" "\"$(sha "$P/$n")\"" "  ...its ETag the sha256 of those bytes"
  same "$(hdr Content-Encoding)|$(hdr Cache-Control)" "gzip|$cc" "  ...gzipped, Cache-Control $cc"
  case "$(hdr Content-Type)" in "$type"*) ok "  ...a $type" ;; *) bad "  ...its type is [$(hdr Content-Type)]" ;; esac
  [ "$p" = / ] && want='same-origin|require-corp' || want='|'
  same "$(hdr Cross-Origin-Opener-Policy)|$(hdr Cross-Origin-Embedder-Policy)" "$want" "  ...its two process headers [$want]"
done
same "$(gunzip -c < "$DW/b" | sha)" "$(sha "$DW/css")" "and the bytes unpack to what was put there"

E="\"$(sha "$P/index.html")\""
same "$(get / -H 'Accept-Encoding: gzip' -H "If-None-Match: $E")" 304 "asked again with its ETag: 304"
same "$(wc -c < "$DW/b" | tr -d ' ')|$(hdr ETag)" "0|$E" "  ...with no body, and the ETag"
same "$(get / -H 'Accept-Encoding: gzip' -H "If-None-Match: \"$(sha "$P/sw.js")\"")" 200 "with another ETag: 200"
same "$(get /)" 415 "asked without gzip: 415"
same "$(get /sw.js -H 'Accept-Encoding: deflate')" 415 "  ...and with another encoding"
cmp -s "$DW/b" "$P/sw.js" && bad "  ...and the file came all the same" || ok "  ...and the file does not come"
printf 'HEAD / HTTP/1.1\r\nHost: 127.0.0.1\r\nAuthorization: Bearer %s\r\nAccept-Encoding: gzip\r\nConnection: close\r\n\r\n' "$KEY" |
  nc 127.0.0.1 "$EPORT" > "$DW/raw"
/usr/bin/perl -0ne '($h, $b) = split /\r\n\r\n/, $_, 2; print $h; open my $f, ">", "$ARGV.body"; print $f $b' "$DW/raw" > "$DW/h"
same "$(head -n 1 "$DW/h" | tr -d '\r')" "HTTP/1.1 200 OK" "HEAD / answers"
same "$(wc -c < "$DW/raw.body" | tr -d ' ')|$(hdr ETag)|$(hdr Content-Encoding)" "0|$E|gzip" "  ...with its headers and no body"

for p in /other.js /.hidden.js /../climb.js /_app/../sw.js; do
  get "$p" -H 'Accept-Encoding: gzip' --path-as-is > /dev/null
  [ -z "$(hdr ETag)" ] && ! cmp -s "$DW/b" "$P/.hidden.js" && ! cmp -s "$DW/b" "$P/sw.js" && ! grep -q secret "$DW/b" &&
    ok "$p is not one of the folder's: the stand-in" || bad "$p was answered from the folder: [$(hdr ETag)]"
done

same "$(get /health)" 200 "/health answers 200"
: > "$ER/away"
same "$(get /health)|$(cat "$DW/b")" '503|{"error":{"code":503,"message":"Loading model","type":"unavailable_error"}}' \
  "with DIR/away, 503 and the engine's words while it loads"
rm "$ER/away"
same "$(get /health)|$(cat "$DW/b")" '200|{"status":"ok"}' "and 200 once DIR/away is gone"

chat() { # BODY-END -> the stream's data lines in $DW/s
  /usr/bin/curl -sS -N --max-time 20 -H "Authorization: Bearer $KEY" -H 'Content-Type: application/json' \
    -d "{\"messages\":[{\"role\":\"user\",\"content\":\"Say hello.\"}],\"stream\":true$1}" \
    "http://127.0.0.1:$EPORT/v1/chat/completions" | sed -n 's/^data: //p' > "$DW/s"
}
each() { # CODE -> a line for each chunk of $DW/s but [DONE], CODE's result on $c, the chunk
  /usr/bin/perl -MJSON::PP -ne 'next if /^\[DONE\]$/; my $c = decode_json($_); my $d = $c->{choices}[0]{delta};
    print eval($code), "\n"; BEGIN { $code = shift @ARGV; @ARGV = ("$ENV{DW}/s") } sub q_ { defined $_[0] ? $_[0] : "-" }' "$1"
}
export DW
printf '0\n' > "$ER/gap"; printf '3\n' > "$ER/chunks"
chat ''
same "$(tr '\n' '|' < "$DW/s")" \
  '{"choices":[{"index":0,"delta":{"content":"word1 "}}]}|{"choices":[{"index":0,"delta":{"content":"word2 "}}]}|{"choices":[{"index":0,"delta":{"content":"word3 "}}]}|[DONE]|' \
  "without DIR/full the stream is as it was"
: > "$ER/full"; printf '2\n' > "$ER/reasoning"
chat ''
same "$(wc -l < "$DW/s" | tr -d ' ')" 8 "with DIR/full and two of reasoning: the role, two, three, the last and [DONE]"
same "$(tail -n 1 "$DW/s")" '[DONE]' "  ...ending in [DONE]"
same "$(each 'join ",", sort keys %$c' | sort -u | tr '\n' '|')" \
  'choices,created,id,model,object,system_fingerprint|choices,created,id,model,object,system_fingerprint,timings,usage|' \
  "  ...each chunk with id, model, object, created and the build, and the last with timings and usage"
same "$(each '$c->{id}' | sort -u | wc -l | tr -d ' ')|$(each '$c->{id}' | head -n 1 | cut -c1-9)" '1|chatcmpl-' "  ...one id for all, the engine's form"
same "$(each '$c->{object} . " " . $c->{model}' | sort -u)" 'chat.completion.chunk bstubstubstub' "  ...a chunk of the stub's model"
same "$(each 'q_($d->{role}) . " " . q_($d->{reasoning_content}) . " " . q_($d->{content}) . " " . q_($c->{choices}[0]{finish_reason})' | tr '\n' '|')" \
  'assistant - - -|- thought1  - -|- thought2  - -|- - word1  -|- - word2  -|- - word3  -|- - - stop|' \
  "  ...the role, the reasoning, the answer, then stop"
same "$(each 'join ",", map { "$_=" . (ref $c->{timings}{$_} ? "?" : "n") } sort keys %{$c->{timings} || {}}' | tail -n 1)" \
  'cache_n=n,predicted_ms=n,predicted_n=n,predicted_per_second=n,predicted_per_token_ms=n,prompt_ms=n,prompt_n=n,prompt_per_second=n,prompt_per_token_ms=n' \
  "  ...the last chunk's timings, b12359's nine"
same "$(each '$c->{timings}{predicted_n} // "-"' | tr '\n' ' ')" '- - - - - - 5 ' "  ...and no other chunk's, not asked timings_per_token"
chat ',"timings_per_token":true'
same "$(each '$c->{timings}{predicted_n} // "-"' | tr '\n' ' ')" '0 1 2 3 4 5 5 ' "asked timings_per_token, every chunk has them"
rm "$ER/reasoning"
chat ''
same "$(each 'q_($d->{reasoning_content})' | sort -u | tr '\n' ' ')" '- ' "without DIR/reasoning, no reasoning"
done_
