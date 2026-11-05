# B-0336: A plain SOCKS or HTTP server is not marked as unencrypted

Domain: design, app-ui, copy
Kind: feature
Weight: blocks a release
Found: 2026-11-04, the person's decision on B-0317; the security review of its app half
Related: B-0317
Milestone: B-0072 (M6)

## What happens

The app reads plain `socks://` and `http://` servers (B-0317), which send the login and every destination
in the clear. `ParsedServer.isUnencrypted` / `isUnencryptedProxyLink` say so, but nothing draws it, and
the K8 protocol line gives socks and http the neutral `strongMuted` colour as a placeholder.

## What should happen

The person, 2026-11-04: such a server is marked as unencrypted wherever a server is shown (the server row,
the details, the connection card); `https://` is not. The design draws the mark and names the socks and
http colours in K8 first, the copywriter writes the string in six locales, then the screens read the flag.

## Card
Goal: The pages draw the mark of a plain SOCKS or HTTP server wherever a server is shown (B-0336), and the geo card's state when it shows the built-in address rather than a provider's (B-0027).
Out of scope: any Dart; copy beyond English placeholders.
Domains: design (`design/`), and the design index.
Contract: none.
Design: server rows and the table (K8, K12, SS4, SP1), the server's details, and the geo card K17. Read `docs/map/design-index.md` first; reuse components; generated UI-kit cards change through `tool/design/cards/`.
Copy: none (English placeholders only).
Flows: none.
Done when: the frames render from disk and are checked against the «Review rules»; the index regenerated and committed; a list of the new or changed frame ids.
Base: oss at a4f07317

## Drawn, 2026-11-05

1a6b0051 (K8 `UnencryptedMark` in `ProtocolLine`; K11, K12 specimens; SS4, SM4, SP1 through the shared
samples; the table shows the glyph with the word in its tooltip) and 37e8113d (K17's built-in address as
a placeholder, B-0027). Decided by the coordinator: an `https://` proxy is encrypted, reads `https` and
takes no mark, so the app tells the schemes apart instead of printing `http` for both. Left for the UI
task: K5's details and the K4 bar's Details write the protocol by hand and do not draw the mark; F2's
card should name K17's wrapping placeholder as an exception to «a placeholder fits the field's width»;
the word «unencrypted» needs its six locales; contrast is B-0355.

## Card, the app
Goal: A plain SOCKS or HTTP server carries the «unencrypted» mark wherever a server is shown (K8 `ProtocolLine`: list row, table row with the glyph and a tooltip, K22 summary, F19 server row, K5 details and the K4 bar's Details), and an `https://` proxy reads `https` with no mark.
Out of scope: the contrast of warning words (B-0355).
Domains: app-ui (`ProtocolLine` and its users), data only to tell http from https proxies if the parsed server does not already.
Contract: none.
Design: K8, K11, K12, SS4, SM4, SP1, K5; the pages win.
Copy: merged (`serverSelection.unencrypted`).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: drawn where the frames show it, goldens moved looked at; a test per scheme; analyze clean; areas' tests green.
Base: oss at f6c47334
