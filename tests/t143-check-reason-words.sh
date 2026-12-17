# T143 (the conventions' audit, its second pass, 2026-11-28; docs/conventions.md section 2, "Fixed sentences"; B3 step 13,
# B6): when the server check is not answered, its reason says the last start of the door job (door/start), and when the
# front door started, of the engine job, in a fixed sentence for each code the check matches, the code after it in
# parentheses and never alone (as `auster status` says it, T142). `auster restart`, the stub launchctl starting both
# jobs' real programs, meets each code in turn. The door job's, which the check reads first (docs/plans/front-door.md,
# section 10): this Mac behind another router (other-router), with a port that shows none (not-home), with no port that has an address (no-network), and a `.local`
# name no certificate can name (cert). The engine job's, the front door serving: the engine's key file emptied (keys),
# the stub engine never listening at its port (starting: both started, the question not answered), and the template
# changed in store/ (engine-hash); and behind another router with the door job held back (its stub hook taken away, so
# that door/start is older than the run), the engine job's own not-home. Each run exits 4 and names `auster status`.
# Under the home rule the line before the check says "on the home network", as before v0.1.2.
# Mutants: tests/mutants/T143a (each code said alone, as before), T143b (the sentence for keys without its code), T143c
# (no sentence for engine-hash).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
. "$TESTS/job-helpers.sh"
. "$TESTS/command-helpers.sh"
cmd_install
engine_up
kf="$DATA/door/engine.keys"
T=$(sed -n 2p "$DATA/builds/$IR/serving" | cut -f5)   # the template

why() { # CODE WORDS LABEL -> the check of the `auster restart` just run was not answered, for the reason WORDS (CODE)
  same "$RC" 4 "$3: auster restart, its check not answered: exit 4"
  outsays "The server did not answer its check within 3 s: $2 ($1)." "  ...it says why in a sentence, the code after it"
  outsays "\`auster status\` says how the engine's last start went." "  ...and names auster status"
  grep -qE "last start says|: $1\.\$" "$W/out" && bad "  ...the code alone" || ok "  ...never the code alone"
}

# --- the door job's codes, read first
STUB_NET_ROUTER_MAC=0:0:5e:0:53:2 AU_SERVER_CHECK_SECS=3 auster restart
why other-router "this Mac is on a network Auster doesn't know, so the door job did not start the front door" "behind another router"
outsays "Auster's server is restarting. Checking it on the home network..." "  ...and its first line says where the check is made, the home rule's words"

STUB_NET_IF= AU_SERVER_CHECK_SECS=3 auster restart
why no-network "this Mac had no network connection, so the door job did not start the front door" "no port with an address"

mv "$DATA/door/name" "$W/name"
AU_SERVER_CHECK_SECS=3 auster restart
why name "the record of the front door's address cannot be read, so the door job did not start the front door" "door/name missing"
mv "$W/name" "$DATA/door/name"

mv "$DATA/door/tls/server.crt" "$W/server.crt"; mv "$DATA/door/tls/ca.key" "$W/ca.key"
AU_SERVER_CHECK_SECS=3 auster restart
why cert "the front door's certificate could not be made, so the door job did not start the front door" "no certificate, and no key to make one with"
mv "$W/server.crt" "$DATA/door/tls/server.crt"; mv "$W/ca.key" "$DATA/door/tls/ca.key"

# --- the engine job's codes, the front door serving
cp -p "$kf" "$W/engine.keys"; : > "$kf"
AU_SERVER_CHECK_SECS=3 auster restart
why keys "the engine's key file (door/engine.keys) or its port (door/ports) cannot be used, so the engine job did not start the engine" "the key file emptied"
cat "$W/engine.keys" > "$kf"

engine_set "port=$EP" behaviour nolisten
AU_SERVER_CHECK_SECS=3 auster restart
why starting "the engine and the front door started, but the recipe's question through the front door was not answered" "an engine that never listens"
engine_set "port=$EP" behaviour ok

cp -p "$DATA/store/$T" "$W/template"
chmod 644 "$DATA/store/$T"; printf '{# one more line #}\n' >> "$DATA/store/$T"
AU_SERVER_CHECK_SECS=3 auster restart
why engine-hash "a check the engine job makes at every start failed, so it did not start the engine" "the template changed"
cat "$W/template" > "$DATA/store/$T"; chmod 444 "$DATA/store/$T"

mv "$STUB_LAUNCHCTL_DIR/hooks/$DJOB" "$W/door-hook"   # launchd starts no new front door: door/start stays older than the run
STUB_NET_ROUTER_MAC=0:0:5e:0:53:2 AU_SERVER_CHECK_SECS=3 auster restart
why not-home "this Mac is not on the home network Auster was installed on, so the engine job did not start the engine" "behind another router, the door job held back"
mv "$W/door-hook" "$STUB_LAUNCHCTL_DIR/hooks/$DJOB"
done_
