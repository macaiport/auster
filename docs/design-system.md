# Design system: how Auster's apps look

How the iPhone and iPad app (`phone/`) and the Mac app (`docs/plans/mac-app.md`) look, and why, for anyone adding a screen.
Written 2026-12-11, at the owner's asking that day: "Do we also have a good style guide so it looks cool ;-)", and then "Yes"
to writing one from the website's design system. That document and its stylesheet, kept with the website's source, are the
original of every color here; if this file and that stylesheet disagree, the stylesheet is right and this file needs fixing.
The pages built from `site/` keep their own rules (`docs/conventions.md`, section 3, and `docs/plans/site.md`, section 6).

"Cool" here means considered and calm: an app that looks as if it came with the device, with one color and one mark that are
Auster's. It does not mean decoration.

**Status:** a style guide, not a plan. Nothing in the code was changed for it; section 12 lists where the phone app differs.

## 1. Principles

The first four are the website's, in an app's terms. The last four are for apps.

- **Reading first.** The chat is why anyone opens Auster. Everything else stays out of its way: no bar around the page on a
  phone, a sidebar that can be put away on a Mac.
- **Nothing from elsewhere.** System fonts, SF Symbols and Auster's own mark. No font, picture or script is fetched.
- **Light and dark from the system,** never a switch of Auster's.
- **Few parts.** A new screen reuses what is here before it adds a color, a symbol or a size.
- **The system's own controls.** Buttons, lists, sheets, alerts, toolbars and progress views are Apple's, unstyled but for the
  accent. A household already knows how they work, and they follow the system's settings without any work of ours.
- **The pearl is the one accent.** One color says "this is Auster, and this can be pressed". No second brand color.
- **The mark is a quiet signature.** It appears in a few named places (section 4), small, and never as a pattern, a
  watermark or a button.
- **Motion kept quiet.** Nothing moves to be noticed (section 8).

## 2. Colors

**Auster's own.** Each is a color set in the app's asset catalog, with a light and a dark value.

| Token | Asset name | Light | Dark | From | Used for |
|---|---|---|---|---|---|
| The pearl | `AccentColor` | `#1f5f7a` | `#8fc3d9` | the stylesheet's `--link`; `docs/brand/README.md`, Pearl | the accent: buttons, links, selection, the running symbol |
| The tile | `Tile` | `#f4f1ea` | `#1f2a30` | `docs/brand/README.md`, Icon tile | behind the mark, only where a tile is drawn (section 4) |
| The mark's lines | none: in the mark's files | `#1f2a30` | `#e8e4da` | `docs/brand/README.md`, Lines | the mark; never text |
| The code | none: fixed | black on white | the same | `common/auster`, the pairing codes | the pairing code alone (section 7) |

`AccentColor` is the name Xcode's own project templates give the color set, and the "Global Accent Color Name" build setting
names it (Apple, "Specifying your app's color scheme", read 2026-12-11). Set once, it reaches every control that takes a tint,
so no view names the pearl itself.

**The system's, and left alone:** backgrounds, text (`.primary`, `.secondary`), separators, materials, the selection in a
list, and the red of a button whose role is `destructive`. The apps then match iOS and macOS in both schemes, with increased
contrast, and in whatever a later system changes. The website's `--bg`, `--text`, `--muted`, `--rule` and `--code-bg` are for
its pages and are not used in the apps.

**Contrast** (WCAG's formula, computed 2026-12-11 from the values above):

| Pair | Ratio |
|---|---|
| Pearl `#1f5f7a` on the tile `#f4f1ea` | 6.26 |
| Pearl `#1f5f7a` on white | 7.06 |
| Pearl `#8fc3d9` on the tile `#1f2a30` | 7.66 |
| Pearl `#8fc3d9` on `#1e1e1e`, standing for a dark window | 8.71 |
| Pearl `#8fc3d9` on black | 10.98 |
| The mark's lines: `#1f2a30` on `#f4f1ea`, on white | 13.00, 14.66 |
| The mark's lines: `#e8e4da` on `#1f2a30`, on black | 11.55, 16.54 |
| White on the pearl `#1f5f7a` (a filled button, light) | 7.06 |
| White on the pearl `#8fc3d9` (a filled button, dark, if its words are white) | 1.91 |
| `#1f2a30` on the pearl `#8fc3d9` | 7.66 |

All but one pass AA for text (4.5). The one that fails is a question, not a finding: what color the system gives the words
of a filled button over a light accent in the dark scheme was not looked at. Look before `AccentColor` is added (section 12);
if the words are white, filled buttons take a darker fill in the dark scheme, or the bordered style.

**Never let a color carry meaning alone.** A state has its words, always, and a symbol whose shape differs (section 5). A link
in running text is underlined. Nothing is said in red or green only.

## 3. Type

- **The system font, by text style,** never a fixed size: `.title2` for a screen's one heading, `.body` for sentences,
  `.callout` and `.footnote` for the lines under them, `.headline` for a row's name. The styles follow Dynamic Type (Apple,
  `Font.TextStyle`, read 2026-12-11), so the largest sizes cost nothing if nothing is given a fixed height.
- **One heading a screen,** marked as a header for VoiceOver. Weight makes the hierarchy, then size; color only as
  `.secondary`.
- **No serif.** The website sets its essays in a serif because they are long reading. The apps' own text is a sentence or
  two, and the chat's type belongs to the chat page (section 10). The lettered logos stay with the website until the
  typefaces' licenses are settled (`docs/brand/README.md`), so the apps set the name "Auster" in the system font.
- **Monospace only for something to copy or type:** a command such as `auster remove`, "What Terminal says", the report. Where
  it is to be copied, the text can be selected.
- **Numbers and times** as `docs/conventions.md`, section 2, gives them.

## 4. The mark

The gear with a shell's rings and a pearl (`docs/brand/README.md`). In the apps it is always the **south** cut.

| Where | Size | Cut |
|---|---|---|
| The phone app's first screen, before a code is read | 64 points or less | bold |
| The Mac app's Home, beside its heading | 64 points or less | bold |
| The Add a device sheet, beside its title | 32 points or less | bold |
| The About box | the app icon, as macOS draws it | the icon's own |
| The Dock, the Home Screen, Settings | the app icon | the icon's own |

- **The bold cut** is for 64 pixels and smaller, where the detailed one blurs; the detailed cut is for anything larger. No
  screen above needs it larger, and a larger mark would be decoration.
- **Files:** `docs/brand/mark/auster-mark-south-bold-light.svg` on a light background and `…-dark.svg` on a dark one, as one
  image set with a dark appearance, the way the phone app's icon set already pairs `light.png` and `dark.png`
  (`phone/Auster/Assets.xcassets/AppIcon.appiconset/Contents.json`). The colors are in the files; the mark is not tinted.
- **On the system's background,** without a tile. The tile (`Tile`) is the icon's, and is drawn behind the mark only where
  the mark stands in for the icon.
- **Decorative to VoiceOver** wherever the word "Auster" is beside it, which is everywhere above.
- **Never:** in the chat, in a toolbar, in a list's rows, as a progress view, turned, recolored, or stretched.
- A script kept with the website's source draws every file, and that copy is the original. Change the script there and copy
  the results into `docs/brand/`; do not edit a file by hand.

## 5. States and symbols

One state has one symbol and one sentence everywhere it shows. The sentences are the plans' (`docs/plans/mac-app.md` and
`docs/plans/phone-app.md`, section 5 of each); this table adds only the symbol and its color.

| State | SF Symbol | Words | Symbol's color |
|---|---|---|---|
| Running | `checkmark.circle.fill` | "Auster is running." | the pearl |
| Starting | the system's progress view; `hourglass` where it must stand still | "Auster is starting." | `.secondary` |
| Stopped | `stop.circle` | "Auster is stopped. Nobody's device gets an answer until it is started." | `.secondary` |
| Needs a look | `exclamationmark.triangle.fill` | "Auster isn't running, and it needs a look." and the plan's other sentences for a stop Auster did not choose | `.primary` |
| Waiting for a number | `number.circle` | "Waiting for its number" | `.secondary` |

- **The words are always there.** A symbol never stands alone, in a row, a toolbar or the sidebar; a `Label` holds both.
- **No status colors.** Shape and words tell the states apart; the pearl marks the one state where all is well. Orange and
  green would be colors nobody measured, carrying meaning.
- The Mac's sidebar: `bubble.left` Chat, `house` Home, `person.2` People, `wrench.and.screwdriver` Upkeep. Add a device:
  `plus`. Scanning a code: `qrcode.viewfinder`, as the phone app's Home Screen action already has it (`phone/Info.plist`).
- Every name above was found in the system's own list of symbols on macOS 27.2 (2026-12-11). That list dates the newest,
  `wrench.and.screwdriver`, to 2020 and iOS 14, so all are in iOS 17, the phone app's lowest.

## 6. Layout

- **iPhone: one column.** The chat page edge to edge with no bar; every other screen is one centered column of heading,
  sentence, buttons, and a smaller line, at most 440 points wide, that scrolls when the text is large (`phone/Auster/App.swift`,
  `Message`).
- **iPad: the chat full width,** and the same single column, centered, for the other screens. No sidebar: the phone app has
  no second place to go.
- **Mac: one window.** A `NavigationSplitView` with a sidebar of Chat, Home, People and Upkeep, and the place beside it; a
  sheet for Add a device; a toolbar with Add a device in every place (`docs/plans/mac-app.md`, section 5). The chat fills its
  side. Home, People and Upkeep are the system's forms and lists at their own widths and margins.
  (`NavigationSplitView`: Apple's documentation, read 2026-12-11; from macOS 13 and iOS 16.)
- **Spacing is the system's.** Stacks, lists and forms space themselves; where a number is needed, multiples of 8 points.
- **A greyed button has its reason beside it,** in words (`docs/plans/mac-app.md`, section 5, Add a device).
- **One main button a screen** takes the filled style; the others are plain or bordered.

## 7. The pairing code

- **Always dark on light:** black modules on white, in the dark scheme too. A camera reads a dark code on a light ground
  most surely, and the codes are made that way today (`common/auster`: Core Image's generator, correction level M).
- **With its quiet zone** of four modules of white on every side, drawn as part of the picture so that no dark window edge
  touches the code.
- **Sharp:** each module a whole number of points, never smoothed when scaled.
- **Large enough to read from arm's length.** The codes' window draws each module at 4 to 8 points, as the screen allows,
  in a window at least 440 points wide (`common/auster`, `AU_WIN_JS`). The Mac app's sheet keeps to that, and is checked by
  reading the code back (section 13).
- **The words go beside it,** above, in the system font and `.primary`; the link under it, smaller, in `.secondary`. Nothing is
  drawn over the code, the mark least of all.

## 8. Motion

- **None on entry.** A screen is there when it is shown.
- **The system's own transitions** for a sheet, a pushed view and the sidebar, and none of ours added.
- **Reduce Motion is honored** because nothing of ours moves; a later animation reads `accessibilityReduceMotion` first.
- **Nothing blinks while Auster waits.** Waiting is the system's progress view beside its sentence. No pulsing mark, no
  flashing text, no symbol effects.

## 9. Accessibility

- **VoiceOver:** every control has a name in words; a symbol beside its words is hidden from VoiceOver, and one alone is
  not allowed (section 5). A changed state is announced, as the scan screen's words are today.
- **The keyboard, on the Mac:** every button reachable by Tab and every action in a menu, with the system's usual
  shortcuts (`docs/plans/mac-app.md`, "The look").
- **The largest text sizes:** every screen is looked at at the largest accessibility size (section 13). Text wraps and the
  screen scrolls; nothing is cut short or given a fixed height.
- **Contrast** as measured in section 2. Text over a material or the camera cannot be computed and is looked at.
- **Differentiate Without Color** needs nothing, since no color carries meaning alone.

## 10. The chat page

The chat page is llama.cpp's own, and the apps do not restyle it. It changes with each engine update, and
`docs/plans/history.md` adds one script to it, nothing more. The apps style everything around the page and nothing in it,
so the page's own light and dark, type and buttons are the engine's.

**A question, not a plan:** `common/auster-engine` writes the page's settings file with two keys today, the system prompt
and `customJson`. Whether that file could also set the page's colors has not been measured.

## 11. Words

In `docs/conventions.md`, section 2, and in each plan's section 5. This file adds none.

## 12. What the phone app does today, against this file

Read 2026-12-11. No code was changed: whether the phone app takes these up before v0.2.0 is the owner's choice.

| Where | Today | This file |
|---|---|---|
| `phone/Auster/Assets.xcassets` | Holds `AppIcon` only; the project sets no accent color name | An `AccentColor` color set with the pearl's two values |
| `phone/Auster/App.swift:80`, `:85`, `:89`, `:95` | Filled buttons in the system's accent | The pearl, through `AccentColor` with no change to these lines; first the look at white on `#8fc3d9` (section 2) |
| `phone/Auster/App.swift:146` | "Back to the chat" tinted `.primary`, since "blue is hard to read on this grey" (`:145`) | Look again once the accent is the pearl; over the camera's material it may still need `.primary` |
| `phone/Auster/App.swift:76` | Opening: a progress view alone, with no words | Its sentence beside it (sections 5 and 8) |
| `phone/Auster/*.swift` | The mark is on no screen; no view draws an image | The bold mark on the first screen (section 4) |
| `phone/Auster/Camera.swift:25` | Black behind the camera | Kept: the one fixed color, as the website keeps black behind its photographs |

**Already as this file asks:** every font is a text style (`App.swift:59`, `:125`, `:128`, `:143`, `:144`); the backgrounds
are the system's (`:60`, `:107`, `:150`); nothing is animated; the heading is marked as one (`:125`); the page is hidden
from VoiceOver while covered (`:53`, `:140`); the command is set in its own type (`:103`).

## 13. How a change is checked

1. Look for a part above that does the job. A new color gets a light and a dark value and a computed contrast figure here.
2. **Look at every screen** in light, in dark, and at the largest text: `phone/test --look DIR` takes a picture of each of
   the phone app's screens three ways, and `phone/test --ipad --look DIR` does it on an iPad. The Mac app gets its own when
   it is built.
3. **Listen to it** with VoiceOver, and on the Mac reach every button from the keyboard.
4. **Read a changed code back:** `scripts/phase-4/codes.sh`, at the Mac's real screen.
5. **The design audit gate** of the shared rules (`.claude/rules/shared.md`, "design audit gate") closes any phase that
   touched what a household sees: existing parts reused, tokens and not written-in colors, dark mode, contrast, keyboard
   order, focus and reduced motion, and this file still true.
6. Update this file in the same commit.

## Not verified

- The system's own background and label colors were not read, so the pearl's figures on white, black and `#1e1e1e` bound
  what a real window gives and do not measure it.
- The color of a filled button's words over the light pearl in the dark scheme (section 2).
- The mark's sizes in section 4 are this file's proposal; no screen has been built or looked at with them.
- Whether an asset catalog takes the mark's SVG files as they are.
- The size at which a code reads from arm's length was not measured for the Mac app's sheet; the figures are the codes'
  window's.
- What macOS's own About box shows; `docs/plans/mac-app.md` names none.
- Whether the settings file can color the chat page (section 10).
