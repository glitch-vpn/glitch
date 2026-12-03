// Area: notify | K46 · The notification centre with history, and the app's own notices (a proposal, B-0651): the providers'
// announcements kept as history beside the app's notices — a new version and a security fix, a subscription about to end,
// one that has ended, one its server refuses — on the F8 inbox card; the centre's head with the filter by provider,
// Mark all as read and the menu that holds Clear all; the date heads a long list keeps pinned; the push toast a notice
// raises while the app is on screen; the settings that switch each kind and the providers' own list, phone, desktop and TV; Android's
// channels and the shade's group; the TV's centre as a section of Settings. The centre's container, the bell and the
// 300-character budget stay K30's. Its rules: K46-notification-history.rules.md.

// ── The notice ──

// A refusal's detail under its text: the status code in code-s, then the answer's text as plain text, if it gave one.
function RefusalDetail({ status, answer }) {
  return (
    <span style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>HTTP {status}</span>
      {answer && <span>{answer}</span>}
    </span>
  );
}

// One item of the history on the F8 inbox card. A provider's announcement: the provider's name as the title and no
// glyph. A notice the app writes itself: its kind's glyph before the title, in the tone of the fact; the title is the
// provider's name where the notice is about a subscription, and the kind's own words where it is about the app. The
// action: Update on a version, Renew on an expiry where the provider gives a site; a TV keeps only Update. A security
// fix takes the warning's look, its Update the ordinary button (K46 rules).
function NoticeCard({ item, width, remote = false, focus = false }) {
  const kind = item.kind ? NOTICE_KINDS[item.kind] : null;
  const title = (kind && kind.title) || item.provider;
  let action = kind && !item.noSite ? kind.action : undefined;
  if (remote && action === 'Renew') action = undefined;
  return (
    <InboxCard
      title={title}
      body={item.body}
      detail={item.status ? <RefusalDetail status={item.status} answer={item.answer} /> : undefined}
      time={item.time}
      unread={item.unread}
      tone={kind ? kind.tone : undefined}
      icon={kind ? kind.icon : undefined}
      iconColor={kind ? kind.color : undefined}
      action={action}
      remote={remote}
      focus={focus}
      width={width}
    />
  );
}

// ── The centre with history ──

// The centre's head, pinned over the list while it scrolls: the filter by provider at the start — K14's select, 200
// wide, All providers or one —, then at the end Mark all as read, a ghost icon-btn, 0.4 while nothing in view is
// unread, and the F18 ⋮ menu with Notification settings and Clear all. Both act on the list as the filter shows it.
// On the phone the filter opens a sheet of its own (UM18); on the desktop its panel hangs under it and scrolls past
// ten providers (US13).
const CENTRE_MENU = [
  { icon: 'tune', label: 'Notification settings' },
  { icon: 'playlist_remove', label: 'Clear all' },
];
const FILTER_WIDTH = 200;
const FILTER_PANEL_MAX = 'calc(10 * (2 * var(--control) - 32px))';
const CENTRE_HEAD_GAP = 12;

function CentreHead({ filter = FILTER_ALL, filterOpen = false, menuOpen = false, unread = true }) {
  return (
    <div data-pinned="head" style={{ position: 'sticky', top: 0, zIndex: 3, background: 'var(--surface)', paddingBottom: CENTRE_HEAD_GAP, display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
      <SettingsSelect value={filter} options={FILTER_PROVIDERS} state={filterOpen ? 'open' : 'calm'} width={FILTER_WIDTH} maxHeight={FILTER_PANEL_MAX} style={{ flexShrink: 1, minWidth: 0 }} />
      <span style={{ flex: 1 }} />
      <IconBtn icon="mark_all_as_read" state={unread ? 'calm' : 'disabled'} />
      <Menu items={CENTRE_MENU} open={menuOpen} anchor={{ end: true }} />
    </div>
  );
}

// A date head: the overline of the day's group — Today, This week, then each month — pinned under the centre's head
// while its items scroll under it, until the next head takes its place. It takes no focus. Its band is the
// container's own fill, so what scrolls under it is hidden, not seen through.
function DateHead({ day, top, fill = 'var(--surface)' }) {
  return (
    <div data-pinned="day" style={{ position: 'sticky', top, zIndex: 2, background: fill, paddingBottom: 12, display: 'flex' }}>
      <SectionOverline>{day}</SectionOverline>
    </div>
  );
}

// Items into their date groups, in order: an item's `day` names its group.
function byDay(items) {
  const groups = [];
  items.forEach((item, index) => {
    const last = groups[groups.length - 1];
    if (last && last.day === item.day) last.items.push({ item, index });
    else groups.push({ day: item.day, items: [{ item, index }] });
  });
  return groups;
}

// The list under its date heads, groups 24 apart and items 12 apart; `headTop` is where a head pins — under the
// centre's head on the phone and the desktop, at the column's top on the TV, over the focus ring's room.
function DatedList({ items, headTop, fill, remote = false, focus = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      {byDay(items).map((group) => (
        <section key={group.day + group.items[0].index} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          {group.day && <DateHead day={group.day} top={headTop} fill={fill} />}
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
            {group.items.map(({ item, index }) => (
              <div key={index} data-item={index} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
                <NoticeCard item={item} remote={remote} focus={focus === index} />
              </div>
            ))}
          </div>
        </section>
      ))}
    </div>
  );
}

// A long list drawn scrolled: item `item` stands right under what is pinned (the centre's head and its date head), so
// the frame is cut between items, and the scroll thumb — 4 wide, divider, as F2's, on the track under the pinned
// head — stands where `at` of the whole history puts it: a frame renders a stretch of four hundred items, the thumb says where in all of them.
const LIST_THUMB = { inset: 4, height: 24 };

function ScrolledTo({ item, at }) {
  const mark = React.useRef(null);
  const [thumb, setThumb] = React.useState(null);
  React.useLayoutEffect(() => {
    let box = mark.current && mark.current.parentElement;
    while (box && box.scrollHeight <= box.clientHeight + 1) box = box.parentElement;
    if (!box) return undefined;
    // The TV's stage is scaled, so a distance on screen is divided back into the box's own pixels.
    const apply = () => {
      const scale = box.getBoundingClientRect().height / box.offsetHeight || 1;
      const target = box.querySelector(`[data-item="${item}"]`);
      const head = box.querySelector('[data-pinned="head"]');
      const day = box.querySelector('[data-pinned="day"]');
      if (target) {
        const pinned = (head ? head.offsetHeight : 0) + (day ? day.offsetHeight : 0);
        box.scrollTop = (target.getBoundingClientRect().top - box.getBoundingClientRect().top) / scale + box.scrollTop - pinned;
      }
      if (at != null) {
        const below = head ? head.offsetHeight : 0;
        const track = box.clientHeight - below - 2 * LIST_THUMB.inset;
        setThumb(below + LIST_THUMB.inset + (track - LIST_THUMB.height) * at);
      }
    };
    apply();
    if (document.fonts) document.fonts.ready.then(apply);
    if (typeof ResizeObserver === 'undefined') return undefined;
    const observer = new ResizeObserver(apply);
    Array.from(box.children).forEach((child) => observer.observe(child));
    return () => observer.disconnect();
  }, [item, at]);
  return (
    <div ref={mark} aria-hidden="true" style={{ position: 'sticky', top: 0, height: 0, zIndex: 4, flexShrink: 0 }}>
      {thumb != null && <span style={{ position: 'absolute', right: 0, top: thumb, width: 4, height: LIST_THUMB.height, borderRadius: 999, background: 'var(--divider)' }} />}
    </div>
  );
}

// The centre's body: the head, then every item newest first under its date head — the providers' announcements, the
// old ones among them, and the app's notices together. The list is lazy: it grows as it scrolls, with no Load more and
// no pages. With none, K30's one line and no head. `scrolledTo` draws it scrolled to an item, `at` its thumb.
function HistoryCentre({ items = HISTORY, filter, filterOpen = false, menuOpen = false, scrolledTo, at }) {
  if (items.length === 0) return <NotificationCentre />;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      {scrolledTo != null && <ScrolledTo item={scrolledTo} at={at} />}
      <CentreHead filter={filter} filterOpen={filterOpen} menuOpen={menuOpen} unread={items.some((item) => item.unread)} />
      <DatedList items={items} headTop={`calc(var(--control) + ${CENTRE_HEAD_GAP}px)`} />
    </div>
  );
}

// The option not taken: the history under each provider's name, newest first inside a group, the groups by their
// newest item; the app's notices under App.
function GroupedCentre({ groups = HISTORY_BY_PROVIDER }) {
  return (
    <Sections>
      {groups.map((g) => (
        <Section key={g.group} title={g.group}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
            {g.items.map((item, i) => (
              <NoticeCard key={i} item={item} />
            ))}
          </div>
        </Section>
      ))}
    </Sections>
  );
}

function HistoryDrawer({ grouped = false, ...centre }) {
  return <RightDrawer title="Notifications">{grouped ? <GroupedCentre /> : <HistoryCentre {...centre} />}</RightDrawer>;
}

// The filter's choices on the phone: a sheet over the centre, All providers first and then the providers by name, the
// radio alone marking the one in force; a pick applies at once and closes the sheet.
const ProviderFilterSheet = ({ selected = FILTER_ALL }) => (
  <Sheet title="Provider" close={false} maxHeight={PHONE_SHEET_MAX}>
    <ChoiceList options={FILTER_PROVIDERS.map((label) => ({ id: label, label }))} selected={selected} />
  </Sheet>
);

// The phone's centre stands under the top bar, which stays as it is — the logo, add, scan and the bell with its dot —
// so the bell that opened the centre is still there to close it; a border line parts the two surfaces. The drawer
// takes the screen's width under it, to the bottom, over the navigation.
const PHONE_TOP_BAR = 100;

function PhoneCentre({ children }) {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, top: PHONE_TOP_BAR, bottom: 0, zIndex: 20 }}>
      {children}
      <span aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, top: 0, height: 1, zIndex: 21, background: 'var(--border)' }} />
    </div>
  );
}

// ── The push toast ──

// Where the desktop's push toast stands: under the bell, 16 under the window's header and 16 from its right edge, so
// it points at where the notice went and leaves the app toasts' place at the centre free.
const DESKTOP_PUSH_BOX = { position: 'absolute', top: 'calc(var(--win-header) + var(--spacing-md))', right: 'var(--spacing-md)', left: 'var(--spacing-md)', display: 'flex', justifyContent: 'flex-end', zIndex: 25 };

// ── Settings ──

// The section «Notifications»: one F19 block of the app's notices, each a switch, then the providers' announcements as
// one row with how many are on, which opens their list — a sheet on the phone, a drawer on the desktop. Each row's glyph
// is its notice's in the centre. Desktop rows 40, the phone's 48; the rows stand as the group's own children, so F19
// draws its line between each two.
function NotificationsSection({ desktop = false, switches = NOTICE_SWITCHES, announcements = `${ANNOUNCEMENTS_IN_FORCE} on` }) {
  const density = desktop ? 'desktop' : undefined;
  return (
    <Section title="Notifications">
      <SettingsGroup>
        {switches.map((s) => (
          <SettingsGroupRow key={s.id} density={density} icon={s.icon} label={s.label} control={<Toggle on={s.on} />} />
        ))}
        <SettingsGroupRow density={density} icon="notifications" label="Announcements" value={announcements} trail="link" />
      </SettingsGroup>
    </Section>
  );
}

// The glyph of each Android channel's row: its notice's in the centre, the tunnel's own for the status.
const CHANNEL_ICONS = { 'VPN status': 'vpn_lock', Announcements: 'notifications', 'Subscription ending': 'avg_time', 'App updates': 'download' };

// Android's side, on the phone only: a row per channel, the system's verdict as its value — Sound, Silent or Off,
// re-read when the app comes back — and ↗ to that channel's page in Android, where its sound and its switch are
// changed. The app keeps no sound switch of its own: Android lets only the user change a channel once it is made.
function SystemNotificationsSection({ channels = ANDROID_CHANNELS }) {
  return (
    <Section title="System notifications">
      <SettingsGroup>
        {channels.map((c) => (
          <SettingsGroupRow key={c.name} icon={CHANNEL_ICONS[c.name]} label={c.name} value={c.verdict} trail="external" />
        ))}
      </SettingsGroup>
    </Section>
  );
}

// The providers' announcements in a list of their own: at its head All providers, a switch over the whole list, then
// a row per provider with a subscription, its name and a switch, as K30's section had them. All providers off silences
// every provider and leaves the list at 0.4, each switch as it was; on again, the list is back as the user left it.
// 10–20 providers make it long; it scrolls in its sheet or drawer, the head with it.
function AnnouncementList({ desktop = false, all = true, providers = ANNOUNCEMENT_PROVIDERS }) {
  const density = desktop ? 'desktop' : undefined;
  return (
    <Sections>
      <SettingsGroup>
        <SettingsGroupRow density={density} label="All providers" control={<Toggle on={all} />} />
      </SettingsGroup>
      <SettingsGroup>
        {providers.map((p) => (
          <SettingsGroupRow key={p.name} density={density} label={p.name} state={all ? 'calm' : 'disabled'} control={<Toggle on={p.on} state={all ? 'calm' : 'disabled'} />} />
        ))}
      </SettingsGroup>
    </Sections>
  );
}

const AnnouncementSheet = ({ all = true }) => (
  <Sheet title="Announcements" icon="notifications" maxHeight={PHONE_SHEET_MAX}>
    <AnnouncementList all={all} />
  </Sheet>
);

const AnnouncementDrawer = ({ all = true }) => (
  <RightDrawer title="Announcements">
    <AnnouncementList desktop all={all} />
  </RightDrawer>
);

// ── Android ──

// The app's small icon in Android's chrome: the glyph on its plate.
const AndroidAppIcon = ({ color = 'var(--accent-blue-fg)', plate = 'var(--accent-bg-blue)' }) => (
  <span style={{ width: 24, height: 24, borderRadius: 999, background: plate, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
    <Icon name="glitch_icon" size={12} color={color} />
  </span>
);

const ANDROID_TITLE = { fontSize: 14, lineHeight: '20px', fontWeight: 500, color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' };
const ANDROID_TEXT = { fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' };
const ANDROID_META = { fontSize: 12, lineHeight: '16px', color: 'var(--muted-fg)' };
const ONE_LINE = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' };

const AndroidAction = ({ label }) => (
  <span style={{ height: 36, padding: '0 12px', display: 'flex', alignItems: 'center', fontSize: 14, fontWeight: 500, color: 'var(--accent-blue-fg)' }}>{label}</span>
);

// Android's own chrome, drawn on the theme's tokens like K45's dialogs: a notification in the shade. The header holds
// the app's small icon and name and the time in slots of their own; the title, then the text — one line collapsed,
// whole when expanded (BigTextStyle) —, then, expanded, the actions as Android's text buttons.
function AndroidNotification({ title, text, time, actions = [], expanded = false, traffic }) {
  return (
    <div style={{ boxSizing: 'border-box', padding: 16, borderRadius: 24, background: 'var(--surface2)', display: 'flex', flexDirection: 'column', gap: 4, fontFamily: ANDROID_FONT, minWidth: 0 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <AndroidAppIcon />
        <span style={{ ...ANDROID_META, color: 'var(--strong-muted)' }}>Glitch VPN</span>
        {time && <span style={ANDROID_META}>{time}</span>}
        <span style={{ flex: 1 }} />
        <Icon name={expanded ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={16} color="var(--muted-fg)" />
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 2, paddingLeft: 32, minWidth: 0 }}>
        <span style={ANDROID_TITLE}>{title}</span>
        {text && <span style={{ ...ANDROID_TEXT, ...(expanded ? null : ONE_LINE) }}>{text}</span>}
        {traffic && (
          <span style={{ display: 'flex', gap: 12 }}>
            {traffic.map(([glyph, value]) => (
              <span key={glyph} style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
                <Icon name={glyph} size={12} color="var(--muted-fg)" />
                <span style={ANDROID_TEXT}>{value}</span>
              </span>
            ))}
          </span>
        )}
      </div>
      {expanded && actions.length > 0 && (
        <div style={{ display: 'flex', gap: 8, paddingLeft: 20, paddingTop: 4 }}>
          {actions.map((a) => (
            <AndroidAction key={a} label={a} />
          ))}
        </div>
      )}
    </div>
  );
}

// The shade's notifications: the tunnel's, which is the plugin's and stands apart, and the app's notices.
const SHADE_NOTICES = {
  status: { title: 'Connected', traffic: [['arrow_downward', '12.4 MB'], ['arrow_upward', '1.1 MB']], actions: ['Disconnect'], expanded: true },
  security: { title: 'Security update', time: 'now', text: 'Glitch VPN 1.4.1 fixes a security issue.', actions: ['Update'] },
  announcement: { title: 'SecureNet VPN', time: '12m', text: 'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: securenet.example/status.' },
  ending: { title: 'Glitch VPN', time: '2h', text: 'This subscription ends in a day, on 4 December.', actions: ['Renew'] },
  version: { title: 'New version', time: '1d', text: 'Glitch VPN 1.4.0 is available.', actions: ['Update'] },
};

// The app's notices grouped under one summary (setGroup with a group summary), whatever their channel: collapsed, the
// summary's header carries the count and a line per notice — its title, then its text cut to the line; expanded, each
// notice under the header as its own, the newest first and expanded with its action. The tunnel's status is never in
// the group.
function AndroidGroup({ notices = ['security', 'announcement', 'ending'], expanded = false }) {
  const items = notices.map((id) => SHADE_NOTICES[id]);
  return (
    <div style={{ boxSizing: 'border-box', padding: 16, borderRadius: 24, background: 'var(--surface2)', display: 'flex', flexDirection: 'column', gap: expanded ? 12 : 4, fontFamily: ANDROID_FONT, minWidth: 0 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <AndroidAppIcon />
        <span style={{ ...ANDROID_META, color: 'var(--strong-muted)' }}>Glitch VPN</span>
        <span style={ANDROID_META}>{items[0].time}</span>
        <span style={{ flex: 1 }} />
        <span style={{ minWidth: 24, height: 20, padding: '0 8px', boxSizing: 'border-box', borderRadius: 999, background: 'var(--surface3)', display: 'flex', alignItems: 'center', justifyContent: 'center', ...ANDROID_META, color: 'var(--fg)' }}>{items.length}</span>
        <Icon name={expanded ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={16} color="var(--muted-fg)" />
      </div>
      {!expanded && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 2, paddingLeft: 32, minWidth: 0 }}>
          {items.map((n) => (
            <span key={n.title + n.time} style={{ display: 'flex', gap: 8, minWidth: 0 }}>
              <span style={{ ...ANDROID_TITLE, flexShrink: 0 }}>{n.title}</span>
              <span style={{ ...ANDROID_TEXT, ...ONE_LINE, minWidth: 0 }}>{n.text}</span>
            </span>
          ))}
        </div>
      )}
      {expanded &&
        items.map((n, i) => (
          <div key={n.title + n.time} style={{ display: 'flex', flexDirection: 'column', gap: 2, paddingLeft: 32, paddingTop: i > 0 ? 12 : 0, boxShadow: i > 0 ? 'inset 0 1px 0 0 var(--surface3)' : 'none', minWidth: 0 }}>
            <span style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
              <span style={{ ...ANDROID_TITLE, flex: 1, minWidth: 0 }}>{n.title}</span>
              <span style={ANDROID_META}>{n.time}</span>
            </span>
            <span style={{ ...ANDROID_TEXT, ...(i === 0 ? null : ONE_LINE) }}>{n.text}</span>
            {i === 0 && n.actions && (
              <div style={{ display: 'flex', gap: 8, marginLeft: -12, paddingTop: 4 }}>
                {n.actions.map((a) => (
                  <AndroidAction key={a} label={a} />
                ))}
              </div>
            )}
          </div>
        ))}
    </div>
  );
}

// Android's shade pulled over the phone: the clock and the date, the quick settings as a row of tiles (VPN lit), then
// the tunnel's notification and the app's group, and Android's Clear all, which leaves the tunnel's.
function AndroidShade({ expanded = false }) {
  return (
    <div style={{ ...FILL, background: 'var(--surface)', fontFamily: ANDROID_FONT, padding: '16px 12px', gap: 12 }}>
      <div style={{ display: 'flex', alignItems: 'baseline', justifyContent: 'space-between', padding: '8px 12px 0' }}>
        <span style={{ fontSize: 32, lineHeight: '40px', color: 'var(--fg)' }}>12:30</span>
        <span style={{ fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' }}>Thu, 3 Dec</span>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 8 }}>
        {[['globe', false], ['vpn_lock', true], ['dark_mode', false], ['wifi_tethering', false]].map(([glyph, lit]) => (
          <span key={glyph} style={{ height: 56, borderRadius: 999, background: lit ? 'var(--accent-bg-blue)' : 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <Icon name={glyph} size={24} color={lit ? 'var(--accent-blue-fg)' : 'var(--strong-muted)'} />
          </span>
        ))}
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, paddingTop: 8, minHeight: 0 }}>
        <AndroidNotification {...SHADE_NOTICES.status} />
        <AndroidGroup expanded={expanded} />
      </div>
      <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
        <span style={{ height: 36, padding: '0 16px', borderRadius: 999, background: 'var(--surface2)', display: 'flex', alignItems: 'center', fontSize: 14, fontWeight: 500, color: 'var(--fg)' }}>Clear all</span>
      </div>
    </div>
  );
}

// Android's page for the app's notifications (Settings › Apps › Glitch VPN › Notifications): the app-wide switch, the
// permission K45 asks for, then the four channels.
function AndroidChannelSettings({ channels = ANDROID_CHANNELS }) {
  const row = (label, on, strong = false) => (
    <div key={label} style={{ minHeight: 56, display: 'flex', alignItems: 'center', gap: 16, padding: '0 24px' }}>
      <span style={{ flex: 1, fontSize: strong ? 18 : 16, lineHeight: '24px', color: 'var(--fg)' }}>{label}</span>
      <span style={{ width: 52, height: 32, borderRadius: 999, boxSizing: 'border-box', padding: on ? 4 : 8, display: 'flex', justifyContent: on ? 'flex-end' : 'flex-start', alignItems: 'center', background: on ? 'var(--accent-blue-fg)' : 'transparent', boxShadow: on ? 'none' : 'inset 0 0 0 2px var(--muted-fg)' }}>
        <span style={{ width: on ? 24 : 16, height: on ? 24 : 16, borderRadius: 999, background: on ? 'var(--bg)' : 'var(--muted-fg)' }} />
      </span>
    </div>
  );
  return (
    <div style={{ ...FILL, background: 'var(--surface)', fontFamily: ANDROID_FONT }}>
      <div style={{ height: 44 }} />
      <div style={{ height: 64, display: 'flex', alignItems: 'center', gap: 16, padding: '0 16px' }}>
        <Icon name="arrow_back" size={24} color="var(--fg)" />
      </div>
      <span style={{ padding: '24px 24px 32px', fontSize: 32, lineHeight: '40px', color: 'var(--fg)' }}>Notifications</span>
      <div style={{ margin: '0 16px', borderRadius: 24, background: 'var(--accent-bg-blue)' }}>{row('All Glitch VPN notifications', true, true)}</div>
      <span style={{ padding: '24px 24px 8px', fontSize: 14, lineHeight: '20px', color: 'var(--accent-blue-fg)' }}>Categories</span>
      <div>{channels.map((c) => row(c.name, c.on))}</div>
    </div>
  );
}

// ── TV ──

// Settings' sections on the TV, the notifications' one named Notifications: the centre's place on a remote.
const TV_NOTICE_SECTIONS = TV_SECTIONS.map((s) => (s.id === 'notifications' ? { ...s, label: 'Notifications' } : s));

// The section's main column: the head as rows a D-pad walks — Provider, the filter, whose value opens its choices in
// place (TV135); Mark all as read; Notification settings, which opens the switches in place —, then the history under
// its date heads as cards with no ×, the D-pad on one of them at a time. The head scrolls away with the list; Back
// from anywhere in the history returns to Provider at the top, and CH± goes to the next or the previous date head.
function TvCentreHead({ focus = null, filter = FILTER_ALL }) {
  return (
    <TvList>
      <TvListRow on={focus === 'filter'}>{tvRow({ icon: 'category_search', label: 'Provider', value: filter, trail: 'link' })}</TvListRow>
      <TvListRow on={focus === 'read'}>{tvRow({ icon: 'mark_all_as_read', label: 'Mark all as read' })}</TvListRow>
      <TvListRow on={focus === 'settings'}>{tvRow({ icon: 'tune', label: 'Notification settings', trail: 'link' })}</TvListRow>
    </TvList>
  );
}

function TvHistoryBody({ focus = null, items = HISTORY.slice(0, 5), scrolledTo, at }) {
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
      {scrolledTo != null && <ScrolledTo item={scrolledTo} at={at} />}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
        <TvCentreHead focus={focus} />
        <DatedList items={items} headTop={-FOCUS_ROOM} fill="var(--bg)" remote focus={focus} />
      </div>
    </div>
  );
}

// A level opened in place on the TV: the name of the level above it over the title, then its rows; a level taller than
// the column runs under its foot into a fade and scrolls with the D-pad.
function TvNoticeLevel({ above, title, children }) {
  return (
    <TvPage active="settings" lead={<TvSectionList active="notifications" sections={TV_NOTICE_SECTIONS} />}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, flexShrink: 0 }}>
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{above}</span>
        <span style={{ ...T.display, color: 'var(--fg)' }}>{title}</span>
      </div>
      <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
        {children}
        <MoreBelowIfTall />
      </div>
    </TvPage>
  );
}

// Notification settings opened in place: the app's notices as switches, then Announcements with how many are on, which
// opens the providers' list as a level of its own; apart under them Clear all, the TV's place for what the ⋮ menu holds
// on the phone and the desktop — a level down from the history, so a press in the list never reaches it. It takes
// every item away at once, and the toast's Undo takes the D-pad (K35).
function TvNoticeSwitches({ focus = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <TvList>
        {NOTICE_SWITCHES.map((s) => (
          <TvListRow key={s.id} on={focus === s.id}>{tvRow({ icon: s.icon, label: s.label, control: <Toggle on={s.on} /> })}</TvListRow>
        ))}
        <TvListRow on={focus === 'announcements'}>{tvRow({ icon: 'notifications', label: 'Announcements', value: `${ANNOUNCEMENTS_IN_FORCE} on`, trail: 'link' })}</TvListRow>
      </TvList>
      <TvList>
        <TvListRow on={focus === 'clear'}>{tvRow({ icon: 'playlist_remove', label: 'Clear all' })}</TvListRow>
      </TvList>
    </div>
  );
}

const TvNoticeSettings = ({ focus = 'updates' }) => (
  <TvNoticeLevel above="Notifications" title="Notification settings">
    <TvNoticeSwitches focus={focus} />
  </TvNoticeLevel>
);

// The providers' switches as a level: All providers first, apart, then a row per provider; with All providers off the
// rows stand at 0.4 and the D-pad passes over them.
const TvAnnouncementSwitches = ({ focus = 'all', all = true }) => (
  <TvNoticeLevel above="Notification settings" title="Announcements">
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <TvList>
        <TvListRow on={focus === 'all'}>{tvRow({ label: 'All providers', control: <Toggle on={all} /> })}</TvListRow>
      </TvList>
      <TvList>
        {ANNOUNCEMENT_PROVIDERS.map((p) => (
          <TvListRow key={p.name} on={focus === p.name}>{tvRow({ label: p.name, state: all ? 'calm' : 'disabled', control: <Toggle on={p.on} state={all ? 'calm' : 'disabled'} /> })}</TvListRow>
        ))}
      </TvList>
    </div>
  </TvNoticeLevel>
);

// The filter's choices opened in place: All providers, then the providers by name, the radio alone marking the one in
// force; OK picks and returns to the history at its top, Back returns without a change.
const TvProviderFilter = ({ selected = FILTER_ALL, focus = 'Glitch VPN' }) => (
  <TvNoticeLevel above="Notifications" title="Provider">
    <TvChoices options={FILTER_PROVIDERS.map((label) => ({ id: label, label }))} selected={selected} focus={focus} />
  </TvNoticeLevel>
);

// ── K46: the specimens ──

const noticeStage = (node, width = PHONE_COLUMN + 32) => stageFor(width, <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>{node}</div>);

XP.specs.K46 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Пункты истории — объявление провайдера без значка; уведомление приложения со значком своего вида и действием</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="объявление · не прочитано · живая ссылка">{noticeStage(<NoticeCard item={HISTORY[0]} />)}</Specimen>
      <Specimen caption="кончается: за 3 дня и за день — два пункта · Renew">{noticeStage(<><NoticeCard item={HISTORY[1]} /><NoticeCard item={HISTORY[3]} /></>)}</Specimen>
      <Specimen caption="кончилась · сайта нет — без действия">{noticeStage(<NoticeCard item={CORNER_CASES[3]} />)}</Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="исправление безопасности рядом с обычной версией · обе прочитаны · Update — обычная кнопка">{noticeStage(<>{UPDATE_PAIR.map((item, i) => <NoticeCard key={i} item={item} />)}</>)}</Specimen>
      <Specimen caption="не удалось обновить · 403 с длинным ответом, 410 без ответа">{noticeStage(<><NoticeCard item={REFUSALS[0]} /><NoticeCard item={REFUSALS[1]} /></>)}</Specimen>
      <Specimen caption="дальше 300 знаков · обрезано по слову, «…»">{noticeStage(<NoticeCard item={CORNER_CASES[4]} />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Голова центра — фильтр по провайдеру, Mark all as read, меню ⋮ с Clear all; заголовки дат</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="голова · есть непрочитанное">{desktopStageFor(PHONE_COLUMN + 32, <CentreHead />)}</Specimen>
      <Specimen caption="голова · фильтр на одном провайдере, всё прочитано — Mark all as read 0.4">{desktopStageFor(PHONE_COLUMN + 32, <CentreHead filter="SecureNet VPN" unread={false} />)}</Specimen>
      <Specimen caption="меню ⋮ · Notification settings, Clear all последним">{desktopStageFor(PHONE_COLUMN + 32, <div style={{ height: 132 }}><CentreHead menuOpen /></div>)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Пришло, когда приложение на экране — push-тост F8 вместо системного уведомления</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · объявление, нажатие открывает центр">{noticeStage(<PushToast {...ARRIVING_TOASTS.announcement} width={PHONE_COLUMN} />)}</Specimen>
      <Specimen caption="телефон · исправление безопасности, Update — обычная кнопка">{noticeStage(<PushToast {...ARRIVING_TOASTS.security} width={PHONE_COLUMN} />)}</Specimen>
      <Specimen caption="телефон · несколько сразу — один тост">{noticeStage(<PushToast {...ARRIVING_TOASTS.several} width={PHONE_COLUMN} />)}</Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="desktop · срок с Renew, по тексту до 400">{desktopStageFor(STAGE_SIMPLE, <PushToast {...ARRIVING_TOASTS.ending} />)}</Specimen>
      <Specimen caption="TV · без × и действия, по таймеру">
        <TvZoom width={TV_MAIN + 16}>
          <div data-platform="desktop" style={{ padding: 8 }}>
            <PushToast {...ARRIVING_TOASTS.announcement} remote />
          </div>
        </TvZoom>
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Настройки — секция Notifications; объявления провайдеров — своим списком</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · переключатели, Announcements ›, каналы Android ↗">{stageFor(PHONE_COLUMN + 32, <Sections><NotificationsSection /><SystemNotificationsSection /></Sections>)}</Specimen>
      <Specimen caption="desktop · вкладка General, под её строками">{desktopStageFor(STAGE_SIMPLE, <Sections><NotificationsSection desktop /></Sections>)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Android — группа уведомлений приложения в шторке</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="группа свёрнута · сводка">{stageFor(390, <AndroidGroup />)}</Specimen>
      <Specimen caption="группа развёрнута · новое сверху с действием">{stageFor(390, <AndroidGroup expanded />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>TV — центр в разделе Settings, точка на Settings видна с Home</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="навигация · Home, точка на Settings">
        <TvZoom width={260}>
          <div style={{ padding: 8, display: 'flex', justifyContent: 'center' }}>
            <BottomNav active="home" dot="settings" labelFollowsFocus size="compact" />
          </div>
        </TvZoom>
      </Specimen>
      <Specimen caption="карточка на TV · без ×, кольцо D-pad">
        <TvZoom width={TV_MAIN + 16}>
          <div style={{ padding: 8 }}>
            <NoticeCard item={HISTORY[2]} remote focus />
          </div>
        </TvZoom>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K46-notification-history.rules.md')} />
  </Spec>
);

Object.assign(window, {
  NoticeCard,
  HistoryCentre,
  GroupedCentre,
  HistoryDrawer,
  ProviderFilterSheet,
  PhoneCentre,
  DESKTOP_PUSH_BOX,
  NotificationsSection,
  SystemNotificationsSection,
  AnnouncementSheet,
  AnnouncementDrawer,
  AndroidNotification,
  AndroidGroup,
  AndroidShade,
  AndroidChannelSettings,
  TV_NOTICE_SECTIONS,
  TvHistoryBody,
  TvNoticeSwitches,
  TvProviderFilter,
  TvNoticeSettings,
  TvAnnouncementSwitches,
});
