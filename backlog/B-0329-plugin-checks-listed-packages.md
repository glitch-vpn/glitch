# B-0329: A connect with an app rule loads every installed app's label

Domain: vpn, platform
Kind: debt
Weight: cosmetic
Found: 2026-10-29, the review of the app's installed-apps check for split tunnelling
Milestone: B-0068 (M2)
Lands in: glitch_vpn_core_plugin (new ref), then this app

## What happens

To keep a split-tunnel whitelist to installed apps, a connect with an `app → proxy` rule reads the whole
installed-apps listing (`appsListing`), which loads a label for every package (about 360 on the test
phone), though only the names are used; on a reconnect the read runs while the tunnel is down.

## What should happen

The plugin answers which of a given list of packages are installed (`getApplicationInfo` per package, as
its own whitelist guard already does), and the app asks only for the apps its rules name.

## Card
Goal: A connect with an app rule asks the system only about the apps its rules name, not for every installed app's label.
Out of scope: the installed-apps picker, which still lists every app with its label.
Domains: vpn (glitch_vpn_core_plugin, Android: a method answering which of the given packages are installed), platform (this app: the split-tunnel check calls it instead of `appsListing`)
Contract: the plugin's new method, in the plugin's own words; it lands as a plugin release with the core's next tag
Design: none
Copy: none
Flows: from `dart run tool/areas.dart --files <changed>`; the coordinator connects with an app rule on the phone
Done when: the plugin's gate passes with a test for the method; the app's areas' tests pass and `flutter analyze` is clean against the new ref
Base: glitch_vpn_core_plugin main at 32e968b; oss at the merge of the core release

## Done

Plugin v0.2.11 (b1f4181, feature 4e113cd); app 3db93e31 with the pin 1082c22b. A connect with an app rule
asks `appsInstalled` about the packages its rules send through the tunnel and nothing else. Walked on the
phone: every connect made one `appsInstalled` call (two names up, one installed back) and no
`appsListing` (the base build's returned 26,860 bytes, about 359 packages); a package that is not
installed does not break the connect; the first connect is about 0.85 s faster (0.98 s against 1.83 s).

## Cost

- domain-dev (Sonnet): 90k tokens over three rounds, 11 min; reviewed with the core (1 warning, the crash).
- fullstack (Sonnet): 83k tokens, 3 min.
- qa (Opus, medium): 207k tokens, 20 min.
