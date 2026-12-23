// F1 — buttons: every type in every state, the copied state, the compact size, and the desktop's sizes
// on its 32 grid. The icon-btn is ghost by default; the tonal one is a plate for a control over content.

const { ab, cell, head, rowc, GridCard } = UIKIT.grid;

const btnBase = { isBtn: true, h: '40px', w: '144px', pad: '0', r: '8px', bg: 'transparent', sh: 'none', ol: 'none', col: 'var(--fg)', ic: 'inherit', isLoader: false, bar1: 'block', hasIcon: false, icon: '', hasLabel: true, hasTrail: false, gap: '8px', ff: "'Tektur',sans-serif", fw: 500, fs: '14px', lh: '20px', td: 'none' };
const states = ['calm', 'hover', 'pressed', 'focus', 'loading', 'disabled'];
const btnDefs = {
  primary: (st) => ({ text: 'Connect', bg: st === 'hover' ? 'var(--surface2)' : 'var(--bg)', sh: ab(st === 'calm' || st === 'focus' ? 3 : st === 'hover' ? 5 : 1), col: st === 'disabled' ? 'var(--muted-fg)' : 'var(--fg)' }),
  secondary: (st) => ({ text: 'Copy', hasIcon: true, icon: 'copy', bg: st === 'hover' ? 'var(--surface)' : st === 'pressed' ? 'var(--surface2)' : 'transparent', sh: st === 'hover' ? '1px 0 0 0 var(--accent-pink),-1px 0 0 0 var(--accent-green),0 1px 0 0 var(--accent-blue),0 -1px 0 0 var(--accent-yellow)' : 'inset 0 0 0 1px var(--border)', col: st === 'pressed' || st === 'disabled' ? 'var(--muted-fg)' : 'var(--fg)' }),
  'secondary-icon': (st) => Object.assign(btnDefs.secondary(st), { w: '40px', h: '40px', hasLabel: false, icon: 'qr_scan' }),
  danger: (st) => ({ text: 'Exit', hasIcon: true, icon: 'logout', bg: st === 'hover' || st === 'pressed' ? 'var(--danger)' : 'var(--surface)', sh: st === 'pressed' ? 'inset 0 0 0 2px var(--bg)' : `0 0 0 1px ${st === 'hover' ? 'var(--danger)' : 'var(--accent-pink)'}`, col: st === 'hover' || st === 'pressed' ? 'var(--on-danger)' : st === 'disabled' ? 'var(--muted-fg)' : 'var(--accent-pink)' }),
  'icon-btn': (st) => ({ w: '32px', h: '32px', hasLabel: false, hasIcon: true, icon: 'copy', bg: st === 'hover' ? 'var(--surface2)' : st === 'pressed' ? 'var(--surface3)' : 'transparent', sh: 'none' }),
  // A two-position action, a server's favourite: the glyph is the position, outline off and fill on; colour does not
  // carry it. Off is muted-fg and turns fg under the pointer, pressed and in focus; on is fg.
  'icon-btn · toggle, off': (st) => Object.assign(btnDefs['icon-btn'](st), { icon: 'star_outline', ic: st === 'calm' || st === 'disabled' ? 'var(--muted-fg)' : 'var(--fg)' }),
  'icon-btn · toggle, on': (st) => Object.assign(btnDefs['icon-btn'](st), { icon: 'star', ic: 'var(--fg)' }),
  'icon-btn · tonal': (st) => ({ w: '32px', h: '32px', hasLabel: false, hasIcon: true, icon: 'close', bg: st === 'hover' ? 'var(--surface3)' : st === 'pressed' ? 'var(--border)' : 'var(--surface2)', sh: 'none' }),
  // On the desktop window's header, the shell's surface: a step brighter than the ghost, which cannot be told from it there.
  'icon-btn · window header': (st) => ({ w: '28px', h: '28px', hasLabel: false, hasIcon: true, icon: 'add', ic: st === 'hover' || st === 'pressed' ? 'var(--fg)' : 'var(--strong-muted)', bg: st === 'hover' ? 'var(--surface3)' : st === 'pressed' ? 'var(--border)' : 'transparent', sh: 'none' }),
  link: (st) => ({ text: 'View plans', hasTrail: true, gap: '4px', ff: "'Fira Sans',sans-serif", fw: 400, fs: '12px', lh: '16px', w: 'auto', h: '24px', td: 'underline', col: st === 'hover' ? 'var(--fg)' : st === 'pressed' ? 'var(--muted-fg)' : 'var(--accent-blue)' }),
};
const btnStates = [...states, 'copied'];
const btnCells = [head(''), ...btnStates.map(head)];
const compact = { h: '32px', w: '136px', pad: '0 12px', fs: '12px', lh: '16px' };
// The desktop, on its 32 grid: primary, secondary and danger 32 with padding 0 12, compact 24 with 0 8,
// secondary-icon 32, the ghost icon-btn 28, and 24 inside a table row or a field.
const desktop = { h: '32px', w: '136px', pad: '0 12px' };
const desktopCompact = { h: '24px', w: '120px', pad: '0 8px', fs: '12px', lh: '16px' };
const btnRows = Object.keys(btnDefs).map((k) => [k, k, {}]);
btnRows.splice(btnRows.findIndex(([k]) => k === 'link') + 1, 0, ['link · icon', 'link', { hasIcon: true, icon: 'telegram', isz: '12', hasTrail: false, text: 'Telegram group' }], ['link · code', 'link', { hasTrail: false, text: '127.0.0.1:10808', ff: "'JetBrains Mono',monospace" }]);
btnRows.push(...['primary', 'secondary', 'danger'].map((k) => [k + ' · compact', k, compact]));
btnRows.push(...['primary', 'secondary', 'danger'].map((k) => [k + ' · desktop 32', k, desktop]));
btnRows.push(['secondary-icon · desktop 32', 'secondary-icon', { w: '32px', h: '32px' }]);
btnRows.push(...['primary', 'secondary', 'danger'].map((k) => [k + ' · compact · desktop 24', k, desktopCompact]));
btnRows.push(['icon-btn · desktop 28', 'icon-btn', { w: '28px', h: '28px' }]);
btnRows.push(['icon-btn · in a table and a field 24', 'icon-btn', { w: '24px', h: '24px' }]);
// stop — a run the button started is going and a press stops it (Ping all, proposal #725): the resting button's states
// with the gauge in the icon's slot, at 40 % here, and «Stop» for a label; it is never loading or disabled and copies
// nothing. The second grid draws the arc's moments.
const STOP_ROWS = ['secondary · stop', 'icon-btn · stop', 'icon-btn · stop · desktop 28'];
const STOP_FACE = { hasIcon: false, gauge: { share: 0.42 } };
btnRows.push(['secondary · stop', 'secondary', { ...STOP_FACE, text: 'Stop' }], ['icon-btn · stop', 'icon-btn', STOP_FACE], ['icon-btn · stop · desktop 28', 'icon-btn', { ...STOP_FACE, w: '28px', h: '28px' }]);
const COPY_ROWS = ['icon-btn', 'secondary-icon', 'icon-btn · desktop 28', 'icon-btn · in a table and a field 24', 'secondary-icon · desktop 32'];
btnRows.forEach(([name, k, extra]) => {
  btnCells.push(rowc(name));
  btnStates.forEach((st) => {
    if (STOP_ROWS.includes(name) && ['loading', 'disabled', 'copied'].includes(st)) { btnCells.push(cell({ mh: '48px' })); return; }
    if (st === 'copied') {
      if (name === 'secondary · compact' || name === 'secondary · compact · desktop 24') { btnCells.push(cell(Object.assign({}, btnBase, btnDefs[k]('calm'), extra, { icon: 'check', ic: 'var(--accent-green-fg)', op: 1, mh: '48px' }))); return; }
      if (!COPY_ROWS.includes(name)) { btnCells.push(cell({ mh: '48px' })); return; }
      btnCells.push(cell(Object.assign({}, btnBase, btnDefs[k]('calm'), extra, { icon: 'check', col: 'var(--accent-green-fg)', op: 1, mh: '48px' })));
      return;
    }
    const o = Object.assign({}, btnBase, btnDefs[k](st), extra);
    if (st === 'focus') o.ol = '2px solid var(--focus)';
    if (st === 'loading') { if (k === 'link') { o.text = '—'; o.hasTrail = false; o.hasIcon = false; } else { o.isLoader = true; o.hasIcon = false; o.hasLabel = false; if (k === 'primary') o.sh = ab(1); if (k.startsWith('icon-btn') || k === 'secondary-icon') o.bar1 = 'none'; } }
    btnCells.push(cell(Object.assign(o, { op: st === 'disabled' ? 0.4 : 1, mh: '48px' })));
  });
});

// The stop's arc through a run: before the first result a short arc stands so the turn shows; then measured of total;
// under Reduce motion the same shares stand from the top and do not turn.
const GAUGE_MOMENTS = [['before a result', 0.08, true], ['1,800 of 4,241', 0.42, true], ['the last wave', 0.92, true], ['reduce motion', 0.42, false]];
const gaugeCells = [head('stop · the arc'), ...GAUGE_MOMENTS.map(([t]) => head(t))];
[['icon-btn · stop', 'icon-btn', {}], ['secondary · stop', 'secondary', { text: 'Stop' }]].forEach(([name, k, extra]) => {
  gaugeCells.push(rowc(name));
  GAUGE_MOMENTS.forEach(([, share, turn]) => gaugeCells.push(cell(Object.assign({}, btnBase, btnDefs[k]('calm'), extra, { hasIcon: false, gauge: { share, turn }, mh: '48px' }))));
});

// A label that does not fit, at a text size of 2.0 on a phone 320 wide: a dialog's two answers one above the other, and a
// full-width button whose label takes two lines.
const largeButton = (text, look) => (
  <div style={{ boxSizing: 'border-box', width: '100%', minHeight: 40, padding: '4px 16px', borderRadius: 8, background: look.bg, boxShadow: look.sh, color: 'var(--fg)', display: 'flex', alignItems: 'center', justifyContent: 'center', textAlign: 'center', font: "500 28px/40px 'Tektur',sans-serif" }}>{text}</div>
);
const largeStack = (width, buttons) => cell({ isNode: true, mh: '48px', node: <div style={{ width, display: 'flex', flexDirection: 'column', gap: 8 }}>{buttons}</div> });
const largeCells = [
  head('a label that does not fit'), head('two answers, 240'), head('full width, 288'),
  rowc('text size 2.0'),
  largeStack(240, <>{largeButton('Switch', btnDefs.primary('calm'))}{largeButton('Cancel', btnDefs.secondary('calm'))}</>),
  largeStack(288, largeButton('Больше не спрашивать', btnDefs.secondary('calm'))),
];

const buttons = { w: '1320px', grids: [{ cols: '128px repeat(7,148px)', cells: btnCells }, { cols: '128px repeat(4,148px)', cells: gaugeCells }, { cols: '128px 260px 300px', cells: largeCells }], rcols: 'repeat(3,1fr)', rules: [
  { t: 'Which one', items: ['primary — the one main action on a screen: Connect, accept the terms. Aberration shadow 3px: accent-green / accent-blue / accent-pink.', 'secondary — the lesser ones: “Paste”, “Cancel”.', 'secondary-icon — a square secondary at the control’s height (40 on the phone, 32 on desktop): an icon button beside a button of the same height (QR beside Paste in the app).', 'In the app’s sheets (F6) and drawers (F12) the action button is a full-width secondary (Add, Done); there is no separate “large” variant.', 'danger — irreversible: Exit, deleting a device. Only inside a confirm dialog (F13).', 'icon-btn — ghost by default: no fill until hover and press, never a ring, only the focus ring. Copy, show the code, the menu, close; every header action — the window, phone and screen headers, the ← and × of a sheet and a drawer — is ghost. On the app’s window header (K1) the ghost cannot be told from the shell’s surface, so there the pointer and the press are a step brighter and the glyph rests in strong-muted: icon-btn · window header.', 'icon-btn · toggle — an action with two positions: a server favourite (K11, K12, K33, K36). The position is the glyph itself: outline star_outline is off, fill star is on; colour does not carry it, so it reads without colour and from three metres away. On is fg. Off is muted-fg, so a column of buttons in a list stays quieter than the names, and fg when the row is lit (under the pointer, in keyboard and D-pad focus), under the pointer on the button itself and in its focus. A press toggles at once, with no toast. Rejected: one star painted accent-yellow for on (colour as the only cue, and yellow already means a warning and ping 151–500); a filled button when on (a plate is pressed and tonal, not a position).', 'icon-btn · tonal — a surface2 plate with no ring, 32: only for a control over content or a picture (a banner’s ×) or for one separate action.', 'A ring — only on text buttons (secondary, danger), not on icon-btn.', 'link — height 24, body-s in accent-blue, a 1px underline with offset 3, so the line runs under the descenders, not through them. Two forms. An external one is arrow_outward 12 with a gap of 4, and it opens the browser (plans). An in-app action (for example “Browse…”) has no arrow. A link goes somewhere; what switches a mode in place (“Edit” / “Done”) is a button, not a link.', 'link · icon — a 12 icon before the text, at the body-s text size and on its optical centre, gap 4, no arrow; the icon takes the text colour and changes with the state.', 'link · code — a link whose text is a value: an address, a number, a code. The code-s font (JetBrains Mono 12/16); everything else is as link: 24, accent-blue, a 1px underline with offset 3, no arrow — an in-app action. For example the proxy address in the Home status (K9) opens a drawer or a sheet with the address and the credentials (K22).', 'compact — the same primary, secondary and danger at height 32 with label-s text; for a CTA in toasts and the inbox (F8).'] },
  { t: 'States', items: ['hover: primary shadow 3→5px and a surface2 fill; secondary — a surface fill and a 4-colour 1px accent ring; danger fills with danger, text on-danger; icon-btn — a surface2 fill (tonal and the window header’s — surface3).', 'pressed: shadow 1px (primary), fill surface2/border; icon-btn — surface3 (tonal and the window header’s — border); secondary text — muted-fg; danger — a danger fill, a 2px bg ring inside, text on-danger.', 'Text on a danger fill is --on-danger, light in every theme: fg in dark, bg in the light themes. Black on red does not read in any theme. The variable is declared per [data-theme] beside the tokens, as for the mascot: derived from the tokens, not a new token.', 'focus (Tab): a 2px focus ring — the token whose value is strong-muted in every theme — offset 2px. The mouse does not show the ring. strong-muted, not fg: the ring is a step lighter than the button text and does not fight it (the person, 17.11.2026), and on bg and on surfaces up to surface3 it is at least 8:1 in every theme. Rejected accent-blue-fg: a blue ring was lost on blue fills (primary aberration, the active tab, a direct segment) and on the blue visor frame; a neutral ring stands apart from any accent fill.', 'loading: a loader of 4 bars (accent-yellow / pink / blue / green) in place of the text, the button width does not change, clicks are blocked. In square icon-btn and secondary-icon — 3 bars (pink / blue / green): four would hit the edges.', 'stop (a proposal, #725): a run the button started is going and a press stops it — Ping all on every shell. In the icon’s 16 slot stands the gauge: a ring 16 across (stroke 2, its track in border) with the stop square 6 inside, both in the button’s text colour, so it follows hover, pressed and focus as the icon does and carries no hue. The arc is the share of the run done, links measured of the run’s total, drawn from the top; it eases forward 300 ms as results land and turns a lap in 2 s, so the waits between the dead servers’ timeout waves never read as stuck; before the first result a short arc of 8 % stands so the turn shows. Reduce motion: the arc stands from the top, grows in steps and does not turn. A labelled button reads «Stop» and holds the width of the wider of its two faces, so its neighbours do not move. The tooltip and the accessibility name carry the count: «Stop ping, 1,800 of 4,241». The button keeps every state of its resting self, since unlike loading it takes a press. A run that cannot be stopped (Update) keeps loading. Chosen on the live page design/explorations/725-ping-stop.html (2026-12-15) over a flowing four-colour border — the loudest thing on screen for a minute and more — and a filling plate, which reads as the pressed state; round 1’s still stop square 12 said neither that the run goes nor how far.', 'disabled: opacity 0.4, text muted-fg, cursor not-allowed, no hover.', 'copied — on an icon-btn and a secondary-icon with copy: after copying, the icon becomes check in accent-green for 1s, then returns. On a secondary compact with a label and copy (“Copy JSON”) only the icon changes the same way, and the label stays. There is no toast.'] },
  { t: 'Sizes and text', items: ['Phone and popup: height 40, padding 0 16; compact — 32, padding 0 12, label-s text (Tektur 500 12/16). Radius 8, icon 16, gap 8.', 'Desktop — the 32 grid: primary, secondary and danger 32, padding 0 12; compact 24, padding 0 8; secondary-icon 32. Tokens --control, --control-compact, --control-pad (S2, “By platform”).', 'icon-btn: on the phone 32 visible with a 48 hit zone — neighbours stand 16 apart and the zones meet; on desktop 28, and 24 in a table row or a field; tonal — 32 everywhere.', 'Text — label: Tektur 500 14/20; link — body-s with an underline. No caps, no full stop at the end.', 'A button the full popup width minus 16 + 4 px (room for the 3px shadow).', 'State changes 200ms ease.'] },
  { t: 'A label that does not fit', items: ['Approved 2026-12-22, #909. The label is measured at the text size and in the language in force; where it fits, nothing changes.', 'Two buttons side by side — a dialog’s answers, a sheet’s footer, Delete and Keep — stand one above the other, full width, 8 apart, as soon as one label does not fit its half on one line. The right one goes on top: the verb first, Cancel under it, as Continue and Not now stand (K45). Tab and a screen reader follow the order on screen.', 'A full-width button, a stacked one too, puts its label on further lines, between words, centred. No ellipsis on a button.', 'Every button keeps its label 4 clear of its edge above and below and grows from its own height: 40 up to a text size of 1.6, 48 at 2.0, 88 there with two lines. A secondary-icon beside it is a square of the same height. An icon stays 16, at the label’s left, on the button’s centre line.', 'The size never gives way: it is the one the person chose. At 320 and 2.0 no word of the six languages is wider than its button.', 'Rejected: two lines in each half — at 2.0 «Переключить» alone is wider than one; Cancel on top — the way out stands last everywhere else, nearest the thumb.'] } ] };

UIKIT.cards.F1 = () => <GridCard {...buttons} />;
