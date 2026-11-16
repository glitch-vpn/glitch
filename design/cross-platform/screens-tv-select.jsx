// Cross-platform app — Android TV frames, server and provider choice (TV3–TV11). Built from kit-tv.jsx (K33).
// The choice in force is Glitch VPN's Auto and the tunnel runs through its node «Amsterdam 1», as on Home (TV13).

const NL_ONLY = [TV_COUNTRIES[0]];
const DE_FIRST = [TV_COUNTRIES[1], TV_COUNTRIES[2]];

// TV3 Auto across all providers has the D-pad: the right pane says what the pool is and what it leaves out.
XP.screens.TV3 = () => (
  <TvSelect
    paneName="Auto"
    headerProps={{ updateLabel: 'Update all' }}
    left={<TvProviderColumn focus="auto" />}
    right={
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12, padding: 4 }}>
        <span style={T.headline}>Across all providers</span>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
          <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{autoAcross('all providers')}</span>
          <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>Balancing across 142 servers</span>
        </div>
        <LeftOut expanded />
      </div>
    }
  />
);

// TV4 a provider has the D-pad: its list is already on the right, the selection and the live node in it.
XP.screens.TV4 = () => (
  <TvSelect
    left={<TvProviderColumn focus="Glitch VPN" />}
    right={<TvServerList summary={TV_SUMMARY} countries={NL_ONLY} selected="auto" connected="Amsterdam 1" />}
  />
);

// TV5 the D-pad is in the list, on Frankfurt 2: the summary has scrolled away, Germany is at the top.
XP.screens.TV5 = () => (
  <TvSelect
    left={<TvProviderColumn previewed="Glitch VPN" />}
    right={<TvServerList countries={DE_FIRST} auto={false} focus="Frankfurt 2" jump="DE" />}
  />
);

// TV6 the D-pad is on the jump rail, on DE: the list follows it to Germany.
XP.screens.TV6 = () => (
  <TvSelect
    left={<TvProviderColumn previewed="Glitch VPN" />}
    right={<TvServerList countries={DE_FIRST} auto={false} jump="DE" jumpFocus="DE" />}
  />
);

// TV7 Ping all is running: the button keeps its ring and a loader, the servers not yet measured show one too.
XP.screens.TV7 = () => (
  <TvSelect
    left={<TvProviderColumn previewed="Glitch VPN" />}
    headerProps={{ focus: 'ping', pinging: true }}
    right={<TvServerList countries={NL_ONLY} selected="auto" connected="Amsterdam 1" pending={['Amsterdam 3', 'Rotterdam 1', 'Rotterdam 2']} />}
  />
);

// TV8 Update is running: the list stays as it was, the summary says so.
XP.screens.TV8 = () => (
  <TvSelect
    left={<TvProviderColumn previewed="Glitch VPN" />}
    headerProps={{ focus: 'update', refreshing: true }}
    right={<TvServerList summary={<SubscriptionSummary state="normal" actions={false} count="312 servers" updated="Updating…" />} countries={NL_ONLY} selected="auto" connected="Amsterdam 1" />}
  />
);

// TV9 the update failed: a line in the pane that stays, and Update still holds the ring.
XP.screens.TV9 = () => (
  <TvSelect
    left={<TvProviderColumn previewed="Glitch VPN" />}
    headerProps={{ focus: 'update' }}
    right={
      <TvServerList
        summary={<ContentWarning text="Subscription not updated. Server unavailable (503)" style={{ marginBottom: 4 }} />}
        countries={NL_ONLY}
        selected="auto"
        connected="Amsterdam 1"
      />
    }
  />
);

// TV10 a provider with no servers: the empty state in the pane, its button holds the ring.
XP.screens.TV10 = () => (
  <TvSelect
    paneName="SecureNet VPN"
    left={<TvProviderColumn previewed="SecureNet VPN" selected="Glitch VPN" />}
    headerProps={{ disabled: 'ping' }}
    right={
      <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <EmptyState layout="desktop" title="No servers" body="This subscription has no servers" label="Update" focus />
      </div>
    }
  />
);

// TV11 long OK on Amsterdam 2: the F18 menu, its first item in focus; the row keeps its fill.
XP.screens.TV11 = () => (
  <TvSelect
    left={<TvProviderColumn previewed="Glitch VPN" />}
    right={
      <>
        <TvServerList countries={NL_ONLY} selected="auto" connected="Amsterdam 1" held="Amsterdam 2" />
        <div style={{ position: 'absolute', left: 150, top: 122, zIndex: 6 }}>
          <MenuPanel>
            <MenuItem icon="star" label="Add to favourites" state="focus" />
            <MenuItem icon="pulse" label="Ping" />
          </MenuPanel>
        </div>
      </>
    }
  />
);
