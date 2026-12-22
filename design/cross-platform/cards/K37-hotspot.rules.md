# K37 · Wi-Fi hotspot (Windows) — the rules under the card

## What it is, and where it turns on (B-0486, DRAFT)

- Windows only, desktop only. The hotspot is Windows Mobile Hotspot. It runs while its switch is on, whatever
  the tunnel does (the person's decision, 2026-11-16): a server change drops the tunnel for a moment, and the
  Wi-Fi must not drop with it. Tunnel up — the devices' traffic goes through it and the user's routing, as
  before. No tunnel — the «Block connections without VPN» switch on the screen decides: on (the default) — the
  Wi-Fi stays, there is no internet, and the devices' traffic is dropped; off — the devices go out to the
  internet directly, with no VPN.
- The «Wi-Fi hotspot» switch (wifi_tethering) is the last row of the connection-mode block on the Connection
  tab, in simple and in advanced (K15, NS14): under the mode row, and in proxy mode under the Proxy row. It
  works in any mode: in Proxy and System proxy there is simply no tunnel, and the same block switch applies
  (NS12, NP35 — the toggle is available). The row holds only the toggle (the rule «A setting's own controls»):
  the name, the password, the block and the devices live on the hotspot screen. No description: «Wi-Fi
  hotspot» is the term, and where the row sits says that it shares the VPN.
- Where Windows will not give a hotspot, the toggle is locked and off the same way, and the reason is a second
  line, a few words: no Wi-Fi adapter — «No Wi-Fi adapter» (NS15); by what Windows tethering allows — «Not
  supported by the Wi-Fi adapter», «Turned off by your organization» (group policy, NP36), «Not available in
  this edition of Windows». The reason is always written, as with Auth when it is locked (K15).
- Rejected: its own block under the mode block — a block of one row reads as a separate setting; a row in the
  advanced connection-settings block — simple would not have it; a row with a value and a › into a drawer —
  the hotspot has its own screen in the navigation, and a second way into the same fields is not needed (so
  the person decided). Also rejected, from before: the hotspot only while the VPN is connected, started and
  stopped with it, the switch locked in the proxy modes as «Only in VPN mode» — a server change would drop the
  Wi-Fi, and it would have to be started again from Settings.

## The screen (HS1–HS8, HP1, HP2)

- While the switch is on, the rail shows a wifi_tethering item before Settings (K2), in simple and in
  advanced; it opens the screen. The layout is a settings page: a column of 656 at the left, an inset of 16 (K2),
  F19 blocks 24 apart; in simple, the status bar at the bottom, as everywhere. No title, as on Home and Info:
  the rail item names the place.
- The first block is the hotspot itself: a state row, then the network as one F19 facts row. The state row is
  «Wi-Fi hotspot» with no icon: the block's rows start at one edge, and wifi_tethering already carries the
  rail item (rejected: an icon on each network line — the name and the band have no glyph of their own in the
  font, and a new vector just to line them up is not worth it); the state on a second line, in its own colour,
  like a K22 status: «Running» (accent-green-fg: the tunnel is up), «Running without internet» (warning-fg: no
  tunnel, the block is on, HS3), «Running without VPN» (warning-fg: no tunnel, the block is off),
  «Starting…» (warning-fg), «Couldn’t start: Wi-Fi is off» (danger-fg). With no tunnel the state row says what
  the devices get, not what the VPN is doing: that the VPN is off is on Home and in the status bar, and here
  what matters is whether the guests have internet and whether it goes around the VPN. Rejected: «Running, VPN is
  off» — it does not say what the devices get; «No internet: VPN is off» — it loses that the hotspot is
  running; a warning icon on the state — an F19 row's icon takes the label's colour, and the word carries the
  tone. The reasons come from Windows' tethering status: «Wi-Fi is off», «Wi-Fi adapter is busy», «No Wi-Fi
  adapter», otherwise the message Windows gives with the status.
- At the end of the state row, one action for that state, an F1 secondary 32 (--control), in every state:
  running — with or without a tunnel — «Share Wi-Fi» with qr_code: the network is on the air, and it can be
  joined at any time; starting — the same button at 0.4, so the row does not change when the network comes up
  (a few seconds: after the switch goes on, and after Save in the network panel); it failed to start —
  «Retry», which starts it again.
- The «Block connections without VPN» switch is the block's third row, under the network: F19 at 40, a label
  and an F3 toggle, and a press anywhere on the row switches it; on by default. On — while there is no tunnel
  the devices keep the Wi-Fi with no internet; off — they go out directly, with no VPN; tunnel up — it changes
  nothing. A toggle is allowed on the row (the rule «A setting's own controls»); no description — the label
  says it, and what the devices are getting now is on the state row. The label is the standard term: it is
  what Android calls the same switch for its own device (NM50). Rejected: «Kill switch» — in the app that is
  the device's own switch (K15, Android), and here it is the hotspot's guests; a row in Settings › Connection
  next to the hotspot switch — the hotspot has its own screen, and every setting of it is on that screen; a
  choice of three (block, direct, turn the hotspot off) — turning the hotspot off when the tunnel drops is the
  thing already refused; off by default — a guest would slip past the VPN, unnoticed, on the first server change.
- While the kill switch is on (K15) the guests too go out only through the VPN, so the switch is held on and disabled,
  with «Kill switch is on» as its line, as the hotspot's switch in Connection writes its reason (HS8; the person's
  q179, 2026-12-10, approved 2026-12-10 B-0701).
- Share Wi-Fi is secondary, not primary (the person's second review, 2026-11-16: a primary on this screen is
  too loud). The place is unchanged, at the end of the state row: the button shares what is on the air now,
  and it stands where the state says that; the action slot is now the same kind in every state — secondary,
  like Retry — and the row does not change weight when the hotspot drops or comes up. The screen's emphasis is
  the hotspot block itself: the state in its colour, and the network under it; no aberration on this screen.
  Rejected: a secondary at the end of the network facts row — the whole facts row is one target, and a button
  in it would be a target inside a target; a full-width secondary under the block — a settings page has no
  such button, and it would break away from the state; a button in the window's header — only the window's
  ghost buttons belong there, not a screen's action; the QR on the screen itself — a square of 240 and the
  password always in view, including while the screen is being shown; an icon-btn qr_code with no word — the
  action cannot be read; Share Wi-Fi during start or on an error too — the code would point at a network that
  is not on the air.
- The network is one entry, an F19 facts row (SettingsGroupFactsRow; the person's second review: three rows
  with three › into one drawer read as three settings). One line per fact: the label in label-s muted-fg, in a
  column as wide as the longest label, then 16, then the value — Network name in body 14/20 fg, Password
  «********» in code 14/20 (the whole password is read in Share Wi-Fi or in the panel), Band as the band's
  word; lines 4 apart, padding 12, one › on the right, at the centre of the row. The whole row opens the
  «Wi-Fi network» panel on this same screen (HS6); hover is surface2 on the whole row (HP1). With a single
  band there is no Band line. A long name (32 bytes) wraps in its own column and is not cut.
- Why a facts row: the name, the password and the band change together in one panel, and they have one entry;
  the values would not fit on a single second line («a single Network row» was rejected last round) — in the
  facts row each has its own line, and there is one ›. The variant is added on the F19 card and on its
  replica; it is not redrawn on the screen. Rejected: «Edit» (F1 secondary compact) on an overline above the
  values — in the system «Edit» turns on editing a list in place (ListEditButton, «Edit / Done»), and here it
  would open a drawer: one word, two meanings; and a facts block with no target of its own would not show a
  hover; three F19 value rows with no › and one «Change» row under them — four rows and an extra level; one
  «Wi-Fi network» row with the values separated by commas on the second line — the password and the band do
  not fit on one line, and a comma between different data is forbidden (S2 «Separators»); columns of «label
  above the value» on one row — a long name wraps to three lines in a narrow column, and in German the labels
  are wider than their values. No fields on the screen (the rule «A setting's own controls», 2026-11-16). No
  hotspot switch on the screen either: turning it off there would take the screen out from under the pointer,
  and one setting would have two controls.
- Rejected before, and it stays rejected: a display title «Wi-Fi hotspot» above the block — it repeats the
  rail item; a SettingCard with the status in its header — a second level of container; the state as a label
  with an icon in the state's colour — an F19 row's icon is always the label's colour.

## The «Wi-Fi network» panel (HS6, HP2)

- Built like the Proxy panel (ProxySettings, K15): an F12 drawer on the right, over the hotspot screen (×,
  Esc, the scrim), one F19 block. Network name is a value row: under the label, an F2 app-input the full width
  of the row, with a message line; up to 32 bytes of UTF-8 (Cyrillic is 2 bytes a letter), from 80% a byte
  count on the message line, at the limit an F2 warning, and further input is not taken. Password is a value
  row, an F2 field in code on one line, hidden as «********» until show is pressed; at the right of the label
  row, visibility, reset (a new password into the field) and copy, and the button itself confirms the copy.
  WPA2, from 8 characters: shorter, and the error «At least 8 characters» shows once focus leaves; no open
  network. Band is K14 segments on a plate at the end of the row, and only the adapter's bands.
- One panel for the one entry: the network facts row opens it with focus in Network name (HS6); HP2 is the
  password already being edited, focus there. Rejected: a panel per fact — a name and a password changed
  together would be two panels and two restarts.
- Where it differs from Proxy is the footer: an F1 secondary «Save», full width, at 0.4 until something has
  changed and while a value is in error. Windows restarts a running hotspot on every write of the name, the
  password or the band, and every device drops; Save writes them all at once, one restart: «Starting…» on the
  state row, the devices connect again, and after a password change only the ones that were given the new one
  (Share Wi-Fi). Rejected: writing when focus leaves, as Proxy does — a new name and then a new password would
  restart the hotspot twice. Close without Save (×, Esc, the scrim) and the edit is not applied, with no
  dialog, as on the Ping address panel. The password is generated on the first start: 12 lowercase letters and
  digits, with no lookalikes (0 o, 1 l) — it gets typed on a remote. The default name is «Glitch» and four
  characters, so two computers can be told apart.

## Share Wi-Fi (HS7)

- «Share Wi-Fi» opens an F12 drawer, «Share Wi-Fi», over the screen (×, Esc, the scrim; no footer). At the
  top, a K29 code (QrCode): 240, centred, dark modules on a light ground in every theme, a quiet zone of 20.
  The code holds the standard join string a phone camera reads: WIFI:T:WPA;S:<name>;P:<password>;; — the
  characters \ ; , : " in the name and the password are escaped with a backslash.
- 24 below, one F19 block: a Network name value row — the name in body fg; a Password value row — the whole
  password in code 14/20 fg (one step above code-s: it is read off the screen and typed on a remote), wrapping,
  never cut. Each has copy at the end of its label row, and the button itself confirms the copy (F1
  «copied»), with no toast. No caption on the code: the QR square says what it is.
- The code and the password show only on a press, and only while the drawer is open; they leave the screen by
  a camera, a copy, or someone else's eye — as a K29 link does. The previous round rejected the QR («not
  asked for; a TV will not read it»); the person wants it: a guest's phone joins by camera, a TV by the name
  and password under the code.

## Devices

- DEVICES is an overline, and the end of its row reads «3 of 8» (body-s muted-fg): how many of the 8 are on
  the network, by Windows' count — a blocked device on the network takes a place too. A device row is an F19
  of 48: devices at 16, the host name from the lease in row-title («Unnamed device» when there is none), and
  on the second line the address and the MAC in code-s, two slots 8 apart, no separator; at the end, an F1
  secondary compact «Block». The row itself does nothing and does not highlight.
- Windows cannot disconnect a device, so the block is ours: the device's traffic is dropped and it stays in
  the list after the others — a block icon, and on the second line «Blocked» and the MAC — and «Unblock»
  brings it back. The block list is kept: a blocked device stays visible even off the network, and is dropped
  again when it connects.
- Nobody there — one row, «No devices connected», body muted-fg, and no block (HS2). With no tunnel the
  devices stay on the network and in the list, with the count, as usual (HS3). While the hotspot is not on
  the air (starting, or it did not start) there are no devices: only blocked ones stand, with no count, and if
  there are none of those either, the section is absent (HS4, HS5). Rejected: a ⋮ whose only item is Block —
  a menu of one item; a block icon with no word — an action that cuts a device off has to have a name.
