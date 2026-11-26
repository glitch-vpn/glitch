// Area: shared | F3 · Toggler, checkbox and radio — replicas of the UI-kit's F3 the app's frames use.

// ── F3 ──

// UI-kit F3 — toggler 36 × 20, fully round, no hue: the knob 16, inset 2. Off is no fill, a 1px muted-fg
// ring and a muted-fg knob at the left; on is an fg track with a bg knob at the right. Hover lifts the
// ring, or the on track, one step to strong-muted. state: calm | hover | focus | disabled.
function Toggle({ on = false, state = 'calm', style }) {
  const ink = state === 'hover' ? 'var(--strong-muted)' : on ? 'var(--fg)' : 'var(--muted-fg)';
  return (
    <div
      role="switch"
      data-ctl="toggle"
      aria-checked={on}
      style={{
        width: 36,
        height: 20,
        padding: 2,
        boxSizing: 'border-box',
        borderRadius: 999,
        background: on ? ink : 'transparent',
        boxShadow: on ? 'none' : ring(ink),
        display: 'flex',
        justifyContent: on ? 'flex-end' : 'flex-start',
        flexShrink: 0,
        opacity: state === 'disabled' ? 0.4 : 1,
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      <div style={{ width: 16, height: 16, borderRadius: 999, background: on ? 'var(--bg)' : ink }} />
    </div>
  );
}

// UI-kit F3 — checkbox 16, radius 4, no fill: off is a 1px fg ring, on the ring and the check 12 in
// accent-green. state: calm | hover | focus | disabled.
function Checkbox({ on = false, state = 'calm', style }) {
  return (
    <div
      role="checkbox"
      aria-checked={on}
      style={{
        width: 16,
        height: 16,
        boxSizing: 'border-box',
        borderRadius: 4,
        boxShadow: ring(on ? 'var(--accent-green-fg)' : 'var(--fg)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        opacity: state === 'disabled' ? 0.4 : 1,
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      {on && <Icon name="check" size={12} color="var(--accent-green-fg)" />}
    </div>
  );
}

// UI-kit F3 — radio 16, the checkbox's sibling for one choice of a set: a circle with no fill; off is a
// 1px fg ring, on the ring and a dot 8 in accent-green. It leads every choice row, so a choice nobody has
// picked still reads as one to tap. state: calm | hover | focus | disabled.
function Radio({ on = false, state = 'calm', style }) {
  return (
    <div
      aria-hidden="true"
      style={{
        width: 16,
        height: 16,
        boxSizing: 'border-box',
        borderRadius: '50%',
        boxShadow: ring(on ? 'var(--accent-green-fg)' : 'var(--fg)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        opacity: state === 'disabled' ? 0.4 : 1,
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      {on && <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--accent-green-fg)' }} />}
    </div>
  );
}

Object.assign(window, {
  Toggle,
  Checkbox,
  Radio,
});
