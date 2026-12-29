# Cross-platform app — the design's files

The app's own cards (K1 and up), the flows' frames and their steps, for the phone, the desktop, the tablet and
Android TV, as the views in `design/index.html` draw them. The UI-kit's components they reuse are replicas in
`system/F<n>-*.jsx`, one file per kit card; the kit itself is `design/ui-kit/`, drawn in the views' «UI-kit» area.

To find a card, a frame or a component, search `docs/map/design-index.md` by its id (`**K33**`, `**TV19**`) or
its name (`TvServerRow`) and open the file and line it names. Never read the index whole.

## Looking at it: the start view and the views

A person looks at the design through `python -I tool/design/serve.py`, at the address it prints: `design/index.html`,
the design's start. It lists the areas — home and shell, add configuration, servers, settings, info and the Inspector,
diagnostics and the device link, notifications and the hotspot, the TV, the tablet, the first run, the UI-kit, all
K-cards — each with a line on
what it holds and its cards and frames by id, and opens one area at a time as a view of its own.

- **One page, views by address.** `location.hash` chooses: empty is the start, an area's id (`#tv`) its view, and any
  card's, frame's, step's or section's id (`#K34`, `#TV19`, `#T-3`, `#tv-row-2`) the view that holds it, scrolled to
  it with the focus ring round it. An id that belongs to another area reloads the page into that area's view.
- **Every area has a view**, including `#cards` with all K-cards and `#kit` with the UI-kit's sections S1–S3 and
  cards F1–F20. No page draws every card at once: the views read the token block from `design/tokens.css` and the
  cards' labels from `registry.json` here and in `design/ui-kit/`, and the render, probe and index tools read the
  same.
- **In a view**: the side menu lists its cards, its flow's steps and its rows of frames, and marks the one being
  read; the search (`/` or Ctrl+K) takes an id or a few words of a title — `TV19`, `K34`, «Send to TV» — over every
  area, and Enter opens the first result; the theme switch sets all four themes, the scale switch draws frames at 50,
  75 or 100 %. Every section has a heading and a line on what it holds; every frame its id and title under it.
- **What a view loads.** `design/views/areas.js` names the areas and picks their flow rows. The index generator scans
  the scripts under `cross-platform/`, reads each card's area from its file's first line, and follows the components
  its cards and frames use. It writes those lists to `design/views/index.json`. Each view loads its list and draws a
  frame when it nears the screen.
- **The view's files**: `views/model.js` (the areas read with the flows, the addresses, the search, the loading),
  `views/menu.jsx` (the side menu, built from the kit's replicas: the F2 search, F18 item heights, the list row's fills,
  F1 secondary, the K14 swatches and segmented control, and the status's chips) and `views/viewer.jsx` (the start
  view, an area's view, the page). They never draw a card or a frame themselves: those come from `XpSpec`,
  `XpScreen` and the kit's `UiKitCard`.

A new area gets its view in the same change. Add its description and row selectors to `views/areas.js`, declare
its id in the files' first lines, then run `python -I tool/design/design_index.py`. Open the view, check each
frame for render errors (`[data-render-error]`) or “not built yet”, and compare a sample with `tool/design/shot.ps1`.

## How the files load

- `registry.json` lists the K-cards by id and label (`cards`), in the order they stand on the full list, and every
  script (`scripts`), as paths under `design/`, in the order they load. The token block (the colours in four themes,
  the geometry) is `design/tokens.css`.
- Each file runs in a scope of its own, in the registry's order, and publishes what other files use with
  `Object.assign(window, { … })` at its end. A new file goes into `scripts`, after the files it reads from at load
  time; a new card goes into `cards` with its label.
- `base.jsx` comes first: the `XP` registry, `Icon`, the type scale `T`, the card helpers (`Spec`, `SpecGrid`,
  `Specimen`, `SpecRules`) and `rulesFrom()`. Then the flows, the UI-kit's replicas (`system/F1-buttons.jsx` to `system/F8-notifications.jsx`), the cards and the frames.
- A card registers itself as `XP.specs.K<n>`, a frame as `XP.screens.<id>`, a flow as `XP.flows.<id>`; a flow's
  part adds to it (`XP.flows.N.steps.push(…)`, `XP.flows.T.rows.push(…)`), so it comes after the flow in the list,
  and the order of the parts is the order of the steps and rows in the view.
- `tool/design/xp-preview.html` renders one card or frame on the registry's scripts, and `tool/design/shot.ps1`
  screenshots it (`tool/design/README.md`).

## Folders

| Folder | Holds |
|---|---|
| `cards/` | One K-card a file: its components and its specimens, and its rules beside it in `.rules.md` |
| `screens/` | One flow's frames on one platform a file |
| `flows/` | One flow a file — its head, steps, labels and rows of frames —, a large flow's steps or rows in parts beside it |
| `system/` | The UI-kit's replicas, and the pieces several cards share |
| `data/` | Sample names, addresses and configs several files share, as plain `.js` |
| `art/` | The mascot's and the providers' artwork |

Two files stay at the folder's root: `base.jsx`, the `XP` registry and the card helpers every file runs on, and `registry.json`, the cards and scripts.

## How files are named

- A card: `cards/K<n>-<slug>.jsx` — `cards/K34-tv-link.jsx`. A card too large for one file is cut by its parts,
  each named after the part: `cards/K33-tv-home-shelf.jsx`.
- A card's rules: the card's name with `.rules.md` — `cards/K34-tv-link.rules.md`; a second block of rules under
  the same card adds its part's name — `cards/K34-tv-link-typing.rules.md`.
- A flow's frames on one platform: `screens/<flow>-<slug>.jsx` — `screens/T-tv-link.jsx`.
- A flow: `flows/flow-<id>.js` — `flows/flow-T.js`. A flow too large for one file keeps its head there and is cut
  into parts that load right after it and add to it: its steps, by the numbers they hold or by topic
  (`flows/flow-N-steps-44-75.js`, `flows/flow-S-steps-favourites.js`), or its rows of frames with their labels, named
  as the screens file that draws them (`flows/flow-T-link.js` for `screens/T-tv-link.jsx`).
- A replica of a UI-kit card: `system/F<n>-<slug>.jsx`, named as the kit's own file in `design/ui-kit/` —
  `system/F3-toggles.jsx`; a card too large for one file is cut by its parts (`system/F2-config-editor.jsx`), and
  the kit's containers, which share a heading and a fade, are one file (`system/F6-F12-F13-containers.jsx`).
- A shared piece: `system/<platform>-<thing>.jsx`, sample data `data/<platform>-<thing>.js` — `system/tv-stage.jsx`,
  `data/tv-samples.js`.
- Every script opens with its area id, the ids it holds and its title.
  `// Area: tv | K34 · Android TV, the device link and adding a config without a keyboard: …`.
  Use `shared` for foundations and kit replicas that have no area of their own.

A file over about 600 lines or 30 KB is cut further on the same principle. The whole rule is in
`docs/map/design.md`, *How the design files are cut*.

## A card's rules

The decisions and the options a card rejected are not JSX strings: they are Markdown beside the card, and the
page shows them under its specimens as before. The card reads them with `rulesFrom('cards/<file>.rules.md')`,
which takes:

```
# K34 · Android TV, the device link — the rules under the card      ← the title line, not shown
## One link, both ways                                                ← a column's heading
- The first rule of the column, on one line or several,              ← an item
  continued on a line indented by two spaces.                        ← the item goes on
```

The rules are in English, as the rest of the pages; the product copy in the frames is English.

## Status

Every card and frame can carry one status, which says whether it binds the code (`docs/map/design.md`, *Status*):

| Status | Written | Means |
|---|---|---|
| `proposal #735` | `proposal`, then the card that asks for the review, if one does: its issue (`#735`) or its older backlog id (`B-0477`) | Drawn for the person to look at; no code is built from it |
| `approved 2026-11-25 B-0577` | `approved`, the person's date, the card that records the answer, `#N` or `B-NNNN` | The person approved it; the code is held to it |
| `built test/golden/goldens/…png` | `built`, then its golden | In the code, with the golden that shows it |

- **A card's status** is a line under the title of the `.rules.md` beside the file that registers it
  (`cards/K36-tablet.rules.md` for `cards/K36-tablet.jsx`): `Status: proposal B-0477`. `rulesFrom()` reads only
  the `## ` columns, so the line does not show among the rules.
- **A frame's status** is `status` in its entry in its flow: `{ id: 'DS6', label: '…', status: 'approved
  2026-11-18 B-0473' }`. A flow file that builds its entries with a helper keeps a `status` map by frame id beside
  its labels, and the helper puts each frame's into its entry (`flows/flow-T-inspector.js`). A golden linked
  to a frame makes it `built` in the view and index. The flow keeps any recorded approval and its date.
- **No status is unmarked**, and so is a status that does not read: neither is ever read as approved. Nothing is
  marked approved that the person did not approve on a card.
- **Where it shows.** Each card and frame of a view carries a chip with its status beside its id: `proposal`,
  `approved` with the date, `built`; a click on it shows only that status. Unmarked draws nothing: most ids are
  unmarked, and a mark on each would be noise, while approval always draws its chip, so a missing chip never reads
  as approved. The side menu's Status filters the view — All, Proposal, Approved, Built, Unmarked — with
  the count of each; a filtered view hides the flows' steps, which carry no status, and an address to an id the
  filter hides clears it. The index (`docs/map/design-index.md`) ends each card's and frame's line in its status, or
  `unmarked`, and stops on a status that does not read.
- The grammar is read in two places, `views/model.js` (`STATUS_GRAMMAR`) and `tool/design/design_index.py`
  (`STATUS_GRAMMAR`): a change goes into both.

## App goldens

In a golden test, place `// Design golden: TV1 goldens/tv_home_tv1` beside the capture that draws the same
frame state. The path is relative to the test, with the theme suffix and `.png` omitted. Each frame has one
golden stem. Run `python -I tool/design/design_index.py` after adding or changing a link. It checks the frame
id, the status and the files, and adds the theme paths to `design/views/index.json`.

The area view puts the dark and light app captures under the frame. It uses the neutral light variant when
available and opens each image at full size on a click. A missing image is labelled in its slot. The notes
and labels are design documentation.

## The UI-kit's replicas

The components the kit draws and the app's frames reuse, one file per kit card, loaded in this order before the
cards. A replica mirrors its kit card (`design/ui-kit/`): a variant goes into both together.

| File | Holds |
|---|---|
| `system/F1-buttons.jsx` | F1: `ring`, the focus outline (`FOCUS_OUTLINE`), `Loader`, primary, secondary, secondary-icon and danger, `IconBtn` and its toggle, the link (`BtnLink`) |
| `system/F2-fields.jsx` | F2: `Field` in its types and states, the rings (`FIELD_RING`, `SEARCH_LOOK`), the samples and messages, the rename's actions, the caret, how a value wraps at its tokens (`breakAtTokens`) |
| `system/F2-config-editor.jsx` | F2's config editor, which `Field` draws for K7: the colours of INI, YAML and JSON (`FLOW_TOKEN`), folding, numbered lines, the thumb, `ConfigEditor` |
| `system/F3-toggles.jsx` | F3: `Toggle`, `Checkbox`, `Radio` |
| `system/F4-connect-button.jsx` | F4: `ConnectBtn`, the mascot, its visor, the visor's focus ring and hover |
| `system/F5-cards.jsx` | F5: the bottom navigation (`BottomNav`, `NAV_SIZE`), the ping (K8's `Ping`, `pingColor`), `SelectServerBtn`, `ContentWarning`, the phone card's `SummaryRow` |
| `system/F18-menu.jsx` | F18: `MenuItem`, `MenuPanel`, `Menu`, `MENU_ITEM_HEIGHT` |
| `system/F19-settings-group.jsx` | F19: `SettingsGroup` and its rows, the value row and the facts row |
| `system/F20-camera.jsx` | F20: `CameraView`, `QrScanner`, `QrScanSheet` |
| `system/F6-F12-F13-containers.jsx` | F6, F12, F13: the containers' heading and fade, `Sheet`, `RightDrawer`, `Dialog` |
| `system/F8-notifications.jsx` | F8: `Toast`, `ToastStack`, `InboxCard`, `PushToast` |

Each file runs in a scope of its own, so what another file reads it publishes at its end; the UI-kit's registry
loads the same files before its own cards, since some of its specimens are drawn by these replicas.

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
| `screens/T-tv-inspector.jsx` | TV76–TV80, the Routing Inspector's recording on the TV |
| `screens/T-tv-home.jsx` | TV1–TV7, the shell and Home |
| `screens/T-tv-servers.jsx` | TV8–TV17, TV34, TV35, TV50–TV59, TV63–TV65, TV73–TV75: the provider and the server on Home, the options and delete, a subscription's details |
| `screens/T-tv-link.jsx` | TV18–TV22, TV29, TV30, TV33, TV49, TV69–TV72: adding without a keyboard, sending a report or the logs to another device |
| `screens/T-tv-settings.jsx` | TV23–TV28, TV31, TV32, TV36–TV39, TV45–TV48, TV60, TV61, TV66–TV68: Settings, the diagnostics and Info |
| `screens/N-tv-settings.jsx` | TV40, TV41, TV165, flow N's TV row: the licences, a licence's text and About with the Telegram group |
| `flows/flow-T.js` | Flow T's head and steps |
| `flows/flow-T-home.js`, `-servers.js`, `-link.js`, `-settings.js`, `-inspector.js` | Flow T's rows of frames and their labels, one file per `screens/T-tv-*.jsx` |

The tablet (K36, frames TB1–TB19, the view `#tablet`) draws Home's TV parts at `touch` density.

## Connection info and the Routing Inspector (flow I, the view `#info`)

| File | Holds |
|---|---|
| `data/info-samples.js` | The session the strip and the card show, the log lines at Info, the connections the Inspector lists, the rows the frames select |
| `system/info-shared.jsx` | What Info's cards share: the type and measures of the Info page, its tabs, the toolbar strip and its stream actions, a table's head and body, the phone's list and row, the cards' stages |
| `cards/K22-connection-info.jsx` | K22, the advanced connection strip, the phone's connection card, reaching the proxy in a proxy mode |
| `cards/K23-logs.jsx` | K23, Logs: the level, the toolbar, the table and its row, the phone's row |
| `cards/K24-inspector.jsx` | K24, the Routing Inspector: a connection's outcome and its colour, the outcome tabs, the toolbar, the table, the phone's list |
| `cards/K24-inspector-recording.jsx` | K24's recording: the time left, Stop and Start recording, the row before the first recording, Info's row |
| `data/inspector-samples.js` | The routes a recording holds after other apps were used |
| `cards/K25-record-details.jsx` | K25, a record's details: the column beside the advanced table and the phone's sheet |
| `cards/K31-record-share.jsx` | K31, Share logs and connections: the preview of what leaves, Hide app names, Copy and Share |
| `screens/I-desktop-info.jsx`, `screens/I-phone-info.jsx` | IP1–IP7, IM1–IM8 and IM15: the Info page and screen, Logs, the Inspector, the details, Share |
| `screens/I-desktop-inspector.jsx`, `screens/I-phone-inspector.jsx` | IP8–IP11 and IM10–IM14, the recording |
| `flows/flow-I.js` | Flow I's steps and rows of frames |

Each card's rules are in `.rules.md` beside it.

## Diagnostics and the device link (flow D and flow A's Send to TV, the view `#link`)

| File | Holds |
|---|---|
| `data/diagnostics-samples.js` | The default check addresses, a provider's servers in a run with their results |
| `system/diagnostics-wizard.jsx` | The wizard «Diagnostics» in its drawer and sheet, what its three steps share, the discard dialog, the cards' stages |
| `cards/K26-diagnostics-provider.jsx` | K26, step 1: the provider, the check addresses, Run |
| `cards/K27-diagnostics-run.jsx` | K27, step 2: the progress, the head and a server's row, the run's list |
| `cards/K28-diagnostics-result.jsx` | K28, step 3: the summary, the failures by kind, Save and Share, the support link |
| `data/link-samples.js` | The TV at the other end, named or not, and the form before anything is typed |
| `cards/K38-device-link.jsx` | K38, Send to TV and Receive from TV: the form, the failures, the peer, what to send, sent, receiving, their containers |
| `screens/D-desktop-diagnostics.jsx`, `screens/D-phone-diagnostics.jsx` | DS1–DS5, DP1–DP3 and DM1–DM5, the diagnostics wizard over Settings › About |
| `screens/D-desktop-receive-from-tv.jsx`, `screens/D-phone-receive-from-tv.jsx` | DS6–DS8, DP4 and DM6–DM11, Receive from TV |
| `screens/A-desktop-send-to-tv.jsx`, `screens/A-phone-send-to-tv.jsx` | AS21–AS26, AP16 and AM24–AM34, Send to TV and a TV's QR read by the scanner |
| `flows/flow-D.js`, `flows/flow-A.js`, `flows/flow-A-steps-tv.js` | The flows' steps and rows of frames, flow A's Send to TV steps (flow A is shared with adding a config) |

Each card's rules are in `.rules.md` beside it. The Receive frames open K28's report and K31's preview, so the view
`#link` also runs the info files.

## Server selection (flow S, the view `#servers`)

| File | Holds |
|---|---|
| `data/servers-samples.js` | The providers, a provider's servers, the favourites, the advanced table's groups, the user's own servers to share, and the frames' choices |
| `system/servers-shared.jsx` | What the servers' cards share: the picked green and the selected row, the flag, a row's options and their menu, the list row, the rename field, the Auto row, the cards' stages |
| `cards/K8-ping-protocol.jsx` | K8, ping and protocol: the protocol's colour, the protocol line, the mark of a server that sends in the clear |
| `cards/K9-mascot-status.jsx` | K9, the status under the mascot: the shell area's card, drawn with the servers' pieces and on the homes here |
| `cards/K9-status-cause.jsx`, `data/connect-causes.js` | K9, why there is no VPN, under the state on every Home, and the words of every cause |
| `screens/S-causes.jsx`, `flows/flow-S-steps-causes.js` | The causes on every Home, in the tray and in the shade, and deleting the provider in use; the flow file adds the rows of flows L, B, T and W too. Windows retries with the tunnel gone and Kill switch off (proposal SS69, SP42, WS13, WS14). |
| `cards/K10-provider-choice.jsx` | K10, the provider choice: a provider's row and its one fact, Favourites, the head's actions, the list |
| `cards/K11-server-choice.jsx` | K11, the server choice: a server's row and its actions, the subscription summary, the count head, the list |
| `cards/K12-servers-table.jsx` | K12, the advanced servers table: a server line, the Auto line, the Automatic chip, a group's head, Favourites, the body |
| `cards/K29-share-server.jsx` | K29, Share a server of the user's own: the QR code, the link or the config with Copy, the system Share |
| `system/servers-homes.jsx` | The homes with a selected server that every flow's frames stand on — desktop simple, advanced, the phone — and the phone's sheet height |
| `screens/S-desktop-servers.jsx`, `screens/S-phone-servers.jsx` | SS1–SS16, SP1–SP13 and SM1–SM23: Home, the provider and server choice, the table, favourites, Share |
| `screens/S-desktop-send-to-tv.jsx`, `screens/S-phone-send-to-tv.jsx` | SS17, SS18 and SM24–SM26, Send to TV from a config's options (K38) |
| `flows/flow-S.js` | Flow S's head, labels and rows of frames |
| `flows/flow-S-steps-choice.js`, `flows/flow-S-steps-favourites.js` | Flow S's steps: 1–15, Home and the choice; 16–23, favourites, a server's options, Send to TV |
| `screens/S-update-refused.jsx`, `flows/flow-S-steps-refusal.js` | Refused update with servers (K11, approved 2026-12-28, #1348). SM103, SM104, SS68 and phone Home show a card. On tablet (TB58), simple desktop (LS36) and TV (TV212) the reply fits on the warning’s last line. Press the warning with the chevron for the drawer. On TV the warning takes no focus, stays visible as the shelf folds and ends in an ellipsis when cut. Details holds the full reply. K12 quotes it under the expanded group. Hover on either desktop for the full text. |
| `screens/S-no-servers.jsx`, `flows/flow-S-steps-no-servers.js` | Every Home and the first run while a subscription is in and has no servers; the flow file adds the rows of flows L, B, T and O too |
| `cards/K42-play-button.jsx` | K42's Play/Stop button (approved 2026-12-01 B-0605): its states in its look «Lens», hover, press, focus and disabled, what a screen reader says, and where it stands; its rules in `K42-play-button.rules.md` |
| `cards/K42-play-home.jsx` | K42, Home with Play (approved 2026-12-01 B-0605): the bottom bar with Play, the status at the top of the page, the countries strip, the provider chosen in the phone's head through a sheet, the desktop's providers' tree, the search |
| `cards/K42-play-home-pages.jsx` | K42's pages: the phone's at any width, the desktop's Standard window, the tablet in portrait — the TV Home's servers part at the `phone`, `pointer` and `portrait` densities |
| `screens/L-play-home.jsx`, `flows/flow-L.js` | LM1–LM11, LM14, LM15, LM20–LM25, LS1–LS4, LS8–LS11, LB1 and flow L: Home with Play in each state of Play, the providers' sheet and tree, the search, scrolled, a long press, a narrow screen, the Settings row, Reduce motion |

Each card's rules are in `.rules.md` beside it. Home with Play stands the TV's Home parts (K33) and the tablet's portrait
shell (K36) in its frames, so the view `#servers` runs those files too. The Send to TV frames draw K38's form, so the view `#servers` also runs
`data/link-samples.js` and `cards/K38-device-link.jsx`, and the proxy's frames (SS8, SM13) K22's drawer and sheet, so
it runs the info files K22 needs.

## Adding a config (flow A without Send to TV, the view `#add`)

| File | Holds |
|---|---|
| `data/add-samples.js` | A subscription's link over https and http, made-up configs for the editor, a link opened from outside, a routing profile, two subscriptions in full, more providers |
| `cards/K6-supported-formats.jsx` | K6, Supported formats: the toggle's line and what stands at its end, the formats by group, the docs link |
| `cards/K7-add-stepper.jsx` | K7, the stepper's seven steps: the config editor per step, Paste and QR, the fetch and its failure, the added subscription, the exit dialog |
| `system/add-shared.jsx` | What flow A's frames share on both platforms: the titles, a subscription's address row, a section of the details, a link's confirmation, the routing import, a subscription's details |
| `screens/A-desktop-add.jsx`, `screens/A-phone-add.jsx` | AS0–AS7, AP0–AP3, AP5, AP6 and AM0–AM7: the empty home and the steps |
| `screens/A-incoming-link.jsx`, `flows/flow-A-incoming-link.js` | AM45–AM50, AP18–AP19, TV209–TV210, a link over work in progress |
| `screens/A-no-servers.jsx` | AM37–AM44, AS28–AS30, AP17, TV189, TV190: a subscription that brings no servers, and a text step 1 cannot take |
| `screens/A-desktop-links-details.jsx`, `screens/A-phone-links-details.jsx` | AS8–AS17, AS27, AP7–AP12, AM10–AM20 and AM36: a link from outside, a routing link, a subscription's details |
| `screens/A-phone-scanner.jsx` | AM8, AM9, AM19, AM32, the «Scan QR code» sheet |
| `flows/flow-A.js` | Flow A's head, labels and rows of frames (its Send to TV rows are the view `#link`'s) |
| `flows/flow-A-steps-add.js`, `flows/flow-A-steps-links.js` | Flow A's steps: the stepper and the QR sheet; links from outside, details |
| `flows/flow-A-steps-no-servers.js` | Flow A's steps and rows for them |

Each card's rules are in `.rules.md` beside it. The QR row's TV codes (AM27, AM28, AM33) are in
`screens/A-phone-send-to-tv.jsx`, so the view `#add` also runs `data/link-samples.js` and `cards/K38-device-link.jsx`.

## Settings (flow N without the TV's and the tablet's rows, and flow V, the view `#settings`)

| File | Holds |
|---|---|
| `data/settings-samples.js` | The proxy's port and credentials, Standard's entries and providers, the countries, the servers the preview opens for, the rules of the tables and the text view, the apps and processes, a DNS server and records that do not read, the versions, the phone's rules |
| `system/settings-shared.jsx` | What the settings cards share: a setting row's text, the lead icon and the chevron, a list of field rows, the columns and stages, the routing rule helpers, and the small pieces of the lists and panels (a section, a chip, a choice row and list, a country's mark) |
| `cards/K13-settings-page.jsx` | K13, the settings page: the desktop tab strip, the setting rows and card, the phone's section overline |
| `cards/K14-interface.jsx` | K14, Interface: the segmented control, mode and engine, the selects, language, the balancer strategies, the General tab's rows |
| `cards/K14-interface-appearance.jsx` | K14: the theme swatches, the scale slider, Mimic to app, the picture picker's tile (Mimic's, K43's), the phone's INTERFACE group, and the phone's value rows for App theme, Interface scale and Mimic to app with their sheets and the desktop's scale select (B-0628) |
| `cards/K15-connection-hwid.jsx` | K15: the HWID — the switch, the number with copy and change, the two dialogs, the TV's rows |
| `cards/K15-connection.jsx` | K15, Connection: IPv6 and UDP, the phone's CONNECTION group with the kill switch, the Connection tab |
| `cards/K15-connection-tls-ping.jsx` | K15: the TLS fingerprint and the ping address, their rows, choices, sheet and drawer |
| `cards/K15-connection-updates.jsx` | K15: Download updates, the route's choices with the proxy field and the server |
| `cards/K15-connection-mode.jsx` | K15: the connection mode, the Proxy row and its panel, the Wi-Fi hotspot's switch, turning auth off |
| `cards/K16-routing.jsx` | K16, Routing: the card's specimens, drawn with the parts below |
| `cards/K16-routing-outcomes.jsx` | K16: the outbounds, a rule's named outcome and its picker, Catch All, the disclosure row, the Split tunneling link |
| `cards/K16-routing-standard.jsx` | K16: Standard — the routing mode, the list sections and their rows, the ads preset, the providers' rules, Priority, the toolbar |
| `cards/K16-routing-add-rule.jsx` | K16: the «Add rule» wizard's steps and footer in the drawer and the sheet, the toasts after an edit |
| `cards/K16-routing-groups.jsx` | K16: Advanced's ordered groups, a group's header, menu and profile state, Applies to, Delete and New group |
| `cards/K16-routing-preview.jsx` | K16: what applies to a server, the read-only preview |
| `cards/K16-routing-rules.jsx` | K16: the rules table and its rows, a rule's types and drawer, the toolbar, the text view, the Rules section |
| `cards/K17-geo-files.jsx` | K17, Geo files: the row that expands in place, a geodat's states |
| `cards/K18-split-tunneling.jsx` | K18, Split tunneling: the rule type, an app's row, the running processes and a typed name, the picker's body |
| `cards/K19-dns.jsx` | K19, DNS: a routing group's DNS section and its panel, Standard's DNS server section |
| `cards/K20-about.jsx` | K20, About: the versions, Support, Receive from TV, the open-source licences |
| `cards/K21-phone-routing.jsx` | K21, the phone's Routing screen: the link rows, the CONNECTION page, Advanced with its rule rows, bar and form |
| `system/settings-pages.jsx` | The settings window and page every frame over Settings stands on — here and in the diagnostics flow — on the desktop and the phone, the frames' samples and the cuts their scrolled pages stand at |
| `screens/N-desktop-settings.jsx`, `screens/N-phone-settings.jsx` | Settings on desktop and phone, including Disguise as app (NM60, NM86, NM87) and custom DNS records (NP58, NM93). With FakeIp off and Catch All direct, a DNS leak warning follows the description (NP63, NM106, proposal). |
| `screens/N-chain-back.jsx` | NM98, NP62, TV211, Back from a chain before Done |
| `screens/N-disguise.jsx` | NM99–NM105, the disguise question, the notification and Android VPN settings |
| `screens/N-routing-files.jsx`, `flows/flow-N-steps-84-86.js` | NM88–NM92, NM94–NM97, NP53–NP57, NP59–NP61, exporting and importing groups |
| `flows/flow-N.js` | Flow N's head, labels and rows of frames (its Android TV and tablet rows are the views `#tv`'s and the tablet's) |
| `flows/flow-N-steps-1-12.js`, `-13-43.js`, `-44-74.js` | Flow N's steps by number: the desktop's tabs; the phone's screens, Routing's groups, Download updates; the settings added after |
| `cards/K47-app-update.jsx` | K47, app updates (approved 2026-12-04, B-0149): the «new version» window by the install's source and its security variant, the GitHub build updating itself on Android — the leave to install, the download, Android's installer and the failures, the TV's screen, About's update row and its states, where the switch lives (K46); its rules in `K47-app-update.rules.md` |
| `screens/V-phone-update.jsx`, `V-desktop-update.jsx`, `V-tablet-update.jsx`, `V-tv-update.jsx` | VM1–VM19, VS1–VS4, VB1, VB2 and TV140–TV147 |
| `flows/flow-V.js` | Flow V, app updates: its steps, labels and rows of frames, the TV's and the tablet's among them |

Each card's rules are in `.rules.md` beside it, for K14–K16 beside the card's main file. The General tab ends in K30's
switches and the ping address falls back to the first of diagnostics' check addresses, so the view `#settings` also
runs `cards/K30-notifications.jsx` and `data/diagnostics-samples.js`. The TV's Settings frames (TV40, TV41, TV165, K35) and the tablet's (TB18, TB19)
draw the settings cards from the TV's and the tablet's files.

## Home and the shell (K1–K5 and K9, the view `#shell`)

| File | Holds |
|---|---|
| `system/shell-layout.jsx` | What every frame stands on: the boxes a drawer, a dialog, a sheet and a toast are placed in, the simple window's width and its slide under a drawer, a scrolled frame's end, the homes with no servers, and `Stage`, the stage a card shows its components on |
| `system/small-phone.jsx` | A small phone at a large text size: `SmallPhone`, a stage of 320 × 480 with Android's bars and its keyboard round any phone frame, and `LargeText`, which grows a frame's text as the system's text size does |
| `cards/K1-window-header.jsx` | K1, the window and the header: the logo and its art, the window controls, the bell, win-header, the iOS status bar, the phone's header and a pushed screen's header |
| `cards/K2-rail.jsx` | K2, the rail with the hotspot's item, the quick theme toggler, the phone's bottom navigation |
| `screens/O-saved-data.jsx`, `flows/flow-O.js` | OM27–OM29, OS5–OS7, opening saved data before Home. OS6 (approved 2026-12-29, #1384) focuses Try again beside Start over when Windows cannot open the key. A damaged file shows only Start over, without the password hint. |
| `cards/K3-empty-state.jsx`, `data/no-servers-reasons.js` | K3, the empty state, No servers; the same place while a subscription is in and has none, and the reasons it names |
| `cards/K4-status-bar.jsx` | K4, bottom-status-bar: the traffic bar, the status row and its details, the subscriptions' bar, the advanced footer, the connection mode's chip and line |
| `cards/K5-advanced-table.jsx` | K5, the servers table's measures and columns, its toolbar and head, the connection details |

Each card's rules are in `.rules.md` beside it. These files load right after the UI-kit's replicas, since every other card and
frame stands on them. K9, the status under the mascot, is `cards/K9-mascot-status.jsx` among the servers' files, so the
view `#shell` also runs those and what K15's connection mode and K22's proxy line bring with them. The area has no
flow of its own: every flow's frames show the shell.

## Notifications and the hotspot (flows U and H, the view `#notify`)

| File | Holds |
|---|---|
| `data/notify-samples.js` | The providers' announcements — with a live link and a link as text, at the 300-character budget in Russian and English, the advanced table's providers' —, the centres the frames open, the providers whose switches Settings shows; the app's own toasts in English, Russian and German, quoted from `lib/i18n` (B-0608) |
| `cards/K30-notifications.jsx` | K30, the notification centre: the announcement as an F8 inbox card, the centre and its drawer, the empty centre, the providers' switches in Settings |
| `screens/U-desktop-notifications.jsx`, `screens/U-phone-notifications.jsx` | US1, US2, UP1 and UM1–UM4: the centre over the home, the switches in Settings; US3–US7, the app's toasts read whole over the home and a board per locale (approved 2026-12-01 B-0608) |
| `screens/U-tv-notifications.jsx` | TV109–TV113, flow U's TV row: the toasts read whole over Settings › Routing and a board per locale on the stage (approved 2026-12-01 B-0608) |
| `data/notify-history-samples.js` | The history's samples (B-0651): the notices the app writes itself with their glyphs and tones, one history newest first and the same grouped by provider, the corner cases and the refusals, the notices' switches and the providers' list, Android's channels, the push toasts of a notice arriving in the app |
| `cards/K46-notification-history.jsx` | K46, the centre with history: the notice on the F8 inbox card, the flat history with Clear all and the grouping not taken, the phone's centre under the top bar, the Notifications and System notifications sections of Settings and the providers' sheet and drawer, Android's notification, its group in the shade and its channels page, the TV's centre as a section of Settings with its levels |
| `screens/U-phone-history.jsx`, `screens/U-desktop-history.jsx`, `screens/U-tv-history.jsx` | UM5–UM19, US8–US13, TV130–TV135: the history under the top bar with its head, a long history scrolled to its middle, the menu, the filter and one provider's history, the corner cases, the refusals, the grouping, the settings and the providers' list, the push toast, Android's shade and channels; the TV's Notifications section, its long history, its filter, its switches, its providers and its toast |
| `data/notify-link-samples.js` | The simple markdown's samples (B-0651): providers' raw texts beside the parts the card draws, a link that names another site, a link in a scheme the app does not open, the addresses the warning shows at each length, an http address, the shade's text |
| `cards/K48-notice-links.jsx` | K48, a notice's simple markdown and its guarded links: the link warning on F13 with an address scope, the TV's link screen with the QR code, the shade's plain text; the bubble (`LinkPeek`) and the scope (`AddressScope`) are the F8 and F13 replicas' |
| `screens/U-phone-links.jsx`, `screens/U-desktop-links.jsx`, `screens/U-tv-links.jsx` | UM20–UM24, US14–US16, TV136–TV138: markdown in the centre, a link's address on a long press, the pointer or the D-pad, the warning with the address on one line, two, or 2.5 lines scrolling down, the TV's link screen, the shade with a markdown announcement |
| `data/hotspot-samples.js` | The hotspot's network as first started, a long name and an edited one, the devices on it |
| `cards/K37-hotspot-page.jsx` | K37, what the hotspot's screen is built from: its words, its states and errors, the bands, the Share Wi-Fi code's text, the state's row, the network's row and panel, the block switch, Share Wi-Fi, the devices, the page |
| `cards/K37-hotspot.jsx` | K37, the card's specimens |
| `screens/H-desktop-hotspot.jsx` | HS1–HS7 and HP1, HP2: the hotspot's screen in the window, Windows only |

K46 and its frames load after K45, whose Android chrome (`ANDROID_FONT`) they draw on; K47 and flow V's frames load
at the end of every `from` list, after K46, whose Notifications section (`NotificationsSection`) K47 shows as the
place of its switch. K48 and its frames load after them, on K46's centre and shade.
Each card's rules are in `.rules.md` beside it; K30's rules write the 300-character budget as a number, a second copy
of `ANNOUNCE_BUDGET`, since Markdown cannot read the constant. The hotspot's files load among the settings cards,
after K15, whose connection mode carries the hotspot's switch; the homes the frames stand on are the servers' and the
settings', so the view `#notify` runs those too.

## The tablet (flow B and flow N's tablet row, the view `#tablet`)

| File | Holds |
|---|---|
| `cards/K36-tablet-stage.jsx` | K36's stage: the frame's geometry and the grid it takes from the TV at `touch`, the status and gesture bars, the keyboard's place, the stage, the band |
| `cards/K36-tablet-pages.jsx` | K36's pages: Home from the TV's parts with its head and the provider's menu, a page with its lead and scroll, Settings and Info, the Logs' toolbar, the portrait home |
| `cards/K36-tablet.jsx` | K36, the card's specimens and the grid's diagram |
| `screens/B-tablet-layout.jsx` | TB1–TB17, TB20–TB25, TB42, TB43: Home in landscape, its search, Settings, Info with Logs and the Routing Inspector, the drawer, portrait, the small landscape, Home in Reduce motion |
| `screens/N-tablet-settings.jsx` | TB18, TB19, flow N's tablet row: the proxy's panel and the licences in the drawer |

K36's rules are in `K36-tablet.rules.md`. The tablet's Home is the TV's (K33) at `touch` density, and its frames use
the TV's Home list and favourites from `screens/T-tv-home.jsx` and `T-tv-servers.jsx`, so the view `#tablet` runs the
TV's cards and those two frame files too.
