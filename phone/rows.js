// The page's rows beside the shared fixture (docs/plans/history.md, section 5, "A document's shape, written out", and
// HM5's comparison). phone/test runs this in the chat page by the test build's `js` way, with `fixture` set before it to
// tests/fixtures/history/conversation.json. It reads the page's own database whole, without changing it, takes the
// conversation changed last and its messages in the tree's order (the root, then each last child), and gives back:
//   tables    the database's tables, by name, sorted
//   kinds     `conversation`, then each message's type/role, in that order
//   differ    for each row whose kind the fixture has too, where its fields, in their order and with their types,
//             differ from the fixture's; and the kinds, where they differ. Empty when none does. The conversation's
//             groupId is left out of both, since the fixture's conversation is in a group and a new one is not; and so
//             is a field whose value is undefined, which the store keeps and JSON.stringify leaves out of a document
//   shapes    each row's kind and its fields, as differ compares them
//   unset     each row's fields whose value is undefined
//   answer    the answer's fields with their types, timings' own with them
//   completionId, reasoningContent, model   the answer's values
//   doc       the conversation's document, as a device sends it: {"conv": ..., "messages": [...]}
const db = await new Promise((ok, no) => {
  const r = indexedDB.open('LlamaUi');
  r.onsuccess = () => ok(r.result);
  r.onerror = () => no(r.error);
});
const tables = [...db.objectStoreNames];
const all = {};
const t = db.transaction(tables, 'readonly');
for (const s of tables) {
  all[s] = await new Promise((ok, no) => {
    const r = t.objectStore(s).getAll();
    r.onsuccess = () => ok(r.result);
    r.onerror = () => no(r.error);
  });
}
db.close();
const conv = (all.conversations ?? []).sort((a, b) => b.lastModified - a.lastModified)[0];
if (!conv) return { tables: tables.sort().join(','), differ: 'no conversation in the page' };
const mine = all.messages.filter((m) => m.convId === conv.id);
const messages = [];
for (let m = mine.find((x) => x.parent === null); m && messages.length <= mine.length; m = mine.find((x) => x.id === m.children.at(-1))) {
  messages.push(m);
}
const type = (v) => (v === null ? 'null' : Array.isArray(v) ? 'array' : typeof v);
const fields = (o, skip = []) =>
  Object.keys(o)
    .filter((k) => !skip.includes(k) && o[k] !== undefined)
    .map((k) => `${k}:${type(o[k])}` + (type(o[k]) === 'object' ? `{${fields(o[k]).join(',')}}` : ''));
const shape = (d) => [['conversation', fields(d.conv, ['groupId'])], ...d.messages.map((m) => [`${m.type}/${m.role}`, fields(m)])];
const kinds = (s) => s.map(([k]) => k).join(' ');
const page = shape({ conv, messages });
const want = shape(fixture);
const differ = [];
if (kinds(page) !== kinds(want)) differ.push(`the rows: the page's ${kinds(page)}; the fixture's ${kinds(want)}`);
for (const [k, f] of page) {
  const w = want.find(([j]) => j === k);
  if (w && f.join(' ') !== w[1].join(' ')) differ.push(`${k}: the page's ${f.join(' ')}; the fixture's ${w[1].join(' ')}`);
}
const unset = ['conversation', ...messages]
  .map((m, i) => [i ? `${m.type}/${m.role}` : 'conversation', Object.keys(i ? m : conv).filter((k) => (i ? m : conv)[k] === undefined)])
  .filter(([, u]) => u.length)
  .map(([k, u]) => `${k}: ${u.join(' ')}`);
const answer = messages.find((m) => m.role === 'assistant') ?? {};
return {
  tables: tables.sort().join(','),
  kinds: kinds(page),
  differ: differ.join(' | '),
  shapes: page.map(([k, f]) => `${k}: ${f.join(' ')}`).join(' | '),
  unset: unset.join(' | '),
  answer: fields(answer).join(' '),
  completionId: String(answer.completionId),
  reasoningContent: String(answer.reasoningContent),
  model: String(answer.model),
  doc: JSON.stringify({ conv, messages }),
};
