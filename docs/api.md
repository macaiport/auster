# What a client talks to: Auster's API, version 1

This is everything a client of an Auster server uses: how a device comes to trust the Mac, how it pairs, the
credential it then holds, and the paths it may ask for. It is the document phase 7 waits for (`SPEC.md`): a client is
written against this page and nothing else, and the suite's test client (`tests/door-client.sh`) uses only what it
says. It describes the front door of phase 4 (`docs/plans/front-door.md`, section 11) as built in `door/`.

Placeholders: `<name>.local` is Auster's own address on the home network, made at install and kept however the Mac is
renamed (`docs/plans/own-address.md`), `<address>` the Mac's IP address there, `<https port>` the front door's HTTPS
port and `<old port>` the port v0.1 served on. All four are the Mac's own; the codes `auster pair` shows carry them.

## 1. The three listeners

| Listener | Where | What it answers |
|---|---|---|
| HTTPS | `https://<name>.local:<https port>`, on the home network | the trust probe, pairing, the API and the chat page (section 5) |
| Trust | `http://<address>:<old port>` and `http://<name>.local:<old port>` | the trust step only (section 3), never the API |
| Loopback | `http://127.0.0.1:<old port>`, on the Mac itself | pairing by `auster open`, the API and the chat page; not `/start` or `/trusted` |

- **Each listener answers only to a `Host` that is one of its own names,** as listed above with the port; any other
  `Host` gets `421 Refused.` A client must use the `.local` name for HTTPS, since the certificate names nothing else.
- **TLS 1.2 at least.** The certificate is issued by the Mac's own authority (section 2), which is the only trust a
  client needs and the only one it should use for this server.
- **Plain HTTP on the HTTPS port** is answered only to send the client to HTTPS: a `GET` or `HEAD` whose `Host` is
  `<name>.local:<https port>` and which carries no `Authorization` gets `308` to `https://<name>.local:<https port>`
  with the same path and query; any other plain request gets `400` and the words "This port speaks HTTPS only. Use
  the address that starts with https://." (or `Refused.` for another `Host`). Nothing in plain HTTP reaches the API,
  and no answer carries `Strict-Transport-Security`. A client that sent its credential in plain HTTP has sent it
  across the network in the clear.
- **Every answer carries `Auster-API-Version: 1`** (section 7).

## 2. Trusting the Mac

The Mac makes its own certificate authority at install: a root, whose key is deleted once it has signed, and an
intermediate constrained to `.local` names, which signs the front door's certificate. A client trusts the root:

- `GET http://<name>.local:<old port>/auster.mobileconfig`: an Apple configuration profile holding the root,
  for iPhone, iPad and Mac;
- `GET http://<name>.local:<old port>/auster.crt`: the root alone, DER, for Android and computers.

Both come over plain HTTP, so a client checks what it installed against the Mac: the pairing link carries the
fingerprint of the front door's key (section 4), and `auster pair` shows the root's SHA-256 on the Mac's screen.

## 3. The trust step, on the trust listener

`auster pair`, run at the Mac, makes a session and shows a code (a QR code) holding
`http://<address>:<old port>/start#<session>.<fingerprint>`, where `<session>` is 11 characters of base64url.

- `GET /` and `GET /start`: the trust page. Its script reads the session from the fragment, which never reaches the
  server, and probes the two images below every 3 seconds.
- `GET /ping`: a 1×1 GIF, `Cache-Control: no-store`, by the Mac's name over plain HTTP: it loads when the device can
  reach `<name>.local`.
- `GET /auster.mobileconfig` and `GET /auster.crt`: section 2.

Only `GET` and `HEAD` are answered (`405` otherwise), and a path not listed gets `404`. A request carrying an `Origin`
that is not this listener's own (`http://` and either of its names with the port) gets `403`, `/ping` alone excepted.

On the HTTPS listener, `GET /trusted?s=<session>&n=<counter>` answers the same GIF, `no-store`, for any `s`; it loads
only on a device that trusts the Mac. When `s` is a session `auster pair` made, the request marks it trusted, and
`auster pair` then shows the pairing code. `n` only defeats caches. Each address may make 30 such requests at once and
one more each second; past that, `429`.

## 4. Pairing

Once the session is trusted, `auster pair` shows a second code holding
`https://<name>.local:<https port>/pair#<code>.<fingerprint>`:

- `<code>` is 32 lowercase hex characters. It is good once, for five minutes, while `auster pair` runs; `auster pair`
  replaces it on screen when it runs out.
- `<fingerprint>` is the SHA-256 of the front door's public key (the DER `SubjectPublicKeyInfo` of its certificate),
  base64url with no padding, for a client to compare with the key it meets.

`GET /pair` is the pairing page, which posts the code for a browser. Any client may post it itself:

```
POST /pair
Content-Type: application/json

{"code": "<code>", "touch": false, "was": "", "replace": false, "check": false}
```

`touch` says whether the device has a touch screen (an iPad's Safari presents itself as a Mac); `was` is the account the
device was last paired for, the `account` of the answer it had then, or nothing; `replace` is the answer to
`other-account` below; `check` asks whether the Mac would pair, and pairs nothing. The body is at most 4,096 bytes. Each
address may post 10 times at once and once more every 6 seconds, a check counted as a post. The answers:

| Status | Body | Meaning |
|---|---|---|
| 200 | `{"paired": true, "account": "<id>"}`, with `"pin": "<four digits>"` on the HTTPS listener when the account is a person's | A device is made for the code's account, and `Set-Cookie` carries its credential (section 5). `pin` is the number the device shows, for whoever runs the Mac to type there (section 9) |
| 200 | `{"paired": true, "already": true, "account": "<id>"}` | The request's cookie is already a device of that account: nothing is made, and the code is spent |
| 200 | `{"ok": true}` | With `"check": true`: every test the pairing runs has passed, and the pairing would be made. Nothing is made or spent, no cookie is set, and `auster pair` sees nothing. A check is refused as the pairing would be, with the answers below |
| 200 | `{"already": true}` | With `"check": true`, from a device already of the code's account: there is nothing to remove. The code is kept, for the pairing without `check` that follows |
| 403 | `{"error": "unknown"}` | No such code, or it ran out, or `auster pair` ended, or it is not good on this listener |
| 409 | `{"error": "used"}` | The code was used by another device; `auster pair` names that device |
| 409 | `{"error": "other-account", "from": "household\|person\|gone", "to": "household\|person"}` | The request's cookie is a device of another account, or `was` names another account; posting again with `"replace": true` removes that device, if there still is one, and pairs this one. `to` is the kind of the code's account. `from` is the kind of the account the Mac knows the device by, or `gone` when the Mac has no record of the device and only `was` speaks |
| 429 | `{"error": "busy"}` | Too many tries from this address |
| 415 | `{"error": "json"}` | The body is not `application/json` |
| 400 | `{"error": "body"}` | The body does not parse |
| 500 | `{"error": "failed"}` | The Mac could not write the device's record |

**What a client keeps of a person goes with their pairing.** A client that keeps conversations on the device, as the chat
page does, says so before it asks, and on the yes removes them before it pairs: it posts the `replace` with `"check":
true`, removes what it kept once that is answered `ok`, and posts the `replace` alone once nothing is left (at once,
removing nothing, when it is answered `already`). So the Mac pairs only a device that has been emptied, and a removal
that stops leaves the device's pairing as it was: as before, or refused. **One way keeps them: `from` `household` with `to`
`person`,** a shared device made one person's own. The client then removes nothing, its conversations go to that
person's account once the device is confirmed (section 9), and its question says that whoever runs the Mac can then read
them. Every other pair, and an answer without `from` and `to`, clears. **It keeps the `account` it was answered with,
beside the conversations, and sends it as `was` with the next code:** a device that was revoked has no cookie the Mac
knows, so without `was` the Mac can't tell that the conversations on it are another person's. The pairing page does all
of this for a browser: it removes every database of the Mac's address, then its own notes of what was carried last,
looks again, and only then removes its settings, which say whose the device was. It stops with its words and a button to
try again, which starts from the check, when something could not be removed or is still there, and with its words alone
when a step of the removal goes 15 seconds without an answer; either way it pairs nothing. A replace refused after the
removal writes no account, and one with no answer for 15 seconds says what was removed and no more, since the Mac may
still pair the device when its answer comes. A door from before `check` pairs at once and answers `paired`: the page then removes what it kept
after the pairing, as before. It shows a `pin` for two seconds and goes on to the chat page.

The device's kind (iPhone, iPad, Android, Mac or browser) is read from its `User-Agent` and `touch`; its label is the
one `auster pair` was given, or its kind and the time.

**On the Mac itself,** `auster open` pairs a browser on the loopback listener: its code works there alone, and a code of
`auster pair` works on the HTTPS listener alone. A device paired on the loopback listener is good there alone, since
every program on the Mac can reach `127.0.0.1`.

## 5. The credential

A credential is 64 lowercase hex characters. It names one device of one account, and is sent one of two ways:

- **the cookie** the pairing set, which a browser keeps: `__Host-auster` on the HTTPS listener (`Secure; HttpOnly;
  SameSite=Lax`, `Path=/`, `Max-Age` 400 days), `auster-local` on the loopback listener. It is set again, with a new
  `Max-Age`, when its use is recorded, at most once an hour;
- **`Authorization: Bearer <credential>`,** for a client that is not a browser, which takes the credential from the
  cookie that `POST /pair` set.

A request carrying the cookie is judged by it, whatever else it carries. A credential stops working when the Mac
revokes its device (`auster device revoke`) or removes its account (`auster account remove`): its next request is
refused, and an answer streaming to it is cut off within about a second.

**Requests from another site** (section 12 of the plan): a request carrying `Origin` must carry exactly one, this
listener's own (`https://<name>.local:<https port>`, or `http://127.0.0.1:<old port>`); a request other than `GET` or
`HEAD` that carries the cookie must carry it; and a `GET` or `HEAD` carrying the cookie whose `Sec-Fetch-Site` is
`cross-site` or `same-site` must be a top-level navigation. A request with a Bearer credential and no cookie needs no
`Origin`. Each refusal is `403`, `another_site`.

## 6. The paths, on the HTTPS and loopback listeners

| Request | Credential | Answer |
|---|---|---|
| `GET /health` | none | the engine's own answer; `503` with `Auster-Reason: no_room` while another program on the Mac holds the memory the engine needs (section 8) |
| `GET /pair`, `POST /pair` | none | section 4 |
| `GET /trusted?s=&n=` | none | section 3; HTTPS listener only |
| `GET /auster/v1/whoami` | yes | `{"account": {"id", "label"}, "device": {"id", "label", "kind"}, "mac"}`, the account and device the credential names (the person's, once a shared device has been moved to a person's account: section 9), and the name the household gave the Mac in its System Settings, at most 40 characters. `mac` is to be shown, as plain text, and never used to find or recognise a Mac: it can change, and two Macs can have the same. It is absent when the Mac's name cannot be shown |
| `POST /v1/chat/completions` | yes | the OpenAI-style chat API of llama.cpp's server, streamed (`"stream": true`, server-sent events) or not; the body at most 16 MiB and judged before the engine sees it (below) |
| `GET /v1/models` | yes | the engine's list, with `path` and `model_path` taken out, its model named by the recipe's public id when asked with a key, and `Assistant`, the engine's name, for the chat page (its cookie), which shows the list to people |
| `GET /props` | yes | the engine's, with `model_path` taken out wherever it is, and `modalities.video` set to `false` where the engine gives it; `modalities.vision` is the engine's own, `true` when the build serving has a vision part |
| `GET /v1/stream?conv_id=<id>[&from=<n>]` | yes | a kept answer replayed (below); a `from` that is not 1 to 18 digits gets `400`, `invalid_request` |
| `DELETE /v1/stream?conv_id=<id>` | yes | a kept answer stopped |
| `POST /v1/streams/lookup` | yes | `{"conversation_ids": [<id>, ...]}`: the device's own kept answers among those ids; a body that does not parse gets `400`, `invalid_request` |
| `GET` or `POST /tools` | yes | `403`, `{"error": {"message": "this feature is disabled", "type": "feature_disabled"}}`, as the engine answers with its tools off |
| `GET` the chat page | yes | `/`, any path under `/_app/` or `/recommended-mcp/`, and a path of one segment ending `.js`, `.json`, `.webmanifest`, `.png`, `.svg` or `.ico`; each answer, whatever its status, carries `Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline'; worker-src 'self' blob:; connect-src 'self'; style-src 'self' 'unsafe-inline'; font-src 'self' data:; img-src 'self' data: blob:; media-src 'self' data: blob:; object-src 'none'; base-uri 'none'; form-action 'self'; frame-ancestors 'none'`, so that the page runs scripts from the Mac alone, its requests reach the Mac alone, and nothing an answer names at another address, a picture for one, is fetched. On the HTTPS listener `/` and `/sw.js` are the front door's own (section 9) |
| `GET /auster/v1/history.js?p=<sha256>` | yes | HTTPS listener only: the script that carries a person's conversations, or one that does nothing (section 9) |
| `GET`, `PUT`, `DELETE`, `POST` under `/auster/v1/history/` | yes | HTTPS listener only: a person's conversations kept on the Mac (section 9) |

`GET` covers `HEAD` throughout. **Every other path and method is refused** with the words of section 8, matched whole
and never by prefix: among them `/completion`, `/infill`, `/tokenize`, `/detokenize`, `/apply-template`, `/slots`,
`/metrics`, `POST /props`, `POST /lora-adapters`, `POST /v1/chat/completions/control` and `POST
/v1/chat/completions/input_tokens`, and any path written with percent escapes.

**What the engine never sees:** the front door takes `Cookie`, `Authorization`, `Origin`, `Proxy-Authorization`,
`Forwarded`, `X-Forwarded-For`, `X-Forwarded-Host`, `X-Forwarded-Proto` and `Referer` off every request it passes, and
puts the engine's own key on. On a chat, `GET /v1/stream`, `/props`, `/v1/models` and the lookup, whose answers it
rewrites, it also takes off `Accept-Encoding`, so they come plain. The chat page comes gzipped, as the engine serves it,
but for `/` on the HTTPS listener (section 9).

**A chat request's body, judged whole** (`docs/plans/photos.md`, section 7). The front door reads the body of
`POST /v1/chat/completions` whole, up to 16 MiB (16,777,216 bytes), before the engine sees any of it:

- A body over 16 MiB is refused `413`, `too_large`, whether it declared its length or came chunked without one.
- It must be one JSON object, with nothing but white space after it. Anything else (not JSON, a list, two objects,
  bytes after the object, a body that cannot be read) is refused `400`, `invalid_request`, "The body is not one JSON
  object."
- In each message of `messages`, `content` may be a string, absent, `null`, or a list of parts, each of them
  `{"type": "text", ...}` or `{"type": "image_url", "image_url": {"url": "data:image/..."}}`, a picture carried inside
  the request. Any other part (an `image_url` whose address is `http`, `https` or `file`, `input_video`, `input_audio`,
  `video_url`), and a `content` of any other type, is refused `400`, `invalid_request`, "Only text and pictures sent
  inside the request are taken." The engine never fetches a picture. A `messages` that is not a list, or a message
  that is not an object, is passed to the engine, which refuses it.
- The engine is sent a body the front door made from what it judged: the same values, a picture's string byte for
  byte and each number as it was written, but the order of keys and the spacing may differ, and a key given twice
  goes once, with its last value. It goes with a `Content-Length`, also when the request came chunked.
- **The day is added.** When the first of `messages` is a system message, its text gets one more paragraph (a list of
  parts, one more text part): today's date as the Mac has it, that the model's knowledge stops in 2024 at the latest,
  and that it says when an answer may have changed since. A request with no system message goes on without one.
- **What steers the engine's memory is taken off** (`docs/plans/reuse-window.md`): `id_slot`, `cache_prompt`,
  `n_cache_reuse`, `return_progress`, `verbose`, `response_fields` and `timings_per_token`, wherever they are in the
  body's top level. The engine keeps the opening of recent questions and reuses it for the next one that starts the
  same, whoever asked; a device can neither choose where its question lands nor ask how much was reused. Nothing else in
  a request is changed.

**What the engine kept is not told.** Every answer of `200` to a chat or to `GET /v1/stream` is cleaned before the device
sees it: `cache_n`, `prompt_n`, `prompt_ms`, `prompt_per_token_ms`, `prompt_per_second`, `cached_tokens`,
`prompt_progress`, `__verbose`, `tokens_cached` and `id_slot` are removed at any depth, a `prompt_tokens_details` left
empty goes too, and `timings` keeps the writing speed alone (`predicted_*`, `draft_n`, `draft_n_accepted`), so that a
field a later engine adds there never reaches a device. `usage.prompt_tokens` stays. A whole answer is cleaned as one
JSON object; a streamed one line by line as it comes, each `data:` line one JSON object cleaned, `data: [DONE]` and blank
lines passed as they are, and a comment (the engine's ping) passed as `:` alone. A line of any other kind (an `event:`
line among them) or one over 4 MiB ends the answer, the connection cut, and so does a whole answer that is not one JSON
value (`502`, `engine_unavailable`). Each object the front door writes again has its keys sorted, its numbers as the
engine wrote them, and U+2028 and U+2029 escaped, which any JSON reader takes as the same text. An answer of another
status is passed as the engine gave it.

**The `model` in an answer** is `Assistant`, a name for people that may change, whatever `model` the request gave. The
recipe's public id, which does not change, is in `GET /v1/models` asked with a key.

A picture is answered only while the build serving has a vision part (`/props`, `modalities.vision`). The chat page
shrinks each picture to 1 megapixel before it sends it, and sends every picture of a conversation again with each
question; a client that does the same stays under 16 MiB for about twenty pictures.

**Kept answers, each device's own.** A chat request carrying `X-Conversation-Id: <id>` asks the engine to keep its
answer running if the client leaves, so that it can be replayed with `GET /v1/stream?conv_id=<id>` and stopped with
`DELETE /v1/stream?conv_id=<id>`. A client names its own ids and sees only those: the front door puts the device's own
id and a `.` in front of each id it passes, and takes them off what the lookup answers, leaving out any answer that is
not the device's. It sends exactly one `X-Conversation-Id`, whatever case or number the request carried, and rebuilds
the stream's query from `conv_id` alone. A replay's `from` counts the bytes the device received, which the front door
cleaned: the engine is always asked from the start, and the front door leaves out the first `from` bytes of what it
cleans, so that a device can pick up where it was cut off, inside a line too. The engine holds the last 4 MiB of an
answer's own bytes, about 16,000 tokens; a kept answer longer than that is not replayed (the engine's `400`). The lookup
has no `total_bytes`, which counted the engine's bytes and not the device's. A kept answer holds one of the engine's places until it ends or is
deleted, so a client deletes the answers it no longer wants. The engine's own end-reasoning call (`POST
/v1/chat/completions/control`) is refused, since it names a completion rather than a conversation.

## 7. Versions

Auster's own routes are under `/auster/v1/`, and every answer says `Auster-API-Version: 1`. The history paths
(section 9), `pin`, `from` and `to` (section 4) are additions to version 1: a client that does not know them goes on
as before, and its device carries no conversations. A change that would break a
client of version 1 comes under a new prefix, with `/auster/v1/` kept for a time stated when it changes. The engine's
paths (`/v1/...`, `/props`, the chat page) are those of llama.cpp's server at build `b12359`, as the front door passes
them; a new engine comes with a release whose notes say what changed for a client.

## 8. Refusals

| Status | Body | When |
|---|---|---|
| 401 | `{"error": {"code": 401, "type": "not_paired", "message": ...}}` | no credential, an unknown one, a revoked one, or a path not passed; all get the same words |
| 403 | `{"error": {"code": 403, "type": "another_site", "message": "This request came from another site, so it is refused."}}` | section 5 |
| 413 | `{"error": {"code": 413, "type": "too_large", "message": "The request is too large."}}` | a chat request over 16 MiB, with a declared length or without one |
| 400 | `{"error": {"code": 400, "type": "invalid_request", "message": "The body is not one JSON object."}}` | a chat request whose body is not one JSON object (section 6) |
| 400 | `{"error": {"code": 400, "type": "invalid_request", "message": "Only text and pictures sent inside the request are taken."}}` | a chat request with a part that is not text or a picture inside the request, or a `content` of another type (section 6) |
| 400 | `{"error": {"code": 400, "type": "invalid_request", ...}}` | a lookup whose body does not parse |
| 400 | `{"error": {"code": 400, "type": "invalid_request", "message": "from is not a number of bytes."}}` | a replay whose `from` is not 1 to 18 digits (section 6) |
| 502 | `{"error": {"code": 502, "type": "engine_unavailable", "message": "The engine isn't answering. Try again soon."}}` | the engine is not answering, or gave an answer the front door could not clean or rewrite (section 6) |
| 503 | `{"error": {"code": 503, "type": "no_room", "message": "Another program on the Mac, such as a game, is using the memory Auster needs. Auster comes back by itself, a few minutes after that program is closed."}}`, with the header `Auster-Reason: no_room` | the engine has stepped aside for another program, on any path that is passed to it, `/health` among them. The engine gives a `503` of its own from `/health` while it loads, without the header |
| 421 | `Refused.` | a `Host` not the listener's |

The words of a 401 are "This device isn't paired with this Mac. Ask whoever runs the Mac to run `auster pair`." on the
HTTPS listener, and "Open Auster from the Auster app, or run `auster open` in Terminal." on the loopback listener. A
refused `GET` or `HEAD` from a browser asking for a page (`Sec-Fetch-Dest: document`, or `Accept` naming `text/html`)
gets those words as an HTML page with the same status, instead of JSON.

Each listener holds at most 256 connections at once.

## 9. A person's conversations, kept on the Mac

A person's conversations are kept on the Mac, under the data root's `history/`, and carried between that person's
devices (`docs/plans/history.md`, sections 5 and 6; `door/history.go`). The chat page does not do this itself: the front
door adds one script to it, `door/history.js`, which reads and writes the page's own store on the device and talks to
the paths below. A client with a store of its own uses the same paths.

**All of it is on the HTTPS listener only.** Nothing here answers on the loopback listener, so this Mac's own browser
carries nothing. Each path needs a paired device's credential. **The account is the credential's, never the
request's:** no path takes an account, and a device reaches its own account's documents alone. The paths are the front
door's own, so they answer while the engine is away (section 8, `no_room`).

### Which devices carry: the state

`GET /auster/v1/history/state` answers `200` with `{"state": "on" | "waiting" | "off", ...}`. The first of these that
holds decides:

| State | `code` | When | Also in the answer |
|---|---|---|---|
| `off` | `switched-off` | whoever runs the Mac typed `auster history off` | |
| `off` | `page` | the chat page the front door last passed is not one the script was tested with (below) | |
| `off` | `household` | the device's account is the household's: a shared device carries nothing | `id`, the store's id |
| `off` | `declined` | at the Mac, Return alone was typed in place of the device's number | |
| `on` | | at the Mac, the device's number was typed for the account it has now | `id`, `account` (the account's id) and `counter` |
| `waiting` | | none of the above: the number has not been typed | `pin`, four digits, when the device has one |

- **The number.** A device of a person's account gets a number of four digits, in `POST /pair`'s answer (section 4)
  and in the state while it waits. The client shows it to the person, and whoever runs the Mac types it there
  (`auster pair` asks for it; `auster device confirm` asks later). The device chats meanwhile, and every other history
  path refuses it. The number is nowhere but on the device: no command, log or report of Auster's shows it. A device
  paired for a person before this was built gets its number the first time it asks its state.
- **A shared device moved to a person's account.** When whoever runs the Mac says, after a pairing with no name, that
  the device is a person's, the Mac moves it the next time the device asks its state or `whoami`, within an hour: from
  then on its credential names that person's account, `whoami` answers with it, and the state is `waiting` with its
  `pin`. A client asks its state again while it is open, so that the number shows without anything done on the device;
  the chat page's script asks every five seconds in the two minutes after it loads on a shared device, and every thirty
  seconds otherwise, while the page is in front.
- **`id`** is the id of the Mac's store, `h` and twelve characters. A device that kept notes of what it carried compares
  it: another id at the same address is another store, to which the device sends what it holds as at a first
  confirmation. An answer that names no `id` decides nothing.
- **`counter`** is the account's: it goes up by one with every document written or deleted. A counter below the last
  one a device saw means the Mac's store went back to an earlier copy: the device then starts from nothing, pulls
  everything, and sends what it holds.

### The documents

A conversation is one document, `c/<id>`, and a group of conversations one, `g/<id>`; `<id>` is the chat page's own id
for it, 1 to 64 characters of `A-Z`, `a-z`, `0-9` and `-`. A document is JSON, sent and kept whole. The front door reads
of it only what it checks: a conversation's document is an object with `conv`, an object whose `id` is the path's, and
`messages`, a list of objects each with a `convId` that is the path's; a group's is an object whose `id` is the path's.
The rest is the client's: the script writes the chat page's rows as they are (`docs/plans/history.md`, section 5, "A
document's shape, written out"; `tests/fixtures/history/`).

| Request | Answer |
|---|---|
| `GET /auster/v1/history/changes?since=<n>` | `200`, `{"counter": <n>, "changes": [{"kind": "c" \| "g", "name": "<sha256 of the id>", "id": "<id>", "number": <n>, "deleted": false}, ...]}`: every document whose number is above `since`, in the order of their numbers. A deleted one has `"deleted": true` and no `id` |
| `GET /auster/v1/history/c/<id>` | `200`, the document as it was sent, with the header `Auster-History-Number: <n>`, its number |
| `PUT /auster/v1/history/c/<id>` | The document, with `Content-Type: application/json` and three headers: `Auster-History-Base: <n>`, the number the device last had for it, `0` for a new one; `Auster-History-Page: <sha256>`, the page the client runs in (the script's own `p`); and `Auster-History-Db: <digits>`, the version of the device's store. `200`, `{"number": <n>}`, its new number |
| `DELETE /auster/v1/history/c/<id>` | `200`, `{"number": <n>}`. It needs no base |
| the same three for `g/<id>` | |
| `POST /auster/v1/history/unfit` | `{"code": "<code>"}` and no other key, in at most 4,096 bytes: why a client carries nothing, for `auster status` to say. `204`. Any paired device may send it, whatever its state. The codes: `page`, `db-missing`, `db-version`, `table`, `key`, `too-large`, `start`, `address` |

- **One writer at a time, by the base.** A `PUT` whose base is not the Mac's number for that document is refused
  `stale`, with the Mac's number: the client fetches the Mac's document, joins its own changes to it, and sends again.
- **A deletion is carried at once, and kept for 30 days.** After a `DELETE` every other device of the account learns
  of it from `changes`, and a `GET` or `PUT` of that id is refused `deleted`: a client then removes its own copy, and
  never sends it again. The Mac keeps the deleted document for 30 days, out of every device's reach;
  `auster history restore <name>` brings a person's back within that time, each under a new number, so that `changes`
  gives them to every device again.
- **Limits.** A conversation is at most 32 MiB and a group 64 KiB. An account holds at most 2,000,000,000 bytes and
  20,000 documents, those deleted and still kept counted, and nothing is written while the disk has less than
  2,000,000,000 bytes free. A deletion is never refused.
- **One `PUT` of a device is read at a time,** and the state is checked before any of a body is read.
- A request that changes anything and comes with the cookie carries the listener's own `Origin` (section 5).
- Every answer carries `X-Content-Type-Options: nosniff` and `Cache-Control: no-store`.

### Refusals

In the shape of section 8, `{"error": {"code": <status>, "type": "<type>", "message": ...}}`:

| Status | Type | When |
|---|---|---|
| 400 | `invalid_request` | `since`, `Auster-History-Base` or `Auster-History-Db` is not plain digits, or `Auster-History-Page` is not a sha256; an id the store does not take; an `unfit` body that is not exactly one code from the list |
| 403 | `waiting`, `declined`, `household`, `switched-off`, `page` | the state is not `on`; the type is the state's code |
| 404 | `unknown` | no such document, and none deleted under that id: a `GET`, a `DELETE`, or a `PUT` with a base above 0 |
| 409 | `stale`, with `"number"` | the base is not the Mac's number |
| 410 | `deleted`, with `"number"` | the document was deleted: a `GET`, a `PUT` or a second `DELETE` |
| 409 | `newer` | the document was written by a newer version of Auster; it is never written over |
| 413 | `too_large` | over the conversation's limit, or the group's |
| 415 | `not_json` | a `PUT` without `Content-Type: application/json`, or a body that is not JSON |
| 422 | `not_this_id` | the document is not the one its path names |
| 422 | `not_this_page` | `Auster-History-Page` names a page the script was not tested with |
| 429 | `busy` | the device has another `PUT` being read |
| 500 | `failed` | the document could not be written |
| 507 | `account_full`, `disk_low` | the account's limit, or the disk's |

A path or a method under `/auster/v1/history/` that is none of these is refused as any path not passed (section 8),
once the device's state is `on`; before that, the `403` of its state comes first.

### The chat page, on the HTTPS listener

- **`GET /`** is fetched from the engine, unpacked, and judged by the sha256 of its bytes against the list of pages the
  script was tested with (`door/history-pages`). A page on the list goes out with one line added after its first
  `<head>`, `<script src="/auster/v1/history.js?p=<that sha256>"></script>`, with no `ETag`, and with `Cache-Control:
  no-cache`, so that every load asks the Mac. A page not on the list goes out as the engine sent it, and the state is
  then `off` with `page` for every device until a listed page is passed. While `auster history off` holds, `/` is
  passed as the engine sends it and is not judged.
- **`GET /auster/v1/history.js?p=<sha256>`** answers any paired device, whatever its state, with `Cache-Control:
  no-store`: the script when the list pairs `p` with it, and otherwise a script that does nothing but post `unfit` with
  the code `page`.
- **`GET /sw.js`** is a worker of Auster's own, which deletes whatever the chat page's worker cached, unregisters, and
  never takes over, so that no device goes on with a copy of the page that the Mac no longer serves. The engine is not
  asked. On the loopback listener `/` and `/sw.js` are the engine's, as before.

### What stays on the Mac, and who reads it

Each document is a file of mode 0600 in a folder of mode 0700, under `history/<account id>/`, named by the sha256 of
its id. Whoever uses the Mac's account can read every person's conversations; the guide says so, as do `auster account
add` and the script on the person's own device. No command of Auster's prints a conversation, and no log, report or
notification holds a conversation's text, name or id (`docs/conventions.md`, section 2). A revoked device is refused
from its next request, and keeps what had reached it. `auster account remove` deletes the account's folder whole;
`auster remove`, everyone's.
