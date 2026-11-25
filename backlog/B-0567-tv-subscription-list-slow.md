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

## Done

A focus step on Home no longer rebuilds the list. Each `TvServerRow` listens to its three focus nodes
and each country item to its node and to the country in view (a notifier of its own), and
`_onFocusMoved` rebuilds the page only when the focus changes place (`_placeOf`: the rows count as one
place, the countries as one). `tv_home_rebuild_test.dart` counts the rebuilt elements of a step in a
19-server, 6-country list: two `TvServerRow`s and no `TvCountryHead` inside a country, and across a border
two rows and the two `TvFocusFrame`s of the country items whose «in view» flips. It also pins the rows
built while walking the list (at most 6 of 19).

Measured on the stick, 2026-11-25, profile build (android-arm, debug key, data kept), the same keys
before and after, one `input keyevent` about every 2 s, the frame with the most UI time around each
key (`an2.py` in the scratchpad's `B-0567\`). The numbers are lower than the table above: the keys
stayed on rows, and the frame is read per key rather than over a burst.

| | Favourites (12 keys) before / after | The subscription (16 keys) before / after |
|---|---|---|
| UI frame on a focus step, median / worst | 24.9 / 29.5 ms, 12.4 / 26.0 ms | 76.7 / 84.4 ms, 12.4 / 20.7 ms |
| widget build in that frame, median / worst | 19.1 / 22.1 ms, 6.7 / 21.4 ms | 68.2 / 73.9 ms, 6.5 / 10.9 ms |
| raster of that frame, median | 50.0 ms, 49.8 ms | 21.5 ms, 50.2 ms |

The worst Favourites frame after is the step between Auto and the first row, a change of place that
still rebuilds the page. Rows the screen does not show are not built in a test at 960x540: walking the
list never holds more than 5 rows, so nothing changed there. The stick showed about 8 rows rebuilt
per step before the fix, which the test did not reproduce; it is most likely rows built while the list
scrolls (inferred).

