// Cross-platform app — server selection (K8–K12): ping and protocol, the status under the mascot, the
// provider and server lists of simple and mobile, and the advanced servers table. Ping, Menu, Field
// and the buttons are the system.jsx replicas; the rows here are what the screens are built from.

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

// ── K8 ──

// Colour by transport family: TLS-based blue, QUIC-based green, WireGuard-based yellow; shadowsocks and
// the plain proxies (socks, http), which have no family of their own, strong-muted. An https proxy is a
// proxy over TLS: it reads `https` and takes the TLS blue. The keys are the words the line prints.
const PROTOCOL_COLOR = {
  vless: 'var(--accent-blue-fg)',
  vmess: 'var(--accent-blue-fg)',
  trojan: 'var(--accent-blue-fg)',
  anytls: 'var(--accent-blue-fg)',
  https: 'var(--accent-blue-fg)',
  hysteria2: 'var(--accent-green-fg)',
  tuic: 'var(--accent-green-fg)',
  wg: 'var(--warning-fg)',
  awg: 'var(--warning-fg)',
  ss: 'var(--strong-muted)',
  socks: 'var(--strong-muted)',
  http: 'var(--strong-muted)',
};

// The mark of a server that sends its login and every destination in the clear (a socks or a plain http
// proxy): warning 12 in warning-mark and, 4 after it, the word in warning-fg — the colours of every
// insecure-transport warning (the http link of F2, the http subscription of K11). Draft copy, pending
// the copywriter.
const UNENCRYPTED = 'unencrypted';

function UnencryptedMark({ compact = false }) {
  return (
    <span title={compact ? UNENCRYPTED : undefined} style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: 0 }}>
      <Icon name="warning" size={12} color="var(--warning-mark)" />
      {!compact && <span style={{ ...T.bodyS, color: 'var(--warning-fg)', whiteSpace: 'nowrap' }}>{UNENCRYPTED}</span>}
    </span>
  );
}

// K8 — `protocol transport` in code-s: the protocol in its colour, one space, the transport in muted-fg;
// the transport is optional. `unencrypted` adds the mark in a slot of its own, 8 after the line; `compact`
// is the advanced table's Protocol column (120), where the word does not fit in every locale: the glyph
// alone, the word in its tooltip.
function ProtocolLine({ transport, network, unencrypted = false, compact = false, style }) {
  const line = (
    <span style={{ ...T.codeS, color: PROTOCOL_COLOR[transport], whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0, ...(unencrypted ? null : style) }}>
      {transport}
      {network && <span style={{ color: 'var(--muted-fg)' }}> {network}</span>}
    </span>
  );
  if (!unencrypted) return line;
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, ...style }}>
      {line}
      <UnencryptedMark compact={compact} />
    </span>
  );
}

// ── K9 ──

const STATUS_WORD = { collecting: 'Collecting information', disconnected: 'Not connected', connecting: 'Connecting', connected: 'Connected', error: 'Error' };

// The three dots after «Collecting information»: a slot of three dots' width, so the centred line never
// moves, the dots coming in one by one — none, one, two, three — over 1.2s, 0.3s a step, and again
// (st-dot1…3 on the page). With reduced motion all three stand still. The drawing starts the cycle at its
// last step, so a still frame shows all three.
const STATUS_DOTS_CYCLE = '1.2s';
const STATUS_DOTS_PHASE = '-0.9s';

function StatusDots() {
  return (
    <span aria-hidden="true" style={{ display: 'inline-flex' }}>
      {[1, 2, 3].map((n) => (
        <span key={n} style={{ animation: `st-dot${n} ${STATUS_DOTS_CYCLE} step-end ${STATUS_DOTS_PHASE} infinite` }}>.</span>
      ))}
    </span>
  );
}

// K9 — the status under the mascot, centred. Status in body-s (danger on error), the server's name in
// headline fg; under a balancer, the pool («Balancing across 30 servers») until the core names the node.
// Disconnected has no name: the line keeps its 28, empty. Mobile adds the session timer to the status
// line and keeps the traffic line's 16 in every state. `collecting` is the start, before the core's first
// status: «Collecting information» and its dots, the name and traffic lines empty.
// `mode` proxy or system (K15): the status line leads with the mode's word in strong-muted, and while connected the
// address apps reach takes the state word's place as an F1 link · code («Proxy 127.0.0.1:10808»): it opens the
// proxy's address and credentials (K22's drawer on the desktop, sheet on the phone). The link's 24 box sits on the
// line's 16 with 4 over and under, so the line does not grow when it connects. Connecting and an error keep their
// word after the mode's; disconnected is one phrase, «Proxy not running». Slots 8 apart, told apart by colour and
// face, no separator glyph. `linkState`: the link's F1 state.
const PROXY_NOT_RUNNING = { proxy: 'Proxy not running', system: 'System proxy not running' };
const STATUS_LINK = { margin: '-4px 0' };

function ConnectionStatus({ layout = 'desktop', state = 'disconnected', location = 'Amsterdam 1', duration = '23m 58s', down = '4.2 MB', up = '429.1 KB', mode = 'vpn', address = '127.0.0.1:10808', linkState }) {
  const connected = state === 'connected';
  const mobile = layout === 'mobile';
  const named = state === 'connecting' || connected || state === 'error';
  const proxy = mode !== 'vpn';
  const stopped = proxy && state === 'disconnected';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8, textAlign: 'center', flexShrink: 0 }}>
      <span style={{ ...T.bodyS, color: state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)', whiteSpace: 'nowrap', display: 'flex', alignItems: 'center', gap: 8 }}>
        {proxy && !stopped && <span style={{ color: 'var(--strong-muted)' }}>{connectionModeWord(mode)}</span>}
        {stopped ? (
          <span>{PROXY_NOT_RUNNING[mode]}</span>
        ) : proxy && connected ? (
          <BtnLink code label={address} state={linkState} style={STATUS_LINK} />
        ) : (
          <span>
            {STATUS_WORD[state]}
            {state === 'collecting' && <StatusDots />}
          </span>
        )}
        {mobile && connected && <span style={{ ...T.codeS, color: 'var(--accent-green-fg)' }}>{duration}</span>}
      </span>
      <span style={{ ...T.headline, minHeight: 28, color: 'var(--fg)' }}>{named ? location : null}</span>
      {mobile && (
        <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 24, ...T.codeS, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>
          {connected && (
            <>
              <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <Icon name="arrow_downward" size={12} />
                {down}
              </span>
              <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <Icon name="arrow_upward" size={12} />
                {up}
              </span>
            </>
          )}
        </div>
      )}
    </div>
  );
}

// ── Rows ──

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
// words, Check ping, and for a server of the user's own Rename, Share, Send to TV and Delete, last in danger-fg: it
// opens F13 «Delete server?», then the toast «Server deleted» with Undo. The row's star does the first in one step;
// the menu says it in words, for a screen reader and for whoever does not read the glyph. Send to TV follows Share:
// both hand the server on, Share to anyone by QR code or link, Send to TV to one TV of one's own, which cannot scan
// that code (B-0559); Share keeps the place it has had.
const DELETE_SERVER = { icon: 'delete_forever', label: 'Delete', danger: true };

function serverMenu({ favourite = false, own = false } = {}) {
  return [
    { icon: favourite ? 'star' : 'star_outline', label: favourite ? 'Remove from favourites' : 'Add to favourites' },
    { icon: 'pulse', label: 'Check ping' },
    ...(own ? [...MENUS.myConfig, SEND_TO_TV, DELETE_SERVER] : []),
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

// The balancer strategy of the engine the pool runs on (Settings, K14 and K15), named in every Auto row's caption:
// Least ping on xray, URL test on mihomo.
const STRATEGY = { xray: 'Least ping', mihomo: 'URL test' };
const autoAcross = (pool, engine = 'xray') => `${STRATEGY[engine]} across ${pool}`;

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

// The two-line row of the simple and mobile lists: LIST_ROW_TALL (kit-settings-shared.jsx) — 56 on the
// phone, 48 in the desktop drawer — padding 0 12, radius 12, gap 12; the title in row-title, gap 4, then a
// body-s or code-s line. No ring: a hover fill, and the selected row's neutral fill.
function ListRow({ state = 'default', selected = false, children }) {
  return (
    <div
      style={{
        position: 'relative',
        height: LIST_ROW_TALL,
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

// The F2 rename field in place of a row's text, focused; the row keeps its height, so the field
// drops its message line.
// `touch`: the phone's rename, its ✓ and × at the touch target's size beside the field (F2).
function RowRename({ value, touch = false }) {
  return <Field type="rename" state="focused" value={value} touch={touch} messageLine={false} style={{ flex: 1, minWidth: 0, width: 'auto' }} />;
}

const META_TONE = {
  muted: 'var(--muted-fg)',
  warning: 'var(--warning-fg)',
  danger: 'var(--danger-fg)',
};

const DANGER_DAYS = 4;
const SOON_DAYS = 7;
const WARNING_SHARE = 0.7;

// K10 — the provider's meta is one fact, the most urgent, in its K4 colour: traffic ended; an expiry
// under 4 days (danger) or under a week (warning-fg); the traffic, warning-fg at 70–100 %;
// with no subscription data, the count. The rest lives in K11's summary.
function providerFact({ count, used, limit, ended, expiresIn }) {
  if (ended) return { text: 'traffic ended', tone: 'danger' };
  const expiry = `expires in ${expiresIn} ${expiresIn === 1 ? 'day' : 'days'}`;
  if (expiresIn < DANGER_DAYS) return { text: expiry, tone: 'danger' };
  if (expiresIn < SOON_DAYS) return { text: expiry, tone: 'warning' };
  if (limit) return { text: `${used} of ${limit} GB`, tone: used / limit >= WARNING_SHARE ? 'warning' : 'muted' };
  return { text: count, tone: 'muted' };
}

function MetaLine(provider) {
  const fact = providerFact(provider);
  return <span style={{ ...ROW_META, color: META_TONE[fact.tone] }}>{fact.text}</span>;
}

// A list row whose list holds a ⋮ or a chevron ends in a 32 slot after the ping — ⋮, the chevron 12 or
// nothing — so the pings of Auto, the providers and the servers share one right edge. A list where no row
// has one (a provider's servers) leaves the slot out, and its pings stand at the row's padding.
function TrailingSlot({ children }) {
  return <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{children}</span>;
}

// K10 / K11 — the Auto row: vpn_lock 16 centred in the list's lead column (32, the providers' ⋮; 16, the
// servers' flags), «Auto» over the app's strategy and its pool, the ping, the empty trailing slot where
// the list has one (`trailing`: true for the 32 slot, or the width of the servers' actions in Home's choice).
function AutoRow({ engine = 'xray', caption = autoAcross('all providers', engine), ping = 87, lead = 32, trailing = true, state, selected = false }) {
  return (
    <ListRow state={state} selected={selected}>
      <span style={{ width: lead, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="vpn_lock" size={16} />
      </span>
      <TwoLines title="Auto" sub={<span style={ROW_META}>{caption}</span>} />
      <Ping ms={ping} />
      {trailing === true ? <TrailingSlot /> : trailing ? <span style={{ width: trailing, flexShrink: 0 }} /> : null}
    </ListRow>
  );
}

// K10 / K12 — what a pool leaves out. Under Auto across all providers one engine runs the whole pool and
// the links it cannot carry are left out; the count sits under the Auto row as a plain line, the links by
// name open under it. Not a card or a warning: a secondary fact, body-s muted-fg, like a note in the
// content. `list` (simple, phone) is a 32 line in the Auto row's columns with the F19 glyph at the right
// (keyboard_arrow_up 12 opened, keyboard_arrow_down collapsed) in the 32 trailing slot; `table` (advanced) is the
// same line in the group head's columns, the chevron at the left in 32. A left-out link is a 32 line: flag
// 16, the name in body-s strong-muted, the K8 protocol line at the right. Draft copy, pending the person.
const LEFT_OUT = [
  { flag: 'de', name: 'Kaspar Frankfurt', protocol: { transport: 'wg' } },
  { flag: 'tr', name: 'Mira Istanbul', protocol: { transport: 'hysteria2' } },
  { flag: 'us', name: 'Nordlys Chicago', protocol: { transport: 'hysteria2' } },
];

const leftOutCount = (n) => `${n} ${n === 1 ? 'server' : 'servers'} left out`;

const LEFT_OUT_LINE = 32;

function LeftOutLines({ servers, variant }) {
  const table = variant === 'table';
  return servers.map((s) => (
    <div key={s.name} style={{ height: LEFT_OUT_LINE, boxSizing: 'border-box', padding: table ? '0 16px 0 8px' : '0 12px', display: 'flex', alignItems: 'center', gap: table ? TABLE_GAP : 12, minWidth: 0, flexShrink: 0 }}>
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

function LeftOut({ servers = LEFT_OUT, expanded = false, variant = 'list', state }) {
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
      <div style={{ height: LEFT_OUT_LINE, boxSizing: 'border-box', padding: table ? '0 16px 0 0' : '0 12px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: table ? 0 : 12, background: state ? (table ? TABLE_TINT[state] : tint) : 'transparent' }}>
        {table && chevron}
        {!table && <span style={{ width: 32, flexShrink: 0 }} />}
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flex: 1, minWidth: 0 }}>{leftOutCount(servers.length)}</span>
        {!table && chevron}
      </div>
      {expanded && <LeftOutLines servers={servers} variant={variant} />}
    </div>
  );
}

// K10 — a provider: ⋮ at the left (my-config options for My own servers), the name over the meta line,
// the provider's best ping, and the chevron 12 in 32 that opens its servers. `choice` is the row of a
// single choice among the providers (the diagnostics, K26): the F3 radio in the ⋮'s place, no ping or
// chevron, and no picked fill — the radio alone marks the choice.
// On the phone (`touch`) a rename takes the whole row: the ⋮, the ping and the chevron step aside for the
// field and its two 48 targets, which leave the field 238 of the sheet's 334.
function ProviderRow({ name, ping, mine = false, choice = false, state, selected = false, rename = false, touch = false, menuOpen = false, ...meta }) {
  if (choice) {
    return (
      <ListRow state={state}>
        <Radio on={selected} />
        <TwoLines title={name} sub={<MetaLine {...meta} />} />
      </ListRow>
    );
  }
  if (rename && touch) {
    return (
      <ListRow state={state} selected={selected}>
        <RowRename value={name} touch />
      </ListRow>
    );
  }
  return (
    <ListRow state={state} selected={selected}>
      <Menu items={mine ? MENUS.myConfig : MENUS.provider} open={menuOpen} />
      {rename ? <RowRename value={name} /> : <TwoLines title={name} sub={<MetaLine {...meta} />} />}
      <Ping ms={ping} />
      <TrailingSlot>
        <Icon name="arrow_forward_ios" size={12} />
      </TrailingSlot>
    </ListRow>
  );
}

// K11 — a server's actions in Home's choice (B-0471, B-0472): the favourite, an F1 icon-btn · toggle (`star_outline`
// off, `star` on), and the ⋮ of the server's options (serverMenu), so a server is starred or unstarred in one step.
// The phone shows the star always, since a finger has no hover: on every row, muted-fg until it is on. It has no ⋮,
// not even on a server of the user's own: every server's options open by a long press on its row (ServerMenu), as on
// the tablet, so the rows keep their width for the names and Auto's caption. The desktop keeps both slots on every
// row, 8 apart, and fills them while the row is lit — under the pointer, in keyboard focus, while its menu is open; a
// favourite's filled star stays at rest. A right click opens the menu too.
const ROW_ACTION_GAP = 8;
const MENU_ANCHOR_BOX = 32;

// The width a list's rows give their actions, so that Auto's empty slot holds the pings at the servers' edge: the
// desktop's star 28 and ⋮ 32 (the F18 anchor); the phone's star 32.
const rowActionsWidth = (desktop) => (desktop ? 28 + ROW_ACTION_GAP + MENU_ANCHOR_BOX : 32);

function RowActions({ favourite = false, own = false, desktop = false, lit = false, menuOpen = false, menuUp = false }) {
  const shown = !desktop || lit || menuOpen;
  const empty = (size) => <span style={{ width: size, height: size, flexShrink: 0 }} />;
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap: ROW_ACTION_GAP, flexShrink: 0 }}>
      {shown || favourite ? <IconBtnToggle on={favourite} lit={desktop && (lit || menuOpen)} /> : empty('var(--icon-btn)')}
      {desktop && (shown ? <Menu items={serverMenu({ favourite, own })} open={menuOpen} anchor={menuUp ? { ...RIGHT_EDGE, up: true } : RIGHT_EDGE} /> : empty(MENU_ANCHOR_BOX))}
    </span>
  );
}

// K11 — a server: flag 16, the name over its protocol line, the ping. Outside Home's choice (the Route to choice,
// K16) ⋮ only on my own servers, and no trailing slot on a provider's, where no row has one; in Home's choice
// (`home`) every row ends in its actions (RowActions).
// On the phone (`touch`) a rename keeps the flag and takes the rest of the row: the ping and the actions step aside.
// `provider` stands in the protocol line's place in Favourites, which gathers several providers' servers. `pinging`:
// the one-server ping chosen from the options runs, and the F1 loader holds the ping's slot until its number comes.
// `longPress`: the phone's long press, the row pressed and the server's options under it; `menuUp` opens the options
// above the row where the container ends sooner (F18 place).
function ServerRow({ flag, name, protocol, provider, ping, mine = false, state, selected = false, rename = false, touch = false, menuOpen = false, menuUp = false, home = false, desktop = false, favourite = false, pinging = false, longPress = false }) {
  if (rename && touch) {
    return (
      <ListRow state={state} selected={selected}>
        <Flag code={flag} />
        <RowRename value={name} touch />
      </ListRow>
    );
  }
  const sub = provider ? <span style={ROW_META}>{provider}</span> : <ProtocolLine {...protocol} />;
  return (
    <ListRow state={longPress ? 'pressed' : state} selected={selected}>
      <Flag code={flag} />
      {rename ? <RowRename value={name} /> : <TwoLines title={name} sub={sub} />}
      {pinging ? <Loader bars={3} /> : <Ping ms={ping} />}
      {home ? (
        <RowActions favourite={favourite} own={mine} desktop={desktop} lit={state === 'hover' || state === 'pressed'} menuOpen={menuOpen} menuUp={menuUp} />
      ) : (
        mine && <Menu items={MENUS.myConfig} open={menuOpen} anchor={RIGHT_EDGE} />
      )}
      {longPress && <ServerMenu favourite={favourite} own={mine} up={menuUp} />}
    </ListRow>
  );
}

// K10 — Favourites (B-0471), the row after Auto in Home's choice: `star` 16 centred in the lead column, as Auto's
// vpn_lock, «Favourites» over the count, the best ping and the chevron that opens them (K11). Favourites has an Auto
// like a provider's, over its servers: while that Auto is the choice the row is `selected`, as a provider's row is
// while its Auto is, and so it is while the choice is a server picked from the favourites. With none it stays in its place, «No favourites» in the count's, with no ping and no chevron:
// there is nothing to open, so the row takes no hover or press either.
const FAVOURITES_FACTS = { count: '4 servers', ping: 24 };

function FavouritesRow({ count = FAVOURITES_FACTS.count, ping = FAVOURITES_FACTS.ping, empty = false, state, selected = false }) {
  return (
    <ListRow state={empty ? 'default' : state} selected={!empty && selected}>
      <span style={{ width: 32, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="star" size={16} />
      </span>
      <TwoLines title="Favourites" sub={<span style={ROW_META}>{empty ? 'No favourites' : count}</span>} />
      {!empty && <Ping ms={ping} />}
      <TrailingSlot>{!empty && <Icon name="arrow_forward_ios" size={12} />}</TrailingSlot>
    </ListRow>
  );
}

// ── K10 ──

const PROVIDERS = [
  { name: 'My own servers', count: '30 servers', ping: 87, mine: true },
  { name: 'Glitch VPN', count: '30 servers', used: 17, limit: 20, ping: 87 },
  { name: 'SecureNet VPN', count: '50 servers', used: 2.3, limit: 30, ping: 87 },
  { name: 'SpeedyVPN', count: '100 servers', used: 20, limit: 20, ended: true, ping: 87 },
];

// The search stands 12 over the rows; the rows stand LIST_GAP apart (kit-settings-shared.jsx): 8 on the
// phone, none in the desktop drawer, where the rows' own padding divides them.
const SEARCH_GAP = 12;

// The provider choice's two F1 ghost icon-btns (K10), the `actions` of its sheet or drawer: in the
// header row beside the title, before the close, 16 apart on the phone so the 48 hit areas meet and 8
// on the desktop. reset refreshes every subscription, pulse pings every server; the one that runs shows
// the loader in its place and the other stays. Tooltips: «Update all», «Ping all».
function ListHeadActions({ refreshing = false, pinging = false, gap = SUMMARY_ACTION_GAP }) {
  return (
    <div style={{ display: 'flex', gap }}>
      <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />
      <IconBtn icon="pulse" state={pinging ? 'loading' : 'calm'} />
    </div>
  );
}

// K10 — choose-provider: the search, 12, the Auto row and the providers. `selected` is the provider
// of the current selection (or 'Auto'); `menu` opens one provider's ⋮, `renaming` edits one. `auto`
// false leaves out Auto across all providers, which a routing rule's target cannot be (K16). The
// container's header carries the two icon-btns of `ListHeadActions`, only where the list is Home's.
// `favourites` draws the Favourites row after Auto, only in Home's list: 'some', or 'empty' for none; `selected`
// 'Favourites' is its Auto chosen, or a server picked from them: the choice carries the group it was picked from.
function ProviderList({ providers = PROVIDERS, selected = 'Glitch VPN', menu = null, renaming = null, leftOut = null, auto = true, touch = false, favourites = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: SEARCH_GAP, minWidth: 0 }}>
      <Field type="search" placeholder="Search by name, protocol or country" />
      <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
        {!auto ? null : leftOut ? (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
            <AutoRow selected={selected === 'Auto'} />
            <LeftOut expanded={leftOut === 'open'} />
          </div>
        ) : (
          <AutoRow selected={selected === 'Auto'} />
        )}
        {favourites && <FavouritesRow empty={favourites === 'empty'} selected={selected === FAVOURITES} />}
        {providers.map((p) => (
          <ProviderRow key={p.name} {...p} selected={selected === p.name} menuOpen={menu === p.name} rename={renaming === p.name} touch={touch} />
        ))}
      </div>
    </div>
  );
}

// ── K11 ──

const SERVERS = [
  { flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', protocol: { transport: 'vless', network: 'xhttp' }, ping: 87 },
  { flag: 'de', name: 'Sindre Germany', protocol: { transport: 'vless', network: 'xhttp' }, ping: 320 },
  { flag: 'fi', name: 'Ragadas Helsinki 4', protocol: { transport: 'vless', network: 'xhttp' }, ping: 720 },
  { flag: 'gb', name: 'Kestrel London', protocol: { transport: 'socks', unencrypted: true }, ping: 940 },
  { flag: 'us', name: 'Abred New York', protocol: { transport: 'awg' }, ping: null },
];

// The K11 card's specimens by what they show.
const UNMEASURED_SERVER = SERVERS.find((s) => s.ping === null);
const UNENCRYPTED_SERVER = SERVERS.find((s) => s.protocol.unencrypted);

const SUMMARY_TEXT = (color) => ({ ...T.bodyS, color, whiteSpace: 'nowrap' });

// The states of Figma's Subscription Header (1:1297). bar: the K4 traffic bar and its code-s value;
// status / refill: the row under it, left and right; line: a single message in place of both.
const SUMMARY = {
  normal: { bar: { fill: '62.5%', color: 'var(--accent-green)', value: '12.5 GB / 20 GB', valueColor: 'var(--muted-fg)' }, refill: { text: 'Expires: 01.08.2026', color: 'var(--muted-fg)' } },
  unlimited: { refill: { text: 'Expires: 01.08.2026', color: 'var(--muted-fg)' } },
  reached: { bar: { fill: '100%', color: 'var(--danger)', value: '20 GB / 20 GB', valueColor: 'var(--danger-fg)' }, status: { text: 'Limit (reached)', color: 'var(--danger-fg)' }, refill: { text: 'Expired', color: 'var(--danger-fg)' } },
  refill: { bar: { fill: '100%', color: 'var(--danger)', value: '20 GB / 20 GB', valueColor: 'var(--danger-fg)' }, status: { text: 'Expired', color: 'var(--danger-fg)' }, refill: { text: 'refill 12.08', color: 'var(--warning-fg)' } },
  payment: { line: { text: 'Payment required. Contact the provider', color: 'var(--danger-fg)' } },
  insecure: { warning: true, bar: { fill: '62.5%', color: 'var(--accent-green)', value: '12.5 GB / 20 GB', valueColor: 'var(--muted-fg)' }, refill: { text: 'Expires: 01.08.2026', color: 'var(--muted-fg)' } },
};

// The summary's actions are F1 ghost icon-btns, 16 apart so the phone's 48 hit areas meet.
const SUMMARY_ACTION_GAP = 16;

// K11 — the subscription summary at the top of choose-server, gap 8: [insecure warning] · traffic bar
// and value · status and refill · F1 ghost icon-btns (Account, Support | refresh, ping) · the server count
// at the left and «Updated at …» at the right. The icon-btns at the right are reset (refresh now; the
// loader while the fetch runs) and pulse (measure ping). state: normal | unlimited | reached | refill |
// payment | insecure.
function SubscriptionSummary({ state = 'refill', count = '30 servers', updated = 'Updated at 13:04 26.08', refreshing = false }) {
  const s = SUMMARY[state];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, flexShrink: 0 }}>
      {s.warning && <span style={SUMMARY_TEXT('var(--warning-fg)')}>Warning: the provider uses an insecure connection (http)</span>}
      {s.bar && (
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
          <TrafficBar grow fill={s.bar.fill} color={s.bar.color} />
          <span style={{ ...T.codeS, color: s.bar.valueColor, whiteSpace: 'nowrap' }}>{s.bar.value}</span>
        </div>
      )}
      {(s.status || s.refill) && (
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, minWidth: 0 }}>
          <span style={SUMMARY_TEXT(s.status ? s.status.color : 'var(--muted-fg)')}>{s.status && s.status.text}</span>
          {s.refill && <span style={SUMMARY_TEXT(s.refill.color)}>{s.refill.text}</span>}
        </div>
      )}
      {s.line && <span style={SUMMARY_TEXT(s.line.color)}>{s.line.text}</span>}
      <div style={{ display: 'flex', justifyContent: 'space-between', gap: SUMMARY_ACTION_GAP }}>
        <div style={{ display: 'flex', gap: SUMMARY_ACTION_GAP }}>
          <IconBtn icon="account_circle" />
          <IconBtn icon="help_center" />
        </div>
        <div style={{ display: 'flex', gap: SUMMARY_ACTION_GAP }}>
          <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />
          <IconBtn icon="pulse" />
        </div>
      </div>
      <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
        <span style={SUMMARY_TEXT('var(--muted-fg)')}>{count}</span>
        <span style={SUMMARY_TEXT('var(--muted-fg)')}>{updated}</span>
      </div>
    </div>
  );
}

// K11 — the head of My own servers and of Favourites, in the summary's place: they have no subscription, so only its
// last facts stay — the server count in body-s muted-fg at the left and pulse (measure ping; Ping all for Favourites)
// at the right, an F1 ghost icon-btn (32 on the phone, 28 in the drawer) on the line's centre.
function ServerCountHead({ count = '5 servers' }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, minWidth: 0, flexShrink: 0 }}>
      <span style={SUMMARY_TEXT('var(--muted-fg)')}>{count}</span>
      <IconBtn icon="pulse" />
    </div>
  );
}

// Favourites (B-0471): the servers a user starred, from every provider and from My own servers, by ping like any
// server list; `provider` names where each comes from, `own` marks a server of the user's own.
const FAVOURITE_SERVERS = [
  { flag: null, name: 'Home router', provider: 'My own servers', own: true, ping: 24 },
  { flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', provider: 'Glitch VPN', ping: 87 },
  { flag: 'tr', name: 'Mira Istanbul', provider: 'SecureNet VPN', ping: 410 },
  { flag: 'fi', name: 'Ragadas Helsinki 4', provider: 'Glitch VPN', ping: 720 },
];
const FAVOURITE_NAMES = FAVOURITE_SERVERS.map((s) => s.name);
const serverCount = (n) => `${n} ${n === 1 ? 'server' : 'servers'}`;
const FAVOURITES = 'Favourites';

// K11 — choose-server, sorted by ping: the summary (My own servers and Favourites have their count head in its place;
// none where a server is picked for something other than Home: `summary` null), the search, then the Auto row and the
// servers, LIST_GAP apart; the three blocks gap 12. `home`: Home's choice, where every row carries its actions — the
// favourite and the options (RowActions) — always on the phone, under the pointer on the `desktop`; `favourites` names
// the starred servers. The Favourites list (`provider` 'Favourites') starts with its Auto, as a provider's list does:
// «Least ping across Favourites», over its servers. A row unstarred in it (`unmarked`) keeps its place with the outline star until the list is left, so the rows under the
// finger do not move and the same star undoes it. `hover`, `pinging` and `longPress` name the row in that state;
// `menuUp` opens that row's options above it.
function ServerList({ provider = 'Glitch VPN', engine = 'xray', summary = 'refill', servers = SERVERS, mine = false, selected = null, menu = null, menuUp = false, renaming = null, touch = false, home = false, desktop = false, favourites = FAVOURITE_NAMES, hover = null, pinging = null, longPress = null }) {
  const favouriteList = provider === FAVOURITES;
  const own = (s) => mine || Boolean(s.own);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {summary && (mine || favouriteList ? <ServerCountHead count={serverCount(servers.length)} /> : <SubscriptionSummary state={summary} />)}
      <Field type="search" placeholder={`Search in ${provider}`} />
      <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
        <AutoRow caption={autoAcross(provider, engine)} ping={favouriteList ? Math.min(...servers.map((s) => s.ping ?? Infinity)) : undefined} lead={16} trailing={home ? rowActionsWidth(desktop) : mine} selected={selected === 'Auto'} />
        {servers.map((s) => (
          <ServerRow
            key={s.name}
            {...s}
            mine={own(s)}
            state={hover === s.name ? 'hover' : s.state}
            selected={selected === s.name}
            menuOpen={menu === s.name}
            menuUp={menuUp}
            rename={renaming === s.name}
            touch={touch}
            home={home}
            desktop={desktop}
            favourite={home && (favouriteList ? !s.unmarked : favourites.includes(s.name))}
            pinging={pinging === s.name}
            longPress={longPress === s.name}
          />
        ))}
      </div>
    </div>
  );
}

// ── K12 ──

const TABLE_GAP = 24;
// The desktop's 32 grid: a server line 32, the Auto line 48 (two lines), a group's head 40.
const TABLE_ROW = 32;
const TABLE_AUTO_ROW = 48;
const GROUP_HEAD = 40;
const [SERVER_COLUMN, PING_COLUMN, PROTOCOL_COLUMN, UPDATED_COLUMN] = TABLE_COLUMNS.map((c) => c.width);

// The Server through Updated columns as one cell, for the rename field.
const RENAME_SPAN = SERVER_COLUMN + PING_COLUMN + PROTOCOL_COLUMN + UPDATED_COLUMN + 3 * TABLE_GAP;

// The actions cell of a server line (B-0471, B-0472), TABLE_ACTIONS wide on every line so the columns never move:
// the favourite, a dense F1 icon-btn · toggle 24, and 8 after it the ⋮ of the server's options (serverMenu). Both show
// while the line is lit — under the pointer, in keyboard focus, while its menu is open — and a favourite's filled star
// stays at rest. A right click on the line opens the same menu. Auto's cell is empty.
function TableActions({ favourite = false, own = false, lit = false, menuOpen = false }) {
  const shown = lit || menuOpen;
  return (
    <span style={{ width: TABLE_ACTIONS, flexShrink: 0, display: 'flex', alignItems: 'center', gap: 8 }}>
      {shown || favourite ? <IconBtnToggle dense on={favourite} lit={shown} /> : <span style={{ width: 'var(--icon-btn-dense)', flexShrink: 0 }} />}
      {shown && <Menu items={serverMenu({ favourite, own })} open={menuOpen} anchor={RIGHT_EDGE} />}
    </span>
  );
}

const EMPTY_ACTIONS = <span style={{ width: TABLE_ACTIONS, flexShrink: 0 }} />;

// One line of the servers table: padding 0 16 0 8, gap 24, radius 12, no ring at rest. Every column,
// the actions cell that every line keeps included, holds the head's width; the server cell gives way only
// where the head's does. `spanned` takes the Server through Updated columns in their place (rename).
// `pinging`: the one-server ping runs, the F1 loader at the ping column's right edge.
function TableLine({ height, state = 'default', selected = false, server, ping, pinging = false, protocol, updated, spanned, actions = EMPTY_ACTIONS }) {
  if (spanned) {
    return (
      <div style={{ height, boxSizing: 'border-box', padding: '0 16px 0 8px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: TABLE_GAP, flexShrink: 0, color: 'var(--fg)', ...rowLook(state, selected, TABLE_TINT) }}>
        <div style={{ flex: `0 1 ${RENAME_SPAN}px`, minWidth: 0, display: 'flex', alignItems: 'center', gap: 8 }}>{spanned}</div>
        {actions}
      </div>
    );
  }
  return (
    <div
      style={{
        height,
        boxSizing: 'border-box',
        padding: '0 16px 0 8px',
        borderRadius: 12,
        display: 'flex',
        alignItems: 'center',
        gap: TABLE_GAP,
        flexShrink: 0,
        color: 'var(--fg)',
        ...rowLook(state, selected, TABLE_TINT),
      }}
    >
      <div style={{ flex: `0 1 ${SERVER_COLUMN}px`, minWidth: 0, display: 'flex', alignItems: 'center', gap: 8 }}>{server}</div>
      {pinging ? (
        <span style={{ width: PING_COLUMN, flexShrink: 0, display: 'flex', justifyContent: 'flex-end' }}>
          <Loader bars={3} />
        </span>
      ) : (
        <Ping ms={ping} unit={false} style={{ width: PING_COLUMN, textAlign: 'right' }} />
      )}
      <span style={{ width: PROTOCOL_COLUMN, flexShrink: 0, display: 'flex', minWidth: 0 }}>
        <ProtocolLine {...protocol} compact />
      </span>
      <span style={{ ...T.codeS, width: UPDATED_COLUMN, flexShrink: 0, textAlign: 'right', color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{updated}</span>
      {actions}
    </div>
  );
}

// K12 — a server line, 32: flag 16, gap 8, the name in row-title, and at the end its actions (TableActions).
// `options` marks a server of the user's own, whose menu adds Rename and Share. `provider` follows the name, 8 after
// it in body-s muted-fg, in Favourites, which gathers several providers' servers; it gives way before the name.
// `rename`: the F2 rename field after the flag spans the Server through Updated columns, so a long name is never
// edited in the narrow Server column.
function TableRow({ flag = 'nl', name, provider, ping, protocol, updated, state, selected, options = false, rename = false, menuOpen = false, favourite = false, pinging = false }) {
  const actions = <TableActions favourite={favourite} own={options} lit={state === 'hover' || state === 'pressed'} menuOpen={menuOpen} />;
  if (rename) {
    const spanned = (
      <>
        <Flag code={flag} />
        <RowRename value={name} />
      </>
    );
    return <TableLine height={TABLE_ROW} state={state} selected={selected} spanned={spanned} actions={actions} />;
  }
  const server = (
    <>
      <Flag code={flag} />
      <span style={ROW_TITLE}>{name}</span>
      {provider && <span style={{ ...ROW_META, flexShrink: 100 }}>{provider}</span>}
    </>
  );
  return <TableLine height={TABLE_ROW} state={state} selected={selected} server={server} ping={ping} pinging={pinging} protocol={protocol} updated={updated} actions={actions} />;
}

// K12 — the Auto line, 48: «Auto» over «<strategy> across all providers», the ping, the protocol, «-»,
// the empty ⋮ slot.
function TableAutoRow({ engine = 'xray', ping = 1200, protocol = { transport: 'vless', network: 'xhttp' }, state, selected }) {
  const server = (
    <>
      <Icon name="vpn_lock" size={16} />
      <TwoLines title="Auto" sub={<span style={ROW_META}>{autoAcross('all providers', engine)}</span>} />
    </>
  );
  return <TableLine height={TABLE_AUTO_ROW} state={state} selected={selected} server={server} ping={ping} protocol={protocol} updated="-" />;
}

const CHIP_LOOK = {
  default: { background: 'var(--bg)', boxShadow: ring('var(--strong-muted)'), color: 'var(--strong-muted)' },
  hover: { background: 'var(--surface)', boxShadow: ring('var(--strong-muted)'), color: 'var(--strong-muted)' },
  pressed: { background: PICKED.fill, boxShadow: ring('var(--strong-muted)'), color: 'var(--strong-muted)' },
  selected: { background: PICKED.fill, boxShadow: ring(PICKED.ring), color: PICKED.text },
};

// K12 — the «Automatic» chip: 24, radius 8, padding 0 8, label-s. selected: the tunnel follows this
// group's balancer.
function AutoChip({ state = 'default' }) {
  return (
    <span style={{ height: 24, boxSizing: 'border-box', padding: '0 8px', borderRadius: 8, display: 'inline-flex', alignItems: 'center', flexShrink: 0, ...T.labelS, whiteSpace: 'nowrap', ...CHIP_LOOK[state] }}>
      Automatic
    </span>
  );
}

// K12 — a group header, 40: the chevron 12 in 32, the name (label, strong-muted) and its count (body-s),
// a 1px border rule over the rest, reset (refresh the subscription now, a subscription's group only;
// the loader while the fetch runs) and pulse (measure the group's pings), F1 ghost icon-btns 28, the
// chip and ⋮; gap 12.
function GroupHeader({ name, count, expanded = true, chip = 'default', mine = false, menuOpen = false, refreshing = false }) {
  return (
    <div style={{ height: GROUP_HEAD, boxSizing: 'border-box', padding: '0 16px 0 0', display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0, color: 'var(--fg)' }}>
      <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name={expanded ? 'keyboard_arrow_down' : 'arrow_forward_ios'} size={12} />
      </span>
      <span style={{ ...T.label, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>{name}</span>
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{count}</span>
      <span style={{ flex: 1, minWidth: 0, height: 1, background: 'var(--border)' }} />
      {!mine && <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />}
      <IconBtn icon="pulse" />
      <AutoChip state={chip} />
      <Menu items={mine ? MENUS.myConfig : MENUS.provider} open={menuOpen} anchor={RIGHT_EDGE} />
    </div>
  );
}

// K12 — Favourites (B-0471), the group after Auto: the servers a user starred, each with its provider after the name,
// since they come from several. Its head is a group's without what belongs to a provider: no reset (nothing to
// refresh) and no ⋮; pulse pings them, tooltip «Ping all». Favourites has an Auto like a provider's, over its servers,
// and the table chooses a group's Auto by its Automatic chip, so the head carries the chip (`chip` 'selected' while
// the tunnel follows it). The ⋮'s slot stays empty, so its pulse and chip stand in the providers' columns. With none the head stands alone, «No favourites» in the count's place, with no chevron,
// pulse or chip. A line unstarred here (`unmarked`) keeps its place with the outline star until Home is left or the
// group is folded, so the lines under the pointer do not move and the same star undoes it.
function FavouritesGroup({ rows = FAVOURITE_TABLE_ROWS, expanded = true, empty = false, chip = 'default' }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <div style={{ height: GROUP_HEAD, boxSizing: 'border-box', padding: '0 16px 0 0', display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0, color: 'var(--fg)' }}>
        <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          {!empty && <Icon name={expanded ? 'keyboard_arrow_down' : 'arrow_forward_ios'} size={12} />}
        </span>
        <span style={{ ...T.label, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>Favourites</span>
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{empty ? 'No favourites' : serverCount(rows.length)}</span>
        <span style={{ flex: 1, minWidth: 0, height: 1, background: 'var(--border)' }} />
        {!empty && <IconBtn icon="pulse" />}
        {!empty && <AutoChip state={chip} />}
        {!empty && <span style={{ width: MENU_ANCHOR_BOX, flexShrink: 0 }} />}
      </div>
      {!empty && expanded && rows.map((r) => <TableRow key={r.name} {...r} favourite={!r.unmarked} />)}
    </div>
  );
}

// K12 — a provider group: the header and, expanded, its 32 lines. The group the connection runs
// through is told by its selected chip alone: the group itself takes no fill or ring.
function TableGroup({ name, count, expanded = true, chip = 'default', mine = false, rows = [], menuOpen = false, refreshing = false }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <GroupHeader name={name} count={count} expanded={expanded} chip={chip} mine={mine} menuOpen={menuOpen} refreshing={refreshing} />
      {expanded && rows.map((r) => <TableRow key={r.name} options={mine} {...r} />)}
    </div>
  );
}

// The providers' groups in the order their subscriptions were added. A pick never moves a group: the one
// the connection runs through keeps its place.
const TABLE_GROUPS = [
  {
    name: 'SecureNet Pro',
    count: '30 servers',
    rows: [
      { name: 'Drexel', ping: 1400, protocol: { transport: 'vless', network: 'ws' }, updated: '01.11.2026' },
      { name: 'NordShield', ping: 1600, protocol: { transport: 'vmess', network: 'h2' }, updated: '05.12.2026', favourite: true },
      { name: 'QuantumGuard', ping: 2000, protocol: { transport: 'trojan', network: 'ws' }, updated: '12.01.2027' },
    ],
  },
  {
    name: 'StreamGuard VPN',
    count: '50 servers',
    rows: [
      { name: 'BrightWave', ping: 1800, protocol: { transport: 'vmess', network: 'ws' }, updated: '15.03.2026' },
      { name: 'SecureWeb', ping: 1700, protocol: { transport: 'trojan', network: 'h2' }, updated: '20.06.2026', favourite: true },
      { name: 'DataShield', ping: 2100, protocol: { transport: 'vless', network: 'ws' }, updated: '10.09.2027' },
    ],
  },
  {
    name: 'PrivacyLink',
    count: '35 servers',
    rows: [
      { name: 'CyberGuard', ping: 1500, protocol: { transport: 'vmess', network: 'tcp' }, updated: '22.04.2026', favourite: true },
      { flag: 'gb', name: 'Kestrel', ping: 1900, protocol: { transport: 'socks', unencrypted: true }, updated: '22.04.2026' },
    ],
  },
];

// My own servers in the table, at the top: the user added a server to them, and that lifts their group
// over the providers'. Updated is the day each server was added.
const OWN_TABLE_GROUP = {
  name: 'My own servers',
  count: '2 servers',
  mine: true,
  rows: [
    { flag: 'de', name: 'Sindre Germany', ping: 320, protocol: { transport: 'vless', network: 'xhttp' }, updated: '13.11.2026' },
    { flag: null, name: 'Home router', ping: 24, protocol: { transport: 'awg' }, updated: '14.11.2026' },
  ],
};

// The starred lines of TABLE_GROUPS, gathered in Favourites with their providers, by ping.
const FAVOURITE_TABLE_ROWS = TABLE_GROUPS.flatMap((g) => g.rows.filter((r) => r.favourite).map((r) => ({ ...r, provider: g.name }))).sort((a, b) => a.ping - b.ping);

const UNENCRYPTED_ROW = TABLE_GROUPS.flatMap((g) => g.rows).find((r) => r.protocol.unencrypted);

const GROUP_GAP = 8;

// K12 — the table under ServersTableHead: the Auto line, Favourites, then the groups, gap 8. `inUse` names the
// group the connection runs through, Favourites too; `collapsed` lists the groups drawn as their header only. `favourites`: the
// Favourites group's lines, 'empty' for its head alone, null to leave it out of a specimen.
function ServersTableBody({ groups = TABLE_GROUPS, inUse = null, collapsed = [], autoSelected = false, leftOut = null, favourites = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: GROUP_GAP, minWidth: 0 }}>
      {leftOut ? (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
          <TableAutoRow selected={autoSelected} />
          <LeftOut variant="table" expanded={leftOut === 'open'} />
        </div>
      ) : (
        <TableAutoRow selected={autoSelected} />
      )}
      {favourites && <FavouritesGroup empty={favourites === 'empty'} rows={favourites === 'empty' ? [] : favourites} expanded={!collapsed.includes(FAVOURITES)} chip={inUse === FAVOURITES ? 'selected' : 'default'} />}
      {groups.map((g) => (
        <TableGroup key={g.name} {...g} chip={inUse === g.name ? 'selected' : 'default'} expanded={!collapsed.includes(g.name)} />
      ))}
    </div>
  );
}

// ── Cards ──

const SURFACE_STAGE = { background: 'var(--surface)' };
const DRAWER_BODY = 504;
const SHEET_BODY = 358;
const TABLE_INNER = 648;

const row = (label, cell) => ({ label, cells: [cell] });

XP.specs.K8 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Stage padding={16}>
        <SpecGrid
          columns={['в строке', 'в таблице']}
          labelWidth={136}
          colWidth={96}
          rows={[
            { label: 'low · ≤ 150', cells: [<Ping ms={87} />, <Ping ms={87} unit={false} />] },
            { label: 'medium · ≤ 500', cells: [<Ping ms={320} />, <Ping ms={320} unit={false} />] },
            { label: 'high · > 500', cells: [<Ping ms={1200} />, <Ping ms={1200} unit={false} />] },
            { label: 'unavailable', cells: [<Ping ms={null} />, <Ping ms={null} unit={false} />] },
          ]}
        />
      </Stage>
      <Stage padding={16}>
        <SpecGrid
          columns={['protocol line']}
          labelWidth={136}
          colWidth={160}
          rows={[
            row('vless', <ProtocolLine transport="vless" network="xhttp" />),
            row('vmess', <ProtocolLine transport="vmess" network="ws" />),
            row('trojan', <ProtocolLine transport="trojan" network="tcp" />),
            row('anytls', <ProtocolLine transport="anytls" network="tcp" />),
            row('hysteria2', <ProtocolLine transport="hysteria2" />),
            row('tuic', <ProtocolLine transport="tuic" />),
            row('wg', <ProtocolLine transport="wg" />),
            row('awg', <ProtocolLine transport="awg" />),
            row('ss', <ProtocolLine transport="ss" />),
            row('socks', <ProtocolLine transport="socks" unencrypted />),
            row('http', <ProtocolLine transport="http" unencrypted />),
            row('https', <ProtocolLine transport="https" />),
          ]}
        />
      </Stage>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="незашифрованный · строка списка K11 (телефон, 358)">
        <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}>
          <ServerRow {...UNENCRYPTED_SERVER} />
        </Stage>
      </Specimen>
      <Specimen caption={`незашифрованный · строка таблицы K12 (${TABLE_INNER}): знак без слова, слово в подсказке`}>
        {tableStage(<TableRow {...UNENCRYPTED_ROW} />)}
      </Specimen>
      <Specimen caption="незашифрованный · сведения: строка K22 и строка значения F19">
        <Stage width={SHEET_BODY + 24} padding={12} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <SummaryRow label="Protocol">
            <ProtocolLine {...UNENCRYPTED_SERVER.protocol} />
          </SummaryRow>
          <SettingsGroup>
            <ServerNameRow name={UNENCRYPTED_SERVER.name} protocol={UNENCRYPTED_SERVER.protocol} />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={2}
      rules={[
        {
          t: 'Пинг',
          items: [
            'code-s (JetBrains Mono 12/16). Пороги — ping_badge.dart приложения: до 150 включительно — accent-green-fg, до 500 — warning-fg, выше — danger.',
            'За числом «ms» тем же code-s в muted-fg. Figma рисует «ms» 8px — ниже минимума шкалы.',
            'Нет замера — «n/a» в danger.',
            'В таблице advanced число стоит одно, без «ms», выровнено вправо в колонке 56.',
          ],
        },
        {
          t: 'Протокол',
          items: [
            'code-s, «vless xhttp»: протокол в своём цвете, через один пробел транспорт в muted-fg, без знака между ними. Транспорт не обязателен: awg — одно слово.',
            'Цвет задаёт семейство транспорта, а не протокол: на TLS — vless, vmess, trojan, anytls и https-прокси — accent-blue-fg; на QUIC — hysteria2, tuic — accent-green-fg; на WireGuard — wg, awg — warning-fg; ss и прокси без TLS — socks, http — strong-muted. Протокол различает слово.',
            'Прокси по https:// пишется «https», не «http»: это прокси поверх TLS, у него цвет семейства TLS и нет метки. Прокси по http:// пишется «http».',
          ],
        },
        {
          t: 'Незашифрованный сервер',
          items: [
            'Прокси socks:// и http:// шлёт логин и каждый адрес назначения открытым текстом. Такой сервер помечен везде, где показан его протокол: строка списка (K11 и исключённые под Auto в K10, K12), строка таблицы (K12), сведения о подключении (K5, K22), строка сервера в F19 (подтверждение ссылки, «Поделиться» K29). https:// не помечается.',
            'Метка — свой слот через 8 после строки протокола, без знака-разделителя: warning 12 в warning-mark и через 4 слово body-s в warning-fg — цвета каждого предупреждения о незащищённом канале (http-ссылка F2, http-подписка K11). Метка не сжимается; уступает имя сервера.',
            'В колонке Protocol таблицы advanced (120) слово не помещается во всех языках: там стоит один warning 12, слово — в его подсказке. Подключённый сервер показывает метку целиком в сведениях K5 рядом с таблицей.',
            'Это не ошибка и не блок: сервер выбирается и подключается как любой другой. Слово «unencrypted» — черновик до копирайтера.',
          ],
        },
      ]}
    />
  </Spec>
);

const K9_STATES = ['collecting', 'disconnected', 'connecting', 'connected', 'error'];
const BALANCING = 'Balancing across 30 servers';

XP.specs.K9 = () => (
  <Spec>
    <SpecGrid
      columns={K9_STATES}
      labelWidth={96}
      align="start"
      gap="16px 24px"
      rows={[
        { label: 'desktop simple', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus state={s} /></Stage>) },
        { label: 'mobile', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus layout="mobile" state={s} /></Stage>) },
        { label: 'Auto, узел не назван', cells: K9_STATES.map((s) => (s === 'connecting' || s === 'connected' ? <Stage padding="16px 24px"><ConnectionStatus state={s} location={BALANCING} /></Stage> : null)) },
        { label: 'mobile, Proxy', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus layout="mobile" state={s} mode="proxy" /></Stage>) },
        { label: 'desktop, System proxy', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus state={s} mode="system" /></Stage>) },
      ]}
    />
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Desktop simple',
          items: [
            'Под маскотом по центру: статус body-s muted-fg, через 8 — имя сервера headline 20/28 fg.',
            'Статус — home.status: Not connected · Connecting · Connected · Error. Ошибка — статус в danger.',
            'Длительность сессии на desktop живёт в bottom-status-bar (K4), под маскотом её нет.',
          ],
        },
        {
          t: 'Режим прокси (K15, B-0030, ЧЕРНОВИК)',
          items: [
            'Переключателя режима на главной нет: режим — настройка Connection (K15). Когда режим не VPN, строка статуса начинается со слова режима — «Proxy» или «System proxy» в strong-muted; подключено — на месте «Connected» адрес, который дают приложениям, ссылкой F1 link · code (code-s accent-blue, подчёркивание): «Proxy 127.0.0.1:10808». Нажатие открывает адрес и учётные данные (K22): на desktop дровер F12, на телефоне шторка F6 без ×. Бокс ссылки 24 стоит на строке 16 с выносом по 4 сверху и снизу — подключение строку не растит; на телефоне зона нажатия 48 по высоте, невидимая. Подключение и ошибка — слово состояния после слова режима; без подключения — одна фраза «Proxy not running» («System proxy not running»). Отвергнуто: кнопка «Details» рядом с адресом — второй элемент в строке статуса, а нажать хочется на сам адрес; иконка copy у адреса — копирует только адрес, а приложению нужны ещё логин и пароль.',
            'Телефон: после адреса — таймер сессии accent-green, ниже имя сервера и трафик, как в VPN. Режим VPN ничего не добавляет.',
            'Маскот (F4) оставляет свои CONNECT / DISCONNECT: надпись визора — действие, одно в любом режиме, и её бюджет в визоре — 10 знаков своего начертания на шести языках; режим — состояние, его держит строка статуса. Отвергнуто: «START PROXY» / «STOP PROXY» на визоре — не влезает в немецком и дублирует строку статуса.',
          ],
        },
        {
          t: 'Mobile',
          items: [
            'Статус «Connected» body-s muted-fg и через 8 таймер «23m 58s» code-s accent-green-fg, без знака между ними. Через 8 — имя сервера headline.',
            'Ниже через 8 — трафик code-s strong-muted: arrow_downward 12 и «4.2 MB», через 24 — arrow_upward 12 и «429.1 KB», иконка и значение через 8.',
            'Без подключения строка трафика 16 остаётся пустой, чтобы блок не прыгал при подключении.',
          ],
        },
        {
          t: 'Имя сервера',
          items: [
            'Без подключения строки нет: строка 28 остаётся пустой, и подключение ничего ниже не сдвигает.',
            'Connecting, connected и ошибка после подключения называют выбранный или подключённый сервер — его имя, как в списке («Amsterdam 1»): флаг и разделитель за ним сняты, страна читается из флага. Место пользователя не пишется: для него нужен запрос IP-геолокации вне туннеля.',
            'Под балансировщиком (Auto) — пул, «Balancing across 30 servers» (connectionInfo.live.balancing), пока ядро не назвало узел; дальше — имя узла.',
            'Одна строка headline; длинное имя — с многоточием (F7).',
          ],
        },
        {
          t: 'Запуск',
          items: [
            'После старта приложения, пока ядро не прислало первый статус, строка статуса — «Collecting information» body-s muted-fg и три точки за ним; строки имени и трафика пустые, как без подключения. Пришёл статус — строка читает состояние.',
            'Точки — в слоте шириной в три точки, поэтому строка по центру не сдвигается: появляются по одной — нет, одна, две, три — по 0.3s, цикл 1.2s, и снова. С reduced motion три точки стоят неподвижно.',
            'Лоадера на главной нет: раскладку задают сохранённые серверы, они читаются с устройства первыми — маскот появляется сразу на своём месте и больше не двигается (SM9). Пока идёт сбор, маскот в покое на 60 % и не нажимается; с первым статусом — состояние F4 на 100 %.',
          ],
        },
      ]}
    />
  </Spec>
);

const LIST_STATES = ['default', 'hover', 'pressed'];

const drawerStage = (child) => <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}>{child}</Stage>;
const sheetStage = (child) => <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}>{child}</Stage>;

// One provider per priority level of the meta fact.
const META_SAMPLES = [
  ['трафик кончился', PROVIDERS[3]],
  ['срок < 4 дней', { name: 'Glitch VPN', ping: 87, count: '30 servers', used: 5, limit: 20, expiresIn: 3 }],
  ['срок < недели', { name: 'Glitch VPN', ping: 87, count: '30 servers', used: 17, limit: 20, expiresIn: 6 }],
  ['70–100 %', PROVIDERS[1]],
  ['ниже 70 %', PROVIDERS[2]],
  ['без подписки', PROVIDERS[0]],
];

XP.specs.K10 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={[`строка в drawer · ${DRAWER_BODY}`]}
        labelWidth={120}
        rows={[
          ...LIST_STATES.map((s) => row(`Auto · ${s}`, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow state={s} /></Stage>)),
          row('Auto · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow selected /></Stage>),
          row('Auto · mihomo', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow engine="mihomo" /></Stage>),
          ...LIST_STATES.map((s) => row(`Favourites · ${s}`, drawerStage(<FavouritesRow state={s} />))),
          row('Favourites · selected', drawerStage(<FavouritesRow selected />)),
          row('Favourites · пусто', drawerStage(<FavouritesRow empty />)),
          ...LIST_STATES.map((s) => row(`provider · ${s}`, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} state={s} /></Stage>)),
          row('provider · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} selected /></Stage>),
          row('selected · hover', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} selected state="hover" /></Stage>),
          row('selected · pressed', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} selected state="pressed" /></Stage>),
          row('rename', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[0]} rename /></Stage>),
          row('rename · телефон', <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[0]} rename touch /></Stage>),
          row('choice', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[2]} choice /></Stage>),
          row('choice · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} choice selected /></Stage>),
        ]}
      />
      <SpecGrid
        columns={[`мета · drawer ${DRAWER_BODY}`, `мета · шторка ${SHEET_BODY}`]}
        labelWidth={120}
        rows={META_SAMPLES.map(([label, p]) => ({ label, cells: [drawerStage(<ProviderRow {...p} />), sheetStage(<ProviderRow {...p} />)] }))}
      />
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`choose-provider · тело drawer ${DRAWER_BODY} · выбран Glitch VPN, после Auto — Favourites`}>
        <Stage platform="desktop" width={DRAWER_BODY + 32} padding={16} style={SURFACE_STAGE}><ProviderList favourites="some" /></Stage>
      </Specimen>
      <Specimen caption={`choose-provider · тело шторки ${SHEET_BODY} · ⋮ My own servers открыт`}>
        <Stage width={SHEET_BODY + 32} padding={16} height={448} style={SURFACE_STAGE}><ProviderList menu="My own servers" /></Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Состав',
          items: [
            'Поиск F2 «Search by name, protocol or country», через 12 — строка Auto и провайдеры. Провайдеры всегда отсортированы по последнему использованию.',
            'В строке заголовка контейнера (шторки и дровера) после названия, перед ×, — два F1 ghost icon-btn (ListHeadActions, `actions` у Sheet и RightDrawer): reset обновляет все подписки, pulse замеряет пинг всех серверов; на телефоне через 16, чтобы зоны касания 48 встречались, на десктопе через 8; подсказки «Update all» и «Ping all». Тот, что работает, показывает лоадер на месте иконки; второй доступен. Название «Choose a provider» остаётся в одну строку. В списке, где провайдер выбирается не для Home (Route to, Download updates), этих кнопок нет.',
            'Телефон: список тянется вниз от верха — обновляются все подписки, как по reset головы; индикатор жеста — круговой, fg на surface2, пока идёт запрос. Итог — тост только о неудаче: «N subscriptions couldn’t be updated».',
            'Внутри drawer F12 (тело 504) на desktop, внутри шторки F6 (тело 358) на телефоне.',
          ],
        },
        {
          t: 'Строки',
          items: [
            'Двухстрочная строка: 56 на телефоне, 48 в дровере (LIST_ROW_TALL), padding 0 12, радиус 12, gap 12; имя row-title (Fira Sans 500 14/20), через 4 — мета body-s 12/16. Строки на телефоне через 8, в дровере без зазора — их делит собственный padding (LIST_GAP).',
            'Auto: vpn_lock 16 по центру колонки 32 — той же, что у ⋮ провайдеров, поэтому имена стоят ровно; «Least ping across all providers» — стратегия движка пула и пул, пинг. Меню у Auto нет: у каждого движка своя стратегия балансировщика, она задаётся в Settings (K14, K15), а подпись называет стратегию движка пула — Least ping у xray, URL test у mihomo («URL test across all providers»).',
            'Провайдер: ⋮ слева (опции провайдера, у My own servers — опции своих конфигов), имя над метой, лучший пинг провайдера, arrow_forward_ios 12 по центру слота 32 открывает K11.',
            'Опции провайдера (F18): Account и Support — только если подписка дала ссылку; Details — всегда, открывает детали подписки (AS12, AP10, AM14); Send to TV — всегда, после Details: открывает Send to TV K38 с этой подпиской уже выбранной, уходит её адрес (SS17, SS18, SM26); Delete — последним. Send to TV стоит после Details, а не первым: Account и Support уводят в браузер и бывают не у всех, Details и Send to TV работают в приложении — так пункт стоит на одном месте у любой подписки.',
            'За пингом у каждой строки слот 32: шеврон 12 у провайдеров, пустой у Auto и у серверов провайдера (K11) — пинги стоят по одному правому краю.',
            'choice — та же строка в одиночном выборе провайдера (диагностика, K26): без ⋮, пинга и шеврона; радио F3 на месте ⋮, и выбор отмечает только оно — без заливки выбора. Мета — тот же один факт.',
          ],
        },
        {
          t: 'Favourites (B-0471)',
          items: [
            'Строка сразу после Auto (и после строки исключённых под ним), до провайдеров — только в выборе для Home; в Route to (K16) и Download updates (K15) её нет. Порядок тот же, что у плиток TV и планшета (K33, K36): Auto, Favourites, провайдеры.',
            'star 16 по центру колонки 32 — как vpn_lock у Auto; «Favourites» над числом серверов body-s muted-fg; лучший пинг избранного; шеврон 12 в слоте 32 открывает избранное в том же контейнере (K11, ←).',
            'У избранного есть Auto, как у провайдера, — по его серверам. Пока выбран Auto избранного, строка Favourites — выбранная (surface3), как строка провайдера, чей Auto выбран. Заменено (просьба человека, 2026-11-17: «где Auto в избранном?»): «выбранной не бывает» и «без Auto: избранное не пул» — решение дизайнера, не человека.',
            'Выбор помнит, откуда сделан: сервер, выбранный из избранного, оставляет выбранной строку Favourites, а не строку своего провайдера (SS15, SM21; решение человека, 2026-11-17: подсвечивать строку, которую человек не выбирал, — плохой UX). В открытом избранном выбрана строка этого сервера (SM22); у его провайдера ни строка провайдера, ни строка сервера не выбраны — у одного выбора один путь. Тот же сервер, выбранный под своим провайдером, выбирает провайдера, как прежде.',
            'Пусто — строка остаётся на своём месте: «No favourites» на месте числа, без пинга и шеврона; открывать нечего, поэтому строка не нажимается и не подсвечивается. Отвергнуто: прятать строку, пока пусто (место провайдеров прыгает с первой звездой, а TV и планшет держат плитку всегда); открывать пустой список (тап ради строки, которую уже говорит мета).',
          ],
        },
        {
          t: 'Состояния',
          items: [
            'default — без кольца и заливки: один признак на контейнер, строку выдаёт заливка под курсором. hover и pressed на ступень выше контейнера: drawer и шторка — surface, поэтому hover — surface2, pressed — surface3, как строки UI-kit F5. selected — провайдер текущего выбора: нейтральная заливка surface3, на ступень выше hover, без кольца и без цвета.',
            'Выбранная под курсором не меняется: hover и pressed её заливку не трогают.',
            'rename — поле F2 rename вместо имени и меты, в фокусе; строка не растёт, поэтому строки сообщения у поля здесь нет.',
            'rename на телефоне — на всю строку: ⋮, пинг и шеврон уходят, у поля × и ✓ — icon-btn 32 с зоной касания 48 через 16 (F2, rename · телефон), поле 238 из 334. Сохраняют ✓, Done клавиатуры и уход фокуса; отменяют × и «назад» (SM11).',
          ],
        },
        {
          t: 'Мета',
          items: [
            'Мета — один факт, самый срочный, в цвете K4, одна форма в drawer 504 и в шторке 358. Подробности — в сводке подписки K11.',
            'По приоритету: «traffic ended» — danger; срок меньше 4 дней, «expires in 3 days» — danger; срок меньше недели, «expires in 6 days» — warning-fg.',
            'Дальше трафик: при расходе 70–100 % «17 of 20 GB» — warning-fg, иначе «2.3 of 30 GB» — muted-fg. Без данных подписки (My own servers) — число серверов, muted-fg.',
            'После «traffic ended» ничего нет: дата пополнения — в сводке K11. Разделителей нет: один факт в строке.',
          ],
        },
      ]}
    />
  </Spec>
);

const SUMMARY_STATES = [
  ['normal', 'normal'],
  ['unlimited', 'unlimited'],
  ['limit reached', 'reached'],
  ['… with refill', 'refill'],
  ['payment required', 'payment'],
  ['insecure', 'insecure'],
  ['refreshing', 'normal', true],
];

XP.specs.K11 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={[`сводка подписки · ${DRAWER_BODY}`]}
        labelWidth={120}
        align="start"
        rows={SUMMARY_STATES.map(([label, s, refreshing]) => row(label, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><SubscriptionSummary state={s} refreshing={refreshing} /></Stage>))}
      />
      <SpecGrid
        columns={[`строка сервера · ${DRAWER_BODY}`]}
        labelWidth={120}
        rows={[
          ...LIST_STATES.map((s) => row(`server · ${s}`, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} state={s} /></Stage>)),
          row('server · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} selected /></Stage>),
          row('n/a · awg', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...UNMEASURED_SERVER} /></Stage>),
          row('unencrypted · socks', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...UNENCRYPTED_SERVER} /></Stage>),
          row('my server', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} mine /></Stage>),
          row('my · no country', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} flag={null} name="Home router" mine /></Stage>),
          row('my · rename', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} mine rename /></Stage>),
          row('my · rename · телефон', <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} mine rename touch /></Stage>),
          row('Auto · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow caption={autoAcross('Glitch VPN')} lead={16} trailing={false} selected /></Stage>),
          row('Auto · mihomo', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow caption={autoAcross('SecureNet VPN', 'mihomo')} lead={16} trailing={false} /></Stage>),
        ]}
      />
      <SpecGrid
        columns={[`Home · телефон ${SHEET_BODY}`, `Home · десктоп ${DRAWER_BODY}`]}
        labelWidth={120}
        rows={[
          { label: 'rest', cells: [sheetStage(<ServerRow {...SERVERS[1]} home />), drawerStage(<ServerRow {...SERVERS[1]} home desktop />)] },
          { label: 'favourite', cells: [sheetStage(<ServerRow {...SERVERS[0]} home favourite />), drawerStage(<ServerRow {...SERVERS[0]} home desktop favourite />)] },
          { label: 'hover', cells: [null, drawerStage(<ServerRow {...SERVERS[1]} home desktop state="hover" />)] },
          { label: 'favourite · hover', cells: [null, drawerStage(<ServerRow {...SERVERS[0]} home desktop favourite state="hover" />)] },
          { label: 'свой', cells: [sheetStage(<ServerRow {...SERVERS[1]} home mine />), drawerStage(<ServerRow {...SERVERS[1]} home desktop mine state="hover" />)] },
          { label: 'Check ping', cells: [sheetStage(<ServerRow {...SERVERS[1]} home pinging />), drawerStage(<ServerRow {...SERVERS[1]} home desktop pinging />)] },
          { label: 'Favourites', cells: [sheetStage(<ServerRow {...FAVOURITE_SERVERS[1]} home favourite />), drawerStage(<ServerRow {...FAVOURITE_SERVERS[1]} home desktop favourite />)] },
          { label: 'снята в Favourites', cells: [sheetStage(<ServerRow {...FAVOURITE_SERVERS[1]} home />), drawerStage(<ServerRow {...FAVOURITE_SERVERS[1]} home desktop state="hover" />)] },
        ]}
      />
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`choose-server · тело drawer ${DRAWER_BODY} · limit reached with refill, выбран Amsterdam 1 Amsterdam 2, Sindre Germany под указателем`}>
        <Stage platform="desktop" width={DRAWER_BODY + 32} padding={16} style={SURFACE_STAGE}><ServerList selected="Amsterdam 1 Amsterdam 2" home desktop hover="Sindre Germany" /></Stage>
      </Specimen>
      <Specimen caption={`choose-server · тело шторки ${SHEET_BODY} · My own servers, долгое нажатие на Sindre Germany`}>
        <Stage width={SHEET_BODY + 32} padding={16} height={608} style={SURFACE_STAGE}><ServerList provider="My own servers" mine longPress="Sindre Germany" home favourites={['Abred New York']} /></Stage>
      </Specimen>
      <Specimen caption={`Favourites · тело шторки ${SHEET_BODY} · Auto избранного, провайдер вторым рядом`}>
        <Stage width={SHEET_BODY + 32} padding={16} style={SURFACE_STAGE}><ServerList provider="Favourites" servers={FAVOURITE_SERVERS} home /></Stage>
      </Specimen>
      <Specimen caption={`шапка своих серверов и Favourites · тело drawer ${DRAWER_BODY} · вместо сводки`}>
        <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerCountHead /></Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Контейнер',
          items: [
            'Drawer F12 с ← и заголовком «Glitch VPN» на desktop, шторка F6 с ← на телефоне. Тело — блоки через 12: сводка, поиск F2 «Search in Glitch VPN», список.',
            'Список — Auto «Least ping across Glitch VPN» (стратегия движка пула, без меню; у пула на mihomo — «URL test across SecureNet VPN») и серверы: на телефоне через 8, в дровере без зазора. В simple серверы всегда отсортированы по пингу.',
          ],
        },
        {
          t: 'Сводка подписки',
          items: [
            'Строки через 8. Шкала трафика K4 (4, дорожка border 70 %) и справа значение code-s «20 GB / 20 GB»; цвет шкалы по расходу, как в K4.',
            'Под ней строка: статус слева, пополнение справа, body-s. Ниже F1 ghost icon-btn (32 на телефоне, 28 в дровере): account_circle и help_center слева, reset (обновить подписку сейчас) и pulse (замерить пинг) справа, через 16 — зоны касания 48 сходятся. Пока запрос идёт, reset показывает лоадер.',
            'Последняя строка body-s muted-fg: число серверов провайдера слева («30 servers»), «Updated at 13:04 26.08» справа.',
            'reset обновляет подписку и здесь, и в её деталях (секция UPDATES: AS12, AP10, AM14, там же Interval): те же тосты результата.',
            'Телефон: список серверов тянется вниз — обновляются все подписки, как по reset головы списка провайдеров (K10); индикатор тот же.',
          ],
        },
        {
          t: 'Свои серверы',
          items: [
            'У My own servers подписки нет, и на месте сводки — одна строка: число серверов body-s muted-fg слева («5 servers»), pulse (замерить пинг) справа — F1 ghost icon-btn, 32 на телефоне, 28 в дровере. Блоки через 12, как со сводкой.',
            'Пинг своего сервера меряется, как у сервера провайдера: кнопкой pulse и сам — сразу после добавления сервера. Замер идёт без подключения; результат стоит в строке сервера, у My own servers в K10 (лучший), на кнопке главной (SM6) и в таблице K12.',
            'Auto своих серверов выбирает по этому пингу, как Auto провайдера.',
          ],
        },
        {
          t: 'Состояния сводки',
          items: [
            'normal — шкала и «Expires: …»; unlimited — только «Expires: …»; limit reached — шкала danger, «Limit (reached)» и «Expired» в danger.',
            'with refill — как limit reached, справа дата сброса в warning-fg: во флоу «Expired» и «refill 12.08».',
            'payment required — одна строка danger «Payment required. Contact the provider»; insecure — над сводкой строка warning-fg «Warning: the provider uses an insecure connection (http)».',
          ],
        },
        {
          t: 'Строка сервера',
          items: [
            'Флаг 16, имя row-title над строкой протокола K8, пинг K8; у сервера без страны (свой конфиг, имя без флага) на месте флага глиф public 12 в muted-fg, слот той же ширины. За пингом — действия строки (ниже); у Auto на их месте пустой слот той же ширины, и пинги стоят по одному правому краю.',
            'В выборе сервера не для Home (Route to, K16) действий нет: у серверов провайдера ничего за пингом, у своего — ⋮ с опциями своих конфигов.',
            'Свой сервер — состояние rename с полем F2. На телефоне rename занимает строку: флаг остаётся, пинг и действия уходят, × и ✓ — icon-btn 32 с зоной касания 48 рядом с полем (F2, rename · телефон); так же у провайдера в K10.',
            'Состояния — как в K10: default без кольца и заливки, hover surface2, pressed surface3 (на ступень выше surface контейнера), selected — заливка surface3 без кольца.',
          ],
        },
        {
          t: 'Избранное и опции (B-0471, B-0472)',
          items: [
            'Звезда — F1 icon-btn · toggle: контур star_outline — не в избранном, заливка star — в избранном; одно нажатие отмечает и снимает, без тоста. Положение несёт глиф, не цвет, как на TV и планшете (K33, K36).',
            'Телефон: звезда в каждой строке, контур muted-fg, заливка fg; ⋮ нет ни в одной строке, и у своего сервера тоже. Опции любого сервера — долгим нажатием на строку: строка pressed, панель F18 под ней правым краем по кнопкам, как на планшете; у своего в ней ещё Rename, Share, Send to TV и Delete.',
            'Десктоп: слоты звезды 28 и ⋮ 32 через 8 в каждой строке; заполняются под указателем, в фокусе клавиатуры и пока меню открыто — тогда и контур в fg; заливка избранного стоит всегда. Правый клик по строке открывает те же опции.',
            'Опции сервера (F18): «Add to favourites» / «Remove from favourites», «Check ping», у своего ещё Rename, Share, Send to TV и Delete (последним, danger-fg: F13 «Delete server?», затем тост «Server deleted» с Undo). Check ping закрывает меню; лоадер F1 из 3 полос стоит в слоте пинга, пока не придёт число. Список не пересортировывается.',
            'Send to TV (B-0559) — сразу после Share: оба пункта передают сервер дальше, Share — кому угодно QR-кодом или ссылкой, Send to TV — своему ТВ, который этот QR прочесть не может. Открывает Send to TV K38 с этим сервером уже выбранным, шагом глубже в том же контейнере с ← к списку, как Share (SS16, SM23 → SM24, SM25); в advanced ⋮ строки таблицы открывает дровер без ← (SP13). Отвергнуто: Send to TV перед Share — Share сдвинулся бы с привычного места, а свой ТВ у человека один и пункт реже; кнопка «Send to TV» на экране Share K29 — Share это QR и ссылка, третий путь там прячется на шаг глубже, а человек решил: рядом с Share, в опциях.',
            'Favourites (из K10): ← и «Favourites», на месте сводки — число серверов и pulse (Ping all), поиск «Search in Favourites», первой — Auto «Least ping across Favourites»: у избранного есть Auto, как у провайдера, по его серверам (просьба человека, 2026-11-17; заменяет «Auto нет — избранное не пул»); затем серверы всех провайдеров и свои по пингу, вторым рядом — провайдер на месте протокола. Снятая здесь звезда оставляет строку на месте с контуром, пока список не покинут: строки не прыгают, та же звезда возвращает.',
            'Отвергнуто: контур на десктопе в покое (столбец контуров у пингов шумит, а hover у мыши есть); ⋮ у каждой строки телефона (десятки глифов ради редкого действия); ⋮ только у своего сервера на телефоне (решение человека, 2026-11-17: слот ⋮ отнимал у всех строк списка 48, и подпись Auto в My own servers обрезалась; долгое нажатие и так открывает опции сервера провайдера, и один жест для всех серверов проще двух); видимый pulse в строке телефона, как на планшете (третий глиф в 334, пинг одного — редкое действие).',
          ],
        },
      ]}
    />
  </Spec>
);

const TABLE_STATES = ['default', 'hover', 'pressed'];
const SAMPLE_ROW = { name: 'Amsterdam 1', ping: 1200, protocol: { transport: 'vless', network: 'xhttp' }, updated: '12.08.2026' };
const tableStage = (child) => <Stage platform="desktop" width={TABLE_INNER + 24} padding={12}>{child}</Stage>;

XP.specs.K12 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="servers-table · 672 · после Auto — Favourites, затем My own servers и группы по порядку добавления; StreamGuard подключена">
        <Stage platform="desktop" width={672} padding={12} style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <ServersToolbar />
          <ServersTableHead />
          <ServersTableBody groups={[OWN_TABLE_GROUP, ...TABLE_GROUPS]} inUse="StreamGuard VPN" collapsed={['PrivacyLink']} favourites={FAVOURITE_TABLE_ROWS} />
        </Stage>
      </Specimen>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <SpecGrid
          columns={['Automatic']}
          labelWidth={80}
          rows={['default', 'hover', 'pressed', 'selected'].map((s) => row(s, <Stage padding={12}><AutoChip state={s} /></Stage>))}
        />
        <SpecGrid
          columns={['шапка группы · 648']}
          labelWidth={80}
          rows={[
            row('Favourites', tableStage(<FavouritesGroup expanded={false} />)),
            row('Favourites · in use', tableStage(<FavouritesGroup expanded={false} chip="selected" />)),
            row('Favourites · сервер выбран здесь', tableStage(<FavouritesGroup rows={FAVOURITE_TABLE_ROWS.slice(0, 2).map((r, i) => (i === 1 ? { ...r, selected: true } : r))} />)),
            row('Favourites · пусто', tableStage(<FavouritesGroup empty />)),
            row('expanded', tableStage(<GroupHeader name="SecureNet Pro" count="30 servers" />)),
            row('collapsed', tableStage(<GroupHeader name="PrivacyLink" count="35 servers" expanded={false} />)),
            row('in use', tableStage(<GroupHeader name="StreamGuard VPN" count="50 servers" chip="selected" />)),
            row('refreshing', tableStage(<GroupHeader name="SecureNet Pro" count="30 servers" refreshing />)),
            row('my own servers', tableStage(<GroupHeader name="My own servers" count="2 servers" mine />)),
          ]}
        />
      </div>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['строка · 32']}
        labelWidth={96}
        rows={[
          ...TABLE_STATES.map((s) => row(s, tableStage(<TableRow {...SAMPLE_ROW} state={s} />))),
          row('selected', tableStage(<TableRow {...SAMPLE_ROW} selected />)),
          row('favourite', tableStage(<TableRow {...SAMPLE_ROW} favourite />)),
          row('favourite · hover', tableStage(<TableRow {...SAMPLE_ROW} favourite state="hover" />)),
          row('Check ping', tableStage(<TableRow {...SAMPLE_ROW} pinging />)),
          row('in Favourites', tableStage(<TableRow {...FAVOURITE_TABLE_ROWS[0]} favourite />)),
          row('unencrypted', tableStage(<TableRow {...UNENCRYPTED_ROW} />)),
          row('rename', tableStage(<TableRow {...SAMPLE_ROW} options rename />)),
        ]}
      />
      <SpecGrid
        columns={['Auto · 48']}
        labelWidth={96}
        rows={[...TABLE_STATES.map((s) => row(s, tableStage(<TableAutoRow state={s} />))), row('selected', tableStage(<TableAutoRow selected />)), row('mihomo', tableStage(<TableAutoRow engine="mihomo" />))]}
      />
    </div>
    <SpecGrid
      columns={['шапка · ручка края']}
      labelWidth={96}
      rows={[
        row('rest', tableStage(<ServersTableHead />)),
        row('hover', tableStage(<ServersTableHead handle={{ column: 'Protocol', state: 'hover' }} />)),
        row('drag', tableStage(<ServersTableHead handle={{ column: 'Protocol', state: 'drag' }} />)),
      ]}
    />
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Колонки',
          items: [
            'Над таблицей — поиск с двумя icon-btn и шапка K5. Колонки: Server 208 (флаг 16, gap 8, имя row-title), ping 56 вправо, Protocol 120, Updated 80 вправо code-s muted-fg, ячейка действий 64 (звезда 24, через 8 ⋮ 32); gap 24, padding 0 16 0 8.',
            'Server 208 — то, что остаётся в 648 внутри колонки 672: 8 + 208 + 56 + 120 + 80 + 64 + 4 × 24 + 16 = 648.',
            'Ячейка действий есть у каждой строки, у Auto пустая, — колонки не сдвигаются.',
            'Ширина колонок (B-0436): край ping, Protocol и Updated можно тянуть в шапке; ручка — в gap 24 перед колонкой, зона 24 × 24 шапки, волосок 1 × 12 по центру линии: border, под курсором muted-fg, при перетаскивании fg. Курсор на ней — resize-колонки (col-resize). Тянуть влево — колонка шире, и ширину отдаёт Server: он берёт то, что оставили остальные. Минимум: Server 80, ping 48, Protocol 96, Updated 76 — метка шапки и содержимое строки целы; таблица не прокручивается вбок, колонка шире остатка не растёт. Двойной щелчок по ручке возвращает колонке ширину по умолчанию (56, 120, 80). Ширины хранятся на устройстве между запусками, в пикселях макета, и не зависят от масштаба интерфейса.',
          ],
        },
        {
          t: 'Строки',
          items: [
            'Строка 32 — сетка 32 десктопа, радиус 12, без кольца. Таблица лежит на bg, поэтому hover — surface, pressed — surface2, на ступень выше; selected — surface3 без кольца (surface2 в тёмной теме не отличить от hover), под курсором не меняется.',
            'Действия (B-0471, B-0472): звезда — F1 icon-btn · toggle dense 24, контур — не в избранном, заливка — в избранном; ⋮ — опции сервера F18: «Add to favourites» / «Remove from favourites», «Check ping», у своего ещё Rename, Share, Send to TV и Delete (последним, danger-fg: F13 «Delete server?», затем тост «Server deleted» с Undo). Обе видны под указателем, в фокусе клавиатуры и пока меню открыто (тогда и контур в fg); заливка избранного стоит всегда. Правый клик по строке открывает то же меню. Check ping — лоадер F1 из 3 полос у правого края колонки ping, пока не придёт число; таблица не пересортировывается. Отвергнуто: ⋮ у своих серверов в покое (одно правило для всех строк: десятки ⋮ в покое шумят, а hover у мыши есть).',
            'rename — поле F2 rename после флага на месте колонок Server…Updated (536), ячейка действий остаётся: имя правится не в колонке Server (F2, «Ширина и перенос»: имя — от 200).',
            'Auto 48: «Auto» над фразой «Least ping across all providers» body-s muted-fg — стратегия движка пула из Settings (на mihomo «URL test across all providers»), — пинг, протокол, «-», пустой слот ⋮: своего меню у Auto нет. Состояния те же, что в K10.',
          ],
        },
        {
          t: 'Группа',
          items: [
            'Шапка 40: keyboard_arrow_down (раскрыта) или arrow_forward_ios (свёрнута) 12 в 32; имя label strong-muted и «30 servers» body-s muted-fg; линия 1px border на остаток; reset — обновить подписку сейчас, только у групп подписки (у My own servers её нет), пока запрос идёт — лоадер на месте иконки; pulse — замерить пинг серверов группы; оба F1 ghost icon-btn 28, подсказки «Update» и «Check ping»; чип; ⋮ → опции провайдера (у My own servers — опции своих конфигов). gap 12. pulse есть у каждой группы, и у своих серверов: другого места для замера в advanced нет.',
            'Свёрнутая — только шапка. Между группами 8.',
            'Порядок групп (B-0395) — порядок добавления: подписка, добавленная позже, встаёт ниже. My own servers встаёт на самый верх, когда пользователь добавляет в неё сервер. Выбор ничего не двигает: ни выбор сервера, ни чип Automatic, ни подключение не меняют места группы — таблица не прыгает под курсором. По последнему использованию упорядочен только выбор провайдера в Standard (K10), не таблица.',
            'in use — группа, через которую идёт подключение: её показывает только чип в selected. Сама группа без заливки и кольца, как остальные, и стоит на своём месте.',
          ],
        },
        {
          t: 'Favourites (B-0471)',
          items: [
            'Группа сразу после Auto, до групп провайдеров, — порядок TV и планшета. Шапка — как у группы, без того, что принадлежит провайдеру: без reset (обновлять нечего) и без ⋮; pulse — Ping all.',
            'У избранного есть Auto, как у провайдера, — по его серверам. В таблице Auto группы выбирают чипом Automatic, поэтому у шапки Favourites — тот же чип после pulse; selected — туннель идёт через Auto избранного. Отдельной строки Auto в группе нет: у групп провайдеров её нет, и второй способ выбрать то же самое — лишний. Заменено (просьба человека, 2026-11-17): «без чипа Automatic — избранное не пул».',
            'Строки — серверы всех групп со звездой, по пингу; после имени через 8 — провайдер body-s muted-fg, он уступает место первым. Тот же сервер стоит и в своей группе, с заливкой звезды. Выбор помнит, где сделан: строка, выбранная в Favourites, выбрана (surface3) только здесь, а та же строка в группе провайдера — нет (SP12); выбранная в группе провайдера — только там.',
            'Звезда, снятая в Favourites, оставляет строку на месте с контуром, пока не ушли с главной или не свернули группу: строки под курсором не прыгают, та же звезда возвращает.',
            'Пусто — одна шапка: «Favourites» и «No favourites» на месте числа, без шеврона, pulse и чипа; группа не прячется, её место после Auto остаётся.',
          ],
        },
        {
          t: 'Чип Automatic',
          items: [
            '24, радиус 8, padding 0 8, label-s. default — bg и кольцо strong-muted, текст strong-muted; hover — surface; pressed — accent-bg-green.',
            'selected — accent-bg-green, кольцо и текст accent-green-fg: туннель идёт через балансировщик группы (table_group.dart).',
            'Подпись чипа всегда «Automatic».',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  PICKED,
  SELECTED_ROW,
  Flag,
  FLAG_DIR,
  ProtocolLine,
  ConnectionStatus,
  MENUS,
  AutoRow,
  LeftOut,
  LEFT_OUT,
  ProviderRow,
  ProviderList,
  ListHeadActions,
  SubscriptionSummary,
  ServerRow,
  ServerMenu,
  serverMenu,
  FavouritesRow,
  FavouritesGroup,
  FAVOURITE_SERVERS,
  FAVOURITE_TABLE_ROWS,
  ROW_META,
  MetaLine,
  autoAcross,
  ServerList,
  TableAutoRow,
  TableGroup,
  TableRow,
  AutoChip,
  GroupHeader,
  ServersTableBody,
  PROVIDERS,
  SERVERS,
  TABLE_GROUPS,
  OWN_TABLE_GROUP,
});

// ── K29: share a server of the user's own ──

// A server of the user's own, as its share link names it. Made up: no live key.
const SHARED_SERVER = {
  name: 'Amsterdam 1',
  protocol: { transport: 'vless', network: 'xhttp' },
  link: 'vless://5f2c1e9a-7b3d-4c8e-9a61-2d4f8b0c3e75@ams1.example.net:443?security=reality&type=xhttp&sni=www.microsoft.com&fp=chrome#Amsterdam%201',
};

// A server of the user's own that was added from a config, not a link: an AmneziaWG one. Its stored text
// is the config, so the row that holds it is «Config». Made up: the keys are not real.
const SHARED_CONFIG_SERVER = {
  name: 'Home router',
  protocol: { transport: 'awg' },
  config: '[Interface]\nPrivateKey = yJ3kQm7vR2pX9wLc4tB8nF1hZ6sD0aGe5uKqWiYoTlE=\nAddress = 10.8.0.2/32\nJc = 4\nJmin = 40\nJmax = 70\n[Peer]\nPublicKey = Hq8mN2rT5vX0bC7kL1pZ9wD4sF6gJ3yAeUiOoRtYuIc=\nEndpoint = 203.0.113.24:51820\nAllowedIPs = 0.0.0.0/0, ::/0',
};

// A server as one F19 value row: its name in body-s fg and its K8 protocol, 8 apart.
function ServerNameRow({ label = 'Server', name, protocol }) {
  return (
    <SettingsGroupValueRow label={label}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)', minWidth: 0 }}>
        <span style={{ ...T.bodyS, color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 }}>{name}</span>
        <ProtocolLine {...protocol} />
      </div>
    </SettingsGroupValueRow>
  );
}

const QR_SIDE = 240;
const QR_MODULES = 25;
const QR_QUIET = 20;
const QR_FINDERS = [[0, 0], [QR_MODULES - 7, 0], [0, QR_MODULES - 7]];

// A version-2 code's fixed patterns — three finders, their separators, the timing lines, the alignment
// square — over modules drawn from `seed`: a stand-in for the link's code, never a real one.
function qrModules(seed) {
  const dark = Array.from({ length: QR_MODULES }, () => Array(QR_MODULES).fill(false));
  const fixed = Array.from({ length: QR_MODULES }, () => Array(QR_MODULES).fill(false));
  const square = (x0, y0, size, ring) => {
    for (let y = 0; y < size; y += 1) {
      for (let x = 0; x < size; x += 1) {
        const edge = Math.min(x, y, size - 1 - x, size - 1 - y);
        dark[y0 + y][x0 + x] = ring(edge);
        fixed[y0 + y][x0 + x] = true;
      }
    }
  };
  QR_FINDERS.forEach(([x, y]) => {
    square(Math.max(0, x - 1), Math.max(0, y - 1), 8, () => false);
    square(x, y, 7, (edge) => edge !== 1);
  });
  square(16, 16, 5, (edge) => edge !== 1);
  for (let i = 8; i < QR_MODULES - 8; i += 1) {
    dark[6][i] = dark[i][6] = i % 2 === 0;
    fixed[6][i] = fixed[i][6] = true;
  }
  let state = seed;
  for (let y = 0; y < QR_MODULES; y += 1) {
    for (let x = 0; x < QR_MODULES; x += 1) {
      state = (state * 1103515245 + 12345) % 2147483648;
      if (!fixed[y][x]) dark[y][x] = state % 7 < 3;
    }
  }
  return dark;
}

// The link's QR code, 240: the ink on its paper — dark on light in every theme (--qr-ink, --qr-paper) —
// with a 20 quiet zone, radius 12 and a border ring.
function QrCode({ seed = 29 }) {
  const path = qrModules(seed)
    .flatMap((line, y) => line.map((on, x) => (on ? `M${x} ${y}h1v1h-1z` : '')))
    .join('');
  return (
    <div style={{ width: QR_SIDE, height: QR_SIDE, boxSizing: 'border-box', padding: QR_QUIET, borderRadius: 'var(--round-card)', background: 'var(--qr-paper)', boxShadow: ring('var(--border)'), flexShrink: 0 }}>
      <svg viewBox={`0 0 ${QR_MODULES} ${QR_MODULES}`} width={QR_SIDE - 2 * QR_QUIET} height={QR_SIDE - 2 * QR_QUIET} shapeRendering="crispEdges" style={{ display: 'block' }}>
        <path d={path} fill="var(--qr-ink)" />
      </svg>
    </div>
  );
}

// Share — a server of the user's own: its QR code centred, 24 under it one F19 block — the server by
// name and protocol, and the text it was added from in full in code-s, wrapping at its tokens: «Link» for
// a link, «Config» for a config (its lines kept). Copy (F1 «copied») and share, which hands the text to the
// system's share sheet, stand at the right end of that row's label line, so the text takes the row's whole
// width. The same content in the F12 drawer and the F6 sheet.
function ShareServer({ server = SHARED_SERVER, copied = false }) {
  const text = server.config ?? server.link;
  const actions = (
    <>
      <IconBtn icon="copy" copied={copied} />
      <IconBtn icon="share" />
    </>
  );
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-lg)', minWidth: 0 }}>
      <QrCode />
      <SettingsGroup style={{ alignSelf: 'stretch' }}>
        <ServerNameRow name={server.name} protocol={server.protocol} />
        <SettingsGroupValueRow label={server.config ? 'Config' : 'Link'} actions={actions}>
          <span style={{ ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP }}>{breakAtTokens(text)}</span>
        </SettingsGroupValueRow>
      </SettingsGroup>
    </div>
  );
}

XP.specs.K29 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`Share · тело дровера ${DRAWER_BODY}`}>
        <Stage platform="desktop" width={DRAWER_BODY + 32} padding={16} style={SURFACE_STAGE}><ShareServer /></Stage>
      </Specimen>
      <Specimen caption={`Share · тело шторки ${SHEET_BODY} · ссылка скопирована`}>
        <Stage width={SHEET_BODY + 32} padding={16} style={SURFACE_STAGE}><ShareServer copied /></Stage>
      </Specimen>
      <Specimen caption={`Share · тело шторки ${SHEET_BODY} · сервер из конфига AmneziaWG — строка «Config»`}>
        <Stage width={SHEET_BODY + 32} padding={16} style={SURFACE_STAGE}><ShareServer server={SHARED_CONFIG_SERVER} /></Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Где',
          items: [
            'Share в опциях своего сервера (F18; K11, K12): на десктопе в ⋮ строки, на телефоне — долгим нажатием на строку. В simple и на телефоне меняет список серверов на «Share» с ← в том же дровере F12 или шторке F6 без × (SS5, SM5); в advanced ⋮ строки таблицы открывает дровер «Share» без ← (SP3).',
            'Только свои серверы: в опциях сервера провайдера Share нет, их ссылок приложение не отдаёт.',
          ],
        },
        {
          t: 'Содержимое',
          items: [
            'QR-код 240 по центру колонки: тёмные модули на светлой подложке в каждой теме (--qr-ink, --qr-paper — производные от токенов, объявлены по [data-theme] рядом с переменными маскота), тихая зона 20, радиус 12, кольцо border.',
            'Через 24 — один блок F19: строка-значение «Server» — имя body-s fg и через 8 протокол K8; под ней строка-значение с текстом, из которого сервер добавлен, целиком code-s fg, с переносом по токенам, без обрезки.',
            'Подпись строки — по тому, что хранится: «Link» у ссылки, «Config» у конфига (сервер AmneziaWG или WireGuard, добавленный конфигом); строки конфига сохраняются. Что хранится — конфиг или ссылка — говорит парсер.',
            'Два icon-btn 32 через 8 (28 на десктопе) стоят в правом конце строки подписи, над текстом, — строка подписи берёт их высоту, — а текст занимает всю ширину строки: copy — копия подтверждается самой кнопкой (F1 «скопировано»), без тоста; share — отдаёт текст системному «Поделиться».',
          ],
        },
        {
          t: 'Ссылка',
          items: [
            'Ссылка или конфиг — те, из которых сервер добавлен, с именем, которое дал ему пользователь. В них ключ сервера: текст покидает устройство только по копированию, share или чужой камерой с экрана.',
            'Действия «Done» нет: дровер закрывают ×, Esc и скрим, шторку — свайп, «назад» и скрим; ← возвращает к списку.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  SHARED_SERVER,
  SHARED_CONFIG_SERVER,
  ServerNameRow,
  QrCode,
  ShareServer,
});
