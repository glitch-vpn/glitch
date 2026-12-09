# K27 · Diagnostics, step 2 — rules under the card

## The run

- Step 2: under the indicator, a progress line «12 of 30 servers», body-s muted-fg — no bar of its own, the only bar here is the
  step indicator's. Below, the header and the provider's servers, one row each; the list scrolls on its own, and the progress stays.
- The servers are checked in turn: each gets a ping with no connection (measurePings), then, through a relay on that server
  (openRelay), each check address. The user's connection stays as it is: the run does not touch it. The list keeps
  in view the server being checked; the cut at the top falls between rows.
- At the bottom, F1 secondary «Stop», full width: the run ends at once, the relay closes, and the wizard goes to step 3 with what
  was collected. × and Esc during a run (on the phone, a swipe and back; the sheet has no ×) do the same: they stop the
  run and go to step 3, and the wizard does not close — what was collected is not lost. A run does not continue in the background.

## The row

- A row of 32 — the desktop's 32 grid, padding 0 12, radius 12, no ring and no zebra: a flag of 16, then 8 the name, body fg, one line
  with an ellipsis, then the state.
- A header of 24: overline muted-fg SERVER, PING, CONNECT, CHECKS, a border line along the bottom; columns 56, 72, 56, 12 apart, the numbers on
  the right edge.
- CONNECT is the time until the answer to the first check through the server: the first connection through it, the handshake included.
- Waiting — body-s muted-fg. Being checked — an F1 loader. Ready — the K8 ping in the level's colour, Connect in code-s with ms in muted-fg,
  the checks passed «6/6» — all of them in accent-green, a part («4/6») in accent-yellow. It did not connect — the reason, body-s danger,
  in the app's words: diagnostics.failure.* («TLS handshake failed», «Connection refused»), a timeout —
  addConfig.failure.timeout («Timed out»). A non-result takes all three columns from the right edge.
- The ping was not measured, and the checks through the server answered: the server is ready, and under PING «n/a» in danger (ping.unavailable), as K8
  writes an unmeasured ping; Connect and the checks are as for any ready server. In the K28 summary it is among the ones that answered.

## What leaves the device

- Checks go only through the server being checked: no address is requested directly.
- The results collect in a report on the device; only the user sends it out — Save or Share on step 3.
