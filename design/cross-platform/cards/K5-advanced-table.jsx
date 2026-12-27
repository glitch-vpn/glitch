// Area: shell | K5 · Advanced: the servers table's measures and columns, its toolbar, its head with the column handles, and the
// connection details. Its rules: K5-advanced-table.rules.md.

// ── Advanced: servers-table head and details ──
// Advanced 1180: rail 56 + servers table 680 + the details column, which takes the rest (444;
// its content stays 392 at padding 16).
const SERVERS_TABLE = 680;
const ADVANCED_COLUMN = 392;

// The table column's right rule is inset, so the column keeps 648 inside its padding 16.
const TABLE_RULE = 'inset -1px 0 0 0 var(--border)';

// The actions cell every server line keeps at its end (K12): the favourite, a dense icon-btn 24, and 8 after it the
// ⋮ of the server's options, the F18 anchor 32.
const TABLE_ACTIONS = 24 + 8 + 32;

// Server 208 leaves room on the right for the rows' gap 24, the actions cell and padding 16 (K12): 648 inside.
const TABLE_COLUMNS = [
  { label: 'Server', width: 208 },
  { label: 'ping', width: 56, align: 'right' },
  { label: 'Protocol', width: 120 },
  { label: 'Updated', width: 80, align: 'right' },
];

// K5 — the table's toolbar: the F2 search and, 8 after it, two F1 ghost icon-btns 28 — reset refreshes
// every subscription, pulse pings every server; tooltips «Update all» and «Ping all». While the update
// runs reset shows the loader; while the ping runs pulse is F1's stop, the gauge at the run's share, tooltip
// «Stop ping, 1,800 of 4,241», and a press ends it (K8, proposal #725). A table with no servers has no such pair:
// there is nothing to refresh or ping. F2 allows one icon-btn beside a field; the toolbar's two are an exception to it.
function ServersToolbar({ placeholder, refreshing = false, pinging = false }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
      <Field type="search" placeholder={placeholder} style={{ flex: '1 1 0', minWidth: 0 }} />
      <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />
      <IconBtn icon="pulse" stop={pinging} />
    </div>
  );
}

// The table's column edges are resizable: a handle in the gap before Ping, Protocol and Updated, a
// 24 hit zone (the gap itself) with a 1 x 12 hairline centred on the head's line. Dragging a handle
// to the left widens the column on its right and takes the width from Server, which keeps what the
// others leave; a double click puts the column's default width back. The minimums keep each head
// label and each line's content whole (K12).
const TABLE_COLUMN_MINIMUMS = { Server: 80, ping: 48, Protocol: 96, Updated: 76 };
const HANDLE_COLOR = { rest: 'var(--border)', hover: 'var(--muted-fg)', drag: 'var(--fg)' };
const TABLE_HEAD_GAP = 24;
const COLUMN_HANDLE_ZONE = 24;

// Stands in a head cell, at its left edge: the 24 hit zone centred on the gap before the cell, which `gap` names — the
// whole gap here; the Routing Inspector's 8 gap (K24) takes the same zone, reaching 8 into either cell's head.
function ColumnHandle({ state = 'rest', gap = TABLE_HEAD_GAP }) {
  return (
    <span
      style={{
        position: 'absolute',
        left: -gap / 2 - COLUMN_HANDLE_ZONE / 2,
        top: 0,
        width: COLUMN_HANDLE_ZONE,
        height: '100%',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        cursor: 'col-resize',
      }}
    >
      <span style={{ width: 1, height: 12, background: HANDLE_COLOR[state] }} />
    </span>
  );
}

// `handle` draws one handle in a state, to show it: { column: 'Protocol', state: 'hover' }.
function ServersTableHead({ handle = null }) {
  const toTop = React.useContext(ToTopInHead);
  return (
    <div
      style={{
        position: 'relative',
        width: '100%',
        height: 24,
        boxSizing: 'border-box',
        padding: `0 ${TABLE_HEAD_GAP + TABLE_ACTIONS + 16}px 0 8px`,
        display: 'flex',
        alignItems: 'center',
        gap: 'var(--spacing-lg)',
        borderBottom: '1px solid var(--border)',
        flexShrink: 0,
      }}
    >
      {TABLE_COLUMNS.map((c) => (
        <span
          key={c.label}
          style={{ ...T.overline, position: 'relative', alignSelf: 'stretch', display: 'flex', alignItems: 'center', justifyContent: c.align === 'right' ? 'flex-end' : 'flex-start', width: c.width, flexShrink: c.label === 'Server' ? 1 : 0, minWidth: 0, color: 'var(--muted-fg)' }}
        >
          {c.label}
          {c.label !== 'Server' && <ColumnHandle state={handle && handle.column === c.label ? handle.state : 'rest'} />}
        </span>
      ))}
      {toTop && <IconBtn icon="arrow_upward" dense style={{ position: 'absolute', right: 20, top: -1 }} />}
    </div>
  );
}

const CONNECTED_DETAILS = {
  place: 'Amsterdam 1',
  duration: '23m 58s',
  protocol: (
    <span style={{ color: 'var(--accent-blue-fg)' }}>
      vless<span style={{ color: 'var(--muted-fg)' }}> xhttp</span>
    </span>
  ),
  downloaded: '4.2 MB',
  uploaded: '429.1 KB',
  ipv4: '198.51.100.43',
  ipv6: '2001:db8:381:76cb::',
};

// The status line says what K9 says under the button, by `state`: disconnected a grey dot and «Not connected»,
// connecting a yellow dot and «Connecting», error a pink dot and «Error» — each with every value «-» in muted-fg,
// since no session stands yet. Connected (29:10305): a green dot
// and the server's place, values in fg and the protocol in its K8 colour. There is never a user location (K9).
const DETAILS_STATUS = {
  disconnected: { dot: 'var(--divider)', word: 'Not connected' },
  connecting: { dot: 'var(--accent-yellow)', word: 'Connecting' },
  connected: { dot: 'var(--accent-green)', word: CONNECTED_DETAILS.place },
  reconnecting: { dot: 'var(--accent-yellow)', word: 'Reconnecting' },
  switching: { dot: 'var(--accent-green)', word: 'Switching to' },
  error: { dot: 'var(--danger)', word: 'Error' },
};

// `reconnecting` (the link lost under a running session, K9) keeps the session's values in muted-fg: they are the last
// the session knew, and nothing passes until the link is back. `killSwitch`: the kill switch holds traffic (K15, B-0186, a
// proposal) — not connected or after an error, its line stands 16 after the state, in the same row; a longer language wraps it under the state.
// `mode`: in a proxy mode (K15) the state at rest is K9's phrase, «Proxy not running».
// `switching` (K9): the green dot and the session's values stay while the tunnel is up, and
// the line, which holds the server's place while connected, names the one it goes to, `switchingTo`.
// `session`: another session's `place` and `protocol` than the sample's.
// `ipv6`: another exit address than the sample's; one longer than its cell takes a second line.
// `cause`: why there is no VPN (K9-status-cause.jsx), in the place of the values, which say nothing without a session.
// The copy button is 24 beside a label of 16: it takes 4 from the gap above it and 4 from the gap to the value, so the
// addresses' cells are as tall as the others.
function AdvancedDetails({ state = 'disconnected', killSwitch = false, mode = 'vpn', switchingTo, session = CONNECTED_DETAILS, ipv6 = CONNECTED_DETAILS.ipv6, cause }) {
  const why = causeOf(cause);
  const connected = state === 'connected' || state === 'switching';
  const held = state === 'reconnecting';
  const holds = killSwitch && (state === 'disconnected' || state === 'error');
  const status = DETAILS_STATUS[state] || DETAILS_STATUS.disconnected;
  const d = connected || held ? { ...CONNECTED_DETAILS, ...session } : {};
  const cell = (label, value, { copy } = {}) => (
    <div style={{ minWidth: 152, marginTop: copy ? -4 : 0, display: 'flex', flexDirection: 'column', gap: copy ? 'var(--spacing-2xs)' : 'var(--spacing-xs)', alignItems: 'flex-start', color: 'var(--muted-fg)' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-2xs)' }}>
        <span style={T.labelS}>{label}</span>
        {copy && <IconBtn icon="copy" dense glyph={12} state={connected || held ? 'calm' : 'disabled'} />}
      </div>
      <span style={{ ...T.code, color: connected ? 'var(--fg)' : 'var(--muted-fg)', ...(copy ? { ...TOKEN_WRAP, maxWidth: '100%' } : { whiteSpace: 'nowrap' }) }}>{connected || held ? value : '-'}</span>
    </div>
  );
  return (
    <div style={{ width: ADVANCED_COLUMN, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-lg)', flexShrink: 0 }}>
      <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: '4px var(--spacing-md)' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)', minWidth: 0 }}>
          <span style={{ width: 8, height: 8, borderRadius: 999, background: status.dot, opacity: 0.8, flexShrink: 0 }} />
          <span style={{ ...T.title, color: 'var(--strong-muted)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{mode !== 'vpn' && state === 'disconnected' ? PROXY_NOT_RUNNING[mode] : state === 'switching' ? `${status.word} ${switchingTo}` : state === 'connected' ? d.place : causeWord(state, cause) || status.word}</span>
        </div>
        {holds && <KillSwitchNote />}
      </div>
      {why ? (
        <div role="status" style={{ display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 8 }}>
          <CauseTitle cause={why} />
          {why.step && !why.listed && <div style={{ paddingTop: 4 }}><CauseStep cause={why} /></div>}
        </div>
      ) : <div style={{ display: 'grid', gridTemplateColumns: 'max-content minmax(0, 1fr)', gap: 'var(--spacing-sm)', alignItems: 'start' }}>
        {cell('Duration', d.duration)}
        {cell('Protocol', d.protocol)}
        {cell('Downloaded', d.downloaded)}
        {cell('Uploaded', d.uploaded)}
        {cell('IPv4', d.ipv4, { copy: true })}
        {cell('IPv6', d.ipv6 && ipv6, { copy: true })}
      </div>}
    </div>
  );
}

XP.specs.K5 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="top of servers-table — F2 search (UI-kit), two icon-btn, the header, 648">
        <Stage width={SERVERS_TABLE} padding={16} platform="desktop" style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <ServersToolbar />
          <ServersTableHead />
        </Stage>
      </Specimen>
      <Specimen caption="the toolbar — Ping all runs: pulse is F1's stop, «Stop ping, 1,800 of 4,241» (proposal #725), 648">
        <Stage width={SERVERS_TABLE} padding={16} platform="desktop">
          <ServersToolbar pinging />
        </Stage>
      </Specimen>
      <Specimen caption="advanced-mode-details — no connection, 392">
        <Stage padding={16}><AdvancedDetails /></Stage>
      </Specimen>
      <Specimen caption="advanced-mode-details — connecting, 392">
        <Stage padding={16}><AdvancedDetails state="connecting" /></Stage>
      </Specimen>
      <Specimen caption="advanced-mode-details — connected, 392">
        <Stage padding={16}><AdvancedDetails state="connected" /></Stage>
      </Specimen>
      <Specimen caption="advanced-mode-details — error, 392">
        <Stage padding={16}><AdvancedDetails state="error" /></Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K5-advanced-table.rules.md')} />
  </Spec>
);

Object.assign(window, {
  SERVERS_TABLE,
  ADVANCED_COLUMN,
  TABLE_RULE,
  TABLE_ACTIONS,
  TABLE_COLUMNS,
  ServersToolbar,
  TABLE_COLUMN_MINIMUMS,
  ColumnHandle,
  ServersTableHead,
  AdvancedDetails,
});
