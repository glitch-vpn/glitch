# B-0382: Under «Through a server», a line warns that http subscriptions are visible to the server

Domain: design, app-ui, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-10, the person's answer on B-0359's open questions
Related: B-0359, B-0381
Size: S

## What happens

«Through a server» in Download updates carries every owner's download through the server the user
chose. Over plain `http` that server reads the subscription address, token included. The panel says
nothing about it: K15's frames NM19 and NP16 draw the server button and nothing under it.

## What should happen

While any subscription's address is `http`, a warning line stands under the server button in the panel's
`accent-yellow`, as the subscription card's http line does. Nothing restricts the choice. The person's
words: «ничего не надо ограничивать, но warning напиши как при импорте подписки с http адресом».

The design draws it first (K15: NM19 and NP16, and a frame without the line, or the rule that it
appears, so a golden can hold both). Then the app builds it, and the copy follows the design's text.

## How to see it

Settings › Connection › Download updates › Through a server, with one subscription added over `http`.

## Evidence

The implementation exists at `94a5c149` and was taken back by `51dd728e`, since it was built before the
frame: `settings.updates.serverInsecure` in six locales, a bare `accent-yellow` `body-s` `Text` under
`_UpdatesServerButton` in `updates_panel.dart` shown while `subscriptionsProvider` holds an `insecure`
subscription, three widget tests, and the lines in `docs/map/app-ui.md` and `data.md`. A reverted
revert brings it back once the frame matches it.

English text as built, to be approved with the Russian: «Warning: http subscriptions are visible to this
server» and «Внимание: http-подписки видны этому серверу».

## Notes

`GlitchContentWarning` (F5) is the boxed alternative the style review named; the existing http lines
(`subscription.insecure`, `addConfig.insecureLink`) are plain coloured text, which is what the person
pointed at. The condition counts every subscription, not the chosen server's provider's, because an
explicit server choice carries every owner's download.

## Closed, 2026-11-10: not wanted

The person: the line says nothing the user can act on. A subscription over http is already marked where it
is read (K11's http subscription line, subscription.insecure, and «insecure http link» at import), and
the exposure through a chosen server is the one the http address has on any path, a plain connection read by
whoever carries it. The panel is Advanced, used with understanding. Nothing was drawn and nothing is built;
the implementation stays in 94a5c149, taken back by 51dd728e.