// Area: shell | K2 · Rail: the 56 rail in advanced and simple with the Wi-Fi hotspot's item, the quick theme toggler, and the
// phone's bottom navigation. Its rules: K2-rail.rules.md.

// ── quick-theme-toggler (161:8732): previews the theme it switches to, so its swatch never follows the active theme ──
function QuickThemeToggler({ target = 'light' }) {
  const toLight = target === 'light';
  return (
    <div
      style={{
        width: 40,
        height: 40,
        boxSizing: 'border-box',
        border: '1px solid var(--border)',
        borderRadius: 'var(--round-control)',
        background: toLight ? 'var(--main-dark-theme)' : 'var(--main-light-theme)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
      }}
    >
      <Icon name={toLight ? 'light_mode' : 'dark_mode'} size={24} color={toLight ? 'var(--main-light-theme)' : 'var(--main-dark-theme)'} />
    </div>
  );
}

const RAIL_DESTINATIONS = [
  { id: 'home', icon: 'home', label: 'Home' },
  { id: 'info', icon: 'mobiledata_arrows', label: 'Info' },
  { id: 'settings', icon: 'settings', label: 'Settings' },
];

// Simple has two destinations: its connection details are the status bar's, and support is
// Settings › About › Support.
const RAIL_SIMPLE = RAIL_DESTINATIONS.filter((d) => d.id !== 'info');

// The Wi-Fi hotspot's screen (K37, Windows): a destination while its switch in Settings › Connection is on,
// before Settings, which stays last.
const RAIL_HOTSPOT = { id: 'hotspot', icon: 'wifi_tethering', label: 'Wi-Fi hotspot' };
const withHotspot = (destinations) => [...destinations.filter((d) => d.id !== 'settings'), RAIL_HOTSPOT, ...destinations.filter((d) => d.id === 'settings')];

// ── Rail: app-bar sidebar, 56 (--rail) ──
// Items are 40 squares (--rail-item), radius 8, 8 apart and 8 from the rail's edges; the active one is a
// surface2 fill with its icon in accent-green. mode: advanced — home, info, settings; simple — home and
// settings; `hotspot` adds the hotspot's screen before settings. The rail is the desktop's only, so it opens the
// desktop scope of the page's tokens.
function Rail({ active = 'home', mode = 'advanced', themeTarget = 'light', hotspot = false }) {
  const base = mode === 'simple' ? RAIL_SIMPLE : RAIL_DESTINATIONS;
  const destinations = hotspot ? withHotspot(base) : base;
  return (
    <div
      data-platform="desktop"
      style={{
        position: 'relative',
        width: 'var(--rail)',
        height: '100%',
        boxSizing: 'border-box',
        padding: 'var(--spacing-xs)',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 'var(--spacing-xs)',
        background: 'var(--surface)',
        flexShrink: 0,
      }}
    >
      {destinations.map((d) => {
        const on = d.id === active;
        return (
          <div
            key={d.id}
            aria-label={d.label}
            style={{
              width: 'var(--rail-item)',
              height: 'var(--rail-item)',
              flexShrink: 0,
              borderRadius: 'var(--round-control)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              background: on ? 'var(--surface2)' : 'transparent',
              color: on ? 'var(--accent-green-fg)' : 'var(--fg)',
            }}
          >
            <Icon name={d.icon} size={24} />
          </div>
        );
      })}
      <div style={{ flex: 1, display: 'flex', alignItems: 'flex-end', justifyContent: 'center' }}>
        <QuickThemeToggler target={themeTarget} />
      </div>
    </div>
  );
}

// ── Mobile bottom bar: the 120 container around the UI-kit F5 pill ──
const MOBILE_NAV_AREA = 120;

// `floating` lays the bar over the bottom of a scrolling page, which then ends in MOBILE_NAV_AREA of
// padding so its last row can clear the pill.
function MobileNav({ active = 'home', floating = false }) {
  return (
    <div
      style={{
        width: '100%',
        height: MOBILE_NAV_AREA,
        boxSizing: 'border-box',
        padding: 'var(--spacing-xl) var(--spacing-md)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        ...(floating ? { position: 'absolute', left: 0, bottom: 0 } : null),
      }}
    >
      <BottomNav active={active} />
    </div>
  );
}

// The shell with a stand-in for a page's first block, 16 from the panel's top and left.
const ShellSpecimen = ({ advanced = false, drawer }) => (
  <Stage width={480} height={320} platform="desktop" style={{ borderRadius: 'var(--round-dialog)' }}>
    <div style={FILL}>
      <WinHeader />
      <DesktopBody rail={<Rail mode={advanced ? 'advanced' : 'simple'} />} footed={!advanced} drawer={drawer}>
        <div style={{ flex: 1, padding: CONTENT_INSET }}>
          <div style={{ height: 'var(--control)', borderRadius: 'var(--round-control)', background: 'var(--surface2)' }} />
        </div>
      </DesktopBody>
      {!advanced && <div style={{ height: 48, flexShrink: 0, background: 'var(--surface)' }} />}
    </div>
  </Stage>
);

XP.specs.K2 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 24 }}>
      <Specimen caption="the shell and the content's panel · Standard — two corners, the status bar at the foot"><ShellSpecimen /></Specimen>
      <Specimen caption="Advanced — one corner"><ShellSpecimen advanced /></Specimen>
      <Specimen caption="Standard, a drawer open — the scrim cut by the corners, the line along the shell"><ShellSpecimen drawer={<div style={{ flex: 1, display: 'flex' }}><div style={{ flex: 1, background: 'var(--overlay)' }} /><div style={{ width: 256, background: 'var(--surface)', boxShadow: DRAWER_LINE }} /></div>} /></Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['advanced', 'simple']}
        labelWidth={72}
        align="start"
        gap="16px 48px"
        rows={[
          {
            label: 'rail',
            cells: [
              <Stage width={56} height={402}><Rail active="home" /></Stage>,
              <Stage width={56} height={402}><Rail active="home" mode="simple" /></Stage>,
            ],
          },
          {
            label: 'hotspot on',
            cells: [
              <Stage width={56} height={402}><Rail active="hotspot" hotspot /></Stage>,
              <Stage width={56} height={402}><Rail active="hotspot" mode="simple" hotspot /></Stage>,
            ],
          },
        ]}
      />
      <SpecGrid
        columns={['enable-light', 'enable-dark']}
        labelWidth={152}
        rows={[{ label: 'quick-theme-toggler', cells: [<QuickThemeToggler target="light" />, <QuickThemeToggler target="dark" />] }]}
      />
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K2-rail.rules.md')} />
  </Spec>
);

Object.assign(window, {
  QuickThemeToggler,
  Rail,
  MOBILE_NAV_AREA,
  MobileNav,
});
