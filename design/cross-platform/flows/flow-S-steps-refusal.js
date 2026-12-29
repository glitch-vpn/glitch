// Area: servers | S-37 · A refused update with servers still on the page (#1348).

XP.flows.S.steps.push(
  { n: '37', name: 'The provider rejected the update',
  rule: 'K11. The servers and Update stay available. The phone and the server drawer show the reply in a card. On tablet and simple desktop Home, press the warning to read the whole reply in a drawer. On TV the warning takes no focus and stays in view as the shelf folds. Open Details for the full reply. K12 quotes it under the expanded group. Hover on either desktop for the full text. Previews and tooltips show link labels without markup. Without a reply only the refusal stands. An offline failure keeps the usual retry schedule.' },
);

const refusalRow = (name, w, h, r, frames) => ({
  name, size: `${w} × ${h}`, w: `${w}px`, h: `${h}px`, r: `${r}px`,
  note: 'K11, #1348. The provider refused the update. The servers from the last successful update remain available.',
  frames: frames.map(([id, label]) => ({ id, label, status: 'approved 2026-12-28 #1348' })),
});

XP.flows.S.rows.push(
  refusalRow('Mobile · refused update', 390, 844, 0, [
    ['SM103', 'The reply above Account and Support, Update and Ping all'],
    ['SM104', 'All 300 characters, with the renewal address wrapping inside the plate. Scroll the sheet for the rest of the servers.'],
  ]),
  refusalRow('Desktop · simple · refused update', 744, 730, 16, [['SS68', 'The same 300 characters inside the server drawer']]),
);
XP.flows.L.rows.push(refusalRow('Home with Play · desktop Standard · refused update', 744, 730, 16, [
  ['LS36', 'Hover over the warning for the full reply or click it to open the drawer. The chevron stays even when no words fit.'],
]));
XP.flows.B.rows.push(refusalRow('Tablet · refused update', 1280, 800, 16, [
  ['TB58', 'The reply follows the warning above search. Tap the warning to read it all in a drawer. The chevron always fits.'],
]));
XP.flows.T.rows.push(refusalRow('Android TV · refused update', 960, 540, 0, [
  ['TV212', 'Focus starts on Connect. The ellipsis marks a cut reply. The warning takes no focus and stays visible as the shelf folds. Read the full reply in Details.'],
]));
