# Add Config (flow A)

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Flow A — Add Config.** Frames around the stepper (K7), in `screens/A-desktop-*.jsx`, `screens/A-phone-*.jsx`, on
`system/add-shared.jsx`; containers as in the stepper: the F12 drawer on desktop in both modes,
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
  (`glitch://routing/add/`) — its import (AM11). Anything else — «Not a Glitch code» 8 under the camera in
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
- **Link opened from outside:** a `glitch://` link. No «Opened from another app» line. AS8 / AP7 /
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
  the person approves it); a local new address is refused before anything is stored (AS19,
  AP14, AM22): the block's ring and the message «Can't move to a local address» in `danger`, no Move.
- **Routing link (B-0249):** `glitch://routing/add/` adds a rule group of the user's own beside the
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

- **Edit config (K7, flow S step 28; B-0691, approved 2026-12-09):** a server of the user's own (My own servers) has «Edit config» in its options after Rename (K11, K12, K36; on the TV K33); a subscription's
  server has none — its next update would overwrite the edit. It opens K7's editor filled with what the server holds, titled «Edit config», in the container Share takes from the same options: the
  phone's sheet without × and ← back to My own servers (SM47), the simple desktop's drawer with ← (SS33), a drawer of its own over the advanced table (SP26), the tablet's touch drawer (TB35).
  Under the field: Paste (puts the clipboard in place of the text) and Save (F1 secondary, `check`, full width) in Add's place; no QR, no Supported formats, no Send to TV. Save is off while the
  text is the server's own and on after a change (SM48). Save reads the text as Add does and replaces the server where it stands: its name (the user's — a name the text carries is not taken), star,
  place in the list and whatever points at it stay; the container closes with no toast, and the ping re-measures if the address moved. A refused Save keeps the editor open, the ring `danger` and one
  body-s `danger-fg` line under the field: «unsupported format» (SM49, SS34), «3 servers found, keep one» (SM50), «Already in My own servers» (SM51); the line goes once the text changes. The edited
  server is the one connected: the container closes and K16's toast «Applies on next connection» with «Reconnect» rises (SM52, SS35, SP27; on the TV it takes the focus, TV44). Closing with a changed
  text not saved (×, Esc, the scrim, a swipe, Back) opens F13 «Discard changes?» — «The server keeps its config.», Cancel · Discard (danger), icon `edit_note` (SM53). The TV has no editor (B-0648: a
  room sees the screen, and a D-pad cannot type sixteen lines): Edit config there is a screen under Home waiting for the new config from another device, naming the server (TV162); what arrives is
  confirmed without its text, the name the user's and the address the new one, with Save in focus (TV163); a text that cannot replace the server closes that code and opens a new one with a full two
  minutes, the reason in `danger-fg` (TV164). Rejected: a form per protocol; the server's name as the title; a «Server updated» toast; a QR beside Paste.
