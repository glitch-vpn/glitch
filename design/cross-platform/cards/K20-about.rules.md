# K20 · About — rules under the card

## Rows

- One list, not a card per version: an F19 block (surface, no ring, radius 8 on the desktop) on the page's column
  of 640 at the left edge. The rows Glitch, Core, Xray-Core and Mihomo are divided by border lines. A row is an F19
  value (SettingsGroupValueRow): the name in label-s muted-fg, the value under it.
- Core is the core's own version, its release tag (CoreVersions.core, for example v0.2.17). It is the first engine
  row, straight under Glitch, and it copies like the rest. It joins the block as it is: a short name, the version on
  one line of 16 — no wrap, and no smaller type. «Core» is a DRAFT for the copywriter.
- The version is what the core reports. For Xray-Core and Mihomo it is the Go module version, for example
  v1.260327.1-0.20261021115930-1b1647cd9ddf, with no spaces. So it stands on a second line under the name (the bare
  version, code-s strong-muted, with no word «ver.»), wraps at a token edge (after / . : ,) onto as many lines of 16
  as it needs, and is never cut or shortened. Copy is an F1 ghost icon-btn (28 on the desktop, 32 on the phone) on
  the name's row, at the right edge. The whole line is copied.
- An engine that reported no version shows «—» in muted-fg, and there is nothing to copy: no button. An old core
  that reports no tag of its own has no Core row at all, and no «—».

## Copying

- The response is the icon itself, with no F8 toast: copy becomes check in accent-green for 1s and returns, the F1
  «Copied» state (settings.about.copied is its aria-label).
- Simple and advanced are the same. The status bar on simple is as in SS1.

## Support

- The way into diagnostics for a provider's support (K26–K28): a «Support» row with an F1 secondary «Collect
  diagnostics». The row starts nothing. The run begins only with «Run» in the wizard.
- Desktop — 24 under the versions, in the same column: an F19 block of one row of 40 (density desktop) —
  support_agent, «Support», a button of 32 at the row's right inset. Simple and advanced are the same.
- Phone — the ABOUT section at the end of the settings home: an F19 group of one row of 48 — support_agent,
  «Support» and an F1 secondary compact 32 at the right edge.
- «Collect diagnostics» opens the «Diagnostics» wizard: an F12 drawer on the desktop, an F6 sheet with no × on the
  phone.

## Receive from TV (B-0473, K38)

- What the TV sends — a diagnostics report, logs, Routing Inspector routes — is received here: an F19 link row,
  devices, «Receive from TV», › 12, in its own block 24 under Support. 40 on the desktop, 48 on the phone. It opens
  «Receive from TV» (K38): an F12 drawer on the desktop, an F6 sheet with no × on the phone.
- Why About: it is the only place on all three shells (simple has no Info), and the TV sends what support needs.
  Its report is collected in About › Support on the TV itself. A block of its own, not a second Support row: a
  button and a › in one block make two right edges (the same decision as the licences).
- Rejected: Info — simple has none, and received logs would read as this device's logs. The add sheet — this is not
  adding a config. A button in the Home header — a rare action in the most expensive place.

## Open-source licences (B-0158)

- The way in is an F19 link row (description, «Open-source licences», › 12) in its own block, last in About, 24
  under the Receive from TV block (K38): 40 on the desktop, 48 on the phone. Rejected: a row in the Support block —
  a provider's support and the app's own licences are different things, and a button and a › on one block make two
  different right edges. A row in the version list — those are value rows, and a link there reads as another
  version. Last, as «Legal information» in Android and iOS settings: reference material at the bottom.
- The container is the one any reading uses: an F12 drawer «Open-source licences» on the desktop in both modes
  (advanced the same as simple), an F6 sheet with no × on the phone (the description icon, up to 80% — 675), on a
  tablet in landscape an F12 drawer by touch (K36), on TV a screen under Settings with a back button (K32). Not the
  notification centre: the right sheet on the phone is that centre's only exception (K30).
- On top, one line of body-s muted-fg, «This app as a whole is licensed under GPL-3.0», and an F1 external link
  «Source code» ↗ — the browser at this version's tag on github.com/glitch-vpn/glitch (the core and the engines, at
  their pinned refs). The built app links Mihomo and sing-tun under GPL-3.0, so it is distributed as one work under
  GPL-3.0, and the GPL requires a path to the corresponding source. The app's own sources stay MPL-2.0 — that is the
  App row below, and «as a whole» says why the two do not conflict. The words «combined work» are not written: a
  legal term, and it adds nothing for the reader. Where the line does not fit in a language, the link wraps under
  the words. TV has no browser: the address is a code-s line under the words. A DRAFT for the copywriter.
- The list is sections 24 apart: an overline over one F19 block (App, Core and engines, Fonts and icons, Flutter
  packages). A row is the name (row-title) and the licence on a second line (an SPDX identifier, body-s muted-fg:
  it is a name, not a config value, so not code-s), › 12. Groups run from one's own to the rest. Inside the engines,
  as in About. Fonts, as in the type. Flutter packages, by name. Wintun is only in the Windows build.
- Flutter packages come from Flutter's licence registry (LicenseRegistry), a long list (transitive packages and the
  Flutter engine's libraries too). The registry gives text only: the code names a row's licence from the text. A
  package with several texts lists all of them, comma-separated.
- No search. The screen is reference, opened rarely, and then to scroll or to find one known name. Groups with
  overlines, in name order, find it by scrolling. A search field would put a keyboard and a second focus on the
  phone for a hundred rows. The standard licence screens on Android and in Flutter (LicensePage) do without one.
  The row count is not put on the overline either: the scroll and the fade show the length.
- The long list scrolls as a whole. In the drawer, the body under the header (a thin scrollbar on hover and while
  scrolling). In the sheet, the body under a fade of 36, and the header stays. The GPL line scrolls away with the
  list.
- A licence's text is the next step of the same container. There is no second one: ← and the component's name as
  the title (the drawer; on the sheet, ← in the icon's place), paragraphs of body 14/20 strong-muted, 12 apart,
  wrapping whole, with no field and no cut. The body scrolls. Several licences of one package follow one another,
  with a border line and 24 between them. A paragraph's indent from the registry is 16 per level. A centred
  paragraph is set to the left. There is no separate SPDX line above the text: the text's first line names it. Back
  is ←, the system Back, and on TV the back button in the bar.

## Telegram group (B-0687)

- The community's Telegram group, https://t.me/glitch_vpn_client: an F19 link row, telegram, «Telegram group»,
  ↗ 12 (`arrow_outward`: the row leaves the app). A tap hands the address to the system, which opens Telegram or the
  browser, as «Source code» does; the app never opens a connection to it. 40 on the desktop, 48 on the phone and the
  tablet. Simple and advanced are the same. Every About frame shows the row. NS23, NP38, NM61, TB36 and TV165
  draw it on its own, and so do the specimens above.
- Where: the licences' block is the app's own links, the group's row over «Open-source licences», one block,
  About's last. Two link rows share one right edge, so one block is right here, where a button and a › were not (Support,
  Receive from TV); the licences stay last, as legal information does. Rejected: a block of its own between Receive
  from TV and the licences — a fifth block of one row on a page that is already a stack of single rows; a row in the
  Support block — the group is not a provider's support and a button stands there; the top of About — the page's
  first place belongs to the versions and the update row, and a community link is reference, opened rarely.
- The label: «Telegram group» — Telegram's own word for what opens, and the glyph is Telegram's mark. Rejected:
  «Community» with Telegram on a second line — two lines for one fact; «Join us on Telegram» — a call to action, a
  chat voice, not a settings label; «Telegram channel» — a channel is read-only in Telegram, and this is a group where
  people talk; the address as the row's value — the label and the glyph already say where it goes.
- TV: no browser is assumed, so nothing is handed to the system. After the versions, a value row to read, with no
  focus: «Telegram group» over t.me/glitch_vpn_client in code-s strong-muted, typed into the phone's Telegram or
  browser — as the licences' «Source code» is written out on the TV. Among the reading rows, before the rows the
  D-pad walks, so it is always on screen: a row with no focus at the list's end would wait below the fold for a
  focus that never comes. Rejected: a row with › opening a screen with the group's QR code for the phone, as the
  self-update's refusal does (TV147) — a screen and a focus stop for an address of 22 characters a person reads off
  in a glance.
