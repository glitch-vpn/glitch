// Area: tv | TV40–TV43, TV165, TV170 · Android TV, flow N's TV row: Settings › Connection in Proxy, a plain list with the Proxy row, the proxy's settings
// opened in place, the open-source licences and a licence's text under About, and About with the Telegram
// group's address (K35, K15, K20). Every screen's band names the page Back returns to (K32).

// TV165 About with the Telegram group (K20, B-0687): the address written out after the versions, to read,
// with no focus; the D-pad on Collect diagnostics.
XP.screens.TV165 = () => (
  <TvSettingsPage active="about">
    <TvAboutBody focus="diagnostics" />
  </TvSettingsPage>
);

// TV42 Connection (K15, B-0030), a plain list: the connection mode, in Proxy, the Proxy row and TLS fingerprint; the D-pad
// on the Proxy row.
XP.screens.TV42 = () => (
  <TvSettingsPage active="connection">
    <TvConnectionBody focus="proxy" />
  </TvSettingsPage>
);

// TV43 the proxy's settings, opened in place from the Proxy row (K35): the section's name and the title over the list;
// the D-pad on Port.
XP.screens.TV43 = () => (
  <TvSettingsChoice section="connection" title={PROXY.row.label}>
    <TvProxyBody focus="port" />
  </TvSettingsChoice>
);

// TV170 OK on Port: the typing overlay over TV43's list (K34), another number typed over the one in force (#34).
XP.screens.TV170 = () => (
  <TvSettingsChoice section="connection" title={PROXY.row.label} overlay={<TvTypingOverlay label={PROXY.port} value="10809" />}>
    <TvProxyBody />
  </TvSettingsChoice>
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
