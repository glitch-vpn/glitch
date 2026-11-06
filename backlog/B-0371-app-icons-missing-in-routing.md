# B-0371: Apps have no icons in the phone's routing: not in the rules, not in the Add rule sheet

Domain: app-ui, vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build in Standard; Advanced not checked
Related: B-0345, B-0329, B-0008

## What happens

An app rule in the list of rules shows a plain circle where the app's icon belongs, and the app picker
inside the Add rule sheet shows plain circles too.

## What should happen

Each app row shows the app's own icon, in the rules list and in the picker, on both depths.

## How to see it

Phone, Settings › Routing in Standard: a group holding an app rule; then Add rule › App.

## Evidence

- The rules list never asks for an icon: `EntryMark` (`standard_routing_rows.dart`) draws an empty
  `surface3` circle for `StandardEntryKind.app`, and nothing in `lib/` passes it bytes.
- The picker does ask: `AppPickerController._loadIcons` calls `InstalledAppsSource.icons`, which calls the
  plugin's `appsIcon` once with every listed package (up to 200) and, on any error, returns an empty map
  (`catch (_) => const {}`), so a failure leaves the circles and says nothing. The picker was not opened
  on the phone in this session, so it was not seen to fail.
- The plugin (v0.2.15, `GlitchVpnCorePlugin.kt`, `loadAppIcons`) renders each icon to PNG at the
  bitmap's own size for a `BitmapDrawable`, in one reply over the channel, and drops a package whose
  icon throws, without a log line. A reply of that many PNGs failing or arriving empty is suspected,
  not shown.
- `test/` covers `installed_apps_source_test.dart` and `app_picker_controller_test.dart` with fakes;
  none reads a real icon.

## Notes

Find out first whether `appsIcon` answers on the phone at all (a log in the debug build, one package),
then whether the batch is the problem. The rules list needs the same icons by package, read once for
the packages the rules name, as `installedAppLabels` is.

Design first: the rules list draws a plain 24 circle today, and K18 draws the picker's 32 disc. Before the list
is built to show an icon, the frames that hold the app row on the pages are read, and design draws the
icon in the list (size, a fallback for an app with no icon) where they do not; the person approves it.
