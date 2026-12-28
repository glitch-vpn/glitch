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
- Where that leaves the body less than 144 — a small phone, a large text size — the sheet's header scrolls away with the
  body (F6, approved 2026-12-22, #909). The field takes three lines at most and stands under the handle while it has the caret, Paste
  under it; Add is a scroll down, or the keyboard's hide (AM35).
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

- Approved 2026-12-24, #1060: AM37–AM41, AM44, AS28–AS36, AP17, on the TV TV189, TV190. Any answer without a server leads here, an answer
  that came and holds none too: step 4 is reached only with servers.
- What happened (title, fg), and where the app can name it, one fact beside it (body-s, muted-fg). The reasons, their words and steps are K3's
  («A subscription with no servers»), as is the provider's own text under them.
- Two buttons, 12 apart: Later hugs its word, the step takes the rest, so the eye and the D-pad land on it. Try again starts the fetch at step 3;
  Account, Renew and Support open the browser, and the app tries again by itself when the person is back. Where the two do not fit one line, they stand
  one over the other, the step first (AM44).
- Later, ×, Esc, the scrim, a swipe and Back all do the same: close, with the subscription kept and shown on Home with its Delete. No question is
  asked: nothing is lost either way. Rejected: Delete here — a failed network is no reason to throw the link away, and it stood where Try again belongs; Keep —
  its promise «Retried every hour if kept» had to be read to choose; «Delete the subscription?» on a swipe.
- The field stays live with the link in it, with Paste and QR; the line «Config subscription · valid» goes, since «valid» over a failure says the opposite. A
  changed text turns the step back into 2.1–2.3 with Add, and Add replaces this subscription's address: no second one appears. A link from outside, and the TV,
  keep the field masked and disabled.
- A link refused for good: Paste link stands in the step's place and the Paste row goes, since both would paste (AM40).
- In the drawer the words stand 24 under the field, not at its foot: in a window 730 high the two were 400 apart. On the phone they keep the bottom, where the
  loader was.
- The kill switch (Windows) holds the download: this step, never a toast over a closed drawer, and the link stays. Nothing is asked, looked up or
  stored before the press. Approved 2026-12-24, #1059: under the title, body-s muted-fg, the host and «once without the VPN», for an http link «once without
  the VPN or encryption», and one button, Allow, with no icon (AS29, AS31). Allow lets that one download out over step 3's loader; the kill switch stays on.
  A redirect over https and a new address go with the same Allow; one over plain http to a host that was not named asks again, naming it (AS32), with its port where that is not the scheme's own. A download the
  service did not let through (AS33) or that was cut (AS34) says so over Try again, which asks to allow anew; any other end has its own reason above.
  Allow starts a stopped service by itself. One that does not start or does not answer says «The VPN service isn't running», «Restart the
  computer», over Try again, which goes on with what was allowed (AS36). After the first press the subscription is stored, so
  Later is back. With the VPN up or the switch off meanwhile the title stands alone over Try again, an ordinary download. Where it cannot be let
  through (an address in the local network, a core without passes) «Connect or turn off Kill switch» stands under the title, and the button Kill switch closes
  the drawer and opens the switch's row in Settings › Connection, with no question: the next Add opens with the link in its field (AS35). Rejected: Turn off and load, which opened the
  whole computer for one download.
- Proposal #1355: Add itself asks, in the dialog of K3 «The question before an update goes round the kill switch», over the drawer at step 2.2 or 2.3
  (AS37, AS38). Add goes on to step 3, Cancel is back in the drawer with the link in its field, and the step that only asked (AS29, AS31) goes. Try again
  after a download that was not let through or was cut asks in the same dialog.
- On a small phone at a large text size the sheet opens on what happened, the field a scroll up, and the technical reason is left out (AM44).
- Paste with nothing on the clipboard says «No link or config found» only where the field holds no link that may still work.
- On the TV nothing on the step is out of the remote's reach: the line breaks of the provider's words become spaces, so its support address
  and the buttons stay on the screen.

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
- Step 3.1 over a stored subscription closes at once: it stays on Home.
- With no unfinished work the container closes at once.
- The dialog's icon is playlist_remove.

## Edit config (approved 2026-12-09 B-0691)

- A server of one's own (My own servers) has Edit config in its options, after Rename (K11, K12, K36; on the TV K33): both
  change the server, its name and then what it connects to. A subscription's server has none: its next update would
  overwrite the edit.
- It opens this editor filled with what the server holds, titled «Edit config», in the container Share takes from the same
  options: the phone's sheet with no × and ← back to My own servers (SM47), the simple desktop's drawer with ← (SS33), a
  drawer of its own over the advanced table (SP26), the tablet's touch drawer (TB35).
- Under the field: Paste, which puts the clipboard in place of the text, and Save (btn-secondary, check, full width) in Add's
  place. No QR, no Supported formats and no Send to TV: the field already holds a config; the add flow's QR routes what it
  reads and never fills the field.
- Save is off while the text is the server's own; a change turns it on. Save reads the text as Add does and replaces the
  server where it stands: its name, star, place in the list and whatever points at it stay. The container closes with no
  toast — the row shows the new protocol line, and the ping re-measures when the address moved, as Rename has no toast
  either.
- The name stays the user's: the editor does not rename, and a name the text carries (a link's #fragment, a file's name) is
  not taken. Rename is its own option.
- A refused Save keeps the editor open: the ring danger, and under the field one body-s danger-fg line, as the add flow's
  unreadable config — «unsupported format» (the add flow's words), «3 servers found, keep one» (the text holds several),
  «Already in My own servers» (another own server holds that config). The line goes once the text changes; Save stays on.
- The edited server is the one connected: the container closes and the new config takes hold by itself, with no toast (K16; the
  person, 2026-12-24).
- Leaving a changed text not saved (←, ×, Esc, the scrim, a swipe, Back) opens F13 «Discard changes?» — «The server keeps
  its config.», Cancel · Discard (danger), icon edit_note (SM53). After Discard, ← and Back return to the list where there is one,
  and the others close the container (F6, F12; #1287). With the text unchanged they do so at once.
- The TV has no editor: a room sees the screen, so no key stands on it (B-0648, as TV152 confirms a sent config
  without its text), and a D-pad cannot type a config of sixteen lines. Edit config there is a screen under Home that waits
  for the new config from another device, as TV19 does, naming the server (TV162); what arrives is confirmed without its
  text, the name the user's and the address the new one, with Save in focus (TV163); a text that cannot replace the server
  closes that code and opens a new one with a full two minutes, the reason in danger-fg (TV164). Rejected there: K7's editor with the K34 overlay
  (the keys on the room's screen, sixteen lines typed by D-pad).
- Rejected: a form per protocol (a second path, much more to build; card B-0691); the server's name as the title (a long name
  takes the two-line budget, and the action reads less clearly than the words just tapped); a success toast «Server
  updated» (restates the closing editor); a QR beside Paste (the add flow's QR does not fill the field).

## What step 1 cannot take, as proposed

- A link for another app (happ://crypt…): «This link is for Happ only. Ask the provider for a regular subscription link», danger-fg under the field, in
  «crypt links are not supported»'s place (AM42). This line may take two or three lines: nothing is reserved for it anyway.
- A text with one address in it, as a bot's whole message: the field takes the address alone, and it is step 2.2. Two or more: «2 links found, keep one» (AM43), as
  Edit config says it of servers.
- Anything else: «No link or config in this text», in «unsupported format»'s place.
