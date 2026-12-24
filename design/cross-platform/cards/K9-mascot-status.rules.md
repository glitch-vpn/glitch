# K9 · Status under the mascot — rules under the card
Status: approved 2026-12-03 B-0610

## Desktop simple

- Under the mascot, centred: the status body-s muted-fg, then 8 — the server's name, headline 20/28 fg.
- The status is home.status: Not connected · Connecting · Connected · Switching (a proposal, below) · Reconnecting · Error. An error is the status in danger.
- On the desktop the session's duration lives in the bottom-status-bar (K4); it is not under the mascot.

## Proxy mode (K15, B-0030; approved 2026-12-17, #34)

- There is no mode switch on Home: the mode is a Connection setting (K15). When the mode is not VPN, the status line starts
  with the mode's word — «Proxy» or «System proxy» in strong-muted; connected — in «Connected»'s place, the address given to
  apps, as an F1 link · code (code-s accent-blue, underlined): «Proxy 127.0.0.1:10808». A press opens the
  address and the credentials (K22): on the desktop a drawer F12, on the phone a sheet F6 with no ×. The link's box of 24 sits on a line of 16 with
  4 of overflow above and below — connecting does not grow the line; on the phone the hit target is 48 tall, and invisible.
  Connecting and an error put the state's word after the mode's word; with no connection — one phrase, «Proxy not running» («System
  proxy not running»). Rejected: a «Details» button beside the address — a second element in the status line, when the press wants
  the address itself; a copy icon on the address — it copies only the address, and an app also needs the login and the password.
- Phone: after the address — the session timer in accent-green, and under that the server's name and the traffic, as in VPN. VPN mode adds
  nothing.
- Every Home with the modes says it in the same words, in the place its state stands (#34, approved 2026-12-17). Not running: SS39, SM55,
  TB37, LM27 and LS13; in advanced the K5 details' state (SP29). Running: the tablet's address is the same link
  and opens the touch drawer (TB38, TB39). The TV's Home has none of it: the TV has the VPN alone (K15). In Home with
  Play on the phone the address and the timer take the traffic's room, which stays in Info, as on a phone under 340
  (LM30). While the port is not known the mode's word stands alone (K42). Connecting, reconnecting and disconnecting keep their words after the mode's. Rejected: a second line for
  the address in Home with Play — the head would grow by a line when it connects and push the list.
- The mascot (F4) keeps its CONNECT / DISCONNECT: the visor's word is the action, one in every mode, and its budget in the visor
  is 10 characters of its own cut, in six languages; the mode is a state, and the status line holds it. Rejected: «START PROXY»
  / «STOP PROXY» on the visor — it does not fit in German, and it repeats the status line.

## Mobile

- The status «Connected», body-s muted-fg, and 8 on the timer «23m 58s», code-s accent-green-fg, no mark between them. 8 on —
  the server's name, headline.
- 8 below — the traffic, code-s strong-muted: arrow_downward 12 and «4.2 MB», then 24 — arrow_upward 12 and «429.1 KB»,
  the icon and the value 8 apart.
- With no connection the traffic line of 16 stays empty, so the block does not jump on connect.

## The server's name

- With no connection there is no line: a line of 28 stays empty, and connecting shifts nothing below.
- Connecting, connected, and an error after a connection name the chosen or connected server — its name, as in the list
  («Amsterdam 1»): the flag and the divider after it are gone, and the country is read from the flag. The person's place is not written: that
  would need an IP-geolocation request outside the tunnel.
- Under a balancer (Auto) — the pool, «Balancing across 30 servers» (connectionInfo.live.balancing), until the core names a
  node; then the node's name.
- One headline line; a long name takes an ellipsis (F7).

## Startup

- After the app starts, until the core sends the first status, the status line is «Collecting information», body-s
  muted-fg, with three dots after it; the name and traffic lines are empty, as with no connection. When a status arrives, the line reads
  the state.
- The dots sit in a slot three dots wide, so the centred line does not shift: they appear one at a time — none, one, two, three
  — every 0.3s, a cycle of 1.2s, and again. With Reduce motion the three dots stand still.
- There is no loader on Home: the saved servers set the layout, and they are read from the device first — the mascot appears
  at once in its place and does not move again (SM9). While it collects, the mascot rests at 60% and does not press; with the first
  status — the F4 state at 100%.

## The link is lost — Reconnecting (B-0630, a proposal)

- With no network «Waiting for network» stands in place of this word: «The cause under the state» below.
- While the core counts the link down under a running session (linkLost, B-0615), the status line is «Reconnecting», body-s muted-fg,
  the same word as on Home with Play (K42, LM24). The server's name stays: it is the same session. On the phone the session timer runs
  on in muted-fg, not accent-green-fg, and the traffic line is empty (the 16 stays): the session runs, but nothing passes. On
  desktop simple the K4 bar's timer is muted-fg the same way; in advanced the K5 details are a yellow dot and «Reconnecting», the session's values
  in muted-fg. On TV and the tablet — the same, under Connect in the lead (K33).
- Connect takes the connecting look on every Home: the mascot (F4) — a yellow dog, a brand-gold frame, a loader in the visor; with
  Reduce motion — four bars at full height (F4 still). Power Comet (K40) — a closed outline and a warning-mark glyph;
  when the comet runs while connecting (B-0620), it runs here too, and under Reduce motion it stands. No new F4 variant is
  needed: the K9 word directly under the button is what sets reconnecting apart from connecting.
- A press (OK on TV) disconnects and stops the attempts, like Stop on Home with Play. The screen reader's label is
  Disconnect; the status line announces the state. A press, a hover and the focus are as while connecting (below). Frames SM35–SM38, SS27–SS30, SP22–SP25, TV121–TV124, TB30–TB33: the mascot, the mascot
  still, Power Comet, Power Comet with Reduce motion.
- Why yellow: a lost link is a passing state, the core brings it back itself, usually in seconds (Wi-Fi changing to a mobile
  network, a lift, a tunnel). Home with Play already draws it yellow, and one state looks the same on every Home:
  a person who changed the look sees the same colour.
- Rejected: an error look for the time the link is lost — a pink dog with a danger frame, a broken Power Comet outline. An error is the end of
  an attempt and it waits for Retry, while a reconnect runs itself and a press disconnects: red on every network change would alarm, and
  K42's break is left to the error («a break is the error's mark»). Also rejected, the extension's «offline» look (F4: a pink dog with
  DISCONNECT) — the same error with another action; the extension keeps that look for itself.
- Rejected: the connected look until the core gives up (a green dog and DISCONNECT, only the K9 word changing) — that was the look before
  B-0630, and a walk on phone 93 showed «Connected» with no traffic. DISCONNECT in a yellow visor instead of the loader —
  with no colour it reads as connected, and it is a new F4 combination for one state. A look of its own (a dash, a blink,
  its own word in the visor) — a dash is the same outline, thinner; a blink moves under Reduce motion; the word repeats K9.

## Switching servers while the tunnel stays up

- Home shows the requested name immediately. The tunnel holds new traffic while the engine restarts.
  The dog and frame stay green. Advanced details keep the green dot and the session values.
- For the first 0.4 s the visor still reads DISCONNECT. If the switch takes longer, the visor shows the loader
  and «Switching» replaces «Connected» in body-s muted-fg. The loader and status stay visible for at least
  0.4 s on success (SM57, SS43, SM59 with Reduce motion). Advanced details name the destination (SP30).
- A press disconnects throughout the switch, including while the loader runs. The accessible name is
  «Disconnect». The status announces «Switching to Frankfurt 1». A further pick replaces the pending choice.
- When the engine starts on the chosen server, time and traffic start at zero (SM63, SS48). A silent
  server remains selected. Home shows Reconnecting when the link check fails.
- If the engine cannot start and the previous configuration is restored, Home returns to the previous
  server and keeps its timer and traffic. The error toast identifies the restored server (SM60, SS45).
  An unconfirmed outcome uses `connectFailure.switchUnconfirmed`. If the session ends, Home leaves the
  connected state.
- Power Comet keeps the sign in accent-green-fg. Its green comet runs over the contour at 45% opacity
  (K40, SM61, SS46). Reduce motion shows the closed green contour (SM62, SS47). The status distinguishes
  the switch from Connected. Play keeps the green stop square (K42, LM29). The TV uses the same action (TV172).
- Changing engines can keep the tunnel. A change that requires a new interface shows Connecting.

## Connect while connecting (B-0610)

- The person's decision (2026-12-01, q53): a press on Connect while it connects stops the attempt on every look —
  the mascot, Power Comet, Play (K42) — and OK on TV does the same. The app behaves the same everywhere. Under the card —
  a grid: every look while connecting, at rest, under the pointer (desktop), under a finger (phone), in keyboard focus and in
  D-pad focus (TV), with the K9 status under it; and what the screen reader hears. Approved by the person 2026-12-03 (q80–q82).
- Every look answers the pointer, a press and the focus as it does in its other states: connecting stops being
  the exception. Power Comet: the track lightens to divider and is 1 thicker, the outline 2 wider inward; outside Reduce motion
  the comet keeps running over the light track. Play: the outline is 1 wider under the pointer and 2 under a finger, and the stop glyph already
  says the action. Focus is the F1 ring outside, as in every state.
- The mascot (q80): the loader stays in the visor, and there is no word. Under the pointer, under a finger and in focus — the ordinary F4 hover: the frame
  shifts brand-blue → gold → pink → green; on TV the focus plays the hover (K32), a ring on the visor in focus. With Reduce
  motion the frame stands in gold and the bars are at full height — the aim shows by the focus ring, and under the pointer by the
  pointer itself. A tap stops the attempt. Reconnecting is the same. Connecting reads as a yellow dog, a gold frame and
  the word Connecting in K9, directly under it.
- Disconnecting (a fraction of a second): a press is a Connect that waits for the stop and reads Connecting meanwhile; a
  press more takes it back to Disconnecting. The pointer changes nothing in the visor or the outline, and the focus
  only draws its ring; the label is Connect.
- The screen reader (q81): the label is the action, as in the other states. Connecting — Cancel connection (Russian «Отменить
  подключение»), on all three looks; reconnecting — Disconnect (Russian «Отключить»): the session is running. The pointer's tip on the
  desktop is the same word. The K9 status line announces the state — a polite live region; the label does not repeat it.
  Cancel connection is a new string (the copywriter, in the code); Disconnect is already in lib/i18n.
- On TV (q82): OK on Connect stops the attempt; Back is as always, up a level, and from the mascot — the exit dialog with
  «The VPN stays on.» (K32, TV127).
- Rejected by the person (q80): a word in the mascot's visor under the aim — CANCEL while connecting, DISCONNECT while
  reconnecting — instead of the loader. Rejected for the label: Disconnect while connecting (that was K42 before this round) —
  there is no connection yet, the reader says «Connecting» and then «Disconnect» about a session that is not there; Stop — it is unclear what to
  stop (the app, the service); Cancel with nothing after it — on Home the reader cannot tell what is cancelled. Rejected:
  a press and the pointer locked while connecting — that was the behaviour before B-0610 (rejected for Play in q53: connecting to a
  dead server would hold the person until the timeout).
- The frames: SS31 (the pointer on the mascot), SS32 (the pointer on Power Comet), SM45 and SM46 (a finger on the mascot and on Power Comet), LS12
  and LM26 (Play); on TV — TV3 (the mascot), TV115 (the mascot with Reduce motion), TV88 (Power Comet with it), TV126 (Power
  Comet), TV127 (Back while connecting).
