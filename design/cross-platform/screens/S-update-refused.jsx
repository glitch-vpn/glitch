// Area: servers | SM103, SM104, SS68, TB58, TV212 · A provider refuses an update but its servers remain (#1348).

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
const renewalHome = {
  tiles: [{ id: renewalProvider, name: renewalProvider, count: renewalCount, ping: renewalPing }],
  open: renewalProvider, selected: renewalProvider, choice: { title: 'Auto', provider: renewalProvider, auto: true, ping: renewalPing },
};
const renewalFacts = <PoolFacts count={renewalCount} />;
const renewalPool = { countries: renewalCountries, more: [], auto: { selected: true, ping: renewalPing } };

const RefusedSheet = ({ text }) => (
  <MobileServerHome choice={renewalHome.choice} statusBar={false} sheet={
    <Sheet title={renewalProvider} back close={false} maxHeight={PHONE_SHEET_MAX}>
      <ServerList {...renewalList} refusal={text} />
    </Sheet>
  } />
);

XP.screens.SM103 = () => <RefusedSheet text={renewal} />;
XP.screens.SM104 = () => <RefusedSheet text={longRenewal} />;
XP.screens.SS68 = () => (
  <SimpleServerHome selection={renewalHome.choice} allowance={{ name: renewalProvider, fill: '62.5%', barColor: 'var(--accent-green)', traffic: '12.5 GB / 20 GB', trafficColor: 'var(--strong-muted)' }} drawer={
    <RightDrawer title={renewalProvider} back>
      <ServerList {...renewalList} desktop refusal={longRenewal} />
    </RightDrawer>
  } />
);
XP.screens.TB58 = () => (
  <TabletHome {...renewalHome}>
    <TabletHead name={renewalProvider} facts={renewalFacts} />
    <UpdateRefusal text={longRenewal} />
    <ProviderSearch provider={renewalProvider} />
    <TvListArea {...renewalPool}><TvServerList countries={renewalCountries} /></TvListArea>
  </TabletHome>
);
XP.screens.TV212 = () => (
  <TvHome {...renewalHome} scrolled>
    <TvPaneHead name={renewalProvider} facts={renewalFacts} />
    <UpdateRefusal text={longRenewal} />
    <TvListArea {...renewalPool} actions={{ update: 'Update', ping: true, focus: 'update' }}>
      <TvServerList countries={renewalCountries} />
    </TvListArea>
  </TvHome>
);
