// Area: onboarding | OM1–OM25 · The first run and the permission screens on the phone (flow O, B-0611, B-0151): the three
// steps (K44), the steps after a provider's import link, the VPN disclosure before Android's consent and the dialog after
// it (K45), the notifications' rationale, Android's prompt, the rationale after a refusal and the Settings row that stays;
// the VPN refused by Android or taken by another app, Battery usage after a stop by the system, and MIUI's list of autostart; the consent asked at Kill switch's row (#892).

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
// OM12 on a small phone at text size 2.0 (OM25, #909), in Russian, whose way out takes two lines (F1).
XP.screens.OM25 = () => (
  <SmallPhone plate="var(--bg)">
    <PhonePermissionScreen
      scrolls
      icon="notifications"
      title="Уведомления"
      line="Состояние подключения, объявления, окончание подписки и обновления приложения."
      next="Далее Android попросит разрешить уведомления."
      verb="Продолжить"
      out="Больше не спрашивать"
    />
  </SmallPhone>
);
XP.screens.OM13 = ({ theme }) => (
  <MobileSettings section="Connection" past={-12} general={<PhoneGeneralGroup />} interfaceGroup={<PhoneInterfaceStyled theme={theme} />} connectionLead={<StatusNotificationGroup />} />
);

// When Android refuses the VPN or takes it away (approved 2026-12-09 B-0151): the consent closed by Android before it was drawn,
// another app holding Always-on VPN (OM14); another VPN app connected and took the tunnel, Home at Disconnected (OM15).
// A Cancel the user pressed in OM9 draws no frame: Home stands as it was.
const toastOverPhoneHome = (toast) => (
  <div style={FILL}>
    <MobileServerHome state="disconnected" />
    <div style={MOBILE_TOAST_BOX}>
      <Toast {...toast} width={MOBILE_TOAST_WIDTH} />
    </div>
  </div>
);

XP.screens.OM14 = () => toastOverPhoneHome(ALWAYS_ON_ELSEWHERE_TOAST);
XP.screens.OM15 = () => toastOverPhoneHome(VPN_TAKEN_TOAST);

// Battery usage (approved 2026-12-09 B-0151): the next open after the system stopped the tunnel in the background (OM16); the
// toast's action, Android's exemption request over Home (OM17); Settings › Connection with what the system holds at its
// head, stock Android (OM18), and a Xiaomi with Start automatically on (OM19): the battery and Autostart read warning-fg
// there, and the block under the switch keeps only VPN access, since the rest stands at the head (K51, q160);
// MIUI's list «Background autostart», where a Xiaomi's Autostart row leads (OM20).
const phoneConnectionWith = (theme, lead, autostart) => (
  <MobileSettings section="Connection" past={-12} general={<PhoneGeneralGroup />} interfaceGroup={<PhoneInterfaceStyled theme={theme} />} connectionLead={lead} autostart={autostart} />
);

XP.screens.OM16 = () => toastOverPhoneHome(SYSTEM_STOPPED_TOAST);
XP.screens.OM17 = () => (
  <div style={{ ...FILL, position: 'relative' }}>
    <MobileServerHome state="disconnected" />
    <div style={MOBILE_OVERLAY_BOX}>
      <AndroidBatteryRequest />
    </div>
  </div>
);
XP.screens.OM18 = ({ theme }) => phoneConnectionWith(theme, <SystemStateGroup values={SYSTEM_STATE_SAMPLES.stock} />);
XP.screens.OM19 = ({ theme }) =>
  phoneConnectionWith(theme, <SystemStateGroup xiaomi values={SYSTEM_STATE_SAMPLES.xiaomi} need={['battery', 'miui']} />, <AutostartGroup on />);
XP.screens.OM20 = () => <MiuiAutostartList />;

// Kill switch's row with the VPN consent missing (#892), pressed in NM62: the disclosure with the row's reason
// (OM21), Android's dialog over Settings (OM22), the system's VPN page with Glitch in its list (OM23). Not now, Back and
// Cancel draw no frame: Settings stands as NM62. Android closing the consent before it is drawn, since another app holds
// Always-on VPN, is OM14's toast over Settings (OM24).
XP.screens.OM21 = () => <PhoneVpnDisclosure words={killSwitchDisclosureWords} />;
XP.screens.OM22 = () => <MobileSettings section="Connection" killSwitch={null} dialog={<AndroidVpnConsent />} />;
XP.screens.OM23 = () => <AndroidVpnSettings />;
XP.screens.OM24 = () => <MobileSettings section="Connection" killSwitch={null} toast={<Toast {...ALWAYS_ON_ELSEWHERE_TOAST} width={MOBILE_TOAST_WIDTH} />} />;
