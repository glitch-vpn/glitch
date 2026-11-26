// Area: shared | F18 · The ⋮ menu: its items, panel and placement — the replica of the UI-kit's F18.

// ── F18 ──

const MENU_ITEM_LOOK = {
  calm: {},
  hover: { background: 'var(--surface3)' },
  pressed: { background: 'var(--border)' },
  focus: FOCUS_OUTLINE,
};

const MENU_GAP = 4;
const MENU_ANCHOR = 32;

// An item is 48 on the phone and 32 on the desktop's grid: twice the platform's control height less 32.
// The UI-kit card F18 draws both heights from its generator (tool/design/cards/f18.py).
const MENU_ITEM_HEIGHT = 'calc(2 * var(--control) - 32px)';

// UI-kit F18 — a menu item, 48 tall on the phone and 32 on the desktop, padding 0 12, radius 8: a 16 icon, gap 12, the label in label
// 14/20. state: calm | hover | pressed | focus. `danger` paints icon and label (always the last item,
// and it opens an F13 dialog); `checked` is the current choice, a trailing check in accent-green.
function MenuItem({ icon, label, danger = false, checked = false, state = 'calm' }) {
  const tone = danger ? 'var(--danger-fg)' : 'var(--fg)';
  return (
    <div
      role="menuitem"
      style={{
        height: MENU_ITEM_HEIGHT,
        boxSizing: 'border-box',
        padding: '0 12px',
        borderRadius: 8,
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        color: tone,
        ...MENU_ITEM_LOOK[state],
      }}
    >
      {icon && <Icon name={icon} size={16} />}
      <span style={{ ...T.label, flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{label}</span>
      {checked && <Icon name="check" size={16} color="var(--accent-green-fg)" />}
    </div>
  );
}

// The F18 panel on its own: surface2, 1px border ring, radius 12, padding 4, no shadow, 160–280 wide
// and hugging its items. The ⋮ menu places it under its anchor; a field's suggestions and a chip's menu
// place it under themselves.
function MenuPanel({ children, style }) {
  return (
    <div
      role="menu"
      style={{
        width: 'max-content',
        minWidth: 160,
        maxWidth: 280,
        boxSizing: 'border-box',
        padding: 4,
        borderRadius: 12,
        background: 'var(--surface2)',
        boxShadow: ring('var(--border)'),
        display: 'flex',
        flexDirection: 'column',
        ...style,
      }}
    >
      {children}
    </div>
  );
}

// UI-kit F18 — menu ⋮. The anchor is `more_vert` 16 in a 32 box, muted while its menu is open. The
// panel opens 4 under it, left-aligned; anchor says where it went instead: { up } when there is no room
// below, { end } when it would cross the container's right edge. Panel: surface2, 1px border ring,
// radius 12, padding 4, no shadow, 160–280 wide and hugging its items.
// items: [{ icon, label, danger, checked, state }].
function Menu({ items = [], anchor = {}, open = true }) {
  const { up = false, end = false } = anchor;
  return (
    <div style={{ position: 'relative', width: MENU_ANCHOR, height: MENU_ANCHOR, flexShrink: 0 }}>
      <span style={{ width: MENU_ANCHOR, height: MENU_ANCHOR, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="more_vert" size={16} color={open ? 'var(--muted-fg)' : 'var(--fg)'} />
      </span>
      {open && (
        <MenuPanel
          style={{
            position: 'absolute',
            zIndex: 10,
            [up ? 'bottom' : 'top']: MENU_ANCHOR + MENU_GAP,
            [end ? 'right' : 'left']: 0,
            transformOrigin: `${up ? 'bottom' : 'top'} ${end ? 'right' : 'left'}`,
          }}
        >
          {items.map((item) => (
            <MenuItem key={item.label} {...item} />
          ))}
        </MenuPanel>
      )}
    </div>
  );
}

Object.assign(window, {
  MenuItem,
  MenuPanel,
  Menu,
  MENU_ITEM_HEIGHT,
});
