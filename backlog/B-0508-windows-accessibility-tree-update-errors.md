# B-0508: The Windows engine logs accessibility tree errors on the hotspot screen and on quitting

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the person's elevated walk of B-0486, debug build of 93ef26c6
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

2026-11-18, later: the same error with ids 158, 196, 198, 200 on oss 28ad9398 (the person's run).

Upstream, the message is a generic symptom of an update holding an orphan node; the reported triggers are
adjacent Tooltips or two OverlayPortal anchors merged into one semantics config (flutter/flutter#182444,
fix PR #190344), a Slider in a pushed route (#190357), nested reparenting with unordered removals
(#175041, fix PR #195448, which also notes the bridge never clears its error state, so every later update
fails and a screen reader keeps a frozen tree), orphan fragments (PR #190431) and OverlayPortal or
MenuAnchor (#187198). Taken into work: which of these Flutter 3.44.6 has fixed, and which the app uses.

## Notes

Not looked at yet. Find which widget node 1254 is (the semantics tree dump, `debugDumpSemanticsTree`) and
what moves it between parents in one update: the hotspot screen's state changes while it is open, the
rail item comes and goes with the switch. Check whether Flutter 3.44's engine has an open issue for the
same message before changing the app.

## Diagnosis, 2026-11-18

Flutter 3.44.6 (framework of 2026-07-08, engine 83675ed2) carries none of the upstream fixes: PR #190431
(merged 2026-10-02, orphan fragments when a sibling conflict changes) and #193372 (the Slider's orphan
node, closed 2026-10-19) came later; PR #190344 (adjacent Tooltips) closed unmerged; PR #195448 (nested
reparenting, and the bridge's error that never clears) is approved and not merged. The engine's
`accessibility_bridge.cc:112-114` reads `tree_->error()`, which stays set after one rejected update, so a
single bad update logs on every later one and leaves a screen reader on a stale tree: that is the burst.

The app's likely triggers, from those reports and not reproduced: the focus ring's `OverlayPortal`
around fourteen `GlitchKeyboardFocus` sites (`lib/core/ui/keyboard_focus.dart:204,249`) next to the rail's
Tooltips (`lib/app/shell/side_rail.dart:105`), the status host's and the options menu's portals, the
hotspot screen's Tooltip around Block (`hotspot_screen.dart:282`) and the rail item that comes and goes
with the hotspot's switch (the reparenting case). A widget test cannot see the update the engine
rejects (`ui.SemanticsUpdate` is opaque).

Decided, the coordinator: nothing in the app now; the error shows only while a UI Automation client is
attached. Taken again with a Flutter release that carries #190431, #193372 and #195448; if a screen-reader
user reports a stale tree first, name the node with `debugDumpSemanticsTree` at the first error line and
try the focus ring's overlay out of the semantics tree.
