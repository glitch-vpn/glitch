# K26 · Diagnostics, step 1 — rules under the card

## Provider

- The «Diagnostics» wizard opens «Collect diagnostics» from Settings › About › Support (K20): an F12 drawer on the desktop in both
  modes, a sheet F6 with no × on the phone. The step indicator is the same as Add rule's (K16), three bars.
- The providers are K10 rows in the choice variant, with no ring: 8 apart on the phone, no gap in the drawer; My own servers too:
  one is chosen, and an F3 radio marks the choice, with no fill. The meta is the same one K10 fact. A provider with no servers is not in the list:
  there is nothing to check.
- A provider with more than 50 servers has 50 of them checked: the selected server when it is this provider's, then the
  ones Auto takes. Where the meta is the count, it says so: «4200 servers, 50 to check», body-s muted-fg, not a warning: the run is as it should be. Up to 50 servers — «50 servers», and all are checked.
- The meta stays one fact: a provider with a data limit, or an expiry under a week, keeps that fact and does not say the number
  here; its run says it, «0 of 50 servers» (K27). Rejected: both facts in one line — the most urgent one is what the meta is for.
- Only «Run» starts a run — F1 primary, full width, at the bottom, the footer of the drawer and the sheet; the button is inset 3 on the sides,
  so the aberration stays in the column. While the check-address list is empty, «Run» is off (disabled F1). A run
  never starts by itself.

## Check addresses

- «Check addresses» is a section with no card, 24 under the providers: a row of 32 with an overline and, on the right, a disclosure glyph in a
  slot of 32. Collapsed by default (⌄); open (⌃), it shows the addresses 12 below, 4 apart, and under them an F1 link with an icon,
  «Add address». Desktop: an F2 config field and a ghost icon-btn delete_forever on its first line, always.
- Phone: usually a row is only the field, the full sheet column (358), with its own message row, and no delete. In the
  overline row of the open section, before ⌃ — «Edit», F1 secondary compact 32: the button switches a mode, it does not go anywhere,
  so it is not a link. It opens edit mode, and there each field has, on its first line, a dense ghost icon-btn × (close) 24
  with a glyph of 12 in muted-fg, like a toast's ×, centred in a slot of 32 (the hit target of 48 stays), 8 apart, and for the mode the field
  narrows to 318; the button reads «Done» and closes the mode.
- × removes an address at once, with no dialog: an F8 success toast «Address removed» with Undo, the same as a removed K16 rule, 5
  s. The phone's toast sits above the sheet, 16 under the status row, 358 wide (DM5).
- An address is shown whole (F2, «Width and wrap»): the field wraps it on a token boundary (/ . : ,) and grows by lines of 20,
  and it does not scroll and does not cut. Each field has its own message row, reserved always — so the addresses are 4 apart, and
  they read as 24 apart. An address that cannot be read — a danger ring, and in the message row «Only http and https addresses are
  supported» (url.schemeUnsupported; the budget follows the field's width: on the phone 358 → 56 characters, in edit mode 318 → 52).
- Six addresses by default: the empty pages of Google and Cloudflare (generate_204), Microsoft (connecttest.txt),
  Apple (captive), and the echo of the exit address, IPv4 and IPv6 — the same hosts as the core's. The list is visible and edited, like the geo addresses.
- Each address is requested only through the server being checked, never directly: no check address sees the user's address.

## The connection

- A run does not touch the user's connection: each server is checked through a relay on that server, and the connection
  stays as it is — before, during and after the run.
