// Area: tv | TV40, TV41, TV165 · Android TV, flow N's TV row: the open-source licences and a licence's text under About, and
// About with the Telegram group's address (K35, K20). Every screen's band names the page Back returns to (K32).

// TV165 About with the Telegram group (K20, B-0687): the address written out after the versions, to read,
// with no focus; the D-pad on Collect diagnostics.
XP.screens.TV165 = () => (
  <TvSettingsPage active="about">
    <TvAboutBody focus="diagnostics" />
  </TvSettingsPage>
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
