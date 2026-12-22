// Area: settings | N · The settings window and page every frame over Settings stands on, here and in the diagnostics flow. The
// desktop page is the tab strip (K13) over the tab's content, with the bottom-status-bar under it on simple. Simple
// is the Standard mode: every tab is one 640 column of sections centred under the tabs, and «Add rule» opens its
// wizard in the F12 drawer. Advanced splits Routing into the groups column, headed by the settings that belong to
// no group, and the selected group's content, its DNS among them. The phone's Settings main is one scrolling page
// of sections, each one F19 settings group (K13–K15); Routing is its own pushed screen (K21), and the wizard and
// New group are F6 sheets without ×. Also the frames' samples and the cuts their scrolled pages stand at.

const PAGE_SCROLL = { overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' };

// ── Desktop: header 40, rail 56, the tab strip, the tab, on simple the bottom-status-bar ──

// dialog: an F13 dialog over everything under the top bar, the drawer included. `hotspot`: the rail carries the
// Wi-Fi hotspot's screen (K37), its switch being on.
function SettingsWindow({ advanced = false, tab, drawer, dialog, hotspot = false, children }) {
  return (
    <div style={FILL}>
      <WinHeader blocked={Boolean(dialog)} />
      <DesktopBody rail={<Rail active="settings" mode={advanced ? 'advanced' : 'simple'} hotspot={hotspot} />} footed={!advanced} drawer={drawer}>
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <SettingsTabStrip active={tab} clear />
          <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column' }}>{children}</div>
        </div>
      </DesktopBody>
      {!advanced && <StatusBar variant="desktop-collapsed" connected={false} />}
      {dialog && <div style={DESKTOP_DIALOG_BOX}>{dialog}</div>}
    </div>
  );
}

// Scrolls a body to `short` px before its end.
function useScrollToEnd(enabled, short = 0) {
  const scroller = React.useRef(null);
  React.useLayoutEffect(() => {
    const el = scroller.current;
    if (!enabled || !el) return undefined;
    const apply = () => {
      el.scrollTop = el.scrollHeight - el.clientHeight - short;
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  }, [enabled, short]);
  return scroller;
}

// Scrolls a body so the section titled `title` starts at its top, or `past` px below it (above it when
// negative): the cut is measured from a section, so it stays between the same rows whatever the sections
// after it grow to.
function useScrollToSection(title, past = 0) {
  const scroller = React.useRef(null);
  React.useLayoutEffect(() => {
    const el = scroller.current;
    if (!title || !el) return undefined;
    const apply = () => {
      const target = el.querySelector(`[data-section="${title}"]`);
      if (target) el.scrollTop += target.getBoundingClientRect().top - el.getBoundingClientRect().top + past;
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  }, [title, past]);
  return scroller;
}

// A tab whose content is one column, scrolling inside the body 24 under the tab strip and 16 from the sides: 656 from the
// left, in the simple and the advanced window alike. A page with no strip over it passes its own `padding`, 16 at the top. `scrolled`: the body a number of px short of its end,
// so the top cut falls between rows.
function SettingsPage({ column = SETTINGS_COLUMN, padding = `var(--spacing-lg) ${CONTENT_INSET}`, scrolled = null, children }) {
  const scroller = useScrollToEnd(scrolled !== null, scrolled || 0);
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column' }}>
      <div ref={scroller} style={{ flex: 1, minHeight: 0, ...PAGE_SCROLL }}>
        <div style={{ boxSizing: 'border-box', padding }}>
          <div style={{ width: column, maxWidth: '100%', display: 'flex', flexDirection: 'column', minWidth: 0 }}>{children}</div>
        </div>
      </div>
      <OverStatusBar scroller={scroller} />
    </div>
  );
}

// Advanced Routing: the groups column (256 between 16 paddings, a border line at its right) and the
// content column with the same 16 at its sides, both 24 under the tab strip, each scrolling on its own from its top — or the content at its end,
// `scrolled` px short of it, where the step is the rules.
function GroupsTab({ groups, scrolled = null, children }) {
  const scroller = useScrollToEnd(scrolled !== null, scrolled || 0);
  return (
    <div style={{ flex: 1, minHeight: 0, display: 'flex' }}>
      <div style={{ width: ORDERED_GROUPS_COLUMN + 32, flexShrink: 0, boxSizing: 'border-box', padding: `var(--spacing-lg) ${CONTENT_INSET}`, boxShadow: TABLE_RULE, ...PAGE_SCROLL }}>{groups}</div>
      <div ref={scroller} style={{ flex: 1, minWidth: 0, ...PAGE_SCROLL }}>
        <div style={{ boxSizing: 'border-box', padding: `var(--spacing-lg) ${CONTENT_INSET}`, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>{children}</div>
      </div>
    </div>
  );
}

const TABLE_RULES = [SAMPLE_RULES[0], { ...SAMPLE_RULES[1], state: 'hover' }, INVALID_RULE, SAMPLE_RULES[3], SAMPLE_RULES[4]];

// Routing in Advanced: the groups column (Catch All and FakeIp over the ordered groups, `selected`
// chosen), the selected group's head and rows, and 24 under them its Rules section. `menu` is the group's
// ⋮, `profile` a provider's profile state.
function AdvancedRoutingTab({ view = 'table', rows = TABLE_RULES, picked = 0, selected = 'mine', menu = null, profile, scrolled = null }) {
  return (
    <GroupsTab groups={<OrderedGroupsList selected={selected} />} scrolled={scrolled}>
      <AdvancedGroupHead group={groupById(selected)} menu={menu} profile={profile} />
      <div style={{ marginTop: 'var(--spacing-sm)' }}>
        <RulesCard view={view} rows={rows} selected={picked} />
      </div>
    </GroupsTab>
  );
}

// A provider's group and its rules, which stay editable, as its DNS does, until the subscription next
// updates.
const PROVIDER_RULES = [
  { type: 'geosite', value: 'category-ads-all', outcome: 'reject' },
  { type: 'domain', value: 'sberbank.ru', outcome: 'direct' },
  { type: 'process', value: 'telegram.exe', outcome: 'proxy' },
  { type: 'ip/cidr', value: '10.8.0.0/24', outcome: 'direct' },
];

// The phone's Routing scrolled under the preview sheet: the cut falls between the order note and the
// preview action, so the action the sheet came from shows under the scrim.
const PREVIEW_CUT = 76;

// The phone's settings scrolled under a sheet, as MobileSettings' `section` and `past`. Under the TLS fingerprint
// and the ping address sheets the cut falls between the balancer rows and TLS fingerprint, so the row the sheet
// came from shows under the scrim; under Download updates, between Ping address and Background downloads.
const FINGERPRINT_CUT = { section: 'Connection', past: 556 };
const UPDATES_CUT = { section: 'Connection', past: 688 };
// The settings at ABOUT: the page runs out before ABOUT can reach the top, so the cut falls on the 24 above the
// Routing row, the block before ABOUT.
const ABOUT_CUT = { section: 'About', past: -96 };
// The settings at INTERFACE: the cut falls in the 24 between General's block and the overline, so every row of the
// group shows above a sheet raised from it.
const INTERFACE_CUT = { section: 'Interface', past: -12 };

// The same provider rules on the phone, where Android has no equivalent of the `process:` rule: it is left out.
const PHONE_PROVIDER_RULES = PROVIDER_RULES.map((r) => (r.type === 'process' ? { ...r, unsupported: RULE_LEFT_OUT.android } : r));

// A group of the user's own and its rules, for the frames of its ⋮.
const WORK_RULES = [
  { type: 'domain', value: 'jira.example.com', outcome: 'direct' },
  { type: 'ip/cidr', value: '10.20.0.0/16', outcome: 'direct' },
  { type: 'process', value: 'slack.exe', outcome: 'direct' },
];

const PHONE_NAMED_RULES = NAMED_RULES.filter((r) => r.type !== 'process').slice(0, 5);

// Split tunneling on Windows: the rule type is direct, and Telegram sits in Through VPN, the opposite list.
// The group holds curl.exe, which no installed app has: it stands first, checked (K18).
const DRAWER_APPS = [HELD_PROCESS, WINDOWS_APPS[0], { ...WINDOWS_APPS[1], conflict: 'proxy' }, WINDOWS_APPS[2], WINDOWS_APPS[3]];

// What runs now, before curl.exe is in the group; Telegram is in Through VPN, as on Installed.
const DRAWER_RUNNING = WINDOWS_RUNNING.map((app) =>
  app.name === 'Telegram' ? { ...app, conflict: 'proxy' } : app.name === 'curl.exe' ? { ...app, state: 'hover' } : app,
);

const SplitTunnelingDrawer = ({ source = 'installed', apps = DRAWER_APPS, search, offer }) => (
  <RightDrawer title="Split tunneling" footer={<SplitTunnelingFooter />}>
    <SplitTunnelingBody platform="windows" ruleType="direct" source={source} apps={apps} search={search} offer={offer} offerState="hover" />
  </RightDrawer>
);

// The desktop About tab: versions, Support, Receive from TV, and the Telegram group over the licences.
const AboutPage = ({ update }) => (
  <SettingsPage>
    <AboutTab update={update} />
  </SettingsPage>
);

// ── Mobile: header 100, the scrolling page under the floating bottom nav ──

// The body ends in the nav area plus the 24 section gap, so the last section clears the nav by a gap.
const PHONE_BODY = { boxSizing: 'border-box', padding: `var(--spacing-md) var(--spacing-md) calc(${MOBILE_NAV_AREA}px + var(--spacing-lg))` };

// Settings main. sheet: the F6 sheet at
// MOBILE_OVERLAY_BOX; toast: an F8 toast where the phone's toast layer puts it (MOBILE_TOAST_BOX);
// advanced: the mode, which sets INTERFACE's Mode row and CONNECTION's rows; updates, killSwitch and probe:
// what CONNECTION's rows read (K15); mode and proxy: the connection mode's block (K15). `section` starts the
// page at that section, or `past` px below its top (above it when negative), so a scrolled frame's top cut
// falls between rows. dialog: an F13 dialog over the page at MOBILE_OVERLAY_BOX. reduceMotion: INTERFACE's Reduce motion row (K40).
// playHome: INTERFACE's row of Home with Play (K42), and `nav` the bottom bar that stands in the navigation's place.
// `general` and `interfaceGroup` stand in place of the Interface section's group: K43's layout, the Advanced settings
// switch in a General section of its own above Interface (B-0618, a proposal). `connectionLead` stands first in the
// Connection section: the status notification's row (K45). `notices` stands before Announcements: the app's own
// notices' section (K46, approved 2026-12-04, B-0651), which holds the providers' announcements too: `announcements` false leaves out
// the Announcements section. `appUpdate` stands first in About: K47's app update row. `ownTraffic`: K50's row, last in
// CONNECTION (B-0460, a proposal). `autostart`: K51's block, between the mode's and the connection's (B-0672, a proposal).
function MobileSettings({ section = null, past = 0, sheet, dialog, toast, advanced = false, updates, killSwitch, probe, mode, proxy, reduceMotion, playHome, nav, general, interfaceGroup, connectionLead, notices, announcements = true, appUpdate, ownTraffic, autostart }) {
  const scroller = useScrollToSection(section, past);
  return (
    <div style={FILL}>
      <MobileHeader />
      <div ref={scroller} style={{ flex: 1, minHeight: 0, ...PAGE_SCROLL }}>
        <div style={PHONE_BODY}>
          <Sections>
            <span style={{ ...T.display, color: 'var(--fg)' }}>Settings</span>
            {general && <Section title="General">{general}</Section>}
            <Section title="Interface">
              {interfaceGroup || <InterfaceGroup mode={advanced ? 'advanced' : 'standard'} reduceMotion={reduceMotion} playHome={playHome} />}
            </Section>
            {notices}
            {announcements && <PhoneAnnouncementSwitches />}
            <PhoneConnection advanced={advanced} updates={updates} killSwitch={killSwitch} probe={probe} mode={mode} proxy={proxy} lead={connectionLead} ownTraffic={ownTraffic} autostart={autostart} />
            <Section title="About">
              <AboutPhone update={appUpdate} />
            </Section>
          </Sections>
        </div>
      </div>
      {nav || <MobileNav active="settings" floating />}
      {sheet && <div style={MOBILE_OVERLAY_BOX}>{sheet}</div>}
      {dialog && <div style={MOBILE_OVERLAY_BOX}>{dialog}</div>}
      {toast && <div style={MOBILE_TOAST_BOX}>{toast}</div>}
    </div>
  );
}

// A pushed screen: the iOS status bar and the back header, its body scrolling, the bottom nav with
// settings active. `scrolled` shows the body at its end, or a number of px short of it so the top cut
// falls between rows; `section` instead starts the body at that section. `sheet` and `dialog` stand over
// it at MOBILE_OVERLAY_BOX.
function MobileScreen({ title, scrolled = false, section = null, sheet, dialog, children }) {
  const toEnd = useScrollToEnd(scrolled !== false, typeof scrolled === 'number' ? scrolled : 0);
  const toSection = useScrollToSection(section);
  const scroller = section ? toSection : toEnd;
  return (
    <div style={FILL}>
      <ScreenHeader title={title} />
      <div ref={scroller} style={{ flex: 1, minHeight: 0, ...PAGE_SCROLL }}>
        <div style={PHONE_BODY}>{children}</div>
      </div>
      <MobileNav active="settings" floating />
      {sheet && <div style={MOBILE_OVERLAY_BOX}>{sheet}</div>}
      {dialog && <div style={MOBILE_OVERLAY_BOX}>{dialog}</div>}
    </div>
  );
}

// The App step on the phone: two apps picked; Telegram is already in the list, so the picker leaves it out,
// and Spotify sits in Through VPN, the opposite list.
const SHEET_APPS = [{ ...ANDROID_APPS[0], checked: true }, { ...ANDROID_APPS[3], checked: true }, ANDROID_APPS[2], { name: 'Spotify', id: 'com.spotify.music', conflict: 'proxy' }];

const PhoneRouting = ({ sheet, scrolled = false }) => (
  <MobileScreen title="Routing" sheet={sheet} scrolled={scrolled}>
    <StandardRouting form="phone" />
  </MobileScreen>
);

// The phone's Advanced Routing screen, started at the selected group's section unless `scrolled`.
const PhoneAdvanced = ({ scrolled = false, sheet, dialog, ...routing }) => (
  <MobileScreen title="Routing" scrolled={scrolled} section={scrolled ? null : groupName(groupById(routing.selected || 'mine'))} sheet={sheet} dialog={dialog}>
    <PhoneRoutingAdvanced {...routing} />
  </MobileScreen>
);

// The General tab: its rows (K14; `reduceMotion`, the Reduce motion row's toggle, K40), then 24 under them the providers'
// notification switches (K30). `playHome`: the row of Home with Play (K42), in Standard.
// `rows` stand in place of General's block: K43's layout (B-0618, a proposal).
const GeneralTab = ({ advanced = false, reduceMotion, playHome, rows }) => (
  <Sections>
    {rows || <GeneralRows advanced={advanced} reduceMotion={reduceMotion} playHome={playHome} />}
    <AnnouncementSwitches />
  </Sections>
);

Object.assign(window, {
  SettingsWindow,
  SettingsPage,
  AdvancedRoutingTab,
  PROVIDER_RULES,
  PREVIEW_CUT,
  FINGERPRINT_CUT,
  UPDATES_CUT,
  ABOUT_CUT,
  INTERFACE_CUT,
  PHONE_PROVIDER_RULES,
  WORK_RULES,
  PHONE_NAMED_RULES,
  DRAWER_RUNNING,
  SplitTunnelingDrawer,
  AboutPage,
  MobileSettings,
  MobileScreen,
  SHEET_APPS,
  PhoneRouting,
  PhoneAdvanced,
  GeneralTab,
});
