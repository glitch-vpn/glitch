# K17 · Geo files — rules under the card

## What it holds

- A file's header: the file name, row-title, on the left, «Refresh» — an F1 ghost icon-btn with reset at the right edge (28 on the desktop, 32 on the
  phone); while the file downloads, an F1 loader (3 bars) stands in the icon's place. A file has no card of its own.
- 8 under the header, the URL — an F2 config field in code 14/20, the full width: the address wraps onto as many lines of 20 as
  it needs (32, 52, 72…), and it is never cut — the field does not need to scroll. There is no message row — its place
  is taken by the status row.
- Desktop — the Geo files row in the group's list, beside Split tunneling (rows of 40 with no gap), and at the end a body value
  in muted-fg and ›. The value is «Downloading…» while either file is coming (#1001), «Not downloaded yet» while either file
  is not downloaded, otherwise «Updated» with the older of the two dates; one line with an ellipsis. A press opens the F12
  drawer «Geo files» (NP8); on the phone — an F19 block row with the
  value on a second line, and a sheet F6 with no × (NM43). In the panel, geoip is 24 above geosite, and each is a header, a field, a status;
  there is no footer: the address is written when the field loses focus, and «Refresh» acts at once.

## Status

- Not downloaded — «Not downloaded yet», body-s muted-fg. Loaded — «Updated 02.08.2026 14:01» and the size «32 MB», code-s,
  on the right.
- Downloading — a bar of 4 (a surface3 track, an accent-green fill), and under it «Downloading…» and «12 MB / 32 MB», code-s,
  on the right. The bar's place is kept in every state, so the status row does not shift when a download starts or
  ends.
- It did not download — the reason from geo.refresh.*, in danger, one line, whoever started the download: the person, a rule
  that needs the file (K16, «A rule that waits for its geo file») or the schedule.

## The built-in address

- No address is set — the user cleared their own group's field, or the provider's profile did not name one: the file is fetched from
  the built-in address. The field is then empty, and the built-in address stands in it as the placeholder — muted-fg, the same code 14/20, wrapping
  on tokens, like a value. A value in fg is an address someone set; the placeholder is the fallback.
- Nothing else marks it: no label, no tag — the placeholder is the mark. The status row and «Refresh» work
  as usual and fetch from the built-in address.
- Typing replaces the placeholder; a cleared field shows the built-in address again. An empty field is not an error: there is no message
  row, and the ring is strong-muted.

## Where

- Geo files is only advanced and the phone; simple does not have it. Whether background fetches wait for Wi-Fi is an app-wide setting,
  not here: on the phone only, in CONNECTION (K15); the desktop fetches in the background on any network.
- The page under the row does not grow and does not shift: settings open in a panel (NP3, NP8).
- There are no cards in cards: the contents stand in the panel's body, as they are.
