// Area: servers | SS43, SS44, SP30, SP31, SM57–SM59 · The server changed under a connection that stays up (K9 Switching, proposal #840), desktop
// simple and advanced and the phone: the new server asked while the old one carries the traffic, and the new one that did
// not answer, with the toast that says so and offers Switch anyway. Home with Play's are LM29 and LM30, the TV's TV172
// and TV173.

const SwitchFailedHome = ({ phone = false, to, children }) => (
  <div style={FILL}>
    {children}
    <div style={phone ? MOBILE_TOAST_BOX : DESKTOP_TOAST_BOX}>
      <Toast {...switchFailed(to)} progress={90} width={phone ? MOBILE_TOAST_WIDTH : undefined} />
    </div>
  </div>
);

// Advanced: Drexel picked in the table while the connection runs through StreamGuard's Automatic. The pick takes the
// selection at once, so the chip lets go; when Drexel does not answer, both go back.
const DREXEL = 'Drexel';
const DREXEL_PICKED = TABLE_GROUPS.map((g) => ({ ...g, rows: g.rows.map((r) => (r.name === DREXEL ? { ...r, selected: true } : r)) }));

Object.assign(XP.screens, {
  SM57: () => <MobileServerHome state="switching" choice={SWITCH_TO} />,
  SM58: () => (
    <SwitchFailedHome phone>
      <MobileServerHome state="connected" choice={SWITCH_FROM} />
    </SwitchFailedHome>
  ),
  SM59: () => (
    <ReduceMotionOn>
      <MobileServerHome state="switching" choice={SWITCH_TO} />
    </ReduceMotionOn>
  ),
  SS43: () => <SimpleServerHome state="switching" selection={SWITCH_TO} />,
  SS44: () => (
    <SwitchFailedHome>
      <SimpleServerHome state="connected" selection={SWITCH_FROM} />
    </SwitchFailedHome>
  ),
  SP30: () => <AdvancedServerHome state="switching" switchingTo={DREXEL} groups={DREXEL_PICKED} />,
  SP31: () => (
    <SwitchFailedHome to={DREXEL}>
      <AdvancedServerHome connected inUse="StreamGuard VPN" />
    </SwitchFailedHome>
  ),
});
