// Area: info | K22–K25, K31 · What Info's cards share: the type and the measures of the Info page, its tabs, the toolbar strip
// and its stream actions, a table's head and body, the phone's list and row, and the cards' stages. The buttons,
// the search, the segmented control, the tab strip and the setting card are the replicas and K cards they are
// named after; nothing here knows its window.

const INFO_ONE_LINE = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };
const INFO_LABEL = { ...T.labelS, color: 'var(--muted-fg)' };
const INFO_OVERLINE = { ...T.overline, color: 'var(--muted-fg)' };
const INFO_NOTE = { ...T.bodyS, color: 'var(--muted-fg)' };
const INFO_CODE = { ...T.codeS, color: 'var(--fg)' };
const STRIP_LINE = 'inset 0 -1px 0 0 var(--border)';

// The advanced Info page on the desktop's 32 grid: the connection strip 48, whose one line of 16 stands 16 under the
// window header, as far as from the page's left edge; the toolbar 48 round its 32 controls.
const STRIP_HEIGHT = 48;
// The strip in two lines of 24, padding 12 above and below, where one line does not hold its slots (B-0632).
const STRIP_TWO_LINES = 72;
const TOOLBAR_HEIGHT = 48;
const TOOLBAR_CONTROL = 32;

// The phone's column: 390 less the 16 screen edges.
const INFO_PHONE_COLUMN = 358;

const NO_VALUE = <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>-</span>;

// The tabs of the advanced Info page, drawn by K13's tab strip.
const INFO_TABS = [
  { id: 'logs', icon: 'clarify', label: 'Logs' },
  { id: 'inspector', icon: 'category_search', label: 'Routing Inspector' },
];

// ── Shared by K23 and K24: the toolbar strip, its stream actions, the table head and a row's look ──

// advanced: one 48 strip, padding 0 16, a 1 px border line under it, every control 32 on its centre line,
// 12 apart: the level, the search, the icon-btns in a 32 box and Clear at the desktop's control size. The phone's toolbar stacks its lines 12 apart in the same padding and line; its search has a
// line of its own, across the column, and the stream actions go into the screen's header. `wrap`: the desktop's
// strip in two lines, each the 48 band of the one-line strip — padding 8 16, the lines 16 apart (K24's short line).
function ToolbarStrip({ phone = false, wrap = false, children }) {
  const stacked = phone || wrap;
  return (
    <div
      style={{
        boxSizing: 'border-box',
        padding: phone ? '12px 16px' : wrap ? '8px 16px' : '0 16px',
        height: stacked ? undefined : TOOLBAR_HEIGHT,
        display: 'flex',
        flexDirection: stacked ? 'column' : 'row',
        alignItems: stacked ? 'stretch' : 'center',
        gap: wrap ? 16 : 12,
        boxShadow: STRIP_LINE,
        flexShrink: 0,
        minWidth: 0,
      }}
    >
      {children}
    </div>
  );
}

function ToolbarLine({ children }) {
  return <div style={{ height: TOOLBAR_CONTROL, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>{children}</div>;
}

// A ghost icon-btn takes the toolbar's control box, so every control of the line is one height.
const TOOLBAR_ICON_BTN = { width: TOOLBAR_CONTROL, height: TOOLBAR_CONTROL };

// Pause holds the stream (play_arrow resumes it), Clear empties the list — no dialog, Share opens K31 over the
// list: a preview of what leaves, then Copy or the system's share sheet.
function StreamActions({ paused = false }) {
  return (
    <>
      <IconBtn icon={paused ? 'play_arrow' : 'pause'} style={TOOLBAR_ICON_BTN} />
      <BtnSecondary icon="delete_forever" label="Clear" />
      <IconBtn icon="share" style={TOOLBAR_ICON_BTN} />
    </>
  );
}

// The phone's stream actions, in the screen header (ScreenHeader `actions`): three F1 icon-btns 32, 8
// apart — pause, clear (delete_forever) and share; they do what the desktop's do.
function PhoneStreamActions({ paused = false }) {
  return (
    <>
      <IconBtn icon={paused ? 'play_arrow' : 'pause'} />
      <IconBtn icon="delete_forever" />
      <IconBtn icon="share" />
    </>
  );
}

// `disabled`: the Routing Inspector before its first recording (K24), at F1's 0.4.
function ToolbarSearch({ placeholder, value, disabled = false }) {
  return <Field type="search" size="compact" placeholder={placeholder} value={value} state={value ? 'filled' : 'default'} style={{ flex: '1 1 0', minWidth: 0, opacity: disabled ? 0.4 : 1 }} />;
}

// The room between a record row's edge and its text. The TV, whose page has no plate-wide controls over the table to line
// up with, sets --record-pad to 16 on its own.
const RECORD_PAD = 'var(--record-pad, 8px)';

// A table's head: 24, the rows' own padding, overline muted-fg, a 1 px border line under it.
function TableHeadLine({ columns, gap, template }) {
  return (
    <div style={{ height: 24, boxSizing: 'border-box', padding: `0 ${RECORD_PAD}`, display: 'grid', gridTemplateColumns: template, gap, alignItems: 'center', boxShadow: STRIP_LINE, flexShrink: 0 }}>
      {columns.map((label) => (
        <span key={label} style={{ ...INFO_OVERLINE, ...INFO_ONE_LINE }}>{label}</span>
      ))}
    </div>
  );
}

// state: default (on bg) | hover (surface) | selected (SELECTED_ROW, no ring). The height never changes.
const RECORD_LOOK = {
  default: { background: 'transparent', boxShadow: 'none' },
  hover: { background: 'var(--surface)', boxShadow: 'none' },
  selected: { background: SELECTED_ROW, boxShadow: 'none' },
};

// A table's body: the head, 8, then the rows with no gap, the whole inset the page's 16, so a row's fill stands under the
// toolbar's controls, edge to edge, and its text 8 inside it, as in the servers table (K12). The rows scroll
// under the head; nothing scrolls sideways.
function RecordTable({ head, children }) {
  const scroller = React.useRef(null);
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, minWidth: 0, boxSizing: 'border-box', padding: '8px 16px 0', display: 'flex', flexDirection: 'column', gap: 8 }}>
      {head}
      <div ref={scroller} style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none', display: 'flex', flexDirection: 'column' }}>{children}</div>
      <OverStatusBar scroller={scroller} />
    </div>
  );
}

// The phone's list: rows with no gap, scrolling, ending in the floating navigation's room.
function PhoneRecordList({ children, bottom = 0 }) {
  return <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0, paddingBottom: bottom }}>{children}</div>;
}

// A phone row: 48, padding 8 12, radius 12, two code-s lines.
function PhoneRecord({ state = 'default', top, bottom }) {
  return (
    <div style={{ height: 48, boxSizing: 'border-box', padding: '8px 12px', borderRadius: 12, display: 'flex', flexDirection: 'column', justifyContent: 'center', minWidth: 0, flexShrink: 0, ...RECORD_LOOK[state] }}>
      <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>{top}</div>
      <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>{bottom}</div>
    </div>
  );
}

const rowState = (i, selected, hover) => (i === selected ? 'selected' : i === hover ? 'hover' : 'default');

// advanced: the inline column right of the table — 344, a 1 px border line on its left (inset), no fill,
// no scrim; the table beside it narrows to 780 and stays live.
const DETAILS_COLUMN = 344;

// The advanced window less the rail: 1180 − 56.
const ADVANCED_BODY = 1124;
// Beside the 344 details column the table keeps 1124 − 344.
const NARROW_TABLE = ADVANCED_BODY - DETAILS_COLUMN;
// The simple window less the rail: 744 − 56. No details column stands beside its table: a record opens in the F12
// drawer (K25, B-0632).
const SIMPLE_BODY = SIMPLE_WINDOW - 56;
const infoPhoneStage = (child, height) => (
  <Stage width={INFO_PHONE_COLUMN + 32} height={height} padding={16}>
    {child}
  </Stage>
);
const tableStage = (width, height, child) => (
  <Stage platform="desktop" width={width} height={height} style={{ display: 'flex', flexDirection: 'column' }}>
    {child}
  </Stage>
);

Object.assign(window, {
  INFO_LABEL,
  INFO_OVERLINE,
  INFO_CODE,
  STRIP_LINE,
  STRIP_HEIGHT,
  STRIP_TWO_LINES,
  RECORD_PAD,
  TOOLBAR_CONTROL,
  INFO_PHONE_COLUMN,
  NO_VALUE,
  INFO_TABS,
  ToolbarStrip,
  ToolbarLine,
  TOOLBAR_ICON_BTN,
  StreamActions,
  PhoneStreamActions,
  ToolbarSearch,
  TableHeadLine,
  RecordTable,
  PhoneRecordList,
  PhoneRecord,
  rowState,
  DETAILS_COLUMN,
  ADVANCED_BODY,
  NARROW_TABLE,
  SIMPLE_BODY,
  infoPhoneStage,
  tableStage,
  INFO_ONE_LINE,
  INFO_NOTE,
  RECORD_LOOK,
});
