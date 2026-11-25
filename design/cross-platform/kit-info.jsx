// Cross-platform app — the «Сведения о подключении» flow's pieces (K22–K25, K31): the connection strip of
// advanced and the phone's connection card, the logs, the Routing Inspector, the record's details and what
// their Share opens. The buttons, the search, the segmented control, the tab strip and the setting card are
// the replicas and K cards they are named after; nothing here knows its window. The frames in
// screens-info.jsx compose these.

const INFO_ONE_LINE = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };
const INFO_LABEL = { ...T.labelS, color: 'var(--muted-fg)' };
const INFO_OVERLINE = { ...T.overline, color: 'var(--muted-fg)' };
const INFO_NOTE = { ...T.bodyS, color: 'var(--muted-fg)' };
const INFO_CODE = { ...T.codeS, color: 'var(--fg)' };
const STRIP_LINE = 'inset 0 -1px 0 0 var(--border)';

// The advanced Info page on the desktop's 32 grid: the connection strip 40, the toolbar 48 round its 32
// controls.
const STRIP_HEIGHT = 40;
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

// ── K22: the connection strip and the phone's connection card ──

const CONNECTION_STATE = {
  connected: { word: 'Connected', color: 'var(--accent-green-fg)' },
  connecting: { word: 'Connecting', color: 'var(--warning-fg)' },
  disconnecting: { word: 'Disconnecting', color: 'var(--warning-fg)' },
  disconnected: { word: 'Disconnected', color: 'var(--muted-fg)' },
  error: { word: 'Error', color: 'var(--danger-fg)' },
};

// connectionInfo.address.*: what a family's slot says when the core reports no address for it.
const ADDRESS_STATES = {
  pending: 'Not reported yet',
  unsupported: 'Not available on this engine',
  disabled: 'Off for this session',
  failed: 'Could not be checked',
};

const LONG_SERVER_NAME = 'Amsterdam 1 · Amsterdam · AMS-04 · VLESS Reality XHTTP · 10 Gbit/s · unlimited traffic · no logs · streaming and torrents allowed · backup route through Frankfurt';

const CONNECTION_SAMPLE = {
  provider: 'Glitch VPN',
  server: 'Amsterdam 1',
  country: 'Netherlands',
  flag: 'nl',
  transport: 'vless',
  network: 'xhttp',
  duration: '23m 58s',
  ipv4: '198.51.100.43',
  ipv6: '2001:db8:381:76cb::',
  downloaded: '4.2 MB',
  uploaded: '429.1 KB',
};

// An address in code-s fg, or the family's phrase in body-s muted-fg.
function AddressValue({ value, state }) {
  if (state) return <span style={{ ...INFO_NOTE, ...INFO_ONE_LINE }}>{ADDRESS_STATES[state]}</span>;
  return <span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{value}</span>;
}

function StatusWord({ state, style }) {
  const look = CONNECTION_STATE[state];
  return <span style={{ ...T.labelS, color: look.color, whiteSpace: 'nowrap', ...style }}>{look.word}</span>;
}

// A slot of the strip: its parts 8 apart (an icon 12 and its value 4 apart), on the strip's centre line.
// `grow` takes all the strip's free width, the one slot that does; the others keep their own.
function StripSlot({ gap = 8, grow = false, children }) {
  return <div style={{ display: 'flex', alignItems: 'center', gap, flex: grow ? '1 1 0' : '0 0 auto', minWidth: 0 }}>{children}</div>;
}

// advanced, under the window header across the body: 40 (the desktop's 32 grid), padding 0 24, slots 24
// apart, a 1 px border line under it. Values are drawn only while connected; otherwise «-» in muted-fg. `selected` false writes
// connectionInfo.notSelected in the server slot. `ipv4State` / `ipv6State` put a family's phrase in place of
// its address.
// The server's name is the strip's one growing slot: it ends in an ellipsis where it does not fit, shows whole in a
// tooltip on hover (`title`) and is copied whole.
// `proxy` ({ mode }, a proxy mode, K15): while connected the status at the strip's end is a slot like IPv4's — «Proxy»
// in label-s muted-fg for both modes, the shortest word, since the server's name gives way to it — and 8 after it the
// address as K9 writes it, the link that opens the proxy's drawer.
function ConnectionStrip({ state = 'connected', connection = CONNECTION_SAMPLE, selected = true, ipv4State, ipv6State, proxy }) {
  const c = connection;
  const live = state === 'connected';
  return (
    <div style={{ height: STRIP_HEIGHT, boxSizing: 'border-box', padding: '0 24px', display: 'flex', alignItems: 'center', gap: 24, boxShadow: STRIP_LINE, flexShrink: 0, minWidth: 0 }}>
      <StripSlot grow>
        {selected ? (
          <>
            <Flag code={c.flag} />
            <span title={c.server} style={{ ...T.bodyS, color: 'var(--fg)', ...INFO_ONE_LINE }}>{c.server}</span>
            <span style={{ ...T.bodyS, color: 'var(--muted-fg)', ...INFO_ONE_LINE }}>{c.country}</span>
          </>
        ) : (
          <span style={{ ...INFO_NOTE, ...INFO_ONE_LINE }}>Server not selected</span>
        )}
      </StripSlot>
      <StripSlot gap={4}>
        <Icon name="avg_time" size={12} color="var(--muted-fg)" />
        {live ? <span style={INFO_CODE}>{c.duration}</span> : NO_VALUE}
      </StripSlot>
      <StripSlot>
        <span style={INFO_LABEL}>IPv4</span>
        {live ? <AddressValue value={c.ipv4} state={ipv4State} /> : NO_VALUE}
      </StripSlot>
      <StripSlot>
        <span style={INFO_LABEL}>IPv6</span>
        {live ? <AddressValue value={c.ipv6} state={ipv6State} /> : NO_VALUE}
      </StripSlot>
      {selected && (
        <StripSlot>
          <ProtocolLine transport={c.transport} network={c.network} />
        </StripSlot>
      )}
      <StripSlot gap={4}>
        <Icon name="arrow_downward" size={12} color="var(--muted-fg)" />
        {live ? <span style={INFO_CODE}>{c.downloaded}</span> : NO_VALUE}
      </StripSlot>
      <StripSlot gap={4}>
        <Icon name="arrow_upward" size={12} color="var(--muted-fg)" />
        {live ? <span style={INFO_CODE}>{c.uploaded}</span> : NO_VALUE}
      </StripSlot>
      {proxy && live ? (
        <StripSlot>
          <span style={INFO_LABEL}>{PROXY.row.label}</span>
          <ProxyAddressLink />
        </StripSlot>
      ) : (
        <StatusWord state={state} />
      )}
    </div>
  );
}

// ── K22: reaching the proxy, in a proxy mode (K15, B-0030) ──

// What an app needs to reach the proxy: the address, and with Auth on the login and the password. `listen` is where the
// proxy listens (K15's LISTEN_ON).
const PROXY_ACCESS = { address: 'Address', url: 'Copy as URL' };
const proxyAccessValues = (auth, listen) => [
  { id: 'address', label: PROXY_ACCESS.address, value: proxyAddress(listen) },
  ...(auth ? [{ id: 'login', label: PROXY.login, value: PROXY_SAMPLE.login }, { id: 'password', label: PROXY.password, value: PROXY_SAMPLE.password }] : []),
];
// What «Copy as URL» copies: socks5://login:password@host:port, or socks5://host:port without Auth.
const proxyUrl = (auth = true, listen = 'localhost') => `socks5://${auth ? `${PROXY_SAMPLE.login}:${PROXY_SAMPLE.password}@` : ''}${proxyAddress(listen)}`;

// The address where a status names it — under the mascot (K9), at the strip's end, in the phone's card, beside the
// advanced home's mode chip (K4): an F1 link · code that opens the panel below.
function ProxyAddressLink({ listen = 'localhost', state, style }) {
  return <BtnLink code label={proxyAddress(listen)} state={state} style={style} />;
}

// The panel's body, one content in the drawer and the sheet: one F19 block of value rows — Address, Login, Password —
// each its value in code-s fg, wrapping at its tokens, and copy at the end of its label's line, which confirms itself
// (F1 «copied»). Nothing is edited here: the values are set in Settings › Connection › Proxy (K15). `copied`: the
// value just copied, or 'url'.
function ProxyAccessBody({ auth = true, listen = 'localhost', copied = null }) {
  return (
    <SettingsGroup>
      {proxyAccessValues(auth, listen).map((v) => (
        <SettingsGroupValueRow key={v.id} label={v.label} actions={<IconBtn icon="copy" copied={copied === v.id} />}>
          <span style={{ ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP }}>{v.value}</span>
        </SettingsGroupValueRow>
      ))}
    </SettingsGroup>
  );
}

// The footer: «Copy as URL», an F1 secondary across the width with copy — the one string an app that takes a proxy URL
// needs (proxyUrl); it confirms itself, the label stays.
const ProxyAccessFooter = ({ copied = null }) => <BtnSecondary label={PROXY_ACCESS.url} icon="copy" copied={copied === 'url'} block />;

// The desktop: the F12 drawer titled with the mode's word; ×, Esc and the scrim close it.
function ProxyAccessDrawer({ mode = 'proxy', ...access }) {
  return (
    <RightDrawer title={connectionModeWord(mode)} footer={<ProxyAccessFooter copied={access.copied} />}>
      <ProxyAccessBody {...access} />
    </RightDrawer>
  );
}

// The phone: the F6 sheet without ×, with the mode row's lan; swipe, Back and the scrim close it.
function ProxyAccessSheet({ mode = 'proxy', ...access }) {
  return (
    <Sheet title={connectionModeWord(mode)} icon={CONNECTION_MODE.icon} close={false} maxHeight={PHONE_SHEET_MAX} footer={<ProxyAccessFooter copied={access.copied} />}>
      <ProxyAccessBody {...access} />
    </Sheet>
  );
}

const SUMMARY_NAME = { ...T.bodyS, color: 'var(--fg)', ...INFO_ONE_LINE };

// The phone's Info screen: K13's setting card with mobiledata_arrows and the status word in its colour;
// under the header the rows, no fill. The session rows — addresses, traffic and duration — read «-» in
// muted-fg without a connection, as the strip does. `selected` false: connectionInfo.notSelected instead of the rows.
// `balancing` names the pool's size in place of one server and its country.
// `proxy` ({ mode }, a proxy mode, K15): the first row is the mode's word and the address as K9 writes it, the link
// that opens the proxy's sheet; «-» while the proxy is not running.
function ConnectionSummaryCard({ state = 'connected', connection = CONNECTION_SAMPLE, selected = true, balancing, ipv4State, ipv6State, proxy }) {
  const c = connection;
  const live = state === 'connected';
  return (
    <SettingCard icon="mobiledata_arrows" title={<StatusWord state={state} style={T.label} />}>
      {selected ? (
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          {proxy && <SummaryRow label={connectionModeWord(proxy.mode)}>{live ? <ProxyAddressLink /> : NO_VALUE}</SummaryRow>}
          <SummaryRow label="Provider">
            <span style={SUMMARY_NAME}>{c.provider}</span>
          </SummaryRow>
          <SummaryRow label="Server Name">
            <span style={SUMMARY_NAME}>{balancing ? `Balancing across ${balancing} servers` : c.server}</span>
          </SummaryRow>
          {!balancing && (
            <SummaryRow label="Country">
              <Flag code={c.flag} />
              <span style={SUMMARY_NAME}>{c.country}</span>
            </SummaryRow>
          )}
          <SummaryRow label="Protocol">
            <ProtocolLine transport={c.transport} network={c.network} />
          </SummaryRow>
          <SummaryRow label="IPv4">{live ? <AddressValue value={c.ipv4} state={ipv4State} /> : NO_VALUE}</SummaryRow>
          <SummaryRow label="IPv6">{live ? <AddressValue value={c.ipv6} state={ipv6State} /> : NO_VALUE}</SummaryRow>
          <SummaryRow label="Downloaded">{live ? <span style={INFO_CODE}>{c.downloaded}</span> : NO_VALUE}</SummaryRow>
          <SummaryRow label="Uploaded">{live ? <span style={INFO_CODE}>{c.uploaded}</span> : NO_VALUE}</SummaryRow>
          <SummaryRow label="Duration">{live ? <span style={INFO_CODE}>{c.duration}</span> : NO_VALUE}</SummaryRow>
        </div>
      ) : (
        <span style={{ ...T.body, color: 'var(--muted-fg)' }}>Server not selected</span>
      )}
    </SettingCard>
  );
}

// ── Shared by K23 and K24: the toolbar strip, its stream actions, the table head and a row's look ──

// advanced: one 48 strip, padding 0 24, a 1 px border line under it, every control 32 on its centre line,
// 12 apart: the level, the search, the icon-btns in a 32 box and Clear at the desktop's control size. The phone's toolbar stacks its lines 12 apart in the same padding and line; its search has a
// line of its own, across the column, and the stream actions go into the screen's header.
function ToolbarStrip({ phone = false, children }) {
  return (
    <div
      style={{
        boxSizing: 'border-box',
        padding: phone ? '12px 16px' : '0 24px',
        height: phone ? undefined : TOOLBAR_HEIGHT,
        display: 'flex',
        flexDirection: phone ? 'column' : 'row',
        alignItems: phone ? 'stretch' : 'center',
        gap: 12,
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

// A table's head: 24, padding 0 16 (the rows' own), overline muted-fg, a 1 px border line under it.
function TableHeadLine({ columns, gap, template }) {
  return (
    <div style={{ height: 24, boxSizing: 'border-box', padding: '0 16px', display: 'grid', gridTemplateColumns: template, gap, alignItems: 'center', boxShadow: STRIP_LINE, flexShrink: 0 }}>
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

// A table's body: the head, 8, then the rows with no gap, the whole inset 8, so a row's 16 padding puts
// its text on the toolbar's 24 inset and a row's fill stops short of the column's edges. The rows scroll
// under the head; nothing scrolls sideways.
function RecordTable({ head, children }) {
  return (
    <div style={{ flex: 1, minHeight: 0, minWidth: 0, boxSizing: 'border-box', padding: '8px 8px 0', display: 'flex', flexDirection: 'column', gap: 8 }}>
      {head}
      <div style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none', display: 'flex', flexDirection: 'column' }}>{children}</div>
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

// ── K23: logs ──

// setLogsVerbosity: Off −1 (the default), Errors 0, Info 1 (with warnings), Debug 2.
const LOG_LEVELS = [
  { id: 'off', label: 'Off' },
  { id: 'errors', label: 'Errors' },
  { id: 'info', label: 'Info' },
  { id: 'debug', label: 'Debug' },
];

const LEVEL_COLOR = {
  error: 'var(--danger-fg)',
  warning: 'var(--warning-fg)',
  info: 'var(--accent-blue-fg)',
  debug: 'var(--strong-muted)',
};

// K14's segmented control, one colour: the selected level is the picked green. It stands at the toolbar's
// control height, 32 on both platforms.
function LogLevelSegmented({ selected = 'off', fill = false }) {
  return <Segmented options={LOG_LEVELS} selected={selected} itemWidth={64} fill={fill} height={TOOLBAR_CONTROL} style={{ alignSelf: 'center', flex: fill ? '1 1 0' : undefined }} />;
}

// The Logs toolbar: «Log level» in label muted-fg and the level, the search, the stream actions. The phone
// puts the level on its own line over the search, which has its line to itself; the stream actions are in
// the screen's header (PhoneStreamActions).
function LogsToolbar({ level = 'info', paused = false, query, phone = false }) {
  const levelLine = (
    <>
      <span style={{ ...T.label, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>Log level</span>
      <LogLevelSegmented selected={level} fill={phone} />
    </>
  );
  const search = <ToolbarSearch placeholder="Search logs" value={query} />;
  if (phone) {
    return (
      <ToolbarStrip phone>
        <ToolbarLine>{levelLine}</ToolbarLine>
        <ToolbarLine>{search}</ToolbarLine>
      </ToolbarStrip>
    );
  }
  return (
    <ToolbarStrip>
      {levelLine}
      {search}
      <StreamActions paused={paused} />
    </ToolbarStrip>
  );
}

// Time 88, Level 56, Component 136, Message the rest. `component` false (LogRow's `withComponent`) leaves the
// Component column out, as the TV does (K35, TV32): the message keeps the width, and the component still leaves
// with Send.
const logTemplate = (component = true) => (component ? '88px 56px 136px minmax(0, 1fr)' : '88px 56px minmax(0, 1fr)');
const LOG_GAP = 24;

function LogsTableHead({ component = true }) {
  const columns = component ? ['Time', 'Level', 'Component', 'Message'] : ['Time', 'Level', 'Message'];
  return <TableHeadLine columns={columns} gap={LOG_GAP} template={logTemplate(component)} />;
}

// A log line: 32, padding 0 16, radius 12, code-s on one line each, cut with an ellipsis: the time in
// muted-fg, the level as the core writes it in its colour, the component in strong-muted, the message in fg.
function LogRow({ time, level, component, message, state = 'default', withComponent = true }) {
  return (
    <div style={{ height: 32, boxSizing: 'border-box', padding: '0 16px', borderRadius: 12, display: 'grid', gridTemplateColumns: logTemplate(withComponent), gap: LOG_GAP, alignItems: 'center', flexShrink: 0, ...RECORD_LOOK[state] }}>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...INFO_ONE_LINE }}>{time}</span>
      <span style={{ ...T.codeS, color: LEVEL_COLOR[level], ...INFO_ONE_LINE }}>{level}</span>
      {withComponent && <span style={{ ...T.codeS, color: 'var(--strong-muted)', ...INFO_ONE_LINE }}>{component}</span>}
      <span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{message}</span>
    </div>
  );
}

const rowState = (i, selected, hover) => (i === selected ? 'selected' : i === hover ? 'hover' : 'default');

function LogsTable({ rows = SAMPLE_LOGS, selected = null, hover = null }) {
  return (
    <RecordTable head={<LogsTableHead />}>
      {rows.map((r, i) => (
        <LogRow key={i} {...r} state={rowState(i, selected, hover)} />
      ))}
    </RecordTable>
  );
}

// The phone's log line: the time in muted-fg and the level in its colour over the message in fg.
function PhoneLogRow({ time, level, message, state = 'default' }) {
  return (
    <PhoneRecord
      state={state}
      top={
        <>
          <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{time}</span>
          <span style={{ ...T.codeS, color: LEVEL_COLOR[level], whiteSpace: 'nowrap' }}>{level}</span>
        </>
      }
      bottom={<span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{message}</span>}
    />
  );
}

// At Info: info, warnings and errors.
const SAMPLE_LOGS = [
  { time: '12:47:04.349', level: 'info', component: 'proxy', message: 'XtlsPadding 59 1254 2' },
  { time: '12:47:04.448', level: 'info', component: 'proxy', message: 'Xtls Unpadding new block, content 2848 padding 53 command 0' },
  { time: '12:47:04.448', level: 'info', component: 'proxy', message: 'XtlsFilterTls found tls 1.3! 1163 TLS_AES_128_GCM_SHA256' },
  { time: '12:47:04.607', level: 'info', component: 'proxy', message: 'CopyRawConn (maybe) readv' },
  { time: '12:47:04.865', level: 'info', component: 'app/stats', message: 'Stats: rx=12764685032, tx=473809554, durationMs=19930836' },
  { time: '12:47:05.949', level: 'info', component: 'app/dns', message: 'FakeDNS got answer: api2.cursor.sh [198.19.185.29]' },
  { time: '12:47:05.956', level: 'info', component: 'proxy/socks', message: 'TCP Connect request to tcp:198.19.185.29:443' },
  { time: '12:47:05.956', level: 'warning', component: 'app/dispatcher', message: 'sniffed domain: api2.cursor.sh' },
  { time: '12:47:05.956', level: 'info', component: 'app/dispatcher', message: 'taking detour [proxy] for [tcp:api2.cursor.sh:443]' },
  { time: '12:47:05.956', level: 'info', component: 'transport/internet/tcp', message: 'dialing TCP to tcp:198.51.100.61:443' },
  { time: '12:47:06.188', level: 'error', component: 'proxy/vless/outbound', message: 'failed to process outbound traffic: tunneling request to tcp:api2.cursor.sh:443 via 198.51.100.61:443 timed out' },
  { time: '12:47:06.204', level: 'info', component: 'app/dispatcher', message: 'taking detour [direct] for [udp:ya.ru:443]' },
  { time: '12:47:06.311', level: 'info', component: 'proxy/freedom', message: 'connection opened to udp:ya.ru:443, local endpoint 10.0.14.23:51402' },
  { time: '12:47:06.540', level: 'info', component: 'app/stats', message: 'Stats: rx=12764701280, tx=473812006, durationMs=19931511' },
];

// The four levels side by side for the card; debug appears only at Debug.
const LEVEL_SAMPLES = [
  SAMPLE_LOGS[4],
  { time: '12:47:05.949', level: 'debug', component: 'proxy/socks', message: 'send packet to udp:1.1.1.1:53 with 32 bytes' },
  SAMPLE_LOGS[7],
  SAMPLE_LOGS[10],
];

// ── K24: the Routing Inspector ──

// Which outcome a connection had: block and a rejected connection are reject, direct is direct, and
// whatever leaves through a server is proxy — the tags proxy and proxy-N, and a named server, group or chain
// (a rule's «server» outcome, K16), which carries its `target`. The core's own plumbing (dns-out, exitecho)
// has no outcome: no tab but All shows it.
function outcomeOf({ outbound, target }) {
  if (target) return 'proxy';
  if (outbound === 'direct') return 'direct';
  if (outbound === 'block' || outbound === 'reject' || outbound === 'rejected') return 'reject';
  if (/^proxy(-\d+)?$/.test(outbound)) return 'proxy';
  return null;
}

// The core's outbound tag in its K16 colour: proxy and proxy-N accent-green, direct accent-blue, block and
// a rejected connection accent-pink, the core's own plumbing strong-muted. A connection that took a named
// server, group or chain is not coloured: it carries its `target`, written by NamedOutbound.
const outcomeColor = (outbound) => OUTBOUND[outcomeOf({ outbound })]?.accent ?? 'var(--strong-muted)';

// The outcome filter's tabs: the outcome words as the engine writes them, lower case, and «All» before them,
// capitalised — it is the product's word, translated, as the rules filter's «All» is.
const OUTCOME_FILTERS = [
  { id: 'all', label: 'All' },
  { id: 'direct', label: 'direct' },
  { id: 'proxy', label: 'proxy' },
  { id: 'reject', label: 'reject' },
];

const byOutcome = (rows, filter) => (filter === 'all' ? rows : rows.filter((row) => outcomeOf(row) === filter));

// K14's segmented control, one colour, as the log level is: the selected tab is the picked green, the others
// strong-muted, and the outcomes keep their colours on the records under it. It stands at the toolbar's
// control height, 32 on both platforms, its four tabs one width — 72 holds the longest word; on the phone it
// fills its line.
function OutcomeFilter({ selected = 'all', hover = null, fill = false, disabled = false }) {
  return <Segmented options={OUTCOME_FILTERS} selected={selected} hover={hover} itemWidth={72} fill={fill} disabled={disabled} height={TOOLBAR_CONTROL} style={{ alignSelf: 'center', flex: fill ? '1 1 0' : undefined }} />;
}

// The Routing Inspector's toolbar: no level — the level drives logs, not the inspector — and the outcome
// filter in the level's place, before the search. The recording (K24, B-0577) takes the place pause held in
// the logs' toolbar, so Clear and Share stand where they stand in Logs: `recording` idle | recording |
// stopped, `time` the time left, `count` what the buffer holds. Before the first recording (idle) Start
// recording already stands in its place, beside how long a recording runs, and the filter, the search, Clear and
// Share, which have nothing to act on, are disabled; the list under them is the plain empty line. The phone
// puts the recording on a line of its own over the filter, the filter on its own line over the search, which
// has its line to itself; Clear and Share are in the screen's header (PhoneInspectorActions).
function InspectorToolbar({ filter = 'all', filterHover = null, query, phone = false, recording = 'stopped', time, count = SAMPLE_CONNECTIONS.length }) {
  const idle = recording === 'idle';
  const search = <ToolbarSearch placeholder="Search hosts" value={query} disabled={idle} />;
  const outcomes = <OutcomeFilter selected={filter} hover={filterHover} fill={phone} disabled={idle} />;
  if (phone) {
    return (
      <ToolbarStrip phone>
        <PhoneRecordingLine state={recording} time={time} count={count} />
        <ToolbarLine>{outcomes}</ToolbarLine>
        <ToolbarLine>{search}</ToolbarLine>
      </ToolbarStrip>
    );
  }
  return (
    <ToolbarStrip>
      {outcomes}
      {search}
      <RecordingControl state={recording} time={time} count={count} />
      <BtnSecondary icon="delete_forever" label="Clear" state={idle ? 'disabled' : 'calm'} />
      <IconBtn icon="share" style={TOOLBAR_ICON_BTN} state={idle ? 'disabled' : 'calm'} />
    </ToolbarStrip>
  );
}

// The Inspector lists routes (the person, 2026-11-25). An empty buffer — before the first recording, or just
// cleared — reads «Nothing recorded»; a tab or a search that leaves no route of a buffer that has some reads «No
// routes».
const INSPECTOR_EMPTY = { buffer: 'Nothing recorded', filtered: 'No routes' };

// A list with nothing to show: one line in body muted-fg on the rows' text inset, no illustration, as an empty
// list reads elsewhere (K16 «No rules», K30 «No notifications»). The table's head stays over it. `buffer`: the
// buffer itself is empty, not only what the tab and the search leave.
function NoConnections({ phone = false, buffer = false }) {
  return (
    <div style={{ height: phone ? 48 : 32, boxSizing: 'border-box', padding: phone ? '0 12px' : '0 16px', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
      <span style={{ ...T.body, color: 'var(--muted-fg)', ...INFO_ONE_LINE }}>{INSPECTOR_EMPTY[buffer ? 'buffer' : 'filtered']}</span>
    </div>
  );
}

// The rule is a column only while the engine reports one (Mihomo); without it host and source take its width.
// The outbound's 128 holds a group's name after its glyph. The rule keeps at least 120: beside the details
// column (780) host and source give way, down to 120 each, before it does.
const INSPECTOR_TEMPLATE = {
  rule: '88px 32px minmax(120px, 152px) minmax(120px, 136px) 64px 128px minmax(120px, 1fr)',
  noRule: '88px 32px minmax(0, 3fr) minmax(0, 2fr) 64px 128px',
};
const INSPECTOR_GAP = 8;

function InspectorTableHead({ rule = true }) {
  const columns = ['Time', 'Net', 'Host', 'Source', 'Inbound', 'Outbound'];
  return <TableHeadLine columns={rule ? [...columns, 'Rule'] : columns} gap={INSPECTOR_GAP} template={INSPECTOR_TEMPLATE[rule ? 'rule' : 'noRule']} />;
}

// The outbound of a connection that took a named server, group or chain (a rule's «server» outcome, K16):
// the target's name in fg with the glyph the Route to picker gives it — a server its flag, a group vpn_lock
// and its provider's Auto, a chain its servers with arrow_forward 12 muted between, three as «first → … →
// exit» — on one line, cut with an ellipsis; never the proxy, direct or block colours. `text` is the role:
// code-s in a row, code in K25. `stacked` (K25) writes a chain whole, as K16 does: a hop per line, each after
// its number in muted-fg, so the server traffic leaves through is always read.
function NamedOutbound({ target, text = T.codeS, stacked = false }) {
  if (stacked && target.kind === 'chain') {
    return (
      <span style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        {target.hops.map((hop, i) => (
          <span key={i} style={{ minHeight: 20, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
            <span style={{ ...text, color: 'var(--muted-fg)', width: 12, flexShrink: 0 }}>{i + 1}</span>
            <TargetLine target={{ kind: 'server', hops: [hop] }} text={text} dense />
          </span>
        ))}
      </span>
    );
  }
  return (
    <span style={{ display: 'flex', minWidth: 0, overflow: 'hidden' }}>
      <TargetLine target={target} text={text} dense />
    </span>
  );
}

// A connection: 32, padding 0 16, gap 8, radius 12, code-s: the time and network in muted-fg, host:port in
// strong-muted, source and inbound in fg, the outbound tag in its colour — or a named target — the rule in fg.
function InspectorRow({ time, network, host, source, inbound, outbound, target, rule, state = 'default', showRule = true }) {
  const cell = (text, color = 'var(--fg)') => <span style={{ ...T.codeS, color, ...INFO_ONE_LINE }}>{text}</span>;
  return (
    <div style={{ height: 32, boxSizing: 'border-box', padding: '0 16px', borderRadius: 12, display: 'grid', gridTemplateColumns: INSPECTOR_TEMPLATE[showRule ? 'rule' : 'noRule'], gap: INSPECTOR_GAP, alignItems: 'center', flexShrink: 0, ...RECORD_LOOK[state] }}>
      {cell(time, 'var(--muted-fg)')}
      {cell(network, 'var(--muted-fg)')}
      {cell(host, 'var(--strong-muted)')}
      {cell(source)}
      {cell(inbound)}
      {target ? <NamedOutbound target={target} /> : cell(outbound, outcomeColor(outbound))}
      {showRule && cell(rule)}
    </div>
  );
}

// `filter`: the outcome tab; `selected` and `hover` count the rows it leaves.
function InspectorTable({ rows = SAMPLE_CONNECTIONS, filter = 'all', selected = null, hover = null, rule = true }) {
  const shown = byOutcome(rows, filter);
  return (
    <RecordTable head={<InspectorTableHead rule={rule} />}>
      {shown.length ? shown.map((r, i) => <InspectorRow key={i} {...r} showRule={rule} state={rowState(i, selected, hover)} />) : <NoConnections buffer={!rows.length} />}
    </RecordTable>
  );
}

// The phone's list of connections under the outcome tab.
function PhoneInspectorList({ rows = SAMPLE_CONNECTIONS, filter = 'all', selected = null, hover = null }) {
  const shown = byOutcome(rows, filter);
  return (
    <PhoneRecordList>
      {shown.length ? shown.map((r, i) => <PhoneInspectorRow key={i} {...r} state={rowState(i, selected, hover)} />) : <NoConnections phone buffer={!rows.length} />}
    </PhoneRecordList>
  );
}

// The phone's connection: host:port in fg over the time, the network and the outbound in their colours, or
// the named target, which gives way first.
function PhoneInspectorRow({ time, network, host, outbound, target, state = 'default' }) {
  return (
    <PhoneRecord
      state={state}
      top={<span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{host}</span>}
      bottom={
        <>
          <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{time}</span>
          <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{network}</span>
          {target ? <NamedOutbound target={target} /> : <span style={{ ...T.codeS, color: outcomeColor(outbound), whiteSpace: 'nowrap' }}>{outbound}</span>}
        </>
      }
    />
  );
}

const SAMPLE_CONNECTIONS = [
  { time: '12:47:04.448', network: 'udp', host: 'api.telegram.org:443', source: '10.0.14.23:51314', inbound: 'tun', outbound: 'proxy-2', rule: 'GeoSite telegram' },
  { time: '12:47:04.733', network: 'udp', host: '[2a00:1450:4001:82a::200e]:443', source: '[fd12::1]:39201', inbound: 'tun', outbound: 'block', rule: 'GeoSite ads' },
  { time: '12:47:04.766', network: 'tcp', host: 'netflix.com:443', source: '10.0.14.23:50097', inbound: 'tun', outbound: 'route', target: ROUTE_TARGETS.server, rule: 'Domain netflix.com' },
  { time: '12:47:04.810', network: 'tcp', host: 'api.openai.com:443', source: '10.0.14.23:50112', inbound: 'tun', outbound: 'proxy-2', rule: 'GeoSite openai' },
  { time: '12:47:04.892', network: 'tcp', host: '192.168.1.1:80', source: '192.168.1.42:61003', inbound: 'tun', outbound: 'direct', rule: 'GeoIP private' },
  { time: '12:47:04.955', network: 'tcp', host: 'www.twitch.tv:443', source: '10.0.14.23:50140', inbound: 'tun', outbound: 'route', target: ROUTE_TARGETS.group, rule: 'GeoSite twitch' },
  { time: '12:47:05.018', network: 'tcp', host: 'twitter.com:443', source: '192.168.1.42:59330', inbound: 'tun', outbound: 'proxy', rule: 'GeoSite twitter' },
  { time: '12:47:05.131', network: 'tcp', host: 'bank.example.com:443', source: '10.0.14.23:50201', inbound: 'tun', outbound: 'route', target: ROUTE_TARGETS.chain, rule: 'Domain bank.example.com' },
  { time: '12:47:05.187', network: 'tcp', host: 'mail.example.org:993', source: '10.0.14.23:50233', inbound: 'tun', outbound: 'route', target: { kind: 'chain', hops: [...ROUTE_TARGETS.chain.hops, { flag: 'fi', name: 'Ragadas Helsinki 4' }] }, rule: 'Domain example.org' },
  { time: '12:47:05.244', network: 'tcp', host: 'registry.npmjs.org:443', source: '192.168.1.42:60477', inbound: 'tun', outbound: 'direct', rule: 'Domain npmjs.org' },
  { time: '12:47:05.390', network: 'tcp', host: 'youtube.com:443', source: '10.0.14.23:50318', inbound: 'tun', outbound: 'proxy', rule: 'GeoSite youtube' },
  { time: '12:47:05.512', network: 'udp', host: 'ya.ru:443', source: '10.0.14.23:51402', inbound: 'tun', outbound: 'direct', rule: 'GeoSite category-ru' },
  { time: '12:47:05.640', network: 'tcp', host: 'doubleclick.net:443', source: '10.0.14.23:50421', inbound: 'tun', outbound: 'block', rule: 'GeoSite ads' },
  { time: '12:47:05.771', network: 'tcp', host: 'github.com:443', source: '192.168.1.42:60511', inbound: 'tun', outbound: 'proxy', rule: 'Match' },
  { time: '12:47:05.903', network: 'tcp', host: 'cdn.discordapp.com:443', source: '10.0.14.23:50533', inbound: 'tun', outbound: 'proxy', rule: 'GeoSite discord' },
  { time: '12:47:06.087', network: 'tcp', host: 'sberbank.ru:443', source: '10.0.14.23:50604', inbound: 'tun', outbound: 'direct', rule: 'GeoSite category-ru' },
  { time: '12:47:06.215', network: 'udp', host: 'api.telegram.org:443', source: '10.0.14.23:51320', inbound: 'tun', outbound: 'proxy-2', rule: 'GeoSite telegram' },
  { time: '12:47:06.402', network: 'tcp', host: '1.1.1.1:443', source: '10.0.14.23:50688', inbound: 'tun', outbound: 'proxy', rule: 'IPCIDR 1.1.1.1/32' },
];

// ── K25: the record's details ──

// advanced: the inline column right of the table — 344, a 1 px border line on its left (inset), no fill,
// no scrim; the table beside it narrows to 780 and stays live.
const DETAILS_COLUMN = 344;
const DETAIL_LABEL_COLUMN = 96;
const DETAIL_VALUE = { ...T.code, color: 'var(--fg)' };

// A field: the label in label-s muted-fg in a 96 column, 8, the value in code 14/20 on one line. `stacked`
// puts the value under its label, 4 apart, wrapping freely (the log message). A value of several lines (a
// chain's hops) keeps its label on its first line.
function DetailField({ label, stacked = false, children }) {
  if (stacked) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        <span style={{ ...INFO_LABEL, height: 20, display: 'flex', alignItems: 'center' }}>{label}</span>
        <span style={{ ...DETAIL_VALUE, overflowWrap: 'anywhere' }}>{children}</span>
      </div>
    );
  }
  return (
    <div style={{ minHeight: 20, display: 'flex', alignItems: 'flex-start', gap: 8, minWidth: 0 }}>
      <span style={{ ...INFO_LABEL, width: DETAIL_LABEL_COLUMN, flexShrink: 0, height: 20, display: 'flex', alignItems: 'center' }}>{label}</span>
      <div style={{ flex: 1, minWidth: 0, minHeight: 20, display: 'flex', alignItems: 'center' }}>{children}</div>
    </div>
  );
}

const detailValue = (text, color = 'var(--fg)') => <span style={{ ...DETAIL_VALUE, color, ...INFO_ONE_LINE }}>{text}</span>;

// The record's name: a log by its time, a connection by its host. The column's header sets it in code 14/20
// on one line; the sheet keeps F6's title role, which wraps to two lines and is never cut.
const columnTitle = (text) => <span style={{ ...DETAIL_VALUE, ...INFO_ONE_LINE, display: 'block' }}>{text}</span>;
const sheetTitle = (text) => <span style={{ overflowWrap: 'anywhere' }}>{text}</span>;

const copyAction = (copied, block) => <BtnSecondary size={block ? 'regular' : 'compact'} block={block} icon="copy" label="Copy JSON" copied={copied} />;

// The two containers of the same fields. column (advanced): padding 16, gap 12; the header 32 — the record's
// name and the F1 icon-btn × at the right; the fields 12 apart; «Copy JSON», an F1 secondary compact, pinned
// at the bottom. sheet (phone): the F6 sheet without ×, the name as its title, the fields in its body and
// «Copy JSON» a full-width F1 secondary as its footer. `copied`: the second after a copy.
function RecordDetails({ title, container = 'column', copied = false, children }) {
  const fields = <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>{children}</div>;
  if (container === 'sheet') {
    return (
      <Sheet title={sheetTitle(title)} close={false} footer={copyAction(copied, true)}>
        {fields}
      </Sheet>
    );
  }
  return (
    <div style={{ width: DETAILS_COLUMN, height: '100%', flexShrink: 0, boxSizing: 'border-box', padding: 16, boxShadow: 'inset 1px 0 0 0 var(--border)', display: 'flex', flexDirection: 'column', gap: 12, minHeight: 0 }}>
      <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
        <div style={{ flex: 1, minWidth: 0 }}>{columnTitle(title)}</div>
        <IconBtn icon="close" />
      </div>
      <div style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'thin' }}>{fields}</div>
      <div style={{ display: 'flex', flexShrink: 0 }}>{copyAction(copied, false)}</div>
    </div>
  );
}

// A log: named by its time; the level in its colour, the component, the whole message.
function LogDetails({ log = SAMPLE_LOGS[4], container, copied }) {
  return (
    <RecordDetails title={log.time} container={container} copied={copied}>
      <DetailField label="Level">{detailValue(log.level, LEVEL_COLOR[log.level])}</DetailField>
      <DetailField label="Component">{detailValue(log.component)}</DetailField>
      <DetailField label="Message" stacked>
        {log.message}
      </DetailField>
    </RecordDetails>
  );
}

// host:port, IPv6 in brackets, as the core writes it → the host and the port.
function splitAddress(address) {
  const at = address.lastIndexOf(':');
  return { host: address.slice(0, at).replace(/^\[|\]$/g, ''), port: address.slice(at + 1) };
}

const ENGINE_NAME = { mihomo: 'Mihomo', xray: 'Xray-Core' };

// A connection: named by its host; the port, network, source, inbound, the outbound in its colour or its
// named target, the engine, the time and the rule. Xray-Core reports no rule: the rule's line says so in
// body-s muted-fg.
function ConnectionDetails({ connection = SAMPLE_CONNECTIONS[0], engine = 'mihomo', container, copied }) {
  const c = connection;
  const { host, port } = splitAddress(c.host);
  return (
    <RecordDetails title={host} container={container} copied={copied}>
      <DetailField label="Port">{detailValue(port)}</DetailField>
      <DetailField label="Network">{detailValue(c.network)}</DetailField>
      <DetailField label="Source">{detailValue(c.source)}</DetailField>
      <DetailField label="Inbound">{detailValue(c.inbound)}</DetailField>
      <DetailField label="Outbound">{c.target ? <NamedOutbound target={c.target} text={T.code} stacked /> : detailValue(c.outbound, outcomeColor(c.outbound))}</DetailField>
      <DetailField label="Engine">{detailValue(ENGINE_NAME[engine])}</DetailField>
      <DetailField label="Time">{detailValue(c.time)}</DetailField>
      <DetailField label="Rule">{engine === 'mihomo' ? detailValue(c.rule) : <span style={{ ...INFO_NOTE, ...INFO_ONE_LINE }}>{`Not reported by ${ENGINE_NAME[engine]}`}</span>}</DetailField>
    </RecordDetails>
  );
}

// ── K31: Share — a preview of what leaves, with app names or without ──

// A sample record's text marks what RecordRedactor changes on the way out: {ip:…} leaves as <ip>, {server:…}
// — a stored server's host — as <server>, and {app:…} — an app's package or executable — as it is, or as
// <app> with «Hide app names» on. The screen shows every part as it is.
const REDACTED_PART = /\{(ip|server|app):([^}]*)\}/g;
const asShown = (text) => text.replace(REDACTED_PART, '$2');
const asShared = (text, hideApps) => text.replace(REDACTED_PART, (_, kind, part) => (kind === 'app' && !hideApps ? part : `<${kind}>`));

// What leaves carries the time in UTC; the samples' device is three hours ahead of it.
const sharedTime = (time) => `2026-11-14T${String(Number(time.slice(0, 2)) - 3).padStart(2, '0')}${time.slice(2)}Z`;

// A Mihomo session — the engine is the log's component and a connection's engine. In its log an app is
// named in brackets after the connection's source and in a process rule: Windows names the executable,
// Android the package.
const SHARE_ENGINE = 'mihomo';
const SHARE_LOGS = {
  windows: [
    { time: '12:47:04.448', level: 'info', text: '[TCP] {ip:10.0.14.23}:50097({app:telegram.exe}) --> api.telegram.org:443 match ProcessName({app:telegram.exe}) using proxy' },
    { time: '12:47:04.512', level: 'info', text: '[UDP] {ip:10.0.14.23}:51314({app:telegram.exe}) --> {ip:149.154.167.51}:443 match ProcessName({app:telegram.exe}) using proxy' },
    { time: '12:47:04.766', level: 'info', text: '[TCP] {ip:10.0.14.23}:50112({app:chrome.exe}) --> netflix.com:443 match DomainSuffix(netflix.com) using proxy' },
    { time: '12:47:04.892', level: 'info', text: '[TCP] {ip:192.168.1.42}:61003({app:chrome.exe}) --> {ip:192.168.1.1}:80 match GeoIP(private) using DIRECT' },
    { time: '12:47:05.131', level: 'warning', text: '[TCP] dial proxy (match DomainSuffix/discord.gg) {ip:10.0.14.23}:50233({app:discord.exe}) --> gateway.discord.gg:443 error: dial tcp {server:198.51.100.61}:443: i/o timeout' },
    { time: '12:47:05.244', level: 'info', text: '[TCP] {ip:10.0.14.23}:50240({app:steam.exe}) --> store.steampowered.com:443 match ProcessName({app:steam.exe}) using DIRECT' },
    { time: '12:47:05.390', level: 'info', text: '[TCP] {ip:10.0.14.23}:50318({app:chrome.exe}) --> youtube.com:443 match GeoSite(youtube) using proxy' },
    { time: '12:47:05.640', level: 'info', text: '[TCP] {ip:10.0.14.23}:50421({app:chrome.exe}) --> doubleclick.net:443 match GeoSite(ads) using REJECT' },
  ],
  android: [
    { time: '12:47:04.448', level: 'info', text: '[TCP] {ip:172.19.0.1}:41862({app:org.telegram.messenger}) --> api.telegram.org:443 match ProcessName({app:org.telegram.messenger}) using proxy' },
    { time: '12:47:04.766', level: 'info', text: '[TCP] {ip:172.19.0.1}:41870({app:com.android.chrome}) --> netflix.com:443 match DomainSuffix(netflix.com) using proxy' },
    { time: '12:47:05.131', level: 'warning', text: '[TCP] dial proxy (match GeoSite/youtube) {ip:172.19.0.1}:41902({app:com.google.android.youtube}) --> youtube.com:443 error: dial tcp {server:198.51.100.61}:443: i/o timeout' },
    { time: '12:47:05.244', level: 'info', text: '[TCP] {ip:172.19.0.1}:41915({app:com.weather.tracker}) --> api.weather.example:443 match ProcessName({app:com.weather.tracker}) using DIRECT' },
    { time: '12:47:05.390', level: 'info', text: '[TCP] {ip:172.19.0.1}:41933({app:com.google.android.youtube}) --> youtube.com:443 match GeoSite(youtube) using proxy' },
    { time: '12:47:05.640', level: 'info', text: '[TCP] {ip:172.19.0.1}:41940({app:com.android.chrome}) --> doubleclick.net:443 match GeoSite(ads) using REJECT' },
  ],
};

// A Mihomo session's connections; a process rule names the app.
const shareConnection = (time, network, host, source, outbound, rule) => ({ time, network, host, source, inbound: 'tun', outbound, rule, status: 'accepted' });
const SHARE_CONNECTIONS = {
  windows: [
    shareConnection('12:47:04.448', 'udp', 'api.telegram.org:443', '10.0.14.23:51314', 'proxy-2', 'ProcessName {app:telegram.exe}'),
    shareConnection('12:47:04.766', 'tcp', 'netflix.com:443', '10.0.14.23:50097', 'proxy', 'Domain netflix.com'),
    shareConnection('12:47:04.810', 'tcp', 'store.steampowered.com:443', '10.0.14.23:50112', 'proxy-2', 'ProcessName {app:steam.exe}'),
    shareConnection('12:47:04.892', 'tcp', '192.168.1.1:80', '192.168.1.42:61003', 'direct', 'GeoIP private'),
    shareConnection('12:47:04.955', 'tcp', 'gateway.discord.gg:443', '10.0.14.23:50140', 'proxy', 'ProcessName {app:discord.exe}'),
    shareConnection('12:47:05.018', 'tcp', 'twitter.com:443', '192.168.1.42:59330', 'proxy', 'GeoSite twitter'),
    shareConnection('12:47:05.244', 'tcp', 'registry.npmjs.org:443', '192.168.1.42:60477', 'direct', 'Domain npmjs.org'),
    shareConnection('12:47:05.390', 'tcp', 'youtube.com:443', '10.0.14.23:50318', 'proxy', 'GeoSite youtube'),
    shareConnection('12:47:05.640', 'tcp', 'doubleclick.net:443', '10.0.14.23:50421', 'block', 'GeoSite ads'),
    shareConnection('12:47:05.771', 'tcp', 'github.com:443', '192.168.1.42:60511', 'proxy', 'Match'),
  ],
  android: [
    shareConnection('12:47:04.448', 'udp', 'api.telegram.org:443', '172.19.0.1:52011', 'proxy-2', 'ProcessName {app:org.telegram.messenger}'),
    shareConnection('12:47:04.766', 'tcp', 'netflix.com:443', '172.19.0.1:41870', 'proxy', 'Domain netflix.com'),
    shareConnection('12:47:05.244', 'tcp', 'api.weather.example:443', '172.19.0.1:41915', 'direct', 'ProcessName {app:com.weather.tracker}'),
    shareConnection('12:47:05.390', 'tcp', 'youtube.com:443', '172.19.0.1:41933', 'proxy', 'ProcessName {app:com.google.android.youtube}'),
    shareConnection('12:47:05.640', 'tcp', 'doubleclick.net:443', '172.19.0.1:41940', 'block', 'GeoSite ads'),
    shareConnection('12:47:05.771', 'tcp', 'github.com:443', '172.19.0.1:41955', 'proxy', 'Match'),
  ],
};

// The rows as the Logs table and the Routing Inspector show them.
const logsOnScreen = (rows) => rows.map((r) => ({ time: r.time, level: r.level, component: SHARE_ENGINE, message: asShown(r.text) }));
const connectionsOnScreen = (rows) => rows.map((c) => ({ ...c, rule: asShown(c.rule) }));

// What leaves, as the app writes it, for either position of the switch: logs one line a record — the time in
// UTC, the level, the component and the message (the app's shareText); connections one line each — the time,
// status, engine, network, host and port, the inbound, the outbound as the core's tag and the rule in
// brackets, with no source (the app's connectionsShareText).
const logsShareText = (rows) => (hideApps) => rows.map((r) => `${sharedTime(r.time)} ${r.level} ${SHARE_ENGINE}: ${asShared(r.text, hideApps)}`).join('\n');
const connectionsShareText = (rows) => (hideApps) =>
  rows.map((c) => `${sharedTime(c.time)} ${c.status} ${SHARE_ENGINE} ${c.network} ${c.host} (${c.inbound}) -> ${c.outbound} [${asShared(c.rule, hideApps)}]`).join('\n');

// The title is K29's «Share»; «Hide app names» is a draft for the copywriter.
const RECORD_SHARE_TITLE = 'Share';
const HIDE_APP_NAMES = 'Hide app names';

// «Hide app names»: one F19 row — visibility_off, the label, the F3 toggler — that toggles from anywhere on
// it. Off when the container opens, never kept from the last share.
function HideAppNamesRow({ on = false, state = 'calm' }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow icon="visibility_off" label={HIDE_APP_NAMES} control={<Toggle on={on} state={state === 'hover' ? 'hover' : 'calm'} />} state={state} />
    </SettingsGroup>
  );
}

// The preview: K7's config editor holding exactly the text that leaves, read-only — the filled look, no
// caret and no message line.
function SharePreview({ text }) {
  return <Field type="config" editor state="filled" value={text} messageLine={false} />;
}

// Copy and Share: two F1 secondaries of equal width in the footer's row, gap 12. Copy confirms itself (F1
// «copied»), Share hands the text to the system's share sheet.
const SHARE_BUTTON = { flex: '1 0 0', minWidth: 0 };

function ShareActions({ copied = false }) {
  return (
    <>
      <BtnSecondary label="Copy" icon="copy" copied={copied} style={SHARE_BUTTON} />
      <BtnSecondary label="Share" icon="share" style={SHARE_BUTTON} />
    </>
  );
}

// What Share opens in Logs (K23) and the Routing Inspector (K24): the F12 drawer on the desktop, the F6 sheet
// without × on the phone, titled «Share». The body: «Hide app names» and, 12 under it, the preview, which
// follows the switch; the footer: Copy and Share. `textFor(hideApps)` is what leaves. In the sheet the body
// stops at what the 675 leaves under its chrome and the footer, so the preview gives way first; in the
// drawer at the window's bottom.
// What a TV sent (K38) opens in the same container: `title` names what came («Logs», «Routes») and `head`
// stands in the switch's place — the line naming the TV. The TV set Hide app names before it sent, so the row is not
// offered again here.
function RecordShare({ container = 'drawer', textFor, hideApps = false, copied = false, title = RECORD_SHARE_TITLE, head = <HideAppNamesRow on={hideApps} />, icon }) {
  const sheet = container === 'sheet';
  const body = (
    <div style={{ flex: '0 1 auto', minHeight: 0, maxHeight: sheet ? `calc(${PHONE_SHEET_MAX - SHEET_CHROME}px - ${SHEET_FOOTER})` : undefined, display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {head}
      <SharePreview text={textFor(hideApps)} />
    </div>
  );
  const footer = <ShareActions copied={copied} />;
  if (sheet) {
    return (
      <Sheet title={title} icon={icon} close={false} maxHeight={PHONE_SHEET_MAX} footer={footer}>
        {body}
      </Sheet>
    );
  }
  return (
    <RightDrawer title={title} footer={footer}>
      {body}
    </RightDrawer>
  );
}

// ── Spec cards ──

// The advanced window less the rail: 1180 − 56.
const ADVANCED_BODY = 1124;
// Beside the 344 details column the table keeps 1124 − 344.
const NARROW_TABLE = ADVANCED_BODY - DETAILS_COLUMN;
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

XP.specs.K22 = () => (
  <Spec>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="полоса advanced — подключено, 40 · тело 1124">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip /></Stage>
      </Specimen>
      <Specimen caption="подключено — длинное имя сервера занимает всю свободную ширину, дальше многоточие">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip connection={{ ...CONNECTION_SAMPLE, server: LONG_SERVER_NAME }} /></Stage>
      </Specimen>
      <Specimen caption="подключено — IPv6 ядро не сообщило: фраза connectionInfo.address.unsupported">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip ipv6State="unsupported" /></Stage>
      </Specimen>
      <Specimen caption="подключение идёт — значения сессии «-», статус accent-yellow">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip state="connecting" /></Stage>
      </Specimen>
      <Specimen caption="без подключения — сервер выбран">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip state="disconnected" /></Stage>
      </Specimen>
      <Specimen caption="сервер не выбран — connectionInfo.notSelected">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip state="disconnected" selected={false} /></Stage>
      </Specimen>
      <Specimen caption="статус — label-s в цвете состояния, connectionInfo.state">
        <Stage platform="desktop" width={ADVANCED_BODY} padding="12px 24px" style={{ display: 'flex', gap: 24 }}>
          {Object.keys(CONNECTION_STATE).map((s) => (
            <StatusWord key={s} state={s} />
          ))}
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="карточка телефона — подключено, 358">{infoPhoneStage(<ConnectionSummaryCard />)}</Specimen>
      <Specimen caption="подключено — пул балансировщика, IPv6 не сообщён">{infoPhoneStage(<ConnectionSummaryCard balancing={4} ipv6State="pending" />)}</Specimen>
      <Specimen caption="без подключения — значения сессии «-»">{infoPhoneStage(<ConnectionSummaryCard state="disconnected" />)}</Specimen>
      <Specimen caption="сервер не выбран">{infoPhoneStage(<ConnectionSummaryCard state="disconnected" selected={false} />)}</Specimen>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="режим System proxy (ЧЕРНОВИК) — у правого края полосы вместо «Connected» слот «Proxy» и адрес ссылкой: открывает дровер с адресом и учётными данными">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip proxy={{ mode: 'system' }} /></Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон, режим Proxy — первая строка карточки: слово режима и адрес ссылкой">{infoPhoneStage(<ConnectionSummaryCard proxy={{ mode: 'proxy' }} />)}</Specimen>
      <Specimen caption="адрес и учётные данные · телефон — тело шторки: Address, Login, Password с copy, внизу Copy as URL; пароль только что скопирован">
        {infoPhoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <ProxyAccessBody copied="password" />
            <ProxyAccessFooter />
          </div>,
        )}
      </Specimen>
      <Specimen caption="Auth выключена — только адрес; Copy as URL без логина, скопировано">
        {infoPhoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <ProxyAccessBody auth={false} />
            <ProxyAccessFooter copied="url" />
          </div>,
        )}
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Полоса advanced',
          items: [
            'Под шапкой окна во всю ширину тела 1124 (1180 − rail 56): высота 40 — сетка 32 десктопа, padding 0 24, слоты через 24 на одной оси, линия border 1px снизу. Вертикальных линий и знаков-разделителей между слотами нет.',
            'Слоты: флаг 16×12, имя сервера body-s fg и страна body-s muted-fg через 8; avg_time 12 и время сессии code-s; «IPv4» и «IPv6» — каждый свой слот, подпись label-s muted-fg через 8 перед значением code-s; протокол K8 «vless xhttp»; arrow_downward 12 и скачано; arrow_upward 12 и отдано (иконка и значение через 4). У правого края — статус label-s в цвете состояния.',
            'Значения сессии — только при подключении, иначе «-» в muted-fg, как в K5. Без выбранного сервера в слоте сервера «Server not selected» body-s muted-fg, а слота протокола нет. Имя сервера — единственный растущий слот: оно занимает всю свободную ширину полосы, остальные слоты держат свою; длинное имя заканчивается многоточием, целиком видно в подсказке при наведении и копируется целиком.',
          ],
        },
        {
          t: 'Адреса и статус',
          items: [
            'Каждое семейство ядро сообщает отдельно (onExternalIpChanged). Пока адреса нет, на месте значения фраза connectionInfo.address body-s muted-fg: «Not reported yet», «Not available on this engine», «Off for this session», «Could not be checked»; подпись IPv4 / IPv6 говорит, чья это фраза.',
            'Статус — connectionInfo.state: Connected accent-green, Connecting и Disconnecting accent-yellow, Error danger, Disconnected muted-fg.',
          ],
        },
        {
          t: 'Режим прокси (K15, B-0030, ЧЕРНОВИК)',
          items: [
            'Когда режим не VPN, адрес прокси стоит там, где читается состояние, ссылкой F1 link · code — как под маскотом (K9): advanced — у правого края полосы вместо «Connected» слот как у IPv4: «Proxy» label-s muted-fg при обоих режимах — самое короткое слово, ему уступает имя сервера, — и через 8 адрес (IP7); телефон — первая строка карточки, подпись — слово режима, значение — адрес (IM9), без подключения «-». Ссылка открывает одну и ту же панель: на desktop дровер F12, на телефоне шторка F6 без × (ProxyAccessDrawer, ProxyAccessSheet) — с главной (SS8, SM13), из чипа режима advanced (K4) и отсюда.',
            'Панель — заголовок слово режима («Proxy», «System proxy»), один блок F19 строк-значений: Address, Login, Password — значение code-s fg, переносится по краю токена, copy справа на строке подписи, подтверждает себя (F1 «скопировано», без тоста). Внизу F1 secondary на всю ширину «Copy as URL» с copy: socks5://login:password@host:port, без Auth — socks5://host:port. Здесь ничего не правится: значения задаются в Settings › Connection › Proxy (K15). При Listen on «All interfaces» строк Address по одной на интерфейс, подпись — имя интерфейса; Copy as URL берёт localhost (не нарисовано).',
            'Решение: учётные данные живут в одной панели, Info на неё указывает, а не держит свою копию. Отвергнуто: вторая полоса advanced и секция телефона с адресом, логином и паролем (первый рисунок) — тот же секрет в двух местах, пароль постоянно на экране, который снимают, чтобы поделиться логами, и 40 высоты таблицы ради трёх значений; убрать прокси из Info совсем — Info читает подключение, и адрес, на котором оно слушает, его часть.',
          ],
        },
        {
          t: 'Карточка телефона',
          items: [
            'Экран Info — карточка подключения K13 (заливка surface без кольца, радиус 12, padding 12): шапка 32 с mobiledata_arrows и словом статуса label в его цвете. Она не сворачивается — это основное содержимое экрана.',
            'Под шапкой через 8 строки 24 без заливки и зебры: подпись label-s muted-fg слева, значение у правого края — имена body-s fg, страна с флагом, протокол K8, адреса, трафик и время code-s. Provider, Server Name, Country, Protocol, IPv4, IPv6, Downloaded, Uploaded, Duration — всегда; без подключения значения сессии «-» в muted-fg, как в полосе и K5.',
            'Пул балансировщика — «Balancing across 4 servers» (connectionInfo.live.balancing) вместо имени сервера, без страны. Без выбранного сервера — «Server not selected» body muted-fg.',
          ],
        },
      ]}
    />
  </Spec>
);

XP.specs.K23 = () => (
  <Spec>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="тулбар логов advanced — 48, контролы 32, уровень Info, пауза, Clear, Share">
        <Stage platform="desktop" width={ADVANCED_BODY}><LogsToolbar /></Stage>
      </Specimen>
      <Specimen caption="тулбар — уровень Off (по умолчанию), поиск заполнен, поток на паузе">
        <Stage platform="desktop" width={ADVANCED_BODY}><LogsToolbar level="off" paused query="api2.cursor" /></Stage>
      </Specimen>
      <Specimen caption="таблица — строка calm, hover, выбрана; четыре уровня в своих цветах">
        {tableStage(ADVANCED_BODY, 8 + 24 + 8 + 32 * 6 + 8, <LogsTable rows={[SAMPLE_LOGS[1], SAMPLE_LOGS[2], ...LEVEL_SAMPLES]} hover={1} selected={2} />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон — шапка с паузой, Clear и Share; тулбар в две строки, поиск на своей строке, 358">
        <Stage width={INFO_PHONE_COLUMN + 32}>
          <ScreenHeader title="Logs" actions={<PhoneStreamActions />} />
          <LogsToolbar phone />
        </Stage>
      </Specimen>
      <Specimen caption="строка телефона — calm, hover, выбрана, уровни">
        {infoPhoneStage(
          <PhoneRecordList>
            <PhoneLogRow {...SAMPLE_LOGS[1]} />
            <PhoneLogRow {...SAMPLE_LOGS[2]} state="hover" />
            {LEVEL_SAMPLES.map((r, i) => (
              <PhoneLogRow key={i} {...r} state={i === 3 ? 'selected' : 'default'} />
            ))}
          </PhoneRecordList>,
        )}
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Уровень и тулбар',
          items: [
            'Тулбар — одна полоса 48, padding 0 24, линия border снизу; все контролы 32 на одной оси через 12: «Log level» label muted-fg и Segmented K14 «Off | Errors | Info | Debug» высотой 32, поиск F2 compact «Search logs» во всю оставшуюся ширину, ghost icon-btn пауза в боксе 32, F1 secondary 32 «Clear» с delete_forever, ghost icon-btn share в боксе 32.',
            'Уровни — setLogsVerbosity: Off −1 (по умолчанию: логов нет), Errors 0, Info 1 (с предупреждениями), Debug 2. Выбранный — зелёный K14, у вариантов своих цветов нет. Отдельного выключателя логов нет — его роль у Off.',
            'Пауза держит поток, иконка сменяется на play_arrow; Clear очищает список без диалога; Share открывает K31 — превью того, что уйдёт, «Hide app names», Copy и Share. Поиск сужает строки по компоненту и сообщению; ошибок и предупреждений у поиска нет.',
          ],
        },
        {
          t: 'Таблица',
          items: [
            'Шапка 24, overline muted-fg, линия border снизу: Time 88 · Level 56 · Component 136 · Message — остаток; gap 24, padding 0 16 как у строк. Таблица отступает 8 от краёв: текст строк стоит на отступе 24 тулбара, а заливка строки не упирается в край. На TV колонки Component нет (K35, TV32): ширина нужна сообщению, а компонент уходит с «Send».',
            'Строка 32, padding 0 16, радиус 12, code-s, каждое значение одной строкой с многоточием: время muted-fg, уровень как пишет ядро, в нижнем регистре и в своём цвете — error danger, warning accent-yellow, info accent-blue, debug strong-muted; компонент strong-muted, сообщение fg.',
            'Строки друг под другом без зазора на bg, без зебры; hover — surface; выбранная — заливка surface3 без кольца, под курсором не меняется, высота не меняется. Список прокручивается под шапкой, вбок ничего не едет.',
          ],
        },
        {
          t: 'Телефон',
          items: [
            'Экран Logs — свой, с шапкой ← (K21); пауза, Clear (delete_forever) и Share — icon-btn 32 через 8 у правого края шапки. Тулбар в две строки через 12: «Log level» и уровень во всю оставшуюся ширину; под ними поиск F2 compact на своей строке во всю колонку (F2, «Ширина и перенос»: рядом с полем не больше одной icon-btn). Линия border под тулбаром, список прокручивается под ним.',
            'Строка 48, padding 8 12, радиус 12, две строки code-s: время muted-fg и уровень в своём цвете через 8, под ними сообщение fg одной строкой с многоточием. Компонент и сообщение целиком — в шторке деталей (K25).',
          ],
        },
      ]}
    />
  </Spec>
);

// A session in which nothing was rejected: the reject tab has no record to show.
const NOTHING_REJECTED = SAMPLE_CONNECTIONS.filter((connection) => outcomeOf(connection) !== 'reject');
const tableHeight = (rows) => 8 + 24 + 8 + 32 * rows + 8;

XP.specs.K24 = () => (
  <Spec>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="тулбар Routing Inspector advanced — вкладки исходов на месте уровня логов, all (по умолчанию); запись остановлена, на месте паузы — число записей и Start recording">
        <Stage platform="desktop" width={ADVANCED_BODY}><InspectorToolbar /></Stage>
      </Specimen>
      <Specimen caption="тулбар — выбрана proxy (зелёный K14), reject под курсором, поиск заполнен">
        <Stage platform="desktop" width={ADVANCED_BODY}><InspectorToolbar filter="proxy" filterHover="reject" query="telegram" /></Stage>
      </Specimen>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="таблица 780 · Mihomo — колонка Rule; hover, выбрана; выход — сервер, группа, цепочка: имя цели в fg со знаком">
          {tableStage(NARROW_TABLE, tableHeight(10), <InspectorTable rows={SAMPLE_CONNECTIONS.slice(0, 10)} hover={3} selected={0} />)}
        </Specimen>
        <Specimen caption="таблица 780 · Xray-Core — правила нет, колонки Rule нет">
          {tableStage(NARROW_TABLE, tableHeight(10), <InspectorTable rows={SAMPLE_CONNECTIONS.slice(0, 10)} rule={false} />)}
        </Specimen>
        <Specimen caption="вкладка proxy — proxy, proxy-2 и соединения на названный сервер, группу и цепочку: всё, что ушло через сервер">
          {tableStage(NARROW_TABLE, tableHeight(10), <InspectorTable rows={SAMPLE_CONNECTIONS.slice(0, 16)} filter="proxy" />)}
        </Specimen>
        <Specimen caption="вкладка reject, ни одной записи — шапка стоит, под ней «No routes» (ЧЕРНОВИК)">
          {tableStage(NARROW_TABLE, tableHeight(1), <InspectorTable rows={NOTHING_REJECTED} filter="reject" />)}
        </Specimen>
      </div>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон — шапка с Clear и Share; строка записи, вкладки над поиском, 358">
        <Stage width={INFO_PHONE_COLUMN + 32}>
          <ScreenHeader title="Routing Inspector" actions={<PhoneInspectorActions />} />
          <InspectorToolbar phone />
        </Stage>
      </Specimen>
      <Specimen caption="строка телефона — calm, hover, выбрана; выход в цвете K16 или имя цели со знаком">
        {infoPhoneStage(
          <PhoneRecordList>
            {SAMPLE_CONNECTIONS.slice(0, 10).map((r, i) => (
              <PhoneInspectorRow key={i} {...r} state={i === 0 ? 'selected' : i === 1 ? 'hover' : 'default'} />
            ))}
          </PhoneRecordList>,
        )}
      </Specimen>
      <Specimen caption="телефон — reject без записей: «No routes»">
        <Stage width={INFO_PHONE_COLUMN + 32}>
          <ScreenHeader title="Routing Inspector" actions={<PhoneInspectorActions />} />
          <InspectorToolbar phone filter="reject" />
          <div style={{ padding: '8px 16px' }}>
            <PhoneInspectorList rows={NOTHING_REJECTED} filter="reject" />
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={2}
      rules={[
        {
          t: 'Инспектор',
          items: [
            'Инспектор пишет, пока идёт запись, которую человек начал сам (B-0577): 5 минут, и в фоне тоже, в буфер последних 2000 маршрутов. Открыт экран или нет, не важно; запись, её время и буфер — ниже, в блоке «Запись».',
            'Тулбар — та же полоса 48, что у логов, без уровня: уровень управляет логами, а не инспектором. На месте уровня — вкладки исходов (ниже), затем поиск F2 compact «Search hosts», на месте паузы — запись (оставшееся время и Stop, или число записей и Start recording), Clear, Share — Share открывает K31. Clear и Share стоят там же, где у логов.',
          ],
        },
        {
          t: 'Вкладки исходов',
          items: [
            'Вкладки «All | direct | proxy | reject» оставляют в списке записи одного исхода; по умолчанию All, не запоминается. Это Segmented K14 высотой 32 — высота контролов тулбара — с вкладками одной ширины 72, в начале полосы, перед поиском; на телефоне — своя строка во всю колонку над поиском. Подписи перед ними нет: слова те же, что в колонке Outbound. Фильтр и поиск действуют вместе.',
            'Слова исходов — как их пишет движок, в нижнем регистре, не переводятся; «All» — слово продукта, с заглавной и переводится, как «All» фильтра правил. Вкладка reject — слово исхода K16, хотя Xray-Core пишет тег block.',
            'Цвет — как у уровня логов K23: выбранная вкладка — зелёный K14 (accent-bg-green, слово accent-green), остальные strong-muted, своих цветов у вариантов нет. Это выбор того, что показать, а не выхода: окраска сегментов K16 говорит «направить трафик сюда», а у All цвета нет вовсе; цвет исхода остаётся у записей под вкладками.',
            'Под какую вкладку попадает запись: block и отклонённое — reject; direct — direct; всё, что уходит через сервер, — proxy: теги proxy, proxy-2 и соединение, ушедшее на названный сервер, группу или цепочку (исход server, K16). Под proxy такая запись пишется как везде — именем цели в fg со знаком.',
            'Пусто — шапка таблицы стоит, под ней одна строка: буфер пуст (до первой записи или после Clear) — «Nothing recorded», вкладка или поиск не оставили ни одного маршрута — «No routes» body muted-fg на отступе текста строк (16; на телефоне 12, строка 48), без иллюстрации — как пустой список K16 «No rules» и K30 «No notifications» (ЧЕРНОВИК).',
          ],
        },
        {
          t: 'Таблица',
          items: [
            'Шапка overline: Time 88 · Net 32 · Host 152 · Source 136 · Inbound 64 · Outbound 128 · Rule — остаток, не меньше 120: рядом с колонкой деталей (таблица 780) Host и Source уступают ему ширину, до 120 каждая; gap 8. Строка 32, padding 0 16, радиус 12, code-s одной строкой с многоточием: время и сеть muted-fg, host:port strong-muted, источник и inbound fg, выход — тег ядра (proxy, proxy-2, direct, block) в цвете K16: proxy accent-green, direct accent-blue, block и отклонённое accent-pink; правило fg.',
            'Соединение, ушедшее на названный сервер, группу или цепочку (исход правила server, K16), пишется именем цели в fg со знаком, как в выборе Route to: сервер — флаг 16×12 и имя, группа — vpn_lock 12 и «<Провайдер> Auto», цепочка — серверы флагом и именем через arrow_forward 12 muted, из трёх — первый → … → последний (средний в деталях K25); части через 4, одной строкой с многоточием (F7). Не в цветах proxy, direct и block: цвет выхода говорит, куда ушёл трафик вообще, а имя — куда именно.',
            'Колонка Rule есть, только пока движок сообщает правило — Mihomo. На Xray-Core её нет, ширину делят Host и Source (3 : 2). Hover — surface, выбранная — заливка surface3 без кольца, высота не меняется.',
          ],
        },
        {
          t: 'Телефон',
          items: [
            'Экран Routing Inspector — свой, с шапкой ← (K21); Clear и Share — icon-btn 32 в шапке, на тех же местах у правого края, что у Logs (паузы нет: её место — запись). Тулбар через 12, как у Logs: строка записи, вкладки исходов во всю колонку, под ними поиск F2 compact на своей строке во всю колонку.',
            'Строка 48, padding 8 12, радиус 12, две строки code-s: host:port fg с многоточием, под ним время и сеть muted-fg и выход в своём цвете или имя цели со знаком, как в таблице, — слоты через 8; имя цели уступает место первым.',
          ],
        },
      ]}
    />
    <InspectorRecordingSpecimens />
    <SpecRules columns={3} rules={rulesFrom('cards/K24-inspector-recording.rules.md')} />
  </Spec>
);

XP.specs.K25 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="колонка advanced — запись лога, 344">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><LogDetails /></Stage>
      </Specimen>
      <Specimen caption="соединение · Mihomo — правило">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><ConnectionDetails /></Stage>
      </Specimen>
      <Specimen caption="соединение · Xray-Core — пометка вместо правила; JSON скопирован">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><ConnectionDetails engine="xray" copied /></Stage>
      </Specimen>
      <Specimen caption="соединение · выход — цепочка из трёх: серверы по одному в строке с номером, выходной всегда виден">
        <Stage platform="desktop" width={DETAILS_COLUMN} height={506}><ConnectionDetails connection={SAMPLE_CONNECTIONS[8]} /></Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="шторка телефона F6 без × — запись лога">
        <Stage width={390} height={480}><LogDetails log={SAMPLE_LOGS[10]} container="sheet" /></Stage>
      </Specimen>
      <Specimen caption="шторка телефона — соединение · Xray-Core">
        <Stage width={390} height={480}><ConnectionDetails container="sheet" engine="xray" /></Stage>
      </Specimen>
      <Specimen caption="шторка — хост IPv6: заголовок в роли title F6, без многоточия">
        <Stage width={390} height={480}><ConnectionDetails connection={SAMPLE_CONNECTIONS[1]} container="sheet" engine="xray" /></Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Колонка advanced',
          items: [
            'Клик по строке выделяет её и открывает справа колонку 344 — inline-панель advanced, как колонка деталей K5, а не дровер: линия border 1px слева, без заливки, скрима и тени. Таблица сужается до 780 и остаётся живой: клик по другой строке меняет содержимое колонки.',
            'Padding 16, gap 12. Шапка 32: имя записи code 14/20 fg с многоточием — у лога время, у соединения хост — и icon-btn × справа; × и Esc закрывают колонку.',
            'Внизу закреплена F1 secondary compact «Copy JSON» с copy: после копирования иконка на 1s сменяется check accent-green, подпись остаётся (F1 «скопировано»), тоста нет.',
          ],
        },
        {
          t: 'Поля',
          items: [
            'Строки 20 через 12: подпись label-s muted-fg в колонке 96, через 8 значение code 14/20 fg одной строкой. Уровень и выход — в своих цветах (K23, K16); названный сервер, группа или цепочка — именем в fg со знаком, как в таблице K24; цепочка — целиком, как в K16: серверы по одному в строке 20, перед каждым номер muted, подпись Outbound на первой строке, — выходной сервер виден всегда.',
            'Лог: Level, Component, Message. Время — имя записи в шапке, отдельным полем не повторяется. Сообщение стоит под подписью через 4 и переносится целиком, без поля ввода.',
            'Соединение: Port, Network, Source, Inbound, Outbound, Engine, Time, Rule. Правило ядро сообщает только на Mihomo; на Xray-Core на месте значения одна строка body-s muted-fg «Not reported by Xray-Core».',
          ],
        },
        {
          t: 'Телефон',
          items: [
            'Те же поля в шторке F6 без × (свайп, «назад», скрим): заголовок — имя записи в роли title F6, переносится до 2 строк по 32 символа и не обрезается; по контенту до 80 % (675).',
            '«Copy JSON» — футер шторки, F1 secondary во всю ширину, то же «скопировано».',
          ],
        },
      ]}
    />
  </Spec>
);

const SHARE_DRAWER_STAGE = { width: 536, height: 640 };
const SHARE_SHEET_STAGE = { width: 390, height: 720 };

XP.specs.K31 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="дровер F12 · Logs, Mihomo на Windows — Hide app names выкл (по умолчанию): имена процессов уходят как на экране">
        <Stage platform="desktop" {...SHARE_DRAWER_STAGE}>
          <RecordShare textFor={logsShareText(SHARE_LOGS.windows)} />
        </Stage>
      </Specimen>
      <Specimen caption="то же · вкл — имена уходят как <app>, остальная редактура та же; Copy только что нажата: copy → check">
        <Stage platform="desktop" {...SHARE_DRAWER_STAGE}>
          <RecordShare textFor={logsShareText(SHARE_LOGS.windows)} hideApps copied />
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="шторка F6 без × · Routing Inspector, Mihomo на Android — выкл: пакет в правиле ProcessName">
        <Stage {...SHARE_SHEET_STAGE}>
          <RecordShare container="sheet" textFor={connectionsShareText(SHARE_CONNECTIONS.android)} />
        </Stage>
      </Specimen>
      <Specimen caption="то же · вкл — ProcessName <app>">
        <Stage {...SHARE_SHEET_STAGE}>
          <RecordShare container="sheet" textFor={connectionsShareText(SHARE_CONNECTIONS.android)} hideApps />
        </Stage>
      </Specimen>
      <Specimen caption="строка Hide app names (ЧЕРНОВИК) — выкл / вкл / под курсором">
        <Stage width={PHONE_COLUMN + 32} padding={16} style={{ background: 'var(--surface)' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <HideAppNamesRow />
            <HideAppNamesRow on />
            <HideAppNamesRow state="hover" />
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Контейнер',
          items: [
            'Share в тулбаре логов (K23) и Routing Inspector (K24) — на телефоне в шапке их экранов — открывает этот контейнер, а не системное «Поделиться» сразу: на десктопе дровер F12 (×, Esc, скрим), на телефоне шторка F6 без × (свайп, «назад», скрим), по контенту до 80 % (675). Заголовок — «Share», как у K29.',
            'Тело: строка «Hide app names» и через 12 превью; футер — Copy и Share. Ничего не уходит с устройства, пока не нажаты Copy или Share; закрыть контейнер — ничего не отдать.',
            'Футер — две F1 secondary равной ширины через 12: Copy (copy) слева, Share (share) справа. Copy подтверждает себя (F1 «скопировано»: copy на 1s сменяется check accent-green, подпись остаётся), тоста нет. Share отдаёт текст превью системному «Поделиться». Оба берут ровно тот текст, что в превью.',
          ],
        },
        {
          t: 'Превью',
          items: [
            'Поле редактора конфига F2 — то же, что в шаге добавления K7 (AS2): ровно тот текст, что уйдёт, уже после RecordRedactor и в том виде, который задаёт переключатель. Только чтение: вид filled (кольцо strong-muted), без каретки и строки сообщения; текст выделяется.',
            'Номер — у каждой записи: логи — строка на запись (время UTC, уровень, компонент, сообщение — shareText), инспектор — строка на соединение (время, статус, движок, сеть, хост:порт, inbound, выход тегом ядра, правило в скобках; источника нет — connectionsShareText). Длинная запись переносится по краю токена и нового номера не получает. Цвета редактор даёт только INI, YAML и JSON — строки логов и соединений идут без подсветки.',
            'Растёт с текстом, пока контейнер не упрётся в предел — шторка 675, дровер — низ окна, — дальше прокручивается внутри, только вертикально, с тонким бегунком; строка переключателя и кнопки стоят на месте. Меньше трёх строк поле не уступает — тогда прокручивается тело контейнера.',
          ],
        },
        {
          t: 'Hide app names',
          items: [
            'Строка F19: visibility_off, подпись row-title, тоглер F3; переключает нажатие по всей строке, hover surface2. При каждом открытии выключен и не запоминается между отправками. Подпись — ЧЕРНОВИК для копирайтера.',
            'Выкл — имена приложений и процессов уходят как на экране: пакет Android и exe Windows в скобках после источника в логе mihomo и в правиле ProcessName. Вкл — они уходят как <app>. Превью меняется сразу, как щёлкнул переключатель.',
            'Остальная редактура RecordRedactor действует при любом положении: адреса — <ip>, хосты своих серверов — <server>, имена серверов из ссылок — <proxy>, ключи и токены — <redacted>, ссылки — до схемы, хоста и порта, у соединения нет источника.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  PROXY_ACCESS,
  proxyUrl,
  ProxyAddressLink,
  ProxyAccessBody,
  ProxyAccessFooter,
  ProxyAccessDrawer,
  ProxyAccessSheet,
  INFO_TABS,
  ConnectionStrip,
  ConnectionSummaryCard,
  CONNECTION_SAMPLE,
  ADDRESS_STATES,
  LogLevelSegmented,
  LOG_LEVELS,
  LogsToolbar,
  PhoneStreamActions,
  ToolbarStrip,
  TOOLBAR_CONTROL,
  LogsTableHead,
  LogRow,
  LogsTable,
  PhoneLogRow,
  SAMPLE_LOGS,
  LEVEL_COLOR,
  InspectorToolbar,
  InspectorTableHead,
  InspectorRow,
  InspectorTable,
  PhoneInspectorRow,
  PhoneInspectorList,
  SAMPLE_CONNECTIONS,
  outcomeColor,
  outcomeOf,
  OUTCOME_FILTERS,
  OutcomeFilter,
  NoConnections,
  RecordDetails,
  DetailField,
  LogDetails,
  ConnectionDetails,
  DETAILS_COLUMN,
  PhoneRecordList,
  SHARE_LOGS,
  SHARE_CONNECTIONS,
  logsOnScreen,
  connectionsOnScreen,
  logsShareText,
  connectionsShareText,
  HideAppNamesRow,
  SharePreview,
  ShareActions,
  RecordShare,
});
