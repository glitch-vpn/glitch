# K42 · Back to top — the rules, for the List and the Table styles
Status: approved 2026-12-27 #1234

## What it is

- A long list has a button that takes it back to its top (the person, 2026-12-27: «for long lists of servers a button up is badly missing»): Home in the List style on
  the phone, the desktop and the tablet, and Home in the Table style (K12). A subscription of hundreds of servers is dozens of screens, and nothing else goes back
  in one press.
- Two ways are drawn. A, the one the person chose (2026-12-27): it floats over the list's foot (LM70, LS30, SP50). B: it stands in the head over the list (LM71, LS31, SP51). They play in
  design/explorations/1234-back-to-top.html.
- A is proposed because it is seen the moment it comes, is under the thumb on a phone, and is one button in one place on every list. Its cost is the middle of one row at the list's
  foot: in the List that is the empty room between the name and the ping, in the Table a line's protocol, until the wheel moves the line.
- What the system had, looked at first: F1's tonal icon-btn, made for a control over content — 32, and its plate, surface2, stands between a row's hover and its selected fill, so it is lost
  on them; it is what B uses in the phone's strip. A tap on the top bar or on the Home tab — nobody is told of it, and the desktop has neither. A tap on the first country in the strip — it goes
  to the first server, not to the head and Auto, and a provider in one country has no strip.

## A · Where it stands and how it looks

- Centred on the list, 16 over what ends it: the bottom bar's pill on the phone (104 from the screen's edge), the panel's foot on the desktop, the bar on the tablet, there 24. On the tablet and the
  desktop it is centred on the servers, not on the page: the countries and the details are beside them.
- The centre, not the right corner: at the right a row has its ★ and ping, on the desktop the ★ and ⋮ that come under the pointer (a floating Play was turned down there for the same reason), and on a narrow phone Play itself
  floats there (LM73, LM75). In the centre nothing on a row is pressed, and Play is never beside it: a slip of the thumb must not disconnect.
- A circle of --control, 40 on the phone and the tablet with 48 to press, 32 on the desktop, in the bar's look, as Play where it floats: bg, a border ring, the pill's shadow. arrow_upward 16, fg.
  Under the pointer surface2 and a divider ring, pressed surface3, the keyboard's focus F1's ring. It does not grow with the text size (LM75).
- The list ends with room for it, so its last row can be read whole: on the phone 152 in place of 120 (on a narrow phone the 192 it has stays), on the desktop 56.

## When it shows, and what it does

- It shows once the list has gone up by more than its own visible height, and goes within that height of the top: 200 ms of opacity, at once under Reduce motion. A list
  that short never has it. In the search's results the same.
- A press takes the list to its very top: the provider's head, the search and Auto on the phone; the first country on the desktop's List; the Auto line in the Table. 300 ms on the shared curve; from more
  than three heights away it starts three heights from the top, so hundreds of rows do not run past. Under Reduce motion at once. A finger or the wheel stops it where it is.
- Nothing is chosen, folded or cleared by it. The mark of the country in view goes to the first one with the list.
- The keyboard reaches it right after the list's own head, before the rows, so it is not behind hundreds of them; once pressed, the focus goes to the list's first line. The name for a screen reader and the
  pointer's tip are «Back to top», a new string («Наверх»), a draft for the copywriter.
- The toasts never meet it: on the phone and the desktop they come at the top. While a sheet, a drawer or a dialog is up it is under the scrim with the page.
- The TV has none: Back from anywhere in the list already goes to its top (K33). The tablet on its side has it as in portrait, over its servers.

## B · In the head

- The phone: a tonal icon-btn 32 at the end of the countries strip, which holds over the list; the tabs fade before it. The desktop's List: a ghost icon-btn left of the provider's ⋮. The Table: a dense icon-btn 24 in the
  column heads' empty cell, over the rows' ★ and ⋮.
- For it: it covers nothing, and it stays where it was found. Against it: on a phone the thumb crosses the screen; a provider in one country has no strip, and a phone on its side holds none,
  so there it would have to float after all; in the Table an arrow up in a row of column heads reads as a sort; three places for one action.
- Rejected without a drawing: the button beside Play in the bar — 360 has no room, and a slip onto Play disconnects.
