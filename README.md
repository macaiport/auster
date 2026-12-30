<p><picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/mark/auster-mark-south-dark.svg">
  <img src="docs/brand/mark/auster-mark-south-light.svg" alt="Auster" width="96" height="96">
</picture></p>

# Auster — local AI on Apple Silicon, one recipe per use

The free pieces for running AI at home already exist: engines, open model weights, clients. Putting
them together takes a weekend in Terminal. Auster aims to do that assembly once, as curated recipes.
A pasted line installs a recipe, and the result is something a household can leave running.

**Status, 2026-12-30: an alpha.** v0.2.1 came out on 2026-12-30, after v0.2.0 on 2026-12-19 and v0.1.0 to v0.1.4
([CHANGELOG.md](CHANGELOG.md)). v0.2.0 was the first release meant for a household other than the developer's; none has
installed either yet. In v0.2.1, a person's conversations are kept on the Mac and carried between that person's own
devices, once a number has been typed at the Mac. An iPhone or iPad pairs once with the Mac, by scanning codes the
Mac shows, and reaches Auster through a front door on the Mac that lets in only paired devices and encrypts what they send; each person can
have an account. Android devices and other computers wait for a later version. The household assistant sees photos on
a Mac where its smaller model is the one that fits, and steps aside when a game or another heavy program needs the
Mac's memory, coming back when enough of it is free again. Auster for the Mac is a download, signed by its developer
and checked by Apple, that is dragged into Applications. It is in daily use in one household, on the development Mac,
which has taken each release; a second Mac, with 32 GB, was installed from nothing on 2026-12-19, from `main` a few
commits before v0.2.0. The app for iPhone and iPad, Auster AI, is in the App Store
(<https://apps.apple.com/app/id6848868374>), approved on 2026-12-21. What comes next is in [SPEC.md](SPEC.md).

**Why now.** Useful models that run on an ordinary Mac are still on their way. Auster is getting ready for them:
installing, updating, adding a phone and recovering from faults have to be easy and dependable first. Then a better
model can arrive as an update. Today it needs a Mac with 32 GB of memory or more and macOS 27 or later. It has been
measured on a Mac with 64 GB, and installed once on one with 32 GB.

Auster began from the pattern of [1launcher](https://github.com/macgameport/1launcher), which does
the same for Windows games on the Mac, and stands on its own from there. The name is Latin for the south wind.
Why it is being made, who it is for and how it is meant to grow are on [auster.works](https://auster.works).

This is an independent project. It is not affiliated with, endorsed by or supported by Mistral AI, the
Swiss AI Initiative, Apple, Hugging Face or the llama.cpp project, and their names and trademarks
belong to them.

## Installing it

The guide, at [auster.build](https://auster.build), says how: what the Mac needs, the download dragged into
Applications, adding a phone or iPad, daily use, and what leaves the Mac. The same install can be started by one
line pasted into Terminal:

```
/bin/bash -c "$(curl -q --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL https://raw.githubusercontent.com/macaiport/auster/refs/heads/release/install.sh)" auster-install rmmsi4vdvxsr4
```

The line itself fetches only `install.sh`, from this repository's `release` branch, and ends with the household
assistant's id, `rmmsi4vdvxsr4`. The guide's [Install](https://auster.build/install/) page says what the install
fetches after that, and when.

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

**What v0.2.1 does of this:** all five, for one recipe, the household assistant. A second recipe, for coding in
an editor on the same Mac, is planned (phase 3 in [SPEC.md](SPEC.md)). Its speeds have been measured on one Mac
(below), and it has adapted to a Mac with less memory once, on a second Mac with 32 GB installed from `main` just
before v0.2.0. And updates have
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

The speeds come from one Mac: a Mac Studio with an Apple M5 Max and 64 GB of memory, on macOS 27, with
llama.cpp's engine `b12359`, from 2026-11-26 to 2026-11-28. Two of the household assistant's three
builds, in the order Auster tries them; the third, with photos, comes between them (below):

| Build | File | Writing, one person (empty context / at 16K) | Two people at once, each | Memory at 32K of context |
|---|---|---|---|---|
| Mistral Small 4, Unsloth's UD-IQ3_S | 44.4 GB | 81 / 50 tokens a second | 60 tokens a second | about 41.8 GiB |
| Magistral Small 2509, Mistral's Q4_K_M | 14.3 GB | 38 / 31 tokens a second | 31 tokens a second | about 18.3 GiB |

The first install from zero, on 2026-11-28, took 24 min 47 s with the 44.4 GB download; the recipe's
test passed 12 of 12, and the server answered its check on the home network at 75 tokens a second. How
each figure was measured: [docs/phase-1.md](docs/phase-1.md) ("The three side by side") and
[docs/phase-2.md](docs/phase-2.md) (section 13).

**Photos, since v0.2.0.** Magistral Small now has a second build, with the
model's vision part (Unsloth's `mmproj-F16.gguf`, 878 MB), which Auster tries after Mistral Small 4 and before
Magistral Small without it. On the same Mac, from 2026-12-12 to 2026-12-13: with the part loaded, the recipe's test
passed 12 of 12 twice, and a photo, which the chat page shrinks to 1 megapixel, was answered in about 2 seconds. On
sixteen photos of the kind a household asks about, Magistral Small named 10 and then 8 rightly in two runs, and
Mistral Small 4 with its own vision part named 5, so a Mac that serves Mistral Small 4 has no photos for now. How
each was measured: [docs/plans/photos.md](docs/plans/photos.md) (section 2).

**A Mac with 32 GB.** On 2026-12-19 a second Mac, with 32 GB of memory, was installed from nothing, from `main` a few
commits before v0.2.0. Auster chose Magistral Small with its vision part: a download of 15.2 GB, the engine holding
19.9 GB of the Mac's memory, for 4 people at a time, each with a context of 8,192 tokens. The recipe's test passed 12
of 12, the server answered its check at about 10 tokens a second, and a photo was answered, the answer begun within
about a minute. How: [docs/phase-4.md](docs/phase-4.md) ("The second Mac installed from nothing").

## Where to read

| File | What |
|---|---|
| [auster.build](https://auster.build) | The guide: installing, phones and iPads, daily use, updates and what leaves the Mac |
| [SPEC.md](SPEC.md) | The phases and where things stand |
| [docs/concept.md](docs/concept.md) | The starting concept |
| [docs/shortlist.md](docs/shortlist.md) | The engines and models considered, with sizes and sources |
| [docs/plans/v0.1.md](docs/plans/v0.1.md) | The plan for the first release, reviewed before it was built, with what was built |
| [docs/phase-1.md](docs/phase-1.md) | The household assistant built by hand first, and what was measured |
| [docs/phase-2.md](docs/phase-2.md) | The facts the first release rests on, and its first real install |
| [docs/phase-4.md](docs/phase-4.md) | The front door measured by hand, and the second Mac's install |
| [CHANGELOG.md](CHANGELOG.md) | What each release changed |

See also the [security policy](SECURITY.md), the [code of conduct](CODE_OF_CONDUCT.md) and
[how to contribute](CONTRIBUTING.md).

## License

Auster's own files are under the [MIT license](LICENSE). Each model and engine has its own license,
which its recipe names. One file of llama.cpp's chat page is kept under `tests/fixtures/pages/` for the tests, under its
own MIT license.
