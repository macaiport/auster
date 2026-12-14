# T56: the repo's own registry.tsv passes the gate with the repo's own assets/, and its household lines
# equal A6: sizes, hashes, the 73-byte system prompt c44bab6b...d02e49, the templates (39f03c38...81fdcda
# for order 2; for order 1 f29aa080...e291f4, the model file's own, d579fedf...298f954, taken out by
# scripts/phase-2/gguf-template.py and kept in tests/fixtures/templates/, with its date block replaced
# (BD20)), the test, the figures, the tiers, the temperatures, the recipe and its order. One newline added
# to the system prompt turns the gate red. Order 1's template differs from the model file's own only in its
# date block, which raises nothing and names no year (scripts/phase-2/template-dates.sh renders it
# through the engine; this suite has none). Below A6's seven records (docs/plans/photos.md, sections 4 and 10,
# step 7): the new order 2's build line, order 2's engine, model, assets and settings with PH1's figures (14,140,
# 728 and 434 MiB) and its vision part (unsloth's mmproj-F16.gguf, 878,054,208 bytes, at its commit), and then a
# later order line of three, order 1, the new order 2, order 2, below the earlier one, which stays. Also: the
# lines but those two are the capability fixture's (tests/fixtures/capability/household.tsv, the same ids and
# figures, which stays A6's two builds) but for the values listed below; assets/ holds only files a build names;
# the install tests' copy of the test file is the one that ships. And the rollback on the shipped file, read with
# v0.1.4's programs (tests/fixtures/v0.1.4/) as a Mac on v0.1.4 reads it: the new build accepted, its seven fields
# kept and not read; the later order line read, order 1 first and the new order 2 ahead of order 2; a 64 GB Mac
# serving order 1 says `same`; a 32 GB Mac serving order 2 is offered the new order 2, and back on order 2 with the
# new one held says `same`. Mutants: tests/mutants/T56a (the gate checks the format but not the asset hashes), T56b
# (it accepts an editor's added newline), T56c (a figure in registry.tsv that is not A6's), T56d (the date block
# raises again, as Unsloth's did), and three of registry.tsv itself: T56e (order 2 left out of the later order
# line), T56f (the new order 2 placed first, VD8's (c)) and T56g (the new build line given a field that fails one
# of v0.1.4's patterns).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/registry-helpers.sh"
. "$TESTS/update-helpers.sh"
W=$(mktemp -d "${TMPDIR%/}/t56.XXXXXX")
REAL=$ROOT/registry.tsv
A=$ROOT/assets
BN=b6nvnv5makm7y      # the new order 2: order 2's model with its vision part (docs/plans/photos.md, section 4)
sha() { shasum -a 256 < "$1" | cut -c1-64; }

# --- the gate, with the assets and the tag
V=$(sed -n 's/^AUSTER_SELF_VERSION=//p' "$ROOT/install.sh")   # the version being released, which the release gate holds to its tag
g=$(gate "$REAL" --assets "$A" --tag "$V"); same "$?:$g" 0: "registry.tsv with assets/ and the tag $V, install.sh's version: the gate passes"

# --- A6, field by field: the records but the comments, in the file's order
ENG=82b00abc740160e1b9980e6cc79c117345fa34af058c80e6c0a69aa8ddccde75
MS4=c56fdf063ad8c215c0e56c322383b3fb242189ce9047cdbb3e7dcad11380c1b8
MAG=d3a024d29e0e8f35d9353f5d4f08fc3715406835c8ae1328ce2f3bd212a43434
TPL1=f29aa0803a2d0346a20a384690cf1eb8eef71cdffd90b178751592bfa3e291f4
TPL1_OWN=d579fedfe0a78b11376089da957bbd4299ffb3f95cf827ab00c9cdc77298f954
TPL2=39f03c383413f531fd302c06c7e982ad98c83f0657a8339ae25478ccb81fdcda
SYS=c44bab6bddc7d9f48e834d2120bffeda2aa087b0bb4a2f1c74d17ab103d02e49
MMP=88a9f83ab64365849114ccf13d1b9d61d6d4c7ae2003020025dbc444b2090eb2   # order 2's vision part (photos.md, section 2)
TST=$(sha "$A/household-test.json")
a6=$(
  printf 'auster-registry\t1\t%s\n' "$V"
  rec engine ebv74racygnzm macos-arm64 b12359 llama-b12359-bin-macos-arm64.tar.gz 16907811 $ENG 14
  rec model mjhs5h65av6o4 unsloth/Mistral-Small-4-119B-2603-GGUF bd93c721735aa32c035c0f19e738cb3371fd56ff \
    Mistral-Small-4-119B-2603-UD-IQ3_S.gguf 44407639744 $MS4 apache-2.0 endorsed 1048576
  rec model maw6njwkqcc35 mistralai/Magistral-Small-2509-GGUF 429b90d8a8f0037241db6fab46a20b0f90859b03 \
    Magistral-Small-2509-Q4_K_M.gguf 14334432256 $MAG apache-2.0 publisher 40960
  rec build $B1 ebv74racygnzm mjhs5h65av6o4 $TPL1 $SYS $TST 41923 333 484 23040 0 0.95 m5-max-64gb
  rec build $B2 ebv74racygnzm maw6njwkqcc35 $TPL2 $SYS $TST 13302 665 432 163840 0.7 0.95 m5-max-64gb
  rec recipe $HH household-assistant publisher,endorsed 4 8192 32768
  rec order $HH $B1 $B2
)
want=$(
  printf '%s\n' "$a6"
  rec build $BN ebv74racygnzm maw6njwkqcc35 $TPL2 $SYS $TST 14140 728 434 163840 0.7 0.95 m5-max-64gb \
    unsloth/Magistral-Small-2509-GGUF 77fe877ee8e44eadf97235a1ad77471678eed310 mmproj-F16.gguf 878054208 $MMP apache-2.0 endorsed
  rec order $HH $B1 $BN $B2
)
same "$(grep -v '^#' "$REAL")" "$want" \
  "the household's records equal A6, field by field, order 1 first; then the new order 2 with its vision part, and the later order line of three"
same "$(grep -c . "$REAL") $(grep -c '^#' "$REAL")" "12 2" "twelve lines: the version line, two comments and the nine records"

# --- the capability fixture's lines, but for the placeholder hashes, and for the fixture values its
# README names: the model files' context limits (the files' own: 1,048,576 and 40,960), the Mac label and
# the recipe label (recipes/<label>/, A1); and for its version line, the fixtures' v0.1.0, where the real one names
# the release
sed -e "1s/^auster-registry${T}1${T}v0\.1\.0\$/auster-registry${T}1${T}$V/" \
    -e "s/d54dd73b805021458132f1abadff68e79dde941432f6940c32cdecdeb1190767/$TPL1/" \
    -e "s/41bb822fb2b3768364f4676059d99b4d9115cc958eafe7dac3e6a5e02747faf9/$TST/g" \
    -e "s/${T}endorsed${T}262144\$/${T}endorsed${T}1048576/" -e "s/${T}publisher${T}131072\$/${T}publisher${T}40960/" \
    -e "s/${T}dev-mac-64gb\$/${T}m5-max-64gb/" -e "s/^recipe${T}$HH${T}household${T}/recipe${T}$HH${T}household-assistant${T}/" \
    "$TESTS/fixtures/capability/household.tsv" > "$W/fixture-real.tsv"
same "$(cat "$W/fixture-real.tsv")" "$(grep -v -e '^#' -e "^build${T}$BN${T}" "$REAL" | sed '$d')" \
  "the capability fixture's lines, less the new build line and the later order line, but for the placeholders and the fixture values: the same ids and figures"

# --- the assets: each by its hash, the system prompt as A6 gives it, and nothing a build does not name
same "$(wc -c < "$A/household-system.txt" | tr -d ' ') $(sha "$A/household-system.txt")" "73 $SYS" "the system prompt: 73 bytes, c44bab6b...d02e49"
printf 'You are the household assistant for a family. Answer briefly and plainly.' > "$W/sentence"
cmp -s "$W/sentence" "$A/household-system.txt" && ok "the system prompt is A6's sentence, with no newline" || bad "the system prompt is not A6's sentence"
same "$(sha "$A/mistralai-Ministral-3-14B-Reasoning-2512.jinja")" $TPL2 "order 2's template, by its name: 39f03c38...81fdcda"
P1=$A/unsloth-Mistral-Small-4-119B-2603-dates-fixed.jinja
O1=$TESTS/fixtures/templates/unsloth-Mistral-Small-4-119B-2603.jinja
same "$(sha "$P1") $(wc -c < "$P1" | tr -d ' ')" "$TPL1 9732" "order 1's template, by its name: f29aa080...e291f4, 9,732 bytes"
same "$(sha "$O1") $(wc -c < "$O1" | tr -d ' ')" "$TPL1_OWN 14121" "the model file's own template, kept as a fixture: d579fedf...298f954, 14,121 bytes"
same "$(head -n 1 "$P1")" "$(head -n 1 "$O1")" "order 1's template: its first line is the model file's own"
tail -n +39 "$P1" > "$W/p1-rest"; tail -n +144 "$O1" > "$W/o1-rest"
cmp -s "$W/p1-rest" "$W/o1-rest" && ok "order 1's template: everything after its date block is the model file's own, byte for byte" \
  || bad "order 1's template differs from the model file's own outside its date block"
sed -n '2,38p' "$P1" > "$W/p1-block"
same "$(head -n 1 "$W/p1-block" | cut -c1-14) $(tail -n 1 "$W/p1-block" | cut -c1-27)" "{#- Auster: th {%- set yesterday_date = (y" \
  "order 1's template: lines 2 to 38 are Auster's date block"
same "$(grep -c -e raise_exception -e "'20[0-9][0-9]'" -e "'19[0-9][0-9]'" "$W/p1-block")" 0 \
  "the date block raises nothing and names no year"
named=$(grep '^build' "$REAL" | cut -f5-7 | tr '\t' '\n' | sort -u)
n=0
for f in "$A"/*; do
  n=$((n + 1))
  printf '%s\n' "$named" | grep -qx "$(sha "$f")" || bad "assets/${f##*/} is named by no build"
done
same "$n $(printf '%s\n' "$named" | wc -l | tr -d ' ')" "4 4" "assets/ holds the four files the builds name, and no other"
cmp -s "$A/household-test.json" "$TESTS/fixtures/recipe-test/household-test.json" \
  && ok "the install tests' copy of the test file is assets/household-test.json, byte for byte" \
  || bad "tests/fixtures/recipe-test/household-test.json differs from assets/household-test.json"

# --- one newline added to the system prompt: the gate fails, naming each build
cp -R "$A" "$W/nl"; printf '\n' >> "$W/nl/household-system.txt"
g=$(gate "$REAL" --assets "$W/nl")
same "$?:$g" "1:build $B1: its system-prompt $SYS is not in $W/nl
build $B2: its system-prompt $SYS is not in $W/nl
build $BN: its system-prompt $SYS is not in $W/nl" "an editor's newline added to the system prompt: the gate fails, naming the three builds"
cp -R "$A" "$W/crlf"; printf '\r\n' >> "$W/crlf/household-system.txt"
g=$(gate "$REAL" --assets "$W/crlf"); same "$?" 1 "a CR LF added instead: the gate fails"

# --- the shipped file as a Mac on v0.1.4 reads it (tests/fixtures/v0.1.4/): what holds the rollback (photos.md,
# section 4). T246 and T250 hold the same on install_registry's fixtures; this holds it on registry.tsv
V4=$TESTS/fixtures/v0.1.4
same "$( (ROOT=$V4; jxa "var r = auRegRead(argv[0]), l = r.lines[10];
return [l.kind, l.accepted, l.fields.length, l.extra, (r.builds[argv[1]] || {}).raw === l.raw].join(' ');" "$REAL" $BN) )" "build true 21 7 true" \
  "v0.1.4's reader: the new build line (line 11) accepted, its seven fields kept and not read (extra 7)"
o=$(osascript -l JavaScript "$V4/common/registry.js" "$REAL" "$HH")
same "$(passed_lines "$o"):$(kind "$o" build | awk -F'\t' '{ print $2, $3, $5 }' | paste -sd, -)" ":1 ok $B1,2 ok $BN,3 ok $B2" \
  "  ...nothing passed over, and the later order line the one read: order 1 first, the new order 2 ahead of order 2"
update_env
S=$V4/common/updates.sh GB32=34359738368
fresh; known v0.1.0 "$REAL"; mac_put 53084 $GB64; served $HH $B1 4 32768 "$REAL"
same "$(line_of $HH | cut -f3,4,6,7 | tr '\t' ' ')" "same - - -" "v0.1.4's update check, a 64 GB Mac (GPU limit 53,084 MiB) serving order 1: same"
fresh; known v0.1.0 "$REAL"; mac_put 26000 $GB32; served $HH $B2 4 9216 "$REAL"
same "$(line_of $HH | cut -f3,7 | tr '\t' ' ')" "waiting $BN" \
  "  ...a 32 GB Mac (GPU limit 26,000 MiB) serving order 2: waiting, for the new order 2"
hold_put $HH $BN
same "$(line_of $HH | cut -f3,4,6,7 | tr '\t' ' ')" "same - - -" \
  "  ...the same Mac back on order 2 after auster rollback, the new order 2 held: same"
done_
