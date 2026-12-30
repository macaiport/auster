# T207: the history script's pure parts (docs/plans/history.md, section 5, "On the device: the script", and section 8),
# door/history.js as it is, run under osascript -l JavaScript with the stand-ins of tests/door-js.js, which reach the
# parts through the script's one hook. Each is synchronous, and none needs the front door.
# - Loaded as a page loads it, with no hook and every global a trap: with no page named in its own address it touches
#   nothing more; with one, before the Mac's state is known, it puts in its wrappers (the page's store's writes,
#   deleteDatabase, fetch), asks the state, and opens no store, reads no storage and leaves no global behind. What the
#   wiring does after that is phone/test's table (section 8). No function the wiring declares has a pure part's name:
#   hoisted, it would stand in for that part through all of the wiring.
# - Its documents are the shared fixture's (tests/fixtures/history/): from the fixture's rows it makes the fixture's
#   conversation byte for byte, in whatever order the rows come and with another conversation's row among them, and the
#   fixture's group; it reads each back into the same rows, and refuses a document whose identity is not the path's.
# - The joining rule, each clause of section 5: children joined; a message both have is this device's when changed here,
#   else the Mac's, and the Mac's when only its children changed here; a message deleted here stays deleted; one deleted on another device is removed here, unless changed
#   here; the row is this device's when it changed it, else the Mac's; currNode is this device's, or the Mac's when this
#   device's was not kept.
# - Applying a pull: a row the notes do not know is kept and marks the conversation; a clean pull removes what the
#   document lacks; a conversation with changes is joined and sent, not overwritten; a document with a message that is
#   here under another conversation, or of another identity, is not applied; a conversation deleted here and not yet
#   sent is not brought back; a group with changes keeps its row.
# - The start's compare: ids the notes lack mark a conversation as changed, and so does a later lastModified, and so does
#   a row whose text is not the note's (a conversation's or a group's); one the
#   store lacks is pulled again, unless deleted here. What is sent: changed ones and new ones, never those kept.
# - The store check, with near misses: another name, another version, a table missing or added, a key changed; the
#   start's marker with all twelve, eleven, an id it does not know, and in other forms; the address in its forms; a
#   connection of the script's closed by an open at a higher version.
# - The watcher's reduction: a completed transaction's calls, each row's last; an aborted one's none; a range's delete
#   and a clear turned into the keys read, a clear and a deleteDatabase never a person's delete.
# - Whose device: notes of another account on this store take off what was carried and hold back the rest, unsent and
#   unknown alike, which is then never sent; the household's the same; notes a household device wrote hold back only
#   what they name; on a household device the notes name what stays, marked, and are deleted only when nothing does;
#   notes of another store take nothing off; a state that names no store decides nothing (the script then touches
#   nothing, on and household alike). The household's account
#   moved to a person's goes on, any other change stops; auster.account written when missing or another.
# - Loading again: by itself only unused, or bare, and with no answer being written, at the tap whatever was, and only
#   once /health answered 200. Bare (section 10b): each thing a person could lose, alone, keeps it false.
# - What the Mac names, in the order it is taken: deletions, groups, conversations from the newest. What is sent: the
#   changed ones before the new ones. How long until the next round, with both its bounds.
# Mutants: T207a (children not joined), T207b (the Mac's message always taken), T207c (a message deleted here brought
# back), T207d (a message deleted on another device brought back), T207e (the row's rule: the Mac's row always), T207f
# (currNode taken from the Mac), T207g (a pull removing rows the notes do not know), T207h (another database's name
# taken), T207i (another version taken), T207j (a table missing taken), T207k (a key changed taken), T207l (the marker
# with eleven of twelve taken as done), T207m (the marker's unknown id taken), T207n (the marker's other form taken),
# T207o (an address of another form taken for none), T207p (the connection not closed on versionchange), T207q (an
# aborted transaction's calls counted), T207r (a clear taken for deletes), T207s (another account's unsent conversation
# sent), T207t (a tab that goes on under another account), T207u (the page loaded while the engine is away), T207v (the
# messages in the order they came), T207w (a document with another conversation's message applied), T207x (ids the notes
# lack not marked at the start), T207y (a later lastModified not marked), T207z (auster.account kept when another),
# T207aa (the script opens the page's store at load), T207ab (a row's text not compared at the start), T207ac (a
# conversation the notes do not know sent to the new account), T207ad (a household device's notes deleted while they
# name a conversation), T207ae (no store taken for another store, on an `on` device), T207af (the same on a household
# device), T207ag (the function that places the lines named as the store check), T207ah (a message given only new
# children kept as this device has it), T207ai (one write of several that did no more taken for all), T207aj (the words
# not compared), T207ak (an empty answer taken for one with words), T207al (a clean pull putting an empty answer over
# one with words), T207am (an answer filled unseen not marked at the start), T207an (a later edit still noted as only
# written under), T207ao (that note lost at a pull). Section 10b's: T207ap (bare left out of again), T207aq (the oldest
# conversation first), T207ar (the groups after the conversations), T207as (the deletions last), T207at to T207ba (bare,
# whatever: the round, the address, what was typed, the message's box, the answer, what is held, what is to be noted,
# the store's conversations), T207bb (bare, the store not read), T207bc (the new sent before the changed), T207bd (every
# 30 seconds while the number shows), T207be (every two seconds for ever), T207bf (every 30 seconds while the engine is
# away).
. "$TESTS/lib.sh"
. "$TESTS/history-helpers.sh"
H() { /usr/bin/osascript -l JavaScript "$TESTS/door-js.js" history "$ROOT/door/history.js" "$HF" "$@" 2>&1; }

bare() { /usr/bin/osascript -l JavaScript "$TESTS/door-js.js" history-bare "$ROOT/door/history.js" "$@" 2>&1; }
same "$(bare | grep -vxE 'touched window\.document(\.currentScript(\.src.*)?)?')" "" \
  "loaded with no hook and no page named where it came from, the script reads that address, then touches nothing more"
B=$(bare "https://test-mac.local/auster/v1/history.js?p=$(printf '%064d' 0 | tr 0 a)")
same "$(printf '%s\n' "$B" | grep -cE 'indexedDB|localStorage|sessionStorage|crypto|^global')" 0 \
  "  ...and with it, before the Mac's state is known, no store is opened, no storage read and no global left"
same "$(printf '%s\n' "$B" | grep -E '=$' | sort | tr '\n' ' ')" "touched window.IDBCursor.prototype.delete= touched \
window.IDBCursor.prototype.update= touched window.IDBFactory.prototype.deleteDatabase= touched \
window.IDBObjectStore.prototype.add= touched window.IDBObjectStore.prototype.clear= touched \
window.IDBObjectStore.prototype.delete= touched window.IDBObjectStore.prototype.put= touched window.fetch= " \
  "  ...its wrappers put in at once: the page's store's writes, deleteDatabase, and fetch"
printf '%s\n' "$B" | grep -q '^touched window\.fetch\.call()$' && ok "  ...and the state asked, by the fetch it kept" ||
  bad "  ...no request: $B"
same "$(H 'H.NOTES + " " + H.NOTES_VERSION + " " + H.MINE')" "AusterHistory 1 auster.account" \
  "its notes are AusterHistory, at version 1, as the pairing page deletes them; its note of the account, auster.account"
# the function that places the lines was once named fit, as the store check is, and in the wiring every store passed
PN=$(sed -n '/^    hook({ DB:/,/});$/p' "$ROOT/door/history.js" | grep -oE '[A-Za-z_]+: [A-Za-z_]+' | sed 's/:.*//' | sort -u)
WN=$(sed -n '/^  function wire(W) {$/,/^  }$/p' "$ROOT/door/history.js" |
  sed -nE 's/^    (async )?function ([A-Za-z_]+)\(.*/\2/p' | sort -u)
same "$(comm -12 <(printf '%s\n' "$PN") <(printf '%s\n' "$WN") | tr '\n' ' ')|$(printf '%s\n' "$PN" | grep -cx fit)|$(
  printf '%s\n' "$WN" | grep -cx line)" "|1|1" \
  "no function the wiring declares takes the name of a part the hook is given (both lists read: fit in one, line in the other)"

# --- the documents: the shared fixture, both ways
same "$(H 'H.conversation(JSON.parse(FC).conv, JSON.parse(FC).messages)')" "$(cat "$HF/conversation.json")" \
  "the fixture's rows make the fixture's conversation, byte for byte"
same "$(H '(function () { var d = JSON.parse(FC), ms = d.messages.slice().sort(function (a, b) { return a.id < b.id ? -1 : 1; });
  ms.push({ children: [], convId: "another", id: "z", parent: null }); return H.conversation(d.conv, ms); })()')" \
  "$(cat "$HF/conversation.json")" "  ...in the store's order of keys too, and with another conversation's row among them"
same "$(H 'H.group(JSON.parse(FG))')" "$(cat "$HF/group.json")" "the fixture's row makes the fixture's group, byte for byte"
same "$(H '(function () { var d = JSON.parse(FC), r = H.read("c", "'"$HF_CONV"'", FC);
  return [JSON.stringify(r.conv) === JSON.stringify(d.conv), r.messages.length,
    r.messages.every(function (x, i) { return JSON.stringify(x) === JSON.stringify(d.messages[i]); })].join(" "); })()')" \
  "true 4 true" "the fixture's conversation reads back into the same rows, field for field"
same "$(H 'JSON.stringify(H.read("g", "'"$HF_GROUP"'", FG)) === FG')" true "  ...and its group into the same row"
same "$(H '(function (key) { return [H.read("c", "c9", FC),
  H.read("c", "'"$HF_CONV"'", FC.replace(key({ convId: "'"$HF_CONV"'" }), key({ convId: "c9" }))),
  H.read("c", "'"$HF_CONV"'", FC.replace(key({ id: "'"$HF_CONV"'" }), key({ ID: "'"$HF_CONV"'" }))),
  H.read("c", "c1", JSON.stringify({ conv: { id: "c1" } })), H.read("c", "c1", JSON.stringify({ conv: { id: "c1" }, messages: [null] })),
  H.read("c", "c1", "not json"), H.read("g", "g9", FG)]; })(function (o) { return JSON.stringify(o).slice(1, -1); })')" \
  "[null,null,null,null,null,null,null]" \
  "a document of another id, a message of another, ID for id, no messages, a message that is no row, no JSON: none read"

# --- the joining rule: as of the last pull the conversation was r, then a, then b
B='m("r", null, ["a"]), m("a", "r", ["b"])'
same "$(H 'ls(H.join({ conv: cv("x"), messages: ['"$B"', m("b", "a", ["x"]), m("x", "b")] },
  { conv: cv("y"), messages: ['"$B"', m("b", "a", ["y"]), m("y", "b")] }, n({ ids: ["r", "a", "b"], changed: ["b", "x"] })))')" \
  "N @x | a=a[b] b=b[x,y] r=r[a] x=x[] y=y[]" "the join: each side's new message kept, under b, its children the two lists joined"
same "$(H 'ls(H.join({ conv: cv("b"), messages: [m("r", null, ["a"]), m("a", "r", ["b"], "A-here"), m("b", "a")] },
  { conv: cv("b"), messages: [m("r", null, ["a"]), m("a", "r", ["b"], "A-mac"), m("b", "a", [], "B-mac")] },
  n({ ids: ["r", "a", "b"], changed: ["a"] })))')" \
  "N @b | a=A-here[b] b=B-mac[] r=r[a]" "  ...a message changed here stays as this device has it; one not changed here is the Mac's"
same "$(H 'ls(H.join({ conv: cv("x"), messages: ['"$B"', m("b", "a", ["x"], "half"), m("x", "b")] },
  { conv: cv("b"), messages: ['"$B"', m("b", "a", [], "whole")] }, n({ ids: ["r", "a", "b"], changed: ["b", "x"], links: ["b"] })))')" \
  "N @x | a=a[b] b=whole[x] r=r[a] x=x[]" "  ...one that was only written under here is the Mac's, with what was written under it"
AN='function (words, kids) { return Object.assign(m("b", "a", kids), { role: "assistant", content: words }); }'
same "$(H '[["", "whole", ["b"]], ["whole", "", []], ["", "", ["b"]]].map(function (w) { var A = '"$AN"'; return ls(H.join(
  { conv: cv("b"), messages: ['"$B"', A(w[0])] }, { conv: cv("b"), messages: ['"$B"', A(w[1])] }, n({ ids: ["r", "a", "b"], changed: w[2] }))).split(" ")[4]; }).join(" ")')" \
  "b=whole[] b=whole[] b=[]" "  ...an answer with nothing in it never stands for one with words, on whichever side it is and whoever changed it"
same "$(H 'ls(H.join({ conv: cv("a"), messages: [m("r", null, ["a"]), Object.assign(m("a", "r"), { role: "system", content: "" })] },
  { conv: cv("a"), messages: [m("r", null, ["a"]), m("a", "r")] }, n({ ids: ["r", "a"], changed: ["a"] })))')" \
  "N @a | a=[] r=r[a]" "  ...but another message emptied here on purpose stays so"
same "$(H 'ls(H.join({ conv: cv("x"), messages: ['"$B"', m("b", "a", ["x"]), m("x", "b")] },
  { conv: cv("a"), messages: [m("r", null, ["a"]), m("a", "r", [])] }, n({ ids: ["r", "a", "b"], changed: ["b", "x"], links: ["b"] })))')" \
  "N @x | a=a[b] b=b[x] r=r[a] x=x[]" "  ...and one deleted on another device meanwhile stays, with what was written under it here"
same "$(H 'ls(H.join({ conv: cv("a"), messages: [m("r", null, ["a"]), m("a", "r", [])] },
  { conv: cv("b"), messages: ['"$B"', m("b", "a")] }, n({ ids: ["r", "a", "b"], changed: ["a"] })))')" \
  "N @a | a=a[] r=r[a]" "  ...a message deleted here stays deleted, and out of its parent's children"
same "$(H 'ls(H.join({ conv: cv("a"), messages: ['"$B"', m("b", "a")] },
  { conv: cv("a"), messages: [m("r", null, ["a"]), m("a", "r", [])] }, n({ ids: ["r", "a", "b"], row: true })))')" \
  "N @a | a=a[] r=r[a]" "  ...a message deleted on another device is removed here"
same "$(H 'ls(H.join({ conv: cv("a"), messages: ['"$B"', m("b", "a", [], "B-here")] },
  { conv: cv("a"), messages: [m("r", null, ["a"]), m("a", "r", [])] }, n({ ids: ["r", "a", "b"], changed: ["b"] })))')" \
  "N @a | a=a[b] b=B-here[] r=r[a]" "  ...unless it was changed here since"
same "$(H '[true, false].map(function (row) { return H.join({ conv: cv("b", "here"), messages: ['"$B"', m("b", "a")] },
  { conv: cv("b", "mac"), messages: ['"$B"', m("b", "a")] }, n({ ids: ["r", "a", "b"], row: row })).conv.name; }).join(" ")')" \
  "here mac" "  ...the conversation's row: this device's when it changed it since its last pull, else the Mac's"
same "$(H 'ls(H.join({ conv: cv("b", "here"), messages: ['"$B"', m("b", "a")] },
  { conv: cv("y", "mac"), messages: ['"$B"', m("b", "a", ["y"]), m("y", "b")] }, n({ ids: ["r", "a", "b"], changed: ["b"] })))')" \
  "mac @b | a=a[b] b=b[y] r=r[a] y=y[]" "  ...currNode this device's, in the Mac's row"
same "$(H 'H.join({ conv: cv("b", "here"), messages: ['"$B"', m("b", "a")] },
  { conv: cv("a", "mac"), messages: [m("r", null, ["a"]), m("a", "r", [])] }, n({ ids: ["r", "a", "b"], row: true })).conv.currNode')" \
  "a" "  ...or the Mac's, when this device's was deleted on another device"

# --- applying a pull
P='function (here, doc, note, owner) { var p = H.apply("c", "c1", JSON.stringify(doc), 4, here, note, owner || {});
  return p.applied ? [p.send, p.note.dirty, p.note.number, p.note.changed.join(), p.note.ids.join(), p.del.join(), ls(p)].join(" ; ") : "not applied"; }'
same "$(H '('"$P"')({ conv: cv("x"), messages: ['"$B"', m("b", "a", ["x"]), m("x", "b")] },
  { conv: cv("b"), messages: ['"$B"', m("b", "a", [], "B2")] }, n({ ids: ["r", "a", "b"] }))')" \
  "true ; true ; 4 ; x ; r,a,b ;  ; N @x | a=a[b] b=B2[x] r=r[a] x=x[]" \
  "a pull: a row the notes do not know is kept and marks the conversation, which is joined and sent"
same "$(H '('"$P"')({ conv: cv("b"), messages: ['"$B"', m("b", "a")] },
  { conv: cv("c"), messages: [m("r", null, ["a"]), m("a", "r", ["c"]), m("c", "a")] }, n({ ids: ["r", "a", "b"] }))')" \
  "false ; false ; 4 ;  ; r,a,c ; b ; N @c | a=a[c] c=c[] r=r[a]" "  ...a clean one writes the Mac's rows and removes what the document lacks"
same "$(H '('"$P"')({ conv: cv("b"), messages: [m("r", null, ["a"]), m("a", "r", ["b"], "A-here"), m("b", "a")] },
  { conv: cv("b"), messages: [m("r", null, ["a"]), m("a", "r", ["b"], "A-mac"), m("b", "a", ["c"]), m("c", "b")] },
  n({ ids: ["r", "a", "b"], dirty: true, changed: ["a"] }))')" \
  "true ; true ; 4 ; a ; r,a,b,c ;  ; N @b | a=A-here[b] b=b[c] c=c[] r=r[a]" "  ...one with changes here is joined and sent, not overwritten"
same "$(H '["", "whole"].map(function (w) { var A = '"$AN"', d = JSON.stringify({ conv: cv("b"), messages: ['"$B"', A(w, [])] });
  var p = H.apply("c", "c1", d, 4, { conv: cv("b"), messages: ['"$B"', A("here", [])] }, n({ ids: ["r", "a", "b"], links: ["a"] }), {});
  return [p.send, p.note.dirty, p.note.empty.join(), p.messages[2].content].join(); }).join(" ")')" \
  "true,true,b,here false,false,,whole" "  ...nor one whose answer has words here and none on the Mac, though the notes know of no change; the note names the empty one"
same "$(H '(function () { var p = H.apply("c", "c1", JSON.stringify({ conv: cv("b"), messages: ['"$B"', m("b", "a")] }), 4,
  { conv: cv("b"), messages: ['"$B"', m("b", "a")] }, n({ ids: ["r", "a", "b"], dirty: true, changed: ["a", "b"], links: ["b"] }), {}); return p.note.links.join(); })()')" \
  "b" "  ...and what was only written under here is still known as that after a pull"
same "$(H '['"$P"'].map(function (f) { var d = { conv: cv("b"), messages: ['"$B"', m("b", "a")] };
  return [f(null, d, null, { b: "c2" }), f(null, d, null, { b: "c1" }).slice(0, 5)].join(" | "); })[0]')" \
  "not applied | false" "  ...not applied when a message of it is here under another conversation; applied when under its own"
same "$(H '(function (d) { return [H.apply("c", "c9", FC, 4, null, null, {}).applied,
  H.apply("c", "c1", d, 4, null, n({ deleted: true, dirty: true }), {}).applied, H.apply("c", "c1", d, 4, null, null, {}).applied];
  })(JSON.stringify({ conv: { id: "c1" }, messages: [] }))')" \
  "[false,false,true]" "  ...nor one of another identity, nor one deleted here and not yet sent; one new to the device is"
same "$(H '[{ dirty: true, row: true }, { dirty: false, row: false }].map(function (note) {
  var p = H.apply("g", "g1", JSON.stringify({ id: "g1", name: "mac" }), 6, { id: "g1", name: "here" }, note, {});
  return p.group.name + " " + p.send; }).join(" | ")')" "here true | mac false" "  ...a group with changes here keeps its row, and is sent"

same "$(H '[[true], [true, false], [false, true], [false]].map(function (w) { var t = w.reduce(function (t, l) { return H.touched(t, "b", l); }, n({ changed: ["a"], links: ["a"] }));
  return t.changed.join("") + ":" + (t.links || []).join(""); }).join(" ")')" "ab:ab ab:a ab:a ab:a" \
  "a message only written under is noted as that, until or unless anything else of it changes, before or after"

# --- the start's compare, and what is sent
same "$(H '(function () { var r = H.compare({ store: "h1", account: "a1", counter: 9, kept: [], docs: {
    "c/c1": n({ ids: ["r", "a"], lastModified: 10 }), "c/c2": n({ ids: ["r"], lastModified: 10 }),
    "c/c3": n({ ids: ["r"], lastModified: 10 }), "c/c4": n({ ids: ["r"], lastModified: 10 }),
    "c/c5": n({ ids: ["r"], deleted: true, dirty: true }), "g/g1": { number: 1, dirty: false, row: false } } },
  { "c/c1": { lastModified: 10, ids: ["r", "a", "x"] }, "c/c2": { lastModified: 12, ids: ["r"] }, "c/c3": { lastModified: 10, ids: ["r"] } });
  return Object.keys(r.notes.docs).map(function (k) { var d = r.notes.docs[k];
    return k + ":" + d.dirty + "/" + (d.changed || []).join() + "/" + d.row; }).join(" ") + " again " + r.again.join(); })()')" \
  "c/c1:true/x/false c/c2:true//true c/c3:false//false c/c5:true//false g/g1:false//false again c/c4" \
  "the start's compare: ids the notes lack mark it as changed, and so does a later lastModified; one the store lacks is pulled again, unless deleted here"
same "$(H '(function () { var J = JSON.stringify, r = H.compare({ store: "h1", account: "a1", counter: 9, kept: [], docs: {
    "c/c1": n({ ids: ["r"], lastModified: 10, text: J({ id: "c1" }) }), "c/c2": n({ ids: ["r"], lastModified: 10, text: J({ id: "c2" }) }),
    "c/c3": n({ ids: ["r"], lastModified: 10 }), "g/g1": { number: 1, dirty: false, row: false, text: J({ id: "g1" }) },
    "g/g2": { number: 1, dirty: false, row: false, text: J({ id: "g2" }) } } },
  { "c/c1": { lastModified: 10, ids: ["r"], row: J({ id: "c1", groupId: "g1" }) }, "c/c2": { lastModified: 10, ids: ["r"], row: J({ id: "c2" }) },
    "c/c3": { lastModified: 10, ids: ["r"], row: J({ id: "c3" }) }, "g/g1": { row: J({ id: "g1", name: "x" }) }, "g/g2": { row: J({ id: "g2" }) } });
  return Object.keys(r.notes.docs).map(function (k) { var d = r.notes.docs[k]; return k + ":" + d.dirty + "/" + d.row; }).join(" "); })()')" \
  "c/c1:true/true c/c2:false/false c/c3:false/false g/g1:true/true g/g2:false/false" \
  "  ...and a row whose text is not the note's, with no later lastModified (a move into a group), a group's too; none without a text"
same "$(H '(function () { var r = H.compare({ store: "h1", account: "a1", counter: 9, kept: [], docs: { "c/c1": n({ ids: ["r", "b"], lastModified: 10, empty: ["b"] }) } },
  { "c/c1": { lastModified: 10, ids: ["r", "b"], filled: ["b"] } }).notes.docs["c/c1"]; return r.dirty + " " + r.changed.join(); })()')" "true b" \
  "  ...and an answer that was empty at the last send and has words now, its row no later"
same "$(H 'H.outbox({ kept: ["c/k"], docs: { "c/a": { dirty: true }, "c/b": { dirty: false } } }, ["c/a", "c/b", "c/k", "c/new"])')" \
  '["c/a","c/new"]' "what is sent: the changed ones and those never carried, not one kept from another account"

# --- the store check, its marker and the address
OK='[{ name: "One", version: 1 }, { name: "LlamaUi", version: 20 }]'
T='{ conversations: "id", messages: "id", groups: "id" }'
same "$(H '[H.fit('"$OK"', null), H.fit('"$OK"', '"$T"')]')" '["",""]' "the store check: b12359's store passes, listed and opened"
same "$(H '[H.fit([{ name: "LlamaUI", version: 20 }, { name: "LlamacppWebui", version: 10 }], null), H.fit([], null)]')" \
  '["db-missing","db-missing"]' "  ...another name, or none: db-missing"
same "$(H 'H.fit([{ name: "LlamaUi", version: 30 }], '"$T"')')" "db-version" "  ...another version: db-version"
same "$(H '[H.fit('"$OK"', { conversations: "id", messages: "id" }), H.fit('"$OK"', { conversations: "id", messages: "id", groups: "id", sessions: "id" })]')" \
  '["table","table"]' "  ...a table missing, or one more: table"
same "$(H 'H.fit('"$OK"', { conversations: "id", messages: "uid", groups: "id" })')" "key" "  ...a key changed: key"
ALL='["localstorage-prefix-v1","idxdb-database-v1","legacy-message-format-v2","theme-key-v1","custom-json-key-v1","mcp-default-enabled-to-config-v1","config-type-normalization-v1","render-keys-unfold-v1","model-org-name-key-v1","mcp-default-overrides-merge-v1","mcp-server-overrides-to-tool-policy-v1","search-chats-default-disabled-v1"]'
MK='function (c, f) { return H.started(JSON.stringify({ version: 1, completed: c, failed: f, lastRun: 1797100000000 })); }'
same "$(H '['"$MK"'].map(function (mk) { var all = '"$ALL"';
  return [H.started(null), mk(all, []), mk(all.slice(1), all.slice(0, 1)), mk(all.slice(1), [])]; })[0]')" \
  "[false,true,true,false]" "the start's marker: none yet; all twelve completed, or one failed, is the start done; eleven is not yet"
same "$(H '('"$MK"')('"$ALL"'.concat("sessions-v1"), [])')" "start" "  ...one more, an id it does not know: start"
same "$(H '[H.started("[]"), H.started("not json"), H.started(JSON.stringify({ completed: "all", failed: [] })),
  H.started(JSON.stringify({ completed: [1], failed: [] }))]')" \
  '["start","start","start","start"]' "  ...a marker of another form: start"
same "$(H '["#/chat/'"$HF_CONV"'", "", "#/", "#/?q=soup", "#/settings", "#/models"].map(H.opened)')" \
  '["'"$HF_CONV"'","","","","",""]' "the address: the conversation open, or none on the page's start and its other pages"
same "$(H '["#/conversation/'"$HF_CONV"'", "#/chat/'"$HF_CONV"'/x", "#/chat/", "#/chat/a?b"].map(H.opened)')" \
  "[null,null,null,null]" "  ...an address of another form: null, which the script tells as address"
same "$(H '(function () { var c = H.hold(conn()), before = c.closed; c.onversionchange({ oldVersion: 1, newVersion: 2 });
  return before + " " + c.closed; })()')" "false true" "a connection of the script's is closed when an open asks a higher version"

# --- the watcher's reduction
RD='function (done, calls) { return H.reduce({ done: done, calls: calls }).map(function (x) { return [x.table, x.id, x.op].join(" "); }).join(", "); }'
same "$(H '('"$RD"')(true, [{ table: "conversations", op: "put", key: "c1" }, { table: "messages", op: "add", key: "m1" },
  { table: "messages", op: "delete", key: "m0" }, { table: "messages", op: "update", key: "m2" }, { table: "elsewhere", op: "put", key: "z" }])')" \
  "conversations c1 put, messages m1 put, messages m0 delete, messages m2 put" \
  "the watcher: a completed transaction's calls on the three tables, a delete of a key a person's"
same "$(H '"[" + ('"$RD"')(false, [{ table: "conversations", op: "put", key: "c1" }, { table: "messages", op: "delete", key: "m0" }]) + "]"')" \
  "[]" "  ...an aborted one's, none"
same "$(H '('"$RD"')(true, [{ table: "messages", op: "delete", keys: ["m1", "m2"] }])')" "messages m1 delete, messages m2 delete" \
  "  ...a range's delete turned into the keys read, each a person's delete"
same "$(H '('"$RD"')(true, [{ table: "messages", op: "clear", keys: ["m1", "m2"] }])')" "messages m1 gone, messages m2 gone" \
  "  ...a clear turned into the keys read, and never a person's delete"
same "$(H '[H.reduce({ done: true, calls: [{ op: "deleteDatabase", name: "LlamaUi" }] }), H.reduce({ done: true, calls: [{ op: "deleteDatabase", name: "Other" }] })]')" \
  '[[{"op":"gone"}],[]]' "  ...nor a deleteDatabase of the page's store; another database's is nothing"
same "$(H '('"$RD"')(true, [{ table: "messages", op: "delete", key: "m1" }, { table: "messages", op: "put", key: "m1" },
  { table: "messages", op: "clear", keys: ["m2", "m3"] }, { table: "messages", op: "put", key: "m2" }])')" \
  "messages m1 put, messages m2 put, messages m3 gone" "  ...each row's last change"
LK='function (calls) { return H.reduce({ done: true, calls: calls.map(function (l) { return { table: "messages", op: "put", key: "m1", links: l }; }) })[0].links === true; }'
same "$(H '[[true], [true, true], [true, false], [false, true], [undefined]].map('"$LK"').join(" ")')" "true true false false false" \
  "  ...a message counts as given only new children when every write of it did no more"
same "$(H '[H.relinked(m("b", "a", []), m("b", "a", ["x"])), H.relinked(m("b", "a", [], ""), m("b", "a", ["x"], "whole")), H.relinked(m("b", "a"), Object.assign(m("b", "a"), { extra: [1] })),
  H.relinked(Object.assign(m("b", "a"), { extra: [1] }), Object.assign(m("b", "a", ["x"]), { extra: [1] })), H.relinked(undefined, m("b", "a"))].join(" ")')" \
  "true false false true false" "  ...which its row before and after says: its words, or a part more, are a change; so is a new message"

# --- whose device
NT='{ store: "h1", account: "aA", counter: 7, kept: ["c/k0"], docs: { "c/c1": { dirty: false }, "c/c2": { dirty: true }, "g/g1": { dirty: false } } }'
AN='function (r, here) { return "drop=" + r.drop.join() + " kept=" + r.notes.kept.join() + " carried=" + Object.keys(r.notes.docs).join() +
  " account=" + r.notes.account + " send=" + H.outbox(r.notes, here).join(); }'
HERE='["c/c1", "c/c2", "c/k0", "c/c3", "g/g1", "g/g3"]' LEFT='["c/c2", "c/k0", "c/c3", "g/g3"]'
same "$(H '('"$AN"')(H.another('"$NT"', "h1", "aB", '"$HERE"'), '"$LEFT"')')" \
  "drop=c/c1,g/g1 kept=c/k0,c/c2,c/c3,g/g3 carried= account=aB send=" \
  "notes of another account: what was carried is taken off, the rest is kept on the device and never sent, those the notes do not know too"
same "$(H '('"$AN"')(H.another('"$NT"', "h1", "aHousehold", '"$HERE"'), '"$LEFT"')')" \
  "drop=c/c1,g/g1 kept=c/k0,c/c2,c/c3,g/g3 carried= account=aHousehold send=" "  ...and so on a device made the household's"
same "$(H '('"$AN"')(H.another('"$NT"', "h2", "aB", ["c/c1", "c/c2", "c/k0"]), ["c/c1", "c/c2", "c/k0"])')" "drop= kept=c/k0 carried= account=aB send=c/c1,c/c2" \
  "  ...notes of another store take nothing off, and what the device holds is sent"
NH='{ store: "h1", account: "aH", household: true, counter: 0, kept: ["c/k0"], docs: {} }'
same "$(H '('"$AN"')(H.another('"$NH"', "h1", "aB", ["c/k0", "c/c4", "g/g4"]), ["c/k0", "c/c4", "g/g4"])')" \
  "drop= kept=c/k0 carried= account=aB send=c/c4,g/g4" \
  "  ...notes a household device wrote hold back only what they name: the household's own go to the person"
same "$(H 'JSON.stringify(H.household('"$NT"', "h1", "aH", '"$HERE"'))')" \
  '{"drop":["c/c1","g/g1"],"notes":{"store":"h1","account":"aH","household":true,"counter":0,"kept":["c/k0","c/c2","c/c3","g/g3"],"docs":{}}}' \
  "on a household device: what was carried is taken off, and the notes, marked a household device's, name what stays"
same "$(H 'JSON.stringify([H.household('"$NT"', "h1", "aH", ["c/c1", "g/g1"]), H.household('"$NH"', "h1", "aH", ["c/c4"]).notes])')" \
  '[{"drop":["c/c1","g/g1"],"notes":null},null]' "  ...and none, to be deleted, when nothing stays: the household's own rows are not named"
same "$(H 'JSON.stringify(H.household('"$NH"', "h1", "aH", ["c/k0", "c/c4"]).notes.kept)')" '["c/k0"]' \
  "  ...and the household's notes, at a later load, kept as they are"
same "$(H 'JSON.stringify([H.another('"$NT"', "", "aB", '"$HERE"'), H.another({ store: null, account: null, counter: 0, kept: [], docs: {} }, undefined, "aA", []),
  H.household('"$NT"', "", "aH", '"$HERE"')])')" '[null,null,null]' \
  "a state that names no store decides nothing: an on state's notes are not reset, nor a household device's dropped"
same "$(H '(function () { var nt = '"$NT"', r = H.another(nt, "h1", "aA"); return r.notes === nt && r.drop.length === 0; })()')" \
  true "  ...notes of this account are left as they are"
same "$(H '[H.stays({ account: "aA" }, { account: "aA" }), H.stays({ account: "aH", household: true }, { account: "aA" }),
  H.stays({ account: "aA" }, { account: "aB" }), H.stays({ account: "aA" }, { account: "aH", household: true }),
  H.stays({ account: "aH", household: true }, { account: "aH2", household: true })]')" "[true,true,false,false,false]" \
  "one tab, one account: the same goes on, and the household's moved to a person's; any other change stops"
same "$(H '(function () { var s = store(), w = []; w.push(H.mine(s, "aA")); w.push(H.mine(s, "aA")); w.push(H.mine(s, "aB"));
  return w.join() + " " + s.writes.join(); })()')" "true,false,true auster.account=aA,auster.account=aB" \
  "auster.account: written when missing, left when the same, written again when another"

# --- loading again
same "$(H '[{}, { used: true }, { writing: true }, { tapped: true, used: true, writing: true }].map(function (s) {
  return [200, 503, undefined].map(function (h) { s.health = h; return H.again(s); }).join("/"); })')" \
  '["load/wait/wait","line/line/line","wait/wait/wait","load/wait/wait"]' \
  "loading again: unused, once /health answers 200; used, the line; while an answer is written, not; tapped, once /health answers 200"
same "$(H '[200, 503].map(function (h) { return H.again({ used: true, bare: true, health: h }); })')" '["load","wait"]' \
  "  ...used and bare, once /health answers 200"

# --- a device's first pull (section 10b)
BARE='function (d) { var s = { first: true, hash: "#/", typed: false, box: false, writing: false, held: 0, pend: 0,
  ids: ["a", "b"], brought: { a: true, b: true, z: true } }; Object.keys(d).forEach(function (k) { s[k] = d[k]; }); return H.bare(s); }'
same "$(H '[{}, { hash: "" }, { hash: "#/?new_chat=true" }, { ids: [] }].map('"$BARE"')')" "[true,true,true,true]" \
  "bare: on its first pull, at its start, nothing typed or touched, and every conversation in its store the script's"
for x in 'not the first pull:first: false' 'a conversation open:hash: "#/chat/be2409ff-cb77-4d9c-8a1c-18fcddd4d872"' \
  'its settings open:hash: "#/settings"' 'something typed:typed: true' "the message's box touched:box: true" \
  'an answer being written:writing: true' 'a document held:held: 1' 'a change to be noted:pend: 1' \
  'a conversation of its own:ids: ["a", "mine"]' 'the store not read:ids: null'; do
  same "$(H '('"$BARE"')({ '"${x#*:}"' })')" false "  ...not with ${x%%:*}"
done
same "$(H 'H.arrange([{ kind: "c", id: "c3", number: 3 }, { kind: "c", id: "c4", number: 4 }, { kind: "g", id: "g5", number: 5 },
  { kind: "c", name: "d6", number: 6, deleted: true }, { kind: "g", id: "g7", number: 7 }, { kind: "g", name: "d8", number: 8, deleted: true },
  { kind: "c", id: "c9", number: 9 }]).map(function (x) { return x.id || x.name; }).join()')" "d6,d8,g5,g7,c9,c4,c3" \
  "what the Mac names is taken in this order: deletions, groups, then conversations from the newest"
same "$(H 'H.outbox({ kept: [], docs: { "c/b": { dirty: true }, "c/c": { dirty: false }, "g/g": { dirty: true } } },
  ["c/new1", "c/b", "c/new2", "c/c", "g/new", "g/g"]).join()')" "c/b,g/g,c/new1,c/new2,g/new" \
  "what is sent: first what was carried and changed here, then the new, each in the order it came"
same "$(H '[{ state: "waiting", eager: 0 }, { state: "waiting", eager: 299999 }, { state: "waiting", eager: 300000 }, { state: "on", eager: 0 },
  { state: "on", away: true, eager: 299999 }, { state: "on", away: true, eager: 300000 }, { state: "on", quick: true, eager: 300000 },
  { state: "off", code: "household", loaded: 119999, eager: 0 }, { state: "off", code: "household", loaded: 120000, eager: 0 },
  { state: "off", code: "declined", loaded: 0, eager: 0 }, { eager: 0, loaded: 0 }].map(H.pause)')" \
  "[2000,2000,30000,30000,2000,30000,1000,5000,30000,30000,30000]" \
  "the next round: in two seconds while the number shows or only the engine is away, for five minutes; else as before"
done_
