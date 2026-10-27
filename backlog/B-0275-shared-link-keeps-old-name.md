# B-0275: A renamed server is shared under its old name

Domain: data
Kind: defect
Weight: cosmetic
Found: 2026-10-27, B-0251
Related: B-0251
Milestone: B-0070 (M4)

## What happens

Share (K29) shows and sends a server's stored `rawLink`, which a rename leaves unchanged, so the link
carries the old name in its fragment (or VMess's `ps`), and whoever adds it sees that name.

## What should happen

The shared link carries the name the user gave: a per-protocol rewrite of the link's name (the fragment
for the URI schemes, `ps` for a VMess JSON payload), the rest of the link byte for byte as stored.
Tests per protocol that only the name changes.

## Done

019f8f5, ae97e91: `relabelLink` rewrites only a link's name — the fragment for the URI schemes, `ps` in a
VMess JSON payload in its own base64 flavour — and puts the server's flag back in front, so a shared
link parses back to the user's name and country. Share's text, QR, copy and system share use it.
