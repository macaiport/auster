# Concept: a better answer when it matters, kept at home first

> Parked, for later discussion: not phased, and when each part is done is for later (owner, 2026-12-13: "We'll come back to
> when we're gonna do what later"). Gathered 2026-12-13 from one discussion with the owner. Each part is specified where it
> would be built, named under each heading; this note shows how the parts fit. Nothing here is measured unless it says so.

**The idea, in the owner's words (2026-12-13).** The Mac's model could answer "maybe 75% of request without anything being
sent out", and a question should go further when "the local model was giving low quality or in accurate information", within
a budget, and without the person having to ask each time: "I wouldn't want to have to [be] explicit."

## 1. Where an answer comes from, cheapest first

1. **Quick:** the Mac's model, not thinking. Today both builds answer this way.
2. **Thorough:** the same model, thinking first. It costs time and room in the conversation: at the 76.7 tokens a second the
   household's Mac measured on 2026-12-13, 2,000 tokens of thinking is about 26 s before the answer starts, and on a 32 GB
   Mac a person has 8,192 tokens in all.
3. **Another Mac in the house** (owner: "routing to the larger server when we exceed model capacity"). Rules first, which
   need no model: a photo to the Mac whose build sees, a conversation too long for one Mac to the one with more room, the
   other Mac when one is down. **The last one first** (owner, 2026-12-15, with a game open on the household's Mac and its model
   stepped aside: "what if the shell kept running and could route to the imac instead?"). The step-aside build already keeps
   the front door up while the engine is away (`docs/plans/give-way.md`), so the phone has someone to ask. What it would
   need: the two Macs paired with each other, over the same encryption and credentials a phone uses; the answer marked with
   the Mac it came from; a word when a conversation is too long for the smaller Mac, where a person has 8,192 tokens; and
   the second Mac stepping aside for its own user in turn. The page sends the whole conversation with each question, so a
   second Mac can carry one on. **What a person has told Auster about themselves goes along** (owner, the same day: "does it need a truncated
   instruction set? should we include a message explaining the change?"): one version for both Macs, about half a page, the most
   important first so that it can be cut from the end; kept on the first Mac, which adds it to the question, so the second
   stores nothing. What has to be cut is a long conversation, its oldest part. A short notice when the Mac changes and when it
   changes back, in the app's own line and never in the conversation, since the page sends the conversation to the model
   again. Both Macs go by the names their household gave them (owner, the same day: "a home may have 2 imacs for example"):
   "Studio is busy, so Kitchen iMac is answering." (`docs/plans/give-way.md`, section 6).
4. **A provider outside the house,** for the person who chose it, each time or once for a gate, and within caps of money.

Each answer says where it came from. Where: `SPEC.md`, "After v0.2.0"; `docs/plans/agents-and-escalation.md`, sections R
and E and decisions AE5 and AE19.

## 2. Thinking, as each build allows

- **The builds differ** (read 2026-12-13). Order 1's template takes only "none" (Auster's default) or "high", and refuses
  anything else. Order 2 thinks only when its system prompt asks, and the recipe's does not. The engine (b12359) passes an
  effort level to a template that knows one (`--reasoning-effort`) and caps thinking by tokens (`--reasoning-budget`);
  whether that cap works with Mistral's thinking markers is not known.
- **In the Auster app, as a choice** (owner: "the Auster app needs to offer. Whatever levels of thinking the model support as
  an option", with "some sort of mapping to unified language on our side", as few choices as each model allows). Proposed:
  "Quick" and "Thorough" for every build, a third only where a build shows it helps, each mapped to the build's own setting
  on its registry line when it is measured. Where: `docs/plans/phone-app.md`, section 14.
- **Measured first:** phase 1's household questions, both builds, thinking off and on, time against quality.
- **Two more ways to use the Mac's own time** (2026-12-20; owner: "We can look at adding others as appropriate"). Speculative
  decoding gives the same answers faster: the engine (b12359, `--spec-type`) drafts a few words, by a small model with the
  build's tokenizer or by n-grams from the conversation itself (no second model, no more memory), and the model checks them in
  one pass. Several answers with a vote helps where answers can be compared (sums, dates, code with tests) and costs each
  answer's time again, since a person has one slot (`common/driver.sh`, `-np`). Neither is measured or planned; n-gram
  drafting is the cheapest to measure first.

## 3. The gates that choose

- **Three choices:** whether to think, which Mac, whether to go to a provider. A gate either reads the question before the
  answer (a router) or reads the local answer after it (a cascade). Published examples: Hybrid LLM (arXiv 2404.14618) and
  RouteLLM (2406.18665) before; AutoMix (2310.12963) and FrugalGPT (2305.05176) after. Their savings were measured on
  benchmarks with large cloud models, not on a household's questions.
- **RouteLLM's recommended router** sends each question to OpenAI for embeddings (its README, read 2026-12-13); one recoded
  for Auster would use a local embedding model and be trained again. A tool written in Python is recoded, not passed over
  (`CLAUDE.md`, Stack).
- **A model may choose inside the house** once it is measured; going out stays the person's choice (AE19, softened under
  `CLAUDE.md`'s rule that "never" is kept for harm). Where: `agents-and-escalation.md`, AE5 and AE19.

## 4. Where the gates learn: the night

- **The day's questions answered again, with thinking on** (owner: "what if the evening review went back and reset The
  thinking to high"). The two final answers are compared, shown in both orders. Thought helped: the question trains the
  think gate. No difference: quick was enough. Both weak: the label goes to the provider's gate.
- **A judge given what the first answer lacked:** several answers to compare, another model of another family (owner: "run
  multiple models, and do nighttime Cross checks"), or the household's own records. A model judging its own answers favours
  them (arXiv 2306.05685) and corrects its own reasoning poorly (2310.01798). On one Mac the models take turns: the two builds'
  files, 44.4 and 14.3 GB, do not fit the 64 GB Mac's GPU together, and loading order 1 took 20.5 s on 2026-12-13.
- **A provider as a judge,** from money set aside each month (owner: "a user might set aside a few dollars a month for
  recursive improvement"), for the answers the local judge is least sure of only.
- **People rate a few:** each person is asked only about the answers the judge is least sure of, which checks the judge (owner:
  "so the users is not responsible for the whole thing").
- **Training is its own step,** weekly or after enough new scores: first a threshold, later a small classifier. A new gate
  replaces the old only when it does better on ratings held back.

Where: `docs/plans/local-layer.md`, section M4a.

## 5. Budgets

A share of questions a gate may send up; money per person and per household each month, before anything leaves
(`agents-and-escalation.md`, E3); the night's own amount inside it; and the night's hours and energy (`local-layer.md`,
LD10).

## 6. What it rests on

- **Sending out is the one part that can harm:** private words leave and money is spent. So it is the person's choice, made
  once for a gate or each time, off by default, private topics held back, each sending listed; a child's account is off
  unless the admin allows it (AE13).
- **The answers kept on the Mac** (`docs/plans/history.md`), without which nothing can be judged at night.
- **The provider link's first version** (`agents-and-escalation.md`, E), before any gate sends to it.
- **The engine's router mode** for models taking turns, not yet measured (`docs/phase-2.md`, section 8).
- **A second Mac,** for the rules between Macs (one of 32 GB arrives 2026-12-14).
- **A small list of models.** By the entry rules (`docs/shortlist.md`; `docs/plans/coders-companion.md`, CD2), 2 builds
  are in the registry, 2 coding candidates are measured, 2 more are shortlisted, and 1 is out because downloading it needs
  a login. Each build's thinking levels are mapped by hand, which stays possible only while the list is short.

## 7. Open

- The order of building, and where it sits after v0.2.0 (the owner's to set).
- The words in the app, and whether any build earns a third level.
- Whether the night's comparison holds up against people's ratings, and how many hours it takes.
- A next-morning note that an answer from yesterday may have been wrong, with a better one: suggested in the discussion, not
  yet asked for.
