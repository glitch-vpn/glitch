# B-0567: Moving through a subscription of 18 servers on the TV is slow

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

On the stick, arrow navigation through a subscription with 18 servers responds slowly, while Favourites with 3 servers moves quickly. The stick is weak (Mali-450, 1 GB), but the slowdown follows the list's size.

## What should happen

Navigation through a subscription's list keeps up with the remote. The cause is found by profiling on the stick, not guessed.

## How to see it

The stick: Home › the GlitchVPN subscription (18 servers) › hold arrow down; compare with Favourites.

## Measured, 2026-11-25

Profile build on the stick (32-bit, debug key, the person's data kept), the VM timeline over
`adb forward`, key bursts of about 5 a second (`input keyevent`, not a true held key):

| | Favourites (3 servers + Auto) | The subscription (19 servers, 6 countries) |
|---|---|---|
| UI frame on a focus step, median / worst | 48 / 54 ms | 154 / 157 ms |
| widget build in that frame, worst | 25.8 ms | 102.6 ms |
| raster per frame, median / p90 | 49.8 / 50.8 ms | 50.2 / 54.0 ms |

- Every focus step rebuilds the whole list (`_onFocusMoved` calls `setState` in `tv_home.dart`, then
  `_ListArea` builds again): 13 `TvServerRow` with their buttons, slots and menus, 6 `TvCountryHead`,
  6 `_CountryItem` and about 266 `Semantics` for the subscription, against 3 rows and about 77
  `Semantics` for Favourites, though only 3 or 4 rows are visible. The extra rows are most likely each
  country's `SliverFixedExtentList` building its first child, plus the cache extent (inferred).
- Those builds run inside layout (`TvFocusRoom`'s `LayoutBuilder`, `SliverMainAxisGroup`); about 40 ms
  of layout per worst frame is not accounted for by the build.
- At 154 ms a frame against a 50 ms raster, two or three frames back up per key; Favourites keeps up.
- Separately, the stick rasters about 50 ms a frame at idle, about 17 frames a second with nobody
  pressing anything: something redraws the page every frame (B-0575).

Proposal: rows follow the focus hub for their own spots (or a `ValueNotifier` of the focused spot), so a
focus move rebuilds two rows rather than the list; and the list builds no row it does not show. The
scripts are in the session scratchpad's `B-0567\` (`tl.dart`, `burst.sh`, `worst.py`, `selft.py`).

