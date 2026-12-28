# K15 · Connection — rules under the card
Status: approved 2026-12-09 B-0186

## Connection mode (B-0030; the block and the panel approved 2026-12-17, #34)

- How the app carries traffic. VPN — the tunnel. Proxy — a local SOCKS and HTTP port through the chosen server,
  with no tunnel. System proxy — the same port, written into the Windows system proxy. Android has no system
  proxy — only VPN and Proxy. Windows has all three, and a TV the VPN alone (below). The mode is a setting of both depths: the first block of
  Connection — the desktop tabs in simple and in advanced, the phone's CONNECTION section, the tablet's Connection
  section. Its own F19 block, 24 above the other connection settings.
- A «Connection mode» row (the lan icon) with K14 segments on a surface2 plate (F19 is a filled container). On the
  desktop the segments are 28 at the end of the row, like Engine. On the phone the row is a tall F19: the label on
  a line of 24, and 12 below the segments at the full width — the label and two segments of 88 do not fit a row of
  310. A choice applies at once. While connected — a reconnect in the new mode, with no dialog. Rejected: the
  label «Mode» — the phone's home already has Mode (Standard / Advanced) in INTERFACE, and two «Mode» rows on one
  page read as one setting. A value row with a sheet — three options are visible and change with one touch.
- What is the setting's own does not go in the list (the rule «A setting’s own controls»): the row keeps only the
  mode's segments. In a proxy mode, one «Proxy» row under it (the devices icon). On a second line, what is in
  force — the address for apps in code-s and, 8 after it, «Auth» or «No auth» (two slots, no separator mark: the
  brief's «127.0.0.1:10808 · Auth» is written without the «·», by S2 «Separators»). › 12. The whole row opens the
  «Proxy» panel: an F12 drawer on the desktop, an F6 sheet with no × on the phone, a touch drawer on the tablet.
  Rejected: port, login and password fields in the list — that
  was the first drawing, and the person rejected it.
- The panel is one content everywhere (ProxySettings). An F19 block: Port — a value row with an F2 field in code
  on one line, and a message line («Port in use by another app» in danger). Auth (key, a toggle) — on by default,
  and the login and the password are generated on the first launch. While it is on — Login with copy, and Password
  with reset (generate again) and copy. The password is visible whole — it is typed into another app. There is no
  footer: a field is written when it loses focus, and a choice applies at once, as in DNS. The words are the same in
  Standard and Advanced, with no description: each label is the field's own term.
- System proxy asks for no login (the person, 2026-12-17, #34): the panel is Port alone, the row's second line is the
  address alone, and the access panel (K22) holds the address with no Login and no Password. Windows' proxy settings
  have no place for a login, so browsers would ask at every start and other programs would not connect. Proxy keeps its
  login, on by default, and what was set for it is there again when the mode returns. Any program and any user of the
  computer can use the port while System proxy runs. Rejected: Auth locked off with a reason, or a line in the panel
  — a control that never does anything in this mode, and a warning with nothing to press.
- The proxy is open to this device alone, at 127.0.0.1, and the panel does not say so: the address stands on the row
  that opened it (the person, 2026-12-17, #34). The choice of a network, «Listen on», waits for after v1 with
  everything that was drawn and decided for it: `design/explorations/34-listen-on.html`.
- Turning Auth off asks: a neutral F13 dialog (the key icon) «Turn off auth?», «Any app on
  this device can use the proxy.», Cancel and Turn off (NM48, over the sheet). Neutral: nothing is lost, and it
  turns back on with the same login and password.
- Windows: the last row of the mode's block is a «Wi-Fi hotspot» switch (B-0486, DRAFT), under the mode's row and
  the Proxy row, in simple and in advanced. Only the toggle: the network, the password, the block without a VPN
  and the devices are on the hotspot screen (K37), which the navigation shows while the switch is on. It works in
  any mode. In Proxy and System proxy there is simply no tunnel, and what the devices get is decided by the block
  switch on that screen. Where Windows does not offer a hotspot — the toggle at 0.4 and off, the reason on a
  second line. The detail is K37.
- Android, the block: when the app's network reports blocked (onBlockedStatusChanged) in Proxy mode, or the last
  VPN session saw lockdown, 8 under the segments — a warning, warning 12, warning-mark, and «Block connections
  without VPN is on» in body-s warning-fg (NM50). That is the name of the system switch the person looks for. The
  Kill switch row below (↗) opens the system VPN settings. Rejected: a ContentWarning F5 inside the row — a card
  inside a card. A toast — the state is standing, and a toast would leave before it was read.
- Windows, the kill switch on in a proxy mode (#34, approved 2026-12-17): the same warning as the mode row's second line, «Kill
  switch blocks the proxy» (NS30 simple, NP43 advanced). The block lets out the VPN service alone, and a proxy runs in
  the app, so nothing would connect. The words say the consequence, since the Kill switch row below already says it is
  on. The mode can stay chosen: turning the switch off needs no second step. Rejected: the modes' segments locked while the switch is
  on — the person could not prepare the mode, and a locked segment is a look the control does not have; turning the
  switch off from the warning — the protection would go in one press (the person, 2026-12-17).
- The port's message stands as its row's second line, in danger, with the field's ring (#34). Another app holds the port:
  «Port in use by another app» (NS31, NM63). A number an app cannot take: «From 1024 to 65535», and it is not stored. The
  field takes digits alone, and left empty it returns to the number in force. The app tries the port when the panel
  opens and when the field loses focus, unless its own session holds it. A taken port is stored all the same, since the
  other app may be gone by the next Connect, and the app never moves to another port by itself: the apps set to this
  one would lose it.
- What Login and Password take (the person, approved 2026-12-22, #828): A–Z, a–z, 0–9 and - . _ ~, the characters a URL leaves as
  they are, so «Copy as URL» (K22) and the value typed by hand agree. A field that leaves a character out says so on its message line, F2's warning: «Latin letters, digits and
  - . _ ~», in Russian «Латинские буквы, цифры и - . _ ~», in warning-fg and the ring in warning-mark (NS36, NM65, TB40). A warning, not an error: the value it holds is good and
  is saved. The line stays when the field loses focus, so whoever types looking at the keys still meets it, and goes when
  the field is entered again, with a new password, or as the panel closes. Its 16 are reserved under both fields, so
  nothing moves. Rejected: the words always there — two equal lines in a panel whose values are generated, read by people who never type
  one. The character kept and the value refused as an error — a field with nothing saved in it, and a second step to put it
  right. A toast — far from the field, and gone before the next look. The dropped character named — a paste drops several.
- Connect refused in a proxy mode reads as every refused Connect: the error, and its cause under the state (K9; approved 2026-12-24, #1068). The port
  taken — «Port 10808 in use», Change port (SS40, SM56). The kill switch — «Kill switch blocks the proxy», VPN mode (SS41). Windows — «Windows
  refused the system proxy», Proxy mode, a policy of the organization, or the app running as another account than the
  desktop's (SS42). Rejected: one wording for every refusal — the three have three ways out;
  a standing line under the mode for Windows' refusal — the app learns it only when it writes, and a policy may
  change between two attempts.

## No proxy mode on the TV (approved 2026-12-22, #34)

- The phone, the tablet and the desktop have the modes; a TV has the VPN alone (the person, 2026-12-22). The proxy is open
  to its own device only, and what a TV runs has hardly a place to enter one: the video apps have none, Kodi and a few
  browsers do, and the VPN carries them already. A port and a password typed with a remote are a poor way to get there.
- So the TV's Settings › Connection has no Connection mode and no Proxy row (K35, TV158), its Home, its servers' rows and
  its Exit dialog have the VPN's words alone (K9, K32, K33), and Connect on a TV is never refused for a proxy's reason.
- A TV that receives settings from another device, or restores them, stays on the VPN: the mode in them is not taken,
  and nothing is said, since the TV shows no mode.
- Rejected: VPN and Proxy on the TV as on the phone, the first drawing, with the proxy's settings in the column and the
  port in the typing overlay. What is given up with it: the few programs that take a proxy, and a TV where another app has
  to hold the VPN. A Connection mode row with VPN as its one value — a choice of one.

## The kill switch in a proxy mode (approved 2026-12-22, #34)

- A proxy mode promises no protection from leaks, and the kill switch belongs to the VPN alone (the person, 2026-12-18), so
  a proxy mode does not offer it. But the block holds until the switch is off, and Connect's toast says to turn it off, so
  its row stands while the switch is on and only then: under the mode's block, with the warning in the mode's row (NS30
  simple, NP43 advanced). Turned off, the row leaves in 200 ms, at once under Reduce motion, the warning with it, and the
  focus goes to the chosen mode (NS12 simple, NP44 advanced). To turn the switch on again is to choose VPN first.
- The phone and the tablet the same: Android's row stands only while Android reports the block (NM50), and is not there
  otherwise (NM64, TB19).
- Rejected: the row always there and locked while off, with a reason — a control that never does anything in this mode, which
  System proxy's Auth was rejected for, and a switch still shown where it is not offered. No row at all, the warning ending
  in a «Turn off» link — the protection goes in one press beside the modes (the person, 2026-12-17), and the toast «Kill
  switch stays on after a restart» has no row to show. No row and no way out — with the switch on neither the proxy nor the
  internet works, and Connect's toast points at nothing. A dialog on choosing a proxy mode — the block is the whole PC's and
  another account can turn it on later, so the way out in Settings is needed all the same. The first three are played in
  `design/explorations/34-proxy-kill-switch.html`.

## The line under the mode (approved 2026-12-22, #34)

- In a proxy mode, in Standard alone, the mode's row says «Apps that don't use the proxy connect directly», one line for
  Proxy and System proxy (NS12, NS35, NM64, TB19), in body-s muted-fg where the warning stands: the row's second line, or 8
  under the phone's segments. A warning takes its place (NS30, NM50). No segment's name says that the rest of the traffic
  goes past the proxy, which is what a person coming from the VPN gets wrong. VPN has no line, Advanced none, since there the
  term says it (NP44).
- Rejected: a line each — «Only apps set to use it», «Only apps that use Windows proxy settings»: two strings for one
  fact, and the second does not fit the row in Russian. A word on leaks or protection — a warning on a mode the person
  chose, and it frightens without saying what to do. No line — the names alone leave the mistake standing.

## Disable IPv6 in a proxy mode (approved 2026-12-22, #34)

- In Proxy and System proxy the Disable IPv6 row stands with no line under it (NP35, NP43, NP44), on the desktop, the phone
  and the tablet alike; the row takes a one-line row's height, 40 on the desktop and 48 on the phone. In VPN it says
  «Prevents IPv6 leaks» as before. The switch still refuses IPv6 sent through the proxy, but the other programs' IPv6 goes
  direct, so the line would promise what a proxy does not do (the person, 2026-12-18: a proxy mode promises no protection
  from leaks).
- Rejected: the line kept — a promise about traffic the proxy never carries. The row gone with it, as Kill switch's — the
  switch works in a proxy mode, and hiding it would hide a setting in force. Another line for a proxy mode — Advanced does
  not explain what the label says.

## HWID (the person, 2026-12-25, #1179)

- The number a provider's device list and its support go by, shown where it is shared, in Advanced as before (NP47,
  NM75). One tall F19 row: person_alert, «Share HWID with providers», its line and the F3 toggle; 12 under them the
  number in code-s, and at the end of its line two F1 ghost icon-btns 8 apart, change (reset) and copy, in the order the
  proxy's password has them. The number is 32 characters, or 36 with dashes when it was made earlier. It starts
  level with the row's text wherever it and the buttons fit so on one line: the desktop (NP47), the tablet, a phone from 399
  wide. On a narrower phone it starts at the icon's edge (NM75, 390), which holds 32 characters on one line from 371.
  It is never cut: narrower still, or in a larger text size, it wraps, at its dashes when it has them (NM81). Only the switch's line toggles;
  a press on the number's line outside its buttons does nothing.
- reset is the glyph of a new value on this card already (the proxy's password, K37's), so the font needs nothing new. The
  button's name, for the tooltip and a screen reader, is «Change HWID», copy's is «Copy».
- Copying is confirmed by its button: check in accent-green for 1 s (NP48). Changing asks first; then the new number is in
  the row and the change button shows the same check (NP50, NM77), since two rows of random characters do not tell a
  person that anything changed. A write that fails says so in the app's usual error toast, and the number stays.
- Changing asks in an F13 dialog, destructive (NP49, NM76): the old number does not come back, and every subscription
  at its device limit gets no servers until the old device is removed at the provider. The body names that step. Switching
  off asks in a neutral one (NP51, NM78): it switches back with the same number. Turning on asks nothing.
- Not shared (NP52, NM79), the number stays, in muted-fg, with both buttons: the provider still lists this device, and the
  number is how to find it there.
- On the TV two rows, since a row there does one thing (K35).
- Rejected: two rows, the switch's and a value row «HWID» — it says HWID twice, is taller and reads as two settings. The
  number in place of the line under the label — it does not fit beside two buttons and the toggle on a
  phone. The number behind a › — copying it takes one press more, and it is there to be read. The number hidden while
  the switch is off, as the proxy's login is with Auth off — see «Not shared». A toast after a change or a copy — the button
  says it. The old number in the dialog — the row shows the one in force, so the other is the old one at the
  provider. Making a new number with no question — the first notice would be a subscription without servers.

## Desktop

- The Connection tab is in both modes: the connection mode first (above), and in advanced, 24 under it, an F19
  block (K13) of the connection settings. The HWID (above), then two rows with a description — an icon, the label, under it a
  description in body-s muted-fg, an F3 toggle at the end. The row is 48. In simple the tab holds only the mode.
  The other values, set in advanced, stay in force (B-0368). Rejected: the mode on the simple General tab —
  changing Standard / Advanced would move the setting between tabs.
- A description is one short line: the HWID «Lets providers enforce device limits», IPv6 «Prevents IPv6 leaks»,
  in VPN mode alone (above). Disable UDP has no description, only a line in danger — «Breaks QUIC, DoH and WebRTC».
- By default HWID is on, and IPv6 and UDP are not disabled.
- Under Disable UDP — «TLS fingerprint» (B-0132, DRAFT): a row with the description «Replaces the one each server
  sets», and at the end a K14 select of 200 × 32. By default «From the server» — each server takes the fingerprint
  from its own link. Then the engine's uTLS names (fingerprintsFor). With Engine Auto — the ones Xray-Core and
  Mihomo share (chrome, firefox, safari, ios, android, edge, 360, qq, random, randomized), so the choice holds on
  either engine. With an engine pinned — its list (Xray also has randomizednoalpn, unsafe; Mihomo has chrome120,
  firefox120, safari16). Open — an F18 panel under the field, at the field's width, items of 32, the current one
  with check in accent-green. With Engine AmneziaWG there are no fingerprints: the select at 0.4, the description
  «Not used by AmneziaWG».
- A provider's choice in the subscription's details (CONNECTION, «From the settings» by default) overrides the
  setting for that provider's servers (B-0133). A name the connection's engine does not know is not passed on: the
  server takes the fingerprint from the link. In simple the Connection tab holds only the connection mode — the
  fingerprint from the link, or from the provider.
- Under TLS fingerprint — «Ping address» (B-0391, B-0421, DRAFT): the address the core checks through the tunnel
  — every ping, and with it the connection's liveness check and the balancer's health check. An F19 block row,
  like Download updates: the label, on a second line the address in force in code-s muted-fg — it wraps at a token
  edge and is not cut — under it the description «Also used to check the connection» (DRAFT) and › 12 at the end.
  Until an address of one's own is set, the default is in force, https://www.google.com/generate_204 — the first
  of the diagnostics check addresses (K26). The default value on the row is not marked: on the pages a default is
  told apart only by the placeholder's tone in a field (K17), and a row's value is muted-fg anyway. Whether what
  is in force is the default or one's own is said by the choice in the drawer. The whole row opens an F12 drawer
  «Ping address» (below). Simple has no row. The value from advanced is in force there too.
- The last row, under Ping address, is «Download updates» (B-0315, DRAFT): the current value on a second line in
  body-s muted-fg, under it the description «Subscriptions and geo files», › 12 at the end. The whole row opens an
  F12 drawer «Download updates» with the same options as the phone's sheet — choice rows of 40 with no gap, the
  proxy field and the server button with «Change» under the chosen option, inset to the label. The drawer has no
  description line — it is on the row. «Change» replaces the drawer's content with the provider choice and a ←
  (SS3, SS4).

## Phone

- The CONNECTION section is one block, an F19 settings group. In Standard it holds two rows — Kill switch (in Proxy only
  while Android blocks, above) and Background downloads on Wi-Fi only. In Advanced: Kill switch, the HWID (a tall row, above), Disable IPv6, Disable
  UDP — rows of 56 with an icon, a label, a description line and a toggle (Disable IPv6 in a proxy mode 48, with no line). UDP's row is in danger. Under them,
  Engine (K14, B-0411) — the engine on a second line and ›, opening an F6 sheet of the engines. Straight after it,
  its balancer strategies (K14), rows of 56 with the value on a second line and ›, opening an F6 sheet of that
  engine's strategies: with Auto, Xray balancer and Mihomo balancer; with an engine chosen, only its own. Then TLS
  fingerprint. Then Ping address (the pulse icon) — the address in force on a second line in code-s muted-fg (it
  wraps at a token edge), under it the description «Also used to check the connection» and › 12. A press raises an
  F6 sheet with no ×, «Ping address» (below). After them, Background downloads on Wi-Fi only, and last, Download
  updates. Routing is a separate link on the Settings list (K21).
- HWID, IPv6, UDP, the engine, the fingerprint, Ping address and the balancer strategies are Advanced settings
  (B-0368), on the phone and on the desktop. The engine chosen in Advanced stays in force in Standard (K14). What
  was set in Advanced stays in force in Standard: the rows are hidden, and the values are not reset. A strategy
  chosen in Advanced decides how Auto chooses in Standard too. Standard writes nothing about a hidden setting that
  is on — no row, and no mark, as simple on the desktop writes nothing about the Connection tab.
- Phone: after Ping address, a row of 48 in the CONNECTION block, «Background downloads on Wi-Fi only» (DRAFT,
  B-0324) — a setting of the whole app, at both depths. Off by default — a background update of the geo files goes
  on any network. On — it waits for Wi-Fi (a network with no cap). A download the person starts (Update, a new
  rule) always goes on any network. The icon is mobiledata_arrows, an F3 toggle. A press on the whole row
  switches it. The phone has no General tab of its own — the settings home is the general settings, and INTERFACE
  is only the look. So the row stands beside Download updates, the second download setting. The desktop has no
  switch: a desktop is always treated as a network with no cap, and it fetches in the background on any network.
- Phone, Advanced only: under the balancer strategies, a row of 56 «TLS fingerprint» (the shield_lock icon), the
  value on a second line and › 12. A press raises an F6 sheet with no ×, «TLS fingerprint», like Language: «From
  the server» and the names as F18 items of 48, the current one with check in accent-green. The choice applies and
  closes the sheet. The names follow the Engine row, as on the desktop: with Auto, the ones Xray-Core and Mihomo
  share; with an engine chosen, its list. Standard has no row.
- Kill switch (B-0379, DRAFT) is the first CONNECTION row at both depths, in Proxy only while Android blocks: the block icon, the label «Kill
  switch», the description «Set in Android VPN settings», and on the right the state in body muted-fg — «On» or
  «Off» — and ↗ 12 (arrow_outward). The row leaves the app. There is no toggle: Android can hold traffic with no
  VPN only through its own Always-on VPN with Block connections without VPN, and the person turns those on.
  The app cannot. A press on the whole row opens the system VPN settings (Settings.ACTION_VPN_SETTINGS); with the VPN
  consent missing it asks for it first, below. The state
  is what the service learns from the system (Android 10 and above: the always-on VPN and the block), and Android
  answers only while the app's tunnel is up. Connected: «On» — both are on, otherwise «Off». Not connected, and on
  Android 9 and below, there is no value, and the row has only the description and ↗ (NM62): «Off» would be a guess
  (the coordinator, 2026-11-11, B-0379, as built). Rejected: the system's secure settings, which throw
  SecurityException for an app from Android 12. Back from the system settings, a connected row shows the new state.
- Kill switch with the VPN consent missing (approved 2026-12-22, #892): Android's VPN page lists only the
  apps that hold the consent, so the row would lead to a list without Glitch. It asks first: K45's disclosure with the
  row's reason (OM21), Android's dialog (OM22), then the page (OM23). Not now, Back and Cancel return to Connection as it
  stood, the page does not open, and the next press asks again. The row itself does not change: no value or mark says the
  consent is missing. Rejected: a warning on the row (nothing is wrong until it is pressed); opening the page after a
  refusal (it is the list without Glitch again).
- The icons: block, person_alert, globe_2_question, phone_cancel. The toggle and the checkbox are the F3 replicas
  in system/F3-toggles.jsx. The switch is the whole row, and the row has F19's hover and pressed.

## Ping address: the drawer and the sheet (B-0421)

- Advanced only, on the desktop and the phone. Standard draws no row, and the saved address stays in force. The
  row opens a panel for one value, like Download updates: an F12 drawer on the desktop (×, Esc, the scrim), an F6
  sheet with no × on the phone (a swipe, Back, the scrim; the pulse icon), titled «Ping address». The panel has
  no description — it is on the row.
- The body is K16 choice rows (a radio and a label; 40 with no gap in the drawer, 48 and 8 apart in the sheet),
  like the Download updates options. «Default» — the default address on a second line under the label, in code-s
  muted-fg, as an address is shown everywhere. The row is 56 on the phone and 48 in the drawer. The address wraps
  at a token edge and is not cut, and the end of the row holds nothing. «Custom» — under it, inset to the label
  (40), an F2 address field in code: it wraps at a token edge, grows by lines of 20, and is not cut. The field's
  message line is reserved and empty. An address that does not read — a danger ring, and in the message line the
  diagnostics message «Only http and https addresses are supported» (url.schemeUnsupported) in danger. An address
  typed in Custom is kept while Default is chosen, and it returns with Custom, as Custom does in Standard's DNS.
- The footer is an F1 secondary «Save» at full width (DRAFT). An address is typed, not chosen, so unlike Mode,
  Engine and Download updates the choice does not apply at once — Save applies what was chosen and closes the
  panel. Save is inactive while Custom has no readable address. Closing with no Save leaves the previous address
  in force. To return to the default address — choose Default and Save.
- The lines are DRAFTS until the copywriter: «Ping address», «Also used to check the connection», «Default»,
  «Custom», «Save». In Russian the person chose «Адрес для пинга».

## Download updates (phone, B-0315)

- Replaced by K50 «App's own traffic» (approved 2026-12-05, B-0460). The row, the sheet, the drawer and the
  toasts below are the earlier drawing. The frames NM17–NM22 and NP15–NP17 are marked in flow N.

- On Android the app is outside the tunnel, so subscriptions, routing profiles and geo files are fetched directly.
  Only in Advanced, the last row of the CONNECTION block, under «Background downloads on Wi-Fi only» — «Download
  updates», 48, the download icon, and on the right the current value (Direct, Through my proxy, Through a server)
  and › 12. A press raises an F6 sheet with no ×. The lines are DRAFTS.
- The «Download updates» sheet: a line of body-s muted «Subscriptions and geo files», then 12 below three K16
  choice rows, 8 apart — a radio, the label. The choice applies at once, and there is no footer. Under the chosen
  option, what it holds, inset to the label (40). Through my proxy: an F2 field in code — the proxy's address on
  one line with its scheme, the login and the password inside it (socks5://user:pass@host:port), and 4 below the
  schemes line «http://, https://, socks5://» — that line is also the field's message line, and on an error the
  reason in danger takes its place. Through a server: the chosen server as a Home button (select-server-btn on a
  surface2 plate, as in What applies): the flag, the server, the provider, the ping, ›. The server is part of the
  option, not a separate setting.
- The server button replaces the same sheet's content with the choice from Home: Choose a provider with ←, then
  the provider's servers with ← (K10, K11). The choice returns to the options. A server or the provider's Auto
  can be taken (vpn_lock 16 in the flag's place). The choice is kept until it is changed.
- A provider's server that disappeared on a subscription update — the choice becomes that provider's Auto, and an
  F8 warning toast «Updates now go through Example VPN Auto». A server of one's own that the person deleted — the
  choice becomes Direct, and a toast «Updates now go directly». Toasts with no action, 3 s, over the settings —
  after the sheet closes, or on the next update.
- Standard has no row: updates always go through Auto across the person's servers. On Windows the same setting —
  the Connection tab, a drawer (Desktop).

## Kill switch (B-0186)

- What it is in this client: no traffic leaves outside the tunnel while the switch holds. On Windows the service holds
  it in WFP for the whole PC, from the moment the switch is on until it is off — through Disconnect, Quit, a failed
  engine, a service update and a restart; only the switch, the Start menu's repair item or the uninstaller release it
  (B-0179, the person's q121). On Android it is the system's Always-on VPN with «Block connections without VPN», which
  only the user turns on (above, Phone). The words are drafts until the copywriter; «Kill switch» is the field's term.
- Windows: an F3 toggle row «Kill switch» (block), applied at once in both directions, connected or not, with no
  Reconnect. It is the first row of the connection block — the phone's place: in simple that block holds it alone, 24
  under the mode's block, with the line «No internet while the VPN is off» (NS24); in advanced it stands over Share
  HWID with no line, the term says it («Advanced words») (NP39). In a proxy mode it stands only while it is on (#34, above).
  Rejected: a row of the mode's block beside the
  hotspot — that block says how traffic goes, this one what happens when the tunnel is down; a block of its own in
  advanced — the phone keeps it in CONNECTION, and one place on every shell is easier to find; advanced only — it is
  the client's main safety setting, which clients of this kind put in their first settings.
- Turning it on asks once (NS25): a neutral F13 dialog, block on surface2, «Turn on kill switch?», «Apps reach the
  internet only through the VPN, even after you disconnect or restart. Glitch also launches at sign-in. If the app does
  not open, search the Start menu for Kill switch.», Cancel and Turn on (F1 primary). The middle sentence says what the
  switch turns on with it, «Launch at sign-in» (q157), so the row in General reading on is no surprise (the person's
  q166, the coordinator's recommendation). The Start menu's item is «Turn off Glitch kill switch», so a search
  for «kill switch» finds it. Why a dialog: the person asked that the app name the way out when the switch is turned on
  (q121, point 5), and the switch takes the internet from every app after the next Disconnect or restart. Rejected: a
  standing line under the row (noise once read, and an instruction for an emergency belongs to the moment it is
  learned); a toast (gone before the instruction is read); an OK-only notice (the user learns the consequence and
  cannot step back). Turning it off asks nothing: it gives the internet back.
- Windows, the service not running: the toggle locked off at 0.4, «The VPN service isn't running» as its line, as
  the hotspot's locked row writes its reason. With no tunnel and the block holding, a server ping, an app update check
  or diagnostics gets the F8 warning toast «Kill switch is on. Connect first.» with no action. Subscription updates
  follow K3 «The question before an update goes round the kill switch» (SP54, SP55). Automatic requests wait silently (q121, point 4).
  A Wi-Fi asking to sign in is not detected (the person's q158: it would need a probe outside
  the tunnel); signing in to one means turning the switch off, and a way through is added only if users ask (q165).
- Windows, local networks: they stay reachable under the block — the printer, the router's page, the device link —
  as the routing already keeps them off the tunnel (localNetworksDirect), so there is no row for them. Rejected: an
  «Allow local network» row, as some clients have — a second switch for a choice the app makes once elsewhere. In
  Proxy and System proxy nothing connects while the switch is on (#34, above); hotspot guests
  go out only through the VPN too, and the hotspot's «Block connections without VPN» is held on (K37, HS8; q179).
- Home while it holds (flow S, step 29): with no tunnel up — not connected, or after an error — «Internet blocked by
  kill switch», block 12 and body-s in strong-muted, takes the first empty line under K9's status: not connected the
  empty name line (SS36, SM54), after an error a 16 line of its own under the server on the desktop (SS37) and the
  traffic line on the phone, the tablet and the TV; in advanced 16 after the state in the K5 details, wrapping under it in a longer language (SP28).
  In Home with Play the line under the status is the server's in every state, so it stands 16 after the state there too
  (K42, #1021). Nothing
  moves: the line stands where K9 keeps room, except the desktop's error. Rejected: warning-fg (yellow is connecting on
  Home, and the setting doing its job is not a fault); a ContentWarning card (a second focal point beside Connect); a
  link to the setting (it invites turning protection off, and Connect, the screen's one action, ends the state); the
  line while Connecting or Reconnecting (the loader already says traffic waits).
- When Home knows it holds: on Windows always — the service reports the block (event 601) — so the line stands after a
  restart too, with the app opened on a PC that has no internet. On Android only after a session that saw lockdown,
  until the app leaves the foreground: back from the background it cannot know whether the user turned lockdown off in
  the system's settings, and draws nothing, as the row draws no value. Rejected: keeping the line across launches from
  the last session (a guess, the same reason the row shows no value).
- The notification: Windows posts none — the tray icon already turns to not connected or error, and its tooltip and
  menu carry the line as a greyed second item under the status (the card's specimen; K49). Rejected: a Windows
  notification when the block starts holding (each Disconnect the user makes would tell them what they just did); a
  fifth tray icon (K49's four are approved, and another mark does not read at 16). Android: the app's tunnel
  notification lives only while the service runs and reads as it does while reconnecting; after a Disconnect the
  service stops and the app posts nothing — with lockdown on, Android posts its own always-on notice (recalled, to see
  on a device). Rejected: an app notification after Disconnect (a second notice of the state the user just chose). The
  TV has no row (K35: a stick has no VPN settings to open); the same Android code draws its Home line.
- The frames are opt-in (killSwitch on ConnectionTab, the homes, K9, K5, K33's hero and K49's menu and tooltip): the
  Connection frames drawn before (NS12–NS15, NP2 and the rest) do not draw the row; approved 2026-12-09 (q159), it
  joins them when they are next redrawn.

## Launch at sign-in beside the kill switch (B-0186, q157, q166)

- The person's decision (2026-12-09, q157): turning the kill switch on turns «Launch at sign-in» (K49) on with it,
  silently — the row in General reads on; turning «Launch at sign-in» off while the switch is on is allowed and raises
  the F8 warning toast «Kill switch stays on after a restart» with «Show», over General (NS26, NP40). After a restart
  the block would hold with no app to say why; the toast tells it at the moment it is chosen. It keeps F8's timer.
- Show opens Settings › Connection and moves the focus to the switch's row: the ring the pages draw for keyboard and
  D-pad focus, F19 focus, 2 inset (NS27, NP41), as K50's toast leads to its row (RS4). One way to point at a row on every
  page, and the moved focus reaches a screen reader too (the person's q166); the ring stays while the focus does, and
  Space then toggles the switch. Rejected: F19's found fill (accent-bg-blue fading; two ways to point at a row are one
  too many, q166), «Settings» (the user is already in Settings), «Turn off» (one tap in a toast would drop the PC's
  protection), a lock on «Launch at sign-in» while the switch is on (the user may start the app by hand, and a locked row
  whose reason is in another tab reads as a fault), a dialog (it stops a choice the user is entitled to make).
- NS25's dialog says it in one sentence, «Glitch also launches at sign-in» (q166).
- The phone and the tablet: no toast. Their «Start automatically» (K51) is not this pair: the kill switch there is
  Android's Always-on VPN, and Android starts the app's VPN at boot itself, whatever Start automatically says. The TV has
  neither row.

## The keep (B-0701, approved 2026-12-10, q171)

- Why (the person, 2026-12-10, q170 and later that day): turned on from a remote session — Remote Desktop, or AnyDesk
  and TeamViewer, which look local — the block cuts that session when it comes over the internet, and the PC is
  then reachable only from its own keyboard. So turning it on is kept only when the user confirms within 15 s, as
  Windows asks after a display change; with no answer the block goes back as it was. The service holds the deadline
  (`set_traffic_block` with a deadline, kept by a second call), so a closed or hung app, a service restart or a reboot
  before the keep lets the block go too. The words are drafts until the copywriter.
- Two steps, shown (NS25): the first run's step bars (K44; K16's StepSegments) over the dialog's icon, F13 «steps» —
  the person asked that the first dialog say another follows, or show the steps. Rejected: a fourth sentence in the
  body («You confirm it next») — the body is already three, and the bars say it before a word is read; labels under
  the bars — the title names each step.
- The second step is the same card (NS28): Turn on turns the block on at once — the row behind reads on — and the bars
  fill, the title, body and buttons change; never a dialog over a dialog (F13). «Keep kill switch on?», «Turns off in
  12 seconds unless you keep it.», Turn off on the left (Cancel's place, where the focus lands, so Enter and Esc undo)
  and Keep, F1 primary. The countdown is the number in the body's words, in fg with tabular figures, once a second
  and with no motion, so Reduce motion draws it as it is and a screen reader can read it. Rejected: a bar that drains
  (a third bar shape under the step bars, and Reduce motion would need a still form of it); a count on the Keep button
  (a label that changes width every second); the toast's 2 px timer along the card's foot (it reads as «goes away by
  itself», which is the dialog's undo, not its intent).
- The revert (NS29, NP42): the time runs out, the service puts the block back as it was, the row reads off, and the F8
  warning toast «Kill switch is off. It was not kept.» says why — a silent revert would leave someone who turned it on
  and walked away believing the PC protected. With no action: the switch is right under it. Turn off pressed raises no
  toast, the user did it and the row shows it. Rejected: an error toast (nothing failed; the safeguard worked).
- Local networks have no row and stay reachable under the block («Kill switch» above), so the keep is asked only when
  the switch turns on (the person, 2026-12-10, q171).
- A revert the app did not see — the service reverted after a restart or a reboot (event 601) — shows NS29's toast
  once, at the next open (q172).
- The revert toast is an ordinary F8 toast, with F8's timer (q173).
- In a portable build (the app with no service installed) the kill switch row is absent; where the service is installed
  but not running, the row stays, disabled, with «The VPN service isn't running», as drawn (the person, 2026-12-10).

