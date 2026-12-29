# Server selection (flow S)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

K39 defines the single-line Auto control used by K10–K12, K33 and K36. Home with Play (K42, flow L) is the last section of this file: another Home, off by default, whose server list is K33's servers part.

**Flow S — Server selection.** The home with a selected server, and the choice in two steps: the
provider, then its server. In simple both steps run in one F12 drawer (536) on the right — the servers
replace the providers, ← goes back; on the phone one F6 sheet without ×, by content up to 80 % (675).
The home stays under the flat `overlay` scrim, no blur. In advanced there is no separate choice: the
K12 table stands on the home. A selected row is neutral — a `surface3` fill, no ring and no colour;
green stays only on controls, here the Automatic chip. The app has no user location anywhere: K9 names the server, and without a
connection its line is empty. The balancer strategies are set in Settings, one per engine (NP1, NM33);
Auto rows use a single line with the title and ping (K39). They have no menu.

| step | name | frames |
|---|---|---|
| 1 | Home, not connected | SS1, SP1, SM1 |
| 2 | Home, connected | SS2, SP2, SM2 |
| 3 | Provider choice | SS3, SM3 |
| 4 | Server choice | SS4, SM4 |
| 5 | Share your own server | SS5, SP3, SM5 |
| 6 | Home, own server, not connected | SM6 |
| 7 | Home, own server, connected | SM7 |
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
| 20 | After leaving Favourites | SS13, SP10, SM18 |
| 21 | Favourites' Auto | SS14, SP11, SM19, SM20 (and SS9, SM14, SP1, TV14, TB4) |
| 22 | A server from Favourites | SS15, SP12, SM21, SM22 |
| 23 | Send to TV from the options | SS16, SS17, SS18, SP13, SM23, SM24, SM25, SM26 (and AS11, AP9, AM13) |
| 24 | Home in Reduce motion | SS23–SS26, SP18–SP21, SM31–SM34 (and TV114–TV118, TB26–TB29); Power Comet's frames SS19–SS22, SP14–SP17, SM27–SM30 (and TV87–TV92, TB20–TB23) |
| 25 | Home, the link lost | SS27–SS30, SP22–SP25, SM35–SM38 (and TV121–TV124, TB30–TB33) |
| 26 | Home, Power Comet in motion | SM39–SM44 |
| 27 | Connect while connecting | SS31, SS32, SM45, SM46 (and TV3, TV88, TV115, TV126, TV127, LS12, LM26) |
| 28 | Edit an own server's config | SS33, SS34, SP26, SM47–SM51, SM53 (and TB34, TB35, TV51, TV162–TV164) |
| 29 | The kill switch holds traffic | SS36, SS37, SP28, SM54 |

The page's frame list puts the phone's frames in the order SM9, SM1, SM2, SM6, SM7, SM3, SM4, SM10, SM11,
SM5, SM12, SM13, SM14, SM15, SM16, SM17, SM18, SM19, SM20, SM21, SM22, SM23. Every step has a rule except 14 (its frame SP6 is described in step 13); step 8 is gone (#735) and the numbers after it keep theirs; steps 6, 7, 9, 10 and 11 are phone-only.

Step rules:

1. **Home, not connected.** The F4 mascot at rest, under it K9: «Not connected» and an empty line for
   the place (the app does not know the user's location; the line keeps the height, so connecting moves
   nothing below). The F5 select-server-btn is the selected server: the flag, the name «Amsterdam 1» over
   `vpn_lock` 12 and «Example VPN», at the right in its own slot the K8 ping (1200 — `danger`). In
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
   provider's name, choose-server (K11). The summary; the search; the provider's Auto selected as on
   Home; the servers by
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
    country holds `public` in the flag's slot. The rows have only the star, no ⋮ (step 17). While the ping runs (SM10, approved 2026-12-15, #725) `pulse` is F1's stop, a ring gauge of the share measured, named «Stop ping, 2 of 5», and a tap ends the run; the three rows not measured yet keep the loader in their ping slot, the two measured show their new number, the order holds (K8 «Ping all runs»; `areas/components.md`, F1).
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
    one in every mode. The server-choice button and the K4 bar are as in VPN. In the lists that mark the live server (Home
    with Play LM30, LS14; the tablet TB38, TB39; the TV has the VPN alone) the mark reads «Proxy» or «System proxy», not
    «Connected» (K42, #34, approved 2026-12-22). While the port is not known the status is the mode's word alone.
13. **Advanced: the mode chip** (SP5; K4, B-0030, drafts). The last line of the details column, under the
    subscriptions' footer across a line: the chip of the connection mode — `lan` 12, the mode's word, ⌄ — and in a
    proxy mode the address for apps as the same F1 link · code as under the mascot, which opens K22's drawer with the
    address and the credentials (in SP1–SP3 the chip reads VPN). A click on the chip opens an F18 menu above it: VPN,
    Proxy, System proxy, the current one with `check` (SP6); a pick applies at once, and while connected reconnects in
    the new mode. Advanced desktop only: in simple, on the phone and the tablet the mode is a setting alone, and the TV has none.
15. **Home, the proxy's address open** (SS8, SM13; K22, B-0030, drafts). A click on the address in the status opens the
    panel with what an app needs: on the desktop the F12 drawer (×, Esc, scrim), on the phone the F6 sheet without ×
    with the `lan` icon (swipe, Back, scrim). The title is the mode's word. One F19 block of value rows — Address,
    Login, Password — the value in code-s and copy at the right of the label's line, and at the bottom a full-width F1
    secondary «Copy as URL» (`http://login:password@host:port`). The button itself confirms a copy (SS8 — the URL,
    SM13 — the password), no toast. Nothing is edited here: the values are set in Settings › Connection › Proxy (K15).
    The same drawer opens from the mode chip's address (SP5) and from the address in Info (IP7, IM15).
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
    as in Favourites on the TV; the list starts with its Auto (step 21). In the table the provider follows the
    name, body-s `muted-fg`, and gives way first. Rejected: the star's outline at rest on the desktop (a
    column of dozens of outlines by the pings is noise, and a mouse has hover — Spotify and mail clients do
    so); the star only in the menu (two steps instead of one); a visible `pulse` by the star on the phone, as
    on the tablet (a third glyph in a 334 row, and pinging one server is rare — its place is the options);
    Favourites below the providers (the place must match the TV and tablet: Auto, Favourites, providers).
17. **Server options** (SS10, SP7, SM15; B-0471, B-0472). Every server has the F18 options (the card «Server
    options»): «Add to favourites» or «Remove from favourites», «Check ping», for one's own server also
    Rename, Edit config (step 28), Share, Send to TV and Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo; SM23). The favourite item repeats the star in words — for TalkBack and for whoever does not
    recognise the glyph, as on the tablet (K36). Desktop: the ⋮ at the end of the row under the pointer
    (SS10, SP7); a right click on the row opens the same menu. Phone: no row has a ⋮; the options of any
    server, one's own too, open by a long press on the row: the row pressed, the panel
    under it, right edge on its buttons (SM15), as on the tablet. The strings are existing ones: «Add to
    favourites» and «Remove from favourites» (`accessibility.addFavourite`, `removeFavourite`), «Check ping»
    (`serverSelection.summary.checkPing`). Rejected: ⋮ in every phone row (dozens of glyphs for a rare
    action; the tablet rejected the same); ⋮ only on one's own server on the phone (the person, 2026-11-17: its slot took 48 from every row of the list, and Auto's caption in SM10 was cut; one gesture for every server is simpler than two); a separate options sheet (two items are not worth a container).
18. **Ping of one server** (SS11, SP8, SM16; B-0472). «Check ping» closes the menu and measures one server at
    once: the F1 loader (3 bars) stands in the ping slot of that row until the number comes, then the number
    in the K8 colour. The list is not re-sorted, during or after: the row under the finger does not leave;
    only Ping all changes the order (K8). The number also stands wherever that server is: in Favourites, on the home's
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
20. **After leaving Favourites** (SS13, SP10, SM18). Follow K10 on every shell. Favourites appears with
    the first star and stays while open, chosen or in use. My own servers appears with the first server
    and stays while open or while Undo is offered. A disappearing group hands focus and the open tile to Auto.
21. **Favourites' Auto** (SS14, SP11, SM19, SM20; B-0471). Favourites has an Auto, as a provider does, over
    its servers, with the best ping and no menu. It replaces «no Auto — favourites are not a pool» and
    «the Favourites row is never selected»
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
    the favourites), which has no subscription, so no bar, as in SM7.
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
    `vpn_lock` (SM21: «Amsterdam 1 Amsterdam 2» and «Example VPN»): one server, not a pool, and the K4 bar under the
    button is that provider's subscription. The person, 2026-11-17: highlighting a row the person did not
    choose is bad UX. Replaces «a single server from the favourites selects its provider's row». Rejected:
    «Favourites» on the home button instead of the provider (it would not say whose subscription the bar below
    belongs to, and «Favourites» there means Favourites' Auto, SM19); a selected server row both in the
    favourites and under its provider (two selected places for one choice, the path not visible).

23. **Send to TV from the options** (SS16, SS17, SS18, SP13, SM23–SM26; B-0559, the person's decision 2026-11-24). «Send to TV» (`send`,
    the string `deviceLink.sendToTv`) stands in the options of an own server after Share and before Delete (SM23, SS16, SP13) and in the
    options of a subscription after Details and before Delete (AS11, AP9, AM13; the same on the tablet, K36). The config of that row goes:
    a subscription's address, an own server's link or the config it was added from. The item opens K38's Send to TV one step deeper
    in the same container, with ← back to the list it was opened from, as Share (SS5, SM5): in simple a drawer, on the phone a sheet
    without ×; in advanced the table's ⋮ opens a drawer without ←, as SP3. At the top of the body the chosen config: the name in
    row-title `fg` and 4 under it the number of the subscription's servers (body-s `muted-fg`) or the own server's K8 protocol, with
    no radio, fill, ring or caption: under the title «Send to TV» the name reads as what will go, as the item at the top of the
    system Share sheet. 24 under it the K38 form (as AM24, AS21): Address and Code, and on the phone the «Scan QR code» link (SM24,
    SM26, SS17). After Connect the form gives way to «To <TV>» and the TV's address under it, the config stays in its place and Send
    is active at once (SS18, SM25): the last press stays — there the person sees which TV the config will go to. A TV's code read
    by the «Scan QR code» sheet that this form's link opened (AM34) leads to the same step with the same config. Sent — as AS24,
    AM26: «Sent to Mi TV Stick», the config's name, «Press Add on the TV»; Done closes the container. The TV does not change. The
    list of configs is not shown once the choice is made: the choice was made in the config's own options, a radio in the list would
    repeat it, and a long list would push Send down; another config is sent from its options or from Add configuration. No new
    strings. Rejected: the whole list with the config marked (repeats the choice, scrolling to Send); a «Sending <name>» line over
    the form (a new copy line repeating the title); the name in the title («Send Example VPN to TV»: a title with a substitution in
    all six languages, two lines for a long name); the config as an F19 block (a `surface` block does not show in a sheet and
    drawer of `surface`, K38); the config under «To <TV>» (the order «what, then to whom» keeps the config in one place in every
    step); Send to TV before Share (Share would leave its usual place, and a person has one TV of their own, the item is rarer); a
    button on K29's Share screen (a third way one step deeper, while it is decided: beside Share, in the options); Send to TV first
    in a subscription's options (Account and Support are not everywhere, and the item would travel). Device-link rules: `areas/device-link.md`.
24. **Home in Reduce motion** (SS23–SS26, SP18–SP21, SM31–SM34; K40, B-0579, B-0618; approved 2026-12-02, q66). The Reduce motion mode (K40)
    makes the logo and the mascot still and swaps nothing. It is switched on by the Reduce motion row in Settings › Interface (K14) or by
    itself until the person has touched it, on a weak device or with the system's animations off (q35). The wordmark in the header is one
    frame of its glitch (approved 2026-11-30, q32). The mascot is F4 `still`, the same size and place: connected is one frame of the dog's own
    glitch (seed 3, step 595), connecting four loader bars at full height, rest and error as always. K9 under it is the same as under the
    running mascot. The rest of Home does not change. Power Comet, Connect's own look chosen by the Connect button setting (K43), keeps its
    frames with the still wordmark: SS19–SS22, SP14–SP17, SM27–SM30 (approved 2026-11-30). The rules: `areas/shell.md`, K40; on the TV
    TV114–TV118 (still mascot) and TV87–TV92 (Power Comet), on the tablet TB26–TB29 and TB20–TB23.

25. **Home, the link lost** (B-0630, approved 2026-12-02; SS27–SS30, SP22–SP25, SM35–SM38; TV121–TV124, TB30–TB33). While the core treats the
    link as down under a running session (linkLost, B-0615), every Home says so, as Home with Play does (LM24). K9 is the word «Reconnecting»,
    body-s `muted-fg`, the server's name stays; on the phone the session timer keeps going in `muted-fg` and the traffic line is empty; on desktop
    simple the K4 bar's timer is `muted-fg` too; in advanced the K5 details are a yellow dot and «Reconnecting», the session's values in
    `muted-fg`. Connect takes connecting's look: a yellow dog, a gold frame, the loader in the visor (Reduce motion: four bars at full height);
    Power Comet is a closed yellow contour and the warning-mark sign. K9's word tells reconnecting from connecting. A press disconnects and
    stops the attempts, as Stop does in LM24. Why, and what was rejected: the K9 rules.
    When Windows has lost the tunnel itself and Kill switch is off, Home warns while it retries (proposal SS69, SP42,
    `shell.md`), as does the tray (WS13, WS14, `settings.md`).
26. **Home, Power Comet in motion** (B-0620, SM39–SM44). Outside Reduce motion, while connecting and reconnecting, a comet runs along the track:
    a round head, a tail of 120° fading toward its end, the contour's thickness, `warning-mark`; the sign is yellow. A lap of 1600 ms, even,
    clockwise; each entry starts at 12 o'clock and the tail grows out of the head. On Connected the comet runs on to 12 o'clock and speeds up
    (at most 300 ms for a whole lap, less for what remains, `cubic-bezier(0.4, 0.075, 0.2, 1)`); there Impulse plays (q76): the green contour
    and the sign come in over 100 ms ease, the comet fades, one flat ring of 2 px leaves the contour by 12 px and fades from 80 % over 400 ms
    ease-out; K9 says Connected at once. On Error, and on a disconnect mid-lap, the comet fades where it stands over 200 ms and the new state
    comes in. Reduce motion: nothing moves, a closed yellow contour (SM28, SM38). While connected — Power Comet with a glitch (q77): the comet
    that settled on 12 runs on in green, a lap of 12 s, the contour under it narrows to 2 px, and once every 6–9 s the button and the comet
    together give the brand glitch in 3 steps of 60 ms; with Reduce motion a plain green contour. Numbers and rejections: the K40 rules.
27. **Connect while connecting** (B-0610, approved 2026-12-03, q80–q82; SS31, SS32, SM45, SM46; TV3, TV88, TV115, TV126, TV127; Play LS12, LM26). A press on
    Connect while it connects stops the attempt, on every look (q53); OK on the TV too. Each look answers the pointer, a press and focus as in
    its other states. The mascot keeps the loader and takes its ordinary F4 hover and focus (with Reduce motion the frame stays gold and the aim
    shows by the focus ring; no word in the visor). Power Comet: the track lightens and is 1 thicker, the contour 2 wider, the comet keeps
    running. Screen reader: «Cancel connection» while connecting, Disconnect while reconnecting. On the TV, Back while connecting is as always,
    up one level, and from the mascot it is the Exit dialog (K32). Why: the K9 and K32 rules.
28. **Edit an own server's config** (B-0691, approved 2026-12-09; SS33, SS34, SP26, SM47–SM51, SM53; TB34, TB35, TV51, TV162–TV164). A server of the
    user's own (My own servers) has «Edit config» in its options, after Rename: on the phone by a long press (SM23), on the desktop by its ⋮ or
    a right click (SS16, SP13), on the tablet by a long press (TB34), on the TV by a long OK (TV51). A subscription's server has none: its next
    update would overwrite the edit. It opens K7's config editor filled with what the server holds, titled «Edit config», in the container Share
    takes from the same options: the phone's sheet without × with ← back to the list (SM47), the simple drawer with ← (SS33), a drawer of its own
    over the advanced table (SP26), the tablet's touch drawer (TB35). Paste puts the clipboard in place of the text; Save stands where Add does,
    off while the text is the server's own (SM47) and on after a change (SM48, SS33). Save reads the text as Add does and replaces the server in
    place: its name (the user's, never the config's), its star, its place and what points at it stay; the container closes with no toast. A
    refused Save keeps the editor open, the ring `danger` and one body-s `danger-fg` line under the field: «unsupported format», the add flow's
    words (SM49, SS34); «3 servers found, keep one» (SM50); «Already in My own servers» (SM51). The edited server is the one connected: the app
    reconnects by itself (K16). Closing with a change not saved opens F13 «Discard changes?» (SM53).
    On the TV no editor: a room sees the screen, so no key stands on it (B-0648), and a D-pad cannot type a config of sixteen lines; Edit config
    waits for the new config from another device, naming the server (TV162), confirms what arrived without its text, with Save (TV163), and says
    why it cannot use a text that does not fit (TV164). Why, and what was rejected: the K7 rules, «Edit config».
29. **The kill switch holds traffic** (K15, B-0186, approved 2026-12-09, q159; the line is a draft; SS36, SS37, SP28, SM54). With no tunnel up and the kill
    switch holding, nothing reaches the internet, and Home says why: «Internet blocked by kill switch», block 12 and body-s in `strong-muted` —
    the setting doing its job, not a fault, so no yellow, which on Home means connecting. It takes the first empty line under K9's status: not
    connected the empty name line (SS36, SM54), after an error a 16 line of its own under the server on the desktop (SS37) and the traffic line on
    the phone and the TV; in advanced 16 after the state in the K5 details, wrapping under it in a longer language (SP28). Connecting and
    Reconnecting carry none: the loader already says traffic waits. It is a line, not a link: Connect, the screen's one action, ends it. On
    Windows the service reports the block, so the line stands whenever the switch is on and the tunnel is down, after a restart too. On Android
    it stands only after a session that saw lockdown, until the app leaves the foreground: back from the background the app cannot know whether
    the user turned lockdown off. Blocked subscription updates follow K3 «The question before an update goes round the kill switch» (SP54, SP55). K15's rules cover
    other requests and the line in the tray's tooltip and menu.

K-card rules of the flow (from the cards in `design/cross-platform/cards/K8-ping-protocol.jsx` to `K12-servers-table.jsx`,
`K1-window-header.jsx` to `K5-advanced-table.jsx` and `cards/K13-settings-page.jsx` to `cards/K21-phone-routing.jsx`):


- **K8 the servers move to their places (the person, 2026-12-27, #1285):** when Ping all ends, by itself or stopped, every list of servers is sorted once, wherever it is scrolled to, and its rows move to their new places
  together, 300 ms (`gaugeEase`) on ease (`stateCurve`): on the page, in the sheet and the drawer, in the Table inside each group, on the TV. More than 30 servers listed, or Reduce motion — at once. The scroll does not change; no row goes
  farther than one window and its own row; the window never stands empty (a proposal): a row that leaves it stands under the others until they cover it, and neighbours on the way are never over 1.5 steps apart, so the longest empty stretch is at most one step over rest; a crossing row is a plate (`bg`, in a container `surface`), the chosen one `surface3` over the others unless it leaves, the one in focus over all; countries move with their servers, tabs and column too. For those 300 ms
  a press chooses nothing and puts the rows in their places; a finger already down, or a scroll, holds the change. The ring goes with its server and the list with the ring. In the containers (K11) Auto, the search and the summary stay and scroll with the
  list, a drag of the sheet holds nothing, a close waits for nothing; the providers of K10 keep their order by last use. Check ping of one server moves nothing. Live: `design/explorations/1285-servers-move.html`.
- **K10 choose-provider:** a column: the F2 search «Search by name, protocol or country» — no count: the
  list shows how many servers there are — 12 under it the Auto row and the providers, always by last use;
  in the F12 drawer (body 504) on desktop, in the F6 sheet (body 358) on the phone. A two-line row
  (`LIST_ROW_TALL`): 56 on the phone, 48 in the drawer, padding 0 12, radius 12, gap 12: the name in
  row-title (Fira Sans 500 14/20), 4 under it the meta in body-s 12/16. Rows on the phone stand 8 apart, in
  the drawer none — their own padding divides them (`LIST_GAP`). **Auto:** `vpn_lock` 16 centred in the
  32 column that the providers' ⋮ use, so names line up, then a single-line title and ping (K39).
  Auto has no menu: the balancer
  strategies are set in Settings, one per engine (K14, K15). Nothing stands under Auto about the servers its engine leaves out, on any
  surface (the person, 2026-12-15, #735): a server left out is chosen by hand from its provider's list. **Favourites** (B-0471, `FavouritesRow`): the row
  straight after Auto, before the providers, only in the choice for
  Home; Route to (K16) and Download updates (K15) have none. The order is that of the TV and tablet tiles
  (K33, K36): Auto, Favourites, providers. `star` 16 centred in the 32 column, as Auto's `vpn_lock`;
  «Favourites» over the server count in body-s `muted-fg`; the best ping of the favourites; `arrow_forward_ios`
  12 in a 32 slot opens the favourites in the same container (K11, ←). Favourites has an Auto like a provider's: while it is the choice the row is `selected` (`surface3`), as a
  provider's row is while its Auto is; a server picked here also selects this row. Show Favourites from the first
  star and while open, chosen or in use by the session. Show My servers from the first server and
  while open or offering Undo. If an open or focused group disappears, return to Auto.
  In the picker and table, only the desktop focuses search when Auto has no row. Favourites needs at least two
  marked servers for Auto. An outlined star keeps its row only while the server still exists.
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
  meet, 8 on the desktop. While the update runs `reset` shows the loader in the icon's place; while the ping runs `pulse` is F1's stop,
  the ring gauge of the share measured, tip «Stop ping, 1,800 of 4,241», and a press ends it (K8 «Ping all runs», #725); the other stays available.
  The title «Choose a provider» stays on one line. A list where a provider is picked for something other than
  Home (Route to, Download updates) has no such buttons. **Phone, pulled list:** pulling down the provider list or its
  search results refreshes every subscription, as the header's `reset` does; the gesture's indicator is a circle, `fg` on
  `surface2`, while the request runs. The outcome is a toast only on failure: «N subscriptions couldn’t be
  updated».
- **K10 meta:** one fact, also spoken. With servers, the provider's «Payment required» or «Expired» comes
  before a past end, then «traffic ended», then an end under 4 days, all in `danger-fg`. An end from
  4 days to under a week takes `warning-fg`. Next comes traffic, `warning-fg` from 70% until spent and
  `muted-fg` below, or the server count in `muted-fg` without a cap. A date a week or more away and the refill date
  stay in K11. In a narrow list the countdown can wrap before the number, which stays with its unit.
  All other facts take one line.
- **K11 refused update** (proposal #1348). Keep Update and the servers available. In SM103, SM104 and
  SS68 the reply wraps on K3's raised plate 8 below the refusal. The phone's Home and the TV's Details
  also show a card. On tablet and simple desktop Home (TB58, LS36) the reply uses the space left on the
  warning's last line. Keep the chevron even if no words fit. Press the warning for the full reply in
  a drawer. On TV (TV212) the preview takes no focus. K12 quotes the reply under the expanded group.
  Hover on either desktop for the full text. Previews and tooltips show link labels without markup.
- **K11 choose-server:** the F12 drawer with ← and the provider's name on desktop, the F6 sheet with ←
  on the phone (`ServerList`'s `summary` is null where a server is picked for something other than Home —
  the Route to choice of K16 — and `ProviderList`'s `auto` is false there: Auto across all providers is left
  out). Blocks 12 apart: the summary, the F2 search «Search in Example VPN», the list — the provider's
  single-line Auto (K39) and the servers, 8 apart on the phone and none in the
  drawer; in simple the servers are always sorted by ping. **Summary** (rows 8 apart): the K4
  traffic scale (4, track `border` at 70 %) with «20 GB / 20 GB» code-s at the right, coloured by use as
  in K4; under it the status at the left and the refill at the right, body-s, the right one on its own line 4 under, at the left edge,
  where the two do not fit with 12 between them; under that F1 ghost
  icon-btns (32 on the phone, 28 in the drawer) — `account_circle` and `help_center` at the left, `reset`
  (refresh the subscription now) and `pulse` (measure ping) at the right, 16 apart so the 48 hit areas meet;
  while the request runs `reset` shows the loader; while the ping runs `pulse` is F1's stop, the ring gauge of the share measured, name and tip
  «Stop ping, 2 of 5» with the run's own count, and a press ends the run; each row not measured yet keeps the loader in its ping slot until its
  own result lands, the order holds, and a stopped run leaves the rows it did not reach as they were (K8 «Ping all runs», #725; SM10); the last
  line in body-s `muted-fg`: the provider's server count at the left («30 servers»), «Updated at 13:04
  26.08» at the right. `reset` refreshes the subscription here and in its details (the UPDATES section: AS12,
  AP10, AM14, where Interval is too), with the same result toasts. **Phone, pulled list:** pulling down a provider's servers
  updates only that subscription, as the summary's `reset` does, with K10's indicator. My own servers and Favourites
  have no pull to refresh. Summary states: normal — the scale and «Expires: …»; unlimited — only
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
  its buttons, as on the tablet; one's own server's has Rename, Edit config, Share, Send to TV and Delete besides (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo). Desktop: the star slot 28 and the ⋮ slot 32, 8 apart, in every row;
  they fill under the pointer, in keyboard focus and while the menu is open (the outline is then `fg`);
  a favourite's fill always stands. A right click on the row opens the same options. The options (F18):
  «Add to favourites» / «Remove from favourites», «Check ping», and for one's own server also Rename, Edit config (K7, B-0691), Share, Send to TV and
  Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo). Check ping closes the menu and puts the F1 loader of 3 bars into the row's ping slot until the
  number comes (K8 colour); the list is not re-sorted, during or after. **Favourites list** (from
  K10): ← and «Favourites», in the summary's place the count and `pulse` (Ping all), the search «Search in
  Favourites», the servers of every provider and one's own by ping, the provider on the second line in the
  protocol's place; it starts with its Auto over its servers (Flow S step 21). A star removed here leaves the row in its place
  with the outline until the list is left: the rows do not jump, the same star restores it. Rejected: the
  outline at rest on the desktop (a column of outlines by the pings is noise, and a mouse has hover); ⋮ in
  every phone row (dozens of glyphs for a rare action); ⋮ only on one's own server on the phone (the person, 2026-11-17: one gesture for every server is simpler than two); a visible `pulse` in the phone row, as on the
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
  every server; tooltips «Update all» and «Ping all». While the update runs `reset` shows the loader in the icon's place; while the ping runs
  `pulse` is F1's stop, the ring gauge of the share measured, tip «Stop ping, 1,800 of 4,241», which ends it (K8 «Ping all runs», #725).
  F2 allows one icon-btn beside a field; the table toolbar's two are the exception. A table with no servers
  has no such pair: the search alone.
- **K5 details** (`AdvancedDetails({ state })`, under Connect in advanced) say what K9 says under the button (B-0595,
  proposal): a grey dot and «Not connected», a yellow (`accent-yellow`) dot and «Connecting», a `danger` dot and «Error» —
  `connectionInfo.state`'s words, values «-» — and connected a green dot, the server's place and the session's values.
  Rejected: «Connecting…» (the notification's word; the status under the button has no ellipsis).
- **K12 table:** over it the search with its two icon-btns (K5) and the K5 head. Columns: Server 208 (flag 16,
  gap 8, name in row-title), ping 56 to the right, Protocol 120, Updated 80 to the right in code-s `muted-fg`,
  an actions cell 64 (`TABLE_ACTIONS`: the star 24, 8 after it the ⋮ 32); gap 24, padding 0 16 0 8 — 648 inside the 680 column: 8 + 208 + 56 + 120 + 80 + 64 + 4 × 24 + 16 = 648.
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
  «Remove from favourites», «Check ping», and for one's own server also Rename, Edit config (K7, B-0691), Share, Send to TV and Delete (last, `danger-fg`: F13 «Delete server?», then the toast «Server deleted» with Undo). Both show under the
  pointer, in keyboard focus and while the menu is open (the outline is then `fg`); a favourite's fill
  always stands. A right click on the line opens the same menu. Check ping — the F1 loader of 3 bars at the
  right edge of the ping column until the number comes; the table is not re-sorted. Rejected: ⋮ on one's
  own servers at rest (one rule for every row: dozens of ⋮ at rest are noise, and a mouse has hover).
  Rename — the F2 rename field after the flag, in place of the columns Server … Updated (536), the actions cell stays: a name is not edited in the Server column (F2: a name is at least 200 wide). **Auto** (K39): a single-line title,
  the ping, the protocol, «-», an empty ⋮
  slot: Auto has no menu. **Favourites** (B-0471, `FavouritesGroup`): the group straight after Auto, before the provider groups — the order of the TV and tablet. Its head is a group's without what belongs to a provider: no `reset` (nothing to refresh) and no ⋮; `pulse` is Ping all. Favourites has an Auto like a provider's, over its servers, and the table chooses a group's Auto by the Automatic chip, so the head carries the chip after `pulse` (`selected` while the tunnel follows it); the ⋮'s slot stays empty, so `pulse` and the chip stand in the providers' columns. Its lines are the starred servers of every group, by ping; 8 after the name the provider in body-s `muted-fg`, which gives way to the name first; the same server also stands in its own group with the star filled. A star removed here leaves the line in place with the outline until Home is left or the group folded: the lines under the pointer do not jump, the same star restores it. K10 governs visibility. The first star adds just the folded header. **Group order (B-0395; Auto, then Favourites, stand above):** the order the groups were added — a subscription added later stands lower;
  My own servers goes to the very top when the user adds a server to it. A pick moves nothing: not a
  server picked, not the Automatic chip, not a connection changes a group's place — the table does not jump
  under the pointer. Only the provider choice in Standard (K10) is ordered by last use, not the table
  (`OWN_TABLE_GROUP` is the specimen's top group). **Group:** a 40 head — `keyboard_arrow_down` (open) or `arrow_forward_ios`
  (collapsed) 12 in 32; the name in label `strong-muted` and «30 servers» in body-s `muted-fg`; a 1px
  `border` line over the rest; `reset` — refresh the subscription now, only on a subscription's group (My own servers has none), the
  loader in the icon's place while the request runs; `pulse` — measure the group's pings (every group has
  one, one's own servers too: advanced has no other place to measure); both F1 ghost icon-btns 28, tooltips
  «Update» and «Check ping»; while a group's ping runs its `pulse` is F1's stop, the ring gauge of the group's share measured, tip «Stop ping, 1,800 of 4,241»,
  and a click ends the run; the lines not measured yet keep the loader at the ping column's edge until their own result lands, the order holds (K8 «Ping all runs», #725); the chip; ⋮ with the provider's options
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

## Home with Play (K42; flow L)

**Flow L — Home with Play** («Home with Play»), card K42, approved 2026-12-01 (B-0605, q54; the tablet's portrait page LB1 with the countries as a column, q60). Files in `design/cross-platform/cards/`: `K42-play-button.jsx` (the button; rules `K42-play-button.rules.md`),
`K42-play-home.jsx` (the bar, the status head, the countries strip, the provider sheet and tree, the search; rules `K42-play-home.rules.md`) and
`K42-play-home-pages.jsx` (the pages: phone, desktop Standard, tablet portrait); frames in `screens/L-play-home.jsx`, the steps and labels in
`flows/flow-L.js`. It is an app-only card, not a variant of F5: the extension has no bottom bar. If the person decides otherwise, the button moves to F5 and its replica.

### What it is, when

- Another Home for people coming from Happ and INCY: Play in the bottom bar, the state and the chosen server at the top of the page, the server
  list on the page itself. There is no mascot (or K40's Power Comet) and no server-choice button. It is the Home style «List» in Settings ›
  Interface (K43, `areas/settings.md`); the Home with the big Connect button stays the app's Home. Where to offer it first: the start stepper (B-0611).
- Approved: way 1 — on the phone the provider is chosen in the head through a sheet (q44, C), on the desktop the providers are a tree (q45, A), the search as
  drawn (q49), the button in its «Lens» look in every state (q52), the phone's server row with ★ only (q43), the Settings row and the state at the top as drawn.
- Shells: phone (LM1–LM11, LM14, LM15, LM20–LM25), desktop Standard (LS1–LS4, LS8–LS11), tablet in portrait (LB1). The landscape tablet already shows the list on
  Home (K36); Advanced on the desktop shows the table (K12): neither has the row.

| row | size | frames |
|---|---|---|
| phone | 390 × 844 | LM1–LM4, LM23, LM24 (the states of Play), LM5, LM6, LM7, LM8, LM10, LM11 |
| phone 360, provider and search | 360 × 780 | LM14, LM15, LM20, LM21, LM22 |
| narrow phone | 300 × 640 | LM9, LM25 |
| desktop Standard | 744 × 730 | LS1, LS10, LS2, LS11, LS4, LS8, LS9, LS3 |
| tablet, portrait | 800 × 1280 | LB1 |

| step | name | frames |
|---|---|---|
| 1 | Play in the bottom bar | LM1–LM5, LM23, LM24, LS10, LS11 |
| 2 | Narrow screen | LM9, LM25 |
| 3 | State at the top of the page | LM1–LM5 |
| 4 | Servers on the page — phone | LM1–LM8, LM14, LM15 |
| 5 | Desktop Standard and tablet in portrait | LS1, LS2, LS4, LB1 |
| 6 | The switch in Settings | LM10, LS3 |
| 7 | Search (q49) | LM14, LM15, LM20–LM22, LS4, LS8, LS9 |

What each frame shows: LM1 not connected (a tap on Play connects to Amsterdam 1, selected `surface3`; a tap on the provider's name in the head opens the sheet; a tap on a row selects the server;
a tap on a country scrolls the list); LM2 connecting; LM3 connected (status, time and traffic at the top; «Connected» in place of the protocol on Amsterdam 1, in a proxy mode the mode's word, LM30); LM4 error;
LM5 start before the core's first status («Collecting information»; Play 0.4, not pressable); LM6 no servers (no status block, K3's empty state with «Add configuration» in the
centre; Play 0.4); LM7 scrolled to Germany (the state and the provider's block stay with a line under the countries, Auto gone); LM8 a long press on Amsterdam 2 (row pressed, F18 menu
«Remove from favourites», «Check ping»); LM9 narrow, 300 (a 360 phone at the largest screen size): Play over the bar at the right edge, rows keep ★; LM10 Settings › Interface with the row on,
Play in the bar on the Settings tab too; LM11 Reduce motion, connecting (the header's logo still, Play the same as without the mode); LM14 the head's name with its arrow, the search
under it; LM15 the sheet «Choose a provider»; LM20 search inside the provider («Amst»); LM21 nothing found («Tokyo»); LM22 the sheet's search over all servers («United»); LM23 disconnecting;
LM24 reconnecting after a drop; LM25 narrow, connected; LS1 desktop not connected; LS2 connected, the cursor over a row; LS3 Settings › General with the row on; LS4 connected, the cursor over a provider in the tree;
LS8 search over all servers (Ctrl+F put the caret in it, «United»); LS9 nothing found; LS10 connecting; LS11 error with keyboard focus on Play; LB1 the portrait tablet.

### The Play/Stop button (K42-play-button.rules.md)

- The only control of the Home. The glyph says what a tap does: `play_arrow` connects (and retries after an error), `stop` ends the session. The contour says the state, as Power Comet's (K40) does.
  The glyph is always the contour's colour — they never disagree.
- **States.** Rest: the neutral 1 `border` ring (the pill's), `play_arrow` in `accent-blue-fg`. Connecting: a closed contour and `stop` in `warning-mark`; a tap cancels the attempt
  (q53; the mascot's and Power Comet's Connect do the same, B-0610, K9). Connected: a closed contour and `stop` in `accent-green-fg`; a tap disconnects. Disconnecting: a
  closed contour and `play_arrow` in `warning-mark` (the glyph already says what comes next); a tap connects once the stop is done. Error: a `danger` contour with one 56° break at the top right (the `border` ring
  shows in the break), `play_arrow` in `danger-fg`; a tap retries to the same server. The break is the only form that tells an error without colour. Reconnecting after a drop: as connecting —
  yellow contour and `stop`; a tap stops the attempts and disconnects; the status line tells it apart («Reconnecting», the session time in `muted-fg`: the session runs, there is no traffic).
  No servers, and before the core's first status: the rest look at 0.4 (F1 disabled), not pressable.
- **Look and sizes.** A circle 56 — the F5 pill's height — with the pill's shadow (the button is part of the bar and stands over the page, as the pill does). A contour 2 at the circle's edge over the `border` ring; none at
  rest. Glyphs: `play_arrow` 24, shifted 2 to the right (a triangle's centre of mass lies a third of its width from the base; unshifted it reads left of centre); `stop` 16 (a 24 square
  would weigh twice the triangle; 16 holds the same area, so the glyph does not swell when play turns to stop).
- **«Lens» look (q52).** The contour and the glyph stand on the state's `accent-bg` fill, the tone of the mascot's visor lens (F4: rest `accent-bg-blue`, connecting `accent-bg-yellow`, connected `accent-bg-green`, error
  `accent-bg-pink`). Green, pink and blue read at once, in peripheral vision too. The yellow lens is nearly white in the light themes (`accent-bg-yellow`): there the contour and the glyph carry connecting.
  It does not break K40's flat rules: the fill is even and one tone, with no radial glow. Power Comet's look A (`bg` inside the contour) was rejected.
- **Colours.** The shades of K40's ring and lone glyph: `warning-mark`, `accent-green-fg`, `danger` and `danger-fg`, `accent-blue-fg`; 3:1 and above on `bg` and on their own `accent-bg` in the four themes. No gradients, no glow, no comet.
- **Motion** (the person, 2026-12-02, B-0619): under Reduce motion nothing in the button moves — a frame only when the state changes, at once; outside it motion is allowed. The earlier «nothing moves in any state or any mode» was never the person's: it came from the Orbit's rule, set for Reduce motion only (B-0599), and was carried to every mode. No pulse, loader or rotation in either mode.
- **The glyph's morph** (B-0619, approved 2026-12-03, q83): outside Reduce motion play and stop morph into each other — a triangle and a square of four points each (the tip doubled), each point on a straight line; corners round all the way, r 2 → 2.67; the points are the glyph's outer edge less r (the triangle 19.68 × 24 shifted 2 right, the square 16), filled and stroked 2r with a round join, so the outer size holds. 200 ms, `GlitchMotion.stateDuration`, on `stateCurve` (ease) — Power Comet's crossfades into error take the same (K40). The colours of the glyph, the contour and the lens follow on the same time and curve; a closed contour that only changes colour takes the mixed colour. The error's break (and a contour appearing from rest or leaving to it) crossfades by opacity in the same 200 ms. A change mid-morph starts from where the glyph stands. Under Reduce motion every change is at once. Rejected: `sharedCurve` (92 % done at 80 ms — reads as a jump), 300 ms (lags the tap), 150 ms (the shape is not seen), a crossfade of two glyphs (a blur half-way), a rotation, a collapse and grow. Steps in K42 (every 40 ms, Dark and Light Neutral); live page `design/explorations/B-0619-play-glyph-morph.html`.
- **Connecting and reconnecting take the pointer, a press and the focus** as every other state (B-0610, approved 2026-12-03, q80–q81; K9 holds the cross-look rule): a tap stops the attempt. Frames LS12 (pointer), LM26 (finger). The screen reader's label while connecting is Cancel connection («Отменить подключение»), one on every look; reconnecting is Disconnect («Отключить», K9).
- **Pointer and focus.** Cursor (desktop): the contour 1 wider inward, at rest the ring is `divider` 2. Press (touch and cursor): the contour 2 wider, the ring `divider` 3. The ground does not change (K40's grammar).
  Keyboard focus: the F1 ring (`focus`, 2) 2 outside the round edge, the same in every state: focus outside, state inside.
- **Screen reader.** The label is the action, as the mascot's words: Connect, Disconnect, Retry; while connecting Cancel connection (q81); while disconnecting Connect. With no servers and before the status: Connect, unavailable.
  The desktop's cursor hint is the same word. The state is told by the status line at the top of the page, a polite live region: Not connected, Connecting, Connected, Disconnecting, Error, Reconnecting.
  The button does not repeat it in its label (every change would sound twice). «Reconnecting» and the labels are drafts for the copywriter; Connect, Disconnect, Retry, Connecting, Disconnecting are in `lib/i18n`.
- **The new `stop` glyph** (Material Symbols Rounded, fill 1, cropped to 24 × 24) is in the design's font; the app gets it through `icons-sync` with the button.
- Rejected: a yellow pause while connected (the glyph fought the green contour, and a pause promises a continuation a VPN does not have); a green play at rest (green means connected); the press blocked while connecting,
  as the mascot's (F4) — the `stop` glyph would promise an action the button does not do, and connecting to a dead server would hold the person to the timeout (q53); a separate reconnecting look (a break or dashes: the break is the error's, a dash is the same
  border drawn thinner; the cause is in the status line); a full state fill, a green circle with a `bg` glyph as Spotify's Play (`accent-yellow` is 1.8:1 against `bg` in the light themes and a yellow circle vanishes on white; the `bg` glyph on green needs a new derived variable);
  F1's loader or a rotation while connecting (under Reduce motion it would have to stand, and the button would have two looks; K40 rejected the comet); a word on the button (the state is at the top, the action in the glyph); `stop` 24 (a square across the glyph's whole box weighs twice the 24 triangle).

### The bar and the page

- **Reduce motion and what moves.** Under Reduce motion nothing moves in the button (LM11); outside it the glyph morphs (above); only the logo in the header changes — still. On the page only these move: scrolling under a finger, the pill's move between tabs (F17), the servers to their places when Ping all ends (K8; at once in the mode) and
  F1's loaders in Update and in a row's ping (Ping all's own button is the ring gauge while it runs, K8, whose arc turns and, in the mode, stands from the top and grows in steps) — they stay smooth in the mode, as K40 decided. The dots of «Collecting information» stand in the mode (K9).
- **Bottom bar.** The F5 pill and Play 12 apart, centred together, in the phone's 120 container. Play stands on every tab: the row does not rearrange between Home, Info and Settings (only the active item's width changes, as without Play), and the person can connect from Settings after changing a setting (LM10).
  Rejected: Play on Home only (the pill would jump by half a button between tabs, or a hole would gape where the button was).
- **Narrow screen.** It begins where the pill, the 12 and the button do not fit between the 16 sides. The app measures the pill: the language and the font scale set its width. In English at 100 % the row needs 310, in Turkish («Ana sayfa») 336, in Russian 328: on a 360 phone the button floats only at a large font scale; at 320 in the longer languages; at the largest screen size of a 360 phone (≈ 300) always (LM9, LM25).
  On a narrow screen the pill stands alone in the centre and Play floats over the page at the right edge: 16 from the screen's edge and 16 over the pill's top (the person's sketch). It lies over the right end of the row under it, where its ★ is (LM9), so the list ends with a padding of 120 + 72: the last row can be brought out from under the bar and the button.
  Rejected: a fixed breakpoint at 360 (in a large font the row would not fit above it, and in a short language the button would float for nothing); a 48 button beside the pill (lower than the pill's height: two heights in one row).
- **Desktop Standard has no bottom bar** — navigation is the rail. Play stands at the start of the status block, left of its two lines (LS1): the page's main element at the top, as a playlist header's Play. Rejected: Play in the rail (items 40, square, without words, and a 56 circle does not fit the 56 rail); a floating Play at the bottom right (it would cover the ★ and ping of the last rows, exactly where the cursor goes).
- **State at the top of the page.** Under the header, 12 above and below, sides 16: K9's status line (body-s; Error in `danger-fg`; connected: the session time `code-s` in green, traffic ↓ ↑ `code-s` `strong-muted` at the right) and under it the chosen server — the flag 24 × 16 and the name in headline, one line with an ellipsis (F7).
  Under 340 the traffic leaves the status line (it would hit the side); it is in Info (LM25). Unlike K9 the name stands in every state, rest too: there is no server-choice button, and Play must say what it will connect to. Under Auto, before the core names a node, `vpn_lock` 16 stands in the flag's place and the pool «Balancing across 30 servers».
  On the phone and the tablet in portrait the block is a band under the header (#1241, approved 2026-12-27): `surface`, the page's whole width, 72 at the ordinary text size, a 1 `border` line at its foot; no hue. Rejected: a card (24 higher, reads as pressable), a gap or a line alone.
  The desktop's block stays on the page. What stays while the list scrolls: «What stays», below. Desktop: Play at the left, the session time in K4's strip at the bottom, as K9 on the desktop; the traffic is not written (it is in Info). Without servers there is no block: K3's empty state stands in the centre (LM6).

### The phone's list

- On every layout with a pull gesture, pulling down updates the open subscription alone, even with no servers.
  Auto updates all subscriptions. My own servers and Favourites have no pull to refresh.
- K33's servers part in a narrow column, no shelf (the `phone` density: K33's touch density, the countries strip running the page's 16 to the screen's edge). It holds from 300 to 412.
- **Provider in the head (q44, C; LM1, LM14, LM15).** The open provider's name with a `keyboard_arrow_down` — one button; a tap opens an F6 sheet «Choose a provider» with K10's choice rows (radio, the same fact under the name); a tap on a row shows
  the provider on the page and closes the sheet. The name in the head is up to two lines, in the sheet the full width: never cut at any width or length. The order in the sheet is the TV's: Auto, Favourites, the providers by last use. The price is two touches instead of one; providers are changed seldom (the person).
  Rejected: K10's rows with a chevron (the chevron says «the servers open here», and here they open on the page) and with ⋮ (it repeats the head's ⋮).
- **Head.** The name (up to two lines), Update, Ping all and ⋮ as 32 icon-buttons 16 apart, like the phone header's actions (K33's `TvPaneHead` draws them so at the phone density): two labelled buttons and ⋮ would leave the name under 60 at 358. Facts, on one line under the name and the buttons (K33's `TvPaneHead`): the traffic and the expiry; «Updated at» would be cut at 358 — the loader in
  the button says an update runs (a ping runs as the stop's ring gauge, K8); under 340 the expiry goes too. Under the head, 12 below, the search inside the provider.
- **Auto** of the provider is under the search, as on the TV and the tablet; one line, no strategy caption (K39).
- **Countries strip.** The countries column (200 on the tablet) would leave the servers 142 at 358 — a server's name would get about 10 characters. So the column is turned into a tab strip above the servers (`CountryStrip`): the flag and the country in body, 32, 8 apart; the current country `surface3` and `fg`, the others `surface` and
  `strong-muted` — the language of the TV's name strip. A tap scrolls the list to the country, scrolling moves the mark. The only departure from K33's parts.
- **Server rows** are K36's row without the pulse: 56, the flag, the name over the protocol and ★ — ghost 32 in a 48 area; the ping of one server is in the long press's F18 menu, as in K11's sheet (LM8; the person, q43: «only ★»). The name keeps 214 at 390, 184 at 360, 124 at 300 (long names with an ellipsis).
- **What stays while the servers scroll (#1240, approved 2026-12-27; LM7, LM54–LM56, LM59, LM60).** By the free height, measured, at the ordinary text size with a strip: from 660 the state and the provider's block (its head, the search, the countries strip, 164); from 524 the block alone;
  lower, nothing. That is four servers of 56 under both, or three under the block alone, below a country's heading of 32 and over the 88 to the bar's top; one country has no strip, and both numbers are 40 lower. A larger text or interface gives the state up sooner. Auto goes up with the list.
  The lowest thing that stays has a 1 `border` line at its foot once rows run under it, no fade. At the top the cases look the same; the case changes with the room (a split screen, the text, the interface size, the language) or another provider, never under a finger, and the keyboard is not less room. A tapped country lands its heading under what stays.

### Desktop Standard and the tablet in portrait

- Desktop Standard 744 × 730: the window's header and the rail as they are, the page 24 from the rail and the edge; K4's strip at the bottom as in Standard.
- **Providers as a tree (q45, A; LS1, LS4).** A 176 column holds the search over all servers and under it the providers; under the open one, its countries, one level in, like a mail client's folders. A provider's row is the desktop list row 40: in the 16 slot the expander (`keyboard_arrow_down` on the open one,
  `arrow_forward_ios` 12 on closed ones) or the sign of Auto and Favourites, which have no countries; empty on a provider with none to show — no servers, or all in one country (#1236) — whose press opens it and folds nothing; the name in row-title, `fg` on the open one, `strong-muted` on the others; the selection ✓ at the end. The countries are K33's column rows (32, 4 apart), the flag on the line of the provider names, the current country `surface3`.
  ↑↓ walk the whole column, → goes into the servers; the cursor is `surface2`. All the providers are in view and one click away, and nothing grows across the page.
- At the right, K33's parts at the remote's density under a mouse (`pointer`): the head with ⋮, Auto with Update and Ping all beside it, the servers; they have 448. The cursor lights a row as focus does on the TV: `surface2`, ★ and ping visible (LS2); at rest only a favourite's filled ★.
- **Tablet in portrait, 800 × 1280 (LB1; approved, q60).** Across the screen's width inside the tablet's side insets, 24 (q57 rejected the phone's 500 column), at K36's touch density: K42's status; the provider's head with the provider picked through the sheet, all its facts, Update and Ping all in words, ⋮; the search inside the provider; Auto across the width; under it the countries as a 200 column beside the servers (536), as in landscape and on the TV. The head, the search and Auto stand; the column and the list scroll each on its own; the bar with Play centred. Rejected: the phone's countries strip over the 752 (≈ 480 of empty row between name and ping); the desktop's tree (the servers about 340).

### The switch in Settings

- K42's own row is superseded (B-0618, K43): the «Server list on Home» F3 toggle (`PlayHomeRow`, `rows_view`, a placeholder string with no description, q61)
  gives way to the Home style setting — Button / List / Table by thumbnails — where List is this Home. The reason the segments «Mascot / List» were
  rejected is gone: Reduce motion no longer sets Power Comet in place of the mascot (K40), and the look of the button has its own row, Connect
  button. The rows, their sheet and drawer: K43 in `areas/settings.md`. Frames LM10 and LS3 still draw the old toggle (K42's rules say they stay until K43 is approved; K43 is approved
  2026-12-02, q70, and the frames are not redrawn).
- Rejected earlier: the choice in a sheet (two values: a toggle names them).

### Search (q49)

- The person asked for server search; the TV Home that the list is built from has none. The phone's sheets already search: K10 over all servers, K11 inside a provider. The search is taken from there, F2 search and its sizes; no new component.
- **Phone** (LM14, LM20, LM21): under the provider's head, 12 below, an F2 search 40 «Search in Example VPN», inside the open provider only, as in K11. Searching other providers from under one provider's head is wrong (the person): a field under a provider's name says it searches in it.
  While there is text in the field Auto and the countries strip give way to the results, as in K11: a flat list of K11 rows (flag, name over protocol, ★) by ping. Auto is not a match for a query, and in a short list the strip has nothing to cross. Rejected: leaving the strip over the results (country tabs of which one or two show are noise over three rows); country headings in the results (K11 has none; the row's flag names the country).
- **All servers on the phone** is K10's search at the top of the provider sheet (LM15, LM22), 12 above the rows, as in K10. While it has text the providers give way to results: country headings (overline and a count, K33) and rows where the protocol's place holds the provider's name, as in Favourites. A tap on a result selects the server, shows its provider on the page and closes the sheet.
- **Desktop** (LS4, LS8, LS9): an F2 search 32 at the top of the providers column, 12 above the tree, over all servers. Ctrl+F puts the caret in it, Esc clears it and returns the open provider's servers. While there is text, the results take the place of the head and servers at the right — the same country headings and provider-bearing rows as the phone sheet; the open provider's country branch in the tree
  collapses: the results are not its own. A click on a provider in the tree clears the search and opens the provider. The cursor over a result shows ★ and ping, as in the list. The desktop's placeholder is «Search all servers», not K10's «Search by name, protocol or country»: in a 176 column that would be cut at «protocol», and «all servers» says what cannot be seen from the place — that the field does not search the open provider.
  Rejected: a wider column (the servers would lose width) and a field over both columns (it would separate the tree from the status and speak of the page, not of the providers).
- **Nothing found** (LM21, LS9): K3's heading «No servers found», no text, no button, in the middle of the results' place, as an empty provider on the TV. Rejected on the phone: a «search all providers» button in the empty state — a second way to the sheet's search.
- The keyboard is omitted on the phone frames (after Done): the pages do not draw the phone keyboard. «Search all servers» and «No servers found» are drafts for the copywriter; «Search in $provider» and «Search by name, protocol or country» are in `lib/i18n`.

### Rejected when it was approved (q44–q54)

- Way 2, groups «as Happ and INCY» (q46): a ribbon of collapsible provider cards with no countries strip — in a long subscription there is no jumping to a country, open groups push the lower ones down, and the form of Home departs from the TV's and the tablet's.
- The TV's shelf on the phone as first drawn: the screen's edge and the fade cut the tiles' names («SecureN…», «avourites»; the person, q42). A shelf of whole tiles (q44, A; was LM12): a long name is still ellipsised and the shelf holds the page's densest layer.
  Provider names as wrapping tabs on the phone (q44, B; was LM13): one more row with each subscription, and two strips of one kind on the page, providers and countries.
- The name in the head opening an F18 menu on the desktop (q45, B; was LS5): providers behind a click, while a list in view suits a mouse better. Names as wrapping tabs on the desktop (q45, C; was LS6): the rows over the head grow with each subscription. The TV's shelf on the desktop as first drawn: scrolling sideways is bad under a mouse and a keyboard (the person, q42).
- The button's look A «Orbit», Power Comet's (q52): `bg` inside the contour — on 56 a line of 2 px is thin, and rest, connected and error differ only by it and the glyph; «Lens» reads by its fill at once.
- A third column of providers left of the countries column on the desktop: the servers would have about 300 and a server's name about 180; a shelf paged with arrows at the edges: the same sideways scroll, with buttons.
