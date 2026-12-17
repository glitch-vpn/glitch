// Area: notify | UM5–UM19 · The notification centre with history on the phone (K46, approved 2026-12-04, B-0651): the centre under the
// top bar at its top, a long history scrolled to its middle, the menu with Clear all, the filter's sheet and one
// provider's history, the corner cases, the refusals, the settings' Notifications section and
// the providers' sheet, the push toast of a notice arriving in the app, and Android's side — the shade with the app's
// group, collapsed and expanded, and the app's channels in Android's settings.

// The home with the centre open under its top bar.
const CentreOverHome = ({ children }) => (
  <div style={FILL}>
    <MobileServerHome unread />
    <PhoneCentre>{children}</PhoneCentre>
  </div>
);

// The home with a push toast over it, at the app toasts' place.
const ToastOverPhoneHome = ({ toast }) => (
  <div style={FILL}>
    <MobileServerHome unread />
    <div style={MOBILE_TOAST_BOX}>
      <PushToast {...toast} width={MOBILE_TOAST_WIDTH} />
    </div>
  </div>
);

const PHONE_NOTICES = (
  <>
    <NotificationsSection />
    <SystemNotificationsSection />
  </>
);

Object.assign(XP.screens, {
  UM5: () => <CentreOverHome><HistoryDrawer items={HISTORY} /></CentreOverHome>,
  UM6: () => <CentreOverHome><HistoryDrawer items={[...HISTORY.slice(0, 6), ...LONG_HISTORY]} scrolledTo={12} at={LONG_HISTORY_AT} /></CentreOverHome>,
  UM7: () => <CentreOverHome><HistoryDrawer items={CORNER_CASES} /></CentreOverHome>,
  UM9: () => <MobileSettings section="Notifications" notices={PHONE_NOTICES} announcements={false} />,
  UM10: () => <AndroidShade />,
  UM11: () => <AndroidChannelSettings />,
  UM12: () => <AndroidShade expanded />,
  // UM25: a proxy running (K15, #34): the ongoing notification names the mode and the address, and Android shows no VPN.
  UM25: () => <AndroidShade proxy />,
  UM13: () => <CentreOverHome><HistoryDrawer items={[REFUSALS[0], REFUSALS[1], UPDATE_PAIR[0], REFUSALS[2]]} /></CentreOverHome>,
  UM14: () => <MobileSettings section="Notifications" notices={PHONE_NOTICES} announcements={false} sheet={<AnnouncementSheet />} />,
  UM15: () => <ToastOverPhoneHome toast={ARRIVING_TOASTS.announcement} />,
  UM16: () => <ToastOverPhoneHome toast={ARRIVING_TOASTS.security} />,
  UM17: () => <CentreOverHome><HistoryDrawer items={HISTORY} menuOpen /></CentreOverHome>,
  UM18: () => (
    <div style={FILL}>
      <CentreOverHome><HistoryDrawer items={HISTORY} /></CentreOverHome>
      <ProviderFilterSheet />
    </div>
  ),
  UM19: () => <CentreOverHome><HistoryDrawer items={SECURENET_HISTORY} filter="SecureNet VPN" /></CentreOverHome>,
});
