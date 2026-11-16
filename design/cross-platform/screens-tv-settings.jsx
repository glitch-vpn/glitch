// Cross-platform app — Android TV frames, Settings, the diagnostics and Info (TV23–TV28, TV31, TV32). Built from
// kit-tv.jsx (K35); what leaves the TV goes through the device link (K34, TV29, TV33).

// TV23 Interface, the D-pad on Language.
XP.screens.TV23 = () => (
  <TvSettingsPage active="interface">
    <TvInterfaceBody focus="language" />
  </TvSettingsPage>
);

// TV24 the language choice replaces the main column; the current language is marked and holds the D-pad.
XP.screens.TV24 = () => (
  <TvSettingsPage active="interface">
    <TvLanguageChoices focus="English" />
  </TvSettingsPage>
);

// TV25 Routing (Standard), the D-pad on the ads preset.
XP.screens.TV25 = () => (
  <TvSettingsPage active="routing">
    <TvRoutingBody focus="ads" />
  </TvSettingsPage>
);

// TV26 Notifications: a toggler per provider; the D-pad on the second row.
XP.screens.TV26 = () => (
  <TvSettingsPage active="notifications">
    <TvNotificationsBody focus="SecureNet VPN" />
  </TvSettingsPage>
);

// TV27 About: the versions with no copy buttons, and Support; the D-pad on Collect diagnostics.
XP.screens.TV27 = () => (
  <TvSettingsPage active="about">
    <TvAboutBody focus="diagnostics" />
  </TvSettingsPage>
);

const TV_RUN = sampleRun({ count: 30, done: 30, failures: RUN_FAILURES });

// TV28 the diagnostics' result: the one way out in the title's line, the summary and the servers under it.
XP.screens.TV28 = () => (
  <TvScreen title="Diagnostics" actions={<BtnPrimary label="Send to phone or computer" icon="send" state="focus" />}>
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 16, position: 'relative' }}>
      <DiagnosticsSummary answering={28} checked={30} failures={failureCounts(TV_RUN)} />
      <DiagnosticsList rows={TV_RUN} />
      <MoreBelow />
    </div>
  </TvScreen>
);

// TV31 Info: the connection card, and beside it the logs and the Routing Inspector; the D-pad on Logs.
XP.screens.TV31 = () => (
  <TvPage active="info">
    <div style={{ display: 'flex', gap: TV_GUTTER, alignItems: 'flex-start' }}>
      <div style={{ width: 360, flexShrink: 0 }}>
        <ConnectionSummaryCard />
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <TvInfoLinks focus="logs" />
      </div>
    </div>
  </TvPage>
);

// TV32 the logs: the level and Send in the head, the K23 rows under it; the D-pad on Send.
XP.screens.TV32 = () => (
  <TvScreen title="Logs" actions={<BtnSecondary label="Send" icon="send" state="focus" />}>
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12, position: 'relative' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
        <span style={{ ...T.label, color: 'var(--muted-fg)' }}>Log level</span>
        <LogLevelSegmented selected="info" />
      </div>
      <div style={{ display: 'flex', flexDirection: 'column' }}>
        <LogsTableHead />
        {SAMPLE_LOGS.map((r, i) => (
          <LogRow key={i} {...r} />
        ))}
      </div>
      <MoreBelow />
    </div>
  </TvScreen>
);
