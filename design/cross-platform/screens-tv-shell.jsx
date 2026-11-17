// Cross-platform app — Android TV frames, the shell and Home (TV1–TV7). Built from kit-tv.jsx (K32, K33). The
// choice in force is Glitch VPN's Auto; connected, the tunnel runs through its node Amsterdam 1.

// Home's main column at rest: the open tile's head and its servers, with the countries beside them.
function TvHomeList({ connected = null, refreshing = false }) {
  return (
    <>
      <TvPaneHead name="Glitch VPN" facts={<SubscriptionFacts updating={refreshing} />} busy={refreshing ? 'update' : null} />
      <TvListArea>
        <TvServerList connected={connected} />
      </TvListArea>
    </>
  );
}

// TV1 Home, not connected: the D-pad starts on the mascot, the one main action; the fg ring follows the visor in
// its bg halo and the frame cycles as F4's hover does, so the focus reads on the idle blue visor from across the
// room, and on the dark theme's connected dog, whose live art is fg (TV4), as well (K32).
XP.screens.TV1 = () => (
  <TvHome state="disconnected" focus="mascot">
    <TvHomeList />
  </TvHome>
);

// TV2 the navigation with the D-pad on Settings: the item names itself before it is chosen.
XP.screens.TV2 = () => (
  <TvHome state="disconnected" navFocus="settings">
    <TvHomeList />
  </TvHome>
);

// TV3 connecting: the mascot keeps the ring, OK is blocked, Back cancels.
XP.screens.TV3 = () => (
  <TvHome state="connecting" focus="mascot">
    <TvHomeList />
  </TvHome>
);

// TV4 connected: the focus is where it was; Auto is the choice, Amsterdam 1 the live node.
XP.screens.TV4 = () => (
  <TvHome state="connected" focus="mascot">
    <TvHomeList connected="Amsterdam 1" />
  </TvHome>
);

// TV5 error: RETRY on the mascot.
XP.screens.TV5 = () => (
  <TvHome state="error" focus="mascot">
    <TvHomeList />
  </TvHome>
);

// TV6 no servers: the mascot at 60 % and not focusable, the empty state's one button holds the focus.
XP.screens.TV6 = () => (
  <TvHome empty>
    <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <EmptyState layout="desktop" focus />
    </div>
  </TvHome>
);

// TV7 Back on Home, connected: the F13 neutral dialog, Cancel focused.
XP.screens.TV7 = () => (
  <TvHome
    state="connected"
    focus="mascot"
    overlay={<Dialog desktop tone="neutral" icon="logout" title="Exit Glitch VPN?" body="The VPN stays on." verb="Exit" focus="cancel" />}
  >
    <TvHomeList connected="Amsterdam 1" />
  </TvHome>
);

Object.assign(window, { TvHomeList });
