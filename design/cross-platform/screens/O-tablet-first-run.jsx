// Area: onboarding | OB1–OB5 · The first run and the permission screens on the tablet in landscape (flow O, B-0611): Add
// servers and Home style in the first run's 480 column (K44), and the VPN disclosure and the notifications' rationale
// as the phone's screens in the same column (K45).

XP.screens.OB1 = () => <TabletFirstRun step="add" />;
XP.screens.OB2 = () => <TabletFirstRun step="look" look="list" />;
XP.screens.OB3 = () => <TabletVpnDisclosure />;
XP.screens.OB4 = () => <TabletNotifyRationale />;

// Settings › Connection on the tablet with what the system holds at its head (approved 2026-12-09 B-0151), as the phone's OM18:
// the status notification and Battery usage, then the mode's block and the connection's.
XP.screens.OB5 = () => (
  <TabletSettings section="connection" more>
    <SystemStateGroup values={SYSTEM_STATE_SAMPLES.stock} />
    <ConnectionModeGroup wide />
    <ConnectionGroup />
  </TabletSettings>
);
