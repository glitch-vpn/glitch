# B-0112: The add stepper, in its drawer or sheet

Domain: app-ui, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0201
Milestone: B-0070 (M4)
Depends on: B-0106, B-0107, B-0110
Size: L

## What happens

`AddConfigSheet` is one paste field in a `showDialog`, and its outcomes are reported by toasts.

## What should happen

K7's steps 1-4 in an F12 drawer on the desktop and an F6 sheet on the phone: empty, config,
subscription, the http warning, fetching, «Subscription Added» and its grid; K6's formats (AS1-AS6,
AP1-AP6, AM1-AM6). The dialog goes.

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: `screen_*-add-config_*.png`: the scrim blurs what is behind it, where the pages allow no blur; the desktop close × sits in a 48 tab hanging outside the panel's top-right corner.

2026-10-21, B-0105: the pages draw a labelled Paste beside QR at one height; the sheet's paste and scan are icon-only for want of a key, and its submit is a block primary where the design's sheets use a full-width secondary.

2026-10-21, the integration of the shared components: K7 (`kit-controls.jsx` `AddConfigStepper`) draws the field first, then a labelled «Paste» beside QR, then Supported formats, then a full-width Add, and no clear ×; the sheet draws icon-only paste, scan and a clear × above the field and no Supported formats.
