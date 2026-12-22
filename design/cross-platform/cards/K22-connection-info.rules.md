# K22 · Connection info — rules under the card

## The advanced strip

- Under the window's header, the full width of the body 1124 (1180 − the rail's 56): height 48, padding 0 16 —
  its line of 16 stands 16 under the header, as far as from the left (K2) — slots 24 apart on one axis, a border line of 1px along the bottom. No vertical lines and no
  separator marks between the slots.
- The slots: a flag 16×12, the server's name in body-s fg and the country in body-s muted-fg, 8 apart; avg_time 12
  and the session's time in code-s; «IPv4» and «IPv6» — each its own slot, a label-s muted-fg label 8 before the
  code-s value; the K8 protocol «vless xhttp»; arrow_downward 12 and downloaded; arrow_upward 12 and uploaded (the
  icon and the value 4 apart). At the right edge — the status in label-s in the state's colour.
- Session values only while connected, otherwise «-» in muted-fg, as in K5. With no server chosen, the server's
  slot reads «Server not selected» in body-s muted-fg, and there is no protocol slot. The server's name is the only
  slot that grows: it takes all the free width of the strip, and the other slots keep theirs. A long name ends in
  an ellipsis, shows whole in the tip on hover, and copies whole.

## The strip in the simple window (approved 2026-12-02 B-0632)

- In the simple window Info stands in a body of 688 (744 − the rail's 56), and one line of slots does not fit:
  without the server's name the slots and their gaps take about 820. The strip becomes two lines of 24 (padding 12
  16, height 72, a border line along the bottom). The first is the server, the time, the protocol, the traffic and
  the status, in the one line's order. The second is IPv4 and IPv6 alone, from the strip's left edge. The threshold
  is the width: where one line holds every slot whole, the strip is one line (the Table window, 1124).
- Why the addresses go down: an address is a value one checks by eye, and it is not cut with an ellipsis (F2,
  «Width and wrapping»). An IPv6 can run to 39 characters (about 280). On their own line both addresses are whole
  even in the worst case (about 480 of 656). The first line, with the other slots, keeps about 185 for the
  server's name, and the name yields with an ellipsis, as always. The specimen: K22, «688 — the longest IPv6».
- It follows the approved «short desktop toolbar» (K24, B-0577) on the same page: what does not fit on one line
  wraps to a second line at the full width. The threshold is the width, not the language or the scale.
- Rejected: addresses with an ellipsis (as in the first build, «194…», «2a03:…») — the address is cut, and people
  come here to read it. Dropping the addresses from the strip in simple — the same page loses what it is opened
  for during support. Addresses in a tip over the server — a value one copies, hidden behind a hover. A strip that
  scrolls sideways — nothing on the page scrolls sideways. Traffic on the second line with the addresses — with
  the longest IPv6 the line has nothing left (about 655 of 656).

## Addresses and status

- The core reports each family on its own (onExternalIpChanged). While there is no address, the value's place is a
  connectionInfo.address phrase in body-s muted-fg: «Not reported yet», «Not available on this engine», «Off for
  this session», «Could not be checked». The IPv4 / IPv6 label says whose phrase it is.
- The status is connectionInfo.state: Connected accent-green, Connecting and Disconnecting accent-yellow, Error
  danger, Disconnected muted-fg.

## Proxy mode (K15, B-0030; approved 2026-12-17, #34)

- When the mode is not VPN, the proxy's address stands where the state is read, as an F1 link · code — as under
  the mascot (K9). Advanced — at the strip's right edge, in place of «Connected», a slot like IPv4's: «Proxy» in
  label-s muted-fg for both proxy modes — the shortest word, and the server's name yields to it — and 8 after it
  the address (IP7). The phone — the mode's word is the card's header, and the address its first row, «Address» (IM15,
  below). A TV's card has none of it: the TV has the VPN alone (K15). The link opens the same panel: an F12 drawer on the desktop, an F6 sheet with no × on the
  phone (ProxyAccessDrawer, ProxyAccessSheet) — from Home (SS8, SM13), from the advanced mode chip (K4), and from
  here.
- The panel — the title is the mode's word («Proxy», «System proxy»), one F19 block of value rows: Address, Login,
  Password — the value in code-s fg, wrapping at a token edge, copy on the right of the label's row, confirming
  itself (F1 «Copied», no toast). At the bottom an F1 secondary at full width, «Copy as URL», with copy:
  http://login:password@host:port, and with no Auth and in System proxy, where the panel is the address alone —
  http://host:port. The port serves HTTP and SOCKS5, and under socks5:// a program may look a site's name up itself, past
  the proxy, so the URL names http. Nothing is edited here. The values are
  set in Settings › Connection › Proxy (K15).
- The decision: the credentials live in one panel, and Info points at it rather than keeping a copy. Rejected: a
  second advanced strip and a phone section with the address, the login and the password (the first drawing) — the
  same secret in two places, the password always on a screen one captures to share logs, and 40 of the table's
  height for three values. Dropping the proxy from Info entirely — Info reads the connection, and the address it
  listens on is part of it.
- The phone's card (IM15, #34, approved 2026-12-22): no text of a proxy mode reads as protected (the person, 2026-12-18), so
  the header says the mode's word, «Proxy», in «Connected»'s place and its green, and the address stands on a row of its own,
  «Address». Not running — «Proxy not running» in place of «Disconnected», and «-» on the row. Connecting and an error keep
  their words. Rejected: «Running» in the header — of what, only the row under it would say.

## The phone's card

- The Info screen is K13's connection card (a surface fill, no ring, radius 12, padding 12): a header of 32 with
  mobiledata_arrows and the status word in label in its colour. It does not collapse — it is the screen's main
  content.
- 8 under the header, rows of 24 with no fill and no zebra: a label-s muted-fg label on the left, the value at the
  right edge — names in body-s fg, the country with its flag, the K8 protocol, addresses, traffic and time in
  code-s. Provider, Server Name, Country, Protocol, IPv4, IPv6, Downloaded, Uploaded, Duration — always. With no
  connection the session values are «-» in muted-fg, as on the strip and in K5.
- A balancer pool — «Balancing across 4 servers» (connectionInfo.live.balancing) in place of the server's name,
  with no country. With no server chosen — «Server not selected» in body muted-fg.
