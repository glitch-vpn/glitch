// Area: servers | S-37 · A refused update with servers still on the page (#1348).

XP.flows.S.steps.push(
  { n: '37', name: 'The provider rejected the update',
  rule: 'K11. Open the subscription to read the reply under the refusal. Addresses in it are plain text. The servers and Update remain available. Without a reply only the refusal stands. An offline failure keeps the usual retry schedule.' },
);

const refusalRow = (name, w, h, r, frames) => ({
  name, size: `${w} × ${h}`, w: `${w}px`, h: `${h}px`, r: `${r}px`,
  note: 'K11, #1348. The last successful update supplied six servers. The next returned a refusal.',
  frames: frames.map(([id, label]) => ({ id, label, status: 'proposal #1348' })),
});

XP.flows.S.rows.push(
  refusalRow('Mobile · refused update', 390, 844, 0, [
    ['SM103', 'The reply above Account and Support, Update and Ping all'],
    ['SM104', 'All 300 characters, with the renewal address wrapping inside the plate. Scroll the sheet for the rest of the servers.'],
  ]),
  refusalRow('Desktop · simple · refused update', 744, 730, 16, [['SS68', 'The same 300 characters inside the server drawer']]),
);
XP.flows.B.rows.push(refusalRow('Tablet · refused update', 1280, 800, 16, [['TB58', 'All 300 characters between the provider’s head and search']]));
XP.flows.T.rows.push(refusalRow('Android TV · refused update', 960, 540, 0, [['TV212', 'All 300 characters with the shelf folded. OK retries Update. Down enters the list. The reply takes no focus.']]));
