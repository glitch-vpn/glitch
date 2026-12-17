// Area: tv | TV1–TV7, TV87–TV92, TV114–TV118, TV121–TV124, TV126, TV127, TV167–TV169, TV171–TV173 · Android TV, the shell and Home (K32, K33). The choice in force is Example VPN's Auto; connected, the
// tunnel runs through its node Amsterdam 1.

// Home's main column at rest: the open tile's head and its servers, with the countries beside them.
function TvHomeList({ connected = null, refreshing = false }) {
  return (
    <TvPoolPane name="Example VPN" facts={<SubscriptionFacts updating={refreshing} />} busy={refreshing ? 'update' : null}>
      <TvServerList connected={connected} />
    </TvPoolPane>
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

// TV3 connecting: the mascot keeps its loader, and the focus plays F4's hover as in every state; OK stops the attempt,
// Back climbs one level (TV127).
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
    overlay={<Dialog desktop tone="neutral" icon="logout" title="Exit Glitch?" body="The VPN stays on." verb="Exit" focus="cancel" />}
  >
    <TvHomeList connected="Amsterdam 1" />
  </TvHome>
);

// Power Comet with Reduce motion (K40, B-0579): the still wordmark at the head of the lead and the power button as
// Connect, the medium disc, 140 dp. The D-pad starts on it as on the mascot; its focus is F1's ring, round as the disc,
// with nothing that moves. TV87–TV90 the four states with the D-pad on it; TV91 and TV92 the D-pad elsewhere, the disc
// at rest. The mode no longer swaps the button in (B-0618): Power Comet is a look of Connect of its own.
XP.screens.TV87 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TvHome state="disconnected" focus="mascot">
        <TvHomeList />
      </TvHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TV88 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TvHome state="connecting" focus="mascot">
        <TvHomeList />
      </TvHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TV89 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TvHome state="connected" focus="mascot">
        <TvHomeList connected="Amsterdam 1" />
      </TvHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TV90 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TvHome state="error" focus="mascot">
        <TvHomeList />
      </TvHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TV91 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TvHome state="disconnected" tileFocus="Example VPN">
        <TvHomeList />
      </TvHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TV92 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TvHome state="connected" scrolled>
        <TvPoolPane name="Example VPN" facts={<SubscriptionFacts />} collapsed>
          <TvServerList connected="Amsterdam 1" focus={{ row: 'Amsterdam 2' }} />
        </TvPoolPane>
      </TvHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

// Reduce motion with the mascot (K40, B-0618): the still wordmark and the mascot standing still at D 140. TV114–TV117
// the four states with the D-pad on it: F4's ring in its bg band, the frame in its state's colour, the label's glitch
// shadow held still — the frame does not cycle; TV118 the D-pad in the list, the mascot at rest with no ring.
XP.screens.TV114 = () => (
  <ReduceMotionOn>
    <TvHome state="disconnected" focus="mascot">
      <TvHomeList />
    </TvHome>
  </ReduceMotionOn>
);

XP.screens.TV115 = () => (
  <ReduceMotionOn>
    <TvHome state="connecting" focus="mascot">
      <TvHomeList />
    </TvHome>
  </ReduceMotionOn>
);

XP.screens.TV116 = () => (
  <ReduceMotionOn>
    <TvHome state="connected" focus="mascot">
      <TvHomeList connected="Amsterdam 1" />
    </TvHome>
  </ReduceMotionOn>
);

XP.screens.TV117 = () => (
  <ReduceMotionOn>
    <TvHome state="error" focus="mascot">
      <TvHomeList />
    </TvHome>
  </ReduceMotionOn>
);

XP.screens.TV118 = () => (
  <ReduceMotionOn>
    <TvHome state="connected" scrolled>
      <TvPoolPane name="Example VPN" facts={<SubscriptionFacts />} collapsed>
        <TvServerList connected="Amsterdam 1" focus={{ row: 'Amsterdam 2' }} />
      </TvPoolPane>
    </TvHome>
  </ReduceMotionOn>
);

Object.assign(window, { TvHomeList });

// The link lost under a running session while the core calls it down (K9 Reconnecting, B-0630), the D-pad on Connect:
// it takes connecting's look, the lead names the server, the timer runs on in muted-fg and the traffic is gone; OK
// disconnects. The running mascot (TV121), the still one (TV122), Power Comet (TV123) and with Reduce motion (TV124).
XP.screens.TV121 = () => (
  <TvHome state="reconnecting" focus="mascot">
    <TvHomeList />
  </TvHome>
);

XP.screens.TV122 = () => (
  <ReduceMotionOn>
    <TvHome state="reconnecting" focus="mascot">
      <TvHomeList />
    </TvHome>
  </ReduceMotionOn>
);

XP.screens.TV123 = () => (
  <ConnectLookOn>
    <TvHome state="reconnecting" focus="mascot">
      <TvHomeList />
    </TvHome>
  </ConnectLookOn>
);

XP.screens.TV124 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TvHome state="reconnecting" focus="mascot">
        <TvHomeList />
      </TvHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

// Connect while it connects, with the D-pad on it (K9, K32): OK stops the attempt. The mascot is TV3, and TV115 with
// Reduce motion; TV126 Power Comet, the comet running over the lifted track inside F1's ring; TV127 Back from the mascot
// during a connect, which climbs as it always does and opens the exit dialog — the attempt goes on, as the tunnel stays
// up when the app closes.
XP.screens.TV126 = () => (
  <ConnectLookOn>
    <TvHome state="connecting" focus="mascot">
      <TvHomeList />
    </TvHome>
  </ConnectLookOn>
);

XP.screens.TV127 = () => (
  <TvHome
    state="connecting"
    focus="mascot"
    overlay={<Dialog desktop tone="neutral" icon="logout" title="Exit Glitch?" body="The VPN stays on." verb="Exit" focus="cancel" />}
  >
    <TvHomeList />
  </TvHome>
);

// Home in a proxy mode (K9, K15, #34): TV167 not running, the D-pad on Connect; TV168 running, the address to read, since
// the hero has nothing to press but Connect; TV169 Connect refused, the port in use; TV171 Back from the mascot, the
// dialog's line the proxy's.
XP.screens.TV167 = () => (
  <TvHome state="disconnected" focus="mascot" mode="proxy">
    <TvHomeList />
  </TvHome>
);
XP.screens.TV168 = () => (
  <TvHome state="connected" focus="mascot" mode="proxy">
    <TvHomeList connected="Amsterdam 1" />
  </TvHome>
);
XP.screens.TV169 = () => (
  <TvHome
    state="error"
    focus="mascot"
    mode="proxy"
    overlay={
      <TvToastLayer>
        <Toast {...PROXY_REFUSALS.port} remote />
      </TvToastLayer>
    }
  >
    <TvHomeList />
  </TvHome>
);
XP.screens.TV171 = () => (
  <TvHome
    state="connected"
    focus="mascot"
    mode="proxy"
    overlay={<Dialog desktop tone="neutral" icon="logout" title="Exit Glitch?" body="The proxy stays on." verb="Exit" focus="cancel" />}
  >
    <TvHomeList connected="Amsterdam 1" />
  </TvHome>
);

// The server changed under a connection that stays up (K9 Switching, proposal #840). TV172 OK on Amsterdam 3: the D-pad stays on
// its row, whose second line says Switching, while Amsterdam 1 keeps Connected; ← to the mascot and OK cancels. TV173 it did
// not answer: the choice is back on Amsterdam 1, and the toast takes the D-pad on Switch anyway.
const TvSwitchList = ({ selected, switching, focus }) => (
  <TvPoolPane name="Example VPN" facts={<SubscriptionFacts />} auto={{ selected: false }} collapsed>
    <TvServerList connected="Amsterdam 1" selected={selected} switching={switching} focus={focus} />
  </TvPoolPane>
);
XP.screens.TV172 = () => (
  <TvHome state="switching" scrolled>
    <TvSwitchList selected="Amsterdam 3" switching="Amsterdam 3" focus={{ row: 'Amsterdam 3' }} />
  </TvHome>
);
XP.screens.TV173 = () => (
  <TvHome
    state="connected"
    choice={{ auto: false }}
    scrolled
    overlay={
      <TvToastLayer>
        <Toast {...switchFailed('Amsterdam 3')} remote />
      </TvToastLayer>
    }
  >
    <TvSwitchList selected="Amsterdam 1" />
  </TvHome>
);
