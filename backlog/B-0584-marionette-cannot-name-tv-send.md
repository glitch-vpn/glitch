# B-0584: Marionette cannot name the TV band's Send

Domain: app-ui, repo
Kind: debt
Weight: cosmetic
Found: 2026-11-26, B-0577's QA walk on the Mi TV Stick
Related: B-0577, B-0473

## What happens

`tvSendAction` (`lib/core/ui/tv_link_send.dart`) draws Send in the TV band through a remote stop that
Marionette's listing does not show, so a walk cannot name it and reads its box off a screenshot.

## What should happen

Send is listed by Marionette like the band's other stops, so an agent's walk can press and measure it.

## How to see it

TV36 or TV32 on the stick with the Marionette entrypoint (`tool/qa/main_marionette.dart`); list the
elements: Send is missing.

## Notes

Probably a missing mapping in `tool/qa/marionette_configuration.dart` for the widget `tvSendAction`
builds.
