// Area: notify | US1, US2, UP1 · Notifications on the desktop, simple and advanced: the header's bell opens the notification centre
// (K30) over the home, the viewport-bounded F12 right drawer. The bell keeps its dot while the centre is open: what it
// shows is read when it closes. The providers' switches stand in Settings, frames NS1 and NP1.

Object.assign(XP.screens, {
  US1: () => <SimpleServerHome unread drawer={<NotificationsDrawer announcements={CENTRE} />} />,
  US2: () => <SimpleServerHome unread drawer={<NotificationsDrawer announcements={CENTRE_AT_BUDGET} />} />,
  UP1: () => <AdvancedServerHome unread groups={TABLE_GROUPS.slice(0, 3)} drawer={<NotificationsDrawer announcements={TABLE_CENTRE} />} />,
});
