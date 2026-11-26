// Area: notify | UM1–UM4 · Notifications on the phone: the header's bell opens the notification centre (K30) over the home, the
// viewport-bounded F12 right drawer, as on the desktop; UM4 the empty centre. The bell keeps its dot while the centre
// is open: what it shows is read when it closes. The providers' switches stand in Settings, frame UM3.

Object.assign(XP.screens, {
  UM1: () => <div style={FILL}><MobileServerHome unread /><NotificationsDrawer announcements={CENTRE} /></div>,
  UM2: () => <div style={FILL}><MobileServerHome unread /><NotificationsDrawer announcements={CENTRE_AT_BUDGET} /></div>,
  UM3: () => <MobileSettings section="Announcements" />,
  UM4: () => <div style={FILL}><MobileServerHome /><NotificationsDrawer /></div>,
});
