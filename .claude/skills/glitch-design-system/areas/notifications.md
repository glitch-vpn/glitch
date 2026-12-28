# Notifications (flow U)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Flow U — Notifications.** Frames in `design/cross-platform/screens/U-desktop-notifications.jsx` and `U-phone-notifications.jsx`; the step rules are
`design/cross-platform/flows/flow-U.js`. A provider's text has one place — the notification centre: the bell in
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

## Disguise on Android (proposal #61, NM103–NM105)

Only the ongoing notification remains. Android supplies the Glitch header. The VPN title is the live
state once, with traffic and Disconnect. A proxy keeps its mode and address. K14 names a VPN session
established under a disguise «VPN». The launcher alias never stands next to Glitch.
