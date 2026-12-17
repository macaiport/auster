# Auster — Memory

Committed and slim: project facts only, no credentials. Session state and detail live in Claude's
local memory for this project, which is never committed.

## Project
- Purpose: curated recipes that turn the free local-AI stack into one-line installs and
  double-clickable apps on Apple Silicon; the pattern began in 1launcher, and Auster stands on its own
- Name: Auster (decided 2026-11-25); GitHub home `macaiport/auster`, counterpart to `macgameport/1launcher`
- Stack (v0.1 plan): llama.cpp's `llama-server` as the engine; bash 3.2 and JavaScript for Automation on the
  household's Mac, nothing else installed; tests in `tests/run.sh` with mutants. US English spelling (2026-11-30)
- Phase: v0.1.0 to v0.1.4 released (2026-12-02 to 12-06). Phase 4, the front door, is on `main`, unreleased: it will be
  v0.2.0. The iPhone and iPad app (`phone/`, built 2026-12-10) is on the owner's devices, signed by the LLC's team; its App Store
  version is built in the simulator and its record made as "Auster AI" (2026-12-17, `docs/plans/app-store.md`), submitted after v0.2.0.
  Then a person's history kept on the Mac (SPEC, Next, 12; plan `docs/plans/history.md`, reviewed and every decision made
  2026-12-11, measurements and one check still before its build), then phase 3's coding recipe (context 32K to 128K decided) — see [SPEC.md](../SPEC.md)
- Required from the first release: a built-in update, for Auster itself and for its models
- Remote: `macaiport/auster`, public since 2026-11-26

## Reference index
- [../docs/concept.md](../docs/concept.md) — concept, recipe roster, capability matrix, roadmap, open questions
- [gotchas.md](gotchas.md) — patterns and root causes; read the `##` headings, not the whole file
- [../docs/design-system.md](../docs/design-system.md) — how the apps look: the pearl as the one accent, the mark, states, layout
- [../docs/plans/](../docs/plans/) — v0.1 (the release), app, backup, site (the guide), withdrawn (U8), report,
  home-network, terminal, front-door, phone-app, history, mac-app, coders-companion, local-layer, agents-and-escalation; each carries its check
  verdict and, once built, an as-built header
- [../docs/conventions.md](../docs/conventions.md) — where things go on the Mac, the words, the look
- [../docs/release.md](../docs/release.md) — the rulesets and each release's steps
