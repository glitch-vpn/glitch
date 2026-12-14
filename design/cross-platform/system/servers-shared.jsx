// Area: servers | K8–K12, K29 · What the servers' cards share: the picked green and the selected row, the flag, a row's options
// and their menu, the list row and its two lines, the rename field, the trailing slot, the Auto row, the servers
// a pool leaves out, and the cards' stages. Ping, Menu, Field and the buttons are the UI-kit's replicas (system/F*.jsx); the
// rows here and in the cards are what the screens are built from.

// The picked green of a control — a segment, a filter chip, the Automatic chip, the chosen rule type:
// accent-bg-green, its ring and its label in accent-green. A selected row is not a control and is never
// green (SELECTED_ROW).
const PICKED = { fill: 'var(--accent-bg-green)', ring: 'var(--accent-green-fg)', text: 'var(--accent-green-fg)' };

// A selected row or list item: a neutral fill above its container's hover, with no ring and no hue, kept
// as it is under the pointer. surface3 in both containers: a list on surface hovers surface2, one step
// below it; a table on bg hovers surface, and surface2 sits too close to surface in dark to tell the two
// apart, so the table takes surface3 as well. A row's checkbox, radio or trailing check stays as it is.
const SELECTED_ROW = 'var(--surface3)';

const FLAG_DIR = './assets/images/flags/';

// The flags are the app's rectangular 3:2 artwork (assets/images/sq-flags) with radius 4: 24 × 16 in the
// select-server-btn, 16 × 12 in rows.
// A server without a country (a config of the user's own, a name with no flag) holds the slot with the
// neutral `public` glyph in muted-fg: 16 in the 24 slot, 12 in the 16 one.
function Flag({ code, width = 16 }) {
  const height = width === 24 ? 16 : 12;
  if (!code) {
    return (
      <span style={{ width, height, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="public" size={height} color="var(--muted-fg)" />
      </span>
    );
  }
  return <img src={`${FLAG_DIR}${code}.png`} alt="" style={{ width, height, objectFit: 'cover', borderRadius: 4, flexShrink: 0 }} />;
}

// «Send to TV» (B-0559) opens K38's Send to TV with this config already chosen: a subscription's address goes, a
// server of the user's own its link. In the provider's options it stands after Details, the other item that acts in
// the app, and before Delete, last as always; Account and Support, which leave for the browser and come only with a
// link, keep the top, so the item does not move with them.
const SEND_TO_TV = { icon: 'send', label: 'Send to TV' };

const MENUS = {
  provider: [
    { icon: 'account_circle', label: 'Account' },
    { icon: 'help_center', label: 'Support' },
    { icon: 'info', label: 'Details' },
    SEND_TO_TV,
    { icon: 'delete_forever', label: 'Delete', danger: true },
  ],
  myConfig: [
    { icon: 'pencil', label: 'Rename' },
    { icon: 'share', label: 'Share' },
  ],
};

// The options of one server (F18, B-0471, B-0472), the same on the phone, the desktop and the tablet: the favourite in
// words, Check ping, and for a server of the user's own Rename, Edit config, Share, Send to TV and Delete, last in
// danger-fg: it opens F13 «Delete server?», then the toast «Server deleted» with Undo. The row's star does the first in
// one step; the menu says it in words, for a screen reader and for whoever does not read the glyph. Edit config
// (approved 2026-12-09 B-0691) stands after Rename: both change the server, the name and then what it connects to; it opens K7's
// config editor filled with the server's config (EditConfigBody). Send to TV follows Share: both hand the server on,
// Share to anyone by QR code or link, Send to TV to one TV of one's own, which cannot scan that code (B-0559); Share
// keeps the place it has had. A subscription's server has no Edit config: its next update would overwrite the edit.
const DELETE_SERVER = { icon: 'delete_forever', label: 'Delete', danger: true };
const EDIT_CONFIG = { icon: 'edit_note', label: 'Edit config' };
const [RENAME, SHARE] = MENUS.myConfig;

function serverMenu({ favourite = false, own = false } = {}) {
  return [
    { icon: favourite ? 'star' : 'star_outline', label: favourite ? 'Remove from favourites' : 'Add to favourites' },
    { icon: 'pulse', label: 'Check ping' },
    ...(own ? [RENAME, EDIT_CONFIG, SHARE, SEND_TO_TV, DELETE_SERVER] : []),
  ];
}

// The same options opened from the row itself — a long press on the phone and the tablet, a right click on the
// desktop — rather than from a ⋮: the F18 panel 4 under the row, right-aligned on its buttons; `up` where the
// container ends sooner than the panel (F18 place), 4 above the row.
function ServerMenu({ favourite = false, own = false, up = false }) {
  const place = up ? { bottom: 'calc(100% + 4px)', transformOrigin: 'bottom right' } : { top: 'calc(100% + 4px)', transformOrigin: 'top right' };
  return (
    <MenuPanel style={{ position: 'absolute', zIndex: 10, right: 8, ...place }}>
      {serverMenu({ favourite, own }).map((item) => (
        <MenuItem key={item.label} {...item} />
      ))}
    </MenuPanel>
  );
}

// A ⋮ at a row's right end would carry its menu past the container's edge, so the menu right-aligns.
const RIGHT_EDGE = { end: true };

// A row's hover and pressed step one surface above its container: the lists sit in the drawer and the
// sheet, which are surface (the UI-kit F5 card states); the advanced table sits on bg.
const LIST_TINT = { hover: 'var(--surface2)', pressed: 'var(--surface3)' };
const TABLE_TINT = { hover: 'var(--surface)', pressed: 'var(--surface2)' };

// A row has no ring in any state: a hover fill, and the selected row's SELECTED_ROW, which the pointer
// leaves as it is.
function rowLook(state, selected, tints) {
  if (selected) return { background: SELECTED_ROW, boxShadow: 'none' };
  return { background: tints[state] || 'transparent', boxShadow: 'none' };
}

const ROW_TITLE = { ...T.rowTitle, color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' };
const ROW_META = { ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };

// Simple and mobile lists use the row fill to show hover and selection. A second line can use the taller density.
function ChoiceListRow({ state = 'default', selected = false, height = LIST_ROW_TALL, children }) {
  return (
    <div
      style={{
        position: 'relative',
        height,
        boxSizing: 'border-box',
        padding: '0 12px',
        borderRadius: 12,
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        minWidth: 0,
        flexShrink: 0,
        color: 'var(--fg)',
        ...rowLook(state, selected, LIST_TINT),
      }}
    >
      {children}
    </div>
  );
}

function TwoLines({ title, sub }) {
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
      <span style={ROW_TITLE}>{title}</span>
      {sub}
    </div>
  );
}

// Proposal B-0675: a server's two lines with the ping on the name's line, at its right end, 12 after the name, so the
// protocol line under them runs the block's whole width, up to the row's actions. The name keeps the width it has beside
// a ping that stands in a column of its own, and the pings still align at the block's right edge from row to row.
function TwoLinesPingAbove({ title, ping, sub }) {
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
      <span style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <span style={{ ...ROW_TITLE, flex: 1, minWidth: 0 }}>{title}</span>
        {ping}
      </span>
      {sub}
    </div>
  );
}

// The F2 rename field in place of a row's text, focused; the row keeps its height, so the field
// drops its message line.
// `touch`: the phone's rename, its ✓ and × at the touch target's size beside the field (F2).
function RowRename({ value, touch = false }) {
  return <Field type="rename" state="focused" value={value} touch={touch} messageLine={false} style={{ flex: 1, minWidth: 0, width: 'auto' }} />;
}

// A list row whose list holds a ⋮ or a chevron ends in a 32 slot after the ping — ⋮, the chevron 12 or
// nothing — so the pings of Auto, the providers and the servers share one right edge. A list where no row
// has one (a provider's servers) leaves the slot out, and its pings stand at the row's padding.
function TrailingSlot({ children }) {
  return <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{children}</span>;
}

// The glyph and empty trailing slot align with the surrounding provider or server list (K39).
function AutoRow({ ping = 87, lead = 32, trailing = true, state, selected = false }) {
  return (
    <ChoiceListRow state={state} selected={selected} height={LIST_ROW}>
      <span style={{ width: lead, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="vpn_lock" size={16} />
      </span>
      <span style={{ ...ROW_TITLE, flex: 1, minWidth: 0 }}>Auto</span>
      <Ping ms={ping} />
      {trailing === true ? <TrailingSlot /> : trailing ? <span style={{ width: trailing, flexShrink: 0 }} /> : null}
    </ChoiceListRow>
  );
}

// K10 / K12 — what a pool leaves out. Under Auto across all providers one engine runs the whole pool and
// the links it cannot carry are left out; the count sits under the Auto row as a plain line, the links by
// name open under it. Not a card or a warning: a secondary fact, body-s muted-fg, like a note in the
// content. `list` (simple, phone) is a 32 line in the Auto row's columns with the F19 glyph at the right
// (keyboard_arrow_up 12 opened, keyboard_arrow_down collapsed) in the 32 trailing slot; `table` (advanced) is the
// same line in the group head's columns, the chevron at the left in 32. A left-out link is a 32 line: flag
// 16, the name in body-s strong-muted, the K8 protocol line at the right. Draft copy, pending the person.

const leftOutCount = (n) => `${n} ${n === 1 ? 'server' : 'servers'} left out`;

// The advanced table's columns and the gap between them (K12), which the left-out lines under its Auto line keep.
const TABLE_GAP = 24;
const [SERVER_COLUMN, PING_COLUMN, PROTOCOL_COLUMN, UPDATED_COLUMN] = TABLE_COLUMNS.map((c) => c.width);

const LEFT_OUT_LINE = 32;

// `focus` names the line the D-pad is on, where the lines are D-pad stops (the TV's alternative, TV169): surface2 and
// the ring, as any TV row.
function LeftOutLines({ servers, variant, focus = null }) {
  const table = variant === 'table';
  return servers.map((s) => (
    <div key={s.name} style={{ height: LEFT_OUT_LINE, boxSizing: 'border-box', padding: table ? '0 16px 0 8px' : '0 12px', display: 'flex', alignItems: 'center', gap: table ? TABLE_GAP : 12, minWidth: 0, flexShrink: 0, ...(focus === s.name ? { borderRadius: 12, background: 'var(--surface2)', ...FOCUS_OUTLINE } : null) }}>
      <div style={{ flex: table ? `0 1 ${SERVER_COLUMN}px` : 1, minWidth: 0, display: 'flex', alignItems: 'center', gap: table ? 8 : 12 }}>
        <span style={{ width: table ? 16 : 32, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
          <Flag code={s.flag} />
        </span>
        <span style={{ ...T.bodyS, color: 'var(--strong-muted)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 }}>{s.name}</span>
      </div>
      {table && <span style={{ width: PING_COLUMN, flexShrink: 0 }} />}
      <span style={{ width: table ? PROTOCOL_COLUMN : undefined, flexShrink: 0, display: 'flex', justifyContent: table ? 'flex-start' : 'flex-end', minWidth: 0 }}>
        <ProtocolLine {...s.protocol} />
      </span>
      {!table && <span style={{ width: 32, flexShrink: 0 }} />}
      {table && <span style={{ width: UPDATED_COLUMN + TABLE_GAP + TABLE_ACTIONS, flexShrink: 0 }} />}
    </div>
  ));
}

// `count` is the section's size where only some of its lines are drawn; `focused` the D-pad on the line (TV: surface2
// and the ring, K32).
function LeftOut({ servers = LEFT_OUT, count = servers.length, expanded = false, variant = 'list', state, focused = false }) {
  const table = variant === 'table';
  const glyph = table ? (expanded ? 'keyboard_arrow_down' : 'arrow_forward_ios') : expanded ? 'keyboard_arrow_up' : 'keyboard_arrow_down';
  const chevron = (
    <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <Icon name={glyph} size={12} color="var(--muted-fg)" />
    </span>
  );
  const tint = LIST_TINT[state] || 'transparent';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <div style={{ height: LEFT_OUT_LINE, boxSizing: 'border-box', padding: table ? '0 16px 0 0' : '0 12px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: table ? 0 : 12, background: focused ? 'var(--surface2)' : state ? (table ? TABLE_TINT[state] : tint) : 'transparent', ...(focused ? FOCUS_OUTLINE : null) }}>
        {table && chevron}
        {!table && <span style={{ width: 32, flexShrink: 0 }} />}
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flex: 1, minWidth: 0 }}>{leftOutCount(count)}</span>
        {!table && chevron}
      </div>
      {expanded && <LeftOutLines servers={servers} variant={variant} />}
    </div>
  );
}

const SURFACE_STAGE = { background: 'var(--surface)' };
const DRAWER_BODY = 504;
const SHEET_BODY = 358;
const TABLE_INNER = 648;

const specRow = (label, cell) => ({ label, cells: [cell] });

const LIST_STATES = ['default', 'hover', 'pressed'];

const drawerStage = (child) => <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}>{child}</Stage>;
const sheetStage = (child) => <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}>{child}</Stage>;

const serverTableStage = (child) => <Stage platform="desktop" width={TABLE_INNER + 24} padding={12}>{child}</Stage>;

Object.assign(window, {
  TABLE_GAP,
  SERVER_COLUMN,
  PING_COLUMN,
  PROTOCOL_COLUMN,
  UPDATED_COLUMN,
  PICKED,
  SELECTED_ROW,
  FLAG_DIR,
  Flag,
  MENUS,
  serverMenu,
  EDIT_CONFIG,
  ServerMenu,
  RIGHT_EDGE,
  TABLE_TINT,
  ROW_TITLE,
  ROW_META,
  ChoiceListRow,
  TwoLines,
  TwoLinesPingAbove,
  RowRename,
  TrailingSlot,
  AutoRow,
  LeftOut,
  LeftOutLines,
  SURFACE_STAGE,
  DRAWER_BODY,
  SHEET_BODY,
  TABLE_INNER,
  specRow,
  drawerStage,
  sheetStage,
  LIST_STATES,
  rowLook,
  serverTableStage,
});
