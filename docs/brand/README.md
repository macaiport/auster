# Auster's mark and app icon

The mark is a gear whose inside is a shell's growth rings, with a pearl where the rings meet. Auster is
Latin for the south wind, and the name sounds like oyster; the gear is the works. Chosen 2026-11-28.

## What is here

| Folder | What |
|---|---|
| `mark/` | The mark by itself, as SVG |
| `app-icon-glass/` | **The app icon since 2026-12-14:** `Auster.icon`, an Icon Composer document; `Auster.icns` compiled from it; `tab-icon.svg`, flat, for a browser tab |
| `app-icon/` | The first app icon, the gear on a tile, with its drawings. Superseded on 2026-12-14; kept |

How the files are named:

- **south:** the rings meet at the bottom. This is the main mark.
- **side:** the rings meet at the lower left. It goes with "Auster Build", the technical site.
- **bold:** a cut with fewer teeth and rings, for 64 pixels and smaller, where the detailed one blurs.
- **light** is for light backgrounds and **dark** for dark ones.

| | On light | On dark |
|---|---|---|
| Lines | `#1f2a30` | `#e8e4da` |
| Pearl | `#1f5f7a` | `#8fc3d9` |
| Icon tile | `#f4f1ea` | `#1f2a30` |

## The app icon, since 2026-12-14

The mark's three rings without the gear, larger, in Apple's glass over a dusk scene of violet, blue and rose, with a lit
pearl; in dark mode the scene is dimmer and the rings lavender. Chosen by the owner on 2026-12-14: "if we're gonna compete
with things on the App Store, we need to look pretty and be ready". The old icon was thin line art, and its gear read as
Apple's Settings icon.

- `Auster.icon` is a folder (`icon.json` and its `Assets/`) that Xcode builds directly; the system draws its clear and tinted
  looks. **The iPhone and iPad app** carries a copy, `phone/Auster/Auster.icon` (the build setting `ASSETCATALOG_COMPILER_APPICON_NAME
  = Auster`).
- `Auster.icns` is the same icon flattened to one look, for the Auster app on the Mac, which is put together without Xcode
  (`common/app/Auster.icns` is a copy, and T129 holds the two equal). It was made with Xcode 27.2, and the same command made
  the same bytes twice:
  `xcrun actool Auster.icon --compile OUT --platform macosx --minimum-deployment-target 27.0 --app-icon Auster --output-partial-info-plist OUT/p.plist`.
  The Mac app to come (`docs/plans/mac-app.md`) is built by Xcode and takes `Auster.icon` itself, with its dark look.
- `Auster-square-512.png` is the icon as a full square, for places that round the corners themselves, such as the
  GitHub organization's picture (owner, 2026-12-14). Rendered by Icon Composer's `ictool` at 1024 (`--platform iOS
  --rendition Default`), cut just inside the rounded corners (84 pixels in on each side) and scaled to 512.
- `tab-icon.svg` is the icon flat and small, for a browser tab: the guide's (`site/frame.html`, owner, 2026-12-14). The
  same file serves both schemes, as on auster.works, where the script draws it as `tab-icon/favicon-for-light-scheme.svg`.

## The first app icon (superseded 2026-12-14)

- `Auster-dark.icns` is the dark tile and `Auster-light.icns` the light one. Each holds every size from
  16 to 1024 pixels; the sizes up to 64 use the bold cut.
- `app-icon-…-1024.png` is the largest size as a plain picture. The four SVG files are the drawings.
- An `.icns` file has one look. Having macOS change the icon between light and dark is done with a
  different kind of file, made in Apple's Icon Composer. That has not been made, and how it behaves was
  not checked here.
- The Mac app carried a copy until 2026-12-14. The drawings are kept here, not under `assets/`, because every
  file under `assets/` is checked against the registry.
- **The iPhone and iPad app's** two pictures (`phone/Auster/Assets.xcassets`, removed 2026-12-14) were the same drawings with the tile grown to the
  whole square, which iOS rounds itself: the `rect` at 1024 by 1024 with no `rx`, the mark at `translate(139.2 139.2)
  scale(4.66)`, and no transparency.

## Not here

The logos with lettering ("Auster Works" and "Auster Build") stay with the website until the licenses
of the typefaces they are set in are settled.

## Where these come from

A script kept with the website's source draws all of them, and that copy is the original. Change the
script there and copy the results here; do not edit these files by hand.

The mark and the icon come under this repository's MIT license, like everything else here. They are art,
not a brand identity, and no trademark is sought (the owner, 2026-11-28).
