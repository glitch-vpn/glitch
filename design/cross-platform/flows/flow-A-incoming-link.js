// Area: add | A · A link from another app while something is under way.

XP.flows.A.steps.push(
  { n: 'Link · Open', name: 'A link over work in progress', rule: 'A new link from outside leaves the panel and its contents in place. One F8 warning above it holds only the latest link. Open gives up the work and opens that link without asking again (a subscription still needs Add, AM10, AP7, TV85). A press already in flight cannot choose Open. Dismissing the toast or letting it expire forgets the link. Nothing opens later. A second press of the config already awaiting Add changes nothing. With an untouched panel or a finished «Subscription added», the new link opens at once.' },
  { n: 'Link · loss', name: 'What Open gives up', rule: 'Typed text or a choice (AM45, AP18), a running check (AM46, AP19), a report still to save or share (AM47, including one received from a TV), an earlier confirmation or first fetch (AM48, TV210), a live TV connection (AM49), or a received config awaiting Add or Save (TV209). Each warning names the consequence. With no such loss, as over a question alone or logs already received, it asks just «Open this link?» (AM50).' },
  { n: 'Link · wait', name: 'A question that must finish first', rule: 'The Windows Kill switch question stays in charge (NS25, NS28). Closing it could turn the switch off. Only the last link waits for its answer, even if Open was pressed. A provider address pressed inside Glitch has its own warning instead (K48, UM22, US15, TV137). It leads out of the app.' },
);

const question = (id, label, card = 1273) => ({ id, label, status: 'proposal #' + card });
XP.flows.A.rows.push(
  { name: 'Mobile — incoming link', size: '390 × 844', w: '390px', h: '844px', r: '0px',
    note: '16 under the status bar, above the panel and its scrim. Open below the words. Five seconds in front, × or swipe to dismiss.',
    frames: [
      question('AM45', 'A partly entered rule stays in its sheet', 1206),
      question('AM46', 'Diagnostics keeps running until Open'),
      question('AM47', 'Diagnostics finished, report still to save'),
      question('AM48', 'A different subscription awaits Add'),
      question('AM49', 'Send to TV is connected', 1206),
      question('AM50', 'A question alone — no input to lose'),
    ] },
  { name: 'Desktop · advanced — incoming link', size: '1180 × 730', w: '1180px', h: '730px', r: '16px',
    note: 'Centred over the window, 16 under its header. Open and × at the right. Five seconds in front plus two per extra line.',
    frames: [question('AP18', 'A partly entered rule stays in its drawer', 1206), question('AP19', 'Diagnostics keeps running until Open')] },
  { name: 'Android TV — incoming link', size: '960 × 540', w: '960px', h: '540px', r: '0px',
    note: 'At the foot of the safe area on the main column. Open holds the D-pad until OK or Back. No × or timer. Back returns focus to Add.',
    frames: [question('TV209', 'A received config awaits Add. OK gives it up and opens the new link.'), question('TV210', 'A subscription awaits Add. OK replaces it with the latest link.')] },
);
