// Area: settings | K13–K21 · What the settings cards share: the text styles of a setting row, the lead icon and the chevron, a list
// of field rows, the columns and stages the cards are drawn in, the routing rule helpers the desktop tabs and the
// phone's screens both read, and the small pieces of their lists and panels — a section, a chip, a choice row
// and list, a country's mark. Each card's own pieces are in its file under cards/.

// ── Shared text ──

// A setting's or a list row's title is the row-title role, Fira Sans 500 14/20: Tektur stays on buttons,
// tabs and titles.
const SET_LABEL = { ...T.rowTitle, color: 'var(--fg)' };
const SET_DESCRIPTION = { ...T.bodyS, color: 'var(--muted-fg)' };
const SET_WARNING = { ...T.bodyS, color: 'var(--warning-fg)' };
const SET_DANGER = { ...T.bodyS, color: 'var(--danger-fg)' };
const SET_OVERLINE = { ...T.overline, color: 'var(--muted-fg)' };
const SET_TITLE = { ...T.title, color: 'var(--fg)' };
const ONE_LINE = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };

// A setting's explanatory lines: the description in muted-fg, then a warning in warning-fg or a
// danger note in danger, each its own line.
function SettingNotes({ description, warning, danger }) {
  if (!description && !warning && !danger) return null;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      {description && <span style={SET_DESCRIPTION}>{description}</span>}
      {warning && <span style={SET_WARNING}>{warning}</span>}
      {danger && <span style={SET_DANGER}>{danger}</span>}
    </div>
  );
}

// An icon 16 centred in a 32 box: the lead of a setting row, a card header and a section card.
function SettingsLeadIcon({ name, color = 'var(--fg)' }) {
  return (
    <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <Icon name={name} size={16} color={color} />
    </span>
  );
}

// The chevron 12 in a 32 slot that ends a link, a collapsed and an expanded card: › opens elsewhere,
// ⌄ expands in place, ⌃ collapses it again.
const CHEVRON = { link: 'arrow_forward_ios', collapsed: 'keyboard_arrow_down', expanded: 'keyboard_arrow_up' };

function SettingsChevron({ kind = 'link' }) {
  return (
    <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <Icon name={CHEVRON[kind]} size={12} color="var(--fg)" />
    </span>
  );
}

const HWID_DESCRIPTION = 'Lets providers enforce device limits';

// ── A list of field rows ──

// A row whose value is a field (a check address, a DNS record): the field, and on its first line the F1
// ghost icon-btn that removes the row, 8 from it, centred on the field's first 32 line. `remove` is that
// icon — delete_forever on the desktop, always there, a ghost icon-btn with its 16 glyph; close (×) on the
// phone, and only in the list's Edit mode: a dense ghost icon-btn 24 with a 12 glyph in muted-fg, as the
// toast's ×, centred in the phone icon-btn's 32 slot so its 48 hit area stays, which narrows the field by
// the 40 it takes; null on the phone outside the mode, where the field keeps the whole column (F2, «Width
// and wrap»: 334 in a 358 card or tall row). The field keeps its message line either way.
function RemovableField({ remove, children }) {
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, minWidth: 0 }}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>{children}</div>
      {remove === 'close' && (
        <span style={{ width: 'var(--icon-btn)', height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)' }} />
        </span>
      )}
      {remove && remove !== 'close' && <IconBtn icon={remove} style={{ marginTop: 'calc((32px - var(--icon-btn)) / 2)' }} />}
    </div>
  );
}

// The phone list's Edit mode, opened from its group's header: «Edit», and «Done» while the mode lasts —
// it switches a mode and goes nowhere, so it is the F1 secondary compact (32), the kit's quietest text
// button, not a link. × removes a row at once, with K16's undo toast and no dialog.
function ListEditButton({ editing = false }) {
  return <BtnSecondary label={editing ? 'Done' : 'Edit'} size="compact" />;
}

// ── Columns and stages ──

const CONTROL_COLUMN = 360;
// A list row by platform, read off the control token: 48 on the phone, 40 on the desktop's 32 grid
// (--control + 8); with a second line 56 and 48. Phone rows stand 8 apart, desktop rows 0, divided by
// their own padding (--control − 32). Hover is a fill; no ring.
const LIST_ROW = 'calc(var(--control) + 8px)';
const LIST_ROW_TALL = 'calc(var(--control) + 16px)';
const LIST_GAP = 'calc(var(--control) - 32px)';
// A card is a fill and no ring — one cue per container: surface, radius 12 on the phone and 8 on the
// desktop (--round-card).
const CARD = { boxSizing: 'border-box', borderRadius: 'var(--round-card)', background: 'var(--surface)', color: 'var(--fg)', minWidth: 0 };
const SET_SURFACE = { background: 'var(--surface)' };
// The desktop Settings pages — General, Connection, Routing in Standard, About — are one 656 column at the
// page's left edge, in the simple and the advanced window alike: the simple window's body less 16 either side.
const SETTINGS_COLUMN = 656;
// The advanced window's body less the same 16 either side.
const DESKTOP_ADVANCED_BODY = 1092;
const PHONE_COLUMN = 358;
const SET_DRAWER_BODY = 504;
const STAGE_SIMPLE = SETTINGS_COLUMN + 32;

const stageFor = (width, child, padding = 16, height) => (
  <Stage width={width} height={height} padding={padding}>
    {child}
  </Stage>
);

// The same stage in the desktop scope of the tokens, for a specimen of a desktop tab.
const desktopStageFor = (width, child, padding = 16, height) => (
  <Stage platform="desktop" width={width} height={height} padding={padding}>
    {child}
  </Stage>
);

// ── Routing rules ──

const OUTCOME_TAG = { proxy: 'Through VPN', direct: 'Bypass VPN', reject: 'Block' };

// A site or an app lives in one routing list at a time: adding one the opposite list holds moves it, and
// the picker and the field say so as a warning.
const movesHere = (list) => `Moves from ${OUTCOME_TAG[list]}`;

// The core's prefixes. A bare IP or CIDR is ip/cidr, a bare host a domain suffix.
const RULE_PREFIXES = ['domain', 'full', 'keyword', 'regexp', 'geosite', 'geoip', 'process'];

function parsedKind(text) {
  const prefix = RULE_PREFIXES.find((p) => text.startsWith(`${p}:`));
  if (prefix) return prefix;
  return /^[\d.:/]+$/.test(text) ? 'ip/cidr' : 'domain';
}

const RULE_CELL = { ...T.codeS, color: 'var(--fg)', ...ONE_LINE };

// A rule's value read back: never cut, it wraps at its tokens' edges (breakAtTokens) and its row grows.
const RULE_VALUE = { ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP, minWidth: 0 };

// An app's icon: the installed app's own artwork, clipped to a circle — 32 in the picker (K18), 24 in
// Standard's rows and a provider's rule lines (K16), 16 before the value of an app rule in Advanced's
// table and the phone's rule row (K16, K21). The artwork is the app's, the same in every theme. Until it
// arrives, and for an app that has none or is not installed, the fallback: a surface3 disc with a border
// ring and the App kind's grid_view in muted-fg — 16 in the 32, 12 in the 24, none in the 16.
// APP_ART is made-up stand-in artwork for the pages, a brand colour and a glyph, never a real logo.
const APP_ART = {
  Telegram: { tint: 'var(--brand-blue)', glyph: 'send' },
  'Google Chrome': { tint: 'var(--brand-green)', glyph: 'public' },
  YouTube: { tint: 'var(--brand-pink)', glyph: 'play_arrow' },
  Instagram: { tint: 'var(--brand-gold)', glyph: 'favorite' },
  Discord: { tint: 'var(--brand-blue)', glyph: 'groups' },
};
const APP_GLYPH = { 32: 16, 24: 12, 16: 12 };
const APP_FALLBACK_GLYPH = { 32: 16, 24: 12, 16: null };

function AppIcon({ name, size = 24, style }) {
  const art = APP_ART[name];
  const glyph = art ? APP_GLYPH[size] : APP_FALLBACK_GLYPH[size];
  return (
    <span
      style={{
        width: size,
        height: size,
        borderRadius: 999,
        background: art ? art.tint : 'var(--surface3)',
        boxShadow: art ? 'none' : ring('var(--border)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        ...style,
      }}
    >
      {glyph && <Icon name={art ? art.glyph : 'grid_view'} size={glyph} color={art ? 'var(--main-dark-theme)' : 'var(--muted-fg)'} />}
    </span>
  );
}

// An app rule's value in Advanced: the 16 icon on the value's first line, 8 before it.
function RuleValue({ type, value, style }) {
  if (type !== 'app') return <span style={{ ...RULE_VALUE, ...style }}>{breakAtTokens(value)}</span>;
  return (
    <span style={{ display: 'flex', alignItems: 'flex-start', gap: 8, minWidth: 0, ...style }}>
      <AppIcon name={value} size={16} />
      <span style={RULE_VALUE}>{breakAtTokens(value)}</span>
    </span>
  );
}

const RULE_FILTERS = [
  { id: 'all', label: 'All', count: 24 },
  { id: 'errors', label: 'Errors', count: 2 },
  { id: 'unsupported', label: 'Unsupported', count: 1 },
];

function ruleFilters(rows) {
  const counts = { all: rows.length, errors: rows.filter(row => row.message).length, unsupported: rows.filter(row => row.unsupported).length };
  return RULE_FILTERS.map(filter => ({ ...filter, count: counts[filter.id] }));
}

const SELECTION_ACTIONS = [
  { label: 'Direct', tone: 'var(--accent-blue-fg)' },
  { label: 'Proxy', tone: 'var(--accent-green-fg)' },
  { label: 'Block', tone: 'var(--accent-pink-fg)' },
  { label: 'Delete', tone: 'var(--danger-fg)' },
];

// The background-download switch, the phone's only, one for the whole app: off by default, so background
// refreshes of geo files go on any network; while it is on they wait for Wi-Fi (an unmetered network). A
// download the user starts (a refresh, a new rule) goes on any network either way (B-0324). The desktop has no such switch: it always counts as
// unmetered and downloads in the background on any network. The label is a draft.
const BACKGROUND_WIFI_ONLY = { icon: 'mobiledata_arrows', label: 'Background downloads on Wi-Fi only' };

// ── Small pieces of the settings' lists and panels ──

// A section of a settings page: the overline title (and an optional control on its line), 12, then the
// rows `gap` apart (8; a desktop list passes LIST_GAP, 0). Sections stand 24 apart; nothing inside them
// is a further card.
function Section({ title, trailing, gap = 8, children, style }) {
  return (
    <section data-section={title} style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0, ...style }}>
      <div style={{ minHeight: 16, display: 'flex', alignItems: 'center', gap: 12 }}>
        <SectionOverline style={{ flex: 1, minWidth: 0 }}>{title}</SectionOverline>
        {trailing}
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap, minWidth: 0 }}>{children}</div>
    </section>
  );
}

// A page of sections, 24 apart.
function Sections({ children, style }) {
  return <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0, ...style }}>{children}</div>;
}

// A chip: the compact control's height — 32 on the phone, 24 on the desktop (--control-compact) — padding
// 0 12 (desktop 0 8), radius 8, the border ring, the label in label-s (the F1 compact secondary's look).
// `count` follows in code-s. Selected is the picked green; `tone` colours the label (the action bar's
// outbounds, Delete); `hover` lifts an unselected ring to fg, as a field's ring under the pointer.
function Chip({ label, count, selected = false, tone, hover = false }) {
  const color = selected ? PICKED.text : tone || 'var(--fg)';
  return (
    <span
      role="button"
      data-ctl="chip"
      aria-pressed={selected || undefined}
      style={{
        height: 'var(--control-compact)',
        boxSizing: 'border-box',
        padding: '0 var(--control-pad-compact)',
        borderRadius: 8,
        display: 'inline-flex',
        alignItems: 'center',
        gap: 8,
        flexShrink: 0,
        background: selected ? PICKED.fill : 'transparent',
        boxShadow: ring(selected ? PICKED.ring : hover ? 'var(--fg)' : 'var(--border)'),
        color,
      }}
    >
      <span style={{ ...T.labelS, whiteSpace: 'nowrap' }}>{label}</span>
      {count != null && <span style={{ ...T.codeS, color: selected ? PICKED.text : 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{count}</span>}
    </span>
  );
}

// One choice of a set, as a row: 48 on the phone and 40 on the desktop (LIST_ROW), padding 0 12, radius
// 12, no ring — a list row has a hover fill only; the F3 radio first, then an optional 24 lead (an icon, a
// flag), the label in the row-title role. The radio is what says the row is a choice to tap, since the row
// has no ring. The radio alone says which is picked: the selected row keeps the row's look, with no
// green fill, ring or label, so a choice does not shout louder than the setting it belongs to. A choice
// that cannot be taken is 0.4 and says why in body-s muted at its end.
// `description`: a second line under the label, body-s muted-fg, which makes the row LIST_ROW_TALL and
// wraps rather than cut. `mark` 'checkbox' leads with the F3 checkbox instead: one of several choices that
// are ticked together (where a group applies). `grouped`: a row of an F19 block — square, the block draws the
// fill and the lines.
function ChoiceRow({ label, description, lead, selected = false, disabled = false, hint, mark = 'radio', grouped = false }) {
  const text = <span style={{ ...SET_LABEL, color: 'var(--fg)', opacity: disabled ? 0.4 : 1, flex: 1, ...ONE_LINE }}>{label}</span>;
  const Mark = mark === 'checkbox' ? Checkbox : Radio;
  return (
    <div
      role={mark}
      aria-checked={selected}
      aria-disabled={disabled || undefined}
      style={{
        minHeight: description ? LIST_ROW_TALL : LIST_ROW,
        boxSizing: 'border-box',
        padding: description ? '8px 12px' : '0 12px',
        borderRadius: grouped ? 0 : 12,
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        minWidth: 0,
        flexShrink: 0,
        background: 'transparent',
      }}
    >
      <Mark on={selected} state={disabled ? 'disabled' : 'calm'} />
      {lead &&<span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, opacity: disabled ? 0.4 : 1 }}>{lead}</span>}
      {description ? (
        <span style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
          {text}
          <span style={{ ...SET_DESCRIPTION, opacity: disabled ? 0.4 : 1 }}>{description}</span>
        </span>
      ) : text}
      {hint && <span style={{ ...SET_DESCRIPTION, whiteSpace: 'nowrap' }}>{hint}</span>}
    </div>
  );
}

// options: [{ id, label, description, lead, disabled, hint }]. Rows 8 apart on the phone, 0 on the desktop;
// `grouped` puts them in one F19 block, divided by its lines.
function ChoiceList({ options, selected, grouped = false }) {
  if (grouped) {
    return (
      <SettingsGroup>
        {options.map((o) => (
          <ChoiceRow key={o.id} grouped label={o.label} description={o.description} lead={o.lead} selected={o.id === selected} disabled={o.disabled} hint={o.hint} />
        ))}
      </SettingsGroup>
    );
  }
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {options.map((o) => (
        <ChoiceRow key={o.id} label={o.label} description={o.description} lead={o.lead} selected={o.id === selected} disabled={o.disabled} hint={o.hint} />
      ))}
    </div>
  );
}

// A country's mark, 24 × 16: its flag, or with no flag in assets/images/flags its ISO code in micro on a
// surface3 plate of the same size.
function CountryMark({ flag, code }) {
  if (flag) return <Flag code={flag} width={24} />;
  return (
    <span style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <span style={{ ...T.micro, color: 'var(--fg)' }}>{code}</span>
    </span>
  );
}

Object.assign(window, {
  SET_LABEL,
  SET_DESCRIPTION,
  SET_WARNING,
  SET_DANGER,
  SET_OVERLINE,
  SET_TITLE,
  ONE_LINE,
  SettingNotes,
  SettingsLeadIcon,
  SettingsChevron,
  HWID_DESCRIPTION,
  RemovableField,
  ListEditButton,
  CONTROL_COLUMN,
  LIST_ROW,
  LIST_ROW_TALL,
  LIST_GAP,
  CARD,
  SET_SURFACE,
  SETTINGS_COLUMN,
  DESKTOP_ADVANCED_BODY,
  PHONE_COLUMN,
  SET_DRAWER_BODY,
  STAGE_SIMPLE,
  stageFor,
  desktopStageFor,
  OUTCOME_TAG,
  movesHere,
  parsedKind,
  RULE_CELL,
  RULE_VALUE,
  APP_ART,
  AppIcon,
  RuleValue,
  RULE_FILTERS,
  ruleFilters,
  SELECTION_ACTIONS,
  BACKGROUND_WIFI_ONLY,
  Section,
  Sections,
  Chip,
  ChoiceRow,
  ChoiceList,
  CountryMark,
});
