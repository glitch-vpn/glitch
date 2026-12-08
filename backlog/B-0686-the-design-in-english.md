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
