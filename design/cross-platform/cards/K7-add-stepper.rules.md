# K7 · add-config-stepper — rules under the card

## Frame

- A column of 358 × 308 (the phone sheet). Inside, two blocks 12 apart: the top one is a column with a gap of 16, the bottom one takes
  the rest and pins the action button to the bottom.
- The container is from the UI-kit: on the phone a sheet F6 with no ×, on the desktop the same drawer F12 (536) in simple and in advanced.
  In the drawer the stepper stretches to the body, 504.
- An open formats list grows the height; the sheet then scrolls the body.
- The field is F2 config, the buttons are F1 (UI-kit); here only their placement and the state of each step.
- The container's title is title (Tektur 400 16/24): it wraps, it is not cut, up to 2 lines. The budget is the title's width ÷
  the average width of a Tektur 400 16 glyph, rounded down to a multiple of 4; the average is 9.26 px for Cyrillic against 8.10 for Latin (five
  Russian and five English titles, spaces included), counted in Cyrillic, as in UI-kit F6, F12, F13. A drawer (468) — up to 48
  characters a line, up to 2 lines — 96 for the title; a drawer with ← (432) — up to 44 a line, up to 2 lines — 88 for the
  title; the phone sheet (318: with an icon, no ×) — up to 32 a line, up to 2 lines — 64 for the title; a dialog on the
  phone (310) — up to 32 a line, up to 2 lines — 64 for the title; a dialog on the desktop (352) — up to 36 a
  line, up to 2 lines — 72 for the title. Localised titles are written to the budget.

## Steps 1 – 2.3

- The field, then btn-secondary Paste (content_paste), then Supported formats (K6).
- QR (secondary-icon qr_scan) is on the phone only, and Paste stretches up to it. It opens the «Scan QR code» sheet (F20)
  one step deeper, with ← back to the field (AM34): the same camera as the header's QR, and what it reads goes where a
  link from outside goes — a subscription into confirmation (AM10), a TV code into Send to TV; the scanner does not fill the field. QR stays here, and
  not only in the header: Paste and QR are the entry row, and a person holding a QR looks for the camera where they type; Home's
  header is under the sheet's scrim then. On the desktop there is no QR in simple or in advanced: Paste is as wide as its label.
- Step 1, while the field is empty: at the right end of the Supported formats row — an F1 link with an icon, «Send to TV» (send 12): the path
  that sends one's own config to a TV (K38). A link, not a third button beside Paste and QR: Paste and QR bring a config in, and this
  one takes it away, and the button row stays an entry row. With a value in the field there is no link: the person is adding it here.
- Step 1: the field is empty, Add is btn-secondary, full width, disabled. 2.1 — an AmneziaWG config of 16 lines pasted, 2.2 —
  a subscription link; both read — the field's frame stays strong-muted (the frame takes a colour only for a warning and an error),
  and there is no status inside the field. The field is the config editor (F2 config, see «Config editor»): code 14/20 (JetBrains
  Mono) for what is typed — the placeholder and the value; the value wraps on a token boundary (/ . : ,), not mid-word, and the field grows
  by lines of 20: 32, 52, 72 and on, as far as the value needs.
- 2.3 — a link over http: a warning — an accent-yellow frame, and under the field «insecure http link» body-s warning-fg; Add
  stays available.
- An exception to F2: the message row is not reserved — a gap of 4 and a body-s row of 16 appear only with a message
  (the http warning, a read error) and push Paste down. The row is one line and does not wrap: the phone sheet (358) — up to
  56 characters, the drawer (504) — up to 80; localised text is written to the budget.

## Config editor

- The field does not collapse and does not cut the value: it grows with the contents until the container reaches its maximum
  height: the phone sheet — 80% of the screen (675, and 591 left for the stepper's body), the desktop drawer — to the bottom of the window. After that
  the field scrolls inside, vertically only, with a thin thumb: 4 wide, divider, radius full, 4 off the ring. The
  field never scrolls horizontally. Under the pointer it does not collapse in height and does not open.
- Paste, Supported formats and Add stay put: only the field yields. Below three lines the field does not shrink — then
  the container's body scrolls.
- A phone with the keyboard up: the sheet rises above the keyboard and gets shorter, so the field hits its maximum
  sooner and starts to scroll sooner; Paste and Add stay in the sheet, above the keyboard.
- Line numbers — when the value is more than one line: a column on the left, code-s muted-fg, aligned right, as wide as the longest
  number, 12 from the text. A line wrapped by width gets no number: the continuation sits under the text, not under the
  column. One subscription link — no column.
- Highlighting — for WireGuard / AmneziaWG INI, mihomo YAML and xray JSON; a link and unknown text are not highlighted. Sections
  ([Interface], [Peer]; a top-level YAML key with no value — proxies:, rules:) — --syntax-section, keys —
  --syntax-key, = : , and brackets — --syntax-punctuation, strings and values — --syntax-string, numbers, true / false / null —
  --syntax-number, comments — --syntax-comment. The colours are in F2.
- Folding — for highlighted JSON and YAML (INI and plain text do not fold): a chevron 12 muted-fg in the number
  column, 4 from the number, on the line that opens a JSON object or array, or a YAML key with a block or a list
  under it, or a YAML list item with fields under it («- name: glitch-ams» over «type:», «server:»); other lines
  leave the place empty. A folded line ends in a muted «…», and in JSON a closing bracket too («"outbounds": [ … ]»); the hidden
  lines are gone, and the numbers skip them. The detail is in F2.
- Above 2000 lines or 64 KB there is no highlighting: the value is plain text, whole, with no message. The line numbers stay.

## Step 3

- The field, Paste and QR are disabled (40%), and the line Config subscription · valid is 40%. No Supported formats.
- Above the button — Fetching server configs... (title, fg), and 8 under it a btn-secondary in loading: a loader in the label's place,
  the same width.
- A first fetch that fails for a moment — a 5xx (503) or a 429 with Retry-After of a few seconds — retries under the same
  loader for a few seconds; a 429 that asks for minutes or more is not waited out. If it does not come through — step 3.1.
- Arrived from a link outside (AS15, AM17): the field shows the subscription address, hidden after the host («https://spellbox.io/********»),
  as in confirmation; the link itself is never shown.

## Step 3.1

- The top is as on step 3: the field, Paste and QR disabled, the line Config subscription · valid at 40%. Only the bottom changes:
  instead of the loader, a failure and two actions.
- Couldn't fetch the subscription (title, fg); 4 under it — what failed, in a few words, body-s danger, with no
  address: «Server unavailable (503)», «Too many requests (429)», «Timed out», «TLS handshake failed», «Not found (404)»,
  «Rejected by the provider (403)» for other 4xx and «Couldn't be fetched» for the rest; 4 on — «Retried every
  hour if kept» (body, muted-fg).
- 8 on — two btn-secondary of equal width, 12 apart: Delete (delete_forever) on the left, Keep (check) on the right. No danger:
  this is not an F13 confirmation.
- Keep closes the container: the subscription is added, empty, and retries every hour. Delete removes it and closes the
  container. The container's title is Add configuration.
- Closing step 3.1 any other way — ×, Esc, the scrim, a swipe — means not choosing: an F13 dialog opens, «Delete the subscription?»
  (AS16, AM18). Delete in it removes the subscription, Cancel returns to the step.

## Step 4

- The field and the buttons go: the link, code muted-fg, above a border line, shown whole — it wraps on a token boundary (/ . : ,),
  an ordinary subscription link fits in 2 lines; no ellipsis.
- The subscription's name (title), a grid of 2 columns 12 apart: Servers, Traffic limit, Limit resets, Expires — a label-s muted-fg label
  over a title value.
- Done is btn-secondary with check, full width. The container's title is Subscription added on every platform.
- With subscription details (AS10, AM12): 24 under the grid — the same details as from the provider's menu (Details); the address moves into
  them, hidden, and the link row above the name is not drawn. The stepper grows, the container's body scrolls, and Done sits behind
  the details.

## Closing

- Closing the sheet or the drawer (×, Esc, the scrim, a swipe) after useful work that is not finished — the link is checked or
  the servers are in, and Add was not pressed — opens an F13 dialog (UI-kit), «Stop adding?» (AS7, AM7).
- The text: «Nothing will be saved.» The buttons: Cancel (secondary, left) · Stop (danger, right).
- Step 3.1 closes the same way, through a dialog: «Delete the subscription?», «It couldn't be fetched.» The buttons: Cancel · Delete
  (danger) — Delete removes the subscription (AS16, AM18).
- With no unfinished work the container closes at once.
- The dialog's icon is playlist_remove.
