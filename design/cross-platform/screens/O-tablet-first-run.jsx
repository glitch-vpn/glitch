// Area: onboarding | OB1–OB4 · The first run and the permission screens on the tablet in landscape (flow O, B-0611): Add
// servers and Home style in the first run's 480 column (K44), and the VPN disclosure and the notifications' rationale
// as the phone's screens in the same column (K45).

XP.screens.OB1 = () => <TabletFirstRun step="add" />;
XP.screens.OB2 = () => <TabletFirstRun step="look" look="list" />;
XP.screens.OB3 = () => <TabletVpnDisclosure />;
XP.screens.OB4 = () => <TabletNotifyRationale />;
