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
- Every Home says it in the same words, in the place its state stands (#34, approved 2026-12-17). Not running: SS39, SM55,
  TB37, TV167, LM27 and LS13; in advanced the K5 details' state (SP29). Running: the tablet's address is the same link
  and opens the touch drawer (TB38, TB39). On TV it is to read, in code-s strong-muted with no underline (TV168): the
  hero has nothing to press but Connect, and the login is read in Settings › Connection › Proxy (TV43). In Home with
  Play on the phone the address and the timer take the traffic's room, which stays in Info, as on a phone under 340
  (LM28). Connecting, reconnecting and disconnecting keep their words after the mode's. Rejected: a second line for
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

## Another server under a connection that stays up — Switching (#840, approved 2026-12-17)

Chosen by the person on 2026-12-17 from `design/explorations/840-server-switch.html`: the connected look with the new name
(proposal 1); the other two proposals, the old name until the new one answers and only the server button waiting, are
there, playable, marked not taken. It keeps «protected» true on screen while it is true.

- The new server is asked while the old one carries all the traffic: a fraction of a second as a rule, up to 5 s when it is slow
  (the core's check). The person has pressed and is still protected, and Home says both: the name becomes the new server's
  at once, as does the server button or the row; everything that says «protected» stays — the green dog and frame,
  the timer running on in accent-green-fg, the traffic, in advanced the green dot and the session's values.
- The first 0.4 s show nothing more, so an ordinary switch is one change of the name and no flash. Longer, the status word is
  «Switching» in place of «Connected», body-s muted-fg, and the visor's word gives way to the loader. Once shown they stay for at
  least 0.4 s, so an answer at 0.45 s does not flash them either. Under a proxy mode the word follows the mode's, as Connecting does.
- A press on Connect under the loader cancels: the old server stays, its name comes back, and there is no toast, since the
  person did it. The loader in the visor already means that a press stops what is going (B-0610). In the first 0.4 s the visor
  reads DISCONNECT and a press disconnects: the word is the action. What a press does is settled as it goes down, so a press
  begun on the loader never disconnects, even when the answer comes under the finger. A pick of the old server in the list
  cancels too, and a pick of a third one takes the place of the second. To disconnect while it switches: cancel, then disconnect.
- **The time and the traffic start from nothing on each server** (the person, 2026-12-17). While Home reads Switching the old
  server's time and traffic go on, since it still carries them; when the new server has answered they start over, 0s and
  0 B, and count the new server (SM63, SS48: Frankfurt 1 three seconds in). Rejected: they go on across the switch — they
  would count the connection, and the person wants a number that belongs to the server Home names.
- **There is no «does not answer»** (the person, 2026-12-17). A pick is done whether the new server answers or not: the old server
  is not kept for a question. When the new one does not answer within the check, Home reads Reconnecting, as it does today when
  a server stops answering (SS27, SM35, LM24, TV121 and their looks), the new name staying and the yellow dog or comet running; its
  time is K9's own for that state. Rejected: a warning toast with «Switch anyway» over the old server, which kept a connection the
  person had left and asked a question about a server they had already chosen; switching regardless with no state of its own.
- What stays is the engine unable to start with the new server at all (the config it reads is not valid for it): nothing was
  switched, so the old session stays exactly as it was — the old name, the green dog, the running time — and the ordinary
  error toast of a refused connect says why (SM60, SS45): an F8 error toast, a fact with no action, here «The server config is not valid for the
  engine» (`connectFailure.invalidConfig`), as for every refused Connect (K15). Home does not go to its Error: the connection works.
- The screen reader: Connect's label under the loader is «Cancel switching» (Russian «Отменить переключение»), and the pointer's tip is the
  same; the status line, the polite live region, says «Switching to Frankfurt 1». The tray and Android's notification keep
  Connected with the old server until the new one has answered.
- Power Comet (K40, SM61, SS46): the connection is up, so the sign and the contour stay in accent-green-fg and the comet of connecting
  runs over the contour — its lap, its 120° tail, its width — in the same green. Under it the contour is a line of the track's
  width at 45 % of its colour, so the comet, which is the only thing moving, stands out of it as it does out of connecting's
  neutral track; the sign keeps the full colour. Under Reduce motion nothing runs and the closed green contour stands as Connected's
  (SM62, SS47); «Switching» in K9's line and «Cancel switching» to a screen reader tell them apart, as «Reconnecting» tells its
  yellow contour from Connecting's. Play is K42, the lists are K33, advanced is K5.
  Rejected: the contour broken or dashed — a new shape for a state that lasts under a second as a rule; the sign changed to × as
  Play's is — Power Comet's sign is the power button's through connecting too, and a press there cancels as it does there; the
  contour back to the neutral track under the green comet — it takes «protected» off the screen.
- Where it does not apply: the old link is already down (Reconnecting), or the switch needs a new tunnel (another engine, a changed list of
  apps). Then there is a pause, and Connecting is the truth.
- Rejected: Connecting with the yellow dog, as before — it says the protection is gone when it is not. The old server's name
  until the new one answers, with «Switching to Frankfurt 1» in a line under it — the truest, and yet for 5 s the largest words are the server
  the person has just left; the line takes the traffic's place on the phone and needs a line of its own on the desktop. Only
  the server button waiting, with Cancel on it — the lead shows no sign that the press was taken, and Home with Play and advanced
  have no such button. The word and the loader at once, with no 0.4 s — a flash on every ordinary switch. The timer started over
  at the pick — 0s beside Connected reads as a connection that had broken, which is why it starts over only when the new server is up.
- The frames: SM57 and SS43 asked, SM59 with Reduce motion, SM63 and SS48 the new server up, SM60 and SS45 the refused switch,
  SM61 and SS46 Power Comet, SM62 and SS47 Power Comet with Reduce motion, SP30 advanced, LM29 Home with Play, TV172. The tablet
  differs from them in nothing: its lead is the TV's and its rows are K33's.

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
- Disconnecting (a fraction of a second): no look takes a press, and the pointer and the focus change nothing in the visor or the
  outline; the label is Disconnecting, unavailable.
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
