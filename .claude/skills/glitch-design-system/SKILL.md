---
name: glitch-design-system
description: The Glitch design system as built in design/ (Claude Design) — tokens, geometry, typography, icons, components F1–F20, containers, motion, the app's K-cards and their exports, copy and layout rules. Load before designing, building or reviewing any Glitch UI.
---

# Glitch design system

One system for the extension and the app (Android, Windows). The extension's screens are on
`design/Extension New.dc.html`, the app's on `design/Cross-platform app.dc.html`; both use the UI-kit
as is. Figma is no longer updated.

## Sources

In order of authority:

1. `design/UI-kit - Design System.dc.html` and `design/ui-kit/` — the system: token blocks and keyframes
   in the page's `<style>`, `renderVals()` (`kit`, the F cards' ids and labels; `palette`, `types`,
   `typeNotes`, `iconSet`), S1 palette, S2 typography / geometry / icons, S3 one screen in four themes;
   each F card is drawn by its file in `design/ui-kit/` (listed under «Components F1–F20»).
2. `design/cross-platform/system.jsx` — replicas of the UI-kit components the app frames use (F1
   buttons, link and loader, F2 fields with `breakAtTokens`, F3 toggler and checkbox, F4 connect-btn, F5 bottom navigation,
   select-server-btn and the content warning, F6 sheet, F8 toast, F12 drawer, F13 dialog, F18 menu, F19
   settings group, F20 camera view, and the K8 ping).
   Where a replica and its card disagree, the card wins.
   The file and line of every replica, card, frame and flow step: `docs/map/design-index.md`.
3. `design/Cross-platform app.dc.html` — the app-only components (K-cards) and the flows.
4. `design/README.md` — project overview and the one-system rules.

Every path in this file is relative to the repository root.

**The pages win over this digest.** If this file and a page disagree, follow the page and re-sync.

## Colour tokens

`GlitchTheme` names, four themes. Roles and layout are the same in every theme; only values change.
The page writes colours as `rgb()`; the hex below is the same value. All three pages carry identical
colour token blocks.

| token | dark | light-neutral | light-rose | light-cyan | use |
|---|---|---|---|---|---|
| `bg` | `#000000` | `#ffffff` | `#fffafa` | `#f9fcfe` | popup background, primary button, text on accent |
| `surface` | `#1c1c1c` | `#f7f7f7` | `#faf1f1` | `#eef4f6` | top-bar, cards, sheets, toasts |
| `surface2` | `#212121` | `#ececec` | `#f0e4e3` | `#dfe8eb` | icon-btn, search, hover |
| `surface3` | `#2d2d2d` | `#dedede` | `#e3d3d2` | `#cddade` | card rings, dividers |
| `border` | `#3a3a3a` | `#cfcfcf` | `#d2bfbe` | `#b7c7cc` | rings, toggler off, dog outline |
| `divider` | `#818181` | `#9a9a9a` | `#9c8686` | `#7c8e94` | tertiary text, handle |
| `fg` | `#fefef1` | `#1c1c1c` | `#1c1212` | `#0b171b` | main text, icons |
| `strong-muted` | `#d5d5c9` | `#3d3d3d` | `#433535` | `#2e3c40` | location, secondary text, mascot label |
| `muted-fg` | `#b4b2ab` | `#6b6b6b` | `#736160` | `#56686e` | captions, statuses, disabled text |
| `accent-blue` | `#27c8f7` | `#1f9cea` | `#1f9cea` | `#1f9cea` | active tab, focus, links, aberration |
| `accent-green` | `#54fb43` | `#36b366` | `#36b366` | `#36b366` | connected, selected card, success, aberration |
| `accent-yellow` | `#ffc43d` | `#edb935` | `#edb935` | `#c98300` | warning, connecting, toasts |
| `accent-pink` | `#f941a4` | `#c81e6f` | `#cf0360` | `#cf0360` | error, sign-out, aberration |
| `danger` | `#d12e6f` | `#b81e5a` | `#bd0052` | `#bd0052` | danger hover, high ping, visor frame on error |
| `accent-bg-blue` | `#2c3035` | `#d1f3ff` | `#d1f3ff` | `#d1f3ff` | info fill, idle mascot |
| `accent-bg-green` | `#2e352c` | `#dbf5db` | `#dbf5db` | `#dbf5db` | success and selected-card fill, connected lens |
| `accent-bg-yellow` | `#32322d` | `#f8f3e8` | `#f8f3e8` | `#f8f3e8` | connecting mascot |
| `accent-bg-pink` | `#352c34` | `#ffe1e9` | `#ffe1e9` | `#ffe1e9` | error fill, error mascot |
| `mascot-active` | `#fefef1` | `#f7f7f7` | `#faf1f1` | `#eef4f6` | mascot active — not used in F4 |
| `mascot-inactive` | `#2d2d2d` | `#cfcfcf` | `#d2bfbe` | `#b7c7cc` | mascot inactive — not used in F4 |
| `overlay` | `rgba(8,8,8,0.5)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | scrim of sheets, drawers and dialogs: darkens in every theme |
| `overlay-inv` | `rgba(60,60,60,0.25)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | `rgba(8,8,8,0.35)` | shadows: bottom navigation, toasts |

Theme-invariant (`:root`):

- `brand-blue` `#27c8f7`, `brand-green` `#54fb43`, `brand-pink` `#f941a4`, `brand-gold` `#ffc43d` —
  logo, visor frame, mascot loader, toggler.
- The theme picker's swatches, constants: `main-dark-theme` `#2d2d2d`, `main-light-theme` `#dedede`,
  `main-rose-theme` `#e3d3d2` (Light Rose), `main-cyan-theme` `#cddade` (Light Cyan). K14's four theme
  swatches use them.

Derived variables are declared per `[data-theme]` beside the tokens, on the UI-kit, Cross-platform and
Extension New pages. They derive from tokens and are not tokens themselves. The connected mascot (F4)
takes its dog from three of them; the danger button's text and the share QR code have one pair each:

| variable | dark | light-neutral, light-rose, light-cyan | use |
|---|---|---|---|
| `--mascot-connected-fill` | `transparent` | `accent-bg-green` | F4 connected lens |
| `--mascot-connected-ring` | `transparent` | `accent-green` | F4 connected ring |
| `--mascot-connected-art` | `fg` | `accent-bg-green` | F4 connected dog |
| `--on-danger` | `fg` | `bg` | text on a `danger` fill (F1 danger hover and pressed): light in every theme — black on red does not read in any |
| `--qr-paper` | `fg` | `bg` | the K29 QR code's backing |
| `--qr-ink` | `bg` | `fg` | the K29 QR code's modules: dark on light in every theme |

**Overlay.** In the three light themes `overlay` is `rgba(8,8,8,0.35)`, deliberately not Figma's white
veil (`#ffffff59` and its neighbours): that lightens the page, and a scrim must darken, as in dark.
The system's value is canonical; Figma is no longer updated. `overlay` darkens in every theme.
`overlay-inv` is a shadow colour, not a scrim.

## Colour semantics

- **Selected / in use** — green in both products: `accent-bg-green` fill, 1px `accent-green` ring,
  trailing `check` in `accent-green` (F5, K10–K12 `PICKED`). The theme option in use has an
  `accent-green` ring. Premium without access: 0.5 and `lock` in `accent-yellow`. In the app's settings
  the selected is green everywhere, and an outbound choice takes its outbound's colour (Cross-platform,
  Settings flow note). A selected segment of a choice that is not an outbound (mode, engine, domain
  strategy) is `accent-bg-green` with its label in `accent-green` (K14).
- **Active navigation** — `accent-blue` pill, icon and label in `bg` (F5, F17).
- **Focus** — 2px `accent-blue` outline, offset 2, keyboard only.
- **Field tones** (F2, F15) — the ring carries the tone: valid `accent-green`, warning `accent-yellow`,
  error `danger`; the message under the field takes the same colour. A message with no tone (the
  rename counter, help) is `divider`. Focused ring `accent-blue`, default `strong-muted`, hover `fg`.
  Only config and code turn green when filled; app-input and rename keep `strong-muted`. Search has no
  warning and no error.
- **Messages** (F5, F8) — a warning in the content is `accent-bg-yellow` with its ring and text in
  `accent-yellow`. A note in the content is plain body text in `muted-fg`, with no fill, ring or icon.
  A copy is confirmed by the button itself (F1 «copied», `check` in `accent-green`),
  with no toast. Every other message is an F8 toast of one of three kinds: success `accent-green`,
  warning `accent-yellow`, error `danger`.
- **Ping** (F5, K8) — `code-s`, the number in its level colour, `ms` in `muted-fg`: up to 150
  `accent-green`, up to 500 `accent-yellow`, above and `n/a` `danger`.
- **Protocol** (K8) — `code-s`, protocol in its colour, one space, transport in `muted-fg`, the colour
  by transport family: TLS-based (vless, vmess, trojan, anytls) `accent-blue`, QUIC-based (hysteria2,
  tuic) `accent-green`, WireGuard-based (wg, awg) `accent-yellow`, ss `strong-muted`.
- **Provider meta** (K10) — the most urgent fact: traffic ended `danger`; expiry under 4 days
  `danger`, under 7 days `accent-yellow`; traffic at 70–100 % `accent-yellow`; otherwise `muted-fg`.
- **Outbounds** (K16 `OUTBOUND`) — proxy `accent-green` / `accent-bg-green`, direct `accent-blue` /
  `accent-bg-blue`, reject `accent-pink` / `accent-bg-pink`. Selected segment: accent fill, text `bg`;
  unselected: accent-bg tint, text `fg`; a table writes the outcome in the accent.
- **Brand versus accent.** `brand-*` does not depend on the theme: logo, mascot visor frame, mascot
  loader, toggler. `accent-*` adapts to the theme: button aberration, visor hairline, focus, statuses.
  The visor uses both (F4).
- **Shadow policy.** Only the navigation pill (`0 10px 14px 0 overlay-inv` plus its ring) and toasts
  (`0 8px 20px overlay-inv`) cast a shadow. Sheet, drawer, dialog, banner and menu have none — the ring
  is enough. The primary button's aberration and the secondary hover outline are zero-blur shadows, not
  depth. No blur anywhere — not in scrims, not in containers (blur is CPU-expensive).

## Geometry

Every padding, gap, margin, radius, control height, icon size and fixed width comes only from these
scales. Identical elements take identical values on all three pages.

**Spacing** (padding, gap, margin, offsets)

| px | token | use |
|---|---|---|
| 4 | `--spacing-2xs` | gap in a chip and a chip row, badge |
| 8 | `--spacing-xs` | icon ↔ text in a button and row, between list rows |
| 12 | `--spacing-sm` | row padding; card padding — popup and phone; gap in a card and inside a container |
| 16 | `--spacing-md` | card padding — desktop; sheet and popup padding, screen edges, dialog gap |
| 24 | `--spacing-lg` | dialog and banner padding, between groups and sections |
| 32 | `--spacing-xl` | between large blocks |
| 48 | `--spacing-2xl` | large empty states |

Off-scale values go to the nearest step: 6 → 4 or 8, 10 → 8 or 12, 14 → 12 or 16, 18 and 20 → 16 or
24, 22 → 24. Choose by context; identical elements always on one step.

**Radius** by element class

| px | class | elements |
|---|---|---|
| 4 | xs | badges, chips, checkbox, small tags |
| 8 | control | buttons, fields, search (every size), icon-btn, segment and mode items, tabs and rail items, theme switch; on the desktop also cards and F19 groups |
| 12 | card | cards and F19 groups on the phone and in the popup (8 on the desktop: `--round-card`), list rows, menus, panels inside a container |
| 16 | dialog | dialog card, desktop window frame |
| 24 | sheet | sheet top corners |
| full | pill | bottom-nav pill and its active item, toggler track and knob, dots |

The Cross-platform page's `:root` names the scale by class: `--round-xs` 4, `--round-control` 8,
`--round-card` 12, `--round-dialog` 16, `--round-sheet` 24, `--round-pill` 999px. The UI-kit and
Extension New pages declare the same `--round-*` and `--spacing-*`, and the per-platform metrics below.

**Control heights.** The phone and the popup keep 40 controls and 48 touch targets; the desktop stands
on a 32 grid.

| px | class | elements |
|---|---|---|
| 24 | inline | text buttons in a row, chips; desktop F1 compact; icon-btn inside a table row or a field |
| 32 | compact | desktop: F1 buttons, search, select, tab; phone: icon-btn, F1 compact, compact search, segments; single-line F2 fields everywhere |
| 40 | control | phone and popup: every F1 button including secondary-icon, search, select; desktop: window header, tab strip, rail item |
| 48 | header | drawer header, popup top-bar; the phone icon-btn's hit area |
| 56 | bar | navigation pill, cards with a caption, the rail's width |

**Per platform** — tokens in the pages' token block: `:root` holds the phone's and the popup's value,
and `[data-platform="desktop"]` overrides it. A desktop frame (`XpScreen` from its id: the second letter
S or P), `WinHeader`, `Rail`, `RightDrawer`, the desktop `Dialog` and `Stage platform="desktop"` open
the desktop scope, so a replica sized by a token takes the right value wherever it is drawn.

| token | phone, popup | desktop | use |
|---|---|---|---|
| `--control` | 40 | 32 | F1 primary, secondary, danger, secondary-icon; select |
| `--control-compact` | 32 | 24 | F1 compact |
| `--control-pad`, `--control-pad-compact` | 16, 12 | 12, 8 | F1 side padding |
| `--icon-btn` | 32 | 28 | ghost icon-btn; `--icon-btn-hit` 48 on the phone |
| `--icon-btn-dense` | 24 | 24 | icon-btn inside a table row or a field |
| `--icon-btn-tonal` | 32 | 32 | tonal icon-btn |
| `--search`, `--search-compact` | 40, 32 | 32, 32 | F2 search |
| `--segment` | 32 | 28 | K14 segmented |
| `--round-card` | 12 | 8 | card, F19 group, select-server-btn |
| `--win-header` | — | 40 | window header |
| `--tab-strip`, `--tab` | — | 40, 32 | desktop tab strip and tab |
| `--rail`, `--rail-item` | — | 56, 40 | rail and its item |

**Icons** — 12 meta (inline beside body-s and code-s), 16 default (inside controls and rows), 24 nav
(rail, bottom navigation, phone top-bar), 32 state (empty, error). Nothing at 8, 14, 18 or 20.

**Widths and lines**

- Fixed widths are multiples of 4: popup 360, phone 390 (device), sheet panel at most 500, desktop
  dialog 400, drawer 536.
- Frames: desktop simple 900×730, desktop advanced 1180×730 (mode chosen in Settings, «Standard /
  Advanced»), mobile 390×844, extension popup 360×600. Desktop window header 40, rail 56.
- Stroke: 1px for every ring, frame and divider. Focus: 2px `accent-blue` ring, offset 2. Type sizes
  are not set from these scales — they are in Typography.

## Typography

Three families: Tektur, Fira Sans, JetBrains Mono. One scale for both products.

| role | font | weight | size / line | tracking, case | use |
|---|---|---|---|---|---|
| `display` | Tektur | 500 | 20/28 | — | screen title |
| `headline` | Tektur | 400 | 20/28 | — | empty-state title, large section title |
| `title` | Tektur | 400 | 16/24 | — | container title (sheet, drawer, dialog), card and top-bar title; location under the mascot |
| `label` | Tektur | 500 | 14/20 | — | buttons, tabs, a section card's title |
| `row-title` | Fira Sans | 500 | 14/20 | — | the title of a row: F19 group rows, list rows, setting rows (`T.rowTitle`) |
| `label-s` | Tektur | 500 | 12/16 | — | statuses, small segment, compact Tektur chips, active-tab label |
| `overline` | Tektur | 500 | 12/16 | +8 %, caps | section captions, table headers, chip-group captions |
| `body` | Fira Sans | 400 | 14/20 | — | default text, text in fields |
| `body-s` | Fira Sans | 400 | 12/16 | — | captions, meta, hints, help and error under a field |
| `code` | JetBrains Mono | 400 | 14/20 | +3 % | configs, links, codes, code and config fields |
| `code-s` | JetBrains Mono | 400 | 12/16 | — | ping, chips, inline values, timers |
| `micro` | Fira Sans | 500 | 10/12 | — | badges only |
| `code-l` | JetBrains Mono | 500 | 20/28 | — | exception: only the digits of the code field (F15) — a unique field type; a digit needs its own 16 × 28 cell |
| logo | `glitch-art` | — | own face | — | the logo only: popup top-bar, window header |
| mascot | JetBrains Mono | 500 | 24·D/217, line 24 | −2 %, caps | the visor label; D is the dog's width: 18.6 at 168, 24 at 217, 16.8 at 151.9 (F4) |

Rules:

- **Old sizes map to roles.** 24 → display (20/28). 22 and 20 → headline. 18 → title, or headline if it is a
  real heading. Tektur: 16 and 15 → title; 14 → label, 14 in caps → overline; 12 → label-s; 11 and
  10.5 in caps → overline. Fira Sans: 13 and 14 → body; 12 → body-s; 11 and 10 → body-s, in badges →
  micro. JetBrains Mono: 14 → code; 12, 11 and 10 → code-s.
- **Line heights only from the table.** The one exception in the scale is code-l, the F15 digits. An
  own face outside the scale belongs only to the logo and the mascot label.
- **One style per field** — placeholder and value in one style: a field never has two sizes.
  app-input, search, rename — body 14/20, Fira Sans; search is no longer in Tektur 12. code and config
  — code 14/20, JetBrains Mono, placeholder included: «Paste config or subscription link» is
  monospace. The message under a field is body-s, one line in the reserved 16 line; no status is
  written inside the field. A multiline config grows by 20px lines, up to 6. Details in F2.
- **Weights.** 400 — all default text: headline, title, body, code. 500 — interactive, status and
  the screen title: display, label, label-s, overline, row-title, micro; and code-l in the code field.
  The scale has no 600.
- **Families.** Tektur stays on buttons, tabs and titles; a row's title is Fira Sans (row-title).
- **Caps** only in overline and the mascot label; emphasis by colour, not weight.
- **Minimum** 12px; 10 only for micro in badges. Text contrast 4.5:1 (WCAG 2.2); click target from
  24×24 — on the phone 48 (icon-btn 32 with a 48 hit area, buttons 40), on the desktop 28 and 32.
- **Wrapping.** Sheet, drawer and dialog titles wrap to at most 2 lines and are never truncated (budgets
  in F6, F12, F13). Server, country, device and model names — one line, ellipsis (F7). The location
  under the mascot — up to 2 lines. Message and sheet texts wrap freely. Numbers and codes are
  monospace and do not wrap. A value the user types or checks by eye (URL, link, address, rule, key)
  wraps at a token's edge and is never cut or ellipsised (F2, «Width and wrap»).
- **Separators** (S2 «Разделители»). No separator glyphs in product UI: no «•», «·», «|» or « — »
  between data. Different data take different slots: ping in its own column or slot, traffic as a bar
  and its value, status as a colour or one phrase. Parts of one value differ by colour or weight, with
  a plain space or gap: «vless xhttp». A phrase is written in words: «Search by name, protocol or
  country», «Least ping across all providers».

## Icons

- **GlitchIcons**, the app's own font built from the icon vectors, 117 glyphs. The pages load their
  copy, `design/assets/fonts/glitch-icons/GlitchIcons.otf`; the app ships
  `assets/fonts/glitch_icons/GlitchIcons.otf`, built from `assets/icons_src/` (`icons-sync`). Every
  icon on a page is `<glitch-icon name size>` from `design/glitch-icons.js`; in the app jsx,
  `Icon({ name, size, color })` from `design/cross-platform/base.jsx`. The name is the vector file's
  name in snake_case.
- **Sizing.** `size` is the length of the artwork's longest side, as the design measures it: a 16 icon
  is exactly 16 on its longest side. The font fits that side into part of its em box, so the glyph is
  set at `size × 240/169` — the app's `GlitchMetrics.iconEmScale`. The element's box is size × size,
  glyph centred. Icons are therefore larger than they were with Material Symbols — intended. Sizes
  only 12 / 16 / 24 / 32.
- **Fallback.** A name the set lacks is drawn by Material Symbols Rounded (FILL 1, at `size`) and the
  element gets `data-missing`: the gap shows on the page without breaking it. Such a name is a vector
  still to draw.
- **The set** is `GLYPHS` in `design/glitch-icons.js` (also the page's `iconSet`, the S2 grid «117
  глифов»); check a name there before using it.
- **Missing from the set:** nothing today. Every icon name the UI-kit, Extension New and
  Cross-platform use is in the set, and S2 no longer has a missing-icon list.

## Components F1–F20

Every component shows all types and states (calm, hover, pressed, loading, disabled) plus focus for the
keyboard. Replicas live in `design/cross-platform/system.jsx` (named after each subsection).

Each card is `UIKIT.cards.F<n>` in a file of its own in `design/ui-kit/`; F1–F5 and F7 are cells that
`grid.jsx` draws. `docs/map/design-index.md`, «UI-kit cards», gives each card's file and line and the
generator in `tool/design/cards/` that writes F6 and F12–F20.

### F1 — Buttons (6 types × 6 states, «copied», compact size)

Replicas: `BtnPrimary`, `BtnDanger` (each `{ label, icon, state, block, size }`, size `regular` or
`compact`), `BtnSecondary({ label, icon, state, block, size, copied })`,
`BtnSecondaryIcon({ icon, state, copied })`, `IconBtn({ icon, state, copied, tonal, dense })`,
`BtnLink({ label, icon, external, state })`, `Loader`. `copied` draws the calm look with `check` in
`accent-green` in place of the icon; a label stays.

The card's columns: calm, hover, pressed, focus, loading, disabled, «скопировано» (copied); the copied
cell is drawn only for the icon-btns, secondary-icon and secondary · compact. Under the phone's rows the
card draws the desktop's: primary, secondary and danger 32, secondary-icon 32, compact 24, icon-btn 28
and 24.

| type | size | calm | hover | pressed |
|---|---|---|---|---|
| primary | 40 × content (desktop 32) | `bg`, aberration 3 | `surface2`, aberration 5 | `bg`, aberration 1 |
| secondary | 40 × content (desktop 32) | transparent, 1px `border` ring | `surface`, 4-colour 1px outline | `surface2`, text `muted-fg` |
| secondary-icon | 40 × 40 (desktop 32 × 32) | as secondary, icon only | as secondary | as secondary |
| danger | 40 × content (desktop 32) | `surface`, 1px `accent-pink` outer ring, text `accent-pink` | `danger` fill and ring, text `on-danger` | `danger` fill, inset 2px ring in `bg`, text `on-danger` |
| icon-btn (ghost) | 32 × 32, hit area 48 (desktop 28; in a table row or a field 24) | transparent, no ring | `surface2` | `surface3` |
| icon-btn · tonal | 32 × 32 | `surface2`, no ring | `surface3` | `border` |
| link | 24 tall | body-s underlined (offset 3), `accent-blue`; external: `arrow_outward` 12, gap 4 | `fg` | `muted-fg` |
| link · icon | 24 tall | as link, a 16 icon before the text, gap 4, no arrow | `fg` | `muted-fg` |
| primary, secondary, danger · compact | 32 × content (desktop 24) | as the type, padding 0 12 (desktop 0 8), text label-s | as the type | as the type |

- Text on a `danger` fill is `--on-danger` (see Colour tokens), never `fg` or `strong-muted` by hand.
- Aberration N: `N N 0 0 accent-green, 0 −N 0 0 accent-blue, −N 0 0 0 accent-pink`, zero blur.
  Secondary hover outline: `1px 0 accent-pink, −1px 0 accent-green, 0 1px accent-blue, 0 −1px
  accent-yellow`.
- **When:** primary — the one main action on a screen: connect, activate the trial, accept the terms;
  aberration shadow 3px in accent-green / accent-blue / accent-pink. secondary — the lesser ones: «I
  saved the code», «Copy all», «Cancel». secondary-icon (40, on the desktop 32) — an icon button next to a button of the
  same height (QR next to Paste in the app). In the app's sheets (F6) and drawers (F12) the action is a
  full-width secondary (Add, Done); there is no «large» variant. danger — the irreversible: sign out,
  remove a device; only inside a confirmation dialog (F13). icon-btn — copy, show code, menu, close.
- **icon-btn is ghost by default:** no fill until hover or press, never a ring; the focus ring only.
  Every header action — WinHeader, MobileHeader, ScreenHeader, the ← and × of F6 and F12 — is ghost.
  **tonal** (a `surface2` plate, no ring, 32) only for a control floating over content or imagery (the
  banner ×) or a single standalone action. A ring belongs to text buttons only.
- **icon-btn sizes:** phone 32 visual with a 48 hit area — icon-btns side by side stand 16 apart so the
  hit areas meet and never overlap; desktop 28; `dense` 24 inside a table row or a field.
- **link** — height 24, two forms. External — `arrow_outward` 12, opens the browser (pricing). An
  action inside the app (for example «Browse…») — no arrow. The replica's `external` picks the form.
- **link · icon** — a 16 icon before the text, gap 4, no arrow; the icon takes the text's colour and
  changes with the state. The replica's `icon` draws it.
- **compact** — the same primary, secondary and danger at height 32 with label-s text; for the CTAs in
  toasts and the inbox (F8).
- **focus** (Tab): 2px `accent-blue` ring, offset 2. The mouse shows no ring.
- **loading:** the loader replaces the text, the width does not change, clicks are blocked. Loader:
  bars 4 wide, gap 4, in a 14 box — `accent-yellow` 5, `accent-pink` 14, `accent-blue` 10,
  `accent-green` 7. Square icon-btn and secondary-icon use 3 bars (pink / blue / green): four run into
  the edges. A loading link shows «—». Primary loading keeps aberration 1.
- **disabled:** opacity 0.4, text `muted-fg`, cursor not-allowed, no hover.
- **copied** («скопировано») — icon-btn and secondary-icon with `copy`: after a copy the icon turns
  into `check` in `accent-green` for 1s, then returns. On a labelled secondary compact with `copy`
  («Copy JSON») only the icon changes the same way; the label stays. No toast.
- Phone and popup: height 40, padding 0 16; compact 32, padding 0 12. Desktop, on its 32 grid: height
  32, padding 0 12; compact 24, padding 0 8 (`--control`, `--control-compact`, `--control-pad`). Radius
  8, icon 16, gap 8 everywhere. Text in label (Tektur 500 14/20), compact in label-s (Tektur 500
  12/16); link in body-s, underlined. No caps, no trailing period.
- A full-width popup button: the popup width minus 16 + 4 px (room for the 3px shadow).
- State transitions 200ms ease.

### F2 — Fields (5 types × 7 states, search compact; config wraps at its tokens and grows to 6 lines, one line only for a short value that fits whole)

Replica: `Field({ type, state, size, value, message, placeholder, messageLine, singleLine, maxLines,
style })` with types `config`, `search`, `rename`, `app-input`; `size` `regular` or `compact` (search
only). `breakAtTokens(text)` and `TOKEN_WRAP` (`white-space: pre-wrap`, `overflow-wrap: break-word`) are
published beside it, and every screen that wraps a value uses them. The card's config rows are drawn by
this replica, so the card and the screens wrap, cap and fit a value one way.

The card's rows: app-input, search, search · desktop · compact, rename, code, config, config · more than 6 lines
(the filled column only), config · one line · short value (every state but warning).

- **Types:** app-input — a one-line value: a site for the lists, a group's name; Enter or «+» adds. search — filters servers as you
  type; «×» clears; a fill and no ring, radius 8: 40 on the phone, 32 on the desktop. search · compact —
  32 on both, in a phone toolbar where every control of the row has one height (the card's row «search ·
  desktop · compact»). rename — device name: ✓ saves, × or Esc cancels, blur saves. code — the
  2FA recovery code: one field, not cells. config — paste a config or subscription link (app,
  add-config-stepper): multiline, grows by 20px lines up to 6 lines; longer — 5 lines, and on the sixth
  the F1 link «Show all N lines» (a draft string), which expands the field whole. Wrapping is after
  `/ . : ,` and a space; `://` is not broken, and neither is a hyphenated piece up to 20 characters or an
  IP address (v4, v6, CIDR: «10.8.0.2/32» breaks only after the `/`). A value that was read gets the `accent-green` ring; an http link warns «insecure http link» and Add stays
  available; an unreadable link errors «This link could not be read». config · one line — only for a
  short value that fits the field's width whole in all six locales, for example a DNS address
  «tls://1.1.1.1»; it never gets an ellipsis (see Width and wrap). Codes of 16 and 6 digits are F15, not
  F2.
- **States:** default — 1px `strong-muted` ring, placeholder `muted-fg`. hover — ring `fg`. focused —
  1px `accent-blue` ring plus the 2px `accent-blue` focus ring, offset 2. filled (valid) — config and
  code once the value is verified: `accent-green` ring, no text under the field; for app-input and
  rename, filled keeps the `strong-muted` ring. warning — `accent-yellow` ring and message: the http
  link in config, the character limit in rename, a site already in the other list in app-input
  («Already in another list»); a warning, not a block — the action stays available. error — `danger`
  ring and message; it disappears on typing. disabled — 0.4, no input.
- **Search has no warning and no error** (the card leaves both cells empty; finding nothing is the
  list's empty state). code has no warning. The short-value config row has no warning cell either.
- **Width and wrap** (the card's «Ширина и перенос» column):
  - A field does not scroll inside and does not cut its value. A URL, link, DNS address, rule, key —
    everything the user types or has to check by eye — is seen whole: such a field is multiline and
    grows by lines of 20. It wraps at a token's edge (`/ . : ,` and a space), not inside a word. A
    token longer than the line still breaks (`overflow-wrap: break-word`), so nothing is cut.
  - An IP address is one token: IPv4, IPv6 and CIDR («10.8.0.2/32», «2606:4700::1111/128») break only
    after the `/` of the prefix. A domain breaks after a dot even with digits around it (`cdn2.3cx.com`).
  - **maxLines** (K7, 6): a value of more lines shows its first 5 lines, cut between two lines with no
    ellipsis, and on the sixth line the F1 link «Show all N lines» (body-s, `accent-blue`, underlined);
    the capped field is 132 tall (6 × 20 + 12).
  - An ellipsis only in search and in a name in a list row; a value input does not get one.
  - Text width not less than, by what the field holds rather than its type: URL, address, rule, a site
    in app-input — 400 on desktop, the whole column on the phone (334); code — the popup card's inside,
    304 (F15); a name (rename, a group's name in app-input) — 200; search — 200. If it does not fit, the field takes its own line and the buttons and
    selects go under it rather than squeeze it.
  - Beside a field in a row, at most one icon-btn 32. The rest go on the next line or into the screen's
    header.
  - A phone list of field rows (K26's check addresses, K19's DNS records) has no delete control on
    its rows: each row is its field alone, at the whole column (334), with its message line. The
    list's group header carries the F1 link «Edit» (a draft string), which opens an Edit mode: each
    row shows an F1 icon-btn × (`close`) 32 on the field's first line, 8 from it, and the field
    narrows to 294 for as long as the mode lasts; the link reads «Done» and leaves the mode. × removes
    the row at once, with no dialog: the F8 success toast with Undo, as K16 removes a rule
    (`UndoToast`, titled «Address removed», «Record removed», draft strings). The desktop keeps the
    icon-btn `delete_forever` on every row.
  - One line (config · one line) — only for a value that fits the field's width whole in all six
    locales.
  - Every field whose value is checked has its own message line; a field with no room for an error is
    not drawn. A placeholder fits the field's width in Cyrillic.
- **No status inside the field:** no badge, label or status icon. The ring carries the tone, the words
  go on the line under the field.
- **Message line** — always reserved (exception: the K7 stepper, where the line appears only with a
  message and moves Paste down): gap 4 and one body-s 12/16 line (Fira Sans 400); empty when
  there is nothing to say, so a message appearing moves nothing below. For app-input, rename, code,
  config and the F15 code field; search has none. One line, never wraps. The budget is counted by the
  field's own width, not the container's: Fira Sans 12 — Cyrillic 6.087 px a character (Latin 5.269),
  down to a multiple of 4; for example a field of 328 — 52 characters, 358 — 56, 504 — 80. Localized
  messages are written to it; an error is never cut.
- Height 32 (search: phone 40, desktop and compact 32), radius 8 for every field, search included,
  icons 16, field fill `bg`. Search is a fill and never a resting ring: `surface2` with a leading `search`
  16, hover `surface3`, focused adds the 1px `accent-blue` ring and the focus ring. config — padding 6 12: one line 32, each further line +20 — 52, 72 and on, up to 6
  lines (132). rename — padding 0 4 0 12; × (`muted-fg`) and ✓ (`accent-green` on `accent-bg-green`) are
  24 buttons with a 12 icon, gap 4. Search clear × — a 12 icon in a 24 zone. Caret 1 × 16
  `accent-blue`, blinking 1s.
- Show an error after blur or submit, not on every keystroke. Character limit — a counter bottom-right
  from 80 % of the limit; at the limit — warning: ring and counter `accent-yellow`, input refused.
- One style per field (Typography): app-input, search, rename — body 14/20; code and config — code
  14/20, placeholder included.
- Replica: `singleLine` draws config · one line; `size` compact draws search · compact; `maxLines` draws
  the cap. Replica only: `messageLine` false drops the line where the field replaces a row's text in
  place, or where a caption under the field stands in for it (K19's formats line).

### F3 — Toggler and checkbox

Replicas: `Toggle({ on, state })`, `Checkbox({ on, state })`. States calm, hover, focus, disabled.

- Toggler 48×24, radius full, 1px `muted-fg` ring (`fg` on hover) on track and knob. Off — `border`
  track (`surface3` on hover), `bg` knob at the left. On — three horizontal stripes `brand-blue` /
  `brand-green` / `brand-pink` (cuts at 33.4 % and 66.7 %), knob at the right.
- Checkbox 16, radius 4, no fill: off — 1px `fg` ring; on — ring and `check` 12 in `accent-green`.
- Focus: 2px `accent-blue` outline, offset 2. Disabled 0.4. Press and switch motion — F16.
- A click anywhere on the setting row toggles it, not only on the toggler.
- Extension: the allow list and the block list are mutually exclusive — enabling one disables the
  other; 2FA on opens the setup tab, off opens a sheet with the code field (F15).

### F4 — connect-btn (the mascot)

Replica: `ConnectBtn({ state: disconnected | connecting | connected | error, width, dimmed })`; the
card's states are idle, connecting, connected, error, offline.

| state | dog | visor frame | hairline | lens | label |
|---|---|---|---|---|---|
| idle | `accent-bg-blue` | `brand-blue` | `accent-blue` | `accent-bg-blue` | CONNECT |
| connecting / disconnecting | `accent-bg-yellow` | `brand-gold` | `accent-yellow` | `accent-bg-yellow` | loader, clicks blocked |
| connected, light themes | `accent-bg-green`, 1px `accent-green` outline, live glitch-art layer in `accent-bg-green` | `brand-green` | `accent-green` | `accent-bg-green` | DISCONNECT |
| connected, dark | only the live glitch-art layer in `fg`, no outline | `brand-green` | `accent-green` | `accent-bg-green` | DISCONNECT |
| error / offline | `accent-bg-pink` | `danger` | `accent-pink` | `accent-bg-pink` | RETRY |

- **Assets** (in `design/assets/images/`). `dog.svg` 168px as a mask filled with the state token, 1px `border` outline; connected —
  a live layer: the same `dog.svg` 168px with the glitch animation on canvas (`<glitch-art
  art="dog">`, GlitchAnimator preset mascot); in the light themes a dog mask in `accent-bg-green` with
  a 1px `accent-green` outline sits under it, in dark there is no mask and no outline. The 168×84
  button sits over the mascot, 35 % of the content width from the top (64px). Frame — mask
  `vr_headset_outline.svg` with a 1px hairline outside; lens — mask `vr_headset_inner.svg` (90 % of
  the height). The dog's outline and the hairline are drop-shadows on a wrapper: on the masked element
  itself `filter` is cut off.
- **The theme sets the connected dog's colour:** `--mascot-connected-fill` / `-ring` / `-art` are
  declared per `[data-theme]` beside the tokens (Colour tokens), so one frame is right in all four
  themes. They derive from tokens; they are not new tokens.
- **Scale.** The app scales the same mascot by the dog's width D: 217 on simple and mobile, 151.9 on
  advanced (the extension popup: 168). Label size = 24 × D / 217: 18.6 at 168, 24 at 217, 16.8 at
  151.9. The visor is scaled 1.2, so its CSS says 15.5 on a 24 line on every page.
- **Label** — own face (S2): JetBrains Mono 500, caps, tracking −2 %, `strong-muted` in every state and
  theme; its place in the visor is fixed. Extension: ПОДКЛЮЧИТЬ / ОТКЛЮЧИТЬ; app: CONNECT / DISCONNECT
  / RETRY.
- **Loader** in the visor: four bars 4×12, gap 8, `brand-gold` / `brand-pink` / `brand-blue` /
  `brand-green`, 0.5s. **hover** — the frame cycles `brand-blue` → gold → pink → green over 3s; the
  text gets a glitch shadow 0.3s.
- Replica only: padding 24 at D 217, 16 below; `dimmed` (no-servers home) is 60 %.

### F5 — Cards, navigation, messages

Replicas: `SelectServerBtn`, `BottomNav`, `Ping`, `ContentWarning({ text })` (the warning in the
content).

- **One cue per container.** A card or group is a fill or a ring, never both. A card: fill `surface`,
  no ring, radius 12 on the phone and 8 on the desktop (`--round-card`). A list row: no ring and no
  fill at rest; hover `surface2`, pressed `surface3`; selected — `accent-bg-green` fill +
  `accent-green` ring + `check`. Premium without access — 0.5 + `lock`. The card draws its specimens on
  `bg` (`GridCard` `stage`), where a fill shows.
- **Cards and rows:** min-height 40 (56 with a caption), padding 8 4 8 12, gap 12, flag 24×16 (radius
  4). The title in row-title (Fira Sans 500 14/20); caption body-s `muted-fg`; leading icon 16 in a 24
  slot; trailing icon in a 32 slot.
- **select-server-btn** (app) — a card: `surface` fill, no ring, radius 12 on the phone and 8 on the
  desktop; 56, padding 8 12, gap 12: flag 24×16, the server in title 16/24
  Tektur, under it only the provider in body-s `muted-fg`; if Auto chose the server, `vpn_lock` 12
  `muted-fg` before the provider, gap 4. Ping in its own slot right of the text, before «Change» or the
  chevron: code-s in the K8 colour (up to 150 green, up to 500 yellow, above and n/a danger), «ms»
  muted, as in list rows. desktop — F1 secondary «Change» 32 at the right; mobile — chevron
  (`arrow_forward_ios`) 12 in 32. Otherwise identical.
- **The flag slot of select-server-btn** (replica `SelectServerBtn({ variant, title, flag, auto,
  balancing, provider, ping })`, the K10–K12 rows through `Flag`): a server without a country — a
  config of the user's own, a name with no flag — holds the slot with the neutral glyph `public` in
  `muted-fg`: 16 in the 24 × 16 slot here, 12 in the 16 × 12 slot of the rows (K10–K12). The slot keeps
  its width. `balancing` is a balancer before the core names a node: `vpn_lock` 16 in `fg` holds the
  flag's slot here, as on the Auto rows of K10 and K11. `balancing` is drawn in the replica only: the
  UI-kit F5 card and the frames do not show it.
- **Navigation:** a floating pill at the bottom, 16 from the edge: fill `bg`, 1px `border` ring,
  shadow `0 10px 14px overlay-inv`; 56 tall, padding 8, gap 12; items 40 tall, min-width 40, padding
  0 12, icon 24, gap 8. The active tab is an `accent-blue` pill with icon and label (label-s) in `bg`;
  the rest show only the icon in `fg`. Tab-switch motion — F17. The app's tabs: Home (`home`), Info
  (`mobiledata_arrows`), Settings (`settings`).
- **Extension top-bar:** 48, `surface`, padding 0 16, logo left, status dot 24 (8 dot) right.
- **Messages:** a warning in the content — `accent-bg-yellow` + ring and text `accent-yellow`, padding
  12, icon 16 (sheet D5); the specimen draws it at radius 12, gap 8, body-s. A note in the content —
  plain text, body `muted-fg`, with no fill, ring or icon. A copy is confirmed by the
  button itself: the F1 «copied» state, no toast. Every other message is an F8 toast of three kinds:
  success `accent-green`, warning `accent-yellow`, error `danger`.

### F6 — Sheet

Replica: `Sheet({ title, icon, iconColor, back, close, maxHeight, footer })`. Anatomy, constraints and
platforms in Containers.

### F7 — Long names (device and server)

- Device: name at most 13 characters (a backend limit), a counter while editing; model and platform —
  one line with ellipsis, the full text in `title` on hover; the «Основное» / «Текущее» tags never
  shrink, the ⋮ menu is always visible.
- Server: country and server name — one line with ellipsis; ping and arrow never shrink (flex-shrink
  0). The location under the mascot — at most 2 lines, then ellipsis. Search matches the full name, not
  the visible part.

### F8 — Notifications: components

Replica: `Toast({ title, action, tone: success | warning | error, progress, width })` — the app toast,
328 wide by default; `TOAST_TONE` holds those three kinds and no other.

- **Push toast** (extension): `surface`, 1px `accent-yellow` ring, 8px `accent-yellow` left edge,
  radius 8, padding 12, gap 8, shadow `0 8px 20px overlay-inv`. Title label 14/20, body body-s
  `strong-muted`, cta an F1 secondary compact (32, label-s); × 16 `fg`. A 2px `divider` timer bar at
  the bottom shrinks over 5s; on hover the timer and the bar are paused. body and cta are nullable —
  their blocks are not rendered.
- **App toast:** the same toast in the app, three kinds by the colour of the ring and the 8 left
  edge, and no others: success `accent-green`, needs attention (warning) `accent-yellow`, error
  `danger`. Without an action it hides after 3s, with an action after 5s; the timer bar runs over that
  time. A copy shows no toast — F1 «copied». The action is an F1 secondary compact. On the phone it
  stands above every sheet and dialog, 16 under the status bar, 16 from each edge: 358 wide
  (`MOBILE_TOAST_BOX`, `MOBILE_TOAST_WIDTH`; DM5).
- **App toast specimens:** success — «Rule removed» with Undo, «Profile imported»; warning — «Applies
  on next connection» with Reconnect, «Subscription not updated»; error — «Could not connect» with
  Retry, «Network error».
- **Inbox card:** radius 12, padding 12, a `surface3` line above the footer (time code-s `muted-fg`,
  cta right, an F1 secondary compact). Unread — `surface2` + `border`, an 8 dot in a 12 ring
  (`accent-pink` 50 %), pulsing. Read — `surface` + `surface3`; the 16 dot slot stays, so the row does
  not jump.
- **Bell:** `notifications` 24 in a round 32 button before the status dot; hover `surface2`, focus 2px
  `accent-blue`; unread — an 8 `accent-pink` dot ringed in the top-bar colour, and a sway. **Badge** on
  the toolbar icon = unread_count while the popup is closed, `accent-pink`, above 9 → «9+». **System
  notification** — rendered by the OS.
- **Banner:** modal 312, radius 16, no shadow, × tonal icon-btn 32 in the corner (over the image), `image_url` 16:9 on top;
  without cta it closes by ×, Esc or the scrim; the title never runs under ×.
- API: inbox → bell + panel; push → toast, or a system notification when the popup is closed; banner →
  modal on popup open; telegram and in-app overlay are not shown.

### F9 — Notifications: position and stack (extension)

- **Toast** — 16 under the 48 top-bar (top 64), margins 16, width 328; above content, sheet and panel
  (z 25), below the banner (toasts queue while it is open). At most 2 visible (`PUSH_VISIBLE_MOBILE`);
  the new one on top, the rest queue and come out as others close.
- **Stack:** collapsed — the front toast whole, the back one peeking 8px below at scale .95, content
  hidden. Hover expands it into a column, gap 12, all timers paused; the pointer leaves — it collapses
  and the timers run on.
- **Panel** covers the whole popup including navigation — 360 has no room for two levels. **Banner** —
  centred like a dialog (F13): flat `overlay` scrim, 312 card, no shadow.

### F10 — Notifications: interactions (extension)

- Toast: auto-hide after 5s. Hover pauses every toast in the stack, its bar included. × dismisses on the server, everywhere. Auto-hide and a
  drag up over 45px are not dismiss: the item stays unread in the panel. cta opens a new tab and the
  popup closes (`glitchvpn://`, `tg://`, `mailto:` also through a new tab, with no empty tab left). A
  click on the toast body does nothing.
- Panel: dots pulse twice on open; read on the server after 10s but shown unread until the panel
  closes; done_all reads all; × on a card removes it at once and restores it on error. Loading — 3
  skeletons; error — `accent-pink` text at the left edge and retry as an F1 secondary-icon 40 (`reset`);
  empty — one line of text. Time relative up to 7 days, then a date. The API has no pagination: when
  the total is larger, the bottom reads «N more notifications not shown».
- One banner at a time; a dismissed id stays hidden until the browser restarts. Popup open: `/poll` at
  once and every 45s, `/list` and `/banners` on open. Popup closed: the service worker every 5 min;
  a click on the system notification or its button opens `cta_url` in a new tab.

### F11 — Notifications: motion → Motion

### F12 — Drawer

Replica: `RightDrawer({ title, back, footer })`, placed in `DRAWER_BOX` (`design/cross-platform/kit-shell.jsx`). Anatomy,
constraints and platforms in Containers.

### F13 — Dialog

Replica: `Dialog({ icon, title, body, scope, cancel, verb, desktop })` — destructive only: the icon is
always `accent-pink` on `accent-bg-pink` and the verb is always the danger button; there is no tone.
Anatomy and constraints in Containers.

### F14 — Containers: motion → Motion

### F15 — Code field (sign-in and 2FA)

- **Type:** its own field type, not F2: one cell per digit. Sign-in code 16 digits (Extension New A3),
  2FA code 6 digits (A4, D5) — the same field, shorter. The recovery code is one F2 code field.
- **Anatomy:** cell 16 × 28, a box only; digit in code-l centred; underline 12 × 2 at the cell's
  bottom, radius full. Gap 0 inside a group, 12 between groups. 16 digits: 4 × 4 → 16 × 16 + 3 × 12 =
  292 (of the popup card's 304). 6 digits: 2 × 3 → 6 × 16 + 12 = 108. Caret 2 × 20 `accent-blue`,
  blinking 1s.
- **States:** empty — placeholder «0» and underline in `border`. focus — current underline
  `accent-blue`, caret. partial — entered digits `fg` over `strong-muted` underlines, then the focused
  cell, then empty ones. filled — all `fg`. error — all underlines `danger`, body-s `danger` «Неверный
  код» under the field. disabled — 0.4.
- **Input:** digits only; typing advances, Backspace in an empty cell steps back; paste fills every
  cell, dropping spaces and hyphens. 6 digits submit on the last digit; 16 by the screen's button.
- **Error** after submit, gone on the next input. The line under the field is reserved in every state —
  gap 4 and one body-s 16 line, as in F2, empty outside an error; one line, no wrap.
- **Container:** on a screen (A3, A4) — a `surface` card, radius 12, 1px `border` ring, padding 12,
  gap 12 (S2: a card in the popup), a body `muted-fg` hint above the field. In the popup the card has
  304 inside — 16 digits take 292, the field centred. In a sheet (D5) no card: hint, then the field
  centred, the sheet's gap 12. The recovery-code link under the card or the field, centred: an F1 link (body-s
  `accent-blue`, underlined), no arrow — an action inside the app.

### F16 — Toggler: motion → Motion

### F17 — Bottom navigation: motion → Motion

### F18 — Menu ⋮

Replicas: `Menu({ items, anchor: { up, end }, open })`, `MenuPanel`, `MenuItem({ icon, label, danger,
checked, state })`.

- **when:** actions on the row the ⋮ belongs to: a provider, my own configs and their servers, an
  extension device. Auto rows (K10–K12) have no ⋮ and no menu (K10, K12 cards): the balancer strategies
  are set in Settings, one per engine (K14, K15).
- **anchor:** `more_vert` 16 in a 32 box; `muted-fg` while the menu is open.
- **place:** under the anchor, 4 from it, left edge on the anchor. No room below — upward, 4 above the
  anchor. Would cross the container's right edge — right edge on the anchor.
- **panel:** `surface2`, 1px `border` ring, radius 12, padding 4. No shadow: only the nav pill and
  toasts cast one. Width hugs the content, 160 to 280.
- **item:** 48, padding 0 12, radius 8; icon 16, gap 12, label 14/20. hover `surface3`, pressed
  `border`, focus the F1 ring (2px `accent-blue`, offset 2).
- **destructive:** always last; icon and label `danger`. It opens dialog F13: nothing is deleted from
  the menu itself.
- **choice:** the panel of an open select (K14: language, TLS fingerprint, balancer strategy) — the
  current item has a trailing `check` 16 `accent-green`. The strategy list holds only the strategies
  the selected engine supports.
- **close:** choosing an item, a click outside, Esc. **keys:** arrows move focus, Enter chooses.
- **motion:** appear — opacity and scale .96 → 1 from the anchor's corner, 150ms ease-out; hide —
  opacity, 100ms ease-in.
- **Kinds:** provider — Account, Support, Details, Delete (K10, K12; Account and Support only when the
  subscription gave a link; Details always, opens the subscription details AS12, AP10, AM14); my own configs — Rename, Share (K10–K12; Share opens K29); extension device — Удалить (→ E3b). The replica's `MenuPanel` also
  sits under a field (suggestions) or a chip (its menu).

### F19 — Settings group

Replicas: `SettingsGroup({ children })`, `SettingsGroupRow({ icon, label, description, tone, value,
control, trail, state, danger, density, children })` — `density` `phone` (default) or `popup`;
`children` is the tall row's control.

- **when:** the items of one section, titled on every platform — popup, phone and desktop: an overline
  above one block, 12 to the block; blocks sit 24 apart. The desktop settings tabs (simple and
  advanced) draw their sections as overline and rows in the tab's column, with no block (NS, NP; the
  `SettingsGroup` replica's header comment says the same); the blocks stand in the desktop drawer, see
  Kinds.
- **block:** a `surface` fill and no ring — one cue per container — radius 12 on the phone and in the
  popup, 8 on the desktop (`--round-card`), no shadow. Between rows a 1px `border` line, inset 12 from
  the left (the row's padding), to the right edge: rows are divided by that line, not by a gap.
- **row:** 48, or 56 with a one-line description, on the phone; 40, or 48, in the extension popup
  («в попапе строки 40, на телефоне 48»); padding 0 12, gap 12; icon 16, the label in row-title
  (Fira Sans 500 14/20), the description in body-s `muted-fg` 4 under it (`danger` for a danger note). At the right
  one of: a control (F3 toggler or checkbox, a segmented row — 32, 28 on the desktop — an F1 compact), a value in body
  `muted-fg`, or the trailing glyph 12 `muted-fg` ending on the row's padding — › a screen of its own,
  ⌄ expands in place, ⌃ expanded, ↗ the browser; no chevron points left.
- **tall row:** a large control (theme swatches, the scale, Mimic's tiles, the opened language list)
  is a taller row of the same block: padding 12, the label line 24, the control 12 under it across the
  row. Never a card of its own.
- **states:** hover `surface2`, pressed `surface3` — only on a row that navigates or acts (a toggle row
  toggles on the whole row); focus the F1 ring inside the row (offset −2); disabled 0.4, no hover.
- **destructive:** icon and label `danger` («Выйти»), the block's last row; it opens F13.
- **stand-alone card:** only for a thing with its own content and state, never for a single setting —
  the authorisation code (E1), the subscription summary (K11), Geo files with its download (K17), a
  rule group (K16), the connection card (K22).
- **value row** (`SettingsGroupValueRow({ label, actions, control, children })`): a fact read off a
  thing (an address, a resolver), or a setting whose control takes the row's whole width. Padding 12;
  the label in label-s `muted-fg` on a 16 line; 4 under it the value in its own role — an address in
  code-s `fg`, wrapping where it must, never cut — or 8 under it the control, 32, across the row.
  `actions` (F1 ghost icon-btns, 8 apart: show, copy; 32 on the phone, 28 on the desktop) sit at the
  right on the row's centre line. The
  subscription details use the same F19 blocks on the phone and in the desktop drawer: one content,
  only the container changes (Cross-platform AS10, AS12, AP10, AM12, AM14).
- **Kinds:** phone settings (Cross-platform NM1, NM2, the Routing and DNS screens NM3, NM6–NM8, Info
  IM1); popup profile and settings (Extension New E1, E4, D2, D3, D4); the desktop drawer — the
  subscription details, the link confirmation and Share (Cross-platform AS12, AP10, AS14, SS5): the
  same blocks as on the phone, one content, only the container changes. Not a block: a stand-alone
  card (E1, K11, K17, K16, K22).

### F20 — Camera view (QR scanner)

Replica: `CameraView({ state, width, style })` in `design/cross-platform/system.jsx`, `state` `scanning`,
`denied` or `unavailable`; the card, `design/ui-kit/camera.jsx`, is generated by `tool/design/cards/f20.py`.

- **when:** the phone only. QR beside Paste swaps the step-1 field (K7) for the camera in the same sheet
  (Cross-platform AM8, AM9, AM19). No scanner on the desktop or in the extension.
- **view:** a square across the sheet's column (358), radius 12, a 1px `border` ring, `bg`; the camera
  image fills it. Nothing else is drawn over the image.
- **states:** `scanning` — the framing square, 240, centred, a 1px `accent-blue` ring, radius 12.
  `denied` — no image: `qr_scan` 32 `muted-fg`, 12 under it «Camera access is off» (body,
  `strong-muted`), 24 under that the F1 secondary «Allow access», laid out as the K3 empty state.
  «Allow access» asks again; a permission refused for good opens the app's system settings from the
  same button. The row under the camera stays.
  `unavailable` — no camera, or another app holds it: the same as `denied` without the button, `qr_scan`
  32 `muted-fg` and 12 under it «Camera is unavailable» (body, `strong-muted`). The row under the camera
  stays, and «Enter manually» is the only way out (AM19).
- **actions:** 16 under the camera one row: the F1 primary «Enter manually» across the remaining width
  (brings the field back); 12 on, Paste, the F1 secondary-icon 40 with `content_paste` (takes the
  clipboard). The row is inset 3 at the left so the primary's aberration stays in the column. No Add: there is
  nothing to add until a code is read.
- **read:** the code goes to the same parsers as a paste, and the sheet returns to step 2.2 with the
  field (AM3).

## Containers

Sheet (F6), drawer (F12) and dialog (F13) are one system. Scrims are a flat `overlay`, no blur, dimming
in every theme. Motion in F14.

**Which container**

| content | popup 360×600 | mobile 390×844 | desktop simple 900×730 | desktop advanced 1180×730 |
|---|---|---|---|---|
| reading, form, steps | sheet | sheet | drawer | drawer |
| choice and menu | sheet | sheet | by content: dropdown or drawer | by content: dropdown or drawer |
| destructive action | dialog | dialog | dialog, top-bar outside the scrim | dialog, top-bar outside the scrim |
| promo on open | banner (an F13 kind, G9) | — | — | — |

**Title budget** (all three). The title wraps to at most 2 lines and is never truncated. Budget = title
width ÷ the average character width of Tektur 400 16, down to a multiple of 4. The average is measured
on five Russian and five English titles with spaces: 9.26 px for Cyrillic against 8.10 for Latin, so
the count uses Cyrillic. Localized titles are chosen to fit — rephrase the string, never shrink the
type.

| container | title width | per line | 2 lines |
|---|---|---|---|
| sheet, popup 360, icon and × | 248 = 360 − 2 × 16 − icon 40 − × 40 | 24 | 48 |
| sheet, phone 390, icon, no × | 318 = 390 − 2 × 16 − icon 40 | 32 | 64 |
| drawer 536, × | 464 = 536 − 2 × 16 − × 40 | 48 | 96 |
| drawer 536, ← and × | 424 | 44 | 88 |
| dialog, popup 328 | 280 = 328 − 2 × 24 | 28 | 56 |
| dialog, phone 358 | 310 = 358 − 2 × 24 | 32 | 64 |
| dialog, desktop 400 | 352 = 400 − 2 × 24 | 36 | 72 |

**Exit after useful work.** Closing a sheet or drawer by any means (×, Esc, scrim, swipe) after useful
unfinished work — a link pasted and verified, servers fetched, «Add» not pressed — opens the F13 dialog
«Stop adding?» (`ExitDialog work="checked"`). Without such work it closes at once. Step 3.1 of the add
stepper (K7, the first fetch failed, Keep and Delete not pressed) is such a step too: closing it opens
«Delete the subscription?» (`ExitDialog work="failed"`), and Delete there deletes the subscription.
The UI-kit's F6, F12 and F13 cards describe only the first, «Stop adding?».

### Sheet (F6)

- **when:** everything except the destructive: reading, form, choice, steps. Destructive → dialog
  (F13).
- **scrim** `overlay`, flat, no blur; the bottom navigation goes under it.
- **panel** `surface`, top radius 24, ring 1 `border` + inset 1 `divider` at the top, no shadow,
  padding 8 16 16, gap 12. Width the full column (360 popup, 390 phone), never wider than 500. Height
  by content, at most 80 %: popup 480 of 600, phone 675 of 844.
- **handle** 48×4, radius full, `divider` at 80 %, 8 from the top, centred.
- **header** min-height 32: an icon 16 in a 32 box, coloured by meaning; the title in title 16/24 `fg`
  (≤ 2 lines); **close** — F1 ghost icon-btn 32 `close`.
- **body** by content; beyond the max it scrolls inside under a 36 fade into `surface`; the header
  stays. **footer** — the actions, last in the content, pinned at the bottom while scrolling, the
  panel's inner width; a stepper keeps its actions inside the body.
- **close:** scrim tap, Esc, swipe down by the handle past 30 % of the height. × by platform: in a
  browser and on desktop always (so the extension popup keeps it); on a phone never — swipe, back or
  scrim. Mobile UI running on a desktop also gets ×.
- **stacking:** one sheet at a time; a new one replaces the current. A stepper changes content inside
  the same sheet; the height animates. A step deeper (provider → its servers, K11) also replaces the
  content: ← (F1 icon-btn `arrow_back`, as in F12) stands before the title in the icon's place and
  returns the previous content. A dialog may open over a sheet; the sheet stays under its scrim.
- **focus** on the first field, else on the main button. Tab never leaves the sheet.
- **Kinds:** info / promo (Extension New C1, C2, C3, C4); choice (D6 theme); form (D5 disabling 2FA); stepper,
  phone, no × (Cross-platform AM1–AM6); review (C5 stars and stores).

### Drawer (F12)

- **when:** everything a sheet does on the phone: reading, form, choice, steps. Destructive → dialog.
- **window chrome** — top-bar 40, rail 56 and the bottom-status-bar stay outside the scrim; the drawer
  runs from the top-bar's bottom edge to the window's bottom (or the status bar), no 8 gap.
- **panel** 536, fixed (never grows with the window), `surface`, 1 `border` on the left (an inset
  ring that takes no width), no radius or shadow, padding 12 16 (body 504).
- **header** from 48: title 16/24 at the left, ≤ 2 lines (two 24 lines); close F1 ghost icon-btn 28 at
  the right; ← `arrow_back`, ghost 28, in replaced content. The drawer is drawn on the desktop alone and
  opens the desktop scope of the tokens: its controls are 32.
- **body** fills the rest and scrolls inside; header and footer stay; thin scrollbar, visible on hover
  and while scrolling. **footer** only for actions other than closing; in a stepper — a full-width
  secondary at the body's bottom.
- **scrim** `overlay`, flat: 308 = 900 − 56 − 536 in the simple window (`SIMPLE_SCRIM`), the home
  visible under it. It covers the whole body right of the rail, the drawer's own scrim taking the side;
  the box has no overlay borders (`DRAWER_BOX`: left `--rail`, top 0, right 0, bottom 0).
- **advanced:** the same drawer, no separate kind: it slides over the body right of the rail; box
  `DRAWER_BOX`, full height as above; the scrim lies over the servers table and a click on
  it closes. After Done the drawer closes and the advanced home returns.
- **close:** ×, Esc, scrim click. **back:** in replaced content ← returns to the previous; no «Cancel»
  button.
- **stacking:** a drawer never opens another drawer. A dialog may open over it; the drawer stays under
  the dialog's scrim.
- **Kinds:** form / stepper (Cross-platform AS1–AS5); info / reading (AS6 Subscription Added); replaced
  content with ← (the card calls it «new, not on the screens yet, a sketch only»; SS4, SS5 and AS12 draw
  it); the same drawer in advanced (AP1–AP6, scrim over the table).

### Dialog (F13)

- **when:** only the destructive — an irreversible action or the loss of done work. Everything else is
  a sheet or drawer. **scrim** `overlay`, flat; a tap on it does nothing.
- **card** centred, radius 16, `surface`, 1 `border` ring, no shadow, padding 24, gap 16. Width: popup
  328 = 360 − 2 × 16 (centred in the popup), phone 358 = 390 − 2 × 16 (centred on screen), desktop 400
  at any window width (centred in the area under the top-bar). Height by content, no inner scroll — if
  it does not fit, it is not a dialog.
- **icon** box 40, radius 8, glyph 24; destructive `accent-pink` on `accent-bg-pink`.
- **title** title 16/24, a question with a verb («Удалить устройство?», «Stop adding?»), ≤ 2
  lines. **body** body 14/20 `muted-fg`: names the consequence — never «Are you sure?».
- **scope** (optional): the name in `fg`, one line; the detail (model) under it in `muted-fg`, ≤ 2
  lines; icon 16; `bg`, `border` ring, radius 12, padding 12.
- **actions:** two F1 buttons of equal width, gap 12: «Cancel» at the left, the verb at the right
  (danger) — on every OS. No third button, no ×.
- **dismiss:** «Cancel», Esc, system back. **focus** on «Cancel»: Enter presses Cancel; Tab and arrows
  are trapped. **after:** focus returns to the element that opened the dialog.
- **desktop:** the window's top-bar stays outside the scrim — add and notifications disabled at 0.4,
  window buttons live; rail, body, status bar and an open drawer are under the scrim. The card keeps
  padding 24; its buttons are the desktop's 32.
- **stacking:** never a dialog over a dialog; over a sheet or drawer is fine.
- **Exit dialog copy (EN):** title «Stop adding?»; body «Nothing will be saved.»; actions Cancel and
  Stop (danger).
- **Exit dialog copy, step 3.1 (EN):** title «Delete the subscription?»; body «It couldn't be
  fetched.»; actions Cancel and Delete (danger) — Delete deletes the subscription, Cancel returns to
  the step. Both dialogs use the icon `playlist_remove`.
- **Kinds:** destructive (Extension New E2 sign-out); destructive + scope (E3b remove device); exit
  after useful work (Cross-platform AS7 drawer, AM7 sheet; step 3.1 AS16 drawer, AM18 sheet); banner — the promo exception (G9: ×
  tonal icon-btn 32 in the corner, Esc and scrim click close it, image on top, no shadow).

## Motion

Demo loops on the cards repeat so the motion is visible; in the product each movement is one pass per
event (the pulse runs twice, a toast once). Shared curve: `cubic-bezier(.32,.72,0,1)`. Shared spring:
ζ 0.6, ω 16 — p(t) = 1 − e^(−ζωt)·(cos ω_d·t + ζ/√(1−ζ²)·sin ω_d·t), ω_d = ω·√(1−ζ²) = 12.8; in
Flutter `SpringDescription(mass: 1, stiffness: 256, damping: 19.2)`.

**Component motion:** F1 state transitions 200ms ease. Loader bars `scaleY 1 → 0.25 → 1`, 0.9s
ease-in-out, delays 0 / 0.15 / 0.3 / 0.45s; the visor loader 0.5s. F4 hover: frame colour cycle 3s,
label glitch shadow 0.3s. Field caret and F15 caret blink 1s. F1 «copied»: `check` for 1s, then the icon returns. F18 menu: in 150ms ease-out (opacity,
scale .96 → 1 from the anchor's corner), out 100ms ease-in (opacity).

### F11 — Notifications

| element | change | time | curve | trigger |
|---|---|---|---|---|
| toast in | translateY −100% → 0, opacity 0 → 1 | 200ms | ease | new push (TOAST_MOTION_MS = 200) |
| toast timer | bar scaleX 1 → 0 | 5000ms | linear, paused on hover | shown |
| toast out | translateY → −100%, opacity → 0, the stack shifts | 200ms | ease | timer, ×, drag |
| stack | back toast translateY 12 → 0, scale .95 → 1 | 200ms | ease | hover on the stack |
| bell | rotate 14° → −12° … → 0, pivot at the top | 2.4s, looping | ease-in-out | unread_count > 0 |
| dot | ring scale 1 → 1.6, opacity .5 → .15 | 0.9s × 2 | ease-in-out | panel opened |
| panel | translateX 100% → 0 and back | 200ms | `cubic-bezier(.32,.72,0,1)` | bell / ×, Esc (PANEL_MOTION_MS = 200) |
| card × | opacity → 0, height → 0, neighbours close up | 200ms | ease-out | × |
| banner | scrim opacity 0 → 1, card scale .96 → 1 + opacity | 200ms | ease-out | popup opened (BANNER_MOTION_MS = 200) |
| skeleton | opacity 1 → .5 | 2s, looping | `cubic-bezier(.4,0,.6,1)` | loading |
| reduced motion | bell and pulse off, shifts become opacity 150ms | — | — | prefers-reduced-motion |

### F14 — Containers

| element | change | time | curve | trigger |
|---|---|---|---|---|
| sheet in | translateY 100% → 0, scrim opacity 0 → 1 | 300ms | ease-out | sheet opened |
| sheet out | translateY → 100%, scrim → 0 | 200ms | ease-in | ×, scrim, Esc |
| sheet swipe | follows the finger 1:1; released past 30 % or a fast flick → out, else back | back 200ms | ease-out | drag by the handle |
| sheet step | content crossfades by opacity, height eases to the new content | 200ms | ease-out | next stepper step |
| drawer in | translateX 100% → 0, scrim 0 → 1 | 200ms | `cubic-bezier(.32,.72,0,1)` | drawer opened (PANEL_MOTION_MS = 200) |
| drawer out | translateX → 100%, scrim → 0 | 200ms | `cubic-bezier(.32,.72,0,1)` | ×, Esc, scrim click |
| dialog in | scrim opacity 0 → 1, card scale .96 → 1 + opacity | 200ms | ease-out | destructive action; the same over a sheet or drawer |
| dialog out | scrim → 0, card opacity → 0 | 150ms | ease-in | «Cancel», verb, Esc |
| scrim | opacity only, no blur | as its container | as its container | any sheet, drawer, dialog |
| reduced motion | every shift and scale becomes opacity | 150ms | — | prefers-reduced-motion |

### F16 — Toggler

Anatomy (L / R = knob edges on the 48 track): rest 24×24, L 0 R 24 → press, pill 32×24, L 0 R 32 →
switching, leading edge at the end, L 16 R 48 → bounce ≈21.7×24, L 26.3 R 48 → rest 24×24, L 24 R 48.

| element | change | time | curve | trigger |
|---|---|---|---|---|
| press | knob 24×24 → pill 32×24, pinned to its edge: off — R 24 → 32, on — L 24 → 16 | 150ms | `cubic-bezier(.32,.72,0,1)` | pointerdown on the toggler or its setting row; keydown Space |
| hold | the pill holds while the press lasts | — | — | finger or button still down |
| switch | trailing edge travels the full 24, leading edge to the track's end and stops there: the track squeezes the knob back into a circle. off → on: L = 24·p, R = min(R₀ + 24·p, 48), R₀ the leading edge at release (32 after a full press); on → off mirrored. The spring's overshoot hits the track's edge — the knob briefly squeezes to ≈21.7×24 and recovers | ≈370ms | spring ζ 0.6 · ω 16 | released over the toggler; keyup Space |
| track | off fill ↔ stripes, opacity crossfade | 200ms | `cubic-bezier(.32,.72,0,1)` | with the switch |
| cancel | pill → circle in place, value unchanged | ≈370ms | spring | pointer left before release |
| from code | the knob travels without the press stretch; the same edge bounce at the end | ≈370ms | spring | sync, settings reset: no press |
| interrupt | a new press starts from the current shape and position | — | — | pressed again mid-switch |
| hover | ring `muted-fg` → `fg`; off track `border` → `surface3` | 200ms | ease | as F1 |
| reduced motion | no stretch or travel: the knob crossfades from the old edge to the new, the track crossfades | 150ms | ease-out | prefers-reduced-motion |

Shape: `border-radius: 999px`, as in iOS — a circle at rest, a pill when stretched; one property,
width, no jump between shapes. A short tap releases before the press completes: R₀ < 32, a shorter
pill, the motion still continuous.

### F17 — Bottom navigation

Model: one indicator — two edges and a height. The screen switches at the tap; the animation only shows
where you went. Widths of A and B change together, so the panel does not «breathe»: it changes only by
the difference of the labels. The drop flows toward a fixed target; the layout settles with the opening.

Anatomy (Home → Settings): rest, pill A L 8 R 114 H 40 → circle on icon A, narrowest, +60ms, L 11.7
R 57.1 H 40 → flow, the drop at its longest, +120ms, L 12 R 191 H 32 → circle on icon B, narrowest,
+315ms, L 182 R 223.1 H 39.9 → pill B, spring overshoot, +545ms, L 127.8 R 257.4 H 40.

| element | change | time | curve | trigger |
|---|---|---|---|---|
| label A | opacity 1 → 0 | 0–100ms | ease-out | tap on tab B |
| pill → circle | the indicator closes into a 40×40 circle on icon A; A's label slot empties | 0–150ms | `cubic-bezier(.32,.72,0,1)` | tap on tab B |
| leading edge | from circle A's edge to the same edge of circle B | 60–300ms | `cubic-bezier(.32,.72,0,1)` | 60ms after the tap |
| trailing edge | from circle A's edge to circle B's; lags 60ms — that makes the flow | 120–360ms | `cubic-bezier(.32,.72,0,1)` | 120ms after the tap |
| neck | the drop thins while stretched: H = 40 − 8·min(1, s/40), s the stretch beyond the circle (R − L − 40); 40 at rest, 32 at a 40 stretch, centred | — | — | while the leading edge is ahead |
| layout | A's width from active to 48, B's from 48 to active, at once; while the drop flows the layout stands — only A's label slot frees | 300–600ms | `cubic-bezier(.32,.72,0,1)` | the drop reached B |
| circle → pill | the indicator opens from circle B to tab B's edges and tracks it as it grows and moves: edges = lerp(circle, pill, p) on the live layout; on the overshoot it is briefly wider than the tab, the label stays inside | 300–≈670ms | spring ζ 0.6 · ω 16 | after the flow |
| label B | opacity 0 → 1 | 320–470ms | ease-out | while the pill opens |
| icon colour | under the indicator `bg`, outside `fg`, the boundary exactly at the indicator; the drop inverts a middle tab's icon on the way | — | — | always |
| panel | width = sum of the tabs, centred: both its edges move | — | — | always |
| interrupt | a new tap retargets from the current L / R / H and layout | — | — | tap mid-animation |
| reduced motion | no flow or neck: the old pill fades, the new appears, labels crossfade, widths jump | 150ms | ease-out | prefers-reduced-motion |

Flutter: one AnimationController for the flow, `SpringSimulation(SpringDescription(mass: 1, stiffness:
256, damping: 19.2))` for the opening, ClipRRect for the inverted icons. The extension does the same in
CSS/JS.

## App components (K-cards)

App-only components on `design/Cross-platform app.dc.html`, registered as `XP.specs.K<n>`. Shared
components come from the UI-kit through their `design/cross-platform/system.jsx` replicas; a K-card exists only for what the
UI-kit lacks. Frame ids: flow prefix A (Add Config), S (Server selection), N (Settings), I (Connection
info), D (Diagnostics for support), then S simple / P advanced / M mobile, then the step — AS1, NM3.

Each jsx file runs in its own scope and publishes its components on `window` (`Object.assign(window,
{…})`). The exports column lists what each card's section publishes.

| id | label | file | exports |
|---|---|---|---|
| K1 | Window and header — win-header simple / advanced / under a dialog, the mobile header | `design/cross-platform/kit-shell.jsx` | `WinHeader`, `MobileHeader`, `LogoText` |
| K2 | Rail — 56 in advanced and simple, quick-theme-toggler | `design/cross-platform/kit-shell.jsx` | `Rail`, `QuickThemeToggler` |
| K3 | Empty state — No servers | `design/cross-platform/kit-shell.jsx` | `EmptyState` |
| K4 | bottom-status-bar — subscription status and the advanced footer | `design/cross-platform/kit-shell.jsx` | `StatusBar`, `SubscriptionsFooter`, `TrafficBar` |
| K5 | Advanced — servers table header and connection details | `design/cross-platform/kit-shell.jsx` | `ServersTableHead`, `AdvancedDetails`, `TABLE_COLUMNS`, `SERVERS_TABLE`, `TABLE_RULE` |
| K6 | Supported formats — the list of formats | `design/cross-platform/kit-controls.jsx` | `SupportedFormats` |
| K7 | add-config-stepper — the seven add steps (1, 2.1–2.3, 3, 3.1, 4); its field has no reserved message line (exception to F2). The field is the F2 config with `maxLines` 6: the value wraps at its tokens' edges and the field grows 32, 52, 72 … up to 6 lines (132); a longer paste shows 5 lines and the F1 link «Show all N lines» (a draft string) on the sixth, and the field never scrolls inside. Step 4 shows the link whole, wrapped at its tokens (an ordinary subscription link in 2 lines), no ellipsis. Step 3: a first fetch that fails temporarily (5xx such as 503, or 429 with a Retry-After of a few seconds) is retried for a few seconds under the same loader; a 429 asking for minutes or more is not waited out. If it still fails: step 3.1 (AS13, AP11, AM15). Step 3.1 (`FetchFailure`): the top as in step 3 (field, Paste, QR disabled, valid line at 40 %); in place of the loader, the title «Couldn't fetch the subscription» (fg), 4 below it the reason in a few words in body-s danger, never the address («Server unavailable (503)», «Too many requests (429)», «Timed out», «TLS handshake failed», «Not found (404)», «Rejected by the provider (403)» for the other 4xx, «Couldn't be fetched» for anything else), 4 below that «Retried every hour if kept» (body, muted-fg); 8 below, two full-width F1 secondaries of equal width, gap 12: Delete (delete_forever) left, Keep (check) right. No danger: this is not an F13 confirmation. Keep closes the container with the subscription added, empty, retried every hour; Delete removes it and closes. Closing step 3.1 any other way (×, Esc, scrim, swipe) opens the F13 dialog «Delete the subscription?» / «It couldn't be fetched.» / Cancel · Delete (`ExitDialog` with `work="failed"`; `work="checked"` is «Stop adding?» / «Nothing will be saved.» / Cancel · Stop, step 2.2): Delete deletes the subscription, Cancel returns to the step (AS16, AM18). Container title: Add configuration. Subscription details: see Flow A (screens-add-config-more.jsx: AS10, AS12, AP10, AM12, AM14) | `design/cross-platform/kit-controls.jsx` | `AddConfigStepper`, `ExitDialog` |
| K8 | Ping and protocol — ping thresholds, protocol colours | `design/cross-platform/kit-servers.jsx` | `ProtocolLine` (the ping is `Ping` / `pingColor` in `design/cross-platform/system.jsx`) |
| K9 | Status under the mascot — desktop simple and mobile, four states | `design/cross-platform/kit-servers.jsx` | `ConnectionStatus` |
| K10 | Provider choice — choose-provider: Auto, the line of servers left out of it, providers, the meta line | `design/cross-platform/kit-servers.jsx` | `AutoRow`, `LeftOut`, `LEFT_OUT`, `ProviderRow`, `ProviderList`, `PROVIDERS` |
| K11 | Server choice — choose-server: subscription summary, servers | `design/cross-platform/kit-servers.jsx` | `ServerRow`, `ServerList`, `SubscriptionSummary`, `SERVERS` |
| K12 | Advanced servers table — rows, groups, the Automatic chip, the left-out line under Auto | `design/cross-platform/kit-servers.jsx` | `TableRow`, `TableAutoRow`, `TableGroup`, `GroupHeader`, `AutoChip`, `ServersTableBody`, `TABLE_GROUPS` |
| K13 | Settings page — tabs, desktop setting rows, the phone's settings group (F19) | `design/cross-platform/kit-settings-page.jsx` | `SettingsTabStrip`, `SettingsTab`, `SETTINGS_TABS`, `SIMPLE_TABS`, `SettingRow`, `DescribedRow`, `SettingCard`, `SectionOverline` |
| K14 | Interface — mode, engine and the balancer strategies, language, theme, scale, Mimic to app | `design/cross-platform/kit-settings-interface.jsx` | `Segmented`, `ModeSegmented`, `EngineSegmented`, `MODE_OPTIONS`, `ENGINE_OPTIONS`, `SettingsSelect`, `LanguageDropdown`, `LanguageRow`, `LANGUAGES`, `ThemePicker`, `THEMES`, `ModeRow`, `ThemeRow`, `ScaleSlider`, `ScaleRow`, `MimicRow`, `InterfaceGroup`, `GeneralRows`, `BALANCER_STRATEGIES`, `BalancerStrategySelect`, `BalancerStrategyRow` |
| K15 | Connection — HWID, IPv6, UDP on desktop and phone, the balancer strategies on the phone | `design/cross-platform/kit-settings-connection.jsx` | `ConnectionRows`, `ConnectionRow`, `ConnectionGroup`, `CONNECTION_SETTINGS`, `CONNECTION_DEFAULTS` |
| K16 | Routing — Standard: toolbar, list sections, Block and Provider rules, the Add rule wizard, toast; Advanced: ordered groups, Rules with a 40 toolbar, input row, text; a rule's long value wraps | `design/cross-platform/kit-settings-routing.jsx` | below |
| K17 | Geo files — geodat: not downloaded, loaded, downloading, failed; the background-download switch, Wi-Fi only | `design/cross-platform/kit-settings-geo.jsx` | `GeoFilesCard`, `GeodatCard`, `GeodatStatus`, `GEO_FILES` |
| K18 | Split tunneling — rule type, app row, drawer and sheet | `design/cross-platform/kit-settings-split-tunneling.jsx` | `RuleTypeRow`, `AppRow`, `SplitTunnelingBody`, `SplitTunnelingFooter`, `WINDOWS_APPS`, `ANDROID_APPS` |
| K19 | DNS — Standard: the DNS server section; Advanced: providers, FakeIp, Domain Strategy, servers, own records; the phone screen | `design/cross-platform/kit-settings-dns.jsx` | `DnsStandard`, `DnsServerCard`, `AllowProvidersRow`, `FakeIpCard`, `DomainStrategyCard`, `DOMAIN_STRATEGIES`, `DnsHostsCard`, `DnsRecords`, `DnsRecordRow`, `PhoneDnsHostsRow`, `SAMPLE_RECORDS`, `DnsGroupContent`, `PhoneDnsGroup`, `PhoneDnsAdvanced`, `EngineTags` |
| K20 | About — versions, copying and the entry to Support diagnostics | `design/cross-platform/kit-settings-about.jsx` | `VersionsList`, `VersionRow`, `VERSIONS`, `SupportRow`, `AboutTab` |
| K21 | The phone's Routing and DNS screens — screen header, a block of link rows, Advanced, a rule | `design/cross-platform/kit-settings-phone.jsx` | `NavRow`, `NavGroup` (entries `routing`, `dns`, `logs`, `inspector`), `PhoneConnection`, `PhoneRoutingAdvanced`, `PhoneRuleRow`, `PhoneRulesBar`, `PhoneRuleInput`, `MOBILE_RULES_SELECTED` |
| K22 | Connection info — the advanced strip and the phone's card: server, time, addresses, protocol, traffic, status | `design/cross-platform/kit-info.jsx` | `ConnectionStrip`, `ConnectionSummaryCard`, `CONNECTION_SAMPLE`, `ADDRESS_STATES` |
| K23 | Logs — level, toolbar, table, row; on the phone a two-line row, the stream actions in the screen header | `design/cross-platform/kit-info.jsx` | `LogLevelSegmented`, `LOG_LEVELS`, `LogsToolbar`, `PhoneStreamActions`, `LogsTableHead`, `LogRow`, `LogsTable`, `PhoneLogRow`, `SAMPLE_LOGS`, `LEVEL_COLOR` |
| K24 | Routing Inspector — toolbar, connections table, row, the outcome in its outbound's colour; on the phone a two-line row, the stream actions in the screen header | `design/cross-platform/kit-info.jsx` | `InspectorToolbar`, `InspectorTableHead`, `InspectorRow`, `InspectorTable`, `PhoneInspectorRow`, `SAMPLE_CONNECTIONS`, `outcomeColor` |
| K25 | Record details — the right column in advanced and the phone's sheet: fields, message, engine note, copying | `design/cross-platform/kit-info.jsx` | `RecordDetails`, `DetailField`, `LogDetails`, `ConnectionDetails`, `DETAILS_COLUMN` |
| K26 | Diagnostics, step 1 — the provider as K10 choice rows, check addresses (F2 config fields that wrap), the warning, Run | `design/cross-platform/kit-support.jsx` | `DIAGNOSTICS_PROVIDERS`, `CHECK_ADDRESSES`, `ADDRESS_REMOVED`, `DiagnosticsProviderList`, `CheckAddressRow`, `CheckAddressesCard`, `DiagnosticsProviderStep` |
| K27 | Diagnostics, step 2 — progress, the head and a server row: waiting, checking, done, failed | `design/cross-platform/kit-support.jsx` | `DiagnosticServerRow`, `DiagnosticsListHead`, `DiagnosticsProgress`, `DiagnosticsList`, `sampleRun`, `RUN_FAILURES`, `RUN_PARTIAL` |
| K28 | Diagnostics, step 3 — summary, Save and Share, the provider's support link | `design/cross-platform/kit-support.jsx` | `DiagnosticsSummary`, `failureCounts`, `DiagnosticsActions`, `DiscardReportDialog` |
| K29 | Share your own server — QR code, link with copy, system Share | `design/cross-platform/kit-servers.jsx` | `SHARED_SERVER`, `ServerNameRow`, `QrCode`, `ShareServer` |

K16 exports, by the file's sections:

- outbounds and shared rows: `OUTBOUND`, `RULE_OUTBOUNDS`, `APP_OUTBOUNDS`, `OutboundSelector`,
  `OutboundChip`, `CatchAllRow`, `SectionCard` (`action`: a header control before the chevron, such as
  the Edit link), `SplitTunnelingLink`, `ImportExportHeader`;
- shared small pieces: `Section`, `Sections`, `Chip`, `ChoiceRow`, `ChoiceList`, `CountryMark`;
- Standard: `RoutingToolbar`, `StandardRouting`, `ROUTING_MODES`, `LIST_TITLE`, `ListRow`,
  `BlockRows`, `EntryRow`, `EntryRows`, `MoreRulesLine`, `PresetRow`, `ProviderRuleGroup` (a provider's group
  of rules: the 48 row with chevron, name, count and toggle; opened, its rules read-only in the same
  surface), `PriorityRow`, `STANDARD_ENTRIES`, `STANDARD_PROVIDERS`;
- the Add rule wizard (F12 drawer on desktop, F6 sheet on the phone): `AddRuleWizard`,
  `StepSegments`, `WizardTypeStep`, `WizardTextStep`, `WizardCountryStep`, `WizardFooter`,
  `COUNTRIES`; `ReconnectToast` (warning, Reconnect) and `UndoToast({ title, width })` (success, Undo:
  «Rule removed», or what a phone list's Edit mode removed), the two F8 app toasts, both with an
  action, so 5s, drawn with the `Toast` replica from `design/cross-platform/system.jsx`;
- Advanced: `OrderedGroupsList`, `ORDERED_GROUPS`, `ORDERED_GROUPS_COLUMN`, `ROUTING_RIGHT_ADVANCED`,
  `ORDER_NOTE`, `RULE_GROUPS`, `GroupRow`, `GroupsList`, `AdvancedGroupHead`;
- the rules table: `RulesCard`, `RulesToolbar`, `RulesTableHead`, `RuleRow`, `RulesTable`,
  `KindChip`, `RuleInputRow`, `ViewToggle`, `RulesTextEditor`, `SAMPLE_RULES`, `INVALID_RULE`,
  `NP3_RULES`, `LONG_RULE`.

Shared, with no card of their own:

- `design/cross-platform/base.jsx`: `Icon`, `T` (the S2 roles: `display`, `headline`, `title`, `label`,
  `rowTitle`, `labelS`, `overline`, `body`, `bodyS`, `code`, `codeS`, `micro`), `FONT`, `ART_DIR`, `XP`,
  the card scaffolding `Spec`, `SpecGrid`, `Specimen`, `SpecRules`, `SPEC_HEAD`, `SPEC_ROW`,
  `SPEC_CAPTION`, and the page's `XpSpec` / `XpScreen` (which sets a frame's `data-platform` from its
  id).
- `design/cross-platform/kit-shell.jsx`: `ScreenHeader({ title, actions })` (a pushed phone screen's header, used by K21, K23, K24; `actions` are the screen's own F1 ghost icon-btns 32 at the right edge, 16 apart so their 48 hit areas meet), `MobileNav` and
  `MOBILE_NAV_AREA` (the 120 container around the F5 pill), `ArtLayer`, `ArtGlyph`, and the frame
  boxes `FILL`, `DRAWER_BOX`, `SIMPLE_SCRIM` (308), `DESKTOP_DIALOG_BOX`, `MOBILE_OVERLAY_BOX`,
  `MOBILE_TOAST_BOX` and `MOBILE_TOAST_WIDTH` (the phone's toast, F8), `SimpleHome`, `AdvancedHome`,
  `MobileHome`, `Stage` (`platform="desktop"` opens the desktop scope for a card's specimen);
  `ScrolledToEnd({ short })` (a scrolled frame: the nearest scroller shows its end, or `short` px before
  it so the top cut falls between rows).
- `design/cross-platform/kit-servers.jsx`: `PICKED` (the selected look), `Flag`, `MENUS` (the F18
  menus of K10–K12).
- `design/cross-platform/kit-settings-shared.jsx`, loaded before the K13–K21 files: the setting text
  styles `SET_LABEL`, `SET_DESCRIPTION`, `SET_WARNING`, `SET_DANGER`, `SET_OVERLINE`, `SET_TITLE`,
  `ONE_LINE` (`SET_LABEL` is the row-title role; `CARD` is a `surface` fill, no ring, `--round-card`); `SettingNotes`, `SettingsLeadIcon`, `SettingsChevron`, `HWID_DESCRIPTION`; a list of
  field rows (K19, K26): `RemovableField({ remove })` (the field and the icon-btn that removes its row
  on the field's first line — `delete_forever` on desktop, `close` in the phone's Edit mode, none on the
  phone outside it) and `ListEditLink({ editing })` (the header's «Edit» / «Done»); the columns
  and stages `CONTROL_COLUMN`, `CARD`, `SET_SURFACE`, `SIMPLE_COLUMN`, `DESKTOP_ADVANCED_BODY`,
  `PHONE_COLUMN`, `SET_DRAWER_BODY`, `STAGE_SIMPLE`, `stageFor`; the routing rule helpers
  `OUTCOME_TAG`, `movesHere`, `parsedKind`, `RULE_CELL`, `RULE_VALUE`, `RULE_FILTERS`, `SELECTION_ACTIONS`.
- `design/cross-platform/kit-info.jsx`: `INFO_TABS` (the advanced Info page's tabs Logs and Routing
  Inspector, drawn by K13's tab strip), `PhoneRecordList` (the phone's list of K23 and K24 rows).
- `design/cross-platform/kit-support.jsx`: `DiagnosticsWizard` (the wizard in its container: the F12
  drawer on desktop, the F6 sheet on the phone).
- `design/cross-platform/screens-server-selection.jsx`: `SimpleServerHome`, `AdvancedServerHome`,
  `MobileServerHome`, `PHONE_SHEET_MAX` (675).
- `design/cross-platform/screens-settings.jsx`: `SettingsWindow`, `AboutPage`, `MobileSettings`.

Frames live in `design/cross-platform/screens-add-config.jsx`, `screens-server-selection.jsx`,
`screens-settings.jsx`, `screens-info.jsx` and `screens-support.jsx` (same folder) as `XP.screens.<id>`. A missing variant of a
UI-kit component goes into its card and its replica together.

**Flows** (`XP.flows.<id>` in `design/cross-platform/flow-<id>.js`, read by the page's `renderVals()`):

| prefix | flow | desktop simple 900×730 | desktop advanced 1180×730 | mobile 390×844 |
|---|---|---|---|---|
| A | Add Config («Добавление конфига») | AS0–AS20 | AP0–AP3, AP5–AP15 | AM0–AM23 |
| S | Server selection («Выбор сервера») | SS1–SS6 | SP1–SP4 | SM1–SM8 |
| N | Settings («Настройки») | NS1–NS7 | NP1–NP8 | NM1–NM8 |
| I | Connection info («Сведения о подключении») | — | IP1–IP3 | IM1–IM5 |
| D | Diagnostics for support («Диагностика для поддержки») | DS1–DS5 | DP1–DP3 | DM1–DM5 |

**Flow A — Add Config.** Frames around the stepper (K7), in `screens-add-config.jsx` and
`screens-add-config-more.jsx`; containers as in the stepper: the F12 drawer on desktop in both modes,
the F6 sheet without × on the phone.

- **Empty home (K3; AS0, AP0, AM0):** first start, or every provider deleted. The headline «No servers»
  (headline 20/28), 12 under it «Add your VPN subscription or your own config» (body 14/20, up to 300
  wide, `text-wrap: balance`), both centred in `strong-muted`; then one F1 primary «Add configuration»,
  no icon (Import Config is hidden). The text to the button is 24 on simple and mobile, 16 on advanced;
  on the phone the button spans the 300 column. Over the text the F4 mascot, disconnected, at 60 % and
  not pressable: there is nothing to connect to. No status bar, since there is no subscription. While
  the drawer is open on simple the body narrows to 288, the text wraps in a 256 column, and the button is
  hidden but keeps its place, so the mascot does not move.
- **QR scanner (phone):** AM8 the F20 camera; the primary is «Enter manually», Paste an icon button
  beside it. AM9 no camera access: the empty state with «Allow access». AM19 no camera, or another app
  holds it: the same empty state without the button, «Camera is unavailable»; «Enter manually» and Paste
  stay under the square.
- **Step 3.1 (AS13, AP11, AM15) and its exit:** the stepper's failed first fetch (K7). Closing it by
  ×, Esc, scrim or swipe opens the F13 dialog «Delete the subscription?», «It couldn't be fetched.»,
  Cancel · Delete (danger): Delete deletes the subscription, Cancel returns to the step (AS16 drawer
  over the simple window, AM18 sheet; advanced is as simple).
- **Link opened from outside:** a `glitchvpn://` link. No «Opened from another app» line. AS8 / AP7 /
  AM10 a subscription, AS14 / AM16 one server; the content is F19 blocks, a full-width secondary «Add»
  pinned to the bottom. A subscription is one block with the value row «Subscription»: its address
  masked as the host plus `********`, with show (`visibility_off`, `visibility` once shown) and copy.
  One server is two sections, each an overline over one F19 block: SERVER — «Name» (the name in body-s
  `fg`, 8 on its K8 protocol) and what the link sets, as value rows in code-s: Address (host and port),
  Security, SNI, Path; CONNECTION — «TLS fingerprint», the K14 select 32: the value from the link until
  another is picked, «From the settings» if the link names none. Add adds the server with the chosen
  fingerprint. Nothing is stored or fetched before Add; a subscription's Add continues into step 3 with
  the address still masked: AS15 / AM17, the field holds the masked address, never the link; a server
  is added at once. A subscription over http, or at an address on the user's network, is accepted: the
  confirmation shows step 2.3's warning (AS17, AP12, AM20) — the block's ring `accent-yellow` and, 4
  under the block, «insecure http link» (body-s `accent-yellow`); Add stays available. A link that
  carries several servers opens the stepper with them read, as after a paste (step 2.1 / 2.2, B-0278);
  it has no frame of its own. Closing — ×, Esc, scrim (phone: swipe, back, scrim) — has no dialog:
  nothing useful is done yet.
- **Subscription move (B-0023):** a provider's `new-url` or `new-domain` opens «New subscription
  address» (AS18, AP13, AM21: the F12 drawer; on the phone the F6 sheet without ×): a PROVIDER section
  with its name, an ADDRESS section with «Current» and «New», each masked as the details mask an
  address with show and copy, then two full-width secondaries, «Move» (`arrow_forward`) and «Keep
  current address» (`check`). Closing is Keep. A move that arrived over http (the stored address or the
  host that answered is http) is offered with the block ringed `accent-yellow` and «offered over an
  insecure http link» 4 under it, Move still available (AS20, AP15, AM23; the line is a draft until
  т54); a local new address is refused before anything is stored (AS19,
  AP14, AM22): the block's ring and the message «Can't move to a local address» in `danger`, no Move.
- **Routing link (B-0249):** `glitchvpn://routing/add/` adds a rule group of the user's own beside the
  providers' groups, with its own place in the order and its toggler; no merge and no conflict
  table. AS9, AP8, AM11, titled «Import routing profile» (the F12 drawer; on the phone the F6 sheet
  with `route`). It asks for one thing, a name: the label «Name» (label) and, 8 under it, the F2
  app-input, prefilled with the profile's own name when the link carries one. Under it, read-only, what
  goes into the group: a card (`surface`, `border` ring, radius 12, padding 12) in K22's rows of 24 —
  the label in label-s `muted-fg` at the left, the value in code-s `fg` at the right edge — Rules (the
  count), Geoip.dat and Geosite.dat (the host only), DNS through VPN and DNS bypassing VPN (the host
  only), Domain Strategy; no truncated addresses. Under the card every rule of the profile in a list:
  a row 32, padding 0 12, radius 12, `surface2`, as a rule in K16 — the kind chip (`KindChip`, a 72
  column), the value in code-s `fg` on one line with an ellipsis, the outcome in code-s in its
  outbound's colour. A rule that takes traffic out of the VPN (outcome direct, `app:`, `process:`, a
  CIDR such as `0.0.0.0/0` and `::/0`) is marked in the F5 warning's colour: an `accent-yellow` ring
  and `warning` 12 before the outcome (the slot stays on every row). Above the list the F5
  `ContentWarning` with their number, «N rules send traffic outside the VPN»; with none, no line. A
  long list scrolls in the body, «Add» is in the footer and does not leave; cancel is ×, Esc or the
  scrim. Nothing is written before the action.
- **Subscription details** (step 4 AS10, AM12; from the provider menu AS12, AP10, AM14): five sections,
  each an overline over one F19 block of value rows — SUBSCRIPTION (Address: host plus `********`
  until shown, then in full, wrapping; show and copy, copy confirms itself as F1 «copied»; and
  «Servers», the number of servers, the same as in the K11 summary — left out of the details under step
  4, whose facts grid already gives it), UPDATES («Updated», the time of the last fetch, with an
  icon-btn `reset` at the right — refresh now; it moved here from the K11 summary — and «Interval»,
  the K14 Segmented across the row «Auto | 1 h | 4 h | 12 h | 24 h», Auto by default: the provider's
  interval, 12 h without one; before the first successful fetch it retries every hour), ROUTING PROFILE (Address from the last response, Geoip.dat,
  Geosite.dat), DNS (Through VPN, Bypass VPN), CONNECTION (TLS fingerprint select 32, «From the
  settings» by default; the provider's choice overrides the setting). Addresses are code-s `fg`,
  wrapping, never cut. AM14 is scrolled to the end, the select open upward.
- The provider menu's Details: the menu AS11, AM13, AP9. In simple and on the phone Details replaces the
  provider list with the details and ← (AS12, AM14); in advanced the table's ⋮ opens them in a drawer
  without ← (AP10). Under step 4 of the stepper the same details come 24 under the facts grid, the
  address inside them and masked, the link line above the name not drawn; the container's body scrolls
  and Done stays behind the details (AS10, AM12; advanced is not drawn, it is as simple).

**Flow S — Server selection.** The home with a selected server, and the choice in two steps: the
provider, then its server. In simple both steps run in one F12 drawer (536) on the right — the servers
replace the providers, ← goes back; on the phone one F6 sheet without ×, by content up to 80 % (675).
The home stays under the flat `overlay` scrim, no blur. In advanced there is no separate choice: the
K12 table stands on the home. Selected and in-use rows are green (`accent-bg-green` and an
`accent-green` ring). The app has no user location anywhere: K9 names the server, and without a
connection its line is empty. The balancer strategies are set in Settings, one per engine (NP1, NM2);
Auto rows have no menu, and their caption names the strategy of the engine that runs the pool (Least
ping at xray, URL test at mihomo).

| step | name | frames |
|---|---|---|
| 1 | Home, not connected | SS1, SP1, SM1 |
| 2 | Home, connected | SS2, SP2, SM2 |
| 3 | Provider choice | SS3, SM3 |
| 4 | Server choice | SS4, SM4 |
| 5 | Share your own server | SS5, SP3, SM5 |
| 6 | Home, own server, not connected | SM6 |
| 7 | Home, own server, connected | SM7 |
| 8 | Auto, left-out servers | SS6, SP4, SM8 |

The page's frame list puts the phone's frames in the order SM1, SM2, SM6, SM7, SM3, SM4, SM5, SM8. Its
step rules cover steps 1–5 and 8; steps 6 and 7 have a label and the Mobile row's note, and no rule of
their own. SS6 is step 8, «Auto, left-out servers» («Auto, исключённые серверы»), the simple drawer
with the left-out line open; step 6 is phone-only (SM6).

Step rules:

1. **Home, not connected.** The F4 mascot at rest, under it K9: «Not connected» and an empty line for
   the place (the app does not know the user's location; the line keeps the height, so connecting moves
   nothing below). The F5 select-server-btn is the selected server: the flag, the name «Amsterdam 1» over
   `vpn_lock` 12 and «Glitch VPN», at the right in its own slot the K8 ping (1200 — `danger`). In
   advanced the K12 table stands in place of the button: Auto and the provider groups, one row under
   the pointer (hover `surface` on `bg`); the K5 details show a grey dot, «Not connected» and dashes.
2. **Home, connected.** The connected mascot, K9: «Connected» and the server's name «Amsterdam 1» —
   under Auto, until the core names the node, «Balancing across 30 servers». On the phone the status
   line holds the session timer in `accent-green`, below it the traffic. The button reads «Amsterdam 1»
   over `vpn_lock` 12 and «Mug VPN», the ping 87 in `accent-green` in its slot. In advanced the group
   the tunnel runs through stands first in the green in-use panel, its Automatic chip selected — the
   tunnel follows the group's balancer; the details show the duration, the protocol in its K8 colour,
   the traffic and the addresses with copy.
3. **Provider choice.** Change on desktop and the button on the phone open choose-provider (K10): the
   F12 drawer on the right, on the phone the F6 sheet without ×. Search over all servers, Auto,
   providers by last use; the provider of the current choice is green. The meta is the one most urgent
   fact in the K4 colour, one form in the drawer and the sheet.
4. **Server choice.** A provider's chevron changes the content of the same container: ← and the
   provider's name, choose-server (K11). The summary; the search; Auto «Least ping across Glitch VPN»
   — the strategy of the engine that runs the pool, no menu — selected as on the home; the servers by
   ping, the pings at one right edge.
5. **Share your own server.** Share in the ⋮ of one's own server (K11, K12) shows K29. In simple and
   on the phone Share replaces the My own servers list with «Share» and ← in the same drawer or sheet
   (SS5, SM5; on the phone the link has just been copied); in advanced the ⋮ of a table row opens a
   «Share» drawer without ← (SP3). No footer: ×, Esc and the scrim close it, on the phone swipe and
   back.
6. **Home, own server, not connected** (SM6, phone only). The home of step 1 for a server of the
   user's own, from the frame's code (`OWN_SERVER`): the select-server-btn has no country, so the
   flag's slot holds the neutral `public` glyph (F5), no `vpn_lock` mark, «My own servers» as the
   provider, the name and ping as in SM1; the server has no subscription, so there is no K4 status
   bar and nothing is reserved for it.
7. **Home, own server, connected** (SM7). The same with the connected mascot and K9 (the name and ping
   as in SM2).
8. **Auto, left-out servers** (SS6, SP4, SM8). Under Auto across all providers one engine holds the
   whole pool and does not take the links it cannot carry; the choice says so, not the home. Under
   the Auto row (K10 in the drawer and the sheet, K12 in the table) one line of 32, no fill or ring,
   body-s `muted-fg`: «3 servers left out» (4 under Auto; «1 server left out» for one). In simple and on
   the phone the text sits in Auto's name column and at the right the F19 glyph ⌄ (⌃ opened) in a 32
   slot; in advanced the chevron stands at the left in a 32 slot, as in a group head (arrow_forward_ios
   collapsed, ⌄ opened). A tap opens the line in place: the links by name, 32 each — flag 16, the name
   in body-s `strong-muted`, at the right the K8 protocol; collapsed by default, open in the frames.
   No links — no line. It is not a warning or a toast: Auto stays selected. Nothing is added to the
   home: the K9 status is still «Balancing across N servers». RU (approved, т55): «Исключён 1 сервер»,
   «Исключено 3 сервера», «Исключено 5 серверов». The replica marks the English copy as a draft pending
   the person.

**Phone home layout** (SM1, SM2, SM6, SM7; `design/cross-platform/screens-server-selection.jsx`). The
select column hangs from the bottom of the body, `MOBILE_COLUMN_BOTTOM` = 10 above the navigation's
120 container, and is `MOBILE_COLUMN` 370 wide (390 less 10 on each side): the F5 select-server-btn,
56, 361 wide and centred, and — only when the selected server's provider has a subscription — the K4
status bar `mobile-refill` 8 under it, 370 × 32. With the bar the bar's bottom stands at frame y 714
(bar 682–714, button 618–674); without one (an own server, SM6 and SM7) nothing is reserved for it and
the button's bottom stands at 714 (button 658–714). The mascot and K9 centre in the body above the
column. The K4 status bar is drawn only with a subscription: not for an own server, and not on the
empty home (K3).

K-card rules of the flow (from the cards in `design/cross-platform/kit-servers.jsx`,
`kit-shell.jsx` and `kit-settings-*.jsx`):

- **K2 rail:** 56 wide, full height under the window header, padding 8; `surface`, a `border` line at
  the right, no blur. Advanced has three destinations (home, `mobiledata_arrows` Info, settings), simple
  two (home, settings; simple has no Info screen, a move to simple from Info opens home). Items are 40
  squares, radius 8, 8 apart, icon 24; active — a `surface2` fill and the icon `accent-green`, inactive
  — the icon `fg`; no ring. The rail does not expand: no labels, always 56. At the bottom, 8 in, centred, the
  quick-theme-toggler: 40 × 40, a `border` ring, radius 8, icon 24; it shows the theme it switches to
  (`enable-light`: `main-dark-theme` and `light_mode`; `enable-dark`: `main-light-theme` and
  `dark_mode`; those two colours do not depend on the active theme). On the phone the F5 bottom
  navigation stands in a 120 container instead, always three items.
- **K9 status:** desktop simple — under the mascot, centred: the status in body-s `muted-fg`, 8 under
  it the server's name in headline 20/28 `fg`; mobile — «Connected» in body-s `muted-fg`, 8 on the
  timer code-s `accent-green`, 8 under it the name in headline, 8 under that the traffic in code-s
  `strong-muted` (`arrow_downward` 12 and the value, 24, `arrow_upward` 12 and the value). The status
  is `home.status`: Not connected · Connecting · Connected · Error; an error is `danger`. On desktop
  the session duration is in the K4 bar, not under the mascot. Without a connection the name line (28)
  and the traffic line (16) stay empty so nothing jumps. Connecting, connected and an error after
  connecting name the selected or connected server as the list does («Amsterdam 1»); the flag and a
  separator after it are gone, the country reads from the flag; the user's place is not written (that
  would need an IP geolocation request outside the tunnel). Under a balancer (Auto) it is the pool,
  «Balancing across 30 servers» (`connectionInfo.live.balancing`), until the core names the node; after
  that, the node's name. One headline line; a long name takes an ellipsis (F7).
- **K10 choose-provider:** a column, gap 8: the F2 search «Search by name, protocol or country» —
  no count: the list shows how many servers there are — the Auto row, the providers, always by last
  use; in the F12 drawer (body 504) on desktop, in the F6 sheet (body 358) on the phone. A two-line
  row 56, padding 8 12, radius 12, gap 12: the name in label 14/20, 4 under it the meta in body-s
  12/16. **Auto:** `vpn_lock` 16 centred in the
  32 column that the providers' ⋮ use, so names line up; «Least ping across all providers» (on a pool
  mihomo runs, «URL test across all providers») — the strategy of the engine that runs the pool, and
  the pool — and the ping. Auto has no menu: the balancer
  strategies are set in Settings, one per engine (K14, K15). Under Auto, when the engine leaves out links it
  cannot carry, the left-out line (`LeftOut`, Flow S step 8). **Provider:** ⋮ at the left (the provider's F18 options; for My own
  servers, the options of one's own configs), the name over the meta, the provider's best ping,
  `arrow_forward_ios` 12 centred in a 32 slot opens K11. After the ping every row has a 32 slot — the
  chevron for providers, empty for Auto and for a provider's servers (K11) — so the pings stand at one
  right edge. States: default a `border` ring; hover and pressed one step above the container
  (`surface2`, `surface3`); selected `accent-bg-green` and an `accent-green` ring, and hover and
  pressed mix into it at 50 % so it stays green under the pointer; rename — the F2 rename field in
  place of the name and meta, in focus, no message line.
- **K10 meta:** one fact, the most urgent, in the K4 colour: «traffic ended» `danger`; expiry under 4
  days «expires in 3 days» `danger`; under a week «expires in 6 days» gold (`accent-yellow`); then the
  traffic — 70–100 % «17 of 20 GB» gold, otherwise «2.3 of 30 GB» `muted-fg`; without subscription
  data (My own servers) the server count, `muted-fg`. Nothing after «traffic ended»: the refill date
  is in the K11 summary. No separators.
- **K11 choose-server:** the F12 drawer with ← and the provider's name on desktop, the F6 sheet with ←
  on the phone. Blocks 12 apart: the summary, the F2 search «Search in Glitch VPN», the list — Auto
  «Least ping across Glitch VPN» (the strategy of the engine that runs the pool, no menu; on a pool
  mihomo runs, «URL test across SecureNet VPN») and the servers 8 apart; in simple the
  servers are always sorted by ping. **Summary** (rows 8 apart): the K4 traffic scale (4, track
  `border` at 70 %) with «20 GB / 20 GB» code-s at the right, coloured by use as in K4; under it the
  status at the left and the refill at the right, body-s; under that three F1 secondary-icon 40 —
  `account_circle` and `help_center` at the left, `pulse` (measure ping) at the right, gap 12; the last
  line in body-s `muted-fg`: the provider's server count at the left («30 servers»), «Updated at 13:04
  26.08» at the right. Refreshing the subscription is not here: it is the UPDATES section of the
  details (`reset` and Interval). Summary states: normal — the scale and «Expires: …»; unlimited — only
  «Expires: …»; limit reached — the scale `danger`, «Limit (reached)» and «Expired» `danger`; with
  refill — as limit reached, the reset date in gold at the right («Expired», «refill 12.08»); payment
  required — one `danger` line «Payment required. Contact the provider»; insecure — a yellow line over
  the summary «Warning: the provider uses an insecure connection (http)». **Server row:** the flag
  16 — a server without a country shows `public` 12 in `muted-fg` in the same slot (see F5) — the name
  in label over the K8 protocol line, the K8 ping; a provider's servers have no ⋮, but the
  32 slot after the ping stays empty so the pings stand at Auto's edge; one's own server has ⋮ at the
  right (F18 options of one's own configs) and the rename state with the F2 field. States as in K10.
- **K12 table:** over it the search and the K5 head. Columns: Server 240 (flag 16, gap 8, name in
  label), ping 56 to the right, Protocol 120, Updated 80 to the right in code-s `muted-fg`, a ⋮ slot
  32; gap 24, padding 0 16 0 8 — 648 inside the 672 column (Figma's 264 was narrowed to 240 to fit).
  Every row has the ⋮ slot, even with no menu, so the columns do not move. The in-use panel goes 8 out
  of the column on both sides, so its rows stand exactly in the head's columns. A row is 40, radius 12,
  no ring; the table lies on `bg`, so hover is `surface`, pressed `surface2`; selected `accent-bg-green`
  and an `accent-green` ring. with options — ⋮ on one's own servers (F18 options of one's own
  configs); rename — the F2 rename field after the flag, in place of the columns Server … Updated (568), the ⋮ slot stays: a name is not edited in the 240 column (F2: a name is at least 200 wide). **Auto** 56: «Auto» over «Least ping across all providers»
  in body-s `muted-fg` (the strategy of the pool's engine, from Settings; on mihomo «URL test across all providers»), the ping, the protocol, «-», an empty ⋮
  slot: Auto has no menu. Under it, when links are left out, the table variant of the left-out line (Flow S step 8). **Group:** a 48 head — `keyboard_arrow_down` (open) or `arrow_forward_ios`
  (collapsed) 12 in 32; the name in label `strong-muted` and «30 servers» in body-s `muted-fg`; a 1px
  `border` line over the rest; the chip; ⋮ with the provider's options; gap 12. A collapsed group is
  only its head; groups are 16 apart. In use — the group the connection runs through: an
  `accent-bg-green` panel, an `accent-green` ring, radius 12, padding 8. **Automatic chip:** 24, radius
  8, padding 0 8, label-s; default `bg` and a `strong-muted` ring and text; hover `surface`; pressed
  `accent-bg-green`; selected `accent-bg-green`, ring and text `accent-green` — the tunnel runs through
  the group's balancer. The caption is always «Automatic».
- **K29 share:** Share is in the ⋮ of one's own server (F18; K11, K12) and only there: a provider's
  servers have no ⋮, and the app does not hand out their links. Contents: the QR code, 240, centred in
  the column — dark modules on a light backing in every theme (`--qr-ink`, `--qr-paper`, see Colour
  tokens), quiet zone 20, radius 12, a `border` ring. 24 under it one F19 block: the value row
  «Server» (the name in body-s `fg`, 8 on its K8 protocol) and the value row «Link» (the whole link in
  code-s `fg`, wrapping, never cut), at the right of Link two icon-btn 32, 8 apart: `copy` (confirms
  itself, F1 «copied», no toast) and `share` (hands the link to the system Share). The link is the one
  the server was added from, with the name the user gave it. It holds the server's key: it leaves the
  device only by copy, share or someone else's camera on the screen. No «Done»: the drawer closes by
  ×, Esc and the scrim, the sheet by swipe, back and the scrim; ← goes back to the list.
- **K14 balancer strategy:** one per engine, for the pools that engine runs — across all providers and
  inside one. Auto rows (K10–K12) have no strategy menu; their caption names the strategy of the engine
  the pool runs on («Least ping across all providers»). Desktop advanced: under Engine one row per
  engine, «Xray balancer strategy» and «Mihomo balancer strategy» (`vpn_lock`), each a select
  (`BalancerStrategySelect`, 32: the desktop's control height) in a 360 column, the label naming the
  engine. Under Engine Auto both rows
  stand, one under the other; with an engine pinned, only its
  row (Amnezia-WG takes Xray's strategies, so it shows the Xray row). Simple has no rows of its own, as
  it has no Engine: the ones chosen in advanced apply. Phone: there is no engine control, so both rows
  (`BalancerStrategyRow`) are the last of the CONNECTION group, Xray then Mihomo — the value at the
  right and ⌄, opening in place with F18 items, as Language does. Xray: Default, Least ping, Random,
  Round robin, default «Least ping». Mihomo: URL test, Fallback, Load balance, Load balance (hash),
  default «URL test», the engine's own strategy. The current one has `check` `accent-green`. The row
  labels are proposed on the page; the person approves the text.
- **K15 connection:** desktop (advanced only): three described rows (HWID, IPv6, UDP). On the phone
  the CONNECTION section is one F19 block: Share HWID to providers, Disable IPv6, Disable UDP (rows
  56 with an icon, a label, a description line and a toggler; UDP's line in `danger`: «Breaks QUIC,
  DoH and WebRTC»), and last Xray balancer strategy and Mihomo balancer strategy (K14), 48 rows with
  the value and ⌄. The Routing and DNS links are the next block, 24 below (K21).
- **K20 about:** four rows centred in the body, 400 wide, gap 16: Glitch VPN, Xray-Core, Mihomo,
  Amnezia-WG (NS7, NP7 show Mihomo 1.19.15). A row is 40, padding 0 12, radius 12, `surface`: the name
  in label at the left, «ver. 1.0.1» in code-s `strong-muted` at the right, then `copy` 16 in a 24
  slot. A version the engine did not report reads «ver. —» in `muted-fg` and there is nothing to copy:
  the slot is empty. Copying is confirmed by the icon itself, no F8 toast: `copy` turns into `check`
  `accent-green` for 1s. Simple and advanced are the same. The Support row is in Flow D.

**Flow I — Connection info.** The destination of Info, the second item of the rail in advanced and of
the bottom navigation; simple's rail has no Info. Simple has no info screen of its own: connection
details are Details in the status bar, support is Settings › About › Support (flow D).

- **Advanced:** rail 56 with Info active, no status bar. Body 1104: the K22 strip 56, the K13 tabs
  «Logs | Routing Inspector» 40, the toolbar 56, then the table to the window's bottom, scrolling on
  its own. A click on a row opens the K25 details column at the right — an advanced inline panel like
  K5's details column, not a drawer: the table narrows to 760 beside the 344 column (a `border` line on
  its left, no scrim) and stays live and selectable. Steps 1 and 4 are not drawn separately: the strip
  is in every frame, and the inspector without a selection is IP3 without the column. IP3's inspector
  is on Mihomo, with the RULE column.
- **Mobile:** header 100; the Info screen is one scrolling page in the 358 column with the floating
  navigation, Info active: the K22 connection card and, 24 under it, an F19 block of two link rows «Logs»
  and «Routing Inspector» (›). Logs and Routing Inspector are their own screens with the ← header (K21);
  pause, Clear and Share are three F1 icon-btns 32 in that header, at the right edge, 8 apart
  (`ScreenHeader` `actions`, `PhoneStreamActions`). The Logs toolbar is two lines: the log level full
  width, under it the F2 compact search on a line of its own across the column; the inspector's is one
  line, the search, without the level. Details are the F6 sheet without ×, by content up to 80 % (675). The phone
  inspector is shown on Xray-Core: no rule, the engine note instead.
- The inspector runs only while its tab or screen is open; logs are switched off by the level Off. A
  copy is confirmed by the button itself (F1 «copied»), no toast.

| step | name | frames |
|---|---|---|
| 1 | Connection info | IM1 (on advanced, the strip in every frame) |
| 2 | Logs | IP1, IM2 |
| 3 | Logs, record open | IP2, IM3 |
| 4 | Routing Inspector | IM4 (on advanced, IP3 without the column) |
| 5 | Routing Inspector, connection open | IP3, IM5 |

Step rules:

1. **Connection info.** The K22 strip, 56, under the window header across the body: flag, «Amsterdam 1» and
   «Netherlands», the session timer, «IPv4» and «IPv6» — each its own slot with a label-s `muted-fg`
   label before the value, the K8 protocol «vless xhttp», downloaded and uploaded with 12 icons, and at
   the right edge the status in label-s, «Connected» in `accent-green`. Slots 24 apart, no vertical
   lines or separator glyphs. On the phone the Info screen is the K22 connection card: the title
   «Connected» and «label — value» rows of 24 with no zebra; the card does not collapse; below it, 24
   apart, the F19 block of link rows «Logs» and «Routing Inspector» (›). Without a connection the values are «-», with no
   server selected «Server not selected»; an address the core did not report is the
   `connectionInfo.address` phrase under its label.
2. **Logs.** The «Logs» tab is active (K13). The toolbar is one 56 line, every control 32 on one axis:
   «Log level» and the K14 Segmented «Off | Errors | Info | Debug» (−1 / 0 / 1 / 2, Off by default),
   Info selected, green; the F2 compact search «Search logs», pause, Clear, Share. The K23 table: an
   overline head TIME, LEVEL, COMPONENT, MESSAGE; rows 32 in code-s with no zebra, the level in its
   colour — error `danger`, warning `accent-yellow`, info `accent-blue`, debug `strong-muted`; at Info
   there are no debug rows. The message on one line with an ellipsis. The frame starts at the top of
   the list, one row under the pointer.
3. **Logs, record open.** A click on a row marks it `PICKED` — the height does not change — and opens
   the K25 details column at the right, 344 wide, a `border` line on its left, no scrim: the table
   narrows to 760 and stays live. In the column a 32 header with the record's time and × (icon-btn);
   the fields Level and Component as 20 rows; the message in code 14/20 in full, wrapping, not in an
   input; the time is not repeated as a field. At the bottom «Copy JSON» — an F1 secondary compact
   with `copy`; after a copy the icon turns into `check` `accent-green` for 1s. × and Esc close the
   column. On the phone — the F6 sheet without × with the same fields and «Copy JSON» full width at the
   bottom.
4. **Routing Inspector.** The «Routing Inspector» tab: the open tab or screen switches the inspector
   on, leaving it switches it off, so there is no memory warning. The toolbar has no log level:
   «Search hosts», pause, Clear, Share. The K24 table: TIME, NET, HOST, SOURCE, INBOUND, OUTBOUND, RULE;
   rows 32 in code-s; the outbound is the core's tag in its K16 colour: proxy and proxy-2
   `accent-green`, direct `accent-blue`, block `accent-pink`. The RULE column exists only while the
   engine reports the rule (Mihomo); on Xray-Core it is absent and HOST and SOURCE share its width. On
   the phone a 48 row in two lines: the host with its port over the time, the network and the outbound.
5. **Routing Inspector, connection open.** A click on a connection opens the K25 column, on the phone
   the F6 sheet: the host in the header; Port, Network, Source, Inbound, Outbound in the outbound's
   colour, Engine, Time, Rule. The core reports the rule only on Mihomo; on Xray-Core, in place of the
   value, one body-s `muted-fg` line «Not reported by Xray-Core». «Copy JSON» at the bottom.

K-card rules of the flow (from the cards in `design/cross-platform/kit-info.jsx`):

- **K22 strip:** across the 1104 body under the window header; 56, padding 0 24, slots 24 apart on one
  axis, a 1px `border` line under it. Flag 16×12, server name body-s `fg` and country body-s
  `muted-fg` 8 apart; `avg_time` 12 and the session time code-s; «IPv4» and «IPv6» each a slot, label
  label-s `muted-fg` 8 before the code-s value; the K8 protocol; `arrow_downward` 12 and downloaded,
  `arrow_upward` 12 and uploaded (icon and value 4 apart). Session values only while connected,
  otherwise «-» in `muted-fg`, as in K5. With no server selected the server slot says «Server not
  selected» in body-s `muted-fg` and the protocol slot is gone. A long server name and an address give
  way first — one line, ellipsis.
- **K22 addresses and status:** the core reports each family separately (`onExternalIpChanged`). Until
  an address arrives its value is the `connectionInfo.address` phrase in body-s `muted-fg`: «Not
  reported yet», «Not available on this engine», «Off for this session», «Could not be checked»; the
  IPv4 / IPv6 label says whose phrase it is. Status is `connectionInfo.state`: Connected
  `accent-green`, Connecting and Disconnecting `accent-yellow`, Error `danger`, Disconnected
  `muted-fg`.
- **K22 phone card:** the K13 setting card (`surface`, `border`, radius 12, padding 12) with a 32 header
  — `mobiledata_arrows` and the status word in label in its colour. It does not collapse: it is the
  screen's main content. Under the header, 8 apart, rows of 24 with no fill and no zebra: the label
  label-s `muted-fg` at the left, the value at the right edge — names body-s `fg`, the country with
  its flag, the K8 protocol, addresses, traffic and time code-s. Provider, Server Name, Country,
  Protocol, IPv4, IPv6, Downloaded, Uploaded, Duration always; without a connection a session value
  reads «-» in `muted-fg`, as in the strip and K5. A balancer pool —
  «Balancing across 4 servers» (`connectionInfo.live.balancing`) in place of the server name, no
  country. No server selected — «Server not selected» body `muted-fg`.
- **K23 level and toolbar:** one 56 strip, padding 0 24, a `border` line under it; every control 32 on
  one axis, 12 apart: «Log level» label `muted-fg` and the K14 Segmented, the F2 compact search «Search
  logs» across the remaining width, icon-btn pause, F1 secondary compact «Clear» with
  `delete_forever`, icon-btn `share`. Levels are `setLogsVerbosity`: Off −1 (the default: no logs),
  Errors 0, Info 1 (with warnings), Debug 2. The selected one is K14's green; the options have no
  colours of their own. There is no separate logs switch — Off is it. Pause holds the stream, its icon
  turns into `play_arrow`; Clear empties the list with no dialog; Share hands the list to the system.
  The search narrows rows by component and message; it has no warning or error.
- **K23 table:** head 24, overline `muted-fg`, a `border` line under it: Time 88, Level 56, Component
  136, Message the rest; gap 24, padding 0 16 like the rows. The table is inset 8 from the edges so a
  selected row's ring does not touch the edge. Row 32, padding 0 16, radius 12, code-s, each value one
  line with an ellipsis: time `muted-fg`, the level as the core writes it, lower case, in its colour;
  component `strong-muted`, message `fg`. Rows stacked with no gap on `bg`, no zebra; hover `surface`;
  selected `PICKED` with the ring all round, the height unchanged. The list scrolls under the head;
  nothing scrolls sideways.
- **K23 phone:** the Logs screen is its own, with the ← header (K21); pause, Clear (`delete_forever`)
  and Share are icon-btns 32, 8 apart, at the right edge of the header. The toolbar is two lines 12
  apart (padding 12 16): «Log level» and the level across the remaining width; under them the F2
  compact search on its own line across the column (F2, «Width and wrap»: at most one icon-btn beside a
  field). A `border` line under the toolbar; the list scrolls under it. Row 48, padding 8 12, radius 12,
  two code-s lines: time `muted-fg` and the level in its colour 8 apart, under them the message `fg` on
  one line with an ellipsis. The component and the whole message are in the details sheet (K25).
- **K24 inspector:** the Routing Inspector tab or screen switches the core's inspector on
  (`setConnectionInspector`), leaving switches it off: it cannot be left running in the background,
  so there is no memory warning. The toolbar is the logs' 56 strip without the level — the level
  drives logs, not the inspector: the F2 compact search «Search hosts», pause, Clear, Share.
- **K24 table:** overline head Time 88, Net 32, Host 152, Source 136, Inbound 64, Outbound 72, Rule the
  rest; gap 8. Row 32, padding 0 16, radius 12, code-s on one line with an ellipsis: time and network
  `muted-fg`, host:port `strong-muted`, source and inbound `fg`, the outbound — the core's tag (proxy,
  proxy-2, direct, block) in its K16 colour: proxy `accent-green`, direct `accent-blue`, block and a
  rejected connection `accent-pink`; the rule `fg`. The Rule column exists only while the engine
  reports a rule — Mihomo. On Xray-Core it is absent, and Host and Source share its width (3 : 2).
  Hover `surface`, selected `PICKED`, the height unchanged.
- **K24 phone:** the Routing Inspector screen is its own, with the ← header (K21); pause, Clear and
  Share are icon-btns 32 in the header, as in Logs. The toolbar is one line: the F2 compact search
  across the column. Row 48, padding 8 12, radius 12, two code-s lines: host:port
  `fg` with an ellipsis, under it time and network `muted-fg` and the outbound in its colour — slots 8
  apart.
- **K25 advanced column:** a click on a row selects it and opens the 344 column at the right — an
  advanced inline panel, like K5's details column, not a drawer: a 1px `border` line on its left, no
  fill, scrim or shadow. The table narrows to 760 and stays live: a click on another row changes the
  column's content. Padding 16, gap 12. Header 32: the record's name in code 14/20 `fg` with an
  ellipsis — a log's time, a connection's host — and the icon-btn × at the right; × and Esc close the
  column. Pinned at the bottom, the F1 secondary compact «Copy JSON» with `copy`: after a copy the icon
  turns into `check` `accent-green` for 1s, the label stays (F1 «copied»), no toast.
- **K25 fields:** rows of 20, 12 apart: the label label-s `muted-fg` in a 96 column, 8, the value in
  code 14/20 `fg` on one line. The level and the outbound in their colours (K23, K16). A log: Level,
  Component, Message. The time is the record's name in the header and is not repeated as a field. The
  message stands under its label, 4 apart, and wraps in full, with no input field. A connection: Port,
  Network, Source, Inbound, Outbound, Engine, Time, Rule. The core reports the rule only on Mihomo; on
  Xray-Core the value's place holds one body-s `muted-fg` line «Not reported by Xray-Core».
- **K25 phone:** the same fields in the F6 sheet without × (swipe, back, scrim): the title is the
  record's name in F6's title role, wrapping to 2 lines of 32 characters with no ellipsis (a host
  drops its brackets and port); by content up to 80 % (675). «Copy JSON» is the
  sheet's footer, an F1 secondary full width, with the same «copied».

**Flow D — Diagnostics for support.** Diagnostics collects a report on a provider's servers for that
provider's support. The entry is Settings › About › Support; on simple it is the only way to support:
its rail has two items, home and settings. The «Diagnostics» wizard has three steps — the provider and
the check addresses, the run, the result — in the F12 drawer on desktop in both modes and in the F6
sheet without × on the phone, over the About tab. Nothing starts on its own; checks go only through
the server being checked; the connection drops for the run and returns to the selected server; the
report leaves the device only by Save or Share.

- **Desktop simple:** the About tab (NS7) under the F12 drawer «Diagnostics», 536, the scrim over the
  body; the two-item rail. The provider is Glitch VPN, which has a support-url.
- **Desktop advanced:** the same About tab (NP7) and the same drawer, the scrim over the tab. The
  provider is SecureNet VPN, 50 servers, no support-url. The expanded addresses are not drawn — they
  are as in simple.
- **Mobile:** the settings home scrolled to ABOUT (NM2), over it the F6 sheet «Diagnostics» without ×,
  by content up to 80 % (675). The provider is My own servers: own configs never have a support-url.
  DM5 is the addresses' Edit mode, the sheet's body scrolled down to them, the toast over the sheet.

| step | name | frames |
|---|---|---|
| 0 | Entry | NS7, NP7, NM2 |
| 1 | Provider | DS1, DP1, DM1 |
| 2 | Check addresses | DS2, DM2; DM5 the Edit mode, an address just removed |
| 3 | Run | DS3, DP2, DM3 |
| 4 | Result | DS4 (with the support link), DP3, DM4; DS5 closing without saving |

Step rules:

0. **Entry.** Settings › About › Support: under the K20 versions a «Support» row with the F1 secondary
   «Collect diagnostics» — on simple and advanced in the 400 column (NS7, NP7), on the phone the ABOUT
   section at the end of the settings home (NM2). Only the user starts a run: it never starts by itself.
   The button opens the «Diagnostics» wizard — the F12 drawer on desktop, the F6 sheet without × on the
   phone; the step indicator is Add rule's, three bars.
1. **Provider.** Providers as K10 choice rows, My own servers too; one is chosen, the chosen one green
   with a check. Under the list the collapsed card «Check addresses» (K17) and the F5 warning «The VPN
   disconnects during the run»: the core holds one session, so a live connection drops for the run and
   then returns to the selected server. At the bottom the F1 primary «Run», full width.
2. **Check addresses.** «Check addresses» expanded: six default addresses — generate_204 at Google and
   Cloudflare, connecttest.txt at Microsoft, captive at Apple, and the exit address echo for IPv4 and
   IPv6 — as F2 config fields, each address wrapped at its tokens and seen whole, each field with its
   own message line; below them «Add address». Removal on desktop is the icon-btn `delete_forever` on
   the field's first line. On the phone each field takes the card's whole column (334) with no removal,
   and the card's header carries «Edit»: in the Edit mode each field has the icon-btn × on its first
   line and narrows to 294, the link reads «Done» (DM5); × removes the address at once, with no dialog,
   and the toast «Address removed» with Undo, as a removed K16 rule. Each address is
   requested only through the server being checked and never directly, so none of them sees the
   user's address. The frame is from the top of the step: the expanded card goes under the footer
   with «Run».
3. **Run.** First a ping of all the provider's servers without connecting, then a connection to each in
   turn and, through it, each check address. A progress line «12 of 30 servers», under it the servers
   one per row: Waiting in `muted-fg`, the one being checked the F1 loader, done — ping, connect time
   and «6/6» in code-s, failed — the reason in a few words in `danger`. The list keeps the server being
   checked in view, the progress stays in place. The F1 secondary «Stop» ends the run at once: the
   connection returns to the selected server and the wizard goes to the result with what was
   collected. × and Esc during the run (on the phone, which has no ×, swipe and back) do the same:
   they stop the run and lead to the result; nothing closes and nothing is lost. The run does not
   continue in the background.
4. **Result.** The summary «28 of 30 servers answering» and the failures by kind, under it the rows with
   results; the connection has already returned. Nothing leaves the device before Save or Share: on
   desktop Save is primary and Share secondary, on the phone the other way round. The report is one
   JSON: app, core and engine versions, OS, routing mode, the provider's name; for each server its
   name, protocol, host, ping, the connection outcome, each check and the exit address; the core's log
   for the run at Debug, sanitised by construction. It holds no keys, UUIDs, passwords, subscription
   address, other providers or HWID. «Open provider support» is an external F1 link, only when the
   provider set a support-url (DS4). A stopped run writes «Stopped at 12 of 30 servers» under the
   summary, and the list holds only the servers checked. Closing the result (×, Esc, scrim; on the
   phone swipe and back) while the report is neither saved nor shared opens the F13 dialog «Discard
   the report?» with «Cancel» and «Discard» (danger), DS5; after Save or Share × closes at once.

K-card rules of the flow (from the cards in `design/cross-platform/kit-support.jsx`,
`design/cross-platform/kit-settings-about.jsx` and `design/cross-platform/kit-servers.jsx`):

- **K20 Support:** the entry to diagnostics for a provider's support (K26–K28): the «Support» row with
  the F1 secondary «Collect diagnostics». Diagnostics itself starts nothing: a run begins only with
  «Run» in the wizard. Desktop — 24 under the versions in the same 400 column: a 56 row, `surface`,
  radius 12, padding 8 8 8 12, the label in label at the left, the 40 button at the right edge — like
  Change on select-server-btn; simple and advanced are the same. Phone — the ABOUT section at the end
  of the settings home: an F19 group of one 48 row — `support_agent`, «Support» and an F1 secondary
  compact 32 at the right edge.
- **K10 choice:** the same provider row in a single choice of a provider (diagnostics, K26): no ⋮, ping
  or chevron; the selected one has `check` 16 `accent-green` in the 32 slot at the right. The meta is
  the same one fact.
- **K26 provider:** providers are K10 rows in the choice variant, 8 apart, My own servers too: one is
  chosen, the chosen one green with a check. The run starts only by «Run» — an F1 primary full width at
  the bottom, the drawer's and the sheet's footer; the button is inset 3 at each side so the
  aberration stays in the column.
- **K26 check addresses:** a section card «Check addresses» like Geo files (K17): collapsed by default
  (⌄); expanded (⌃) it shows the addresses 4 apart and under them the F1 link with icon «Add address».
  Desktop: an F2 config field and an icon-btn `delete_forever` 32 on the field's first line, always.
  Phone: a 48 header and 12 inset; a row is the field alone across the card's 334, with no removal.
  The expanded card's header carries the F1 link «Edit» before ⌃ (a draft string): in its mode each
  field has the icon-btn × (`close`) 32 on its first line, 8 from it, and narrows to 294; the link reads
  «Done» and leaves the mode. × removes the address at once, with no dialog: the F8 success toast
  «Address removed» (a draft string) with Undo, K16's `UndoToast`, 5s (DM5). The list is visible and
  editable, like the geo addresses. An address is seen whole (F2, «Width and wrap»): the field wraps it
  at `/ . : ,`, grows by lines of 20, does not scroll or cut. Every field has its own message line,
  always reserved, so the addresses stand 4 apart and show 24 apart. An address that does not read: a
  `danger` ring and, in the message line, «Not an http or https address» (a draft string; the budget by
  the field's width: on the phone 334 — 52 characters, in the Edit mode 294 — 48).
- **K26 warning:** under the card the F5 warning in the content: `accent-bg-yellow`, ring and text
  `accent-yellow`, padding 12, radius 12, `warning` 16, body-s; a few words, «The VPN disconnects during
  the run».
- **K27 run:** under the indicator the progress line «12 of 30 servers» in body-s `muted-fg` — no bar of
  its own; the only bar is the step indicator's. Below, the head and the provider's servers one per
  row; the list scrolls by itself, the progress stays. The pings are measured without connecting
  (measurePings). The list keeps the server being checked in view; the cut at the top falls between
  rows. At the bottom the F1 secondary «Stop», full width: the run ends at once, the connection
  returns to the selected server, and the wizard goes to step 3 with what was collected. × and Esc
  during the run (on the phone swipe and back; the sheet has no ×) do the same: they stop the run and
  lead to step 3; the wizard does not close, and what was collected is not lost. The run does not
  continue in the background.
- **K27 row:** 40, padding 0 12, radius 12, no ring or zebra: flag 16, 8 to the name in body `fg` on one
  line with an ellipsis, then the state. Head 24: overline `muted-fg` SERVER, PING, CONNECT, CHECKS, a
  `border` line under it; columns 56, 72, 56, 12 apart, numbers right-aligned. Waiting — body-s
  `muted-fg`. Checking — the F1 loader. Done — the K8 ping in its level colour, connect time in code-s
  with ms in `muted-fg`, checks passed «6/6» — all in `accent-green`, some («4/6») in `accent-yellow`.
  Failed — the reason in a few words, body-s `danger` («Timed out», «TLS handshake failed»). A state
  that is not a result takes all three columns from the right edge.
- **K27 what leaves the device:** the results accumulate in the report on the device; only the user
  sends it out — Save or Share on step 3.
- **K28 result:** the summary «28 of 30 servers answering» in the title role; under it the failures by
  kind: the kind label-s `muted-fg`, 8 to the count code-s `danger`, kinds 24 apart; no failures, no
  line. Below, the same K27 rows with results, from the top of the list. The connection has already
  returned to the selected server. A stopped run: under the summary a body-s `muted-fg` line «Stopped
  at 12 of 30 servers» — checked out of all the provider's servers; the list holds only those checked.
  Closing step 3 (×, Esc, scrim; on the phone swipe and back) while the report is neither saved nor
  shared opens the F13 dialog «Discard the report?» with «Cancel» and «Discard» (danger). After Save
  or Share × closes at once, with no dialog (DS5). The dialog is `DiscardReportDialog` (K28).
- **K28 actions:** two F1 buttons of equal width, gap 12, the main one at the right. Desktop: Share
  secondary, Save primary (the save-file dialog). Phone: Save secondary, Share primary (the system
  Share). «Open provider support» — the F1 link in its external form (`arrow_outward` 12) above the
  buttons, only when the provider set a support-url; it opens the browser on a tap. My own servers
  never have it.
- **K28 report:** one JSON file: app, core and engine versions, OS, routing mode, the provider's name;
  for each server name, protocol and host, ping, the connection outcome (time, or the failure's kind
  and code), each check's status and time, the exit address; the core's log for the run at Debug,
  sanitised by construction. No keys, UUIDs, passwords or subscription address, no other providers, no
  HWID.

**Flow N — Settings.** Frames in `screens-settings.jsx`; the step rules are `design/cross-platform/flow-N.js`.
Both depths, Standard and Advanced, edit one data set: the ordered list of rule groups (My rules and each
provider's group) and Catch All. Standard is a projection: what it cannot show is not deleted but
counted as the F1 link «N more rules in Advanced mode». Layout: at most one container level inside a
page; a section is an overline and rows; primary sections do not collapse; controls of one row share
one height and one axis; paddings only 24, 12 and 8, card padding 16 (12 on the phone), the page's side
padding 24 on desktop and 16 on the phone; a frame shows the initial scroll, except the scrolled
steps, whose cut falls between rows. Adding in Standard is the «Add rule» wizard (F12 drawer on
desktop, F6 sheet without × on the phone). Edits apply on the next connection: while connected, the F8
toast «Applies on next connection» with «Reconnect» (K16). Selected is green everywhere; an outbound
choice takes its outbound's colour.

| platform | frames |
|---|---|
| desktop simple (rail of two, tabs without Connection, a 640 column centred under the tabs, the status bar below; Routing and DNS are Standard: no Catch All, Geo files, Import/Export or table) | NS1 General, NS2 Routing Standard, NS3 Add rule type, NS4 Add rule country, NS5 Add rule site, NS6 DNS Standard, NS7 About |
| desktop advanced (five tabs, no status bar; Routing and DNS are Advanced: the groups column 256 between 24 insets and the content column inset 24, each scrolling by itself) | NP1 General, NP2 Connection, NP3 Routing table, NP4 Routing text, NP5 Split tunneling, NP6 DNS, NP7 About, NP8 Routing with Geo files expanded |
| mobile (header 100, one scrolling page in the 358 column, F5 navigation of three; a section is an overline and one F19 block 12 under it, blocks 24 apart; Routing and DNS are screens of their own with the ← header (K21); Mode in INTERFACE sets their depth) | NM1 Interface, NM2 Connection, NM3 Routing Standard, NM4 Add rule type, NM5 Add rule app, NM6 DNS Standard, NM7 Routing Advanced text, NM8 Routing Advanced table |

K-card rules of the flow (from the cards in `design/cross-platform/kit-settings-*.jsx`):

- **K16 Advanced rules:** the Rules card's toolbar is a 40 row — the title, the F2 compact search at a
  fixed 240, «Table | Text», the chevron; every control 32 on the row's centre line. Under it, 8 apart,
  the filter chips or «3 selected» with Direct, Proxy, Block, Delete, wrapping at the card's edge: the
  search gives them no width. A rule's value is not cut (F2, «Width and wrap»): it wraps at `/ . : ,`
  and the row grows by lines of 16, the checkbox, type, outcome and actions staying on the first line;
  an error under the row starts at the type column, its budget by the row's width, and is not cut. The
  input row is always open: the F2 field in code across the row with its own message line (the parse
  error stands in it), under it the type chip and the outcome selector 32; Enter adds, the keys 1
  Direct, 2 Proxy, 3 Block, Enter Add are written under the row. Editing a rule is the same row in its
  place, × and ✓ at the end of the chip row. Text: an editor with line numbers, a line wraps at its
  tokens, an error with its mark and message across the text column's width, not cut; Save is disabled
  beside Cancel.
- **K17 geo files:** a geodat is a 40 header row, the file's name in label at the left and, at the right
  edge, the refresh — an F1 secondary-icon 40 (`reset`) that turns into the loader (3 bars) while the
  file downloads. The refresh is on the header row, off the field's line. 8 under it the URL in the F2
  config field across the full width, wrapping over as many 20 lines as the address needs (32, 52, 72
  …) and never cut; the field has no message line, the status takes its place. Then the status line.
  The bar's 4 line is reserved in every state, so the status does not move when a download starts or
  ends. Statuses: not downloaded — «Not downloaded yet», body-s `muted-fg`; loaded — «Updated
  02.08.2026 14:01» with the size «32 MB» in code-s at the right; downloading — the bar (track
  `surface3`, fill `accent-green`), «Downloading…» and «12 MB / 32 MB» in code-s at the right; failed
  — the reason from `geo.refresh.*` in `danger`, one line («The geo database could not be
  downloaded»). Desktop: inside the Geo files card, geoip over geosite 24 apart, each a header, a field
  and a status. Phone: each file in a card of its own (`surface`, `border` ring, radius 12, padding 12)
  with the same header. The switch «Background downloads on Wi-Fi only» is on by default: a background
  refresh waits for Wi-Fi (an unmetered network); a refresh the user starts (Refresh, a new rule) goes
  on any network. Desktop — a 40 row inside the card, 24 under geosite, the label at the left and the
  F3 toggler at the right edge; phone — one F19 row of 48 in a block of its own; a click anywhere on
  the row toggles it. The label is a DRAFT awaiting the person (B-0324): the person's wording
  «Download in the background only on Wi-Fi» does not fit the phone's F19 row (358, label up to 274).
  Geo files is only in advanced and on the phone, not in simple. Collapsed on desktop it stands in a row
  with Split tunneling; expanded it leaves the row and becomes a full-width card under Split tunneling
  (NP3, NP8). On the phone the expanded card is only its header (⌃); the two geodat cards and the F19
  block with the switch stand under it in the open group's section, 8 apart (K21): no card in a card.
- **K19 Standard:** one section «DNS SERVER» (overline and rows) — on desktop in the 640 column, on the
  phone a screen of its own. Choice rows of 48: Automatic, Provider (0.4 and «Not set by provider»
  when the provider sent no server), Custom. Custom: 12 under its row the chips Cloudflare 1.1.1.1,
  Quad9 9.9.9.9, AdGuard 94.140.14.14, Google 8.8.8.8 (the picked one green); 8 under them the F2
  field, 4 under that the formats line `IP[:port], https://, quic://, tls://, tcp://` — the field's
  message line, so on an error the `danger` message takes its place and the ring turns `danger`
  («Not a DNS server address», a draft string); 8 under, the engine tags «DoT: mihomo only»,
  «AmneziaWG: first server only» (24, padding 0 8, radius 8, `surface3`, body-s `strong-muted`). The
  server field (F2, «Width and wrap»): one server per line, a DoH address wraps at a token's edge, the
  field grows by lines of 20, nothing is cut. Own records are only in Advanced.
- **K19 Advanced:** at the left the groups (256 between 24 insets, a `border` line at the right): My
  rules, 24 under it the overline PROVIDER RULES and the providers' groups 8 apart. At the right the
  column inset 24: «Use provider DNS settings» with one line «Wrong settings can leak DNS» and a
  checkbox, then the selected group's content: «Import/Export» with two secondary-icons, the cards
  FakeIp (a checkbox), Domain Strategy (the K14 segments AsIs, IpIfNonMatch, IpOnDemand, the note
  «Xray-Core only» over the label, the warning «IpIfNonMatch and IpOnDemand can leak DNS»), the two
  servers — «DNS for traffic through the VPN» and «DNS for traffic bypassing the VPN», each its own
  card across the whole column, one under the other — and Custom DNS records. On desktop a card is one
  setting: `surface`, `border` ring, radius 12, padding 16, gap 8; 12 between cards.
- **K19 records:** Custom DNS records are rows of records. A record: the F2 field of the domain and the
  icon-btn `delete_forever` on its first line (on the phone only in the Edit mode, see K19 phone); 4
  under it the F2 field of the addresses, one per line,
  ending where the domain's field does; both fields have their message lines. Records 8 apart with a
  1px `border` line between two, and at the bottom the F1 link with its icon «Add record» (a draft
  string). JSON comes and goes only through Import/Export: there is no field with JSON. A record's
  error is a `danger` ring and the message in its own field's line («Not an IP address», a draft
  string).
- **K19 phone:** «Use provider DNS settings» is a block of one 56 row with the checkbox. The selected
  group's settings are one F19 group under Import/Export: FakeIp a 56 row with its checkbox; Domain
  Strategy a tall row (the label, under it «Xray-Core only», the dropdown and the warning); the two
  servers and Custom DNS records tall rows too — the label line and, 12 under it, the field with its
  formats line and the tags. A record's two fields take the row's whole 334, each with its message
  line, and no removal; the label line of Custom DNS records carries the F1 link «Edit» at its right (a
  draft string). In its mode the domain's field has the icon-btn × (`close`) 32 on its first line, 8
  from it, and both fields narrow to 294; the link reads «Done» and leaves the mode. × removes the
  record at once, with no dialog: the F8 success toast «Record removed» (a draft string) with Undo,
  K16's `UndoToast`, 5s. A provider's group, whose records are not applied, has no «Edit».
- **K19 provider group:** a provider's settings are shown, not edited, and only switched: every control
  0.4, the fields disabled, no help lines. A provider's own records are not applied: in place of the
  field «Disabled for providers» in `accent-yellow`. A Domain Strategy locked because the engine is
  not Xray: the control 0.4 and the note «Xray-Core only» in `accent-yellow`.
- **K21 screens:** in CONNECTION of the settings home, HWID, IPv6 and UDP are one F19 group and, 24
  under it, a second block of link rows Routing and DNS (icon 16, the label, › 12 `muted-fg` at the
  row's right inset, hover `surface2`) that open screens of their own. A screen: the iOS status bar, a
  56 `surface` header — the F1 icon-btn `arrow_back_ios` and the title in the title role (Logs and
  Routing Inspector add `actions`) — and a body that scrolls with 16 insets; the bottom navigation
  stays, Settings active.
- **K21 Advanced on the phone:** the two desktop columns one under the other: Catch All — an F19 block
  of one 48 row; the groups in order (handle, number, toggler; a long press drags) and «Process rules
  ignore order»; the selected group's section — Import/Export, Split tunneling (the F6 sheet), Geo
  files; then the RULES section with «Table | Text» on the overline's line. Table: over the rows the
  filter chips (All, Errors, Unsupported) or, with a selection, «2 selected» and Direct, Proxy, Block,
  Delete, wrapping at the column's edge; rows 8 apart; at the bottom the input row. Text is the
  desktop's editor. Groups, Split tunneling and Geo files are things with contents of their own and
  stay rows and cards of their own; the rules in RULES are an editor with its own selection and
  errors, like the desktop table, not a settings group.
- **K21 rule row (phone):** from 40, padding 4 4 4 12, radius 12, `surface2`, gap 8 — the type tag (the
  input row's type chip) in a 72 column, the value in code-s, the outcome in code-s in its accent, ⋮ 16
  in a 32 slot (the F18 menu: Edit, Delete). A long press selects: every row leads with the F3
  checkbox, the selected rows are green. The value is not cut (F2, «Width and wrap»): it wraps at a
  token's edge and the row grows by lines of 16, the tag, outcome and ⋮ staying on the first line. An
  error is a `danger` ring and the reason under the row in body-s `danger`, from the value's column; the
  budget is by that column's width and the error is not cut.
- **K21 rule input (phone, NM8):** the input row at 358 — a `strong-muted` ring, radius 12, padding 8,
  gap 8; the F2 field in code across the row's whole width with its own message line, under it the
  parsed-type chip and the outcome selector 32, 8 apart. No keycaps: a phone has no keyboard to press
  them on.

## Review rules

Rules settled in design reviews that the pages do not state as rules yet. They apply to every page
and every frame.

### Copy

- Write UI text like a settings interface, never like a chat. Do not ask the user questions in
  labels or titles; a confirmation's title is the one exception, a question with a verb (F13).
- Use the standard term for every button, label and description: «Routing mode», «Bypass VPN»,
  «Not set by provider», «Applies on next connection» with the action «Reconnect».
- Never restate what the label, the content or the behaviour already shows. This holds for hints,
  tags, status lines, tooltips and secondary text.
- A description is at most one short line, and appears only when the control is not
  self-explanatory. A warning is a few words.
- Product copy drawn in the app's frames is English, quoted from `lib/i18n/en.i18n.json`; the
  extension's frames draw its Russian copy, as the extension's design does. The Russian rule text on
  the pages is documentation, not product copy.

### Layout

- **Nesting:** at most one container level inside a page. A section is an overline title plus
  rows. A card groups only what forms one object.
- **Collapsing:** primary sections never collapse. Only secondary detail may.
- **Rows:** every control in one row has the same height, and everything in the row sits on one
  centre line. Phone and popup: 40 (buttons, search, selects), 32 (segmented controls, icon buttons,
  compact buttons) or 24 (chips). Desktop, on its 32 grid: 32 (buttons, search, selects), 28 (segmented
  controls, icon buttons) or 24 (compact buttons, chips, an icon button in a table row).
- **One cue per container:** a card or group is a fill or a ring, never both — fill-only, radius 12 on
  the phone and 8 on the desktop. A list row has no ring: a hover fill, and the selected row the green
  fill plus its ring. A desktop tab or rail item is a fill, never a ringed card.
- **Icon buttons:** ghost — no fill until hover or press, no ring, the focus ring only; every header
  action is ghost. Tonal (a plate, no ring, 32) only over content or imagery or as a single standalone
  action. A ring belongs to text buttons.
- **Type:** row titles are Fira Sans 500 14 (row-title); Tektur stays on buttons, tabs and titles. A
  section card's title is label 14; the phone's screen title is display 20/28.
- **Spacing:** use the scale only. Sections 24, a section title to its rows 12, rows 8, card
  padding 12 in the popup and on the phone and 16 on desktop, page side padding 16 on the phone and
  24 on desktop.
- **Columns:** one content column per page. Controls align to the column's edge, and nothing
  floats outside it.
- **Scroll position:** a frame shows its initial scroll position unless the step is a scrolled
  state. A scrolled frame is cut between rows, never through a control.

### Verification

- **Visual review:** review frames at 2× against the layout rules one at a time. A clean overflow
  probe says nothing about alignment.
- **Alignment probe:** in every flex row, the interactive children must have equal heights and be
  centred within ±1 px.
- **Text probe:** no clipped text in frames, and no separator glyphs in product text.
