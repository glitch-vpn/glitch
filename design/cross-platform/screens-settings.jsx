// Cross-platform app — the «Настройки» flow's frames (NS* simple, NP* advanced, NM* mobile). The desktop
// page is the tab strip (K13) over the tab's content, with the bottom-status-bar under it on simple. Simple
// is the Standard mode: every tab is one 640 column of sections centred under the tabs, and «Add rule»
// opens its wizard in the F12 drawer. Advanced splits Routing into the groups column, headed by the settings
// that belong to no group, and the selected group's content, its DNS among them. The phone's Settings main is one
// scrolling page of sections, each one F19 settings group (K13–K15); Routing is its own pushed screen
// (K21), and the wizard and New group are F6 sheets without ×.

const PAGE_SCROLL = { overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' };

// ── Desktop: header 40, rail 56, the tab strip, the tab, on simple the bottom-status-bar ──

// dialog: an F13 dialog over everything under the top bar, the drawer included. `hotspot`: the rail carries the
// Wi-Fi hotspot's screen (K37), its switch being on.
function SettingsWindow({ advanced = false, tab, drawer, dialog, hotspot = false, children }) {
  return (
    <div style={FILL}>
      <WinHeader blocked={Boolean(dialog)} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="settings" mode={advanced ? 'advanced' : 'simple'} hotspot={hotspot} />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <SettingsTabStrip active={tab} clear />
          <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column' }}>{children}</div>
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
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

// A tab whose content is one column, scrolling inside the body with the page's 24 padding: 640 from the
// left, in the simple and the advanced window alike. `scrolled`: the body a number of px short of its end,
// so the top cut falls between rows.
function SettingsPage({ column = SETTINGS_COLUMN, padding = 'var(--spacing-lg)', scrolled = null, children }) {
  const scroller = useScrollToEnd(scrolled !== null, scrolled || 0);
  return (
    <div ref={scroller} style={{ flex: 1, minHeight: 0, ...PAGE_SCROLL }}>
      <div style={{ boxSizing: 'border-box', padding }}>
        <div style={{ width: column, maxWidth: '100%', display: 'flex', flexDirection: 'column', minWidth: 0 }}>{children}</div>
      </div>
    </div>
  );
}

// Advanced Routing: the groups column (256 between 24 paddings, a border line at its right) and the
// content column with the same 24, each scrolling on its own from its top — or the content at its end,
// `scrolled` px short of it, where the step is the rules.
function GroupsTab({ groups, scrolled = null, children }) {
  const scroller = useScrollToEnd(scrolled !== null, scrolled || 0);
  return (
    <div style={{ flex: 1, minHeight: 0, display: 'flex' }}>
      <div style={{ width: ORDERED_GROUPS_COLUMN + 48, flexShrink: 0, boxSizing: 'border-box', padding: 'var(--spacing-lg)', boxShadow: TABLE_RULE, ...PAGE_SCROLL }}>{groups}</div>
      <div ref={scroller} style={{ flex: 1, minWidth: 0, ...PAGE_SCROLL }}>
        <div style={{ boxSizing: 'border-box', padding: 'var(--spacing-lg)', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>{children}</div>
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

const AboutPage = () => (
  <SettingsPage>
    <AboutTab />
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
// falls between rows. dialog: an F13 dialog over the page at MOBILE_OVERLAY_BOX.
function MobileSettings({ section = null, past = 0, sheet, dialog, toast, advanced = false, updates, killSwitch, probe, mode, proxy }) {
  const scroller = useScrollToSection(section, past);
  return (
    <div style={FILL}>
      <MobileHeader />
      <div ref={scroller} style={{ flex: 1, minHeight: 0, ...PAGE_SCROLL }}>
        <div style={PHONE_BODY}>
          <Sections>
            <span style={{ ...T.display, color: 'var(--fg)' }}>Settings</span>
            <Section title="Interface">
              <InterfaceGroup mode={advanced ? 'advanced' : 'standard'} />
            </Section>
            <PhoneAnnouncementSwitches />
            <PhoneConnection advanced={advanced} updates={updates} killSwitch={killSwitch} probe={probe} mode={mode} proxy={proxy} />
            <Section title="About">
              <AboutPhone />
            </Section>
          </Sections>
        </div>
      </div>
      <MobileNav active="settings" floating />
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

// The General tab: its rows (K14), then 24 under them the providers' notification switches (K30).
const GeneralTab = ({ advanced = false }) => (
  <Sections>
    <GeneralRows advanced={advanced} />
    <AnnouncementSwitches />
  </Sections>
);

Object.assign(XP.screens, {
  NS8: () => (
    <SettingsWindow tab="general" drawer={<LanguageDrawer />}>
      <SettingsPage><GeneralTab /></SettingsPage>
    </SettingsWindow>
  ),
  NP18: () => (
    <SettingsWindow advanced tab="general" drawer={<LanguageDrawer />}>
      <SettingsPage><GeneralTab advanced /></SettingsPage>
    </SettingsWindow>
  ),
  NM27: () => <MobileSettings sheet={<LanguageSheet />} />,
  NS9: () => (
    <SettingsWindow tab="general" drawer={<ModeDrawer />}>
      <SettingsPage><GeneralTab /></SettingsPage>
    </SettingsWindow>
  ),
  NP24: () => (
    <SettingsWindow advanced tab="general" drawer={<ModeDrawer selected="advanced" />}>
      <SettingsPage><GeneralTab advanced /></SettingsPage>
    </SettingsWindow>
  ),
  NP30: () => (
    <SettingsWindow advanced tab="general" drawer={<BalancerStrategyDrawer engine="xray" />}>
      <SettingsPage><GeneralTab advanced /></SettingsPage>
    </SettingsWindow>
  ),
  NM34: () => <MobileSettings sheet={<ModeSheet />} />,
  NM35: () => <MobileSettings dialog={<MimicDialog />} />,
  NS1: () => (
    <SettingsWindow tab="general">
      <SettingsPage>
        <GeneralTab />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS2: () => (
    <SettingsWindow tab="routing">
      <SettingsPage>
        <StandardRouting />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS3: () => (
    <SettingsWindow tab="routing" drawer={<AddRuleWizard />}>
      <SettingsPage>
        <StandardRouting />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS4: () => (
    <SettingsWindow tab="routing" drawer={<AddRuleWizard step="country" picked="Russia" />}>
      <SettingsPage>
        <StandardRouting />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS5: () => (
    <SettingsWindow tab="routing" drawer={<AddRuleWizard step="site" value="sberbank.ru" state="filled" />}>
      <SettingsPage>
        <StandardRouting />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS6: () => (
    <SettingsWindow tab="routing">
      <SettingsPage scrolled={0}>
        <StandardRouting />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS7: () => (
    <SettingsWindow tab="about">
      <AboutPage />
    </SettingsWindow>
  ),

  NP1: () => (
    <SettingsWindow advanced tab="general">
      <SettingsPage>
        <GeneralTab advanced />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP2: () => (
    <SettingsWindow advanced tab="connection">
      <SettingsPage>
        <ConnectionTab advanced />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP15: () => (
    <SettingsWindow advanced tab="connection" drawer={<UpdatesDrawer route="proxy" />}>
      <SettingsPage>
        <ConnectionTab advanced updates="proxy" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP16: () => (
    <SettingsWindow advanced tab="connection" drawer={<UpdatesDrawer route="server" />}>
      <SettingsPage>
        <ConnectionTab advanced updates="server" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP17: () => (
    <SettingsWindow advanced tab="connection" drawer={<UpdatesDrawer route="server" picker />}>
      <SettingsPage>
        <ConnectionTab advanced updates="server" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP19: () => (
    <SettingsWindow advanced tab="connection">
      <SettingsPage>
        <ConnectionTab advanced fingerprint={{ value: 'chrome', state: 'open' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP27: () => (
    <SettingsWindow advanced tab="connection" drawer={<ProbeAddressDrawer />}>
      <SettingsPage>
        <ConnectionTab advanced />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP28: () => (
    <SettingsWindow advanced tab="connection" drawer={<ProbeAddressDrawer custom={PROBE_SAMPLES.own} />}>
      <SettingsPage>
        <ConnectionTab advanced probe={PROBE_SAMPLES.own} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP29: () => (
    <SettingsWindow advanced tab="connection" drawer={<ProbeAddressDrawer custom={PROBE_SAMPLES.unreadable} error />}>
      <SettingsPage>
        <ConnectionTab advanced />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP3: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab selected="glitch-vpn-rules" rows={PROVIDER_RULES} />
    </SettingsWindow>
  ),
  NP8: () => (
    <SettingsWindow advanced tab="routing" drawer={<GeoFilesDrawer />}>
      <AdvancedRoutingTab rows={NP3_RULES} picked={3} />
    </SettingsWindow>
  ),
  NP33: () => (
    <SettingsWindow advanced tab="routing" drawer={<AppliesToDrawer group={groupById('work')} />}>
      <AdvancedRoutingTab selected="work" rows={WORK_RULES} />
    </SettingsWindow>
  ),
  NP34: () => (
    <SettingsWindow advanced tab="routing" drawer={<DnsDrawer group={groupById('glitch-vpn-rules')} />}>
      <AdvancedRoutingTab selected="glitch-vpn-rules" rows={PROVIDER_RULES} />
    </SettingsWindow>
  ),
  NP4: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab view="text" />
    </SettingsWindow>
  ),
  NP5: () => (
    <SettingsWindow advanced tab="routing" drawer={<SplitTunnelingDrawer />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP25: () => (
    <SettingsWindow advanced tab="routing" drawer={<SplitTunnelingDrawer apps={[]} search="curl.exe" offer="curl.exe" />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP26: () => (
    <SettingsWindow advanced tab="routing" drawer={<SplitTunnelingDrawer source="running" apps={DRAWER_RUNNING} />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP6: () => (
    <SettingsWindow advanced tab="routing" drawer={<DnsDrawer group={groupById('mine')} />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP9: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab selected="work" rows={WORK_RULES} menu={{ Delete: 'hover' }} />
    </SettingsWindow>
  ),
  NP10: () => (
    <SettingsWindow advanced tab="routing" dialog={<DeleteGroupDialog desktop />}>
      <AdvancedRoutingTab selected="work" rows={WORK_RULES} />
    </SettingsWindow>
  ),
  NP11: () => (
    <SettingsWindow advanced tab="routing" drawer={<NewGroup name="Glitch routes" nameState="filled" source="copy" from="glitch-vpn-rules" />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP12: () => (
    <SettingsWindow advanced tab="routing" drawer={<ServerPreviewContainer />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP13: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab selected="glitch-vpn-rules" rows={PROVIDER_RULES} profile={{ pending: true, omitted: 3 }} />
    </SettingsWindow>
  ),
  NP14: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab selected="glitch-vpn-rules" rows={PROVIDER_RULES} profile={{ omitted: 3 }} />
    </SettingsWindow>
  ),
  NP20: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab rows={NAMED_RULES} scrolled={0} />
    </SettingsWindow>
  ),
  NP21: () => (
    <SettingsWindow advanced tab="routing" drawer={<RouteTargetDrawer picked="Glitch VPN" />}>
      <AdvancedRoutingTab rows={NAMED_RULES} scrolled={0} />
    </SettingsWindow>
  ),
  NP22: () => (
    <SettingsWindow advanced tab="routing" drawer={<RouteTargetDrawer provider="Glitch VPN" picked="Amsterdam 1 Amsterdam 2" />}>
      <AdvancedRoutingTab rows={NAMED_RULES} scrolled={0} />
    </SettingsWindow>
  ),
  NP23: () => (
    <SettingsWindow advanced tab="routing" drawer={<RouteTargetDrawer tab="chain" />}>
      <AdvancedRoutingTab rows={NAMED_RULES} scrolled={0} />
    </SettingsWindow>
  ),
  NP31: () => (
    <SettingsWindow advanced tab="routing" drawer={<RuleDrawer />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP32: () => (
    <SettingsWindow advanced tab="routing" drawer={<RuleDrawer edit type="domain" value="youtube.com" outcome="proxy" />}>
      <AdvancedRoutingTab />
    </SettingsWindow>
  ),
  NP7: () => (
    <SettingsWindow advanced tab="about">
      <AboutPage />
    </SettingsWindow>
  ),

  NM1: () => <MobileSettings />,
  NM2: () => <MobileSettings section="Connection" />,

  // Open-source licences (K20): the list in the drawer over About, and one licence's text in its place with ←;
  // on the phone the sheet over the settings' end, the list scrolled into the Flutter packages, then the text.
  NS10: () => (
    <SettingsWindow tab="about" drawer={<LicencesDrawer />}>
      <AboutPage />
    </SettingsWindow>
  ),
  NS11: () => (
    <SettingsWindow tab="about" drawer={<LicencesDrawer open="Mihomo" />}>
      <AboutPage />
    </SettingsWindow>
  ),
  NM44: () => <MobileSettings {...ABOUT_CUT} sheet={<LicencesSheet />} />,
  NM45: () => <MobileSettings {...ABOUT_CUT} sheet={<LicencesSheet scrolledTo="flutter" />} />,
  NM46: () => <MobileSettings {...ABOUT_CUT} sheet={<LicencesSheet open="Mihomo" />} />,
  NM33: () => <MobileSettings section="Connection" advanced killSwitch />,
  NM3: () => <PhoneRouting />,
  NM4: () => <PhoneRouting sheet={<AddRuleWizard container="sheet" />} />,
  NM5: () => <PhoneRouting sheet={<AddRuleWizard container="sheet" step="app" apps={SHEET_APPS} />} />,
  NM6: () => <PhoneRouting scrolled={24} />,
  NM7: () => <PhoneAdvanced scrolled view="text" />,
  NM8: () => <PhoneAdvanced rules={MOBILE_RULES_SELECTED} />,
  NM9: () => <PhoneAdvanced selected="glitch-vpn-rules" rules={PHONE_PROVIDER_RULES} />,
  NM10: () => <PhoneAdvanced sheet={<DnsSheet group={groupById('mine')} />} />,
  NM41: () => <PhoneAdvanced selected="work" rules={WORK_RULES} sheet={<AppliesToSheet group={groupById('work')} />} />,
  NM42: () => <PhoneAdvanced selected="glitch-vpn-rules" rules={PHONE_PROVIDER_RULES} sheet={<DnsSheet group={groupById('glitch-vpn-rules')} />} />,
  NM43: () => <PhoneAdvanced sheet={<GeoFilesSheet />} />,
  NM11: () => <PhoneAdvanced selected="work" rules={WORK_RULES} menu={{}} />,
  NM12: () => <PhoneAdvanced selected="work" rules={WORK_RULES} dialog={<DeleteGroupDialog />} />,
  NM13: () => <PhoneAdvanced sheet={<NewGroup container="sheet" />} />,
  NM15: () => <PhoneAdvanced selected="glitch-vpn-rules" rules={PHONE_PROVIDER_RULES} profile={{ pending: true, omitted: 3 }} />,
  NM16: () => <PhoneAdvanced selected="glitch-vpn-rules" rules={PHONE_PROVIDER_RULES} profile={{ omitted: 3 }} />,
  NM14: () => <PhoneAdvanced scrolled={PREVIEW_CUT} view="text" sheet={<ServerPreviewContainer container="sheet" />} />,
  NM23: () => <PhoneAdvanced />,
  NM24: () => <PhoneAdvanced sheet={<RuleSheet />} />,
  NM25: () => <PhoneAdvanced sheet={<RuleSheet type="geosite" value="category-ru" outcome="direct" />} />,
  NM26: () => <PhoneAdvanced sheet={<RuleSheet edit type="domain" value="youtube.com" outcome="proxy" />} />,
  NM29: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} />,
  NM30: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} sheet={<RuleSheet type="domain" value="twitch.tv" outcome="route" target={ROUTE_TARGETS.server} />} />,
  NM31: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} sheet={<RouteTargetSheet picked="Glitch VPN" />} />,
  NM32: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} sheet={<RouteTargetSheet tab="chain" />} />,
  NM36: () => <MobileSettings section="Connection" advanced sheet={<EngineSheet />} />,
  NM40: () => <MobileSettings section="Connection" advanced killSwitch sheet={<BalancerStrategySheet engine="mihomo" />} />,
  NM37: () => <MobileSettings {...FINGERPRINT_CUT} advanced killSwitch sheet={<ProbeAddressSheet />} />,
  NM38: () => <MobileSettings {...FINGERPRINT_CUT} advanced killSwitch probe={PROBE_SAMPLES.own} sheet={<ProbeAddressSheet custom={PROBE_SAMPLES.own} />} />,
  NM39: () => <MobileSettings {...FINGERPRINT_CUT} advanced killSwitch sheet={<ProbeAddressSheet custom={PROBE_SAMPLES.unreadable} error />} />,
  NM28: () => <MobileSettings {...FINGERPRINT_CUT} advanced sheet={<FingerprintSheet value="chrome" />} />,
  NM17: () => <MobileSettings {...UPDATES_CUT} advanced sheet={<UpdatesSheet />} />,
  NM18: () => <MobileSettings {...UPDATES_CUT} advanced updates="proxy" sheet={<UpdatesSheet route="proxy" />} />,
  NM19: () => <MobileSettings {...UPDATES_CUT} advanced updates="server" sheet={<UpdatesSheet route="server" />} />,
  NM20: () => <MobileSettings {...UPDATES_CUT} advanced updates="server" sheet={<UpdatesSheet route="server" picker />} />,
  NM21: () => <MobileSettings {...UPDATES_CUT} advanced updates="server" toast={<Toast tone="warning" title={UPDATES_RESET.provider} width={MOBILE_TOAST_WIDTH} />} />,
  NM22: () => <MobileSettings {...UPDATES_CUT} advanced toast={<Toast tone="warning" title={UPDATES_RESET.own} width={MOBILE_TOAST_WIDTH} />} />,

  // The connection mode (K15, B-0030): simple's Connection tab holds it alone; advanced keeps its connection rows
  // under it; the phone's CONNECTION starts with it. In a proxy mode the Proxy row opens the proxy's panel: the F12
  // drawer on the desktop, the F6 sheet on the phone.
  NS12: () => (
    <SettingsWindow tab="connection">
      <SettingsPage>
        <ConnectionTab mode="proxy" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS13: () => (
    <SettingsWindow tab="connection" drawer={<ProxyDrawer platform="windows" simple copied="login" />}>
      <SettingsPage>
        <ConnectionTab mode="proxy" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP35: () => (
    <SettingsWindow advanced tab="connection" drawer={<ProxyDrawer platform="windows" listen="wifi" />}>
      <SettingsPage>
        <ConnectionTab advanced mode="system" proxy={{ listen: 'wifi' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  // The Wi-Fi hotspot's switch (K15, K37, B-0486, Windows): the mode block's last row. On — the rail gains the
  // hotspot's screen; where Windows offers no hotspot the toggler is locked off with the reason.
  NS14: () => (
    <SettingsWindow tab="connection" hotspot>
      <SettingsPage>
        <ConnectionTab hotspot={{ on: true, state: 'hover' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS15: () => (
    <SettingsWindow tab="connection">
      <SettingsPage>
        <ConnectionTab hotspot={{ unavailable: 'noAdapter' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP36: () => (
    <SettingsWindow advanced tab="connection">
      <SettingsPage>
        <ConnectionTab advanced hotspot={{ unavailable: 'policy' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NM47: () => <MobileSettings section="Connection" mode="proxy" />,
  NM49: () => <MobileSettings section="Connection" mode="proxy" sheet={<ProxySheet simple copied="password" />} />,
  NM48: () => <MobileSettings section="Connection" mode="proxy" sheet={<ProxySheet simple />} dialog={<AuthOffDialog />} />,
  NM50: () => <MobileSettings section="Connection" mode="proxy" proxy={{ blocked: true }} killSwitch />,
});

// The diagnostics flow (screens/D-desktop-diagnostics.jsx, screens/D-phone-diagnostics.jsx) opens its wizard over
// these.
Object.assign(window, { SettingsWindow, SettingsPage, AboutPage, MobileSettings, ABOUT_CUT });
