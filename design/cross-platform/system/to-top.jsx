// Area: servers | K42, K12 · Back to top: the round button a long list shows once it is scrolled deep, floating over the list's
// foot. Its rules: cards/K42-to-top.rules.md.

const TO_TOP_GAP = 16;

const TO_TOP_LOOK = {
  calm: { background: 'var(--bg)', boxShadow: `${ring('var(--border)')}, 0 10px 14px 0 var(--overlay-inv)` },
  hover: { background: 'var(--surface2)', boxShadow: `${ring('var(--divider)')}, 0 10px 14px 0 var(--overlay-inv)` },
  pressed: { background: 'var(--surface3)', boxShadow: `${ring('var(--divider)')}, 0 10px 14px 0 var(--overlay-inv)` },
};

// The button: a circle of --control, 40 on a touch shell and 32 on the desktop, in the bottom bar's look — bg, a border ring,
// the pill's shadow — as Play has where it floats over the page. arrow_upward 16 in fg. On a touch shell its hit area is 48.
function ToTopBtn({ state = 'calm' }) {
  return (
    <span
      data-ctl="button"
      aria-label="Back to top"
      title="Back to top"
      style={{ position: 'relative', width: 'var(--control)', height: 'var(--control)', boxSizing: 'border-box', borderRadius: 999, display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, color: 'var(--fg)', ...TO_TOP_LOOK[state === 'focus' ? 'calm' : state], ...(state === 'focus' ? FOCUS_OUTLINE : null) }}
    >
      <Icon name="arrow_upward" size={16} />
    </span>
  );
}

// Its place: centred on the list, `gap` over what ends it — the bottom bar's pill (`over` the bar's height with its padding
// left out) or the panel's foot. The nearest positioned box is the list's own width.
function ToTopFloat({ over = 0, gap = TO_TOP_GAP, state }) {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: over + gap, display: 'flex', justifyContent: 'center', pointerEvents: 'none', zIndex: 4 }}>
      <ToTopBtn state={state} />
    </div>
  );
}

Object.assign(window, { ToTopBtn, ToTopFloat, TO_TOP_GAP });
