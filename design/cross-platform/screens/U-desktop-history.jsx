// Area: notify | US8–US13 · The notification centre with history on the desktop (K46, approved 2026-12-04, B-0651): the drawer over the
// simple home, at its top, scrolled into a long history, and with the filter open; the General tab with the Notifications
// section, and the providers' announcements in their drawer, all of them off; the push toast of a notice arriving in the
// app, under the bell.

const GeneralWithNotices = ({ drawer, announcements }) => (
  <SettingsWindow tab="general" drawer={drawer}>
    <SettingsPage scrolled={0}>
      <Sections>
        <GeneralRows />
        <NotificationsSection desktop announcements={announcements} />
      </Sections>
    </SettingsPage>
  </SettingsWindow>
);

Object.assign(XP.screens, {
  US8: () => <SimpleServerHome unread drawer={<HistoryDrawer items={HISTORY} />} />,
  US9: () => <GeneralWithNotices />,
  US10: () => <GeneralWithNotices announcements="Off" drawer={<AnnouncementDrawer all={false} />} />,
  US11: () => (
    <div style={FILL}>
      <SimpleServerHome unread />
      <div style={DESKTOP_PUSH_BOX}>
        <PushToast {...ARRIVING_TOASTS.refused} />
      </div>
    </div>
  ),
  US12: () => <SimpleServerHome unread drawer={<HistoryDrawer items={[...HISTORY.slice(0, 6), ...LONG_HISTORY]} scrolledTo={3} at={0.03} />} />,
  US13: () => <SimpleServerHome unread drawer={<HistoryDrawer items={HISTORY} filterOpen />} />,
});
