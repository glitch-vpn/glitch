// Area: onboarding | TV128, TV129, TV166 · The first run and the VPN disclosure on Android TV (flow O, B-0611): the one
// step, Add servers, as the link screen already listening (K44), and the disclosure before Android's consent at the
// first Connect (K45). The TV asks for no notification permission: it has no notification shade to show the status in.

XP.screens.TV128 = () => <TvFirstRun />;
XP.screens.TV129 = () => <TvVpnDisclosure />;

// Another VPN app connected and took the tunnel (approved 2026-12-09 B-0151): Home at Disconnected and the toast once, with no
// action, so it runs its timer and leaves by itself. The TV asks for nothing else: Android TV has no battery exemption
// dialog (the intent resolves to a stub) and no VPN settings page to send the user to.
XP.screens.TV166 = () => (
  <TvHome
    overlay={
      <TvToastLayer>
        <Toast {...VPN_TAKEN_TOAST} remote />
      </TvToastLayer>
    }
  >
    <TvPoolPane name="Example VPN" facts={<SubscriptionFacts />}>
      <TvServerList selected="Amsterdam 1" />
    </TvPoolPane>
  </TvHome>
);
