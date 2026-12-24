// Area: servers | SM64–SM67, SM73–SM78, SS49, SS50, SS55, SS56, SP35, SP36, LM32–LM35, LM40–LM43, LS15, LS16, LS20, LS21, TB47–TB51, TV184–TV188 · Home while a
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

// Auto across every provider with one provider, the choice of a person who has added one subscription, before the core names a
// node; and Frankfurt 1 of Example VPN picked from Favourites. Neither head has a provider, so the note leads with its name.
const ONE_PROVIDER = TV_TILES.filter((t) => ['auto', 'Example VPN'].includes(t.id));
const AUTO_CHOICE = { title: 'Auto', balancing: true, auto: true, provider: 'All providers', ping: 87 };
const AUTO_HERO = { name: 'Auto', balancing: true, provider: 'All providers', auto: true };
const PICKED = 'Frankfurt 1';
const PICKED_HERO = { name: PICKED, flag: 'de', auto: false };
// The longest of the six locales.
const GERMAN_NOTE = { files: 'Geo-Dateien', failed: 'Noch nicht heruntergeladen' };

const AutoFacts = (props) => <PoolFacts count="30 servers" {...props} />;
const FavouriteFacts = (props) => <PoolFacts count="4 servers" {...props} />;

const FavouriteRows = () => (
  <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
    {TV_FAVOURITES.map((s) => <TvServerRow key={s.name} {...s} selected={s.name === PICKED} connected={s.name === PICKED} />)}
  </div>
);

const PhonePool = ({ head, search, ping, selected = false, children }) => (
  <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
    {head}
    {search}
    <TvAutoRow selected={selected} ping={ping} />
    {children}
  </div>
);

const PhoneAuto = (facts) => (
  <PhonePool head={<TvPaneHead name={<ProviderPickName name="Auto" />} update="Update all" facts={<AutoFacts {...facts} />} />} search={<Field type="search" placeholder="Search all servers" />} selected />
);

const PhoneFavourites = (facts) => (
  <PhonePool head={<TvPaneHead name={<ProviderPickName name="Favourites" />} update={null} facts={<FavouriteFacts refresh {...facts} />} />} search={<ProviderSearch provider="Favourites" />} ping={61}>
    <FavouriteRows />
  </PhonePool>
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

  // Auto with one provider, and a server from Favourites.
  SM76: () => <GeoPhone choice={AUTO_CHOICE} statusBar={false} geoNote={<GeoFilesNote name="Example VPN" />} />,
  SM77: () => <GeoPhone choice={AUTO_CHOICE} statusBar={false} geoNote={<GeoFilesNote name="Example VPN" state="failed" refresh words={GERMAN_NOTE} />} />,
  SM78: () => <SmallPhone><GeoPhone choice={AUTO_CHOICE} statusBar={false} geoFit="lines" geoNote={<GeoFilesNote name="Example VPN" state="failed" refresh wraps />} /></SmallPhone>,
  SS56: () => <GeoWindow selection={AUTO_CHOICE} geoFiles="coming" />,
  LM40: () => <PlayHomePhone balancing="Auto" page={<PhoneAuto geoFiles="coming" />} />,
  LM41: () => <PlayHomePhone state="connected" connected={PICKED} flag="de" page={<PhoneFavourites geoFiles="failed" alone />} />,
  LM42: () => <PlayHomePhone width={360} state="connected" connected={PICKED} flag="de" page={<PhoneFavourites geoFiles="failed" alone words={GERMAN_NOTE} />} />,
  LM43: () => <SmallPhone><PlayHomePhone width={320} narrow balancing="Auto" page={<PhoneAuto geoFiles="failed" alone />} /></SmallPhone>,
  LS20: () => (
    <PlayHomeDesktop
      balancing="Auto"
      provider="auto"
      tiles={ONE_PROVIDER}
      allowance={WINDOW_USE}
      page={(
        <>
          <TvPaneHead name="Auto" facts={<AutoFacts geoFiles="coming" />} />
          <TvListArea columns={false} auto={{ selected: true }} actions={{ update: 'Update all', ping: true }} end />
        </>
      )}
    />
  ),
  LS21: () => (
    <PlayHomeDesktop
      state="connected"
      connected={PICKED}
      flag="de"
      provider="favourites"
      allowance={WINDOW_USE}
      page={(
        <>
          <TvPaneHead name="Favourites" facts={<FavouriteFacts geoFiles="failed" refresh />} />
          <TvListArea columns={false} auto={{ selected: false, ping: 61 }} actions={{ ping: true }} end>
            <FavouriteRows />
          </TvListArea>
        </>
      )}
    />
  ),
  TB50: () => (
    <TabletHome open="auto" selected="auto" tiles={ONE_PROVIDER} choice={AUTO_HERO}>
      <TvPaneHead name="Auto" update="Update all" facts={<AutoFacts geoFiles="coming" />} />
      <Field type="search" placeholder="Search all servers" />
      <TvListArea columns={false} auto={{ selected: true }} end />
    </TabletHome>
  ),
  TB51: () => (
    <TabletHome state="connected" open="favourites" selected="favourites" choice={PICKED_HERO}>
      <TvPaneHead name="Favourites" update={null} facts={<FavouriteFacts geoFiles="failed" refresh />} />
      <ProviderSearch provider="Favourites" />
      <TvListArea columns={false} auto={{ selected: false, ping: 61 }}><FavouriteRows /></TvListArea>
    </TabletHome>
  ),
  TV187: () => (
    <TvHome focus="mascot" open="auto" selected="auto" tiles={ONE_PROVIDER} choice={AUTO_HERO}>
      <TvPoolPane name="Auto" update="Update all" columns={false} auto={{ selected: true }} facts={<AutoFacts geoFiles="coming" />} end />
    </TvHome>
  ),
  TV188: () => (
    <TvHome state="connected" focus="mascot" open="favourites" selected="favourites" choice={PICKED_HERO}>
      <TvPoolPane name="Favourites" update={null} columns={false} auto={{ selected: false, ping: 61 }} facts={<FavouriteFacts geoFiles="failed" />}><FavouriteRows /></TvPoolPane>
    </TvHome>
  ),

  TB47: () => <GeoTablet geoFiles="coming" />,
  TB48: () => <GeoTablet connected="Amsterdam 1" geoFiles="failed" />,
  TB49: () => <GeoTablet connected="Amsterdam 1" toast />,

  TV184: () => <GeoTv geoFiles="coming" focus="mascot" />,
  TV185: () => <GeoTv connected="Amsterdam 1" geoFiles="failed" poolFocus="update" />,
  TV186: () => <GeoTv connected="Amsterdam 1" toast />,
});
