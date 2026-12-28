# K4 · bottom-status-bar — rules under the card

## Desktop, simple

- The bar is the full window width: surface fill, no line on top (K2), padding 12 / 16. On the left, 24 apart: the session duration in code
  (JetBrains Mono 14/20) accent-green — only while connected; with no connection the bar starts at the provider's name; the provider's
  name is body strong-muted, subscription-info at full opacity: the text holds 4.5:1, and only the token
  (muted-fg) quiets it.
- subscription-info: a traffic bar 100 × 4 (border track at 70%), the amount and the reset line «resets on: 12.08.2026 22:30» —
  body-s (Fira Sans 12/16), 8 apart, no dividers. Bar groups are 24 apart. An elapsed date is not a word of its own:
  the bar's colour and the amount show it.
- On the right, «Details» body-s with a chevron 12: collapsed — keyboard_arrow_up; open — keyboard_arrow_down and, above the bar, a panel
  of ip v4 / ip v6 with copy (copy 12), Protocol («vless xhttp»: vless accent-blue, xhttp muted-fg, one space),
  Downloaded / Uploaded: labels label-s, values code.
- On the add screens (AS0–AS7) there is no bar: there is no subscription yet, and the body takes its height.

## Mobile — shown when it matters

- To save space, the subscription status is conditional. With under a week left, the traffic reset date's place shows
  «expires in X days». With more than a week — the reset date. With no reset date — the expiry again.
  With unlimited traffic — only the expiry.

## Geo files of the provider

- Approved 2026-12-23, #1012; the heads of Auto and Favourites and the bar under Auto, 2026-12-24. A provider's rules may need geo files that come only after its subscription: a second to a minute, or not at all.
  The person's own rules may wait for one too, and the line speaks for them as well (the person, 2026-12-24): it says what a connect on
  the present choice would lack, one line however many groups wait.
  Until they are here the provider's line says so where its date stands: «Geo files» in strong-muted and, 8 after it,
  «Downloading…» in muted-fg (SM64, SM65, SS49). The date gives way, the traffic stays, the line keeps its height, and
  Connect stays as it is: a press connects without those rules.
- The other Homes say it the same way, at the provider's own line: after the traffic in the open provider's head on Home with
  Play (LM32, LS15), the tablet (TB47) and the TV (TV184), and in the group's header of the table, in the count's place (SP35).
  Each has the provider's Refresh beside it.
- An open head with no provider of its own — Auto, Favourites, My own servers — says it for the provider in use, and leads with
  that provider's name: after the number of servers, 24 on, the name in fg, then the note (LM40, LS20, TB50, TV187). No name leads
  it where a file is for the person's own rules, alone or beside the provider's. Home opens on
  such a head when the choice was made there, and Auto with one provider is the choice of whoever has added one subscription.
  Refresh: under Auto it is Update all, in its place; Favourites and My own servers have no Update, nor has Auto with no
  subscription, so it follows the words, as on Button (LM41, LS21, TB51). The TV has none there (TV188): the note names the
  provider, and its tile on the shelf has Update; for the person's own rules a press on Connect asks for the files.
  Rejected on the TV: an Update beside Ping all only while the files are missing — a stop of the D-pad that comes and goes, and it
  would leave from under the focus.
- While another provider is open the head is that one's and says nothing of these files. On the desktop List the bar at the bottom
  says it then, and while a search has its results in the head's place, and only then: one line at a time. The phone's List, the
  tablet and the TV have no second line, and nothing says it there until the provider's head is open again.
- The line under a provider's name speaks of that provider's files and of those for the person's own rules, never of another
  provider's. While a session is on one provider and the next connect is for
  another, the bar names the first and leaves the note out.
- The desktop's bar under Auto: it stands before the connect too when every server of the pool is of one provider, since the provider is
  known, with its traffic and date and, on Button, the note (SS56). It stands whether files are missing or not, so nothing
  appears and leaves with the note, and nothing appears at the connect. With several providers it stands from the
  moment the core names the node. Rejected: the note alone under the server's button — a second place for the line, which
  it would leave at the connect; a bar only while the note lasts.
- It did not come — «Not downloaded yet» in danger-fg, and Refresh, which on Button stands after the words (SM66, SS50, LM33,
  LS16, SP36, TB48, TV185). Refresh fetches what the line speaks of: where a file is the provider's it updates the subscription too, and the words
  are «Downloading…» at once. The reason stands with the rules in Settings (K16). On the phone the note is one target of 48 with
  the Refresh in it.
- They came — the date comes back, or the number of servers stands alone. A session begun without the rules takes them up by
  itself, once for all that waited (the person, 2026-12-24): Home stays on Connected, or says Switching where it takes longer than
  0.4 s, and nothing is said (SM73, SS55, TB49, TV186). Rules an update of the subscription changed take hold the same way (K16). A
  reconnect that fails is told by the connect failure's toast.
- A remote: the line takes no focus, and the D-pad stays where it is as the line comes, changes and goes. Refresh is the Update
  beside Auto: ↓ from the shelf to Auto, → to Update (TV185); OK leaves the focus on it.
- What Connect tells depends on what the session is, never on what stands on a screen, and is one toast at most. Rules that only
  wait for a download raise none: the line and the rules' rows in Settings (K16) say it. Under Only selected, when a rule that
  sends its sites through the VPN or to a named server is left out for want of its file, the warning «Some traffic bypasses
  the VPN», in a proxy session «Some traffic bypasses the proxy»: the line speaks of files and not of that. It is not raised where the chosen apps go through the VPN whole (Android), for a
  block or direct rule, or for a category the file does not have. The person's own rules are told of as a provider's are.
  «Couldn't prepare the geo databases. Check your settings» is
  for what no download mends, no room for the files among it, and goes before the other. A file that is here and
  cannot be read is fetched again like a missing one. Rejected: a toast wherever no
  line stands — what is told would change with the page that is open.
- Shown only when a rule waits for a file that is not on the device. A newer copy of a file that is here comes silently, so a
  usual refresh shows nothing, and the line changes once in a provider's life.
- Only rules that a connect would take now. The person's own hold on every server, or on the groups they were set to.
  A provider's rules hold on its own servers only (K16), so the line speaks for the
  provider of the chosen server or of the chosen Auto; under Auto across providers, or Favourites' Auto, for the one provider whose
  servers are the whole pool. Where the pool has servers of several no provider's rules apply, and only the person's own are
  spoken for: in the head of Auto, over the server's button on the phone, and in the bar once the core names the node. Not drawn yet,
  so silent: the desktop's Button before that, and with a server of My own servers, which has no bar; the table under such an Auto.
  A provider not in use says nothing either, in its own head or in the table.
- The table needs no other place: every provider has its header there, whatever is chosen.
- A phone's Button with no line under the server — a provider with neither traffic nor a date (SM67), or Auto before the core names
  a node, where the note leads with the provider's name, since the button says «All providers» (SM76): the note stands over the
  server's button, 8 above it, in room that is empty, and nothing moves. Where the status over it leaves less than 32, on a short
  screen or at a large text size, the note is a line of the column, and what is above scrolls (SM78).
- Held back — downloads wait for the VPN: «Not downloaded yet» in muted-fg with Refresh. While the kill switch holds with
  no VPN there is no Refresh, whatever the words: it could only ask to connect first, and Connect fetches the files.
- The words change with a fade of 200 ms; with Reduce motion at once. A screen reader hears each state once.
- Not enough width: the note is longer than the date, and its words are never cut. On Button the bar gets shorter; where it
  would fall under 48 it goes, and the figures stay at the left edge (SM74, 360 wide). Where the figures do not fit beside the
  note either — a phone of 320, a large text size — the note takes a line of its own under the traffic, 4 below, at the left
  edge, and the bar is back; a note longer than that line puts the state under the name, Refresh with it (SM75). In the head of
  List the bar goes first (LM34), then the traffic whole, since the head has one line of facts, then the state goes under the
  name (LM35). Where the note leads with a provider's name, the name takes 80 at most and ends with an ellipsis; the number of
  servers goes first (LM41), then the state goes under the name (LM42, SM78, LM43). The longest is German, on one line at 360 over
  the server's button (SM77).
- Rejected: the note under Connect's status — it reads as the state of the connection, takes the session's traffic away on the
  phone, and the kill switch's line wants the same place. A toast that stays for the wait — it covers the header for up to a
  minute, needs a fourth kind of toast, and after a failure leaves nothing on Home. A bar with megabytes, as in Settings —
  beside the traffic bar it reads as traffic. A loader on the bell — it does not say for whom. Connect waiting for the files — a
  provider whose file never comes would keep the person without the VPN. An ellipsis on a narrow phone — it cuts the one word
  that tells coming from not here.

## Dates and colours

- Reset and expiry dates: DD.MM in this year; MM.YYYY in the next; HH:MM today. The device's
  time zone. The prepositions on / at for the date and the time in en, and their equivalents in the other languages.
- The reset date is warning-fg at 70–100% of traffic used, and muted-fg below 70%.
- Past the date the line keeps its place and says «Expired» in danger-fg, on every Home and from the minute it ended. An empty place there read as a subscription with no end.
- Expiry is muted-fg from two weeks down to a week, warning-fg from a week down to 4 days, danger under 4 days.
- A bar of nearly used traffic is accent-yellow, its figures warning-fg: the fill stays an accent, the text takes
  the warning's text colour.

## Advanced

- The details column's footer is 64: a border on top, padding 16, the title Subscriptions (overline) and a label-s count; with no
  subscriptions — «none yet».
- With subscriptions — rows the full column width, 392, all text body-s: the name up to 80 and yields first (cut with
  an ellipsis), the bar takes the rest, then the amount, a note from 96 at the right edge — no narrower than its word, the word is not
  cut. The ones running low stand first, three rows at most. Top right, «Manage all» with a chevron 12; at the bottom
  «4 more», and «nothing running low» where no subscription is.
- A subscription with no servers has for its line, in the bar's, amount's and note's place, the reason its page gives (K3's
  title) in danger-fg, and stands before those that are well (SP37, SP38, SP41). A list that is only empty is given no such
  line, nor is no internet, which Home says once.
- Where the bar at its least (24), the amount and the note leave the name less than 40 — the interface at 1.5 and the column at its narrowest — the name
  stands on a line of its own over the row's facts, 4 above them: the bar and the amount, the note 24 after them at the right edge, or under
  them where they do not fit one line. Each row decides for itself. Under 40 a cut name no longer tells the provider, and the
  note is never cut: it holds the number the row is read for.

## Advanced: the mode chip (B-0030, #34, approved 2026-12-17)

- The last row of the details column, under the subscriptions footer, across a border line: 40, padding 0 16 — the connection-mode chip
  (K15) and, in proxy mode, 8 further on, the address for apps as an F1 link · code, as under the mascot (K9): it opens the drawer
  K22 with the address and the credentials («127.0.0.1:10808»). The row is always there, with subscriptions and without: the mode is the window's state,
  not the subscription's.
- The address stands there only while the proxy runs: at rest nothing listens on it, and the details above read «Proxy
  not running» (SP29, #34).
- The chip is the K12 chip: 24, radius 8, padding 0 8, label-s, bg fill, a strong-muted ring and text, surface under the pointer; in front,
  lan 12 — the glyph of the mode row in Connection — and at the end ⌄ 12, 4 apart. Open — an fg ring, and ⌄ becomes ⌃.
- The menu is an F18 panel, 4 above the chip, its left edge on the chip (the row is the bottom of the window): VPN, Proxy, System proxy, the current one with a check
  accent-green. The choice applies at once; while connected — a reconnect in the new mode, no dialog: changing mode
  loses nothing. The login, the password and the port live in Connection; the chip has none of them.
- Advanced desktop only: in simple, on the phone and the tablet, the mode is only in settings; the TV has none (K15). Rejected: a chip in the details header
  beside «● Amsterdam 1» — that is the server's state, and the mode belongs to the whole window; a switch on the mascot —
  Home has no switch, by decision; segments instead of a chip — three labels take 280 of 392 for a setting
  that rarely changes.
