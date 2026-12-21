// Area: servers | S-32 · Server selection, flow S's step 32: the server changed under a connection that stays up (K9 Switching,
// #840). The strings are the design's documentation.

XP.flows.S.steps.push(
  { n: '32', name: 'Another server under a connection that stays up', rule: 'K9. Home names the chosen server immediately. After 0.4 s the green dog shows a loader and the status reads «Switching» (SM57, SS43, SM59, SP30). A press disconnects. Power Comet keeps its green sign (SM61, SS46, SM62, SS47). Play keeps the stop square (LM29). TV uses the same action (TV172). On success, the new session starts its own timer and traffic totals (SM63, SS48). A confirmed return to the previous server restores its name and shows the error toast (SM60, SS45).' },
);
