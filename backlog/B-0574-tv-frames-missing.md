# B-0574: The pages lack frames for three TV behaviours the app now has

Domain: design
Kind: debt
Weight: cosmetic
Found: 2026-11-25, the domain reviews of the TV fixes and the TV list edges
Related: B-0517, B-0562, B-0566, B-0565

## What happens

- The TV's add flow step 4 (the added subscription's details, B-0562) has no TV frame; the app builds it
  from TV63's blocks.
- The running name under Connect on TV Home (B-0566): K32's long-name rule lists only rows, tiles and
  the open tile's head.
- K33 says the long-OK menu stands «right edge on its buttons» (`kit-tv.jsx:574`, `:721`), but since
  TV73 the buttons no longer end the row; the frame draws the menu 8 from the row's end.
- An outside config or subscription link on the TV (B-0517) opens TV21 on K7's confirmation (AM10, AM16:
  the server with its fingerprint choice, or the subscription with show and copy, then Add), a state the
  TV pages do not draw: TV21 (`screens/T-tv-link.jsx`) is step 2.2 with Supported formats and Add.

## What should happen

The designer draws the TV step 4, adds the name under Connect to K32's rule, and corrects K33's
sentence, so the pages describe what the app does.
