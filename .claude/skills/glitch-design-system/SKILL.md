---
name: glitch-design-system
description: The Glitch design system as built in design/ (Claude Design) — tokens, geometry, typography, icons, components F1–F20, containers, motion, the app's K-cards (phone, desktop, Android TV, tablet) and their exports, copy and layout rules. Load before designing, building or reviewing any Glitch UI.
---

# Glitch design system

One system for the extension and the app (Android phone, tablet and TV, Windows). The extension's screens are on
`design/Extension New.dc.html`, the app's on `design/Cross-platform app.dc.html`; both use the UI-kit
as is. Figma is no longer updated.

## Sources

In order of authority:

1. `design/UI-kit - Design System.dc.html` and `design/ui-kit/` — the system: token blocks and keyframes
   in the page's `<style>`, `renderVals()` (`kit`, the F cards' ids and labels; `palette`, `types`,
   `typeNotes`, `iconSet`), S1 palette, S2 typography / geometry / icons, S3 one screen in four themes;
   each F card is drawn by its file in `design/ui-kit/` (listed under «Components F1–F20»).
2. `design/cross-platform/system.jsx` — replicas of the UI-kit components the app frames use (F1
   buttons, link and loader, F2 fields with `breakAtTokens` and the config editor, F3 toggler, checkbox and
   radio, F4 connect-btn (with its focus ring), F5 bottom navigation (`size`, `focus`, `labelFollowsFocus`), select-server-btn and the content warning, F6 sheet, F8
   toast, F12 drawer (`touch`), F13 dialog (`focus`), F18 menu, F19 settings group, F20 camera view with `QrScanner` and `QrScanSheet`, and the K8 ping).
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
| `divider` | `#818181` | `#9a9a9a` | `#9c8686` | `#7c8e94` | handle, scroll thumb, timer bar — never text |
| `fg` | `#fefef1` | `#1c1c1c` | `#1c1212` | `#0b171b` | main text, icons |
| `strong-muted` | `#d5d5c9` | `#3d3d3d` | `#433535` | `#2e3c40` | location, secondary text, mascot label |
| `muted-fg` | `#b4b2ab` | `#616161` | `#685857` | `#4f5f65` | captions, statuses, disabled text |
| `accent-blue` | `#27c8f7` | `#1f9cea` | `#1f9cea` | `#1f9cea` | active tab, links, aberration |
| `focus` | `#d5d5c9` | `#3d3d3d` | `#433535` | `#2e3c40` | the keyboard and D-pad ring: F1's, the visor's (F4), the sheet's, drawer's, field's and menu's, the TV's; in every theme the value of `strong-muted` (`--focus: var(--strong-muted)`), a tone lighter than `fg` (the person, 2026-11-17); at the visor the `bg` band holds it (F4). Rejected `accent-blue-fg`: it merged with the idle visor's blue frame and with the blue fills |
| `accent-green` | `#54fb43` | `#36b366` | `#36b366` | `#36b366` | connected, selected card, success, aberration |
| `accent-yellow` | `#ffc43d` | `#edb935` | `#edb935` | `#c98300` | warning — ring, icon, toast edge, scale; connecting; the words of a warning are `warning-fg` |
| `warning-fg` | `#ffc43d` | `#77580b` | `#77580b` | `#825400` | warning text: a field's message, the unencrypted word, urgent subscription meta, the content warning's words; in dark `accent-yellow`'s value, in the light themes a darker shade of the same hue, 4.5:1 or more on `bg`, `surface`, `surface2`, `surface3` and `accent-bg-yellow` |
| `accent-blue-fg` | `#27c8f7` | `#0e6093` | `#0e6093` | `#0e6093` | blue text, and a blue glyph or ring that must show (link, TLS protocol, log level info, outcome direct, the nav pill's fill); dark: `accent-blue`'s value; light: 4.5:1 or more on `bg`, `surface`, `surface2`, `surface3` and every `accent-bg-*` |
| `accent-green-fg` | `#54fb43` | `#20693c` | `#20693c` | `#20693c` | green text, glyph and ring (the picked control, check, radio, ping up to 150, connected, outcome proxy); same floor as `accent-blue-fg` |
| `accent-pink-fg` | `#fa5bb0` | `#b60354` | `#b60354` | `#b60354` | pink text (outcome reject, the danger button's label); same floor |
| `warning-mark` | `#ffc43d` | `#97700d` | `#97700d` | `#97700d` | a warning's ring and lone glyph where `accent-yellow` falls under 3:1: the K8 mark, a field's warning ring, the content warning, a toast's warning edge; light: 3:1 or more on `bg`, `surface`, `surface2`, `surface3` and `accent-bg-yellow` |
| `accent-pink` | `#f941a4` | `#c81e6f` | `#cf0360` | `#cf0360` | error, sign-out, aberration |
| `danger` | `#d12e6f` | `#b81e5a` | `#bd0052` | `#bd0052` | danger fill, ring and bar, hover, visor frame on error; the words are `danger-fg` |
| `danger-fg` | `#ff5699` | `#b81e5a` | `#b80050` | `#b80050` | danger text and glyphs: error message, high ping and n/a, log level error, urgent deadline, destructive menu item; 4.5:1 or more on `bg`, the surfaces and every `accent-bg-*` (`danger` itself is 3.5:1 on dark `surface` and under 4.5 on rose and cyan `surface3`) |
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
  logo, visor frame, mascot loader. The toggler no longer uses them (F3: no hue); the S intro and the S1
  `brand ×4` row still list it — a page contradiction.
- The theme picker's swatches, constants: `main-dark-theme` `#2d2d2d`, `main-light-theme` `#dedede`,
  `main-rose-theme` `#e3d3d2` (Light Rose), `main-cyan-theme` `#cddade` (Light Cyan). K14's four theme
  swatches use them.

Derived variables are declared per `[data-theme]` beside the tokens, on the UI-kit, Cross-platform and
Extension New pages. They derive from tokens and are not tokens themselves. The connected mascot (F4)
takes its dog from three of them; the danger button's text and the share QR code have one pair each; the
config editor's syntax colours have six (F2):

| variable | dark | light-neutral, light-rose, light-cyan | use |
|---|---|---|---|
| `--mascot-connected-fill` | `transparent` | `accent-bg-green` | F4 connected lens |
| `--mascot-connected-ring` | `transparent` | `accent-green` | F4 connected ring |
| `--mascot-connected-art` | `fg` | `accent-bg-green` | F4 connected dog |
| `--on-danger` | `fg` | `bg` | text on a `danger` fill (F1 danger hover and pressed): light in every theme — black on red does not read in any |
| `--qr-paper` | `fg` | `bg` | the K29 QR code's backing |
| `--qr-ink` | `bg` | `fg` | the K29 QR code's modules: dark on light in every theme |
| `--syntax-section` | `accent-blue` | `#0069a5` (`rgb(0,105,165)`) | F2 editor: `[Interface]`, `[Peer]`; a YAML top-level key with no value (`proxies:`) |
| `--syntax-key` | `fg` | `fg` | F2 editor: keys |
| `--syntax-punctuation` | `muted-fg` | `muted-fg` | F2 editor: `=` `:` `,` and brackets |
| `--syntax-string` | `accent-green` | `#167930` (`rgb(22,121,48)`) | F2 editor: strings and values |
| `--syntax-number` | `accent-yellow` | `#965a00` (`rgb(150,90,0)`) | F2 editor: numbers, `true`, `false`, `null` |
| `--syntax-comment` | `muted-fg` | `muted-fg` | F2 editor: comments |

**Accent text and glyphs.** A word, glyph or ring in a blue, green or pink accent is drawn in that accent's `-fg` shade (`accent-green-fg`…), never the accent itself, which is 2.7–3.0:1 on `bg` in the light themes; yellow words, including a colour code's (ping 151–500, wg and awg, the log level warn, Connecting, «4/6» checks), are `warning-fg`, and a warning's ring and lone glyph `warning-mark`. Danger words and glyphs are `danger-fg`. `muted-fg` is held to 4.5:1 on every surface, so a caption on `surface3` reads; disabled controls (0.4) are exempt. Fills, aberration, scales and the loader stay in the accent. In dark each shade is its accent's value. K4's subscription info has no opacity: it holds 4.5:1 at full strength.

In the light themes no accent reaches 4.5:1 on `bg` (Light Neutral: `accent-blue` 3.0, `accent-green` 2.7,
`accent-yellow` 1.8), so the editor uses darker shades of the same hues, each above 5:1 on every light
`bg` and `surface`; `muted-fg` for punctuation and comments is 5.3:1. The light themes share these
values.

**Warning text** is `warning-fg`, a token of its own, never `accent-yellow`: words that warn (a field's
warning message, the unencrypted mark's word, the K10 meta and the K4 and K11 refill or expiry in the
warning tone, a nearly spent allowance's figures, a setting's warning line, the content warning's words).
In dark it is `accent-yellow`'s own value; in the light themes a darker shade of the same hue, at least
4.5:1 on `bg`, `surface`, `surface2`, `surface3` and `accent-bg-yellow` (S1; the pages give no ratios
beyond that floor). `accent-yellow` stays on the warning's ring, icon, toast edge and scale, and where
yellow is one hue of a colour code — ping, protocol, log level, connection state, checks passed. K4's
rules: the refill date is `warning-fg` at 70–100 % of the traffic used and `muted-fg` below; the expiry is
`muted-fg` from two weeks to a week out, `warning-fg` from a week to 4 days, `danger` under 4 days; the
scale of a nearly spent allowance is `accent-yellow` and its figures `warning-fg`: the fill stays an
accent, the text takes the warning's text shade.

The S1 `use` column still says «selected card» for `accent-green` and `accent-bg-green` («подложка успеха и
выбранной карточки»); a selected row is neutral now (Colour semantics) — a page contradiction.

**Overlay.** In the three light themes `overlay` is `rgba(8,8,8,0.35)`, deliberately not Figma's white
veil (`#ffffff59` and its neighbours): that lightens the page, and a scrim must darken, as in dark.
The system's value is canonical; Figma is no longer updated. `overlay` darkens in every theme.
`overlay-inv` is a shadow colour, not a scrim.

## Colour semantics

- **A selected row** (a list row, a table row) is neutral: a `surface3` fill — one step above its
  container's hover (`surface2` in a list on `surface`; in a table on `bg` the hover is `surface` and
  `surface2` sits too close to it in dark, so the table takes `surface3` too) — with no ring and no hue,
  and the pointer leaves it as it is (F5, `SELECTED_ROW` in `design/cross-platform/kit-servers.jsx`).
  The row's own checkbox, radio or trailing `check` in `accent-green` stay as they are. A row that is
  one choice of a set (`ChoiceRow`, K10 `choice`) takes no fill at all: the F3 radio alone says which is
  picked. The in-use group of the advanced table is told by its selected Automatic chip alone, with no
  panel. Premium without access: 0.5 and `lock` in `accent-yellow`.
- **Where green stays** — only on a control that is picked, never on a row: a segment, a filter chip, the
  Automatic chip and the chosen rule type (K16, K21 `RuleTypeChoices`) (`PICKED`: `accent-bg-green` fill, 1px `accent-green` ring, label `accent-green`;
  the unselected ones `strong-muted`), the ring of the theme swatch and of the Mimic tile in use, the
  scale's selected point, the check and radio marks, the rail's active icon, the
  Add-rule step indicator's reached bars. The selected tab — the desktop's settings and Info tabs and the
  Inspector's outcome tabs — is the segment's picked look (K13, K14, K24). The settings tab strip never cuts a label: when the labels do not fit whole (a drawer open on the simple desktop) the tabs show their icons alone, 32 square, the label as tooltip and aria-label (K13). Standard's routing toolbar wraps its mode segments under «Add rule» when both do not fit whole (K16). The chosen rule type stays the F1
  secondary's box (40, on the phone and in the desktop's rule drawer) with the picked look inside it: the ring inset, nothing outside the box, the same under the
  pointer. A selected segment of a choice that is not an outbound (mode,
  engine, domain strategy) is `accent-bg-green` with its label in `accent-green` (K14); an outbound
  choice takes its outbound's colour (K16).
- **Active navigation** — `accent-blue` pill, icon and label in `bg` (F5, F17).
- **Focus** — 2px `focus` outline (`strong-muted` in every theme), offset 2, keyboard and D-pad only. A field adds the `fg` ring to it. One colour for every ring: neutral, so it stands off every accent fill and every visor state, and a tone lighter than the text it rings (the person, 2026-11-17). The visor's ring alone stands in a `bg` halo, 2 inside and 2 outside it, because the dark theme's connected dog is drawn in `fg`, a tone beside the ring, and stays `fg` (F4). On the TV the mascot's focus also plays F4's hover (K32).
- **Field tones** (F2, F15) — a ring carries a hue only for a warning (`accent-yellow`) or an error
  (`danger`); the message under the field takes the tone's text colour (`warning-fg`, `danger`). A coloured ring for focus or a valid
  value is loud and does not read for a colour-blind eye. Default `strong-muted`, hover `fg`, focused `fg`
  plus the `focus` outline, filled — valid or not, every type — `strong-muted` (no green when
  filled). A message with no tone (the rename counter, help) is `muted-fg`. Search is a fill, never a
  resting ring: `surface2`, `surface3` under the pointer, focused adds the `fg` ring. Search has no
  warning and no error. In the replica: `FIELD_RING`, `SEARCH_LOOK`, `FOCUS_OUTLINE`; the select's box
  (K14, `SELECT_RING`) is the F2 field box with the same rings: `strong-muted` at rest and disabled, `fg`
  under the pointer and while open.
- **No hue on a toggler** (F3) — off is a `muted-fg` ring and knob on no fill, on an `fg` track with a
  `bg` knob; hover lifts it to `strong-muted`. Togglers stand stacked in the settings, so a low, mono
  one does not pull the eye off the rows.
- **Messages** (F5, F8) — a warning in the content is `accent-bg-yellow` with its ring and icon in
  `accent-yellow` and its words in `warning-fg`. A note in the content is plain body text in `muted-fg`, with no fill, ring or icon.
  A copy is confirmed by the button itself (F1 «copied», `check` in `accent-green`),
  with no toast. Every other message is an F8 toast of one of three kinds: success `accent-green`,
  warning `accent-yellow`, error `danger`.
- **Ping** (F5, K8) — `code-s`, the number in its level colour, `ms` in `muted-fg`: up to 150
  `accent-green`, up to 500 `accent-yellow`, above and `n/a` `danger`.
- **Protocol** (K8) — `code-s`, protocol in its colour, one space, transport in `muted-fg`, the colour
  by transport family: TLS-based (vless, vmess, trojan, anytls and an https proxy) `accent-blue`,
  QUIC-based (hysteria2, tuic) `accent-green`, WireGuard-based (wg, awg) `accent-yellow`, ss and the
  proxies without TLS (socks, http) `strong-muted`. A proxy over https:// reads «https», not «http»: it is
  a proxy over TLS, takes the TLS colour and has no mark; a proxy over http:// reads «http».
- **Unencrypted server** (K8) — a socks:// or http:// proxy sends its login and every destination in the
  clear. Such a server is marked wherever its protocol is shown: the K11 list row (and the servers left
  out under Auto in K10, K12), the K12 table row, the connection details (K5, K22), the server row in F19
  (the link confirmation, «Share» K29). https:// is not marked. The mark is a slot of its own 8 after the
  protocol line, with no separator: `warning` 12 in `accent-yellow` and 4 after it the word in body-s in
  `warning-fg` — the colours of every insecure-transport warning (the http link of F2, the http
  subscription of K11). It
  does not shrink; the server's name gives way. In the Protocol column of the advanced table (120) the
  word does not fit in every language: there stands the `warning` 12 alone, the word in its tooltip; the
  connected server shows the whole mark in the K5 details beside the table. It is not an error and not a
  block: the server is picked and connected like any other. The word «unencrypted» is a draft until the
  copywriter.
- **Provider meta** (K10) — the most urgent fact: traffic ended `danger`; expiry under 4 days
  `danger`, under 7 days `warning-fg`; traffic at 70–100 % `warning-fg`; otherwise `muted-fg`.
- **Outbounds** (K16 `OUTBOUND`) — proxy `accent-green` / `accent-bg-green`, direct `accent-blue` /
  `accent-bg-blue`, reject `accent-pink` / `accent-bg-pink`. Selected segment: accent fill, text `bg`;
  unselected: accent-bg tint, text `fg`; a table writes the outcome in the accent. A named outcome — a
  server, a group or a chain — is not written in an outbound's accent: its target's name is `fg` with its
  glyph (K16, K24); the «server» segment of the selector alone takes proxy's colours.
- **Brand versus accent.** `brand-*` does not depend on the theme: logo, mascot visor frame, mascot
  loader. `accent-*` adapts to the theme: button aberration, visor hairline, statuses. The visor
  uses both (F4).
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
| `--control-compact` | 32 | 24 | F1 compact: the CTA of a toast and of the inbox |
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

**Rows and list items** are read off `--control`, so one replica is right on both platforms
(`LIST_ROW`, `LIST_ROW_TALL`, `LIST_GAP` in `design/cross-platform/kit-settings-shared.jsx`):

| element | phone | desktop |
|---|---|---|
| list row (one line) | 48 (`--control` + 8) | 40 |
| list row with a second line | 56 (`--control` + 16) | 48 |
| gap between list rows | 8 (`--control` − 32) | 0 — a row's own padding divides them |
| F18 menu item | 48 | 32 (`2 × --control` − 32; replica only, the F18 card says 48) |
| F8 app toast | at least 48 (`--control` + 8), grows with its text | 40 |
| advanced servers table (K12) | — | server line 32, Auto line 48, group head 40 |

Flags are the app's rectangular 3:2 artwork with radius 4: 24 × 16 in the select-server-btn and a country
mark, 16 × 12 in rows. A server without a country holds the slot with the neutral `public` glyph in
`muted-fg` — 16 in the 24 slot, 12 in the 16 one.

**Icons** — 12 meta (inline beside body-s and code-s), 16 default (inside controls and rows), 24 nav
(rail, bottom navigation, phone top-bar), 32 state (empty, error). Nothing at 8, 14, 18 or 20.

**Widths and lines**

- Fixed widths are multiples of 4: popup 360, phone 390 (device), sheet panel at most 500, desktop
  dialog 400, drawer 536.
- Frames: desktop simple 744×730, desktop advanced 1180×730 (mode chosen in Settings, «Standard /
  Advanced»), mobile 390×844, extension popup 360×600. Desktop window header 40, rail 56.
- Stroke: 1px for every ring, frame and divider. Focus: 2px `focus` ring, offset 2. Type sizes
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
  written inside the field. A multiline config grows by 20px lines with its value; the config editor scrolls
  inside only once its container is at its maximum height. Details in F2.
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

- **GlitchIcons**, the app's own font built from the icon vectors, 120 glyphs. The pages load their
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
- **The set** is `GLYPHS` in `design/glitch-icons.js` (120 names, which the UI-kit page's `iconSet`, the S2
  grid, lists too); check a name in
  `GLYPHS` before using it. `star_outline` is the outline star for a server that is not a
  favourite, beside the filled `star` (K33, K36). `wifi_tethering` is the Wi-Fi hotspot's glyph: the rail's item, the
  switch row in Settings › Connection and the hotspot's block (K37). `wifi_off` is the newest: the glyph of a TV
  with no address to listen on, in the no-network card of the device link (K34: TV69, TV70); it took the font from
  119 to 120 glyphs and shifted the codepoints of the names after it (`wifi_tethering` 0xe075,
  `workspace_premium` 0xe076, `zoom_out` 0xe077).
- **Missing from the set:** nothing today. Every icon name the UI-kit, Extension New and
  Cross-platform use is in the set, and S2 no longer has a missing-icon list.

## Components F1–F20

Every component shows all types and states (calm, hover, pressed, loading, disabled) plus focus for the
keyboard. Replicas live in `design/cross-platform/system.jsx` (named after each subsection).

Each card is `UIKIT.cards.F<n>` in a file of its own in `design/ui-kit/`; F1–F5 and F7 are cells that
`grid.jsx` draws. `docs/map/design-index.md`, «UI-kit cards», gives each card's file and line and the
generator in `tool/design/cards/` that writes F6 and F12–F20.

### F1 — Buttons (7 types × 6 states, «copied», compact, the desktop's sizes; icon-btn ghost and tonal)

Replicas: `BtnPrimary`, `BtnDanger` (each `{ label, icon, state, block, size }`, size `regular` or
`compact`), `BtnSecondary({ label, icon, state, block, size, copied })`,
`BtnSecondaryIcon({ icon, state, copied })`, `IconBtn({ icon, state, copied, tonal, dense, glyph })`
(`glyph`, default 16, is the icon's size: 12 for the toast's × and the Edit mode's ×),
`IconBtnToggle({ on, glyph, state, lit, dense })` (`glyph` `star`: `star_outline` off, `star` on),
`BtnLink({ label, icon, external, code, state })`, `Loader`. `copied` draws the calm look with `check` in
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
| icon-btn · toggle (off / on) | as icon-btn (ghost): 32, desktop 28, dense 24 | off: `star_outline` in `muted-fg`; on: `star` in `fg` | glyph in `fg` | as icon-btn |
| link | 24 tall | body-s underlined 1px (offset 3), `accent-blue`; external: `arrow_outward` 12, gap 4 | `fg` | `muted-fg` |
| link · icon | 24 tall | as link, a 12 icon before the text, gap 4, no arrow | `fg` | `muted-fg` |
| link · code | 24 tall | as link, the text in code-s (JetBrains Mono 12/16), no arrow | `fg` | `muted-fg` |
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
- **icon-btn · toggle** (B-0471) — an action with two positions: a server's favourite (K11, K12, K33, K36).
  The position is the glyph itself: the outline `star_outline` is off, the filled `star` is on; colour does
  not carry it, so it reads without colour and from three metres. On is `fg`. Off is `muted-fg`, so a column
  of buttons in a list stands quieter than the names, and `fg` when the row is lit (under the pointer, in
  keyboard and D-pad focus), under the pointer on the button itself and in its focus. A press switches at
  once, with no toast. Rejected: one star coloured `accent-yellow` for on (colour as the only sign; yellow
  already means a warning and a ping of 151–500); a fill of the button for on (a plate is pressed and tonal,
  not a position).
- **icon-btn sizes:** phone 32 visual with a 48 hit area — icon-btns side by side stand 16 apart so the
  hit areas meet and never overlap; desktop 28; `dense` 24 inside a table row or a field, and with a 12
  glyph in `muted-fg` where it only dismisses or removes (the toast's ×, the × of a phone list's Edit
  mode), centred in the phone icon-btn's 32 slot so its 48 hit area stays; tonal 32 everywhere.
- **link** — height 24, two forms. External — `arrow_outward` 12 after a gap of 4, opens the browser
  (pricing). An action inside the app (for example «Browse…») — no arrow. The replica's `external` picks
  the form. The underline is 1px at offset 3, so the line passes under the trailing elements, not
  through them. A link goes somewhere; what switches a mode in place («Edit» / «Done») is a button, not a
  link — an F1 secondary compact (`ListEditButton`, `design/cross-platform/kit-settings-shared.jsx`).
- **link · icon** — a 12 icon before the text, sized to the body-s text and on its optical centre, gap
  4, no arrow; the icon takes the text's colour and changes with the state. The replica's `icon` draws
  it («Add record», «Add address»).
- **link · code** — a link whose text is a value: an address, a number, a code. code-s (JetBrains Mono
  12/16); everything else as link: 24, `accent-blue`, 1px underline at offset 3, no arrow — an action inside
  the app. The replica's `code` draws it. For example the proxy's address in Home's status (K9) opens the
  drawer or the sheet with the address and the credentials (K22).
- **compact** — the same primary, secondary and danger at height 32 with label-s text; for the CTAs in
  toasts and the inbox (F8), and for the Edit / Done button of a phone list's header.
- **focus** (Tab): 2px `focus` ring (a token valued `strong-muted` in every theme), offset 2. The mouse shows no ring. Rejected `accent-blue-fg`: the blue ring got lost against blue fills (primary's aberration, the active tab, the direct segment) and the visor's blue frame; the neutral ring is set apart from any accent fill. `strong-muted`, not `fg`: the ring is a tone lighter than the button's text and does not argue with it (the person, 2026-11-17), and on `bg` and the surfaces up to `surface3` it is at least 8:1 in every theme. The ring's width is
  `--focus-width` (`FOCUS_OUTLINE`, and the F19 row's inset ring): 2px on every shell; the Android TV
  stage widens it to 3px (K32). On a tablet with a keyboard the ring is the desktop's 2, not 3 (K36).
- **loading:** the loader replaces the text, the width does not change, clicks are blocked. Loader:
  bars 4 wide, gap 4, in a 14 box — `accent-yellow` 5, `accent-pink` 14, `accent-blue` 10,
  `accent-green` 7. Square icon-btn and secondary-icon use 3 bars (pink / blue / green): four run into
  the edges. A loading link shows «—». «Check ping» on one server puts the 3-bar loader in the ping slot of its row (K11, K12) until the number comes. Primary loading keeps aberration 1.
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

### F2 — Fields (5 types × 7 states, search desktop and compact; config wraps at its tokens and grows with its value, the config editor numbers lines and colours INI, YAML and JSON, one line only for a short value that fits whole)

Replica: `Field({ type, state, size, value, message, placeholder, messageLine, singleLine, editor, folded,
style, touch })` with types `config`, `search`, `rename`, `app-input`; `size` `regular` or `compact` (search
only); `touch` draws the phone's rename. `breakAtTokens(text)` and `TOKEN_WRAP` (`white-space: pre-wrap`, `overflow-wrap: break-word`) are
published beside it, and every screen that wraps a value uses them; `FIELD_RING`, `SEARCH_LOOK` and
`FOCUS_OUTLINE` carry the rings. The card's config rows are drawn by this replica, so the card and the
screens wrap, number, colour and fit a value one way. The card draws every type at its real width, in
bands of three states.

The card's rows: app-input, search, search · desktop · compact, rename, rename · phone (the sheet's row, 334
wide: × and ✓ outside the field), code, config (the editor),
config · INI, config · YAML, config · JSON, config · at the limit (a container at its maximum height: the
field scrolls), config · link (one line: no numbers, no colours), config · one line · short value (every
state but warning).

- **Types:** app-input — a one-line value: a site for the lists, a group's name; Enter or «+» adds. search —
  filters servers as you type; «×» clears; a fill and no ring, radius 8: 40 on the phone, 32 on the
  desktop. search · compact — 32 on both, in a phone toolbar where every control of the row has one
  height. rename — the name of a device, a server or a provider: ✓ saves, × or Esc cancels, blur saves; the
  keyboard's Done saves, «back» cancels. rename · phone — × and ✓ leave the field: F1 icon-btns 32 with a 16
  glyph and a 48 hit area — × ghost, ✓ `accent-green` on `accent-bg-green` — 16 apart and 16 from the field, so
  the areas meet and none covers the field. The field takes the rest of the row; in a list row the rename
  takes the whole row: the ⋮, the ping and the chevron step aside and a server's flag stays (K10, K11) — the
  field is 238 of 334, a server's 210. A 56 row holds the 48 area; with the keyboard open the sheet scrolls
  the row above it. code — the 2FA recovery code: one
  field, not cells. config — paste a config or subscription link (app, add-config-stepper): multiline,
  grows by 20px lines as much as the value needs and does not collapse in height. In the stepper (K7) it
  is the config editor (below). Wrapping is after `/ . : ,` and a space; `://` is not broken, and neither
  is a hyphenated piece up to 20 characters or an IP address (v4, v6, CIDR: «10.8.0.2/32» breaks only
  after the `/`). A value that was read keeps the ordinary `strong-muted` ring; an http link warns
  «insecure http link» and Add stays available; an unreadable link errors «This link could not be
  read». config · one line — only for a short value that fits the field's width whole in all six
  locales, for example a DNS address «tls://1.1.1.1»; it never gets an ellipsis (see Width and wrap).
  Codes of 16 and 6 digits are F15, not F2.
- **States:** default — 1px `strong-muted` ring, placeholder `muted-fg`. hover — ring `fg`. focused — 1px
  `fg` ring plus the 2px `focus` (`strong-muted`) ring, offset 2: a double neutral ring with a gap, not to be taken for hover (a single `fg` ring) or for a warning or error tone. filled — `strong-muted` for every type,
  config and code once verified too; no text under the field. warning — `accent-yellow` ring, `warning-fg` message:
  the http link in config, the character limit in rename, a site already in the other list in app-input
  («Already in another list»); a warning, not a block — the action stays available. error — `danger` ring
  and message; it disappears on typing. disabled — 0.4, no input. A ring carries a hue only for a warning
  or an error: a coloured ring for focus or a valid value is loud and does not read for a colour-blind
  eye.
- **Search has no warning and no error** (the card leaves both cells empty; finding nothing is the
  list's empty state). Its fill is `surface2`, hover `surface3`, focused the `fg` ring and the focus ring.
  code has no warning. The short-value config row has no warning cell either.
- **Width and wrap** (the card's «Ширина и перенос» column):
  - A field never scrolls sideways and never cuts its value. A multiline field grows; only the config
    editor (K7) may scroll, vertically, and only when its container (sheet, drawer, dialog) has reached its
    maximum height. A URL, link, DNS address, rule, key — everything the user types or has to check by
    eye — is seen whole: such a field is multiline and grows by lines of 20. It wraps at a token's edge
    (`/ . : ,` and a space), not inside a word. A token longer than the line — a 44-character key — breaks
    at the character (`overflow-wrap: break-word`), so nothing is cut.
  - An IP address is one token: IPv4, IPv6 and CIDR («10.8.0.2/32», «2606:4700::1111/128») break only
    after the `/` of the prefix. A domain breaks after a dot even with digits around it (`cdn2.3cx.com`).
  - An ellipsis only in search and in a name in a list row; a value input does not get one.
  - Text width not less than, by what the field holds rather than its type: URL, address, rule, a site
    in app-input — 400 on desktop, the whole column on the phone (334); code — the popup card's inside,
    304 (F15); a name (rename, a group's name in app-input) — 200; search — 200. If it does not fit, the
    field takes its own line and the buttons and selects go under it rather than squeeze it.
  - Beside a field in a row, at most one icon-btn 32. The rest go on the next line or into the screen's
    header. The one exception is the advanced servers table's toolbar, which carries two icon-btns 28 after
    its search (K5 — «Update all», «Ping all»).
  - A phone list of field rows (K26's check addresses, K19's DNS records) has no delete control on its
    rows: each row is its field alone, at the whole column (334 in a card or tall row, 358 in a sheet
    section), with its message line. The list's header carries the F1 secondary compact «Edit» (a draft
    string; `ListEditButton`), which opens an Edit mode: each row shows an F1 `dense` ghost icon-btn ×
    (`close`) 24 with a 12 glyph in `muted-fg` on the field's first line, 8 from it, centred in a 32 slot,
    and the field narrows by the 40 it takes — 294, or 318 in a 358 column — for as long as the mode
    lasts; the button reads «Done» and leaves the mode. × removes the row at once, with no dialog: the F8
    success toast with Undo, as K16 removes a rule (`UndoToast`, titled «Address removed», «Record
    removed», draft strings). The desktop keeps the icon-btn `delete_forever` on every row.
  - One line (config · one line) — only for a value that fits the field's width whole in all six
    locales.
  - Every field whose value is checked has its own message line; a field with no room for an error is
    not drawn. A placeholder fits the field's width in Cyrillic. The exception is a placeholder that is an
    address itself: the built-in address of a geo file in K17, while none of one's own is set, stands in the
    empty config field in `muted-fg`, in the same code 14/20, and wraps at its tokens like a value — the
    field grows by lines of 20 and cuts nothing.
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
  icons 16, field fill `bg`. config — padding 6 12: one line 32, each further line +20 — 52, 72 and on.
  rename — padding 0 4 0 12; × (`muted-fg`) and ✓ (`accent-green` on `accent-bg-green`) are 24 buttons
  with a 12 icon, gap 4. Search clear × — a 12 icon in a 24 zone. Caret 1 × 16 `accent-blue`, blinking
  1s.
- Show an error after blur or submit, not on every keystroke. Character limit — a counter bottom-right
  from 80 % of the limit; at the limit — warning: ring `accent-yellow`, counter `warning-fg`, input refused.
- One style per field (Typography): app-input, search, rename — body 14/20; code and config — code
  14/20, placeholder included.
- Replica: `singleLine` draws config · one line; `size` compact draws search · compact; `touch` the phone's
  rename (`RenameTouchActions`); `editor` draws the
  config editor, `folded` its folded lines. Replica only: `messageLine` false drops the line where the
  field replaces a row's text in place, or where a caption under the field stands in for it (K19's
  formats line).
- **Config editor** (K7, the card's «Редактор конфига»; replica `ConfigEditor`, `ConfigLines`):
  - It grows with its value until its container — the phone's sheet, the desktop's drawer or dialog —
    reaches its maximum height; past that it scrolls inside, vertically only, with a thin thumb: 4 wide,
    `divider`, radius full, 4 from the ring (a drawn thumb, so every renderer shows it). It never
    collapses in height or opens under the cursor, and below three lines it stops giving way: the
    container's body scrolls instead. With the phone's keyboard up the sheet is lower and the field
    reaches its cap sooner.
  - **Line numbers** when the value has more than one line: a column at the left, code-s `muted-fg`,
    right-aligned, as wide as the largest number, 12 from the text. A line wrapped by width gets no new
    number; its continuation stands under the text, not under the column. A single link has no column.
  - **Highlighting** for WireGuard / AmneziaWG INI, mihomo YAML and xray JSON; a link and unknown text are
    plain. A kind's colour is a `--syntax-*` variable (Colour tokens): sections `--syntax-section`, keys
    `--syntax-key`, `= : ,` and brackets `--syntax-punctuation`, strings and values `--syntax-string`,
    numbers and `true` / `false` / `null` `--syntax-number`, comments `--syntax-comment`. No italics:
    JetBrains Mono has only its upright face on the pages. Above 2000 lines or 64 KB there is no
    highlighting: the whole value is plain text, with no message about it; the numbers stay.
  - **Folding** only for highlighted JSON and YAML (INI and plain text do not fold). A line that opens a
    block — in JSON `{` or `[` whose closing bracket stands lower; in YAML a key with an indented block
    or list under it, and a list item with its indented fields under it («- name: spellbox-ams» over
    «type:», «server:») — gets in the number column a chevron 12 `muted-fg`, 4 from the number:
    `keyboard_arrow_down` open, `arrow_forward_ios` folded. Every other line leaves the slot empty, so
    the numbers stand even. A folded line ends in a `muted-fg` «…», in JSON followed by the closing
    bracket on the same line («"outbounds": [ … ]»); there are no hidden lines, and the numbers skip
    them: the next visible line carries its real number.

### F3 — Toggler, checkbox and radio

Replicas: `Toggle({ on, state })`, `Checkbox({ on, state })`, `Radio({ on, state })`. States calm, hover,
focus, disabled. The card draws the toggler and the checkbox, off and on; the radio is in the replica
only.

- Toggler 36×20, radius full, knob 16 with an inset of 2, no hue. Off — no fill, a 1px `muted-fg` ring,
  a `muted-fg` knob at the left. On — an `fg` track, a `bg` knob at the right. Togglers stand stacked in
  the settings and the routing, so a low, mono one does not pull the eye off the rows. No stripes, no
  `brand-*`.
- hover — the off ring and knob, or the on track, one step to `strong-muted`. focus — 2px `focus` (`strong-muted`)
  ring, offset 2: on a toggler that is on the track is `fg`, the ring a tone lighter, with a 2 gap of the background colour between. disabled — 0.4.
- Checkbox 16, radius 4, no fill: off — 1px `fg` ring; on — ring and `check` 12 in `accent-green`.
- Radio 16, the checkbox's sibling for one choice of a set: a circle with no fill; off — 1px `fg` ring, on
  — the ring and a dot 8 in `accent-green`. It leads every choice row, so a choice nobody has picked
  still reads as one to tap, and it alone marks the picked one (K10 `choice`, K16 `ChoiceRow`).
- A click anywhere on the setting row toggles it, not only on the toggler.
- Press and switch motion — F16.
- Extension: the allow list and the block list are mutually exclusive — enabling one disables the
  other; 2FA on opens the setup tab, off opens a sheet with the code field (F15).

### F4 — connect-btn (the mascot)

Replica: `ConnectBtn({ state: disconnected | connecting | connected | error, width, dimmed, focus,
focusWidth, focusHover })`; the card's states are idle, connecting, connected, error, offline, and two rows of focus cells (`focus`, `focus · TV`, each in a state; connected included), the specimens drawn on `bg`.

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
- **focus** (keyboard, D-pad): the F1 ring in the visor's own shape, not a box round the dog —
  the `focus` token (valued `strong-muted`), 2px (3 on the TV, K32), 2 clear of the hairline; in any state, over it. A filter
  dilates the visor's silhouette (frame and lens) twice and keeps the band between, so the ring's
  thickness is even at every D (`VisorFocusRing`; the replica's `focusWidth` is the thickness). A neutral colour, not
  `accent-blue-fg`: a blue ring beside the idle visor's `brand-blue` frame merged with it, and focus on a VPN that is off
  did not read on the TV (the person's review, 2026-11-16); the neutral ring stands off all four frames (`brand-blue`,
  `brand-gold`, `brand-green`, `danger`) in the dark and the light themes. `strong-muted`, not `fg` — the person, 2026-11-17: the ring is a tone lighter than the text it rings, and at the visor the `bg` band (below) holds it.
- **focus, the `bg` band:** the ring stands in two tones, as Windows draws its focus: the 2 gap between the hairline and the ring and a 2 band outside the ring are painted `bg` over the dog, in any state and theme, on the TV (ring 3, band the same 2, 2.5 dp) and with a keyboard on the desktop. The band stops at the visor's silhouette; the hairline and the frame paint over it (`VisorFocusRing({ halo = 2 })`, drawn by the ring itself). Why: in the dark theme the connected dog is the live glitch-art layer in `fg`, and `strong-muted` is a tone beside it (1.5:1), so without the band the light ring merges with the light stripes around the visor (it was `fg` when the band was decided, 2026-11-17, and merged the same); on the stick only the frame's colour cycle gave the focus away (B-0469, 2026-11-17). Rejected: a mask of the art under the ring (the live layer would have to know of the focus and cut the ring's silhouette on every frame); a band outside only (white stripes stay in the gap, the ring's inner edge merges the same); a band only on the connected dog in the dark theme (two looks of one ring, a branch on theme and state for one case); dimming the art under focus (changes the look of «connected», and the art is the sign of it); a thicker ring or another colour on the connected dog (focus is one colour, decided 2026-11-16, and light on light still merges); the connected art in the ring's colour (`strong-muted`: it changes the look of «connected» on every frame, not only under focus). The art stays `fg` and does not follow the ring: it is the sign of «connected» and is always seen. Only the mascot has the band: F1's ring elsewhere stands on a container's surface, never on art in `fg`.
- **focus · TV:** a remote has no hover, so the mascot's focus on the TV takes the hover's behaviour with the
  ring: the frame cycles `brand-blue` → gold → pink → green over 3s while the focus stands on the mascot, and the label
  gives a glitch shadow, 0.3s, once, as the focus arrives. The card's cell is a frame of that motion (replica
  `focusHover`; connecting keeps its loader and its gold, OK is blocked there). Rejected: the label's glitch on
  a loop while the focus stands (a twitching word on a screen watched for long pulls the eye, as the rejected bell
  sway did, K1); a still glitch shadow for the whole focus (no longer a hover, a new kind of label). On the desktop
  and on a tablet with a keyboard the focus is the ring alone: there the real hover exists under a mouse.
- Replica only: padding 24 at D 217, 16 below; `dimmed` (no-servers home) is 60 %.

### F5 — Cards, navigation, messages

Replicas: `SelectServerBtn`, `BottomNav({ active, focus, labelFollowsFocus, size })` (`NAV_SIZE`; the
card holds the same numbers in `NAV_PILL`), `Ping`, `ContentWarning({ text })` (the warning in the
content). The card draws the navigation in four cells: calm, `focus` on Settings, `labelFollowsFocus`,
and `compact` 40.

- **One cue per container.** A card or group is a fill or a ring, never both. A card: fill `surface`,
  no ring, radius 12 on the phone and 8 on the desktop (`--round-card`). A list row: no ring and no
  fill at rest; hover `surface2`, pressed `surface3`; selected — a neutral fill one step above the hover:
  `surface3` in a list on `surface` and in a table on `bg` (there hover is `surface`; `surface2` is too
  close to it in dark), no ring and no colour, unchanged under the pointer. The row's checkbox, radio
  and selection `check` (`accent-green`) stay as they are. Premium without access — 0.5 + `lock`. The
  card draws its specimens on `bg` (`GridCard` `stage`), where a fill shows.
- **Cards and rows:** min-height 40 (56 with a caption), padding 8 4 8 12, gap 12, flag 24×16 (radius
  4); on the app's own lists a row is 48 on the phone and 40 on the desktop, 56 and 48 with a second
  line (Geometry, «Rows and list items»). The title in row-title (Fira Sans 500 14/20); caption body-s `muted-fg`; leading icon 16 in a 24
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
- **Navigation, focus** (keyboard, D-pad): the F1 ring round the item; the item in focus shows its own
  label, so a place is named before it is chosen, and, if it is not the active one, takes a `surface2`
  fill.
- **Navigation, `labelFollowsFocus`:** one item is named at a time — while there is focus, the focused
  one, else the active one; the active item without focus keeps its `accent-blue` fill and glyph. The
  pill is then no wider than one label (the two pages give its width differently: the F5 card «176 + the
  label», K32 «164 + the label»). On Android TV the pill stands in the lead column under the logo, centred, and names its
  items this way (K32).
- **Navigation, `compact`** — the TV's pill: 40, padding 4, gap 8, item 32, icon 20, label the same
  (`NAV_SIZE.compact`). It stands over the mascot and has to be lower than its visor, so as not to
  outweigh the main action (K32).
- **Extension top-bar:** 48, `surface`, padding 0 16, logo left, status dot 24 (8 dot) right.
- **Messages:** a warning in the content — `accent-bg-yellow` + ring and icon `accent-yellow`, words `warning-fg`, padding
  12, icon 16 (sheet D5); the specimen draws it at radius 12, gap 8, body-s. A note in the content —
  plain text, body `muted-fg`, with no fill, ring or icon. A copy is confirmed by the
  button itself: the F1 «copied» state, no toast. Every other message is an F8 toast of three kinds:
  success `accent-green`, warning `accent-yellow`, error `danger`.

### F6 — Sheet

Replica: `Sheet({ title, icon, iconColor, back, close, maxHeight, footer, actions })`. Anatomy, constraints and
platforms in Containers.

### F7 — Long names (device and server)

- Device: name at most 13 characters (a backend limit), a counter while editing; model and platform —
  one line with ellipsis, the full text in `title` on hover; the «Основное» / «Текущее» tags never
  shrink, the ⋮ menu is always visible.
- Server: country and server name — one line with ellipsis; ping and arrow never shrink (flex-shrink
  0). The location under the mascot — at most 2 lines, then ellipsis. Search matches the full name, not
  the visible part.

### F8 — Notifications: components

Replica: `Toast({ title, action, tone: success | warning | error, progress, width, remote })` — the app toast;
`TOAST_TONE` holds those three kinds and no other.

- **Push toast** (extension): `surface`, 1px `accent-yellow` ring, 8px `accent-yellow` left edge,
  radius 8, padding 12, gap 8, shadow `0 8px 20px overlay-inv`. Title label 14/20, body body-s
  `strong-muted`, cta an F1 secondary compact (32, label-s); × 12 `muted-fg` in a 24 zone. A 2px `divider` timer bar at
  the bottom shrinks over 5s; on hover the timer and the bar are paused. body and cta are nullable —
  their blocks are not rendered.
- **App toast:** the same toast in the app, three kinds by the colour of the ring and the 8 left edge,
  and no others: success `accent-green`, needs attention (warning) `accent-yellow`, error `danger`.
  Surface, 1px ring, radius 8, a 2px `divider` timer bar along the bottom; the title in label 14/20, the
  ×, a `dense` ghost icon-btn 24 with a 12 glyph in `muted-fg`; the action — an F1 secondary compact
  («Undo», «Reconnect») — is what the toast offers and the × only dismisses it, so the × stays the
  smaller. **Phone** (`width` 358, the column): padding 12 8 12 12; the title wraps in full, with the ×
  on the first line at the right, and the action stands under the text, 8 below it, at the left; at
  least 48 (`--control` + 8), so a one-line toast with no action stays 48. The limit is 6 lines of
  text — 146 with no action, 186 with one, under a quarter of the phone's height (791 dp, 23.5 %); a
  longer text ends its sixth line in «…» (`TOAST_LINES`). The message budget is 200 characters:
  Tektur 500 14 in a 297 line is 7.08 px a Latin character and 6.68 a Cyrillic one, so 200 Latin (220
  Cyrillic) characters word-wrapped take 6 lines; Chinese is about 14 px a character, 126 characters
  in 6 lines. **Desktop** (no `width`): one line 40 (`--control` + 8), padding 0 8 0 12, gap 8: the
  title, at the right the action, then the ×; the toast hugs its content, from 328. Without an action it
  hides after 3s, with an action after 5s; the timer bar runs over that time. A copy shows no toast — F1
  «copied». On the phone it stands above every sheet and dialog, 16 under the status bar, 16 from each
  edge: 358 wide (`MOBILE_TOAST_BOX`, `MOBILE_TOAST_WIDTH`; DM5).
- **Phone toast stack:** up to three. The newest stands in front at its own height; the two older ones
  behind it are cut to the front one's height, with their content hidden, and peek 8 and 16 under its
  bottom edge at scale .95 and .9. The stack hangs from the front toast's bottom edge, whatever its
  height; when the front one leaves, the next takes its own height over 200ms (`ToastStack({ toasts,
  width })`, the newest first).
- **TV toast (`remote`, K35):** the desktop's line. A toast with an action takes the D-pad on the action at once (the F1 ring) and stays until OK presses the action or Back dismisses it: no ×, since its place is the remote's Back, and no timer bar, since the toast does not leave by itself. Padding 0 12, so the ring (2 clear, 3 wide on the TV) keeps air inside the toast's edge. The arrows do not take focus out of the toast. Replica: `Toast({ …, remote })`; the card draws it as a third specimen of the app toast: action in focus, no × and no timer.
- **App toast specimens:** success — «Rule removed» with Undo, «Profile imported»; warning — «Applies
  on next connection» with Reconnect, «Subscription not updated»; error — «Could not connect» with
  Retry, «Network error».
- **Inbox card:** radius 12, padding 12, a `surface3` line above the footer (time code-s `muted-fg`,
  cta right, an F1 secondary compact). Unread — `surface2` + `border`, an 8 dot in a 12 ring
  (`accent-pink` 50 %), pulsing twice when its container opens (F11; with reduced motion, not at all). Read — `surface` + `surface3`; the 16 dot slot stays, so the row does
  not jump. The app's replica, `InboxCard({ title, body, time, action, unread, width })`, draws it across
  its container's column (the phone's sheet 358, the desktop's drawer 504) as the notification centre's
  card (K30): the title in label 14/20 on one line with an ellipsis, then the 16 dot slot and the ×, a
  `dense` ghost icon-btn 24 with a 12 glyph in `muted-fg` as the app toast's, 8 apart on one centre line;
  the body in body 14/20 `strong-muted` wraps in full and is never cut or scrolled inside, a `surface3`
  line under it; the footer's compact button line stays with or without an action. `body` is a string or
  a list of parts, each a string or `{ link, live }`: a live link is the body's own size in `accent-blue`,
  underlined 1px at offset 3 (the F1 link's look) and opens the browser; one that is not live is plain
  text.
- **Bell:** `notifications` 24 in a round 32 button before the status dot; hover `surface2`, focus the F1 ring, 2px
  `focus` (`strong-muted`); unread — an 8 `accent-pink` dot ringed in the top-bar colour, and a sway (the app's bell
  keeps the dot and does not sway, K1). **Badge** on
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

Replica: `RightDrawer({ title, back, footer, actions, touch })`, placed in `DRAWER_BOX` (`design/cross-platform/kit-shell.jsx`). `touch` keeps the
phone's scope of the tokens instead of the desktop's (a tablet in landscape, K36). Anatomy, constraints and platforms in
Containers.

### F13 — Dialog

Replica: `Dialog({ icon, title, body, scope, cancel, verb, tone, desktop, focus })`, `tone` `destructive`
(default) or `neutral`; `focus` `cancel` or `verb` rings the button a D-pad holds (the TV's Back from Home, K32). Destructive — an irreversible action or the loss of done work: the icon
`accent-pink` on `accent-bg-pink`, the verb the danger button. Neutral — a confirmation of a step that
destroys nothing but has a consequence to accept first (switching the app's disguise closes the app;
Cross-platform NM35): the icon with no hue, `fg` on `surface2`, the verb an F1 primary. The rest is the
same. Anatomy and constraints in Containers.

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

- **when:** actions on the row the ⋮ belongs to: a provider, my own configs, a server, an
  extension device. Auto rows (K10–K12) have no ⋮ and no menu (K10, K12 cards): the balancer strategies
  are set in Settings, one per engine (K14, K15). On the phone no row has a ⋮: any server's menu opens by a long press on its row (phone, tablet), and by a right click on the desktop, where the ⋮ is in the row: the panel then stands under the row, right edge on its buttons. On the TV there is no visible ⋮ either: a long OK (and the remote's Menu key) on a server of the user's own, or on a provider's tile, opens the menu at it (K33, «Options and delete»).
- **anchor:** `more_vert` 16 in a 32 box; `muted-fg` while the menu is open.
- **place:** under the anchor, 4 from it, left edge on the anchor. No room below — upward, 4 above the
  anchor. Would cross the container's right edge — right edge on the anchor.
- **panel:** `surface2`, 1px `border` ring, radius 12, padding 4. No shadow: only the nav pill and
  toasts cast one. Width hugs the content, 160 to 280.
- **item:** 48, padding 0 12, radius 8; icon 16, gap 12, label 14/20. hover `surface3`, pressed
  `border`, focus the F1 ring (2px `focus` = `strong-muted`, offset 2). The card draws 48 only; the replica
  (`MENU_ITEM_HEIGHT`) sets `2 × --control` − 32, so 48 on the phone and 32 on the desktop's grid.
- **destructive:** always last; icon and label `danger`. It opens dialog F13: nothing is deleted from
  the menu itself.
- **choice:** the panel of an open select (K14: TLS fingerprint) — the
  current item has a trailing `check` 16 `accent-green`.
- **close:** choosing an item, a click outside, Esc. **keys:** arrows move focus, Enter chooses.
- **motion:** appear — opacity and scale .96 → 1 from the anchor's corner, 150ms ease-out; hide —
  opacity, 100ms ease-in.
- **Kinds:** provider — Account, Support, Details, Delete (K10, K12; Account and Support only when the
  subscription gave a link; Details always, opens the subscription details AS12, AP10, AM14); my own configs — Rename, Share (K10; Share opens K29); server — «Add to favourites» or «Remove from favourites», «Check ping», and for a server of the user's own also Rename, Share and Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo; SM23) (K11, K12, K36; the card «Server options · app»; B-0471, B-0472); extension device — Удалить (→ E3b). The replica's `MenuPanel` also
  sits under a field (suggestions) or a chip (its menu).

### F19 — Settings group

Replicas: `SettingsGroup({ children })`, `SettingsGroupRow({ icon, label, description, tone, value,
control, trail, state, danger, density, children })` — `density` `phone` (default), `popup` or
`desktop`; `children` is the tall row's control — and `SettingsGroupFactsRow({ facts, label, trail, state })`.

- **when:** the items of one section, titled on every platform — popup, phone and desktop: an overline
  above one block, 12 to the block; blocks sit 24 apart. The desktop settings tabs (simple and
  advanced) draw each section as one block in the tab's column (NS, NP), rows 40 (`density` `desktop`);
  the blocks stand in the desktop drawer too, see Kinds.
- **block:** a `surface` fill and no ring — one cue per container — radius 12 on the phone and in the
  popup, 8 on the desktop (`--round-card`), no shadow. Between rows a 1px `border` line, inset 12 from
  the left (the row's padding), to the right edge: rows are divided by that line, not by a gap.
- **row:** at least 48, or 56 with a second line, on the phone; at least 40, or 48, in the extension popup
  and on the desktop; padding 8 12 (4 12 in the popup and on the desktop), gap 12; icon 16, the label in row-title (Fira Sans 500 14/20); 4 under
  it a second line in body-s: the chosen value in `muted-fg`, or the description in `muted-fg` (`danger`
  for a danger note). At the right one of: a control (F3 toggler or checkbox, a segmented row — 32, 28 on
  the desktop — an F1 compact) or the trailing glyph 12 `muted-fg` ending on the row's padding, on the
  row's centre line — › a screen of its own, ⌄ expands in place, ⌃ expanded, ↗ leaves the app: the
  browser, or the system's settings (Kill switch, NM2, NM33); no chevron points left. A value does not
  stand at the right: it is the second line, and the label keeps the whole width.
- **wrap:** the label, the value and the description wrap at a word's edge and are never cut with «…»:
  each further line of the label grows the row by 20, each further line of the second one by 16, the
  padding above and below stays 8. An ellipsis belongs only to the name of a server, a provider, a device
  or an app in a list row (F7), never to settings text.
- **tall row:** a large control (theme swatches, the scale, Mimic's tiles, an expanded list of languages)
  is a taller row of the same block: padding 12, the label line 24, the control 12 under it across the
  row. Never a card of its own.
- **states:** hover `surface2`, pressed `surface3` — only on a row that navigates or acts (a toggle row
  toggles on the whole row); focus the F1 ring (`strong-muted`) inside the row (offset −2); disabled 0.4, no hover.
- **destructive:** icon and label `danger` («Выйти»), the block's last row; it opens F13.
- **stand-alone card:** only for a thing with its own content and state, never for a single setting —
  the authorisation code (E1), the subscription summary (K11), Geo files with its download (K17), a
  rule group (K16), the connection card (K22).
- **value row** (`SettingsGroupValueRow({ label, actions, control, children })`): a fact read off a
  thing (an address, a resolver), or a setting whose control takes the row's whole width. Padding 12;
  the label in label-s `muted-fg` on a 16 line, wrapping; 4 under it the value in its own role — an address
  in code-s `fg`, wrapping where it must, never cut — or 8 under it the control, 32, across the row.
  `actions` (F1 ghost icon-btns, 8 apart: show, copy, share; 32 on the phone, 28 on the desktop) stand at
  the right end of the label line, over the value: that line takes their height with the label centred
  on it, the row's top padding is 8, and the 48 hit area reaches the row's edge. The value under it takes
  the row's whole width. The
  subscription details use the same F19 blocks on the phone and in the desktop drawer: one content,
  only the container changes (Cross-platform AS10, AS12, AP10, AM12, AM14).
- **facts row** (`SettingsGroupFactsRow({ facts, label, trail, state })`): several facts of one thing that change
  together in one panel, under one entry (the hotspot's network, K37: name, password, band). Padding 12; a line per
  fact — the label in label-s `muted-fg` in a column as wide as the longest label, 16 to the value in body 14/20
  `fg` (`code` sets it in code 14/20), lines 4 apart; a value wraps in its own column and is never cut. At the
  right one › 12 `muted-fg` on the row's centre line; the whole row is one target: hover `surface2`, pressed
  `surface3`, focus the inset ring. It has no title of its own: the facts' labels name it, and `label` (the
  panel's name) is for a screen reader. A fact that is absent has no line. The card draws three facts, hover, one
  band with a long name, and the Russian row.
- **Kinds:** phone settings (Cross-platform NM1, NM2, the Routing screen NM3, NM6–NM8, Info
  IM1); the desktop settings tabs, one block per section in the tab's column (NS, NP; K13); popup
  profile and settings (Extension New E1, E4, D2, D3, D4); the desktop drawer — the
  subscription details, the link confirmation and Share (Cross-platform AS12, AP10, AS14, SS5): the
  same blocks as on the phone, one content, only the container changes. Not a block: a stand-alone
  card (E1, K11, K17, K16, K22).

### F20 — Camera view: the «Scan QR code» sheet

Replicas in `design/cross-platform/system.jsx`: `CameraView({ state, width, style, children })` (`state`
`scanning`, `denied` or `unavailable`; `children` is what a read led to, in the camera's place — a link
connecting, or one that failed with «Scan again» (K38) — laid out as `denied`; the square keeps its size, so the
sheet does not move), `QrScanner({ camera, message, children })` (the camera and, 8 under it, the message line),
`QrScanSheet({ back, ...scanner })` (the F6 sheet around it) and `SCAN_TITLE` («Scan QR code»). The card,
`design/ui-kit/camera.jsx`, is generated by `tool/design/cards/f20.py`.

- **when:** the phone only. One scanner for everything the phone reads (the person, 2026-11-24): a QR says what
  it is itself, so the camera is one and leads where the code leads, as a phone's system camera leads by a link.
  The top bar's QR (K1) opens the F6 sheet without × titled «Scan QR code», with `qr_scan` over the home (AM8).
  K7's QR beside Paste and the «Scan QR code» link of Send to TV and Receive from TV open it a step deeper in the
  same container, with ← and the title «Scan QR code» in the icon's place, back to where it was opened (AM34).
  No scanner on the desktop or in the extension. Rejected: the top bar only (the sheet would have to be closed
  and the glyph in the header known); a camera in each flow (three cameras for one code, and a code of the other
  flow refused).
- **view:** a square across the sheet's column (358), radius 12, a 1px `border` ring, `bg`; the camera
  image fills it. Nothing else is drawn over the image.
- **framing:** in `scanning`, the framing square, 240, centred, a 1px `accent-blue` ring, radius 12.
- **message:** 8 under the camera one body-s line, centred, always reserved (16): empty while the camera reads.
  A code that is none of the app's reads «Not a Glitch code» in `danger-fg` and the camera keeps reading (AM32);
  the line goes when an app's code is read and when the sheet closes. Reserved because the camera sees other QR
  codes in a row, and a sheet growing by 24 with each would jump under the hand. Rejected: `muted-fg` (it reads
  as a hint, not as the answer to what the camera is pointed at); an F8 toast (it leaves while the person looks
  for what is wrong); the failure in the camera's place (the camera is needed to point it at the right code).
- **read:** what is read goes through the same parsing as a link from outside, and the destination container
  replaces the sheet (one sheet at a time, F6; on the phone it is the same sheet with its title, icon and content
  changed, and the height moves, F14). The scanner is not in the ← stack. A config or a subscription — K7's
  confirmation (AM10 a subscription, AM16 one server; a raw config or several servers — step 2.1 or 2.2); a
  TV's code — Send to TV or Receive from TV with the link opened at once (AM25, DM7); a routing profile — its
  import (AM11). The scan is the person's action, so there is nothing to confirm; a link from outside still waits
  for Connect. No footer and no buttons: the scanner stores and sends nothing, each destination has its own
  button (Add, Send, Save). Rejected: «Enter manually» and Paste under the camera (a scanner opened from the top
  bar does not know what to enter).
- **in place:** what the read caused stands in the camera's place, laid out as `denied`: the TV's link
  connecting — the F1 loader, 12, «Connecting» (body `strong-muted`) and 4 under it the host from the code
  (AM33) — and its failure: the glyph 32 `muted-fg`, what happened in title, what to do in body `muted-fg` and
  24 under them the F1 secondary «Scan again», which brings the camera back — a code expired (`timer_off`,
  AM27), the TV not reached (`lan`, AM28). The sheet stays a scanner (K38).
- **states:** `denied` — no image: `qr_scan` 32 `muted-fg`, 12 under it «Camera access is off» (body,
  `strong-muted`), 24 under that the F1 secondary «Allow access», laid out as the K3 empty state.
  «Allow access» asks again; a permission refused for good opens the app's system settings from the
  same button (AM9). Opened from a form, the sheet leads ← back to the fields (AM34).
  `unavailable` — no camera, or another app holds it: the same as `denied` without the button, `qr_scan`
  32 `muted-fg` and 12 under it «Camera is unavailable» (body, `strong-muted`) (AM19). The way out is swipe,
  back and the scrim, and from a form ←.

## Containers

Sheet (F6), drawer (F12) and dialog (F13) are one system. Scrims are a flat `overlay`, no blur, dimming
in every theme. Motion in F14.

**Which container**

| content | popup 360×600 | mobile 390×844 | desktop simple 744×730 | desktop advanced 1180×730 | tablet, landscape 1280×800 |
|---|---|---|---|---|---|
| reading, form, steps | sheet | sheet | drawer | drawer | drawer (F12) · touch |
| choice and menu | sheet | sheet | by content: dropdown or drawer | by content: dropdown or drawer | drawer (F12) · touch; the ⋮ and long-press menus are F18 |
| destructive action, or a neutral confirmation of a step with a consequence | dialog | dialog | dialog, top-bar outside the scrim | dialog, top-bar outside the scrim | dialog (F13), 358 |
| promo on open | banner (an F13 kind, G9) | — | — | — | — |

A tablet in portrait is the phone's shell: its sheets are F6 up to 500, centred on the screen (K36).

**Title budget** (all three). The title wraps to at most 2 lines and is never truncated. Budget = title
width ÷ the average character width of Tektur 400 16, down to a multiple of 4. The average is measured
on five Russian and five English titles with spaces: 9.26 px for Cyrillic against 8.10 for Latin, so
the count uses Cyrillic. Localized titles are chosen to fit — rephrase the string, never shrink the
type.

| container | title width | per line | 2 lines |
|---|---|---|---|
| sheet, popup 360, icon and × | 248 = 360 − 2 × 16 − icon 40 − × 40 | 24 | 48 |
| sheet, phone 390, icon, no × | 318 = 390 − 2 × 16 − icon 40 | 32 | 64 |
| drawer 536, × | 468 = 536 − 2 × 16 − × 28 − gap 8 | 48 | 96 |
| drawer 536, ← and × | 432 | 44 | 88 |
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
  Tablet, portrait: 500, centred on the screen, at most 80 %, no ×. Tablet, landscape: no sheet — the
  drawer (F12) `touch` stands in (K36).
- **handle** 48×4, radius full, `divider` at 80 %, 8 from the top, centred.
- **header** min-height 32: an icon 16 in a 32 box, coloured by meaning; the title in title 16/24 `fg`
  (≤ 2 lines); **close** — F1 ghost icon-btn 32 `close`. **actions** (replica only) — the content's own F1
  ghost icon-btns in the header row between the title and the close (K10's pair: «Update all», «Ping all»).
- **body** by content; the scroller is 4 larger on every side and inset by the same, so it never cuts the 2px
  focus ring of a field at the column's edge; beyond the max it scrolls inside under a 36 fade into `surface`; the header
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

- **K30 app exception:** the notification centre uses the right drawer on every shell, including the
  phone, bounded to the available viewport; see Flow U below.
- **when:** everything a sheet does on the phone: reading, form, choice, steps. Destructive → dialog.
- **window chrome** — top-bar 40, rail 56 and the bottom-status-bar stay outside the scrim; the drawer
  runs from the top-bar's bottom edge to the window's bottom (or the status bar), no 8 gap.
- **panel** 536, fixed (never grows with the window), `surface`, 1 `border` on the left (an inset
  ring that takes no width), no radius or shadow, padding 12 16 (body 504).
- **header** from 48: title 16/24 at the left, ≤ 2 lines (two 24 lines); close F1 ghost icon-btn 28 at
  the right; ← `arrow_back`, ghost 28, in replaced content. **actions** (replica only) — the content's own
  F1 ghost icon-btns in the header row between the title and the close (K10's pair). The drawer opens
  the desktop scope of the tokens: its controls are 32.
- **touch:** a tablet in landscape (window from 840 wide and 480 high, K36): the drawer replaces every
  F6 sheet, in the phone's scope of the tokens: controls 40, ← and × F1 icon-btn 32 with a 48 hit area,
  rows 48. Width 536, from the system's status bar to the bottom of the screen; closes by ×, a tap on the
  scrim, the system back. With the keyboard up the drawer ends over it (K36, TB15).
- **body** fills the rest and scrolls inside; header and footer stay; thin scrollbar, visible on hover
  and while scrolling. **footer** only for actions other than closing; in a stepper — a full-width
  secondary at the body's bottom.
- **scrim** `overlay`, flat: 152 = 744 − 56 − 536 in the simple window (`SIMPLE_WINDOW`); the home body
  keeps its width and slides left under it by `SIMPLE_SLIDE`, content centred in that strip, the rest under the panel. It covers the whole body right of the rail, the drawer's own scrim taking the side;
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

- **when:** the destructive — an irreversible action or the loss of done work: the icon `accent-pink` on
  `accent-bg-pink`, the verb a danger button. Or a neutral confirmation: the action destroys nothing, but
  its consequence is accepted beforehand — switching the app's disguise closes the app (NM35); the icon
  `fg` on `surface2`, the verb an F1 primary, the rest as for the destructive. Everything else is a sheet
  or drawer. **scrim** `overlay`, flat; a tap on it does nothing.
- **card** centred, radius 16, `surface`, 1 `border` ring, no shadow, padding 24, gap 16. Width: popup
  328 = 360 − 2 × 16 (centred in the popup), phone 358 = 390 − 2 × 16 (centred on screen), desktop 400
  at any window width (centred in the area under the top-bar), tablet in both orientations 358, as on
  the phone (centred on screen). Height by content, no inner scroll — if
  it does not fit, it is not a dialog.
- **icon** box 40, radius 8, glyph 24; destructive `accent-pink` on `accent-bg-pink`; neutral `fg` on
  `surface2`.
- **title** title 16/24, a question with a verb («Удалить устройство?», «Stop adding?»), ≤ 2
  lines. **body** body 14/20 `muted-fg`: names the consequence — never «Are you sure?».
- **scope** (optional): the name in `fg`, one line; the detail (model) under it in `muted-fg`, ≤ 2
  lines; icon 16; `bg`, `border` ring, radius 12, padding 12.
- **actions:** two F1 buttons of equal width, gap 12: «Cancel» at the left, the verb at the right
  (danger; for a neutral one, primary) — on every OS. No third button, no ×.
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
- **Neutral copy (EN, drafts):** NM35 — icon `visibility_off`, title «Switch to Fast Weather?», body «The
  app closes. The VPN stays on.», actions Cancel and Switch (primary).
- **Kinds:** destructive (Extension New E2 sign-out); destructive + scope (E3b remove device); neutral
  (Cross-platform NM35, the disguise); exit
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
| dot | ring scale 1 → 1.6, opacity .5 → .15 | 0.9s × 2 | ease-in-out | panel opened; in the app the notification centre opened (K30; `InboxCard` replica, keyframes `nt-pulse`) |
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

Anatomy (L / R = knob edges on the 36 track; the knob is 16, the inset 2, the travel 16): rest 16×16,
L 2 R 18 → press, pill 21×16, L 2 R 23 → switching, leading edge at the end, L 13 R 34 → bounce
≈14.5×16, L 19.5 R 34 → rest 16×16, L 18 R 34.

| element | change | time | curve | trigger |
|---|---|---|---|---|
| press | knob 16×16 → pill 21×16, pinned to its edge: off — R 18 → 23, on — L 18 → 13 | 150ms | `cubic-bezier(.32,.72,0,1)` | pointerdown on the toggler or its setting row; keydown Space |
| hold | the pill holds while the press lasts | — | — | finger or button still down |
| switch | trailing edge travels the full 16, leading edge to the track's end and stops there: the track squeezes the knob back into a circle. off → on: L = 2 + 16·p, R = min(R₀ + 16·p, 34), R₀ the leading edge at release (23 after a full press); on → off mirrored. The spring's overshoot hits the track's edge — the knob briefly squeezes to ≈14.5×16 and recovers | ≈370ms | spring ζ 0.6 · ω 16 | released over the toggler; keyup Space |
| colour | off — track with no fill, 1px `muted-fg` ring, `muted-fg` knob; on — `fg` track, `bg` knob; opacity crossfade | 200ms | `cubic-bezier(.32,.72,0,1)` | with the switch |
| cancel | pill → circle in place, value unchanged | ≈370ms | spring | pointer left before release |
| from code | the knob travels without the press stretch; the same edge bounce at the end | ≈370ms | spring | sync, settings reset: no press |
| interrupt | a new press starts from the current shape and position | — | — | pressed again mid-switch |
| hover | one step to `strong-muted`: off — ring and knob, on — track | 200ms | ease | as F1 |
| reduced motion | no stretch or travel: the knob crossfades from the old edge to the new, the colour crossfades | 150ms | ease-out | prefers-reduced-motion, as F14 |

Shape: `border-radius: 999px`, as in iOS — a circle at rest, a pill when stretched; one property,
width, no jump between shapes. A press stretches the knob by a third. The squeeze on the spring's
overshoot, ≈14.5×16, is the one moment the knob is narrower than its height. A short tap releases before
the press completes: R₀ < 23, a shorter pill, the motion still continuous. The knob is two edges, L and R
from the track's left edge. p is the damped spring ζ 0.6, ω 16 (the shared spring above), in Flutter
`SpringDescription(mass: 1, stiffness: 256, damping: 19.2)`.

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
UI-kit lacks. Frame ids: flow prefix A (Add Config), S (Server selection), N (Settings), U (Notifications), I (Connection
info), D (Diagnostics for support), H (Wi-Fi hotspot), then S simple / P advanced / M mobile, then the step — AS1, NM3. The
two platform flows are numbered by frame only: T (Android TV) is `TV1`–`TV72`, B (the tablet) `TB1`–`TB17`.

Each jsx file runs in its own scope and publishes its components on `window` (`Object.assign(window,
{…})`). The exports column lists what each card's section publishes.

| id | label | file | exports |
|---|---|---|---|
| K1 | Window and header — win-header simple / advanced / under a dialog, the mobile header | `design/cross-platform/kit-shell.jsx` | `WinHeader`, `MobileHeader`, `LogoText`, `ScreenHeader`, `HeaderBell({ unread, state, plate })` (`plate` is the colour under the bell, which the dot's ring takes: the headers' `surface`, the tablet band's `bg`, K36), `PHONE_ACTION_GAP` (16) |
| K2 | Rail — 56 in advanced and simple, quick-theme-toggler, the Wi-Fi hotspot's item (Windows, while its switch is on) | `design/cross-platform/kit-shell.jsx` | `Rail({ active, mode, themeTarget, hotspot })` (`hotspot` adds the Wi-Fi hotspot's item, K37, before settings), `RAIL_HOTSPOT`, `QuickThemeToggler` |
| K3 | Empty state — No servers (on the TV, K33, `focus` draws the button as the one the D-pad holds; `title` and `body` are the words of an empty provider's list — the same state with another cause and no button of its own) | `design/cross-platform/kit-shell.jsx` | `EmptyState({ layout, actions, focus, title, body })` |
| K4 | bottom-status-bar — subscription status, the advanced footer and its last line, the connection mode's chip (the footer's rows span the 392 column in body-s: the name up to 80 and the first to give way, cut with an ellipsis; the bar takes the rest, then the volume, the note from 96 at the right edge, never narrower than its own word, which is not cut) | `design/cross-platform/kit-shell.jsx` | `StatusBar`, `SubscriptionsFooter`, `TrafficBar`, `ModeChip`, `ModeLine`, `MODE_LINE` (40) |
| K5 | Advanced — servers table header and connection details | `design/cross-platform/kit-shell.jsx` | `ServersTableHead`, `ServersToolbar`, `AdvancedDetails`, `TABLE_COLUMNS`, `TABLE_COLUMN_MINIMUMS`, `SERVERS_TABLE`, `TABLE_RULE` |
| K6 | Supported formats — the list of formats | `design/cross-platform/kit-controls.jsx` | `SupportedFormats({ open, trailing })` (`trailing` stands at the right end of the formats line: K38's «Send to TV» at K7 step 1) |
| K7 | add-config-stepper — the seven add steps (1, 2.1–2.3, 3, 3.1, 4); its field has no reserved message line (exception to F2): the line, gap 4 and one body-s 16 line, appears only with a message (the http warning, a read error) and moves Paste down; its budget is 56 characters in the phone's sheet (358) and 80 in the drawer (504). The field is the F2 config editor: the value wraps at its tokens' edges and the field grows 32, 52, 72 … with its value until the container reaches its maximum height — the phone's sheet 80 % (675, 591 left for the stepper), the desktop drawer the bottom of the window — then scrolls inside, vertically only, with the thin thumb, and never sideways; Paste, Supported formats and Add stay in place, only the field gives way, and below three lines it stops giving way and the container's body scrolls. It numbers its lines, colours INI, YAML and JSON (`--syntax-*`) and folds JSON and YAML (F2, «Config editor»). Step 1: the field is empty, Add is a full-width F1 secondary, disabled; QR (secondary-icon `qr_scan`) beside Paste only on the phone, and Paste stretches to it; the desktop has no QR in simple or advanced, and Paste is as wide as its label. QR opens the «Scan QR code» sheet (F20) a step deeper, with ← back to the field (AM34): the camera is the one the top bar's QR opens, and what it reads goes where a link from outside goes — a subscription to the confirmation (AM10), a TV's code to Send to TV; the scanner does not fill the field. QR stays here, and not only in the top bar: Paste and QR are the input row, a person with a QR in hand looks for the camera where they type, and the home's header is under the sheet's scrim. Step 1, while the field is empty: at the right end of the Supported formats line stands an F1 link with an icon, «Send to TV» (`send` 12) — the way to send a config of one's own to a TV (K38); the same on the phone and on the desktop. A link, not a third button beside Paste and QR: Paste and QR bring a config in here, this one takes it away from here, and the row of buttons stays the input row. With a value in the field there is no link: the person is adding it here. Step 4 shows the link whole, wrapped at its tokens (an ordinary subscription link in 2 lines), no ellipsis. Step 3: a first fetch that fails temporarily (5xx such as 503, or 429 with a Retry-After of a few seconds) is retried for a few seconds under the same loader; a 429 asking for minutes or more is not waited out. If it still fails: step 3.1 (AS13, AP11, AM15). Step 3.1 (`FetchFailure`): the top as in step 3 (field, Paste, QR disabled, valid line at 40 %); in place of the loader, the title «Couldn't fetch the subscription» (fg), 4 below it the reason in a few words in body-s danger, never the address («Server unavailable (503)», «Too many requests (429)», «Timed out», «TLS handshake failed», «Not found (404)», «Rejected by the provider (403)» for the other 4xx, «Couldn't be fetched» for anything else), 4 below that «Retried every hour if kept» (body, muted-fg); 8 below, two full-width F1 secondaries of equal width, gap 12: Delete (delete_forever) left, Keep (check) right. No danger: this is not an F13 confirmation. Keep closes the container with the subscription added, empty, retried every hour; Delete removes it and closes. Closing step 3.1 any other way (×, Esc, scrim, swipe) opens the F13 dialog «Delete the subscription?» / «It couldn't be fetched.» / Cancel · Delete (`ExitDialog` with `work="failed"`; `work="checked"` is «Stop adding?» / «Nothing will be saved.» / Cancel · Stop, step 2.2): Delete deletes the subscription, Cancel returns to the step (AS16, AM18). Container title: Add configuration. Subscription details: see Flow A (screens-add-config-more.jsx: AS10, AS12, AP10, AM12, AM14) | `design/cross-platform/kit-controls.jsx` | `AddConfigStepper({ …, focusAction, paste, sendToTv })` (on the TV, K34, `focusAction` rings the step's one button — Add, or Done at step 4 — and `paste` false leaves out the Paste button: a TV has no clipboard; `sendToTv` is K38's link at step 1, on by default), `ExitDialog` |
| K8 | Ping and protocol — ping thresholds, protocol colours, the mark of an unencrypted server | `design/cross-platform/kit-servers.jsx` | `ProtocolLine({ transport, network, unencrypted, compact })`, `UnencryptedMark`, `PROTOCOL_COLOR`, `UNENCRYPTED` (the ping is `Ping` / `pingColor` in `design/cross-platform/system.jsx`) |
| K9 | Status under the mascot — desktop simple and mobile, four states, and in a proxy mode the mode's word and the proxy's address as a link | `design/cross-platform/kit-servers.jsx` | `ConnectionStatus({ …, mode, address, linkState })`, `PROXY_NOT_RUNNING`, `STATUS_LINK` |
| K10 | Provider choice — choose-provider: Auto, the line of servers left out of it, providers, the meta line | `design/cross-platform/kit-servers.jsx` | `AutoRow`, `LeftOut`, `LEFT_OUT`, `ProviderRow`, `ProviderList`, `ListHeadActions`, `PROVIDERS`, `FavouritesRow` (the row after Auto) |
| K11 | Server choice — choose-server: subscription summary, servers | `design/cross-platform/kit-servers.jsx` | `ServerRow`, `ServerList`, `SubscriptionSummary`, `SERVERS`, `FAVOURITE_SERVERS`, `RowActions`, `serverMenu`, `ServerMenu`, `ROW_META`, `MetaLine`, `autoAcross` (the Auto row's caption, «Least ping across <pool>») |
| K12 | Advanced servers table — rows, groups, the Automatic chip, the left-out line under Auto | `design/cross-platform/kit-servers.jsx` | `TableRow`, `TableAutoRow`, `TableGroup`, `GroupHeader`, `AutoChip`, `ServersTableBody`, `TABLE_GROUPS`, `OWN_TABLE_GROUP`, `FavouritesGroup`, `FAVOURITE_TABLE_ROWS`, `TableActions` (`TABLE_ACTIONS` is in `kit-shell.jsx`) |
| K13 | Settings page — tabs, desktop setting rows, the phone's settings group (F19) | `design/cross-platform/kit-settings-page.jsx` | `SettingsTabStrip({ tabs, active, hover, clear })`, `SETTINGS_TABS`, `SIMPLE_TABS`, `DESCRIBED_LABEL_COLUMN`, `FieldRow`, `SettingCard`, `SectionOverline` |
| K14 | Interface — mode, engine and the balancer strategies, language, theme, scale, Mimic to app | `design/cross-platform/kit-settings-interface.jsx` | `Segmented` (`tabs` — the desktop's tab strip), `SELECT_RING`, `EngineSegmented`, `MODES`, `ENGINE_OPTIONS`, `EngineRow`, `EngineDesktopRow`, `ThemeDesktopRow`, `EngineChoices`, `EngineSheet`, `SettingsSelect`, `LANGUAGES`, `LanguageRow`, `LanguageChoices`, `LanguageSheet`, `LanguageDrawer`, `THEMES`, `ThemePicker`, `ModeRow`, `ModeChoices`, `ModeSheet`, `ModeDrawer`, `ThemeRow`, `ScaleSlider`, `ScaleRow({ selected, density, width })`, `MimicRow`, `MimicDialog`, `InterfaceGroup({ …, column })` (`column` is the block's width where it is wider than the phone's, a tablet's 640 in K36: the swatches are then the App theme row's control at its end, as on the desktop, and the scale's slider fills the row), `GeneralRows`, `BALANCER_STRATEGIES`, `balancerEngines`, `BalancerStrategyRow`, `BalancerStrategyChoices`, `BalancerStrategySheet`, `BalancerStrategyDrawer` |
| K15 | Connection — the connection mode (VPN, Proxy, System proxy) with the Proxy row and its panel, the Wi-Fi hotspot's switch; HWID, IPv6, UDP, TLS fingerprint and Ping address (a row and a drawer or sheet) on desktop and phone, Download updates (directly, own proxy, a server) in a sheet and a drawer; on the phone the Kill switch, the engine and its balancer strategies, background downloads on Wi-Fi only | `design/cross-platform/kit-settings-connection.jsx` | `connectionModes`, `connectionModeWord`, `listenOptions`, `proxyAddress`, `CONNECTION_MODES`, `CONNECTION_MODE`, `LISTEN_ON`, `PROXY`, `PROXY_SAMPLE`, `SettingWarning`, `ConnectionModeRow({ mode, platform, density, wide, blocked })`, `ProxyInForce`, `ProxyRow`, `HotspotSwitchRow({ on, unavailable, state })`, `HOTSPOT_SWITCH`, `HOTSPOT_UNAVAILABLE`, `ConnectionModeGroup`, `ProxyValueRow`, `ProxySettings`, `ProxySheet`, `ProxyDrawer`, `AuthOffDialog`, `AUTH_OFF`, `ConnectionTab`, `ConnectionRows`, `ConnectionRow`, `ConnectionGroup`, `CONNECTION_SETTINGS`, `CONNECTION_DEFAULTS`, `TLS_FINGERPRINTS`, `FROM_SERVER`, `tlsFingerprintsFor`, `FingerprintDesktopRow`, `FingerprintRow`, `FingerprintChoices`, `FingerprintSheet`, `PROBE_ADDRESS`, `PROBE_SAMPLES`, `ProbeAddressDesktopRow`, `ProbeAddressRow`, `ProbeAddressChoices`, `ProbeAddressSheet`, `ProbeAddressDrawer`, `WifiOnlyRow`, `KillSwitchRow({ on, state, density })`, `UPDATES_SERVERS`, `UPDATES_RESET`, `UpdatesRouteRow`, `UpdatesProxyField`, `UpdatesServerButton`, `UpdatesChoices`, `UpdatesSheet`, `UpdatesDesktopRow`, `UpdatesDrawer` |
| K16 | Routing — Standard: toolbar, list sections, Block and Provider rules, DNS server, the Add rule wizard, toast; Advanced: Catch All and FakeIp over the groups, the groups as one list with where they apply, the group's head with ⋮, Applies to, New group, Delete, the What applies view, Rules, Add rule, the Add rule and Edit rule drawer, text; the outcome — a server, a group, a chain, the Route to choice | `design/cross-platform/kit-settings-routing.jsx` | below |
| K17 | Geo files — geodat: not downloaded, loaded, downloading, failed, the built-in address; the Geo files row with its value and the body of its panel | `design/cross-platform/kit-settings-geo.jsx` | `GEO_FILES`, `GeodatStatus`, `Geodat({ file, state, builtIn })`, `GeoFilesRow`, `GeoFilesSheet`, `GeoFilesDrawer`, `GEO_FILES_VALUE` |
| K18 | Split tunneling — rule type, app row, on Windows running processes, a typed name and a file, drawer and sheet | `design/cross-platform/kit-settings-split-tunneling.jsx` | `RuleTypeRow`, `AppRow`, `TypedProcessRow`, `PROCESS_SOURCES`, `ProcessSearchLine`, `WINDOWS_APPS`, `WINDOWS_RUNNING`, `HELD_PROCESS`, `ANDROID_APPS`, `SplitTunnelingBody`, `SplitTunnelingFooter` |
| K19 | DNS — a routing group's row with its value and its panel: servers, Domain Strategy, the default group's own records; Standard: the DNS server section in Routing | `design/cross-platform/kit-settings-dns.jsx` | `DOMAIN_STRATEGIES`, `DNS_PRESETS`, `DNS_FORMATS`, `DNS_SERVER_ERROR`, `DnsStandard`, `EngineTags`, `DnsRecords`, `DnsRecordRow`, `DnsRecordsField`, `DnsSectionRow`, `DnsBody`, `DnsSheet`, `DnsDrawer`, `SAMPLE_RECORDS` |
| K20 | About — versions of the app, the core and the engines, copying and the entry to Support diagnostics, the entry to Receive from TV, the open-source licences (a list and a licence's text) | `design/cross-platform/kit-settings-about.jsx` | `VersionsList({ versions, copied, copyable })`, `VersionRow({ name, version, copied, copyable })` (on the TV, K35, `copyable` false leaves out the copy button: a remote has nothing to paste a version into), `VERSIONS`, `WITHOUT_CORE`, `SupportRow`, `ReceiveFromTvRow({ density, state })`, `AboutTab`, `LicencesRow`, `LICENCES_SOURCE`, `LICENCE_GROUPS`, `LicencesNote`, `LicenceRow`, `LicencesList`, `LicenceText`, `LicencesDrawer`, `LicencesSheet`, `ScrolledToLicence` |
| K21 | The phone's Routing screen — screen header, the link row, Advanced, a rule, the outcome — a server | `design/cross-platform/kit-settings-phone.jsx` | `NavRow`, `NavGroup` (entries `routing`, `logs`, `inspector`), `PhoneConnection`, `PhoneRoutingAdvanced`, `PhoneGroupSection`, `PhoneRuleRow`, `PhoneRulesBar`, `RuleForm({ type, types, value, outcome, target, valueState, message })` (the desktop's `RuleDrawer`, K16, holds it too), `RuleSheet`, `MOBILE_RULES_SELECTED` |
| K22 | Connection info — the advanced strip and the phone's card: server, time, addresses, protocol, traffic, status; in a proxy mode the proxy's address and, behind it, the address and the credentials | `design/cross-platform/kit-info.jsx` | `ConnectionStrip({ …, proxy })`, `ConnectionSummaryCard({ …, proxy })`, `proxyUrl`, `PROXY_ACCESS`, `ProxyAddressLink`, `ProxyAccessBody`, `ProxyAccessFooter`, `ProxyAccessDrawer`, `ProxyAccessSheet`, `CONNECTION_SAMPLE`, `ADDRESS_STATES` |
| K23 | Logs — level, toolbar, table, row; on the phone a two-line row, the stream actions in the screen header | `design/cross-platform/kit-info.jsx` | `LogLevelSegmented`, `LOG_LEVELS`, `LogsToolbar`, `PhoneStreamActions`, `LogsTableHead`, `LogRow`, `LogsTable`, `PhoneLogRow`, `SAMPLE_LOGS`, `LEVEL_COLOR` |
| K24 | Routing Inspector — toolbar with the outcome tabs All \| direct \| proxy \| reject, connections table, row, the outcome in its outbound's colour; on the phone a two-line row | `design/cross-platform/kit-info.jsx` | `InspectorToolbar`, `InspectorTableHead`, `InspectorRow`, `InspectorTable`, `PhoneInspectorRow`, `PhoneInspectorList`, `SAMPLE_CONNECTIONS`, `outcomeColor`, `outcomeOf`, `OUTCOME_FILTERS`, `OutcomeFilter`, `NoConnections` |
| K25 | Record details — the right column in advanced and the phone's sheet: fields, message, engine note, copying | `design/cross-platform/kit-info.jsx` | `RecordDetails`, `DetailField`, `LogDetails`, `ConnectionDetails`, `DETAILS_COLUMN` |
| K26 | Diagnostics, step 1 — the provider as K10 choice rows, check addresses (F2 config fields that wrap), Run | `design/cross-platform/kit-support.jsx` | `DIAGNOSTICS_PROVIDERS`, `CHECK_ADDRESSES`, `ADDRESS_REMOVED`, `INVALID_CHECK_ADDRESS`, `DiagnosticsProviderList`, `CheckAddressRow`, `CheckAddressesSection` (both take `removable`; false is the TV's row, which has no remove button: an address emptied in the typing overlay leaves the list), `DiagnosticsProviderStep` |
| K27 | Diagnostics, step 2 — progress, the head and a server row: waiting, checking, done, failed | `design/cross-platform/kit-support.jsx` | `DiagnosticServerRow`, `DiagnosticsListHead`, `DiagnosticsProgress`, `DiagnosticsList`, `sampleRun`, `RUN_FAILURES`, `RUN_PARTIAL` |
| K28 | Diagnostics, step 3 — summary, Save and Share, the provider's support link | `design/cross-platform/kit-support.jsx` | `DiagnosticsSummary`, `failureCounts`, `DiagnosticsActions`, `DiscardReportDialog` |
| K29 | Share your own server — QR code, link or config with copy, system Share | `design/cross-platform/kit-servers.jsx` | `SHARED_SERVER`, `SHARED_CONFIG_SERVER`, `ServerNameRow`, `QrCode`, `ShareServer` |
| K30 | Notification centre — a provider's announcement in an F8 card, the 300-character budget, the empty centre, the providers' switches in Settings | `design/cross-platform/kit-notifications.jsx` | `ANNOUNCE_BUDGET`, `ANNOUNCEMENTS`, `ANNOUNCEMENT_SWITCHES`, `AnnouncementCard`, `NotificationCentre`, `NotificationsDrawer`, `AnnouncementSwitches`, `PhoneAnnouncementSwitches` |
| K31 | Share logs and connections — the preview of what leaves, Hide app names, Copy and Share; a drawer and a sheet; the same container for what a TV sent (K38), titled by what came | `design/cross-platform/kit-info.jsx` | `RecordShare({ container, textFor, hideApps, copied, title, head, icon })` (`title` names what came, «Logs» or «Connections»; `head` stands in the switch's place, the line naming the TV; the TV set Hide app names before it sent, so the row is not offered again), `HideAppNamesRow`, `SharePreview`, `ShareActions`, `logsShareText`, `connectionsShareText`, `SHARE_LOGS`, `SHARE_CONNECTIONS`, `logsOnScreen`, `connectionsOnScreen` |
| K32 | Android TV: the shell and the language of focus — the canvas and the grid, the F5 navigation on top, focus outside and in the visor's shape, Back | `design/cross-platform/kit-tv.jsx` | `TV_SCALE`, `TV_CANVAS`, `TV_SAFE`, `TV_BOX`, `TV_MAIN`, `TV_LEAD`, `TV_GUTTER`, `TV_BAND`, `TV_FOCUS`, `FOCUS_ROOM`, `TvZoom`, `TvStage`, `TvPage`, `TvScreen`, `TvDensity` (the density context K36 shares: `tv` or `touch`), `TvMarquee({ text, run, mark })` (the long name's run; `mark` is the pages' dashed motion marker, not product) |
| K33 | Android TV: Home — the hero with the mascot, the providers' tiles, the open tile's servers, ★ and ping in the row, the countries column | `design/cross-platform/kit-tv.jsx` | `TvHome`, `TvHero`, `TvShelf`, `TvShelfStrip`, `TvPaneHead`, `SubscriptionFacts`, `TvServerRow`, `TvAutoRow`, `TvServerList`, `TvListArea`, `TvCountryColumn`, `TvTile`, `TV_TILES`, `TV_MANY_TILES`, `TV_MASCOT`, `TV_COUNTRIES`, `MoreBelow`, `TvOptionsMenu` (the F18 panel a long OK opens), `TV_OWN_SERVER_OPTIONS`, `TV_PROVIDER_OPTIONS`, `TV_OWN_SERVERS`, `TV_LONG_OWN`, `TV_SHARED_OWN`, `TvSubscriptionDetails`, `TV_SPEEDY_SUBSCRIPTION` |
| K34 | Android TV: the link with a phone or computer — the code, receiving a config, sending a report and logs, security; the ways to add; the typing overlay | `design/cross-platform/kit-tv.jsx` | `TV_SCAN_WITH_PHONE`, `TvLinkCode({ left, link, peer, sending })` (`peer` is the device being served: the QR's place takes the «Receiving from …» or «Sending to …» card), `TvLinkClosed({ glyph, reason, hint })`, `TV_NO_NETWORK` (`wifi_off`, «No network connection», «Connect the TV to Wi-Fi or Ethernet»), `TvLinkText`, `TvPayload`, `TvAddWays({ focus, failed })`, `TV_FILE_UNREADABLE`, `TvSystemKeyboard`, `TV_KEYBOARD`, `TvTypingPanel`, `TvTypingOverlay({ keyboard, wide })`, `TV_TYPING_WIDTH`, `TV_TYPING_WIDE`, `TV_TYPING_ADDRESS`, `TV_CHECK_ADDRESS_LABEL`, `TV_DNS_LABEL`, `TV_LINK_LABEL`, `TV_TYPED` |
| K35 | Android TV: Settings, diagnostics and Info for a remote — the sections, what stays, Connection (the mode, TLS fingerprint and the proxy's panel), the licences, Logs and Inspector with Send | `design/cross-platform/kit-tv.jsx` | `TvConnectionBody`, `TvProxyBody`, `TvLicencesList`, `TvLicenceText`, `TV_NEW_PASSWORD`, `TvSectionList`, `TvSettingsPage`, `TvInterfaceBody`, `TvRoutingBody`, `TvNotificationsBody`, `TvMenuChoices` (a setting's choice on a screen of its own), `TvLanguageChoices`, `TvFingerprintChoices`, `TvAboutBody`, `TvInfoLinks`, `TvFocusRow`, `TvGroup`, `TvChoiceGroup`, `TvSegmentFocus`, `TV_APPS`, `TV_ALL_PACKAGES`, `tvRuleTypeFor`, `TvSplitTunnelingLead`, `TvSplitTunnelingList` |
| K36 | The tablet — when the layout applies, the TV Home grid for a finger, the row with ★ and ping, the navigation, Settings and Info as a list and its detail, the drawer in place of the sheet, portrait | `design/cross-platform/kit-tablet.jsx` | `TABLET`, `TABLET_PORTRAIT`, `TABLET_COMPACT`, `tabletGeometry`, `TabletStage`, `TabletBand`, `TabletHome`, `TabletHead`, `TabletProviderMenu`, `TabletServerMenu`, `TabletPage`, `TabletSettings`, `TabletInfo`, `TabletLogsToolbar`, `TabletScroll`, `TabletPortraitHome`, `TABLET_SECTIONS` |
| K37 | Wi-Fi hotspot (Windows) — the switch in Connection, the rail's item, the screen: the state row and its action, the network as one F19 facts row, the «Block connections without VPN» switch, the «Wi-Fi network» and «Share Wi-Fi» drawers, devices with their block | `design/cross-platform/kit-hotspot.jsx` | `HOTSPOT`, `HOTSPOT_STATES`, `HOTSPOT_ERRORS`, `HOTSPOT_NETWORK`, `HOTSPOT_BANDS`, `HOTSPOT_DEVICES`, `HOTSPOT_BLOCKED`, `wifiQrText`, `HOTSPOT_ON_AIR`, `hotspotState`, `HotspotStateAction`, `HotspotStateRow`, `HotspotNetworkRow`, `BlockWithoutVpnRow`, `HotspotBlock`, `HotspotNetworkSettings`, `HotspotNetworkDrawer`, `HotspotShare`, `HotspotShareDrawer`, `DeviceFacts`, `DeviceRow`, `HotspotDevices`, `HotspotPage` (the switch row is K15's `HotspotSwitchRow`) |
| K38 | The device link on the phone and the computer — Send to TV and Receive from TV: the address and the code, the link to the scanner, what to send, sent, receiving, the failures | `design/cross-platform/kit-link.jsx` | `LINKED_TV`, `NAMELESS_TV` (a TV that sends no name), `LINK_ERROR`, `LINK_NOTES`, `LinkConnecting` (a scan's link opening, in the camera's place), `LinkCodeForm({ address, code, addressError, codeError, focus, notes, scan })` (`scan`: the phone's «Scan QR code» link), `LinkFailure` (after a scan, in the camera's place), `LinkPeer` (the TV's name and under it its address), `LinkPeerAddress`, `LinkConfigChoice`, `LinkSent`, `LinkReceiving`, `SendToTv({ container, step, form, selected, connect, send, what, tv })`, `ReceiveFromTv({ container, step, form, connect, tv })` |

K16 exports, by the file's sections:

- outbounds and shared rows: `OUTBOUND` (proxy, direct, reject and `route`, the «server» segment, in proxy's
  colours), `RULE_OUTBOUNDS`, `NAMED_RULE_OUTBOUNDS`, `APP_OUTBOUNDS`, `outcomesFor(type)`, `RULE_LEFT_OUT`,
  `OutboundSelector`, `OutboundChip`, `CatchAllRow`, `DisclosureRow` (a desktop row that opens elsewhere or
  expands in place — its `kind` link opens a panel: 40, padding 0 12, radius 8, no fill or ring at rest, hover `surface2`, pressed
  `surface3`, lead icon 16 in a 24 slot, the label in row-title, the trailing glyph 12, with `value` — what the row holds, body `muted-fg` before the glyph — and `control` in the glyph's place for a row that neither opens nor expands; Applies to, Split tunneling,
  Geo files and DNS), `SplitTunnelingLink`;
- shared small pieces: `Section`, `Sections`, `Chip`, `ChoiceRow` (`mark` 'checkbox' leads with the F3 checkbox instead of the radio: one of several choices ticked together; `grouped`: a row of an F19 block, square — the block draws the fill and the lines), `ChoiceList` (`grouped` puts the rows in one F19 block, divided by its lines), `PRIORITY_OPTIONS`, `CountryMark`;
- Standard: `RoutingToolbar`, `StandardRouting`, `ROUTING_MODES`, `LIST_TITLE`, `ListRow`,
  `BlockRows`, `EntryRow`, `EntryRows`, `MoreRulesLine`, `PresetRow`, `ProviderRuleGroup` (a provider's group
  of rules, a thing with its own content: a `surface` block, radius 12 on the phone and 8 on the desktop;
  its head is a list row — chevron › or ⌄ in the lead column, name and count, the toggle ending 12 from
  the block's edge like every other toggle of the column; opened, its rules follow read-only in the same
  block, 32 each, padding 0 8 8 12), `PriorityRow` (the label and the segments share a line while both fit
  whole; otherwise the segments drop under the label, left-aligned, and the row grows: neither is cut),
  `STANDARD_ENTRIES`, `STANDARD_PROVIDERS`;
- the Add rule wizard (F12 drawer on desktop, F6 sheet on the phone): `AddRuleWizard`,
  `StepSegments`, `WizardTypeStep`, `WizardTextStep`, `WizardCountryStep`, `WizardFooter`,
  `COUNTRIES`; `ReconnectToast({ remote })` (warning, Reconnect) and `UndoToast({ title, width })` (success, Undo:
  «Rule removed», or what a phone list's Edit mode removed), the two F8 app toasts, both with an
  action, so 5s, drawn with the `Toast` replica from `design/cross-platform/system.jsx`;
- the named outcome: `ROUTE_TARGETS`, `ROUTE_MISSING`, `NAMED_RULES`, `RuleOutcome`, `TargetLine({ target, text,
  dense })` (the target's name in `fg` with its glyph; `text` is the names' role, body in a control; `dense`
  sets it in a table cell or a record's line — `vpn_lock` 12 in the flag's 16 slot, the parts 4 apart, a chain
  of three as its first and last servers with «…» `muted-fg` between), `RouteTarget`, `ChainHop`, `ChainEditor`, `RouteTargetBody`, `RouteTargetDrawer`, `RouteTargetSheet`;
- Advanced: `ROUTING_SERVERS`, `ROUTING_GROUPS`, `groupById`, `groupName`, `ORDERED_GROUPS_COLUMN`,
  `ROUTING_RIGHT_ADVANCED`, `UngroupedSettings`, `OrderedGroupsList`, `PreviewAction`, `ServerPreview`,
  `ServerPreviewContainer`, `RoutingGroupHeader`, `ProviderProfileState`, `LockedField`, `AppliesToChoice`,
  `AppliesToRow`, `AppliesToSheet`, `AppliesToDrawer` (the panel of a user's group: choice rows in a F6 sheet
  without × or an F12 drawer, no footer), `SERVER_GROUPS` (the user's own servers, then each provider), `EMPTIED_GROUP` (a group
  whose set of server groups is empty),
  `DeleteGroupDialog`, `NewGroupForm`, `NewGroupFooter`, `NewGroup`, `AdvancedGroupHead`;
- the rules table: `RulesCard`, `RulesToolbar`, `RulesTableHead`, `RuleRow`, `RulesTable`,
  `KindChip`, `RuleDrawer` (the desktop's Add rule and Edit rule: the F12 drawer holding K21's `RuleForm`, `DESKTOP_RULE_TYPES`), `RuleTypeChoices`, `ViewToggle`, `RulesTextEditor`, `SAMPLE_RULES`, `INVALID_RULE`,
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
- `design/cross-platform/kit-servers.jsx`: `PICKED` (the picked green of a control: a segment, a chip, the
  Automatic chip), `SELECTED_ROW` (`surface3`, the selected row's neutral fill), `Flag` (the app's 3:2
  artwork, radius 4, 24 × 16 or 16 × 12; no country draws `public` in `muted-fg`), `FLAG_DIR`, `MENUS` (the F18 menus
  of K10–K12).
- `design/cross-platform/kit-settings-shared.jsx`, loaded before the K13–K21 files: the setting text
  styles `SET_LABEL`, `SET_DESCRIPTION`, `SET_WARNING`, `SET_DANGER`, `SET_OVERLINE`, `SET_TITLE`,
  `ONE_LINE` (`SET_LABEL` is the row-title role; `CARD` is a `surface` fill, no ring, `--round-card`); `SettingNotes`, `SettingsLeadIcon`, `SettingsChevron`, `HWID_DESCRIPTION`; a list of
  field rows (K19, K26): `RemovableField({ remove })` (the field and the icon-btn that removes its row
  on the field's first line — `delete_forever` on desktop, `close` as a dense ghost icon-btn with a 12 glyph
  in the phone's Edit mode, none on the phone outside it) and `ListEditButton({ editing })` (the header's
  «Edit» / «Done», an F1 secondary compact); the per-platform row heights `LIST_ROW`, `LIST_ROW_TALL`,
  `LIST_GAP` (Geometry); the columns and stages `CONTROL_COLUMN` (360), `CARD`, `SET_SURFACE`,
  `SETTINGS_COLUMN` (640, the desktop settings pages' column in the simple and the advanced window alike),
  `DESKTOP_ADVANCED_BODY` (1072), `PHONE_COLUMN` (358), `SET_DRAWER_BODY` (504),
  `STAGE_SIMPLE`, `BACKGROUND_WIFI_ONLY` (the phone's Wi-Fi-only row, K15), `stageFor`, `desktopStageFor` (the same stage in the desktop scope of the tokens); the routing rule helpers
  `OUTCOME_TAG`, `movesHere`, `parsedKind`, `RULE_CELL`, `RULE_VALUE`, `APP_ART`, `AppIcon` (an app's icon in a circle, with the `grid_view` fallback), `RuleValue` (an app rule's value with its 16 icon), `RULE_FILTERS`, `SELECTION_ACTIONS`.
- `design/cross-platform/kit-info.jsx`: `INFO_TABS` (the advanced Info page's tabs Logs and Routing
  Inspector, drawn by K13's tab strip), `PhoneRecordList` (the phone's list of K23 and K24 rows).
- `design/cross-platform/system.jsx`: `SHEET_FOOTER` (what a footer of one row of F1 buttons adds to the F6 panel: gap 12 and `--control`), beside `SHEET_CHROME`.
- `design/cross-platform/kit-support.jsx`: `DiagnosticsWizard` (the wizard in its container: the F12
  drawer on desktop, the F6 sheet on the phone).
- `design/cross-platform/screens-add-config-more.jsx`: `SubscriptionAddressRow({ label, address, host, revealed,
  copied, controls })` (`controls` false leaves the address masked with neither button: the TV, K33), `DetailsSection`,
  `AddressText`, `REFRESH_INTERVALS`, `DETAILS_TITLE`.
- `design/cross-platform/screens-server-selection.jsx`: `SimpleServerHome`, `AdvancedServerHome`,
  `MobileServerHome`, `PHONE_SHEET_MAX` (675).
- `design/cross-platform/screens-settings.jsx`: `SettingsWindow`, `AboutPage`, `MobileSettings({ section, past, sheet, dialog, toast, advanced, updates, killSwitch, probe, mode, proxy })` (`section` starts the page at that section, or `past` px below its top, above it when negative, so a scrolled frame's top cut falls between rows and stays between the same rows whatever the sections after it grow to; `advanced` is the mode, which sets INTERFACE's Mode row and CONNECTION's rows; `updates`, `killSwitch` and `probe` are what CONNECTION's rows read, `mode` and `proxy` the connection mode's block; `dialog` an F13 dialog over the page), and the cuts it takes spread in: `ABOUT_CUT` (`{ section: 'About', past: -96 }`: the page runs out before ABOUT can reach the top, so the cut falls on the 24 above the Routing row), `FINGERPRINT_CUT` (`{ section: 'Connection', past: 556 }`: under the TLS fingerprint and the Ping address sheets, between the balancer rows and TLS fingerprint) and `UPDATES_CUT` (`{ section: 'Connection', past: 688 }`: under Download updates, between Ping address and Background downloads).
- `design/cross-platform/system.jsx`: `InboxCard` (the F8 inbox card as the notification centre draws it), `ToastStack({ toasts, width })` and `TOAST_LINES` (the F8 phone toast's stack and its six-line limit), `RenameTouchActions` (the F2 phone rename's × and ✓), `FOCUS_OUTLINE` (the F1 keyboard ring, its width `--focus-width`, 2px, 3px on the TV's stage), `VisorFocusRing` (the F4 focus ring in the visor's shape) and `NAV_SIZE` (the F5 pill's `regular` and `compact` numbers).

Frames live in `design/cross-platform/screens-add-config.jsx`, `screens-server-selection.jsx`,
`screens-settings.jsx`, `screens-notifications.jsx`, `screens-info.jsx`, `screens-support.jsx` and `screens-link.jsx` (same folder), and the TV's in
`screens-tv-shell.jsx`, `screens-tv-select.jsx`, `screens-tv-add.jsx` and `screens-tv-settings.jsx`, the tablet's in
`screens-tablet.jsx`, as `XP.screens.<id>`. A missing variant of a
UI-kit component goes into its card and its replica together.

**Flows** (`XP.flows.<id>` in `design/cross-platform/flow-<id>.js`, read by the page's `renderVals()`):

| prefix | flow | desktop simple 744×730 | desktop advanced 1180×730 | mobile 390×844 |
|---|---|---|---|---|
| A | Add Config («Добавление конфига») | AS0–AS26 | AP0–AP3, AP5–AP16 | AM0–AM29, AM31–AM34 |
| S | Server selection («Выбор сервера») | SS1–SS15 | SP1–SP12 | SM1–SM23 |
| N | Settings («Настройки») | NS1–NS15 | NP1–NP36 | NM1–NM50 |
| U | Notifications («Уведомления») | US1–US2 | UP1 | UM1–UM4 |
| I | Connection info («Сведения о подключении») | — | IP1–IP7 | IM1–IM9 |
| D | Diagnostics for support («Диагностика для поддержки»), and Receive from TV | DS1–DS8 | DP1–DP4 | DM1–DM9, DM11 |
| H | Wi-Fi hotspot («Точка доступа Wi-Fi», Windows only) | HS1–HS7 | HP1, HP2 | — |

The two platform flows have their own canvases: **T** Android TV («Android TV»), `TV1`–`TV72` at 960 × 540,
and **B** the tablet («Планшет»), `TB1`–`TB17` at 1280 × 800 (`TB16` 800 × 1280, `TB17` 960 × 600). The
frames of the licences and the proxy panel on those two platforms — `TV40`–`TV43`, `TB18`, `TB19` — are drawn in
flow N's own rows «Android TV» and «Планшет» (`flow-N.js`), not in `flow-T.js` or `flow-B.js`. Both are
below, after Flow U.

**Flow A — Add Config.** Frames around the stepper (K7), in `screens-add-config.jsx` and
`screens-add-config-more.jsx`; containers as in the stepper: the F12 drawer on desktop in both modes,
the F6 sheet without × on the phone.

- **Empty home (K3; AS0, AP0, AM0):** first start, or every provider deleted. The headline «No servers»
  (headline 20/28), 12 under it «Add your VPN subscription or your own config» (body 14/20, up to 300
  wide, `text-wrap: balance`), both centred in `strong-muted`; then one F1 primary «Add configuration»,
  no icon (Import Config is hidden). The text to the button is 24 on simple and mobile, 16 on advanced;
  on the phone the button spans the 300 column. Over the text the F4 mascot, disconnected, at 60 % and
  not pressable: there is nothing to connect to. No status bar, since there is no subscription. While
  the drawer is open on simple the body narrows to the 308 the scrim leaves, the text wraps in a 276
  column (16 side padding), and the button is hidden but keeps its place, so the mascot does not move.
- **«Scan QR code» sheet (phone; F20):** one scanner for everything the phone reads (the person, 2026-11-24).
  The top bar's QR (K1) opens the F6 sheet without × «Scan QR code» with `qr_scan` over the home (AM8); K7's
  QR beside Paste and the «Scan QR code» link of Send to TV and Receive from TV open it a step deeper of the
  same container, with ← and the title in the icon's place, back to where it was opened (AM34). Inside: the F20
  camera across the 358 column and, 8 under it, one reserved body-s line, empty while the camera reads. No
  footer and no buttons: the scanner stores and sends nothing, each destination has its own button (Add, Send,
  Save). What it reads goes through the same parsing as a link from outside. Why QR stays in K7 and not only
  in the top bar: a person with a QR in hand who opened Add configuration looks for the camera where they
  type — Paste and QR are the input row (K38) — and the home's header is under the sheet's scrim. Rejected: the
  top bar only (the sheet would have to be closed and the glyph in the header known); a camera in each flow
  (three cameras for one code, and a code of the wrong direction had to be refused). AM8 the camera reading;
  AM32 «Not a Glitch code».
- **«Scan QR code»: where a read goes:** the destination container replaces the scanner — one sheet at a time
  (F6): on the phone it is the same sheet with its title, icon and content changed and its height moving (F14,
  the sheet step, 200 ms ease-out). The destination opens as a link from outside does, and the scanner is not in
  the ← stack: ← and swipe lead where they lead from that place by a link from outside. A config or a
  subscription — K7's confirmation: a subscription AM10, one server AM16 (the subscription's address masked,
  nothing saved before Add), a raw config or several servers step 2.1 or 2.2, as after a paste; an http(s)
  address is a candidate subscription, as when pasted. A TV's code that receives (TV19) — the link opens at once
  in the camera's place (AM33: the F1 loader, «Connecting», the host from the code) and the sheet becomes Send
  to TV at the choice «To <TV>» (AM25); a TV's code that sends (TV29, TV33) — the same, and the sheet becomes
  Receive from TV at the receiving (DM7). The scan is the person's action, so Connect is not asked for; a link
  from outside still waits for Connect. A code expired or a TV that did not answer — the failure stands in the
  camera's place with «Scan again» (AM27, AM28), and the sheet stays a scanner. A routing profile
  (`glitchvpn://routing/add/`) — its import (AM11). Anything else — «Not a Glitch code» 8 under the camera in
  `danger-fg`, and the camera keeps reading (AM32); the line goes when an app's code is read and when the sheet
  closes. Why the line is reserved: the camera sees other QR codes in a row, and a sheet growing by 24 with
  each would jump under the hand. Why `danger`: the code is refused, as «This link could not be read» is at
  the field. Rejected: `muted-fg` (it reads as a hint, not as the answer to what the camera is pointed at); an
  F8 toast (it leaves while the person looks for what is wrong); the failure in the camera's place for a foreign
  code (the camera is needed to point it at the right one).
- **«Scan QR code»: no camera:** AM9 no camera access: the empty state with «Allow access» — it asks again, and
  a permission refused for good opens the app's system settings. AM19 no camera, or another app holds it: the
  same without the button, «Camera is unavailable»; the way out is swipe, back and the scrim, and from a form ←
  to the fields (AM34).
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
  under the block, «insecure http link» (body-s `warning-fg`); Add stays available. A link that
  carries several servers opens the stepper with them read, as after a paste (step 2.1 / 2.2, B-0278);
  it has no frame of its own. Closing — ×, Esc, scrim (phone: swipe, back, scrim) — has no dialog:
  nothing useful is done yet.
- **Subscription move (B-0023):** a provider's `new-url` or `new-domain` opens «New subscription
  address» (AS18, AP13, AM21: the F12 drawer; on the phone the F6 sheet without ×): a PROVIDER section
  with its name, an ADDRESS section with «Current» and «New», each masked as the details mask an
  address with show and copy; pinned at the bottom, two full-width F1 secondaries one under the other,
  gap 8: «Move» (`arrow_forward`) and «Keep current address» (`check`). Closing is Keep. A move that arrived over http (the stored address or the
  host that answered is http) is offered with the block ringed `accent-yellow` and «offered over an
  insecure http link» in `warning-fg` 4 under it, Move still available (AS20, AP15, AM23; the line is a draft until
  т54); a local new address is refused before anything is stored (AS19,
  AP14, AM22): the block's ring and the message «Can't move to a local address» in `danger`, no Move.
- **Routing link (B-0249):** `glitchvpn://routing/add/` adds a rule group of the user's own beside the
  providers' groups, with its own place in the order and its toggler; no merge and no conflict
  table. AS9, AP8, AM11, titled «Import routing profile» (the F12 drawer; on the phone the F6 sheet
  with `route`). It asks for one thing, a name: the label «Name» (label) and, 8 under it, the F2
  app-input, prefilled with the profile's own name when the link carries one. Under it, read-only, what
  goes into the group: a card (`surface2` fill, no ring, radius 12, padding 12) in K22's rows of 24 —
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
  settings» by default, then the names of K15's `tlsFingerprintsFor('auto')`; the provider's choice
  overrides the setting). Addresses are code-s `fg`,
  wrapping, never cut. AM14 is scrolled to the end, the select open upward.
- The provider menu's Details: the menu AS11, AM13, AP9. In simple and on the phone Details replaces the
  provider list with the details and ← (AS12, AM14); in advanced the table's ⋮ opens them in a drawer
  without ← (AP10). Under step 4 of the stepper the same details come 24 under the facts grid, the
  address inside them and masked, the link line above the name not drawn; the container's body scrolls
  and Done stays behind the details (AS10, AM12; advanced is not drawn, it is as simple).
- **Send to TV (K38, B-0473; AS21–AS26, AP16, AM24–AM26, AM29, AM31, AM34):** step 1, while the field is empty — at the right
  of the Supported formats line, the F1 link with an icon «Send to TV» (`send` 12), on the phone and on the
  desktop (K7). It opens a step deeper in the same container, with ← to step 1: the F6 sheet without × on the
  phone, the F12 drawer on the desktop, over the home with servers (SS1; AP16 over the servers table). The TV
  already shows its code (TV19: Add configuration › Receive from phone or computer); the TV always listens,
  the phone and the computer only connect. Phone and desktop: «Shown on the TV under the QR code», the fields
  Address and Code (F2 config on one line, code 14/20) and Connect across the width (AM24, AS21); on the phone, at
  the end of the source line, an F1 link with an icon «Scan QR code», which opens the «Scan QR code» sheet a step
  deeper (AM34), and a TV's code it reads leads straight to the choice (AM25). The link
  opens before anything is chosen, so an error shows at once. Then «To Mi TV Stick» with the TV's address under the
  name (the TV names itself, so the name never stands without the address, K38; a TV with no name reads «To TV»
  and the same address under it, AM31) and the choice of one config
  as K16 rows: SUBSCRIPTIONS (the number of servers) and MY OWN SERVERS (the K8 protocol); with nothing chosen
  Send is disabled (AS23 — sending, the loader in the button; AP16, AM25). Sent: `check_circle`, «Sent to Mi
  TV Stick», what went, «Press Add on the TV» — the config waits at K7 step 2.2 on the TV (TV21) and is saved
  only by Add; Done closes (AS24, AM26). The strings are drafts. The card's rules are under Flow D, «K38».
- **Send to TV: failures (AS22, AS25, AS26, AM29; after a scan AM27, AM28):** a wrong typed code — the error on
  the Code field, «Wrong code, 2 tries left» (AS22, AM29); the third wrong attempt closes the TV's listener. An
  expired code — the TV answered at the address but does not listen: in the form, on the Code field, «Code
  expired. Press New code on the TV» (AS26); after a scan, in the «Scan QR code» sheet in the camera's place,
  `timer_off`, «Code expired», «Press New code on the TV» and «Scan again» (AM27). TV not reached — another
  network, someone else's VPN or Wi-Fi client isolation: in the form, on the Address field, «TV not reached», and
  under the fields «Same network on both devices», as on the TV's screen (AS25: the address typed with a
  mistake); after a scan `lan` and the same words in the camera's place (AM28). The values in the form stay —
  correct and Connect again. There is no code of the other direction: the flow is chosen by the code the «Scan
  QR code» sheet read. No toast and no dialog: the failure stands where it is read.

**Flow S — Server selection.** The home with a selected server, and the choice in two steps: the
provider, then its server. In simple both steps run in one F12 drawer (536) on the right — the servers
replace the providers, ← goes back; on the phone one F6 sheet without ×, by content up to 80 % (675).
The home stays under the flat `overlay` scrim, no blur. In advanced there is no separate choice: the
K12 table stands on the home. A selected row is neutral — a `surface3` fill, no ring and no colour;
green stays only on controls, here the Automatic chip. The app has no user location anywhere: K9 names the server, and without a
connection its line is empty. The balancer strategies are set in Settings, one per engine (NP1, NM33);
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
| 9 | Home, start | SM9 |
| 10 | My own servers, measure ping | SM10 |
| 11 | Own server, rename | SM11 |
| 12 | Home, Proxy mode | SS7, SM12 |
| 13 | Advanced: the mode chip | SP5 |
| 14 | The mode chip, its menu | SP6 |
| 15 | Home, the proxy's address open | SS8, SM13 |
| 16 | Favourites | SS9, SM14 (and SS4, SM4, SP1) |
| 17 | Server options | SS10, SP7, SM15, SM23 (an own server's, with Delete) |
| 18 | Ping of one server | SS11, SP8, SM16 |
| 19 | The last star removed | SS12, SP9, SM17 |
| 20 | No favourites | SS13, SP10, SM18 |
| 21 | Favourites' Auto | SS14, SP11, SM19, SM20 (and SS9, SM14, SP1, TV14, TB4) |
| 22 | A server from Favourites | SS15, SP12, SM21, SM22 |

The page's frame list puts the phone's frames in the order SM9, SM1, SM2, SM6, SM7, SM3, SM4, SM10, SM11,
SM5, SM8, SM12, SM13, SM14, SM15, SM16, SM17, SM18, SM19, SM20, SM21, SM22, SM23. Every step has a rule except 14 (its frame SP6 is described in step 13); steps 6, 7, 9, 10 and 11 are phone-only. SS6 is step 8, «Auto, left-out servers» («Auto, исключённые серверы»), the simple drawer
with the left-out line open; step 6 is phone-only (SM6).

Step rules:

1. **Home, not connected.** The F4 mascot at rest, under it K9: «Not connected» and an empty line for
   the place (the app does not know the user's location; the line keeps the height, so connecting moves
   nothing below). The F5 select-server-btn is the selected server: the flag, the name «Amsterdam 1» over
   `vpn_lock` 12 and «Glitch VPN», at the right in its own slot the K8 ping (1200 — `danger`). In
   advanced the K12 table stands in place of the button: Auto and the provider groups in the order they were added, one row under
   the pointer (hover `surface` on `bg`); the K5 details show a grey dot, «Not connected» and dashes.
2. **Home, connected.** The connected mascot, K9: «Connected» and the server's name «Amsterdam 1» —
   under Auto, until the core names the node, «Balancing across 30 servers». On the phone the status
   line holds the session timer in `accent-green`, below it the traffic. The button reads «Amsterdam 1»
   over `vpn_lock` 12 and «Mug VPN», the ping 87 in `accent-green` in its slot. In advanced the groups
   stand in the order they were added and a connection moves none of them (K12): StreamGuard VPN, which the tunnel
   runs through, stays second, told by its selected Automatic chip alone — the group takes no
   panel, fill or ring — the tunnel follows the group's balancer; the details show the duration, the protocol in its K8 colour,
   the traffic and the addresses with copy.
3. **Provider choice.** Change on desktop and the button on the phone open choose-provider (K10): the
   F12 drawer on the right, on the phone the F6 sheet without ×. Search over all servers, Auto,
   providers by last use, with the Favourites row straight after Auto (step 16); the provider of the current choice is the selected row (a `surface3` fill). The meta is the one most urgent
   fact in the K4 colour, one form in the drawer and the sheet.
4. **Server choice.** A provider's chevron changes the content of the same container: ← and the
   provider's name, choose-server (K11). The summary; the search; Auto «Least ping across Glitch VPN»
   — the strategy of the engine that runs the pool, no menu — selected as on the home; the servers by
   ping, the pings at one right edge. At the end of a server row stand its favourite star and its options (steps 16, 17): on the phone the star in every row and no ⋮, on the desktop both under the pointer.
5. **Share your own server.** Share in the options of one's own server (K11, K12; on the desktop in the row's ⋮, on the phone by a long press on the row) shows K29. In simple and
   on the phone Share replaces the My own servers list with «Share» and ← in the same drawer or sheet
   (SS5, SM5; on the phone the link has just been copied); in advanced the ⋮ of a table row opens a
   «Share» drawer without ← (SP3); My own servers is the table's first group there: a server was added
   to it. No footer: ×, Esc and the scrim close it, on the phone swipe and back.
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
9. **Home, start** (SM9, phone only). The first moments after launch, before the core has sent its first
   status. There is no loader: the saved servers are read from the device first and set the layout at
   once — the same as SM1 (with a subscription), SM6 (an own server) or K3 (no servers) — so the mascot
   appears in its place and does not move. The mascot is at rest at 60 % and not pressable; the button is
   the selected server with its last measured ping. K9's line reads «Collecting information» and three
   dots that come in one by one (a 1.2s cycle; still with reduced motion); the name and traffic lines are
   empty. With the core's first status the line reads the state and the mascot takes its F4 state at
   100 %. The text is a draft for the copywriter.
10. **My own servers, measure ping** (SM10; in simple the same drawer). My own servers opened from the
    provider choice: there is no subscription, so in the K11 summary's place stands one line — «5
    servers» at the left and `pulse` (measure ping) at the right. The ping of one's own servers is
    measured as a provider's: by the pulse button and by itself right after a server is added; the result
    stands in the rows, for My own servers in K10, on the home's button (SM6) and in the K12 table, where
    every group's head has a pulse (SP1). Auto of one's own servers picks by it. A server without a
    country holds `public` in the flag's slot. The rows have only the star, no ⋮ (step 17), and Auto's
    caption «Least ping across My own servers» stands whole.
11. **Own server, rename** (SM11, phone only). A long press on an own server › Rename: the row becomes an F2 rename
    field — the flag stays, the ping and the star leave — with × and ✓ at the right of the field, F1 icon-btns
    32 with a 48 hit area, 16 from each other and from the field (F2, rename · phone); the field is 210
    of 334. ✓, the keyboard's Done and a loss of focus save; × and «back» cancel. With the keyboard open
    the sheet scrolls the row above it. A provider is renamed the same way in K10.
12. **Home, Proxy mode** (SS7, SM12; B-0030, the strings are drafts). Home has no mode switch: the mode is a
    setting of Connection (K15). When the mode is not VPN, K9's status line starts with the mode's word in
    `strong-muted`, and when connected the address for apps stands in place of «Connected» as an F1 link · code:
    «Proxy 127.0.0.1:10808» (SS7); System proxy reads «System proxy» and the same address. On the phone the
    address is followed by the timer, below it the server's name and the traffic (SM12). Without a connection the
    line is one phrase, «Proxy not running». The mascot keeps CONNECT / DISCONNECT: the visor's label is the action,
    one in every mode. The server-choice button and the K4 bar are as in VPN.
13. **Advanced: the mode chip** (SP5; K4, B-0030, drafts). The last line of the details column, under the
    subscriptions' footer across a line: the chip of the connection mode — `lan` 12, the mode's word, ⌄ — and in a
    proxy mode the address for apps as the same F1 link · code as under the mascot, which opens K22's drawer with the
    address and the credentials (in SP1–SP4 the chip reads VPN). A click on the chip opens an F18 menu above it: VPN,
    Proxy, System proxy, the current one with `check` (SP6); a pick applies at once, and while connected reconnects in
    the new mode. Advanced desktop only: in simple, on the phone, the tablet and the TV the mode is a setting alone.
15. **Home, the proxy's address open** (SS8, SM13; K22, B-0030, drafts). A click on the address in the status opens the
    panel with what an app needs: on the desktop the F12 drawer (×, Esc, scrim), on the phone the F6 sheet without ×
    with the `lan` icon (swipe, Back, scrim). The title is the mode's word. One F19 block of value rows — Address,
    Login, Password — the value in code-s and copy at the right of the label's line, and at the bottom a full-width F1
    secondary «Copy as URL» (`socks5://login:password@host:port`). The button itself confirms a copy (SS8 — the URL,
    SM13 — the password), no toast. Nothing is edited here: the values are set in Settings › Connection › Proxy (K15).
    The same drawer opens from the mode chip's address (SP5) and from the address in Info (IP7, IM9).
16. **Favourites** (SS9, SM14, SP1; B-0471). A server is marked by one press of the star in its row and
    unmarked the same way: F1 icon-btn · toggle, the outline `star_outline` — not a favourite, the filled
    `star` — a favourite; the position is the glyph, not colour (as K33 and K36). Phone (SM4, SM14): a star
    in every server row, the outline `muted-fg` — the column stands quieter than the names — the fill `fg`;
    no ⋮ in any row, one's own server's too (step 17). Desktop simple (SS4, SS9) and advanced (SP1): the star and ⋮ slots
    are in every row and fill under the pointer, in keyboard focus and while the menu is open; a favourite's
    fill always stands. Favourites is the row straight after Auto in the provider choice (K10: `star` 16,
    «Favourites», the count, the best ping, the chevron) and the group straight after Auto in the table (K12:
    the name and count, `pulse` — Ping all, then the Automatic chip; no `reset` and no ⋮, its slot left empty — it is not a provider; step 21). The opened favourites (SS9, SM14): ← and «Favourites», in the summary's place a count line
    with `pulse`, the search «Search in Favourites», the servers by ping with a second line — the provider,
    as in Favourites on the TV; the list starts with its Auto, «Least ping across Favourites» (step 21). In the table the provider follows the
    name, body-s `muted-fg`, and gives way first. Rejected: the star's outline at rest on the desktop (a
    column of dozens of outlines by the pings is noise, and a mouse has hover — Spotify and mail clients do
    so); the star only in the menu (two steps instead of one); a visible `pulse` by the star on the phone, as
    on the tablet (a third glyph in a 334 row, and pinging one server is rare — its place is the options);
    Favourites below the providers (the place must match the TV and tablet: Auto, Favourites, providers).
17. **Server options** (SS10, SP7, SM15; B-0471, B-0472). Every server has the F18 options (the card «Server
    options»): «Add to favourites» or «Remove from favourites», «Check ping», for one's own server also
    Rename, Share and Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo; SM23). The favourite item repeats the star in words — for TalkBack and for whoever does not
    recognise the glyph, as on the tablet (K36). Desktop: the ⋮ at the end of the row under the pointer
    (SS10, SP7); a right click on the row opens the same menu. Phone: no row has a ⋮; the options of any
    server, one's own too, open by a long press on the row: the row pressed, the panel
    under it, right edge on its buttons (SM15), as on the tablet. The strings are existing ones: «Add to
    favourites» and «Remove from favourites» (`accessibility.addFavourite`, `removeFavourite`), «Check ping»
    (`serverSelection.summary.checkPing`). Rejected: ⋮ in every phone row (dozens of glyphs for a rare
    action; the tablet rejected the same); ⋮ only on one's own server on the phone (the person, 2026-11-17: its slot took 48 from every row of the list, and Auto's caption in SM10 was cut; one gesture for every server is simpler than two); a separate options sheet (two items are not worth a container).
18. **Ping of one server** (SS11, SP8, SM16; B-0472). «Check ping» closes the menu and measures one server at
    once: the F1 loader (3 bars) stands in the ping slot of that row until the number comes, then the number
    in the K8 colour. The list is not re-sorted, during or after: the row under the finger does not leave,
    as with Ping all on the TV. The number also stands wherever that server is: in Favourites, on the home's
    button. No toast: the answer is the number. Rejected: a «Ping 320 ms» toast (repeats what lands in the
    row); a measure like Ping all, with loaders in every row (one measure must not blank the other numbers).
19. **The last star removed** (SS12, SP9, SM17; B-0471). A star removed in the favourites themselves does not
    remove the row at once: it stays in its place with the outline until the list is left (← or closing the
    sheet and the drawer; in the table — until Home is left or the group folded). The rows under the finger
    and the pointer do not jump, and the same star restores the mark — no toast, no Undo. The count in the
    head is as at opening. With the last one removed (SS12, SP9, SM17) the row stands alone, with the
    outline; after leaving — step 20. Rejected: removing the row at once, with a toast and Undo (a shift
    under the finger and a new line of copy for an action that the same star undoes); keeping the row until
    a restart (the list would say what is not in the favourites).
20. **No favourites** (SS13, SP10, SM18; B-0471). Empty favourites do not vanish: their place after Auto stays
    the same, and it shows that favourites exist. In the provider choice — the Favourites row with «No
    favourites» in the count's place, no ping and no chevron (SS13, SM18); there is nothing to open, so
    the row takes no press and no hover. In the table — one group head: «Favourites» and «No favourites», no
    chevron, no `pulse` and no chip (SP10). So from the first launch, until something is marked. On the TV an empty
    tile opens the «No favourites» line (K33): there a tile is a tab and opens by focus. Rejected: hiding
    Favourites while empty (the place of the groups jumps with the first star, and the TV and tablet keep
    the tile always); an empty list with a «Tap ☆ to add» hint (a new line retelling the star that stands in
    every row).
21. **Favourites' Auto** (SS14, SP11, SM19, SM20; B-0471). Favourites has an Auto, as a provider does, over
    its servers: «Least ping across Favourites» (on a mihomo pool «URL test across Favourites»), the best ping,
    no menu. It replaces «no Auto — favourites are not a pool» and «the Favourites row is never selected»
    (the person, 2026-11-17: «where is Auto in Favourites?»; those were the designer's decision, not the
    person's). The opened favourites start with their Auto (SS9, SM14; on the TV and tablet a row pinned under
    the head, TV14, TB4). While Favourites' Auto is the choice, the Favourites row in the provider choice is
    the selected one, `surface3` (SS14), as a provider's row whose Auto is chosen; in the favourites list its
    Auto row is selected (SM20); in the table the Automatic chip at the Favourites head is (SP11) — the table
    chooses a group's Auto by the chip, with no Auto row in the group, as with providers' groups. A single
    server chosen from the favourites leaves the Favourites row selected (step 22). Home is as under a
    provider's Auto: the name is the node the core named, under it `vpn_lock` 12 and «Favourites» — the pool,
    not the node's provider (SM19; desktop simple the same, SS14 under the scrim); the phone's K4 bar is the
    node's provider's subscription; on the frames the node is one's own Home router (24 ms, the best ping of
    the favourites), which has no subscription, so no bar, as in SM7. If the pool's engine takes not all
    links, under Favourites' Auto stands the same left-out line as under Auto across all providers (step 8).
    Favourites' Auto is not offered in Route to (K16) and Download updates (K15): they have no Favourites
    row either. A star removed from the server the tunnel runs through: the pool without it, the balancer
    leaves the node at its next check. Every star removed while Favourites' Auto is connected:
    the running session keeps the servers it was given and does not reconnect; when it ends, the choice
    returns to Auto across all servers (the person, 2026-11-17); with no connection, at once. Replaces «the
    choice becomes that server itself, no reconnect». Rejected: an Auto row inside the table's group (a second
    way to choose what the chip chooses; provider groups have none); Auto across all providers at once after
    the last star (a node change and reconnect with no action by the person: the session lives out on its own
    servers).

22. **A server from Favourites** (SS15, SP12, SM21, SM22; B-0471). The choice remembers where it was made. A
    server chosen in the open favourites leaves the Favourites row in the provider choice selected
    (`surface3`; SS15, SM21), not its provider's row; in the open favourites that server's row is selected
    (SM22); in the table its row in the Favourites group is selected and the same row in its provider's group
    is not (SP12). On the TV and tablet the check stands on the Favourites tile (K33). The same server chosen
    under its provider selects the provider, as before. For the provider of a server chosen from the favourites
    neither the provider row nor the server row is selected: one choice, one path. A star removed from the
    server chosen from the favourites: the choice stays that server, and the selected row becomes its
    provider's — the favourites no longer hold it, and highlighting a group with no selected server is as wrong
    (a designer's decision, awaiting the person's confirmation; rejected: the choice falls to Favourites' Auto,
    a reconnect with no action by the person). Home names the server itself and its provider, without
    `vpn_lock` (SM21: «Amsterdam 1 Amsterdam 2» and «Glitch VPN»): one server, not a pool, and the K4 bar under the
    button is that provider's subscription. The person, 2026-11-17: highlighting a row the person did not
    choose is bad UX. Replaces «a single server from the favourites selects its provider's row». Rejected:
    «Favourites» on the home button instead of the provider (it would not say whose subscription the bar below
    belongs to, and «Favourites» there means Favourites' Auto, SM19); a selected server row both in the
    favourites and under its provider (two selected places for one choice, the path not visible).

**Phone home layout** (SM1, SM2, SM6, SM7, SM9; `design/cross-platform/screens-server-selection.jsx`). The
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
  two (home, settings; simple has no Info screen, a move to simple from Info opens home). On Windows, while the Wi-Fi hotspot's switch is on (K15), one more item, `wifi_tethering`, stands before settings (K37, flow H): three in simple, four in advanced. Items are 40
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
  the session duration is in the K4 bar, not under the mascot. In a proxy mode the line leads with the mode's word in `strong-muted`, and while connected the proxy's address (an F1 link · code) takes the place of «Connected»; without a connection one phrase, «Proxy not running» (Flow S, step 12). Without a connection the name line (28)
  and the traffic line (16) stay empty so nothing jumps. Connecting, connected and an error after
  connecting name the selected or connected server as the list does («Amsterdam 1»); the flag and a
  separator after it are gone, the country reads from the flag; the user's place is not written (that
  would need an IP geolocation request outside the tunnel). Under a balancer (Auto) it is the pool,
  «Balancing across 30 servers» (`connectionInfo.live.balancing`), until the core names the node; after
  that, the node's name. One headline line; a long name takes an ellipsis (F7). **Start** (`collecting`):
  after launch, until the core's first status, the line is «Collecting information» in body-s `muted-fg` and
  three dots after it; the name and traffic lines are empty, as without a connection. The dots stand in a
  slot of three dots' width, so the centred line never moves, and come in one by one — none, one, two,
  three — 0.3s a step, a 1.2s cycle (`st-dot1…3`); with reduced motion all three stand still. There is no
  loader on the home: the saved servers set the layout, so the mascot appears in its place and does not
  move; while collecting it is at rest at 60 % and not pressable, with the first status it takes its F4
  state at 100 % (SM9).
- **K10 choose-provider:** a column: the F2 search «Search by name, protocol or country» — no count: the
  list shows how many servers there are — 12 under it the Auto row and the providers, always by last use;
  in the F12 drawer (body 504) on desktop, in the F6 sheet (body 358) on the phone. A two-line row
  (`LIST_ROW_TALL`): 56 on the phone, 48 in the drawer, padding 0 12, radius 12, gap 12: the name in
  row-title (Fira Sans 500 14/20), 4 under it the meta in body-s 12/16. Rows on the phone stand 8 apart, in
  the drawer none — their own padding divides them (`LIST_GAP`). **Auto:** `vpn_lock` 16 centred in the
  32 column that the providers' ⋮ use, so names line up; «Least ping across all providers» (on a pool
  mihomo runs, «URL test across all providers») — the strategy of the engine that runs the pool, and
  the pool — and the ping. Auto has no menu: the balancer
  strategies are set in Settings, one per engine (K14, K15). Under Auto, when the engine leaves out links it
  cannot carry, the left-out line (`LeftOut`, Flow S step 8). **Favourites** (B-0471, `FavouritesRow`): the row
  straight after Auto (and after the left-out line under it), before the providers, only in the choice for
  Home; Route to (K16) and Download updates (K15) have none. The order is that of the TV and tablet tiles
  (K33, K36): Auto, Favourites, providers. `star` 16 centred in the 32 column, as Auto's `vpn_lock`;
  «Favourites» over the server count in body-s `muted-fg`; the best ping of the favourites; `arrow_forward_ios`
  12 in a 32 slot opens the favourites in the same container (K11, ←). Favourites has an Auto like a provider's: while it is the choice the row is `selected` (`surface3`), as a
  provider's row is while its Auto is; a single server chosen from the favourites selects its provider's row. With none it stays in its place, «No favourites» in
  the count's place, with no ping and no chevron; there is nothing to open, so the row takes no hover or
  press. Rejected: hiding the row while empty (the place of the providers jumps with the first star, and the
  TV and tablet keep the tile always); opening an empty list (a tap for a row the meta already says).
  **Provider:** ⋮ at the left (the provider's F18 options; for My own
  servers, the options of one's own configs), the name over the meta, the provider's best ping,
  `arrow_forward_ios` 12 centred in a 32 slot opens K11. After the ping every row has a 32 slot — the
  chevron for providers, empty for Auto — so the pings stand at one right edge. States: default — no ring
  and no fill (one cue per container; the fill under the pointer is what shows the row); hover and
  pressed one step above the container — the drawer and the sheet are `surface`, so hover `surface2`,
  pressed `surface3`, as the UI-kit F5 rows; selected — the provider of the current choice: a neutral
  `surface3` fill one step above the hover, no ring and no colour, and hover and pressed leave its fill
  as it is; rename — the F2 rename field in place of the name and meta, in focus, no message line (the
  row does not grow); on the phone the rename takes the whole row — the ⋮, the ping and the chevron step
  aside — and × and ✓ stand beside the field as 32 icon-btns with a 48 hit area, 16 apart (F2, rename ·
  phone; the field is 238 of the sheet's 334, SM11).
- **K10 header actions:** in the container's header row after the title, before ×, two F1 ghost icon-btns
  (`ListHeadActions`, the `actions` of `Sheet` and `RightDrawer`): `reset` refreshes every subscription,
  `pulse` pings every server; tooltips «Update all» and «Ping all». 16 apart on the phone so the 48 hit areas
  meet, 8 on the desktop. The one that runs shows the loader in the icon's place, the other stays available.
  The title «Choose a provider» stays on one line. A list where a provider is picked for something other than
  Home (Route to, Download updates) has no such buttons. **Phone, pulled list:** pulling the list down
  refreshes every subscription, as the header's `reset` does; the gesture's indicator is a circle, `fg` on
  `surface2`, while the request runs. The outcome is a toast only on failure: «N subscriptions couldn’t be
  updated».
- **K10 meta:** one fact, the most urgent, in the K4 colour: «traffic ended» `danger`; expiry under 4
  days «expires in 3 days» `danger`; under a week «expires in 6 days» `warning-fg`; then the
  traffic — 70–100 % «17 of 20 GB» `warning-fg`, otherwise «2.3 of 30 GB» `muted-fg`; without subscription
  data (My own servers) the server count, `muted-fg`. Nothing after «traffic ended»: the refill date
  is in the K11 summary. No separators.
- **K11 choose-server:** the F12 drawer with ← and the provider's name on desktop, the F6 sheet with ←
  on the phone (`ServerList`'s `summary` is null where a server is picked for something other than Home —
  the Route to choice of K16 — and `ProviderList`'s `auto` is false there: Auto across all providers is left
  out). Blocks 12 apart: the summary, the F2 search «Search in Glitch VPN», the list — Auto
  «Least ping across Glitch VPN» (the strategy of the engine that runs the pool, no menu; on a pool
  mihomo runs, «URL test across SecureNet VPN») and the servers, 8 apart on the phone and none in the
  drawer; in simple the servers are always sorted by ping. **Summary** (rows 8 apart): the K4
  traffic scale (4, track `border` at 70 %) with «20 GB / 20 GB» code-s at the right, coloured by use as
  in K4; under it the status at the left and the refill at the right, body-s; under that F1 ghost
  icon-btns (32 on the phone, 28 in the drawer) — `account_circle` and `help_center` at the left, `reset`
  (refresh the subscription now) and `pulse` (measure ping) at the right, 16 apart so the 48 hit areas meet;
  while the request runs `reset` shows the loader; the last
  line in body-s `muted-fg`: the provider's server count at the left («30 servers»), «Updated at 13:04
  26.08» at the right. `reset` refreshes the subscription here and in its details (the UPDATES section: AS12,
  AP10, AM14, where Interval is too), with the same result toasts. **Phone, pulled list:** a list of servers
  pulled down refreshes every subscription, as `reset` at the head of the provider list does (K10); the same
  indicator. Summary states: normal — the scale and «Expires: …»; unlimited — only
  «Expires: …»; limit reached — the scale `danger`, «Limit (reached)» and «Expired» `danger`; with
  refill — as limit reached, the reset date in `warning-fg` at the right («Expired», «refill 12.08»); payment
  required — one `danger` line «Payment required. Contact the provider»; insecure — a `warning-fg` line over
  the summary «Warning: the provider uses an insecure connection (http)». **Server row:** the flag
  16 — a server without a country shows `public` 12 in `muted-fg` in the same slot (see F5) — the name
  in row-title over the K8 protocol line (with the unencrypted mark of a socks or http proxy, after it), the K8 ping. After the ping stand the row's actions
  (below); Auto has an empty slot of the same width there, so the pings stand at one right edge. In a server
  choice that is not for Home (Route to, K16) there are no actions: nothing after a provider's ping, and
  ⋮ with the options of one's own configs on one's own server. Rename — the F2 rename field; on the phone
  it takes the row: the flag stays, the ping and the actions step aside, × and ✓ stand beside the field
  (F2, rename · phone; the field is 210 of 334); so in K10 for a provider. **Favourites and options**
  (B-0471, B-0472): the star is an F1 icon-btn · toggle, outline — not a favourite, filled — a favourite;
  one press marks and unmarks, no toast; the position is the glyph, not colour, as on the TV and tablet
  (K33, K36). Phone: a star in every row, the outline `muted-fg`, the fill `fg`; no ⋮ in any row, one's own server's
  too. The options of any server open by a long press on the row: the row pressed, the F18 panel under it, right edge on
  its buttons, as on the tablet; one's own server's has Rename, Share and Delete besides (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo). Desktop: the star slot 28 and the ⋮ slot 32, 8 apart, in every row;
  they fill under the pointer, in keyboard focus and while the menu is open (the outline is then `fg`);
  a favourite's fill always stands. A right click on the row opens the same options. The options (F18):
  «Add to favourites» / «Remove from favourites», «Check ping», and for one's own server also Rename, Share and
  Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo). Check ping closes the menu and puts the F1 loader of 3 bars into the row's ping slot until the
  number comes (K8 colour); the list is not re-sorted, during or after. **Favourites list** (from
  K10): ← and «Favourites», in the summary's place the count and `pulse` (Ping all), the search «Search in
  Favourites», the servers of every provider and one's own by ping, the provider on the second line in the
  protocol's place; it starts with its Auto, «Least ping across Favourites», over its servers (Flow S step 21). A star removed here leaves the row in its place
  with the outline until the list is left: the rows do not jump, the same star restores it. Rejected: the
  outline at rest on the desktop (a column of outlines by the pings is noise, and a mouse has hover); ⋮ in
  every phone row (dozens of glyphs for a rare action); ⋮ only on one's own server on the phone (the person, 2026-11-17: its slot took 48 from every row, and Auto's caption in My own servers was cut; one gesture for every server is simpler than two); a visible `pulse` in the phone row, as on the
  tablet (a third glyph in 334, and pinging one server is rare). States as
  in K10, the selected row a neutral `surface3` fill. **My own servers' and Favourites' head** (SM10): they have no
  subscription, so in the summary's place stands one line with its last facts only — the server count in
  body-s `muted-fg` at the left («5 servers») and `pulse` (measure ping) at the right, an F1 ghost icon-btn
  (32 on the phone, 28 in the drawer) on the line's centre; blocks 12 apart as with a summary. Favourites has the same head; its `pulse` is Ping all. The ping of
  one's own servers is measured as a provider's — by the pulse button and by itself right after a server is
  added, without a connection; the result stands in the rows, in K10 (the best), on the home's button (SM6) and in
  K12. Auto of one's own servers picks by it, as a provider's Auto does.
- **K5 toolbar** (`ServersToolbar`): the F2 search «Search by name, protocol or country» on the desktop, 32,
  and 8 after it two F1 ghost icon-btns 28 on one axis: `reset` refreshes every subscription, `pulse` pings
  every server; tooltips «Update all» and «Ping all». The one that runs shows the loader in the icon's place.
  F2 allows one icon-btn beside a field; the table toolbar's two are the exception. A table with no servers
  has no such pair: the search alone.
- **K12 table:** over it the search with its two icon-btns (K5) and the K5 head. Columns: Server 208 (flag 16,
  gap 8, name in row-title), ping 56 to the right, Protocol 120, Updated 80 to the right in code-s `muted-fg`,
  an actions cell 64 (`TABLE_ACTIONS`: the star 24, 8 after it the ⋮ 32); gap 24, padding 0 16 0 8 — 648 inside the 672 column: 8 + 208 + 56 + 120 + 80 + 64 + 4 × 24 + 16 = 648.
  **Column widths (B-0436):** the edge of ping, Protocol and Updated can be dragged in the head. The handle is
  in the 24 gap before the column: a 24 × 24 zone of the head with a 1 × 12 hairline centred on the line —
  `border` at rest, `muted-fg` under the pointer, `fg` while dragging; the cursor on it is `col-resize`.
  Dragging left widens the column, and Server gives the width up: it takes what the others leave. Minimums
  (`TABLE_COLUMN_MINIMUMS`): Server 80, ping 48, Protocol 96, Updated 76 — the head label and the row's
  content stay whole; the table does not scroll sideways, and a column does not grow beyond the remainder.
  A double click on a handle restores the column's default width (56, 120, 80). Widths are kept on the device
  between launches, in the layout's pixels, independent of the interface scale.
  Every row has the actions cell, Auto's empty, so the columns do not move. A server line is 32 (the
  desktop's 32 grid), radius 12, no ring; the table lies on `bg`, so hover is `surface`, pressed
  `surface2`; selected is `surface3` with no ring (`surface2` in dark cannot be told from hover) and the
  pointer leaves it as it is. **Actions** (B-0471, B-0472): the star is a dense F1 icon-btn · toggle 24,
  outline — not a favourite, fill — a favourite; ⋮ opens the server's F18 options: «Add to favourites» /
  «Remove from favourites», «Check ping», and for one's own server also Rename, Share and Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo). Both show under the
  pointer, in keyboard focus and while the menu is open (the outline is then `fg`); a favourite's fill
  always stands. A right click on the line opens the same menu. Check ping — the F1 loader of 3 bars at the
  right edge of the ping column until the number comes; the table is not re-sorted. Rejected: ⋮ on one's
  own servers at rest (one rule for every row: dozens of ⋮ at rest are noise, and a mouse has hover).
  Rename — the F2 rename field after the flag, in place of the columns Server … Updated (536), the actions cell stays: a name is not edited in the Server column (F2: a name is at least 200 wide). **Auto** 48: «Auto» over «Least ping across all providers»
  in body-s `muted-fg` (the strategy of the pool's engine, from Settings; on mihomo «URL test across all providers»), the ping, the protocol, «-», an empty ⋮
  slot: Auto has no menu. Under it, when links are left out, the table variant of the left-out line (Flow S step 8). **Favourites** (B-0471, `FavouritesGroup`): the group straight after Auto, before the provider groups — the order of the TV and tablet. Its head is a group's without what belongs to a provider: no `reset` (nothing to refresh) and no ⋮; `pulse` is Ping all. Favourites has an Auto like a provider's, over its servers, and the table chooses a group's Auto by the Automatic chip, so the head carries the chip after `pulse` (`selected` while the tunnel follows it); the ⋮'s slot stays empty, so `pulse` and the chip stand in the providers' columns. Its lines are the starred servers of every group, by ping; 8 after the name the provider in body-s `muted-fg`, which gives way to the name first; the same server also stands in its own group with the star filled. A star removed here leaves the line in place with the outline until Home is left or the group folded: the lines under the pointer do not jump, the same star restores it. Empty — the head alone: «Favourites» and «No favourites» in the count's place, no chevron, no `pulse` and no chip; the group is not hidden, its place after Auto stays. **Group order (B-0395; Auto, then Favourites, stand above):** the order the groups were added — a subscription added later stands lower;
  My own servers goes to the very top when the user adds a server to it. A pick moves nothing: not a
  server picked, not the Automatic chip, not a connection changes a group's place — the table does not jump
  under the pointer. Only the provider choice in Standard (K10) is ordered by last use, not the table
  (`OWN_TABLE_GROUP` is the specimen's top group). **Group:** a 40 head — `keyboard_arrow_down` (open) or `arrow_forward_ios`
  (collapsed) 12 in 32; the name in label `strong-muted` and «30 servers» in body-s `muted-fg`; a 1px
  `border` line over the rest; `reset` — refresh the subscription now, only on a subscription's group (My own servers has none), the
  loader in the icon's place while the request runs; `pulse` — measure the group's pings (every group has
  one, one's own servers too: advanced has no other place to measure); both F1 ghost icon-btns 28, tooltips
  «Update» and «Check ping»; the chip; ⋮ with the provider's options
  (for My own servers, the options of one's own configs); gap 12. A collapsed group is
  only its head; groups are 8 apart. In use — the group the connection runs through: told by its
  selected Automatic chip alone; the group itself takes no fill, ring or panel, and stands in its own place. **Automatic chip:** 24, radius
  8, padding 0 8, label-s; default `bg` and a `strong-muted` ring and text; hover `surface`; pressed
  `accent-bg-green` fill with the `strong-muted` ring; selected `accent-bg-green`, ring and text
  `accent-green` — the tunnel runs through the group's balancer. The caption is always «Automatic».
- **K29 share:** Share is in the options of one's own server (F18; K11, K12: the row's ⋮ on the desktop, a long press on the row on the phone) and only there: a provider's
  servers have no Share, and the app does not hand out their links. Contents: the QR code, 240, centred in
  the column — dark modules on a light backing in every theme (`--qr-ink`, `--qr-paper`, see Colour
  tokens), quiet zone 20, radius 12, a `border` ring. 24 under it one F19 block: the value row
  «Server» (the name in body-s `fg`, 8 on its K8 protocol) and under it the value row of the text the
  server was added from, whole in code-s `fg`, wrapping at its tokens, never cut. The row's label says
  what is stored: «Link» for a link, «Config» for a config (an AmneziaWG or WireGuard server added by a
  config; its lines are kept) — the parser tells which. Two icon-btn 32, 8 apart (28 on the desktop),
  stand at the right end of the label line, over the text, which takes the row's whole width: `copy`
  (confirms itself, F1 «copied», no toast) and `share` (hands the text to the system Share). The text is
  the one the server was added from, with the name the user gave it. It holds the server's key: it leaves
  the device only by copy, share or someone else's camera on the screen. No «Done»: the drawer closes by
  ×, Esc and the scrim, the sheet by swipe, back and the scrim; ← goes back to the list.
**Flow I — Connection info.** The destination of Info, the second item of the rail in advanced and of
the bottom navigation; simple's rail has no Info. Simple has no info screen of its own: connection
details are Details in the status bar, support is Settings › About › Support (flow D).

- **Advanced:** rail 56 with Info active, no status bar. Body 1124 (1180 − 56): the K22 strip 40, the K13 tabs
  «Logs | Routing Inspector» 40, the toolbar 48, then the table to the window's bottom, scrolling on
  its own. A click on a row opens the K25 details column at the right — an advanced inline panel like
  K5's details column, not a drawer: the table narrows to 780 beside the 344 column (a `border` line on
  its left, no scrim) and stays live and selectable. Steps 1 and 4 are not drawn separately: the strip
  is in every frame, and the inspector without a selection is IP3 without the column. IP3's inspector
  is on Mihomo, with the RULE column; IP6 is the inspector with the proxy tab. Share is the F12 drawer of K31
  over the page (IP4 — logs, IP5 — the inspector, app names hidden).
- **Mobile:** header 100; the Info screen is one scrolling page in the 358 column with the floating
  navigation, Info active: the K22 connection card and, 24 under it, an F19 block of two link rows «Logs»
  and «Routing Inspector» (›). Logs and Routing Inspector are their own screens with the ← header (K21);
  pause, Clear and Share are three F1 icon-btns 32 in that header, at the right edge, 8 apart
  (`ScreenHeader` `actions`, `PhoneStreamActions`). The Logs toolbar is two lines: the log level full
  width, under it the F2 compact search on a line of its own across the column; the inspector's has the outcome
  tabs across the full width, under them the search on a line of its own, without the level. Details are the F6 sheet without ×, by content up to 80 % (675). The phone
  inspector is shown on Xray-Core: no rule, the engine note instead; IM8 is the proxy tab. Share is the F6 sheet of K31
  without × over the Logs screen of a Mihomo session (IM6 — app names visible, IM7 — hidden).
- The inspector runs only while its tab or screen is open; logs are switched off by the level Off. Share
  of logs and of the inspector opens K31 — the preview of what leaves, «Hide app names», Copy and Share;
  nothing leaves the device before Copy or Share. A copy is confirmed by the button itself (F1
  «copied»), no toast.

| step | name | frames |
|---|---|---|
| 1 | Connection info | IM1 (on advanced, the strip in every frame) |
| 2 | Logs | IP1, IM2 |
| 3 | Logs, record open | IP2, IM3 |
| 4 | Routing Inspector | IM4 (on advanced, IP3 without the column) |
| 5 | Routing Inspector, connection open | IP3, IM5 |
| 6 | Share, app names visible | IP4, IM6 |
| 7 | Share, app names hidden | IP5, IM7 |
| 8 | Routing Inspector, outcome filter | IP6, IM8 |
| 9 | Proxy mode, the address and the credentials | IP7, IM9 |

Step rules:

1. **Connection info.** The K22 strip, 40, under the window header across the body: flag, «Amsterdam 1» and
   «Netherlands», the session timer, «IPv4» and «IPv6» — each its own slot with a label-s `muted-fg`
   label before the value, the K8 protocol «vless xhttp», downloaded and uploaded with 12 icons, and at
   the right edge the status in label-s, «Connected» in `accent-green`. Slots 24 apart, no vertical
   lines or separator glyphs. On the phone the Info screen is the K22 connection card: the title
   «Connected» and «label — value» rows of 24 with no zebra; the card does not collapse; below it, 24
   apart, the F19 block of link rows «Logs» and «Routing Inspector» (›). Without a connection the values are «-», with no
   server selected «Server not selected»; an address the core did not report is the
   `connectionInfo.address` phrase under its label.
2. **Logs.** The «Logs» tab is active (K13). The toolbar is one 48 line, every control 32 on one axis:
   «Log level» and the K14 Segmented «Off | Errors | Info | Debug» (−1 / 0 / 1 / 2, Off by default),
   Info selected, green; the F2 compact search «Search logs», pause, Clear, Share. The K23 table: an
   overline head TIME, LEVEL, COMPONENT, MESSAGE; rows 32 in code-s with no zebra, the level in its
   colour — error `danger`, warning `accent-yellow`, info `accent-blue`, debug `strong-muted`; at Info
   there are no debug rows. The message on one line with an ellipsis. The frame starts at the top of
   the list, one row under the pointer.
3. **Logs, record open.** A click on a row marks it with the selected fill, `surface3`, no ring — the height does not change — and opens
   the K25 details column at the right, 344 wide, a `border` line on its left, no scrim: the table
   narrows to 780 and stays live. In the column a 32 header with the record's time and × (icon-btn);
   the fields Level and Component as 20 rows; the message in code 14/20 in full, wrapping, not in an
   input; the time is not repeated as a field. At the bottom «Copy JSON» — an F1 secondary compact
   with `copy`; after a copy the icon turns into `check` `accent-green` for 1s. × and Esc close the
   column. On the phone — the F6 sheet without × with the same fields and «Copy JSON» full width at the
   bottom.
4. **Routing Inspector.** The «Routing Inspector» tab: the open tab or screen switches the inspector
   on, leaving it switches it off, so there is no memory warning. The toolbar has no log level: in its
   place the outcome tabs «All | direct | proxy | reject» (K24, All by default), then «Search hosts», pause,
   Clear, Share. The K24 table: TIME, NET, HOST, SOURCE, INBOUND, OUTBOUND, RULE;
   rows 32 in code-s; the outbound is the core's tag in its K16 colour: proxy and proxy-2
   `accent-green`, direct `accent-blue`, block `accent-pink`; a connection that took a named server, group
   or chain — the name of the target in `fg` with its glyph, as in the Route to choice. The RULE column
   exists only while the engine reports the rule (Mihomo); on Xray-Core it is absent and HOST and SOURCE
   share its width. On the phone a 48 row in two lines: the host with its port over the time, the network
   and the outbound; the outcome tabs are a line of their own over the search.
5. **Routing Inspector, connection open.** A click on a connection opens the K25 column, on the phone
   the F6 sheet: the host in the header; Port, Network, Source, Inbound, Outbound in the outbound's
   colour or as the target's name with its glyph, Engine, Time, Rule. The frames show the connection to
   netflix.com that went to the server Amsterdam 1 Amsterdam 2. The core reports the rule only on Mihomo; on
   Xray-Core, in place of the value, one body-s `muted-fg` line «Not reported by Xray-Core». «Copy JSON» at
   the bottom.
6. **Share.** Share in the toolbar of Logs or the inspector (on the phone in the screen's header) opens
   K31: the F12 drawer «Share» over the Info page — the scrim over the strip, the tabs and the table, the
   rail outside it — and on the phone the F6 sheet without ×. On top an F19 row «Hide app names» (draft)
   with a toggler, off by default; 12 under it the preview — the F2 config editor field (K7), read-only:
   exactly the text that leaves, after RecordRedactor, a number at every record, a long record wrapping
   at its tokens. The field grows to the bottom of the drawer or to the sheet's limit 675 and scrolls
   inside after that, with a thin thumb. At the bottom two F1 secondaries of equal width, Copy and
   Share. Off — process and package names leave as on the screen: in a mihomo log in brackets after the
   source and in the ProcessName rule. The frames are a Mihomo session: the logs on Windows (IP4) and on
   Android (IM6).
7. **Share, names hidden.** The same container with «Hide app names» on: the preview changes at once —
   app names leave as `<app>`, `ProcessName(<app>)` and `[ProcessName <app>]`; addresses `<ip>`, the host
   of one's own server `<server>` and the rest RecordRedactor hides are hidden in either position. The
   frames: the Routing Inspector on Windows (IP5, Mihomo with the RULE column) and the same logs on
   Android (IM7).
8. **Routing Inspector, outcome filter.** An outcome tab in the toolbar leaves in the list the records of
   one outcome; the search works together with it. The frames select proxy: under it the tags proxy and
   proxy-2 and the connections that took a named server (netflix.com — Amsterdam 1 Amsterdam 2), group
   (www.twitch.tv — Glitch VPN Auto) and chain (bank.example.com, mail.example.org) — everything that leaves
   through a server; the target is written as everywhere, by name in `fg` with its glyph. direct is direct
   alone, reject is block and the rejected. The selected tab is K14's green, the words are not in the
   outcomes' colours: the colour stays with the records. A tab with no records is the table's head and under
   it the line «No connections» (K24). On the desktop it is Mihomo with the RULE column (IP6); on the phone
   the tabs are a line of their own across the column over the search (IM8).
9. **Proxy mode** (IP7, IM9; B-0030, K22, the rows are drafts). When the mode is not VPN (K15), Info shows the
   proxy's address as the same F1 link · code as under the mascot on Home (K9) and keeps no copy of the login and
   the password: the link opens the same panel — address, login, password and «Copy as URL» (the F12 drawer on the
   desktop, the F6 sheet on the phone; SS8, SM13). Advanced (IP7, System proxy): at the strip's right edge, in
   place of «Connected», a «Proxy» slot and the address, like IPv4; the table gives no height, the server's name
   gives width. Phone (IM9, Proxy): the connection card's first row is the label «Proxy» and the address as its
   value; without a connection «-». Rejected: a second strip and a section with the credentials (the first
   drawing) — the same secret in two places, and a password always on a screen that is shared to send logs.

K-card rules of the flow (from the cards in `design/cross-platform/kit-info.jsx`):

- **K22 strip:** across the 1124 body under the window header; 40 (the desktop's 32 grid), padding 0 24, slots 24 apart on one
  axis, a 1px `border` line under it. Flag 16×12, server name body-s `fg` and country body-s
  `muted-fg` 8 apart; `avg_time` 12 and the session time code-s; «IPv4» and «IPv6» each a slot, label
  label-s `muted-fg` 8 before the code-s value; the K8 protocol; `arrow_downward` 12 and downloaded,
  `arrow_upward` 12 and uploaded (icon and value 4 apart). Session values only while connected,
  otherwise «-» in `muted-fg`, as in K5. With no server selected the server slot says «Server not
  selected» in body-s `muted-fg` and the protocol slot is gone. The server's name is the strip's one growing
  slot: it takes all the strip's free width and the other slots keep their own; a long name ends in an
  ellipsis, shows whole in a tooltip on hover (`title`) and is copied whole.
- **K22 addresses and status:** the core reports each family separately (`onExternalIpChanged`). Until
  an address arrives its value is the `connectionInfo.address` phrase in body-s `muted-fg`: «Not
  reported yet», «Not available on this engine», «Off for this session», «Could not be checked»; the
  IPv4 / IPv6 label says whose phrase it is. Status is `connectionInfo.state`: Connected
  `accent-green`, Connecting and Disconnecting `accent-yellow`, Error `danger`, Disconnected
  `muted-fg`.
- **K22 phone card:** the K13 `SettingCard` (`surface` fill, no ring, radius 12, padding 12 — K22's own
  note says «surface, border», a page contradiction) with a 32 header
  — `mobiledata_arrows` and the status word in label in its colour. It does not collapse: it is the
  screen's main content. Under the header, 8 apart, rows of 24 with no fill and no zebra: the label
  label-s `muted-fg` at the left, the value at the right edge — names body-s `fg`, the country with
  its flag, the K8 protocol, addresses, traffic and time code-s. Provider, Server Name, Country,
  Protocol, IPv4, IPv6, Downloaded, Uploaded, Duration always; without a connection a session value
  reads «-» in `muted-fg`, as in the strip and K5. A balancer pool —
  «Balancing across 4 servers» (`connectionInfo.live.balancing`) in place of the server name, no
  country. No server selected — «Server not selected» body `muted-fg`.
- **K23 level and toolbar:** one 48 strip, padding 0 24, a `border` line under it; every control 32 on
  one axis, 12 apart: «Log level» label `muted-fg` and the K14 Segmented, the F2 compact search «Search
  logs» across the remaining width, icon-btn pause, F1 secondary «Clear» (32, the desktop's control height) with
  `delete_forever`, icon-btn `share`. Levels are `setLogsVerbosity`: Off −1 (the default: no logs),
  Errors 0, Info 1 (with warnings), Debug 2. The selected one is K14's green; the options have no
  colours of their own. There is no separate logs switch — Off is it. Pause holds the stream, its icon
  turns into `play_arrow`; Clear empties the list with no dialog; Share opens K31 — the preview of what
  leaves, «Hide app names», Copy and Share. The search narrows rows by component and message; it has no
  warning or error.
- **K23 table:** head 24, overline `muted-fg`, a `border` line under it: Time 88, Level 56, Component
  136, Message the rest; gap 24, padding 0 16 like the rows. On the TV there is no Component column (K35, TV32): the width is for the message, and the component leaves with «Send». The table is inset 8 from the edges so a
  selected row's ring does not touch the edge. Row 32, padding 0 16, radius 12, code-s, each value one
  line with an ellipsis: time `muted-fg`, the level as the core writes it, lower case, in its colour;
  component `strong-muted`, message `fg`. Rows stacked with no gap on `bg`, no zebra; hover `surface`;
  selected `surface3` with no ring, the height unchanged and the pointer leaving it as it is. The list scrolls under the head;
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
  so there is no memory warning. The toolbar is the logs' 48 strip without the level — the level
  drives logs, not the inspector. In the level's place stand the outcome tabs «All | direct | proxy | reject»
  (below), then the F2 compact search «Search hosts», pause, Clear, Share (opens K31).
- **K24 outcome tabs** (`OutcomeFilter`, `OUTCOME_FILTERS`, `outcomeOf`): «All | direct | proxy | reject»
  leave in the list the records of one outcome; All by default, not remembered. K14's `Segmented` at 32 — the
  toolbar controls' height — with four tabs of one width, 72, at the start of the strip before the search; on
  the phone the tabs are a line of their own across the column over the search. No label before them: the
  words are those of the Outbound column. The filter and the search work together.
  The outcome words are as the engine writes them, lower case, and are not translated; «All» is the
  product's word, capitalised and translated, as the rules filter's «All» is. The reject tab is K16's outcome
  word, though Xray-Core writes the tag block.
  The colour is the log level's (K23): the selected tab K14's green (`accent-bg-green`, the word
  `accent-green`), the others `strong-muted`, the options have no colours of their own. It is the choice of
  what to show, not of an outbound: the colouring of K16's segments says «send traffic here», and All has no
  colour at all; the outcome's colour stays with the records under the tabs.
  Which tab a record falls under: block and a rejected connection — reject; direct — direct; whatever leaves
  through a server — proxy: the tags proxy and proxy-2 and a connection that took a named server, group or
  chain (the server outcome, K16); under proxy such a record is written as everywhere, by its target's name
  in `fg` with its glyph. The core's own plumbing (dns-out, exitecho) has no outcome: no tab but All shows it,
  and its outbound is `strong-muted`.
  Empty — no record falls under the tab, the list was cleared or there is no connection yet: the table's head
  stands and under it one line «No connections» (DRAFT), body `muted-fg` on the rows' text inset (16; on the
  phone 12, a 48 row), no illustration — as K16's empty list «No rules» and K30's «No notifications» read.
- **K24 table:** overline head Time 88, Net 32, Host 152, Source 136, Inbound 64, Outbound 128, Rule the
  rest, at least 120: beside the details column (the table at 780) Host and Source give way to it, down to
  120 each; gap 8. Row 32, padding 0 16, radius 12, code-s on one line with an ellipsis: time and network
  `muted-fg`, host:port `strong-muted`, source and inbound `fg`, the outbound — the core's tag (proxy,
  proxy-2, direct, block) in its K16 colour: proxy `accent-green`, direct `accent-blue`, block and a
  rejected connection `accent-pink`; the rule `fg`. The Rule column exists only while the engine
  reports a rule — Mihomo. On Xray-Core it is absent, and Host and Source share its width (3 : 2).
  Hover `surface`, selected `surface3` with no ring, the height unchanged.
- **K24 named outbound:** a connection that took a named server, group or chain (a rule's «server»
  outcome, K16) is written as the target's name in `fg` with the glyph the Route to choice gives it — a
  server its flag 16×12 and name, a group `vpn_lock` 12 and «<Provider> Auto», a chain its servers by flag
  and name joined by `arrow_forward` 12 `muted-fg`, three as first → … → last (the middle one is in the K25
  details); the parts 4 apart, on one line with an ellipsis (F7). Never in the proxy, direct or block
  colours: the colour of an outbound says where traffic went at all, the name says where exactly.
- **K24 phone:** the Routing Inspector screen is its own, with the ← header (K21); pause, Clear and
  Share are icon-btns 32 in the header, as in Logs. The toolbar is two lines 12 apart, as Logs': the
  outcome tabs across the column, under them the F2 compact search on a line of its own across the column. Row 48, padding 8 12, radius 12, two code-s lines: host:port
  `fg` with an ellipsis, under it time and network `muted-fg` and the outbound in its colour or the
  target's name with its glyph, as in the table — slots 8 apart; the target's name gives way first.
- **K25 advanced column:** a click on a row selects it and opens the 344 column at the right — an
  advanced inline panel, like K5's details column, not a drawer: a 1px `border` line on its left, no
  fill, scrim or shadow. The table narrows to 780 and stays live: a click on another row changes the
  column's content. Padding 16, gap 12. Header 32: the record's name in code 14/20 `fg` with an
  ellipsis — a log's time, a connection's host — and the icon-btn × at the right; × and Esc close the
  column. Pinned at the bottom, the F1 secondary compact «Copy JSON» with `copy`: after a copy the icon
  turns into `check` `accent-green` for 1s, the label stays (F1 «copied»), no toast.
- **K25 fields:** rows of 20, 12 apart: the label label-s `muted-fg` in a 96 column, 8, the value in
  code 14/20 `fg` on one line. The level and the outbound in their colours (K23, K16); a named server,
  group or chain as its name in `fg` with its glyph, as in the K24 table — a chain whole, as in K16: the
  servers one per 20 line, each after its number in `muted-fg`, the Outbound label on the first line, so
  the server traffic leaves through is always seen. A log: Level,
  Component, Message. The time is the record's name in the header and is not repeated as a field. The
  message stands under its label, 4 apart, and wraps in full, with no input field. A connection: Port,
  Network, Source, Inbound, Outbound, Engine, Time, Rule. The core reports the rule only on Mihomo; on
  Xray-Core the value's place holds one body-s `muted-fg` line «Not reported by Xray-Core».
- **K25 phone:** the same fields in the F6 sheet without × (swipe, back, scrim): the title is the
  record's name in F6's title role, wrapping to 2 lines of 32 characters with no ellipsis (a host
  drops its brackets and port); by content up to 80 % (675). «Copy JSON» is the
  sheet's footer, an F1 secondary full width, with the same «copied».
- **K31 container:** Share in the toolbar of Logs (K23) and the Routing Inspector (K24) — on the phone in
  the header of their screens — opens this container, not the system Share at once: on desktop the F12
  drawer (×, Esc, scrim), on the phone the F6 sheet without × (swipe, back, scrim), by content up to 80 %
  (675). The title is «Share», as K29's. The body: the «Hide app names» row and, 12 under it, the
  preview; the footer: Copy and Share. Nothing leaves the device before Copy or Share; closing the
  container hands nothing over. The footer is two F1 secondaries of equal width, 12 apart: Copy (`copy`)
  at the left, Share (`share`) at the right. Copy confirms itself (F1 «copied»: `copy` turns into `check`
  `accent-green` for 1s, the label stays), no toast. Share hands the preview's text to the system Share.
  Both take exactly the text of the preview.
- **K31 what a TV sent (K38):** the same container opens for logs and connections that came from a TV: the
  title names what came — «Logs» or «Connections» in place of «Share» (the phone sheet takes an icon,
  `clarify` and `category_search`) — and the lines naming the TV, «From Mi TV Stick» and under it the TV's address
  (K38), stand in the switch's
  place: the TV set «Hide app names» before it sent, so the row is not offered again.
- **K31 preview:** the F2 config editor field, the same as in K7's add step (AS2): exactly the text that
  leaves, already after RecordRedactor and in the form the switch sets. Read-only: the filled look
  (a `strong-muted` ring), no caret and no message line; the text can be selected. A number at every
  record: logs — a line a record (the time in UTC, the level, the component, the message — `shareText`),
  the inspector — a line a connection (the time, status, engine, network, host:port, inbound, the
  outbound as the core's tag, the rule in brackets; no source — `connectionsShareText`). A long record
  wraps at its tokens and gets no new number. The editor colours only INI, YAML and JSON: log and
  connection lines have no highlighting. It grows with its text until the container reaches its limit —
  the sheet 675, the drawer the bottom of the window — then scrolls inside, vertically only, with a
  thin thumb; the switch row and the buttons stay in place. The field does not give way below three
  lines — then the container's body scrolls.
- **K31 Hide app names:** an F19 row: `visibility_off`, the label in row-title, the F3 toggler; a press
  anywhere on the row toggles it, hover `surface2`. Off every time the container opens and not kept
  between shares. The label is a DRAFT for the copywriter. Off — app and process names leave as on the
  screen: an Android package and a Windows exe in brackets after the source in a mihomo log and in the
  ProcessName rule. On — they leave as `<app>`. The preview changes at once. The rest of RecordRedactor
  acts in either position: addresses `<ip>`, the hosts of one's own servers `<server>`, the names of
  servers from links `<proxy>`, keys and tokens `<redacted>`, links down to the scheme, host and port;
  a connection has no source.

**Flow D — Diagnostics for support.** Diagnostics collects a report on a provider's servers for that
provider's support. The entry is Settings › About › Support; on simple it is the only way to support:
its rail has two items, home and settings. The «Diagnostics» wizard has three steps — the provider and
the check addresses, the run, the result — in the F12 drawer on desktop in both modes and in the F6
sheet without × on the phone, over the About tab. Nothing starts on its own; checks go only through
a relay on the server being checked, and the user's connection stays as it is; the report leaves the
device only by Save or Share. The flow also holds the other end of the device link, Receive from TV (steps 5
and 6, K38): what a TV sends — its diagnostics report, logs or connections — opens from the same About tab.

- **Desktop simple:** the About tab (NS7) under the F12 drawer «Diagnostics», 536, the scrim over the
  body; the two-item rail. The provider is Glitch VPN, which has a support-url.
- **Desktop advanced:** the same About tab (NP7) and the same drawer, the scrim over the tab. The
  provider is SecureNet VPN, 50 servers, no support-url. The expanded addresses are not drawn — they
  are as in simple.
- **Mobile:** the settings home scrolled to ABOUT (`ABOUT_CUT`: the page ends before ABOUT can reach the top,
  and the cut falls on the 24 above the Routing row), over it the F6 sheet «Diagnostics» without ×,
  by content up to 80 % (675). The provider is My own servers: own configs never have a support-url.
  DM5 is the addresses' Edit mode, the sheet's body scrolled down to them, the toast over the sheet.
- **Receive from TV:** DS6–DS8 on desktop simple (the About tab under the drawer), DP4 on advanced, DM6–DM9
  and DM11 on the phone (the same cut as above, under the sheet).

| step | name | frames |
|---|---|---|
| 0 | Entry | NS7, NP7; on the phone the ABOUT section under the sheet of DM1 |
| 1 | Provider | DS1, DP1, DM1 |
| 2 | Check addresses | DS2, DM2; DM5 the Edit mode, an address just removed |
| 3 | Run | DS3, DP2, DM3 |
| 4 | Result | DS4 (with the support link), DP3, DM4; DS5 closing without saving |
| 5 | Receive from TV | DS6 (address and code), DM6 (address and code, the «Scan QR code» link), DM7 (receiving), DM11 (receiving from a TV with no name) |
| 6 | Arrived from the TV | DS7 and DM8 the report, DS8 the connections, DP4 and DM9 the logs |

Step rules:

0. **Entry.** Settings › About › Support: under the K20 versions a «Support» row with the F1 secondary
   «Collect diagnostics» — on simple and advanced in the 400 column (NS7, NP7), on the phone the ABOUT
   section of the settings home (K20; under the sheet of DM1). Only the user starts a run: it never starts by itself.
   The button opens the «Diagnostics» wizard — the F12 drawer on desktop, the F6 sheet without × on the
   phone; the step indicator is Add rule's, three bars.
1. **Provider.** Providers as K10 choice rows, My own servers too; a provider with no servers is not listed; one is chosen, the choice is marked
   by the F3 radio alone, with no fill. Under the list the collapsed section «Check addresses» — an
   overline with a ⌄ disclosure, no card. At the bottom the F1 primary «Run», full width; while the list of
   check addresses is empty it is disabled.
2. **Check addresses.** The section «Check addresses» expanded (overline and ⌃, the fields under it): six default addresses — generate_204 at Google and
   Cloudflare, connecttest.txt at Microsoft, captive at Apple, and the exit address echo for IPv4 and
   IPv6 — as F2 config fields, each address wrapped at its tokens and seen whole, each field with its
   own message line; below them «Add address». Removal on desktop is the icon-btn `delete_forever` on
   the field's first line. On the phone each field takes the sheet's whole column (358) with no removal,
   and the overline's line carries «Edit», an F1 secondary compact: in the Edit mode each field has the
   `dense` ghost icon-btn × with a 12 glyph in `muted-fg` on its first line and narrows to 318, the
   button reads «Done» (DM5); × removes the address at once, with no dialog,
   and the toast «Address removed» with Undo, as a removed K16 rule. Each address is
   requested only through the server being checked and never directly, so none of them sees the
   user's address. The frame is from the top of the step: the expanded section goes under the footer
   with «Run».
3. **Run.** The provider's servers are checked in turn: for each a ping without connecting, then, through a
   relay on that server, each check address; the user's connection stays as it is. A progress line «12 of
   30 servers», under it the servers one per row: Waiting in `muted-fg`, the one being checked the F1
   loader, done — ping (not measured: «n/a» in `danger`), Connect (the time to the first check's response through the server, handshake
   included) and «6/6» in code-s, failed — the reason in the app's words (`diagnostics.failure.*`; a
   timeout is `addConfig.failure.timeout`) in `danger`. The list keeps the server being checked in
   view, the progress stays in place. The F1 secondary «Stop» ends the run at once: the relay closes
   and the wizard goes to the result with what was collected. × and Esc during the run (on the phone,
   which has no ×, swipe and back) do the same: they stop the run and lead to the result; nothing
   closes and nothing is lost. The run does not continue in the background.
4. **Result.** The summary «28 of 30 servers answering» and the failures by kind, under it the rows with
   results. Nothing leaves the device before Save or Share: on
   desktop Save is primary and Share secondary, on the phone the other way round. The report is one
   JSON: app, core and engine versions, OS, routing mode, the provider's name; for each server its
   name, protocol, host, ping, Connect or the failure, each check and the exit address; the core's log
   at Debug — for each server only the lines naming that server's host or a check address's host, the last
   300 — sanitised by construction. It holds no keys, UUIDs, passwords, subscription
   address, other providers or HWID. «Open provider support» is an external F1 link, only when the
   provider set a support-url (DS4). A stopped run writes «Stopped at 12 of 30 servers» under the
   summary, and the list holds only the servers checked. Closing the result (×, Esc, scrim; on the
   phone swipe and back) while the report is neither saved nor shared opens the F13 dialog «Discard
   the report?» with «Cancel» and «Discard» (danger), DS5; after Save or Share × closes at once.
5. **Receive from TV.** The TV sends its diagnostics report, logs or the Routing Inspector's connections
   (TV29, TV33: Send, the code on the screen). They are received in Settings › About: an F19 link row of its
   own, «Receive from TV» (`devices`, ›), under Support (K20) — one place on simple, advanced and the phone.
   Why here: simple has no Info, what the TV sends is what support needs, and its report is collected in
   About › Support on the TV itself. Rejected: Info (simple has none; received logs would read as this
   device's logs), the add sheet (this is not a config), a button in Home's header (a rare action in the
   most expensive place). Phone: the F6 sheet without × «Receive from TV», Address and Code, Connect and, at
   the end of the source line, the «Scan QR code» link into the scanner sheet (DM6; flow A, «QR»). Desktop: the
   F12 drawer, Address and Code, Connect (DS6). The TV listens, the phone and the computer only connect;
   failures as in Send to TV (flow A). A code of a TV that sends, read by the «Scan QR code» sheet — wherever it
   was opened from, the home included — opens the link at once and the sheet becomes the receiving (DM7); there
   is no code of the other direction. As soon as the link is open the TV sends: the loader, «Receiving from Mi
   TV Stick» and under the name the TV's address (DM7); a TV with no name reads «Receiving from TV» and the same
   address under it, once (DM11, K38).
6. **Arrived from the TV.** What arrived opens in a container of its own, with «From Mi TV Stick» and the TV's address
   under the name above the content: the TV names itself, so the name never stands without the address (K38). The report is step 3 of K28: «Diagnostics report», the summary and the rows, Save and Share
   (desktop: Save primary; phone: Share primary); closing before them — «Discard the report?»; no support
   link (DS7, DM8). Logs and connections are K31's preview with Copy and Share, the title «Logs» or
   «Connections», without «Hide app names»: the TV applied it before sending (DS8, DP4, DM9). Nothing is
   written to the device before Save, Copy or Share; closing throws it away, and the TV will send again. The
   strings are drafts.

K-card rules of the flow (from the cards in `design/cross-platform/kit-support.jsx`,
`design/cross-platform/kit-settings-about.jsx` and `design/cross-platform/kit-servers.jsx`):

- **K20 Support:** the entry to diagnostics for a provider's support (K26–K28): the «Support» row with
  the F1 secondary «Collect diagnostics». Diagnostics itself starts nothing: a run begins only with
  «Run» in the wizard. Desktop — 24 under the versions in the same 400 column: a block of one 40 row,
  `surface`, padding 0 4 0 12, the label in row-title at the left, the 32 button at the right edge;
  simple and advanced are the same. Phone — the ABOUT section at the end of the settings home: an F19
  group of one 48 row — `support_agent`, «Support» and an F1 secondary compact 32 at the right edge.
- **K20 Receive from TV (B-0473, K38):** what a TV sends — a diagnostics report, logs, the Routing Inspector's
  connections — is received here: an F19 link row, `devices`, «Receive from TV», › 12, in a block of its own 24
  under Support; 40 on the desktop, 48 on the phone (`ReceiveFromTvRow`). It opens «Receive from TV» (K38): the
  F12 drawer on the desktop, the F6 sheet without × on the phone.
- **K20 Receive from TV, why in About:** it is the one place on all three shells (simple has no Info), and the
  TV sends what support needs — its report is collected in About › Support on the TV itself. A block of its
  own, not a second row of Support: a button and › in one block give two right edges (the same decision as the
  licences').
- **K20 Receive from TV, rejected:** Info — simple has none, and received logs would read as this device's
  logs; the add sheet — this is not adding a config; a button in Home's header — a rare action in the most
  expensive place.
- **K10 choice:** the same provider row in a single choice of a provider (diagnostics, K26): no ⋮, ping
  or chevron; the F3 radio stands in the ⋮'s place and the radio alone marks the picked one, with no
  fill. The meta is the same one fact.
- **K26 provider:** providers are K10 rows in the choice variant, `LIST_GAP` apart (8 on the phone, none
  in the drawer), My own servers too, but not a provider with no servers (nothing to check): one is chosen, marked by its
  radio. The run starts only by «Run» — an F1 primary full width at the bottom, the drawer's and the
  sheet's footer; the button is inset 3 at each side so the aberration stays in the column. While the
  list of check addresses is empty «Run» is disabled (F1 disabled).
- **K26 check addresses:** «Check addresses», a section with no card: a 32 line with the overline and,
  at its right, the disclosure glyph in its 32 slot — ⌄ collapsed (the default), ⌃ expanded. Expanded,
  12 under the line, the addresses 4 apart (each field's reserved message line keeps them 24 apart) and
  under them the F1 link with an icon «Add address» (`add`). Desktop: an F2 config field and an icon-btn
  `delete_forever` on the field's first line, always. Phone: each row is the field alone across the
  sheet's 358, with no removal; the expanded line carries the F1 secondary compact «Edit»
  (`ListEditButton`) before ⌃: in its mode each field has the `dense` ghost icon-btn × (`close`) 24 with a 12
  glyph in `muted-fg` on its first line, 8 from it, centred in a 32 slot, and narrows to 318; the button
  reads «Done» and leaves the mode. × removes the address at once, with no dialog: the F8 success toast
  «Address removed» with Undo, K16's `UndoToast`, 5s (DM5). The list is visible and
  editable, like the geo addresses. An address is seen whole (F2, «Width and wrap»): the field wraps it
  at `/ . : ,`, grows by lines of 20, does not scroll or cut. Every field has its own message line,
  always reserved, so the addresses stand 4 apart and show 24 apart. An address that does not read: a
  `danger` ring and, in the message line, «Only http and https addresses are supported»
  (`url.schemeUnsupported`; the budget by the field's width: on the phone 358 — 56 characters, in the
  Edit mode 318 — 52).
- **K26 connection:** a run does not touch the user's connection: each server is checked through a relay
  on that server, and the connection stays as it is — before, during and after the run.
- **K27 run:** under the indicator the progress line «12 of 30 servers» in body-s `muted-fg` — no bar of
  its own; the only bar is the step indicator's. Below, the head and the provider's servers one per
  row; the list scrolls by itself, the progress stays. The servers are checked in turn: a ping without
  connecting (`measurePings`), then each check address through a relay on that server (`openRelay`);
  the run does not touch the user's connection. The list keeps the server being checked in view; the
  cut at the top falls between rows. At the bottom the F1 secondary «Stop», full width: the run ends
  at once, the relay closes, and the wizard goes to step 3 with what was collected. × and Esc during
  the run (on the phone swipe and back; the sheet has no ×) do the same: they stop the run and lead
  to step 3; the wizard does not close, and what was collected is not lost. The run does not continue
  in the background.
- **K27 row:** 32 (the desktop grid), padding 0 12, radius 12, no ring or zebra: flag 16, 8 to the name in body `fg` on one
  line with an ellipsis, then the state. Head 24: overline `muted-fg` SERVER, PING, CONNECT, CHECKS, a
  `border` line under it; columns 56, 72, 56, 12 apart, numbers right-aligned. CONNECT is the time to
  the first check's response through the server: the first connection through it, handshake included.
  Waiting — body-s
  `muted-fg`. Checking — the F1 loader. Done — the K8 ping in its level colour, connect time in code-s
  with ms in `muted-fg`, checks passed «6/6» — all in `accent-green`, some («4/6») in `accent-yellow`.
  Failed — the reason in the app's words, body-s `danger`: `diagnostics.failure.*` («TLS handshake
  failed», «Connection refused»), a timeout `addConfig.failure.timeout` («Timed out»). A state that is
  not a result takes all three columns from the right edge.
- **K27 ping not measured:** the ping failed but the checks through the server answered: the server is
  done, its PING reads «n/a» in `danger` (`ping.unavailable`), as K8 writes an unmeasured ping; Connect
  and the checks are as for any done row. K28's summary counts it among the answering.
- **K27 what leaves the device:** the checks go only through the server being checked, never directly;
  the results accumulate in the report on the device; only the user
  sends it out — Save or Share on step 3.
- **K28 result:** the summary «28 of 30 servers answering» in the title role; under it the failures by
  kind: the kind label-s `muted-fg`, 8 to the count code-s `danger`, kinds 24 apart; no failures, no
  line. Below, the same K27 rows with results, from the top of the list; Connect is the time to the first
  check's response through the server, handshake included. A stopped run: under the summary a body-s `muted-fg` line «Stopped
  at 12 of 30 servers» — checked out of all the provider's servers; the list holds only those checked.
  Closing step 3 (×, Esc, scrim; on the phone swipe and back) while the report is neither saved nor
  shared opens the F13 dialog «Discard the report?», body «It is not saved or shared yet.» (one
  sentence), with «Cancel» and «Discard» (danger). After Save
  or Share × closes at once, with no dialog (DS5). The dialog is `DiscardReportDialog` (K28).
- **K28 actions:** two F1 buttons of equal width, gap 12, the main one at the right. Desktop: Share
  secondary, Save primary (the save-file dialog). Phone: Save secondary, Share primary (the system
  Share). «Open provider support» — the F1 link in its external form (`arrow_outward` 12) above the
  buttons, only when the provider set a support-url; it opens the browser on a tap. My own servers
  never have it.
- **K28 report:** one JSON file: app, core and engine versions, OS, routing mode, the provider's name;
  for each server name, protocol and host, ping, Connect (the time to the first check's response, or
  the failure's kind and code), each check's status and time, the exit address; the core's log at Debug — for each
  server only the lines naming that server's host or a check address's host, the last 300 — sanitised
  by construction. No keys, UUIDs, passwords or subscription address, no other providers, no
  HWID.
- **K38 the device link (B-0473; `design/cross-platform/kit-link.jsx`, frames `screens-link.jsx`):** the
  phone's and the desktop's end of K34. The phone reads the TV's QR in the one «Scan QR code» sheet (F20, AM8),
  which opens the flow the code names. Along the link a config goes to the TV («Send to TV», a step of the
  add-config container, K7; flow A) and the TV's report, logs or connections come back («Receive from TV»,
  Settings › About, K20; steps 5 and 6 above), to open in K28's Save and Share or K31's preview. The phone and
  the desktop never listen.
- **K38 who listens, who connects:** the TV always listens (K34): its code is the QR, the address and a code
  of 6 characters. The QR carries a `glitchvpn://link/…` link with the direction, the address, the port and the same
  code (`glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X`): the camera opens it in the app, the path `link/`
  tells it from a config's link, and the direction picks the flow itself — Send to TV for a TV that receives,
  Receive from TV for a TV that sends. The phone and the computer only connect and never listen. Send to TV and
  Receive from TV open on two fields labelled as on the TV, Address and Code, on the phone and on the computer
  alike. The phone reads the QR in one «Scan QR code» sheet (F20, AM8): the top bar's QR and the form's
  «Scan QR code» link open it, and a TV's code read there opens the link at once in the flow of its direction.
  There is no code «of the wrong direction» any more: the flow is chosen by the code, not by the screen the
  camera was opened from. The link opens as soon as the code is read or Connect
  is pressed, before the choice of what goes: so an error (wrong code, expired code, TV not reached) shows
  right after the code, not after the choice, and both sides name each other before anything goes — above the
  choice, «To Mi TV Stick» (body `muted-fg`, one line) and under it the TV's address. Rejected: an F19 block with a TV row (`devices`, the
  name, the address) — a `surface` block is not visible in the drawer and the sheet, which are `surface`, and
  the person has just typed the address or pointed the camera at it. Rejected: choosing the config first and
  the code after — the person spends a choice on a link that may not open, while the TV's two-minute window
  runs as they read the list. A typed code ignores case and the hyphen: «k7qm2x» is the same «K7Q-M2X».
- **K38 the TV's name and its address:** the name is what the TV says of itself, and anybody on the network can call
  itself «Mi TV Stick» (and any app or page can open a `glitchvpn://link/…` link). So wherever the TV's name stands —
  «To …» over the choice (AS23, AP16, AM25), «Receiving from …» (DM7), «From …» over what arrived (DS7, DS8, DP4, DM8,
  DM9) — under it stands the address the TV was reached at, and never a name without an address. Always: after the
  camera as after a link from outside and a typed address, one look. The name line is body (`muted-fg` over the
  content, `strong-muted` in «Receiving from …»), one line, a long name cut with an ellipsis. 4 under it the address:
  code-s `muted-fg`, the host only, no port (the port tells the person nothing, and the host is on the TV's screen).
  The address is never cut: it is a value checked by eye (F2), so a full IPv6 address of 39 characters (≈ 281) stands
  whole in the sheet's 358, and where a column is narrower it wraps at its tokens. In «Receiving from …» both lines
  are centred. There is no new line of copy: the address is a value. Budget: the Russian «Получение с » and a name
  of 24–25 characters are about 37 characters of body, ≈ 270 of the sheet's 358; the address under it shares no
  width. Rejected: the address on the name's line, after a space with no separator — «Получение с <name>» with the
  address (≈ 87 of code-s and a gap of 8) is wider than 358, so the name or the address would have to be cut, and
  the address cannot be; IPv6 does not fit a line at all. Rejected: the address in brackets after the name — the same
  width, and the brackets read as part of the name. Rejected: the address in place of the name — the name helps to
  recognise one's own TV among several; the rule is the name beside the address, not instead of it.
- **K38 a TV with no name (AM31, DM11):** a TV that did not send a name, or whose name is empty once cleaned,
  reads «TV» in the name's place — «To TV», «From TV», «Receiving from TV», «Sent to TV» (RU «Кому: ТВ», «От: ТВ»,
  «Получение с ТВ», «Отправлено на ТВ») — and under it the host, as for any TV. The address reads once, in its own
  role, code-s; the lines stand as with a name, the same height, the same look. Why «TV»: it is the flow's own
  word — Send to TV, Receive from TV — the person chose it themselves, they connect to a TV, and there are no
  other devices on this protocol. Rejected: the address with its port in the name's place and the host under it
  («To 192.168.1.24:41873» over «192.168.1.24») — the address reads twice, and the port tells the person
  nothing; the host in the name's place with no second line («To 192.168.1.24») — the address would stand in the
  name's line, which is cut with an ellipsis, and the address cannot be cut: «Получение с » and a full IPv6 of
  39 characters (≈ 380) do not fit 358; «Unnamed TV» / «ТВ без имени» — it names the absence, it is longer,
  «Получение с ТВ без имени» reads heavily, and it says nothing the person could do.
- **K38 Send to TV:** the entry is in adding a config (K7): step 1, while the field is empty, the F1 link
  with an icon «Send to TV» (`send` 12) at the right end of the Supported formats line; the same on the phone
  and the desktop. The container is the same — the F6 sheet without × or the F12 drawer; «Send to TV» is a
  step deeper with ←, back to step 1. Phone and desktop: the fields Address and Code and Connect (AM24, AS21);
  on the phone, at the end of the «Shown on the TV under the QR code» line, an F1 link with an icon «Scan QR code»
  (`qr_scan` 12), which opens the «Scan QR code» sheet a step deeper with ← back to the fields (AM34). Why there:
  the line names the QR code, and the link is another way to read the same thing, seen first, before the person
  starts typing; like «Send to TV» in K7 it is a link at the end of a line, not a third button. Where the line
  and the link do not both fit whole, the link drops under the line, at the left, and nothing is cut. Rejected:
  a link under Code before Connect (it is reached after the person decided to type, and two actions stand at the
  bottom); an F1 primary «Scan QR code» over the fields (the camera first again, and it was decided to open on
  the fields); an icon-btn in the sheet's header (a glyph with no word beside ←, and not an action of the
  container but another way of input). A TV's code the camera reads, if the TV receives, opens the link at once
  and stands at the choice (AM25). Then the choice: one
  subscription or one server of one's own as K16 choice rows under the overlines SUBSCRIPTIONS and MY OWN
  SERVERS; nothing chosen, Send is disabled. Send — the loader in the button, then «Sent to Mi TV Stick», what
  went and «Press Add on the TV»: on the TV the config waits at K7 step 2.2 (TV21) and is saved only by Add.
  Done closes the container.
- **K38 one config at a time:** the protocol knows one message, «here is a config». Rejected: «all my own
  servers» as one row — the TV will read several links at once (B-0278), but a person sends one server more
  often, and an extra row lengthens an already long list; later, if asked.
- **K38 Receive from TV:** the entry is Settings › About, a «Receive from TV» row of its own under Support
  (K20); one place on every shell. Phone: the F6 sheet without ×, the fields Address and Code, Connect and the
  «Scan QR code» link, as in Send to TV (DM6). Desktop: the F12 drawer, the fields and Connect. A TV's code that
  sends, read by the «Scan QR code» sheet from wherever it was opened, opens the link and stands at the
  receiving (DM7). The TV sends as soon as the link is open: «Receiving from Mi TV Stick», the TV's address
  under the name and the loader, then what arrived, in its own container. The phone sheet's icons (`LinkContainer`, `RecordShare`): `devices`
  for «Receive from TV» (Send to TV has ← instead), `support_agent` for the report, `clarify` for Logs,
  `category_search` for Connections.
- **K38 what arrived:** the report is step 3 of K28: «Diagnostics report», the summary and the rows, Save and
  Share (desktop: Save primary; phone: Share primary), «Discard the report?» when closed before them. There is
  no provider support link: the report holds no subscription data. Logs and connections are K31's preview with
  Copy and Share, the title «Logs» or «Connections»; there is no «Hide app names» row — the TV applied it
  before sending (TV33). Rejected: showing it again — `RecordRedactor` works on records, and text arrived.
  Above the content, «From Mi TV Stick» (body `muted-fg`, one line, an ellipsis) and under it the TV's address: the
  report and the records are another device's, not this one's. Nothing is written to the device before Save, Copy or Share; closing
  throws it away, and the TV will send again.
- **K38 failures:** a wrong code — only a typed one: the error on the Code field, «Wrong code, 2 tries left»;
  the third wrong attempt closes the TV's listener, after that «Code expired». The code from the QR is the
  same, but the camera does not mistype it. An expired code — the TV answered at the address, but its
  listener is closed (the time ran out or three wrong codes): the connection is refused. In the form, on the
  Code field, «Code expired. Press New code on the TV»; after a scan, in the «Scan QR code» sheet, `timer_off`
  in the camera's place, «Code expired», «Press New code on the TV» and «Scan again» (AM27). TV not reached —
  nothing answers at the address: another network, someone else's VPN or Wi-Fi client isolation. In the form,
  on the Address field, «TV not reached», and under the fields «Same network on both devices»
  (`deviceLink.sameNetwork`, the same words as on the TV's screen, K34); after a scan, `lan` and the same words
  in the camera's place (AM28). There is no line
  about VPN: the app's own tunnel does not take the local network (on Android the app is outside the tunnel,
  on Windows private networks go past the TUN), so a tunnel that is up is never the cause; rejected: a VPN
  hint with the tunnel up — it is untrue and leads away from the real cause.
- **K38 failure layout:** a form error stands in its field's message line (F2), the values stay — correct
  and press Connect again; the notes under the fields are body `muted-fg`, no fill or icon (notes in the
  content, F5). After a scan the link opens in the «Scan QR code» sheet in the camera's place: the F1 loader,
  «Connecting» in body `strong-muted` and under it the host from the code (AM33). A failure stands there too,
  laid out as F20's `denied`: the glyph 32 `muted-fg`, 12, what happened in title, 4, what to do in body
  `muted-fg`, centred and balanced, and 24 under them the F1 secondary «Scan again», which returns the camera
  (AM27, AM28). The square keeps its size, so the sheet does not jump. Rejected: a failure as a step of the form
  (the person scanned and did not see the fields); handing the sheet to the form with Connect loading (the
  failure would stand on a field the person did not type). A state in the container's body (failed, sent, receiving) is laid out as K3's:
  centred, 48 above and below at the least; in the drawer, whose body is the window's height, in the middle
  of it. Sent: `check_circle` 32 in `accent-green-fg`, «Sent to <TV>» in title, what went and what the TV asks
  next in body `muted-fg`. Receiving: the F1 loader and «Receiving from <TV>» in body `strong-muted`, and 4 under
  the name the TV's address, both lines centred.
  Rejected: a failure as an F8 toast — it leaves, and the person has to read what to check; an F13 dialog —
  it is for the destructive.
- **K38 form and scanner:** Address and Code are labelled in label, 8, the F2 config field on one line (code
  14/20: an address and a code are values typed from the TV's screen) with its message line, 16 apart; one
  line under the title says where they come from, «Shown on the TV under the QR code» (body `muted-fg`), and on
  the phone the «Scan QR code» link at its right end. The form opens empty with the focus in Address, Connect
  disabled (AM24, DM6). The camera is the F20 sheet's, not the form's: a code is read as soon as it is in the
  square, there is nothing to press. Connect is a full-width F1 secondary, disabled until both fields hold a
  value, loading while the link opens; Send is disabled until one is chosen, loading while it goes; Done and
  «Scan again» are full-width F1 secondaries. A choice row's second line is a subscription's server count or a server's K8
  protocol, with no flag. The strings are DRAFTS until the copywriter; the terms are B-0469's: Send to TV,
  Receive from TV, Address, Code, Code expired, Sent to ….

**Flow N — Settings.** Frames in `screens-settings.jsx`; the step rules are `design/cross-platform/flow-N.js`.
Both depths, Standard and Advanced, edit one data set: the ordered list of rule groups (My rules — the
default group, the user's own groups and each provider's group), each with its rules, Split tunneling,
Geo files and DNS; outside the groups, Catch All and FakeIp. A provider's group applies only on that
provider's servers, a group of the user's own on all servers or on the ticked groups of servers (in
Advanced); the first applying group wins, and DNS is the first applying group's that sets it; what
is in force for a server is the «What applies» view. Standard is a projection: what it cannot show is not
deleted but counted as the F1 link «N more rules in Advanced mode». Layout: at most one container level
inside a page; a section is an overline and rows; primary sections do not collapse; controls of one row
share one height and one axis; paddings only 24, 12 and 8, card padding 16 (12 on the phone), the page's
side padding 24 on desktop and 16 on the phone; a frame shows the initial scroll, except the scrolled
steps, whose cut falls between rows. Adding in Standard is the «Add rule» wizard (F12 drawer on
desktop, F6 sheet without × on the phone). In Advanced on the desktop a rule is added and edited in an F12
drawer with the phone's form (NP31, NP32), and a group's Applies to, Geo files and DNS are rows with their
values that open a drawer or a sheet, so the page never grows under a row (B-0438). Edits apply on the next connection: while connected, the F8
toast «Applies on next connection» with «Reconnect» (K16). A selected control (a segment, a chip) is
green, a selected row is a neutral `surface3` fill with no ring; an outbound choice takes its
outbound's colour. The group rows, Applies to, the reset lines, New group, Delete and the view are drafts
for the copywriter.

| platform | frames |
|---|---|
| desktop simple (rail of two, tabs General, Connection (the connection mode alone), Routing, About, the status bar below; each tab one 640 column at the left padding 24, its sections F19 blocks; Routing is Standard: no Catch All, Geo files or table, DNS SERVER the last section; the Add rule wizard is the F12 drawer) | NS1 General, NS8 Language, NS9 Mode, NS2 Routing Standard, NS3 Add rule type, NS4 Add rule country, NS5 Add rule site, NS6 Routing Standard scrolled to its last section, DNS SERVER, NS7 About, NS10 About Open-source licences, NS11 a licence's text, NS12 Connection mode Proxy, NS13 the Proxy panel, NS14 Wi-Fi hotspot switch, NS15 Wi-Fi hotspot unavailable |
| desktop advanced (four tabs, no status bar, each tab one 640 column at the left padding 24 with its sections F19 blocks; Routing is Advanced: the groups column 256 between 24 insets and the content column inset 24, each scrolling by itself, shown from its start) | NP1 General, NP18 Language, NP24 Mode, NP2 Connection, NP35 Connection mode System proxy with the panel, NP36 Wi-Fi hotspot unavailable, NP19 TLS fingerprint, NP30 Balancer strategy, NP27 Ping address, NP28 Ping address with an own address, NP29 Ping address with an address that does not read, NP15 Connection Download updates own proxy, NP16 Download updates server, NP17 Download updates server choice, NP3 Routing provider's group, NP6 Routing My rules, the DNS drawer, NP8 Routing Geo files drawer, NP33 Routing Applies to drawer, NP34 Routing DNS drawer of a provider's group, NP4 Routing text, NP5 Routing Split tunneling, Installed with the held name first, NP25 Routing Split tunneling, typed name, NP26 Routing Split tunneling, Running, NP9 Routing ⋮ of an own group, NP10 group deletion, NP11 New group, NP12 What applies, NP13 profile over http waits for Apply, NP14 entries left out, NP20 outcome — server, NP21 Route to, NP22 Route to provider's servers, NP23 Route to chain, NP31 Routing Add rule drawer, NP32 Routing Edit rule drawer, NP7 About |
| mobile (header 100, one scrolling page in the 358 column, F5 navigation of three; a section is an overline and one F19 block 12 under it, blocks 24 apart; Routing is a screen of its own with the ← header (K21); Mode in INTERFACE sets its depth and CONNECTION's rows; the Add rule wizard and New group are F6 sheets without ×, the What applies view an F6 sheet; in Advanced a rule is added and edited in a sheet, a long press selects; a group's Applies to, Geo files and DNS rows open sheets) | NM1 Interface, NM27 Language, NM34 Mode, NM35 Mimic to app, the disguise confirmation, NM2 Connection, NM33 Connection Advanced, NM36 Engine, NM40 Balancer strategy, NM28 TLS fingerprint, NM37 Ping address, NM38 Ping address with an own address, NM39 Ping address with an address that does not read, NM3 Routing Standard, NM4 Add rule type, NM5 Add rule app, NM6 Routing Standard scrolled to its last section, DNS SERVER, NM7 Routing Advanced text, NM23 Routing rules, NM8 Routing Advanced selection, NM24 Add rule, NM25 Add rule filled, NM26 Edit rule, NM29 outcome — server, NM30 Add rule server, NM31 Route to, NM32 Route to chain, NM9 provider's group, NM10 My rules, the DNS sheet, NM41 Applies to sheet, NM42 DNS sheet of a provider's group, NM43 Geo files sheet, NM11 ⋮ of an own group, NM12 group deletion, NM13 New group, NM14 What applies, NM15 profile over http waits for Apply, NM16 entries left out, NM17 Download updates, NM18 own proxy, NM19 server, NM20 server choice, NM21 reset to Auto, NM22 reset to Directly, NM44 Open-source licences, NM45 the licences scrolled, NM46 a licence's text, NM47 Connection mode Proxy, NM49 the Proxy panel, NM48 Turn off auth, NM50 Android blocks connections without VPN |
| Android TV (960 × 540; K32, K35, screens under Settings) | TV42 Settings › Connection, Proxy and the TLS fingerprint block (TV66 its choice screen), TV43 the Proxy screen, TV40 Open-source licences, TV41 a licence's text |
| tablet (1280 × 800; K36, the drawer touch in place of the sheet) | TB19 Settings › Connection, Proxy panel, TB18 About, Open-source licences |

K-card rules of the flow (from the cards in `design/cross-platform/kit-settings-*.jsx`):

- **K13 desktop settings page:** a tab strip of 40: K14's segmented control as tabs (`Segmented tabs`) — one row
  in a 1px `surface3` ring, radius 8, each tab 32 (`--tab`), padding 0 12, the icon 16 and the label in label
  14/20 8 apart (Tektur stays on tabs); the row hugs its labels at the left, between the page's side padding 24,
  centred in the strip. The chosen tab is K14's green plate: `accent-bg-green` fill, icon and label
  `accent-green`; the others `strong-muted`, under the pointer a `surface2` fill. The same component is the Info
  page's tabs (Logs, Routing Inspector). There is no line under the strip: the row is its own one cue. On the
  settings pages (`clear`) the strip stands 12 (`--spacing-sm`, the page's own inset) below the window header; the
  Info page's strip sits under its own connection strip and has none. Simple has General, Connection, Routing and About — its Connection holds the connection mode alone (K15); advanced
  has the same four tabs with the rest of Connection. There is no DNS tab: DNS is part of Routing. **Page column:** General, Connection,
  Routing and About are one 640 column at the left edge, in the simple and in the advanced window alike, the
  page's padding 24. Each section is one F19 block (`SettingsGroup`, `surface` fill, no ring, radius 8): rows 40,
  or 48 with a second line (`density` `desktop`, padding 4 12), between them a `border` line inset 12. A control
  stands at the row's right padding — 12 from the block's edge: toggler, segments, theme swatches, select; a tall
  control (the scale) grows its own row. A chosen value (Mode, Language, a balancer strategy) is the second line
  under the label and › stands at the right padding, as on the phone. Settings text is not cut: the label, the
  value and the description wrap and grow the row. A section's title (Announcements) is an overline over the
  block, 12 above it; blocks 24 apart. **Field row** (`FieldRow`: a routing group's DNS servers and records): the
  label in a 240 column centred on the field's first 32 line, the field takes the rest of the column, padding 8 0,
  no gap between rows. One setting is a row, never a card (F19). The phone's page is F19 groups (K13's phone half):
  rows from 48, from 56 with a second line, padding 8 12, between rows a `border` line inset 12; the label, the
  chosen value and the description wrap and are never cut, and the value stands as a second line under the label,
  not at the right (F19, wrap); `SettingCard` (`surface`, no ring, radius 12 on the phone and 8 on the desktop,
  padding 12, a 32 header) is only for a thing with its own content and state: the K22 connection card.
- **K14 engine and balancer strategy:** one per engine, for the pools that engine runs — across all providers and
  inside one. Auto rows (K10–K12) have no strategy menu; their caption names the strategy of the engine
  the pool runs on («Least ping across all providers»). Desktop advanced: under Engine one row per
  engine, «Xray balancer» and «Mihomo balancer» (`vpn_lock`), each a row as Mode is
  (`BalancerStrategyRow` with `density` `desktop`): the label naming the engine, the strategy in force as the
  second line and › 12. Under Engine Auto both rows stand, one under the other; with an engine pinned, only its
  row. Simple has no rows of its own, as it has no Engine: the ones chosen in advanced apply. Phone: the rows
  (`BalancerStrategyRow`) follow the Engine row (below) in the CONNECTION group, only in Advanced (B-0368), and
  follow it as the desktop's do — under Auto two, Xray balancer then Mihomo balancer, with an engine pinned only
  its row; after them stands TLS fingerprint (K15). The strategy in force is the second line and ›, as Engine's.
  A tap opens (B-0425; NP30, NM40) the F12 drawer on the desktop and the F6 sheet without × on the phone, titled
  with the row's label (`vpn_lock` in the sheet), the engine's strategies as K16 choice rows — the radio and the
  name, 48 apart 8 in the sheet, 40 with no gap in the drawer, the one in force marked by the radio, no
  descriptions, footer or nested card (`BalancerStrategyChoices`, one body for both engines). A pick applies and
  closes, with no Save, as Mode and Engine do; the one in force only closes; closing without a pick keeps the
  strategy. In Standard there are no rows, and the strategies chosen in Advanced stay in force. Xray: Default,
  Least ping, Random, Round robin, default «Least ping». Mihomo: URL test, Fallback, Load balance, Load
  balance (hash), default «URL test», the engine's own strategy. The row labels are proposed on the page;
  the person approves the text.
- **K14 Engine on the phone** (B-0411, `EngineRow`, `EngineSheet`; NM36): Advanced only, a row of the
  CONNECTION group under Disable UDP (K15), drawn as Mode is: icon `build`, the label Engine, the current
  engine as the second line (Auto, Xray-Core, Mihomo — body-s `muted-fg`) and › 12. A tap raises the F6
  sheet without × «Engine» (icon `build`): three K16 choice rows, 48, 8 apart — the radio and the engine's
  name; the current one marked by the radio, no fill; no footer, no descriptions. An engine the build does
  not link is a row at 0.4 with «Not in this build» (body-s `muted-fg`) at its end: a phone has no hover
  for the desktop's hint. A pick applies the engine at once and closes the sheet; a pick of the current
  one only closes it; swipe down, Back or the scrim close it with no change. In Standard there is no row
  and the engine Advanced pinned stays in force: leaving Advanced writes only the mode, on the phone and on the desktop. The engines'
  names are their own, as in About; the row's «Auto» is a draft (the desktop segment's is «AUTO»).
- **K14 desktop rows** (`EngineDesktopRow`, `ThemeDesktopRow`, and `density` `desktop` on `ModeRow`,
  `LanguageRow`, `BalancerStrategyRow`, `ScaleRow`): General is one F19 block of 40 rows; the Engine segments
  and the theme swatches are the row's control, 12 from the block's edge; the scale's slider fills the row
  (`SETTINGS_COLUMN − 24`).
- **K14 controls:** the UI-kit has no segments or select — K14 defines them. **Segmented:** a row 32 on
  the phone and 28 on the desktop in a 1px `surface3` ring, radius 8; with `tabs` it is the desktop's tab
  strip (K13, the Info page's too): the same row with each segment sized as a tab — 32 (`--tab`), padding
  0 12 hugging its label, the label in label with the option's `icon` 16 before it, gap 8, the icon in the
  label's colour; `role` tablist and tab; on a filled container (an F19
  group: Priority on the phone) a `surface2` plate with no ring, a segment under the pointer
  `surface3` — the container keeps one cue. Segment padding 0 12, width from 88, the label
  on one line in label-s, in a row of 40 in label; words and product names (Engine: AUTO, XRAY-CORE…) are
  never mono, code-s only for the Domain Strategy values, which are config identifiers. The selected
  segment is one for every choice but an outbound (Engine, Domain Strategy): `accent-bg-green`
  fill, label `accent-green`; the others `strong-muted`, under the pointer `surface2` on a container. An
  engine not in this build is 0.4 with the hint «Not in this build». **Mode** (B-0370, `ModeRow`)
  is the first row of General in both desktop modes, where it switches the home and the
  Connection tab as well as the depth of Routing; on the phone it is the first row of INTERFACE and changes
  the depth of Routing (DNS is part of it) and the rows of CONNECTION (K15, B-0368). It is a row as
  Language is: icon `tune`, the label, the current mode as the row's second line (body-s `muted-fg`; the replica
  and K13 draw it so on the desktop too, while K14's own card text still says «at the right, before ›») and › 12. A tap opens the F6 sheet without ×
  on the phone (NM34) and the F12 drawer in both desktop modes (NS9, NP24), titled Mode. The body is the
  two modes as K16 choice rows with a description: the radio, the name in row-title, under it a body-s
  `muted-fg` line saying what the mode shows; 56 on the phone and 48 on the desktop, the description
  wraps and is never cut; the current mode is marked by the radio, no fill; no footer and no nested
  card. The descriptions are the platform's own, since a mode changes different things (DRAFTS until the
  copywriter): phone — Standard «Routing lists and a DNS server», Advanced «Rule groups, DNS and
  connection settings»; desktop — Standard «Server button and routing lists», Advanced «Servers table,
  rule groups and connection settings». A pick applies the mode at once and closes the container; a pick of
  the current one only closes it; closing without a pick leaves the mode: swipe down, Back or the scrim on
  the phone, ×, Escape or the scrim on the desktop. **Select:** the F2 field box (`bg`,
  `strong-muted` ring, hover and open `fg`), `--control` tall — 40 on the phone, 32 on the desktop — the
  value in body 14/20, `keyboard_arrow_down` 12 `muted-fg`; opened, an F18 panel 4 below at the field's
  width, items 48, the current one with `check` `accent-green`.
  **Language:** the row shows the current language and ›. It opens the F6 sheet without × on the phone
  (NM27), the F12 drawer in both desktop modes (NS8, NP18). Title Language; six native language names
  as F18 items, 48 high on phones and 32 on desktop, the current one marked with `check` `accent-green`; no nested card or footer.
  Choosing a language applies it and closes the container; choosing the current one only closes it.
  Dismissal keeps the selection: swipe down, Back or scrim on the phone; ×, Escape or scrim on desktop.
  **Theme swatches:** four, `--control` tall (32 desktop, 40 phone), radius 8, glyph 16; 12 apart on the
  desktop, sharing the row's width on the phone; no ring at rest — the swatch is its own colour
  (`main-*-theme`, the same in every theme); a ring only on the one in use, `accent-green`, and `fg` on the
  one under the pointer. **Scale:** a 4 track in the four accents, 12 inset, points 12 → 18 with a ring in their accent;
  the selected one an `accent-green` fill 14 with its value in `accent-green`; the values in code 14/20
  under the points. Keyboard focus is on a point, not on the column of a point and its value: the F1 ring, 2px
  `focus` (`strong-muted`), offset 2, round, round the point alone, the value under it unringed; the arrows move the
  choice from point to point and the focus goes with it. **Mimic to app** (phone only): tiles 96 wide, radius 8, padding 8, gap 8, an app icon
  32 over the name in label-s; no fill or ring, only the selected tile has the `accent-green` ring, as
  the swatch. On the phone the themes, the scale and Mimic are tall rows of the INTERFACE group (F19):
  padding 12, a 24 label line, the control 12 under it across the row (334). **Switching the disguise asks
  first** (B-0378, `MimicDialog`; NM35): a tap on a tile other than the active one opens a neutral F13
  dialog over the settings, since Android closes the app's window when the launcher identity changes —
  the tunnel's service lives on in the same process. The icon `visibility_off`, `fg` on `surface2`; the
  title «Switch to Fast Weather?», the body «The app closes. The VPN stays on.», Cancel and Switch (F1
  primary); drafts. While the dialog is open the ring stays on the tile in use; Cancel keeps the
  disguise, Switch applies it.
- **K15 connection:** desktop (the rows below are advanced only; simple's Connection tab holds the connection mode
  alone, and what advanced set stays in force there, B-0368): one F19 block (K13; `density` `desktop`, a replica comment says so; the K15
  card's own Desktop text still describes 240-column rows, see the report) of rows 40, 48 with a description —
  HWID «Share HWID with providers»
  «Lets providers enforce device limits», IPv6 «Prevents IPv6 leaks», UDP with no description, only a
  `danger` line «Breaks QUIC, DoH and WebRTC» — an icon, the label, the description under it in body-s
  `muted-fg`, the F3 toggler at the row's right padding. Defaults: HWID on, IPv6 and UDP not disabled.
  **TLS fingerprint** (B-0132, DRAFT) under Disable UDP: a row of the same block, «Replaces the one each
  server sets», and at the end, 12 from the block's edge, the K14 select 200 × 32; an open select hangs over
  the block's edge, so the block does not clip then. The default «From the server» — each server takes the
  fingerprint from its own link; then the uTLS names of the engine (`fingerprintsFor`): under Engine Auto
  those both Xray-Core and Mihomo list (chrome, firefox, safari, ios, android, edge, 360, qq, random,
  randomized), so the choice holds on whichever engine connects; with an engine pinned, its list (Xray
  also randomizednoalpn, unsafe; Mihomo chrome120, firefox120, safari16). Opened, an F18 panel under the
  field at its width, items 32, the current one with `check` `accent-green`. With Engine AmneziaWG there
  are no fingerprints: the select is 0.4 and the description reads «Not used by AmneziaWG». The provider's
  choice in the subscription details (CONNECTION, «From the settings» by default) overrides the setting for
  that provider's servers (B-0133); a name the connecting engine does not know is not passed, the server
  takes the fingerprint from its link. **Ping address** (B-0391, B-0421, DRAFT) under TLS fingerprint: the address
  the core probes through the tunnel — every ping, and with it the connection's liveness check and a
  balancer's health check. A row of the block, the phone's: the label, the address in force as its second
  line in code-s `muted-fg` (wrapping at its tokens, never cut), under it the description «Also used to check
  the connection» (DRAFT), › 12 at the right padding. While no address of the user's own is set, the one in force is the
  default, https://www.google.com/generate_204 — the first of the diagnostics' check addresses (K26). The
  default is not marked on the row: the pages tell a default value only by the placeholder's tone in a
  field (K17), and a row's value is `muted-fg` already; whether the default or the user's own is in force
  is told by the choice in the drawer. The whole row opens the F12 drawer «Ping address» (below, «Ping
  address panel»). Simple has no row: the value set in Advanced acts there too. **Download updates** (B-0315, DRAFT), the last row, under Ping address: the current
  route as its second line, «Subscriptions and geo files» under it, › 12; the whole row
  opens the F12 drawer «Download updates» with the same choices as the phone's sheet — K16 choice rows 40
  with no gap, the proxy field and the server button with «Change» under the chosen choice, indented to
  the label; the drawer has no description line, it is on the row; «Change» replaces the drawer's content
  with the provider choice and ← (SS3, SS4).
  **Phone:** the CONNECTION section is one F19 block whose rows depend on the mode. Standard — two rows:
  Kill switch and Background downloads on Wi-Fi only. Advanced — Kill switch, then Share HWID with
  providers, Disable IPv6, Disable UDP (rows 56 with an icon, a label, a description line and a toggler;
  UDP's line in `danger`), then Engine (K14, B-0411; NM36) — the engine as the second line and ›, which
  raises the F6 sheet of engines — and right after it its balancer strategies (K14), rows 56 with the
  value as the second line and ›, opening a sheet (NM40): under Auto Xray balancer and Mihomo balancer, with an engine pinned its
  row alone; then «TLS fingerprint» (`shield_lock`), a 56 row with the value as the second line and › 12,
  which raises the F6 sheet without × «TLS fingerprint» as Language does — «From the server» and the
  names as F18 items 48, the current one with `check` `accent-green`, a choice applies and closes it; the
  names follow the Engine row as on the desktop: under Auto those both engines list, with an engine pinned
  its list. Then Ping address (icon `pulse`), a row with the address in force
  as the second line in code-s `muted-fg` (wrapping at its tokens), under it the description «Also used to
  check the connection» and › 12, which raises the F6 sheet without × «Ping address» (below); then 48 «Background downloads on Wi-Fi only», and last Download updates.
  HWID, IPv6, UDP, the engine, the fingerprint, Ping address and the balancer strategies are Advanced
  settings (B-0368, NM33), on the phone and on the desktop; the engine Advanced pinned stays in force in Standard (K14). What
  Advanced set stays in force in Standard — the rows are hidden, their values are not reset, and the
  strategy chosen in Advanced decides how Auto picks in Standard too;
  Standard writes nothing about a hidden setting that is on, no row and no mark, as simple on the desktop
  writes nothing about the Connection tab.
  **Kill switch** (B-0379, DRAFT), the first row of CONNECTION in both depths: icon `block`, the label «Kill
  switch», the description «Set in Android VPN settings», at the right the state — «On» or «Off», body
  `muted-fg` — and ↗ 12 (`arrow_outward`): the row leaves the app. There is no toggler: Android keeps
  traffic from flowing without the VPN only through its own Always-on VPN with «Block connections without
  VPN», which the user alone turns on, and the app cannot. A tap on the whole row opens the system's VPN
  settings (`Settings.ACTION_VPN_SETTINGS`). The state is what the service learns from the system (Android
  10 and later: always-on and lockdown): «On» when both are on, otherwise «Off»; with lockdown on the
  system itself keeps the service running, so a stopped service means «Off». On Android 9 and earlier the
  state cannot be read: no value, the row holds the description and ↗ only. Back from the system settings,
  the row shows the new state (`KillSwitchRow`; NM2, NM33). **Background downloads on Wi-Fi only** (DRAFT,
  B-0324), an app-wide setting in both depths: off by default — a background geo-file refresh runs on any network; on — it waits
  for Wi-Fi (an unmetered network); a download the user starts (Refresh, a new rule) always goes on any
  network; icon `mobiledata_arrows`, F3 toggler, a tap anywhere on the row toggles. The phone has no General
  tab — the settings home is the general settings and INTERFACE is only the look — so the row stands beside
  Download updates; the desktop has no switch, it always counts as an unmetered network and downloads in
  the background on any network. In Advanced, last: **Download updates** (B-0315), a 48 row, icon `download`,
  the current value (Direct, Through my proxy, Through a server) and › 12, which raises the F6 sheet
  without ×. The sheet: a body-s `muted-fg` line «Subscriptions and geo files», 12 under it three K16 choice
  rows 8 apart — radio and label; a choice applies at once, no footer. Under the chosen one, indented to the
  label (40), what it holds: Through my proxy — the F2 field in code, the proxy address on one line with
  the scheme, login and password inside (`socks5://user:pass@host:port`), 4 under it the schemes line
  «http://, https://, socks5://», which is also the field's message line (on an error the reason in `danger`
  stands in its place); Through a server — the chosen server as the home's button (select-server-btn on a
  `surface2` plate, as in What applies): flag, server, provider, ping, ›. The server is part of the choice,
  not a setting of its own. The button replaces the sheet's content with the home's choice — Choose a
  provider with ←, then the provider's servers with ← (K10, K11) — and a pick returns to the choices; a
  server or the provider's Auto (`vpn_lock` 16 in the flag's place) can be taken. The choice holds until it
  is changed. A provider's server gone with a subscription update — the choice becomes that provider's Auto,
  F8 warning toast «Updates now go through Glitch VPN Auto»; a server of the user's own deleted — the choice
  becomes Direct, toast «Updates now go directly»; no action, 3s, over the settings. Standard has no
  Download updates row: updates always go through Auto across the user's servers. On Windows the same
  setting is the Connection tab and the drawer. Icons: `block`, `person_alert`, `globe_2_question`, `phone_cancel`.
  The toggler and checkbox are the F3 replicas in `system.jsx`; the whole row toggles, with the F19 hover
  and pressed.
- **K15 connection mode (B-0030, the strings are drafts):** the first block of Connection — «Connection mode»
  (`lan`) with K14 segments: on Windows VPN, Proxy, System proxy; on Android VPN and Proxy (no system proxy). On
  the desktop it is the Connection tab, in simple and advanced alike (in simple the tab holds only this block,
  NS12); on the phone the first block of CONNECTION in both depths, the segments across a tall row (NM47). The
  list holds the segments only: in a proxy mode one row «Proxy» stands under them, with what is in force as its
  second line — the address for apps in code-s, and «Auth» or «No auth» — and ›; the whole row opens the panel
  (below). No field is in the list. Home has no switch: K9's status and, in advanced, K4's chip show the mode.
  In advanced the former connection block stands 24 under the mode's block.
- **K15 Proxy panel:** the row «Proxy» opens «Proxy»: the F12 drawer on the desktop (NS13 simple, NP35 advanced), the
  F6 sheet without × with `devices` on the phone (NM49), the touch drawer on a tablet (TB19), a screen under Settings
  on the TV (TV43). One F19 block: Port (an F2 field in code on one line, with its message line), Auth (on by
  default, the credentials generated), Login with copy, Password with reset and copy; 24 under it LISTEN ON — one
  choice in K16 choice rows: Localhost (default), each interface found with its address at the row's end (Wi-Fi
  192.168.1.20, Tailscale 100.64.0.7, Ethernet 10.0.0.5), All interfaces 0.0.0.0. No footer: the field is written
  when it loses focus, a choice at once. Simple (NS13, NM49, TB19, TV43) keeps one line under Localhost, «This device
  only», and under All interfaces, «Every network this device is on»; advanced (NP35) has none. A copy is confirmed
  by the button itself (NS13 — the login, NM49 — the password). Off localhost Auth is on and locked: the toggler at
  0.4, «Required off localhost» as its second line (NP35: the row Proxy behind the scrim reads «192.168.1.20:10808
  Auth»). On the TV the port, the login and the password are values to read, the password row has the F1 secondary
  compact «New password» (`reset`), and the two blocks stand in two columns.
- **K15 Auth off:** on localhost a tap on Auth's toggler asks once — a neutral F13 dialog over the sheet (NM48; 400
  over the drawer on the desktop): `key` on `surface2`, «Turn off auth?», «Any app on this device can use the
  proxy.», Cancel and Turn off (F1 primary). Neutral: nothing is lost and it switches back. Turn off removes the
  Login and Password rows; turning on again brings the previous ones back. Off localhost Auth is locked, no dialog.
- **K15 Android lockdown (NM50, phone only):** when the app's network reports blocked (`onBlockedStatusChanged`) in
  Proxy, or the last VPN session saw lockdown, a warning stands 8 under the mode's segments: `warning-mark` 12 and
  «Block connections without VPN is on» in body-s `warning-fg`, the system switch's name. The Kill switch row reads
  On and ↗ opens the system VPN settings. The mode can be kept: a warning, not a ban.
- **K15 Wi-Fi hotspot switch (Windows only, B-0486; K37, flow H):** the last row of the mode's block on Connection,
  simple and advanced — «Wi-Fi hotspot» (`wifi_tethering`) and a toggler, nothing more: the network, the password, the
  block without VPN and the devices are the hotspot's screen (K37: one F19 facts row with › that opens the «Wi-Fi network» drawer with Save, the «Block connections without VPN» switch, «Share Wi-Fi» with the QR code and copyable credentials, and DEVICES). While it is on, the rail carries the hotspot's item before settings (NS14,
  under the pointer). It works in every mode: in Proxy and System proxy there is no tunnel, and the screen's block
  switch decides what the devices get (NS12, NP35 — the toggler is available). Where Windows gives no hotspot the
  toggler is locked: 0.4 and off, the reason as the second line: «No Wi-Fi adapter» (NS15), «Turned off by your organization»
  (NP36; advanced, the former connection block under the mode's), «Not supported by the Wi-Fi adapter», «Not
  available in this edition of Windows». No rail item then.
- **K15 Ping address panel (B-0421, DRAFT):** Advanced only, on the desktop and the phone; Standard draws no
  row, and the stored address stays in force. The row opens a panel of one value, as Download updates: the
  F12 drawer on the desktop (×, Esc, scrim; NP27–NP29), the F6 sheet without × on the phone (swipe, Back,
  scrim; icon `pulse`; NM37–NM39), titled «Ping address». The panel has no description: it is on the row.
  The body is K16 choice rows (radio and label; 40 with no gap in the drawer, 48 8 apart in the sheet), as
  the choices of Download updates: «Default» — the default address as its row's second line in code-s
  `muted-fg`, wrapping at its tokens and never cut, nothing at the row's end; «Custom» — under it, inset to the label (40), the F2
  address field in code: it wraps at its tokens, grows by lines of 20 and is never cut. The field's
  message line is reserved and empty; an address that does not read puts a `danger` ring on the field and
  the diagnostics' message «Only http and https addresses are supported» (`url.schemeUnsupported`) in
  `danger` in the message line. An address typed in Custom is kept while Default is chosen and comes back
  with Custom, as Custom in DNS Standard. The footer is an F1 secondary «Save» across the width (DRAFT): an
  address is typed, not picked, so — unlike Mode, Engine and Download updates — a choice does not apply at
  once; Save applies the choice and closes the panel. Save is disabled while Custom holds no address that
  reads. Closing without Save keeps the address in force; to return to the default, choose Default and
  Save. The row behind a panel with an address that does not read shows the address in force, not the
  typed one. The strings are drafts until the copywriter: «Ping address», «Also used to check the
  connection», «Default», «Custom», «Save»; in Russian the person chose «Адрес для пинга». On the phone's
  NM37–NM39 the page is scrolled so that the cut falls above TLS fingerprint and the Ping address row
  stands over the sheet.
- **K16 model and layout:** both depths edit one data set: the ordered list of rule groups (My rules — the
  default group, the user's own groups and each provider's group), each with its rules, Split tunneling,
  Geo files and DNS (K19); outside the groups, Catch All and FakeIp. Standard is a projection: what it
  cannot show (keyword, regexp, full, a provider's process rules) is not deleted but counted as the F1
  link «3 more rules in Advanced mode». **Where a group applies (B-0398):** a provider's group only on
  its provider's servers, and that does not change; a group of the user's own (and My rules) on all servers
  («All servers», the default) or on any set of server groups ticked with checkboxes: the user's own
  servers (My own servers) and any providers. A provider removed from the set leaves it; a set left empty
  means the group applies nowhere and says so in its head — it does not widen to all servers. Example: 1
  My rules on all, 2 Glitch VPN, 3 NotAVPN, 4 Work on My own servers and Glitch VPN servers — on a server
  of the user's own 1 and 4 are in force, on a NotAVPN server 1 and 3, on a Glitch VPN server 1, 2 and 4.
  Under Auto across providers only the groups for all servers. Each group's
  toggler is on/off. The first applying group wins (process rules too); DNS is the first applying group's
  that sets it. The list of groups does not depend on the server: what is in force for a server is the
  «See what applies to a server» view. The page is sections, not cards: an overline and rows; sections 24
  apart, 12 from the title to the rows, rows 8 apart on the phone and 0 on the desktop (rows 40, 48 with a
  second line); primary sections do not collapse, only a provider's list of rules does; in a row all controls
  share one height and one axis. Edits apply on the next connection: while connected, the F8 toast «Applies
  on next connection» (attention, `accent-yellow`) with «Reconnect»; the × of an entry — the toast «Rule
  removed» (success, `accent-green`) with «Undo», no dialog.
- **K16 Standard:** toolbar: on desktop one 32 line — the F1 secondary «Add rule» at the left, Routing
  mode «All through VPN | Selected only» at the column's right edge (segments raised to the button's 32); on
  the phone «Add rule» across the width and, 8 under it, the segments across the width. A mode's list is the
  overline BYPASS VPN or THROUGH VPN, one line «No rules» when empty; BLOCK — the preset «Ads and trackers»
  with a toggler first, then the entries; PROVIDER RULES — a provider's group (a `surface` block, no ring,
  radius 8 on desktop and 12 on the phone) with its head row (chevron, name, the tag «Its servers only» — a
  draft, toggler; opened, its rules read-only in the same block), then the row «Priority: My rules |
  Provider rules». In Standard a provider's group applies only to its own servers, the user's rules to
  all; there is no «Applies to», and the set of servers ticked for a group of the user's own in Advanced
  does not act here. The last section is DNS
  SERVER (K19, `DnsStandard`): Standard has no Connection tab and DNS has no tab or screen of its own. An
  entry is a list row: 40 on desktop, 48 with a status, no gap between rows; padding 0 8 0 12, radius 8; no
  fill or ring at rest, hover `surface2`. A 24 column (`public`, the app's icon 24, a flag or a code on a 24×16
  plate, `lan`), the value in code-s and the tag in body-s `muted-fg` (Site, App, Country, IP address), the
  status («Downloading…» with a bar, «IP only», the reason an entry is not applied in `muted` with the row at
  0.4 — «Geo file missing», «Not supported on Android» (drafts), «Overrides Glitch VPN rule»), and × 12 in a
  32 slot. (The K16 card's text still gives the desktop's entry rows no block, `padding 0 8 0 12`, radius 8
  and hover `surface2`; its replica draws every list as an F19 block on the desktop too — see the report.) An app rule — in a Standard list and in a provider's rule lines — carries the app's icon in that 24
  column; in the Advanced table (`RuleRow`) a 16 icon stands on the value's first line, 8 before it (K21's phone row
  too). The icon is the installed app's own artwork, clipped to a circle, the same in every theme. Until
  it arrives, and for an app that has none or is not installed, the fallback: a `surface3` disc with a
  `border` ring and the App kind's `grid_view` in `muted-fg` — 16 in the 32, 12 in the 24, no glyph in the
  16 (`AppIcon({ name, size })` in `kit-settings-shared.jsx`). The artwork on the pages is made-up stand-in,
  never a real logo. The rows of one list are one F19 block, on the desktop as on the phone (`EntryRows`, `BlockRows`,
  `StandardRouting`) — rows 48, 56 with a status on the phone, padding 0 12, `border`
  lines inset 12; the × 12 ends on the row's padding like a chevron; BLOCK holds the preset and the entries
  in one block; in PROVIDER RULES a provider's group stays a block of its own `surface` — it has its own
  content, and its toggler ends 12 from the block's edge like every other toggle of the column; Priority under
  them is a block of its own whose segments are a `surface2` plate with no ring. The label «Priority» and the
  segments share a line while both fit whole; when they do not (a long translation, a narrow column) the
  segments drop under the label, left-aligned, and the row grows: neither is cut (a K16 specimen shows it).
- **K16 Add rule wizard:** the F12 drawer on desktop, the F6 sheet without × on the phone, titled «Add
  rule». The step indicator is one 4 segment per step, gap 8, the steps reached `accent-green`, the rest
  `surface3` (two bars here, three in Diagnostics). Choice rows are 40 with no gap in the drawer and 48,
  8 apart, in the sheet. Step 1 — four choice rows: Site (`public`), App (`grid_view`), Country
  (`language`), IP address (`lan`); a tap goes to step 2, where ← returns. Step 2: Site — the label «Domain»
  over the F2 app-input (example.com), validation in its message line; a domain the opposite list
  holds warns «Moves from Through VPN» in the same line, Add stays available and moves it. App — the
  K18 body (search and rows with checkboxes, several can be ticked). Country — the F2 search and the
  countries as choice rows with a flag or a code, the device's region first, one picked, marked by the
  radio. IP address — the app-input «IP address or range». Pinned at the bottom: the segments «Bypass VPN |
  Block» (or «Through VPN | Block»), the main list's action by default; for App, Block is disabled with
  «Apps can't be blocked» under it; then the F1 secondary «Add» across the width («Add 2» with apps),
  disabled until the value is valid. After Add the container closes and the entry is in its list.
- **K16 choice rows** (`ChoiceRow`, `ChoiceList`): a row 48 on the phone and 40 on the desktop, padding 0
  12, radius 12, no ring and no fill; the F3 radio first, then an optional 24 lead (an icon, a flag), the
  label in row-title. The radio is what says the row is a choice to tap; it alone says which is picked —
  the selected row keeps the row's look, with no green fill, ring or label, so a choice does not shout
  louder than the setting it belongs to. A choice that cannot be taken is 0.4 and says why in body-s
  `muted-fg` at its end. An optional `description` — a body-s `muted-fg` second line under the label — makes
  the row `LIST_ROW_TALL` (56 on the phone, 48 on the desktop); it wraps rather than being cut (the Mode
  choice, K14). Rows 8 apart on the phone, 0 on the desktop; `grouped` — the rows of one F19 block, the
  block's lines between them (K19's DNS server choices).
- **K16 Advanced, the groups column:** 256 between the page's 24 insets, a `border` line at the right. On top
  the settings outside the groups, as rows of the column with padding 0 12 (controls end where the groups'
  togglers end): Catch All 40 with direct | proxy; Enable FakeIp — the label, under it the description
  (it wraps, never cut), the checkbox. 12 under, a `border` 1px divider, 12 under that the groups: all the
  groups as one ordered list — the drag handle (`drag_indicator` 16 `muted-fg` in 24), the order number in
  code-s `muted-fg`, the name, on a second line where the group applies («All servers», «Glitch VPN
  servers», the ticked groups of servers separated by commas, or «No servers»; no rule count), the toggler; a row is 48, padding 0 12 0 4, radius 12, hover `surface`, selected
  `surface3` with no ring; the first group wins. Under the list, 8 apart, the F1 secondary «New group» (+),
  8 under it a body-s `muted-fg` line «The first group that applies wins»; «Process rules ignore order»
  under the list. 24 under that, at the bottom of the column, «See what applies to a server»: not a
  setting and not a list button, so it has its own look — the column's whole width, the control's height,
  radius 8, a 1px dashed `strong-muted` line with no fill (hover `surface`), the icon `visibility` 16 and
  label-s centred. Strings are drafts.
- **K16 Advanced, the group's content:** the content column inset 24, scrolling as a whole and shown from its
  top. The group's head — the name in the title role and ⋮ (F18, the menu at the column's right edge): a
  user's own group has Rename, Export, Delete (`danger`, opens F13); the default group and a provider's
  group only Export. Under the head of a provider's group, 4 down, a body-s `muted-fg` line «Changes are
  reset when the subscription updates» (draft): its rules and DNS are edited, a subscription update
  returns them; own DNS records only in the default group. 8 under it the state of the provider's
  profile: a profile that came over an http subscription is not applied until Apply — a body-s
  `warning-fg` line «Routing profile not applied» (the http warning's tone, text only, no ring on the
  column) and 8 under it the F1 secondary «Apply»; after Apply both go. Entries the provider's profile left
  out are one body-s `muted-fg` line «3 entries left out»: alone if nothing waits, or 8 under Apply. Strings
  are drafts. There is no import into a group: import is New group from a file or by a link. Under the
  head, 40 rows with no gap: Applies to, Split tunneling ›, Geo files › and DNS › (`DisclosureRow`: icon
  16, row-title, the value in body `muted-fg` and the glyph 12 `muted-fg` at the end; hover `surface2`), then
  the Rules section. A row opens nothing under itself: its value stands in it on one line with an ellipsis, and
  its settings open in the F12 drawer on the desktop and the F6 sheet without × on the phone, one panel at a time
  (B-0438; K17, K19) — the page does not grow. What opens from a panel is a step of the same panel, not a
  second one.
- **K16 Applies to** (`vpn_lock`; every group, Advanced only): a provider's group — at the edge a locked
  field: the F2 field's box 32, the ring `border` (a step quieter than an editable field's), «Glitch VPN
  servers» in body `strong-muted` and `lock` 12 `muted-fg` at its end; no glyph, hover or focus — it does
  not open. A group of the user's own — the value in body `muted-fg` at the edge, «All servers» or the
  ticked groups of servers separated by commas, «No servers» for an empty set, and ›; a tap opens the panel
  «Applies to» (`vpn_lock`; `AppliesToDrawer`, `AppliesToSheet`): K16 choice rows «All servers» and «Selected
  servers», and under the label of the selected «Selected servers» the groups of servers as rows with the F3
  checkbox — My own servers, then each provider («Glitch VPN servers»). A choice applies at once and the panel
  stays open, so a set is ticked in one visit; closing keeps the set as it is; no footer. Any set may be
  ticked; an empty set does not mean all servers. A set left empty puts a body-s `warning-fg` line «Applies to no servers» in the
  group's head, 4 under the name. Strings are drafts.
- **K16 New group, Delete, What applies:** New group — the F12 drawer on desktop, the F6 sheet without × on the
  phone, «New group»: «Name» and an app-input, the RULES section — choice rows Empty, Copy rules from
  another group, Import from file, Import from link. Copy rules from another group opens, under the row,
  the K14 select of the group to copy — any, a provider's too: the copy is once, on Create; the new
  group is the user's own, gets no provider updates, and where it applies is chosen by its Applies to (All
  servers by default). Import from link — an app-input for the address under the row. At the bottom the F1 secondary «Create»
  across the width, disabled without a name. Delete — F13 `Delete "Work"?`, «Its rules are deleted with
  it.», Cancel and Delete. Strings are drafts. The «What applies» view (the F12 drawer on desktop, the F6
  sheet without × on the phone — it closes by swipe, back or the scrim), read-only: at the top the server as
  select-server-btn like the home's (a `surface2`
  fill on `surface`; Change on desktop, › on the phone), picked as on the home — provider, then server, with
  Auto across providers among the choices; by default the home's server. Under it, sections 24 apart:
  GROUPS — the groups in force in order (number, name, where it applies; a disabled group, another
  provider's group and a group of the user's own not ticked for the chosen server's group are not there); DNS — the servers and Domain
  Strategy in force, «From My rules» on the overline line; BLOCK, DIRECT, ROUTE TO, PROXY — in the order the
  core applies them (block > direct > the routes to a server, group or chain > proxy) — with a count on the
  overline line, a rule as a type chip in a 96 column, the value in code-s (wrapping), the group in body-s
  `muted-fg` at the end; in ROUTE TO, 4 under the value, across the value's and the group's columns,
  `arrow_forward` 12 `muted-fg` and the target as the rules table writes it (`RuleOutcome`): a server by its
  flag and name, a group `vpn_lock` 12 and «<Provider> Auto», a chain its servers one per 16 line with their
  numbers — the row grows by that line and by a line per further hop; a provider's rule `proxy:<name>` is a
  server; a rule an earlier group decides is not shown; the last line «Everything else → Proxy» — Catch
  All's outcome in the outbound's colour. Strings are drafts.
- **K16 Rules:** a section, not a card: a 32 line — the overline RULES, the F2 compact search at a fixed
  240, «Table | Text» raised to 32, every control 32 on the line's centre, no chevron (a primary section
  does not collapse). Under it, in the table, 8 apart, the F1 secondary «Add rule» across the column; 8 under
  it the filter chips, or with a selection (no Add rule) «3 selected» with Direct,
  Proxy, Block, Delete (each in its outbound's accent, Delete `danger`), compact 24, wrapping at the
  column's edge: the search gives them no width. A rule is a list row of 32, padding 8, radius 8: no fill or
  ring at rest, hover `surface2`; the F3 checkbox, the type and the value in code-s `fg`, the outcome in
  its outbound's accent; rows 4 apart so two checked rows stay two fills; a checked row is `surface3` with
  no ring, under the pointer too, the checkbox as it is. The value is not cut (F2, «Width and wrap»): it
  wraps at `/ . : ,` and the row grows by lines of 16, the checkbox, type, outcome and actions staying on
  the first line; an error under the row starts at the type column, its budget by the row's width past
  the checkbox, and is not cut; an invalid row has a `danger` ring; one the engine ignores is 0.4 with
  the note under it in `muted-fg`. The type chip — the parsed type as the field reads it — is 24, padding
  0 8, radius 8, code-s on `surface3` with no ring (on a selected row, which is `surface3` itself, it steps
  up to `border`). **Add rule and Edit rule on the desktop** (`RuleDrawer`; NP31, NP32): the F1 secondary «Add rule» with `add`
  across the whole column, 8 under the Rules line (with a selection it is not there: the action bar takes its
  place), opens the F12 drawer with the phone's form (`RuleForm`, K21; NM24–NM26), empty and titled «Add rule»;
  the pencil of a rule's row opens «Edit rule» with its values. Type — F1 secondaries 40 with one choice,
  wrapping, the chosen one picked green (`PICKED_TYPE`: `accent-bg-green`, 1px `accent-green` ring inset, label
  `accent-green`; the same under the pointer); the types domain, full, keyword, regexp, geosite, geoip, ip/cidr,
  app, process. Value — the F2 code field with its message line. Action — the outcome selector 32, with
  «server» the target 8 under it, a select box 40 across the column. Footer: Add — an F1 secondary across the
  width, disabled without a value; in Edit rule Delete (F1 danger) and Save side by side — Delete closes the
  drawer and removes the rule with the toast «Undo», no dialog. A tap on the target replaces the drawer's
  content with Route to and ←; Add and Save stay disabled until there is a target. The drawer closes after
  Add, Save and Delete. There is no always-open input row and no keycaps any more. Text: an F2-boxed editor in code 14/20 with a 32 gutter of line numbers
  in `muted-fg`; a line wraps at its tokens; an erroneous line turns its number `danger` behind a 2px
  `danger` mark and carries its message under it in body-s `danger`, across the text column's width and
  never cut; Cancel and Save follow, Save disabled while any error stands. Text does not show rules that
  route to a server and Save leaves them as they are: under the editor one body-s `muted-fg` line «3 rules
  that route to a server are in Table» (draft). Outbound selectors are 24 (32 beside a 32 field), padding
  0 8, label 14/20, radius 8; an unselected segment is tinted its outbound's accent-bg with `fg` text, the
  selected one filled with its accent and set in `bg`. **Keyboard focus** on a segment is the F1 ring, 2px
  `focus` (`strong-muted`) at offset 2, outside the segment and over its neighbours, with the 2px gap between ring and
  segment painted `bg` — so the ring is set apart from the filled selected segment and from the tinted one
  beside it. The colour is neutral, not `accent-blue-fg`: a blue ring on the selected direct, filled with the same blue, held only on the gap. The arrows move the selection from segment to segment, and the focus goes with it.
- **K16 named outcome — a server, a group, a chain (B-0182):** besides reject, direct and proxy, a rule may name
  where its traffic goes: a server (a provider's or the user's own), a group — a provider's balancer, its
  Auto — or a chain of 2–3 servers, the last of which exits (B-0177). Auto across providers, groups inside a
  chain and a server twice are not allowed. `app:` and `process:` rules take no such outcome: app —
  direct | proxy, process — reject | direct | proxy. Advanced only: Standard does not show these rules and
  counts them in «N more rules in Advanced mode». **The outbound:** a fourth segment «server» (DRAFT) in
  proxy's colours — the traffic still goes through the VPN. Picked, 8 under the outcome stands
  the target: a K14 select box (`bg`, a `strong-muted` ring, `fg` under the pointer) across the column's
  width — the flag 16×12 and the name in body, a group `vpn_lock` 16 and «Glitch VPN Auto», a chain's
  servers joined by `arrow_forward` 12 `muted-fg`; names cut by an ellipsis (F7); at the end
  `arrow_forward_ios` 12 `muted-fg`. Empty, «Choose a server» in `muted-fg`, and Add is disabled.
  **In the table** the outcome in the RULE column is the target's name in
  `fg` with its glyph, as everywhere a target is named (K24, What applies); proxy's colour stays only on the
  selector's «server» segment: a server — flag and name in code-s; a group — `vpn_lock` 12 and «<Provider> Auto»; a chain — the servers one
  per 16 line, each after its number in code-s `muted-fg`, the row growing by a line per server past the
  first. A provider's own rule `proxy:<name>` names a server of that provider with that name (several with
  one name — a group) and reads as a server. **No target** — the server deleted, the provider removed it, a
  chain's server gone, a server's key or address changed: the rule blocks what matched, not proxy and not
  direct, and the chain is not shortened. The row — a `danger` ring, `warning` 12 in the gone server's flag
  place, the name in `danger`, under the row a body-s `danger` reason: «Server not found, traffic blocked»,
  «Chain server not found, traffic blocked» (drafts); counted in Errors. A target the session's engine
  cannot build (Xray-Core chains only vless, vmess, ss, trojan) — the same. With AmneziaWG pinned no rule
  is applied: the row is 0.4 and «Not supported by AmneziaWG».
  **Route to** (DRAFT): a tap on the target opens the choice — the content of the F12 drawer on the desktop and
  of the F6 sheet on the phone, with ← (a step deeper; there is no second container). At the top the K14 segments «Server |
  Chain» across the width. Server — the home's choice (K10) without Auto across providers: a provider leads
  to its servers (K11, ← and the provider's name, no subscription summary), its Auto is a group; a tap on a
  row returns at once to the rule. **Chain:** the servers in order, 8 apart — the number in code-s
  `muted-fg` in a 12 column, the server as the home's select-server-btn on a `surface2` plate (Change on
  desktop, › on the phone; picked as on the home, servers only, one already taken 0.4), × an F1 ghost
  icon-btn, disabled while the chain holds only its two; an empty hop is the same plate with «Choose a
  server». Under them, while fewer than three, the F1 link «Add server» (`add`), a body-s `muted-fg` line
  «Traffic leaves through the last server». The footer — the F1 secondary «Done» across the width, disabled
  until two servers are set; Done returns to the rule with the chain. Strings are drafts.
- **K17 geo files:** a geodat is a header, the file's name in row-title at the left and, at the right
  edge, the refresh — an F1 ghost icon-btn `reset` (28 on the desktop, 32 on the phone) that turns into the
  loader (3 bars) while the file downloads; it has no card of its own. 8 under it the URL in the F2
  config field across the full width, wrapping over as many 20 lines as the address needs (32, 52, 72
  …) and never cut; the field has no message line, the status takes its place. Then the status line.
  The bar's 4 line is reserved in every state, so the status does not move when a download starts or
  ends. Statuses: not downloaded — «Not downloaded yet», body-s `muted-fg`; loaded — «Updated
  02.08.2026 14:01» with the size «32 MB» in code-s at the right; downloading — the bar (track
  `surface3`, fill `accent-green`), «Downloading…» and «12 MB / 32 MB» in code-s at the right; failed
  — the reason from `geo.refresh.*` in `danger`, one line («The geo database could not be
  downloaded»). **Built-in address:** no address was set — the user cleared the field of their group, or the
  provider's profile names none — so the file is fetched from the built-in address. The field is then empty
  and the built-in address stands in it as its placeholder — `muted-fg`, the same code 14/20, wrapped at
  its tokens like a value. A value in `fg` is an address somebody set; the placeholder is the fallback.
  Nothing else marks it: no caption, no tag — the placeholder is the mark. The status line and the refresh
  work as usual and fetch from the built-in address. Typing replaces the placeholder; a cleared field shows
  the built-in address again. An empty field is not an error: no message line, a `strong-muted` ring.
  **The row and its panel** (B-0438): on the desktop Geo files is a 40 row of the group's list beside Split
  tunneling, no gap, with the value in body `muted-fg` and › at the end — «Not downloaded yet» while either
  file is missing, otherwise «Updated» with the older of the two dates (`GEO_FILES_VALUE`), one line with an
  ellipsis. A tap opens the F12 drawer «Geo files» (NP8) with the geodat as described; on the phone Split
  tunneling and Geo files are rows of one F19 block, the value as the second line, and the F6 sheet without ×
  with `public` (NM43) opens. In the panel geoip stands over geosite 24 apart, each a header, a field and a
  status, with no card; there is no footer: the address is written when the field loses focus, and
  «Refresh» acts at once. The page under the row does not grow or move. Whether background downloads wait for Wi-Fi is an app-wide setting, not here: only on the phone,
  in CONNECTION (K15); the desktop downloads in the background on any network. Geo files is only in
  advanced and on the phone, not in simple. No card in a card: the content stands in the panel's body as it is.
- **K18 split tunneling:** the drawer title «Split tunneling» (F12 on desktop, body 504; F6 sheet on the
  phone, no footer). The rule type is direct / proxy (K16 segments, direct `accent-blue`); reject is not
  offered, VpnService cannot express it. The list caption is «Choose processes» on Windows and «Choose
  apps» on Android; the search is the F2 search «Search»; the desktop footer is the F1 link «Browse…»,
  centred. **Phone, Hide system apps** (`HideSystemAppsLine`; stated in the replica's comments, not in a
  K18 rule): the search block is the F2 search across the full width and, under it, left-aligned with the
  field's edge, the F3 checkbox «Hide system apps» at the control's height (gap 12, as between the body's other
  children), on by default and not remembered. On, the list holds the apps a person can launch; off, every
  package. The desktop has no such line. In the Add rule wizard's App step (Standard) only the search and the rows stand: the list is
  picked by the wizard's action; on Windows the same «Installed | Running» and «Use …» row stand there,
  and «Browse…» stands as the first row of the wizard's footer, 12 above its segments (the K16
  replica's `WizardFooter` draws none — a page contradiction). A
  row is 56 on the phone, 8 apart, and 48 in the drawer with no gap; padding 0 12, radius 8; no fill or
  ring at rest, hover `surface2`, pressed `surface3`; the app's icon 32 (`AppIcon`: its own icon in a circle, a
  `grid_view` stand-in without one), the name in row-title,
  the exe or package in code-s `muted-fg`, the F3 checkbox in a 32 slot. A site or an app lives in one
  list: an app of the opposite list grows its row by one body-s `warning-fg` line «Moves from Through
  VPN» (or «Moves from Bypass VPN»), and ticking it moves it; in the Site step the same
  warning stands in the field's message line.
- **K18 Windows: not only installed** (NP5, NP25, NP26; flow N steps 11, 54, 55). A process is picked
  three ways — from the list, by a typed name, or by a file. On the search's line stand the K14 segments
  «Installed | Running» (draft), raised to the line's 32 as «Table | Text» is on the rules toolbar; the
  search takes the rest of the width, at least 200. Installed is the installed apps (name and exe).
  Running is what runs now: each executable once, by name; a process whose path Windows does not give
  the app is not shown; the list is read again each time the tab is opened. A running process's row is
  the same app row: the exe's icon if Windows gives one, else the `AppIcon` stand-in; the name is the file
  description Windows gives, or with none the exe's name; the whole path as the second line in code-s
  `muted-fg`, one line, a long one cut at its start with «…» so the exe and its folder stay in view, the
  full path in the tooltip. The rule takes the exe's name (`process:curl.exe`), never the path. A typed
  name: the search offers what was typed as a process when the open list has no row for it — with no
  matches any file name («curl» is offered as curl.exe), beside matches only a name ending in .exe that no
  row has. The row «Use curl.exe» (draft) is the last in the list: a one-line list row (40 on the
  desktop), `add` 16 in the 32 icon column, the label in row-title, no checkbox; hover `surface2`,
  pressed `surface3`. A tap clears the search and the name stands first, checked (NP5). «Browse…» opens the system's
  open-file dialog filtered to programs (.exe); the chosen exe's name joins the list the same way — first,
  checked. The path is not stored; the dialog is the system's and is not drawn. A name the group holds
  that the open list has no row for stands first, checked, on both tabs: the stand-in and the name alone,
  a one-line row; unchecking removes the rule. The phone is unchanged: Android gives installed apps only,
  a package name is not typed and not picked from a file — no segments, no «Use …», no «Browse…».
- **K19 Standard:** there is no DNS tab or screen: in Standard the DNS server choice is the last section of
  Routing, «DNS SERVER» (overline and rows), under PROVIDER RULES and the link «N more rules in Advanced
  mode» — in the 640 column on desktop, on the Routing screen on the phone. Standard has no Connection
  tab, so the choice lives here. One F19 block of choices (`ChoiceList` `grouped`), rows of 48 on the phone and
  40 on the desktop, each with the F3 radio: Automatic, Provider (0.4 and «Not set by provider» when the provider sent no
  server), Cloudflare 1.1.1.1, Quad9 9.9.9.9, AdGuard 94.140.14.14, Google 8.8.8.8 (the address at the end
  of the row), Custom. Only Custom opens, 4 under its row, the F2 field; an address typed there is kept
  while another option is chosen and returns when Custom is chosen again. 4 under the field the formats
  line `IP[:port], https://, quic://, tls://, tcp://` — the field's message line, so on an error the
  `danger` message takes its place and the ring turns `danger` («Not a DNS server address», a draft
  string); 8 under, the engine tags «DoT: Mihomo only», «AmneziaWG: first server only» (24, padding 0 8,
  radius 8, `surface3`, body-s `strong-muted`). The server field (F2, «Width and wrap»): one server per
  line, a DoH address wraps at a token's edge, the field grows by lines of 20, nothing is cut. Own
  records are only in Advanced.
- **K19 Advanced, a group's DNS:** DNS is part of a routing group, not a tab of its own. In the right column of
  Routing it is a DNS row (icon `dns`) beside Split tunneling and Geo files. At its end, the value — the group's
  «DNS through VPN» servers, comma-separated, on one line with an ellipsis — and ›; a group with no DNS has no
  value (B-0438). A tap opens the panel «DNS» (icon `dns`; `DnsDrawer` — the F12 drawer on the desktop, the page
  stays and a scrim goes over it; `DnsSheet` — the F6 sheet without × on the phone): the label over the field
  (8), the settings 24 apart, one under another: DNS through VPN, DNS bypassing VPN, Domain
  Strategy (the K14 segments AsIs, IpIfNonMatch, IpOnDemand at 32 — across the panel's width on the phone —
  under them «Xray-Core only» and the warning «IpIfNonMatch and IpOnDemand can leak DNS»), and only in the default
  group (My rules) Custom DNS records. No footer: a field is written when it loses focus. There is no «Use
  provider DNS settings» switch (B-0314). Which DNS is used: the first enabled
  group, in order, that applies to the server and sets DNS; it is read in the «See what applies to a server»
  view (K16): the DNS section — the servers, Domain Strategy and «From <group>». The group's own DNS section
  has no «whose DNS» row and no dimming. FakeIp is a setting outside the groups: at the top of Routing's
  groups column with Catch All (K16), not here.
- **K19 records:** Custom DNS records are rows of records, a labelled setting of the panel (`DnsRecordsField`). A record: the F2 field of the domain and the
  icon-btn `delete_forever` on its first line (on the phone only in the Edit mode, see K19 phone); 4
  under it the F2 field of the addresses, one per line,
  ending where the domain's field does; both fields have their message lines. Records 8 apart with a
  1px `border` line between two, and at the bottom the F1 link with its icon «Add record» (a draft
  string). JSON comes and goes only through Export of a group and an import into a new group: there is no
  field with JSON. A record's error is a `danger` ring and the message in its own field's line («Not an IP
  address», a draft string). The page also draws a labelled comparison variant, «ВАРИАНТ» — records with no
  reserved message line (a line only on the field with an error, records 8 apart), on desktop and on the
  phone (the Edit mode too); it is a draft for comparison, not a rule.
- **K19 phone:** DNS is a row of the same F19 block as Split tunneling and Geo files, the servers in force as
  its second line and ›; a tap raises the F6 sheet without × «DNS» (icon `dns`) with all the fields — the two
  servers, Domain Strategy (the label, the K14 segments across the sheet's width, «Xray-Core only», the warning)
  and Custom DNS records. A record's two fields take the sheet's whole column, each
  with its message line; on the label line of Custom DNS records, at the right, the F1 secondary compact 32
  «Edit» (a draft string; `ListEditButton`). In its mode the domain's field has the `dense` ghost icon-btn ×
  (`close`) 24 with a 12 glyph in `muted-fg`, like the toast's ×, on its first line, 8 from it, centred in a 32
  slot (the 48 hit area stays), and both fields narrow to 294; the button reads «Done» and leaves the mode. ×
  removes the record at once, with no dialog: the F8 success toast «Record removed» (a draft string) with
  Undo, K16's `UndoToast`, 5s, over the screen, 16 under the status bar, 358 wide.
- **K19 provider group:** a provider's DNS is edited, like its rules — the same fields with their formats
  lines and tags; under the group's head the line «Changes are reset when the subscription updates» (K16)
  says that a subscription update returns the provider's values. A provider's group has no records — they
  are only in the default group. A Domain Strategy locked because the engine is not Xray: the control 0.4
  and the note «Xray-Core only» in `warning-fg`.
- **K20 about:** one list, not a card per version: an F19 block (`surface`, no ring, radius 8 on the desktop and 12
  on the phone) of value rows (`SettingsGroupValueRow`), the page's 640 column on the desktop (at its left edge, as every
  settings tab) and the column on the phone, its rows Glitch VPN, Core, Xray-Core, Mihomo divided by `border` lines. «Core» is the
  core's own version, its release tag (`CoreVersions.core`, e.g. `v0.2.17`; DRAFT for the copywriter): the first row
  among the engines, directly under Glitch VPN, copied like the others; the name is short and the version
  one line of 16, no wrapping and no smaller size. The core reports an
  engine's version as its Go module version, a release (`v1.19.33`) or a build's pseudo-version
  (`v1.260327.1-0.20261021115930-1b1647cd9ddf`), with no spaces, so the version is the row's second line and
  never shares the name's: the name in label-s `muted-fg` on the label line with `copy` at its right end, an F1
  ghost icon-btn (28 on the desktop, 32 on the phone), and under it «1.0.1» in code-s `strong-muted`,
  wrapping at its tokens' edge over as many 16 lines as it needs and never cut or shortened; copy takes the
  whole string. A version the engine did not report reads «—» in `muted-fg` with no button; an older core
  that does not report its own tag has no Core row at all, no «—» (`WITHOUT_CORE`). Copying is
  confirmed by the icon itself, no F8 toast: `copy` turns into `check` `accent-green` for 1s, as the F1
  «copied» state. Simple and advanced are the same; the status bar on simple is as in SS1. On the phone the
  ABOUT section is this block and, 24 under it, the Support group (`AboutPhone`). The Support row is in Flow D.
- **K20 Open-source licences (B-0158, the texts are drafts):** the About tab's last block, 24 under the Receive from TV block (K38; in the drawn About tab and phone section it stands after Support, `AboutTab`, `AboutPhone`) — one F19
  link row «Open-source licences» with › 12 (40 on the desktop, 48 on the phone). It opens the list: the F12 drawer on
  the desktop (advanced as simple), the F6 sheet without × on the phone, the touch F12 drawer on the tablet in
  landscape (TB18), a screen under Settings on the TV (TV40). At the top the line «This app as a whole is licensed
  under GPL-3.0» (body-s `muted-fg`) and the F1 external link «Source code» (on the TV, the address
  `github.com/glitch-vpn/glitch-client` in code-s: a TV has no browser); below, the groups App, Core and engines,
  Fonts and icons, Flutter packages — an overline and an F19 block each, a row is the component's name and its
  licence as the second line, ›. Wintun is Windows only. No search. A row replaces the container's content with the
  licence's text (NS11, NM46, TV41): ← and the component's name as the title, paragraphs in body `strong-muted` 12
  apart, wrapping in full, never a field and never cut, the body scrolling; ← and the system back return to the list
  at the same place. On the TV the text is a block the D-pad holds, ↑↓ scrolling it, the back button «Licences». The
  list is long — the Flutter packages from the licence registry, a hundred rows and more: the sheet's body scrolls
  whole under the 36 fade, the header stands, a frame starts at a row (NM45).
- **K21 screens:** in CONNECTION of the settings home, the connection settings are one F19 group (K15) and,
  24 under it, a second block: the Routing link row (icon 16, the label, › 12 `muted-fg` at the row's right
  inset, hover `surface2`) that opens a screen of its own. There is no DNS screen: DNS is part of Routing (in
  Standard the DNS SERVER section, in Advanced a group's DNS section, K19). A screen: the iOS status bar, a
  56 `surface` header — the F1 icon-btn `arrow_back_ios` and the title in the title role (Logs and
  Routing Inspector add `actions`) — and a body that scrolls with 16 insets; the bottom navigation
  stays, Settings active. Mode in INTERFACE sets the screen's depth and CONNECTION's rows: Standard — the sections of the
  desktop (K16, DNS SERVER from K19 last), Advanced — below.
- **K21 Advanced on the phone:** the two desktop columns one under the other: the settings outside the
  groups — an F19 block: Catch All 48, Enable FakeIp 56; all the groups in order (handle, number, where it
  applies, toggler; a long press drags), under them the F1 secondary «New group» across the width (the F6
  sheet), the line «The first group that applies wins» and 24 under it the dashed action «See what applies
  to a server» (the F6 sheet of the view, K16); all strings are drafts. The selected group's section: the
  head — the name in the title role and ⋮ (F18: an own group — Rename, Export, Delete; the default group's
  and a provider's — Export); under a provider group's head a body-s `muted-fg` line «Changes are reset when
  the subscription updates» and 8 under it the profile's state (K16: «Routing profile not applied» and
  Apply, «3 entries left out»); for an own group left with no server group, «Applies to no servers»
  body-s `warning-fg`; then one F19 block: Applies to (`vpn_lock`), Split tunneling › (the F6 sheet),
  Geo files ›, DNS › — each with its value as the second line and ›, each opening an F6 sheet without ×
  (Split tunneling's, `GeoFilesSheet`, `DnsSheet`; K17, K19: NM43, NM42, NM10). **Applies to** (K16, B-0398): a
  provider's group — a 48 row with a locked field 32 at the right («Glitch VPN servers» and `lock` 12); an own
  group — a 56 row: the label, as the second line the ticked groups of servers («All servers», comma
  separated, or «No servers»), ›; a tap raises the F6 sheet without × «Applies to» (icon `vpn_lock`,
  `AppliesToSheet`; NM41): K16 choice rows
  48, 8 apart: «All servers», «Selected servers» and, under the label of the selected
  one, the groups of servers as rows with the F3 checkbox — My own servers, then each provider; a choice
  applies at once and the sheet stays open; strings
  are drafts; then the RULES section with «Table | Text» on the overline's line. Table:
  under the overline the F1 secondary «Add rule» across the width, 12 under it the filter chips (All,
  Errors, Unsupported, with counts); rows 8 apart; no input row. A long press on any rule turns on the
  selection: that rule is checked, every row has a checkbox, and in place of Add rule and the filters
  «2 selected» and the F1 secondary compact «Cancel» on one line, under it Direct, Proxy, Block, Delete,
  wrapping at the column's edge; Cancel or unchecking the last row leaves the selection and hides the
  checkboxes. Text is the desktop's editor. Adding and editing is the F6 sheet without ×: «Add rule» opens an
  empty «Add rule», a tap on a rule opens «Edit rule» with its values. The form, 24 apart: Type —
  single-select wrapping F1 secondaries, height 40, the chosen type picked green (K16), gap 8 (domain, full, keyword, regexp, geosite, geoip, ip/cidr, app; process is not offered on Android),
  Value — the F2 field in code with a message line (a parse error in `danger`), Action — the outbound 32
  (reject, direct, proxy, server; app has direct and proxy, process has no server); with server, 8 under the
  outbound, the target 40 across the column — a select box with the flag and the server's name, a group's
  «Glitch VPN Auto» or a chain's servers, and ›; a tap replaces the sheet's content with the Route to choice
  with ← (K16); Add and Save are disabled until there is a target. Footer: Add — an F1 secondary across the
  width, disabled without a value; in Edit rule — Delete (F1 danger) and Save side by side; Delete removes
  with an Undo toast, no dialog. Strings are DRAFTS. Groups stay rows of their own; Applies to, Split tunneling, Geo
  files and DNS are rows of an F19 block; the rules in RULES are an editor with its own selection and
  errors, like the desktop table, not a settings group. Delete is the F13 dialog, New group the F6 sheet
  without × (K16). The Geo files sheet holds the two K17 geodat 24 apart, with no cards of
  their own. No card in a card.
- **K21 rule row (phone):** from 40, padding 4 12, radius 12, `surface2`, gap 8 — the type tag (the input
  row's type chip) in a 72 column, the value in code-s — for an app rule with the app's icon 16 on its first
  line, 8 before it — the outcome in code-s in its accent at the end; no
  ⋮ — a tap opens Edit rule. No checkboxes at rest; in the selection every row leads with the F3 checkbox,
  the checked rows `surface3` (a step above `surface2`) with no ring. The value is not cut (F2, «Width and
  wrap»): it wraps at a token's edge and the row grows by lines of 16, the tag and the outcome staying on
  the first line. A named outcome (K16, B-0182) is at the end of the row, no wider than 128, the target's
  name in `fg` with its glyph: the flag and the name in code-s, an ellipsis by F7; a group — `vpn_lock` 12 and «Glitch VPN Auto»; a chain —
  the servers one per 16 line with a `muted-fg` number, the row growing. No target — a `danger` ring,
  `warning` 12 and the name in `danger`, under the row a body-s `danger` reason from the value's column. An
  error is a `danger` ring and the reason under the row in body-s `danger` from the value's column; the
  budget is by that column's width and the error is not cut. A rule that does not reach the connection
  (Unsupported) has its content at 0.4 and, under the row from the value's column, a body-s `muted-fg`
  reason: «Not supported on Android» for a provider's process rule, «Geo file missing» for a geo rule with
  no file (drafts).

**Flow U — Notifications.** Frames in `design/cross-platform/screens-notifications.jsx`; the step rules are
`design/cross-platform/flow-U.js`. A provider's text has one place — the notification centre: the bell in
the window header and in the phone's header (K1) opens it over the home — the viewport-bounded F12 right
drawer with × on every shell. A card is the F8 inbox card with the provider's announcement (K30). The app has
no messages of its own; an announcement gives no OS notification, toast or banner. The providers' switches
are in Settings: on desktop the General tab (NS1, NP1), on the phone the settings home (UM3).

| prefix | desktop simple 744×730 | desktop advanced 1180×730 | mobile 390×844 |
|---|---|---|---|
| U | US1 announcements (the home with a selected server SS1 under the «Notifications» drawer, 536, the scrim over the body, the header outside it, the bell with a dot), US2 the longest announcement | UP1 the same drawer over the servers table (SP1); the limit and the empty centre as in simple | UM1 announcements (the home SM1 under the «Notifications» right drawer with ×, 390×844, body 358 with side padding 16, scrolling as one body), UM2 the longest announcement, UM4 empty, UM3 the settings home started at the ANNOUNCEMENTS section |

- **K1 phone header:** under the system status bar (iOS 44, `surface`, drawn by the device's geometry) the top-bar
  56: Logo Text at the left, padding 4 / 16; at the right three F1 ghost icon-btns — `add`, `qr_scan` (opens the
  «Scan QR code» sheet, F20, AM8) and `notifications` — 32 with a 16 icon and a 48 hit area, so 16 apart: the
  areas meet without overlapping. Icons 24 belong to navigation only. No window buttons on the phone.
- **K1 bell:** `notifications` is an F1 ghost icon-btn in both headers and opens the notification centre (K30).
  With an unread announcement it carries the F8 bell's dot: 8, `accent-pink`, ringed 2 in the header's
  `surface`, at the glyph's top right corner (`HeaderBell`, the `unread` prop of `WinHeader` and
  `MobileHeader`). The bell does not sway (F11) in the app: its window stays open for hours, and a looping
  motion in the header would pull the eye off the screen for as long. Under a dialog the bell is disabled
  with the header's other app buttons.
- **K30 centre:** opened by the header's bell: the F12 right drawer «Notifications» with × on every shell,
  filling the available area's height, width min(536, available width). In the 390×844 phone frames UM1, UM2 and UM4 it fills
  the screen's width, including when empty; wider viewports retain the 536 maximum. System back and a tap on the available scrim
  also close it. There are no other ways in. The body — F8 inbox cards one under another, 12 apart, newest
  first; a card takes the container's whole column: 358 on a 390 phone, 504 on desktop, side padding 16;
  the column narrows on smaller screens. Empty — one line «No notifications» (body `muted-fg`), no illustration; the
  bell has no dot. Unread — `surface2` fill, `border` ring and an `accent-pink` dot 8 in a 12 ring, as in
  F8: when the centre opens the dots pulse twice (F11: the ring scales 1 → 1.6 and fades .5 → .15 over 0.9s),
  then stand; with reduced motion there is no pulse. Read — `surface` and a `surface3` ring, the dot's slot
  kept. The centre reads everything it showed, on the device itself, with no delay: the dots on the cards
  and on the bell go out when the centre closes (F10) — while it is open, what is new can be seen. While
  anything is unread the header's bell carries a dot (K1).
- **K30 card (`InboxCard`, `AnnouncementCard`):** one card per provider; the title is the provider's name, as in
  the K10 list, on one line with an ellipsis (F7) — it also marks the text as the provider's, the app has no
  messages of its own in the centre. The body is the announcement's text, the footer the time that text
  arrived (code-s `muted-fg`: relative up to 7 days, then a date). No action (cta). The replica: radius 12,
  padding 12, gap 8; the head — the title in label 14/20, then the 16 dot slot and the ×, a `dense` ghost
  icon-btn 24 with a 12 glyph in `muted-fg` as the app toast's, 8 apart on one centre line; the body in
  body 14/20 `strong-muted` wraps in full, never cut or scrolled inside, a `surface3` line under it; the
  footer keeps the compact button's line with or without an action. The text is plain, with no markup and
  no line breaks of its own. A link is live only where it points at the subscription's host, its
  support-url or its profile-web-page-url: the body's own size, `accent-blue`, underlined 1px at offset 3,
  as the F1 link, a tap opens the browser; any other link is plain body text. A new subscription answer
  replaces the text: a changed text is unread again and goes to the top, the same one stays as it was. ×
  removes the card until the next, different text. A deleted subscription takes its card away.
- **K30 budget — 300 characters:** an announcement longer than 300 characters is cut when the subscription is
  read. The card wraps its text in full within the available width: Cyrillic and Latin at 300 characters
  take 7 lines in the phone's 334 and 5 in desktop's 480. CJK is wider: 300 Chinese characters take 14 phone
  lines. When the cards do not fit vertically, the drawer's whole body scrolls; cards never scroll
  internally. A provider's text is shown in its own language, so Russian stands beside English.
- **K30 switches in Settings:** the section «Announcements» (`settings.announcementsSection`; the drawer
  that holds the cards keeps its title «Notifications»): a row for each provider with a subscription — the
  provider's name and an F3 toggler, on by default; My own servers are not there, they have no announcements.
  No subscriptions, no section. Desktop: under General's block, 24 below, an overline and one F19 block of 40 rows
  (`SettingsGroup`, `SettingsGroupRow` `density` `desktop`), the toggler at the row's right padding. Phone: an F19 block right after INTERFACE, rows
  48; a tap anywhere on the row toggles. A provider switched off disappears from the centre and does not
  light the bell's dot; switched on again, its current announcement returns as it was, read or unread.

**Flow H — Wi-Fi hotspot.** Windows only (B-0486; the strings are drafts). Windows shares the tunnel through its
own Mobile Hotspot, which runs while its switch is on, whatever the tunnel does: a server change drops the tunnel for a
moment and the Wi-Fi stays (the person, 2026-11-16). While the tunnel is up a client's traffic goes through it and the
user's routing; while it is down the «Block connections without VPN» switch on the screen decides: no internet, or out
directly. The switch is the last
row of the mode's block in Settings › Connection (K15, flow N step 73); while it is on, the rail carries the hotspot's
item (`wifi_tethering`, K2) before Settings, and its screen (K37) is a settings page in the 640 column: the hotspot's
block (the state row with its action, the network as one F19 facts row, the «Block connections without VPN» switch),
then DEVICES. The values
change in the «Wi-Fi network» drawer and the code that joins the network is in the «Share Wi-Fi» drawer, both over the
same screen. Windows cannot disconnect a device: the block is the app's own, a blocked device's traffic is dropped, it
stays in the list, and the list is kept. Frames: simple HS1–HS7 (744 × 730, a rail of three — home, hotspot, settings —
and the status bar below), advanced HP1 and HP2 (1180 × 730, a rail of four, no status bar). Cards: K37, the switch row
in K15, the rail item in K2.

| step | name | frames |
|---|---|---|
| 1 | Running, devices on the network | HS1, HP1 |
| 2 | Running, nobody | HS2 |
| 3 | Running, the VPN off | HS3 |
| 4 | Starting | HS4 |
| 5 | Did not start | HS5 |
| 6 | Unavailable | NS12, NS15, NP35, NP36 (flow N) |
| 7 | Network: panel | HS6, HP2 |
| 8 | Share Wi-Fi | HS7 |

Step rules:

1. **Running, devices on the network.** The switch is on (NS14), the VPN connected — the tunnel is up. The hotspot's block:
   the state row «Wi-Fi hotspot» with «Running» as its second line in `accent-green-fg` and, at its end, the F1 secondary
   «Share Wi-Fi» (`qr_code`); under it the network as one F19 facts row — Network name, Password («********»)
   and Band (Auto, 2.4 GHz, 5 GHz — only the bands the adapter has; with one band there is no Band line), a line per fact, one ›
   at the right, no fields on the screen; the third row is the switch «Block connections without VPN», on. 24 under it DEVICES, «3 of 8» at the end of the overline (Windows allows 8, a blocked
   device on the network holds a place), the devices in one F19 block: the host name in row-title («Unnamed device» when
   the lease gives none), the address and the MAC in code-s as the second line, the F1 secondary compact «Block» at the
   row's end; a blocked one stands last, «Blocked» in place of the address and «Unblock». The row itself does nothing
   and takes no hover; the button does. HS1 has «Block» of PS5-0A3C under the pointer; HP1 has 5 GHz and the network
   row under the pointer.
2. **Running, nobody.** Under DEVICES one line «No devices connected» (body, `muted-fg`), no block and no count (HS2).
   «Share Wi-Fi» stays, so that somebody can join.
3. **Running, the VPN off.** The hotspot runs while its switch is on, whatever the tunnel does. With no tunnel the state
   line says what the devices get, in the words of a warning (`warning-fg`): «Running without internet» — the switch
   «Block connections without VPN» is on (the default), the Wi-Fi is there and the internet is not; «Running without VPN» —
   it is off, the devices go out directly. «Share Wi-Fi» stays: the network is on the air. The devices are on the
   network and in the list with a count (HS3 — the block is on); the simple status bar reads not connected. In Proxy and
   System proxy there is never a tunnel, and this is the same state.
4. **Starting.** The switch has just been turned on and Windows is raising the hotspot: «Starting…» in `warning-fg`,
   «Share Wi-Fi» at 0.4
   in its place so the row does not change when the network comes up (HS4). The same after Save in the network panel of
   a running hotspot: Windows restarts it and the devices join again. There is no DEVICES section while it does not
   run and nothing is blocked.
5. **Did not start.** «Couldn't start: Wi-Fi is off» in `danger-fg` and the F1 secondary «Retry», 32 high, at the
   row's end in place of «Share Wi-Fi» (HS5). The reason is Windows' tethering status in a few words («Wi-Fi is off»,
   «Wi-Fi adapter is busy», «No Wi-Fi adapter») or the message Windows gives with it. Retry starts it again, and so does
   the next VPN connection. The rail item stays: the switch is on.
6. **Unavailable.** Where Windows gives no hotspot it cannot be turned on: the toggler in Connection is 0.4 and off, the
   reason as the second line (K15). In Proxy and System proxy the switch is available: there is no tunnel there, and
   the block without VPN on the hotspot's screen applies (NS12, NP35). No rail item.
7. **Network: panel.** The network's facts row opens the F12 drawer «Wi-Fi network» over the same screen,
   built as the Proxy panel (NS13): one F19 block — Network name (F2 app-input with its message line, up to 32 bytes),
   Password (F2 field in code, show, reset, copy), Band (K14 segments); the focus is in Network name. The footer is the F1 secondary «Save»: Windows restarts a running hotspot on every write, so everything is written
   at once, one restart. HS6 — the name changed, Save enabled. HP2 — the password corrected to shorter than 8: «At least 8 characters», Save 0.4. ×, Esc and the scrim close it without applying.
8. **Share Wi-Fi.** «Share Wi-Fi» opens the F12 drawer «Share Wi-Fi» over the same screen (×, Esc, scrim; no footer):
   the K29 code, 240, centred, carrying `WIFI:T:WPA;S:<name>;P:<password>;;` — a phone's camera joins the network by
   it; 24 under it one F19 block — Network name (body) and Password whole (code 14/20, typed with a remote), each with
   copy; the button itself confirms the copy, no toast. HS7 — the password just copied.

**Flow T — Android TV.** Cards K32–K35 in `design/cross-platform/kit-tv.jsx`; frames `TV1`–`TV72` in
`screens-tv-shell.jsx`, `screens-tv-select.jsx`, `screens-tv-add.jsx` and `screens-tv-settings.jsx`; the step
rules and every frame's label are `design/cross-platform/flow-T.js`. TV is a v1 target (B-0469). Everything is
drawn on a 960 × 540 dp canvas (1920 × 1080 at xhdpi; the person's stick is 1280 × 720 at 213 dpi), inside a
safe area of 48 dp at the sides and 27 dp above and below, from the app's own components: the stage is the
desktop's scope of the tokens at ×1.25, with no pointer and no touch. On every screen there is one focus,
visible, never lost; Back goes one level up and on Home asks; every screen below a page shows in its band the
back button with the name of the page it leads to. The D-pad order is written over every frame (the label of
each TV frame ends with it). Where a choice between real options was made, the chosen and the rejected are
named in the rules of K32–K35.

| row | frames | cards |
|---|---|---|
| shell and Home | TV1–TV7 | K32, K33 |
| provider and server on Home | TV8–TV17, TV34, TV35 (ten subscriptions and more), TV59 (a long name under the D-pad) | K33, K32 |
| options and delete | TV50–TV58 | K33 |
| a subscription's details | TV63–TV65 | K33 |
| link with a device and adding a config | TV18–TV22, TV49, TV29, TV30, TV33, TV69–TV72 (no network, a device being served) | K34 (the back band: K32) |
| Settings, diagnostics and Info | TV23–TV28, TV31, TV32, TV36–TV39, TV44–TV48 (the typing overlay, TV45–TV48), TV60–TV62, TV67, TV68 (split tunnelling), TV66 (TLS fingerprint) | K35 (the back band: K32; the overlay: K34) |

- **K32 scale and grid:** a TV has no pointer and no touch, so the stage is the desktop scope of the
  tokens (`--control` 32, list row 48, F19 row 40) times 1.25 (`TV_SCALE`): body 14 reads as 17.5 dp, a 48
  row is 60 dp. No new size: the cards' components stand on the screen as they are. Everything to be seen
  stands in the safe area; beyond it only a scrim and the cut tile of the shelf, which runs to the screen's
  edge as a streaming app's row does. Every page is one grid: the lead column, 244, at the left and the
  main column at the right, 24 between them. The lead holds, from the top, the logo and under it the
  navigation, both centred on the column's axis (the mascot's), then what is the page's own: the mascot on
  Home, the sections in Settings, the Logs and Routing Inspector rows in Info. Main starts at the top of the
  safe area: the shelf, the section's rows, the connection card. The navigation stands in one place on every
  page; ← from main always lands in the lead. Not drawn, for the build: Flutter on a TV takes the system's
  `devicePixelRatio` (2.0 at 1080p, 1.33 on a stick), `TV_SCALE` is a logical enlargement over it.
- **K32 focus:** one on screen, never lost: after any action it is on a live element of the same screen
  (a closed screen — on the element that opened it). The ring is the F1 ring (the `focus` token, `strong-muted` in every theme, 2 clear of
  the element) `--focus-width` = 3 thick, 3.75 dp, always outside: between the ring and the text lie the 2
  gap and the row's or tile's own padding, 12. A row or tile in focus also lifts its fill one step
  (`surface2`), so focus reads twice. The ring is `strong-muted`, neutral, not `accent-blue-fg` (decided with the person after a
  review on the stick, 2026-11-16): with the VPN off the blue ring lay round the visor's blue frame (`brand-blue`) and the
  focus did not read — the first thing seen on opening the TV app. The neutral ring stands off all four visor frames,
  the blue fill of the active navigation item, a filled segment and primary, in dark and light. `strong-muted`, not `fg` — the person, 2026-11-17: the ring is a tone lighter than the text of a row or tile and does not argue with it, and on the focused row's `surface2` and an open tile's `surface3` it is at least 8:1 in every theme; at the visor the `bg` band holds it (below). Rejected: a blue ring with a `bg` gap (visible, but blue on blue stays one patch from
  three metres); a ring in the colour of the current state's frame (each state its own focus, and green and pink
  already mean «connected» and «error»). The mascot: the ring follows the visor's shape (F4 focus) and stands in F4's `bg` band, 2 inside and 2 outside (2.5 dp), so it reads on the dark theme's connected dog, whose live art is `fg` (TV4) and stays `fg`: it is the sign of «connected» on every screen, not only under focus; the visor
  is the button. A remote has no hover, so the mascot's focus on the TV takes F4's hover with the ring: the
  frame cycles `brand-blue` → gold → pink → green over 3s while the focus stands on it, and the label gives a glitch
  shadow, 0.3s, as the focus arrives. The cycle is the only motion on Home at rest, so the eye finds the focus at
  once, even when the ring is small for the room. Rejected: the label's glitch on a loop (a twitching word on a screen
  watched for long); a ring thicker than 3 (the visor's ring is already 3.75 dp, thicker it argues with the
  frame). On the tablet (K36) there is no focus; with a keyboard, the ring alone. The navigation: the ring round the item, and the item in focus names itself (F5 focus).
  A button and an icon-btn: the F1 ring as it is. Lists keep 8 between rows and every scrolling block is
  inset by 6 (`FOCUS_ROOM`), so the ring (2 + 3) is never cut. Rejected: a ring on the row's edge from
  inside (it presses on the text); a 1.05 scale on focus as in Leanback (rows of different widths «breathe»).
- **K32 navigation:** the F5 pill in the lead column, centred under the logo and over the mascot, so the
  logo, the navigation and the mascot stand on one axis. Main gives nothing to the navigation: the shelf
  starts at the top, and on Home at rest (TV1, TV4, TV8) Auto and two servers show whole under the head. In
  the lead the pill names one item (F5 `labelFollowsFocus`): at rest the active one; while the D-pad is in
  the pill, the one in focus, with the ring, and the active one keeps the blue fill and the glyph. So the
  pill is no wider than one label: 164 + the label, the longest «Настройки» about 230; lead 244 (was 200),
  main about 423; two labels at once would give about 280. The pill is lower than the visor: F5 `compact`
  — 40 (50 dp), padding 4, item 32, icon 20, label label-s (15 dp); the mascot's visor at D 140 is 59 (74
  dp). The height the pill gave back went to the mascot: D 140 (was 128). Rejected: a 44 pill with padding 6
  (the item's ring still lies on its edge, and it is taller); an item 28 with an icon 16 (small from three
  metres). D-pad: from the mascot ↑ to the pill (the active item), ↓ from the pill to the mascot; ←→ along the
  items; → from the last item to the shelf (the open tile); ↑ from the shelf to the pill; ← from the first
  tile to the mascot. On Settings and Info ↑ from the first section or lead row and from the first main row
  to the pill. OK or ↓ — to the page. Rejected: a smaller pill in the old place over main (a 40 pill frees
  16, a server row needs 56: the extra row does not fit, and the logo still is not on the mascot's axis);
  a rail that expands into labels, Leanback's side menu (an extra panel and a scrim for three items); three
  buttons without labels (a glyph without a word does not read from three metres).
- **K32 leaving a screen:** the back button in the screen's band. The pages (Home, Info, Settings) are the
  navigation's tabs; everything that opens from them (the ways to add, the link, Logs, Inspector, the
  language and DNS choice, the diagnostics steps) is a screen, and its band keeps the page's places: where
  the page has the logo — the back button, an F1 secondary with `arrow_back` and the name of the page Back
  leads to («Info», «Settings», «Home»), at the lead's left edge; at the start of main — the screen's
  title in display; at the right — the screen's actions (Send, Stop). Going down a level the band changes
  what it says, not where: «where am I» is the title, «how up» the word on the button. The band does not
  leave with the list. The remote: a screen opens with focus on the content, not on the back button; ↑ from
  the top of the content goes to the back button, → along the actions. OK on it is the remote's Back (and
  asks «Stop adding?» or «Discard the report?» the same). The link screens have no Cancel of their own:
  its place is the back button, and when nothing is left to choose the focus stands on it (TV19, TV29,
  TV30). The name is a short page name that fits the lead's 244, about 20 Cyrillic characters: the
  copywriter gives a short form («Добавление» for «Добавить конфигурацию»). Rejected: breadcrumbs with
  focus on each (a TV is three deep at most, each crumb is an extra D-pad stop, and «Settings › About ›
  Diagnostics» does not fit in German); the F5 navigation kept on screens (it answers «which tab», not «how
  up»: on Logs Info would be active, the exit would read as a tab change, and 56 of height would go from
  the list); a lone `arrow_back` icon-btn without a word; a «Back» hint at the screen's foot (it does not
  take focus and speaks of a key the person has not found).
- **K32 Back and the remote:** Back is one level up, always. On Home the chain is one: from the list, the
  countries column and the head — to the shelf (the strip unfolds, focus on the open tile, the list from
  its start, TV8); from the shelf — to the mascot; from the mascot — the dialog. The navigation is not in
  the chain: it chooses a page, not a level of Home; Back from it goes to the mascot. In Settings and Info:
  from main to the section or lead row, from there to the navigation, from it Home on the mascot; from a
  screen to where it was opened, with focus on what opened it; the band's back button does the same. From
  the mascot on Home Back opens F13 «Exit Glitch VPN?»: Cancel (the default focus) and Exit, body «The VPN
  stays on.» when the tunnel is up. A second Back in a row is Cancel (TV7). OK is the main action.
  Play/Pause is Ping all of the open tile; CH+ and CH− (⏩ ⏪) are the next and previous country. What is done to a
  row often stands in it as buttons (★, ping); the rest, which the phone does to its own server and to a provider,
  is in the menu that a long OK on the row or tile opens, and the remote's Menu key where it has one (K33,
  «Options and delete»). There is no visible ⋮ on the TV. The D-pad order is written over every frame.
- **K32 a long name (the person's review, 2026-11-19; TV59):** a name that a row or a tile cuts with an ellipsis
  runs while the D-pad stands on it: 1 s after the focus arrives the text moves left at the speed of Android's
  TextView marquee (30 dp/s) to its end, stands there 1.5 s, returns to the start in 300 ms on the shared curve,
  waits 1 s and runs again, until the focus has left. When the focus leaves, the name stands at the start with its
  ellipsis. While the name runs there is no ellipsis: the hidden edge fades into the fill under it over 12, on the
  side where the text is hidden. A name that fits, and rows not in focus, do not move: they have the ellipsis.
  Where: the name of a server in its row, a tile's name on the shelf, the open tile's head. The head writes the
  name in two lines and cuts only after the second; then its second line runs — the rest of the name in one line —
  while the D-pad is on the head (Update, Ping all) and the first line stands. One name runs on the screen: the one
  the D-pad is on — a focused tile runs, the head under it stands. The strip of names (`TvShelfStrip`) does not run:
  it has no focus. With the system animations off (Remove animations, duration scale 0) nothing runs: the
  ellipsis, as at rest. The dashed line with an arrow under a name in the frame is the page's marker, not the TV's.
  Rejected: a run at once with the focus (the D-pad passes over rows, and each would twitch on the way); a run
  there and back at the same speed (text moving backwards cannot be read, and there is twice the motion); a loop
  with a gap, as TextView's (the start and the end of the name are on screen together, it reads as two names); a
  return by a jump (the eye loses the start); wrapping the name in focus (the row grows and moves the list under the
  D-pad); a run of all the cut names in view (a screen of marquees).
- **K33 Home is one page:** at the left the hero: the logo and the navigation (K32), the mascot at D 140 and
  under it what it will connect or has connected: the status (K9's words, the timer in green when
  connected), the server's name in headline with its flag, the provider (`vpn_lock` 12 before it if the
  server chose Auto, as select-server-btn writes it), the traffic. Only the mascot is pressable in the hero;
  there is no «Change» button: the choice is on the right, on the same page. At the right from the top of
  the safe area the shelf of tiles and under it the open tile: its head and its servers — at rest Auto and
  two servers, whole; no empty half, the list is always on the right. Focus at opening is on the mascot; ↓
  from the mascot goes to the server in force (the selected row of the open tile), → to the shelf. With no
  servers the one button «Add configuration» (the mascot is not focusable). Rejected: a separate choice
  screen (an extra click and Back); a bento of tiles of different sizes (providers have no pictures, a big
  tile adds nothing to name and ping); tiles for servers (★ and ping in a tile are harder to reach by D-pad
  than in a row, and 300 servers as tiles is two-dimensional scrolling).
- **K33 tiles:** the shelf is the providers as the categories of a channel app: Auto across all providers,
  Favourites, the providers by last use, and a «+» at the end (Add configuration, K34). A tile is 140 × 72, a
  card: fill `surface`, radius 12; the name in row-title, under it K10's meta in K4's colour and the best ping
  at the right. The shelf runs off the screen's edge into a fade: the cut tile shows there is more; under the
  shelf a thumb (see below). The tile the D-pad stands on opens its servers below at once, with no OK: the
  shelf is the list's tabs. ←→ along the shelf, ↓ into the list (to the row in force, else the first), OK =
  ↓. Tile states: rest `surface`; focus `surface2` and the ring; open (focus went into its list) `surface3`;
  the provider of the choice in force — a `check` 16 at the end of its name. Auto across all providers
  opens one row Auto and under it the row «N servers left out» (K10, OK expands it). Favourites is a flat
  list of the favourites of all providers, the provider as the second line, with no countries column; its Auto,
  «Least ping across Favourites», is pinned under the head as a provider's is (TV14, TB4), then the favourites. An empty Favourites is one line «No favourites» in body `muted-fg`, no
  illustration.
- **K33 many subscriptions (TV34, TV35):** chosen: one shelf of full-size tiles, however many there are.
  Beyond the key line — one and a half tiles from the left edge — the focus stands still and the row moves
  under it: the eye does not chase the ring, a cut tile shows on both sides of the focus, and at the ends the
  row stops and the focus reaches the edge. At the right the tiles run past the safe area to the screen's
  edge; at the left the cut tile goes into the fade. Under the shelf a thumb: the F2 thin side thumb, 4,
  `divider`, on a `surface2` track the width of the column — the shelf's length and the view's place at
  once, with no words to read or translate; drawn only when the shelf is longer than the column. Order by
  last use keeps the needed ones in front (the provider of the choice in force is the third tile, a long
  unused one at the end). Holding → runs the row by the remote's auto-repeat, and the servers under the
  shelf wait until the D-pad has stood 300 ms: a tile passed over opens and loads nothing. The row
  remembers its place: if focus left for the list or the mascot, the shelf stands where it was (TV17). A long
  name: one line with an ellipsis on the tile (F7), and it runs while the D-pad is on it (K32, «A long name»); whole in the head under the shelf, up to two lines (about
  26 characters a line beside the buttons) like a container's title; an ellipsis only after the second line
  (TV35). Rejected: a second row of tiles (the list loses 84 of height, ↓ from the first row lands in the
  second, not the servers); small tiles with only a name (K10's meta, «traffic ended» and the term, which
  tell tiles apart, is lost, and 4 visible instead of 3 at ten subscriptions solves nothing); a «More» tile
  (a rare provider hides behind a screen and Back, while the order by use keeps frequent ones in front); a counter «4 of 10» (words and digits to read and translate; the
  thumb says it at once).
- **K33 head, row, favourite and ping:** the open tile's head is two lines. First: the name in title and
  at the right «Update» and «Ping all», F1 secondary with labels. Second: the subscription in one line, the
  facts as slots 24 apart with no separators: K4's bar with figures, «Expires: …», «Updated at …»; it does
  not wrap, what does not fit goes from the end. For Auto it is «Update all», for Favourites only «Ping
  all». The server row is a K11 row, 48: the flag, the name over K8's protocol, the ping and two F1 ghost
  icon-btns — ★ favourite and `pulse` ping of this server (B-0471, B-0472). At rest their slots are empty,
  only a favourite has a filled ★ in `fg`; the row under the D-pad shows both buttons in `fg`. The ★ glyph
  is the state: not a favourite — the outline `star_outline`, a favourite — the filled `star`; colour does
  not carry it. → from the row goes to ★, another → to ping; OK on the row selects the server (with the
  tunnel up it reconnects), OK on ★ — into favourites and back at once, no toast; OK on ping — a loader in the
  button, the number in the ping slot is refreshed. Outline versus fill, not colour: from three metres «the
  same star in `muted-fg`» cannot be told from an inactive button, and outline against fill reads without
  colour (the person's decision; the glyph `star_outline` stands in the font beside `star`).
- **K33 a long list, chosen and connected:** a subscription of hundreds of servers is split by country;
  countries and servers by best ping. At the left of the servers the countries column: a flag and a name
  (readable from a sofa; ISO codes are not). ↑↓ along the column turn the list to the country at once, →
  enters the country on its first server, ← from the list goes to the country in view. The country in view
  is `surface3`, its name `fg`, the others `strong-muted`. In the list a country has a quiet head
  (overline and a number) that takes no focus; the head of the country in view holds at the top of the list
  while its rows move under it. CH± is the next country. A provider in one country has no column.
  **Auto of the provider** (the person's review): the Auto row is pinned under the head across the whole
  width, over the countries column and the servers, and does not scroll with the list; its caption names
  the pool, «Least ping across Glitch VPN», as in K11. Whatever country is in view, the provider's Auto is
  the first row under the head, and the choice in force (Auto) is visible deep in the list. D-pad: ↓ from the
  head — Auto; ↓ from Auto — the row of the list in view; ↑ from the first country of the column and from the
  first row of the list — Auto; ↑ from Auto — the head. There is no Auto per country: the model has no such
  pool (K10–K12 hold one Auto per provider), a country's best server is its first row anyway (the list is by
  ping), and an Auto in every country is an extra D-pad stop and a pool per country in the core. Rejected:
  Auto as the first row of the list (at the top it stands next to the first country and reads as its Auto,
  and with a country in view it goes up and vanishes); Auto as the column's first item «all countries» (the
  column scrolls and Auto selects — one column would do two things, and a folded column would show one more
  glyph without a name); Auto only over the servers' column (it again stands beside the first country).
  **The column folds** (the person's review): while the D-pad is in the servers (a row, its ★ or ping) the
  countries column folds to flags: 40 instead of 148, and the server rows take the width given (names and
  protocol are not cut). The flags stay where they are, the names fade: the width 200 ms on the shared
  curve, the names opacity 100 ms; with reduced motion the width jumps and the names crossfade 150 ms. To
  tell which flag is which country: the country in view stays under `surface3` and at the top of the list
  its head («NETHERLANDS 38») — the flag and the name stand side by side; to reach another flag, ← first —
  the column unfolds with the ring on the country in view (TV12). The column is unfolded all the rest of the
  time: D-pad in the column, on the head, on Auto, on the shelf, on the mascot (TV8, TV12, TV15, TV16).
  Rejected: the column disappearing entirely (deep in the list you cannot see where you are or that there is
  somewhere to go back to); ISO codes («NL») in the folded column (unreadable from the sofa); an unfolded
  column over the rows, as Leanback's side menu (it would cover the flags and names of the servers exactly
  when ↑↓ over countries scrolls the list and the eye is on it). The tablet (K36) does not fold: a finger
  has no focus, and a column that narrows under scrolling would take countries from under the next tap; the
  provider's pinned Auto is the tablet's too (TB3). **Ping all** (and Play/Pause) measures every server of
  the tile: a loader in the button, a loader in the ping slot of those not yet measured. The list is not
  re-sorted during or after: the row under focus does not move. **Update** — a loader in the button,
  «Updating…» in the head's second line; an error is a permanent F5 warning under the head (a toast without an action has nothing to press, and
  would go while the person looks for it; a toast with an action on a TV takes the focus and stays until OK or Back, K35, TV44), focus stays on Update. An empty provider is K3's empty state with no
  button of its own: Update is already in the head and holds the focus. **Where am I in a long list.**
  Chosen: the shelf does not disappear, it folds into a strip of names (`TvShelfStrip`): 32, a tab is the
  tile's name (Auto and Favourites their glyph), the open one `surface3` and `fg`, the others `surface` and
  `strong-muted`; the strip runs to the screen's edge into a fade as the shelf does. Deep in the list it
  shows which tile is open and among which, and that there is somewhere to go back to above. The strip has no
  focus of its own: ↑ from the head lands on it and it unfolds into the shelf with the ring on the open
  tile (TV8); Back from anywhere in the list does the same. The price is one row deep in the list: under the
  strip the pinned Auto and three servers instead of four; at rest (the shelf unfolded) nothing changes
  (TV9, TV12, TV14, TV15, TV16). Rejected: a compact sticky head with «‹ Glitch VPN» that takes focus (the
  head already stands over the list with the whole name, and a «to the shelf» button is an extra D-pad stop
  between the list and the shelf and says only «up», not «among what»); a shelf that goes away entirely, as
  it was (deep in the list the person does not see where they came from, and reads the state of Home as a
  separate screen with no exit); a full-height shelf always (52 more of height, one more row, and deep in
  the list too); a hint «↑ Providers» at the bottom (it takes no focus and speaks of a remote key). **Three
  marks:** the ring is focus; `surface3` is the choice that will run (as a selected row everywhere; `check`
  only on its provider's tile); a green dot and «Connected» in the second line's place is the node the tunnel
  runs through (its protocol is in Info). Under Auto chosen and Amsterdam 1 connected, both are visible.
- **K33 options and delete (the person's review, 2026-11-19: «a server cannot be deleted on the TV»; a second round the
  same day; TV50–TV58):** the way in is a long OK. On a server of the user's own — a long OK on the row, and
  the remote's Menu key where it has one — opens the F18 menu at the row, as a long press does on the phone: under
  it, right edge on its buttons, and where the screen ends sooner, above it (TV50, TV51). The row stays lifted
  (`surface2`, its buttons showing) with no ring: the ring has gone into the menu. On a provider, a long OK on its
  tile opens the menu under the tile, left edge on it, over the head and the list (TV55); the tile is lifted the
  same way, with no ring. ↑↓ along the items, the item under the D-pad is `surface3` with the ring, OK chooses, Back
  closes and the ring returns to the row or tile. There is no visible ⋮ on the TV: not in a row, not at Auto, not in
  the head of the open tile. On a provider's server, at Auto, and on the Auto, Favourites, My own servers and «+»
  tiles a long OK opens nothing: a row is worked by its buttons, and a group is neither deleted nor renamed. The
  tablet (K36) keeps its ⋮ in the head: a finger has no focus that would replace it.
- **K33 what the menu holds:** an own server — Rename (the K34 typing overlay with the name), Share (a screen
  under Home: K29's code for a phone's camera and the whole link, with no Copy and no Share, which a TV has nowhere
  to put; the focus on the back button, TV58), Delete. A provider — Details (the subscription's details as a screen
  under Home, TV63–TV65, below) and Delete. A subscription is not renamed: its name is the provider's (B-0204).
  Account and Support do not carry over: they open a browser, and a TV has none. Delete is last, `danger-fg`.
  «Add to favourites» and «Check ping» in words, as in the phone's menu, are not repeated: their buttons stand
  in the same row.
- **K33 deleting:** Delete opens F13 in the app's words: «Delete server?» with the name in scope (TV52);
  «Delete provider?», «Its servers and routing group are deleted too.» and the name (TV56). The focus is on Cancel,
  as in TV7; Cancel and Back close the dialog, the ring returns to the row or tile. Delete deletes at once with no
  toast, a server as a provider: the confirmation with Cancel in focus is already there, and a toast with Undo on a TV
  would take the focus and cost one more Back after every delete (the person, 2026-11-19). Note the phone differs:
  there F13 is followed by the toast «Server deleted» with Undo (SM23, K11).
- **K33 where the focus lands:** at once, as the dialog closes. After a server — on the row that took its place,
  that is the next one (TV53); the last in the list deleted — on the row above it; the last in its country — on the
  first row of the next country. The last own server deleted — the My own servers tile leaves the shelf, the focus on
  the tile that took its place. After a provider — its tile leaves, the focus on the one that took its place, its
  servers already under the shelf (TV57); the last tile before «+» deleted — on the previous one, not on «+». The
  last configuration gone — the empty Home (K3) with Add configuration in focus (TV54, the same Home as TV6). A
  deleted provider of the choice in force: the choice that can no longer be reached is reset, as on the phone and the
  desktop.
- **K33 rejected for options:** a visible ⋮ in the row of an own server, at Auto and in the head of the open tile
  (the first drawing) — the person: on Android TV a long OK opens options, a platform convention, and ⋮ is one more
  D-pad stop in every row; the provider's menu at the head — the D-pad reaches the head only on Update and Ping all,
  a long OK on them would mean something else, and the tile is the provider; the toast «Server deleted» with Undo
  that held the focus (the first drawing) — the person: the confirmation is enough; Rename of a provider — B-0204;
  a «delete» button third in the row — a destructive action one press from ping, and Rename and Share need an entry
  anyway; an Edit mode of the list with × on rows — an extra state for a rare action; a side panel of options, as in
  Google TV — two or three items are not worth a container, and F18 is the options menu on every shell.
- **K33 a subscription's details (B-0469, 2026-11-23; TV63–TV65):** the way in is Details in a provider tile's menu
  (a long OK, TV55). A screen under Home (K32): «Home» in the band, the title the provider's name, as a licence's text
  is titled with its component (TV41); Back and «Home» return the ring to the tile. The content is AS12's:
  subscription, updates, routing profile, DNS; the same F19 value rows and the same words.
- **K33 details, two columns:** the lead holds what the subscription is, short and always in view: its address under
  the mask and the number of its servers; the D-pad does not go there. Main has what acts first, because a TV screen
  opens with the D-pad at the top: UPDATES — «Update» (an F1 secondary with its word, K32; a loader in the button;
  an error is TV16's warning under the block, the focus stays on the button, TV65) and Interval (K14's segments,
  ←→ choose at once, as on the phone). Under them ROUTING PROFILE and DNS, which are only read; their addresses wrap
  at their tokens and are never cut, so their length is the provider's and does not fit one screen. Therefore each
  of the two blocks is one D-pad stop for reading: the hover fill and the ring outside the block, the column
  scrolls to hold it whole (TV64), OK does nothing — as the licence's block of text (TV41).
- **K33 details, address and fingerprint:** the subscription's address is under the mask, with no show and no copy:
  a TV is a screen across a room and the address is the key to the subscription; there is nowhere to copy to.
  CONNECTION (the provider's TLS fingerprint) does not carry over: on the TV TLS fingerprint is the general setting
  alone, a row in Settings › Connection (K35, TV42, the choice screen TV66), with no choice per provider (the
  person, 2026-11-23); the one chosen for a provider on the phone does not move to the TV.
  Rejected: one column in main in the phone's order (Subscription, Updates, …) — the screen would open with the focus
  mid-page and an empty lead would stand under the back button; everything on one screen with no scroll — five
  sections of value rows at ×1.25 are taller than the safe area already with short addresses, and a long geo-file
  address (a GitHub release) takes two or three lines; every value row its own stop (as About in Android TV's
  settings) — nine presses where two suffice; no stops, scrolling «blind» — the focus on the screen would vanish
  (K32: one focus, always visible); a button to show the address — showing a key on a screen the whole room sees,
  for nothing: there is nowhere on a TV to put it.
- **K34 one link in both directions:** a TV has no keyboard, camera, clipboard or Share target, while the
  phone and the computer with Glitch VPN have all four. The link is one (B-0473): the TV shows a code, the
  other device reads it and connects to the TV over the local network. Then one of two things goes along
  it: a config to the TV («Receive from phone or computer», K7 step 2.2 on the TV) or, from the TV, the
  diagnostics report (About), the logs or the Routing Inspector's connections (the «Send» button, the screen
  «Send to another device»). The code is a QR (K29, 200 → 250 dp, readable across a room) for the phone's
  camera, 8 under it «Scan with your phone's camera» (body `strong-muted`), and below that the address and a
  code of 6 characters for the device that types them, a computer or a phone. The typing device's step is the
  screen's own line at the left:
  «In Glitch VPN on the other device, choose Send to TV and enter the address and code» when receiving (TV19, TV22),
  «…choose Receive from TV and enter the address and code» when sending (TV29, TV33), and under it «Same network
  on both devices». Below the code, how long is left: «Closes in 1:42». There is no Cancel of its own: the back button in the screen's band closes the
  link (K32), as Back does; while nothing is left to choose the focus stands on it. What arrives goes on by
  itself: a config to K7 step 2.2, a send to «Sent to …», focus on the back button. When the time runs out or
  three wrong codes are entered the code goes out: `timer_off` in the QR's place, the reason and «New code»
  in focus; a new code is a new port and code.
- **K34 no network (B-0551; TV69 receiving, TV70 sending — the same on the logs' and the connections' sending
  screens, TV33, TV36):** the TV has no address on its Wi-Fi or Ethernet, so there is nothing to listen on. The
  same card as the dead code's, in the QR's place: `wifi_off` 32, «No network connection» and 4 under it, in
  body `muted-fg`, what to do — «Connect the TV to Wi-Fi or Ethernet»; «New code» in focus tries again (OK opens
  it once a network is there; without one, the same card); ↑ — «Add configuration» (TV69) or «Diagnostics»
  (TV70) in the band; Back — the ways (TV69) or the diagnostics result (TV70). It used to read «Connection
  closed» at once, and the person did not learn the one thing they can fix. The glyph is `wifi_off`. Rejected:
  `lan` (it already means «TV not reached» on the phone, AM28 — two causes under one sign); `public_off` (it
  reads «no internet», and the link needs only the local network); listening by itself when the network
  returns (the listener opens only on the person's action, see security below); a hint with no reason or a
  reason with no hint (the reason says what is wrong, the hint what to do, and on a TV the person does not
  always know where).
- **K34 a device being served (B-0553; TV71 receiving, TV72 sending):** while a phone or a computer that proved
  the code is served, the listener pauses its lifetime, and «Closes in 1:42» used to jump back to «2:00» until
  TV21 or TV30. Instead the QR's square (200) takes a `surface` card, radius 12, in the place of the dead
  code's card: the F1 loader and, 12 under it, «Receiving from <name>» (`deviceLink.receivingFrom`) or «Sending
  to <name>» in body `strong-muted`, centred, balanced, as K38's receiving state on the phone; the name wraps
  and is cut with an ellipsis only after the third line. A peer that sent no name reads «Receiving from another
  device» and «Sending to another device» (RU «Получение с другого устройства», «Отправка на другое
  устройство»; the person, 2026-11-24): in the name's place, in the same line. The line under the QR and the
  address and code stand where they were, at 0.4: the code is spent, the listener takes one connection at a
  time. The countdown's line keeps its height, empty. Nothing in the column moves, and the one live thing on
  the screen is the card. The focus stays on the back button (OK closes the link and drops the transfer);
  when it has arrived the screen goes on by itself — to step 2.2 of K7 (TV21), or to TV30 on sending. Rejected:
  a «Receiving from …» line in the countdown's place (the column already reaches the safe area's foot, and the
  loader and a name in two lines would leave it); the same line on one line (a computer's name,
  «DESKTOP-4F7K2QX», would be cut in half); the QR dimmed under the card (its modules show through the
  text); the phone's or the computer's address under the name, as the TV's in K38 (that end proved the code from
  this very screen, who it is is settled by the code, and the name it calls itself); a frozen countdown (it
  reads as a failure).
- **K34 security (marked for review before code):** the listener opens only while the link screen is in
  view and only on the person's action: a random port on the address of the TV's Wi-Fi or Ethernet (not
  0.0.0.0 and not the tunnel's interface: its 10.0.0.2 is private too), 2 minutes. Connections are accepted
  one at a time, about 10 s for the handshake. Nothing listens in the background. No first-party address,
  cloud or relay; no mDNS announcement (rejected: it tells the whole network that a VPN client stands on
  the TV). One CPace (X25519) handshake, for the QR and for a typed code alike. The QR carries a `glitchvpn://link/…` link — the
  direction, the address, the port and the same 6-character code
  (`glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X`), with no separate key; the phone's camera opens it
  in the app, and the path `link/` tells it from a config's link. The code can be brute-forced only online:
  three wrong attempts close the listener. The code lives in memory until closing and is written nowhere.
  The link lives in the app, not in the core. The direction (a config here or a report from here) is part
  of the handshake, so the link has no commands. The length is checked by its prefix before the body is
  read, against the app's single ceiling for data. An incoming config goes through the same parsers as a
  paste, and the person sees it on the TV (K7 step 2.2) before anything is saved. What goes out is already
  cleaned: the K28 diagnostics report (no keys, UUIDs, subscription address, HWID), the logs and
  connections after RecordRedactor and «Hide app names» (K31). Nothing goes on from the other end without
  the person's action.
- **K34 what the phone and the computer need (drawn: K38):** the phone: «Send to TV» in adding a
  config (the address and the code, or the «Scan QR code» sheet, F20, which reads the TV's code; then a choice: a
  subscription or an own server, which goes) and «Receive from TV» (the same; a received report goes to K28's
  Save / Share container, logs to the K31 preview). The computer: the same two actions, with address and code
  fields (F2) and no camera, because a TV cannot read a computer's code. Both sides show which device they are
  linked with and do nothing without confirmation: what the phone received is saved or sent only by Save or
  Share. Drawn in K38 (B-0473): Send to TV is a step deeper than adding a config, AS21–AS26, AP16, AM24–AM26,
  AM29, AM31, AM34 (the scanner's AM27, AM28, AM33); Receive from TV is in Settings › About, DS6–DS8, DP4,
  DM6–DM9, DM11.
- **K34 ways to add a config:** TV18 opens from the «+» tile at the end of the shelf and the one button of
  the empty Home. F19 rows without descriptions, the label names the way itself: Receive from phone or
  computer (first, the fastest; the same words are the title of the link screens TV19, TV22), Import from
  file (the system file picker: storage or USB, a .txt with a link, .json, .conf, YAML; no network), Type a
  link (the typing overlay over TV18 with the F2 field «Config or subscription link» across the safe area's width,
  multi-line, and the system keyboard: TV20). A file that did not read is the second line of Import from file in `danger-fg` (TV49).
  The instruction on the link screen: under the QR «Scan with your phone's camera»; at the left the typing
  device's step «In Glitch VPN on the other device, choose Send to TV and enter the address and code» (when
  sending from the TV, «…choose Receive from TV and enter the address and code»; a phone types the address and
  the code too, so the line does not say «on a computer») and under it «Same network on both devices»; a
  dead code reads «Code expired». Rejected: the typing device's step under the address and the code — in the column of
  232 it stands in four lines and pushes «Closes in» below the safe area; both steps at the left with no line
  under the QR — the camera and the QR are then far from the words about them. Rejected: a page over http from the TV for the phone's
  browser (no WebCrypto outside a secure context, the key would travel in the open); a cloud queue and a
  «code on a page» (a first-party endpoint); voice input (Google's service recognises the speech).
- **K34 the typing overlay (the person, 2026-11-19; TV45–TV48, TV20):** a text field on the TV is typed in an
  overlay, not in its row: OK on a field's row dims the screen with the `overlay` scrim (as under F13) and stands
  the field with its label over the system keyboard (`TvSystemKeyboard`, the lower half: the system draws it, not the
  app). So wherever a TV has input: the check address in diagnostics (TV45, TV48), an own DNS server (TV46, TV47), a
  link or a config in adding (TV20), and the name in Rename (K33).
- **K34 the overlay's panel:** F13's card — `surface`, a `border` ring, radius 16, padding 24, no shadow. Width 560
  (700 dp): an address of up to about 55 characters of code 14 stands on one line. A link and a config (TV20) take
  the safe area's width, 691 (864 dp), about 70 characters a line: it is the longest thing typed on a TV, and the
  wider the line the fewer lines over the keyboard. The title is the field's label in the title role («Check
  addresses», «DNS server», «Config or subscription link»); 12 under it the F2 config field in focus (the `fg` ring
  and K32's focus ring, the caret) with its own message line: for DNS it is K19's formats line. The panel stands on
  the keyboard: its bottom 16 above the keyboard's top, and it grows upward by the field's lines of 20 (a link or a
  pasted config wraps at its tokens, F2) up to the safe area's top and no further; there the field gives way and
  scrolls inside, as the config editor at its container's limit, with a thin thumb, and shows its end, where the
  caret is (TV20). So the line being typed stands right over the keys and a new line does not move it. It was: the
  panel in the centre of the upper half — a growing panel grew both ways and the line with the caret moved with
  every new line. The row under the overlay keeps the stored value until Done or Save: the panel is a draft, not the
  value. There is no ring on the row under the scrim: one focus on the screen.
- **K34 the remote: Done, Back, Cancel and Save:** while the keyboard is on screen the D-pad is at it (its keys are the
  system's). Where the D-pad reaches the field (a keyboard with no grid of its own: the Google TV app on a phone,
  the ImeBridge), ← and → move the caret by a character; ↑ and ↓ lead nowhere. The keyboard's Done writes the value
  and closes the overlay. The first Back only hides the keyboard (Android TV's IME takes it) and loses nothing: the
  panel stands with what was typed, the field in the calm look of a filled one (the `strong-muted` ring, no caret),
  and 12 under it two F13 buttons: Cancel (F1 secondary) at the left and Save (F1 primary) at the right, equal
  width, gap 12 (TV48). The focus is on Save: the person typed in order to save, and OK does that at once. The
  panel's top stays where it was: the row of buttons takes the place where the keyboard was, nothing above moves.
  Without the keyboard the D-pad: ← → between Cancel and Save; ↑ from the buttons to the field, OK on the field
  brings the keyboard back (TV45 again, the buttons go); ↓ from the field to Save. Save writes as Done does. Cancel and
  the second Back close the overlay with no write: the stored value stays as it was; for the link in TV20 what was
  typed is not kept — nothing is written until Add (K7). The habitual Back that hides a keyboard erases nothing, and
  cancelling is explicit.
- **K34 after closing, empty and wrong:** the focus is on the row the field belongs to, with K32's ring. Done or Save on
  Custom applies the choice and returns, as any choice of TV39, to the DNS server row in Routing (with the tunnel up
  the toast TV44). Done or Save on a link that reads leads to K7 step 2.2 (TV21). Empty and wrong are the same under
  Done and Save. Empty: the field's placeholder in `muted-fg` (the link has none: the title already names the
  field), the caret, the message line. Done or Save on an empty check address removes the row, as saving in the list
  does (the focus on the next row or «Add address»); on an empty Custom and an empty link it is as Cancel. Wrong:
  the overlay does not close — the `danger` ring and the field's message in its line («Only http and https
  addresses are supported», «Not a DNS server address», «This link could not be read»); after Save the keyboard
  returns by itself and the panel is as after Done (TV47): the next thing needed is to correct it. Typing clears the
  error (F2). Rejected: the focus on Save after a refusal (a second OK would repeat it); the focus on the field with
  no keyboard (an extra OK before typing).
- **K34 rejected, and TV20:** typing in the list's own row (as it was) — the keyboard covers half the screen, the row
  goes under it or jumps, and the person does not see what is typed; a local web page with a QR for typing from a
  phone — a second listener in the LAN beside K34's link, in the open and with its own authorisation (K34
  already rejects an http page), and the Google TV app on a phone prints into the field where the TV's focus is
  anyway; the field straight on the scrim with no card — the screen's rows show through, two layers of text; a Done
  button in the panel with the keyboard up — a second D-pad stop beside the keyboard's own Done, which does the
  same; Back as cancel — typing with a remote is dear, and one press of the key habitually used to hide the keyboard
  would erase it; a Back that closes the overlay with the typing kept (as it was) — there was no way to cancel.
  Without the keyboard rejected: the panel in the centre of the whole screen — the field would go down 135 dp and the
  eye loses it; Cancel and Save with the keyboard up — the D-pad at the keyboard does not reach them, and Done
  already is Save; the focus on Cancel — the person did not type in order to cancel. TV20 (Type a link) is the
  overlay over TV18 (the person, 2026-11-19): «Type a link» on TV18 opens it with the title «Config or subscription
  link»; Done — TV21; Back as everywhere: the first hides the keyboard, the second returns to TV18 on the «Type a
  link» row. The screen with one field is gone: one level less, and typing on a TV is one thing everywhere.
- **K34 a file that did not read (TV49):** it used to open TV20 with the paste message. Now the focus returns to the
  Import from file row and the message is its second line in `danger-fg`: «This file could not be read» (a draft for
  the copywriter). The message stands where the D-pad is, at the way that did not work, like a field's message line.
  The next OK on the row, or another way, clears it. Rejected: an F5 warning under the rows — it is yellow, and this is
  an error, and it stands under the list, far from the row in focus; a toast — it goes by itself while the person looks
  for what is wrong.
- **K35 what stays on the TV:** the sections: Interface (Language, App theme), Connection (the connection mode and
  TLS fingerprint), Routing in Standard (Routing
  mode, Ads and trackers, Split tunneling, DNS server: the ready ones and an own address, Custom), Announcements (K30's switches;
  the section is called so in the app, `settings.announcementsSection`), About (K20's versions without
  copying, and Support, then the licences' row). Connection holds the connection mode and TLS fingerprint (below): VPN
  and Proxy (K15), and in Proxy the Proxy row, which opens the proxy's panel as a screen under Settings (TV42, TV43);
  the Kill switch cannot
  be opened on a TV (a stick has no `ACTION_VPN_SETTINGS`), the rest of it is Advanced. Rejected on the TV: Mode Advanced and all of it (rules,
  Geo files, Ping address, Download updates: all of it is typed), the scale (the TV is fixed, K32), Mimic
  (the phone app's).
- **K35 two columns, as on Home:** the sections in the lead column under the logo and the navigation; the
  section in main from the top, as F19 blocks of 40 rows (×1.25). ↑↓ along the sections change main at once,
  → goes into it; on a toggler OK toggles; a row with › opens a choice screen (K32: «Settings» in the logo's
  place, the title at the start of main, the list in main) with focus on the current — Language (TV24), TLS fingerprint (TV66), DNS
  server (TV39: the ready ones and Custom; an own address is typed in K34's overlay, TV46, TV47); a choice applies and returns to
  the row. Back: choice → row → section → navigation. The row's ring is outside the F19 block, over its
  edge: the block does not cut it; the row under focus has the hover fill.
- **K35 TLS fingerprint (the person, 2026-11-23):** a general setting with no choice per provider: a subscription's
  details on the TV do not have it (TV63). It is a block of its own under the mode block, since it holds in either
  mode: the phone's K15 row (`shield_lock`, «TLS fingerprint», the value as the second line, ›), as Language is. OK
  opens a choice screen under Settings (TV66), as for the language (TV24): «From the server» and K15's names under
  Engine Auto (`tlsFingerprintsFor('auto')`: the TV has no Engine row), F18 items, the current one marked with
  `check` and in focus on entry; a list longer than the column runs under its foot into a fade, and the D-pad
  scrolls it. A pick applies and returns to the row; Back returns to the row with no change. Rejected: K14's select
  in the row, as on the desktop — an opened panel of eleven items on a remote is the same sheet with no place of its
  own; segments — eleven names do not stand in a row.
- **K35 diagnostics, Logs, Inspector:** About › Support › Collect diagnostics runs the K26–K28 wizard as
  three TV screens under «Settings», with the step indicator: step 1 (TV37) — the providers as K10 choice
  rows and Check addresses in main, Run under them, where the D-pad ends; OK on a provider sets the radio
  and moves focus to Run; OK on a check address opens K34's typing overlay (TV45, TV48), and the TV's address rows have no remove button. Step 2 (TV38) — the run across the screen's width, Stop at the right of the band,
  in focus; the back button and Back also stop it and lead to the result. The result (TV28) has, instead of
  Save and Share, one F1 primary «Send» at the right of the band, which opens the K34 link — the screen
  «Send to another device» (TV29). Back or «Settings» with an unsent result — F13 «Discard the report?».
  Info: the Logs and Routing Inspector rows in the lead under the navigation, where Settings has its
  sections, with the glyphs of Info on the phone and the desktop (`INFO_TABS`: `clarify`, `category_search`): one role, one glyph; `route` is the glyph of the Routing section in Settings' lead; K22's connection card in main. The Logs screen (TV32): «Info» at the left of the band, «Send» at
  the right, K23's level above K23's rows of 32 (code-s ×1.25 = 15 dp: readable, nothing to search with —
  search is not shown on a TV). The table spans the safe area's width, as the band does, and has no Component column: Time 88, Level 56, Message the rest, 467 of the 691 (584 dp, about 64 code-s characters). With Component (136 and its gap 24) the message kept 307, and 39 in the main column alone: a line cannot be read; without it the message would keep 199 in main (249 dp). The component is not lost: it leaves with «Send» (K31). Rejected: the component as a prefix in the message cell (it eats the width of what is read); two lines per entry, as on the phone (5 entries on screen instead of 8); the table in main only, under a heading (199 for the message instead of 467, and an empty space at the left under the back button). Inspector (TV36) the same, K24's outcome tabs in place of the level, an
  Xray-Core session with no Rule column; it works while the screen is open. «Send» opens the K34 link with
  «Hide app names» (K31) over the code.
- **K35 toast with an action** (the person, 2026-11-17): an edit that applies on the next connection — Routing mode, Ads and trackers, DNS server, Split tunneling (on leaving its screen, TV62) — raises, with the tunnel up, K16's toast «Applies on next connection» with «Reconnect» (TV44). On the TV it takes the focus on «Reconnect» at once (the F1 ring) and stays until OK reconnects or Back dismisses it without reconnecting; the arrows do not take focus out of it. After OK and after Back the focus returns to the row that raised the toast. No timer and no × (F8 `remote`): Back on the remote closes it. Place: at the foot of the safe area, on the left edge of the main column, under the section's rows, so the row with the new value stays in view (`TvToastLayer`, `TV_TOAST_BOX`); no scrim: it is not a dialog, the page under it is the same. Rejected: a toast the focus does not reach, as on the desktop (it goes in 5s and «Reconnect» cannot be pressed from a remote: the edit waits for the next connection and the person does not know why); a × as a second D-pad stop (it does what Back does, an extra stop at the only action); a toast at the top, as on the phone (it covers the first rows of main, exactly those that raise it); a toast in the centre with a scrim (it reads as an F13 dialog, and it asks nothing).
- **K35 split tunnelling (B-0469, 2026-11-23; TV60–TV62, TV67, TV68):** OK on the Split tunneling row in Routing
  (TV25) opens a screen under Settings (TV60), not the phone's sheet: a TV has no touch, the D-pad goes a row a press,
  and typing is only through K34's overlay.
- **K35 split tunnelling, two columns:** the lead holds what shapes the list and is in view while it scrolls. At the top
  «Hide system apps», the phone's F3 checkbox, on by default and not remembered. On, it is what can be launched from the
  TV's home (a Leanback entry), the preinstalled among them (YouTube); off, every package (TV61): that is how the
  system's own are reached, for example Chromecast built-in, through which a cast from a phone goes. Under it, 24
  below, the rule type (the person, 2026-11-23): the overline «Rule type» and K16's choice rows in one F19 block —
  «Bypass VPN» and «Through VPN», as Standard's lists are named on the phone (`routing.list`), not Advanced's direct /
  proxy. The type is the list the ticked apps join: a row is ticked when the app is in the chosen list; an app of the
  other list is K18's row «Moves from Through VPN» (or «Moves from Bypass VPN»), and ticking it moves it.
- **K35 split tunnelling, the D-pad and the rule type:** ↑↓ walk the rows and change nothing: the ring stands on
  «Through VPN», the radio and the list stay with «Bypass VPN» (TV67). OK picks: the radio moves, the list is read again
  — the same rows in the same order, the ticks and the «Moves from …» lines change (TV68); the focus stays on the pressed
  row. → from the lead goes to the first row of the list; ← from the list to the lead row the D-pad left (the first
  time, the type in force). The screen opens on the list the routing mode makes the useful one — in All through VPN
  Bypass VPN, in Selected only Through VPN — and does not remember a pick. Rejected: K14's or K16's segments — the
  arrows along segments change the choice, and → towards the list would pass through the second segment and switch it
  on the way; a row with a value and ›, opening a choice screen as TLS fingerprint does — an extra screen for two
  values that are better seen beside the list they set; always Bypass VPN on opening, as on the phone — in Selected
  only the useful list is Through VPN, and it would have to be chosen every time.
- **K35 split tunnelling, the list:** main has K18's rows (icon 32, name, package, checkbox) in one F19 block under the
  overline «Choose apps» (`routing.chooseApps`, as on the phone); the row under the D-pad has the hover fill and the
  ring outside; OK ticks or unticks, the row stays where it is. The order is by name, and the ticked do not rise (the
  person, 2026-11-23): the row does not leave after an OK or after a change of type.
- **K35 split tunnelling, the toast:** K16's toast «Applies on next connection» with «Reconnect», with the tunnel up,
  is raised once — when the screen is left for Routing after an edit (TV62), the focus on «Reconnect», afterwards on the
  Split tunneling row. Not on every tick or change of type: a toast on a TV takes the focus, and every tick would cost a Back.
  Rejected: the phone's sheet as it is — a search field that cannot be typed into from a remote without the overlay, and
  a sheet by touch; a search — a TV has few launchable apps (the person, 2026-11-23); the ticked first — the person: the
  list goes by name; a re-sort right after OK — the row would leave from under the ring; «Hide
  system apps» as a switch — it is a filter of the view, not a setting, as on the phone.
- **Flow T steps** (`tvSteps`): 1 shell and focus (K32); 2 Home, TV1–TV7 (K33): focus starts on the mascot (the `strong-muted` ring in the visor's shape in a `bg` band, and F4's hover: the frame cycles, the label glitches once as the focus arrives, TV1);
  with no servers one button «Add configuration»; 3 provider and server on Home, TV8–TV17, TV34, TV35, TV50–TV59,
  TV63–TV65 (K33):
  a tile under the D-pad opens its servers at once; ↓ into the list folds the shelf into the strip of names
  above the head (the open one `surface3`), ↑ or Back unfold it; the navigation in the lead stands; each
  frame says where it is entered from and where Back and ↑ lead — these are states of Home, not screens.
  In a server's row two icon-btns: ★ favourite and the ping of this server. Hundreds of servers go by the countries
  column (flag and name). Favourites is a tile; the favourites have an Auto, as a provider does, over their servers
  (TV14). Ping all and Update are labelled, an error is a line under the head, an empty provider is the empty state.
  Ten subscriptions and more are one shelf: the row moves under the focus, cut tiles at the sides and the thumb
  under the shelf say there is more. A long name under the D-pad runs after a second, to its end and back, while
  the focus stands (TV59, K32). Options and delete (TV50–TV58): a long OK on an own server or on a provider's tile
  (and the Menu key) opens the F18 menu at it, there is no visible ⋮; a provider's has Details and Delete; Delete is
  an F13 with the focus on Cancel; afterwards no toast, and the focus at once on what took the deleted one's place.
  Details is the subscription's details as a screen under Home with the provider's name as its title (TV63–TV65):
  in the lead the masked address and the number of servers, in main first what acts (Update, Interval), then the
  routing profile and the DNS — each block one D-pad stop for reading, the column scrolls under it;
  4 link with a device, TV18–TV22, TV49, TV29, TV30, TV33, TV69–TV72 (K34): one link in both directions: the TV
  shows a QR and under it «Scan with your phone's camera» and the address and a code of 6 characters for the
  device that types them; the typing device's step is a line at the left («In Glitch VPN on the other device,
  choose Send to TV and enter the address and code», when sending «…Receive from TV…»). The QR carries a `glitchvpn://link/…` link with the direction, the address, the port
  and the same code, one handshake (CPace). The TV listens in the LAN for 2 minutes, one connection at a time. A config comes here (Receive from phone
  or computer, then K7 step 2.2); a diagnostics report, the logs and the connections go from here. More ways to add:
  a file (one that did not read is the message as a second line of Import from file, TV49) and typing a link in
  K34's overlay over TV18 (TV20). The link screens have no Cancel of their own: its place is the back button in the band.
  With no network on the TV a card of the dead code with its own glyph and words stands in the QR's place, «New code»
  in focus (TV69, TV70); while a phone or a computer that proved the code is served, a card «Receiving from <name>» or
  «Sending to <name>» with a loader stands there instead of the countdown (TV71, TV72).
  5 Settings, diagnostics and Info, TV23–TV28, TV31, TV32, TV36–TV39, TV44–TV48, TV60–TV62, TV66–TV68 (K35): sections
  in the lead, a section in main (Interface, Connection with the mode and TLS fingerprint, Routing in Standard,
  Announcements, About with Support). A row with › opens a choice screen (the language; TLS fingerprint, a general
  setting with no choice per provider, TV66; DNS server, and Custom with an own address). A text field is typed in K34's overlay:
  the screen goes dim, the panel with the field and its label stands on the system keyboard and grows upward; Done
  writes; the first Back hides the keyboard — under the field Cancel and Save, the focus on Save; the second Back or
  Cancel close without a write; the focus is on the field's row (TV45 a check address, TV48 the keyboard hidden,
  TV46 an empty Custom, TV47 an address that does not read). Diagnostics is three screens: the provider and Run, the
  run with Stop, the result with «Send» (the screen «Send to another device»); Info is K22's card and the Logs and
  Routing Inspector rows, with «Send» on Logs and Inspector. Split tunneling (TV60–TV62, TV67, TV68) is a screen under Settings: in
  the lead «Hide system apps» and the rule type — «Bypass VPN» or «Through VPN», as Standard's lists (↑↓ along it
  change nothing, OK picks); in main the apps by name, the ticked do not rise; OK ticks, the row stays; there is no
  search. A change that applies on the
  next connection (Routing mode, Ads and trackers, DNS server, Split tunneling — the toast is raised once, on leaving the
  screen) raises, with the tunnel up, K16's toast «Applies on next connection» with «Reconnect» (TV44): the focus
  at once on «Reconnect», the toast stands until OK reconnects or Back closes it; afterwards the focus is on the row
  that raised it.

**Flow B — the tablet.** Card K36 in `design/cross-platform/kit-tablet.jsx`; frames `TB1`–`TB17` in
`screens-tablet.jsx`; the step rules and frame labels are `design/cross-platform/flow-B.js`. The tablet
(B-0477, the code B-0478): landscape — from 840 wide and 480 high — takes the TV Home's grid (K32, K33) at a
finger's density: the phone's tokens, targets 48, no focus rings, a tap instead of focus, a swipe along the
shelf. Portrait is the phone's shell. Every frame's label says what a finger does on it. The choices and the
rejected options are in K36's rules.

| row | size | frames |
|---|---|---|
| Home, landscape | 1280 × 800 | TB1–TB10 |
| Settings, Info and containers | 1280 × 800 | TB11–TB15 |
| portrait | 800 × 1280 | TB16 |
| small landscape | 960 × 600 | TB17 |

- **K36 when the layout applies:** the window from 840 wide and 480 high (the window classes «expanded» and
  «medium»); otherwise the phone's shell. The window decides, not the device: a tablet in portrait (800), a
  split screen and a phone on its side (840 × 390: the shelf, the head and at least three rows do not fit by
  height) get the phone's; an unfolded foldable gets the tablet's. A change of width (rotation, a split
  screen) changes the layout on the fly: the open tile and the choice stay (B-0478). The frame is
  1280 × 800 dp (the Medium_Tablet emulator: 2560 × 1600 at xhdpi). The system's bars — the status bar 24 at
  the top and the gesture bar 24 at the bottom — are drawn over the app's `bg`, edge to edge. Inside them the
  insets are 24 at the sides (as the desktop's page: the screen is wide) and 16 above and below. The TV's
  grid: the band 56, under it the lead 320 and main 888, 24 between them. Under 1024 wide the lead is 240
  with the mascot at D 168 (the extension's) and the countries column is 160 (TB17). Portrait is the
  phone's shell unchanged, only a column: the content in one column of at most 500, centred (the width of
  the F6 sheet, so a sheet rising over it lines up with it); the header and the navigation full width
  (TB16). Rejected: stretching the phone to 800 (a toggler 700 from its label, the server button 768); the
  landscape layout in portrait (at 800 the lead and main leave the list under 300).
- **K36 touch density:** the phone's tokens, not TV ×1.25 and not the desktop's: controls 40, icon-btn 32
  with a 48 hit area, list rows 48 and 56 with two lines, 8 between rows. Home's parts are `kit-tv.jsx`'s with
  `density` = `touch` (`TvDensity`): the same code, other sizes and states. The target is 48 everywhere:
  where the visible is smaller (icon-btn 32, a country 48 on a 56 step) the neighbours' areas meet and do not
  overlap. There are no focus rings: a touch holds no focus. Where the TV has focus the tablet has a tap: a
  tile opens its servers, a row selects the server, a country scrolls the list. Hover (mouse, stylus) and
  pressed are the kit's rows: `surface2` and `surface3`; a selected row and the open tile are `surface3` and
  do not change under a finger. With a (Bluetooth) keyboard the F1 ring comes back as on the desktop: 2, not
  3. Rejected: TV ×1.25 density (from arm's length a 70 row and a 17.5 body are excessive, half as many
  servers fit); the desktop's density (rows 40 and icon-btn 28 are under 48 for a finger).
- **K36 Home (TB1–TB10):** one page, as on the TV: the hero at the left (the mascot at D 217, under it K9's
  status, the server's name, the provider with `vpn_lock` if Auto chose, the traffic), at the right the shelf
  of tiles, the open tile's head and its servers with the countries column. Nothing scrolls away: the shelf
  and the head stand, and the list and the countries column scroll each on its own — a finger reaches the
  shelf from anywhere, so there is no reason to hide it (on the TV it went away to give height to the list
  under the D-pad). At 800 high the list holds about seven rows. The shelf is swiped. The tile is 152 × 72
  (140 on the TV): in the 888 column five tiles whole and the sixth cut about half into the fade at the
  screen's edge — that is what says there is more. The thumb under the shelf shows only while the row moves
  under a finger, like the system scrollbar (TB8); at rest there is none. There is no «+» tile: Add and QR
  stand in the band, as in the phone's header, and at the end of a shelf of ten subscriptions the «+» would
  be four screens of swipe away. The order as on the TV: Auto, Favourites, the providers by last use. The
  provider's options (Account, Support, Details, Delete — K10's F18 menu) are the ⋮ in the head after Update
  and Ping all, and the same menu on a long press on a tile. Pulling the list down updates all
  subscriptions, as on the phone (K10, K11): the indicator's circle over the list, under the head. The empty
  Home (K3): the mascot at 60 % and not pressable, the empty state with «Add configuration» in main, no shelf
  (TB9).
- **K36 server row, favourite and ping:** the row is K11's row, 56: the flag, the name over K8's protocol (or
  over «Connected» with a green dot at the tunnel's node), the ping and two F1 ghost icon-btns 32, 16
  apart — ★ favourite and `pulse` ping of this server (B-0471, B-0472). They show on every row: a finger has
  no focus that would reveal them, as on the TV. The ★ of a non-favourite is the outline `star_outline`, a
  favourite's the filled `star` (K33). At rest the outline and the pulse are `muted-fg`, a favourite's filled
  ★ `fg`: the column of buttons stays quiet beside the names. A tap on the row selects the server (with the
  tunnel up it reconnects), a tap on ★ goes into favourites and back at once, no toast; a tap on the pulse —
  a loader in the button, the number comes into the ping slot. A long press on a row opens an F18 menu under
  it, right-aligned over the buttons: the same in words («Add to favourites» or «Remove from favourites»,
  «Check ping»), and for a server of the user's own also Rename, Share and Delete (K11). The menu is the way for
  TalkBack and for those who do not recognise the glyphs; the buttons the quick way. The strings are drafts
  for the copywriter. Rejected: buttons only on the selected row (to mark a server it would have to be
  selected, and selecting reconnects); a long press only (the favourite hidden, while the person asked for
  it to be easy, B-0469, 8); the ping number as a button (not to be found); ⋮ on every row (a third glyph
  where two are enough).
- **K36 navigation:** chosen: the F5 pill at the top of the main column, in the band together with Add, QR
  and the bell at the right; the logo centred over the lead, on the mascot's axis, as on the TV. The active
  item is named by its word, the band does not leave — reachable always. The pill under the logo as on the
  TV (K32) is not taken here: on the TV it went into the lead for an extra server row at rest; on the tablet
  the band holds Add, QR and the bell too and they have nowhere else to stand at the top: the shelf runs to
  the screen's edge, the head is taken by Update, Ping all and ⋮, and on Android the bell and Add stand at
  the top right. A band over main would stay for three glyphs and the list would gain no row; and the list
  here does not go away and holds about seven rows at 800. The TV's grid is the same (lead and main, B-0478
  builds it from one code), the pill's place is a layout parameter. Rejected: the phone's bottom pill (it
  hangs over the last rows of the list and the end of the countries column, and in landscape the bottom of
  the centre is between the palms, farthest from the big thumbs); the desktop's rail sized for touch (56,
  items 40 with a 48 area): glyphs without words (no hover hint on touch), a fourth column at the left before
  the hero and 80 less width for the list, and its own active-item language (`surface2` and a green glyph)
  beside the blue pill of the TV and the phone.
- **K36 Settings and Info (TB11–TB14):** Settings is a list and its detail, like Android's tablet
  settings: the phone's sections as rows of 48 in the lead (Interface, Announcements, Connection, Routing,
  About; `TvSectionList` at touch density), the section in main as the phone's F19 blocks in a 640 column
  at the start of main, as a desktop tab: the toggler stands near its label. There is no section title over
  the blocks — it is chosen in the lead. Routing, a screen of its own on the phone, is a section here: a list
  with its detail has no level to push. Info: K22's connection card in the lead, in the hero's place; in
  main K13's tabs Logs and Routing Inspector and at the right of their line the stream's actions (pause,
  Clear, Share — 32, 16 apart, as in the phone's screen header), under them the toolbar on one line (the
  level and the search; for Inspector the outcome tabs and the search), under it the phone's two-line rows
  (K23, K24) across the width. A record opens K25's details in the drawer. A choice in settings (Language,
  Mode, Engine, DNS…) opens in a drawer, not a sheet (TB13).
- **K36 containers:** chosen: in landscape every F6 sheet is an F12 drawer at the right, 536, from the
  status bar to the bottom of the screen, in the mobile scope of the tokens (`RightDrawer` `touch`):
  controls 40, ← and × 32 with a 48 area, rows 48. That is adding a config (K7, TB15), a choice in
  settings, the details of a subscription and of a record, Share, the Add rule wizard, the diagnostics
  (K26–K28) — one rule, as on the desktop. Closing: ×, a tap on the scrim, the system back; «Stop adding?»
  after useful work as everywhere (F13). Why: a 500 sheet in the middle of a landscape screen is the
  phone's panel floating in the centre, its handle and the swipe down far from both hands; with the
  keyboard up (≈ 320 of 800) the sheet is left ≈ 430 and the field fights the keyboard — the B-0476 trap.
  The drawer starts at the top, so the title, the field and Paste stand above the keyboard (TB15). Material 3
  for expanded also puts a side panel in place of a bottom one. As it is: the notification centre K30 is
  already a right drawer on every shell (touch scope, like the rest); the dialog F13 is 358 at the screen's
  centre, as on the phone; the F8 toast is the phone's, 358, 16 below the status bar, at the screen's
  centre. In portrait everything is the phone's: F6 sheets up to 500, centred.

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
- **A setting's own controls:** a settings row holds inline only a switch, or a segmented control whose
  choice needs nothing more, while both fit the row. A setting that needs a field, a list or several
  values opens from its row into a sheet on the phone or a drawer on the desktop, as Geo files does
  (K17); its row shows the value in force. No field stands inline in a settings list (the person,
  2026-11-16, after asking more than once). A screen of a feature's own holds no inline field
  either: its values are rows, and a row opens the drawer or sheet that changes them, on the same screen
  (the Wi-Fi hotspot, K37; the person, 2026-11-16).
- **Advanced words:** advanced mode does not explain what an advanced user knows. A label names the
  thing in the field's own term, and a description is left out where the term says it.
- **Rows:** every control in one row has the same height, and everything in the row sits on one
  centre line. Phone and popup: 40 (buttons, search, selects), 32 (segmented controls, icon buttons,
  compact buttons) or 24 (chips). Desktop, on its 32 grid: 32 (buttons, search, selects, and a segmented
  control standing at the toolbar's control height: K14's settings tab strip, K24's tabs), 28 (a segmented control inside a row,
  icon buttons) or 24 (compact buttons, chips, an icon button in a table row).
- **One cue per container:** a card or group is a fill or a ring, never both — fill-only, radius 12 on
  the phone and 8 on the desktop. A list row has no ring: a hover fill, and the selected row the neutral
  `surface3` fill, unchanged under the pointer; green belongs to controls, never to a row. A desktop rail item is a fill, never a ringed card; the tab strip is K14's segmented control (32, in its one ring), the ring belonging to the strip, not to a tab.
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
