# T246 (docs/plans/photos.md, sections 4 and 11): a build's vision part in the registry. A build line of 21 fields is
# read with its part, and one of 14 as today. One of 21 whose seven are all `-` is read as a build with no part, and a
# field 22 after them is kept and not read. A line of 15 to 20 fields, with `-` in some of the seven and not all, or with
# a part's field that fails its pattern (a repository with `..`, a size with a letter), is passed over with its reason,
# and the order line that names it after it. The report's fields 34 to 40 are the part, or `-` each for a build with no
# part however its line spelled it. A part whose tier the recipe does not allow rules the build out as `tier`. The gate
# fails 15 and 22 fields, and writes a `uses vision` record for a build not withdrawn. With v0.1.4's files
# (tests/fixtures/v0.1.4/): the new build accepted, its seven fields kept and not read, its raw line byte for byte; and,
# with vision.tsv's order of three (order 1, the new order 2, order 2), an update check on a Mac serving order 1 says
# `same`, and one on a Mac where order 1 does not fit, serving order 2, says `waiting` for the new order 2 with a
# download of 0, since that reader counts the model and the engine alone and both are held (the part's 878 MB is the new
# driver's to say, at step 5). The fixture keeps the old order line above the new one.
# Mutants: tests/mutants/T246a (the part's fields not matched), T246b (17 fields read as a build with no part), T246c
# (seven `-` passed over), T246d (the part's tier not judged) and T246e (the gate taking any count).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/registry-helpers.sh"
. "$TESTS/update-helpers.sh"
update_env
V=$REG/vision.tsv V4=$TESTS/fixtures/v0.1.4
BN=bfgebr6zlpqjq                 # vision.tsv's new build: order 2's engine, model and assets, and a vision part
NEW=$(sed -n 9p "$V")            # its line, of 21 fields
PART=$(printf '%s\n' "$NEW" | cut -f15-21)
DASH="-${T}-${T}-${T}-${T}-${T}-${T}-"
line9() { awk -v l="$1" 'NR == 9 { print l; next } { print }' "$V" > "$2"; }   # LINE OUT -> vision.tsv, line 9 that LINE
of() { kind "$1" build | awk -F'\t' -v b="$2" '$5 == b' | cut -f"$3"; }        # OUTPUT BUILD FIELDS -> those of its build line

same "$(grep -n '^order' "$V" | cut -d: -f1 | paste -sd, -)" 8,10 "the fixture keeps the old order line (8) above the new one (10)"
same "$(sed -n 8p "$V" | cut -f3-):$(sed -n 10p "$V" | cut -f3-)" "$B1$T$B2:$B1$T$BN$T$B2" "  ...order 1 and order 2, then order 1, the new order 2 and order 2"

# --- this tree's reader
o=$(reader "$V" "$HH")
same "$(passed_lines "$o"):$(kind "$o" build | cut -f2,3,5 | tr '\t\n' ' ')" ":1 ok $B1 2 ok $BN 3 ok $B2 " \
  "vision.tsv: every line read, and the later order line's three builds offered, the new one second"
same "$(of "$o" $BN 34-40)" "$PART" "a build line of 21 fields: read with its part, the report's fields 34 to 40"
same "$(of "$o" $BN 5-17)" "$(printf '%s\n' "$NEW" | cut -f2-14)" "  ...and its first 14 as a build's"
same "$(of "$o" $B1 34-40)" "$DASH" "a build line of 14 fields, as today: - in each of fields 34 to 40"
same "$(jxa "var r = auRegRead(argv[0]);
return [r.builds[argv[1]].vision.size + 1, r.builds[argv[1]].vision.tier, String(r.builds[argv[2]].vision), r.lines[8].extra].join(' ');" "$V" $BN $B1)" \
  "878054209 endorsed null 0" "  ...the part's size read as a number, its tier, no part for the line of 14, and nothing kept unread"

# Seven - and then a field 22; the passed over; the tier: one start of the reader for them all
line9 "$(printf '%s\n' "$NEW" | cut -f1-14)$T$DASH${T}later=1" "$W/dash.tsv"
files="$W/dash.tsv"
for n in 15 16 17 18 19 20; do line9 "$(printf '%s\n' "$NEW" | cut -f1-$n)" "$W/n$n.tsv"; files="$files $W/n$n.tsv"; done
part9() { # FIELD VALUE NAME -> vision.tsv with field FIELD of line 9 set to VALUE, as W/NAME.tsv
  line9 "$(printf '%s\n' "$NEW" | awk -F'\t' -v OFS='\t' -v n="$1" -v v="$2" '{ $n = v; print }')" "$W/$3.tsv"; files="$files $W/$3.tsv"
}
part9 16 - commit-dash
line9 "$(printf '%s\n' "$NEW" | cut -f1-14)$T-$T-$T-$T-$T-$T-${T}endorsed" "$W/tier-only.tsv"; files="$files $W/tier-only.tsv"
part9 15 unsloth/.. repository-dots
part9 18 878e6 size-letter
part9 21 third-party tier-third
out=$(each "$HH" $files)

s=$(section "$out" "$W/dash.tsv")
same "$(passed_lines "$s"):$(of "$s" $BN 3,34-40 | tr '\t' ' ')" ":ok - - - - - - -" \
  "21 fields, the seven all -, and a field 22: a build with no part, - in each of fields 34 to 40"
same "$(printf '%s\n' "$s" | awk -F'\t' -v b=$BN '$1 == "raw" && $2 == b && $3 == "build"' | cut -f4-)" "$(sed -n 9p "$W/dash.tsv")" \
  "  ...its raw line whole, the field 22 in it"
same "$(jxa "var r = auRegRead(argv[0]); return [String(r.builds[argv[1]].vision), r.lines[8].extra].join(' ');" "$W/dash.tsv" $BN)" "null 1" \
  "  ...its part null, and the field after the 21st kept and not read (extra 1)"
passed9() { # FILE REASON LABEL -> line 9 passed over for REASON, the order naming it after it; order 1 and 2 offered
  local s; s=$(section "$out" "$1")
  same "$(passed_lines "$s"):$(kind "$s" passed | awk -F'\t' '$2 == 9 { print $4 }'):$(kind "$s" build | cut -f5 | paste -sd, -)" \
    "9,10:$2:$B1,$B2" "$3"
}
for n in 15 16 17 18 19 20; do
  passed9 "$W/n$n.tsv" "a vision part cut short ($n fields, of 14 or 21)" "a build line of $n fields: passed over, cut short; the earlier order stands"
done
passed9 "$W/commit-dash.tsv" "field 16 (vision commit) is -, and fields 15 to 21 are not all -" "the part's commit -, the rest given: passed over"
passed9 "$W/tier-only.tsv" "field 15 (vision repository) is -, and fields 15 to 21 are not all -" "six - and a tier: passed over, naming the first -"
passed9 "$W/repository-dots.tsv" "field 15 (vision repository) fails its pattern" "the part's repository unsloth/..: passed over"
passed9 "$W/size-letter.tsv" "field 18 (vision size) fails its pattern" "the part's size 878e6: passed over"
s=$(section "$out" "$W/tier-third.tsv")
same "$(passed_lines "$s"):$(kind "$s" build | cut -f3,5 | tr '\t\n' ' '):$(taken "$s")" ":ok $B1 tier $BN ok $B2 :$B1" \
  "a part whose tier (third-party) the recipe does not allow: the build is ruled out as tier, its model's allowed"

# --- the gate
g=$(gate "$V"); same "$?:$g" 0: "the gate passes vision.tsv"
uses() { osascript -l JavaScript "$ROOT/tools/check-registry.js" "$ROOT" "$1" | grep "^uses${T}vision${T}"; }
same "$(uses "$V")" "uses${T}vision${T}$BN${T}$(printf '%s\n' "$NEW" | cut -f15-19)" \
  "it writes one uses vision record: the build, then its part's repository, commit, file, size and sha256"
extend "$V" "$W/withdrawn.tsv" "$(rec withdraw $BN quality)"
same "$(gate "$W/withdrawn.tsv"; echo "$?"):$(uses "$W/withdrawn.tsv")" "0:" "  ...and none for a build withdrawn"
g=$(gate "$W/n15.tsv"); same "$?:$(printf '%s\n' "$g" | head -1)" "1:line 9: a vision part cut short (15 fields, of 14 or 21)" "the gate fails a build line of 15 fields"
line9 "$NEW${T}later=1" "$W/n22.tsv"
g=$(gate "$W/n22.tsv"); same "$?:$g" "1:line 9: too many fields (22 of 14 or 21)" "the gate fails one of 22, though a Mac reads it"
g=$(gate "$W/dash.tsv"); same "$?:$g" "1:line 9: too many fields (22 of 14 or 21)" "  ...the seven - and a field 22 too"

# --- v0.1.4's reader (the fixture): the new line is a build it reads, its seven kept and not read
same "$( (ROOT=$V4; jxa "var r = auRegRead(argv[0]), l = r.lines[8];
return [l.accepted, l.fields.length, l.extra, r.builds[argv[1]].raw === l.raw].join(' ');" "$V" $BN) )" "true 21 7 true" \
  "v0.1.4's reader: the new build accepted, its seven fields kept and not read (extra 7)"
o=$(osascript -l JavaScript "$V4/common/registry.js" "$V" "$HH")
same "$(printf '%s\n' "$o" | awk -F'\t' -v b=$BN '$1 == "raw" && $2 == b && $3 == "build"' | cut -f4-)" "$NEW" "  ...its raw line byte for byte"
same "$(kind "$o" build | awk -F'\t' '{ print $2, $3, $5, NF }' | paste -sd, -)" "1 ok $B1 33,2 ok $BN 33,3 ok $B2 33" \
  "  ...the three offered in the new order, each with the 33 fields it knows"

# --- v0.1.4's update check (common/updates.sh, which reads with the readers beside it), on vision.tsv
S=$V4/common/updates.sh
fresh; known v0.1.0 "$V"; mac_put 53084 $GB64; served $HH $B1 4 32768 "$V"
same "$(line_of $HH | cut -f3,4,6,7 | tr '\t' ' ')" "same - - -" "v0.1.4, a 64 GB Mac serving order 1: same"
fresh; known v0.1.0 "$V"; mac_put 27648 $GB36; served $HH $B2 4 15360 "$V"
mkdir -p "$W/store"
for h in "$(sed -n 4p "$V" | cut -f7)" "$(sed -n 2p "$V" | cut -f7)"; do printf 'held\n' > "$W/store/$h"; done   # model B and the engine
same "$(line_of $HH | cut -f3,4,6,7,8 | tr '\t' ' ')" "waiting - - $BN 0" \
  "v0.1.4, a 36 GB Mac where order 1 does not fit, serving order 2: waiting for the new order 2, a download of 0"
rm -rf "$W/store"
same "$(line_of $HH | cut -f7,8 | tr '\t' ' ')" "$BN $(( $(sed -n 4p "$V" | cut -f6) + $(sed -n 2p "$V" | cut -f6) ))" \
  "  ...and with neither held, the model's and the engine's sizes: the figure leaves the part out"
done_
