<!-- ABOUT: The design domain: the design pages in design/ the screens are held against,
and how work on it is done and checked. The coordinator's alone. Its rules and traps, then its map. -->

# design

The coordinating session works this domain; agents read the `glitch-design-system` skill, its
digest, rather than the pages.

## Rules and traps

### Where the design lives

- The source of truth is `design/` in this repository: all work on the pages is done here (the person,
  2026-11-24). They began as the Claude Design project «Glitch Extension», which is no longer kept in
  step; nothing is carried back to it, and the pages need not stay loadable there. Figma is not updated
  any more: the old file `l5Kiis8finPGtgMJaxiqPw` is history, and nothing is built from it.
- `design/` holds every page and asset of the app's design, with a `README.md`; git tracks it. The browser
  extension's pages, its store banners and promo video live in the extension's repository, with a snapshot of
  the UI-kit they link to (the person, 2026-12-08). The pages are looked at locally,
  through `python -I tool/design/serve.py` (`tool/design/README.md`), which opens on `design/index.html`, the design's
  start (*The views a person looks at*, below).
- **One system.** The UI-kit (`design/ui-kit/`, the start view's «UI-kit» area) is the app's design system: it
  owns structure, sizes, type, icons and the colour tokens, in four themes. The app's design
  (`design/cross-platform/`) holds only what is unique to the app, and a shared
  component redrawn there is a bug. A variant the kit lacks is added to its card and to
  its replica in `design/cross-platform/system/F<n>-*.jsx` together.
- The pages' colours are CSS variables named as the `GlitchTheme` tokens, in one token block, `design/tokens.css`,
  which every page loads; which way the tokens flow: AGENTS.md, *One number lives in one place*. Icons on the pages are drawn from the app's own font
  (`design/glitch-icons.js`, built from `assets/icons_src/`).
- The pages are in English, like the rest of the repository. The product copy the
  app's frames draw is English, quoted from `lib/i18n/en.i18n.json`.

### The mascot

- **The mascot is always drawn with its mask** (the visor, F4), wherever it appears: a frame, a banner, a store
  image. The bare dog is not a form of it (the person, 2026-12-08).
- **In a brand image — the README banner, a link's preview — the mascot is idle with an empty visor**: no word, no
  loader. The app never draws the empty visor; a frame shows the visor's own states (the person, 2026-12-08).

### Status

- **Only approved and built ids bind the code** (B-0582, the person, 2026-11-26). Every card and frame can carry one
  status: `proposal` — drawn for the person to look at, binding nothing; `approved` — by the person, with the date
  and the card that records it; `built` — in the code, with its golden. An id with none is unmarked, and unmarked is
  never read as approved.
- **The coordinator sets `approved`**, when the person's answer is recorded on the id's card with the date, and in
  the same commit; a designer draws a new frame or card as `proposal` when a card asks for the person's review.
  Nothing is marked approved that a card does not record.
- **A frame that only carries an approved decision to another surface is not a question for the person.** The same
  look, the same word, nothing new decided — «Reconnecting» on every Home after Home with Play's — is marked
  approved by the coordinator, citing the approved frame it follows on the card, and the person is told in the
  report. The person is asked where something is decided: a new look, a new word, a trade between two ways (the
  person, 2026-12-02, on being asked to approve the obvious).
- The test that captures a frame records its golden. A linked golden marks the frame built in the view and index.
  See `design/cross-platform/README.md`, *Status* and *App goldens*.

### Reading the pages

- **The pages are read at their newest approved state, not at the branch's.** Whoever builds or reviews
  interface fetches, then reads them as `git show origin/main:design/<path>` (the index the same way), or in
  a detached worktree at `origin/main` that the coordinating session keeps refreshed. A frame's place in the
  index is `origin/main`'s, so look it up there too. A branch that draws the pages reads its own.
- **An approved frame that changed under a task is taken into it**, and the builder's report says which frame
  and what changed.
- **The assembled frame decides the container.** Before building a screen, check what holds it — a
  screen, a card that expands in place, a sheet, a drawer — against the assembled frame, and list its
  children so nothing prominent is dropped. A component shows what a piece looks like, not where it
  lives. Hand an agent the structure; never let it decide the container.
- **A card's rules outrank its specimens.** A component's card carries rules its variants cannot draw
  — sort orders, auto-dismiss times, colour bands. Where a drawn sample contradicts the card's rule,
  the rule wins and the difference is a question.
- **A question names the path and the breakage**: page › section or card › frame id › element, the
  measured values that conflict, and the one sentence saying what the code cannot do until it is
  answered. Never a menu of options, never a bare node id.
- The digest is the `glitch-design-system` skill. The `design-system-sync` agent rebuilds it from the
  pages and keeps its «Review rules» section verbatim; run it after any change to the kit. UI briefs
  point at the skill, not at the pages.

### Working on the pages

- **Look it up before drawing.** Before drawing anything, search `docs/map/design-index.md` by the id (Grep for `**TV19**`, or a
  component's name) and read only the lines found, never the whole file (240 KB): the file and
  line of every UI-kit card, and of every card, frame, component and flow step of the Cross-platform
  design, with the cards and frames that use each component. Reuse a component it lists rather than
  drawing a new one; a new component means its absence was checked there. The index is generated, never
  edited by hand: after any change to a design file, run `python -I tool/design/design_index.py` and
  commit the index.
- Work directly in `design/`, which git tracks: a change to the pages is committed like any other, and
  `git checkout` rolls a file back.
- The agent type that draws on the pages is `designer` (`.claude/agents/designer.md`).
- Two agents work on the pages in parallel in worktrees, as on code, split by file; the coordinator
  merges their branches (the `merge-parallel-work` skill). Agents have written CRLF into LF files: a
  conflict merges cleanly once line endings are normalised. Every headless render takes one machine-wide
  lock (`Local\xp-headless-chrome`, `tool/design/chrome.py`), so a second agent's shot or probe queues
  behind a first agent's full before-and-after render, which holds it for ten minutes or more a theme:
  such a wait is a queue, not a hang, and two full renders in parallel take as long as one after the other.
- The UI-kit's cards F6 and F12–F20 are written by `tool/design/cards/apply.py` into their files in
  `design/ui-kit/`: change the card's generator and run it, never the card's file, which the next run
  overwrites. A generated file's first line names its generator, in the words of `GENERATED_BY` in
  `tool/design/cards/jsx.py`; the design index reads that line to say which cards are generated.
- Visuals are JSX registered as `XP.specs.K<n>`, `XP.screens.<id>` and, in the UI-kit, `UIKIT.cards.F<n>` and
  `UIKIT.cards.S<n>` (the system's sections: palette, type with geometry and icons, the themes), and the views draw
  them. Each folder's `registry.json` is its list: `cards`, each card's id and label in order, and `scripts`, every
  script in the order it loads, as paths under `design/`. A UI-kit card's whole frame — its box, specimens and
  rules — is its file's. Each flow's steps, labels and rows of frames are in
  `design/cross-platform/flows/flow-<id>.js`, which registers it as `XP.flows.<id>`. A large flow's steps or rows
  are in parts beside it that load after it and add to it (`flow-N-steps-1-12.js`, `flow-T-link.js`).
- Every file a registry lists runs in a scope of its own, in the list's order: a name another file
  uses is published on `window`, and a new file goes into its registry's `scripts`, after what it
  needs. What several settings cards share is `system/settings-shared.jsx`, loaded before them; what the
  UI-kit's grid cards share is `UIKIT.grid`, from `ui-kit/grid.jsx`.
- Pages render for a check straight from disk: headless Chrome with `--allow-file-access-from-files`
  and a `file://` address, no server. `--virtual-time-budget` does not step compositor animations
  (opacity), so a looping demo can show a state it never reaches: check motion with paused
  negative-delay frames, or a real-time `Page.captureScreenshot` over CDP. The Playwright MCP refuses
  `file://`. A preview that renders one spec or screen reaches `design/` through a `<base href>` and
  lives outside it; parallel runs of Chrome are serialised. The tools for this are in `tool/design/`,
  each with its command line in `tool/design/README.md`.
- A frame is reviewed as the skill's «Review rules», *Verification*, says.

### How the design files are cut

The Cross-platform design's files are cut so a person or an agent opens the one file a task touches and finds
their way from there (the person, 2026-11-25).

- **One file holds one thing with one name**: a K-card — its components and its specimens —, a flow's frames on
  one platform, a flow's steps, or the UI-kit's replicas, which stay apart from the app's cards. The name says
  which: `cards/K34-tv-link.jsx`, `screens/T-tv-link.jsx`, `flows/flow-T.js`.
- **Folders by kind**, under `design/cross-platform/`: `cards/` the K-cards, `screens/` the frames, `flows/` the
  flows' steps, `system/` the kit's replicas and the pieces several cards share (`system/tv-stage.jsx`), `data/`
  the sample names, addresses and configs several files share, as plain `.js` (`data/tv-samples.js`).
- **Rules apart from drawing.** A card's decisions and the options it rejected — the columns its `SpecRules`
  shows — are not JSX strings: they live in `<file>.rules.md` beside the card, and the page still shows them under
  it, read by `rulesFrom()` in `base.jsx`. The format is that function's: a `# ` title line, `## ` a column, `- `
  an item, a line indented by two spaces continuing the item. A text the page cannot read as Markdown goes into a
  `.js` of text beside its file.
- **A size limit**: a file over about 600 lines or 30 KB is cut further on the same principle — K33 is the page
  and its specimens (`K33-tv-home.jsx`) beside the shelf, the servers and the open provider (`K33-tv-home-shelf.jsx`,
  `-servers.jsx`, `-provider.jsx`).
- **Navigation.** `design/cross-platform/README.md` names what lives where, how the views load the files and how
  files are named. Each script's first line names its area, ids and title. The generated index points at the files.
- **Cutting changes nothing on screen.** Every frame and card a cut file draws is rendered before and after, in
  dark and a light theme, and the two match pixel for pixel; `probe_page.py` stays clean; the index is
  regenerated in the same commit.
- **Renders are compared in RGB**, with `tool/design/compare.py` and a second render of the base to mask the
  mascot's art: on RGBA, Pillow's `getbbox()` reads the alpha channel alone and calls opaque renders of any colour equal.
- The UI-kit's replicas are one file per kit card, `system/F<n>-<slug>.jsx`, named as the kit's own file in
  `design/ui-kit/` (`system/F3-toggles.jsx`); the containers F6, F12 and F13, which share a heading and a fade, are one.
- `base.jsx` (the `XP` registry) and `registry.json` (the cards and scripts) stay at the folder's root; every other file is in a folder above.

### The views a person looks at

The rendered design is cut for the person looking at it as the files are for their readers (the person, 2026-11-25):
one view per area, a start view listing the areas, and in every view a side menu, a search and links by address.

- **One page with views, not a file per view.** `design/index.html` switches by `location.hash`, which carries a plain
  name: an area (`#tv`), or any card's, frame's or section's id (`#TV19`), which opens the view that holds it. Chosen
  over an HTML file per area because one address scheme then reaches every frame from anywhere — a search result in
  another area, a link pasted from a review — and the search spans all areas; a view still runs only its own files,
  since moving to another area reloads the page. Rejected: a file per area, whose links would have to know the file
  and whose token block and loader would be copied into each.
- **Nothing written twice.** The views take the token block from `design/tokens.css`, the cards' labels from the
  registries (`cross-platform/registry.json`, `ui-kit/registry.json`) and the flows from `flows/`, and draw cards and
  frames through `XpSpec`, `XpScreen` and the kit's `UiKitCard`. `design/views/areas.js` describes each area and
  picks its flow rows; the UI-kit's area (`kit`) draws the kit's registry, its sections S1–S3 and its cards F1–F20, in
  two groups. The index generator discovers each app area's cards and script dependencies in `design/cross-platform/`
  and writes `design/views/index.json`, breaking ties between independent files by the app registry's order. How
  the next area gets one: `design/cross-platform/README.md`, *Looking at it*.
- **No page assembles every card.** The pages that drew every card on one sheet for Claude Design — «Cross-platform
  app» and «UI-kit - Design System» — are gone (B-0686): the views reach every card and frame by address, and the
  tools render and probe the views. Rejected: keeping them beside the views, which kept two structures and left the
  system's cards the only ones a search or an address could not reach.
- **The menu speaks the design's language**: the kit's replicas (F2 search, F18 item height, list row fills, F1, K14
  swatches and segmented control, the settings' chip for the status) on the theme's tokens, the canvas `surface2`, the menu `surface`. Rejected: a
  beige canvas, which stays light in every theme and is none of the tokens. A UI-kit card's caption that stood on
  that canvas (S3's theme names) takes `muted-fg` in the view's theme.
- **A frame renders as alone**: in a sample compared pixel for pixel with `xp-preview.html` through `shot.ps1`, the
  frames differ only in the anti-aliasing of a few rounded corners (at most 8 of 255) and in what moves — the glitching
  wordmark and mascot, a loader. A card's height is rounded up to a whole pixel, so the cards and frames below it
  stand on whole pixels too.
- The view scrolls in its own pane beside the menu, not the window: the Playwright MCP's browser runs at the screen's
  fractional scale (1.1 here), and its screenshot of a scrolled window lands offset by a tenth of the scroll — blank
  far down a long page.

## Map

### Where it is

- `design/README.md` — what the copy holds and the one-system rules.
- `design/index.html` and `design/views/` — the start view and the area's views. `areas.js` describes the areas
  and picks their rows. The generated `index.json` lists their scripts and frame goldens.
- `design/tokens.css` — the token block, the colours in four themes and the geometry, and the keyframes; every page
  loads it, and `tool/design/cards/apply.py` writes its `ct-` keyframes.
- `design/ui-kit/` — the system: `registry.json` with the cards' ids, labels and scripts; S1 palette
  (`palette.jsx`), S2 type, geometry and icons (`type.jsx`, `geometry.jsx`, `geometry-platforms.jsx`), S3 one screen
  in four themes (`themes.jsx`); each F card in a file of its own, on `base.jsx`: F1–F5 and F7 as cells `grid.jsx`
  draws, F8–F11 written by hand, F6 and F12–F20 built by `tool/design/cards/` (`apply.py`).
- `design/cross-platform/` — the app: `registry.json` with the K-cards' ids, labels and every script, `base.jsx`, the kit's replicas in
  `system/F1-buttons.jsx` to `system/F8-notifications.jsx`, the shell's cards in `cards/K1-window-header.jsx` to `cards/K5-advanced-table.jsx` on
  `system/shell-layout.jsx`, adding's in `cards/K6-supported-formats.jsx` and `cards/K7-add-stepper.jsx`, the servers' in
  `cards/K8-ping-protocol.jsx` to `cards/K12-servers-table.jsx` and `cards/K29-share-server.jsx` on
  `system/servers-shared.jsx` and `data/servers-samples.js`, and the settings' in
  `cards/K13-settings-page.jsx` to `cards/K21-phone-routing.jsx`, K14–K16 with parts beside them, on
  `system/settings-shared.jsx` and `data/settings-samples.js`; Android TV's cards in `cards/K32-tv-shell.jsx` to `cards/K35-tv-settings.jsx` on
  `system/tv-stage.jsx` and `data/tv-samples.js`; connection info's in `cards/K22-connection-info.jsx` to
  `cards/K31-record-share.jsx` on `system/info-shared.jsx`, diagnostics' in `cards/K26-diagnostics-provider.jsx` to
  `cards/K28-diagnostics-result.jsx` on `system/diagnostics-wizard.jsx`, the device link's in
  `cards/K38-device-link.jsx`, the notification centre's in `cards/K30-notifications.jsx`, the Wi-Fi hotspot's in
  `cards/K37-hotspot-page.jsx` and `cards/K37-hotspot.jsx`; and the tablet's in `cards/K36-tablet.jsx` with its
  stage and pages beside it (K36); the frames in `screens/`; each flow's text in `flows/flow-<id>.js` and its parts. What lives where, and
  how the views load it: `design/cross-platform/README.md`. Android TV (flow T,
  frames `TV*`, K32–K35) is those files and `screens/T-tv-*.jsx`: a TV stage is the desktop scope of the tokens at
  1.25 on a 960 × 540 dp canvas, so the other cards' components stand on it as they are.
- `design/glitch-icons.js`, `design/glitch-art.js` — the icon font and the mascot on the pages.
- `design/logo-stills.html` — Reduce motion's still wordmark picker (K40): a grid of readable frames of the logo's
  glitch and a scrubber over every step, with the numbers of the chosen step.
- `docs/map/design-index.md` — where each card, frame, component and flow step is drawn, written by
  `tool/design/design_index.py`; search it by id, never read it whole.
- `.claude/skills/glitch-design-system/SKILL.md`, `.claude/agents/design-system-sync.md`.
- `tool/design/` — the screenshot and probe tools and the UI-kit card generator; `tool/design/README.md`
  says what each does and how to run it.
