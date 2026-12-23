// Area: onboarding | TV128, TV129, TV166, TV176–TV180 · The first run and the VPN disclosure on Android TV (flow O, B-0611): the one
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

// ── The first subscription is in (approved 2026-12-23 #982) ──

// The first run ends with the first server, and Home opens where TV84's Done already says it leads.

// TV176 TV154 during the first run: the same confirmation, its band naming the page it goes back to. No server is in
// yet, so that page is Add servers, not Home.
XP.screens.TV176 = () => (
  <TvScreen back={FIRST_RUN_COPY.add.title} title={ADD_TITLE} actions={<BtnSecondary label="Add" icon="add" state="focus" />} main>
    <LinkConfirm kind="subscription" height="auto" controls={false} fingerprint={false} action={false} />
  </TvScreen>
);

// TV177 Home after Done on TV84: the D-pad on Connect, the new subscription's list open under the shelf, the choice
// in force Auto across all providers, as on any Home nobody has chosen on.
XP.screens.TV177 = () => (
  <TvHome focus="mascot" tiles={TV_FIRST_DAY_TILES} open={TV_FIRST_SUBSCRIPTION} selected="auto" choice={{ provider: TV_FIRST_SUBSCRIPTION }}>
    <TvPoolPane
      name={TV_FIRST_SUBSCRIPTION}
      facts={<SubscriptionFacts used={0} limit={100} expires="28.09.2026" />}
      auto={{ selected: false }}
      countries={TV_FIRST_COUNTRIES}
      more={[]}
    >
      <TvServerList countries={TV_FIRST_COUNTRIES} />
    </TvPoolPane>
  </TvHome>
);

// TV178 Home after Add on TV152, a server of the user's own: it has no «Subscription added», so the toast says it is
// in, takes no focus and leaves by itself.
XP.screens.TV178 = () => (
  <TvHome
    focus="mascot"
    tiles={TV_FIRST_OWN_TILES}
    open="My own servers"
    selected="auto"
    choice={{ name: TV_FIRST_OWN.name, flag: TV_FIRST_OWN.flag, provider: 'My own servers' }}
    overlay={
      <TvToastLayer>
        <Toast tone="success" title="1 added" remote />
      </TvToastLayer>
    }
  >
    <TvPoolPane name="My own servers" update={null} facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>1 server</span>} columns={false} end>
      <div style={{ flex: 1, minWidth: 0 }}>
        <TvServerRow {...TV_FIRST_OWN} />
      </div>
    </TvPoolPane>
  </TvHome>
);

// TV179 the first fetch failed during the first run: K7's step 3.1 in main, Keep in focus, the band going back to Add
// servers.
XP.screens.TV179 = () => (
  <TvScreen back={FIRST_RUN_COPY.add.title} title={ADD_TITLE} main>
    <AddConfigStepper step="3.1" height="auto" value="https://spellbox.io/********" qr={false} paste={false} width={TV_MAIN} focusAction />
  </TvScreen>
);

// TV180 a subscription is in with no servers, kept after TV179 or come empty: the first run goes on, the subscription
// stands over the step with Update in focus, and the code beside it listens for another.
XP.screens.TV180 = () => <TvFirstRun focus="update" subscriptions={['spellbox.io']} />;
