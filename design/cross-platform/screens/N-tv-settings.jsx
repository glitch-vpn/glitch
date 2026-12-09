// Area: tv | TV40–TV43, TV162 · Android TV, flow N's TV row: Settings › Connection in Proxy, a plain list with the Proxy row, the proxy's panel as a
// screen under Settings, the open-source licences and a licence's text under About, and About with the Telegram
// group's address (K35, K15, K20). Every screen's band names the page Back returns to (K32).

// TV162 About with the Telegram group (K20, B-0687, a proposal): the address written out after the versions, to read,
// with no focus; the D-pad on Collect diagnostics.
XP.screens.TV162 = () => (
  <TvSettingsPage active="about">
    <TvAboutBody focus="diagnostics" community />
  </TvSettingsPage>
);

// TV42 Connection (K15, B-0030), a plain list: the connection mode, in Proxy, the Proxy row and TLS fingerprint; the D-pad
// on the Proxy row.
XP.screens.TV42 = () => (
  <TvSettingsPage active="connection">
    <TvConnectionBody focus="proxy" />
  </TvSettingsPage>
);

// TV43 the proxy's panel, a screen of its own under Settings, in two columns; the D-pad on Wi-Fi in LISTEN ON.
XP.screens.TV43 = () => (
  <TvScreen back="Settings" title="Proxy">
    <TvProxyBody focus="wifi" />
  </TvScreen>
);

// TV40 the open-source licences (K20), a screen under Settings from About's row: the note with the source's address,
// the groups in the main column; the D-pad on Mihomo. TV41 its text, a screen under the licences, the D-pad on the
// text, which ↑↓ scroll.
XP.screens.TV40 = () => (
  <TvScreen back="Settings" title="Open-source licences" main>
    <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: 6, margin: -6, overflow: 'hidden' }}>
      <TvLicencesList focus="Mihomo" />
      <MoreBelow />
    </div>
  </TvScreen>
);

XP.screens.TV41 = () => (
  <TvScreen back="Licences" title="Mihomo" main>
    <TvLicenceText />
  </TvScreen>
);
