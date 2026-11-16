// Cross-platform app — Android TV frames, Settings and Info (TV21–TV27). Built from kit-tv.jsx (K35).

// TV21 Interface, the D-pad on Language.
XP.screens.TV21 = () => (
  <TvSettingsPage active="interface">
    <TvInterfaceBody focus="language" />
  </TvSettingsPage>
);

// TV22 the language choice replaces the right pane; the current language is marked, the D-pad is on it.
XP.screens.TV22 = () => (
  <TvSettingsPage active="interface">
    <TvLanguageChoices focus="English" />
  </TvSettingsPage>
);

// TV23 Connection, the D-pad on the kill switch row.
XP.screens.TV23 = () => (
  <TvSettingsPage active="connection">
    <TvConnectionBody focus="kill" />
  </TvSettingsPage>
);

// TV24 Routing (Standard), the D-pad on the ads preset's toggler row.
XP.screens.TV24 = () => (
  <TvSettingsPage active="routing">
    <TvRoutingBody focus="ads" />
  </TvSettingsPage>
);

// TV25 About: the versions with no copy buttons; the D-pad is on the section.
XP.screens.TV25 = () => (
  <TvSettingsPage active="about" focus="about">
    <VersionsList copyable={false} />
  </TvSettingsPage>
);

// TV26 Info: the connection card, and nothing to act on — the focus stays on the rail's Info.
XP.screens.TV26 = () => (
  <TvStage>
    <TvShell active="info" focus="info">
      <div style={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <div style={{ width: 420 }}>
          <ConnectionSummaryCard />
        </div>
      </div>
    </TvShell>
  </TvStage>
);

// TV27 Notifications: a toggler per provider; the D-pad is on the second row.
XP.screens.TV27 = () => (
  <TvSettingsPage active="notifications">
    <TvNotificationsBody focus="SecureNet VPN" />
  </TvSettingsPage>
);
