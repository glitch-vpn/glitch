// Area: servers | SM64–SM67, SM73–SM75, SS49, SS50, SS55, SP35, SP36, LM32–LM35, LS15, LS16, TB47–TB49, TV184–TV186 · Home while a
// provider's geo files are still coming, in the provider's own line (K4 «Geo files of the provider», #1012): coming, not here, and
// the toast once the files are there over a session begun without them.

const GEO_SERVER = { ...SELECTION.disconnected, ping: 87 };
const CALM_USE = { fill: '36%', barColor: 'var(--accent-green)', trafficColor: 'var(--muted-fg)', noteColor: 'var(--muted-fg)', traffic: '7.2 GB / 20 GB' };
const PHONE_USE = { ...CALM_USE, note: 'refill 12.08' };
const WINDOW_USE = { ...CALM_USE, name: 'Example VPN', note: 'resets on: 12.08.2026 22:30' };

const GeoPhone = (props) => <MobileServerHome choice={GEO_SERVER} allowance={PHONE_USE} {...props} />;
const GeoWindow = (props) => <SimpleServerHome selection={GEO_SERVER} allowance={WINDOW_USE} {...props} />;

const APPLIES = { title: 'Applies on next connection', action: 'Reconnect' };

const Applies = ({ phone = false, children }) => (
  <div style={FILL}>
    {children}
    <div style={phone ? MOBILE_TOAST_BOX : DESKTOP_TOAST_BOX}>
      <Toast {...APPLIES} progress={90} width={phone ? MOBILE_TOAST_WIDTH : undefined} />
    </div>
  </div>
);

const TABLE_WAIT = (state) => TABLE_GROUPS.map((g) => (g.name === 'StreamGuard VPN' ? { ...g, geoFiles: state } : g));

const GeoTablet = ({ geoFiles, connected, toast = false }) => (
  <TabletHome
    state={connected ? 'connected' : 'disconnected'}
    overlay={toast && <div style={{ ...MOBILE_TOAST_BOX, top: 16, alignItems: 'center' }}><Toast {...APPLIES} progress={90} width={MOBILE_TOAST_WIDTH} /></div>}
  >
    <TabletHead name="Example VPN" facts={<SubscriptionFacts geoFiles={geoFiles} />} />
    <ProviderSearch />
    <TvListArea>
      <TvServerList connected={connected} />
    </TvListArea>
  </TabletHome>
);

// `focus` is the D-pad on Connect, `poolFocus` on one of the buttons beside Auto.
const GeoTv = ({ geoFiles, connected, focus, poolFocus, toast = false }) => (
  <TvHome
    state={connected ? 'connected' : 'disconnected'}
    focus={focus}
    overlay={toast && <TvToastLayer><Toast {...APPLIES} remote /></TvToastLayer>}
  >
    <TvPoolPane name="Example VPN" facts={<SubscriptionFacts geoFiles={geoFiles} />} focus={poolFocus}>
      <TvServerList connected={connected} />
    </TvPoolPane>
  </TvHome>
);

Object.assign(XP.screens, {
  SM64: () => <GeoPhone geoFiles="coming" />,
  SM65: () => <GeoPhone state="connected" geoFiles="coming" />,
  SM66: () => <GeoPhone state="connected" geoFiles="failed" />,
  SM67: () => <GeoPhone statusBar={false} geoNote={<GeoFilesNote />} />,
  SM73: () => <Applies phone><GeoPhone state="connected" /></Applies>,
  SS49: () => <GeoWindow geoFiles="coming" />,
  SS50: () => <GeoWindow state="connected" geoFiles="failed" />,
  SS55: () => <Applies><GeoWindow state="connected" /></Applies>,
  SP35: () => <AdvancedServerHome connected inUse="StreamGuard VPN" groups={TABLE_WAIT('coming')} />,
  SP36: () => <AdvancedServerHome connected inUse="StreamGuard VPN" groups={TABLE_WAIT('failed')} />,
  LM32: () => <PlayHomePhone geoFiles="coming" />,
  LM33: () => <PlayHomePhone state="connected" connected="Amsterdam 1" geoFiles="failed" />,
  LS15: () => <PlayHomeDesktop facts={<SubscriptionFacts geoFiles="coming" />} allowance={WINDOW_USE} />,
  LS16: () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" facts={<SubscriptionFacts geoFiles="failed" />} allowance={WINDOW_USE} />,

  // Narrower phones and a large text size: the longest note, on both homes.
  SM74: () => <GeoPhone state="connected" geoFiles="failed" geoFit="figures" />,
  SM75: () => <SmallPhone><GeoPhone geoFiles="failed" geoFit="lines" /></SmallPhone>,
  LM34: () => <PlayHomePhone width={360} state="connected" connected="Amsterdam 1" geoFiles="failed" geoFit="figures" />,
  LM35: () => <SmallPhone><PlayHomePhone width={320} narrow geoFiles="failed" geoFit="note" /></SmallPhone>,

  TB47: () => <GeoTablet geoFiles="coming" />,
  TB48: () => <GeoTablet connected="Amsterdam 1" geoFiles="failed" />,
  TB49: () => <GeoTablet connected="Amsterdam 1" toast />,

  TV184: () => <GeoTv geoFiles="coming" focus="mascot" />,
  TV185: () => <GeoTv connected="Amsterdam 1" geoFiles="failed" poolFocus="update" />,
  TV186: () => <GeoTv connected="Amsterdam 1" toast />,
});
