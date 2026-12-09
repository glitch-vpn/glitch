# B-0618: Home's style and its connect button are settings of their own, and Reduce motion only stills

Domain: design, app-ui, data, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-02, the person
Related: B-0599, B-0605, B-0611, B-0619, B-0620

## What happens

Reduce motion (K40) does two things at once: it stills the GLITCH logo, and it swaps the mascot on Home
for the «Orbit» power button. Home's layout is chosen by two unrelated things: the «Server list on Home»
switch (K42) and the Advanced mode, which on the desktop is also the table. A user cannot have the
mascot on a weak device, the table without the advanced settings, or the advanced settings with another
Home.

## What should happen

The person, 2026-12-02:

- Reduce motion is right to still the logo, and treats the mascot the same way — a still version of the
  mascot, not another button. It stills the logo, the connect button and the rest.
- «Home screen style» (the copywriter checks the words): GlitchVPN — servers and providers in a drawer
  or sheet, the big connect button; Quick access — servers on Home, the connect button in the bottom
  bar (K42); Table — the desktop only.
- «Connect button», available and shown only under the GlitchVPN style: Glitch Dog (the mascot) or Power
  Comet (the Orbit), with seasonal and fun looks to come.
- Advanced is not an interface setting but the usage mode: it opens the advanced way of setting the app
  up. Home's look is the user's choice among the three styles.

The person, the same day, after a discussion: the styles are named Button, List and Table («Кнопка»,
«Список», «Таблица»; the copywriter confirms), and chosen by screen thumbnails; on the TV there is no
style row and the connect button defaults to Power Comet; nothing is released, so nothing migrates. A
look's contract — the connection states, the still mode and the focus state — is laid down for the
seasonal looks to come. Table's right column carries the big connect too (`AdvancedHome`), so the
connect button row shows under Button and Table and hides under List (the person confirmed). The desktop
shows the Info tab in both usage modes, as every other shell does; the window's default size and the empty
Home follow the style, not the mode.

The person, q66–q69, 2026-12-02: the still mascot is approved; the usage mode is a switch, «Advanced
settings»; K43's copy is approved in English and Russian; and the style and the look are chosen in a sheet
on the phone and a drawer on the desktop, opened from a value row, as large settings choices are — not as
tiles inline, which took half the screen. The dog's thumbnail must read in the dark theme too.

The person approved K43 with the choices in a sheet and a drawer (q70, 2026-12-02). The Settings
frames drawn before it (NS1, NM1, LM10, LS3 and the rest) still show the Mode row and the «Server list on
Home» switch behind override props: they follow K43 once the build lands.

## Notes

The first-run stepper (B-0611) asks for Home's look and the usage mode, so it follows this card. K42
rejected «Mascot / List» segments only because Reduce motion showed the Orbit in the mascot's place,
which this card ends. Power Comet's motion is B-0620.

## Card
Goal: Under Reduce motion the mascot stands still in every state, as the logo does. Settings › Interface
chooses Home's style (GlitchVPN, Quick access, Table on the desktop) and, under GlitchVPN, the connect
button (Glitch Dog, Power Comet); the usage mode (Standard / Advanced) only reveals the advanced
settings.
Out of scope: Play's own motion (B-0619); Power Comet's motion (B-0620); what Table under Standard and
Quick access under Advanced change on the screens themselves (the next design round).
Domains: design first, in this card's round: a still mascot per state (idle, connecting, connected,
error, no servers) whose state reads without motion, on every shell where the mascot stands (F4, K9,
K33/TV1–TV6, K36); K40 rewritten — the mode stills and swaps nothing; Settings › Interface (K14) on the
phone, the desktop, the tablet and the TV with Home style, Connect button and Reduce motion, replacing
the «Server list on Home» switch; where the usage mode lives. Then data (the stored choices in place of
`play_home`), app-ui and copy, as cards of their own after the person looks.
Contract: `ConnectLook` (`lib/core/ui/connect_look.dart`) already carries the phase, the focus, hover,
press and `animate`; `connect_look_provider.dart` picks the look by Reduce motion today. The still mode
becomes part of what every look draws, and the look is picked by the setting.
Design: K40, K14, K42, F4, K9, K33; the pages win where they disagree.
Copy: the settings' labels and options; Reduce motion's description («Still logo, power button instead
of the mascot» today) — after the design.
Flows: none yet.
Done when: the frames exist on the pages with ids, K40's and K14's rules say what is now true, and the
design index is regenerated.
Base: oss at 943fd3726

## Done
The children carry it: B-0624 (the stored choices), B-0625 (the Settings rows), B-0626 (Home's layout by
style, Info on both desktop shells), B-0627 (the look chosen and stilled), B-0628 (sheets on touch shells,
inline tiles and a scale select on the desktop, the TV's in-place choice). The batch's golden pass
redrew 223 images across 29 suites (25fad9b8b, 44f15e356); every golden passes on `oss`. Found on the
way: B-0632 (the Inspector overflows the simple window), B-0633 (Chinese tofu in the Language goldens).
B-0630's build (every Home's «Reconnecting») follows as a card of its own.

## Cost
- Design: three designer rounds (still mascot and K43, K43's sheets and dog, K43's three fixes) and one
  for B-0628; copywriter twice; design-system-sync once.
- Build: see each child's card. Golden pass: three domain-devs, Sonnet, 114–194k tokens each, 3–9 min,
  one fixture round on part A.
