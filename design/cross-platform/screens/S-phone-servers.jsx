// Area: servers | SM1–SM23, SM27–SM46, SM54 · Server selection on the phone: choose-provider (K10), then the same F6 sheet without × swaps in
// choose-server (K11) with ←. SM5 shares a server of the user's own (K29), replacing My own servers' list with ←.
// Favourites and one server's ping (B-0471, B-0472): SM14–SM22; Favourites' Auto is the choice in SM19 and SM20,
// a server picked from the favourites keeps Favourites selected in SM21 and SM22. The home is
// system/servers-homes.jsx.

const ProviderSheet = ({ favourites = 'some', selected = 'Example VPN' }) => (
  <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX} actions={<ListHeadActions />}>
    <ProviderList selected={selected} favourites={favourites} />
  </Sheet>
);

const LeftOutSheet = () => (
  <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX} actions={<ListHeadActions />}>
    <ProviderList selected="Auto" leftOut="open" favourites="some" />
  </Sheet>
);

// longPress: the row held, its options under it (SM15); pinging: its ping runs (SM16).
const ServerSheet = ({ longPress = null, pinging = null }) => (
  <Sheet title="Example VPN" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="Example VPN" summary="refill" selected="Auto" home longPress={longPress} pinging={pinging} />
  </Sheet>
);

// selected 'Auto': Favourites' own Auto is the choice (SM20); a server's name: that server was picked here (SM22).
const FavouritesSheet = ({ servers = FAVOURITE_SERVERS, selected = null }) => (
  <Sheet title={FAVOURITES_TITLE} back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider={FAVOURITES_TITLE} servers={servers} home selected={selected} />
  </Sheet>
);

// SM10: My own servers: the head in the summary's place, with pulse; Ping all runs (proposal #725): pulse is F1's stop at
// 2 of 5, and the three not measured yet keep the loader in their ping slot while the first two have their new numbers.
// longPress: the row held, its options (SM23); menuUp: they open above it, where the sheet ends sooner (F18 place).
const OWN_WAITING = OWN_SERVERS.slice(2).map((s) => s.name);
const OwnServersSheet = ({ longPress = null, menuUp = false, waiting = null }) => (
  <Sheet title="My own servers" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="My own servers" mine servers={OWN_SERVERS} home favourites={OWN_FAVOURITES} longPress={longPress} menuUp={menuUp} waiting={waiting} />
  </Sheet>
);

// SM11: a server of the user's own renamed on the phone: the field and its two 48 targets take the row.
const RenameSheet = () => (
  <Sheet title="My own servers" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="My own servers" mine touch renaming="Sindre Germany" home favourites={OWN_FAVOURITES} />
  </Sheet>
);

const ShareSheet = () => (
  <Sheet title={SHARE_TITLE} back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ShareServer copied />
  </Sheet>
);

// Phone Home with Power Comet at one moment of the comet's motion (cometTimeline, K40): the state the screen shows and the
// comet's pose, with Amsterdam 1 picked throughout. The outcomes arrive with the head at 250°, late enough in a lap to
// show the tail whole; Connected's K9 is the session's first second.
const COMET_OUTCOME_AT = (250 / 360) * COMET.lapMs;
const FIRST_SECOND = { duration: '0s', down: '0 B', up: '0 B' };
const cometMoment = ({ state, pose }) => (
  <ConnectLookOn>
    <CometPoseOn pose={pose}>
      <MobileServerHome state={state} choice={SELECTION.connected} status={state === 'connected' ? FIRST_SECOND : undefined} />
    </CometPoseOn>
  </ConnectLookOn>
);

Object.assign(XP.screens, {

  SM1: () => <MobileServerHome />,
  // SM54: not connected after a session that saw Android's lockdown: K9's kill switch line (K15, B-0186).
  SM54: () => <MobileServerHome killSwitch />,
  SM2: () => <MobileServerHome state="connected" />,
  SM3: () => <MobileServerHome sheet={<ProviderSheet />} />,
  SM4: () => <MobileServerHome sheet={<ServerSheet />} />,
  SM5: () => <MobileServerHome sheet={<ShareSheet />} />,
  SM6: () => <MobileServerHome subscription={false} />,
  SM7: () => <MobileServerHome state="connected" subscription={false} />,
  SM8: () => <MobileServerHome sheet={<LeftOutSheet />} />,
  SM9: () => <MobileServerHome state="collecting" />,
  SM10: () => <MobileServerHome subscription={false} sheet={<OwnServersSheet waiting={OWN_WAITING} />} />,
  SM11: () => <MobileServerHome subscription={false} sheet={<RenameSheet />} />,
  SM12: () => <MobileServerHome state="connected" mode="proxy" />,
  // The same on the phone: K22's sheet without ×; the password just copied.
  SM13: () => <MobileServerHome state="connected" mode="proxy" sheet={<ProxyAccessSheet copied="password" />} />,
  SM14: () => <MobileServerHome sheet={<FavouritesSheet />} />,
  SM15: () => <MobileServerHome sheet={<ServerSheet longPress={PICKED_SERVER} />} />,
  SM16: () => <MobileServerHome sheet={<ServerSheet pinging={PICKED_SERVER} />} />,
  SM17: () => <MobileServerHome sheet={<FavouritesSheet servers={LAST_UNMARKED} />} />,
  SM18: () => <MobileServerHome sheet={<ProviderSheet favourites="empty" />} />,
  SM19: () => <MobileServerHome state="connected" choice={FAVOURITES_AUTO} statusBar={false} />,
  SM20: () => <MobileServerHome state="connected" choice={FAVOURITES_AUTO} statusBar={false} sheet={<FavouritesSheet selected="Auto" />} />,
  SM21: () => <MobileServerHome state="connected" choice={FROM_FAVOURITES} sheet={<ProviderSheet selected={FAVOURITES_TITLE} />} />,
  // SM23: a long press on a server of the user's own: Send to TV after Share, the options end in Delete, danger-fg
  // (F18, K11). Six items do not fit under the row before the sheet's end, so they open above it (F18 place).
  SM23: () => <MobileServerHome subscription={false} sheet={<OwnServersSheet longPress={OWN_SENT} menuUp />} />,
  SM22: () => <MobileServerHome state="connected" choice={FROM_FAVOURITES} sheet={<FavouritesSheet selected={FROM_FAVOURITES.title} />} />,

  // Power Comet with Reduce motion (K40, B-0579): the still wordmark in the top bar and the power button as Connect, in
  // its four states, K9 under it.
  SM27: () => cometStill(<MobileServerHome choice={REDUCE_MOTION_SELECTION.disconnected} />),
  SM28: () => cometStill(<MobileServerHome state="connecting" choice={REDUCE_MOTION_SELECTION.connecting} />),
  SM29: () => cometStill(<MobileServerHome state="connected" choice={REDUCE_MOTION_SELECTION.connected} />),
  SM30: () => cometStill(<MobileServerHome state="error" choice={REDUCE_MOTION_SELECTION.error} />),
  // Reduce motion with the mascot (K40, B-0618): the still wordmark and the mascot standing still in its four states.
  SM31: () => <ReduceMotionOn><MobileServerHome choice={REDUCE_MOTION_SELECTION.disconnected} /></ReduceMotionOn>,
  SM32: () => <ReduceMotionOn><MobileServerHome state="connecting" choice={REDUCE_MOTION_SELECTION.connecting} /></ReduceMotionOn>,
  SM33: () => <ReduceMotionOn><MobileServerHome state="connected" choice={REDUCE_MOTION_SELECTION.connected} /></ReduceMotionOn>,
  SM34: () => <ReduceMotionOn><MobileServerHome state="error" choice={REDUCE_MOTION_SELECTION.error} /></ReduceMotionOn>,
  // The link lost under a running session while the core calls it down (K9 Reconnecting, B-0630): Connect takes
  // connecting's look, K9 names the server, the timer runs on in muted-fg and the traffic line is empty. The running
  // mascot (SM35) and the still one (SM36); Power Comet (SM37) and with Reduce motion (SM38).
  SM35: () => <MobileServerHome state="reconnecting" choice={SELECTION.connected} />,
  // Connect under a finger while it connects (K9): lifting it stops the attempt. SM45 the mascot, F4's press over its
  // loader, the frame cycling; SM46 Power Comet, its contour widened and the track lifted.
  SM45: () => <MobileServerHome state="connecting" choice={REDUCE_MOTION_SELECTION.connecting} connectPressed />,
  SM46: () => <ConnectLookOn><MobileServerHome state="connecting" choice={REDUCE_MOTION_SELECTION.connecting} connectPressed /></ConnectLookOn>,
  SM36: () => <ReduceMotionOn><MobileServerHome state="reconnecting" choice={SELECTION.connected} /></ReduceMotionOn>,
  SM37: () => <ConnectLookOn><MobileServerHome state="reconnecting" choice={SELECTION.connected} /></ConnectLookOn>,
  SM38: () => cometStill(<MobileServerHome state="reconnecting" choice={SELECTION.connected} />),
  // Power Comet's comet outside Reduce motion (K40, B-0620): a lap starting, a lap running, Connected arriving with the
  // head at 250° (the closing lap, then the impulse: the green contour in and its ring moving out), and an error and a disconnect at the same place.
  SM39: () => cometMoment({ state: 'connecting', pose: cometLap(300) }),
  SM40: () => <ConnectLookOn><MobileServerHome state="connecting" choice={REDUCE_MOTION_SELECTION.connecting} /></ConnectLookOn>,
  SM41: () => cometMoment(cometTimeline(COMET_OUTCOME_AT + 46, 'connected', COMET_OUTCOME_AT)),
  SM42: () => cometMoment(cometTimeline(COMET_OUTCOME_AT + closingMs(cometLap(COMET_OUTCOME_AT)) + 120, 'connected', COMET_OUTCOME_AT)),
  SM43: () => cometMoment(cometTimeline(COMET_OUTCOME_AT + COMET.fadeMs / 2, 'error', COMET_OUTCOME_AT)),
  SM44: () => cometMoment(cometTimeline(COMET_OUTCOME_AT + COMET.fadeMs / 2, 'disconnected', COMET_OUTCOME_AT)),
});

Object.assign(window, {
  ProviderSheet,
});
