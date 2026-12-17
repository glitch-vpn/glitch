# K42 · The Play/Stop button — the rules
Status: approved 2026-12-03 B-0619

## What the button says

- The only control on the Home with Play. The glyph says what a tap will do: play_arrow connects (and retries after an error), stop ends the session. The contour says the state, as Orbit does on K40. The glyph is always the contour's colour: they never disagree (the person, q47: when connected — Stop, a square, not a pause; «work through every state and the look»).
- At rest: a neutral ring of 1 in border (the pill's ring), play in accent-blue-fg — Orbit's idle blue glyph.
- Connecting: a closed contour and stop in warning-mark; a tap cancels the attempt (the person, q53; so do the mascot's Connect and Orbit's — B-0610, K9). Pointer, press and focus are as in the other states (the grid «Connecting and reconnecting take the pointer…»; the person, 2026-12-03, q80, B-0610).
- Connected: a closed contour and stop in accent-green-fg; a tap disconnects.
- Switching to another server under a connection that stays up (K9, #840, approved 2026-12-17): connected's closed contour, and close (×) in accent-green-fg
  once the wait passes 0.4 s; a tap cancels the switch and the old server stays. × rather than stop: the glyph says what a tap will do,
  and here it does not end the session. Rejected: stop left as it is — one glyph for two actions, and the wrong guess costs the connection; the mascot's
  loader in the button — it says that something runs, not what a tap does.
- Disconnecting: a closed contour and play in warning-mark — the glyph already says what comes next; a tap is not taken (a fraction of a second, the core is still closing the tunnel).
- Error: a danger contour with one 56° gap at the top right (the border ring shows in the gap), play in danger-fg; a tap retries to the same server. The gap is the only shape that sets an error apart without colour.
- Reconnecting after the link drops: as connecting — a yellow contour and stop; a tap stops the attempts and disconnects. What sets it apart from connecting is the status line: «Reconnecting» and the session's time in muted-fg (the session goes on, there is no traffic).
- No servers, and before the core's first status: the rest look, at 0.4 (disabled F1), not pressable.

## The look and the sizes

- A circle of 56 — the F5 pill's height — with the pill's shadow: the button is part of the bar and stands over the page, as the pill does.
- A contour of 2 on the circle's edge, over the border ring; at rest there is no contour, only the ring.
- The glyphs: play_arrow 24, shifted 2 to the right — a triangle's centre of mass sits a third of the width from its base, and without the shift it reads left of centre; stop 16 — a square of 24 would weigh twice the triangle, and 16 holds the same area, so the glyph does not swell when play becomes stop.
- The colours are the shades of «the ring and the glyph alone» (K40): warning-mark, accent-green-fg, danger and danger-fg, accent-blue-fg; 3:1 and above on bg and on their own accent-bg in the four themes. No gradients, no glow, no comet.
- Motion (the person, 2026-12-02, B-0619): under Reduce motion nothing in the button moves — a frame is drawn only when the state changes, at once, with no transition; outside the mode there is motion — the glyph morphs between play and stop, and the colour follows it (the section «The glyph's morph»). In no mode is there a pulse, a loader or a spin. The person did not say the earlier «nothing moves in any state or any mode»: that rule was taken from Orbit, where the person set it only for Reduce motion (B-0599, 2026-11-30), and carried onto every mode.
- Pointer (desktop): the contour grows 1 inward, at rest the ring is divider 2. Press (touch and pointer): the contour grows 2, the ring is divider 3. The ground does not change — Orbit's grammar on K40. Keyboard focus: an F1 ring (focus, 2), 2 from the round edge, the same in every state: focus outside, the state inside.
- A new glyph, stop (Material Symbols Rounded, fill 1, cropped to 24 × 24), is added to the design's font; it reaches the app through icons-sync together with the button.

## The screen reader

- The button's label is the action, as the mascot's words: Connect, Disconnect, Retry; while disconnecting — Disconnecting, unavailable. While connecting — Cancel connection («Cancel connection»; the person, 2026-12-03, q81, B-0610 — one label on the three looks of Connect, K9): there is no connection yet, and Disconnect would speak of a session that is not there. While reconnecting — Disconnect («Disconnect»). With no servers and before the status — Connect, unavailable. The pointer's tooltip on the desktop is the same word.
- The state is spoken by the status line at the top of the page — a polite live region: Not connected, Connecting, Connected, Disconnecting, Error, Reconnecting. The button does not repeat it in its own label: otherwise every change would be heard twice.
- The word Reconnecting and the labels are a draft until the copywriter; Connect, Disconnect, Retry, Connecting, Disconnecting are already in lib/i18n.

## The Lens look (the person, q52)

- The contour and the glyph on the state's accent-bg fill — the tone of the mascot's visor lens (F4: rest accent-bg-blue, connecting accent-bg-yellow, connected accent-bg-green, error accent-bg-pink). A green, pink and blue fill read at once, and in peripheral vision, and the mascot, which this Home does not have, stays in it as its lens. The yellow lens in the light themes is nearly white (accent-bg-yellow): there the contour and the glyph hold connecting.
- It does not break K40's flat decisions for Lens: the fill is even, one tone, with no radial glow; the error's gap and the state's colour stay with the contour and the glyph.
- Look A, Orbit (bg inside the contour), was rejected — in K42's rules, «Rejected at approval».

## Rejected

- A yellow pause when connected (the person's sketch, q47): the glyph disagreed with the green contour, and a pause promises a continuation a VPN does not have — the session ends.
- A green play at rest (the sketch): green means connected, and an idle glyph would disagree with the neutral ring.
- A press blocked while connecting, as on the mascot (F4): the stop glyph would promise an action the button does not do, and a connection to a dead server would hold the person until the timeout (the person, q53).
- A look of its own for reconnecting (a gap, a dash): the gapped shape is taken by the error, and a dash is the same edge drawn thinner; the reason is in the status line.
- A full fill of the state (a green circle with a bg glyph, as Spotify's Play): accent-yellow in the light themes is 1.8:1 against bg, and a yellow circle vanishes on white; a bg glyph on green needs a new derived variable.
- An F1 loader or a spin in the button while connecting: under Reduce motion it would have to stand still, and the button would have two faces (K40 rejected the comet).
- A word on the button: the state is in the status at the top, the action is in the glyph.
- Stop at 24: a square filling the glyph's box weighs twice a triangle of 24 and disagrees with the circle.

## The glyph's morph (B-0619, approved by the person 2026-12-03, q83)

- Outside Reduce motion the glyph morphs between play and stop: the triangle and the square as four points (the triangle's apex is two points that coincide), each point travelling in a straight line from one shape to the other. The corners stay round the whole way: the radius from 2 on the triangle to 2.67 on the square (its 4 at 24, drawn at 16). The points are the glyph's outer edge minus the radius, from the circle's centre: a triangle 19.68 × 24 (assets/icons_src/play_arrow.svg at 24) shifted 2 to the right, a square of 16. The painter fills the four points and strokes them with a 2r line and a round join of the same colour — the outer size is the same in every frame, and the triangle does not thin halfway. No package: AnimatedIcons has no play–stop pair, and the glyph is from our own font.
- The time and the curve are the state-change tokens: GlitchMotion.stateDuration, 200 ms, on stateCurve (ease, 0.25, 0.1, 0.25, 1). Orbit puts the comet out and brings in the error's broken contour the same way (K40) — the two looks of Connect change state at one pace. The colour of the glyph, the contour and the lens follows the morph on the same time and curve: the glyph and the contour never disagree on the way either. A closed contour that only changes colour (connecting → connected, connected → reconnecting) takes a mixed colour, not two layers in a crossfade — those would sag halfway.
- The error's gap does not morph; it comes in and goes out by a crossfade (opacity) over the same 200 ms: a gap has no shape to morph from; so does a contour that appears out of rest or leaves into rest. The glyph morphs as usual meanwhile (stop → play on an error, play → stop on Retry).
- The morph's steps in each change are the grid under the card (every 40 ms, Dark and Light Neutral); the live page with the time and curve options is design/explorations/B-0619-play-glyph-morph.html.
- A change in the middle of a morph (a tap during the transition, the core's answer): the new morph runs from where the glyph stands, not from the start — the glyph does not jump. Under Reduce motion, the new state at once.
- Rejected: sharedCurve (0.32, 0.72, 0, 1) — by 80 ms, 92% is done, and a morph over 24 px reads as a jump (a curve for panels, which have a path); 300 ms (a sheet's time) — the glyph lags the tap, and the button feels slow; 150 ms (Reduce motion's crossfade) — there is no time to see the shape on the way; a crossfade of two glyphs instead of a morph — halfway, two translucent glyphs read as a blot; turning the triangle into the square — a spin in the button, which the rules above already rejected; a scale of «collapse and open» — the glyph vanishes for a moment, and it is what says the action.
