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
