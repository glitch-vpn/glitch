// Area: servers | SM103, SM104, SS68, LS36, TB58, TV212 · A provider refuses an update but its servers remain (#1348).

const renewalProvider = 'SecureNet VPN';
const renewal = 'Your subscription has expired. Renew at https://pay.example';
const longRenewal = 'Your subscription expired on 18 July. Access to servers is paused. To renew, open https://pay.example/account/renew?plan=family&period=12 or contact support. After payment, press Update. Access will resume within five minutes. If you’ve already paid, send us the receipt and we’ll check your payment.';
const renewalProtocol = { transport: 'vless', security: 'tls', network: 'xhttp' };
const renewalCountries = [
  { code: 'nl', name: 'Netherlands', rows: [{ name: 'Amsterdam 1', ping: 48 }, { name: 'Amsterdam 2', ping: 52 }] },
  { code: 'de', name: 'Germany', rows: [{ name: 'Frankfurt 1', ping: 61 }, { name: 'Frankfurt 2', ping: 82 }] },
  { code: 'fi', name: 'Finland', rows: [{ name: 'Helsinki 1', ping: 74 }, { name: 'Helsinki 2', ping: 93 }] },
].map((country) => ({ ...country, count: country.rows.length, rows: country.rows.map((row) => ({ ...row, protocol: renewalProtocol })) }));
const renewalServers = renewalCountries.flatMap(({ code, rows }) => rows.map((row) => ({ ...row, flag: code }))).sort((a, b) => a.ping - b.ping);
const renewalCount = serverCount(renewalServers.length);
const renewalPing = renewalServers[0].ping;
const renewalList = {
  provider: renewalProvider, servers: renewalServers, selected: 'Auto', home: true, autoPing: renewalPing,
  summary: 'refused', count: renewalCount, updated: 'Updated at 01:12 20.07',
};
const renewalChoice = { title: 'Auto', provider: renewalProvider, auto: true, ping: renewalPing };

const RefusedSheet = ({ text }) => (
  <MobileServerHome choice={renewalChoice} statusBar={false} sheet={
    <Sheet title={renewalProvider} back close={false} maxHeight={PHONE_SHEET_MAX}>
      <ServerList {...renewalList} refusal={text} />
    </Sheet>
  } />
);

XP.screens.SM103 = () => <RefusedSheet text={renewal} />;
XP.screens.SM104 = () => <RefusedSheet text={longRenewal} />;
XP.screens.SS68 = () => (
  <SimpleServerHome selection={renewalChoice} allowance={{ name: renewalProvider, fill: '62.5%', barColor: 'var(--accent-green)', traffic: '12.5 GB / 20 GB', trafficColor: 'var(--strong-muted)' }} drawer={
    <RightDrawer title={renewalProvider} back>
      <ServerList {...renewalList} desktop refusal={longRenewal} />
    </RightDrawer>
  } />
);
const homeReply = 'Renew at https://pay.example/plan';
const homeCountries = TV_COUNTRIES.map((country, index) => {
  const count = [4, 3, 2][index];
  const rows = country.rows.slice(0, count).map((row) => ({ ...row, protocol: renewalProtocol, pingAbove: true }));
  return { ...country, count, rows };
});
const homeTiles = [
  TV_TILES[0],
  { ...TV_TILES[1], count: serverCount(2), ping: 94 },
  { id: 'Example VPN', name: 'Example VPN', count: serverCount(9), ping: 87 },
  { id: renewalProvider, name: renewalProvider, count: serverCount(0), oneCountry: true, waiting: true },
  { ...TV_TILES[5], count: serverCount(2), oneCountry: true, waiting: true },
];

function RefusalWarning() {
  const { name } = useDensity();
  const desktop = name === 'pointer';
  return (
    <div title={desktop ? homeReply : undefined} style={{ marginTop: desktop ? -4 : 8, flexShrink: 0 }}>
      <ContentWarning style={{ borderRadius: 'var(--round-card)' }} text={
        <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <span style={{ flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', paddingRight: name === 'tv' ? 8 : 0 }}>
            The provider rejected the update
            <span style={{ marginLeft: 8 }}>{homeReply}</span>
          </span>
          {name !== 'tv' && <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />}
        </span>
      } />
    </div>
  );
}

XP.screens.LS36 = () => (
  <PlayHomeDesktop tiles={homeTiles} treeCountries={homeCountries} allowance={{ name: 'Example VPN' }} page={
    <>
      <TvPaneHead name="Example VPN" options />
      <RefusalWarning />
      <TvListArea columns={false} auto={{ selected: false }} actions={{ update: 'Update', ping: true }} held>
        <TvServerList countries={homeCountries} selected="Amsterdam 1" />
      </TvListArea>
    </>
  } />
);
XP.screens.TB58 = () => (
  <TabletHome tiles={homeTiles} choice={{ auto: false }}>
    <TabletHead name="Example VPN" />
    <RefusalWarning />
    <ProviderSearch />
    <TvListArea countries={homeCountries} more={[]} auto={{ selected: false }}>
      <TvServerList countries={homeCountries} selected="Amsterdam 1" />
    </TvListArea>
  </TabletHome>
);
XP.screens.TV212 = () => (
  <TvHome tiles={homeTiles} focus="mascot" choice={{ name: 'Auto', balancing: true }}>
    <TvPaneHead name="Example VPN" />
    <RefusalWarning />
    <TvListArea countries={homeCountries} more={[]} actions={{ update: 'Update', ping: true }}>
      <TvServerList countries={homeCountries} />
    </TvListArea>
  </TvHome>
);
