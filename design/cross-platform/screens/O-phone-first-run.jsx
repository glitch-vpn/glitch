// Area: onboarding | OM1–OM13 · The first run and the permission screens on the phone (flow O, B-0611): the three steps
// (K44), the steps after a provider's import link, the VPN disclosure before Android's consent and the dialog after it
// (K45), the notifications' rationale, Android's prompt, the rationale after a refusal and the Settings row that stays.

// The first run: Add servers with nothing yet (OM1) and with Example VPN added through K7 (OM2), Home style (OM3),
// Settings mode (OM4); opened by a provider's import link, the steps start at Home style, one of two (OM5).
XP.screens.OM1 = () => <PhoneFirstRun step="add" />;
XP.screens.OM2 = () => <PhoneFirstRun step="add" added={ADDED_SAMPLE} />;
XP.screens.OM3 = () => <PhoneFirstRun step="look" />;
XP.screens.OM4 = () => <PhoneFirstRun step="mode" />;
XP.screens.OM5 = () => <PhoneFirstRun step="look" imported />;

// The VPN disclosure at the first Connect, a screen of its own (OM6); Continue leads to Android's dialog over Home (OM9).
XP.screens.OM6 = () => <PhoneVpnDisclosure />;
XP.screens.OM9 = () => (
  <div style={{ ...FILL, position: 'relative' }}>
    <MobileServerHome state="disconnected" />
    <div style={MOBILE_OVERLAY_BOX}>
      <AndroidVpnConsent />
    </div>
  </div>
);

// The notifications' rationale at the first Connected, a screen in the disclosure's shape (OM10), Android's prompt
// after Continue (OM11), the rationale once more at the first Connected of a later session after a refusal (OM12), and
// Settings › Connection with the row that stays (OM13).
XP.screens.OM10 = () => <PhoneNotifyRationale />;
XP.screens.OM11 = () => (
  <div style={{ ...FILL, position: 'relative' }}>
    <MobileServerHome state="connected" />
    <div style={MOBILE_OVERLAY_BOX}>
      <AndroidNotificationPrompt />
    </div>
  </div>
);
XP.screens.OM12 = () => <PhoneNotifyRationale again />;
XP.screens.OM13 = ({ theme }) => (
  <MobileSettings section="Connection" past={-12} general={<PhoneGeneralGroup />} interfaceGroup={<PhoneInterfaceStyled theme={theme} />} connectionLead={<StatusNotificationGroup />} />
);
