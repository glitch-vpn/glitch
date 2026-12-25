# Code style

How this codebase solves the problems it keeps running into. Every rule here was derived
from code already in the tree, and every example is a real one, simplified.

`AGENTS.md` and the domain files in `docs/map/` are the project's rulebook — what may exist, what
may not, what the layers are.
This file is narrower: given that a thing is allowed, it says which of the several working
ways to write it this repository has settled on. The two do not overlap. Where a rule here
depends on one there — tokens, comments, typed failures, localization — it says so in a
clause and does not restate it.

Read it as a reviewer's checklist. `.claude/agents/style-reviewer.md` runs it against a
diff; sections are numbered so a finding can point at one.

---

## 1. Interactive states

Most controls in this app paint their own hover and pressed states rather than letting
Material's ink overlay express them. They agree about what those states look like, which is
the only reason the app reads as one product.

**That agreement is now a widget: `GlitchSurface` (§1.6).** Read the rules below to know what
it is doing and why, then use it — they describe the behaviour, not a shape to retype.

### 1.1 One surface ladder, one rung per state

Surfaces climb in a fixed order:

```
bg → surface → surface2 → surface3 → border
```

A control's calm fill is whatever surface it sits on top of. Hover moves one rung up the
ladder, pressed moves two. That is the whole rule: no control invents a step, and no
control skips one. The window header's buttons are the design's exception (K1): on `surface`
their hover is `surface3` and their press `border`, since `surface2` cannot be told from the
header, and close turns `danger`. F1's primary, secondary and danger buttons are drawn off the ladder by the
design — each type's states are in `glitch_button_look.dart` — and a button's `forcedState`
draws one state regardless of the pointer, for the gallery and the goldens only.

```dart
// Bad — hover and pressed land on the same fill, so pressing a hovered control
// gives no feedback at all.
final fill = _hovered || _pressed ? colors.border : colors.surface3;

// Bad — a control sitting on `bg` that jumps straight to surface2/surface3.
final fill = switch ((_pressed, _hovered)) {
  (true, _) => colors.surface3,
  (_, true) => colors.surface2,
  _ => Colors.transparent,
};

// Good — calm is the control's own surface, hover is one rung, pressed is two.
final fill = switch ((_pressed, _hovered)) {
  (true, _) => colors.border,
  (_, true) => colors.surface3,
  _ => colors.surface2,
};
```

A selected row is `surface3` in every state, with no ring and no hue: the pointer leaves it
alone, and green belongs to a control inside the row (`GlitchSurface.selected`).

A control that sits on a filled group takes a plate instead of a ring: a `surface2` fill with
no outline, so it reads against the group without a second cue (`GlitchSegmented`'s `plate:`).
A row's own text — what the row is: a setting, a server, an app, a choice, a rule's lead cell — is
`rowTitle` (Fira Sans); `label` is for what heads or names a block, a field or a group, and for
buttons and badges.

Where it lives: `lib/core/ui/glitch_button.dart` (the icon-btn, `surface2 → surface3 →
border`; every type's look is `glitch_button_look.dart`), `lib/features/home/presentation/choice_rows.dart`
(`surface → surface2 → surface3`, with the selected variant),
`lib/core/ui/subscription_status_bar.dart` (`surface`, the Details toggle). It is asserted, not just drawn:
`test/core/ui/glitch_surface_test.dart`
names the token expected at each rung.

### 1.2 Read the ladder out of one record switch

Two booleans give four combinations, three of which mean the same thing. A switch over the
record `(_pressed, _hovered)` — pressed first, because pressed wins — states the priority
once. Chained ternaries state it once per property and drift apart.

```dart
// Bad — the fill and the border decide separately, so they can disagree.
color: _hovered || _pressed ? colors.border : colors.surface3,
side: BorderSide(color: _pressed ? colors.mutedFg : colors.border),

// Good — one switch, one priority, every state named.
final fill = switch ((_pressed, _hovered)) {
  (true, _) => colors.border,
  (_, true) => colors.surface3,
  _ => colors.surface2,
};
```

Where it lives: `glitch_surface.dart` holds the switch every painted control reads its
state from. The two controls outside it keep one of their own — `glitch_button.dart` over
hover, pressed and its copy flash (keyboard focus is a ring drawn beside the state, not a state of its
own), `connect_looks/mascot_look.dart` over the same pair handed to its headset.
Keyboard focus is the one signal `GlitchFocusVisibility` (`keyboard_focus.dart`), process-wide: on at a
navigation or activation key, off at the next pointer or touch down. A ring is drawn only through
`GlitchKeyboardFocus`, never off `FocusManager.highlightMode` (`traditional` after a mouse click) or off
`hasFocus` alone, so a click, a tap and focus a program moved show none. A focus ring is a stroke
and paints nothing else, except the mascot's: `VisorFocusRing` sets its ring in a `bg` band over the
dog, whose connected art stays `fg`, whatever the ring's colour (F4).
The stroke a pressed box moves to is `surface_stroke.dart`, resolved from the state the
surface hands out, so the fill and the border cannot disagree.

### 1.3 Painting a fill turns Material's overlay off; relying on the overlay means no fill

Two kinds of control exist here and they must not be mixed:

- **Painted.** The design gives the control a fill per state (§1.1). The ink overlay would
  tint an already-correct colour a second time, so it is switched off — once, through
  `overlayColor`.
- **Rippled.** The design gives the control no state fills; the ripple *is* the feedback.
  Then leave Material alone, and do not carry `_hovered`/`_pressed` fields at all.

```dart
// Bad — three properties to express one decision.
InkWell(
  hoverColor: Colors.transparent,
  splashColor: Colors.transparent,
  highlightColor: Colors.transparent,
  ...
)

// Bad — explicit fills under a live ripple: the calm colour is right, the hovered
// one is the hover fill plus Material's hover tint.
Material(
  color: fill,
  child: InkWell(
    onHover: (value) => setState(() => _hovered = value),
    ...
  ),
)

// Good — painted.
Material(
  color: fill,
  child: InkWell(
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    onHighlightChanged: (value) => setState(() => _pressed = value),
    onHover: (value) => setState(() => _hovered = value),
    ...
  ),
)

// Good — rippled: no fill, no state fields, nothing suppressed.
Material(
  color: Colors.transparent,
  shape: const CircleBorder(),
  clipBehavior: Clip.antiAlias,
  child: InkWell(onTap: _open, child: Icon(tokens.icons.more, ...)),
)
```

Where it lives: painted — `glitch_surface.dart` suppresses the overlay once, for every
control on it; `glitch_button.dart`, `connect_button.dart` and the ⋮ anchor in
`glitch_options_menu.dart` suppress their own. Rippled — the destinations of
`side_rail.dart`.

### 1.4 Hover and press come off `InkWell`, not off a `MouseRegion`/`GestureDetector` pair

`InkWell` already reports both, and it reports pressed the way Material defines it —
cancelled drags, pointer leaving the target, and touch-vs-mouse differences included. A
hand-built pair has to reimplement all of that and reimplements only the easy parts.

```dart
// Bad — three callbacks that between them still miss a drag off the control.
MouseRegion(
  onEnter: (_) => setState(() => _hovered = true),
  onExit: (_) => setState(() => _hovered = false),
  child: GestureDetector(
    onTapDown: (_) => setState(() => _pressed = true),
    onTapUp: (_) => setState(() => _pressed = false),
    onTapCancel: () => setState(() => _pressed = false),
    ...
  ),
)

// Good
InkWell(
  onTap: onPressed,
  onHighlightChanged: (value) => setState(() => _pressed = value),
  onHover: (value) => setState(() => _hovered = value),
  ...
)
```

A text field is an exception: it has no tap target of its own, the `TextField` owns the
pointer, so `GlitchField` reads hover off a `MouseRegion`. An `InkWell` there would be a
second tap target over the editor. What hover moves is the field's own: the ring of every
field but search, whose hover is its fill (`surface2` to `surface3`, F2 `SEARCH_LOOK`) and
never a ring.

`GestureDetector` stays for gestures Material has no opinion about — the toast's horizontal
swipe and the push toast's tap, which draws no pressed state (`glitch_toast.dart`), the containers' scrim tap and the sheet's swipe (`glitch_container_route.dart`), the
menu's barrier (`glitch_options_menu.dart`), and the top bar's window drag. The servers table's column
handle is a `MouseRegion` for the `resizeColumn` cursor over a `GestureDetector` for a horizontal drag and a
double click, which Material has no control for (`ColumnHandle` in `glitch_table_head.dart`).

Where it lives: `glitch_surface.dart` — its `InkWell` reports both for every control on it,
and `GlitchSurfaceTarget` forwards them from a descendant. `glitch_button.dart` and
`connect_button.dart` take them off an `InkWell` of their own.

**Every `InkWell` the app builds names `glitchClickCursor`.** Material's default cursor for an
`InkWell` is the arrow on every platform but the web, so a control that leaves `mouseCursor`
out shows no pointer on the desktop. `glitchClickCursor` is the pointer while the `InkWell` is
enabled and the arrow once its `onTap` is null; a control that is blocked while its tap is set
(`GlitchButton` while loading) says the arrow itself.

```dart
// Bad — the arrow over a control a click acts on.
InkWell(onTap: onPressed, child: ...)

// Good
InkWell(onTap: onPressed, mouseCursor: glitchClickCursor, child: ...)
```

Where it lives: `glitchClickCursor` in `glitch_interaction.dart`, named by `glitch_surface.dart`
(and so by every control on it), `glitch_tap_target.dart`, `connect_button.dart`,
`glitch_button.dart`, the top bar, the rail and the ⋮ trigger. `pointer_cursor_test.dart` reads
the cursor off the mouse tracker, since a golden draws none.

**The window drag lies under the bar's controls, never around them.** Where the drag may lie is
`docs/map/platform.md`, *Windows*. In code it is a small private widget filling the header as the
bottom layer of a `Stack`, so a control above it takes its own presses, and the wordmark, which
moves over the page, is an `IgnorePointer` that lets the drag through:

```dart
// Bad — every control in the bar is also a drag handle.
GestureDetector(onPanStart: (_) => onDragWindow(), child: Row(children: [logo, ...actions]))

// Good — everything but the controls drags.
Stack(children: [
  Positioned.fill(child: _DragArea(onDrag: onDragWindow)),
  Positioned.fill(child: IgnorePointer(child: logo)),
  Align(alignment: Alignment.centerRight, child: Row(children: controls)),
])
```

Where it lives: `_DragArea` in `glitch_top_bar.dart`; `test/app/shell/window_header_test.dart`
holds where it lies.

### 1.5 Two durations, and the curve of a state, all named

- **200 ms, `Curves.ease`** — a state change: fill, shadow, ring, overlay opacity (F1, F3's hover).
  `GlitchMotion.stateDuration` and `GlitchMotion.stateCurve` in `lib/core/theme/glitch_motion.dart`.
- **180 ms, `Curves.easeOut`** — a layout change: a card opening, a chevron rotating.
- **The motion F14 to F17 share** — `GlitchMotion.sharedCurve` (`cubic-bezier(.32,.72,0,1)`: the
  drawer, the toggler's press, the bottom bar's flow), `GlitchMotion.reducedDuration` (150 ms: under
  reduced motion every shift becomes an opacity change of this length) and `GlitchMotion.spring`
  (ζ 0.6, ω 16: the toggler's switch, the bottom bar's opening). A widget that moves on one of them
  reads it from `GlitchMotion`; a second `Cubic(0.32, 0.72, 0, 1)`, a second reduced-motion `150` or a second
  `SpringDescription` is a copy that drifts. A focus transform on the TV, a tile's grow, runs the
  state's duration on `sharedCurve` (K32, K33) and does not run under Reduce motion: the widget that
  draws the transform reads `reduceMotionProvider` itself. A spring is run as `SpringSimulation`, or, where a
  frame is a pure function of the time since a tap, as its closed form derived from the same
  description (`BottomBarPass.spring`).

Anything that paints state fills animates them; a fill that snaps between rungs reads as a
flicker next to one that does not. A control reads the state duration and curve from
`GlitchMotion` rather than declaring a second one. A layout duration is a `static const` on
the widget whose layout moves. Neither is a literal at the use site.
The television is the exception: a remote steps faster than the fade runs, so `GlitchSurface` changes
its fill at once there (`GlitchDensity.television`).

```dart
// Bad
duration: const Duration(milliseconds: 180),

// Good
AnimatedContainer(
  duration: GlitchMotion.stateDuration,
  curve: GlitchMotion.stateCurve,
  decoration: BoxDecoration(color: fill, ...),
)
```

Where it lives: `glitch_motion.dart` declares the 200 ms, the shared curve, the reduced fade and the spring; `glitch_surface.dart` runs the
`AnimatedContainer` under every control on it, and `glitch_button.dart`, `glitch_field.dart`,
`glitch_toggle.dart`, `connect_looks/mascot_look.dart` and `power_comet_look.dart` read `GlitchMotion.stateDuration` and
`stateCurve`.
`glitch_expandable_card.dart` owns the 180 ms as `expandDuration`. An animation that is
neither a state nor a layout change — `glitch_loader.dart` easing a bar's rise — picks the
curve its motion needs.

A controller that times something rather than moves it (a toast's countdown) sets
`AnimationBehavior.preserve`, so the system's reduced motion does not cut its duration.

### 1.6 `GlitchSurface` owns §1.1–§1.5 — use it, do not retype it

`lib/core/ui/glitch_surface.dart` holds the two state flags, the `InkWell`, the suppressed
overlay and the state transition. A control says where it sits and how to
build its box; it cannot skip a rung, collapse hover onto pressed or forget to animate,
because there is nowhere left to do so.

```dart
// Good — calm rung in, resolved fill out.
GlitchSurface(
  calm: colors.surface2,
  onTap: widget.onTap,
  decoration: (fill, state) => BoxDecoration(
    color: fill,
    borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
    border: Border.all(
      color: state == GlitchSurfaceState.pressed ? colors.mutedFg : colors.border,
    ),
  ),
  child: row,
)
```

Hover and pressed are derived from `calm` by walking the ladder. Pass `hovered:` and
`pressed:` explicitly only where the design says otherwise, or where the calm is off the
ladder entirely — the bottom bar's `accent-blue`. A chosen row passes `selected:` instead and
keeps its unselected `calm`: it is `surface3` in every state, with no ring and no hue, so the
pointer leaves it alone; green belongs to a control inside the row, never to the row.

A ring is `ring:` on the surface: a 1 px stroke inside the box, painted over the content, so it
adds no width and nothing a neighbour or a scroll view paints reaches it. A box that is not a
`GlitchSurface` draws it as `foregroundDecoration: surfaceRing(color, radius, scale)`. A
`BoxShadow` spread is for the aberration outside the box, never for a ring. The one ring that
stands outside its box is a thumbnail plate's `border` (K43 draws it as a spread), which
`ThumbnailPlate` owns: the picture keeps its full size and the ring lies in the tile's padding.

A control whose ring stands outside its box and whose next neighbour paints after it — the ⋮
button in a list's row — would have the ring's far edge covered by that neighbour. It wraps
itself in `GlitchFocusRing.above`, which draws the ring in the overlay, following the control and
cut to the viewport of the scroll view the control is in. A control with room around it keeps
`GlitchFocusRing.around`, except on the television, where `TvFocusFrame` always draws `above` (an element whose size changes in the frame the focus moves, as the navigation pill's item does, draws `around`: the overlay's ring is laid out a frame later); one a clip
cuts keeps the ring inside its edge.

Where it lives: `GlitchFocusRing.above` in `keyboard_focus.dart`, used by the trigger in
`glitch_options_menu.dart` and by `TvFocusFrame`, so an element the D-pad stands on is ringed the same
way, the navigation pill's item aside, which draws its own `around`;
`glitch_options_menu_test.dart` pins that the ring is out of the list and clipped to its viewport. The ring reads the control's laid-out size; the caller passes none.

`GlitchSurfaceTarget` hands the gesture to a descendant while the fill stays on the surface
above: a card whose header is the tap target but whose whole body lightens.

**A control inside a row takes its state from the row.** The toggle draws its
own hover, press and focus but carry no gesture, so the surface or the tap target that owns the
gesture publishes what is happening to it (`GlitchInteractionScope`), and the control reads
`GlitchInteraction.of(context)` below it:

```dart
// Good — GlitchRowToggle reads the row's scope for the toggle.
trailing: GlitchRowToggle(value: value),
```

The nearest owner wins: a toggle in its own `GlitchTapTarget` inside a group's `GlitchSurface`
follows the tap target. Outside any owner the read answers calm, since a control with nothing
around it has nothing happening to it, which makes `GlitchInteraction.of` the second read that
answers a default (beside `GlitchToastMessenger.maybeOf`, §3.5): it is not a wiring bug.

**A target has no hole.** A pointer reaches every `InkWell` on its path, so a nested control
that must *not* drive the surface goes beside the target, not inside it. For a card whose header is the target,
that means the header's padding is split at the seam — `padding.copyWith(right: 0)` on the
target, `left: 0` on the options menu — which leaves the strip right of the kebab hitting
nothing. **That dead strip is accepted, not an oversight**: the only way to reclaim it is to
put the padding back inside the target, which is what made the kebab drive the card's fill.
Do not report it, and do not "fix" it without changing the trade.

Two consequences that are *not* accepted, and are tested: the surface must still supply a
`Material` when it has no gesture of its own, or the text below it draws the debug underline;
and its hit shape must follow the painted shape, or a round control answers taps in the
corners it does not cover. `GlitchSurface` clips for hit-testing with `Clip.none`, which
leaves painting — and the chromatic aberration outside the box — untouched.

Three controls are deliberately outside it, and none is a debt: `glitch_button.dart`, whose
label and glyph change colour with the state, which `GlitchSurface` hands to the box and
not to its child, `connect_looks/mascot_look.dart`, whose feedback is an `AnimatedOpacity` over
stacked artwork and F4's hover, a colour cycle of the visor frame with a glitch of the
label (`MascotLook.frameCycle`, `labelGlitch`), rather than a box fill, and `play_button.dart`, a
round plate whose one fill is the state's tone in every state and whose hover and press widen the
contour inward at once, with no transition (K42), so there is no rung of the ladder to walk. A control that paints no fill at all — the destinations of
`side_rail.dart` — keeps Material's ripple and stays outside too.

**A control painted on a fixed swatch keeps its fill in every state.** A theme swatch shows a
colour the ladder does not hold, and a hover that lightened it would show a colour that is
not the theme. The fill goes in as all three rungs, and the stroke carries the press:

```dart
// Good — the swatch's colour on every rung, the press on the border.
GlitchSurface(
  calm: fill,
  hovered: fill,
  pressed: fill,
  decoration: (fillColor, state) => BoxDecoration(
    color: fillColor,
    border: Border.all(color: surfaceStroke(colors, state)),
  ),
  ...
)
```

Where it lives: the rail's `_ThemeToggle` (`side_rail.dart`); both it and `_ThemeSwatch` in `settings_screen.dart` read the stroke from
`surface_stroke.dart`. A swatch has no ring at rest: it rings green when selected, `fg` on hover and `surfaceStroke` on press (K14).

**A row's right click and long press** are `GlitchSurface.onSecondaryTap` and `onLongPress`, not a
`GestureDetector` around the surface: the surface's `InkWell` then owns every gesture of the row, so
a press that becomes a long press does not also tap, and a control inside the row (a star) still wins
its own tap. Where it lives: `_TableLine` in `servers_table.dart` and `ChoiceRow` in `choice_rows.dart`.

---

## 2. Sizes and design numbers

### 2.1 An icon's layout box is the design's number; only the glyph goes through the em correction

The icon font normalises each glyph to its longest side inside part of the em box, so
`tokens.metrics.icon(design)` returns a *font size* larger than the artwork it draws — see
`docs/map/app-ui.md`, *Icons*. That font size is what the glyph is rendered at. It is not what the icon
occupies in a layout: an icon the design draws at 24 must take 24 of the row, not 34, or
every gap beside it is wrong.

So an icon in a flow — a row, a column — is given two boxes: the design's box for layout,
and the glyph's box for painting.

```dart
// Bad — the em box is the layout box; the icon eats ten pixels of the row that
// the design gave to the gap after it.
Row(
  children: [
    Icon(tokens.icons.vpnLock, size: tokens.metrics.iconMd),
    SizedBox(width: tokens.metrics.spacingSm),
    Expanded(child: Text(label)),
  ],
)

// Good
final slot = GlitchSideRail.iconSize * scale;
final glyph = tokens.metrics.icon(GlitchSideRail.iconSize);

SizedBox(
  width: slot,
  height: slot,
  child: OverflowBox(
    minWidth: glyph,
    maxWidth: glyph,
    minHeight: glyph,
    maxHeight: glyph,
    child: Icon(destination.icon(tokens.icons), size: glyph, color: color),
  ),
)
```

An icon that is not in a flow needs none of this: inside a fixed-size control — a 44 icon
button, a 56 connect button, a 40 round action — the control's own box is already the
layout box, and the glyph is free to fill it.

**Use `GlyphSlot` rather than writing the pair out.** `lib/core/ui/glyph_slot.dart` takes
`size` — the artwork, which goes through the em correction — and `box`, the layout box the
gaps beside it are measured from. The snippet above is what it does, kept here so the
reason is legible; it is not an invitation to write a seventh copy.

Where it lives: every icon in a flow goes through `GlyphSlot` — `connection_status.dart`,
`choice_rows.dart`, `side_rail.dart`, `glitch_options_menu.dart`, `bottom_bar.dart`
and `supported_formats.dart`.

### 2.2 The em correction applies to glyphs and to nothing else

`metrics.icon()` and `metrics.iconMd` exist to turn a drawn size into a font size. Anything
that is not text — a spinner, a flag, an SVG, a divider — is already sized as drawn, and
running it through the correction makes it 42% too large.

```dart
// Bad — a CircularProgressIndicator has no em box.
SizedBox(
  width: tokens.metrics.iconMd,
  height: tokens.metrics.iconMd,
  child: CircularProgressIndicator(strokeWidth: 2 * scale),
)

// Good — the same slot the icon it replaces would have occupied.
final slot = GlitchButton.iconSize * scale;
SizedBox(
  width: slot,
  height: slot,
  child: CircularProgressIndicator(strokeWidth: 2 * scale),
)
```

Where it lives: `glitch_button_loader.dart` sizes its bars as drawn;
`country_flag.dart` sizes the flag image from its own drawn height and aspect ratio, with no
correction anywhere near it (its glyph for a missing country goes through `metrics.icon`).

### 2.3 Token first, named constant second, bare literal never

Three tiers, in order:

1. The value has a token — `spacing*`, `round*`, `icon*`, a typography style, a colour.
   Use the token. This is `docs/map/app-ui.md`, *Tokens, never literals*, and it covers gaps,
   paddings, margins and corner radii.
2. The value is this widget's own geometry — a height, a width, a diameter, a stripe, a hit
   box — or a gap the token set has no name for. It becomes a `static const` on the widget.
3. There is no third tier. A bare number multiplied by `scale` inside `build` is a review
   failure.

A radius token is named for an element class after the pages' `--round-*` variable
(`roundControl`, `roundCard`, `roundDialog`, `roundSheet`, `roundPill`, `roundXs`), and a widget
takes the class its frame gives it, not the pixels it drew before. Where a frame draws an element
off its class, the frame wins and a comment at the widget names that frame.

```dart
// Bad — a gap that is exactly spacing-md, and a height with no name.
SizedBox(width: 16 * scale),
SizedBox(height: 40 * scale, child: ...),

// Good
SizedBox(width: tokens.metrics.spacingMd),
SizedBox(height: ConnectionStatus.locationHeight * scale, child: ...),
```

A constant that looks like it should have been a token carries a one-line reason, which is
a *why* §6.1 lets a comment carry:

```dart
/// The design leaves 10 between the header and the rows, which falls between
/// `spacing-xs` and `spacing-sm` and has no token of its own.
static const bodyGap = 10.0;
```

Where it lives: `connection_status.dart` (`statusHeight`, `locationHeight`, `trafficHeight`,
`trafficIconSize`), `glitch_toast.dart`,
`bottom_bar.dart`, `side_rail.dart`, `connect_button.dart`, `glitch_sheet.dart` — the
named form is the majority in the tree by a wide margin.

### 2.4 A design number that turns up in a second widget stops being a widget constant

The named-constant tier in §2.3 is for values one widget owns. The moment a second widget
needs the same number, neither owns it: one of them will be changed and the other will
not. It moves — into `GlitchMetrics` if it is a metric, into a shared `static const` on the
widget that genuinely defines it if the other is measuring against it.

```dart
// Bad — one design number, two owners, and nothing that fails if they diverge.
// a row of badges
static const badgeRowHeight = 15.0;
// badges/status_badge.dart
static const height = 15.0;

// Good — the badge owns its height; the row that reserves space for it says so.
// badges/status_badge.dart
static const height = 15.0;
// the row that reserves space for it
SizedBox(height: StatusBadge.height * scale, child: ...)
```

Where it lives correctly: `choice_rows.dart` ends every row in `ChoiceRow.trailingSlot` and
centres Auto's glyph in `CountryFlag.rowWidth` rather than restating the numbers beside them.

### 2.5 A constant lives on the widget whose geometry it describes

A private sub-widget's own geometry belongs to the public widget when the public widget or
its siblings need it, and to the sub-widget when nothing outside it cares. Splitting one
control's numbers across both is the thing to avoid: the reader then has to know which half
is where.

```dart
// Bad — one control, two homes.
class GlitchExpandableCard {
  static const toggleIconSize = 12.0;         // the toggle's glyph
}
class _Toggle {
  static const size = 24.0;                   // the toggle's box
  static const radius = 4.0;
}

// Good — the panel owns the width its rows are drawn between, and the row owns its own
// height and glyph size; the menu that opens them reads both from there.
class GlitchMenuPanel {
  static const minWidth = 160.0;
  static const maxWidth = 280.0;
}
class GlitchMenuRow {
  static const iconSize = 16.0; // the height is metrics.menuItem
}
```

Where it lives: `glitch_options_menu.dart` (`GlitchMenuPanel` and `GlitchMenuRow` own their
numbers, and `_MenuLayout` and the ring layer read them), `connection_status.dart`
(`_Traffic` reads from `ConnectionStatus`), `glitch_button.dart`
(`GlitchButton.denseGlyphSize`).

### 2.6 A design number no widget owns goes on the domain value it describes

§2.4 moves a number two widgets share into `GlitchMetrics` or onto the widget that defines
it. A few numbers fit neither: the frame each shell is drawn at is not a metric, since it
does not scale with the interface, and no widget defines it — it is read by the window that
opens at it, by the test harness that pumps at it and by the gallery that renders at it,
three layers, none of them the owner. Such a number goes on the domain value, as a field of
the enum:

```dart
// Good — the shell carries its frame.
enum ShellMode {
  mobile(Size(390, 844)),
  desktopSimple(Size(744, 730)),
  desktopAdvanced(Size(1180, 730));

  const ShellMode(this.frame);
  final Size frame;
}
```

The harness then takes the mode and reads the frame off it, rather than being handed a size
that has to agree with the mode (§5.6); its `size:` stays for a component or a screen taller
than the frame.

A number one widget draws with stays on that widget however many call sites pass it around.

An estimate of a size only layout can tell is a named constant that says it is one: `NoticeText.bubbleReserve` is about how tall the address bubble stands, enough to decide whether it fits above a link before it has been laid out, and the real height is never read back from it.

Where it lives: `ShellMode.frame` in `core/layout/shell_mode.dart`, read by `_boundsFor` in
`desktop_window.dart`, by `pumpScreen` in `test/support/pump_screen.dart` and by
`gallery/fake_screens.dart`.

### 2.7 An accent's plain token fills and rings; its `-fg` shade draws text and lone glyphs

On the light themes an accent colour is too pale to read as a word or as a thin glyph, so each
one has two tokens. The plain token (`accentGreen`, `accentBlue`, `accentPink`, `accentYellow`,
`danger`) paints what is read as a patch of colour: a fill, a bar, a scale, a loader, the
aberration. The `-fg` shade (`accentGreenFg`, `accentBlueFg`, `accentPinkFg`, `dangerFg`) paints
what is read as a mark: text, a lone glyph, and a ring of a control that has to show, such as
the picked ring, a check, a radio, the keyboard focus. Yellow has `warningFg` for words and
`warningMark` for a warning's ring and glyph. A ring takes the plain token where that token is
already 3:1 on its surface, as `danger` is on `bg` and `surface`, where its rings sit.

```dart
// Good — the bar is a patch of colour, the figures beside it are words.
ColoredBox(color: colors.accentGreen);
Text(figures, style: body.copyWith(color: colors.accentGreenFg));
```

The values and the ratios they hold are in `test/core/theme/tokens_test.dart`, which fails a
shade that drops under 4.5:1 (3:1 for `warningMark`) on a surface it is drawn on.

Where it lives: `GlitchColors` in `core/theme/glitch_colors.dart`; `GlitchFieldTone` in
`glitch_field.dart` (ring `danger` or `warningMark`, words `dangerFg` or `warningFg`) and
`GlitchPicked` in `glitch_picked.dart` show both halves.

---

## 3. Composition

### 3.1 Controls are built from `Material` + `InkWell`, not from Material's own buttons

`IconButton`, `TextButton` and friends bring a minimum tap size, a shape, a splash radius
and an overlay of their own, none of which come from this design. Every control in the app
is a `Material` for the surface and shape, an `InkWell` for the interaction, and a
`SizedBox` for the design's box — in that order.

```dart
// Bad — Material decides the box and the ripple; the design decides neither.
IconButton(
  onPressed: onToggleExpanded,
  iconSize: tokens.metrics.icon(ConnectionStatus.trafficIconSize),
  icon: Icon(tokens.icons.expand),
)

// Good
SizedBox(
  width: size * scale,
  height: size * scale,
  child: Material(
    color: fill,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
      side: BorderSide(color: colors.border, width: scale),
    ),
    child: InkWell(onTap: onPressed, child: icon),
  ),
)
```

Where it lives: `side_rail.dart` (a destination),
`glitch_options_menu.dart`.

`docs/map/app-ui.md`, *Widgets*, already requires every `core/ui` widget to supply its own
`Material`; this rule says which widget that `Material` should be under.

### 3.2 A private sub-widget has a `const` constructor and required named fields

Files here decompose into small private widgets rather than `_buildX()` methods, which is
right — a widget rebuilds independently, a method does not. Every one of them declares its
constructor explicitly, `const`, with the fields it needs named and required. An implicit
constructor makes the widget non-`const` at every call site and hides what it depends on.

```dart
// Bad — no constructor, so `_Header()` allocates on every parent rebuild and
// the class reads as though it needs nothing.
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) { ... }
}

// Good
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.expanded,
    required this.onToggleExpanded,
  });

  final String title;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  ...
}
```

Where it lives: `choice_rows.dart` (`_Rename`),
`connection_status.dart` (`_Traffic`),
`glitch_toast.dart` (`_ToastLayer`, `_ToastCard`).

### 3.3 Bind `tokens` once at the top of `build`

`context.tokens` is a `Theme.of` lookup and an `extension<GlitchTokens>()!`. One local at
the top of `build`, destructured further only where it earns it (`colors`, `metrics`,
`scale`), reads better and looks up once.

```dart
// Bad
style: context.tokens.typography.headline.copyWith(
  color: context.tokens.colors.mutedFg,
),

// Good
final tokens = context.tokens;
final colors = tokens.colors;
final scale = tokens.metrics.scale;
...
style: tokens.typography.headline.copyWith(color: colors.mutedFg),
```

Where it lives: almost every `build` in `lib/core/ui/` and `lib/app/shell/` opens with
exactly these three lines — `glitch_button.dart`, `choice_rows.dart`, `bottom_bar.dart`,
`glitch_toast.dart`.

### 3.4 A widget never reads the clock; the caller decides and passes a flag

Anything a widget draws from "now" makes its golden expire: the image was recorded on one
day and the comparison runs on another. So a shared widget takes the *answer* — a bool, a
label — and the screen that owns the data works it out.

```dart
// Bad — the golden passes until the date goes by, then fails for no change of ours.
if (subscription.expiresAt!.isBefore(DateTime.now())) Text(labels.expired)

// Good — the summary is told the moment, and a golden states which one it draws.
SubscriptionSummary(now: now, ...)
```

The same reason keeps the choice of a date's *form* out of the widget (`core/format/deadline.dart`
takes `now`), and it is why `nowUtc` is injected into the repositories rather than called
inside them.

Where it lives: `SubscriptionSummary.now` and `ProviderChoiceBody.now`, handed over by
`showServerSelection`.

### 3.5 A fact the whole tree needs arrives in an `InheritedWidget`, and reads assert

Three kinds of value reach a widget, and they are not interchangeable. Data is a provider.
A choice one caller makes is a constructor parameter. A fact the **root** resolved that any
depth may ask for — which shell is on screen — is an `InheritedWidget` with a `context.`
extension, because threading it through every constructor between the root and the leaf
makes a wrong value representable at each one. Where such a scope is mounted and which
layers read it is `docs/map/app-ui.md`, *The shells*: a screen or a feature reads it, and the
`core/ui` widget it mounts is handed the variant:

```dart
// features/ — the shell is a fact, read off the scope
return showGlitchPanel(context, mode: context.shellMode, ...);
```

A read asserts and then bangs. It does not fall back:

```dart
// Bad — a release build silently draws the phone shell in a desktop window.
assert(scope != null, '...');
return scope?.mode ?? ShellMode.mobile;

// Good — missing scope is a wiring bug, and it fails the same way in both builds.
assert(scope != null, 'No ShellModeScope above this widget');
return scope!.mode;
```

Where it lives: `ShellModeScope` and `context.shellMode` in `core/layout/shell_mode.dart`,
mounted in `glitch_app.dart`, `test/support/pump_screen.dart`, `gallery_main.dart` and
`gallery/fake_screens.dart`; `showAddConfig` in `add_config_panel.dart` reads it and passes `showGlitchPanel` its
`mode:`. A private scope with no extension asserts and bangs the same way:
`GlitchSurfaceTarget` reading `_SurfaceScope` in `glitch_surface.dart`. The one scope that
answers `null` for a missing fact is `GlitchToastMessenger.maybeOf`, over the private scope `GlitchToastLayer` mounts through
`MaterialApp.builder`: a failure report must never throw on its way to the user, and callers write `toasts?.show`.

**A scope may also tell a descendant which container it stands in.** `TvList` mounts a private
scope so that a `TvSettingsRow` or `TvChoiceRow` in it draws plain (no fill at rest, → answering as OK)
and the same row in an F19 block does not. The question is the list's own, not a fact the root
resolved, and the rows stand at any depth under it, so a flag on each row would let a row and its list
disagree. Its read is a `bool` (`TvList.contains`), which answers `false` where there is no list:
that is an answer, not a missing fact, so it does not assert. Keep this to a container telling its
rows how to draw; a value a descendant needs to *use* stays a parameter.

**A read that answers `false` where the scope is missing is the same kind of answer.**
`BottomBarPlayScope.floatsOf` says whether Home with Play's button floats over the page; a window
with no phone shell above it has no bar, so nothing floats there, and that is an answer rather than
a wiring bug. The read stays a `bool` and never a value the caller must have.

**Density is read off the tokens, not off the scope.** A `core/ui` widget that differs between
the touch and the desktop block of the pages reads `tokens.metrics.density` (or a metric that
already folds it in: `control`, `iconButton`) and never `context.shellMode`, which only a
screen or a feature may read. The toast's `metrics.density == GlitchDensity.desktop` is the
shape of it; a widget outside the shell's own two modes has no business knowing them.

### 3.6 A widget takes a platform action as a callback; it does not import a plugin

The rule is `docs/map/platform.md`, *Pickers and plugins*; this is how the code carries it.
It is about **plugins** — a package that reaches a platform channel of its own. Flutter's
own services are not plugins: a feature file calling `Clipboard.getData` is the tree's
convention (`add_config_flow.dart`).

The top bar that draws the window's minimize and close controls takes `VoidCallback?`s, the
shell forwards them, and the screen wired to the composition root supplies them, `null`
where there is no window. The shell mode decides whether the controls are drawn; the
callbacks only say what they do.

```dart
// Bad — the bar reaches for the window itself.
GlitchButton.icon(onPressed: windowManager.minimize, ...)

// Good — the shell is handed the actions, or nothing.
GlitchShell(
  onDragWindow: desktop ? startWindowDrag : null,
  onMinimize: desktop ? minimizeWindow : null,
  onClose: desktop ? closeWindow : null,
  ...
)
```

Where it lives: `desktop_window.dart` is the only file that imports `window_manager`, and
exposes the window's actions as free functions; `home_shell.dart` passes them down,
`glitch_shell.dart` forwards them and `glitch_top_bar.dart` only calls what it was given.

A plugin's side effect that no screen hands down — the system share sheet, reached from a body
several containers show — is reached through a `@riverpod` provider that returns the function
(`textSharerProvider`). The widget calls it with `ref.read`, and a test overrides the provider
with a fake instead of reaching the plugin.

### 3.7 A menu builder is handed its inputs

A function that builds a menu's items takes the values it draws and the callback that writes the
choice, not a `WidgetRef`: the screen already watches what it needs, and a builder that watches on
its own hides a dependency and cannot be called from a test without a container.

```dart
// Bad — the builder reads providers itself.
List<GlitchMenuItem> strategyMenu(BuildContext context, WidgetRef ref, ...)

// Good
providerMenu(context, provider: provider, name: name, onRename: rename, onDelete: delete)
```

Where it lives: `providerMenu` in `server_actions.dart`.

---

### 3.8 A control with no visible name of its own is wrapped in `SelectableButtonSemantics`

An icon-only destination or a bare hit area (the bottom bar's and the side rail's items, the
interface-scale tiles) is a button with a name and a selected state for a screen reader and for a
driver. `lib/core/ui/selectable_button_semantics.dart` holds the wrapper; a fourth inline
`Semantics(button, selected, label, excludeSemantics)` is a second copy of it. The wrapper drops the
child's own semantics, so a trigger that acts on a tap, such as a ⋮, passes `onTap` for a screen
reader to activate it. Tests read the
result through `expectSelectableButton` in `test/support/semantics_expectations.dart`.

### 3.9 A motion no controller expresses is a hand-driven `Ticker`, and its painter redraws the glyphs

The bottom bar's indicator stretches, thins and opens on a spring, and the tabs' icons and
labels change colour exactly where the indicator is: no tween of widgets does that. The bar
owns one `Ticker`, keeps the seconds since the pass's first painted frame (a motion starts when it is first seen, never in the build that began it), and asks a pure function of those seconds
(`BottomBarPass.at`) for the whole frame. A `CustomPainter` draws the pill and then redraws each
tab's icon and label in `bg` clipped to it, over the real icons in `fg`, so the boundary falls
on the indicator at every instant. A new tap starts a pass from the frame the last one had
reached. Such a ticker stops when the pass is over, honours reduced motion by a pass of its own,
and takes every measure from `GlitchMetrics` (`BottomBarGeometry`); the painter is the one place
a glyph is drawn by hand, and it takes its size from `GlitchMetrics.icon`.

A motion that only moves a still picture, turning it or fading it, is the other case and needs no
`Ticker` of its own: it runs on an `AnimationController` through a `*Transition` over a
`RepaintBoundary`, or an `Opacity` over a picture baked once, so each frame recomposites the picture
and repaints nothing, and the painter draws once (`MascotLook`'s `_CyclingFrame`).

A hand-drawn glyph that animates (the Play button's morph) is a painter driven by `repaint:`, not a rebuild.

### 3.10 A panel's body follows live state through the id it was opened with

A sheet or drawer opened from a row is handed the id of what it edits, not the value the row held:
the value goes stale at the first write. The body is a `ConsumerWidget` that watches the provider and
looks the entity up by id (`RoutingState.groupById`); a panel whose body is slivers does the same in
its own sliver widget. Where it lives: `_LiveGroup` in `group_setting_panels.dart`, and
`_SplitTunnelingSlivers` in `split_tunneling_panel.dart`.

### 3.11 A variant that changes a control's size or content is a named constructor, not a flag

A control drawn in a second form — another size, an added icon, a different body — gets a named
constructor that fixes what the form fixes, as `GlitchField.configEditor` does for the numbered
editor. A boolean beside the ordinary parameters would override `height` and `itemWidth` and
switch content on behind them, and a caller could set the flag and a parameter that disagree.

```dart
// Bad — one flag that quietly overrides the size parameters and turns icons on.
GlitchSegmented(options: tabs, selected: tab, onSelected: pick, tabs: true);

// Good — the variant fixes its own size and content.
GlitchSegmented.tabs(options: tabs, selected: tab, onSelected: pick);
```

Where it lives: `glitch_field.dart` (`GlitchField.configEditor`), `glitch_segmented.dart`
(`GlitchSegmented.tabs`).

### 3.12 A panel supplies its header controls and its pull-to-refresh through `GlitchPanelContent`

A sheet or drawer whose content has icon buttons of its own — the provider choice's refresh and ping
over every provider — hands them to the container as `GlitchPanelContent.actions`; the header draws
them between the title and the close button, in the sheet and the drawer alike. A body is never given
a row of controls above its first field to stand in for them. A phone list that refreshes when pulled
down hands the container `GlitchPanelContent.onRefresh`: only `GlitchSheet` draws it (a
`RefreshIndicator` over the body's scroll), and the drawer ignores it. A golden of such a panel builds
its content through the same helper the panel opens with, so the controls are in the picture. Where it
lives: `showServerSelection` and `providerChoiceActions` in `server_selection_panel.dart`;
`GlitchContainerHeader.actions` and `_FadingBody` in `core/ui/`.

### 3.13 An optional button is absent by a null callback

A button that some rows have and others do not — the group header's refresh, which a group of the
user's own configs lacks; the summary's account and support links — takes a nullable callback, and
the widget draws the button only when it is non-null. A second flag, or a nullable state beside the
callback, is a second way of saying the same thing. The state that drives a button's loader stays a
plain `bool`. A button with no visible label gets the same text as its tooltip and its semantic
label. Where it lives: `_GroupHeader.onRefresh` in `servers_table.dart` and
`SubscriptionSummary.onOpenAccount` in `subscription_summary.dart`.

### 3.14 A layout a table resolves for its children travels with its callbacks in one `InheritedWidget`

The head and every line of a table must draw a column at the same width, and a width depends on the
table's own width and on what the user set. Resolve it once, in a `LayoutBuilder` above them, into one
value that also holds what a head does with it (a drag, a reset), and hand it down in a scope. Passing
the widths and callbacks through every group and line makes a head and a line that disagree
representable. The read asserts (§3.5): a line outside a table is a wiring bug, not a reason for
defaults.

Where it lives: `TableColumnLayout.resolve` and `TableColumnLayoutScope` in `core/ui/table_column_layout.dart`,
mounted by `ResizableTable` and read by `GlitchTableHead` and `_TableLine`.

### 3.15 A value being dragged lives in state until the store echoes it

A drag changes a value on every pointer move and writes once, at its end. The widget keeps the live
value in its own state, shows it in place of the stored one, writes on release, and clears it when
the stored stream delivers the same value (or the write fails). Clearing on the write's return shows
the old value for a frame; writing on every move floods the store.

Where it lives: `_ResizableTableState._liveWidths` in `core/ui/resizable_table.dart`, over
`tableColumnWidthsProvider(table)`.

### 3.16 A label measured to choose between two layouts goes through `measureLineWidth`

A widget that picks between two forms by whether a label fits — icons alone or icon and label, a
tag beside its value or under it — measures the label with `measureLineWidth(context, text, style)`,
which lays the style over the inherited one at the context's text scale and rounds up once. A
hand-built `TextPainter` leaves one of those out, and the choice then disagrees with what the
label's own `Text` paints.

```dart
// Bad
final width = (TextPainter(text: TextSpan(text: label, style: style), ...)..layout()).width;

// Good
final width = measureLineWidth(context, label, style);
```

Where it lives: `measure_line_width.dart`, used by `glitch_segmented.dart`, `glitch_tab_strip.dart`,
`standard_routing_rows.dart` (`StandardValueLine`) and `connection_strip.dart`.

A widget that needs its own line count, to size a timeout or a height, reads
`computeLineMetrics().length` from a `TextPainter` laid out over its laid-out paragraph's text and width
after the first frame (`_ToastCardState._laidOutLines`), not the paragraph's height over a guessed line height.

### 3.17 A menu opened from code is the same panel under a controller

A row that opens its F18 menu by a right click or a long press does not build a second menu. The
panel is the ⋮'s own: a `GlitchMenuController` passed to `GlitchOptionsMenu` (the desktop, where the
⋮ stands in the row) or to `GlitchRowMenu` (the phone, where no ⋮ is drawn and the row itself is the
anchor), opened from the surface's `onSecondaryTap` or `onLongPress`. The items come from one builder
(`serverMenu`), so the two ways in say the same words.

Where it lives: `_ServerLine` in `servers_table.dart` (the controller on the ⋮) and `ServerChoiceRow` in
`choice_rows.dart` (on the ⋮ of the desktop's rows, on `GlitchRowMenu` for the phone's).

### 3.18 A control hidden at rest stays in the tree, focusable, and shows itself when reached

A control that appears only under the pointer (the table's star and ⋮) is not built conditionally: it
stays in the tree at opacity 0 with its semantics, so Tab reaches it and a screen reader announces it,
and the line lights it while hovered, focused, or holding an open menu. `AnimatedOpacity` with
`alwaysIncludeSemantics` and a `GlitchKeyboardFocus` that reports focus within the cell is the whole
mechanism. A list that keeps a line in place after its star was removed shows that line's outline
star at rest too (`outlineAtRest`), so the way back is not hidden; `GroupMember.heldUnstarred` is
the one place that says which lines are held.

Where it lives: `ServerRowActions` in `core/ui/server_row_actions.dart`, the actions cell of the
advanced table's lines and of the desktop drawer's server rows.

### 3.19 A shared widget hands a remote's D-pad and typing to a `RemoteControls`, never to the television

A shared widget does not wrap itself for the television's D-pad, import a `tv_` file or ask the shell
(`isTelevision`). What a remote needs of it is one contract, `RemoteControls`: `stop` makes a control a stop
for the D-pad (label, radius, enabled, autofocus, focus node, a key passthrough tried before OK, a builder
told whether the remote is on it, and what OK runs), `sideways` lets ← and → walk two controls that stand side
by side, and `type` types a field's value (label, initial text,
a commit that answers `RemoteTypingWritten`, `RemoteTypingLeftAlone` or `RemoteTypingRefused`). A shared
widget takes an optional `RemoteControls? remote`, hands it each control a remote can stand on, and draws
the control as it is when `remote` is null; every other thing it needs (a `lifted` flag, a `rowBuilder`)
stays a parameter. The TV screen supplies `TvRemoteControls`, which draws the stop as a `TvFocusBox` and
types in the overlay; no other implementation draws either, and a screen holds it as one file-level
`const _remote = TvRemoteControls()`. A widget promotes the nullable field with
`if (remote case final remote?)`. The shell chooses a television screen over a shared one in
`HomeShell`'s television branch (`TvSettingsScreen`, `TvInfoMain`), not inside the shared screen. What the
overlay does is in `docs/map/app-ui.md`; its field is a `TvTypingField`, which shows the keyboard forced and
takes the arrows and OK out of the app's D-pad order.

Where it lives: `RemoteControls` in `core/ui/remote_controls.dart`, `TvRemoteControls` in
`core/ui/tv_remote_controls.dart`, taken by `AddConfigStepperBody` and the diagnostics
steps; `FakeRemoteControls` in `test/support/` stands in for it in tests.


### 3.20 A read-only text of many lines is a list of lines, not one paragraph

Text the user only reads, a log or a list of connections, is not laid out as one `Text` or one read-only
`TextField`: laying out one paragraph grows with the square of its text-direction changes, so text
alternating Latin and Hebrew letters freezes the frame within any length cap. It is a `ListView.builder` with
one `Text` per line, each in its own `SelectionArea` (a selection stays in one line, and what the user copies
as a whole is the caller's text, not what is built), so only the lines in view are laid out. The field box
around it is `GlitchFieldBox` and its scrollbar and numbers are `ConfigEditorBody`'s.

Where it lives: `GlitchRecordPreview` in `core/ui/glitch_record_preview.dart`, K31's preview. A new read-only
text view takes it rather than copying it.

### 3.21 A `shrinkWrap` list is lazy only under a bounded height

A list that grows with its content up to a limit is a `ListView.builder` with `shrinkWrap: true` under a
maximum height, which may be loose: it builds the lines in view and estimates the rest. Under an unbounded
height it builds every line, so the widget that owns such a list says so in its dartdoc and its caller lays it
out under a bound (`BudgetedColumn`'s budget). A test pumps it under a loose maximum, the way the container
gives it, and counts the lines built.

### 3.22 A control that can wear different pictures owns its behaviour and takes an open look

When one control is to be drawn in several ways, the control keeps everything that is behaviour and wears an open
abstract type that only draws; `docs/map/app-ui.md`, *Connect and its looks*, lists what `ConnectButton` owns. The
look is handed the state as data with its layout already resolved, and owns its own animation. It derives what
it needs from the layout it is handed and never casts it. The control zeroes hover and press while busy; focus
while busy is the look's own call. One provider chooses the look, and a new look is a new class and a line there. A
look takes no parameter only a test would use: a test reaches another picture through the provider or through a
test-only look.

### 3.23 A layout check asks `isWide` or `isDesktopScope`, and the local is named for the one it asked

`ShellMode` has no «is it desktop». `isWide` asks whether the layout has room for a column beside the page (a
container is a drawer, a detail stands beside its list); `isDesktopScope` asks whether the tokens are a pointer's
or a remote's (rows of 40, hover, the desktop's forms and dialogs). A check never means «not the phone»: the
tablet is wide and touch. The local that holds the answer carries the question's word (`wide`, `touch`,
`desktopScope`), never `phone` or `desktop` where the other shell shares the value.

---

### 3.24 Logic several layouts of one page share is a mixin on the page's state

Where two pages are layouts over one list, the state and the actions that are the same in both (the open
provider, the scroll, the search text, what a tap on a row does) live once, in a mixin on the page's
`ConsumerState`, and the parts both draw are widgets handed a model and handlers the mixin builds. A
layout adds its own placement and keeps no copy of the shared state; a layout that needs the mixin's
state in a part of its own passes it down as a parameter. `CountryServerList` takes `leading` and
`trailing` slivers so a page puts its own blocks before the first head and after the last row in the
list's one scroll, instead of nesting a second scroll view or measuring the list from outside. Where it
lives: `ProviderServersState` in `provider_servers.dart`, under the tablet's Home and Home with Play.

Where the layouts differ in where a shared head draws its actions, the head takes an enum that says it
(`PaneActions`: beside the name as icons, in words, or left to the page), not a bool per layout.
A layout that adds a side effect to a shared action (a result that also opens its provider) wraps the handler
through `ProviderServersHandlers.copyWith` and hands the copy down; it does not fork the mixin.

---

### 3.25 A page's keyboard shortcut is `CallbackShortcuts` over an autofocused `FocusScope`

A shortcut that belongs to a page (Ctrl+F for its search, Esc to clear it) is a `CallbackShortcuts`
over a `FocusScope(autofocus: true)` that holds the page. Focus that leaves a field by a click on
the page stays in the scope, so the keys still reach the bindings; without it the click drops focus
to the route and the shortcut is dead until a field is tapped again. The binding calls the search's
`GlitchSearchController`: `focus()` puts the caret in the field, `clear(refocus:)` empties it and, unless `refocus`
is false, puts the caret back, since the tap that clears lands outside the field. A page does not reach into the field's
`FocusNode`.

Where it lives: `PlayHomeDesktop` in `play_home_desktop.dart`, `GlitchSearchController` in
`glitch_search_field.dart`.

### 3.26 A TV screen takes a `lead` only as a first screen

`TvScreen.lead` stands where the way back would, so only a screen with no page below it, the first run's, passes one; every other TV screen keeps its Back.

## 4. Results, state and policy across layers

### 4.1 One failure channel out of a repository or service: `Result`

A call that can fail returns a `Result`. It does not return a nullable failure where `null`
means success — that inverts the reader's expectation, it cannot carry a value, and it
forces the presentation layer to grow a second reporting helper beside the first.

The failure type belongs *in* the type. Recovering it with a cast at the call site is the
same untyped hole `docs/map/data.md`, *Failures*, closes on the failure classes themselves.

A write the repository declines on purpose, which the user is never told about, is not a
failure: it returns `Ok` with an outcome that names the refusal, an enum
in the `Ok` rather than a `null`. A failure is what reaches the user.

```dart
// Bad — null means success, and the caller needs its own helper for this shape.
Future<ConnectFailure?> connect({required List<ParsedServer> servers});

// Bad — the failure type is erased and cast back at the call site.
if (result case Err(failure: final RepositoryFailure failure)) { ... }

// Good — one shape, and the switch is exhaustive without a cast.
Future<Result<void, ConnectFailure>> connect({required List<ParsedServer> servers});

switch (result) {
  case Ok():
    return;
  case Err(:final failure):
    toasts?.show(type: GlitchToastType.error, message: failure.localized(context.t));
}
```

A batch operation is the exception and is not a `Result`: one bad entry never discards a
good batch, so it returns a report of what happened to each entry —
`AddConfigsResult`, `BlobParseResult`.

Where it lives: `config_repository.dart` and `settings_repository.dart` return a `Result`
from every mutating method; `link_parser.dart` returns the sealed `LinkParseResult`. The
three shapes a repository wraps a store error in — `guardedRead`, `guardedWrite` and
`Stream.reportingReadFailures()` — live in `store_failure.dart` and are not retyped per
repository; `guardedRead` lets a failure reported deeper down through unchanged, which is
what keeps a write nested inside a read labelled as a write. A `record*` method used inside a caller's
transaction throws and rolls that transaction back; one that is an entry point of its own (a scheduler tick, a
background run) returns a `Result`.

### 4.2 Switch a sealed type; do not `is`-test it

Sealed hierarchies are here so the compiler can check that every case is handled. An `is`
or `is!` test opts out of that check silently — a variant added later compiles fine and
falls into whichever branch happened to be the fallback.

```dart
// Bad — a third LinkParseResult variant would land in the failure branch unseen.
final parsed = parseLink(server.rawLink);
if (parsed is! LinkParsed) return const NothingSelected();
return service.connect(servers: [parsed.server]);

// Good
return switch (parseLink(server.rawLink)) {
  LinkParsed(:final server) => service.connect(servers: [server]),
  LinkFailed() => const NothingSelected(),
};
```

Where it lives: `link_parser.dart` (`parseConfigBlob` switches on `LinkParseResult`),
`settings_repository.dart` (`_selection` switches on the row's shape),
`core/l10n/failure_text.dart` (one exhaustive switch per failure family),
`engine_support.dart`, `home_notifier.dart` (`HomeState`'s selection getters).

### 4.3 `Result` gets one shortcut: the `Err` guard

`Result` is sealed and has exactly two variants, so the third case §4.2 exists to catch
cannot appear. A step that has already produced a failure may hand it straight back instead
of writing out an `Ok` arm that says nothing.

```dart
// Bad — two cases to express one, and the Ok arm exists only to fall through.
switch (await _editable(groupId)) {
  case Ok():
    break;
  case Err(:final failure):
    return Err(failure);
}

// Good
final editable = await _editable(groupId);
if (editable case Err()) return editable;
```

Return the value that matched rather than a rebuilt one — `return editable` carries the
failure the step reported and keeps its type without a cast, which is §4.1.

`Result` is the only type this applies to. Every other sealed family here — `RepositoryFailure`,
`LinkParseResult`, `ServerSelection`, `StoreFailure` — is open to another variant, and §4.2
stands for all of them.

Where it lives: `rule_repository.dart`, where `addRule`, `updateRule` and `deleteRule` all
guard on `_editable` this way, and the first two on `_applicable` as well.

### 4.4 A runtime value the graph needs is a provider that throws, overridden at the root

A dependency that can only be known at startup — the app version from the platform bundle, a
handle from an async `initialize()` — does not get read inside a widget or threaded through
constructors. It is a `@riverpod` provider that `throw`s, overridden once where the app is
composed.

```dart
// The provider states the dependency; the throw says it must be supplied.
@Riverpod(keepAlive: true)
String appVersion(Ref ref) =>
    throw UnimplementedError('appVersion is overridden at the composition root');

// main.dart — the one place that knows the real value.
final info = await PackageInfo.fromPlatform();
runApp(ProviderScope(
  overrides: [appVersionProvider.overrideWithValue(info.version)],
  child: ...,
));
```

The graph below stays synchronous — nothing has to `await` to read it — and a test supplies
its own value the same way (`provider_container.dart` overrides it with a fixed string), so a
missing override fails loudly at the root rather than silently defaulting. Where it lives:
`appVersion` in `data_providers.dart`.

### 4.5 A keepAlive provider that only has a side effect is watched from the root

Some work has to live for the process — a timer, a stream subscription — but nothing in the
tree needs its value. That is a `@Riverpod(keepAlive: true)` provider returning `void`. The
body starts the work; `ref.onDispose` stops it. The composition root watches it from `build`,
because a `read` never rebuilds: a provider whose dependency is replaced — the database a
store retry swaps — would keep running against the dead one, and its `onDispose` would never
run.

```dart
// Bad — a widget owns the observer and has to remember every pause/resume path.
class _GlitchAppState extends ConsumerState<GlitchApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }
}

// Good — the provider is the observer; the widget only keeps it alive.
@Riverpod(keepAlive: true)
void refreshLifecycle(Ref ref) {
  final scheduler = ref.watch(refreshSchedulerProvider);
  scheduler.start();
  final listener = AppLifecycleListener(
    onResume: scheduler.start,
    onPause: scheduler.stop,
    onHide: scheduler.stop,
  );
  ref.onDispose(() {
    listener.dispose();
    scheduler.stop();
  });
}

// glitch_app.dart, at the top of build
ref.watch(refreshLifecycleProvider);
ref.watch(pendingRemovalSweeperProvider);
```

`keepAlive` is what stops an unrelated rebuild from starting a second copy of the work. A
provider that returns a value the tree watches, or a startup handle that must be supplied from
outside, is §4.4; this shape is only for work whose value has no readers.

Where it lives: `refresh_lifecycle.dart`, `pending_removal_sweeper.dart`, both watched from
`GlitchApp.build`.

### 4.6 Three ways untrusted input may degrade, and which one to reach for

Everything a subscription sends is untrusted, and there are exactly three shapes for handling a
part of it the client will not take. Picking the wrong one either loses a user's servers or
silently narrows a rule set they think is complete.

| Shape | Reach for it when | Example |
|---|---|---|
| Fail the whole payload | The payload is a boundary and a partial one is misleading | A routing link with an entry the parser cannot type: `parseRoutingProfile` returns `Err`, and the link is refused whole |
| Report per entry, keep the rest | The payload is a list of independent items | A subscription body: one malformed link is named as skipped and every other server still loads — §4.1's batch case, and `docs/map/data.md`, *Failures*. A provider's routing profile: `readProviderProfile` leaves out an entry the app will not apply and counts it |
| Drop the field, keep the payload | The field is an optional attachment to something that stands without it | A `fallback-url` the app will not dial: the subscription updates, the second address goes |

The third one is the newest and the easiest to misuse, so it carries a condition: **drop a field
only when what is left still means what it says.** Ask what fills the gap. A `fallback-url` leaves
none — there is simply no second address. One resolver out of a list leaves the others, and an
emptied list falls back to the user's own, which is a resolver either way.

A geo URL that is not dialable is dropped the same way (`_dialableContent`), and its stand-in is
imperfect: the rules that named it stay and read the default geo files, as the rules of a group naming
no address already do. The same tag may hold other records there, or none, and nothing at parse time
sees which: the tag check has no inventory for a group naming no address. That is the one sanctioned
exception to the condition above, because the stand-in is the one a group naming no address already
gets. Say so wherever the behaviour is described, and do not claim the rules still mean what the
provider wrote.

```dart
// Good — the field has a stand-in, so dropping it is honest.
fallbackUrl: _allowedFallback(metadata.fallbackUrl, source),

// Imperfect stand-in, accepted — the rules fall back to the default geo files.
geoipUrl: allowed ? content.geoipUrl : null,
```

There is a fourth shape and it is always wrong: keep the payload and pass the part you could not
judge through unread. A filter that cannot parse an entry has to decide, and for anything a provider
sent the decision is to refuse — `resolverIsLocal` returns a nullable bool for exactly that, so the
caller refuses instead of guessing.

Where it lives: `routing_profile.dart` (`parseRoutingProfile`, for a routing link) fails whole;
`routing_profile.dart` (`readProviderProfile`), `subscription_refresher.dart` (`_dialableContent`),
`subscription_body.dart` and `link_parser.dart` (`parseConfigBlob`) report per entry;
`subscription_refresher.dart` (`_dialableContent`, `_allowedResolvers`, `_allowedFallback`) drops a field.

### 4.7 An address that arrived over the wire is judged against the one already trusted

Every call site that asks "may this be dialled" answers against the **origin** — the address already
trusted at this layer — not against whatever answered last. A response's named addresses are judged
against a `NamingSource`: the origin plus two facts the transport reports about the hops, whether every
hop was on the user's own network and whether any was `https`, and the strictest of them wins. The
policy lives in `address_policy.dart` rather than in the caller.

```dart
// Good — one policy, one word for the anchor, applied per hop.
redirectTarget(origin: url, from: current, location: header)

// Bad — the previous hop as the yardstick: a chain then walks anywhere in five
// steps, each hop vouching for the next.
redirectAllowed(current, next) ? next : null
```

A redirect chain is what makes it necessary, but the same anchor governs an address named in a
response body: `fallback-url`, an `autorouting` address, a profile's geo URLs and its resolvers are
all measured against the subscription that carried them. What counts as already trusted is per layer,
not global — a geo download's anchor is the geo URL, and a body fetched from `fallback-url` is
measured against that address, because that is the host that answered. Transport and address are
separate questions and both get asked — `NamingSource.allowsAddress` for an address a response named,
`redirectTarget` for a hop, and `allowsResolver` / `resolverAllowed` for a resolver, which is not a URL. An address nothing vouches for is judged
as the strictest origin, passed as a null origin, never a made-up URI.

Where it lives: `address_policy.dart`, called from `subscription_client.dart`, `geo_transport.dart`
and `subscription_refresher.dart`.

### 4.8 Calls into one process-wide platform object are queued, and a failure never stops the next

Why the window's resizes are chained is `docs/map/platform.md`, *Windows*. The chain is one
future each call extends, and each link catches its own failure, so the chain never holds a
failed future:

```dart
// Bad — two calls in flight can land out of order.
Future<void> resizeToShell(ShellMode mode) => _applyFrame(mode);

// Bad — queued, but one throw fails every resize chained after it.
Future<void> add(ShellMode mode) => _pending = _pending.then((_) => _apply(mode));

// Good
Future<void> add(ShellMode mode) => _pending = _pending.then((_) async {
  try {
    await _apply(mode);
  } catch (error) {
    debugPrint('window resize to ${mode.name} failed: ${_describe(error)}');
  }
});
```

The report names the error's type and a `PlatformException`'s code, not its message: the
message is the plugin's own text.

Where it lives: `WindowResizes` in `desktop_window.dart`, behind `resizeToShell`, which
`window_sizer.dart` calls on every shell change; `test/app/desktop_window_test.dart` pins the
order and the run after a failure.

### 4.9 A sealed failure is also the thrown type inside a folder, and an `Err` at its public entry points

Where a folder runs steps that each can end the whole run, the folder's sealed failure is itself thrown,
and its public functions catch that failure type and return it as an `Err`. An exception type of its own that
wraps the failure is a second way to carry it; a step that returns a `Result` makes every caller unwrap before
it can go on.

```dart
// Bad — an exception type of the folder's own carries the failure, and each boundary unwraps it.
final class LinkAbort implements Exception { const LinkAbort(this.failure); final LinkFailure failure; }

// Good — the failure is the exception, and one `catch` at the boundary turns it into a value.
sealed class LinkFailure implements Exception { const LinkFailure(); }

Future<Result<LinkSendConnection, LinkFailure>> openLinkToSend(...) async {
  try {
    ...
  } on LinkFailure catch (failure) {
    return Err(failure);
  }
}
```

Where it lives: `lib/data/net/device_link/`.

### 4.10 A connection that is opened, then named, then drives one transfer

When a long-lived thing is opened and shown to the user before the work starts, the open call is its own
`Result` and yields an object per direction, so a screen holds the one that can do what it is for and needs no
`!`. A transfer that starts returns its `Result` and closes the connection, whether it succeeded or not. What
is refused before the transfer starts, such as an own payload over the ceiling, returns its failure and leaves
the connection open for another choice. A `close()` before the transfer ends the link with nothing delivered,
and calling it twice is safe; a screen that leaves with a connection open closes it. The object says when the
other end ended the link before a transfer began (`endedBeforeTransfer`), so a screen need not wait for the transfer
to learn it.

```dart
// Good — the screen holds a sender or a receiver, never a nullable payload or a flag.
final opened = await openLinkToSend(address: address, port: port, code: code, ownName: name);
if (opened case Ok(:final value)) {
  showPeer(value.peerName);
  final sent = await value.send(config); // Result<void, LinkFailure>; the link is closed after it
}
```

Where it lives: `lib/data/net/device_link/link_client.dart`.

### 4.11 What one device sends another is a typed envelope, written and read in one file

A document that crosses the device link is the kind's name, a line feed, then the body, and only
`link_envelope.dart` writes or reads that frame: a sender calls `writeLinkEnvelope`, a receiver
`readLinkEnvelope`, and nothing tells one kind from another by what the body looks like. A test fake builds
its bytes through the same two functions. The word «payload» names these bytes on the wire and nothing else.

```dart
// Good — the kind is in the frame, so a log-shaped body inside a report is no logs.
final bytes = writeLinkEnvelope(LinkDocumentKind.logs, utf8.encode(text));
final read = readLinkEnvelope(bytes); // (kind: logs, body: ...)
```

Where it lives: `lib/data/net/device_link/link_envelope.dart`.

### 4.12 A document received from another device is rebuilt from the fields read, and the writer owns its format

The rule against §4.6's fourth shape applies to a whole document: what another device sent is never passed on
as it arrived. The reader checks each field it takes, builds the domain values from them, and has the same
writer that writes the app's own file write the received one. The writer owns what is written (the name and
version, the keys and their order), and the reader names only the keys it reads, so a field added to the writer
reaches a received document with no change to the reader. What the reader must not do is rebuild the writer's
maps beside it.

```dart
// Good — read into domain values, then written by the writer that owns the format.
final run = DiagnosticsProgress(servers: checks, stopped: stopped);
return ReceivedReport(report: DiagnosticsReport.of(run, context), run: run);
```

Where it lives: `lib/data/vpn/received_document.dart`, `lib/data/vpn/diagnostics_report.dart`.

### 4.13 A share that waits for a peer closes over the rows shown when Send is pressed

What is written for a peer that has not yet asked is a function the controller returns, closed over the rows
on screen at that moment (`shareSnapshot()`), and not the controller's state read when the peer asks. Lines
that arrive or leave in between do not change what the later send writes, and the card the person pressed
Send on counts what will go.

```dart
// Good — the rows are copied now; the writer runs when a proven peer asks.
String Function({required bool hideAppNames}) shareSnapshot() {
  final redactor = ref.read(vpnServiceProvider).recordRedactor;
  final lines = List.of(state.visible);
  return ({required hideAppNames}) =>
      shareText([for (final line in lines) redactor.log(line, hideAppNames: hideAppNames)]);
}
```

Where it lives: `logs_controller.dart` and `inspector_controller.dart` (`shareSnapshot`), `tv_link_send.dart`
(`pushTvTextSend`).

---

## 5. Tests

### 5.1 A test is named for the behaviour it pins; a golden is named for its subject

Behavioural tests read as sentences about the system, in the present tense, with no
"should" and no method name. `group` carries the subject so the test does not have to
repeat it.

```dart
// Bad
test('deleteServer() should return Err when connected', ...);

// Good
group('deleting while connected', () {
  test('refuses the server the tunnel runs through', ...);
  test('leaves the other servers in the group deletable', ...);
  test('permits both once the tunnel is down', ...);
});
```

Goldens are the exception: a picture has no behaviour, so it is named for what is in it and
which variant it was taken in — `'server rows dark'`, `'shell mobile light'`.

Where it lives: `test/data/repositories/config_repository_test.dart`,
`test/features/home/home_controller_test.dart`,
`test/core/ui/glitch_toast_test.dart`.

### 5.2 Shared harness lives in `test/support/`, and there is one of each

`pumpScreen`, `loadAppFonts`, `goldenShells` and `goldenVariants` come from
`test/support/pump_screen.dart`, and the home shell's overrides and pump from
`test/support/home_harness.dart`. So does anything
else more than one file needs: the coloured frame goldens capture against, the
`ProviderContainer` factory, the fakes.

```dart
// Bad — the same helper redefined per file, under a different key each time,
// so two goldens of the same widget frame it differently.
Widget _framed(Widget child) => Builder(
  builder: (context) => ColoredBox(
    key: const Key('frame'),
    color: context.tokens.colors.bg,
    child: child,
  ),
);

// Good — import it.
import '../support/pump_screen.dart';
```

Where it lives: `test/support/pump_screen.dart` and `test/support/fake_vpn_service.dart` —
every test file in the tree already imports the first of them. `test/support/results.dart`
holds `valueOf` / `failureOf`, and `test/support/console.dart` holds `silenceDebugPrint()`,
which registers its own `setUp`/`tearDown` at group scope and hands back what it swallowed.
`test/support/scripted_server.dart` holds `ScriptedServer`, the loopback-HTTP fixture the
pipeline suite scripts whole responses against. The transport suite keeps its own byte-level
server for the stall-timing and cross-host cases `ScriptedServer` cannot express — reach for
`ScriptedServer` first and drop to a hand-rolled one only when you need that control.

### 5.3 Assert the token when you can name it; take a picture when you cannot

A golden is for composition — what sits next to what, at what size, in which theme. A
property you can name is asserted directly: the assertion says which token is expected,
fails with the two colours printed, and does not need regenerating when an unrelated pixel
moves.

```dart
// Bad — a picture of three rows, one hovered and one pressed. It does prove the
// ladder, but only to a human, and only until the next design change.
await expectLater(
  find.byKey(const Key('states')),
  matchesGoldenFile('goldens/choice_rows_states.png'),
);

// Good
expect(cardColor(tester), tokensOf(tester).colors.surface);
await pointer.moveTo(tester.getCenter(find.text('Connected')));
await tester.pumpAndSettle();
expect(cardColor(tester), tokensOf(tester).colors.surface2);
```

A widget test belongs in the mirror of its source (`test/core/ui/…`), not in
`test/golden/`, even when it is testing the same widget a golden covers.

Where it lives: `test/core/ui/connection_status_test.dart`, `test/core/theme/tokens_test.dart`,
`test/core/ui/icon_ink_test.dart`.

### 5.4 `settle` and `tickersEnabled` mean specific things

`pumpScreen` has two flags and they are not interchangeable:

- `settle: false` — the screen holds an indefinite animation (a spinner, the mascot) and
  `pumpAndSettle` would never return.
- `tickersEnabled: true` — the test *drives* something and needs the animation behind it to
  land. Muted tickers freeze an ink ripple or an `AnimatedContainer` wherever the frame
  caught it, which is not reproducible.

Goldens leave both at their defaults unless they have a reason, and the reason goes next to
the flag:

```dart
await pumpScreen(
  tester,
  _framed(ServerChoiceRow(...)),
  // The tap starts an ink ripple; with tickers muted it freezes at whatever
  // phase the frame caught, which is not reproducible.
  tickersEnabled: true,
);
```

Where it lives: `test/golden/home_golden_test.dart` (both flags, both explained),
`test/features/home/home_screen_test.dart` (a file-level note covering every pump in it).

### 5.5 A test that exists because a golden cannot see the property says so

Some properties are invisible to a picture — a body paying the status-bar inset twice, a
label that fits only because the type shrank, an icon whose ink is the wrong fraction of
its box. A test guarding one of those opens with a comment naming the property and why the
goldens miss it. This is the comment §6.4 requires: without it,
the test looks redundant next to the golden and gets deleted.

```dart
/// The goldens zero the view padding out, so a body paying the status bar twice
/// is invisible to them: it only shows up as a dead band under the top bar on a
/// device that has one.
void main() { ... }
```

Where it lives: `test/app/shell/glitch_shell_test.dart`, `test/app/shell/side_rail_test.dart`,
`test/core/ui/icon_ink_test.dart`.

### 5.6 The golden matrix comes from the harness, not from literals

Screen goldens iterate `goldenShells` × `goldenVariants` and name the file
`goldens/<subject>_<shell>_<variant>.png`. A component golden that needs a tighter frame
than a shell's says so with a named size, and still iterates `goldenVariants`.
A suite that leaves a shell out of the matrix does it with `goldenShells.entries.where(...)` and the
reason in a comment beside it.

```dart
// Good
for (final shell in goldenShells.entries) {
  for (final variant in goldenVariants.entries) {
    testWidgets('shell ${shell.key} ${variant.key}', (tester) async {
      await pumpScreen(tester, GlitchShell(...), mode: shell.value, variant: variant.value);
      await expectLater(
        find.byType(GlitchShell),
        matchesGoldenFile('goldens/shell_${shell.key}_${variant.key}.png'),
      );
    });
  }
}
```

Where it lives: `test/golden/shell_golden_test.dart`, `test/golden/screens_golden_test.dart`.

### 5.7 A test seam is a named parameter that defaults to the production function

Production passes nothing and keeps no second path. A seam that can loosen a security property, such as an
address rule, an attempt limit or a deadline a hostile peer would like longer, is also `@visibleForTesting`,
and the analyzer refuses a caller outside `test/` that passes it.

```dart
// Good — the address rule a link holds is production's, and only a test may pass another.
static Future<Result<LinkListener<LinkReceived>, LinkFailure>> receive({
  required InternetAddress address,
  @visibleForTesting LinkAddressRule addressRule = isLinkAddress,
})
```

Where it lives: `lib/data/net/device_link/link_listener.dart`, `link_client.dart`. It sits under §5 because
a seam exists for a test; the shape of the signature it changes is §4's.

**A value only a test pins is a provider that defaults to the app's behaviour.** Where the thing a test must fix lives
below a widget, so no parameter reaches it (the seed of Connect's random look), it is an `@riverpod` provider whose default
is what the app does: the app overrides nothing, a test calls `overrideWithValue`, and there is no second path.
`connectSeedProvider` in `home_connect.dart`, overridden by `homeOverrides`.

### 5.8 A test counts once it has been seen failing on a real break

The break is made in the product's code, not in the test or its fakes, and the test fails on the line that says what
broke (the person, 2026-12-24). A test nobody has seen fail may be passing over a broken product.

---

## 6. Comments

The rule: a comment exists only to preserve a non-obvious **why**, a contract, or a trap the
code cannot express. This section is that rule in reviewable form, and `AGENTS.md`, *Before
every commit*, points here.

If a better name or a split would remove the need for the comment, that is the fix — not
the comment.

### 6.1 What earns a comment

- A platform crash, a race, an ABI or FFI constraint, a license boundary.
- Non-obvious ordering — "must run before X" — and dependency quirks.
- Wire formats and magic numbers that look wrong and are required.
- The value domain of a field: `// vless | trojan | ss | hysteria2 | awg`.

One short line beats a paragraph. Real ones from this tree:

```dart
// Good — a Flutter constraint the reader would otherwise call a bug
// Flutter refuses a rounded border whose sides differ, so the accent is the box
// the surface sits inside rather than a border on it.

// Good — names the trap, not the behaviour
/// The design tracks neither family, but an omitted `letterSpacing` is not zero:
/// `ThemeData` merges this text theme onto Material 3's, and `TextStyle.merge`
/// fills every null slot from it.

// Good — why this isolate, when a background one is the obvious choice
// Opened on this isolate rather than a background one: the sqlite3mc build ...
```

### 6.2 What to delete

1. **What, restating the code.** `// increment i`, `// Foo parses a Foo`.
2. **Architecture essays** mirroring `AGENTS.md` or the README.
3. **Development history** — "we used to", "after the fix", "legacy", "replaced X".
   Git carries this; a comment carrying it goes stale silently.
4. **Chatbot tone** — "Note that", "This ensures", "It's worth noting".
5. **Tutorial or proof language in tests** — "proves", "pins", numbered essays.
6. **Doc comments restating a signature** — params and returns the types already state.
7. **Any comment on a one-liner or a trivial getter.** Always.

The rewrite is never "what the function does" mirroring its name; it is one clause on the
constraint a reader would miss.

```dart
// Bad:  displayName returns the name if present, otherwise the host.
// Good: (nothing — the one-line body says it)

// Bad:  parseFragment decodes the URL fragment into a display name.
// Good: Uri.fragment is not percent-decoded, unlike queryParameters.

// Bad:  An action has to be read and then reached for, which four seconds do not
//       cover. Figma states no duration for either variant.
// Good: (nothing — the value came from the design; a comment arguing for an
//        invented one is how the wrong value survived review)
```

That last one is real. The comment was load-bearing in the worst way: it justified a
number nobody had checked, and reading it stopped the next person from looking.

### 6.3 Editing counts

Touching a function with a smelly comment includes deleting the comment. A rule applied
only to new code leaves the tree exactly as it was.

This holds for Dart, Go, YAML, JSON and text files alike.

### 6.4 The one place a test comment is required

§5.5 stands: a test that exists because a golden cannot see the property opens by naming
that property. It is not an exception to §6 but an instance of it — the trap is that the
test looks redundant beside the golden and gets deleted. Keep it to the constraint; the
smell in item 5 above is the numbered essay, not the one-line note.
