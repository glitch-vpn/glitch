# The shell: rail, status and phone home layout

Part of the `glitch-design-system` skill; read `../SKILL.md` first. The pages win over this digest.

An optional other Home, Home with Play (K42, flow L, off by default; Settings › Interface), replaces the mascot, K9 and the select column with Play in the bottom bar beside the F5 pill, the status and the chosen server at the top and the server list on the page: `areas/servers.md`, *Home with Play*. The rest of this file describes the Home with the mascot.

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


- **K2 rail:** 56 wide, full height under the window header, padding 8; `surface`, no line,
  no blur. Advanced has three destinations (home, `mobiledata_arrows` Info, settings), simple
  two (home, settings; simple has no Info screen, a move to simple from Info opens home). On Windows, while the Wi-Fi hotspot's switch is on (K15), one more item, `wifi_tethering`, stands before settings (K37, flow H): three in simple, four in advanced. Items are 40
  squares, radius 8, 8 apart, icon 24; active — a `surface2` fill and the icon `accent-green`, inactive
  — the icon `fg`; no ring. The rail does not expand: no labels, always 56. At the bottom, 8 in, centred, the
  quick-theme-toggler: 40 × 40, a `border` ring, radius 8, icon 24; it shows the theme it switches to
  (`enable-light`: `main-dark-theme` and `light_mode`; `enable-dark`: `main-light-theme` and
  `dark_mode`; those two colours do not depend on the active theme). On the phone the F5 bottom
  navigation stands in a 120 container instead, always three items.
- **The shell and the content's panel** (K2's rules; `DesktopBody` in `system/shell-layout.jsx`; #904, the person, 2026-12-22): on the
  desktop the window header, the rail and Standard's status bar are one `surface` with no line between them or towards the content.
  The content is a `bg` panel, its corner rounded at `--round-dialog` 16 where two of them meet: the top left always, the bottom left over
  the status bar. Every screen of both modes stands 16 from the panel's top, left and right (`CONTENT_INSET`); 24 stays between
  a tab strip and the page's first block. Exceptions: the centred Homes, and the advanced Home's details column with its own 16. Scrolling
  content fades into `bg`, 36, over the status bar while there is more below (`OverStatusBar`), and under the header on a page with no
  strip (K37); not at the window's edge in Advanced. A drawer's scrim is cut by the corners, and its line goes on along the
  header and the status bar.
- **Windows retry without a tunnel (K9, K5, proposal SS69, SP42).** With Kill switch off, traffic can pass
  outside the VPN. Replace «Reconnecting» with «VPN is off, connecting» in `warning-fg`. Use body-s above
  the server in simple and title in the details in advanced. A 16 `warning` in `warning-mark` leads by 8,
  taking the place of the dot in advanced. The loader stays. The words fit on one line in English and Russian
  at both frame widths. Where narrower, wrap after the comma with the second line under the first word.
  The tray carries the same words (K49, `settings.md`).
- **K9 status** (with the kill switch holding and no tunnel up, one more line, «Internet blocked by kill switch»: Flow S step 29, SS36, SS37, SP28, SM54; `areas/settings.md`, K15): desktop simple — under the mascot, centred: the status in body-s `muted-fg`, 8 under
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

**K40 · Reduce motion — the still wordmark and the still mascot; Power Comet** (`design/cross-platform/cards/K40-reduce-motion.jsx`,
rules `K40-reduce-motion.rules.md`; B-0579, B-0618). Status: approved 2026-12-02 (q66, B-0618). The mode and the button's look are two
separate things: Reduce motion only stops (the logo and the mascot) and swaps nothing; Power Comet is a look of Connect of its own,
chosen by the Connect button setting (K43, `areas/settings.md`), not by the mode. The still mascot is a variant of F4 (`still`,
`areas/components.md`); Power Comet is app-only, the extension has none.

- **What it is.** Reduce motion is a look of the app for weak devices (B-0579): the GLITCH wordmark stands on one frame of its glitch
  and the mascot on Home stands still (F4 `still`). The mode only stops; it substitutes nothing (the person, 2026-12-02, B-0618: «the
  mode does right with the logo, making it static, but the mascot had to be done the same, just a static version, and the choice of
  the button's visual — moved to a separate setting»). Nothing else changes: layout, K9, the server choice, colours and the focus of
  other elements are as without the mode. Which look Connect takes (the mascot or Power Comet) is its own setting, not the mode's;
  with Power Comet the mode stills the logo the same way, and the button is still anyway. It is switched on by the Reduce motion row
  in Settings › Interface (K14) on any shell. Until the person touches the row it is on by itself when the device is weak (Android's
  low-RAM flag or under 1.5 GiB of memory) or the system has animations off (q35); once touched, the person's choice holds. Windows
  reports no memory verdict, so there only the system's animations turn it on by itself. It switches at once, without a restart: Home
  and the header are redrawn in the new look on return to them. The logo, the mascot and its focus never move in any state, in
  connecting too; at rest nothing on screen moves. The other F1 loaders stay smooth in the mode: nothing jerks, there is simply less
  that moves (the person, 2026-11-30).
- **History.** 2026-11-30 the person approved the wordmark, the row and the mode (q32, B-0579), when the mode set a power button in
  place of the mascot; 2026-12-02 he split the mode from the button's look (B-0618) and approved the still mascot and a mode that
  stops and swaps nothing (q66).
- **The still wordmark.** One frame of the same logo that runs in the header (seed 3), caught on the step where a burst of slices
  starts: the slices shifted, the blue / green / pink channels apart by their aberration. Not the clean `logo_static.svg`: with
  less animation it is still Glitch. The frame is step 2201 (36.69 s): four slices, one prominent — the word's lower edge 2.7 px
  to the left, the upper 1.1 to the right; the channels' halo about 1.4 px, with no split and no glitch offset. The person
  picked it on the picker page (2026-11-30) as the best and approved it with the mode (q32).
  - The picker is `design/logo-stills.html` (linked from the start page, opened through `tool/design/serve.py`): a grid of the
    first 30 bursts with the least shift (slice shift plus channel offset) and a slider over all 60 000 steps, in dark and Light
    Neutral, in the header at 1× and 3×; its «Copy numbers» button gives the `LOGO_STILL` entry for any step.
  - The step counts 16.67 ms steps from seed 3 in `glitch-art.js` (the `frame` attribute). The design's PRNG (mulberry32) is not
    Dart's `math.Random`, and the app's `logo` preset cuts slices of another height (16–48 against 30–60 of 400), so seed and step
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
- **The still mascot.** The same F4 mascot, the same size and place, the `still` variant in the kit (F4) and in its replica
  (`ConnectBtn still`): nothing moves in any state, colours as before.
  - Rest and error as always: nothing moved in them; CONNECT and RETRY in the visor. Connecting: the loader's four bars stand at full
    height 12, its first frame, before they began to shrink. The state is told by the bars instead of a word, the yellow dog with the
    gold frame, and Connecting in K9; a press stops the attempt, the focus ring showing the aim, no word in the visor (q80, K9).
  - Connected: one frame of the dog's own glitch, seed 3, step 595 (9.92 s), between bursts of slices. The channels are a halo of about
    3 px apart (aberration −1.37, −0.5; dance 1.05, −1.67; glitch 0.39, 0.14); no slices and no split: the dog is whole and stays Glitch.
    Dark: the art in `fg`; light: the `accent-bg-green` mask under the art, as the running one. The app draws the frame from the numbers
    of `MASCOT_STILL` (`system/F4-connect-button.jsx`) with the running dog's painter and no ticker, as the still wordmark; the offsets
    are in logical px, the same at any D.
  - No servers and before the core's first status: the mascot at rest at 60 %, not pressable (`dimmed`); it did not move without the
    mode either. On the TV with no servers the mascot has no focus (TV6).
  - Cursor (desktop): the frame stays in the state's colour, the label takes the glitch shadow held on its first frame (pink, blue,
    green at 1 px). Rejected: a cursor with no answer (the mascot is the main button and needs a hover); a frame frozen on another
    brand colour (a gold frame on rest reads as connecting: the colour of another state is the wrong state).
  - Focus on the TV: F1's ring on the visor in the `bg` band and the same still glitch shadow of the label, as the cursor's: on the TV
    the mascot's focus plays hover (K32), in the mode a still one. No border cycle. With a keyboard on the desktop only the ring, as
    without the mode.
  - The state reads without movement and without colour: CONNECT, four bars, DISCONNECT or RETRY in the visor, and K9 under the mascot.
  - Rejected: a frame of a slice burst (the mascot preset's bursts cut 14 slices and more, shifts from ±54 px: the silhouette turns to
    noise, and this frame stands for good); frames with a halo of 1.5 or less (a slightly blurred clean dog) and of 5 or more (the dog
    sprawls into three colours); a clean dog (in the dark theme the connected dog is the art; without it «connected» and Glitch's
    character go); the word CONNECTING in the visor (repeats K9 right under it); bars frozen as a stair or a wave (read as a signal
    level); a power button in place of the mascot (the mode's behaviour until 2026-12-02).
- **Power Comet («Orbit»): the states.** A look of Connect on Home of its own, not part of the mode (B-0618): the Connect button
  setting chooses it (K43), and its own card is to draw the comet's animation. Below, the button as drawn and approved 2026-11-30; its
  frames with the still wordmark remain. The person's choice (2026-11-30, q30): an orbit round the bare `power_settings_new` sign. Flat
  (B-0599, the person, 2026-11-30): one contour and the sign, both in the state's colour, nothing but `bg` inside — no comet, no
  gradient, no glow.
  - **idle:** a dim contour — a thin neutral track (2, `border`) in the middle of the contour's band; the sign `accent-blue-fg`.
  - **connecting** (and disconnecting, where drawn): the contour closed and yellow, the sign yellow, both `warning-mark`;
    a press stops the attempt, the pointer and the press as in the other states (q80, K9); disconnecting takes a press that connects once the stop is done. The yellow and K9's word Connecting say it; the F1 loader is not on the button.
  - **connected:** the contour closed in `accent-green-fg`, the sign `accent-green-fg`.
  - **error:** a `danger` contour with one 32° break at the top right (about 1–2 o'clock), the track visible in the break; the
    sign `danger-fg`. The break is the one form that tells the error from the other states without colour.
  - **Shades** are the tokens' «ring and lone glyph» roles, each 3:1 or more on `bg` in all four themes: `warning-mark` (equal to
    `accent-yellow` in dark, darker in the light themes, where `accent-yellow` is 1.8:1), `accent-green-fg` (`accent-green` is 2.7:1
    in the light themes), the error's ring `danger` and its sign `danger-fg`. Rejected: `warning-fg` for the yellow (4.5:1 is the
    text threshold, brown in the light themes); the `accent-*` for the contour (under 3:1 in the light themes); a neutral `fg` sign
    in a coloured contour (the state would rest on a thin line); `muted-fg` and `strong-muted` in connecting (read as inactive).
  - **The contour's width** is 4 on the large button and 3 on the medium (3.75 dp on the TV), about 2.5 % of the box. Rejected: 2,
    as the track (the state's colour barely shows, and in the light themes it looks idle); 8 and 6, the comet's old band (a flat
    thick ring is a doughnut round the sign).
  - **No word on the button:** the state is said by K9 under it, the action by the power sign. A screen reader says the mascot's
    words: Connect, Connecting, Disconnect, Retry.
  - **Pointer and press (desktop):** the track lightens to `divider` and thickens by 1, the contour widens by 2 inward. No
    servers and before the core's first status: 60 %, not pressable, as the mascot (`dimmed`).
  - **No shadow, no blur and no gradient:** the contour and the sign are solid colours.
  - **Rejected (B-0599, the person, 2026-11-30):** the gold comet turning while connecting (q34) — in the in-between states the
    button is simply yellow, sign and contour; the connected ring in the four brand colours, a conic gradient — «a gradient in the
    ring is LLM-smell»; the radial `accent-bg-*` glow under the sign — no gradient under the sign either, in any state.
- **Sizes by shell.**
  - Large: box 160, contour 4, sign 72, margins 8 over and under — phone, desktop simple and tablet, where the mascot is D 217.
  - Medium: box 112, contour 3, sign 48, margins 16 — desktop advanced (mascot D 151.9) and the TV (mascot D 140; on the TV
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
- **Motion and cost of a frame.** Nothing moves: the button is still in all four states, connecting included (the person,
  2026-11-30, B-0599); it draws a frame only on a change of state, at once, with no transition. The other F1 loaders stay as they
  are, smooth, in the mode too: nothing in Reduce motion jerks, there is simply less that moves (the person, 2026-11-30).
  Rejected: the comet, smooth (above) and in steps, 16 of 22.5° in 1.6 s (the person, q34: ten frames a second read jerky and
  cheap); F1's loader stepped in the mode, `steps(4)`, about 9 frames a second (q31, replaced 2026-11-30 for the same reason); an
  orbit that always turns (a turn of 8 s): smooth is a frame per vsync at rest, exactly what the mode removes; in 32 steps a turn,
  4 frames a second at rest, on the stick about 13 % of the time on rasters and up to 33 ms of waiting for a press.
- **Focus on the TV and with a keyboard.** F1's ring, the `focus` token, thickness `--focus-width` (2: 2.5 dp on the TV, K32; and with
  a keyboard on the desktop), 2 from the contour's edge, not flush as elsewhere on the TV — flush, the ring would read as a thicker contour, round as the contour. The same in every state: the focus ring outside, the
  state inside. Nothing moves under focus: no border cycle, no label glitch as on the mascot (K32) — that is the very work the
  mode removes. Rejected: a fill raised a step as on a tile (the button has no fill, and the focus would read as another state); a 1.05 scale (K32 rejected it). The
  D-pad starts on the button as on the mascot; ↓ — the server in force, → — the shelf, ↑ — the navigation. Without focus the
  button at rest has no ring (TV91, TV92).
- **Connect while it connects (K9, B-0610; approved 2026-12-03, q80–q82).** A tap (OK on the TV) on Connect while it connects stops the attempt, on every look. Each look takes the pointer, the press and the focus as in its other states; the mascot keeps its loader under F4's ordinary hover and focus, no word in the visor. Screen reader: Cancel connection («Отменить подключение») while connecting, Disconnect («Отключить») while reconnecting, on all three looks; the status line says the state. Frames SS31, SS32 (pointer), SM45, SM46 (finger), TV3, TV88, TV115, TV126, TV127; Play LS12, LM26; flow S step 27. Rejected: CANCEL / DISCONNECT in the visor under aim (the person, q80), Disconnect as the connecting label, Stop, a bare Cancel.
- **Frames.** Home in Reduce motion with the still mascot (approved 2026-12-02, q66, B-0618): SS23–SS26 (simple), SP18–SP21
  (advanced), SM31–SM34 (phone), TV114–TV118 (TV, one more without focus), TB26–TB29 (tablet), each at rest, connecting, connected and
  error. Power Comet with the still wordmark (approved 2026-11-30, B-0579): SS19–SS22, SP14–SP17, SM27–SM30, TV87–TV92, TB20–TB23. The
  Reduce motion row: NS16 (desktop), NM51 (phone), TV93 (TV, D-pad on the row); its line «Still logo, power button instead of the
  mascot» is no longer true, and the copywriter rewrites it with the Connect button setting (K14 says the same).
- **Replica code on the pages:** `ReduceMotionOn` (what stands inside it draws the mode: the still wordmark and the still mascot) and
  `useReduceMotion`, `LogoStill({ height })` and `LOGO_STILL`; `ConnectLookOn({ look })` and `useConnectLook` (Power Comet where
  `look="comet"`, the mascot otherwise); `PowerBtn({ state, size: large | medium, focus, hover, dimmed })` with `POWER_LOOK` and
  `POWER_SIZE`; `HomeConnect({ state, width, dimmed, focus, focusWidth, focusHover })` — Power Comet under `ConnectLookOn`, else
  `ConnectBtn` at D `width`, its `still` variant under `ReduceMotionOn`. `LogoText` (K1) draws `LogoStill` inside `ReduceMotionOn`;
  `HomeConnect` stands in the three Home replicas (`SimpleServerHome`, `AdvancedServerHome`, `MobileServerHome`) and in `TvHero` (K33).
- **Rejected: a mode that sets Power Comet instead of the mascot** (how it worked from 2026-11-30 to 2026-12-02): the mode must only
  stop, and the look is chosen apart — a weak device's user wants the mascot, and someone wants Power Comet with animation.
- **Rejected looks of the button** (the rules file gives each one line): six images of the button stood side by side in a card K41;
  the person chose Orbit (2026-11-30, q30) and K41 was deleted. A flat disc with a ring and the disc sign `power_settings_circle`
  (the first round: «cheap», a circle in a circle); Prism (a round F1 primary with a chromatic shift: one more interface button);
  Slice (a disc caught on a glitch frame: a second slice beside the still wordmark); Visor (the mascot's visor without the dog:
  an unfinished mascot); Kinescope (a CRT screen with scan lines: the fine texture ripples on the stick and in light themes);
  Signal (the same disc in two rings); a glass disc and a neon blur (no blur in the system, and on the stick it is dearest).

## Opening saved data (K3, proposal #61, lost-key)

Before Home, a keychain that did not answer has Try again alone (OM27, OS5). Only a known missing or
unusable key gives Start over (OM28, OS6). Show the Windows password hint only where recovery is possible.
F13 names the local loss and focuses Cancel (OM29, OS7). Only Delete data clears the store for first run.
