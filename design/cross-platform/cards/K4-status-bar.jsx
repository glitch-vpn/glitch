// Area: shell | K4 · bottom-status-bar: the traffic bar, the desktop status row and its details, the subscriptions' status bar,
// the advanced footer, the connection mode's chip and line, and the note on a provider's geo files. Its rules: K4-status-bar.rules.md.

// ── bottom-status-bar (11:6747) ──
function TrafficBar({ fill, color, width, grow }) {
  return (
    <div
      style={{
        position: 'relative',
        height: 4,
        width: grow ? undefined : width,
        flex: grow ? '1 0 0' : 'none',
        minWidth: grow ? 0 : undefined,
        borderRadius: 4,
        overflow: 'hidden',
      }}
    >
      <div style={{ position: 'absolute', inset: 0, background: 'var(--border)', opacity: 0.7, borderRadius: 4 }} />
      <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: fill, background: color, borderRadius: 4 }} />
    </div>
  );
}

// A provider's geo files that its rules wait for (#1012): K17's name of the thing in strong-muted and its state, 8 apart, told
// apart by colour — «Downloading…» while they come (coming), «Not downloaded yet» in danger-fg once the last try gave nothing
// (failed) or in muted-fg while nothing brings them (missing), as in GEO_FILE_STATE. `refresh` puts Refresh after a state that is not coming, where the
// place has no Refresh of the provider's own. `name` leads with the provider where nothing beside the note names it. `wraps`: a
// line shorter than the note, at a large text size, where the state goes under the name with its Refresh. The provider's name is
// at most 80, growing with the text, and yields with an ellipsis. `words`: the note in another language than the pages' (GEO_NOTE_STATE's keys, `files`).
const GEO_NOTE_STATE = {
  coming: { text: 'Downloading…', color: 'var(--muted-fg)' },
  missing: { text: 'Not downloaded yet', color: 'var(--muted-fg)' },
  failed: { text: 'Not downloaded yet', color: 'var(--danger-fg)' },
};

function GeoFilesNote({ state = 'coming', refresh = false, name, wraps = false, words, style }) {
  const note = GEO_NOTE_STATE[state];
  return (
    <span role="status" style={{ ...T.bodyS, display: 'inline-flex', alignItems: 'center', gap: 8, whiteSpace: 'nowrap', flexShrink: 0, ...(wraps ? { minWidth: 0, flexShrink: 1, flexWrap: 'wrap', rowGap: 4 } : null), ...style }}>
      {name && <span style={{ color: 'var(--fg)', maxWidth: '6.67em', overflow: 'hidden', textOverflow: 'ellipsis' }}>{name}</span>}
      <span style={{ color: 'var(--strong-muted)' }}>{words?.files || 'Geo files'}</span>
      <span style={{ display: 'inline-flex', alignItems: 'center', gap: 8, color: note.color }}>
        {words?.[state] || note.text}
        {refresh && state !== 'coming' && <IconBtn icon="reset" dense style={{ margin: '-4px 0' }} />}
      </span>
    </span>
  );
}

// The subscription the desktop row names: its provider, its traffic and when the allowance comes back.
const DESKTOP_ALLOWANCE = { name: 'Example VPN', fill: '100%', barColor: 'var(--danger)', traffic: '20 GB / 20 GB', trafficColor: 'var(--danger-fg)', note: 'resets on: 12.08.2026 22:30', noteColor: 'var(--warning-fg)' };

function DesktopStatusRow({ opened, connected, held = false, allowance = DESKTOP_ALLOWANCE, duration = '23m 58s', geoFiles }) {
  return (
    <div style={{ padding: 'var(--spacing-sm) var(--spacing-md)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', whiteSpace: 'nowrap' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-lg)' }}>
        {connected && <span style={{ ...T.code, color: held ? 'var(--muted-fg)' : 'var(--accent-green-fg)' }}>{duration}</span>}
        <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{allowance.name}</span>
        <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          {allowance.fill && <TrafficBar width={100} fill={allowance.fill} color={allowance.barColor} />}
          <span style={{ ...T.bodyS, color: allowance.trafficColor }}>{allowance.traffic}</span>
          {geoFiles ? <GeoFilesNote state={geoFiles} refresh style={{ marginLeft: 16 }} /> : <span style={{ ...T.bodyS, color: allowance.noteColor }}>{allowance.note}</span>}
        </div>
      </div>
      <div style={{ padding: 'var(--spacing-xs)', borderRadius: 'var(--round-control)', display: 'flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--strong-muted)' }}>
        <span style={T.bodyS}>Details</span>
        <Icon name={opened ? 'keyboard_arrow_down' : 'keyboard_arrow_up'} size={12} />
      </div>
    </div>
  );
}

function DetailCell({ label, value, valueColor = 'var(--fg)', copy, minWidth }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', alignItems: 'flex-start', minWidth, whiteSpace: 'nowrap' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)', color: 'var(--muted-fg)' }}>
        <span style={T.labelS}>{label}</span>
        {copy && <Icon name="copy" size={12} />}
      </div>
      <span style={{ ...T.code, color: valueColor }}>{value}</span>
    </div>
  );
}

// status-details/desktop (18:8266): floats above the bar when Details is open.
function StatusDetails() {
  return (
    <div
      style={{
        display: 'grid',
        gridTemplateColumns: 'fit-content(100%) fit-content(100%) fit-content(100%) minmax(0, 1fr)',
        gap: 'var(--spacing-md)',
        padding: 'var(--spacing-sm) var(--spacing-md)',
        background: 'var(--surface)',
        borderTop: '1px solid var(--border)',
      }}
    >
      <div style={{ gridColumn: 1, gridRow: 1 }}><DetailCell label="ip v4" value="198.51.100.43" copy /></div>
      <div style={{ gridColumn: 1, gridRow: 2 }}><DetailCell label="ip v6" value="2001:db8:381:76cb::" copy /></div>
      <div style={{ gridColumn: 2, gridRow: 1 }}><DetailCell label="Protocol" value={<>vless<span style={{ color: 'var(--muted-fg)' }}> xhttp</span></>} valueColor="var(--accent-blue-fg)" minWidth={152} /></div>
      <div style={{ gridColumn: 3, gridRow: 1 }}><DetailCell label="Downloaded" value="4.2 MB" /></div>
      <div style={{ gridColumn: 3, gridRow: 2 }}><DetailCell label="Uploaded" value="429.1 KB" /></div>
    </div>
  );
}

// The note's colour follows K4's rules: a refill date is warning-fg at 70–100 % used and muted below;
// an expiry is muted more than a week out, warning-fg from a week to 4 days, danger under 4 days. The
// bar of a nearly spent allowance is accent-yellow, its figures warning-fg.
const MOBILE_STATUS = {
  'mobile-refill': { fill: '100%', barColor: 'var(--danger)', traffic: '20 GB / 20 GB', trafficColor: 'var(--danger-fg)', note: 'refill 12.08', noteColor: 'var(--warning-fg)' },
  type4: { fill: '36%', barColor: 'var(--accent-green)', traffic: '7.2 GB / 20 GB', trafficColor: 'var(--muted-fg)', note: 'expires on 24.08', noteColor: 'var(--muted-fg)' },
};

// The ones running low stand first.
const SUBSCRIPTION_ROWS = [
  { name: 'Example VPN', fill: '80%', color: 'var(--accent-yellow)', traffic: '16 GB / 20 GB', trafficColor: 'var(--warning-fg)', note: 'refill 12.08', noteColor: 'var(--warning-fg)' },
  { name: 'Not A VPN', fill: '100%', color: 'var(--danger)', traffic: '20 GB / 20 GB', trafficColor: 'var(--danger-fg)', note: 'expires in 3 days', noteColor: 'var(--danger-fg)' },
  { name: 'Eazy VPN', fill: '25%', color: 'var(--accent-green)', traffic: '5 GB / 20 GB', trafficColor: 'var(--accent-green-fg)', note: 'refill 30.08', noteColor: 'var(--muted-fg)' },
];

function SubscriptionsHeader({ count }) {
  return (
    <div style={{ padding: 'var(--spacing-xs)', borderRadius: 'var(--round-control)', display: 'flex', alignItems: 'center', gap: 'var(--spacing-sm)', color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>
      <span style={T.overline}>Subscriptions</span>
      <span style={T.labelS}>{count}</span>
    </div>
  );
}

// variant: desktop-collapsed · desktop-opened · mobile-refill · type4 · advanced-mode
// connected: the desktop bar leads with the session's duration only while a session exists; `held`, the link lost under it
// (K9's Reconnecting), keeps the duration running in muted-fg. `duration` is the session's time (K9: it starts from nothing on
// each server). allowance: the subscription the bar shows, in
// DESKTOP_ALLOWANCE's shape (the phone's leaves out the name), where a frame's sample is not the variant's own (K52).
// rows, total: the advanced footer's rows, three at most, and how many subscriptions there are; a row with `state` has that danger
// line in place of its figures. geoFiles: GeoFilesNote's state, in the date's place. `geoFit`: how the phone's line holds the note where the bar would fall
// under 48: `figures`, the bar gone and its figures left; `lines`, the note on a line of its own under the traffic.
function StatusBar({ variant = 'desktop-collapsed', connected = true, held = false, allowance, duration, geoFiles, geoFit, rows = SUBSCRIPTION_ROWS, total = 7 }) {
  if (variant === 'desktop-collapsed' || variant === 'desktop-opened') {
    const opened = variant === 'desktop-opened';
    return (
      <div style={{ position: 'relative', width: '100%', flexShrink: 0, background: 'var(--surface)' }}>
        {opened && (
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: '100%' }}>
            <StatusDetails />
          </div>
        )}
        <DesktopStatusRow opened={opened} connected={connected} held={held} allowance={allowance} duration={duration} geoFiles={geoFiles} />
      </div>
    );
  }
  if (variant === 'advanced-mode') {
    return (
      <div style={{ width: ADVANCED_COLUMN, maxWidth: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <SubscriptionsHeader count={total} />
          <div style={{ padding: 'var(--spacing-xs)', display: 'flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--strong-muted)' }}>
            <span style={T.bodyS}>Manage all</span>
            <Icon name="arrow_forward_ios" size={12} />
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column' }}>
          {rows.map((r) => (
            <div key={r.name} style={{ padding: 'var(--spacing-xs) 0', display: 'flex', alignItems: 'center', gap: 'var(--spacing-sm)', whiteSpace: 'nowrap' }}>
              <span style={{ ...T.bodyS, color: 'var(--strong-muted)', maxWidth: 80, minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis' }}>{r.name}</span>
              {r.state ? (
                <span style={{ ...T.bodyS, color: 'var(--danger-fg)', flex: '1 0 0', minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis' }}>{r.state}</span>
              ) : (
                <>
                  <div style={{ flex: '1 0 0', minWidth: 0, display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
                    <TrafficBar grow fill={r.fill} color={r.color} />
                    <span style={{ ...T.bodyS, color: r.trafficColor }}>{r.traffic}</span>
                  </div>
                  <span style={{ ...T.bodyS, color: r.noteColor, minWidth: 96, flexShrink: 0, textAlign: 'right' }}>{r.note}</span>
                </>
              )}
            </div>
          ))}
        </div>
        {total > rows.length && <div style={{ padding: '0 var(--spacing-xs)', ...T.bodyS, color: 'var(--strong-muted)' }}>{total - rows.length} more</div>}
      </div>
    );
  }
  const m = allowance || MOBILE_STATUS[variant] || MOBILE_STATUS['mobile-refill'];
  return (
    <div style={{ width: 500, maxWidth: '100%', padding: 'var(--spacing-xs)', boxSizing: 'border-box', display: 'flex', alignItems: 'center' }}>
      <div style={{ flex: '1 0 0', minWidth: 0, display: 'flex', alignItems: 'center', gap: 'var(--spacing-lg)', whiteSpace: 'nowrap', ...(geoFit === 'lines' ? { flexDirection: 'column', alignItems: 'stretch', gap: 'var(--spacing-2xs)' } : null) }}>
        <div style={{ flex: geoFit === 'lines' ? 'none' : '1 0 0', minWidth: 0, display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          {geoFit !== 'figures' && <TrafficBar grow fill={m.fill} color={m.barColor} />}
          <span style={{ ...T.bodyS, color: m.trafficColor }}>{m.traffic}</span>
        </div>
        {geoFiles ? <GeoFilesNote state={geoFiles} refresh wraps={geoFit === 'lines'} /> : <span style={{ ...T.bodyS, color: m.noteColor }}>{m.note}</span>}
      </div>
    </div>
  );
}

// The advanced footer under the details column, as drawn with no subscriptions (73:16021).
function SubscriptionsFooter({ count = 'none yet' }) {
  return (
    <div style={{ height: 64, boxSizing: 'border-box', padding: 'var(--spacing-md)', borderTop: '1px solid var(--border)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
      <SubscriptionsHeader count={count} />
    </div>
  );
}

// The advanced window's mode line (B-0030): the last line of the details column, under the subscriptions'
// footer and a border line — 40 (the desktop's 32 grid), padding 0 16 — holding the chip of the connection mode
// (K15) and, in a proxy mode, 8 after it the address apps reach as K9 writes it, an F1 link · code that opens K22's drawer with the address and the credentials. The chip is K12's chip — 24,
// radius 8, padding 0 8, label-s, bg with a strong-muted ring and text, surface under the pointer — led by the
// mode row's lan 12 and ending in ⌄ 12, 4 apart; while its menu is open the ring is fg and ⌄ turns ⌃. The menu is
// the F18 panel 4 above it, left-aligned on it (the line is the window's bottom): the modes, the one in force with
// check; a pick applies at once, and while connected reconnects in the new mode.
const MODE_CHIP_LOOK = {
  default: { background: 'var(--bg)', boxShadow: ring('var(--strong-muted)') },
  hover: { background: 'var(--surface)', boxShadow: ring('var(--strong-muted)') },
  open: { background: 'var(--bg)', boxShadow: ring('var(--fg)') },
};
const MODE_LINE = 40;

function ModeChip({ mode = 'vpn', state = 'default' }) {
  const open = state === 'open';
  return (
    <div style={{ position: 'relative', display: 'inline-flex', flexShrink: 0 }}>
      <span style={{ height: 24, boxSizing: 'border-box', padding: '0 8px', borderRadius: 8, display: 'inline-flex', alignItems: 'center', gap: 4, color: 'var(--strong-muted)', ...T.labelS, whiteSpace: 'nowrap', ...MODE_CHIP_LOOK[state] }}>
        <Icon name={CONNECTION_MODE.icon} size={12} />
        {connectionModeWord(mode)}
        <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={12} />
      </span>
      {open && (
        <MenuPanel style={{ position: 'absolute', zIndex: 10, bottom: 24 + 4, left: 0, transformOrigin: 'bottom left' }}>
          {connectionModes('windows').map((m) => <MenuItem key={m.id} label={m.label} checked={m.id === mode} />)}
        </MenuPanel>
      )}
    </div>
  );
}

// The proxy's address stands beside the chip while the proxy runs (`running`), as under the mascot (K9): at rest nothing
// listens there.
function ModeLine({ mode = 'vpn', state = 'default', running = false }) {
  return (
    <div style={{ height: MODE_LINE, flexShrink: 0, boxSizing: 'border-box', padding: '0 var(--spacing-md)', borderTop: '1px solid var(--border)', display: 'flex', alignItems: 'center', gap: 8 }}>
      <ModeChip mode={mode} state={state} />
      {mode !== 'vpn' && running && <BtnLink code label={PROXY_ADDRESS} />}
    </div>
  );
}

XP.specs.K4 = () => (
  <Spec>
    <Specimen caption="desktop-collapsed — the full window width">
      <Stage width={SIMPLE_WINDOW}><StatusBar variant="desktop-collapsed" /></Stage>
    </Specimen>
    <Specimen caption="desktop-opened — status-details/desktop pops above the bar">
      <Stage width={SIMPLE_WINDOW} style={{ paddingTop: 128 }}><StatusBar variant="desktop-opened" /></Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['mobile']}
        labelWidth={100}
        rows={[
          { label: 'mobile-refill', cells: [<Stage><StatusBar variant="mobile-refill" /></Stage>] },
          { label: 'type4', cells: [<Stage><StatusBar variant="type4" /></Stage>] },
          { label: 'geo files coming', cells: [<Stage><StatusBar variant="type4" geoFiles="coming" /></Stage>] },
          { label: 'did not come', cells: [<Stage><StatusBar variant="type4" geoFiles="failed" /></Stage>] },
          { label: 'nothing brings them', cells: [<Stage><StatusBar variant="type4" geoFiles="missing" /></Stage>] },
        ]}
      />
      <SpecGrid
        columns={['advanced']}
        labelWidth={128}
        align="start"
        rows={[
          { label: 'advanced-mode', cells: [<Stage padding={16}><StatusBar variant="advanced-mode" /></Stage>] },
          { label: 'footer, no subscriptions', cells: [<Stage width={424}><SubscriptionsFooter /></Stage>] },
        ]}
      />
      <SpecGrid
        columns={['mode row']}
        labelWidth={128}
        align="start"
        rows={[
          { label: 'VPN', cells: [<Stage platform="desktop" width={424}><ModeLine /></Stage>] },
          { label: 'under the pointer', cells: [<Stage platform="desktop" width={424}><ModeLine state="hover" /></Stage>] },
          { label: 'Proxy, running', cells: [<Stage platform="desktop" width={424}><ModeLine mode="proxy" running /></Stage>] },
          { label: 'Proxy, not running', cells: [<Stage platform="desktop" width={424}><ModeLine mode="proxy" /></Stage>] },
          { label: 'menu open', cells: [<Stage platform="desktop" width={424} style={{ paddingTop: 128 }}><ModeLine mode="proxy" running state="open" /></Stage>] },
        ]}
      />
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K4-status-bar.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TrafficBar,
  StatusBar,
  GeoFilesNote,
  SubscriptionsFooter,
  SUBSCRIPTION_ROWS,
  ModeChip,
  ModeLine,
});
