# B-0699: The app points at a row one way, with the focus ring

Domain: app-ui, design
Kind: debt
Weight: cosmetic
Found: 2026-12-09, the B-0186 designer, after the person's q166
Related: B-0186, B-0700

## What happens
The person decided (q166) that opening the settings at a row moves the real focus there, with the focus ring the pages
use for the keyboard and the D-pad, not F19's «found» highlight. B-0186 redrew its frames and flow R's step 4. Still
using «found»: GM6 (flow G step 4, Autostart, built with a golden), K51's rules, the kit's F19 card
(`tool/design/cards/f19.py`), and the code (`autostart_row_found.dart`, `glitch_motion.dart`).

## What should happen
GM6 and its built screen move the focus to the row with the ring; «found» goes from the kit, the pages and the code.
