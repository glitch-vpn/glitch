# K19 · DNS — rules under the card
Status: proposal #1232

## Standard

- There is no DNS tab and no DNS screen of its own: in Standard the DNS server is the last Routing section, «DNS SERVER» (an overline and
  the rows), under PROVIDER RULES and the link «N more rules in Advanced mode»; on the desktop — in the column of 640, on the phone — on the
  Routing screen. Standard does not show the Connection tab, so the choice lives here.
- One F19 choice block, LIST_ROW rows — 48 on the phone, 40 on the desktop — with an F3 radio: Automatic, Provider (0.4 and «Not
  set by provider», if the provider sent no server), Cloudflare, Quad9, AdGuard, Google (the address at the end of the row),
  Custom. Only Custom opens, under the row, 4 below, an F2 field; the typed address is kept while another
  option is chosen in Standard. 4 under the field, a formats row, and 8 on the engine's tag «DoT: Mihomo only». One's own records are only in Advanced.
- The server field (F2, «Width and wrap»): one server a line, a DoH address wraps on a token boundary, the field grows
  by lines of 20, and nothing is cut. The formats row is the field's message row: on an error its place is taken by the message in
  danger, and the field's ring is danger («Not a DNS server address» — a draft of the string).

## Advanced · a group's DNS

- DNS is part of a routing group, not a tab of its own. In Routing's right column it is the DNS row (the dns icon) beside Split
  tunneling and Geo files: at the end a value — the group's «DNS through VPN» servers, comma-separated, one line with an ellipsis
  — and ›; a group with no DNS has no value. A press opens the «DNS» panel (the dns icon): an F12 drawer on the desktop, a sheet F6
  with no × on the phone; the fields stand one under another, the label above the field (8), 24 apart: DNS through VPN, DNS bypassing VPN,
  Domain Strategy (K14 segments of 32, on the phone the full panel width; under them «Xray-Core only» and a warning) and,
  in every group of your own (including My rules), Custom DNS records. There is no footer: a field is written when it loses focus.
  There is no «Use provider DNS settings» switch (B-0314).
- The server chosen in Standard stands here in the default group's «DNS through VPN», in place of any address Custom holds. A
  server typed there is the choice in Standard too, and an emptied field is Automatic.
- Which DNS is used: the first enabled group in order that applies to the server and sets DNS, the default group's like any
  other. That is read in the view «See what applies to a server» (K16): the DNS section — the servers, Domain
  Strategy and «From <group>». In the group's DNS section itself there is no «whose DNS» row and no dimming.
- FakeIp is a setting outside the groups: at the top of Routing's group column, with Catch All (K16), not here.
- Custom DNS records are rows: an F2 field for the domain and an icon-btn delete_forever on its first line (on the phone —
  only in edit mode), 4 on a field of addresses (one a line), ending where the domain field ends; both fields have
  message rows. The records are 8 apart with a border line between them, and at the bottom an F1 link with an icon, «Add record» (a draft). JSON
  is only through the group's Export and an import into a new group. A bad record — a danger ring and a message in its field's row
  («Not an IP address» — a draft).

## Phone, and a provider's group

- Phone: DNS is a row of the same F19 block as Split tunneling and Geo files, the value on a second line and ›; a sheet F6 with
  every field — two servers, Domain Strategy (the label, segments the full width, «Xray-Core only», the warning) and
  Custom DNS records, which have «Edit» on the right of the label row.
- The phone's records: both fields the full width of the row's column (334), with their own message rows; on the right of the label row, «Edit»
  (a draft) — F1 secondary compact 32. In edit mode the domain field has a dense ghost icon-btn × (close) 24 with a glyph of 12,
  muted-fg, in a slot of 32, the fields narrow to 294, and the button reads «Done». × removes the record at once: an F8 success toast «Record
  removed» (a draft) with Undo, 5 s, 358 wide.
- A provider's group: its DNS is edited as its rules are — the same fields, with the format rows and the tags; under the group's header
  the row «Changes are reset when the subscription updates» (K16) says that updating the subscription puts back the provider's
  values. A provider's group has no record editor. A group made from a file belongs to you (K16), even
  when its rules came from a provider. Its records open here just like those of My rules (NM93, NP58).
  With no records, Add record stands alone. Edit appears on the phone with the first record.
- A blocked Domain Strategy (the engine is not Xray): the control at 0.4, the mark «Xray-Core only» in warning-fg.
