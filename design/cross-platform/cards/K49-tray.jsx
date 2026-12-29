// Area: shell | K49 · The window and the tray on Windows (approved 2026-12-05 B-0147, q113): window and startup switches
// in Settings › General, the tray's icon in its four states, its tooltip, its menu on a right click
// — the status, Connect or Disconnect, Show window, Quit — and the one notice the first close gives. The menu, the
// tooltip and the notice are Windows' own chrome, drawn at Windows' geometry on the theme's tokens so the frame reads in
// each theme, as K45 draws Android's dialogs. Its rules: K49-tray.rules.md.

// ── Window and startup switches ──
const TRAY_SWITCHES = {
  close: { icon: 'download', label: 'Minimize to tray on close' },
  start: { icon: 'power_settings_new', label: 'Launch at sign-in' },
};

function TrayCloseRow({ on = true, state }) {
  return <SettingsGroupRow density="desktop" icon={TRAY_SWITCHES.close.icon} label={TRAY_SWITCHES.close.label} control={<Toggle on={on} state={state === 'hover' ? 'hover' : 'calm'} />} state={state} />;
}

function LaunchAtStartRow({ on = false, state }) {
  return <SettingsGroupRow density="desktop" icon={TRAY_SWITCHES.start.icon} label={TRAY_SWITCHES.start.label} control={<Toggle on={on} state={state === 'hover' ? 'hover' : 'calm'} />} state={state} />;
}

// `hover`: the row under the pointer, `close` or `start`.
function WindowSwitches({ close = true, start = false, connect = false, hover = null }) {
  return (
    <SettingsGroup>
      <TrayCloseRow on={close} state={hover === 'close' ? 'hover' : undefined} />
      <LaunchAtStartRow on={start} state={hover === 'start' ? 'hover' : undefined} />
      <ConnectOnLaunchRow density="desktop" on={connect} showDescription={false} />
    </SettingsGroup>
  );
}

// ── The tray icon ──

// The app's mask at the tray's 16, drawn from the three outlines of assets/icons_src/glitch_icon.svg, each stretched into
// a box of whole pixels; tool/windows/render_tray_icons.py draws the .ico files from the same boxes and has those of the
// larger sizes. The fills are the brand's bright colours on both taskbars, so the drawing takes the dark theme's tokens
// in every theme; on a light taskbar a one-pixel dark edge (dark's `surface2`) holds them.
const TRAY_STATES = ['disconnected', 'connecting', 'connected', 'error'];
// `source` is the part of the vector that fills the box: left, top, right, bottom. The head's cheeks are cut at its ears.
const TRAY_OUTLINES = {
  head: {
    source: [0.92, 0, 20.62, 24],
    path: 'M1.8 0C2.03 -0.01 2.41 0.07 2.84 0.22C3.28 0.37 3.8 0.59 4.33 0.87C5.32 1.42 6.36 2.21 6.81 3.2C7.45 3.2 8.11 3.22 8.8 3.24C9.44 3.27 10.09 3.29 10.76 3.29C11.17 3.29 11.58 3.28 11.98 3.28C12.97 3.27 13.94 3.26 14.85 3.32C15.26 2.3 16.31 1.47 17.32 0.91C17.85 0.61 18.39 0.38 18.84 0.23C19.29 0.08 19.68 -0.01 19.91 0C20.08 0.01 20.21 0.11 20.29 0.24C20.38 0.37 20.44 0.53 20.48 0.72C20.58 1.1 20.62 1.61 20.63 2.18C20.66 3.32 20.58 4.74 20.51 5.86C20.5 6.11 20.48 6.34 20.47 6.56C21.23 8.14 21.62 10.46 21.52 13.86C21.52 15.72 20.67 17.41 19.46 18.86C18.25 20.3 16.65 21.5 15.14 22.38C14.25 22.89 13.38 23.3 12.63 23.57C11.88 23.85 11.22 24 10.76 24C10.27 24 9.59 23.82 8.81 23.51C8.03 23.2 7.14 22.75 6.23 22.18C4.79 21.27 3.3 20.07 2.13 18.66C0.97 17.24 0.13 15.61 0 13.86L0 13.85C0 10.53 0.35 8.23 1 6.64L0.99 6.63L0.99 6.58C0.93 5.52 0.88 3.92 0.94 2.58C0.98 1.92 1.04 1.3 1.16 0.85C1.22 0.63 1.29 0.43 1.38 0.28C1.47 0.14 1.61 0.01 1.8 0Z',
  },
  nose: {
    source: [8.1, 16.05, 13.54, 19.94],
    path: 'M10.82 16.05C9.77 16.05 8.75 16.4 8.26 17.04C8.04 17.33 8.03 17.64 8.17 17.96C8.31 18.29 8.6 18.62 8.96 18.92C9.3 19.22 9.7 19.48 10.03 19.67C10.19 19.76 10.34 19.83 10.45 19.88C10.51 19.9 10.56 19.92 10.59 19.93C10.62 19.94 10.63 19.94 10.64 19.94C10.64 19.94 10.66 19.94 10.69 19.93C10.73 19.92 10.78 19.9 10.85 19.87C10.97 19.83 11.13 19.75 11.31 19.66C11.68 19.48 12.12 19.22 12.51 18.92C12.91 18.61 13.24 18.28 13.42 17.95C13.5 17.79 13.54 17.63 13.54 17.48C13.54 17.34 13.49 17.19 13.38 17.04C12.88 16.4 11.87 16.05 10.82 16.05Z',
  },
  visor: {
    source: [1.49, 8.4, 20.04, 13.16],
    path: 'M17.46 8.41C16.82 8.4 16.04 8.46 15.11 8.53C13.92 8.62 12.47 8.72 10.76 8.72C9.21 8.72 7.89 8.65 6.76 8.59C5.77 8.54 4.94 8.49 4.25 8.51C3.56 8.53 3.03 8.62 2.63 8.81C2.24 8.99 1.96 9.29 1.77 9.75C1.58 10.23 1.49 10.89 1.49 11.79C1.49 12.23 1.6 12.53 1.79 12.72C1.99 12.92 2.29 13.05 2.7 13.12C3.53 13.25 4.73 13.12 6.21 12.96C7.55 12.81 9.11 12.64 10.76 12.64C12.41 12.64 13.97 12.81 15.31 12.96C16.79 13.12 17.99 13.25 18.82 13.12C19.24 13.05 19.53 12.92 19.73 12.72C19.92 12.53 20.04 12.23 20.04 11.79C20.04 9.88 19.68 9.05 18.96 8.69C18.59 8.5 18.1 8.42 17.46 8.41Z',
  },
};
const trayOutline = (name, [left, top, right, bottom]) => {
  const { source, path } = TRAY_OUTLINES[name];
  const across = (right - left) / (source[2] - source[0]);
  const down = (bottom - top) / (source[3] - source[1]);
  return path.replace(/(-?[\d.]+) (-?[\d.]+)/g, (_, x, y) => {
    const column = Math.min(Math.max(left + (x - source[0]) * across, left), right);
    return `${column.toFixed(2)} ${(top + (y - source[1]) * down).toFixed(2)}`;
  });
};
const TRAY_HEAD = trayOutline('head', [1, 0, 15, 16]);
const TRAY_HEAD_INNER = trayOutline('head', [2, 1.15, 14, 15]);
const TRAY_NOSE = trayOutline('nose', [6.2, 10.8, 9.8, 13.2]);
const TRAY_VISOR = trayOutline('visor', [3, 5.8, 13, 9.2]);
// What stands in place of the visor: three dots of 2 × 2, or two crosses of five pixels.
const TRAY_DOTS = 'M3 6h2v2h-2zM7 6h2v2h-2zM11 6h2v2h-2z';
const TRAY_CROSSES = [3, 10].map((left) => [[0, 0], [2, 0], [1, 1], [0, 2], [2, 2]].map(([x, y]) => `M${left + x} ${6 + y}h1v1h-1z`).join('')).join('');
const TRAY_FACES = { disconnected: TRAY_VISOR, connecting: TRAY_DOTS, connected: TRAY_VISOR, error: TRAY_CROSSES };
// The head's four quarters, row by row; they meet behind the visor.
const TRAY_FILLS = {
  connecting: Array(4).fill('var(--warning-mark)'),
  connected: ['var(--fg)', 'var(--accent-blue-fg)', 'var(--accent-green-fg)', 'var(--accent-pink-fg)'],
  error: Array(4).fill('var(--danger-fg)'),
};
// Not connected: the outline and the visor in the colour that shows on the bar.
const TRAY_OUTLINE = 'light-dark(var(--surface2), var(--fg))';
const TRAY_QUARTERS = ['M0 0h8v8h-8z', 'M8 0h8v8h-8z', 'M0 8h8v8h-8z', 'M8 8h8v8h-8z'];

function TrayFill({ head, fills }) {
  return <g style={{ clipPath: `path('${head}')` }}>{TRAY_QUARTERS.map((quarter, i) => <path key={quarter} d={quarter} style={{ fill: fills[i] }} />)}</g>;
}

// `zoom` enlarges a specimen.
function TrayIcon({ state = 'disconnected', zoom = 1 }) {
  const fills = TRAY_FILLS[state];
  return (
    <svg data-theme="dark" width={16} height={16} viewBox="0 0 16 16" aria-hidden="true" style={{ colorScheme: 'inherit', display: 'block', flexShrink: 0, zoom }}>
      {fills ? (
        <>
          <TrayFill head={TRAY_HEAD} fills={fills} />
          <path d={TRAY_HEAD} style={{ fill: 'light-dark(var(--surface2), transparent)' }} />
          <TrayFill head={TRAY_HEAD_INNER} fills={fills} />
        </>
      ) : <path d={TRAY_HEAD + TRAY_HEAD_INNER} fillRule="evenodd" style={{ fill: TRAY_OUTLINE }} />}
      <path d={TRAY_FACES[state] + TRAY_NOSE} style={{ fill: fills ? 'var(--surface2)' : TRAY_OUTLINE }} />
    </svg>
  );
}

// ── Windows' chrome ──

const WINDOWS_FONT = '"Segoe UI Variable Text", "Segoe UI", system-ui, sans-serif';
const WINDOWS_TEXT = { fontFamily: WINDOWS_FONT, fontSize: 12, lineHeight: '16px', fontWeight: 400 };
const TASKBAR_HEIGHT = 48;

// The status line, the menu's first item and the tooltip's second line: one wording in both. The server is the one
// Home has chosen. Drafts until the copywriter.
const SAMPLE_TRAY_SERVER = 'Amsterdam 1 Amsterdam 2';
const TRAY_STATUS = {
  disconnected: () => 'Not connected',
  tunnelGone: () => TUNNEL_GONE,
  connecting: (server) => `Connecting to ${server}…`,
  connected: (server) => `Connected to ${server}`,
  error: () => 'Connection failed',
};
const trayStatus = (state, server = SAMPLE_TRAY_SERVER) => TRAY_STATUS[state](server);

// The status's lines. In a proxy mode (K15, #34) not connected is K9's phrase, and while the proxy runs the mode's word and
// the address lead and the server's bare name follows, as on Home, with no «Connected».
// A cause (K9-status-cause.jsx) stands under the state, whose words a waiting session takes from it.
const trayLines = (state, server = SAMPLE_TRAY_SERVER, mode = 'vpn', cause) => {
  if (cause) return [causeWord(state, cause) || trayStatus(state, server), causeOf(cause).title];
  if (mode === 'vpn') return [trayStatus(state, server)];
  if (state === 'disconnected') return [PROXY_NOT_RUNNING[mode]];
  return state === 'connected' ? [proxyRunning(mode), server] : [trayStatus(state, server)];
};

// The states the kill switch holds traffic in: no tunnel up.
const trayHolds = (state) => state === 'disconnected' || state === 'error';

// What the menu holds in each state: the status, greyed; Connect or Disconnect — Disconnect also cancels a connecting
// attempt; Show window; Quit, after a separator.
const trayAction = (state) => (state === 'connected' || state === 'connecting' || state === 'tunnelGone' ? 'Disconnect' : 'Connect');

function TrayMenuItem({ label, disabled = false, hover = false }) {
  return (
    <div
      style={{
        ...WINDOWS_TEXT,
        height: 28,
        padding: '0 24px 0 32px',
        display: 'flex',
        alignItems: 'center',
        borderRadius: 4,
        whiteSpace: 'nowrap',
        color: disabled ? 'var(--muted-fg)' : 'var(--fg)',
        background: hover ? 'var(--surface3)' : 'transparent',
      }}
    >
      {label}
    </div>
  );
}

const TrayMenuSeparator = () => <div style={{ height: 1, margin: '4px 0', background: 'var(--border)' }} />;

// Windows' popup menu (TrackPopupMenu) as Windows 11 draws it: radius 8, padding 4, items 28 with the check column's 32
// before the label, Segoe UI 12. `hover`: the item under the pointer, by its label.
// `mode`: the connection mode's (trayLines). `killSwitch`: the kill switch holds traffic (K15, B-0186) — its line greyed under the status, not connected or after an error.
function TrayMenu({ state = 'connected', server, hover = null, killSwitch = false, mode, cause, style }) {
  const why = causeOf(cause);
  const action = trayAction(state);
  return (
    <div role="menu" style={{ minWidth: 200, boxSizing: 'border-box', padding: 4, borderRadius: 8, background: 'var(--surface2)', boxShadow: '0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', ...style }}>
      {trayLines(state, server, mode, cause).map((line) => <TrayMenuItem key={line} label={line} disabled />)}
      {killSwitch && trayHolds(state) && <TrayMenuItem label={KILL_SWITCH_HOLDS} disabled />}
      <TrayMenuSeparator />
      {why && why.step && <TrayMenuItem label={why.step} hover={hover === why.step} />}
      <TrayMenuItem label={action} hover={hover === action} />
      <TrayMenuItem label="Show window" hover={hover === 'Show window'} />
      <TrayMenuSeparator />
      <TrayMenuItem label="Quit Glitch" hover={hover === 'Quit Glitch'} />
    </div>
  );
}

// The icon's tooltip: the app's name over the status line; `killSwitch` adds its line under them (K15, B-0186).
function TrayTooltip({ state = 'connected', server, killSwitch = false, mode, cause, style }) {
  return (
    <div role="tooltip" style={{ ...WINDOWS_TEXT, boxSizing: 'border-box', padding: '4px 8px', borderRadius: 4, background: 'var(--surface2)', boxShadow: '0 0 0 1px var(--border)', color: 'var(--fg)', whiteSpace: 'nowrap', ...style }}>
      <div>Glitch</div>
      {trayLines(state, server, mode, cause).map((line) => <div key={line}>{line}</div>)}
      {killSwitch && trayHolds(state) && <div>{KILL_SWITCH_HOLDS}</div>}
    </div>
  );
}

// Windows' notice on the first close with Minimize to tray on: once, so a user who closed the window finds the app
// still running. Windows' toast at its geometry: 364 wide, radius 8, padding 16, the app's name in its header. Drafts.
const TRAY_FIRST_CLOSE = { title: 'Still running in the tray', body: "Quit from the tray icon's menu." };

// A notice of Windows'. `action`: its one button.
function WindowsNotice({ title, body, action, state = 'connected', style }) {
  return (
    <div role="status" style={{ width: 364, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--border)', color: 'var(--fg)', display: 'flex', flexDirection: 'column', gap: 12, ...style }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <TrayIcon state={state} />
        <span style={{ ...WINDOWS_TEXT, flex: 1 }}>Glitch</span>
        {action && <Icon name="close" size={12} color="var(--strong-muted)" />}
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
        <span style={{ ...WINDOWS_TEXT, fontSize: 14, lineHeight: '20px', fontWeight: 600 }}>{title}</span>
        <span style={{ ...WINDOWS_TEXT, fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' }}>{body}</span>
      </div>
      {action && (
        <div style={{ ...WINDOWS_TEXT, fontSize: 14, lineHeight: '20px', height: 32, borderRadius: 4, background: 'var(--surface3)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{action}</div>
      )}
    </div>
  );
}

const TrayFirstCloseNotice = ({ style }) => <WindowsNotice {...TRAY_FIRST_CLOSE} style={style} />;

// Another app's icon in the tray: a neutral plate, so the eye goes to ours.
const OtherTrayIcon = () => <span style={{ width: 16, height: 16, borderRadius: 4, background: 'var(--border)', flexShrink: 0 }} />;

// A slot of the tray: 24 × 40, a `surface2` plate under the pointer or while its menu is open. `above` hangs over the
// slot, its right edge on the slot's, 12 over the taskbar.
function TraySlot({ lit = false, above, children }) {
  return (
    <div style={{ position: 'relative', width: 24, height: 40, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', background: lit ? 'var(--surface2)' : 'transparent' }}>
      {children}
      {above && <div style={{ position: 'absolute', right: 0, bottom: 'calc(100% + 16px)' }}>{above}</div>}
    </div>
  );
}

// The right end of Windows 11's taskbar: the overflow's chevron, two other apps, Glitch's icon, the clock. `above`:
// the menu or the tooltip over the icon.
function Taskbar({ state = 'disconnected', lit = false, above }) {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: TASKBAR_HEIGHT, boxSizing: 'border-box', background: 'var(--surface)', boxShadow: 'inset 0 1px 0 var(--surface3)', display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 4, padding: '0 12px' }}>
      <TraySlot><Icon name="keyboard_arrow_up" size={16} color="var(--fg)" /></TraySlot>
      <TraySlot><OtherTrayIcon /></TraySlot>
      <TraySlot><OtherTrayIcon /></TraySlot>
      <TraySlot lit={lit} above={above}><TrayIcon state={state} /></TraySlot>
      <div style={{ ...WINDOWS_TEXT, padding: '0 8px', textAlign: 'right', color: 'var(--fg)' }}>
        <div>14:32</div>
        <div>05.12.2026</div>
      </div>
    </div>
  );
}

// A frame of the desktop's corner: the wallpaper (`bg`), the taskbar, and what stands over it. `notice` stands at the
// bottom right, 12 over the taskbar, as Windows puts its toasts.
function TrayCorner({ state, lit, above, notice }) {
  return (
    <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', overflow: 'hidden' }}>
      {notice && <div style={{ position: 'absolute', right: 12, bottom: TASKBAR_HEIGHT + 12 }}>{notice}</div>}
      <Taskbar state={state} lit={lit} above={above} />
    </div>
  );
}

// ── K49: the specimens ──

const TASKBAR_THEMES = [
  { theme: 'dark', caption: 'dark taskbar' },
  { theme: 'light-neutral', caption: 'light taskbar' },
];

const TRAY_STATE_CAPTIONS = { disconnected: 'not connected', connecting: 'connecting', connected: 'connected', error: 'error' };

// One taskbar theme's four icons, at 16 as the tray shows them and at 64 to read the form.
function TrayIconRow({ theme, caption }) {
  return (
    <div data-theme={theme} style={{ color: 'var(--fg)' }}>
      <Specimen caption={caption}>
        <div style={{ display: 'flex', gap: 24, padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--border)' }}>
          {TRAY_STATES.map((state) => (
            <div key={state} style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12, width: 88 }}>
              <TrayIcon state={state} zoom={4} />
              <TrayIcon state={state} />
              <span style={SPEC_CAPTION}>{TRAY_STATE_CAPTIONS[state]}</span>
            </div>
          ))}
        </div>
      </Specimen>
    </div>
  );
}

const onTheme = (theme, node, platform = 'desktop', width, height) => (
  <div data-theme={theme} style={{ color: 'var(--fg)' }}>
    <Stage width={width} height={height} padding={width ? 0 : 16} platform={platform}>{node}</Stage>
  </div>
);

XP.specs.K49 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Tray icon — the app's mask at 16: an outline when off, dots while connecting, four colours when connected, crosses on error</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      {TASKBAR_THEMES.map((t) => <TrayIconRow key={t.theme} {...t} />)}
    </div>
    <span style={SPEC_HEAD}>Right-click menu — Windows menu: status, Connect or Disconnect, Show window, Quit</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      {TRAY_STATES.map((state) => (
        <Specimen key={state} caption={TRAY_STATE_CAPTIONS[state]}>{onTheme('dark', <TrayMenu state={state} />)}</Specimen>
      ))}
      <Specimen caption="light Windows theme · connected">{onTheme('light-neutral', <TrayMenu state="connected" hover="Show window" />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Tooltip under cursor and first-close notice</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="tooltip · connected">{onTheme('dark', <TrayTooltip state="connected" />)}</Specimen>
      <Specimen caption="tooltip · error">{onTheme('dark', <TrayTooltip state="error" />)}</Specimen>
      <Specimen caption="tooltip · Proxy, running: the mode and the address, then the server (approved 2026-12-22, #34)">{onTheme('dark', <TrayTooltip state="connected" mode="proxy" />)}</Specimen>
      <Specimen caption="tooltip · System proxy, not connected">{onTheme('dark', <TrayTooltip state="disconnected" mode="system" />)}</Specimen>
      <Specimen caption="menu · System proxy, running">{onTheme('dark', <TrayMenu state="connected" mode="system" />)}</Specimen>
      <Specimen caption="menu · Proxy, not connected, the kill switch on">{onTheme('dark', <TrayMenu state="disconnected" mode="proxy" killSwitch />)}</Specimen>
      <Specimen caption="first window close, once (WS4)">{onTheme('dark', <TrayFirstCloseNotice />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Settings › General — window and startup switches after the app's look (NS22)</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="defaults for installed and portable copies">{onTheme('dark', <div style={{ width: 568 }}><WindowSwitches /></div>)}</Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K49-tray.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TRAY_SWITCHES,
  TrayCloseRow,
  LaunchAtStartRow,
  WindowSwitches,
  TRAY_STATES,
  TRAY_OUTLINES,
  trayOutline,
  TrayIcon,
  TrayMenu,
  TrayTooltip,
  TrayFirstCloseNotice,
  WindowsNotice,
  TrayCorner,
  trayStatus,
});
