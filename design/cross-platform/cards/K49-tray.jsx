// Area: shell | K49 · The window and the tray on Windows (approved 2026-12-05 B-0147, q113): what closing the window does and the start at
// sign-in, two switches in Settings › General; the tray's icon in its four states, its tooltip, its menu on a right click
// — the status, Connect or Disconnect, Show window, Quit — and the one notice the first close gives. The menu, the
// tooltip and the notice are Windows' own chrome, drawn at Windows' geometry on the theme's tokens so the frame reads in
// each theme, as K45 draws Android's dialogs. Its rules: K49-tray.rules.md.

// ── The two switches ──

// Both are F3 toggle rows of the desktop's General, in a block of their own after the app's look. No description: each
// label names its behaviour (rules, «Rows»). Drafts until the copywriter.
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
function WindowSwitches({ close = true, start = false, hover = null }) {
  return (
    <SettingsGroup>
      <TrayCloseRow on={close} state={hover === 'close' ? 'hover' : undefined} />
      <LaunchAtStartRow on={start} state={hover === 'start' ? 'hover' : undefined} />
    </SettingsGroup>
  );
}

// ── The tray icon ──

// The app's head at the tray's 16: `glitch_icon`'s vector, as a mask from art/tray-head.svg, its copy — the font draws
// this glyph hollow at 16 in Chrome on Windows. Not connected it is one colour, the taskbar's own ink (`fg`: white on
// a dark taskbar, black on a light one). Connected it lights in the logo's quadrants — the ink, blue, green, pink — in
// the accents' `-fg` shades, which are the brand's colours in dark and hold 3:1 on a light taskbar. Connecting adds a
// ring, an error a filled dot, at the bottom right, cut out of the head by the taskbar's colour: ring and dot differ by
// form, not only by hue.
const TRAY_QUADRANTS = 'conic-gradient(from 0deg at 50% 46%, var(--accent-blue-fg) 0 90deg, var(--accent-pink-fg) 90deg 180deg, var(--accent-green-fg) 180deg 270deg, var(--fg) 270deg 360deg)';
const TRAY_STATES = ['disconnected', 'connecting', 'connected', 'error'];
// The head is 22 × 24: 16 high, its width follows.
const TRAY_HEAD_WIDTH = (16 * 22) / 24;

function TrayBadge({ state, cut }) {
  const ring = state === 'connecting';
  return (
    <span
      style={{
        position: 'absolute',
        right: -2,
        bottom: -2,
        width: 8,
        height: 8,
        boxSizing: 'border-box',
        borderRadius: 999,
        border: ring ? '2px solid var(--warning-mark)' : 'none',
        background: ring ? cut : 'var(--danger-fg)',
        boxShadow: `0 0 0 1px ${cut}`,
      }}
    />
  );
}

// `cut`: the colour the icon stands on, which the badge cuts out of the head; `zoom` enlarges a specimen.
function TrayIcon({ state = 'disconnected', cut = 'var(--surface)', zoom = 1 }) {
  const lit = state === 'connected';
  const badged = state === 'connecting' || state === 'error';
  return (
    <span style={{ position: 'relative', display: 'inline-flex', justifyContent: 'center', width: 16, height: 16, flexShrink: 0, zoom }}>
      <ArtGlyph file="tray-head.svg" width={TRAY_HEAD_WIDTH} height={16} color={lit ? TRAY_QUADRANTS : 'var(--fg)'} style={{ margin: '0 auto' }} />
      {badged && <TrayBadge state={state} cut={cut} />}
    </span>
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
  connecting: (server) => `Connecting to ${server}…`,
  connected: (server) => `Connected to ${server}`,
  error: () => 'Connection failed',
};
const trayStatus = (state, server = SAMPLE_TRAY_SERVER) => TRAY_STATUS[state](server);

// The states the kill switch holds traffic in: no tunnel up.
const trayHolds = (state) => state === 'disconnected' || state === 'error';

// What the menu holds in each state: the status, greyed; Connect or Disconnect — Disconnect also cancels a connecting
// attempt; Show window; Quit, after a separator.
const trayAction = (state) => (state === 'connected' || state === 'connecting' ? 'Disconnect' : 'Connect');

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
// `killSwitch`: the kill switch holds traffic (K15, B-0186, a proposal) — its line greyed under the status, not connected or after an error.
function TrayMenu({ state = 'connected', server, hover = null, killSwitch = false, style }) {
  const action = trayAction(state);
  return (
    <div role="menu" style={{ minWidth: 200, boxSizing: 'border-box', padding: 4, borderRadius: 8, background: 'var(--surface2)', boxShadow: '0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', ...style }}>
      <TrayMenuItem label={trayStatus(state, server)} disabled />
      {killSwitch && trayHolds(state) && <TrayMenuItem label={KILL_SWITCH_HOLDS} disabled />}
      <TrayMenuSeparator />
      <TrayMenuItem label={action} hover={hover === action} />
      <TrayMenuItem label="Show window" hover={hover === 'Show window'} />
      <TrayMenuSeparator />
      <TrayMenuItem label="Quit Glitch" hover={hover === 'Quit Glitch'} />
    </div>
  );
}

// The icon's tooltip: the app's name over the status line; `killSwitch` adds its line under them (K15, B-0186, a proposal).
function TrayTooltip({ state = 'connected', server, killSwitch = false, style }) {
  return (
    <div role="tooltip" style={{ ...WINDOWS_TEXT, boxSizing: 'border-box', padding: '4px 8px', borderRadius: 4, background: 'var(--surface2)', boxShadow: '0 0 0 1px var(--border)', color: 'var(--fg)', whiteSpace: 'nowrap', ...style }}>
      <div>Glitch</div>
      <div>{trayStatus(state, server)}</div>
      {killSwitch && trayHolds(state) && <div>{KILL_SWITCH_HOLDS}</div>}
    </div>
  );
}

// Windows' notice on the first close with Minimize to tray on: once, so a user who closed the window finds the app
// still running. Windows' toast at its geometry: 364 wide, radius 8, padding 16, the app's name in its header. Drafts.
const TRAY_FIRST_CLOSE = { title: 'Still running in the tray', body: "Quit from the tray icon's menu." };

function TrayFirstCloseNotice({ style }) {
  return (
    <div role="status" style={{ width: 364, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--border)', color: 'var(--fg)', display: 'flex', flexDirection: 'column', gap: 12, ...style }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <TrayIcon state="connected" cut="var(--surface)" />
        <span style={WINDOWS_TEXT}>Glitch</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
        <span style={{ ...WINDOWS_TEXT, fontSize: 14, lineHeight: '20px', fontWeight: 600 }}>{TRAY_FIRST_CLOSE.title}</span>
        <span style={{ ...WINDOWS_TEXT, fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' }}>{TRAY_FIRST_CLOSE.body}</span>
      </div>
    </div>
  );
}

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
      <TraySlot lit={lit} above={above}><TrayIcon state={state} cut={lit ? 'var(--surface2)' : 'var(--surface)'} /></TraySlot>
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
    <span style={SPEC_HEAD}>Tray icon — app head at 16; colour only when connected, ring while connecting, dot on error</span>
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
      <Specimen caption="first window close, once (WS4)">{onTheme('dark', <TrayFirstCloseNotice />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Settings › General — two switches in their own block after the app's look (NS22)</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="default: to tray — on, launch with the system — off">{onTheme('dark', <div style={{ width: 568 }}><WindowSwitches /></div>)}</Specimen>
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
  TrayIcon,
  TrayMenu,
  TrayTooltip,
  TrayFirstCloseNotice,
  TrayCorner,
  trayStatus,
});
