// Area: tablet | K36 · The app on an Android tablet: in landscape the TV Home's frame at a finger's density, Settings and Info as a
// list and its detail, the right drawer standing for every sheet; in portrait the phone's shell. The card's
// specimens, drawn with K36-tablet-stage.jsx and K36-tablet-pages.jsx. Its rules: K36-tablet.rules.md.

function TabletDiagram() {
  const k = 0.4;
  const g = tabletGeometry();
  const box = (style, label) => (
    <div style={{ position: 'absolute', border: '1px dashed var(--border)', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', textAlign: 'center', ...style }}>
      <span style={{ ...SPEC_CAPTION, whiteSpace: 'pre-line' }}>{label}</span>
    </div>
  );
  const top = (TABLET_STATUS + TABLET_EDGE) * k;
  const left = TABLET_SIDE * k;
  const band = TABLET_BAND * k;
  const body = top + band + TABLET_EDGE * k;
  const bottom = (TABLET_GESTURE + TABLET_EDGE) * k;
  const mainLeft = left + (g.lead + TABLET_GUTTER) * k;
  return (
    <div style={{ position: 'relative', width: TABLET.width * k, height: TABLET.height * k, background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)', borderRadius: 8, overflow: 'hidden' }}>
      {box({ left: 0, right: 0, top: 0, height: TABLET_STATUS * k, border: 'none', background: 'var(--surface)' }, '')}
      {box({ left, width: g.lead * k, top, height: band }, 'logo centred')}
      {box({ left: mainLeft, right: left, top, height: band }, 'F5 on top · Add, QR, bell')}
      {box({ left, width: g.lead * k, top: body, bottom }, 'lead 320\nhero: mascot D 217, status')}
      {box({ left: mainLeft, right: left, top: body, height: 72 * k }, 'shelf, tiles 152 × 72, swipe')}
      {box({ left: mainLeft, right: left, top: body + (72 + 16) * k, height: 56 * k }, 'head: name, Update, Ping all, ⋮')}
      {box({ left: mainLeft, width: 200 * k, top: body + (72 + 16 + 56 + 12) * k, bottom }, 'nation\n200')}
      {box({ left: mainLeft + 216 * k, right: left, top: body + (72 + 16 + 56 + 12) * k, bottom }, 'servers, rows 56\nown scroll')}
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: 4, top: TABLET_STATUS * k + 2 }}>24</span>
    </div>
  );
}

// A specimen stands on the page's bg in the phone scope, inside the tablet's geometry.
function TabletCell({ width = 560, children }) {
  return (
    <TvDensity.Provider value={tabletGeometry()}>
      <div data-platform="phone" style={{ width, padding: 8, boxSizing: 'border-box', background: 'var(--bg)', borderRadius: 8, display: 'flex', flexDirection: 'column', gap: 8, position: 'relative', color: 'var(--fg)' }}>{children}</div>
    </TvDensity.Provider>
  );
}

const tabletCell = (label, node, width) => ({ label, cells: [<TabletCell width={width}>{node}</TabletCell>] });

const SPECIMEN_ROW = { flag: 'nl', protocol: { transport: 'vless', network: 'xhttp' } };

const EndingTiles = () => (
  <div style={{ display: 'flex', gap: 12 }}>
    {TV_ENDING_TILES.slice(1, 5).map((tile) => <TvTile key={tile.id} tile={tile} />)}
  </div>
);

// The tile grows with the text both ways, so the words break where they do at the ordinary size.
function LargeEndingTiles({ size = 1.5 }) {
  return (
    <TvDensity.Provider value={{ ...tabletGeometry(), textSize: size }}>
      <div data-platform="phone" style={{ position: 'relative', width: 680, height: 114, background: 'var(--bg)', borderRadius: 8, overflow: 'hidden' }}>
        <LargeText size={size}>
          <div style={{ padding: 8 }}><EndingTiles /></div>
        </LargeText>
      </div>
    </TvDensity.Provider>
  );
}

XP.specs.K36 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="landscape 1280 × 800 dp, at 0.4: lead 320 and main 888, system bars 24">
        <TabletDiagram />
      </Specimen>
      <SpecGrid
        columns={['parts · tablet, touch 1:1']}
        labelWidth={150}
        align="start"
        rows={[
          tabletCell('tiles · rest, hover, pressed, open, in force', (
            <div style={{ display: 'flex', gap: 12 }}>
              <TvTile tile={TV_TILES[3]} />
              <TvTile tile={TV_TILES[4]} look="hover" />
              <TvTile tile={TV_TILES[5]} look="pressed" />
              <TvTile tile={TV_TILES[2]} look="open" selected />
            </div>
          ), 680),
          tabletCell('tiles · near the end, in Russian', <EndingTiles />, 680),
          { label: 'tiles · text × 1.5', cells: [<LargeEndingTiles />] },
          tabletCell('row · rest and favourite', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 2" ping={94} favourite />),
          tabletCell('row · rest', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} />),
          tabletCell('row · hover', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} state="hover" />),
          tabletCell('row · pressed', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} state="pressed" />),
          tabletCell('row · selected and connected', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 1" ping={87} selected connected />),
          tabletCell('row · pinging one', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} pinging />),
          tabletCell('head · provider ⋮', <TabletHead name="Example VPN" facts={<SubscriptionFacts />} />, 760),
          tabletCell('nation · in view, rest', <TvCountryColumn countries={TV_COUNTRIES} more={[]} inView="Germany" />, 216),
          tabletCell('Settings list', <TvSectionList sections={TABLET_SECTIONS} active="interface" />, 336),
        ]}
      />
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K36-tablet.rules.md')} />
  </Spec>
);
