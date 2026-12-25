# K40 · Reduce motion: a still wordmark and a still mascot — the rules under the card
Status: approved 2026-12-03 B-0610

## What it is, and when

- Reduce motion is the app's look for a weak device (B-0579): the GLITCH wordmark holds one frame of its own
  glitch, and the mascot on Home stands still (F4 still). The mode only stops — it replaces nothing (the
  person, 2026-12-02, B-0618): «The mode does right by the logo and makes it static, but the mascot should have
  been done the same way, just a static version of it, and the choice of the button's look taken out into a
  setting of its own».
- Nothing else changes: Home's layout, K9, the choice of server, the colours, the focus of every other element
  — the same as without the mode. Which look Connect takes (the mascot, or Power Comet) is its own setting,
  not the mode; with Power Comet the mode still stops the wordmark, and the button is still anyway.
- It is turned on by the Reduce motion row in Settings › Interface (K14), on any shell. Until the person has
  touched it, the mode turns itself on when the device is weak (the Android low-RAM flag, or under 1.5 GiB of
  memory) or the system has animations off (q35); once touched, the person's choice holds. Windows reports
  nothing about memory: there the mode turns itself on only when the system's animations are off.
- It switches at once, with no restart: Home and the header redraw in the new look on the way back to them.
- The wordmark, the mascot and its focus never move, in any state, connecting included; at rest, nothing on
  the screen moves. The other F1 loaders stay as they are in the mode, smooth: nothing jerks, there is simply
  less motion (the person, 2026-11-30).
- History: on 2026-11-30 the person approved the wordmark, the row and the mode (q32, B-0579), back when the
  mode put a power button in the mascot's place; on 2026-12-02 the mode and the button's look were split
  (B-0618), and the still mascot was approved, with a mode that stops and replaces nothing (q66, 2026-12-02).

## The still wordmark

- One frame of the same wordmark that runs in the header (seed 3), caught on the step where the flash of
  slices begins: the slices are shifted, and the blue / green / pink channels have spread by their aberration.
  Not a clean logo_static.svg: even with less motion, this is Glitch.
- The frame is step 2201 (36.69 s): four slices, and one of them reads — the lower edge of the word 2.7 px to
  the left, the upper 1.1 to the right; a channel halo of about 1.4 px, no split and no glitch shift. The
  person picked it on the choice page (2026-11-30) as the most successful, and approved it with the mode (q32).
- Choosing the frame is the page «Still wordmark» (design/logo-stills.html, linked from the start): a grid of
  the 30 first flash frames with the least shift (a slice's shift plus the channel offset) and a slider over
  all 60 000 steps, in the dark theme and in Light Neutral, in the header at 1× and at 3×. Its button «Copy
  the numbers» gives a LOGO_STILL record for any step.
- A step is a count of 16.67 ms steps from seed 3 in glitch-art.js (the frame attribute). The design's PRNG
  (mulberry32) does not match math.Random in Dart, and the app's logo preset cuts slices of a different height
  (16–48 against 30–60 of 400), so that seed and step will not draw this frame in the app. The app draws the
  frame from numbers: a GlitchEffectState with its fields filled in — the slices (y and height as fractions of
  the art's height, the shift in logical px at a height of 16.4, growing with the wordmark as the interface
  scales), the aberration, dance, the glitch shift and the split, from LOGO_STILL in K40-reduce-motion.jsx —
  painted by the same painter as the running wordmark, with no ticker.
- Where it stands: wherever LogoText stands (K1) — the phone's header, the desktop window header in simple and
  in advanced, the head of the lead on TV (K32), the tablet's band (K36). The size and the place are unchanged:
  a height of 16.4 in a box of 40.
- Rejected: the first round's candidates — A (step 2954), B (6837) and C (3831), slices of about ±5 px; the
  person took none of them, and B «cannot be read at all» (2026-11-30); frames with a large halo (steps 639
  and 1669 — the word falls apart in the header, where it stands for good); a clean wordmark with no slices
  (it loses what makes it Glitch, and the wordmark was not the expensive part, B-0578); one «average» frame
  with no slices, step 90, as in the goldens' settle frame (it has no slices, and it reads as a clean wordmark
  with a halo); a wordmark that still runs, only less often (that is still a frame on every vsync, for as long
  as it runs).

## The still mascot

- The same F4 mascot, at the same size and in the same place, the still variant in the kit (F4) and in its
  replica (ConnectBtn still): nothing moves in any state, and the colours are unchanged.
- Idle and error are as ever: nothing moves in them anyway; the visor reads CONNECT and RETRY.
- Connecting — the loader's four bars stand at their full height of 12: its first frame, before the bars have
  begun to shrink. The bars say the state, in place of a word: a yellow dog, a gold frame, and Connecting in
  K9. A press stops the attempt (q80, B-0610, K9); under the pointer and under focus the frame stays gold, the
  aim shows by the focus ring, and there is no word in the visor.
- Connected — one frame of the dog's own glitch: seed 3, step 595 (9.92 s), between the flashes of slices. The
  channels are spread by a halo of about 3 px (aberration −1.37, −0.5; dance 1.05, −1.67; glitch 0.39, 0.14),
  with no slices and no split: the dog is whole, and it stays Glitch. In the dark theme the art is in fg; in
  the light themes an accent-bg-green mask sits under the art, as on the running dog. The app draws the frame
  from the MASCOT_STILL numbers (system/F4-connect-button.jsx), by the same painter as the running dog, with
  no ticker, as with the still wordmark; the shifts are in logical px, and they are the same at any D.
- With no servers, and before the core's first status, the mascot rests at 60% and cannot be pressed (dimmed);
  it did not move without the mode either. On TV, with no servers, the mascot takes no focus (TV6).
- The pointer (desktop): the frame stays in the state's colour, and the caption takes a glitch shadow stopped
  on its first frame (pink, blue, green at 1 px). Rejected: a pointer with no answer (the mascot is the main
  button, and it needs a hover); a frame frozen in some other brand colour (a gold frame on idle reads as
  connecting, and another state's colour is the wrong state).
- Focus on TV is the F4 ring around the visor, in the bg belt, and the same still glitch shadow on the caption,
  as for the pointer: on TV the mascot's focus plays the hover (K32), and in the mode it stands still. No
  colour shift on the frame. From a keyboard on the desktop, only the ring, as without the mode.
- The state can be read with no motion and no reliance on colour: CONNECT in the visor, four bars, DISCONNECT
  or RETRY, and K9 under the mascot.
- Rejected: a frame from a flash of slices (on the mascot preset every flash has 14 slices or more, and a shift
  from ±54 px — the silhouette breaks into noise, and this frame stands on Home for good); frames with a halo
  of 1.5 or less (they read as a plain dog, slightly soft); a halo of 5 or more (the dog spreads into three
  colours); a plain dog with no glitch (in the dark theme the connected dog is the art, and without it both the
  «connected» sign and the Glitch character go); the word CONNECTING in the visor instead of the bars (it
  repeats Connecting in K9, directly under it, and the visor holds an action, which connecting has none of);
  bars frozen as stairs or as a wave (they read as signal strength — a reading the app does not have); a power
  button in place of the mascot (that is how the mode worked until 2026-12-02: it replaced the look, when it
  should only stop).

## Power Comet («Orbit»): the states

- Power Comet is its own look for Connect on Home, not part of the mode (B-0618): a setting will choose it (a
  later round), and its comet outside the mode is in «motion and the cost of a frame» (B-0620, a proposal).
  Below is the button as drawn and approved on 2026-11-30; its frames with the still wordmark stay
  (SS19–SS22, SP14–SP17, SM27–SM30, TV87–TV92, TB20–TB23).
- The person's choice (2026-11-30, q30): an orbit around the bare power_settings_new sign. Flat (B-0599, the
  person, 2026-11-30): one contour and the sign, both in the state's colour, and inside them only bg — no
  comet, no gradient, no glow.
- Idle: a dim contour — a thin neutral track (2, border) down the middle of the contour's band; the sign in
  accent-blue-fg.
- Connecting (and disconnecting, if it is drawn): the contour is closed and yellow, the sign is yellow, both
  warning-mark. While connecting, a press stops the attempt, and the pointer and the press behave as in the
  other states (q80, B-0610, K9); while disconnecting, a press connects once the stop is done. What shows connecting is the
  yellow itself and the word Connecting in K9; there is no F1 loader on the button. This is how it is with
  Reduce motion; outside the mode a comet runs in place of the contour (B-0620).
- Connected: the contour is closed and green — accent-green-fg, and the sign is the same accent-green-fg.
- Error: a danger contour with one break of 32° at the top right (about 1–2 o'clock), the track showing in the
  break; the sign in danger-fg. The break is the only shape that tells an error from connected and from
  connecting without colour.
- The shades follow the token roles for «a ring and a sign on its own», each at 3:1 or better on bg in all four
  themes: yellow is warning-mark (in the dark theme it equals accent-yellow; in the light themes it is darker,
  since accent-yellow there is 1.8:1 and disappears), green is accent-green-fg (accent-green is 2.7:1 in the
  light themes), the pink contour is danger and its sign is danger-fg (the tokens for an error's ring and
  sign; they match in the light themes, and in the dark the sign is one tone lighter). Rejected: warning-fg for
  the yellow (its 4.5:1 is the text threshold, and in the light themes it goes brown; a sign of 72 and the
  contour are fine at 3:1); accent-* for the contour (under 3:1 in the light themes, and a contour of 4 px
  sinks into the bg); the sign in neutral fg against a coloured contour (the state would be read off a thin
  line, and the sign is the main thing on the button); muted-fg and strong-muted while connecting (they read
  as a button that is off).
- The contour is 4 thick on the large button (160) and 3 on the medium (112; on TV, 3.75 dp), about 2.5% of
  the box: thinner than 3, the error's break cannot be read at 112, and the old band of 8 with no gradient and
  no glow is a heavy ring arguing with a sign of 72. Rejected: 2, like the track (the state's colour barely
  shows, and in the light themes the contour looks like idle); 8 and 6, like the comet's band (a flat thick
  ring, a doughnut around the sign).
- No words on the button: K9 under it says the state, and the power sign itself is the action. A screen reader
  speaks the mascot's words: Connect, Connecting, Disconnect, Retry.
- Pointer and press (desktop): the track lightens to divider and grows 1 thicker, and the contour grows 2
  wider inward. No servers, and before the core's first status — 60%, not pressable, like the mascot (dimmed).
- No shadow, no blur and no gradients: the contour and the sign are a flat colour.

## Power Comet: sizes per shell

- Large, a box of 160, contour 4, sign 72, 8 above and below: the phone, desktop simple, and the tablet —
  wherever the mascot is D 217.
- Medium, a box of 112, contour 3, sign 48, an inset of 16: desktop advanced (mascot D 151.9) and TV (mascot
  D 140; on TV at ×1.25 that is 140 dp, and the sign is 60 dp).
- A sign of 72 or 48 sits off the icon scale of 12 / 16 / 24 / 32 — the power button's exception, as the
  mascot has a size of its own: this is the main element of Home, and a sign at a third of the circle read as a
  small icon in an empty circle; 72 and 48 are 45% and 43% of the box. While connecting the sign stays that
  size: there is no loader on the button that would scale in its place.
- K9 under the button: 24 from the box on the phone, in simple and on the tablet, which is 32 from the ring
  (the mascot's is 48 from the dog: a circle has no «bottom» of its own, and a status at 48 came away from the
  button); on TV, 4 from the box and 20 from the ring; in advanced, the K5 detail sits under it. Home's stack
  is shorter than with the mascot, and it stands at the centre of the body: on the phone it already did, and
  in simple it replaces the inset of 82 at the top, or the lower half of the window goes empty.
- Rejected: a box of 144 (on the phone and in simple, Home went empty); a box the size of the mascot (220: an
  empty circle of half the screen); one size on every shell (244 in the TV lead, and 144 in advanced's right
  column, are both tight).

## Power Comet: motion and the cost of a frame

- With Reduce motion the button is still in all four states, connecting included (the person, 2026-11-30,
  B-0599): connecting and reconnecting are a closed yellow contour. The button draws a frame only when the
  state changes — at once, with no transition; in every state, 0 frames a second. There is no loader on the
  button.
- The person, 2026-12-02: «With Reduce motion the orbit should just be yellow, with no comet». There is no
  comet in the mode, in any form: not frozen, not one frame of the circle, not a tail — only the closed yellow
  contour (SM28, SM38, SS20, SS30, SP15, SP25, TV88, TV124, TB21, TB33, and the 160/112 grid on the card).
- Outside the mode, the comet (B-0620, a proposal; the person, 2026-12-02: «the motion completes, as a loading
  bar runs on to 100 %»). While connecting and reconnecting (B-0630: reconnecting takes the connecting look) a
  comet runs along the track instead of the closed contour; the sign is yellow, warning-mark. At idle, when
  connected and on an error, nothing moves: 0 frames a second.
- The comet: a round head, its diameter the contour's thickness (4 at 160, 3 at 112); a tail of 120° behind the
  head, the same warning-mark, opacity falling from 1 at the head to 0 at the tip by t^1.5 (t is the tail's
  fraction from the tip toward the head; the stops 0, 0.125, 0.354, 0.65, 1 at 0, ¼, ½, ¾, 1). It lies on the
  track, where the contour was, over it; the track shows through under the tail.
- A lap is 1600 ms, at an even pace (linear, 225°/s), clockwise. Every entry into connecting starts with the
  head at 12 o'clock; the tail grows out of the head until the head has covered 120° (533 ms), and from there
  it is full length. Laps run on, one after another, until the core reports the outcome.
- Connecting → Connected: the comet runs on to 12 o'clock (back to the start) rather than vanishing. The arc
  left is d = 360° − the head; the time is 300 ms × d / 360 — a whole lap takes no longer than 300 ms, 5.3
  times the usual pace. The curve is cubic-bezier(0.4, 0.075, 0.2, 1): its first slope, 0.1875, is exactly the
  lap's speed (225°/s when the time is proportional to d), so there is no jerk; from there the comet speeds up
  and settles softly onto 12. A tail that has not finished growing keeps growing. At 12 o'clock, Arrival plays
  (the section «Connected: Arrival»). From Connected to rest is 700 ms at most.
- K9 says Connected at once, without waiting for the lap; a screen reader does too. A press during the closing
  lap already disconnects: the state is connected.
- Connecting → Error: the comet does not run on — running on to the start would mean success. It stays where it
  was and fades over 200 ms, ease, while the broken danger contour and the danger-fg sign come in over the same
  200 ms.
- A disconnect in the middle of a lap (Back on TV, Disconnect from the tray, the core giving up with no error,
  a press during the closing lap): the same — the comet fades where it is, over 200 ms, the sign goes blue to
  accent-blue-fg, and the track remains.
- Connected → reconnecting, and error → connecting (Retry): the old contour fades over 200 ms, and the comet
  starts from 12 o'clock. Turn the mode on in the middle of a lap and the comet vanishes at once, replaced by
  the closed yellow contour.
- Switching to another server under a connection that stays up (K9, #840, approved 2026-12-17; SM61, SS46): connected → switching
  keeps the sign in accent-green-fg, narrows the contour to the track's line at 45 % of its green and starts the comet of connecting
  from 12 o'clock in the full green — the comet is the only thing that moves, as in connecting. A successful switch or a confirmed
  return to the previous server restores Orbit at rest without Arrival. A press disconnects. Under Reduce motion the closed green contour stands (SM62, SS47).
- The cost: a frame on every vsync while the comet runs — connecting, reconnecting, switching, and up to 700 ms after the
  outcome; at idle and on an error, 0; when connected, the cost of rest (the section «Connected at rest»). On a
  weak device the mode is on by itself (q35), and there is neither a comet nor an idle there. The button is its
  own repaint boundary (RepaintBoundary), so the comet does not repaint Home.
- The motion tokens: a change of state is GlitchMotion.stateDuration (200 ms) and stateCurve (ease); the lap,
  the closing curve, Arrival and the idle have no token of their own — they are COMET (lapMs 1600, length 120,
  closeMs 300, closeCurve, fadeMs 200), ARRIVAL and CONNECTED_IDLE in K40-reduce-motion.jsx, and the build
  brings them into GlitchMotion. sharedCurve (0.32, 0.72, 0, 1) was not taken: its first slope is a jump in
  speed at the moment of Connected.

## Connected: Arrival (q76)

- The person, 2026-12-02 (q75): «In the animated mode, connected could be made a bit more interesting — propose
  a few variants»; of the five variants for the moment of Connected, Arrival was the one chosen (q76,
  2026-12-02). The others are under «Rejected».
- The comet runs on to 12 in up to 300 ms (the section above); at 12 the green contour and the sign come in
  over 100 ms, ease, the comet fades over the same 100 ms, and one ring of 2 px in the contour's colour travels
  12 px out from the contour (ease-out), fading from 80% to 0 over 400 ms. No blur and no glow: a flat ring.
  From Connected to rest is 700 ms at most (ARRIVAL).
- At 112 it is the same: a ring of 2 px travelling 12 px. K9 says Connected at once; a screen reader does too.

## Connected at rest: «Orbit with a glitch» (q77, proposal B-0620)

- The person, 2026-12-02 (q76): «But I also asked for an interesting idle for the connected state»; of the four
  variants, Orbit was the one chosen, with this added: «I would combine the orbit and the glitch» (q77,
  2026-12-02). The connected dog plays its own glitch the whole time, so a living connected state is the app's
  own. Rest begins where Arrival ended (CONNECTED_IDLE).
- The orbit: the comet that settled at 12 runs on clockwise in accent-green-fg — a lap of 12 s at an even pace,
  a tail of 180° with the same t^1.5 falloff, a round head, 4 px (3 at 112). The contour under it narrows over
  1.2 s, ease, from 4 px down to the track's line — 2 px along the middle of the band — and stays at full
  accent-green-fg. The comet stands out from it by thickness and by its head, not by brightness.
- The glitch: once every 6–9 s (each gap is random inside that range; on the card, 6.5, 8 and 7 s in turn) the
  button plays the brand glitch — 3 steps of 60 ms: slices shifted by 5, 3 and 1 px, and copies in brand-pink
  to the left and brand-blue to the right at 3, 2 and 1 px (GLITCH_STEPS), as on the wordmark and the connected
  dog; then clean again.
- How they meet: the comet is part of the button's face and glitches with the contour and the sign — a slice
  shifts it along with the contour, and the channels double it too. It does not stop: over the 180 ms of a
  glitch it covers 5.4°, and after the glitch it runs on from that same place. Rejected: a comet that stays
  untouched on top of the glitch (it reads as a sticker on the ring, and the glitch as a break in the contour
  alone), and a comet that freezes for the glitch (a stop reads as a hang).
- This is not connecting: the colour is the state's green, not warning-mark; the speed is 30°/s against 225°/s,
  7.5 times slower; under the comet lies a closed green contour, while connecting has only the grey track; a
  tail of 180° is softer than 120°; the sign is green; glitches happen only while connected; and rest does not
  start from a place of its own — it is the same comet that ran on and settled at 12, while K9 under the button
  says Connected, with the timer.
- Contrast: a contour at full accent-green-fg on bg is 15.3:1 in the dark theme, 6.67:1 in Light Neutral,
  6.45:1 in Light Rose, 6.48:1 in Light Cyan; the comet's head matches it. A contour at 40% opacity (the first
  drawing of Orbit) gave 1.9:1 in the light themes and 2.9:1 in the dark; 70% brought it up to 3.36–3.41:1, but
  in the dark the comet on it was nearly lost.
- The cost: the orbit runs continuously, the comet is rasterised once, and a tick is only a rotation of the
  layer (the compositor, no raster); at 30°/s, on 160 that is about 41 px/s — a tick at 30 Hz (every other
  vsync), and at 20 Hz a step of 2 px shows. A glitch is 3 repaints of the face per 6–9 s, and it starts on a
  timer, not a ticker. The button is its own repaint boundary (RepaintBoundary).
- With Reduce motion nothing moves: a plain green contour, no comet and no glitch (as approved). Turn the mode
  on while connected and the comet goes at once, the contour standing at its full thickness.
- Under focus (TV, a keyboard) and under the pointer, rest runs the same: the focus ring outside, the state
  inside.

## Power Comet: focus on TV and from a keyboard

- The F1 ring is the focus token, at a thickness of --focus-width (2; on TV 2.5 dp, K32; from a keyboard on the
  desktop), 2 out from the contour's edge, and round, like the contour itself. It is the same in every state:
  the focus ring outside, the state inside.
- Nothing moves under focus: no colour shift of a frame, and no glitch on a caption, as the mascot has (K32) —
  that is the very work this mode takes away. Rejected: lifting the fill by a step, as a tile does (the button
  has no fill: inside the contour there is only bg, and focus would read as one more state); a scale of 1.05
  (K32 has already rejected it).
- The D-pad starts on the button, as on the mascot; ↓ is the server in force, → is the shelf, ↑ is the
  navigation. With no focus, the button at rest has no ring (TV91, TV92).

## The frames

- Home in Reduce motion with the still mascot (approved 2026-12-02, q66, B-0618): SS23–SS26 (simple),
  SP18–SP21 (advanced), SM31–SM34 (phone), TV114–TV118 (TV, and on TV a further frame with no focus),
  TB26–TB29 (tablet), each in idle, connecting, connected and error.
- Power Comet with the still wordmark (approved 2026-11-30, B-0579): SS19–SS22, SP14–SP17, SM27–SM30,
  TV87–TV92, TB20–TB23.
- The comet outside the mode (proposal B-0620): SM39–SM44 on the phone — a lap just started, a lap under way,
  Connected and the closing lap, Arrival (the contour has come in, the ring is travelling out), Error, and a
  disconnect in the middle of a lap; on the card, a live sample, frames of the lap and of each outcome at 160
  and at 112, and connected at rest — «Orbit with a glitch» as a live sample and as a strip (q77).
  Reconnecting outside the mode (SS29, SP24, SM37, TV123, TB32) draws the comet running.
- The Reduce motion row: NS16 (desktop), NM51 (phone), TV93 (TV, the D-pad on the row). Its description «Still
  logo, power button instead of the mascot» is no longer true — the copywriter will rewrite it together with
  the setting for the button's look.
- The still mascot is an F4 variant in the kit (still) and in the replica: the mascot's states live in F4, and
  the app takes the variant from there. Power Comet is app-only; the extension does not have it.

## Rejected

- Six looks for the button stood side by side on card K41; the person chose Orbit (2026-11-30, q30), and K41
  was removed. Why the others lost is one line each.
- A flat disc with a ring and a disc-shaped sign, power_settings_circle (K40's first pass): the person —
  «cheap», and a wow was wanted; a circle inside a circle is what made it ordinary.
- A prism — a round F1 primary with a chromatic shift: it reads as one more button of the interface, not as
  the main element.
- A slice — a disc caught on a frame of the glitch: next to the still wordmark a second slice argues with it,
  and a disc broken into six on an error reads as a failure of drawing.
- A visor — the mascot's visor with no dog: an empty visor with no dog looks like a mascot left unfinished.
- A CRT — a CRT screen with scan lines: a fine texture of lines shimmers at the stick's 1.33, and in the light
  themes.
- A signal — a power_settings_circle disc inside two rings: the same disc and sign the person rejected on the
  first pass.
- A mode that puts Power Comet in place of the mascot (that is how it was from 2026-11-30 to 2026-12-02): the
  person — the mode should only stop, and the button's look should be chosen apart; someone on a weak device
  wants the mascot, and someone else wants Orbit, animation included.
- An orbit that spins the whole time (a turn of 8 s): smoothly, that is a frame on every vsync while at rest,
  exactly what this mode takes away; in steps of 32 per turn, 4 frames a second at rest, on the stick about
  13% of the time in raster and up to 33 ms of wait on a press. This was rejected for Reduce motion, where the
  button then stood still; outside the mode the person asked for a connected idle (q76), and the variants,
  with what they cost, are in «Connected at rest».
- The moment of Connected, the q75 variants that lost to Arrival (the person, 2026-12-02, q76): Closing — the
  run-on, then a green pass around the contour, two laps in a row, and the second reads as a repeat; Glitch —
  slices of the contour and the sign as it lands, and next to a still sign they read as a drawing fault,
  while the steps argue with q34; Tail into the contour — the tail fills in and closes into a ring, but yellow
  turning green reads as a dirty colour on a thin contour, and a landing with no accent of its own barely
  shows; Fade (the first pass) — the run-on and the contour over 200 ms, and the person asked for something
  more interesting.
- Connected at rest, the q76 variants that lost to «Orbit with a glitch» (the person, 2026-12-02, q77): Echo —
  Arrival's ring once every 5 s; it kept Arrival going, but outside the ring nothing lived between the
  echoes; Breathing — the contour from 4 to 7 to 4 px over 4.8 s, it never settles for a moment and it
  repaints the stroke continuously, and there is little motion in it; Glitch on its own — only 180 ms of life
  per 6–9 s, and between them the button is dead, and a slice through a thin contour with no comet is easier
  to read as a drawing fault; Orbit on its own — the person asked for a glitch added to it, and its contour at
  40% fell under 3:1 in the light themes.
- A connected idle (q76), rejected before it was shown: the contour's brightness flickering (on a thin line it
  reads as a bad contact, not as «all is well»); rotating the whole ring, or its break (rotation is
  connecting's language); several rings at once, like sonar (too loud for a Home that stands for hours); brand
  colours shifting along the contour (a gradient in the ring was rejected, B-0599); breathing by opacity
  instead of by thickness (in the light themes a contour under 70% falls under 3:1).
- A comet that stands still at idle and on an error (Orbit's first drawing): it read as progress stuck halfway.
- A comet in steps, 16 steps of 22.5° over 1.6 s (the first drawing of connecting): the person (2026-11-30,
  q34) — 10 frames a second reads as jerky and cheap.
- An F1 loader in steps, in the mode, steps(4), about 9 frames a second (q31): replaced on 2026-11-30 by a
  smooth one, for the same reason as the comet in steps.
- The comet while connecting — gold, a smooth turn in 1.6 s (q34, approved and replaced the same day): the
  person (2026-11-30, B-0599) said to take the comet out: in the in-between states the button is simply yellow,
  both the sign and the contour. The button then stood only in Reduce motion, where a smooth comet is a frame
  on every vsync; outside the mode the comet came back (B-0620).
- Connected replacing the comet at once (that is how it was before B-0599): the comet flashed for a fraction of
  a second, and a ring took its place — a jerk. Now the lap runs on to the end (B-0620).
- The B-0620 comet: a tail with no fade, a solid arc (it reads as progress, «a third done» — a reading the core
  does not have); a dot of a head wider than the contour, in a belt of bg (the earlier drawing: a second
  element on the button); a tail by t² (only the head stayed bright, and on a contour of 3 px the comet was
  lost); a tail of 180° (half a circle is no longer a comet, it is a ring) and of 90° (at 112 the direction
  reads worse); a lap in steps (rejected in q34); a closing lap on the sharedCurve (a jump in speed at the
  moment of Connected) and one with a fixed time (a short remainder would crawl, a long one would fly); a
  closing lap that fills the contour in behind the head (the tail would have to jump to bind itself to 12
  o'clock; a fill reads as a percentage, which the core does not have); K9 waiting for the end of the lap (up
  to 0.5 s holding a status back for the sake of a flourish, while the tray and the notification already say
  Connected); a comet that runs on to the end on Error too (running on to the start means success) or runs to
  the break and «breaks» there (holding the error for the theatre); a pink comet on an error (a second colour
  of comet).
- Connected as a ring in the four brand colours, a conic gradient blue → green → gold → pink: the person
  (2026-11-30, B-0599) — «a gradient in the ring is LLM-smell»; connected is a plain green contour.
- A glow under the sign — a radial gradient of the state's accent-bg-*, fading out to bg: the person
  (2026-11-30, B-0599) — under the sign, no gradient either, in any state.
- A glass disc, and neon by blur: with no blur of what is behind it, glass is a flat grey circle, and the
  system has no blur — on the stick it is the most expensive thing of all.
