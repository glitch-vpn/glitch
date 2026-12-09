# B-0018: The theme still carries Figma's light overlay, its container shadows and the yellow selection

Domain: app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-19, the design review's container decisions; checked in code 2026-10-20
Related: B-0010, B-0019
Milestone: B-0069 (M3)
Size: M

## What happens

The pages settled things the Dart theme does not follow yet:

- **The light overlay dims**, as the dark one does (`rgba(8,8,8,.35)`); `glitch_colors.dart` still has
  Figma's white veil, `0x59FFFFFF` in Light Neutral and the same in Rose and Cyan.
- **No shadows but the navigation pill's and the toast's**; `glitch_effects.dart` still draws container
  shadows.
- **Selected is green** — `accent-bg-green` with an `accent-green` ring — in both products;
  `server_row.dart` still selects with `accentBgYellow`.
- **The toast's shadow** is `0 8px 20px` in `overlay-inv` (20 Oct 2026).
- **The calm danger button's ring is `accent-pink`** (F1); `GlitchEffects.buttonDanger`
  (`glitch_effects.dart:73-74`) draws it in `brandPink`.
- **F1's rings are inset** (`inset 0 0 0 1px`, `design/cross-platform/system.jsx:5`); `buttonSecondary`,
  `buttonDanger` and `buttonDangerHovered` are outer `spreadRadius` shadows, and
  `buttonSecondaryHovered` draws `brand-*` where F1's secondary hover outline is `accent-*`. None of the
  four is read today — `GlitchButton` draws only the primary look — so each is defined from F1 when a
  button draws it, and deleted if none does.
- **The theme controls** (K14, `kit-settings-interface.jsx:179, :197`; the quick toggler, `kit-shell.jsx:764,
  :771`): the selected swatch is a 1px `accent-green` ring and hover a 1px `fg` ring, where
  `_ThemeSwatch` draws a 2px `strongMuted` one; the rail's toggle is 40×40 centred 16 above the rail's
  foot, where `side_rail.dart` draws a 44 left-aligned button.
- **The geometry scale** (UI-kit S2): radius 4/8/12/16/24/pill, where `glitch_metrics.dart` has
  8/12/16/24/32; spacing has a 48 the code lacks; S2 has no icon size 8, which the code keeps.

## What should happen

The first `tokens-sync` from the pages carries the overlay and the effects; the selection follows in
the widgets that draw one. Goldens move in all three; look at each in a light theme.

The four theme swatches landed with B-0010 (B-0047).

## Card
Goal: The theme carries the pages' overlay, effects, selection colour and geometry scale, taken by the
first `tokens-sync` from the pages.
Out of scope: The type scale (B-0019, next on the same branch). New components (B-0105 to B-0108). The
four unread button effects are deleted, not redefined: F1 defines them when a button draws one.
Domains: app-ui (`lib/core/theme/`, `server_row.dart` for the selection, the theme controls and the
rail's toggle in `side_rail.dart`).
Contract: none.
Design: the token block of the pages in `design/`, read by `tokens-sync`; F1 rings inset
(`design/cross-platform/system.jsx:5`); K14 swatches (`kit-settings-interface.jsx:179, :197`) and the quick
toggler (`kit-shell.jsx:764, :771`); UI-kit S2 geometry. The pages win where this card disagrees.
Copy: none.
Flows: UC-01, UC-02.
Done when: `flutter analyze` clean; `flutter test test/core/theme` green; `flutter test test/golden`
run and its failures listed by file, not redrawn (the coordinator redraws once after the merge).
Base: oss at the commit that added this section.

## Done

6e16611 to 56dfc66, goldens b0b29ba. Every colour token in four themes already matched the pages but
`overlay`, which now dims in the light themes; container shadows are gone but the nav pill's and the
toast's; selection is green; radius is named by class (4/8/12/16/24/pill) and each widget takes its
frame's class; theme swatches and the rail's toggle follow K14. Reviewed against the pages (88 colour
values, geometry, effects); the golden pass found five faults the change made, fixed before the
images were committed.

## Cost

domain-dev (Sonnet, high), shared with B-0019: 408k tokens, 236 tool calls, 52 min over five rounds.
domain-reviewer (Opus, high): 215k tokens, 61 calls, 8 min, no blocking finding. Golden reader
(Opus): 192k tokens, 128 calls, 6 min.
