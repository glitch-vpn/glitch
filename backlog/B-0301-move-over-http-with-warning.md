# B-0301: A move that arrived over http is offered with a warning

Domain: data, app-ui, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-10-28, the person's answer to q55
Related: B-0023
Milestone: B-0070 (M4)

## What happens

B-0023 offers a provider's move only when the stored address and the answering host are both https;
a move that arrived over http is not offered at all.

## What should happen

The person decided (q55): a move over http is offered, always with the yellow warning that it arrived
over an insecure http link, whatever the target's scheme. The one switch at the top of `judgeMove`
opens for it; the move keeps every other rule (the naming source, the local-address rule, the re-judge
on apply). Needs a line in six locales (the copywriter, the person approves EN and RU) and the frame on
the pages (AS18/AP13/AM21 with the warning).

## Copy and frames, 2026-10-28

т54 approved: `subscriptionMove.insecureOffer` «offered over an insecure http link» / «предложено по
небезопасной http-ссылке». Frames AS20, AP15, AM23: the ADDRESS block ringed `accent-yellow`, the line 4
under it, Move available; shown when the stored address or the host that answered is http.

## Done

110208bf, f4a38374, b928c111: `judgeMove` offers a move over http too, flagged `arrivedOverHttp`, which
only changes the panel (AS20, AP15, AM23: the ADDRESS block ringed yellow and «offered over an insecure
http link»); every rule, the re-judge on apply and the local-address refusal stay, and no rule reads the
flag. With a refused or local target the http line takes the one slot. Probed over loopback http and
TLS. Whole suite green (3002).
