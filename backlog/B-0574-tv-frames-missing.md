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

## Card

Goal: Bring the Android TV design pages in line with four TV behaviours already in the app: add step 4
(TV84, B-0562), outside config and subscription link confirmation (TV85–TV86, B-0517), the running server
name under Connect on TV Home (K32/K33, B-0566), and the long-OK menu's 8 px inset from the row's right
edge (K33/TV51, B-0565).
Out of scope: changing app code or goldens (`lib/`, `test/`); redesigning step 4 or outside link
confirmation on the TV (new frames are marked `proposal B-0574` for the person's review).
Domains: design — `design/cross-platform/cards/{K32-tv-shell,K33-tv-home,K33-tv-home-provider,K33-tv-home-servers,K34-tv-link}*`,
`design/cross-platform/screens/{T-tv-link,T-tv-servers}.jsx`, `design/cross-platform/system/add-shared.jsx`,
`design/cross-platform/flows/flow-T*.js`, `docs/map/design-index.md`, `design/views/index.json`,
`.claude/skills/glitch-design-system/areas/tv.md`.
Contract: existing `AddConfigStepper` (K7), `LinkConfirm` (`add-shared.jsx`), `TvSubscriptionDetails`
blocks (K33), `TvMarquee` (K32) and `TvScreen` (K32).
Design: TV51, TV63–TV65, TV21, TV84–TV86, K32, K33, K34 in `design/Cross-platform app.dc.html`.
Copy: none (quotes existing English copy from `lib/i18n/en.i18n.json`).
Flows: none (design only).
Done when: `python -I tool/design/design_index.py` clean; `python -I tool/design/probe_page.py` clean;
TV84, TV85, TV86 and K32 rendered at 2× in dark and light-neutral via `tool/design/shot.ps1` and
visually verified.
Base: oss at a843f4e6.

## Design drawn and approved, 2026-11-27

Drawn on the Cross-platform design pages, visually verified at 2× in dark and light-neutral, and synced
to `docs/map/design-index.md`, `design/views/index.json` and `.claude/skills/glitch-design-system/areas/tv.md`:
- **K32 / K33 running name under Connect (B-0566):** added the server name under the mascot on TV Home
  (running while the D-pad holds the mascot) to K32's «Длинное имя» rule, K33's hero rule, `TvHeroStatus`
  and K32's specimens (`длинное имя · под маскотом, бег`).
- **K33 / TV51 long-OK menu edge (B-0565):** corrected the outdated «right edge on its buttons» wording to
  «8 from the row's right edge» across K33's rules, JSX comments, `T-tv-servers.jsx`, `flow-T-servers.js`
  and `areas/tv.md`.
- **TV84 (`approved 2026-11-27 B-0574`):** step 4 («Subscription added») in two columns like TV63 — K7's
  summary (`Spellbox VPN` and its four facts) and masked subscription address without show or copy stay
  visible in `lead`; `main` scrolls TV63's Updates, Routing profile and DNS blocks; `Done` stands at the
  band's right end holding the opening focus (as `Send` on TV28).
- **TV85, TV86 (`approved 2026-11-27 B-0574`):** outside `glitchvpn://` subscription and server link
  confirmation adapted for TV — `Add` at the band's right holding focus (after the entry input hold
  clears); `main` shows the masked subscription without show or copy (TV85, matching TV63), or `Server`
  facts without `Connection`'s TLS fingerprint (TV86, general setting only on TV per TV66) as a reading
  stop when taller than the column.

### Findings while drawing TV84–TV86 against the current code

Drawing the frames from the existing code turned up two defects in how the app built step 4 (B-0562) and
outside link confirmation (B-0517) on TV; the person chose the proper TV layout above (2026-11-27), and
code alignment is tracked in B-0591:
1. **Step 4 hid its own summary behind `Done`:** the app put K7's summary, the masked address and TV63's
   blocks in a single `main` column above `Done`, leaving `lead` empty. When `Done` took focus on arrival
   and scrolled into view, the summary and address scrolled off the top, and because no D-pad stop existed
   above `Update`, the remote could never scroll back up to read them. Moving the summary and masked
   address to `lead` (like TV63) and `Done` to the band (like TV28) keeps the summary always visible,
   keeps `Done` one OK away without scrolling, and lets ↓ walk straight into `Updates`, `Routing profile`
   and `DNS`.
2. **Outside link confirmation leaked phone/desktop controls and hid `Server`'s top:** the app reused the
   shared `LinkConfirmBody` without `RemoteControls`, drawing show/copy buttons on a subscription link
   (contradicting TV63: no clipboard on TV, screen visible across the room) and a per-server TLS
   fingerprint select (contradicting TV63/TV66: general setting only on TV). B-0517's walks reached both
   with the D-pad, so they are off the design rather than dead.
   Putting `Add` at the bottom also pushed `Name` and `Address` off the top of the screen on server links.
   Dropping show/copy and TLS fingerprint on TV, moving `Add` to the band, and making `Server` a reading
   stop keeps the confirmation readable from its first line and fully drivable by remote.

## Done

40dd25c9: TV84 (step 4), TV85 and TV86 (an outside subscription or server link's confirmation), the
name running under Connect in K32 and K33, K33's long-OK menu 8 from the row's right edge; the index
and the TV digest follow. The person confirmed the approval of TV84–TV86 (2026-11-27) on 2026-11-30.
The probe reads 444 cards and frames clean. The code that does not yet match is B-0591.
