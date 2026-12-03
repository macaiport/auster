# macaiport — Gotchas

Patterns, not tasks. On every bug fix, add an entry under the matching heading:

```
### <short title> (YYYY-MM-DD)
- **Symptom:** what you saw
- **Root cause:** the assumption that was false
- **Prevention:** the check, test or rule that stops it recurring
```

## Build & tooling

### `--chat-template <name>` is taken as template text when Jinja is on (2026-11-26)
- **Symptom:** with `--chat-template mistral-v7-tekken`, the model wrote about "Mistral V7 Tekken":
  it had been given the name itself as its prompt.
- **Root cause:** llama-server's Jinja engine is on by default, and then `--chat-template` takes the
  text of a template, not the name of a built-in one. The help says so in passing.
- **Prevention:** use `--chat-template-file` with a pinned file, or `--no-jinja` before a built-in
  name. Then check what the model is given with `/apply-template`, not by reading answers.

## Environment & config

### The Bash tool's shell is zsh: no word splitting, and `:` after a name is a modifier (2026-11-28/30)
- **Symptom:** `sed -i '' … $F`, with `F` holding nine paths, failed with one "No such file" naming all nine;
  `git show $B:common/app/Info.plist` asked git for `…agent-…ommon/app/Info.plist`.
- **Root cause:** zsh does not split an unquoted variable into words, and treats `$B:c` as `$B` with zsh's `:c`
  modifier.
- **Prevention:** list paths literally (or `${=F}`), and write `${B}:path` around a colon.

## Data

### Prose about the code drifts from the code (2026-11-29)
- **Symptom:** a fact-check of the guide's pages against the code found eleven wrong sentences, then ten more on two
  later pages: the engine "has its network switched off" (it is started `--offline` and still listens), `auster
  rollback` "puts the earlier programs back" (only after a failed server check), the check job "daily" (every four
  hours). The installer itself said "20 GB" for a floor of 20 GiB (21.5 GB as Finder counts).
- **Root cause:** pages were written from the plans and from memory of the code, not from the code; the plans had
  moved on since.
- **Prevention:** every page a household reads gets a fact-check lens against the code, claim by claim with
  `file:line`, before it merges; sizes are said as Finder gives them (`docs/conventions.md` section 2).

### A memory figure measured at one setting was used at a larger one (2026-11-26)
- **Symptom:** the v0.1 plan carried Magistral Small's GPU working buffer as 272 MiB; at the recipe's
  largest setting (four people at 32K) the engine reports 665 MiB. Order 1's CPU buffer was carried as
  160 MiB from a run at other settings; at the household's setting it is 64.
- **Root cause:** the engine's working buffers grow with the total context, and the figures were read
  from whatever run was at hand, at the engine's default log level, which hides its memory report.
- **Prevention:** take every memory figure from a `-lv 4` run at the largest setting the recipe allows,
  keep the log, and cite the run (`docs/phase-1.md`, steps 13 and 14).

## Testing

### The fixtures followed Auster's own version line (2026-12-02)
- **Symptom:** v0.1.1's release commit, which changes only `AUSTER_SELF_VERSION`, `registry.tsv`'s version line and
  the changelog, failed 136 of 186 test files: every fixture install said "GitHub did not give the version v0.1.1".
- **Root cause:** the fixtures' release named `v0.1.0` in a hundred places, and `install.sh` takes the tag of its
  own version when the release names another (U9). v0.1.0's rehearsal could not show it: its version never changed.
- **Prevention:** the fixtures serve and run `$INSTALL_FX`, `install.sh` with its version pinned to `v0.1.0`
  (`tests/install-helpers.sh`); the release gate holds the real line to the tag, and T56 reads it. A test of the
  repo's real files reads their version, never a literal.

### A test kept an old rule that a later convention reversed (2026-11-29)
- **Symptom:** T27 failed if rollback's output held the word `security`; the conventions' rule that a record code
  ends its sentence, in parentheses, needs exactly that word there.
- **Root cause:** the test encoded the rule of its day ("print nothing of the registry's own") as a forbidden word.
- **Prevention:** when a convention changes, grep the tests for the literals it touches; prefer an unknown code
  (`stolen`) to a known word when a test checks that nothing is printed as it came.

### T148 catches a plan that restates what the guide must say (2026-11-30)
- **Symptom:** committing `docs/plans/withdrawn.md` turned `main` red: one line said "the guide says so".
- **Root cause:** none; the gate worked. Every "the guide says, asks, never" line in a plan needs a row in
  `docs/plans/site.md` section 9, with a phrase on one line and a word the page's marked element holds.
- **Prevention:** run `tests/run.sh 148` after writing any plan; add the row in the same commit.

### A grader that checks only the start of an answer passes the wrong ones (2026-11-26)
- **Symptom:** carrying `quiz.py` over to JavaScript "exactly" carried over its `yesno` rule,
  `a.startswith(want)`: "Not sure" and "Nope" passed a mandatory safety question whose answer is "no".
- **Root cause:** a prefix check stands in for a word check. Phase 1's saved answers never exercised it,
  so a grader that agreed with `quiz.py` on all 112 of them still had it.
- **Prevention:** a grading rule gets constructed cases for its near misses, not only for its hits
  (`tests/fixtures/recipe-test/grader-cases.json`), and a mutant that restores the loose rule (T59c).

### A bare `wait` in a script that started a server waits for ever (2026-11-26)
- **Symptom:** `measure-server.sh` hung after two background requests had finished.
- **Root cause:** the script starts `llama-server` with `&`, so a bare `wait` also waits for the server,
  which never exits.
- **Prevention:** always `wait "$PID1" "$PID2"` with the exact process numbers. The script says so
  where it waits.

## Deployment

### Wrangler's first upload chooses the production branch from the folder's git branch (2026-11-29)
- **Symptom:** none here; found by reading Wrangler 4.169.0's code before the first upload.
- **Root cause:** when `wrangler pages deploy` names a project that does not exist, it creates it and suggests
  `git rev-parse --abbrev-ref HEAD` of the folder it runs in as the production branch; a Direct Upload project's
  production branch can afterwards be changed only through the API, and it can never switch to Git integration.
- **Prevention:** create the project first, with its production branch stated (`cf:apply`, in the website's
  repository), and have the deploy script refuse a project whose `production_branch` is not `release`.
