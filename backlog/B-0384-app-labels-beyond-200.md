# B-0384: A rule for a system app or one past the first 200 shows its package name

Domain: app-ui, vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-11, the B-0371 build (read, not run on a device)
Related: B-0371, B-0345
Milestone: B-0401 (M9)

## What happens

`installedAppLabels` is built from `InstalledAppsSource.list()`, which on Android lists at most 200 apps
and leaves system apps out (`lib/data/vpn/installed_apps_source.dart`, `_listAndroid`, `includeSystem:
false, limit: 200`). A rule naming an app past the first 200, or a system app, shows its raw package name
instead of its label, and gets no icon.

## What should happen

Every app a rule names is labelled and drawn with its icon, looked up by package, whatever the picker's
listing holds.

## Done

The rebased ff269e21 and 73049e59: a rule's app is labelled by its own package (`installedAppLabelProvider`,
one cached lookup each, through the plugin's background executor); an uninstalled package keeps its name.
Icons were already looked up per package. The plugin labels every app before filtering: B-0408.
