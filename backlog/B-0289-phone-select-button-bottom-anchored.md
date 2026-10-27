# B-0289: On the phone the select-server button is anchored from the top, where Figma anchors it to the bottom

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-27, the person; Figma `Glitch` 18:8318 «Mobile Main Disconnected»
Related: B-0254
Milestone: B-0071 (M5)

## What happens

The pages place the phone home's select column at a fixed top (`screens-server-selection.jsx`
`MOBILE_SELECT_TOP = 510`, frame y 610), sized for the variant with the subscription status bar under
the button; the app follows. Without a subscription (a server of the user's own) the bar is not drawn and
the button floats mid-screen.

## What should happen

As Figma's 18:8318: the column (select-server button 66, then the status bar 30 at 8 below when the
selection's provider has a subscription) is anchored to the bottom of the body, 10 above the bottom nav;
without a subscription the button sits at the bottom, with one it rises above the bar. The mascot and K9
centre in the area above the column. The pages are corrected first (SM1 and its states, connected and
disconnected, with and without a subscription), then the app, with goldens for all four.
