# B-0058: The About page shows no versions of the core and its engines

Domain: app-ui, vpn
Kind: debt
Weight: cosmetic
Found: 2026-10-20, B-0005's review; the source is on `wip/old-figma-ui`
Related: B-0005, B-0012

## What happens

K20 («О приложении — версии и копирование») shows the app's version and the core's and each
engine's. The app reads none of the core's. The uncommitted work had `VpnService.coreVersions()` and
a keepAlive `coreVersionsProvider` for it; they were held back from B-0005 because nothing read them.

## What should happen

The About page draws K20's versions, read through `VpnService`, with the copy confirmed by F1's
«скопировано» (B-0054).

## Notes

The trap the review measured: the plugin's `getCoreVersions` calls `initialize()` outside its own try,
so when the library does not load it throws an `ArgumentError` — an `Error`, not an `Exception` — past
`VpnService`, and a keepAlive provider holds that `AsyncError` for the whole run. Read the versions
only after `initialize()` returned success, catch the `Error`, and answer `unknown`; a read before
`initialize()` also makes the plugin initialise itself, re-registering its callbacks and emitting a
status.
