// Area: shell | K52 · The repository's banner, social preview and screenshots (B-0685, approved 2026-12-08): made-up config links
// running behind the GLITCH wordmark under a veil of the theme's bg, the wordmark playing a stretch of the app's glitch;
// and the README's screenshots, the built Homes of the phone, the desktop and the TV, one Home style each, in their
// devices' frames. Its rules: K52-repository-banner.rules.md; the motion: K52-repository-banner-motion.js.

// ── The banner ──
// One canvas in the kit's units, drawn by RepoBannerMotion in the theme of the element around it, at `zoom`. It plays
// while it is on screen; with the page's glitch paused, or the reader's motion off, it shows the still.
function RepoBanner({ kind = 'banner', theme = 'dark', still = false, zoom = 1 }) {
  const size = RepoBannerMotion.SIZE[kind];
  const ref = React.useRef(null);
  React.useEffect(() => {
    const c = ref.current, ctx = c.getContext('2d');
    const S = Math.min(4, 2 * Math.max(1, window.devicePixelRatio || 1) * zoom);
    c.width = size.width * S; c.height = size.height * S;
    const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
    let raf = 0;
    const start = performance.now();
    const tick = (now) => {
      raf = requestAnimationFrame(tick);
      const box = c.getBoundingClientRect();
      if (box.bottom > 0 && box.top < innerHeight) {
        const frozen = still || reduce || (window.GlitchArt && window.GlitchArt.paused);
        RepoBannerMotion.draw(ctx, { kind, t: now - start, still: frozen, S, el: c });
      }
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [kind, theme, still, zoom]);
  return (
    <div key={theme} data-theme={theme} style={{ lineHeight: 0, flexShrink: 0 }}>
      <canvas ref={ref} aria-label="GLITCH" style={{ display: 'block', width: size.width * zoom, height: size.height * zoom }} />
    </div>
  );
}

// ── The screenshots ──
// The made-up provider of the README's frames: a subscription well short of its limit, an ordinary ping, a server whose
// name says where it is, and no date that has passed.
const README_PROVIDER = 'Example VPN';
const README_CHOICE = { ...SELECTION.connected, provider: README_PROVIDER };
const README_ALLOWANCE = { name: README_PROVIDER, fill: '36%', barColor: 'var(--accent-green)', traffic: '7.2 GB / 20 GB', trafficColor: 'var(--muted-fg)', note: 'resets on: 24.08.2027 22:30', noteColor: 'var(--muted-fg)' };
const README_PHONE_ALLOWANCE = { ...README_ALLOWANCE, note: 'refill 24.08' };
const readmeFacts = () => <SubscriptionFacts used={7.2} limit={20} expires="24.08.2027" />;
const README_TILES = [TV_TILES[0], TV_TILES[1], { id: README_PROVIDER, name: README_PROVIDER, used: 7.2, limit: 20, ping: 87 }, TV_TILES[5]];

// One Home style per device, so the README shows the three the app has (K43), connected, on the sample above: the phone
// the default, Button with Glitch Dog, as SM33 holds it still (Reduce motion); the desktop List, Home with Play, as LS2
// without the pointer; the TV Power Comet, TV89.
const README_SCREENS = {
  phone: () => <ReduceMotionOn><MobileServerHome state="connected" choice={README_CHOICE} allowance={README_PHONE_ALLOWANCE} /></ReduceMotionOn>,
  desktop: () => (
    <PlayHomeDesktop state="connected" connected="Amsterdam 1" provider={README_PROVIDER} tiles={README_TILES} facts={readmeFacts()} allowance={README_ALLOWANCE} />
  ),
  tv: () => (
    <ReduceMotionOn>
      <ConnectLookOn>
        <TvHome state="connected" focus="mascot" tiles={README_TILES} open={README_PROVIDER} selected={README_PROVIDER} choice={{ provider: README_PROVIDER }}>
          <TvPoolPane name={README_PROVIDER} facts={readmeFacts()}>
            <TvServerList connected="Amsterdam 1" />
          </TvPoolPane>
        </TvHome>
      </ConnectLookOn>
    </ReduceMotionOn>
  ),
};

// Each device in dp, drawn at one scale so the three screens' type is the same size: the phone's screen in a bezel of
// 10 with its corners rounded, the desktop's window with the corner Windows gives it and a ring, the TV's screen in a thin
// bezel on a stand.
const README_DEVICES = {
  phone: { width: 390, height: 844, platform: 'phone', bezel: 10, radius: 40 },
  desktop: { width: 744, height: 730, platform: 'desktop', bezel: 0, radius: 8 },
  tv: { width: 960, height: 540, platform: 'phone', bezel: 10, radius: 6, stand: { neck: { width: 96, height: 28 }, foot: { width: 360, height: 12 } } },
};
// The block at the README's column, 880 wide (exported at 2×): the scale that fits the three devices with 48 between
// them, the devices standing on one line; its height the phone's, the tallest, on whole pixels.
const README_BLOCK = { width: 880, height: 323, gap: 48, scale: 0.355, pad: 8 };

function ScaledScreen({ device, scale, children }) {
  const d = README_DEVICES[device];
  return (
    <div style={{ position: 'relative', width: d.width * scale, height: d.height * scale, overflow: 'hidden', borderRadius: Math.max(0, d.radius - d.bezel) * scale }}>
      <div style={{ position: 'absolute', left: 0, top: 0, width: d.width, height: d.height, transform: `scale(${scale})`, transformOrigin: '0 0' }}>
        <div data-platform={d.platform} style={{ position: 'absolute', inset: 0, overflow: 'hidden', background: 'var(--bg)', color: 'var(--fg)', fontFamily: FONT.tektur }}>{children}</div>
      </div>
    </div>
  );
}

function DeviceFrame({ device, scale }) {
  const d = README_DEVICES[device];
  const screen = <ScaledScreen device={device} scale={scale}>{README_SCREENS[device]()}</ScaledScreen>;
  const body = { padding: d.bezel * scale, borderRadius: d.radius * scale, background: 'var(--surface2)', boxShadow: '0 0 0 1px var(--border)' };
  if (device === 'desktop') return <div style={{ borderRadius: d.radius * scale, overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>{screen}</div>;
  if (device === 'phone') return <div style={body}>{screen}</div>;
  const { neck, foot } = d.stand;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
      <div style={body}>{screen}</div>
      <div style={{ width: neck.width * scale, height: neck.height * scale, background: 'var(--surface2)', boxShadow: '0 0 0 1px var(--border)' }} />
      <div style={{ width: foot.width * scale, height: foot.height * scale, borderRadius: (foot.height / 2) * scale, background: 'var(--surface2)', boxShadow: '0 0 0 1px var(--border)' }} />
    </div>
  );
}

// The README's screenshots in one image: no ground of its own, so GitHub's page shows through in either of its themes.
function ReadmeScreens({ theme = 'dark' }) {
  const b = README_BLOCK;
  return (
    <div key={theme} data-theme={theme} data-readme-screens={theme} style={{ width: b.width, height: b.height, boxSizing: 'border-box', padding: b.pad, display: 'flex', alignItems: 'flex-end', justifyContent: 'center', gap: b.gap, color: 'var(--fg)' }}>
      {['phone', 'desktop', 'tv'].map((device) => <DeviceFrame key={device} device={device} scale={b.scale} />)}
    </div>
  );
}

// A specimen's ring and ground: the theme's bg stands in for GitHub's page, which the images carry no edge against.
function OnPage({ theme, children }) {
  return <div data-theme={theme} style={{ borderRadius: 8, overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)', background: 'var(--bg)', lineHeight: 0 }}>{children}</div>;
}

XP.specs.K52 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Ссылки конфигурации за знаком, вуаль на весь баннер, и экраны в рамках устройств · approved 2026-12-08 B-0685 · экраны README, по виду главной на устройство — approved 2026-12-08 B-0685</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start', width: 1304 }}>
      <Specimen caption="README · тёмная тема GitHub · 1280 × 400, WebP с петлёй 8 с"><OnPage theme="dark"><RepoBanner theme="dark" /></OnPage></Specimen>
      <Specimen caption="README · светлая тема GitHub · через <picture>"><OnPage theme="light-neutral"><RepoBanner theme="light-neutral" /></OnPage></Specimen>
      <Specimen caption="кадр без движения · prefers-reduced-motion · 2560 × 800"><OnPage theme="dark"><RepoBanner theme="dark" still /></OnPage></Specimen>
      <Specimen caption="кадр без движения · светлая тема"><OnPage theme="light-neutral"><RepoBanner theme="light-neutral" still /></OnPage></Specimen>
      <Specimen caption="social preview · 1280 × 640, одна картинка, тёмная, без движения"><OnPage theme="dark"><RepoBanner kind="social" theme="dark" still /></OnPage></Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="экраны README · тёмная тема · 880 в ширину, экспорт 2×, фон прозрачный"><OnPage theme="dark"><ReadmeScreens theme="dark" /></OnPage></Specimen>
      <Specimen caption="экраны README · светлая тема"><OnPage theme="light-neutral"><ReadmeScreens theme="light-neutral" /></OnPage></Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K52-repository-banner.rules.md')} />
  </Spec>
);

Object.assign(window, {
  RepoBanner,
  ReadmeScreens,
});
