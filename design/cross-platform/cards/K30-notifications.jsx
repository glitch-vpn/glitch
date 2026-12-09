// Area: notify | K30 · The notification centre: a provider's announcement as an F8 inbox card, the centre in its container (the
// viewport-bounded F12 right drawer on every shell), the empty centre, and the providers' switches in Settings.
// The header's bell that opens it is K1's. Its rules: K30-notifications.rules.md.

// Announcements keep 300 characters. Cards wrap within the drawer's available column and the centre
// scrolls as one body; cards never scroll internally.
const ANNOUNCE_BUDGET = 300;

// One provider's announcement: the F8 inbox card titled with the provider's name, its text as the body, the
// time it arrived in the footer; no action, since an announcement carries none.
function AnnouncementCard({ announcement, width }) {
  const { provider, body, time, unread } = announcement;
  return <InboxCard title={provider} body={body} time={time} unread={unread} width={width} />;
}

// The centre's body: the announcements newest first, 12 apart; with none, one line in body muted-fg.
function NotificationCentre({ announcements = [] }) {
  if (announcements.length === 0) {
    return <span style={{ ...T.body, color: 'var(--muted-fg)' }}>No notifications</span>;
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {announcements.map((a, i) => (
        <AnnouncementCard key={i} announcement={a} />
      ))}
    </div>
  );
}

function NotificationsDrawer({ announcements }) {
  return (
    <RightDrawer title="Notifications">
      <NotificationCentre announcements={announcements} />
    </RightDrawer>
  );
}

// Settings, desktop: the section «Announcements» under General's block, one F19 block with a 40 row per
// provider with a subscription — the provider's name as the label, the F3 toggler at the row's right padding.
// With no subscription the section is not drawn.
function AnnouncementSwitches({ providers = ANNOUNCEMENT_SWITCHES }) {
  return (
    <Section title="Announcements">
      <SettingsGroup>
        {providers.map((p) => (
          <SettingsGroupRow key={p.name} density="desktop" label={p.name} control={<Toggle on={p.on} />} />
        ))}
      </SettingsGroup>
    </Section>
  );
}

// Settings, phone: the same section as one F19 block after INTERFACE, a 48 row per provider.
function PhoneAnnouncementSwitches({ providers = ANNOUNCEMENT_SWITCHES }) {
  return (
    <Section title="Announcements">
      <SettingsGroup>
        {providers.map((p) => (
          <SettingsGroupRow key={p.name} label={p.name} control={<Toggle on={p.on} />} />
        ))}
      </SettingsGroup>
    </Section>
  );
}

XP.specs.K30 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="announcement · phone 358 — unread; live link and text link">
        {stageFor(PHONE_COLUMN + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.maintenance} />)}
      </Specimen>
      <Specimen caption="announcement · read">
        {stageFor(PHONE_COLUMN + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.newServers} />)}
      </Specimen>
      <Specimen caption="announce · drawer 504">
        {desktopStageFor(SET_DRAWER_BODY + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.maintenance} />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`at the limit — ${ANNOUNCE_BUDGET} chars · phone: Cyrillic 7 lines, Latin 7`}>
        {stageFor(PHONE_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <AnnouncementCard announcement={ANNOUNCEMENTS.budgetRu} />
            <AnnouncementCard announcement={{ ...ANNOUNCEMENTS.budgetEn, unread: false }} />
          </div>
        ))}
      </Specimen>
      <Specimen caption={`at the limit — ${ANNOUNCE_BUDGET} chars · drawer: Cyrillic 5 lines`}>
        {desktopStageFor(SET_DRAWER_BODY + 32, <AnnouncementCard announcement={ANNOUNCEMENTS.budgetRu} />)}
      </Specimen>
      <Specimen caption="empty centre — one line">
        {stageFor(PHONE_COLUMN + 32, <NotificationCentre />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Settings · desktop, under General rows — one row per provider, SpeedyVPN off">
        {desktopStageFor(STAGE_SIMPLE, <AnnouncementSwitches />)}
      </Specimen>
      <Specimen caption="Settings · phone — F19 block after INTERFACE">
        {stageFor(PHONE_COLUMN + 32, <PhoneAnnouncementSwitches />)}
      </Specimen>
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K30-notifications.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ANNOUNCE_BUDGET,
  AnnouncementCard,
  NotificationCentre,
  NotificationsDrawer,
  AnnouncementSwitches,
  PhoneAnnouncementSwitches,
});
