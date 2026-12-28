// Area: shared | F5 · Cards, list rows, navigation, messages: the bottom navigation pill, the ping (K8), select-server-btn, the
// warning in the content and the phone card's label and value row — replicas of the UI-kit's F5.

// ── F5 ──

const NAV_ITEMS = [
  { id: 'home', icon: 'home', label: 'Home' },
  { id: 'info', icon: 'mobiledata_arrows', label: 'Info' },
  { id: 'settings', icon: 'settings', label: 'Settings' },
];

// UI-kit F5 — bottom navigation pill: 56 tall, fully round, padding 8, gap 12; items 40 tall with
// a 24 icon, the active one a pill in accent-blue with its label (label-s), gap 8. `size` compact is
// the TV's (K32): 40 tall, padding 4, gap 8, items 32 with a 20 icon, so the navigation stays under
// the height of the mascot's visor it stands over. The kit's F5 card holds the same numbers in NAV_PILL.
// `focus` is the item the keyboard or the D-pad holds: the F1 ring round it, and its label shown, so a
// destination is named before it is chosen; an item that is not the active one takes a surface2 fill.
// `labelFollowsFocus` names one item at a time — the focused one while there is focus, else the active
// one, which keeps its fill and glyph — so the pill stays as wide as one label: the TV's navigation
// stands in its lead column, under the logo (K32).
const NAV_SIZE = {
  regular: { height: 56, padding: 8, gap: 12, item: 40, icon: 24 },
  compact: { height: 40, padding: 4, gap: 8, item: 32, icon: 20 },
};

// `dot` is the item that carries the unread dot (approved 2026-12-04, B-0651: Settings on the TV, where the notification
// centre is a section of Settings, K46): F8's bell dot, 8 in accent-pink, ringed 2 in the colour under it, at the
// glyph's top right corner.
function BottomNav({ active = 'home', focus = null, labelFollowsFocus = false, size = 'regular', dot = null }) {
  const geometry = NAV_SIZE[size];
  return (
    <div
      data-text-keeps-size
      style={{
        height: geometry.height,
        boxSizing: 'border-box',
        borderRadius: 999,
        background: 'var(--bg)',
        boxShadow: `${ring('var(--border)')}, 0 10px 14px 0 var(--overlay-inv)`,
        display: 'flex',
        gap: geometry.gap,
        padding: geometry.padding,
        alignItems: 'center',
        flexShrink: 0,
      }}
    >
      {NAV_ITEMS.map((item) => {
        const on = item.id === active;
        const focused = item.id === focus;
        return (
          <div
            key={item.id}
            style={{
              height: geometry.item,
              minWidth: geometry.item,
              boxSizing: 'border-box',
              borderRadius: 999,
              background: on ? 'var(--accent-blue-fg)' : focused ? 'var(--surface2)' : 'transparent',
              display: 'flex',
              gap: 8,
              padding: '0 12px',
              alignItems: 'center',
              justifyContent: 'center',
              color: on ? 'var(--bg)' : 'var(--fg)',
              ...(focused ? FOCUS_OUTLINE : null),
            }}
          >
            <span style={{ position: 'relative', display: 'inline-flex' }}>
              <Icon name={item.icon} size={geometry.icon} />
              {item.id === dot && (
                <span aria-hidden="true" style={{ position: 'absolute', top: -2, right: -2, width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)', boxShadow: `0 0 0 2px ${on ? 'var(--accent-blue-fg)' : focused ? 'var(--surface2)' : 'var(--bg)'}` }} />
              )}
            </span>
            {(labelFollowsFocus && focus ? focused : on || focused) && <span style={{ ...T.labelS, whiteSpace: 'nowrap' }}>{item.label}</span>}
          </div>
        );
      })}
    </div>
  );
}

// The app's ping_badge.dart thresholds, drawn by K8: low up to 150, medium up to 500, high above.
const PING_LEVELS = [
  { upTo: 150, color: 'var(--accent-green-fg)' },
  { upTo: 500, color: 'var(--warning-fg)' },
  { upTo: Infinity, color: 'var(--danger-fg)' },
];

const pingColor = (ms) => (ms == null ? 'var(--danger-fg)' : PING_LEVELS.find((level) => ms <= level.upTo).color);

// K8 — ping in code-s: the number in its level's colour, then «ms» in muted-fg; `unit` false is the
// advanced table's bare number. No measurement is «n/a» in danger.
function Ping({ ms, unit = true, style }) {
  return (
    <span style={{ ...T.codeS, color: pingColor(ms), whiteSpace: 'nowrap', flexShrink: 0, ...style }}>
      {ms == null ? 'n/a' : ms}
      {ms != null && unit && <span style={{ color: 'var(--muted-fg)' }}>ms</span>}
    </span>
  );
}

const SELECT_SERVER_SUB = { ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', display: 'flex', alignItems: 'center', gap: 4, minWidth: 0 };

// UI-kit F5 — select-server-btn, 56 tall: a card, so a fill and no ring — surface, radius 12 on the
// phone and 8 on the desktop (--round-card) — padding 8 12, gap 12. Flag 24×16, the server in the title role over the provider in body-s muted-fg, then the
// ping in its own slot. variant: desktop ends in an F1 secondary «Change» (32), mobile in the chevron
// 12 in 32. `auto` marks a server Auto picked, on both: vpn_lock 12 before the provider, gap 4.
// `balancing`: a balancer before the core names a node — vpn_lock 16 in fg holds the flag's slot, as
// on the Auto rows of K10 and K11. A server without a country holds it with `public` 16 in muted-fg.
function SelectServerBtn({ variant = 'desktop', title, flag, auto = false, balancing = false, provider, ping, hasPing = true, style }) {
  return (
    <div
      style={{
        height: 56,
        boxSizing: 'border-box',
        padding: '8px 12px',
        borderRadius: 'var(--round-card)',
        background: 'var(--surface)',
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        minWidth: 0,
        color: 'var(--fg)',
        ...style,
      }}
    >
      {flag && !balancing ? (
        <img src={flag} alt="" style={{ width: 24, height: 16, objectFit: 'cover', borderRadius: 4, flexShrink: 0 }} />
      ) : (
        <span style={{ width: 24, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name={balancing ? 'vpn_lock' : 'public'} size={16} color={balancing ? 'var(--fg)' : 'var(--muted-fg)'} />
        </span>
      )}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
        <span style={{ ...T.title, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
        <span style={SELECT_SERVER_SUB}>
          {auto && <Icon name="vpn_lock" size={12} color="var(--muted-fg)" />}
          <span style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}>{provider}</span>
        </span>
      </div>
      {hasPing && <Ping ms={ping} />}
      {variant === 'desktop' ? (
        <BtnSecondary label="Change" />
      ) : (
        <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />
        </span>
      )}
    </div>
  );
}

// UI-kit F5 — a warning in the content: accent-bg-yellow, the ring and the icon in warning-mark, the
// words in warning-fg; padding 12, radius 12, gap 8, warning 16 and the words in body-s. A warning is a
// few words.
function ContentWarning({ text, style }) {
  return (
    <div
      role="note"
      style={{
        boxSizing: 'border-box',
        padding: 12,
        borderRadius: 12,
        background: 'var(--accent-bg-yellow)',
        boxShadow: ring('var(--warning-mark)'),
        color: 'var(--warning-fg)',
        display: 'flex',
        alignItems: 'center',
        gap: 8,
        minWidth: 0,
        flexShrink: 0,
        ...style,
      }}
    >
      <Icon name="warning" size={16} color="var(--warning-mark)" />
      <span style={{ ...T.bodyS, flex: 1, minWidth: 0 }}>{text}</span>
    </div>
  );
}

// A label/value row of the phone card: 24, the label in label-s muted-fg, the value at the right edge.
function SummaryRow({ label, children }) {
  return (
    <div style={{ height: 24, display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, minWidth: 0 }}>
      <span style={{ ...T.labelS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>{label}</span>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 8, minWidth: 0 }}>{children}</div>
    </div>
  );
}

Object.assign(window, {
  SummaryRow,
  BottomNav,
  NAV_SIZE,
  Ping,
  pingColor,
  SelectServerBtn,
  ContentWarning,
});
