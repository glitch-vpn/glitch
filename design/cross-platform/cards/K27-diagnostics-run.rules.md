# K27 · Diagnostics, step 2 — rules under the card

## The run

- Step 2: under the indicator, a progress line «12 of 30 servers», body-s muted-fg — no bar of its own, the only bar here is the
  step indicator's. Below, the header and the run's servers, one row each; the list scrolls on its own, and the progress stays.
  The total is the servers the run checks: of a provider with more than 50, «12 of 50 servers» (K26), and only those are listed.
- Every server of the run is pinged first, all side by side and with no connection (measurePings, at most 5 s). Then the servers
  are checked in turn, each check address through a relay on that server (openRelay). The user's connection stays as it is: the run does not touch it. The list keeps
  in view the server being checked; the cut at the top falls between rows.
- At the bottom, F1 secondary «Stop», full width: the run ends at once, the relay closes, and the wizard goes to step 3 with what
  was collected. × and Esc during a run (on the phone, a swipe and back; the sheet has no ×) do the same: they stop the
  run and go to step 3, and the wizard does not close — what was collected is not lost. A run does not continue in the background.

## The time left

- At the right end of the progress line, «1:20 left»: K24's time left (TimeLeft) without its recording dot, which marks a
  recording alone — the minutes and seconds in code-s fg, the word in body-s strong-muted, one string with the time in it.
- Before the first estimate — the pings, at most 5 s — the line is the count alone, «0 of 30 servers»: no dash and no loader in
  the time's place, the server's row has its own.
- It counts down by the second and never goes up. A new estimate that is shorter is taken at once; where the run falls behind,
  the time holds at the second it shows until the estimate comes down to it, and it holds at 0:01, never 0:00, while the run goes on.
- It is gone when the run ends: on step 3, stopped or finished, there is no time.
- The two share the line while 12 fits between them, in Russian too («12 из 30 серверов», «Осталось 1:20»). Where it does not — a
  large text size — the time goes under the count, at the left edge, and the list gives up the line. Neither is cut.
- Rejected: the time under the count always (a second line for four digits, and the phone's list loses a row); the time in the
  heading or beside «Stop» (away from the count it explains).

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
