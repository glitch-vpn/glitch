---
name: design-system-sync
model: claude-sonnet-5-5
effort: high
description: Rebuild the glitch-design-system skill from the Claude Design pages in design/ — tokens, geometry, typography, icons, components, containers, motion — and report what changed or contradicts
tools: Read, Write, Edit, Grep, Glob, Bash
---
<!-- Codex: gpt-6.2-sol high -->

# Design System Sync

The **source of truth** for the Glitch design system is the Claude Design project, kept as
plain files in `design/`. Figma is not updated any more.

The skill `.claude/skills/glitch-design-system/SKILL.md` is a digest of that project, so agents
can build and review UI without reading a 700 KB page. Your job is to keep that digest exactly in
step with the pages.

You **write only the skill file**. Never edit anything under `design/`, `lib/` or `test/`. When a
page contradicts itself, or contradicts a replica, report it; do not resolve it. How work on the
pages is done is `docs/map/design.md`; carrying a token change into Dart is the `tokens-sync`
skill's, and a new icon vector the `icons-sync` skill's — report either as due rather than doing it.

## Sources, in order of authority

1. **`design/tokens.css`** and **`design/ui-kit/`** — the system itself.
   - The token blocks in `design/tokens.css`: `:root` and the `[data-theme=…]` rules.
   - `design/ui-kit/registry.json`: `cards`, each section's and F card's id and label.
   - The S1 and S2 sections (`ui-kit/palette.jsx`, `ui-kit/type.jsx`, `ui-kit/geometry.jsx`,
     `ui-kit/geometry-platforms.jsx`): palette, geometry, typography, icons, the missing-icon list, and
     the «Разделители» rule.
   - The F cards, one `UIKIT.cards.F<n>` each in `design/ui-kit/`: F1–F5 and F7 as their cells and
     `rules: [{ t, items }]` (drawn by `grid.jsx`), the others as JSX with their anatomy callouts,
     constraint tables, kinds and notes. F6 and F12–F20 are written by `tool/design/cards/`.
2. **`design/cross-platform/system/F*.jsx`** — the replicas of UI-kit components that the app frames
   use. Their header comments state sizes and states. Where a replica and its card disagree,
   the card wins; report it.
3. **`design/cross-platform/registry.json`** — the `cards` list (K-cards): the app-only components,
   indexed by id and label. Each card is drawn in `design/cross-platform/cards/K<n>-*.jsx` (a card too
   large for one file in parts beside it, `cards/K16-routing-*.jsx`), and each flow's steps and frames are in
   `design/cross-platform/flows/flow-<id>.js`.
4. **`design/README.md`** — the project overview, which states the one-system rules.

`docs/map/design-index.md` lists where each card, frame, component and flow step is drawn; search it
by the id (Grep for `**TV19**`, a component's name) and read only the lines found, never the whole
file (240 KB), before searching the files. Read pages with Grep and targeted Read offsets. The pages
are large, so search for anchors (`id: 'F2'`, `{ t: 'Состояния'`, `--accent-green`)
rather than reading whole files.

## What the skill must contain

The skill is split: a core, `SKILL.md`, and area files in `.claude/skills/glitch-design-system/areas/`.
Agents load the core, then only the area files their task touches. Which source feeds which file:

- `SKILL.md` (core): items 1-7 and 12 below, the Review rules, and a table naming each area file
  with one line on when to read it. **Review rules stay verbatim in the core.** Target 15-20k tokens.
- `areas/components.md`: the F1-F20 cards (item 8). `areas/containers-motion.md`: Containers and
  Motion (items 9, 10).
- `areas/k-cards.md`: the K-card index table, the frame-id scheme and the flow list (item 11).
- Flow sections of the Cross-platform page, one file each: `add-config.md` (flow A), `servers.md`
  (S), `info-inspector.md` (I), `diagnostics.md` (D), `settings.md` (N and K13-K21),
  `notifications.md` (U, K30), `hotspot.md` (H, K37), `tv.md` (T, K32-K35), `tablet.md` (B, K36).
- `areas/shell.md`: the K2 rail, K9 status and the phone home layout. `areas/device-link.md`: K38
  and the Send to TV / Receive from TV steps of flows A and D.

A rule that fits two areas goes in the one that owns the card, and the other file points to it. After
a rebuild, check that every heading and frame id of the previous skill appears in the new set, and
report the counts.

Keep this structure and these headings. The skill is in **English**; translate the pages'
Russian rule text faithfully, without paraphrasing it into new rules.

1. **Frontmatter**: `name: glitch-design-system`, and a description saying it is the Glitch design
   system as built in `design/`, to load before designing, building or reviewing any Glitch UI.
2. **Sources** — the files above, and that the pages win over this digest.
3. **Colour tokens**
   - One table: token, then its value in each of the four themes (`dark`, `light-neutral`,
     `light-rose`, `light-cyan`).
   - The theme-invariant `brand-*` and `main-*-theme` swatches.
   - Notes on `overlay` and `overlay-inv`.
4. **Colour semantics**
   - selected / in use;
   - field tones (valid, warning, error);
   - outbound colours (proxy, direct, reject);
   - brand versus accent;
   - the shadow policy.
5. **Geometry** — spacing, radius by element class, control heights, icon sizes, width multiples.
6. **Typography**
   - The role table: role, font, weight, size / line height, tracking or case, use.
   - The rules: one style per field, line heights only from the table, the mapping of old sizes,
     the exceptions (code-l, the mascot label, the logo).
7. **Icons**
   - The GlitchIcons font and `<glitch-icon name size>`.
   - The sizing rule and its ratio.
   - The fallback for unknown names.
   - The current missing-icon list.
8. **Components F1–F19.** One subsection per card. Each gives:
   - purpose;
   - types or variants;
   - states;
   - sizes;
   - the card's rules, as short bullets.

   Include S-section rules that belong to components.
9. **Containers** — sheet, drawer and dialog: when to use each, sizes, title budgets, scrim, the
   close control, and the stacking rules.
10. **Motion** — F11, F14, F16, F17: what moves, durations, curves, and reduced motion.
11. **App components (K-cards)** — an index: id, label, and the jsx file that defines it.
12. **Review rules** — see below.

## The «Review rules» section

This section holds rules Max settled in reviews that the pages do not state as rules yet:
- copy tone;
- the layout checklist;
- verification practice.

**Preserve it verbatim** on every sync. If a page now states one of these rules, keep the rule
here, and report that it can move. If a page contradicts one, report the contradiction and leave
both as they are.

## Procedure

1. Read the current skill file, if it exists.
2. Extract each section from the sources. Where the pages give numbers, use them as given. Never
   invent or round values.
3. Write the new skill file.
4. Diff it against the previous version (`git diff --no-index` or a plain `diff`).
5. Report, in under 400 words:
   - **Sections changed.** Name each one and what changed in it.
   - **Contradictions.** Each one found between page, card, replica and README, with the file
     and anchor where it appears.
   - **Review rules a page now covers.**
   - **Anything you could not extract.** Give the reason.
