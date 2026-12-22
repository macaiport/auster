# T195 (its clause on the offer): `auster pair` with history set aside under the name typed (docs/plans/history.md,
# section 5, "A Mac whose door/ was made anew"; HD19), run as the household runs it against the committed front door
# and the stub engine; the questions answered on a pipe as AU_TTY, or from a file.
# - `auster pair NAME`, with a folder in history/restored/ whose name is NAME: after HD17's yes the offer is made, with
#   the name and the day of the newest conversation, and before any code is shown. Yes gives the folder to the new
#   account whole, and history/restored/ no longer has it. A no, Return alone (asked again, then no) and the end of
#   input leave it where it was, whole, give the account an empty folder, and Terminal names the folder. With no file in
#   its c/, the offer has no day.
# - A name that differs only in case is offered; another name is not, and its folder stays.
# - `auster pair` with no name: a new name at whose device, after its yes, offers the same, and yes gives it.
# (The yes's whole outcome, a device listing every document, is T204's, t204-history-offer.sh.)
# Mutants: T195q (set-aside history given without its yes), T195r (offered under another name), T195s (a no that still
# gives it).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
stub_env
DOOR_HOME=1 . "$TESTS/door-helpers.sh"
. "$TESTS/history-helpers.sh"
export AU_MINT="$ROOT/tools/mint-id" STUB_OPENSSL_RAND_COUNTER="$DW/rand"
trap 'kill $(jobs -p) 2> /dev/null; door_cleanup' EXIT
door_fixture && history_fixture && engine_up && door_up && door_bash_records || { bad "the front door did not start"; done_; }
HI=$DDATA/history
run() { # NAME TTY ARGS -> `auster ARGS` in the background, its questions read from TTY: output $DW/out.NAME, P
  local n=$1 t=$2; shift 2
  : > "$DW/screen.$n"
  HOME="$DH" AU_TTY="$t" AU_SCREEN="$DW/screen.$n" /usr/bin/perl -e '$SIG{INT} = "DEFAULT"; exec @ARGV' \
    /bin/bash "$ROOT/common/auster" "$@" > "$DW/out.$n" 2>&1 7>&- &   # the pipe's writer is the test's alone
  P=$!
}
pipe() { rm -f "$DW/tty"; mkfifo "$DW/tty"; exec 7<> "$DW/tty"; }   # the pipe, held open by the test
say() { printf '%s\n' "$1" >&7; }
shut() { exec 7>&-; }
new_session() {
  local i s
  for i in $(seq 100); do
    for s in $(ls "$DOOR/sessions" 2> /dev/null | grep -E '^[A-Za-z0-9_-]{11}$'); do
      grep -qx -- "$s" "$DW/seen" 2> /dev/null && continue
      echo "$s" >> "$DW/seen"; echo "$s"; return 0
    done
    sleep 0.1
  done
  return 1
}
wait_code() { local i c; for i in $(seq 100); do c=$(grep -Eo 'pair#[0-9a-f]{32}' "$DW/screen.$1" | tail -n 1 | cut -c6-); [ -n "$c" ] && { echo "$c"; return 0; }; sleep 0.1; done; return 1; }
wait_out() { local i; for i in $(seq "${3:-100}"); do grep -qF -- "$2" "$DW/out.$1" 2> /dev/null && return 0; sleep 0.1; done; return 1; }
stop() { kill "$P" 2> /dev/null; wait "$P" 2> /dev/null; }   # a pairing that waits for a device no test brings
outhas() { if grep -qF -- "$2" "$DW/out.$1"; then ok "$3"; else bad "$3: [$2] not in: $(head -c 2500 "$DW/out.$1")"; fi; }
outnot() { if grep -qF -- "$2" "$DW/out.$1"; then bad "$3: $(head -c 2500 "$DW/out.$1")"; else ok "$3"; fi; }
id_of() { local f; for f in "$DOOR"/names/a*; do [ "$(sed -n 's/^label	//p' "$f")" = "$1" ] && echo "${f##*/}"; done; }
whole() { (cd "$1" && find . -type f ! -path './seen/*' ! -name name -exec stat -f '%i %N' {} + | sort -k 2 &&
  find . -type f ! -path './seen/*' ! -name name -exec shasum -a 256 {} + | sort -k 2 && stat -f '%i' .); }
kept() { (cd "$1" && find . -exec stat -f '%i %p %N' {} + | sort -k 3 && find . -type f -exec shasum -a 256 {} + | sort -k 2); }
plant() { # ID LABEL [DAY] -> history/restored/ID/ as the update leaves a folder: a conversation of DAY (none without
  # one), a seen file, a name
  local h=$HI/restored/$1
  mkdir -p -m 700 "$HI/restored"; mkdir -m 700 "$h" "$h/c" "$h/g" "$h/x" "$h/k" "$h/seen"
  if [ -n "${3:-}" ]; then
    hdoc "00000000-1111-4111-8111-${1:1:12}" > "$h/c/$(hash_of "c-$1")"; chmod 600 "$h/c/"*; touch -t "${3}1200" "$h/c/"*
  fi
  rec "$h/seen/dgonegonegone" day 2026-12-01
  rec "$h/name" label "$2"
}
OFFER="Give them to this account?"

# --- yes, after HD17's yes, before any code
AN=aannannannan2; plant "$AN" Ann 20261218; b=$(whole "$HI/restored/$AN")
pipe; run y1 "$DW/tty" pair Ann
wait_out y1 "No account is named Ann." && say yes
wait_out y1 "$OFFER" && ok "auster pair Ann, its yes: the offer" || bad "no offer: $(cat "$DW/out.y1")"
outhas y1 "Conversations kept under the name Ann are on this Mac from an earlier account, last added to on 2026-12-18. Give them to this account? Whoever uses Ann's devices will then see them. [yes/no]" \
  "  ...with the name and the day of the newest conversation"
p=$(grep -n -m 1 'No account is named Ann' "$DW/out.y1" | cut -d: -f1) q=$(grep -n -m 1 "$OFFER" "$DW/out.y1" | cut -d: -f1)
[ -n "$p" ] && [ "$q" -gt "$p" ] && ok "  ...after HD17's question" || bad "  ...lines $p and $q"
[ ! -s "$DW/screen.y1" ] && ok "  ...and before any code is shown" || bad "  ...a code was shown first"
say yes
s=$(new_session) && [ "$(dc_trust "$s")" = 200 ] && wait_code y1 > /dev/null && ok "  ...yes: then the code, once a device trusts the Mac" ||
  bad "  ...no code: $(cat "$DW/out.y1")"
stop; shut
ANN=$(id_of Ann)
[ ! -e "$HI/restored/$AN" ] && same "$(whole "$HI/$ANN" 2>&1)" "$b" "  ...the folder is Ann's new account's, whole, and not in restored/" ||
  bad "  ...still in restored/"

# --- no, Return alone, the end of input: it stays, and the account's folder is empty
nothing() { # RUN ID LABEL WHOLE -> the folder stays as it was, the account made with an empty folder, the folder named
  same "$(kept "$HI/restored/$2" 2>&1)" "$4" "  ...the folder stays in history/restored/, as it was"
  local a; a=$(id_of "$3")
  [ -n "$a" ] && same "$(ls -A "$HI/$a/c" 2>&1)" "" "  ...the account $3 is made, with an empty folder" || bad "  ...no account $3"
  outhas "$1" "They stay on this Mac, in history/restored/$2. Delete that folder in Finder to remove them." "  ...and Terminal names the folder"
}
BO=abobobobobob2; plant "$BO" Bo 20261218; b=$(kept "$HI/restored/$BO")
printf 'yes\nno\n' > "$DW/ans"; run n1 "$DW/ans" pair Bo
wait_out n1 "Keep this window open"; stop
outhas n1 "$OFFER" "auster pair Bo, its yes, then no to the offer"
nothing n1 "$BO" Bo "$b"
CY=acycycycycyc2; plant "$CY" Cy 20261218; b=$(kept "$HI/restored/$CY")
printf 'yes\n\nno\n' > "$DW/ans"; run n2 "$DW/ans" pair Cy
wait_out n2 "Keep this window open"; stop
same "$(grep -c "$OFFER" "$DW/out.n2")" 2 "auster pair Cy, Return alone at the offer: asked again, then no"
nothing n2 "$CY" Cy "$b"
DI=adididididid2; plant "$DI" Di 20261218; b=$(kept "$HI/restored/$DI")
printf 'yes\n' > "$DW/ans"; run n3 "$DW/ans" pair Di
wait_out n3 "Keep this window open"; stop
outhas n3 "$OFFER" "auster pair Di, the end of input at the offer"
nothing n3 "$DI" Di "$b"
GU=agugugugugug2; plant "$GU" Gus; b=$(kept "$HI/restored/$GU")
printf 'yes\nno\n' > "$DW/ans"; run n4 "$DW/ans" pair Gus
wait_out n4 "Keep this window open"; stop
outhas n4 "Conversations kept under the name Gus are on this Mac from an earlier account. Give them to this account? Whoever uses Gus's devices will then see them." \
  "auster pair Gus, no file in its c/: the offer has no day"
nothing n4 "$GU" Gus "$b"

# --- the case of the name; another name
EV=aeveeveeveev2; plant "$EV" Eve 20261218; b=$(whole "$HI/restored/$EV")
printf 'yes\nyes\n' > "$DW/ans"; run c1 "$DW/ans" pair eVE
wait_out c1 "Keep this window open"; stop
outhas c1 "Conversations kept under the name Eve are on this Mac" "auster pair eVE: Eve's offered, the name as it was kept"
E=$(id_of eVE)
[ ! -e "$HI/restored/$EV" ] && same "$(whole "$HI/$E" 2>&1)" "$b" "  ...and yes gives it to eVE" || bad "  ...not given"
FA=afayfayfayfa2; plant "$FA" Fay 20261218; b=$(kept "$HI/restored/$FA")
printf 'yes\nyes\n' > "$DW/ans"; run c2 "$DW/ans" pair Faye
wait_out c2 "Keep this window open"; stop
outnot c2 "$OFFER" "auster pair Faye: Fay's is not offered"
same "$(kept "$HI/restored/$FA")" "$b" "  ...and it stays as it was"
same "$(ls -A "$HI/$(id_of Faye)/c" 2>&1)" "" "  ...Faye's folder is empty"

# --- auster pair, no name: a new name at whose device
HA_=ahalhalhalha2; plant "$HA_" Hal 20261218; b=$(whole "$HI/restored/$HA_")
pipe; run w1 "$DW/tty" pair
s=$(new_session) && [ "$(dc_trust "$s")" = 200 ] && c=$(wait_code w1) && [ "$(dc_pair "$c" "$DW/jw1")" = 200 ] ||
  bad "auster pair, no name: no device paired: $(cat "$DW/out.w1")"
wait_out w1 "Whose device is"; say Hal
wait_out w1 "No account is named Hal." && say yes
wait_out w1 "$OFFER" && ok "auster pair, a new name Hal at whose device, its yes: the offer" || bad "no offer: $(cat "$DW/out.w1")"
say yes
wait_out w1 "to show its number" && ok "  ...yes: then the words on waiting" || bad "  ...$(cat "$DW/out.w1")"
stop; shut
H=$(id_of Hal)
[ ! -e "$HI/restored/$HA_" ] && same "$(whole "$HI/$H" 2>&1)" "$b" "  ...the folder is Hal's, whole" || bad "  ...not given"
done_
