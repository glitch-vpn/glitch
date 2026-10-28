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
