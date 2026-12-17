<p><picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/mark/auster-mark-south-dark.svg">
  <img src="docs/brand/mark/auster-mark-south-light.svg" alt="Auster" width="96" height="96">
</picture></p>

# Auster — local AI on Apple Silicon, one recipe per use

The free pieces for running AI at home already exist: engines, open model weights, clients. Putting
them together takes a weekend in Terminal. Auster aims to do that assembly once, as curated recipes.
A pasted line installs a recipe, and the result is something a household can leave running.

**Status, 2026-12-16: an alpha.** The first release, v0.1.0, came out on 2026-12-02, and v0.1.1 to
v0.1.4 have followed ([CHANGELOG.md](CHANGELOG.md)). The first recipe, a household assistant, runs on the
development Mac, which has taken each release, and is in daily use in one household. No one else has been
asked to install it yet: in v0.1.4, adding a device is still too fiddly to hand to a tester. The next release,
v0.2.0, is the first meant for another household. On `main` and in no release yet: a front door on the Mac,
through which a phone or tablet pairs once, by scanning codes the Mac shows, and then holds a key of its own; an app for
iPhone and iPad that pairs that way, installed on two devices in the household; photos in the chat; and an engine that
gives its memory back when a game or another heavy program needs it, and comes back by itself. Auster
for the Mac as a download, dragged into Applications, is being built. What is left before the release is in
[SPEC.md](SPEC.md) ("The way to v0.2.0").

**Why now.** Useful models that run on an ordinary Mac are still on their way. Auster is getting ready for them:
installing, updating, adding a phone and recovering from faults have to be easy and dependable first. Then a better
model can arrive as an update. Today it needs a Mac with 32 GB of memory or more. It has been measured on one Mac
so far, with 64 GB.

Auster began from the pattern of [1launcher](https://github.com/macgameport/1launcher), which does
the same for Windows games on the Mac, and stands on its own from there. The name is Latin for the south wind.
Why it is being made, who it is for and how it is meant to grow are on [auster.works](https://auster.works).

This is an independent project. It is not affiliated with, endorsed by or supported by Mistral AI, the
Swiss AI Initiative, Apple, Hugging Face or the llama.cpp project, and their names and trademarks
belong to them.

## What it is meant to do

- **A recipe is one folder:** a use, a model, the exact file to fetch, the engine and its settings, and
  the findings measured on real Macs.
- **Auster contains no model weights.** Each file comes from its publisher, or from a build the publisher's
  own page links to, and must match a size and a checksum recorded here before it is used.
- **Models come from a short list.** A model that is not on it is unsupported by design.
- **It looks at the Mac it is on and adapts.** What fits in memory, how a model is swapped and how many
  earlier builds stay on disk are worked out on that Mac.
- **It updates itself, on your word:** one small check a day, a plain account of what changed,
  and nothing downloaded or installed without a yes.

**What v0.1.4 does of this:** all five, for one recipe, the household assistant. A second recipe, for coding in
an editor on the same Mac, is planned (phase 3 in [SPEC.md](SPEC.md)). It has been measured on one Mac only
(below), so how it adapts to a Mac with less memory is worked out by its rule but not yet seen. And updates have
so far been taken only on the development Mac, not yet by `auster update` on a Mac installed from an earlier
release.

## Principles

- Each platform gets the engine that is best on it, decided by measurement.
- Fewest parts on the household's Mac.
- Nothing is fetched or installed without a yes. Auster's own requests carry nothing about the household beyond what
  any download shows, and a report leaves the Mac only when a person sends it themselves, after Auster has shown it to
  them in full.
- A claim about what runs where is a measurement, with the Mac it was measured on.

## Measured so far

On one Mac only, so far: a Mac Studio with an Apple M5 Max and 64 GB of memory, on macOS 27, with
llama.cpp's engine `b12359`, from 2026-11-26 to 2026-11-28. The household assistant's two builds, in the
order Auster tries them:

| Build | File | Writing, one person (empty context / at 16K) | Two people at once, each | Memory at 32K of context |
|---|---|---|---|---|
| Mistral Small 4, Unsloth's UD-IQ3_S | 44.4 GB | 81 / 50 tokens a second | 60 tokens a second | about 41.8 GiB |
| Magistral Small 2509, Mistral's Q4_K_M | 14.3 GB | 38 / 31 tokens a second | 31 tokens a second | about 18.3 GiB |

The first install from zero, on 2026-11-28, took 24 min 47 s with the 44.4 GB download; the recipe's
test passed 12 of 12, and the server answered its check on the home network at 75 tokens a second. How
each figure was measured: [docs/phase-1.md](docs/phase-1.md) ("The three side by side") and
[docs/phase-2.md](docs/phase-2.md) (section 13).

**Photos, on `main` since 2026-12-14 and not in a release yet.** Magistral Small now has a second build, with the
model's vision part (Unsloth's `mmproj-F16.gguf`, 878 MB), which Auster tries after Mistral Small 4 and before
Magistral Small without it. On the same Mac, from 2026-12-12 to 2026-12-13: with the part loaded, the recipe's test
passed 12 of 12 twice, and a photo, which the chat page shrinks to 1 megapixel, was answered in about 2 seconds. On
sixteen photos of the kind a household asks about, Magistral Small named 10 and then 8 rightly in two runs, and
Mistral Small 4 with its own vision part named 5, so a Mac that serves Mistral Small 4 has no photos for now. How
each was measured: [docs/plans/photos.md](docs/plans/photos.md) (section 2).

## Where to read

| File | What |
|---|---|
| [SPEC.md](SPEC.md) | The phases and where things stand |
| [docs/concept.md](docs/concept.md) | The starting concept |
| [docs/shortlist.md](docs/shortlist.md) | The engines and models considered, with sizes and sources |
| [docs/plans/v0.1.md](docs/plans/v0.1.md) | The plan for the first release, reviewed before it was built, with what was built |
| [docs/phase-1.md](docs/phase-1.md) | The household assistant built by hand first, and what was measured |
| [docs/phase-2.md](docs/phase-2.md) | The facts the first release rests on, and its first real install |
| [CHANGELOG.md](CHANGELOG.md) | What each release changed |

See also the [security policy](SECURITY.md), the [code of conduct](CODE_OF_CONDUCT.md) and
[how to contribute](CONTRIBUTING.md).

## License

Auster's own files are under the [MIT license](LICENSE). Each model and engine has its own license,
which its recipe names.
