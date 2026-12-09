// F3 — the toggler, the checkbox and the radio in their states.

const { cell, rowc, GridCard } = UIKIT.grid;

// No hue: off is a muted-fg ring and knob on no fill, on an fg track with a bg knob; hover lifts the ring, or
// the on track, one step to strong-muted.
const tgInk = (on, st) => (st === 'hover' ? 'var(--strong-muted)' : on ? 'var(--fg)' : 'var(--muted-fg)');
const tg = (on, st) => cell({ isToggle: true, track: on ? tgInk(on, st) : 'transparent', ring: on ? '' : tgInk(on, st), knob: on ? 'var(--bg)' : tgInk(on, st), j: on ? 'flex-end' : 'flex-start', ol: st === 'focus' ? '2px solid var(--focus)' : 'none', op: st === 'disabled' ? 0.4 : 1, hasCap: true, cap: (on ? 'on · ' : 'off · ') + st, mh: '48px' });
const ck = (on, st) => cell({ isCheck: true, bg: 'transparent', ring: on ? 'var(--accent-green-fg)' : 'var(--fg)', icon: 'check', ic: on ? 'var(--accent-green)' : 'transparent', ol: st === 'focus' ? '2px solid var(--focus)' : 'none', op: st === 'disabled' ? 0.4 : 1, hasCap: true, cap: (on ? 'on · ' : 'off · ') + st, mh: '40px' });
// As Radio in cross-platform/system/F3-toggles.jsx draws it: a 16 circle with no fill, off a 1px fg ring, on the ring
// and a dot 8 in accent-green; hover changes nothing, as on the checkbox.
const radioDot = (on, st) => (
  <div style={{ width: 16, height: 16, boxSizing: 'border-box', borderRadius: '50%', boxShadow: `inset 0 0 0 1px ${on ? 'var(--accent-green-fg)' : 'var(--fg)'}`, outline: st === 'focus' ? '2px solid var(--focus)' : 'none', outlineOffset: 2, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
    {on && <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--accent-green)' }} />}
  </div>
);
const rd = (on, st) => cell({ isNode: true, node: radioDot(on, st), op: st === 'disabled' ? 0.4 : 1, hasCap: true, cap: (on ? 'on · ' : 'off · ') + st, mh: '40px' });
const tStates = ['calm', 'hover', 'focus', 'disabled'];
const toggleCells = [rowc('toggler'), ...tStates.map((s) => tg(false, s)), rowc(''), ...tStates.map((s) => tg(true, s)), rowc('checkbox'), ...tStates.map((s) => ck(false, s)), rowc(''), ...tStates.map((s) => ck(true, s)), rowc('radio'), ...tStates.map((s) => rd(false, s)), rowc(''), ...tStates.map((s) => rd(true, s))];

const toggles = { w: '620px', cols: '88px repeat(4,1fr)', cells: toggleCells, rcols: '1fr', rules: [{ t: 'Behaviour', items: ['Toggler 36×20, radius full, knob 16 with inset 2, no hue: off — no fill, a 1px muted-fg ring, a muted-fg knob on the left; on — an fg track, a bg knob on the right. Togglers stack in Settings and routing — low and monochrome, so they do not pull attention off the rows.', 'hover — the off ring and the on track step to strong-muted. focus — a 2px focus ring (strong-muted) with offset 2: an on toggler’s track is fg, the ring a step lighter, and a gap of 2 in the background colour sits between them. disabled — 0.4.', 'Checkbox 16, radius 4, no fill: off — a 1px fg ring; on — ring and check in accent-green.', 'Radio 16, a circle with no fill — one choice from a set: off — a 1px fg ring; on — an accent-green ring and an 8 dot of accent-green in the centre. It stands first in a choice row (K10 choice, K16 ChoiceRow), so a choice nobody has made yet still reads as pressable. focus and disabled — as the checkbox.', 'Toggle by clicking the whole settings row, not only the toggler.', 'Press and toggle motion — F16.','The allow list and the block list exclude each other: turning one on turns the other off.', '2FA: turning it on opens the setup tab, turning it off opens a sheet with the code field (F15).'] }] };

UIKIT.cards.F3 = () => <GridCard {...toggles} />;
