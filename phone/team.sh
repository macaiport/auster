# The team that signs the app (docs/plans/phone-app.md, section 9), for phone/install and phone/store: the LLC's, a paid one,
# and never a personal one. $W is the caller's own folder, deleted when it ends.

teams() { # -> one line a team Xcode has saved: id, name, 1 for a personal team or 0
  defaults export com.apple.dt.Xcode - 2> /dev/null | /usr/bin/python3 -I -c 'import plistlib, sys
seen = set()
for l in plistlib.loads(sys.stdin.buffer.read()).get("IDEProvisioningTeamByIdentifier", {}).values():
    for t in l:
        if t["teamID"] not in seen:
            free = t.get("isFreeProvisioningTeam") or t.get("teamType") == "Personal Team"
            seen.add(t["teamID"]); print(t["teamID"], t.get("teamName", ""), 1 if free else 0, sep="\t")'
}

teams_read() { # $W/all, each team Xcode has saved, and $W/teams, the paid ones
  teams > "$W/all"
  awk -F'\t' '$3 == 0' "$W/all" > "$W/teams"
}

team() { # -> TEAM, the one that signs: the one given, or the only paid one there is
  if [ -n "${TEAM:-}" ]; then
    case $TEAM in
    [A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9]) ;;
    *) echo "TEAM=$TEAM is not a team id: ten capital letters and digits" >&2; return 1 ;;
    esac
    if awk -F'\t' -v t="$TEAM" '$1 == t && $3 == 1 {f = 1} END {exit !f}' "$W/all"; then
      echo "TEAM=$TEAM is a personal team, which never signs this app" >&2; return 1
    fi
  else
    case $(wc -l < "$W/teams" | tr -d ' ') in
    0) echo "Xcode has saved no paid team: give TEAM=<its id>. A personal team never signs this app." >&2; return 1 ;;
    1) TEAM=$(cut -f1 "$W/teams") ;;
    *) echo "more than one paid team: give TEAM=<id> (phone/install, alone, lists them)" >&2; return 1 ;;
    esac
  fi
}
