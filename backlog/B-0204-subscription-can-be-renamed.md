# B-0204: A subscription can be renamed, where the page says its name is the provider's

Domain: data, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-10-21, B-0080's conformance suite, `ConfigRepository.renameProvider` and `home_screen.dart:529`
Related: B-0080
Milestone: B-0067 (M1)
Size: S

## What happens

`subscription.md` says a subscription cannot be renamed: `profile-title` is its name.
`ConfigRepository.renameProvider` renames a provider of any kind, and the home screen offers it on every
group's title.

## What should happen

Only the user's own configs are renamed, as the provider's menu on the pages already draws (Account,
Support, Delete, no Rename); the repository refuses a subscription.

## How to see it

`flutter test test/conformance --run-skipped`: «Metadata profile-title: subscriptions cannot be renamed»
fails; its `skip:` names this card.

## Done

897f5bc: The repository refuses to rename a subscription (`ProviderIsManaged`) and the menu offers Rename only on the user's own configs.
