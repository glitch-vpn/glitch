# K34 · Android TV, the device link — the rules under the card: the typing overlay

## The typing overlay (the person's decision, 2026-11-19)

- A text field on TV is typed in an overlay, not in its row: OK on a field row lays a scrim over the screen
  (as under F13) and puts the field, with its caption, above the system keyboard (TvSystemKeyboard, the lower
  half: the system draws it, not the app). So wherever TV takes input: a check address in diagnostics (TV45,
  TV48), one's own DNS server (TV46, TV47), a link or a config while adding (TV20).
- The panel is an F13 card: surface, a border ring, radius 16, padding 24, no shadow. Width 560 (700 dp): an
  address of about 55 characters in code 14 stands on one line. A link or a config (TV20) takes the safe
  area's width, 691 (864 dp), about 70 characters a line — the longest thing typed on TV, and a wider line
  means fewer lines over the keyboard. The title is the field's caption in the title role (the section
  «Check addresses», the screen «DNS server», «Config or subscription link»); 12 under it, the F2 field in
  focus (the fg ring and K32's focus ring, the caret) with its message line. For DNS that line is K19's
  formats.
- The panel sits on the keyboard: its bottom is 16 above the keyboard, and it grows up by the field's lines
  of 20 (a link or a pasted config wraps on its tokens, F2), to the top of the safe area and no further.
  There the field gives way and scrolls inside, like a config editor at its container's limit, with a thin
  thumb, and shows its end — where the caret is (TV20). The line being typed stays just over the keys, and a
  new line does not shift it. It was a panel centred in the upper half: a growing panel would grow both ways,
  and the line with the caret would move on every new line.
- The row under the overlay keeps the saved value until Done or Save: the panel is a draft, not the value.
  No ring on that row under the scrim — one focus on the screen.

## The remote: Done, Back, Cancel and Save

- While the keyboard is up, the D-pad is with it (its keys are the system's). Where the D-pad can reach the
  field (a keyboard with no grid of its own: the Google TV app on the phone, ImeBridge), ← and → move the
  caret by one character; ↑ and ↓ go nowhere. The keyboard's Done writes the value and closes the overlay, as
  before.
- The first Back only hides the keyboard (Android TV's IME takes it) and loses nothing: the panel stays, with
  what was typed; the field rests as filled (a strong-muted ring, no caret); 12 under it, two F13 buttons,
  Cancel (F1 secondary) on the left and Save (F1 primary) on the right, equal width, gap 12 (TV48). Focus is
  on Save: the person typed in order to save, and OK does that at once. The top of the panel stays: the
  buttons take the keyboard's place, and nothing above moves.
- D-pad, keyboard gone: ← → between Cancel and Save; ↑ from the buttons to the field, and OK on the field
  brings the keyboard back (TV45 again; the buttons leave); ↓ from the field to Save. Save writes, as Done
  does. Cancel, and a second Back, close the overlay and write nothing: the saved value stays as it was. A
  link on TV20 is not stored — nothing is written before Add (K7). The Back one uses to hide a keyboard
  erases nothing; cancelling is its own act.
- After it closes, focus is on the row the field belongs to, with K32's ring. Done or Save on Custom applies
  the choice and returns, as any choice on TV39, to the DNS server row in Routing (tunnel up — the TV44
  toast). Done or Save on a link that can be read goes to K7 step 2.2 (TV21).
- Empty and invalid behave the same under Done and under Save. Empty: the placeholder in muted-fg (a link
  has none — the title already names the field), the caret, the message line. Done or Save on an empty check
  address removes the row, as a save in the list does (focus moves to the next row, or to «Add address»); on
  an empty Custom, it clears the saved address, as an empty field on the phone does, and the choice stays
  (the person, 2026-12-01, B-0525); on an empty link, it is Cancel. Invalid: the overlay stays open — a
  danger ring, and the field's message on its line («Only http and https addresses are supported», «Not a DNS
  server address», «This link could not be read»). After Save the keyboard comes back on its own, and the
  panel matches the one after Done (TV47): the next thing to do is correct it. Typing clears the error (F2).
  Rejected: focus left on Save after a refusal (a second OK repeats it); focus on the field with no keyboard
  (an extra OK before any typing).

## Rejected, and TV20

- Rejected: typing in the list row itself, as it was — the keyboard covers half the screen, the row slips
  under it or jumps, and the person cannot see what they type; a local page with a QR, to type from the phone
  — a second listener on the LAN beside the K34 link, in the open, with an authorisation of its own (K34
  already rejects an http page), while the Google TV app on the phone already types into the focused field; a
  field on the scrim, no card — the screen's rows show through, two layers of text; a Done button in the
  panel while the keyboard is up — a second D-pad stop beside the keyboard's own Done, which does the same;
  Back as cancel — typing from a remote costs, and one press of the key used to hide the keyboard would wipe
  it; Back closing the overlay with the text still in it, as it was — there was then no way to cancel.
- Keyboard down, also rejected: the panel centred on the whole screen — the field would drop 135 dp, and the
  eye loses it; Cancel and Save while the keyboard is up as well — the D-pad is on the keyboard and cannot
  reach them, and Done already saves; focus on Cancel — the person did not type in order to cancel.
- TV20 (Type a link) is an overlay over TV18 (the person's decision, 2026-11-19): «Type a link» on TV18 opens
  it, caption «Config or subscription link»; Done goes to TV21; Back is as everywhere — the first hides the
  keyboard, the second returns to TV18 on the row «Type a link». There is no longer a screen that is only a
  field: one level fewer, and typing on TV is the one overlay everywhere.
- A file that could not be read (TV49) used to open TV20 with the paste message. Focus now returns to Import
  from file, and the message is that row's second line, in danger-fg: «This file could not be read» (a draft
  for the copywriter). It stands where the D-pad is, on the way that failed — as a field's message line. The
  next OK on the row, or another way, clears it. Rejected: an F5 warning under the rows — it is yellow, and
  this is an error, and it sits under the list, away from the focused row; a toast leaves on its own while
  the person looks for what went wrong.
