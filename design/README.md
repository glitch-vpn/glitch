# Glitch design pages

The design of the app, worked on here: this folder is the source of truth. It began as the Claude
Design project "Glitch Extension", which is no longer kept in step; the browser extension's own pages
live in the extension's repository. Compared with that project as it was first downloaded:

| File | Change |
|---|---|
| `tokens.css` | the token block the UI-kit page held, with Figma colour tokens, and every page's keyframes |
| `cross-platform/` | new folder: the app's cards, flows and frames, and their registry |
| `ui-kit/` | new folder: the UI-kit's sections S1–S3 and F cards, one file each, and their registry; component colours from Figma; F1 `secondary-icon`, F2 `config` |
| `glitch-art.js` | instances re-read their colour token when a `data-theme` changes |
| `glitch-icons.js`, `assets/fonts/glitch-icons/` | new: `<glitch-icon>` on the app's own icon font |
| `index.html`, `views/` | new: the design's start — the app's areas and the UI-kit, a view of each, the search and links by address (`#TV19`); `cross-platform/README.md`, *Looking at it* |
| `logo-stills.html` | new: the still wordmark's picker (K40) — every step of the logo's glitch as a still, the frames that read best, and the numbers the app draws the chosen one from; linked from the start |

## One system

- **The UI-kit is the app's design system**; the extension's repository keeps a snapshot of it.
  It owns component structure, sizes, typography and icons. These pages are the source of truth;
  Figma is no longer updated.
- **Colours** use the `GlitchTheme` token names and values taken from Figma (`--surface2`,
  `--accent-green`, `--brand-blue`…, four themes), in the one token block every page loads,
  `tokens.css`. The light themes' `--overlay` deliberately dims, unlike Figma's white veil.
- **The app's design holds only what is unique to the app.** `cross-platform/` has the app's own
  components (K1 and up) and its screens. A component the UI-kit already has is used there, not
  redrawn.
- **One geometry scale on every page** (UI-kit S2 «Геометрия»):
  - spacing 4/8/12/16/24/32/48;
  - radius 4/8/12/16/24/full, by element class;
  - control heights 24/32/40/48/56;
  - icons 12/16/24/32;
  - fixed widths in multiples of 4.
- **One type scale** (UI-kit S2), shared by both products:
  - display 20/28 (500), headline 20/28 and title 16/24, all Tektur;
  - label 14/20 and label-s 12/16, Tektur 500;
  - overline 12/16, caps;
  - body 14/20 and body-s 12/16, Fira Sans;
  - code 14/20 and code-s 12/16, JetBrains Mono;
  - micro 10/12, for badges.

  The only exception is code-l 20/28, used by the segmented code field (F15). A field sets its
  placeholder and its value in one style.
- **A field never reports status inside itself** (F2). The ring is neutral: strong-muted at rest
  and for a checked value, fg on hover; focused is the fg ring plus the 2px focus outline. Only a warning (yellow) and an error (red) give it a hue. The words go on a line under
  the field. That line is
  always reserved, so a message appearing never moves the content below.
- **No separator glyphs in product UI** (UI-kit S2 «Разделители»): no «•», «·», «|» or « — »
  between data; different data take different slots, parts of one value differ by colour or
  weight, and a phrase is written in words.
- **Focus is one colour.** Every keyboard and D-pad ring — F1's, the visor's (F4), the sheet's, drawer's,
  field's and menu's, the TV's — is the kit's `focus` token, valued as `strong-muted` in each theme: neutral,
  so it stands off every accent fill and every visor state, and a tone lighter than the text it rings (the
  person, 2026-11-17). The visor's ring alone stands in a `bg` halo, 2 inside and 2 outside it, because the
  dark theme's connected dog is drawn in `fg`, a tone beside the ring, and stays `fg` (F4). On the TV the mascot's focus also
  plays F4's hover (K32).
- **Motion has its own cards.** F11 covers notifications, F14 containers, F16 the toggler (the knob
  stretches into a pill and settles on a spring) and F17 the bottom navigation (the active pill
  flows to the new tab).
- **Icons** are the app's own font, GlitchIcons: `<glitch-icon name size>` from `glitch-icons.js`.
  `size` is the artwork's longest side. A name the font lacks falls back to Material Symbols and
  is marked `data-missing`, a vector still to draw.
- **Containers are one system.** The sheet (F6) is used in the extension popup and on the phone.
  The drawer (F12, up to 536 wide) is used on the desktop app in both modes and for the notification centre on the phone. The dialog (F13) is for
  destructive actions, or a confirmation that leaves the app (its neutral variant). Their motion is in F14. Scrims are a flat `--overlay` with no blur;
  in the light themes it dims, as in dark. Each card follows the same format: anatomy with
  callouts, constraints, and kinds with screen ids.
- **The mascot is one component everywhere.** It is built from `dog.svg` and the `vr_headset` visor
  as CSS masks in Figma colours, with `<glitch-art art="dog">` when connected. The logo is
  `<glitch-art art="logo">`.
- **Animation follows the "Glitch: пауза / live" pill** that `glitch-art.js` mounts in the corner.
  In the views it also freezes the CSS loaders (`html.xp-paused`).

## UI-kit

- **The registry** (`ui-kit/registry.json`) lists the sections S1–S3 and the F cards (`cards`: each card's id
  and label) and the scripts they load, in order (`scripts`); the views' «UI-kit» area (`index.html#kit`) draws
  them. The token block and the keyframes are `tokens.css`.
- **The cards** are React components in `ui-kit/*.jsx`, one per card, each registered as
  `UIKIT.cards.F<n>` (a section as `UIKIT.cards.S<n>`) and drawn whole — its box, specimens and rules.
  `base.jsx` holds `UIKIT` and `UiKitCard`, which the views render; `grid.jsx` draws the cells of the
  state-grid cards F1–F5 and F7. F6 and F12–F20 are written by `tool/design/cards/apply.py` in the app
  repository: change the generator there, not the file.

## Cross-platform app

### How the files are built

- **The registry** (`cross-platform/registry.json`) lists the component cards (`cards`, each with its id and
  label) and every script in its load order (`scripts`). Each flow, with its steps and one row of frames per
  platform, is `cross-platform/flows/flow-<id>.js`. The views draw them in their areas
  (`cross-platform/README.md`, *Looking at it*), with the theme switch in the side menu.
- **The visuals** are React components in `cross-platform/*.jsx`, loaded in this order:
  - `base.jsx`: icon glyph, app text styles, spec-card helpers, the card and frame registry.
  - `system/F1-buttons.jsx` to `system/F8-notifications.jsx`: the UI-kit components the app screens use, one file
    per kit card. They are F1 buttons, loader and link, F2 `config`, `search`, `rename` and `app-input` fields and
    the config editor, F3 toggler, checkbox and radio, F4 connect-btn, F5 bottom navigation, select-server-btn, the
    content warning and the K8 ping that select-server-btn shows, F18 menu, F19 settings group (`SettingsGroup`,
    `SettingsGroupRow`, `SettingsGroupValueRow` and `SettingsGroupFactsRow`), F20 camera view (`CameraView`), F6
    sheet, F12 drawer and F13 dialog, and F8 toast and inbox card. They mirror the UI-kit's cards, so a change to
    one goes into the other.
  - `system/shell-layout.jsx` and `cards/K1-window-header.jsx` to `cards/K5-advanced-table.jsx`: the boxes and homes
    every frame stands on, the window header, rail, empty state, status bar and advanced table (K1–K5).
  - `cards/K6-supported-formats.jsx`, `cards/K7-add-stepper.jsx`: supported formats and the add-config stepper (K6–K7),
    on `data/add-samples.js`.
  - `cards/K8-ping-protocol.jsx` to `cards/K12-servers-table.jsx` and `cards/K29-share-server.jsx`: ping and
    protocol, the status under the mascot, the provider and server lists and the advanced servers table (K8–K12):
    the rows the server-selection screens are built from; and Share for a server of the user's own (K29), on
    `system/servers-shared.jsx` and `data/servers-samples.js`.
  - `cards/K13-settings-page.jsx` to `cards/K21-phone-routing.jsx`: the settings page and its tabs — the page (K13),
    interface (K14), connection (K15), routing with its rules table (K16), geo files (K17), split tunneling (K18), a
    routing group's DNS section (K19), About (K20) and the phone's Routing screen (K21), the larger in parts beside
    their card (`K16-routing-*.jsx`); what several of them share is in `system/settings-shared.jsx` and
    `data/settings-samples.js`, loaded first.
  - `cards/K22-connection-info.jsx` to `cards/K31-record-share.jsx`: connection info — the connection strip and the
    phone's connection card, the logs, the Routing Inspector and its recording, a record's details and Share (K22–K25,
    K31), on `system/info-shared.jsx` and `data/info-samples.js`.
  - `cards/K26-diagnostics-provider.jsx` to `cards/K28-diagnostics-result.jsx`: diagnostics for a provider's support
    — the provider and the check addresses, the run's server rows, the result with Save and Share (K26–K28), in the
    wizard of `system/diagnostics-wizard.jsx`; `cards/K38-device-link.jsx`, Send to TV and Receive from TV (K38).
  - `cards/K30-notifications.jsx`: the notification centre — a provider's announcement as an F8 inbox card, the
    centre in its right drawer on every shell, the empty centre, and the providers' switches in Settings (K30), on
    `data/notify-samples.js`; `cards/K37-hotspot-page.jsx` and `cards/K37-hotspot.jsx`, the Wi-Fi hotspot on Windows
    (K37), on `data/hotspot-samples.js`.
  - The files under `screens/`: the frames of each flow, the homes with
    a selected server in `system/servers-homes.jsx`, what flow A's frames share in `system/add-shared.jsx`, the
    settings' window and pages in `system/settings-pages.jsx`. The
    prefixes are A, S, N, I, D and U, followed by S for simple, P for advanced and M for mobile. For example, AS1 is Add Config on simple, and NM3 is
    Settings on the phone.
- **Card and frame registry.** A component card is `XP.specs.K<n> = () => …`, and a frame is
  `XP.screens.<id> = () => …`. The views render them through `XpSpec` / `XpScreen` by id. Files
  publish their components on `window`.
- **iOS status-bar art** (`cross-platform/art/`) is single-colour SVG, used as a CSS mask and painted
  with theme tokens.

### Adding the next flow

1. Add its steps and rows of frames in `cross-platform/flows/flow-<id>.js`, and its rows to an area in
   `views/areas.js`.
2. Add its frames in `cross-platform/screens/`, and every new file to `scripts` in `cross-platform/registry.json`.
3. For each component on those screens, check the UI-kit first. If it is there, use its
   replica in `cross-platform/system/F<n>-*.jsx`. If only a variant is missing, add the variant to the UI-kit card and the
   replica together. Only a component unique to the app becomes a K card.
