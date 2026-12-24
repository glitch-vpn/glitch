# K9 · The cause under the state — rules under the card
Status: approved 2026-12-24 #1068 #1067, but the ongoing notification without a network (SM97), a proposal

## One place for every cause

- Where the app knows why there is no VPN, Home says it right under the state: the cause takes the line of the server's name, headline
  20/28 fg, on every Home and in every state — before a connect, while a session waits, after a connect that failed. The server
  is named beside it: on Button by the server's button, on List after the state in strong-muted, in the table and on the tablet and the TV
  by the selected row.
- Under the cause stands at most one thing, the step: a button, F1 primary, only where a press on Connect cannot help. Where Connect is
  the step, or nothing helps, there is nothing.
- The words are terms, not sentences. A cause takes two lines at most at 360 and is never cut.
- Button (SM92, SS62): centred, 8 under the state; the button 12 under it. The phone's block keeps K9's 76 at least, so the mascot stands where
  it stood unless a button comes.
- List (LM51, LS26): the step stands at the block's right end, on the two lines' centre, compact on the phone. The list does not
  move. At a large text size the step goes under the cause (LM53). The servers are on the page, so «Change server» is not drawn (LS26).
- The table (SP40, SP41): the cause in the place of the session's values. The table has the servers too.
- The tablet and the TV (TB56, TV200): under the mascot, in the place of the name, the provider and the traffic.
- Not enough height: the mascot gives way, from 217 down to 152 (SM100). Where that is not
  enough, the body rests scrolled to the state, with the mascot above it (SM102). The cause and its step are never the part below the fold.
- «Error» stays the state's word, in danger-fg; the cause is fg, whatever the state. A screen reader hears the state and the cause as one, once.
- With no state over it the cause's headline and its button are what Home says where the reason is another's (K3, «A subscription with no servers»).

## When it comes and goes

- After a failed connect the cause stays until the next press on Connect, a Disconnect, another server, mode or port. It has no timer. No toast
  repeats it on Home; on another page a toast says it, since Home is not in view.
- No network is known without a press: it shows on Home as it opens, and goes the moment a network arrives.
- Only the system's word counts: no network at all beneath the VPN. A network that asks for a sign-in, or whose line is dead, is a network.
- Of a server that does not answer nothing is said: «Reconnecting» stays.
- A change of server that failed keeps its toast: the session goes on, and is no error.

## While a session waits

- With no network «Reconnecting» gives way to «Waiting for network» (SM92) once the link is down. The session reconnects by itself.
- Connect pressed with no network is the ordinary Connect: the session starts, and waits in the same words.
- A connect that failed waits for nothing: it is an error with its cause, and Retry. Before a connect the state stays «Not connected».
- The session's time leaves the line; the desktop's bar keeps it, muted (K4). In List the server's row does not say «Connected».
- Connect keeps the yellow look and a press still disconnects. The loader stands on its still frame (F4): nothing is being tried.

## The steps

- Change server opens the choice (SM3). VPN settings opens the system's page. Change port opens the proxy's panel with the port ready to be typed
  over. VPN mode and Proxy mode choose the mode and connect. Open, for a second copy: the installed
  one's window comes to the front, or it is started, and this one stays as it was (SS66). Open, for a rule: its form; a provider's rule cannot be edited, so Settings › Routing.
- A step that failed is told in a toast. A step the device cannot take is not drawn. A TV has none: its servers are on the page, and it has the VPN alone.

## Which cause wins

- 1 — the device does not let the VPN start: it is the answer to the press. 2 — no network: another server does not work without it. 3 — the
  server, the rules and the rest, which a missing network can look like.
- Kill switch is a consequence, not a cause: it says why other apps are offline. Alone it keeps its line under «Not connected» (K15, SS36).
  With a cause it moves beside the state, 16 after it, as in List and the table (SP41): both are true and both are said.
- The geo files that are coming stay in the provider's line (K4): they stop nothing.

## Outside the window

- The tray (K49): the cause is the second grey line of the menu and the tooltip, its step the first item under the divider (WS10, WS11). A press on
  it brings the window.
- A connect that failed with the window hidden: Windows' notice, the cause for its title. It has no button; a press on it opens Home (WS12), wherever the window was.
- Android: a connect that failed with the app closed — the tile, a start with the phone — leaves an ordinary notification in the tunnel's
  channel, gone with a swipe or the next connect; a tap opens Home (SM99). The ongoing notification says «Reconnecting» with no network, until the
  service itself knows the network (SM97, a proposal).
- At the sign-in to Windows, Kill switch on, Connect on launch off (WS9): a notice says that Kill switch is blocking the internet, and a press on it
  connects. After any other start, and after a Disconnect, there is no notice.

## A television's remote

- The focus stays on Connect when a cause comes and when it goes.

## Deleting what is in use

- The question says it first: «The VPN will disconnect», then what is deleted (SM96, SS65, TV203). One press on Delete disconnects and deletes. A
  server in use is asked the same way. Undo brings the server back, not the connection.
- No other server is connected in its place: the person did not choose one.

## Rejected

- The cause in a toast that stays: it covers the header, and Home under it still says only «Error».
- The cause in body-s where Kill switch's line stands: the one thing that explains the screen would be its smallest text.
- A second line that says what Retry does: it restates the button.
- A card with a fill under the state: a second focal point beside Connect, and it moves the servers in List.
- «Allow» beside Retry for a permission: two buttons for one step.
- «Turn off Kill switch» for the proxy it blocks: the step would take protection away. «VPN mode» gives the internet and keeps it.
- Connecting by itself at the sign-in: the person left Connect on launch off.
