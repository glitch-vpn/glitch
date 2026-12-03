// Area: onboarding | TV128, TV129 · The first run and the VPN disclosure on Android TV (flow O, B-0611): the one
// step, Add servers, as the link screen already listening (K44), and the disclosure before Android's consent at the
// first Connect (K45). The TV asks for no notification permission: it has no notification shade to show the status in.

XP.screens.TV128 = () => <TvFirstRun />;
XP.screens.TV129 = () => <TvVpnDisclosure />;
