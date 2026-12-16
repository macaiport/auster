# T248 (docs/plans/photos.md, sections 4, 6 and 7): the engine job's arguments for a build with a vision part. For order
# 2's model with the stand-in part V ($IBV, at two people and 32,768): T70's list with `--mmproj <the part's sha256>`
# straight after `-m`, and nothing else new; for order 2 without a part, T70's list. Neither holds
# --media-allow-private-urls, --mmproj-url, --video-ffmpeg-dir or --media-path. A serving whose build line has 17 fields,
# or whose part's sha256 has 63 characters, is `../x` or holds a space: no start, engine-hash. The part missing from
# store/, and the model missing: no start, engine-hash, each with its sentence. The UI config is exactly four keys,
# maxImageMPixels the number 1 last, for the build with a part and for the one without.
# Mutants: tests/mutants/T248a (--mmproj passed to every build), T248b (passed to none), T248c (the part's file name passed
# in place of its sha256), T248d (the setting left out), T248e (the setting written as "1"), T248f (written only for builds
# with a part), T248g (the missing part not checked).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
job_install
install_registry "$FX/registry.tsv" v0.1.0 "$IB1" "$IBV" "$IB2"   # serving_put's lines, $IBV's among them
cp -Rp "$DATA" "$W/pristine-0"
t2=$(shasum -a 256 < "$FX/assets/order-2.jinja" | cut -c1-64)
list() { # [VISION SHA256] -> T70's list, with --mmproj after -m when a part is given
  printf '%s\n' -m "$SB" ${1:+--mmproj "$1"} --alias "Assistant" -c 65536 -np 2 --host 127.0.0.1 --port "$EP" \
    --api-key-file ../door/engine.keys --offline --no-slots --no-webui-mcp-proxy \
    --cors-origins "http://127.0.0.1:$EP" --jinja --chat-template-file "$t2" \
    --ui-config-file "../builds/$IR/ui-config.json" --temp 0.7 --top-p 0.95 --fit off -ngl all --no-cache-idle-slots --cache-ram 8192
}
UI='{"systemMessage":"You are the household assistant for a family. Answer briefly and plainly.\n","showMessageStats":false,"customJson":"{\"tools\":[]}","maxImageMPixels":1}'

started() { # LABEL BUILD [VISION SHA256] -> the engine job started the engine with that build's list, and the UI config
  engine_job; engine_wait
  same "$EJ_CODE" starting "$1: start says starting"
  if [ -n "$EJ_START" ]; then
    same "$(cat "$EJ_START/args")" "$(list ${3:+"$3"})" "$1: the engine's arguments are the list, in order"
    for o in --media-allow-private-urls --mmproj-url --video-ffmpeg-dir --media-path; do
      if grep -qx -- "$o" "$EJ_START/args"; then bad "$1: it passes $o"; else ok "$1: it never passes $o"; fi
    done
  else
    bad "$1: the engine did not start: $(tail -n 5 "$W/engine-job.out")"
  fi
  same "$(cat "$DATA/builds/$IR/ui-config.json")" "$UI" "$1: the UI config is four keys, maxImageMPixels the number 1 last"
  engine_job_end
}

refused() { # LABEL [SENTENCE] -> the engine job started nothing and said engine-hash, with SENTENCE when given
  : > "$W/engine-job.out"
  engine_job; engine_wait
  same "$EJ_CODE" engine-hash "$1: not started, and start says engine-hash"
  same "$(starts)" "$NSTARTS" "$1: no engine started"
  [ -z "${2:-}" ] || { grep -qF "engine-hash: $2" "$W/engine-job.out" && ok "$1: it says \"$2\"" ||
    bad "$1: it does not say \"$2\": $(tail -n 3 "$W/engine-job.out")"; }
  engine_job_end
}

reset() { engine_job_end; rm -rf "$DATA"; cp -Rp "$W/pristine-0" "$DATA"; }

field() { # LINE FIELD VALUE -> that field of that line of serving
  awk -F'\t' -v OFS='\t' -v l="$1" -v f="$2" -v v="$3" 'NR == l { $f = v } { print }' "$DATA/builds/$IR/serving" > "$W/s" &&
    cat "$W/s" > "$DATA/builds/$IR/serving"
}

# --- the build with a part, and the one without
serving_put "$IBV" "$IMB" 2 32768
same "$(shasum -a 256 < "$DATA/store/$SV" | cut -c1-64)" "$SV" "the fixture: the part V in store/ under its sha256"
started "order 2 with its vision part" "$IBV" "$SV"
reset; serving_put "$IB2" "$IMB" 2 32768
started "order 2 without a part" "$IB2"
grep -qx -- --mmproj "$EJ_START/args" && bad "  ...it passes --mmproj" || ok "  ...and never --mmproj"

# --- a build line out of form: no start
reset; serving_put "$IBV" "$IMB" 2 32768
sed -n 2p "$DATA/builds/$IR/serving" | cut -f1-17 > "$W/b17"
awk -v b="$(cat "$W/b17")" 'NR == 2 { print b; next } { print }' "$DATA/builds/$IR/serving" > "$W/s" && cat "$W/s" > "$DATA/builds/$IR/serving"
same "$(sed -n 2p "$DATA/builds/$IR/serving" | awk -F'\t' '{ print NF }')" 17 "the fixture: a build line of 17 fields"
refused "a build line of 17 fields, its part cut short"
for v in "${SV%?}:a part's sha256 of 63 characters" "../x:a part's sha256 of ../x" "${SV:0:32} ${SV:33}:a part's sha256 holding a space"; do
  reset; serving_put "$IBV" "$IMB" 2 32768
  field 2 19 "${v%%:*}"
  refused "${v#*:}"
done

# --- a file missing from store/
reset; serving_put "$IBV" "$IMB" 2 32768
chmod 644 "$DATA/store/$SV"; rm -f "$DATA/store/$SV"
refused "the part missing from store/" "the model's vision part is missing."
reset; serving_put "$IBV" "$IMB" 2 32768
chmod 644 "$DATA/store/$SB"; rm -f "$DATA/store/$SB"
refused "the model missing from store/" "the model is missing."
done_
