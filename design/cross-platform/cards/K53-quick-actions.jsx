// Area: shell | K53 · Quick actions on Android (approved 2026-12-17 #35): the Quick Settings tile — its four states in the shade, the
// three icons proposed for it, its look on Android 16 and on Android 12 to 15 — and the launcher's shortcut on a long
// press of the app's icon. Both are Android's own chrome, drawn at Android's geometry on the theme's tokens so the frame
// reads in each theme, as K45 and K46 draw it. Its rules: K53-quick-actions.rules.md.

// ── The tile's icon ──

// One colour on a canvas of 24 with 2 of margin, as Android's own tile icons stand, from the outlines of
// assets/icons_src/glitch_icon.svg (K49's `trayOutline`). `filled`: the notification's icon, the head with the visor and
// the nose cut out. `outline`: the tray's Not connected, a line with the visor and the nose filled. `dots`: that line
// with three dots for the visor.
const TILE_LINE = 1.75;
const HEAD_FILLED = 'translate(3.03 2) scale(0.8333)';
const HEAD_LINE = 'translate(3.82 2.875) scale(0.7604)';
const TILE_VISOR = trayOutline('visor', [6, 9.2, 18, 12.9]);
const TILE_DOTS = 'M6.4 9.9h2.4v2.4h-2.4zM10.8 9.9h2.4v2.4h-2.4zM15.2 9.9h2.4v2.4h-2.4z';
const TILE_NOSE = trayOutline('nose', [9.9, 15.4, 14.1, 18.4]);

function TileMask({ form = 'filled', size = 24, color = 'var(--fg)' }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" aria-hidden="true" style={{ display: 'block', flexShrink: 0 }}>
      {form === 'filled' ? (
        <path transform={HEAD_FILLED} d={TRAY_OUTLINES.head.path + TRAY_OUTLINES.visor.path + TRAY_OUTLINES.nose.path} fillRule="evenodd" style={{ fill: color }} />
      ) : (
        <>
          <path transform={HEAD_LINE} d={TRAY_OUTLINES.head.path} style={{ fill: 'none', stroke: color, strokeWidth: TILE_LINE / 0.7604, strokeLinejoin: 'round' }} />
          <path d={(form === 'dots' ? TILE_DOTS : TILE_VISOR) + TILE_NOSE} style={{ fill: color }} />
        </>
      )}
    </svg>
  );
}

// The proposals, by number: the form each state takes. 3 is the chosen one, and what the frames draw.
const TILE_ICON_PROPOSALS = {
  1: { name: "the notification's icon in every state", forms: { off: 'filled', connecting: 'filled', connected: 'filled', noServer: 'filled' } },
  2: { name: 'an outline in every state', forms: { off: 'outline', connecting: 'outline', connected: 'outline', noServer: 'outline' } },
  3: { name: 'the form follows the state, as in the tray (K49)', forms: { off: 'outline', connecting: 'dots', connected: 'filled', noServer: 'outline' } },
};
const TILE_ICON_CHOICE = 3;

// ── The tile ──

const TILE_SERVER = 'Frankfurt Premium 10 Gbit';
// The state Android is given, which tints the tile, and the second line. «No server» is a draft: the app's own
// «Server not selected» is wider than the tile's line.
const TILE_STATES = {
  off: { android: 'inactive', line: 'Not connected', caption: 'not connected' },
  connecting: { android: 'inactive', line: 'Connecting…', caption: 'connecting' },
  connected: { android: 'active', line: TILE_SERVER, caption: 'connected, a long name' },
  noServer: { android: 'unavailable', line: 'No server', caption: 'no server chosen: unavailable' },
};

// Android 16's tile, 72 high on a grid of four columns: `large` takes two — the icon's plate of 56, lit when the tile is
// active, and two lines, the second fading where it is cut —, `small` takes one, the icon alone. Android 12 to 15 draw
// `classic`: 80 high, radius 28, the whole tile lit, the icon at 20. `icon` draws the glyph for a size and a colour.
const TILE_LOOK = {
  large: { height: 72, icon: 28, padding: '0 16px 0 8px', gap: 6 },
  small: { height: 72, icon: 32, padding: 0, gap: 0 },
  classic: { height: 80, icon: 20, padding: '0 12px 0 16px', gap: 10 },
};
const TILE_LIT = { background: 'var(--accent-blue-fg)', color: 'var(--bg)' };
const tileLine = (size) => ({ whiteSpace: 'nowrap', overflow: 'hidden', ...(size === 'classic' ? { textOverflow: 'ellipsis' } : { maskImage: 'linear-gradient(to left, transparent, #000 32px)' }) });

function AndroidTile({ icon, label, line, state = 'inactive', size = 'large', cut = false, style }) {
  const look = TILE_LOOK[size];
  const active = state === 'active';
  const wholeLit = active && size !== 'large';
  const ink = active ? TILE_LIT.color : 'var(--fg)';
  const radius = size === 'classic' ? 28 : active ? 24 : 36;
  return (
    <div style={{ boxSizing: 'border-box', height: look.height, padding: look.padding, gap: look.gap, borderRadius: radius, background: wholeLit ? TILE_LIT.background : 'var(--surface3)', opacity: state === 'unavailable' ? 0.38 : 1, display: 'flex', alignItems: 'center', justifyContent: size === 'small' ? 'center' : 'flex-start', minWidth: 0, fontFamily: ANDROID_FONT, ...style }}>
      {size === 'large' ? (
        <span style={{ width: 56, height: 56, borderRadius: active ? 16 : 28, background: active ? TILE_LIT.background : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{icon(look.icon, ink)}</span>
      ) : icon(look.icon, ink)}
      {size !== 'small' && (
        <span style={{ display: 'flex', flexDirection: 'column', minWidth: 0, flex: 1, color: wholeLit ? TILE_LIT.color : 'var(--fg)' }}>
          <span style={{ fontSize: 14, lineHeight: '20px', fontWeight: 500, whiteSpace: 'nowrap' }}>{label}</span>
          <span style={{ fontSize: size === 'classic' ? 14 : 12, lineHeight: size === 'classic' ? '20px' : '16px', ...(cut ? tileLine(size) : { whiteSpace: 'nowrap' }) }}>{line}</span>
        </span>
      )}
    </div>
  );
}

function GlitchTile({ state = 'off', size = 'large', proposal = TILE_ICON_CHOICE, style }) {
  const { android, line } = TILE_STATES[state];
  const form = TILE_ICON_PROPOSALS[proposal].forms[state];
  return <AndroidTile icon={(box, color) => <TileMask form={form} size={box} color={color} />} label="Glitch" line={line} state={android} size={size} cut={line === TILE_SERVER} style={style} />;
}

// The system's own tiles, its glyphs at 24 in a large or a small tile and at 16 in a classic one.
const systemIcon = (name) => (box, color) => <span style={{ width: box, height: box, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}><Icon name={name} size={box === 20 ? 16 : 24} color={color} /></span>;

// The shade's quick settings with Glitch's tile in the second row.
function QuickSettings({ state, proposal }) {
  return (
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, minmax(0, 1fr))', gap: 8 }}>
      <AndroidTile icon={systemIcon('globe')} label="Internet" line="Home" state="active" style={{ gridColumn: 'span 2' }} />
      <AndroidTile icon={systemIcon('wifi_tethering')} label="Hotspot" line="Off" style={{ gridColumn: 'span 2' }} />
      <GlitchTile state={state} proposal={proposal} style={{ gridColumn: 'span 2' }} />
      <AndroidTile size="small" icon={systemIcon('mobiledata_arrows')} state="active" />
      <AndroidTile size="small" icon={systemIcon('qr_scan')} />
      <AndroidTile size="small" icon={systemIcon('dark_mode')} />
      <AndroidTile size="small" icon={systemIcon('notifications')} />
      <AndroidTile icon={systemIcon('credit_card')} label="Wallet" line="Add a card" style={{ gridColumn: 'span 2' }} />
    </div>
  );
}

// The shade's head: the clock and the date, and the brightness track.
const ShadeHead = () => (
  <>
    <div style={{ display: 'flex', alignItems: 'baseline', justifyContent: 'space-between', padding: '8px 8px 0', fontFamily: ANDROID_FONT }}>
      <span style={{ fontSize: 32, lineHeight: '40px', color: 'var(--fg)' }}>12:30</span>
      <span style={{ fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' }}>Thu, 17 Dec</span>
    </div>
    <div style={{ display: 'flex', alignItems: 'center', gap: 4, height: 48 }}>
      <span style={{ flex: 3, height: 40, boxSizing: 'border-box', padding: '0 12px', borderRadius: '12px 4px 4px 12px', background: TILE_LIT.background, display: 'flex', alignItems: 'center' }}><Icon name="light_mode" size={24} color={TILE_LIT.color} /></span>
      <span style={{ width: 4, height: 48, borderRadius: 4, background: TILE_LIT.background }} />
      <span style={{ flex: 2, height: 40, borderRadius: '4px 12px 12px 4px', background: 'var(--surface3)' }} />
    </div>
  </>
);

// The shade pulled down whole; connected, the tunnel's notification (K46) stands under the tiles.
function TileShade({ state = 'connected' }) {
  return (
    <div style={{ ...FILL, background: 'var(--surface)', fontFamily: ANDROID_FONT, padding: 16, gap: 16 }}>
      <ShadeHead />
      <QuickSettings state={state} />
      {state === 'connected' && <AndroidNotification {...SHADE_NOTICES.status} />}
    </div>
  );
}

// ── The launcher's shortcut ──

// The shortcut's icon as the launcher shows it, 35 across: the plate of the app's own icon, #212121 in both themes, and
// the power sign in cream.
const ShortcutIcon = ({ size = 35 }) => (
  <span data-theme="dark" style={{ width: size, height: size, borderRadius: 999, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, boxShadow: '0 0 0 1px var(--border)' }}>
    <Icon name="power_settings_new" size={size > 35 ? 32 : 16} color="var(--fg)" />
  </span>
);

// The launcher's menu, 216 wide, rows of 52 with 2 between them: the app's shortcut, if there is one, then Android's own
// App info.
const LAUNCHER_ROW = { height: 52, boxSizing: 'border-box', display: 'flex', alignItems: 'center', gap: 12, padding: '0 16px 0 10px', background: 'var(--surface3)', fontSize: 14, lineHeight: '20px', color: 'var(--fg)' };
function LauncherMenu({ shortcut = null, style }) {
  return (
    <div style={{ width: 216, display: 'flex', flexDirection: 'column', gap: 2, fontFamily: ANDROID_FONT, ...style }}>
      {shortcut && <div style={{ ...LAUNCHER_ROW, borderRadius: '26px 26px 4px 4px' }}><ShortcutIcon />{shortcut}</div>}
      <div style={{ ...LAUNCHER_ROW, borderRadius: shortcut ? '4px 4px 26px 26px' : 26 }}>
        <span style={{ width: 35, display: 'flex', justifyContent: 'center' }}><Icon name="info" size={24} color="var(--strong-muted)" /></span>
        App info
      </div>
    </div>
  );
}

// The app's icon in the launcher's round mask, 60 across, with its name; and a neighbour, a neutral plate.
const LauncherIcon = ({ own = false }) => (
  <span style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, width: 72, height: 80, fontFamily: ANDROID_FONT, fontSize: 12, lineHeight: '16px', color: 'var(--fg)' }}>
    <span style={{ width: 60, height: 60, borderRadius: 999, overflow: 'hidden', background: 'var(--surface2)', flexShrink: 0 }}>
      {own && <img alt="" src="./assets/images/mimic/glitch-vpn.svg" width="60" height="60" style={{ display: 'block' }} />}
    </span>
    {own && 'Glitch'}
  </span>
);

// A phone's home screen, its wallpaper `bg`, the menu over Glitch's icon.
function LauncherHome({ shortcut }) {
  const row = (own) => [0, 1, 2, 3].map((i) => (
    <span key={i} style={{ position: 'relative', display: 'flex', justifyContent: 'center' }}>
      {i === own && <LauncherMenu shortcut={shortcut} style={{ position: 'absolute', left: 8, bottom: 'calc(100% + 8px)', zIndex: 1 }} />}
      <LauncherIcon own={i === own} />
    </span>
  ));
  return (
    <div style={{ ...FILL, padding: '64px 16px 24px', fontFamily: ANDROID_FONT }}>
      <span style={{ fontSize: 48, lineHeight: '56px', padding: '0 12px' }}>12:30</span>
      <span style={{ fontSize: 16, lineHeight: '24px', padding: '0 12px', color: 'var(--strong-muted)' }}>Thu, 17 Dec</span>
      <span style={{ flex: 1 }} />
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', rowGap: 16 }}>{row()}{row()}{row(1)}</div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', paddingTop: 32 }}>{row()}</div>
    </div>
  );
}

// ── K53: the specimens ──

const QUICK_THEMES = [['dark', 'dark'], ['light-neutral', 'light']];
const TILE_STATE_IDS = Object.keys(TILE_STATES);
const onQuickTheme = (theme, node, style) => <div data-theme={theme} style={{ boxSizing: 'border-box', background: 'var(--surface)', color: 'var(--fg)', borderRadius: 12, padding: 16, boxShadow: '0 0 0 1px var(--border)', ...style }}>{node}</div>;

// One proposal in one theme: each state's icon four times larger and at 24, then in Android 16's large and small tiles
// and in Android 12 to 15's.
function TileIconSheet({ proposal, theme }) {
  const forms = TILE_ICON_PROPOSALS[proposal].forms;
  const cell = { display: 'flex', alignItems: 'center', gap: 16 };
  return onQuickTheme(theme, (
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 175px)', gap: 16, alignItems: 'center' }}>
      {TILE_STATE_IDS.slice(0, 3).map((id) => <div key={id} style={cell}><TileMask form={forms[id]} size={96} /><TileMask form={forms[id]} /></div>)}
      {TILE_STATE_IDS.slice(0, 3).map((id) => <GlitchTile key={id} state={id} proposal={proposal} />)}
      {TILE_STATE_IDS.slice(0, 3).map((id) => <GlitchTile key={id} state={id} proposal={proposal} size="classic" />)}
      {TILE_STATE_IDS.slice(0, 3).map((id) => <GlitchTile key={id} state={id} proposal={proposal} size="small" style={{ width: 83 }} />)}
    </div>
  ));
}

XP.specs.K53 = () => (
  <Spec>
    <span style={SPEC_HEAD}>The tile in the shade, Android 16 — Android tints it by the state: lit only while the tunnel is up</span>
    {QUICK_THEMES.map(([theme]) => (
      <div key={theme} style={{ display: 'flex', gap: 16 }}>
        {TILE_STATE_IDS.map((state) => (
          <Specimen key={state} caption={TILE_STATES[state].caption}>{onQuickTheme(theme, <QuickSettings state={state} />, { width: 390 })}</Specimen>
        ))}
      </div>
    ))}
    <span style={SPEC_HEAD}>The icon — three proposals, each at 96 and at 24, then in the tile: Android 16 large, Android 12 to 15, Android 16 small; not connected, connecting, connected</span>
    {Object.keys(TILE_ICON_PROPOSALS).map((proposal) => (
      <div key={proposal} style={{ display: 'flex', gap: 16 }}>
        {QUICK_THEMES.map(([theme, name]) => (
          <Specimen key={theme} caption={`${proposal} ${TILE_ICON_PROPOSALS[proposal].name}${+proposal === TILE_ICON_CHOICE ? ' (chosen)' : ''}, ${name}`}><TileIconSheet proposal={proposal} theme={theme} /></Specimen>
        ))}
      </div>
    ))}
    <span style={SPEC_HEAD}>The launcher's shortcut on a long press of the app's icon</span>
    <div style={{ display: 'flex', gap: 16, flexWrap: 'wrap', alignItems: 'flex-end' }}>
      {QUICK_THEMES.map(([theme]) => [['Connect', 'not connected'], ['Disconnect', 'connected or connecting'], [null, "no server chosen: Android's own rows alone"]].map(([shortcut, caption]) => (
        <Specimen key={theme + caption} caption={caption}>{onQuickTheme(theme, <LauncherMenu shortcut={shortcut} />, { background: 'var(--bg)' })}</Specimen>
      )))}
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K53-quick-actions.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TileMask,
  GlitchTile,
  TileShade,
  LauncherMenu,
  LauncherHome,
});
