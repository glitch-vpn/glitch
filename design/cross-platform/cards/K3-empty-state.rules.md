# K3 · Empty state — rules under the card

## Text

- The title «No servers» is headline (Tektur 20/28); 12 under it, a body explanation (Fira Sans 14/20) up to 300 wide,
  lines balanced (text-wrap: balance); both centred, strong-muted.

## Actions

- One button — btn-primary F1 (UI-kit) «Add configuration», no icon. Import Config stays hidden.
- Mobile: the button fills the 300 column.
- From the text to the button: 24 on simple and mobile, 16 on advanced.

## On the screens

- Above the text — connect-btn F4 (UI-kit) at disconnected, opacity 0.6: there is nothing to connect.
- The button is the UI-kit's, with no fill of its own. Older Figma frames filled it surface2; the system's value is the one.
- While a drawer is open on simple, the body does not narrow: it shifts left with the drawer by SIMPLE_SLIDE — enough that
  the content centres in the visible part under the scrim, and no closer than 16 to the body's edge. What does not fit sits under
  the panel; nothing in the body reflows.

## A subscription with no servers (approved 2026-12-24, #1060)

- Stands wherever «No servers» would, once a subscription is in: what a person has added is never answered with «Add your VPN subscription». What
  happened (headline, fg), where the app can name it one more fact under it (body, strong-muted), and one btn-primary, the step that works from there.
- The words are facts, not advice; what to do is the button. A frame drawn with other words follows these.
- The reasons and their steps, in this order of precedence. The kill switch holds the download — the next section. No
  network — «No internet», Update. The address does not answer: no name, a refused or timed-out connection, a failed handshake — «Address unreachable»,
  under it «spellbox.io, timed out», Update. 5xx, 408 or 429 — «Server unavailable (503)», Update. The device limit — «Device limit reached», Account.
  402, or an expiry in the past — «Subscription expired», Renew. The traffic is spent — «Traffic used up», under it «Resets 12.08» where the provider
  named the day, Renew. Any other 4xx — «Rejected by the provider (403)», «Not found (404)», Paste link. An answer with servers none of which the app
  reads — «Unsupported server format», Support. An answer with nothing in it — «No servers», Support.
- With no reason known — the last server was deleted by hand, or the app has not tried since it opened — «No servers», Update.
  «Fetching server configs…» stands only while something is fetched.
- Account, Renew and Support open the addresses the provider gave (profile-web-page-url, support-url). With neither known the step is Update. After any
  of them the app tries again by itself when the person comes back to it.
- Update stands beside every other action as a btn-secondary: on the phone under it, on the desktop and the tablet to its left. Not under the
  kill switch, whose one button is the only step.
- What the provider said, its announcement or the text of its refusal by K46's rules, stands under the facts in a card (surface, on a sheet or a drawer
  surface2, radius 12, padding 12), «From the provider» in label-s muted-fg over the words in body fg. Up to 300 characters, whole; links live as in K30. The TV, which has no
  browser, adds the support address under them in code-s.

## The kill switch holds the download (Windows, approved 2026-12-24, #1059)

- The words, the state and the button are the add stepper's (K7, step 3.1): «Download blocked by Kill switch», under it «spellbox.io, once without the VPN»,
  Allow (SS58, LS23; the table SP38; the first run's row too). One press lets one download of that one subscription out, and the kill switch stays on.
  A redirect over https and a new address go with the same Allow; one over plain http asks again, naming its host, in a toast with the same button; so do «Kill switch blocked the download», «Download interrupted» and «The VPN
  service isn't running» over Try again, while the offer stands in its place. There is no Later: nothing is being added. What the provider answered has
  its own reason above, with Update.
- Where it cannot be let through — an address in the local network, a core without passes — «Connect or turn off Kill switch», and the button Kill switch
  opens its row in Settings › Connection.
- Any other Update that meets the block says the same in an F8 toast with the same button: the group's Refresh in the table (SP39), the choice, Details, a new
  address the provider asked for. Update all offers it where one subscription is in (SS38); over several it leads to the kill switch, since one press lets
  out one download. The app's own tries never ask and never go past the block.
- Rejected: Turn off and load, which opened the whole computer for one download; a question over the page, which a press on Update did not ask for.

## The question before an update goes round the kill switch (Windows, proposal #1355)

- Once approved it takes the place of the section above where a press on Update, Update all or Add meets the block with no VPN up. The press asks: a
  neutral F13 dialog, `block` on surface2, Cancel in focus and the press's own word as the verb, Update, Update all or Add. The title names what is passed,
  «Update "Example VPN" bypassing Kill switch?»; the body names the host and that the request goes without the VPN, over http «or encryption».
- One question, one consent: over all subscriptions it is asked once (SP55, LS34) and covers each address once, http ones named in the body. With one
  subscription in, Update all asks the question of one, by its name (SP54).
- An update that has its way through the VPN asks nothing. The app's own tries never ask and never go past the block.
- Yes: the fetch looks as any other, the loader in the button that was pressed, the drawer at step 3. Cancel, Esc: everything as it was, no toast.
- What stays of today's words is the reason, once: on a Home with a subscription that has no servers «Download blocked by Kill switch» over Update, its one
  button, which asks (SS67, LS35; the table SP56, Update at the line's end and no Refresh in the head; the first run's row too).
- What goes: the host and «once without the VPN» under the reason, and Allow (SS58, LS23, SP38); the toast after Update and Update all (SP39, SS38); the add
  step that only asked (AS29, AS31).
- What stays as it is, since it is no answer to a press or has no yes to offer: a redirect to a host that was not named, over Allow (AS32); «Kill switch
  blocked the download» and «Download interrupted» over Try again, which asks anew (AS33, AS34); the service that does not start (AS36); a
  download that cannot be let through, «Connect or turn off Kill switch» over Kill switch, asked nothing (AS35), after an Update in its toast.
- Rejected: Refresh in the table's head in place of the line's Update — an icon away from the reason it answers. The danger tone — nothing is lost. The
  provider's name on a row of its own in the dialog — the title then no longer says what is updated. The hosts of all in the body — it grows with the list.

## The subscription itself (approved 2026-12-24, #1060)

- Its name is its address's host until the first answer names it, as in the first run (TV194).
- Button (SM79, SS57): an F19 row 361 wide in the select-server button's place — vpn_lock, the name, «Last try 13:04, next 13:09» and ⋮ with Details
  and Delete. Home keeps the shape it will have with servers. The next try is left out with no network and under the kill switch: no hour brings it.
- List (LM44, LS22), the tablet (TB52), the TV (TV191): its head, the last try where the facts stand, ⋮ as always; no Ping all, no Auto, no search and no
  countries, since there is nothing in them. Update is the state's own button and not a second one in the head. Play and Connect are at rest and
  not pressable, as with no servers.
- While a session runs, on every Home, with nothing added too: Connect or Play stands in the session's own look and stops it. The desktop's List heads the
  page with Play and the state, and on the TV the D-pad reaches Connect; once the session is over the focus goes to the page's own button.
- The table (SP37): its group — the last try in the count's place, Refresh and ⋮, no Ping and no Automatic — and the state in the body under it. Folded, the
  group is its head alone. While the kill switch holds there is no Refresh either: Allow stands under the head.
- The TV: Delete stands beside Update, since a head has no ⋮ there and a long OK on the tile is nothing a new person knows. Focus opens on Update.
  Nothing there scrolls: the provider's words lose their line breaks and end in an ellipsis where they do not fit, and the support address and the
  buttons stay on the screen.
- With several providers in and at least one server anywhere, Home is the usual one. The one with no servers keeps its place in the choice (K10, K12, the
  shelf), the reason in its meta's place, and opened it shows this state in its list's place (SM86). Where servers are counted, an empty
  answer is the count, «0 servers»; the headline alone reads «No servers». In the table the
  reason stands under the group unless it only repeats that count. With several and no server anywhere, Home shows the one
  added last, and its row ends in › to the choice in place of ⋮. Whatever was open when the last server went, a favourite's list or a search, gives way to
  it, and so does another empty one when a subscription is added.

## The app tries by itself (approved 2026-12-24, #1060)

- When the network comes back, when the app returns to the screen (at most once a minute), and on the schedule: 1, 5, 15, 30 and 60 minutes, then every hour.
  Also after a new link.
- It looks exactly as a press on Update: «Fetching server configs…», the loader in the button at its width, «Updating…» in the row; the second line's room stays,
  so nothing moves. A try that fails puts back the reason it met, which may be another one, and the new times. No toast.
- The servers are in: Home with servers, and one success toast «15 servers loaded» if the app is on the screen (SM81). Nothing connects by itself.
- Adding a link that is already in is no second subscription: the one that is in is fetched.

## Where the room is short (approved 2026-12-24, #1060)

- The words and the button stand whole first. The mascot gives way: 217, then 152 (SM82), then not drawn (SM84), since it cannot be pressed here; while it
  stops a session it stays at 152 and the page scrolls. Then the
  subscription's row goes under the button on a scroll; under 340 the List's head leaves the last try out, and the floating Play leaves (LM46) unless
  a session runs.

## Decided, and rejected (approved 2026-12-24, #1060)

- Chosen: Home's own shape with the reason as its one focus (SM79). Rejected: one card with everything (SM85) — the reason becomes small print at the
  bottom of an empty screen, Delete stands as large as Update, and List, the tablet and the TV, which have the name in their head, would say it twice.
- Rejected: «No servers» over a known reason — it names what the person sees and not why. A toast for the failure — it leaves while the
  reason still holds. A countdown to the next try — it moves the eye to what needs nothing from it.
