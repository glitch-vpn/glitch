# B-0623: The TV's provider head keeps its facts in the name's column

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-12-02, the B-0622 builder, reading `pool_pane_head.dart` and `tv_home.dart`
Related: B-0469, B-0622

## What happens

On the TV, the provider's head on Home holds the traffic, the expiry and the update time in the name's
column, beside the buttons. K33 (`K33-tv-home-provider.jsx`, `TvPaneHead`) runs them under the buttons
across the head's whole width, as the phone now does (B-0622).

## What should happen

The TV's head draws its facts as K33 does; `PoolPaneHead`'s `beside` slot (B-0622) already places them so.

## How to see it

The TV shell's Home with a provider open, at the TV's density; compare with K33. Not yet checked on the
stick.

## Closed
2026-12-03, not a defect: K33's `TvPaneHead` draws Update and Ping only at touch density (`d.touch`); on the TV the head is the name over one line of facts, and the buttons stand in the Auto row below, as `_Pane` in `tv_home.dart` builds it (`PoolPaneHead` with `beside` null) and `tv_home_tv104` shows. The card read the code, not the frame.
