# B-0675: The protocol line shows the link's security, not only its transport

Domain: design, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-12-06, the person («the encryption should show too, not only the transport, say reality|tcp»)
Related: B-0670, B-0336

## What happens
K8's protocol line names the protocol and its transport («vless xhttp»). Whether the link runs over REALITY, TLS or
nothing is not on the line; only a plain SOCKS or HTTP server carries the unencrypted mark.

## What should happen
The line also says the link's security, so a user can tell a REALITY server from a TLS one and from one without
encryption, on every surface K8's line appears (phone, desktop, TV, the tables, the confirmations). The pages decide
the form first (K8), the person approves it, then the code follows.

## Notes
For the design: the person's example is `reality|tcp`; the pages ban separator glyphs in such lines (B-0051), so the
form is for the designer to propose; whether TLS, the common case, is named or only what differs from it (REALITY,
none); the line's length on the narrowest phone and in the desktop table; what the line says for protocols without a
TLS layer (ss, hysteria2, tuic, wg, awg).

## First proposal rejected, 2026-12-06 (q123)
K8 «protocol security transport» with the transport cut when the line is short (`834c19a23`, `1d3eaf354`, `97ec5f45a`):
the person rejected it as drawn — on the 320 phone the line and the row's name are cut, and on the TV with the country
column open even the protocol is. Kept: the security on the line, graphically distinct from the transport, no glyph
separator; the unencrypted mark on VLESS with no TLS and no VLESS encryption. New constraint: nothing on the line is
cut on the 320 phone or the TV with countries open. Redrawn as a second proposal.

## Second proposal approved, 2026-12-07 (q124)
The person approved the second proposal as drawn, with no changes («it came out well»): K8 «protocol security
transport» with the security word in the protocol's colour and the transport in `muted-fg`; `tls` written as `reality`
is; no word where the protocol fixes its own encryption (hysteria2, tuic, anytls, https, wg, awg, ss); the unencrypted
mark on VLESS with no TLS and no VLESS encryption; the ping moved into the name row so the protocol line takes the
text block's whole width (K11, K33); the advanced table's Protocol column 160; K33's pings shift once with the country
column. The limit they accepted with it: an unencrypted VLESS over xhttp or httpupgrade with the mark does not fit on
the TV with the country column open (httpupgrade not on the 320 phone either), and there the transport yields while
the mark stays whole. The mark's Russian «без шифрования» (97) and German «unverschlüsselt» (85) do not fit the TV with the country column open (78), so the copywriter shortens them.
Frames: K8, K11, K12, K33, TV157 (`6e88f7dcd`), marked approved in `design/cross-platform/cards/K8-ping-protocol.rules.md`.

## The mark's word, 2026-12-07 (q125)
The person chose «не защищено» for the Russian mark (76.7 px in `body-s`, inside the TV's 78), the browser's own words
for a page sent in the clear; «без защиты» and keeping «без шифрования» were the other options. English stays
«unencrypted»; German becomes «ungesichert» (64.2) in its place, since «unverschlüsselt» (85.7) does not fit; tr, zh
and es fit as they are.

## Card
Goal: every K8 protocol line names the link's security, `vless reality tcp`, `trojan tls httpupgrade`, as the approved
K8 rules say, and is never cut; a VLESS link with no TLS and no VLESS encryption carries the unencrypted mark as socks
and http do.
Out of scope: the core's reports (a line drawn from the core's report alone keeps what the report carries); new
protocols or transports.
Domains: data — the security a link chose, read from the link the way `isUnencryptedProxyLink` reads it
(`lib/data/sources/share_link_server.dart`): `reality`, `tls` or none for vless, vmess and trojan (trojan's default is
tls), and the plaintext VLESS case added to the unencrypted test. app-ui — `ProtocolLine`
(`lib/core/ui/badges/protocol_line.dart`) draws the word between the protocol and the transport; the server rows put
the ping in the name row and give the protocol line the text block's width (K11 on phone, desktop and tablet, K33 on
the TV); the advanced table's Protocol column 160 and Server 168 (K12); every other place the line is drawn (K5, K22,
K29, F19, TV155) and the sample data; K7's Security row in the Server block (TV86, TV153) goes, since the line now says it.
Contract: none new — the security word is one more value read from the raw link beside the transport, the unencrypted
test widened in place; no second parser.
Design: K8 rules «Защита ссылки» and «Строке протокола — вся ширина» (approved 2026-12-07, q124), K11 `pingAbove`, K12
`protocolWidth`, K33 `pingAbove`, TV157. Measurements: 320 phone protocol line 192, TV with countries open 167, K12
column 160, F19 line 250.
Copy: `serverSelection.unencrypted` shortened by the copywriter to fit beside «vless tcp» within 103 on the 320 phone and
78 on the TV with countries open (en 69 fits; ru «без шифрования» 97 and de «unverschlüsselt» 85 do not), the person
approving en and ru.
Flows: from `dart run tool/areas.dart --files` on the changed paths.
Done when: unit tests for the security read (vless reality, tls, none with and without encryption; vmess tls and none;
trojan default and reality; a protocol with no word); goldens for K11 at 320 and 390, K12, K33 with the country column
open and collapsed, F19, each looked at; `flutter analyze` clean; areas `--check` and the named tests pass;
`dart run tool/merge_task.dart <branch> --dry-run --no-tests` passes.
Base: oss at dac971a39

## Done
Merged into oss at 97c8e9dd7 (2026-12-07): `294eedbd1`, `b79ccc121`, `b2232b42c`, `b26e93895`, `08b041107`,
`d8a384c16`, `97c8e9dd7`. The line reads «protocol security transport» on every surface the card lists, the ping sits in
the name row on K11, K36, K42 and K33 and stays in its column in every row state, the advanced table's Protocol column
is 160, plain VLESS (no TLS or REALITY, no VLESS encryption) carries the mark, `reality` is read for VLESS and Trojan
only, and K7's Security row is gone. The mark reads «не защищено» in Russian and «ungesichert» in German. The
first round's report counted only part of the golden folder; the coordinator ran it whole (1887 passed) before the
merge, and the merge ran every other suite.

## Cost
fullstack (GPT-6.2 Sol in Cursor), two rounds, the second stopped once its commits were in when Cursor's third-party
allowance ran out; copywriter (Claude Sonnet), about 155k tokens over two steps; domain-reviewer and style-reviewer
(Gemini 4 Neon in agy), a review each and one recheck.
