// Area: servers | S-32 · Server selection, flow S's step 32: the server changed under a connection that stays up (K9 Switching,
// #840). The strings are the design's documentation.

XP.flows.S.steps.push(
  { n: '32', name: 'Another server under a connection that stays up', rule: 'K9, #840, proposal. A server picked while connected no longer takes the connection away: the new one is asked while the old one carries the traffic. The name changes at once; after 0.4 s of waiting the status reads «Switching» and the visor holds the loader, on the connected look — the green dog, the timer and the traffic going on (SM57, SS43; with Reduce motion SM59; in the advanced details «Switching to Drexel», SP30). A press on the loader cancels and the old server stays. No answer within 5 s: the old server stays, its name comes back, and a warning toast names both, with Switch anyway (SM58, SS44, SP31). Home with Play — LM29, LM30; on the TV — TV172, TV173. The options are live in design/explorations/840-server-switch.html; what was rejected and why is in the K9 rules.' },
);
