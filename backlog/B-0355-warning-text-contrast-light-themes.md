# B-0355: Warning words in `accent-yellow` are hard to read in the light themes

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-05, the B-0336 design pass (`design/cross-platform/kit-servers.jsx`, `UnencryptedMark`)
Related: B-0336, B-0301
Milestone: B-0401 (M9)

## What happens

A warning written as words in `accent-yellow` at body-s — the new «unencrypted» mark (K8), F2's «insecure
http link» and K11's http warning — reads at about 1.8:1 on light-neutral `bg`, below the 4.5:1 the
system asks of text.

## What should happen

The pages give warning text a shade that holds 4.5:1 in the light themes (a token, in four themes), and
the app follows through `tokens-sync`.

## Done

19769116 (pages: `warning-fg` in four themes; warning words use it, `accent-yellow` stays on rings, icons, bars
and colour codes) and 0f75e0c2 (Dart: `warningFg`, the field tone owns its colours, 56 light goldens; a test
holds the token to 4.5:1 on every surface). Light themes measure 4.56–6.59:1; the rest is B-0410.
