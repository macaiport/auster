# The home network, found by its port (v0.1.2)

> **Status: Triple-checked 2026-12-03 — build-ready-with-fixes, corrections folded (pass 1 and its re-check); parts
> A and B built, released in v0.1.2 on 2026-12-03.** Asked for by the owner on 2026-12-02, after v0.1.1's step 5 (`docs/release.md`): a VPN on the Mac
> stopped the engine from starting, and "we need to allow the use of VPNs". Scope agreed the same day: (1) the rule
> stays for every Mac, the recorded router its default; (2) the home network is found by its port; (3) clear words
> that name `auster network` when the network is not the recorded one; (4) one setting the household can change at
> the Mac. No subnet setting; where the front door listens is the front door's plan (`SPEC.md`).

> **🔧 As-built (2026-12-03):** built, and released in v0.1.2 (tag at `92e960c`) on 2026-12-03. **Part A:** the code and its tests in `fabd51a` (the walk in
> `home_address`, `address` and `au_router_now`; `au_home_network` calling it; `start_read` and `S_NOT_HOME` in the
> check job; the words of 3.1, 3.3, 3.5 and 3.6; the stubs; T73, T76, T104, T158, T160 and their mutants), its
> documents in `3cb8b65`. **Part B, the setting,** in `7cab1ff`: `builds/network` and its
> three readers (`au_network_read`; `network_any` in each job); `auster network --any` and `--home`; the fallback
> in `home_address` and `address`; the words of section 3 for the rule `any`; the guide's account of what the
> setting opens, with T148's row; T159 in four files with T159a to T159m; the new record in T6's, T87's and T95's
> tables.
> Deviations: (1) sentences differ from the plan as it was checked, after the words were read at each build ("The
> words read at the build", twice, below; section 3 holds them as built); (2) T160 has a sixth mutant, T160f
> (`builds/mac` not asked for), and T158 is two files, the finders' table and the installer's half; (3) T6's row in
> the v0.1 plan needed no edit, since it names no reader; (4) T159 is four files (the commands; the two jobs and the
> words; the record's readers; the installer's question), its record table has two rows more than section 5 lists
> (an empty file, and `auster-record 2` at the readers), and it has two mutants more, T159l and T159m; (5) `auster start` and
> `auster restart` say where they check the server by the rule, and the guide's "What leaves the Mac" names the
> setting, both against what this plan first left alone (section 9, 3.9); (6) it was built on the recommendations
> for N1 to N4, N6 and N8 before the owner had answered; the owner accepted all eight on 2026-12-03 (section 8).
> Exit criteria 1 to 5 and 7 to 9 are met: on `7cab1ff` `tests/run.sh` ended with `test files failed: 0` and
> `tests/run.sh --mutants` with `mutants: 533 red, 0 not`; `main` is merged into `report` (`927935a`), the whole
> suite green on the merge, and that branch's plan is corrected where section 4 says (`5f5d9a6`). Exit criterion 6
> was measured on 2026-12-03, before the release ("Measured with a VPN connected", below). Tracking: `SPEC.md`, Next, item 1.
> **Verify against:** `common/auster-engine` (`home_address`, `network_any`, step 5), `common/auster-check`
> (`address`, `network_any`, `start_read`, steps 3 and 6), `common/auster` (`au_router_now`, `au_network_read`,
> `au_cmd_network`, `au_cmd_network_any`, `au_cmd_network_home`, `au_start_words`, `au_cmd_open`, `au_status`,
> `au_server_check`'s reasons, `au_cmd_start`, `au_cmd_restart`), `common/driver.sh` (`au_home_network`, the
> question's Address lines), `site/pages/devices.html`, `use.html`, `index.html` and `network.html`,
> `tests/stubs/`, `tests/t73-engine-address.sh`, `tests/t158-finders-agree.sh`, `tests/t158-install-network.sh`,
> `tests/t159-network-commands.sh`, `tests/t159-any-jobs.sh`, `tests/t159-record-read.sh`,
> `tests/t159-install-any.sh`, `tests/t160-not-home-words.sh`, and the line before the check in
> `tests/t143-check-reason-words.sh` and `tests/t87-stop-start.sh`.

> **Changed 2026-12-16 by [`own-address.md`](own-address.md):** behind another router the front door's job says `other-router`, and
> opening Auster on the Mac asks whether this is the home network, so section 3's way on ("If the router at home is new,
> ...") stands in `auster status`'s line on the engine alone (3.1), and has left 3.3's and `S_NOT_HOME`'s sentences. `auster
> network` no longer records the Mac's own `.local` name, which no device uses any more, and `auster status` no longer
> compares it. Under `any`, Auster's address is announced on the network the Mac is on (2.3). A running server follows
> the Mac to another network by itself.

Code is cited as it stands at `fa8573f` (the programs are those of v0.1.1).

The plan has two parts, built in this order. **Part A** is scope items 1 to 3: the port walk and the words. It is
whole by itself and is what lets a VPN stay on. **Part B** is item 4, the setting. Sections say which part a thing
belongs to where it is not plain.

## 1. What the code does today

**The rule (BD9, `docs/plans/v0.1.md:158`).** The server listens on `127.0.0.1` and on one more address: this
Mac's address on the home network recorded at install, which Auster knows by the router's hardware address in
`builds/mac`. The engine is started with `--host "127.0.0.1,$ADDR"` (`common/auster-engine:311`).

**Four copies find that network, each from the default route** (`route -n get default`):

| Where | Function | Used for |
|---|---|---|
| `common/auster-engine:199` | `home_address` | every start of the engine (B4 step 5); `not-home` or `no-network` into `start` otherwise, a wait of 60 s, exit, and launchd starts the job again (`fault`, `:112`; `KeepAlive`, `common/driver.sh:977`) |
| `common/auster-check:384` | `address` | the check job's step 3: the home address now, or `-` |
| `common/driver.sh:473` | `au_home_network` | a first install only (`au_step4_measure`, `:469`): the address and router the question names, the router written into `builds/mac` |
| `common/auster:1025` | `au_router_now` | `auster network` (`au_cmd_network`, `:1057`) |

Each takes the default route's interface and gateway, requires the interface to be a hardware port
(`networksetup -listallhardwareports`), its IPv4 address (`ipconfig getifaddr`) to be private, and reads the
router's hardware address with `arp -n <gateway>`. The engine job and the check job then require it to equal
`mac`'s `router`. An update never reads the network (`au_update_measure`, `common/driver.sh:1128`; T100).

**What a VPN does to it.** A VPN that takes the default route makes its tunnel the default route's interface. A
tunnel is no hardware port, so: the engine job writes `not-home` and starts nothing; the check job finds no
address; the installer refuses and says "turn the VPN off"; `auster network` refuses. A server that is already
running keeps running. The next start fails: a login, `auster restart`, an update's server check, a crash.

**Measured 2026-12-02 and 2026-12-03, on a Mac with a VPN app connected** (a tunnel holding the default
route), and again with it off, the second time by the check's platform lens (macOS 27.2):

- With the VPN on, the Mac's own port keeps a default route of its own beside the tunnel's: `route -n get -ifscope
  <port> default` gives the home router as `gateway:` and the port as `interface:`. With the VPN off the Mac has one
  default route, and the same command gives it for that port. The flags differ between the two; the lines read do not.
- For a port with no such route, the command exits 0, prints nothing, and writes `not in table` on stderr; a port
  without a route never gets another port's. So the lines are what is read, never the exit status.
- `networksetup -listnetworkserviceorder` gives the services in the order macOS prefers them: a line `(N) <name>`,
  then `(Hardware Port: <port name>, Device: <device>)`. A VPN's service has an empty device. A service that is
  switched off keeps its line. Hardware ports that are in no service exist, and do not matter.
- `ipconfig getifaddr` prints a self-assigned address (169.254/16) as any other, exit 0.
- With the VPN off, `arp -n -i <port> <gateway>` gives `? (<gateway>) at <hardware address> on <port> ifscope
  [ethernet]`, parts without leading zeros; for another port, `<gateway> (<gateway>) -- no entry on <port>`, exit 1.
  A neighbour not yet resolved reads `at (incomplete)`, exit 0. With the VPN on, the router's entry was there and
  equal to `mac`'s, read without `-i`.
- The four commands answer in 0.01 s or less each, the same under the jobs' PATH and an empty environment. The
  whole walk for four ports took 0.07 s; the check job allows this part 30 s (`L_ADDRESS`, `common/auster-check:140`).

**Not measured:** `arp -n -i` with the VPN on; any other VPN app or protocol (one that removes the port's own
route leaves that Mac `not-home`, as today); whether a VPN app, once the engine listens, lets the home's devices
reach the Mac; whether a request for the address the engine listens on is answered when it arrives through
another port or a VPN's tunnel; and whether an engine that is running still answers when the Mac moves to another
network that hands it the same address (it keeps its socket; the rule is read at a start only, section 9).
Section 6 says when each of the first four is; the last is older than this plan, and stays listed.

**What a household is told today.** `auster status` says "this Mac is not on the home network Auster was installed
on" and names no way on (`au_start_words`, `common/auster:2294`). The check job has no notification for it: after
two checks that found no server it says the server "did not answer its check twice in a row" (`S_FAILED`,
`common/auster-check:173`). `auster open` says the server "only runs there" (`common/auster:2141`). So a household
with a new router learns the command only from the guide's page on devices.

## 2. The rule from v0.1.2

BD9 stands: one address beside `127.0.0.1`, on a Wi-Fi or wired port, private. Two things change: how the port is
found (part A), and one setting (part B).

### 2.1 Finding the port (part A)

The default route is no longer read. Every finder walks the Mac's ports instead:

```
ports:  the devices of `networksetup -listnetworkserviceorder`, in its order: each line matching
        ^\(Hardware Port: .*, Device: ([a-z][a-z0-9]{0,15})\)$   (a service with no device gives none)
        kept only when `networksetup -listallhardwareports` holds the line `Device: <device>`, as today;
        a device named twice is taken once

for each port, in order:
  a. its address: `ipconfig getifaddr <device>`, an IPv4 address by pattern, each part at most 255.
     None, or a self-assigned one (169.254/16): the next port, and the port counts as having no address.
     Not private (10/8, 172.16/12, 192.168/16): the next port.
  b. its router: `route -n get -ifscope <device> default` must hold a line `gateway: <IPv4>` and the line
     `interface: <device>`, this device. Otherwise the next port.
  c. the router's hardware address: `arp -n -i <device> <gateway>`, the field after `at`, six parts of one or
     two hex digits, written as today (two digits each, lower case). Otherwise the next port.
  d. the engine job and the check job: it equals `mac`'s `router`: this is the address. Done. Otherwise the
     next port.
     the installer and `auster network`: this is the network to record. Done.

no port reached the end of d:
  the setting is `any` (section 2.2; the engine job and the check job only), and a port passed step b:
        the address of the first such port
  no port had an address at step a:   no-network
  otherwise:                          not-home
```

- **The order is macOS's own.** With two ports on the home network the engine takes the first in the service
  order, which is the one macOS itself uses and so the address the household's devices were given at install. A
  service that is switched off is walked too; it has no address and falls out at step a.
- **The two codes keep their names and their place in `start`;** no record changes form. `no-network` now means
  "no Wi-Fi or wired port has an address"; `not-home` means "a port has one, but none that the rule accepts". Their
  readers (`common/auster:858`, `:2140`, `:2294`; `common/auster-check:325`) depend on neither meaning.
- **What is wider than today.** A Mac whose first port is on another network while a later port is on the recorded
  one is `not-home` today and serves on the later port from v0.1.2. A VPN is the common case of it. The engine is
  still bound only to an address on a port whose own router has the recorded hardware address, and `arp -n -i` is
  stricter than today's `arp -n`, which takes an entry from any port.
- **Three outcomes for the two programs that record.** The installer and `auster network` tell apart, for their
  sentences (3.5, 3.6): no port with an address (`no-address`); ports with addresses but none private
  (`no-private`); a private address but no router seen at step b or c (`no-router`). `au_router_now` gives the
  outcome in `AU_NET_FAIL`; the engine job and the check job need only the two codes.
- **Three copies, not four.** `common/driver.sh` reads `common/auster` (`:110`), so the installer's
  `au_home_network` calls `au_router_now` and keeps only its own sentences. Both names stay, with the variables
  they give (`AU_NET_ROUTER`, `AU_NET_ADDR`; `AU_ADDR`, `AU_ROUTER`, `AU_HOSTNAME`), since `au_port`, the question,
  `au_mac_write` and existing mutants use them. The engine job and the check job stand alone by design and keep a
  copy each. T158 runs one table of networks through all three.

### 2.2 The setting (part B)

One new record, `builds/network`, in D3.1's one-line form:

```
auster-record 1<TAB>any
```

- **Absent:** the rule above with the recorded router. This is every Mac until someone changes it, or a restored
  backup brings the record back (section 7).
- **`any`:** the engine job and the check job still look for the home network first, so at home the server keeps
  the address its devices know. When no port is on it, they take the first port, in macOS's order, that has a
  private address and a router of its own (steps a and b), whatever that router is. The engine then starts without
  `mac`'s `router`: an unreadable `builds/mac` no longer stops it. A port with no router (a cable between two
  machines) is never taken.
- **Anything else is read as absent,** so the stricter rule holds: not a regular file, a link, a folder, over
  4,096 bytes, a second line, a field more or fewer, a value other than `any`, no newline at its end, or a newer
  format (`auster-record 2`). A newer one is also named by `au_newer_records` (`common/auster:429`), as every
  record of D3.1 is, and is never rewritten: every command that writes then refuses, `auster network` in all its
  forms among them (`au_ready`, `common/auster:904`).
- **Three readers, one answer.** `common/auster`'s `au_network_read` is `au_line_read FILE 1`
  (`common/auster:456`), then `au_nl_end`, then the value `any`: `au_line_read` alone takes a record with no final
  newline, and the jobs do not. The engine job and the check job each have a reader of their own, in the manner of
  `paused_live` (`common/auster-engine:119`). The check job reads the setting once, in its main shell before step
  3, and hands it to `address`, which runs in `part`'s subshell (`common/auster-check:230`); step 6 uses the same
  reading.
- **Written** by `auster network --any` only, as the check job's `withdrawn_write` writes
  (`common/auster-check:531`): a temporary file renamed over it; a folder in its place refuses the write; a link
  there is removed and never followed. The mode is 600, by `chmod 600` on the temporary file before the rename, as
  `au_cmd_network` does for `mac` (`common/auster:1071`); `withdrawn_write` itself sets none.
- **Removed** by `auster network --home` only. Whatever regular file or link is there goes, read as `any` or not,
  so that nothing stays for a later version to read otherwise. A folder is left. A record of a newer format is
  never reached: the command is refused first. Nothing else writes or removes the record: not an install, not an
  update, not plain `auster network`.
- **Why a record of its own,** and not a value in `mac`'s `router` line: `mac` is matched whole by four readers
  (`common/auster-engine:172`, `common/auster-check:287`, `common/auster:666`, `capability-lib.js`'s
  `auCapParseMac`). A new value there would make v0.1.1's programs, put back by `auster rollback`, read `mac` as
  absent. Verified 2026-12-03: `git grep 'builds/network' v0.1.1 -- common install.sh` finds nothing, and no
  program of v0.1.1 walks `builds/` by a pattern, so they never open the record and hold to the recorded router.

**The commands.** Three forms, each doing one thing. All take the lock, as today (`docs/plans/v0.1.md:806`), none
is refused while the server is stopped, and none starts, stops or restarts anything.

| Form | Does |
|---|---|
| `auster network` | as today: records the router this Mac's port goes through now as the home network, and the Mac's `.local` name. It leaves the setting as it is |
| `auster network --any` | says what it opens, asks, and on a yes writes the record. Needs no network |
| `auster network --home` | removes the record. Needs no network, and records nothing |

Any other argument is a usage error (exit 2). The usage line reads `network [--any | --home]`.

**When it takes hold.** The engine reads the rule at each start. A running engine keeps its address until
`auster restart`. But an engine that is not running because the Mac is away from home is started again by launchd
about once a minute (section 1), so there `--any` takes hold within about a minute, with no restart. That is why
`--any` asks (N2).

**What `any` does not do.** The engine still listens on one address, chosen at its start. When the Mac moves to
another network while the server runs, the server does not follow by itself: the check job sees the new address
and notifies, as it does today when the router gives the Mac a new one, and `auster restart` moves it. Following by
itself is left to the front door's plan.

### 2.3 What `any` opens (part B)

On a network that is not the household's own, anyone on it can reach the server's port. Requests still need a
device's key: without one a chat request, `/props` and `/v1/models` are refused (`docs/phase-1.md:106`,
`docs/phase-2.md:465`). Without a key, anyone there can still see that a server is there: `/health` answers and
the chat page loads before it asks for a key. Plain HTTP works as on the home network, but the people are not the
household: anyone on that network who sets out to can read what is sent, the keys included, and a key read there
works at home too until `auster key revoke` ends it. As D3.10 says of the home network
(`docs/plans/v0.1.md:1900`), a device that answers for the Mac's `.local` name can show its own page to a browser
that asks for it, and read the key and the conversations that browser has saved. `auster network --any` says the first of this before it asks (3.6), `auster status` says the
setting is on (3.7), and the guide's page on devices carries the whole (3.9).

**Since the front door and Auster's own address** (2026-12-16): what devices send is encrypted, so nobody there can read it; the
address is announced there too, so anyone there can see that Auster runs on this Mac, and the question of `--any` says both.

## 3. The words

Fixed sentences, by `docs/conventions.md` section 2. "Home" below is the rule with the recorded router (no
record, or one not read); "any" is the setting. Which applies is read from `builds/network` when the sentence is
said. `start` may have been written under the other rule up to about a minute earlier, so every sentence for `any`
is one that is true under either rule. A sentence marked "as today" is byte for byte the one in the code.

### 3.1 `auster status`, the engine job's last start (`au_start_words`; part A, `any`'s rows part B)

| Code, rule | Sentences |
|---|---|
| `not-home`, home | `The engine job's last start: this Mac is not on the home network Auster was installed on, so it did not start the engine (not-home).` (as today) |
| | only while `builds/stopped` is absent: `The server starts by itself, within about a minute, once this Mac is on its home network again.` |
| | ``If the router at home is new, `auster network`, run at home, records it.`` |
| `not-home`, any | `The engine job's last start: this Mac had no Wi-Fi or wired network that the server could answer on, so it did not start the engine (not-home).` |
| | only while `builds/stopped` is absent: `The server starts by itself, within about a minute, once this Mac is on one.` |
| `no-network`, either | `The engine job's last start: this Mac had no network connection, so it did not start the engine (no-network).` (as today, and nothing after it) |

`au_status` reads `builds/stopped` (`au_stopped_read`) before these lines. `auster status` names `--any` nowhere
under the home rule (N8).

### 3.2 The server check's reason (`AU_CHECK_WHY`, `common/auster:859`)

| Code, rule | Reason |
|---|---|
| `not-home`, home | `this Mac is not on the home network Auster was installed on, so the engine job did not start the engine (not-home)` (as today) |
| `not-home`, any | `this Mac had no Wi-Fi or wired network that the server could answer on, so the engine job did not start the engine (not-home)` |

The check's own next sentence already names `auster status` (`au_checked`, `common/auster:981`), where 3.1's way
on is.

The line before the check (`au_cmd_start`, `au_cmd_restart`; as built, part B). The installer's and the update's
own lines ("Checking the server on the home network...") stay as they are (section 9).

| Command, rule | Line |
|---|---|
| `auster start`, home | `Auster's server is starting. Checking it on the home network...` (as today) |
| `auster start`, any | `Auster's server is starting. Checking it on the network this Mac is on...` |
| `auster restart`, home | `Auster's server is restarting. Checking it on the home network...` (as today) |
| `auster restart`, any | `Auster's server is restarting. Checking it on the network this Mac is on...` |

### 3.3 `auster open` and the app (`au_cmd_open`, `common/auster:2130`; the sentence at `:2141`)

| Code, rule | Sentence |
|---|---|
| `not-home`, home | ``This Mac is not on its home network, and Auster's server only runs there. If the router at home is new, `auster network`, run in Terminal at home, records it.`` |
| `no-network`, home | `This Mac is not on its home network, and Auster's server only runs there.` (as today) |
| either code, any | `Auster's server is not running: this Mac had no Wi-Fi or wired network that it could answer on. It starts by itself, within about a minute, once this Mac is on one.` (`open` says its sentence for a stopped server first, so this one is said only while it is not stopped) |

### 3.4 The engine job's log (`common/auster-engine:278`)

| Rule | Sentence after the code |
|---|---|
| home | `this Mac is not on the home network Auster was installed on, and the engine listens nowhere else.` (as today) |
| any | `this Mac has no Wi-Fi or wired network the engine can listen on.` |

### 3.5 The installer (`au_home_network`; the question, `common/driver.sh:630`)

| When | Sentence |
|---|---|
| `no-address` | `This Mac has no network connection now. Auster serves only on the home network it is installed on: connect to it, then paste the line again.` (as today; with a downloaded app, "then open Auster again.": `mac-download.md`, section 8) |
| `no-private` | `This Mac's address on its Wi-Fi or wired network is not the kind a home router gives out (a private address). Auster serves only on a home network, so nothing was installed.` |
| `no-router` | `This Mac cannot see its router's hardware address, which Auster records to know the home network. Nothing was installed.` (as today) |
| the question's second Address line, home | `whose router is <router>. It listens nowhere else: not on another network, and not on a VPN this Mac uses.` |
| the same line, any (part B) | ``whose router is <router>. The server is also set to answer on other Wi-Fi and wired networks this Mac joins, where anyone on the network can reach it (`auster network --home` ends that).`` |

Two refusals go: "does not go through a router Auster can see" (`common/driver.sh:481`), and "which is not a Wi-Fi
or wired port (a VPN?) ... turn the VPN off" (`:483`). The `any` line can be met when a first install's path runs
on a Mac that has the record (its `serving` gone, a repair): no install removes the record.

### 3.6 `auster network`

Plain (part A but for its last row):

| When | Sentence |
|---|---|
| recorded | `The home network is now the one whose router is <router>, where this Mac is <address>.` (as today), the name's sentence, and ``The engine listens on it from its next start: `auster restart` moves it there now.`` (as today) |
| `no-address` | `This Mac has no network connection now, so no home network was recorded.` (as today) |
| `no-private` | `This Mac's address on its Wi-Fi or wired network is not the kind a home router gives out (a private address), so nothing was recorded.` |
| `no-router` | `This Mac cannot see its router's hardware address, so nothing was recorded.` (as today) |
| after every outcome of plain `auster network`, today's two refusals over `builds/mac` among them (`common/auster:1066`, `:1072`), while the setting is `any` (part B) | ``The server is still set to answer on other networks too: `auster network --home` ends that.`` |

Two of its refusals go, as the installer's do (`common/auster:1034`, `:1037`).

`auster network --any` (part B):

| When | Sentences |
|---|---|
| the setting is already `any` | ``Auster's server is already set to answer on other networks. `auster network --home` goes back to the home network alone.`` (exit 0, nothing asked) |
| before the question | `This lets Auster's server answer on other Wi-Fi and wired networks this Mac joins, not only at home.` |
| | `Anyone on such a network can reach the server, which still asks every device for its key; and anyone on it who sets out to can read what is sent, the keys included.` |
| the question (`au_yes`) | `Let the server answer on other networks too?` |
| a no, or no terminal to ask at | `Nothing was changed.` (exit 1) |
| a yes, written | ``It takes hold when the server next starts: `auster restart` does that now (`auster start` if it is stopped).`` |
| | only while `builds/stopped` is absent: `A server that is not running because this Mac is away from home starts by itself within about a minute.` |
| | `` `auster network --home` goes back to the home network alone.`` |
| a yes, not written | `builds/network could not be written, so nothing was changed.` (exit 1) |

`--any` leaves `builds/mac` and `builds/local-name` as they are.

`auster network --home` (part B):

| When | Sentence |
|---|---|
| the record read as `any`, and is gone | ``Auster's server will answer on its home network alone, from its next start: `auster restart` does that now (`auster start` if it is stopped).`` |
| | `Until then, a server that is running keeps answering where it is.` |
| nothing there, a folder, or a file or link that does not read as `any` (a regular file or a link is removed all the same) | ``Auster's server is already set to answer on its home network alone. A server that started on another network keeps answering there until `auster restart`.`` (exit 0) |
| the record still reads as `any` after the try | ``builds/network could not be removed, so the server is still set to answer on other networks. `auster stop` stops the server until `auster start`.`` (exit 1) |

`--home` reads the record, removes a regular file or a link, and reads again; the two readings choose the sentence.

### 3.7 `auster status`, while the setting is `any` (part B)

One line, after the loop that says what serves and the engine job's last start:

``The server is set to answer on other Wi-Fi and wired networks this Mac joins too, not only at home, and anyone on such a network can reach it. `auster network --home` goes back to the home network alone.``

### 3.8 The check job's notifications

| Name | When | Sentence |
|---|---|---|
| `S_NOT_HOME` (new, part A) | where `S_FAILED`, `S_NEW_KEPT` or `S_NEW_ALONE` would be sent today (`common/auster-check:687` to `:694`), when all of these hold: the rule is home; `start` holds the code `not-home` and this boot's session; the check job's own walk at step 3 found no home address (`found` is `-`); and `builds/mac` reads. Then in their place | `Auster's server on this Mac is not running, because the Mac is not on its home network. It starts by itself once the Mac is back. If the router at home is new, auster network records it there.` |
| `S_ADDRESS` | as today, rule home | as today |
| `S_ADDRESS_ANY` (new, part B) | as `S_ADDRESS`, rule any | `This Mac's network address has changed, so devices cannot reach Auster's server. auster restart moves the server to the new address, on whichever network this Mac is on now.` |
| `S_OPEN` | as today, rule home | as today |
| `S_OPEN_ANY` (new, part B) | as `S_OPEN`, rule any | `Auster's server on this Mac did not refuse a request that carried no key, so anyone on its network may be able to use it. auster restart checks it again, and stops it if it is still open.` |

`S_NOT_HOME` adds no state: the count of failed checks and what was told are kept as today, so it is sent once,
after the second check that found no server (or the first, for a build that has not passed a check). The check job
reads `start` once in its main shell before step 6's probe case, its code, address and boot session together
(`start_address`, `common/auster-check:314`, gives only the address today, and only for `starting`). This boot's
session is `sysctl -n kern.bootsessionuuid`, as `live` reads it (`common/auster-check:249`), matched by `RE_BOOT`;
an empty one, or a `start` whose boot is `-`, counts as another boot. `builds/mac` is read in the main shell for
this (`mac_read`, which today only `address` calls, in its subshell). With the rule `any`, the code `no-network`, a
`start` of another boot, a home address found by the walk (the Mac is just back, or the engine job was switched off
after a `not-home`), or a `builds/mac` that does not read, today's three sentences stand. No notification holds an
address, a name or a path (D3.5; T20's rule); the longest of the new ones has 192 characters, and the longest today
200.

### 3.9 The guide

At the build, in `site/pages/`:

- `install.html:10`: "with any VPN switched off" goes. The item says the installer records the home network, and
  no longer asks for a VPN to be switched off; it names switching the VPN off only as the way on when the installer
  cannot see the router while one is on (a VPN app that takes the port's own route away, section 1).
- `devices.html:20`, "At home only": "through a VPN" goes from the list of where it does not answer. It gains: that
  Auster looks for the home network on the Mac's own connection, so the server can start while a VPN app is on, and
  never listens on the VPN; that devices which get no answer while it is on mean switching it off; and (part B)
  `auster network --any`, with section 2.3's whole account of what it opens, marked
  `data-obligation="any-network"`, `auster key revoke` and `auster stop` as what to do about a key or a network
  one does not trust, and `auster network --home` as the way back. A sentence on a VPN app's own setting for local
  connections is written only from what section 6's measurement finds.
- `use.html:51`: the `auster network` item gains `--any` and `--home` (part B). As built, the page's list of what
  `auster status` says gains the setting, and its sentence on the check after a start says "at its address on the
  network it started on".
- `index.html:17`: "It works at home only" gains "unless someone at the Mac chooses otherwise" and a link to the
  devices page (part B).
- Read and left as it is, being true of the default: `use.html:2` ("on the home network it was installed on").
  `network.html:2` ("cross your home network unencrypted") was to be left too; as built it goes on "and where
  someone at the Mac has let the server answer on other networks, they cross those too, where people outside your
  household can read them", since that page is where a careful reader looks for exactly this (the words read at
  the build, part B, and the re-check of its fold).

`docs/plans/site.md`'s page rows (`:109` to `:111`) lose "with any VPN off" and gain the setting on the devices
row. At the same commit as the devices page, its section 9 gains the row for `any-network` (this file; a phrase
from the first sentence of section 2.3, which must stay on one line there and be quoted nowhere else in this file;
page `/devices/`; word `not yours`), and `site/pages.tsv` its id, so T148 holds the page to it. The row cannot come
before the page: T148 asks for both.

## 4. What changes, by file

| File | Change |
|---|---|
| `common/auster` | **A:** `au_router_now` becomes the walk of 2.1 in its recording form, with `AU_NET_FAIL`; `au_cmd_network`'s sentences (3.6); `au_start_words` and its second lines, `au_status` reading `builds/stopped` first (3.1), its line `au_start_read "$r" && au_start_words "$AU_ST_CODE"` kept byte for byte (T142b names it), so `au_start_words` takes the stopped state, and in part B the rule, from what `au_status` read before its loop; `au_cmd_open` (3.3); the header's lines on `network`. **B:** `au_network_read`; `au_cmd_network` takes `--any` and `--home`; `AU_CHECK_WHY`, `au_start_words` and `au_cmd_open` choose by the rule; `au_status` says 3.7; `au_newer_records` lists `builds/network`; the usage line and the dispatcher; the header's list of records; as built, `au_cmd_start` and `au_cmd_restart` say where they check the server by the rule (3.2) |
| `common/driver.sh` | **A:** `au_home_network` calls `au_router_now` and keeps its three refusals (3.5); the question's line. **B:** the question's line by the rule |
| `common/auster-engine` | **A:** `home_address` becomes the walk; the header's step 5 (`:28`) and step 5's comment (`:276`). **B:** the setting's reader; the fallback of 2.1; the log sentence by the rule (3.4); the header names `builds/network` among what the job reads |
| `common/auster-check` | **A:** `address` becomes the walk; `start` read once in the main shell by one reader, its code, address and boot session (`start_address` replaced; the reader stays one function that loads nothing and opens `name() {` at the start of a line, since `tests/records-helpers.sh` lifts it out by name); `builds/mac` read in the main shell (3.8); the log line at `:700` kept byte for byte, `found` and `was` keeping their names (T80a names it); `S_NOT_HOME` (3.8); the header's notification rules. **B:** the setting's reader, read once and handed to `address`; the fallback; `S_ADDRESS_ANY`, `S_OPEN_ANY`; the log line at `:700` ("the home address is now"), with T80a addressed again; the header names `builds/network` |
| `tests/stubs/`, `tests/stub-lib.sh`; `tests/records-helpers.sh` (part A: the check job's reader of `start`, at `:41` and `:137`; part B: the new record) | section 5 |
| `tests/` | section 5 |
| `site/pages/install.html`, `devices.html`, `use.html`, `index.html`, and as built `network.html`; `site/pages.tsv`; `docs/plans/site.md` (`:109` to `:111`, section 9) | 3.9 |
| `docs/plans/v0.1.md` | BD9's row (`:158`); B4 step 5 (`:580`); B6's `network` (`:681`) and `open` (`:701` to `:703`); D3.1's table gains `network` beside `local-name` (`:1051`); the rows of T73, T104, T143 (`:2158`, "no default route") and T6 (`:2030`) in its test table; UL15 (`:2200`) names what section 6 measured |
| `docs/plans/app.md` | `:109` to `:110`: `open`'s sentence, now two by the code (3.3) |
| `CHANGELOG.md` | under `## Unreleased`: the server can start while a VPN app is on at the Mac, and what to do when devices get no answer then; the words when the Mac is away from home; the commands of part B |
| `SPEC.md` | the phase 2 row and Next, at the build and at the release |

No change to `install.sh` (but its version line at the release), `registry.tsv` (the same), `capability-lib.js`,
`updates.sh`, the app, or any record but the new one. `builds/mac` keeps its form and its `router` line.
`docs/conventions.md` section 2 needs no edit: the home address appears where it does today. Two sibling plans
describe stubs and tests this plan rewrites (`docs/plans/report.md:189`, `docs/plans/coders-companion.md:244`);
each is corrected when its own plan is next taken up, `report`'s at the merge of exit criterion 9.

## 5. Tests

Run by `tests/run.sh` under bash 3.2 with the bare PATH (T98). Each mutant is a `sed` script in
`tests/mutants/T<n><letter>` whose first line names the file it changes, applied to a copy; it must turn its test
red for the reason given and the test must be green again without it. Mutants of code this plan adds name the
planned function; the builder corrects an address to the code as built, never the change it makes. No test runs
the real `launchctl`, `osascript`, `security`, `open` or `tmutil`.

**Existing mutants in code this plan rewrites** are addressed again to the code as built, each seen red and green
again, since a `sed` that matches nothing is refused by the runner: T73a, T73b and T104a (rewritten below), T73c,
T78a, T131c, and T65c, T100a and T100b, which call `au_home_network` and `au_router_now` by the names 2.1 keeps.
Two more name lines that part A keeps byte for byte, so they apply as they are: T142b (`au_status`'s line that
calls `au_start_words`) and T80a (the check job's log line, `common/auster-check:700`). Part B changes that log
line, and T80a is addressed again there.

**The stubs** (`tests/stubs/`, described in `tests/stub-lib.sh:109`). Every default keeps today's one network, so
a test that sets nothing sees what it sees now. Their forms are the real commands', as section 1 measured them.

| Stub | Gains |
|---|---|
| `networksetup` | `-listnetworkserviceorder`: the line `An asterisk (*) denotes that a network service is disabled.`, then for each service `(N) <name>`, `(Hardware Port: <name>, Device: <device>)` and an empty line, from `STUB_NET_SERVICES` (`Name=device\|...`); a name with an empty device is a VPN's service, printed `Device: )`; its default is `STUB_NET_PORTS`' list |
| `route` | `-n get -ifscope <device> default`: the eight lines of the plain form with that device's gateway and `interface: <device>`, exit 0; for a device with no network, or a network with no gateway, nothing on stdout, `route: writing to routing socket: not in table` on stderr, exit 0. `STUB_NET_ROUTE_IF` makes the first network's own route name another device; `STUB_NET_GATEWAY=` leaves it with no route of its own. The plain `get default` stays, answered from `STUB_NET_DEFAULT` (default `STUB_NET_IF`): a tunnel's name there is a VPN holding the default route, with a gateway of its own, while the ports keep theirs. `STUB_NET_IF=` is still a Mac with no address, no route and no default route |
| `arp` | `-n -i <device> <address>`: `? (<address>) at <hardware address> on <device> ifscope [ethernet]` when that device's network has that gateway and a router that is not empty; otherwise `<address> (<address>) -- no entry on <device>`, exit 1 (`STUB_NET_ROUTER_MAC=` is still a router `arp` has no entry for); `STUB_NET_ROUTER_MAC='(incomplete)'` gives `at (incomplete) on <device> [ethernet]`, exit 0 |
| `ipconfig` | `getifaddr` for a second device |
| a second network | `STUB_NET2`, `device,address,gateway,router` (empty: none; an empty gateway is a port with no router; an empty router is one `arp` has no entry for), answered by all four |

`STUB_NET_IF=utun0` no longer stands for a VPN (it leaves `en0` with no address): T73, T76 and T104 use
`STUB_NET_DEFAULT=utun0`. T0 gains a row for each new form: the route of a port's own (gateway and interface), the
same for a device with no network (nothing, `not in table`, exit 0), `arp -n -i` for the port (the entry) and for
another (exit 1), the service order with an empty-device service, and `getifaddr` for `STUB_NET2`'s device.

**No program reads the default route.** The stubs write each call to `$STUB_LOG`. A test empties it before a job
or a command and then counts the lines `route ... get` without `-ifscope`: none, in every run of T73 and T158,
and in every run of the engine job in T159.

**Part A**

| Test | What it checks | Mutants |
|---|---|---|
| T73 (rewritten) | The engine job's address under the home rule. **Home,** `start` says `starting` and the engine's `--host` is `127.0.0.1,<address>`: today's three cases; a VPN holding the default route (`STUB_NET_DEFAULT=utun0`), a VPN's service first in the order; the home network on the second port while the first has a private address behind another router; two ports on the home network, where the first in the service order is taken though the hardware ports list them the other way round. **Not home** (`start` says `not-home`): a public address, 172.32/16, another router, no ARP entry, an entry `(incomplete)`, a hardware address of five parts; a port whose own route names another device; a gateway that is no IPv4 address (`link#12`); no route of the port's own. **No port** (`start` says `no-network`): the home network on a device the service order names that is no hardware port (T73a's case); an address `999.1.1.1`. **Names:** a service line whose device is `EN0`, 17 characters long, or `$(touch f)` is never asked about (no call names it in the log, and `f` is not made), though the hardware ports' list holds each of them too, so that only the pattern keeps them out; a device named twice is asked once. The engine job's output holds 3.4's home sentence byte for byte | T73a (a device taken without asking the hardware ports), T73b (rewritten: the router's comparison skipped), T73c as today, T73d (the port found by the default route again), T73e (the ports walked in the hardware ports' order: red at the two-port case alone), T73f (the gateway read without `-ifscope`), T73g (the device's pattern not asked: red at the names), T73h (the route's `interface:` line not compared: red at the port whose route names another device). T73d and T73f are red at their cases and, through the log, at every case |
| T76, T104 (edited) | T76's `not-home` fault is another router. T104: no port with an address gives `no-network`, and `status` says so; a port with only a self-assigned address (169.254) gives `no-network`; a port with a public address gives `not-home`; its VPN half goes (T73 has it) | T76a as today; T104a (rewritten: the walk begins at `not-home`), T104b (a self-assigned address counted as an address) |
| T158 | **The three finders agree.** One table of networks (home; a VPN holding the default route; another router; the home network on the second port; a public address; no address; only a self-assigned address; no ARP entry; an entry `(incomplete)`; no route of the port's own), each run through the engine job (`start`'s code and address), the check job (`probe_field address`, the address in `_update/engine`) and `auster network` in a copy of the data root (the router recorded and the address said, or 3.6's sentence for its outcome). The jobs and the recorder differ by design in two rows, and the table says so: behind another router, and with the home network on the second port, `auster network` records the first port's router and says that port's address, since a recorder stops at the first port that passes step c. **The installer's half,** by `install_env` and `run_install`, never `job_install`: a first install with a VPN holding the default route asks its question with the home address, the router and 3.5's line; each of 3.5's three refusals is said for its network; and neither refusal that goes ("a router Auster can see", "turn the VPN off") appears in any output | T158a (the engine job's comparison at step d dropped: T73b's change, here to show the table reads the engine job), T158b (the same in the check job), T158c (`au_router_now` counts a self-assigned address as an address: red at that row, where `auster network` says 3.6's `no-private` sentence and not its `no-address` one), T158d (the installer keeps a finder of its own that reads the default route) |
| T160 | **The words when the Mac is not on its home network.** `auster status`: 3.1's three lines for `not-home`, byte for byte and in order, the code ending the first; with `builds/stopped` there, no "starts by itself"; `no-network` says nothing after its sentence; `--any` appears nowhere. `auster open`, plain and `--app`: 3.3's two home rows. `auster network`: 3.6's `no-private` sentence. The check job, behind another router: the first check that finds no server sends nothing, the second sends `S_NOT_HOME` and not `S_FAILED`, the third nothing; a build that has not passed a check, with an entry in `kept/`, gets `S_NOT_HOME` and not `S_NEW_KEPT`; with the code `no-network`, with a `start` of another boot, with a `builds/mac` that does not read, and at home with a `start` that still says `not-home` (the engine job switched off; the check job's own walk finds the home address), today's sentences; the notification is the fixed script and one argument and holds no address, name or path | T160a (status says no way on), T160b (`S_FAILED` sent though the code is `not-home`), T160c ("starts by itself" said while stopped), T160d (a `start` of another boot believed), T160e (`S_NOT_HOME` sent though the check job's own walk found the home address), T160f (added at the build: `S_NOT_HOME` sent though `builds/mac` does not read) |
| T6 (edited) | `tests/records-helpers.sh` takes the check job's new reader of `start` in place of `start_address` (its list at `:41`, `read_with` at `:137`). T6's rows for `start` hold as today | as today |
| T67, T131 (edited) | T67: the question's line of 3.5. T131: its `not-home` row says 3.3's new sentence; `no-network` as today | T131c addressed again; the others as today |
| T100, T142, T143, T78, T80, T156, T116 | unchanged: the home rule's sentences they read are as today. The check's builder ran them green against the new stubs and the engine job's walk; they must stay green with the other two programs' walks, and one that needs an edit is a finding. T143's label "no default route" is corrected (the case is `no-network` either way) | as today |

**Part B**

| Test | What it checks | Mutants |
|---|---|---|
| T159 | **The setting.** `auster network --any`: 3.6's two sentences, then the question; a no, and no terminal, say "Nothing was changed.", exit 1, and write nothing; a yes, given behind another router (so that T159c is red), writes `builds/network`, `auster-record 1<TAB>any` and a newline, mode 600, and says 3.6's sentences for a yes (the middle one only while the server is not stopped); `builds/mac` and `builds/local-name` are byte for byte as before; `$STUB_LOG` holds no `launchctl` call; it works with no network at all; a second `--any` says "already" and asks nothing; with the lock held, each of the three forms is refused as other commands are. **The engine job under `any`:** at home it starts on the home address, also when an earlier port is on another network with a router; behind another router it starts on that port's address, a VPN holding the default route or not; with only a port that has a private address and no route of its own, `not-home`, 3.1's `any` lines (no "starts by itself" while stopped), 3.2's reason from `auster restart`, 3.3's sentence and 3.4's; only a public address, `not-home`; no address, `no-network`; behind another router with `builds/mac` unreadable it still starts. **The check job** finds the address by the same rule; a changed address sends `S_ADDRESS_ANY`, an open server `S_OPEN_ANY`, and a server not found behind another router today's sentences, never `S_NOT_HOME`. `auster status` says 3.7. Plain `auster network` under `any` records the router, leaves the record, and says 3.6's last plain row, as it does after a refusal (no network). The install's question says 3.5's `any` line. **`auster network --home`:** the record gone, its two sentences, the next start behind another router `not-home`; exit 0 with no network; with no record, "already"; over a record whose value is `Any`, and over a link, "already", exit 0, and nothing left there; with the record made unremovable (`chflags uchg`, cleared afterwards), "could not be removed", exit 1, the record still there and still read as `any`. **The record through T6's table** (`tests/records-helpers.sh`: `RECORDS`, `path_of`, `readers_of`, `good`, `cases_of`, `read_with`, for the three readers): a link, a folder, over the bound, a line more, a field more, `a[$(touch f)]` as its value with `f` not made; and this record's own rows, a value `Any`, no final newline, `auster-record 0`: each is read as absent by all three (`not-home` behind another router; no 3.7 line). A folder in its place: `--any` says "could not be written", exit 1, and `--home` says "already". `auster-record 2`: read as absent by the two jobs, left byte for byte, named by `au_newer_records` (T95's two lists, `tests/t95-install-newer.sh:45` and `tests/t95-records-newer.sh:39`), and all three forms of `auster network` refuse. `auster network --all`: usage, exit 2, nothing written. While stopped (T87's rule) no form is refused | T159a (the engine job reads any record as `any`: red at the damaged ones), T159b (the same in the check job), T159c (`--any` rewrites `builds/mac`), T159d (`--any` writes without asking: red at the no), T159e (`builds/network` missing from `au_newer_records`), T159f (under `any` the home network not looked for first: red at home with an earlier port on another network), T159g (the fallback takes a port with no route of its own), T159h (`--home` leaves the record), T159i (exit 0 though the record could not be written), T159j (`--home` exits 0 though the record is still there), T159k (`au_network_read` without `au_nl_end`: red at the row with no final newline, where `auster status` says 3.7 though both jobs read the record as absent), T159l (`--any` says "starts by itself" while the server is stopped), T159m (`auster start` says under the rule `any` that it checks the server on the home network). As built, T143 and T87 read the home rule's line before the check byte for byte, at a restart and at a start |
| T95, T87 | `builds/network` in the lists of records of a newer format; the three forms among the commands not refused while stopped | as today |
| T148 | the row `any-network` | as today |

## 6. Exit criteria

1. Every sentence of section 3 is in the code byte for byte, and a test reads each one.
2. T73, T76, T104, T158 to T160 and the edited tests pass; every mutant in section 5, and every existing mutant it
   says is addressed again, was applied, seen red for its reason and seen green again; `tests/run.sh` ends with
   `test files failed: 0`, and `tests/run.sh --mutants` is green.
3. `grep -n 'route -n get default' common/*` finds nothing, and the log check of section 5 holds in T73, T158 and
   T159.
4. `grep -n 'VPN switched off\|through a VPN' site/pages/*.html` finds nothing but `index.html`'s sentence on a
   VPN into the router.
5. The words were read by a reader of the most capable model against `docs/conventions.md` section 2, and the
   owner settled section 8.
6. **Measured on a real Mac with a VPN connected, on the owner's word, before the release:** `arp -n -i <port>
   <gateway>` gives the router's entry; the engine job starts the engine at login or `auster restart`, and the
   server check passes; a device on the home network gets an answer while the VPN is on, and if it does not, what
   the VPN app's setting for local connections changes; `start`'s code with Wi-Fi off. `docs/release.md`'s step 5
   for v0.1.2 is run with the VPN on. With part B: `auster network --any`, a restart, then `auster network --home`
   and a restart, each ending with a passed check. If a Mac with two ports can be set up so: with the home network
   on the second port, a device on the first port's network gets no answer from the Mac's home address at the
   server's port, and `sysctl net.inet.ip.check_interface` on that Mac is noted; if it cannot, the question stays
   listed as not measured. What was found goes into the guide's sentence (3.9) and UL15; the Mac's own details
   stay out of tracked files.
7. The v0.1 plan and `docs/plans/app.md` carry the edits of section 4; this plan's header turns as-built; the
   changelog has its lines.
8. The design gate: the guide's pages change words only. They are built (`site/build <out> --preview`) and looked
   at; T145 to T150 pass.
9. `main` is merged into `report`, and the suite is green on the merge.

**If v0.1.2 is part A alone (N7),** criteria 1 to 3 read for the sentences, tests and mutants marked part A. T159,
T95's and T87's edits, T148's row, 3.9's part B items and criterion 6's part B measurement wait for part B.
The owner decided for both parts together (section 8, 2026-12-03), so this paragraph does not apply.

## 7. Release and rollback

**Placement.** Built on `main`, ahead of `report`, part A first, then part B, and released as v0.1.2 by
`docs/release.md`; `report` follows as v0.1.3. Part A is whole by itself and could have gone out alone; both
parts are built, and the owner decided that v0.1.2 carries both (N7, section 8). Nothing else that changes a
program rides.

**For a household.** v0.1.2 changes Auster's programs only: no build, no download. A Mac with a VPN connected
serves where it did not, and so does a Mac whose first port is on another network while a later one is on the
home network (2.1). Every other Mac serves as before, at the same address: with one network, the first port in
macOS's order that has an address is the default route's port.

**If the walk fails on some Mac** where the default route worked (a configuration nobody measured), the update's
own server check fails, the run ends with exit 4, and `auster rollback` puts v0.1.1's programs back while
`jobs/previous/` exists (`au_rollback_programs`, `common/auster:1316`).

**Rollback.**
- **On a Mac, straight after the update:** `auster rollback`, as above. `builds/network`, if someone made it in
  between, stays (the rollback deletes only `start`, `_update/engine` and `builds/stopped`) and is never opened by
  v0.1.1's programs, which hold to the recorded router and say nothing of it. It takes hold again when a later
  version is installed.
- **After v0.1.2 is released:** releases move forward only (D3.9). A fault is fixed in v0.1.3. Nothing needs
  undoing on a Mac: no record changed form, and `auster network --home` is the whole way back from the setting,
  from the server's next start.
- **A Mac restored from a backup** brings `builds/network` back with the rest of `builds/`
  (`docs/plans/backup.md`). `auster status` says the setting is on.

## 8. Decisions for the owner

**Decided (owner, 2026-12-03): all eight as recommended.** Both parts were built on the recommendations before
the answer, and nothing built changes with it. By N7 both parts go out together as v0.1.2, and by N5 nothing
else that changes a program rides with them.

| # | Decision | Recommendation |
|---|---|---|
| N1 | The setting's names at the Mac | `auster network --any` turns it on and `auster network --home` turns it off. Plain `auster network` records the router and nothing else, as today |
| N2 | Whether `--any` asks before it writes | Yes. It is the one command that takes the server outside the household's network, and away from home it takes hold within about a minute with no restart (2.2). It says what it opens, then asks |
| N3 | A notification of its own when the server is down because the Mac is not on its home network | Yes, `S_NOT_HOME`, in place of "did not answer its check twice in a row": it says the server starts by itself once the Mac is back, and names `auster network` for a new router |
| N4 | Under `any`, whether a running server follows the Mac to a new network by itself | Not in v0.1.2: the check job notifies and `auster restart` moves it, as for a new address today. Following by itself is the front door's |
| N5 | What else rides in v0.1.2 | Nothing that changes a program |
| N6 | Turning the setting on or off: restart the engine, or say that it holds from the next start | Say it, as plain `auster network` does today. `auster restart` is refused while the server is stopped, and a command that sets a rule should not also stop people's answers. The cost: after `--home`, a server already running on another network keeps answering there until a restart, which `--home`'s second sentence says |
| N7 | Whether v0.1.2 waits for part B | Build part A first. Release both together unless the owner wants the VPN fix sooner, in which case v0.1.2 is part A alone |
| N8 | Whether `auster status` names `--any` to someone whose Mac is not on its home network | No. That reader is most often away from home, where the setting opens the server to strangers. The usage line and the guide name it |

## 9. Not in this plan

- A subnet setting, several home networks, or more than one address served at once (the front door's plan).
- IPv6. A Mac with only IPv6 addresses is `no-network`, as today.
- A server that moves by itself when the network changes (N4).
- Under `any`, a network with no router (two machines on a cable with addresses set by hand).
- A VPN app's own blocking of local connections: Auster cannot change it; the guide names it once measured.
- A Mac reached through a VPN from outside the home. The engine listens on the port's address alone, as today.
- **The rule is read at a start only,** as today. An engine started at home stays bound to that address when a
  laptop leaves, and a VPN or a second network joined afterwards changes nothing until the next start.
- **`not-home` has two rarer causes** that the new second lines do not fit: an unreadable `builds/mac`, and a
  router not yet in the ARP table at a login. The first is said by `auster status`'s own lines on the figures; the
  second passes at the next try.
- **Someone on the home network who answers ARP for the router** can make the next start `not-home`, as today.
  The key still stands, and the notification says "at home".
- **Within about a minute of changing the setting,** `start` may hold a code written under the other rule. Every
  sentence is true under either (section 3). In the same window the check job, under `any`, may name a changed
  address though devices still reach the server at the old one.
- **After `auster network --home` away from home,** a server started under `any` keeps answering on that network
  until a restart (N6). `--home` says so itself. After it, `auster status` has no line for the setting, and the
  check job sends nothing: under the home rule its walk finds no address there.
- **`S_NOT_HOME` and today's three sentences share the one record of what was told** (`ST_TOLD_PROBE`). When the
  cause changes with no passed check in between, the sentence said first stands and the other is not sent.
- The sentences that say "on the home network" where the setting is `any` and the Mac is elsewhere: the
  installer's and the update's ("Checking the server on the home network...", the install's last line, and the
  sentences of the update's own checks of the server in `au_update_check` and `au_switch_check`) are left as they
  are, and so are `auster status`'s two lines on a `.local` name that macOS has changed. `auster start` and
  `auster restart`, which `--any` itself names, say "Checking it on the network this Mac is on..." under the rule
  `any` (as built; the words read at the build, part B).
- **An engine that is running when the Mac moves** to a network that hands it the same address may answer there
  with no restart, under either rule (not measured, section 1). The rule is read at a start only.

## Review corrections (triple-check 2026-12-03)

Pass 1, four lenses, each returning build-ready-with-fixes. Both blockers were confirmed against the code before
they were folded. What changed, each in the sections above:

1. **The way back from `any` worked only at home** (correctness; security and words). Plain `auster network`
   records whatever network the Mac is on (`common/auster:1063`), so away from home it would have made that network
   the home network, and with no network it could not turn the setting off. Now `auster network --home` removes
   the record and needs no network; plain `auster network` leaves the setting alone (2.2, 3.6, 3.7, N1).
2. **`--any` can take hold within a minute, with no restart** (security and words): the engine job that is down
   for `not-home` is started again by launchd about once a minute. The first draft's reason for asking nothing was
   false. `--any` now says what it opens and asks (2.2, 3.6, N2), and its words say when it takes hold.
3. **A self-assigned address** counted as an address, so a Mac with no network would have been told it was not on
   its home network. It counts as none (platform; 2.1 step a, T104).
4. **Under `any` the first private address** could be a cable or a gadget with no router, ranked above the home
   port. The home network is now looked for first, and the fallback needs a router of the port's own (platform;
   security; 2.1, 2.2).
5. **`auster status` no longer names `--any`** to a Mac that is not on its home network, and "starts by itself"
   is said only while the server is not stopped (3.1, N8). `S_NOT_HOME` says the server starts by itself once the
   Mac is back, and "at home" (3.8).
6. **Sentences for `any` are true under either rule,** since `start` may be up to a minute older than the setting
   (3.1 to 3.4). `S_OPEN_ANY` is new; the install's question has a line for `any` (3.5, 3.8).
7. **The record's reader:** `au_line_read` takes a record with no final newline and the jobs' readers do not, so
   `au_network_read` adds `au_nl_end`; the write is `withdrawn_write`'s form, which refuses a folder (2.2).
8. **The check job** reads the setting and `start` once each in its main shell; `address` runs in a subshell and
   could not hand a reading on (2.2, 3.8, section 4). `S_NOT_HOME` asks for a `start` of this boot.
9. **Section 2.3** gained what can be seen without a key, the `.local` name, and that a key read elsewhere works
   at home until it is revoked.
10. **The manifest** gained `site/pages/index.html`, `docs/plans/site.md`'s page rows, `docs/plans/app.md`, the
    v0.1 plan's `open` and its rows of T143 and T6, the engine job's header, and `tests/records-helpers.sh`; the
    driver's header came out (it says nothing of the home network).
11. **Tests:** existing mutants in rewritten code are addressed again (T73b, T73c, T78a, T131c, T65c, T100a,
    T100b); the stubs take the real commands' forms, with `STUB_NET_ROUTE_IF` and an empty gateway in `STUB_NET2`;
    T0's rows are named; the log check is spelled out; T73 gained the names-and-numbers cases, `(incomplete)` and
    3.4's sentence; T158 uses `install_env` and `run_install` and reads that the two old refusals are gone; T159
    gained the question, the lock, the folder, `--home`, and T6's rows in full; T160 gained the stopped case and
    the other boot's `start`.
12. **Exit criteria:** the one that grepped v0.1.1 for the record's name was no gate (a tag does not move) and
    became 2.2's evidence; the log check is said per run; a grep holds the guide's two removals; the measurement
    gained Wi-Fi off and the two-port question.
13. **Section 7** says what is wider than today, that a record left by a rollback takes hold again later, and
    that a restored Mac brings the setting back.

Raised and not taken: making the plain `route get default` an untold call in the stubs. It stays answered, since
`report`'s programs still read it until that branch is merged (exit criterion 9), and the log check does the work.

### Second-pass re-check (2026-12-03)

One reviewer read the fold above against the code and against itself: no blocker, build-ready-with-fixes. Each
finding was confirmed in the code before it was folded. What changed:

1. **T158's mutants** named a comparison the recorders do not have. There is now one per program, and the table
   says where `auster network` differs from the jobs by design (section 5).
2. **Part A breaks T6's helper,** which lifts `start_address` out of the check job by name
   (`tests/records-helpers.sh:41`, `:137`). T6 is edited in part A (sections 4 and 5).
3. **T73's case of a device that is no hardware port** gives `no-network` by 2.1, not `not-home`. The list is
   split, and the odd device names are in the hardware ports' list too, or T73g would stay green.
4. **`--home` over a damaged record or a link:** 2.2 and 3.6 disagreed. It removes whatever file or link is there,
   and says "already" unless the record read as `any` (2.2, 3.6, T159).
5. **"could not be removed" had no test.** T159 makes the record unremovable with `chflags uchg`, with T159j.
   Tried 2026-12-03: `rm -f` fails on such a file while another file in the same folder is removed.
6. **Existing mutants:** T73a joins the list; T142b and T80a name lines that part A keeps byte for byte, and T80a
   is addressed again in part B (sections 4 and 5).
7. **`au_network_read`'s `au_nl_end`** has a mutant, T159k.
8. **`S_NOT_HOME` could be false** with the Mac back on its home network, or with a `builds/mac` that does not
   read. It now also asks that the check job's own walk found no home address and that `mac` reads (3.8, T160,
   T160e). Where the check job gets this boot's session is said.
9. **`--home` away from home:** a running server keeps answering there until a restart. `--home` gained a
   sentence that says so, and the limit is listed in section 9 and under N6.
10. **Smaller:** the mode 600 comes from a `chmod` the plan now names (2.2); an empty router in the stubs is
    still "no entry" (section 5); T159's yes case runs behind another router, so that T159c is red; the exit
    criteria say how they read for part A alone; the jobs' headers name the new record (section 4); 3.6's `any`
    row follows every outcome of plain `auster network`; N8 no longer claims words 3.6 does not have; three line
    references were corrected.

This second fold was audited inline (each new string present, each superseded one gone). No further reviewer read
it.

### The words read at the build (2026-12-03)

Exit criterion 5's reader (one agent of the most capable model, read-only) read part A's sentences as built, the
changelog's two items and the two changed lines of the guide against `docs/conventions.md` section 2. The 14
sentences of part A in the code were byte for byte section 3's. Five findings, each confirmed and folded:

1. **`auster open`'s sentence for `not-home`** ("In Terminal, `auster network` records a new router at home.") had
   no "if", and its "at home" read as describing the router: someone away from home who followed it would record
   that network's router as the home one. It now reads as status's line does (3.3; T131, T160; `docs/plans/app.md`
   and B6 in `docs/plans/v0.1.md`).
2. **"is not a home network's (a private address)"** could be read backwards, the parenthesis taken for the Mac's
   own address. Both sentences now say "is not the kind a home router gives out (a private address)" (3.5, 3.6;
   T158, T160).
3. **The changelog and the devices page implied that devices reach the server while a VPN is on,** and spoke for
   every VPN app; neither is measured (section 1). They now say that the server can start while a VPN app is on,
   that it never listens on the VPN, and that devices which get no answer while it is on mean switching it off
   (3.9). The install page names switching the VPN off as the way on when the installer cannot see the router
   while one is on.
4. **The changelog's second item** gave `auster open` and the app what only the notification gained.
5. **"ports" in the changelog** became "connections": a household meets "port" as the number in the address.

Audited two-sided inline: each new sentence is in the code, the tests and section 3 once, and neither superseded
one is left in `common/`, `tests/`, `docs/`, `site/` or `CHANGELOG.md`.

### The words read at the build, part B (2026-12-03)

The same kind of reader (one agent of the most capable model, read-only) read part B's sentences as built, the
changelog's third item, the guide's changed lines and the plans' new lines, against `docs/conventions.md` section 2
and the code. The 21 sentences of part B were byte for byte section 3's. One finding was a must-fix; each one below
was confirmed in the code and folded:

1. **A second `auster network --home` gave a false all-clear.** "Auster's server already answers on its home
   network alone." was said from the record alone, while a server started under `any` could still be answering on
   another network. It now speaks of the setting, and says that such a server keeps answering there until `auster
   restart` (3.6).
2. **"Starts by itself within about a minute" was said to a stopped server too,** which nothing starts. `--any`
   says it only while `builds/stopped` is absent, as `auster status` does (3.6; T159l).
3. **`auster status` said "any Wi-Fi or wired network", and "that network" of none in particular,** where every
   other sentence says "other" networks and the code asks more of one (a private address, a route of the port's
   own). It says "other Wi-Fi and wired networks ... such a network" (3.7).
4. **"Checking it on the home network..." was false in the flow `--any` sends its reader into:** away from home,
   `auster restart` said so and then that the server answered. `auster start` and `auster restart` say "on the
   network this Mac is on" under the rule `any` (section 9).
5. **The guide gave `--home` as the way back with no "from its next start",** did not say what makes a next
   start or that away from home it can come within a minute, read a server that "stays at its old address" as
   still working, and did not say how to tell that the setting is on. The devices page's two paragraphs, the
   commands list and the status list say each now, and "What leaves the Mac" names the setting (3.9).
6. **`--home`'s failure named no way on:** it names `auster stop` (3.6).
7. **Smaller:** "had ... can" became "had ... could", true in the minute after the setting changes (3.1, 3.2);
   `auster open`'s sentence gained the way on (3.3); `S_ADDRESS_ANY` says that the restart moves the server to
   whichever network the Mac is on now (3.8); the install's line says the setting is on and how to end it, where
   it called a command "set" (3.5); the changelog's "then" became "from its next start"; the v0.1 plan no longer
   says the setting is off "on every Mac until someone turns it on" (a restored backup brings it back, section 7)
   or changed "only at the Mac" (a command typed as the Mac's account, also over SSH).

Also found by this read, in a line already published: the measured Mac's VPN was named by its protocol in section
1. The line now says "a tunnel". And one limit older than this plan, now in section 9: a running engine and a
network that hands the Mac the same address.

Audited two-sided inline: each new sentence is in the code, the tests and section 3, and no superseded one is left
in `common/`, `tests/`, `docs/`, `site/` or `CHANGELOG.md`.

### The fold re-checked (2026-12-03)

One more reader of the same kind, read-only, checked the fold above against the code: section 3 byte for byte, the
guide's changed lines, the changelog's item, this plan's as-built note and T159's row. Nothing a command says was
false of the code. Folded:

1. **The devices page said less of a name taken on another network than of one taken at home,** where the same
   page's own risk says such a device can also read the key and the conversations a browser has saved. It says so
   in both places now, and so does 2.3.
2. **"What leaves the Mac" linked to the page's risks,** which speak of the home network; it links to "At home
   only", where the setting is, and its clause says who can read what crosses another network (3.9).
3. **Smaller, in this plan:** 2.2's "every Mac until someone changes it" and section 7's "the whole way back" now
   carry the restored backup and "from the server's next start"; section 5 claims the default route's count for
   the engine job's runs in T159, where it is made; the as-built note names the start and restart lines, the
   guide's pages and the two tests that read the home rule's line; section 9 lists every sentence left saying "on
   the home network". The devices page says "when that address ends .local", since a Mac with no such name gave
   its devices a number that differs on another network.

Read and left: "someone at the Mac" in the guide and the changelog (none says "only", and `auster status` says
while the setting is on); "`auster network --home` ends that" in two sentences (what it ends is the setting, and
the command says the rest itself). For the owner, not of this fold: `auster restart` after `--home`, away from
home, waits the check's whole three minutes before it says that the Mac is not on its home network; and the first
sentence of "What leaves the Mac" ("is ever sent to anyone outside your home") stays as it is, true to the letter.

## Measured with a VPN connected (exit criterion 6), 2026-12-03

On the development Mac, whose only port in use is Wi-Fi, with a VPN app connected and holding the default route,
on the owner's word and before the release. The Mac's own details are kept out of this repo.

- `docs/release.md`'s step 5 for v0.1.2, run with the VPN on: the update's restart started the engine through the
  new programs, and the server check passed. The engine job's walk read the router's entry on the Wi-Fi port with
  `arp` and found the one recorded in `builds/mac`.
- `auster restart`: the engine started and the check passed. `auster network --any` and a restart, then `auster
  network --home` and a restart: each passed its check, and `builds/network` was gone after `--home`.
- A phone on the home Wi-Fi opened the chat page while the VPN was on. The VPN app's setting for local connections
  was not looked at, so the guide gains no sentence on it (3.9); the devices page's sentence for devices that get
  no answer while a VPN is on stands.
- With Wi-Fi off, `auster restart` exited 4 with `no-network` and its sentence, and `auster status` said the same;
  with Wi-Fi back, `auster restart` passed. The restart waited the check's whole 180 s before it said so, as after
  `--home` away from home (the note for the owner above).
- Not measured: the two-port question, since the Mac has one port in use.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|
| 2026-12-03 | 1, the whole plan | correctness and architecture; security and words; platform facts (macOS networking, measured read-only); builder simulation and test-plan audit | four agents; the builder built the engine job's walk, the stubs, T73, T76 and T104 in a worktree and ran them and their mutants; both blockers checked inline; fold by the session's model | Fable 5.2 for three lenses and the fold, Sonnet for the builder | Auster `fa8573f` | build-ready-with-fixes; corrections folded (the section above) |
| 2026-12-03 | 1b, the fold | the fold against the code and against itself; every line reference printed beside its source line | one agent, read-only; its findings confirmed inline before folding; the second fold audited two-sided inline | Fable 5.2 | Auster `fa8573f` | build-ready-with-fixes; corrections folded (the second-pass block above) |
| 2026-12-03 | the words, at the build | part A's sentences as built, the changelog's items and the guide's changed lines, against `docs/conventions.md` section 2 and the code | one agent, read-only; its findings confirmed inline before folding | Fable 5.2 | the working tree on `f79f27f` | five findings, folded ("The words read at the build") |
| 2026-12-03 | the words, at the build, part B | part B's sentences as built, the changelog's third item, the guide's changed lines and the plans' new lines, against `docs/conventions.md` section 2 and the code | one agent, read-only; its findings confirmed inline before folding | Fable 5.2 | the working tree on `3cb8b65` | one must-fix and fourteen smaller findings; folded ("The words read at the build, part B") |
| 2026-12-03 | fitted re-check of part B's fold | the fold's sentences against the code, section 3 byte for byte, the guide's and the changelog's changed lines, the as-built note, T159's row | one agent, read-only; its findings confirmed inline before folding | Fable 5.2 | the working tree on `3cb8b65` | no must-fix; two guide wordings and six smaller findings folded, two read and left ("The fold re-checked") |

Key paths: `common/auster-engine` (`home_address`, `mac_read`, `paused_live`, `fault`, step 5), `common/auster-check`
(`address`, `start_address`, `mac_read`, `part`, `withdrawn_write`, steps 3 and 6, the `S_` sentences),
`common/driver.sh` (`au_home_network`, `au_step4_measure`, the question's Address lines, `au_update_measure`, the
jobs' plists), `common/auster` (`au_router_now`, `au_cmd_network`, `au_line_read`, `au_nl_end`, `au_newer_records`,
`au_ready`, `au_yes`, `au_start_words`, `au_server_check`, `au_checked`, `au_cmd_open`, `au_status`, `au_usage`),
`tests/stubs/route`, `arp`, `networksetup`, `ipconfig`, `tests/stub-lib.sh`, `tests/records-helpers.sh`,
`tests/job-helpers.sh`, `tests/install-helpers.sh`, `tests/t73-engine-address.sh`, `tests/t104-engine-no-network.sh`,
`tests/t76-*.sh`, `tests/t67-*.sh`, `tests/t131-open.sh`, `tests/t95-*.sh`, `tests/t6-records-read.sh`,
`tests/mutants/` (T73a to T73c, T78a, T80a, T100a, T100b, T104a, T131c, T142b, T65c),
`site/pages/devices.html`, `install.html`, `use.html`, `index.html`, `docs/plans/site.md`, `docs/plans/v0.1.md`
(BD9, B4 step 5, B6, D3.1, D3.10, UL15), `docs/plans/app.md`, `docs/conventions.md` section 2, `docs/release.md`.
