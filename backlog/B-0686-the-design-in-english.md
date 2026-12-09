# B-0686: The design pages in English, without the extension and the assembled pages

Domain: design, repo
Kind: debt
Weight: gets in the way
Found: 2026-12-08, the person (q138: «дизайн то у нас фул на русском, надо бы его поправить»)
Related: B-0684, B-0685

## What happens
The design pages' annotations, rules (`*.rules.md`), flow steps and frame titles are in Russian (`docs/map/design.md`,
*Where the design lives*), and so is much of the generated `docs/map/design-index.md`. Once the repository is public, a
reader or a contributor cannot read the drawing the code is held against, and an agent searching the index meets two
languages. `design/` also holds the browser extension's pages, a commercial product's screens, and the pages that
assembled every card in one sheet for Claude Design, which the start view and its views have replaced.

## What should happen
Before B-0684's rewrite:
- The extension's pages («Extension New», «Extension Old», «Extension Store Banners», «Extension Promo Video»,
  `promo-video.jsx`) and the files only they use are copied, with the shared files they need to render, into the
  extension's repository at `../chromext` (left uncommitted there, for the person), and removed from this tree. The
  rewrite then removes them from the history by path (B-0684, q138).
- The UI-kit joins the design's start and its views, with the search and the links by address, as the app's cards
  did: the views read the F cards from a registry as they read the K cards, and the design index and `probe_page.py`
  read the registries. Then both assembled pages go, «Cross-platform app.dc.html» («Cross-platform app, целиком», every
  card on one sheet) and «UI-kit - Design System.dc.html». The extension's copy in `../chromext` takes a snapshot of
  the UI-kit page as it is (the person, 2026-12-08). Weighed: right; otherwise the design keeps two structures, and the
  system's cards are the only ones a search or an address cannot reach. This comes before the translation, so nothing
  about to be deleted is translated.
- Everything on the pages is English: annotations, rules files, flow steps, frame titles, the index. `docs/map/design.md`'s
  rule that the pages are in Russian goes, and AGENTS.md's «The design project keeps its own rule» with it.
- Nothing on screen moves but the words: every frame is rendered before and after in dark and a light theme, and only
  text differs (`docs/map/design.md`, *How the design files are cut*).

## Notes
The translation is mechanical and large; it splits by folder (`cards/`, `screens/`, `flows/`, `ui-kit/`), one run each,
on a cheaper model, and the person reads the result in English from then on.

## Progress, 2026-12-09
Parts 1 and 2 are merged (`df93dbe7c`, `988369387`, with the placeholders of B-0684 in `88d0bcd98`).
- The extension's four pages, their scripts, covers, `support.js`, `glitch-art.js`, `glitch-icons.js`, `assets/` and a
  snapshot of the UI-kit page are copied into `../chromext/design/`, uncommitted there for the person. Every page there
  opened in headless Chrome with nothing missing; the snapshot's link to «Cross-platform app» goes nowhere there.
- `design/cross-platform/registry.json` and `design/ui-kit/registry.json` hold each card's id, label and scripts in
  load order; the token block is `design/tokens.css`; S1–S3 are card files; the start view has a «UI-kit» area (`#kit`)
  with search and links by address. Both assembled pages are gone. The index picks up K52's banner motion again.
- Renders before and after, card by card: the 51 K cards identical in dark and light neutral; the UI-kit in light 20 of
  23 identical (S3's captions follow the view's theme on purpose, S2's logo row is 4 px taller as glitch-art keeps its
  box, F8 differs between two renders of the base itself). The UI-kit in dark differed broadly: a second render showed
  the view still laying out frames below the first screen after the shooter read a card's place, so the capture is
  offset while the cards' content matches. Reading the views in dark by eye is left to the translation's renders.
- Found: B-0693 (the F19 generator and its card disagree).

Left: part 3, the translation, split by folder.

## Progress, 2026-12-09 (part 3)
The K cards (`91ff7d882`, `40365b28d`) and the UI-kit with its generators (`93dae7d90`, `f3c9a9c9f`) are English, each
rendered before and after in dark and light neutral with only words differing (Grok 4.7 high through Cursor, one run
per folder). The flows, views and READMEs are in work. The explorations and the design-system skill's quotes follow
after B-0684's move, in the new repository (the person, 2026-12-09).

Part 3, 2026-12-09: the flows, the screens, the data, the system pages, `design/views/`, the start view and the READMEs
in English (`6a88ba37c`…`1c5f78d08`), with `docs/map/design.md` and AGENTS.md no longer keeping a Russian rule for the
pages. Cyrillic left on purpose: frames that draw the Russian locale and their measurements. Left: `design/explorations/`
and the `glitch-design-system` skill's quotes, after the move.

## Done
The design is in English: the cards and the UI kit (parts 1–2), the flows, screens, data, system pages, views, start
view and READMEs (part 3), and the explorations with their gallery pictures and the `glitch-design-system` skill's
quotes (this pull request). Cyrillic is left only where a frame draws the Russian locale on purpose or measures a
Russian label. The rule that kept the pages in Russian is gone from `docs/map/design.md` and AGENTS.md.
