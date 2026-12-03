# The home network, found by its port (v0.1.2)

> **Status: not yet checked.** Run `check it` before anything is built from this plan. Asked for by the owner on
> 2026-12-02, after v0.1.1's step 5 (`docs/release.md`): a VPN on the Mac stopped the engine from starting, and
> "we need to allow the use of VPNs". Scope agreed the same day: (1) the rule stays for every Mac, the recorded
> router its default; (2) the home network is found by its port; (3) clear words that name `auster network` when
> the network is not the recorded one; (4) one setting the household can change at the Mac. No subnet setting;
> where the front door listens is the front door's plan (`SPEC.md`).

Code is cited as it stands at `e352f49`.

## 1. What the code does today

**The rule (BD9, `docs/plans/v0.1.md:158`).** The server listens on `127.0.0.1` and on one more address: this
Mac's address on the home network recorded at install, which Auster knows by the router's hardware address in
`builds/mac`. The engine is started with `--host "127.0.0.1,$ADDR"` (`common/auster-engine:311`).

**Four copies find that network, each from the default route** (`route -n get default`):

| Where | Function | Used for |
|---|---|---|
| `common/auster-engine:199` | `home_address` | every start of the engine (B4 step 5); `not-home` or `no-network` into `start` otherwise, a wait of 60 s, exit, and launchd starts the job again (`fault`, `:112`) |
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

**Measured 2026-12-02 and 2026-12-03, on a Mac with a VPN app connected** (a WireGuard tunnel holding the default
route), and again with it off:

- The Mac's own port keeps a default route of its own beside the tunnel's: `route -n get -ifscope <port> default`
  gives the home router as `gateway:` and the port as `interface:`, VPN on or off.
- For a port with no such route, the same command exits 0, prints nothing, and writes `not in table` on stderr.
  So the lines are what is read, never the exit status.
- `networksetup -listnetworkserviceorder` gives the ports in the order macOS prefers them, one line each of the
  form `(Hardware Port: Wi-Fi, Device: en0)`. A VPN's service is listed with an empty device.
- The router's entry in the ARP table is there with the VPN on, and equals the one in `builds/mac`. With the VPN
  off, `arp -n -i <port> <gateway>` gives it, and names no entry for another port.

Not measured: `arp -n -i` with the VPN on (the entry was read without `-i`); any other VPN app or protocol; and
whether a VPN app, once the engine listens, lets the home's devices reach the Mac. Section 6 says when each is.

**What a household is told today.** `auster status` says "this Mac is not on the home network Auster was installed
on" and names no way on (`au_start_words`, `common/auster:2294`). The check job has no notification for it: after
two checks that found no server it says the server "did not answer its check twice in a row" (`S_FAILED`,
`common/auster-check:173`). `auster open` says the server "only runs there" (`common/auster:2141`). So a household
with a new router learns the command only from the guide's page on devices.

## 2. The rule from v0.1.2

BD9 stands: one address beside `127.0.0.1`, on a Wi-Fi or wired port, private. Two things change: how the port is
found, and one setting.

### 2.1 Finding the port

The default route is no longer read. Every finder walks the Mac's ports instead:

```
ports:  the devices of `networksetup -listnetworkserviceorder`, in its order: each line matching
        ^\(Hardware Port: .*, Device: ([a-z][a-z0-9]{0,15})\)$   (a service with no device gives none)
        kept only when `networksetup -listallhardwareports` holds the line `Device: <device>`, as today;
        a device named twice is taken once

for each port, in order:
  a. its address: `ipconfig getifaddr <device>`, an IPv4 address by pattern, each part at most 255.
     None: the next port. Not private (10/8, 172.16/12, 192.168/16): the next port.
  b. the setting is `any` (the engine job and the check job only): this is the address. Done.
  c. its router: `route -n get -ifscope <device> default` must hold a line `gateway: <IPv4>` and the line
     `interface: <device>`, this device. Otherwise the next port.
  d. the router's hardware address: `arp -n -i <device> <gateway>`, the field after `at`, six parts of one or
     two hex digits, written as today (two digits each, lower case). Otherwise the next port.
  e. the engine job and the check job: it equals `mac`'s `router`: this is the address. Done. Otherwise the
     next port.
     the installer and `auster network`: this is the network to record. Done.

no port gave an answer:
  no port had an IPv4 address at step a:   no-network
  otherwise:                               not-home
```

- The order is macOS's own, so with two ports on the home network the engine takes the address macOS itself
  prefers, which is the one the household's devices were given at install.
- The two codes keep their names and their place in `start`; no record changes form. `no-network` now means
  "no Wi-Fi or wired port has an address"; `not-home` means "a port has one, but none that the rule accepts".
- The installer and `auster network` tell three ways of finding nothing apart, for their sentences (section 3.5,
  3.6): no port with an address; ports with addresses but none private; a private address but no router seen.
- **Three copies, not four.** `common/driver.sh` reads `common/auster` (`:110`), so the installer's
  `au_home_network` calls the function `auster network` uses and keeps only its own sentences. The engine job and
  the check job stand alone by design and keep a copy each. T158 runs one table of networks through all three.

### 2.2 The setting

One new record, `builds/network`, in D3.1's one-line form:

```
auster-record 1<TAB>any
```

- **Absent:** the rule above with the recorded router. This is every Mac until someone changes it.
- **`any`:** the engine job and the check job stop at step b: the first Wi-Fi or wired port, in macOS's order,
  with a private address. No router is asked for, and `mac`'s `router` is left as it is.
- **Anything else is read as absent,** so the stricter rule holds: not a regular file, a link, over 4,096 bytes,
  a second line, a field more or fewer, a value other than `any`, no newline at its end, or a newer format
  (`auster-record 2`). A newer one is also named by `au_newer_records` (`common/auster:429`), as every record of
  D3.1 is, and is never rewritten.
- **Written** by `auster network --any`, by rename, mode 600, as `builds/local-name` is
  (`au_localname_write`, `common/auster:712`). **Removed** by plain `auster network`, after it has written the
  router into `builds/mac`. Nothing else writes or removes it: not an install, not an update.
- **Why a record of its own,** and not a value in `mac`'s `router` line: `mac` is matched whole by four readers
  (the engine job, the check job, `common/auster`, `capability-lib.js`'s `auCapParseMac`). A new value there
  would make v0.1.1's programs, put back by `auster rollback`, read `mac` as absent. A record they never open
  leaves them on the stricter rule.

**The command.** `auster network --any` writes the record; `auster network` records the router this Mac's port
goes through now and removes it. Both take the lock, as today (`docs/plans/v0.1.md:806`), and neither restarts
anything: the engine reads the rule at its next start, and both name `auster restart`. `auster network --any`
needs no network at the time. Any other argument is a usage error (exit 2). The usage line reads `network [--any]`.

**What `any` does not do.** The engine still listens on one address, chosen at its start. When the Mac moves to
another network the server does not follow by itself: the check job sees the new address and notifies, as it does
today when the router gives the Mac a new one, and `auster restart` moves it. Following by itself is left to the
front door's plan.

### 2.3 What `any` opens

On a network that is not the household's own, anyone on it can reach the server's port. Requests still need a
device's key. Plain HTTP is as on the home network: anyone on that network who sets out to can read what is sent,
the keys included. `auster network --any` says so when it is run (section 3.6), `auster status` says the setting
is on (section 3.7), and the guide's page on devices carries it (section 3.9).

## 3. The words

Fixed sentences, by `docs/conventions.md` section 2. "Router" below is the rule with the recorded router (no
record, or one not read); "any" is the setting. Which one applies is read from `builds/network` when the sentence
is said. A sentence marked "as today" is byte for byte the one in the code.

### 3.1 `auster status`, the engine job's last start (`au_start_words`)

| Code, rule | Sentences |
|---|---|
| `not-home`, router | `The engine job's last start: this Mac is not on the home network Auster was installed on, so it did not start the engine (not-home).` (as today) |
| | ``The server starts by itself once this Mac is on that network again. If the home network has changed (a new router), `auster network` records the one this Mac is on now; `auster network --any` lets the server answer on any Wi-Fi or wired network instead.`` |
| `not-home`, any | `The engine job's last start: this Mac has no private address on a Wi-Fi or wired network, so it did not start the engine (not-home).` |
| | `The server starts by itself once it has one.` |
| `no-network`, either | `The engine job's last start: this Mac had no network connection, so it did not start the engine (no-network).` (as today) |

### 3.2 The server check's reason (`AU_CHECK_WHY`, `common/auster:859`)

| Code, rule | Reason |
|---|---|
| `not-home`, router | `this Mac is not on the home network Auster was installed on, so the engine job did not start the engine (not-home)` (as today) |
| `not-home`, any | `this Mac has no private address on a Wi-Fi or wired network, so the engine job did not start the engine (not-home)` |

The check's own next sentence already names `auster status` (`au_checked`, `common/auster:981`), where 3.1's way
on is.

### 3.3 `auster open` and the app (`au_cmd_open`, `common/auster:2140`)

| Code, rule | Sentence |
|---|---|
| `not-home`, router | ``This Mac is not on its home network, and Auster's server only runs there. If the home network has changed, in Terminal `auster network` records the new one.`` |
| `no-network`, router | `This Mac is not on its home network, and Auster's server only runs there.` (as today) |
| either code, any | `This Mac has no Wi-Fi or wired network that Auster's server can answer on, so it is not running.` |

### 3.4 The engine job's log (`common/auster-engine:278`)

| Rule | Sentence after the code |
|---|---|
| router | `this Mac is not on the home network Auster was installed on, and the engine listens nowhere else.` (as today) |
| any | `this Mac has no private address on a Wi-Fi or wired port, and the engine listens nowhere else.` |

### 3.5 The installer (`au_home_network`; the question, `common/driver.sh:630`)

| When | Sentence |
|---|---|
| no port has an address | `This Mac has no network connection now. Auster serves only on the home network it is installed on: connect to it, then paste the line again.` (as today) |
| ports have addresses, none private | `This Mac's address on its Wi-Fi or wired network is not a home network's (a private address). Auster serves only on a home network, so nothing was installed.` |
| a private address, no router seen | `This Mac cannot see its router's hardware address, which Auster records to know the home network. Nothing was installed.` (as today) |
| the question's second Address line | `whose router is <router>. It listens nowhere else: not on another network, and not on a VPN this Mac uses.` |

Two refusals go: "does not go through a router Auster can see", and "which is not a Wi-Fi or wired port (a VPN?)
... turn the VPN off".

### 3.6 `auster network`

Plain, as today but for the marked lines:

| When | Sentence |
|---|---|
| recorded | `The home network is now the one whose router is <router>, where this Mac is <address>.` (as today) |
| recorded, and the setting was `any` | then: `The server no longer answers on other networks.` |
| after either | the name's sentence and ``The engine listens on it from its next start: `auster restart` moves it there now.`` (as today) |
| no port has an address | `This Mac has no network connection now, so no home network was recorded.` (as today) |
| ports have addresses, none private | `This Mac's address on its Wi-Fi or wired network is not a home network's (a private address), so nothing was recorded.` |
| a private address, no router seen | `This Mac cannot see its router's hardware address, so nothing was recorded.` (as today) |
| `builds/network` could not be removed | `builds/network could not be removed, so the server still answers on other networks.` (exit 1) |

`auster network --any`:

| When | Sentences |
|---|---|
| written | `Auster's server will answer on any Wi-Fi or wired network where this Mac has a private address, not only at home.` |
| | `Anyone on such a network can reach the server, which still asks every device for its key; and anyone on it who sets out to can read what is sent, the keys included.` |
| | ``It listens there from its next start: `auster restart` moves it now. `auster network` goes back to the home network alone.`` |
| not written | `builds/network could not be written, so nothing was changed.` (exit 1) |

`--any` leaves `builds/mac` and `builds/local-name` as they are.

### 3.7 `auster status`, while the setting is `any`

One line, after the recipes' lines:

``The server answers on any Wi-Fi or wired network where this Mac has a private address, not only at home. `auster network` goes back to the home network alone.``

### 3.8 The check job's notifications

| Name | When | Sentence |
|---|---|---|
| `S_NOT_HOME` (new) | where `S_FAILED`, `S_NEW_KEPT` or `S_NEW_ALONE` would be sent today (`common/auster-check:686`), the rule is router, and `start`'s code is `not-home`: in their place | `Auster's server on this Mac is not running, because the Mac is not on its home network. If the home network has changed (a new router), auster network records the one it is on now.` |
| `S_ADDRESS` | as today, rule router | as today |
| `S_ADDRESS_ANY` (new) | as `S_ADDRESS`, rule any | `This Mac's network address has changed, so devices cannot reach Auster's server. auster restart moves the server to the new address.` |

`S_NOT_HOME` adds no state: the count of failed checks and what was told are kept as today, so it is sent once,
after the second check that found no server (or the first, for a build that has not passed a check). With the rule
`any`, or the code `no-network`, today's three sentences stand. No notification holds an address, a name or a path
(D3.5; T20's rule).

### 3.9 The guide

At the build, in `site/pages/`:

- `install.html:10`: "with any VPN switched off" goes. The item says the installer records the home network and
  that a VPN on the Mac can stay on.
- `devices.html:20`, "At home only": "through a VPN" goes from the list of where it does not answer. It gains: a VPN
  on the Mac does not stop the server; `auster network --any`, what it opens (section 2.3), marked
  `data-obligation="any-network"`; and plain `auster network` as the way back. A sentence on a VPN app's own
  setting for local connections is written only from what section 6's measurement finds.
- `use.html:51`: the `auster network` item gains `--any`.

At the same commit as the page, `docs/plans/site.md` section 9 gains the row for `any-network` (this file; a phrase
from the first sentence of section 2.3; page `/devices/`; word `not yours`), and `site/pages.tsv` its id, so T148
holds the page to it. The row cannot come before the page: T148 asks for both.

## 4. What changes, by file

| File | Change |
|---|---|
| `common/auster` | `au_router_now` becomes the walk of 2.1 in its recording form, with three outcomes for nothing found; `au_network_read` (the record, by `au_line_read`); `au_cmd_network` takes `--any`, writes and removes the record, says 3.6; `au_start_words`, `AU_CHECK_WHY` and `au_cmd_open` choose by the rule (3.1 to 3.3); `au_status` says 3.7; `au_newer_records` lists `builds/network`; the usage line and the dispatcher; the header's list of commands and records |
| `common/driver.sh` | `au_home_network` calls `common/auster`'s walk and keeps its three refusals (3.5); the question's line; the header |
| `common/auster-engine` | `home_address` becomes the walk, with the setting read by a reader of its own, in the manner of `paused_live` (`:119`); the log sentence by the rule (3.4); step 5's comment |
| `common/auster-check` | `address` becomes the walk with the same reader; `start`'s code read beside its address (`start_address`, `:314`); `S_NOT_HOME` and `S_ADDRESS_ANY` (3.8); the header's notification rules |
| `tests/stubs/`, `tests/stub-lib.sh` | section 5 |
| `tests/` | section 5 |
| `site/pages/install.html`, `devices.html`, `use.html`; `site/pages.tsv`; `docs/plans/site.md` section 9 | 3.9 |
| `docs/plans/v0.1.md` | BD9's row (`:158`); B4 step 5 (`:580`); B6's `network` (`:681`); D3.1's table gains `network` beside `local-name` (`:1051`); the rows of T73, T100 and T104 in its test table; UL15 (`:2200`) names what section 6 measured |
| `docs/conventions.md` | section 2's list of where the home address may appear is unchanged; nothing to edit unless the words' reader finds otherwise |
| `CHANGELOG.md` | under `## Unreleased`: a VPN on the Mac no longer stops the server; `auster network --any` |
| `SPEC.md` | the phase 2 row and Next, at the build and at the release |

No change to `install.sh` (but its version line at the release), `registry.tsv` (the same), `capability-lib.js`,
`updates.sh`, the app, or any record but the new one. `builds/mac` keeps its form and its `router` line.

## 5. Tests

Run by `tests/run.sh` under bash 3.2 with the bare PATH (T98). Each mutant is a `sed` script in
`tests/mutants/T<n><letter>` whose first line names the file it changes, applied to a copy; it must turn its test
red for the reason given and the test must be green again without it. Mutants of code this plan adds name the
planned function; the builder corrects an address to the code as built, never the change it makes. No test runs
the real `launchctl`, `osascript`, `security`, `open` or `tmutil`.

**The stubs** (`tests/stubs/`, described in `tests/stub-lib.sh:109`). Every default keeps today's one network, so
a test that sets nothing sees what it sees now.

| Stub | Gains |
|---|---|
| `networksetup` | `-listnetworkserviceorder`, in macOS's form, from `STUB_NET_SERVICES` (`Name=device\|...`; a name with an empty device is a VPN's service); its default is `STUB_NET_PORTS`' list |
| `route` | `-n get -ifscope <device> default`: the gateway of that device's network and `interface: <device>`; for a device with no network, nothing on stdout, `not in table` on stderr, exit 0. The plain `get default` stays, answered from `STUB_NET_DEFAULT` (default `STUB_NET_IF`): a tunnel's name there is a VPN holding the default route while the ports keep theirs |
| `arp` | `-n -i <device> <address>`: the entry when that device's network has that gateway, `no entry` and exit 1 otherwise |
| `ipconfig` | `getifaddr` for a second device |
| a second network | `STUB_NET2`, `device,address,gateway,router` (empty: none), answered by all four |

`STUB_NET_IF=utun0` no longer stands for a VPN (it leaves `en0` with no address): T73, T76 and T104 use
`STUB_NET_DEFAULT=utun0`. T0's fixture rows cover each new form.

| Test | What it checks | Mutants |
|---|---|---|
| T73 (rewritten) | The engine job's address under the rule with the router. **Home,** `start` says `starting` and the engine's `--host` is `127.0.0.1,<address>`: today's three cases; a VPN holding the default route (`STUB_NET_DEFAULT=utun0`), with a VPN's service first in the order; the home network on the second port in the order while the first has a private address behind another router; two ports on the home network, where the first in the service order is taken though the hardware ports list them the other way round. **Not home:** today's cases but the VPN one (a public address, 169.254, 172.32/16, another router, no ARP entry); a device the service order names that is no hardware port; a port whose own route names another device as its interface. In every case the stub `route`'s log holds no `get default` without `-ifscope` | T73a (rewritten: a device taken without asking the hardware ports), T73b and T73c as today, T73d (the port found by the default route again: red at the VPN case), T73e (the ports walked in the hardware ports' order: red at the two-port case), T73f (the gateway read without `-ifscope`: red at the second-port case) |
| T76, T104 (edited) | T76's `not-home` fault is another router. T104: no port with an address gives `no-network`, and `status` says so; a port with a public address gives `not-home`; its VPN half goes (T73 has it) | T76a as today; T104a (rewritten: `not-home` written for both) |
| T158 | **The three finders agree.** One table of networks (home; a VPN holding the default route; another router; the home network on the second port; a public address; no address; no ARP entry; no route of the port's own), each run through the engine job (`start`'s code and address), the check job (the address in `_update/engine`) and `auster network` in a copy of the data root (the router recorded and the address said, or its sentence). The installer's half: a first install with a VPN holding the default route asks its question with the home address and router, and each of 3.5's three refusals is said for its network | T158a to T158c (in each program in turn, step e's comparison dropped or step c's line `interface:` not compared, so that one program disagrees with the other two), T158d (the installer keeps a finder of its own that reads the default route) |
| T159 | **The setting.** `auster network --any`: `builds/network` is `auster-record 1<TAB>any` and a newline, mode 600; 3.6's three sentences; `builds/mac` and `builds/local-name` byte for byte as before; exit 0 with no network at all. Then, behind another router: the engine job starts on the first port's private address, and the stubs' logs hold no `route` and no `arp` call; with a VPN holding the default route the same; only a public address gives `not-home` and 3.1's `any` sentences, 3.2's reason from `auster restart`, 3.3's sentence; no address gives `no-network`. The check job finds the address by the same rule, and a changed address sends `S_ADDRESS_ANY`. `auster status` says 3.7. Plain `auster network`: the router recorded, the record gone, "no longer answers on other networks", and the next start behind another router is `not-home`. **The record through T6's table:** a link, 4,097 bytes, a second line, two fields, a value `Any`, no final newline, `auster-record 0`: each is read as absent by all three programs (`not-home` behind another router; no 3.7 line). `auster-record 2`: read as absent by the two jobs, left byte for byte, named by `au_newer_records` (T95's row), and `auster network`, with and without `--any`, refuses as every command that writes does. `auster network --all`: usage, exit 2, nothing written. While stopped (T87's rule) neither form is refused | T159a (the engine job reads any record as `any`: red at the damaged ones), T159b (the same in the check job), T159c (`--any` rewrites `builds/mac`), T159d (plain `auster network` leaves the record), T159e (`builds/network` missing from `au_newer_records`), T159f (the engine job asks for the router under `any`: red behind another router) |
| T160 | **The words when the Mac is not on its home network.** `auster status`: 3.1's two sentences for `not-home` under the router rule, byte for byte, the code ending the first; `no-network` says no second sentence. `auster open`, plain and `--app`: 3.3's three rows. The check job, behind another router: the first check that finds no server sends nothing, the second sends `S_NOT_HOME` and not `S_FAILED`, the third nothing; a build that has not passed a check, with an entry in `kept/`, gets `S_NOT_HOME` and not `S_NEW_KEPT`; with the code `no-network`, and with the rule `any`, today's sentences; the notification is the fixed script and one argument and holds no address, name or path | T160a (status says no way on), T160b (`S_FAILED` sent though the code is `not-home`), T160c (`S_NOT_HOME` sent under `any`), T160d (open's sentence of the other rule) |
| T67, T131 (edited) | T67: the question's line of 3.5. T131: its `not-home` row says 3.3's new sentence; `no-network` as today | as today |
| T95, T87 | `builds/network` in the rows of records of a newer format; `network --any` among the commands not refused while stopped | as today |
| T100, T142, T143, T78, T80, T156, T116 | unchanged: the router rule's sentences they read are as today. They must stay green without an edit; one that needs an edit is a finding | as today |
| T148 | the row `any-network` | as today |

## 6. Exit criteria

1. Every sentence of section 3 is in the code byte for byte, and a test reads each one.
2. T73, T76, T104, T158 to T160 and the edited tests pass; every mutant in section 5 was applied, seen red for its
   reason and seen green again; `tests/run.sh` ends with `test files failed: 0`, and `tests/run.sh --mutants` is
   green.
3. `grep -n 'route -n get default' common/*` finds nothing, and no test's stub log holds a `get default` without
   `-ifscope` from a program of `common/`.
4. `git grep -c 'builds/network' v0.1.1 -- common install.sh` finds nothing: the programs a rollback puts back
   never open the record.
5. The words were read by a reader of the most capable model against `docs/conventions.md` section 2, and the
   owner settled section 8.
6. **Measured on a real Mac with a VPN connected, on the owner's word, before the release:** `arp -n -i <port>
   <gateway>` gives the router's entry; the engine job starts the engine at login or `auster restart`, and the
   server check passes; a device on the home network gets an answer while the VPN is on, and if it does not, what
   the VPN app's setting for local connections changes; `auster network --any`, a restart, then plain `auster
   network` and a restart, each ending with a passed check. `docs/release.md`'s step 5 for v0.1.2 is run with the
   VPN on. What was found goes into the guide's sentence (3.9) and UL15; the Mac's own details stay out of
   tracked files.
7. The v0.1 plan carries the edits of section 4; this plan's header turns as-built; the changelog has its lines.
8. The design gate: the guide's pages change words only. They are built (`site/build <out> --preview`) and looked
   at; T145 to T150 pass.
9. `main` is merged into `report`, and the suite is green on the merge.

## 7. Release and rollback

**Placement.** Built on `main`, ahead of `report`, and released as v0.1.2 by `docs/release.md`; `report` follows as
v0.1.3. v0.1.2 carries this and nothing else that changes a program.

**For a household.** v0.1.2 changes Auster's programs only: no build, no download. A Mac with a VPN connected
serves where it did not. Every other Mac serves as before, at the same address: with one network, the first port
in macOS's order that has an address is the default route's port.

**If the walk fails on some Mac** where the default route worked (a configuration nobody measured), the update's
own server check fails, the run ends with exit 4, and `auster rollback` puts v0.1.1's programs back while
`jobs/previous/` exists (`au_rollback_programs`).

**Rollback.**
- **On a Mac, straight after the update:** `auster rollback`, as above. `builds/network`, if someone made it in
  between, stays and is never opened by v0.1.1's programs, which hold to the recorded router.
- **After v0.1.2 is released:** releases move forward only (D3.9). A fault is fixed in v0.1.3. Nothing needs
  undoing on a Mac: no record changed form, and removing `builds/network` (plain `auster network`) is the whole
  way back from the setting.

## 8. Decisions for the owner

| # | Decision | Recommendation |
|---|---|---|
| N1 | The setting's name at the Mac | `auster network --any`, and plain `auster network` to go back to the home network alone |
| N2 | Whether `--any` asks before it writes | No. The flag is the decision; it says what it opens and the way back, and nothing listens anywhere new until the next start |
| N3 | A notification of its own when the server is down because the Mac is not on its home network | Yes, `S_NOT_HOME`, in place of "did not answer its check twice in a row": a new router is the likeliest cause, and the household cannot guess the command |
| N4 | Under `any`, whether the server follows the Mac to a new network by itself | Not in v0.1.2: the check job notifies and `auster restart` moves it, as for a new address today. Following by itself is the front door's |
| N5 | What else rides in v0.1.2 | Nothing that changes a program |

## 9. Not in this plan

- A subnet setting, several home networks, or more than one address served at once (the front door's plan).
- IPv6.
- A server that moves by itself when the network changes (N4).
- A VPN app's own blocking of local connections: Auster cannot change it; the guide names it once measured.
- A Mac reached through a VPN from outside the home. The engine listens on the port's address alone, as today.
- The sentences that say "on the home network" where the setting is `any` and the Mac is elsewhere ("Checking it
  on the home network...", the install's last line): left as they are.

## Review log

| Date | Pass | Lenses | Method | Models | Read against | Verdict |
|---|---|---|---|---|---|---|

Key paths: `common/auster-engine` (`home_address`, `mac_read`, `fault`, step 5), `common/auster-check` (`address`,
`start_address`, `mac_read`, steps 3 and 6, the `S_` sentences), `common/driver.sh` (`au_home_network`,
`au_step4_measure`, the question's Address lines, `au_update_measure`), `common/auster` (`au_router_now`,
`au_cmd_network`, `au_line_read`, `au_localname_write`, `au_newer_records`, `au_start_words`, `au_server_check`,
`au_checked`, `au_cmd_open`, `au_status`, `au_usage`), `tests/stubs/route`, `arp`, `networksetup`, `ipconfig`,
`tests/stub-lib.sh`, `tests/t73-engine-address.sh`, `tests/t104-engine-no-network.sh`, `tests/t76-*.sh`,
`tests/t67-*.sh`, `tests/t131-open.sh`, `tests/t95-*.sh`, `site/pages/devices.html`, `install.html`, `use.html`,
`docs/plans/site.md` section 9, `docs/plans/v0.1.md` (BD9, B4 step 5, B6, D3.1, UL15), `docs/conventions.md`
section 2, `docs/release.md`.
