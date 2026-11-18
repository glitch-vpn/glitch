# B-0508: The Windows engine logs accessibility tree errors on the hotspot screen and on quitting

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the person's elevated walk of B-0486, debug build of 6e804fc5
Related: B-0486

## What happens

With the Windows app running under `flutter run`, opening the hotspot destination and quitting each log,
several times over:

    [ERROR:flutter/shell/platform/common/accessibility_bridge.cc(114)] Failed to update ui::AXTree, error: 1254 will not be in the tree and is not the new root

The engine's accessibility bridge refused a semantics update: it named a node (1254) whose parent was not
in the tree after the update. A screen reader or any UI Automation client then reads a stale tree.

## What should happen

Every semantics update the app sends applies; the log has no AXTree error.

## How to see it

Windows, debug build, `flutter run -d windows`; turn the hotspot's switch on in Settings › Connection, open
the hotspot in the rail, then quit. The bridge only runs while a UI Automation client is attached, so the
machine had one (the person's machine, 2026-11-18).

## Evidence

Seven of the lines above before «Warning: Failed to respond to a message. This is a memory leak.» and
«Lost connection to device.» at quit.

## Notes

Not looked at yet. Find which widget node 1254 is (the semantics tree dump, `debugDumpSemanticsTree`) and
what moves it between parents in one update: the hotspot screen's state changes while it is open, the
rail item comes and goes with the switch. Check whether Flutter 3.44's engine has an open issue for the
same message before changing the app.
