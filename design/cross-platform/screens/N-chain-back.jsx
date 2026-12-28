// Area: settings | NM98, NP62, TV211 · Back from Route to with an unsaved chain (#1292).

const draftHops = [
  { flag: 'nl', name: 'Amsterdam 1', provider: 'SecureNet VPN' },
  { flag: 'fi', name: 'Helsinki 1', provider: 'SecureNet VPN' },
];

const DiscardChain = ({ desktop = false }) => (
  <Dialog desktop={desktop} focus={desktop ? 'cancel' : null} icon="playlist_remove" title="Discard changes?" body="The chain won't be saved." verb="Discard" />
);

XP.screens.NM98 = () => (
  <MobileScreen title="Routing" sheet={<RouteTargetSheet tab="chain" hops={draftHops} />} dialog={<DiscardChain />}>
    <PhoneRoutingAdvanced />
  </MobileScreen>
);

XP.screens.NP62 = () => (
  <SettingsWindow advanced tab="routing" drawer={<RouteTargetDrawer tab="chain" hops={draftHops} />} dialog={<DiscardChain desktop />}>
    <AdvancedRoutingTab rows={NAMED_RULES} scrolled={0} />
  </SettingsWindow>
);

XP.screens.TV211 = () => (
  <TvSettingsPage active="routing" overlay={<DiscardChain desktop />}>
    <span style={T.display}>Route to</span>
    <RouteTargetBody tab="chain" hops={draftHops} />
    <div style={{ marginTop: 'auto' }}>{chainFooter(draftHops)}</div>
  </TvSettingsPage>
);
