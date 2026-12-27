# Containers and motion

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

## Containers

Sheet (F6), drawer (F12) and dialog (F13) are one system. Scrims are a flat `overlay`, no blur, dimming
in every theme. Motion in F14.

**Which container**

| content | popup 360×600 | mobile 390×844 | desktop simple 744×730 | desktop advanced 1180×730 | tablet, landscape 1280×800 |
|---|---|---|---|---|---|
| reading, form, steps | sheet | sheet | drawer | drawer | drawer (F12) · touch |
| choice and menu | sheet | sheet | by content: dropdown or drawer | by content: dropdown or drawer | drawer (F12) · touch; the ⋮ and long-press menus are F18 |
| destructive action, or a neutral confirmation of a step with a consequence | dialog | dialog | dialog, top-bar outside the scrim | dialog, top-bar outside the scrim | dialog (F13), 358 |
| promo on open | banner (an F13 kind, G9) | — | — | — | — |

A tablet in portrait is the phone's shell: its sheets are F6 up to 500, centred on the screen (K36).

**Title budget** (all three). The title wraps to at most 2 lines and is never truncated. Budget = title
width ÷ the average character width of Tektur 400 16, down to a multiple of 4. The average is measured
on five Russian and five English titles with spaces: 9.26 px for Cyrillic against 8.10 for Latin, so
the count uses Cyrillic. Localized titles are chosen to fit — rephrase the string, never shrink the
type.

| container | title width | per line | 2 lines |
|---|---|---|---|
| sheet, popup 360, icon and × | 248 = 360 − 2 × 16 − icon 40 − × 40 | 24 | 48 |
| sheet, phone 390, icon, no × | 318 = 390 − 2 × 16 − icon 40 | 32 | 64 |
| drawer 536, × | 468 = 536 − 2 × 16 − × 28 − gap 8 | 48 | 96 |
| drawer 536, ← and × | 432 | 44 | 88 |
| dialog, popup 328 | 280 = 328 − 2 × 24 | 28 | 56 |
| dialog, phone 358 | 310 = 358 − 2 × 24 | 32 | 64 |
| dialog, desktop 400 | 352 = 400 − 2 × 24 | 36 | 72 |

**Exit after useful work.** Closing a sheet or drawer by any means (×, Esc, scrim, swipe) after useful
unfinished work — a link pasted and verified, servers fetched, «Add» not pressed — opens the F13 dialog
«Stop adding?» (`ExitDialog work="checked"`). Without such work it closes at once. Step 3.1 of the add
stepper (K7, the first fetch failed, Keep and Delete not pressed) is such a step too: closing it opens
«Delete the subscription?» (`ExitDialog work="failed"`), and Delete there deletes the subscription.
The UI-kit's F6, F12 and F13 cards describe only the first, «Stop adding?».

### Sheet (F6)

- **when:** everything except the destructive: reading, form, choice, steps. Destructive → dialog
  (F13).
- **scrim** `overlay`, flat, no blur; the bottom navigation goes under it.
- **panel** `surface`, top radius 24, ring 1 `border` + inset 1 `divider` at the top, no shadow,
  padding 8 16 16, gap 12. Width the full column (360 popup, 390 phone), never wider than 500. Height
  by content, at most 80 %: popup 480 of 600, phone 675 of 844.
  Tablet, portrait: 500, centred on the screen, at most 80 %, no ×. Tablet, landscape: no sheet — the
  drawer (F12) `touch` stands in (K36).
- **handle** 48×4, radius full, `divider` at 80 %, 8 from the top, centred.
- **header** min-height 32: an icon 16 in a 32 box, coloured by meaning; the title in title 16/24 `fg`
  (≤ 2 lines); **close** — F1 ghost icon-btn 32 `close`. **actions** (replica only) — the content's own F1
  ghost icon-btns in the header row between the title and the close (K10's pair: «Update all», «Ping all»).
- **body** by content; the scroller is 4 larger on every side and inset by the same, so it never cuts the 2px
  focus ring of a field at the column's edge; beyond the max it scrolls inside under a 36 fade into `surface`; the header
  stays. **footer** — the actions, last in the content, pinned at the bottom while scrolling, the
  panel's inner width; a stepper keeps its actions inside the body.
- **close:** scrim tap, Esc, swipe down by the handle past 30 % of the height; they and × close the whole from any step. × by platform: in a
  browser and on desktop always (so the extension popup keeps it); on a phone never — swipe,
  scrim, or Back from the first step. Mobile UI running on a desktop also gets ×.
- **back:** on a later step the system's Back returns to the step before, where it was left, as ← does; from the first step it closes the
  sheet (the person, 2026-12-27, #1287). A sheet opened at a later step has no ←, and Back closes it.
- **stacking:** one sheet at a time; a new one replaces the current. A stepper changes content inside
  the same sheet; the height animates. A step deeper (provider → its servers, K11) also replaces the
  content: ← (F1 icon-btn `arrow_back`, as in F12) stands before the title in the icon's place and
  returns the previous content. A dialog may open over a sheet; the sheet stays under its scrim.
- **focus** on the first field, else on the main button. Tab never leaves the sheet.
- **Kinds:** info (K10, a provider’s details); choice (D6 theme); form (K38, address and code); stepper,
  phone, no × (Cross-platform AM1–AM6); review (C5 stars and stores).

### Drawer (F12)

- **K30 app exception:** the notification centre uses the right drawer on every shell, including the
  phone, bounded to the available viewport; see Flow U below.
- **when:** everything a sheet does on the phone: reading, form, choice, steps. Destructive → dialog.
- **window chrome** — top-bar 40, rail 56 and the bottom-status-bar stay outside the scrim; the drawer
  runs from the top-bar's bottom edge to the window's bottom (or the status bar), no 8 gap.
- **panel** 536, fixed (never grows with the window), `surface`, 1 `border` on the left (an inset
  ring that takes no width; it goes on along the top-bar and, in Standard, the status bar, whose `surface` is the drawer's own: K2), no radius or shadow, padding 12 16 (body 504).
- **header** from 48: title 16/24 at the left, ≤ 2 lines (two 24 lines); close F1 ghost icon-btn 28 at
  the right; ← `arrow_back`, ghost 28, in replaced content. **actions** (replica only) — the content's own
  F1 ghost icon-btns in the header row between the title and the close (K10's pair). The drawer opens
  the desktop scope of the tokens: its controls are 32.
- **touch:** a tablet in landscape (window from 840 wide and 480 high, K36): the drawer replaces every
  F6 sheet, in the phone's scope of the tokens: controls 40, ← and × F1 icon-btn 32 with a 48 hit area,
  rows 48. Width 536, from the system's status bar to the bottom of the screen; closes by ×, a tap on the
  scrim, the system's Back from the first step. With the keyboard up the drawer ends over it (K36, TB15).
- **body** fills the rest and scrolls inside; header and footer stay; thin scrollbar, visible on hover
  and while scrolling. **footer** only for actions other than closing; in a stepper — a full-width
  secondary at the body's bottom.
- **scrim** `overlay`, flat: 152 = 744 − 56 − 536 in the simple window (`SIMPLE_WINDOW`); the home body
  keeps its width and slides left under it by `SIMPLE_SLIDE`, content centred in that strip, the rest under the panel. It covers the whole body right of the rail, the drawer's own scrim taking the side;
  the box is the content's panel (`DesktopBody`, K2), whose rounded corners cut the scrim.
- **advanced:** the same drawer, no separate kind: it slides over the body right of the rail,
  full height as above; the scrim lies over the servers table and a click on
  it closes. After Done the drawer closes and the advanced home returns.
- **close:** ×, Esc, scrim click, the whole from any step. **back:** in replaced content ← returns to the previous step, where it was
  left, and so does the system's Back where there is one; from the first step Back closes the drawer (#1287). No «Cancel» button.
- **stacking:** one drawer stands at a time: one opened from another comes over it and takes its place
  (F14). A dialog may open over it; the drawer stays under the dialog's scrim.
- **Kinds:** form / stepper (Cross-platform AS1–AS5); info / reading (AS6 Subscription Added); replaced
  content with ← (the card calls it «new, not on the screens yet, a sketch only»; SS4, SS5 and AS12 draw
  it); the same drawer in advanced (AP1–AP6, scrim over the table).

### Dialog (F13)

- **when:** the destructive — an irreversible action or the loss of done work: the icon `accent-pink` on
  `accent-bg-pink`, the verb a danger button. Or a neutral confirmation: the action destroys nothing, but
  its consequence is accepted beforehand — switching the app's disguise closes the app (NM35); the icon
  `fg` on `surface2`, the verb an F1 primary, the rest as for the destructive. Everything else is a sheet
  or drawer. **scrim** `overlay`, flat; a tap on it does nothing.
- **card** centred, radius 16, `surface`, 1 `border` ring, no shadow, padding 24, gap 16. Width: popup
  328 = 360 − 2 × 16 (centred in the popup), phone 358 = 390 − 2 × 16 (centred on screen), desktop 400
  at any window width (centred in the area under the top-bar), tablet in both orientations 358, as on
  the phone (centred on screen). Height by content, no inner scroll — if
  it does not fit, it is not a dialog.
- **steps** (approved 2026-12-10, B-0701): a confirmation of two steps shows the step indicator (K44's, K16's `StepSegments`) over the icon, and the second step replaces the first in the
  same card; a keep counts its seconds down in the body's words (see F13 in `areas/components.md`).
- **icon** box 40, radius 8, glyph 24; destructive `accent-pink` on `accent-bg-pink`; neutral `fg` on
  `surface2`.
- **title** title 16/24, a question with a verb (“Delete device?”, «Stop adding?»), ≤ 2
  lines. **body** body 14/20 `muted-fg`: names the consequence — never «Are you sure?».
- **scope** (optional): the name in `fg`, one line; the detail (model) under it in `muted-fg`, ≤ 2
  lines; icon 16; `bg`, `border` ring, radius 12, padding 12.
- **actions:** two F1 buttons of equal width, gap 12: «Cancel» at the left, the verb at the right
  (danger; for a neutral one, primary) — on every OS. No third button, no ×.
- **dismiss:** «Cancel», Esc, system back. **focus** on «Cancel»: Enter presses Cancel; Tab and arrows
  are trapped. **after:** focus returns to the element that opened the dialog.
- **desktop:** the window's top-bar stays outside the scrim — add and notifications disabled at 0.4,
  window buttons live; rail, body, status bar and an open drawer are under the scrim. The card keeps
  padding 24; its buttons are the desktop's 32.
- **stacking:** never a dialog over a dialog; over a sheet or drawer is fine.
- **Exit dialog copy (EN):** title «Stop adding?»; body «Nothing will be saved.»; actions Cancel and
  Stop (danger).
- **Exit dialog copy, step 3.1 (EN):** title «Delete the subscription?»; body «It couldn't be
  fetched.»; actions Cancel and Delete (danger) — Delete deletes the subscription, Cancel returns to
  the step. Both dialogs use the icon `playlist_remove`.
- **Neutral copy (EN, drafts):** NM35 — icon `visibility_off`, title «Switch to Fast Weather?», body «The
  app closes. The VPN stays on.», actions Cancel and Switch (primary).
- **Kinds:** destructive (Extension New E2 sign-out); destructive + scope (E3b remove device); neutral
  (Cross-platform NM35, the disguise); exit
  after useful work (Cross-platform AS7 drawer, AM7 sheet); banner — the promo exception (G9: ×
  tonal icon-btn 32 in the corner, Esc and scrim click close it, image on top, no shadow).

## Motion

Demo loops on the cards repeat so the motion is visible; in the product each movement is one pass per
event (the pulse runs twice, a toast once). Shared curve: `cubic-bezier(.32,.72,0,1)`. Shared spring:
ζ 0.6, ω 16 — p(t) = 1 − e^(−ζωt)·(cos ω_d·t + ζ/√(1−ζ²)·sin ω_d·t), ω_d = ω·√(1−ζ²) = 12.8; in
Flutter `SpringDescription(mass: 1, stiffness: 256, damping: 19.2)`.

**Component motion:** F1 state transitions 200ms ease. Loader bars `scaleY 1 → 0.25 → 1`, 0.9s
ease-in-out, delays 0 / 0.15 / 0.3 / 0.45s; the visor loader 0.5s. In Reduce motion (K40) the loaders stay smooth; the Home's mascot stands still (F4 `still`: connecting shows four bars at full height) and Power Comet has no loader and never moves, connecting included: it is a flat contour in the state's colour, and nothing on Home moves at rest (`areas/shell.md`, K40). F4 hover: frame colour cycle 3s,
label glitch shadow 0.3s. K42's Play glyph morphs play ↔ stop in 200 ms on `stateCurve` (ease), its colours following, the error's break crossfading; at once under Reduce motion (B-0619, approved 2026-12-03, q83; `areas/servers.md`). F1's stop (Ping all running, a proposal, #725): the gauge's arc eases forward 300 ms as each batch of results lands and the whole arc turns a lap in 2 s (`gl-turn`, linear, infinite); under Reduce motion it stands from the top, grows in steps with no ease and does not turn; the faces swap in the 200 ms state change, at once under Reduce motion (K8 «Ping all runs»). Field caret blinks 1s. F1 «copied»: `check` for 1s, then the icon returns. F18 menu: in 150ms ease-out (opacity,
scale .96 → 1 from the anchor's corner), out 100ms ease-in (opacity).

### F11 — Notifications

| element | change | time | curve | trigger |
|---|---|---|---|---|
| toast in | translateY −100% → 0, opacity 0 → 1 | 200ms | ease | new push (TOAST_MOTION_MS = 200) |
| toast timer | bar scaleX 1 → 0 | 5000ms | linear, paused on hover | shown |
| toast out | translateY → −100%, opacity → 0, the stack shifts | 200ms | ease | timer, ×, drag |
| stack | back toast translateY 12 → 0, scale .95 → 1 | 200ms | ease | hover on the stack |
| bell | rotate 14° → −12° … → 0, pivot at the top | 2.4s, looping | ease-in-out | unread_count > 0 |
| dot | ring scale 1 → 1.6, opacity .5 → .15 | 0.9s × 2 | ease-in-out | panel opened; in the app the notification centre opened (K30; `InboxCard` replica, keyframes `nt-pulse`) |
| panel | translateX 100% → 0 and back | 200ms | `cubic-bezier(.32,.72,0,1)` | bell / ×, Esc (PANEL_MOTION_MS = 200) |
| card × | opacity → 0, height → 0, neighbours close up | 200ms | ease-out | × |
| banner | scrim opacity 0 → 1, card scale .96 → 1 + opacity | 200ms | ease-out | popup opened (BANNER_MOTION_MS = 200) |
| skeleton | opacity 1 → .5 | 2s, looping | `cubic-bezier(.4,0,.6,1)` | loading |
| reduced motion | bell and pulse off, shifts become opacity 150ms | — | — | prefers-reduced-motion |

### F14 — Containers

| element | change | time | curve | trigger |
|---|---|---|---|---|
| sheet in | translateY 100% → 0, scrim opacity 0 → 1 | 300ms | ease-out | sheet opened |
| sheet out | translateY → 100%, scrim → 0 | 200ms | ease-in | ×, scrim, Esc |
| sheet swipe | follows the finger 1:1; released past 30 % or a fast flick → out, else back | back 200ms | ease-out | drag by the handle |
| sheet step | content crossfades by opacity, height eases to the new content | 200ms | ease-out | next stepper step |
| drawer in | translateX 100% → 0 | 90 % at 245ms, at rest by 535 | spring ω 16, no bounce (stiffness 256, damping 32) | drawer opened |
| drawer out | translateX → 100%, aimed 10 % past the edge | 180ms | spring ω 22, no bounce (484, 44) | ×, Esc, scrim click |
| drawer scrim | opacity on springs of its own | 90 % at 280ms, out 215 | ω 14 in (196, 28), ω 18 out (324, 36) | with the panel, a little after it |
| page beside a drawer | the panel's share of its shift | as the panel | as the panel | Standard's Home (K3) |
| drawer turned midway | panel and scrim go on from their place and speed | — | as above | × before it rests; one opened while another leaves takes over from it |
| drawer from another | the new one comes over the first, which stays until covered; scrim and page stand still | as drawer in | as drawer in | the bell or + over an open drawer |
| dialog in | scrim opacity 0 → 1, card scale .96 → 1 + opacity | 200ms | ease-out | destructive action; the same over a sheet or drawer |
| dialog out | scrim → 0, card opacity → 0 | 150ms | ease-in | «Cancel», verb, Esc |
| scrim | opacity only, no blur | as its container | as its container | any sheet, dialog |
| reduced motion | every shift and scale becomes opacity; the page beside a drawer changes place at the press | 150ms | — | prefers-reduced-motion |

### F16 — Toggler

Anatomy (L / R = knob edges on the 36 track; the knob is 16, the inset 2, the travel 16): rest 16×16,
L 2 R 18 → press, pill 21×16, L 2 R 23 → switching, leading edge at the end, L 13 R 34 → bounce
≈14.5×16, L 19.5 R 34 → rest 16×16, L 18 R 34.

| element | change | time | curve | trigger |
|---|---|---|---|---|
| press | knob 16×16 → pill 21×16, pinned to its edge: off — R 18 → 23, on — L 18 → 13 | 150ms | `cubic-bezier(.32,.72,0,1)` | pointerdown on the toggler or its setting row; keydown Space |
| hold | the pill holds while the press lasts | — | — | finger or button still down |
| switch | trailing edge travels the full 16, leading edge to the track's end and stops there: the track squeezes the knob back into a circle. off → on: L = 2 + 16·p, R = min(R₀ + 16·p, 34), R₀ the leading edge at release (23 after a full press); on → off mirrored. The spring's overshoot hits the track's edge — the knob briefly squeezes to ≈14.5×16 and recovers | ≈370ms | spring ζ 0.6 · ω 16 | released over the toggler; keyup Space |
| colour | off — track with no fill, 1px `muted-fg` ring, `muted-fg` knob; on — `fg` track, `bg` knob; opacity crossfade | 200ms | `cubic-bezier(.32,.72,0,1)` | with the switch |
| cancel | pill → circle in place, value unchanged | ≈370ms | spring | pointer left before release |
| from code | the knob travels without the press stretch; the same edge bounce at the end | ≈370ms | spring | sync, settings reset: no press |
| interrupt | a new press starts from the current shape and position | — | — | pressed again mid-switch |
| hover | one step to `strong-muted`: off — ring and knob, on — track | 200ms | ease | as F1 |
| reduced motion | no stretch or travel: the knob crossfades from the old edge to the new, the colour crossfades | 150ms | ease-out | prefers-reduced-motion, as F14 |

Shape: `border-radius: 999px`, as in iOS — a circle at rest, a pill when stretched; one property,
width, no jump between shapes. A press stretches the knob by a third. The squeeze on the spring's
overshoot, ≈14.5×16, is the one moment the knob is narrower than its height. A short tap releases before
the press completes: R₀ < 23, a shorter pill, the motion still continuous. The knob is two edges, L and R
from the track's left edge. p is the damped spring ζ 0.6, ω 16 (the shared spring above), in Flutter
`SpringDescription(mass: 1, stiffness: 256, damping: 19.2)`.

### F17 — Bottom navigation

Model: one indicator — two edges and a height. The screen switches at the tap; the animation only shows
where you went. Widths of A and B change together, so the panel does not «breathe»: it changes only by
the difference of the labels. The drop flows toward a fixed target; the layout settles with the opening.

Anatomy (Home → Settings): rest, pill A L 8 R 114 H 40 → circle on icon A, narrowest, +60ms, L 11.7
R 57.1 H 40 → flow, the drop at its longest, +120ms, L 12 R 191 H 32 → circle on icon B, narrowest,
+315ms, L 182 R 223.1 H 39.9 → pill B, spring overshoot, +545ms, L 127.8 R 257.4 H 40.

| element | change | time | curve | trigger |
|---|---|---|---|---|
| label A | opacity 1 → 0 | 0–100ms | ease-out | tap on tab B |
| pill → circle | the indicator closes into a 40×40 circle on icon A; A's label slot empties | 0–150ms | `cubic-bezier(.32,.72,0,1)` | tap on tab B |
| leading edge | from circle A's edge to the same edge of circle B | 60–300ms | `cubic-bezier(.32,.72,0,1)` | 60ms after the tap |
| trailing edge | from circle A's edge to circle B's; lags 60ms — that makes the flow | 120–360ms | `cubic-bezier(.32,.72,0,1)` | 120ms after the tap |
| neck | the drop thins while stretched: H = 40 − 8·min(1, s/40), s the stretch beyond the circle (R − L − 40); 40 at rest, 32 at a 40 stretch, centred | — | — | while the leading edge is ahead |
| layout | A's width from active to 48, B's from 48 to active, at once; while the drop flows the layout stands — only A's label slot frees | 300–600ms | `cubic-bezier(.32,.72,0,1)` | the drop reached B |
| circle → pill | the indicator opens from circle B to tab B's edges and tracks it as it grows and moves: edges = lerp(circle, pill, p) on the live layout; on the overshoot it is briefly wider than the tab, the label stays inside | 300–≈670ms | spring ζ 0.6 · ω 16 | after the flow |
| label B | opacity 0 → 1 | 320–470ms | ease-out | while the pill opens |
| icon colour | under the indicator `bg`, outside `fg`, the boundary exactly at the indicator; the drop inverts a middle tab's icon on the way | — | — | always |
| panel | width = sum of the tabs, centred: both its edges move | — | — | always |
| interrupt | a new tap retargets from the current L / R / H and layout | — | — | tap mid-animation |
| reduced motion | no flow or neck: the old pill fades, the new appears, labels crossfade, widths jump | 150ms | ease-out | prefers-reduced-motion |

Flutter: one AnimationController for the flow, `SpringSimulation(SpringDescription(mass: 1, stiffness:
256, damping: 19.2))` for the opening, ClipRRect for the inverted icons. The extension does the same in
CSS/JS.
