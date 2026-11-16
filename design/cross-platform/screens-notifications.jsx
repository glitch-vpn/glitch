// Cross-platform app — the «Уведомления» flow's frames (US* simple, UP* advanced, UM* mobile). The header's
// bell opens the notification centre (K30) over the home: the viewport-bounded F12 right drawer
// on every shell. The bell keeps its dot while the centre is open: what it shows is read when it
// closes. The providers' switches stand in Settings, frames NS1 and NP1 on the desktop and UM3 on the phone.

const CENTRE = [ANNOUNCEMENTS.maintenance, ANNOUNCEMENTS.newServers];
const CENTRE_AT_BUDGET = [ANNOUNCEMENTS.budgetRu, { ...ANNOUNCEMENTS.budgetEn, unread: false }];
const TABLE_CENTRE = [ANNOUNCEMENTS.tableMaintenance, ANNOUNCEMENTS.tableServers];

Object.assign(XP.screens, {
  US1: () => <SimpleServerHome unread drawer={<NotificationsDrawer announcements={CENTRE} />} />,
  US2: () => <SimpleServerHome unread drawer={<NotificationsDrawer announcements={CENTRE_AT_BUDGET} />} />,
  UP1: () => <AdvancedServerHome unread groups={TABLE_GROUPS.slice(0, 3)} drawer={<NotificationsDrawer announcements={TABLE_CENTRE} />} />,
  UM1: () => <div style={FILL}><MobileServerHome unread /><NotificationsDrawer announcements={CENTRE} /></div>,
  UM2: () => <div style={FILL}><MobileServerHome unread /><NotificationsDrawer announcements={CENTRE_AT_BUDGET} /></div>,
  UM3: () => <MobileSettings section="Announcements" />,
  UM4: () => <div style={FILL}><MobileServerHome /><NotificationsDrawer /></div>,
});
