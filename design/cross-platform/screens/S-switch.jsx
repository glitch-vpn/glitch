// Area: servers | SS43, SS45–SS48, SP30, SM57–SM63 · The server changed under a connection that stays up (K9 Switching, #840, approved
// 2026-12-17), desktop simple and advanced and the phone: the new server asked while the old one carries the traffic, and the
// engine unable to start with the new server at all, which leaves the old session as it was and raises the ordinary error toast
// of a refused connect, and Power Comet's look while it switches. Home with Play's is LM29, the TV's TV172.

// The refused switch: the session is the old one's, as it was, and the toast stands where the shell's toast layer puts it.
const SwitchRefusedHome = ({ phone = false, children }) => (
  <div style={FILL}>
    {children}
    <div style={phone ? MOBILE_TOAST_BOX : DESKTOP_TOAST_BOX}>
      <Toast {...SWITCH_REFUSED} progress={90} width={phone ? MOBILE_TOAST_WIDTH : undefined} />
    </div>
  </div>
);

// The new server answered: Connected again, and the time and the traffic count the new server from nothing (K9).
const FRANKFURT_UP = { duration: '3s', down: '0.4 MB', up: '33 KB' };

// Advanced: Drexel picked in the table while the connection runs through StreamGuard's Automatic. The pick takes the
// selection at once, so the chip lets go.
const DREXEL = 'Drexel';
const DREXEL_PICKED = TABLE_GROUPS.map((g) => ({ ...g, rows: g.rows.map((r) => (r.name === DREXEL ? { ...r, selected: true } : r)) }));

Object.assign(XP.screens, {
  SM57: () => <MobileServerHome state="switching" choice={SWITCH_TO} />,
  SM59: () => (
    <ReduceMotionOn>
      <MobileServerHome state="switching" choice={SWITCH_TO} />
    </ReduceMotionOn>
  ),
  SM60: () => (
    <SwitchRefusedHome phone>
      <MobileServerHome state="connected" choice={SWITCH_FROM} />
    </SwitchRefusedHome>
  ),
  SM63: () => <MobileServerHome state="connected" choice={SWITCH_TO} status={FRANKFURT_UP} />,
  SS43: () => <SimpleServerHome state="switching" selection={SWITCH_TO} />,
  SS48: () => <SimpleServerHome state="connected" selection={SWITCH_TO} duration={FRANKFURT_UP.duration} />,
  SS45: () => (
    <SwitchRefusedHome>
      <SimpleServerHome state="connected" selection={SWITCH_FROM} />
    </SwitchRefusedHome>
  ),
  // Power Comet (K40): the green contour and sign stay and the comet of connecting runs on the contour in green; with Reduce
  // motion the closed green contour stands, and the word and the label tell it from Connected.
  SM61: () => (
    <ConnectLookOn>
      <MobileServerHome state="switching" choice={SWITCH_TO} />
    </ConnectLookOn>
  ),
  SM62: () => cometStill(<MobileServerHome state="switching" choice={SWITCH_TO} />),
  SS46: () => (
    <ConnectLookOn>
      <SimpleServerHome state="switching" selection={SWITCH_TO} />
    </ConnectLookOn>
  ),
  SS47: () => cometStill(<SimpleServerHome state="switching" selection={SWITCH_TO} />),
  SP30: () => <AdvancedServerHome state="switching" switchingTo={DREXEL} groups={DREXEL_PICKED} />,
});
