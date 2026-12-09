# B-0687: About links the Telegram community

Domain: app-ui, copy, design
Kind: idea
Weight: cosmetic
Found: 2026-12-08, the person (q141)
Related: B-0685

## What happens
The community lives in a Telegram supergroup (B-0685), and the app does not name it.

## What should happen
About has a row that opens the group's address on a tap, handed to the system as the documentation link is. AGENTS.md's
hard rule names it beside the two addresses it allows. The row is drawn on the pages first, its strings in six locales.
Before v1.

## Notes
The app never opens a connection to Telegram: the system opens the address.
Weighed (q141): right; clients of this kind show their community in About, and a tap that hands an address to the system
is not an endpoint.

## Decision, 2026-12-09 (the person, the design and the label)
About's last block holds the Telegram row over «Open-source licences», F19's link row with the trail `external` and
the Telegram glyph already in the font, opening `https://t.me/glitch_vpn_client` through the system on a tap: phone
NM61, desktop NS23 and NP38, tablet TB36, the K20 card's column. On the TV, where About's links write the address out,
TV165 is a read-only row with the address and no focus. The label is «Telegram group» / «Группа в Telegram».
Weighed: right; it is a group people talk in, not a read-only channel, and clients of this kind show their community in
About; the TV row follows how About's other links read there, so the remote never stops on it. What it changes: AGENTS.md's
hard rule names the address beside the two documentation addresses it allows.

## Done
Pull request #7: About's last block holds «Telegram group» over «Open-source licences» on the phone, the desktop and
the tablet, opening `https://t.me/glitch_vpn_client` through the system as «Source code» does; the TV writes the
address out in a row the remote does not stop on. The label is in six locales, and AGENTS.md's hard rule names the
address. The About goldens and the phone Settings goldens the row lengthens were redrawn and looked at. Not walked on
a device yet.
