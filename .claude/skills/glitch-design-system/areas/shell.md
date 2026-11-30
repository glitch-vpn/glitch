# The shell: rail, status and phone home layout

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

**Phone home layout** (SM1, SM2, SM6, SM7, SM9; `design/cross-platform/system/servers-homes.jsx`). The
select column hangs from the bottom of the body, `MOBILE_COLUMN_BOTTOM` = 10 above the navigation's
120 container, and is `MOBILE_COLUMN` 370 wide (390 less 10 on each side): the F5 select-server-btn,
56, 361 wide and centred, and — only when the selected server's provider has a subscription — the K4
status bar `mobile-refill` 8 under it, 370 × 32. With the bar the bar's bottom stands at frame y 714
(bar 682–714, button 618–674); without one (an own server, SM6 and SM7) nothing is reserved for it and
the button's bottom stands at 714 (button 658–714). The mascot and K9 centre in the body above the
column. The K4 status bar is drawn only with a subscription: not for an own server, and not on the
empty home (K3).


Shell cards, from flow S's K-card rules:


- **K2 rail:** 56 wide, full height under the window header, padding 8; `surface`, a `border` line at
  the right, no blur. Advanced has three destinations (home, `mobiledata_arrows` Info, settings), simple
  two (home, settings; simple has no Info screen, a move to simple from Info opens home). On Windows, while the Wi-Fi hotspot's switch is on (K15), one more item, `wifi_tethering`, stands before settings (K37, flow H): three in simple, four in advanced. Items are 40
  squares, radius 8, 8 apart, icon 24; active — a `surface2` fill and the icon `accent-green`, inactive
  — the icon `fg`; no ring. The rail does not expand: no labels, always 56. At the bottom, 8 in, centred, the
  quick-theme-toggler: 40 × 40, a `border` ring, radius 8, icon 24; it shows the theme it switches to
  (`enable-light`: `main-dark-theme` and `light_mode`; `enable-dark`: `main-light-theme` and
  `dark_mode`; those two colours do not depend on the active theme). On the phone the F5 bottom
  navigation stands in a 120 container instead, always three items.
- **K9 status:** desktop simple — under the mascot, centred: the status in body-s `muted-fg`, 8 under
  it the server's name in headline 20/28 `fg`; mobile — «Connected» in body-s `muted-fg`, 8 on the
  timer code-s `accent-green`, 8 under it the name in headline, 8 under that the traffic in code-s
  `strong-muted` (`arrow_downward` 12 and the value, 24, `arrow_upward` 12 and the value). The status
  is `home.status`: Not connected · Connecting · Connected · Error; an error is `danger`. On desktop
  the session duration is in the K4 bar, not under the mascot. In a proxy mode the line leads with the mode's word in `strong-muted`, and while connected the proxy's address (an F1 link · code) takes the place of «Connected»; without a connection one phrase, «Proxy not running» (Flow S, step 12). Without a connection the name line (28)
  and the traffic line (16) stay empty so nothing jumps. Connecting, connected and an error after
  connecting name the selected or connected server as the list does («Amsterdam 1»); the flag and a
  separator after it are gone, the country reads from the flag; the user's place is not written (that
  would need an IP geolocation request outside the tunnel). Under a balancer (Auto) it is the pool,
  «Balancing across 30 servers» (`connectionInfo.live.balancing`), until the core names the node; after
  that, the node's name. One headline line; a long name takes an ellipsis (F7). **Start** (`collecting`):
  after launch, until the core's first status, the line is «Collecting information» in body-s `muted-fg` and
  three dots after it; the name and traffic lines are empty, as without a connection. The dots stand in a
  slot of three dots' width, so the centred line never moves, and come in one by one — none, one, two,
  three — 0.3s a step, a 1.2s cycle (`st-dot1…3`); with reduced motion all three stand still. There is no
  loader on the home: the saved servers set the layout, so the mascot appears in its place and does not
  move; while collecting it is at rest at 60 % and not pressable, with the first status it takes its F4
  state at 100 % (SM9).

**K40 · Reduce motion — the still wordmark and the power button** (`design/cross-platform/cards/K40-reduce-motion.jsx`, rules
`K40-reduce-motion.rules.md`; B-0579). Status: approved by the person 2026-11-30 — the wordmark, the button in its four
states, the Reduce motion row and their frames (q32), and connecting's smooth comet with no loader (q34; SM28, SS20, SP15,
TV88, TB21). The card is app-only, not a variant of F4: the extension has no such mode and F4 stays the
mascot. If the person decides otherwise, the button moves into F4 and its replica.

- **What it is.** Reduce motion is a look of the app for weak devices: the GLITCH wordmark stands on one frame of its glitch,
  and Connect on Home is an «Orbit» power button instead of the mascot. Nothing else changes: layout, K9, the server choice,
  colours and the focus of other elements. It is switched on by the Reduce motion row in Settings › Interface (K14) on any shell.
  Until the person touches the row it is on by itself when the device is weak (Android's low-RAM flag or under 1.5 GiB of
  memory) or the system has animations off (q35); once touched, the person's choice holds. Windows reports no memory verdict,
  so there only the system's animations turn it on by itself. It switches at once,
  without a restart: Home and the header are redrawn in the new look on return to them. At rest nothing on screen moves: not the
  logo, not the button, not the focus. Motion is only in connecting: one comet on the orbit, turning smoothly.
- **The still wordmark.** One frame of the same logo that runs in the header (seed 3), caught on the step where a burst of slices
  starts: the slices shifted, the blue / green / pink channels apart by their aberration. Not the clean `logo_static.svg`: with
  less animation it is still Glitch. The frame is step 2201 (36.69 s): four slices, one prominent — the word's lower edge 2.7 px
  to the left, the upper 1.1 to the right; the channels' halo about 1.4 px, with no split and no glitch offset. The person
  picked it on the picker page (2026-11-30) as the best and approved it with the mode (q32).
  - The picker is `design/logo-stills.html` (linked from the start page, opened through `tool/design/serve.py`): a grid of the
    first 30 bursts with the least shift (slice shift plus channel offset) and a slider over all 60 000 steps, in dark and Light
    Neutral, in the header at 1× and 3×; its «Copy numbers» button gives the `LOGO_STILL` entry for any step.
  - The step counts 16.67 ms steps from seed 3 in `glitch-art.js` (the `frame` attribute). The design's PRNG (mulberry32) is not
    Dart's `math.Random`, and the app's `logo` preset cuts slices of another height (8–24 against 30–60 of 400), so seed and step
    do not reproduce the frame in the app: the app draws it from the numbers — a `GlitchEffectState` with ready fields: the
    slices (y and height as parts of the art's height, the shift in logical px at the height 16.4, growing with the interface scale
    together with the logo), the aberration, dance, glitch offset and split from `LOGO_STILL` — by the same painter as the running
    logo, with no ticker. The app's copy of the numbers: `GlitchWordmark._heldFrame`, `lib/app/shell/glitch_wordmark.dart`.
  - Where it stands: wherever `LogoText` (K1) stands — the phone's header, the desktop window header in simple and advanced, the
    TV lead's head (K32), the tablet's band (K36). Size and place unchanged: height 16.4 in a box of 40.
  - Rejected: the first round's candidates A (step 2954), B (6837) and C (3831), slices ±5 px (the person took none; B «does not
    read at all»); frames with a larger halo (steps 639 and 1669: the word falls apart in the header, where it stands for good);
    a clean logo with no slices (loses Glitch's character, and the logo was not the costly part, B-0578); one «middle» frame with
    no slices, step 90, as the settle frame of the goldens (it reads as a clean logo with a halo); a logo that runs, but less
    often (still a frame per vsync while it runs).
- **Orbit: the states.** The person's choice (2026-11-30, q30): an orbit round the bare `power_settings_new` sign. The orbit's
  shape says the state: empty, a comet, closed, broken. The comet exists only while something happens.
  - **idle:** an empty dim orbit — a thin neutral track (2, `border`) in the middle of the ring band, no comet; the sign
    `accent-blue-fg`, a soft `accent-bg-blue` glow in the centre fading to `bg`.
  - **connecting:** a gold (`brand-gold`) comet on the track, its tail brightening to the head, the head a dot with a `bg` outline;
    it turns smoothly (Motion below). The power sign stays in the centre, still, in `warning-mark`, glow `accent-bg-yellow`;
    pressing is blocked. The indicator of connecting is the comet; the F1 loader is not on the button. The comet in place of the
    loader is the person's note to q32 (2026-11-30: «remove the loader altogether, bring the icon back, and the indicator
    through the comet»), confirmed by the person (q34). Rejected: the F1 loader in the centre together with the comet (two
    motions fight for the eye, and the sign disappears for the connection); the comet and the loader
    both turning (two rasters on the stick instead of one).
  - **the sign's colour in connecting** is `warning-mark`: the yellow for a lone glyph (3:1 or more on `bg`, the surfaces and
    `accent-bg-yellow`), equal to `accent-yellow` in dark. Yellow is the colour of connecting in the state code (F4's visor, the
    comet `brand-gold`), so the sign reads «in progress», not idle (blue) or connected (green). Rejected: `warning-fg` (brown beside
    the gold comet in the light themes; its 4.5:1 is the text threshold, a 72 sign needs 3:1); `accent-yellow` and `brand-gold`
    (1.8:1 on a light `bg`, the sign dissolves in the glow); `muted-fg` and `strong-muted` (read as an inactive or switched-off
    button); `accent-blue-fg` as at rest (only the comet would say connecting, while K9's word «Connecting» is grey); a blinking
    sign (a second motion beside the comet).
  - **connected:** the ring closed in the four brand colours (a conic gradient blue → green → gold → pink); the sign
    `accent-green-fg`, glow `accent-bg-green`.
  - **error:** a closed `danger` ring with one 32° break at the top right (about 1–2 o'clock), the track visible in the break; the
    sign `danger-fg`, glow `accent-bg-pink`.
  - **Why no comet at rest or in error** (the person, 2026-11-30): a standing comet read as progress stuck halfway. The empty,
    closed and broken orbits are three forms that read without colour.
  - **No word on the button:** the state is said by K9 under it, the action by the power sign. A screen reader says the mascot's
    words: Connect, Connecting, Disconnect, Retry.
  - **Pointer and press (desktop):** the track lightens to `divider` and thickens by 1, the ring band widens by 2 inward. No
    servers and before the core's first status: 60 %, not pressable, as the mascot (`dimmed`).
  - **No shadow and no blur:** the glow is a radial gradient, the comet head's outline a solid `bg` (a blur on the stick is a
    raster dearer than the frame).
- **Sizes by shell.**
  - Large: box 160, band 8, gap 8 to the glow, sign 72, margins 8 over and under — phone, desktop simple and tablet, where the
    mascot is D 217.
  - Medium: box 112, band 6, gap 6, sign 48, margins 16 — desktop advanced (mascot D 151.9) and the TV (mascot D 140; on the TV
    ×1.25 gives 140 dp, sign 60 dp). `HomeConnect` picks large where the mascot is 200 or more, medium below.
  - The sign's 72 and 48 are outside the icon scale 12 / 16 / 24 / 32 — the exception of the power button, as the mascot has its
    own size: it is Home's main element, and a sign of a third of the circle read as a small icon in an empty circle; 72 and 48
    are 45 % and 43 % of the box. In connecting the sign is the same size: there is no loader on the button to scale in its place.
  - K9 under the button: 24 from the box on the phone, in simple and on the tablet, that is 32 from the ring (the mascot's is 48
    from the dog: a circle has no «bottom», and the status at 48 came away from the button); on the TV 4 from the box, 20 from the
    ring; in advanced the details of K5 stand under it. The Home's stack is shorter than with the mascot and stands in the body's
    centre: on the phone it already did, in simple instead of the 82 top margin, or the lower half of the window would be empty
    (`servers-homes.jsx`).
  - Rejected: box 144 (Home was empty on the phone and in simple); a box the mascot's size (220: an empty circle across half the
    screen); one size on all shells (in the TV lead 244 and the right column of advanced 144 are tight).
- **Motion and cost of a frame.** The comet is the button's only motion: one continuous turn in 1.6 s, smooth (linear), only in
  connecting (keyframes `power-orbit`; q34). On the stick it runs at what its 33 ms frame allows until B-0578 lands. No second
  motion stands beside it. The other F1 loaders stay as they are, smooth, in the mode too: nothing in Reduce motion jerks, there
  is simply less that moves (the person, 2026-11-30). At rest 0 frames a second: idle, connected and error are still; a change
  of state is at once, with no transition. On the page the comet runs live (SM28, SS20, SP15, TV88, TB21 and the card's
  «connecting» row); the «Glitch: pause» pill stops it. Rejected: the comet in steps, 16 of 22.5° in 1.6 s (the person, q34: ten
  frames a second read jerky and cheap); F1's loader stepped in the mode, `steps(4)`, about 9 frames a second (q31, replaced
  2026-11-30 for the same reason); an orbit that always turns (a turn of 8 s): smooth is a frame per vsync at rest, exactly
  what the mode removes; in 32 steps a turn, 4 frames a second at rest, on the stick about 13 % of the time on rasters and up
  to 33 ms of waiting for a press.
- **Focus on the TV and with a keyboard.** F1's ring, the `focus` token, thickness `--focus-width` (3 on the TV, 3.75 dp; 2 with
  a keyboard on the desktop), 2 from the orbit's edge, round as the orbit. The same in every state: the focus ring outside, the
  state inside. Nothing moves under focus: no border cycle, no label glitch as on the mascot (K32) — that is the very work the
  mode removes. Rejected: a fill raised a step as on a tile (the glow is the state's colour); a 1.05 scale (K32 rejected it). The
  D-pad starts on the button as on the mascot; ↓ — the server in force, → — the shelf, ↑ — the navigation. Without focus the
  button at rest has no ring (TV91, TV92).
- **Frames.** Home in Reduce motion: SS19–SS22 (simple), SP14–SP17 (advanced), SM27–SM30 (phone), TV87–TV92 (TV), TB20–TB23
  (tablet), each at rest, connecting, connected and error; on the TV two more without focus. The Reduce motion row: NS16
  (desktop), NM51 (phone), TV93 (TV, D-pad on the row). Flow S step 24 states it.
- **Replica code on the pages:** `ReduceMotionOn` (what stands inside it draws the look) and `useReduceMotion`, `LogoStill({ height })`
  and `LOGO_STILL`, `PowerBtn({ state, size: large | medium, focus, hover, dimmed })` with `POWER_LOOK` and `POWER_SIZE`,
  `HomeConnect({ state, width, dimmed, focus, focusWidth, focusHover })` — the mascot at D `width`, or in Reduce motion the power
  button of the same shell. `LogoText` (K1) draws `LogoStill` inside `ReduceMotionOn`; `HomeConnect` stands in the three Home
  replicas (`SimpleServerHome`, `AdvancedServerHome`, `MobileServerHome`) and in `TvHero` (K33).
- **Rejected looks of the button** (the rules file gives each one line): six images of the button stood side by side in a card K41;
  the person chose Orbit (2026-11-30, q30) and K41 was deleted. A flat disc with a ring and the disc sign `power_settings_circle`
  (the first round: «cheap», a circle in a circle); Prism (a round F1 primary with a chromatic shift: one more interface button);
  Slice (a disc caught on a glitch frame: a second slice beside the still wordmark); Visor (the mascot's visor without the dog:
  an unfinished mascot); Kinescope (a CRT screen with scan lines: the fine texture ripples on the stick and in light themes);
  Signal (the same disc in two rings); a glass disc and a neon blur (no blur in the system, and on the stick it is dearest).
