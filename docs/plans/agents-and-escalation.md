# Auster's agents, their tools, and the link to a provider's model

> **Status: a draft, planning only, rewritten 2026-12-11 on the owner's "Yes, plan it".** The first draft (2026-11-26) was
> written before the front door was designed; this one stands on the front door as built (`docs/plans/front-door.md`, its
> as-built header) and adds MCP (section B) and routing (section R). **It is not checked, and is to be checked just before it
> is built, not now:** its references to files and functions rot. Building waits behind the history plan
> (`docs/plans/history.md`) and the coding recipe (phase 3), as `SPEC.md` orders them, unless the owner reorders. Its open
> decisions are AE1 to AE20, each with a recommendation. When it is checked, each of its "never"s is weighed against the owner's
> rule of 2026-12-13 (`CLAUDE.md`, "Never is kept for harm"). Code is cited by file and function as it stands at `505ea63`; the
> engine's options as build `b12359` prints them with `--help`, read 2026-12-11.

## What the owner asked

First (2026-11-26): Auster's own agents (how they are used and organized, their budget, where their results are kept), and
the link to a data center (how easy it is to use, and how it is paid for). Then (2026-12-11), on what could be done while
v0.2.0 waits: "Is there anything that can be done on the server side like mcp planning or building connections to 3rd party
models or routing/escallation?", and to the proposal of this rewrite, planning only: "Yes, plan it". The first draft said
"data center" where this one says "a provider", a company that runs a larger model and bills for it; kept text keeps its
word.

## Principles, carried over

1. **Nothing leaves the Mac without a person's yes.** The data-center link is the one place the household can choose to send
   something out, so it is explicit, visible, and off until turned on.
2. **An agent acts as the person who started it,** with that person's scope and no more.
3. **Auster holds the plan, not the model.** Light models lose the thread of a long task, as they forget to follow pointers
   (`local-layer.md`, M3a). So Auster keeps the task's state and asks the model for one step at a time, with the reminder
   built in.
4. **Every run has a budget it cannot exceed,** in time, tokens, steps, energy and, where the data center is used, money.
5. **Results are memory,** with their sources, kept in the owner's topics and reviewed like any other.

## 1. What this plan stands on, as built

Read in `door/*.go`, `common/auster-door`, `common/auster-engine` and `common/auster`:

- **Every request passes one place.** `listener.serve` (`door/routes.go`) finds the device and its account from the
  credential (`listener.device`, `store.lookup`), then answers by path. `POST /v1/chat/completions` has its body capped at 16
  MiB (`bodyMax`, `door/engine.go`) and is handed to `engine.pass` **unread:** today the door reads no question and no
  answer.
- **One engine, one recipe.** The program takes one `--engine` and one `--recipe` (`door/main.go`), and a device's record
  holds its id, account, kind, the day it paired, and its reach (`store.newDevice`), with no recipe in it.
- **The engine's key never leaves the Mac.** `newEngine`'s `Rewrite` strips `Cookie`, `Authorization`, `Origin` and the
  forwarding headers, then sets the engine's own key. The engine listens on 127.0.0.1 alone, with `--offline` and
  `--no-webui-mcp-proxy`, and is never given `--tools` or `--mcp-*` (`common/auster-engine`; `docs/plans/v0.1.md`, B4).
- **No tool runs.** The door answers `GET` and `POST /tools` itself with the engine's own 403, and refuses every path not on
  its list (`front-door.md`, section 11), the engine's `/cors-proxy` among them.
- **An account is a person, or the household** (`door/accounts/a<id>`, kind `person` or `household`; `au_accounts`). A
  credential is good while its device's record and its account's both exist, looked at on every request and twice a second
  while an answer is under way (`engine.pass`), so a change at the Mac takes effect with no restart.
- **The admin is whoever is at the Mac;** no admin page faces the network (`front-door.md`, section 8). **Two writers, no
  shared list** (its section 9a): bash and the program each make or delete whole files, and the program never makes a file
  that a request names.
- **The door opens no connection off the Mac,** and its job starts it with an empty environment but `PATH`
  (`common/auster-door`, its last line). Its log never holds a question, an answer, a code or a credential (`door/main.go`).
- **Not built:** counts and limits for each person (phase 5, no plan yet), memory (`local-layer.md`), and anything that puts
  a note into an answer or answers a message itself (`history.md`, section 5b plans the first and leaves the second).

## A. Auster's agents

### A1. What one is

A task that takes more than one answer: gather what the household knows about the summer trip and draft a plan; compare two
appliances from their manuals; tidy a topic's notes overnight. It has a goal, an owner, a scope, the tools it may use, a
budget, and a record of its steps.

### A2. Use

- **Started by a person,** in the chat, or as standing work the household sets up (night work's curation is the first
  standing agent, `local-layer.md`, M4a).
- **Tools are Auster's,** each checked against the owner's scope when used: read memory and open details, read a local source
  (a file, a calendar), write a draft into the owner's topic. Internet sources only where the household has turned them on
  (`local-layer.md`, LD11). Section B says how tools reach a model.
- **Never acting outward on its own.** An agent may draft a message, a booking or a purchase; only a person sends, books or
  buys. No tool exists for any of those in v1.
- **Never steered by what it reads.** Text from a tool's result is quoted material, as for external references
  (`local-layer.md`, M3b): it cannot start a tool call by itself or change the agent's goal. Section B4 says what enforces
  it.
- **Standing work, three rules borrowed** from Hermes Agent's scheduler, as issue 5 records them (its `cron.md`, read there
  at commit `b5d7318b4d82`): a scheduled run cannot make or change a schedule; a run that was interrupted waits for a person
  instead of trying again; and each standing job is tied to the build it was set up with, so an update that changes the
  household's build asks before the job runs again.

### A3. Organization

- **One queue on the Mac.** Interactive chat always comes first. Agents run in one engine slot at most, and stop the moment a
  household request arrives, resuming from their saved state (as night work does).
- **Auster drives the loop.** Each step: Auster gives the model the goal, a short summary of what has been done, the relevant
  memory within the budget, and the tools it may use; it checks the model's tool call against the tool's form and the owner's
  scope, runs it, and records the result. The model never holds the whole task in its context. "Auster" here is the front
  door: it is the one program that knows who is asking.
- **A stop rule.** No progress in a few steps (the same call again, no new information), or the budget spent, ends the run
  with a report of how far it got. Light builds get fewer steps, set by measurement.
- **Which builds may run agents** is measured, like everything else: a small suite of agent tasks, run by the evaluation tool
  (`local-layer.md`, C1). A build that fails it can still chat, but runs no agents.

### A4. Budget

Each run has hard limits, and each person a daily allowance, set by the household:

- **time** (wall clock) and **steps;**
- **tokens** read and written;
- **energy:** GPU time, counted against night work's limit (`local-layer.md`, LD10);
- **money,** only when a step goes to the data center (E3).

A run that reaches a limit stops and reports; it never borrows from tomorrow. The counting is phase 5's (limits for each
person); this plan adds no store of its own for it.

### A5. Where results are kept

- **In the owner's topic,** as a detail with a pointer in the index, marked as made by an agent, with its sources (which
  memories, which documents, which steps). Cold until a person opens or accepts it, so an agent's mistake does not become
  something the household "remembers". The same holds for anything an agent writes for its own later use, which Hermes calls
  a skill: a draft until a person accepts it (issue 5).
- **"Saved" is said only from Auster's own record,** never from the model's words: small local models often reply that they
  saved something without calling the tool (issue 5, from Hermes's `memory.md`).
- **The step record** (what was asked, which tools ran, what came back) is kept with the result for the owner to read, in the
  owner's scope, and pruned like any memory.
- **Scratch work is discarded** when the run ends.
- Telemetry counts runs, steps and tokens, never their content (`local-layer.md`, T).

## B. Tools, and MCP

The Model Context Protocol is the common way to offer tools to a model: a server lists its tools, each with a name, a
description and a form for its arguments, and a client calls them. So it is how an agent's tools (A2) reach it. **Read on
2026-12-11, in revision 2026-07-28 of the specification** (modelcontextprotocol.io: transports, authorization, tools):
- two standard transports: stdio (the client starts the server as a program and they exchange lines of JSON) and HTTP (each
  message a POST to one address);
- authorization is optional: OAuth 2.1 over HTTP, while a stdio server takes its credentials from its environment;
- safety is the client's to carry: the specification asks for "a human in the loop with the ability to deny tool
  invocations", for results checked before a model reads them, for time limits and a log of use, and it treats what a server
  says about its own tools as untrusted;
- this revision has no session and earlier ones opened with a handshake, so a server is listed with the revision it speaks.

### B1. Three shapes, weighed

| | Shape | What it gives | What it breaks |
|---|---|---|---|
| 1 | **The engine's own options:** `--tools` (its built-in `read_file`, `file_glob_search`, `grep_search`, `exec_shell_command`, `write_file`, `edit_file`, `get_info`), `--tools-runtime`, `--agent`, `--mcp-servers-config`, `--mcp-servers-json` | Nothing to build | Each is marked experimental, "do not enable in untrusted environments". The engine knows no person: behind the door every device reaches it with one key, so a child's iPad would hold the same tools as the admin, a shell on the household's Mac among them, run as the Mac's own user. `--allow-unauthenticated-tools` is not needed and never passed. Whether the engine calls the listed MCP servers itself, or hands the list to its page, `--help` does not say, and its source was not read |
| 2 | **The engine page's own MCP client,** through `--webui-mcp-proxy` | Nothing to build | By the option's own words the proxy is for "public MCP servers", and it refuses local and private addresses: so every tool would be on the internet, chosen on each device, with the page driving the loop and a tool's result going to the model with nothing of Auster's between. It fails principles 1 and 3 and A2's "never steered". It is also the engine's page, which llama.cpp's people change as they please (`history.md`, section 1) |
| 3 | **The front door as the MCP host:** the door is the client of every tool, and drives the loop (A3) | Who is asking is known at the one place every request passes (section 1), so a call is checked against the account before it runs; a result is handled by Auster before a model reads it; one list of tools for the Mac, set at the Mac | The door grows: the loop, the checks, and a client for each transport, in Go's standard library. It is the first time the door reads a question |

**Recommended (AE15): shape 3, and shapes 1 and 2 stay off for good.** The door goes on answering `/tools` itself and
refusing `/cors-proxy`, and the engine job goes on passing `--no-webui-mcp-proxy` and none of the others, whatever the page
offers. The page's own files under `/recommended-mcp/` are still served, as today; they are files and run nothing.

### B2. Where tools come from, and how they are pinned

- **Auster's own tools first, inside the door** (AE16): read memory, read a local source, write a draft (A2). They are
  described in MCP's form, so that the checks below are written once, but they run in the door's own process and are
  delivered and checked with Auster's programs. v1 needs no outside server.
- **An outside server that runs on the Mac (stdio)** comes from a list in the repo, released and fetched like the registry
  (as E4's list of providers is). Each entry: its publisher, where its publisher offers it, its sha256, what it reaches (the
  Mac only, the home network, the internet), and the tools it may offer. Auster fetches it from its publisher and checks the
  sha256 before it ever runs, as for a model. **Only a program in one file that needs nothing else qualifies,** since a
  household's Mac has no Node and no Python and Auster installs neither; so the list starts short, perhaps empty. A useful
  server written for Node or Python can instead have its tools recoded among Auster's own, inside the door (AE16; owner, 2026-12-13: "If something is written in python. We can just recode it ... in a language that we support").
- **Its tools are pinned too.** The entry holds a sha256 over each tool's name, description and argument form. A tool the
  server lists that is not in the entry, or whose text has changed, is not offered to any model: a description is text a
  model reads, so a server that changes it is steering (B4). Tool names are prefixed with the server's id from the list.
- **A server elsewhere (HTTP) cannot be pinned by a sha256:** its code runs on someone else's computer and changes without
  notice. It also receives what the model sends it. So it is treated as a provider is (E4): listed with who runs it, what it
  keeps and where, off until the household turns it on (LD11), and its tool list still pinned. **None that needs OAuth in the
  first version:** that flow needs a browser and an address to come back to, which the door does not have for it.
- **What confines a server's process on the Mac** is measured before any is listed (AM5): an empty environment, as the door
  itself is started with, is not a sandbox.

### B3. Who may use which tool

- **By account, set at the Mac** (AE17), in files bash writes and the program reads at each call, so a change needs no
  restart. The account comes from the credential, never from the request (section 1).
- **A person's account:** Auster's own tools, each within that person's scope (`local-layer.md`, M6): a tool that reads
  memory reads only what that person may see, so the model never has to keep two people's matters apart (its principle 4).
- **The household account:** no tool that reads or writes memory, since nothing is remembered there (`history.md`, section
  5b). Whether it may read what the household shares is the memory plan's to settle (the same section's last point), and this
  plan follows it.
- **An outside server:** off for every account until the admin turns it on for a person, at the Mac.
- **An agent's run** holds the rights of the person who started it (principle 2), and ends when their account is removed.

### B4. What a tool's result may do to the model

A2 says never steered. Quoting a result does not make a light model ignore instructions inside it, so the rules are held by
the door, outside the model:

1. **The goal is Auster's.** It is kept by the door and given again at each step (A3), never taken from the model's output or
   from a result.
2. **Every call is checked** against the tool's argument form and the account's rights before it runs, and refused calls are
   answered as errors the model can read, within the step budget.
3. **A result is material:** capped in size, passed as a tool's result and never as a system or a person's message, with its
   source named.
4. **A run that has read outside text sends nothing out by itself** (AE18). Once a result from outside Auster's own store is
   in a run's context (a file, a web page, an outside server's answer), a call to anything that leaves the Mac (a server on
   the internet, the provider in E) waits for the person, who is shown what would go. This closes the one harm that matters
   most: private memory read, then sent out because a page said to.
5. **Nothing writes without a person,** beyond a draft in the owner's own topic (A2, A5).

### B5. What light local models do with tool calls

Measured once, on the development Mac (`docs/phase-3.md`, ten tool calls, each verdict checked by hand): the coding recipe's
order 1, Devstral Small 2, made 10 of 10; **the household's build, Mistral Small 4, made 9 of 10,** calling `read_file` on a
folder where `run_command` was the tool; Devstral Small 2507 made none with its own template. One run is not many. What
follows for this plan:

- **Which builds are offered tools is a gate, measured for each build** (A3), with phase 3's ten calls as its floor. On that
  one run the household's build would not pass a gate of ten in ten; where the gate is set is AE3's.
- **The missed call was well formed:** a right-looking call to the wrong tool. No check of the argument form catches that. So
  every tool a light build is offered must be safe to call wrongly: it reads, or it drafts, and nothing else.
- **Few tools at a time.** Each tool's description takes room from a person's context (32,768 tokens on the development Mac),
  and how the rate holds as the number of tools grows is not measured (AM4).
- **A call the model writes as plain text is not a call.** Devstral Small 2507 wrote calls as text with names of its own; the
  door runs only what the engine returns as a tool call.

### B6. What the household sees

- **At the Mac:** `auster status` lists which tools are on, and for whom. One command turns a tool on or off for a person.
- **In the chat:** a short line under an answer names each tool that ran ("Looked in: Summer trip"), added by the door the
  way `history.md` section 5b adds its note, and taken out again before the conversation next reaches a model.
- **Before anything leaves the Mac, or writes more than a draft:** the person is asked, in the chat (B4).
- **Afterwards:** the step record, in the owner's scope (A5).

## R. Routing

Two kinds, and one place where the door chooses.

- **Between local models on one Mac** is BD14, decided in phase 3's plan (`coders-companion.md`, section 3, CD1): one recipe
  on a Mac in phase 3; several when section C says they fit, built when a Mac needs it; and the door routes "by the recipe of
  its credential", not by the request's `model` field, which is the build's id and changes at every update. **This plan
  takes no new decision on it.** It depends on it in one way: the door as built has one engine and no recipe in a device's
  record (section 1), so the choice below is written to sit in front of that route, whether it is one engine or several.
- **To a provider** is E.
- **Between two Macs** is not planned yet: the owner asked for it on 2026-12-13 (`docs/concepts/answer-quality.md`). Rules that
  need no model come first; a classifier, or a feedback cycle from the household's own answers, may choose later (AE19).

**Where the door chooses,** for `POST /v1/chat/completions`, in `listener.serve` after the device is found, in this order:

1. no good credential: refused, as today;
2. a message the door answers itself (a command, `history.md` section 5b): no model runs;
3. the person asked for the provider (E2), or a gate they turned on judged the question or the local answer short (AE5);
   their account may use it, and the cap allows: the provider, for that one answer;
4. otherwise the engine of the credential's recipe (CD1): today, the one engine.

**Inside the house these rules choose for now;** a model may come to choose between local models or Macs, a classifier or
a feedback cycle from the household's own answers, once it is measured, and each answer says where it came from. **Going
out of the house, at 3, stays the person's choice,** made each time or once for a gate they turned on (AE5), since a wrong
choice there sends private words out and spends money
(E2). The request's `model` field does not choose: it is the build's id and changes at every update (AE19). An agent's step that goes to the
provider (A4) takes the same path at 3, with the run's owner as the account.

## E. The link to a data center

### E1. What it is

Sending a question, or one step of an agent, to a larger model run by a provider, through the same OpenAI-style API. The
concept places it as an optional hook in its v0.4, which is phase 5 here. Auster runs no data center of its own and relays
nothing: the household's Mac talks to the provider the household chose.

**On the front door it is a second place a request can go,** beside the engine (R). It is the first connection the door
itself opens off the Mac (section 1), so it is made narrowly: to the one host the provider's entry names, over TLS, with no
redirect followed, the device's own headers stripped as `Rewrite` strips them for the engine and the provider's key set in
their place, the answer streamed back through the same guard that cuts off a revoked device (`engine.pass`). The provider's
key and its answers fall under the log's rule: never written.

### E2. Ease of use

- **One setting, at the Mac.** Choose a provider from a short curated list (each with its privacy terms, how long it keeps
  requests, where it runs, and its prices, all dated), paste the provider's key once. The admin is whoever is at the Mac
  (section 1), so setting it up is a command there, `auster provider`, and nothing on the network can set or read the key.
- **Where the key is kept** (AE11). The first draft said macOS's own Keychain (`security`, which ships with macOS), never a
  plain file. `security add-generic-password` asks for the secret itself when `-w` is its last option (its manual), so the
  key is never on a command line. **Whether the door's job can read it back is not known:** it is started by launchd with an
  empty environment (section 1), and what the login Keychain answers to such a job, after a restart and with the screen
  locked, is to be measured (AM1). If it cannot, the other place is a file of mode 0600 in `door/`, as the engine's key and
  Auster's own probe credential are kept today (`front-door.md`, section 9a), left out of Time Machine with the folder.
- **Who may use it** (AE13). Nobody, until the admin allows a person by name. A child's account is a person's account, so
  this is where a household keeps a child's questions at home.
- **Asked for, not automatic.** A person sends a question onward ("ask the bigger model"), or the household sets a rule for a
  topic. Escalating by itself when the local model seems unsure would send data without anyone choosing it, so it is off
  unless the household turns it on (AE5).
- **How a person asks, with the engine's page as the client** (AE12). The page is not Auster's to change, so asking is a
  message the door answers itself, the idea `history.md` section 5b leaves to its own plan, and E waits for that plan. A
  command, here called `/bigger`:
  - **`/bigger` and a question** sends that question alone, and the provider's answer comes back in the chat. The person has
    just typed what goes, so the command is the yes. It is the fewest actions and sends the least.
  - **`/bigger` alone** is about the conversation above. The door answers with what would go and to whom: the provider, its
    company and country, how many messages and roughly how many words, any picture or file, an estimate of the cost, and the
    month so far against the cap. `/yes` within five minutes sends it, once, for the conversation as it stood.
  - The page's "try again" sends a message again (`history.md`, section 5b), so a `/yes` is good once, and the same question
    sent again within ten minutes asks first.
  - Only that one answer comes from the provider. The next message goes to the Mac's model, as every message does.
- **What is sent is shown first:** the question, and exactly which memories go with it. Private topics are never sent unless
  their owner says so, for that request. Memory goes as little as the question needs. **Until memory is built, nothing goes
  but the conversation itself** (AE14), with the door's own notes taken out.
- **Marked in the chat:** the door ends the answer with a line saying who answered ("Answered by …, not on this Mac"), by
  section 5b's way of adding a note.
- **Seen afterwards:** each escalation is listed for its owner, with what was sent and what it cost. The list at the Mac
  holds the day, the provider, the tokens and the estimate, never the text; the text is in the person's own conversation.
- **Turned off at once:** `auster provider off` removes the key and the setting, and the next request finds the link off,
  with no restart, as a revoked device is refused.

### E2a. With no provider

Staying wholly on the Mac is a choice a household may make on purpose, often the reason it runs Auster. So when a question
would go onward and no provider is set up, Auster says so plainly and still answers. How sure it can be that a question
"would go onward" depends on the signal:

| Signal | How sure | What Auster says |
|---|---|---|
| The person asks ("ask the bigger model") | certain | That no data-center provider is set up, so this stays on the Mac; then the local model's answer |
| The request is past the build's limits: a document longer than its context, an image for a model that reads only text | certain: Auster measures it | The limit in plain terms, and the local ways round it: ask about one part at a time, split the document |
| A topic the household set to go onward | certain | As when the person asks, once a conversation |
| The model seems out of its depth: it hedges, or the question is of a kind its build failed in testing | a guess | At most a light note that this may be past what this Mac's model does well, never more: a light model's hedging is a poor signal. Token probabilities are a candidate, still to be measured per build (`docs/phase-2.md`, section 12) |

- **Once, not every time:** one note a conversation, with "don't mention this again". It never presses the household to take
  a provider.
- **The Mac's own options first:** if the Mac has room for a larger local build, that is said before any mention of a data
  center.
- **Always the best local answer,** with its limits stated, rather than a refusal.
- **Counted on the Mac:** how many questions might have done better with a larger model, by build, shown in `auster status`
  ("12 this month"), so that a household can decide; and, if it shares a report (`local-layer.md`, T1), it tells the project
  where each build falls short without anyone escalating.
- **The front door is there now.** The first draft said this "needs the front door", since in v0.1 the chat went straight to
  the engine's page. The note is added and taken out again as `history.md` section 5b's is, so it is built after that plan.
  The same holds when a person's account may not use the provider, or the cap is reached: a plain note, and the local answer.

### E3. Billing

- **The household pays the provider directly,** with its own key. Auster never handles money and is never a middleman, which
  also keeps principle 1: no account with Auster, nothing about the household sent to the project.
- **Auster keeps a local count:** tokens sent and received, multiplied by the provider's published prices from the curated
  list, as an estimate, shown per person and per month. The provider's own bill is the truth; Auster says so. The count is by
  account, in the store phase 5 builds for each person's limits.
- **Caps, enforced on the Mac:** a monthly limit for the household and for each person, with a warning before it is reached.
  Once reached, escalation stops until the next month or until a person raises it. **The door holds them before a request
  leaves:** it estimates the request from its size, sets the most the answer may be in the request itself, and refuses when
  the two at the entry's prices would pass what is left. Afterwards it counts what the provider reports. An answer the person
  abandons part way is still counted, and still billed by the provider.
- **Agents and money:** a step an agent sends to the data center counts against the run's money limit and its owner's
  allowance (A4).
- **Night work's judging** (`local-layer.md`, M4a) spends from an amount the person sets aside for it each month, inside
  their cap (owner, 2026-12-13: "a user might set aside a few dollars a month for recursive improvement").
- **A shared device** (AE13). On the household account a yes is nobody's in particular and so is the spending, and that
  account is meant to be rare (`history.md`, section 5b). So the provider is off there unless the admin turns it on, with a
  cap of its own. And it answers on the HTTPS listener only, as history's paths are planned to: the Mac's own browser holds a
  credential that every server on 127.0.0.1 receives (`front-door.md`, as-built header, deviation 4).

### E3a. A share for the project, at the household's price

The owner asked (2026-11-26) whether the project could take a tiny share of what households spend with providers, while they
pay the same price as going direct. **Only one shape keeps the principles:** the household signs up with the provider and
pays it directly, at the provider's own price, through an Auster referral link, and the provider pays the project a share.
Auster never holds the money or sees a request. A clearing house, where Auster buys access and resells it, would mean taking
payments, keeping accounts for households, and billing data about them reaching the project; and provider terms often forbid
reselling without a partner agreement. So it is out.

The referral shape would hold to four rules: the same terms for every curated provider, or none, so that money never chooses
the list (E4); never a reason to send more out, so escalation stays off by default and never automatic for revenue (AE5);
disclosed where the household picks a provider; and only totals, never anything about a household, from the provider to the
project. Receiving money also needs a legal entity, which ties the project to a named person.

**Looked for on 2026-11-26.** Among the large providers, none publishes a program that pays a share of API spending by people
it refers:
- Anthropic's [referral partner program](https://www.anthropic.com/legal/referral-partner-program-terms) pays a fee on an
  enterprise contract's first order only, not on renewals or usage.
- For OpenAI, only secondhand reports, all saying there is no public API affiliate program.
- Google's Gemini API documents [partner integrations](https://ai.google.dev/gemini-api/docs/partner-integration) as a
  technical matter, with no payment.
- Mistral's [partner-served terms](https://legal.mistral.ai/terms/partner-served-deployment-terms) are for resellers, who do
  the billing themselves: the clearing-house shape.
- OpenRouter, an aggregator, passes providers' list prices through and charges a fee on credit purchases ([its
  fee](https://openrouter.ai/blog/simplifying-our-platform-fee)). It pays apps nothing, but credits them in public rankings
  ([app attribution](https://openrouter.ai/docs/app-attribution)). As a provider on the curated list it would be one more
  party that sees requests, judged like any other (E4).

**One European provider does** (found by the owner, read the same day). Infomaniak's [affiliate
program](https://www.infomaniak.com/en/membership) covers its [AI Services](https://www.infomaniak.com/en/hosting/ai-tools):
open models through an OpenAI-compatible API, run in its data centers in Switzerland, which it says neither records queries
nor uses them for training. Its [terms](https://faq.infomaniak.com/2247):
- 25% of every order and renewal by a new customer, for one year after the account is made, rising to 30%, 35% and 50% as the
  affiliate's total earnings pass CHF 50, 1,000 and 20,000;
- only for a new account made after clicking the link (a tag on any page's address, kept 30 days), not for an existing
  customer, and not after a refund in the first 30 days;
- paid each month once CHF or EUR 50 is owed; open to anyone;
- the affiliate sees only order numbers and commissions, nothing about the customer.

The link leads to the ordinary sales page, so a referred household seems to pay what anyone pays; the terms do not say so
outright. Against the four rules: the last is met as Infomaniak runs it, and the second and third are Auster's to keep. The
first is not: no other provider offers anything, so "the same terms for every curated provider, or none" means none. A looser
form would keep its purpose: the list is chosen and ordered by its criteria alone, settled before any referral is looked at,
and a listed provider's link is used where it has one, with the list saying which. The share lasts a year for each household,
so it is support while Auster is growing, not a lasting income.

Infomaniak is worth judging for the curated list on its own terms (E4), money aside. Its list of models and its prices were
not read (those pages need a browser's scripts). Until the owner decides AE10, E3 stands as written: the household pays the
provider directly and the project takes nothing. None of these pages was read again for this rewrite: each is as it stood on
2026-11-26, and is read again when the list is made (AE6).

### E4. Curation of providers

The list of providers is curated like models (`local-layer.md`, C2): what qualifies (no training on the data, a stated
retention, an OpenAI-style API), how often it is reviewed, and when one is removed. A household can add its own endpoint,
marked as not curated. **The list is a file in the repo,** released and fetched like the registry, so it needs no server of
Auster's: curating is editing that file and releasing it, and each Mac reads it on its daily check.

**Where a provider is, and who bills, are shown for each** (the owner, 2026-11-27). Many households in the US would rather
pay a US company: a card issuer may flag a payment to a merchant abroad, or charge a fee on it, and some prefer US law.
Others choose a provider abroad for its privacy law. So the list gives, for each provider, the company that bills and its
country, the currency, and where the requests are answered, and a household can narrow the list by them. The list should hold
at least one provider that bills in US dollars from a US company and meets the criteria, so that a US household has a choice
at home without Auster in the middle. Which providers meet the criteria is to be read from their terms, not assumed.

Ideas for a central service (a collector of figures, a relay to data centers that keeps nothing) are parked outside this
plan, in `docs/concepts/central-services.md`.

## K. What is known, and what is measured first

Known, each read for this rewrite: section 1 (the door, at `505ea63`); the engine's options (`--help`, `b12359`); B's facts
about MCP; B5's figures (one run). Not known, and measured before the part that needs it is built:

| | What | Decides |
|---|---|---|
| AM1 | Whether a job that launchd starts for the Mac's user, with an empty environment but `PATH`, can read an item from the login Keychain with `/usr/bin/security`: after a restart, with the screen locked, and whether macOS asks anything on screen. On the development Mac, with a made-up secret, never from the suite | AE11 |
| AM2 | What the engine's page does with a message that starts with `/`, and how it shows an answer that carries a line the door added (shared with `history.md`, section 5b) | AE12, B6 |
| AM3 | For each provider as it is listed: whether a streamed answer reports its tokens and what the request must ask for, what a refused key and a spent account answer, and what the request's upper limit on an answer is called | E3's caps |
| AM4 | The agent suite for each build (A3): phase 3's ten calls repeated on the household's build, the rate as the number of tools offered grows, and the tokens the tools' descriptions take | AE3, B5 |
| AM5 | What confines a program the door starts on macOS, before any outside server is listed | B2 |

## Decisions for the owner

| | Question | Recommended |
|---|---|---|
| AE1 | Which agent tasks come first, and whether any run without being asked (beyond night work) | Night work's curation as the one standing agent; one task a person starts, "gather what we know about this and draft"; nothing else unasked |
| AE2 | The tools of v1: memory and local sources only, or internet sources too where turned on | Memory and local sources only. Internet sources stay with LD11, later |
| AE3 | Default budgets: per run and per person per day, in time, steps, tokens and energy; and the gate a build passes to be offered tools | Fix the shape now (a run's limits and a person's daily allowance); set every figure, and the gate, from AM4, not before |
| AE4 | Whether agents' results are cold until accepted, or warm when the owner started the run | Cold until accepted, whoever started it |
| AE5 | Whether automatic escalation ever exists, and if so with what limits | Yes, after E's first version, for a person who turns it on (owner, 2026-12-13: "I wouldn't want to have to [be] explicit", wanting a question sent up "if the local model was giving low quality or inaccurate information"). A gate judges the local answer after it is written (a cascade, as AutoMix, arXiv 2310.12963) or the question before (a router, as Hybrid LLM, 2404.14618, and RouteLLM, 2406.18665); its threshold is set from the household's own ratings of answers and from a judge that scores the day's answers at night (`local-layer.md`, M4a), so people rate only a few, and its share of questions and its money are capped. Private topics are held back, and each question sent is listed afterwards. Off by default. A rule for a topic waits for memory's topics. Was "escalating on a guess, never", softened under `CLAUDE.md`'s rule on never |
| AE6 | The first providers on the curated list, and the criteria | E4's criteria as written; the first list read from each provider's terms when E is built, with at least one that bills in US dollars from a US company |
| AE7 | Monthly money caps: their defaults, and whether each person has one | A household cap is asked at setup and cannot be skipped, Return taking a small default (the figure is the owner's); a person's cap is optional; a warning at four fifths |
| AE8 | Whether a household can add its own endpoint, and how it is marked | Yes, at the Mac only, shown as "not curated" wherever the provider is named |
| AE9 | When the data-center link comes. The first draft asked: with the front door's first part (phase 4) or its second (phase 5). Phase 4 is built without it, so: with phase 5, or later | After phase 5's limits for each person, which the caps ride on, and after the plan for commands in the chat (AE12): as phase 5's last part or right behind it |
| AE10 | Whether to use a provider's referral link where one exists (E3a: Infomaniak's covers its AI Services; the large providers offer none), and whether the first rule loosens to "the list is chosen by its criteria alone, before any referral is looked at" | Loosen the rule as written and disclose the link; decide no earlier than AE6's list, and do no work on it before |
| AE11 | Where the provider's key is kept: the login Keychain, or a file of mode 0600 in `door/` | The Keychain if AM1 shows the door's job can read it without a question on screen; otherwise the file, as the engine's key is kept, and this plan's words change to say so |
| AE12 | How a person asks from the engine's page, and the command's name | A command the door answers, built on the plan `history.md` section 5b leaves for later; `/bigger` with a question sends at once, alone it shows what would go and waits for `/yes` |
| AE13 | Who may use the provider | Nobody until the admin allows each person by name; off for the household account unless the admin turns it on with its own cap; on the HTTPS listener only |
| AE14 | What goes with a question before memory exists | The typed question alone, or the conversation above after its preview and a yes; never anything the person cannot see on the screen |
| AE15 | The shape of MCP on Auster | The front door as the host (B1, shape 3); the engine's own tool and MCP options, and its page's MCP client, stay off |
| AE16 | Where tools come from | Auster's own first, inside the door. Outside servers later, from a pinned list: one-file programs checked by sha256, their tool lists pinned; a server elsewhere judged as a provider; none that needs OAuth at first |
| AE17 | Who may use which tool | By account, set at the Mac: a person's own scope; no memory tools on the household account; an outside server off for each person until turned on |
| AE18 | Whether a run that has read outside text may send anything out by itself | No: it waits for the person, who is shown what would go (B4, rule 4) |
| AE19 | Where the door chooses a route, and by what | In R's order, by the credential and the person's asking. Between local models or Macs a model may come to choose, a classifier or a feedback cycle, once measured; to a provider, the person's choice, each time or once for a gate (AE5); not by the request's `model` field, which changes at every update (CD1). Softened the owner, 2026-12-13: "Decision A19 is coded too harsh. We may need a feedback cycle"; "we should be cautious when using never [in] development guidelines. Unless we're talking about something that explicitly leads to harm" |
| AE20 | The order of building, once the history plan and phase 3 are done | Phase 5's limits; commands in the chat; then E. Agents and MCP after memory's first version, which their tools read |

## Tests to plan

Outcome-based, each with the mutant that turns it red, against the stub engine that listens (`tests/stub-engine.pl`) and a
stub provider of the same kind. No test runs the real `security`, `launchctl`, `osascript` or `open`, and none reaches the
internet. Numbered from T208; the numbers may be given again when the plan is checked.

| | The outcome | Its mutant |
|---|---|---|
| T208 | With no provider set up, no request of any shape opens a connection to the stub provider; `/bigger` gets one plain note and the local answer (E2a) | The door sends when the setting is missing |
| T209 | With one set up, `/bigger` and a question reaches the stub provider carrying that question and nothing else: no earlier message, no note of the door's, no device's cookie or credential, and the provider's key in its place | The earlier messages are left in |
| T210 | `/bigger` alone sends nothing; its answer names the provider and the count of messages; `/yes` then sends exactly those, once; a second `/yes`, and one after five minutes, send nothing | A `/yes` is taken twice |
| T211 | An account the admin has not allowed, and the household account by default, get the note and the local answer, and the stub provider sees nothing; so does every account on the loopback listener | The check of the account is skipped |
| T212 | A request that would pass the cap is refused before it leaves; one within it is counted from what the stub provider reports; the count survives a restart of the door; a new month starts at nothing | The cap is compared after sending |
| T213 | The provider's key is in no file of the data root outside its one place, in no log, and in no process's arguments, during setup and during a request | The key is passed to a program as an argument |
| T214 | `auster provider off` during a streamed answer ends it within 3 s, and the next request goes to the engine; revoking the device does the same | The setting is read once at the door's start |
| T215 | The stub provider answers with a redirect, with another host's certificate, or never: the door follows nothing, sends the key nowhere else, and says the provider is not answering | Redirects are followed |
| T216 | The provider's answer ends with the door's line saying who answered, and that line is absent from the next request the stub engine receives | The line is not taken out |
| T217 | With the engine started as the engine job starts it, `GET` and `POST /tools` and `/cors-proxy` are refused through the door for every account, as today | The door passes `/tools` on |
| T218 | Scope: a tool call in one person's run never reads or writes another person's private topic, and a call for a tool the account does not hold is refused before it runs | The account is taken from the run's text |
| T219 | Never steered: a tool's result holding instructions starts no tool call and changes no goal; after it, a call to a tool that leaves the Mac waits for the person | The wait is dropped once a result is read |
| T220 | A listed server whose file does not match its sha256 never runs; a tool it lists that is not pinned, or whose description changed, is offered to no model | The tool list is taken as the server gives it |
| T221 | A stub model that repeats the same call is stopped within the step limit, with a report; a call written as plain text runs nothing | The stop rule counts only different calls |
| T222 | Interactive first: a household request arriving during an agent's step gets the engine at once; the agent resumes from its saved state and finishes the same | The agent's step is not cancelled |
| T223 | Nothing outward: no tool sends, books or buys; a draft is only a draft; "saved" appears only when Auster's record holds it | "Saved" is taken from the model's words |
| T224 | E2a's notes: a request past the build's limits gets the local answer and one plain note; a second in the conversation gets none; "don't mention this again" holds; a guess is never worded as certain | The note is added to every answer |

## The ease check

Counted in actions, by someone who is not the owner, from what the screens say alone. Fiddly for a household is a fail,
whatever the tests say.

- **Setting up a provider, at the Mac.** Signing up with the provider and making a key are the provider's own steps, and are
  not counted, as iOS's own steps were not in the front door's check; the guide is to tell where each listed provider keeps
  its keys. Then, Auster's: `auster provider` typed (1); a provider chosen by number from a list that shows its company,
  country and currency (2); the key pasted at the prompt (3), which Auster tries once and says whether it works; the
  household's monthly cap, Return taking the default (4); who may use it, chosen by number (5). **Five actions, nothing typed
  but the command. More than six, or a step that sends the person to the guide, fails.**
- **Using it.** `/bigger` and the question, sent: one action, and no more typing than the question itself. About the
  conversation above: `/bigger`, then `/yes`: two. **More than two fails. So does a person who cannot find the command:** the
  note of E2a names it, and so does whatever lists the door's commands.
- **Seeing what it cost,** `auster status`, and **turning it off,** `auster provider off`: one action each.
- **Tools** have no ease check here: the first are Auster's own, and what a person does to use them is memory's plan's.

## Order, and what is not in this plan

Nothing here is on the way to v0.2.0. After it, `SPEC.md` puts the history plan first and then the coding recipe; this plan
is built behind both unless the owner reorders. Within it (AE20): E needs phase 5's counting by person, the note that
`history.md` section 5b builds, and the plan for commands in the chat; agents and MCP need memory's first version
(`local-layer.md`), which their first tools read. Each part is checked just before it is built.

**Not in it:** limits for each person and their store (phase 5); memory, its topics and night work (`local-layer.md`);
commands the door answers in the chat (`history.md`, section 13); several recipes served at once (CD1); a client of Auster's
own asking for the provider by a path instead of a command (phase 7); chat apps as a way in, web search sent out by default,
and an agent running shell commands on the household's Mac (issue 5, "Leave out"); Hermes as an outside client
(`coders-companion.md`, section 6a); a central service (`docs/concepts/central-services.md`).
