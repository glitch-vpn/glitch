# B-0368: Disable IPv6, Disable UDP, Share HWID and the balancer strategies belong to Advanced

Domain: design, app-ui
Kind: idea
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build
Related: B-0123, B-0020, B-0059, B-0323

## What happens

On the phone, Settings › Connection draws «Share HWID with providers», «Disable IPv6», «Disable UDP» and
one balancer strategy row per engine in Standard as well as in Advanced; only the TLS fingerprint and
Download updates wait for Advanced. The pages draw them so: K15 holds HWID, IPv6 and UDP on the desktop
and the phone, K14 the balancer strategies.

## What should happen

The person's word: these four settings are Advanced's. Standard on the phone and on the desktop shows
none of them. What a user set in Advanced stays as they set it when they return to Standard: the stored
values stay in force while the rows are hidden, and nothing resets them. A balancer strategy chosen in
Advanced therefore still decides how Auto picks in Standard.

The pages change first (`docs/map/design.md`): design draws it, the person approves it, then the
screens follow.

## How to see it

Phone, Settings in Standard: the CONNECTION section lists them (`phone_settings.dart`, `_Home`). The
simple desktop shell: `desktop_settings.dart` was not read for this.

## Evidence

2026-11-06, d3c7fce1 on `app.glitch.vpn.debug`: the rows are drawn in the Connection group with
`preferences.desktopAdvanced` only gating TLS fingerprint and Updates.

## Notes

The existing gate for TLS fingerprint and Updates shows the pattern. Whether Standard says anything
about a hidden setting that is on (a line, a mark) is design's to propose; the person's rule only says
the value is kept.
