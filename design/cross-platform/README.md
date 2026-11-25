# Cross-platform app — the page's files

Everything `design/Cross-platform app.dc.html` draws: the app's own cards (K1 and up), the flows' frames and
their steps, for the phone, the desktop, the tablet and Android TV. The UI-kit's components it reuses are
replicas in `system.jsx`; the kit itself is `design/UI-kit - Design System.dc.html`.

To find a card, a frame or a component, search `docs/map/design-index.md` by its id (`**K33**`, `**TV19**`) or
its name (`TvServerRow`) and open the file and line it names. Never read the index whole.

## How the page is assembled

- The page holds the token block (the colours in four themes, the geometry) and `renderVals()`, which lists the
  K-cards by id and label and reads each flow from `XP.flows`.
- Two `<x-import>` lists, one for the cards (`XpSpec`) and one for the frames (`XpScreen`), name the same files
  in the same order. Each file runs in a scope of its own, in the list's order, and publishes what other files
  use with `Object.assign(window, { … })` at its end. A new file goes into both lists, after the files it reads
  from at load time.
- `base.jsx` comes first: the `XP` registry, `Icon`, the type scale `T`, the card helpers (`Spec`, `SpecGrid`,
  `Specimen`, `SpecRules`) and `rulesFrom()`. Then the flows' steps, `system.jsx`, the cards and the frames.
- A card registers itself as `XP.specs.K<n>`, a frame as `XP.screens.<id>`, a flow as `XP.flows.<id>`.
- `tool/design/xp-preview.html` renders one card or frame from the `XpScreen` list, and `tool/design/shot.ps1`
  screenshots it (`tool/design/README.md`).

## Folders

| Folder | Holds |
|---|---|
| `cards/` | One K-card a file: its components and its specimens, and its rules beside it in `.rules.md` |
| `screens/` | One flow's frames on one platform a file |
| `flows/` | One flow's steps, labels and rows of frames a file |
| `system/` | The UI-kit's replicas, and the pieces several cards share |
| `data/` | Sample names, addresses and configs several files share, as plain `.js` |
| `art/` | The mascot's and the providers' artwork |

The files not cut yet stay at the folder's root under their old names: `base.jsx`, `system.jsx`, `kit-*.jsx`
(cards), `screens-*.jsx` (frames) and `flow-<id>.js` (steps). They move into the folders above one at a time.

## How files are named

- A card: `cards/K<n>-<slug>.jsx` — `cards/K34-tv-link.jsx`. A card too large for one file is cut by its parts,
  each named after the part: `cards/K33-tv-home-shelf.jsx`.
- A card's rules: the card's name with `.rules.md` — `cards/K34-tv-link.rules.md`; a second block of rules under
  the same card adds its part's name — `cards/K34-tv-link-typing.rules.md`.
- A flow's frames on one platform: `screens/<flow>-<slug>.jsx` — `screens/T-tv-link.jsx`.
- A flow's steps: `flows/flow-<id>.js` — `flows/flow-T.js`.
- A shared piece: `system/<platform>-<thing>.jsx`, sample data `data/<platform>-<thing>.js` — `system/tv-stage.jsx`,
  `data/tv-samples.js`.
- Every file opens with a line naming its ids and its title:
  `// K34 · Android TV, the device link and adding a config without a keyboard: …`.

A file over about 600 lines or 30 KB is cut further on the same principle. The whole rule is in
`docs/map/design.md`, *How the design files are cut*.

## A card's rules

The decisions and the options a card rejected are not JSX strings: they are Markdown beside the card, and the
page shows them under its specimens as before. The card reads them with `rulesFrom('cards/<file>.rules.md')`,
which takes:

```
# K34 · Android TV, the device link — the rules under the card      ← the title line, not shown
## Одна связь в обе стороны                                          ← a column's heading
- Первое правило колонки, одной строкой или в несколько,             ← an item
  продолженной строкой с отступом в два пробела.                     ← the item goes on
```

The rules are in Russian, as all the page's annotations; the product copy in the frames is English.

## Android TV

| File | Holds |
|---|---|
| `system/tv-stage.jsx` | K32–K36: the 960 × 540 canvas, its grid at `TV_SCALE`, the focus ring, the density (`TvDensity`, `useDensity`) |
| `data/tv-samples.js` | The TV's sample data: the shelf's providers, their countries, the user's own servers, a subscription, the link's address and code, the apps |
| `cards/K32-tv-shell.jsx` | K32, the shell and the focus language: the lead's head, a page, a screen and its band, the long name's marquee |
| `cards/K33-tv-home.jsx` | K33, Home: the hero, the page, the card's specimens |
| `cards/K33-tv-home-shelf.jsx` | K33: the providers' tiles, the shelf, its thumb, the folded strip |
| `cards/K33-tv-home-servers.jsx` | K33: the server row, Auto's row, the countries column, the list area |
| `cards/K33-tv-home-provider.jsx` | K33: the open provider's head and facts, its options, its Details |
| `cards/K34-tv-link.jsx` | K34, the device link and adding without a keyboard: the code, the ways to add, the typing overlay |
| `cards/K35-tv-settings.jsx` | K35, Settings and Info for a remote: the sections and their bodies, split tunnelling, the toast, About |
| `screens-tv-*.jsx` | The TV's frames, TV1–TV75 (not cut yet) |
| `flow-T.js` | Flow T's steps and rows of frames (not cut yet) |

The tablet (K36, `kit-tablet.jsx`, frames TB1–TB19) draws Home's TV parts at `touch` density.
