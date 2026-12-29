// Area: settings | NS1–NS31, NS35, NS37–NS39, NP1–NP52, NP58, NP63 · Settings on the desktop, simple (NS) and advanced (NP): the four tabs, their drawers and
// dialogs, Standard's and Advanced's Routing, the connection mode and the proxy, the hotspot's switch, the kill switch, the
// licences and the Telegram group. The window and page are system/settings-pages.jsx.

const APP_RULES = [
  { type: 'process', value: 'telegram.exe', outcome: 'proxy' },
  { type: 'process', value: 'slack.exe', outcome: 'proxy' },
  SAMPLE_RULES[0],
  SAMPLE_RULES[1],
  SAMPLE_RULES[3],
];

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
  // NS16 General with Reduce motion's switch on (K40, B-0579): the Reduce motion row after Interface scale.
  NS16: () => (
    <ReduceMotionOn>
      <SettingsWindow tab="general">
        <SettingsPage>
          <GeneralTab reduceMotion />
        </SettingsPage>
      </SettingsWindow>
    </ReduceMotionOn>
  ),
  // NS17 K43's layout (B-0618), Advanced settings off: its block, then Home style's three thumbnails inline (Button
  // chosen, the pointer over Table) and Connect button's (Glitch Dog), then the app's look with Interface scale's select
  // (B-0628). NS18 List chosen: Connect button's row is not shown. NP37 Advanced settings on, Table chosen: Engine and
  // the balancer strategies under the switch, Power Comet. NS21 a click on Interface scale's select: its list of the
  // four scales open, 1 checked; a pick closes the list and the app takes the scale after it.
  NS17: ({ theme }) => (
    <SettingsWindow tab="general">
      <SettingsPage>
        <GeneralTab rows={<DesktopGeneralStyled theme={theme} hover="table" />} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS21: ({ theme }) => (
    <SettingsWindow tab="general">
      <SettingsPage>
        <GeneralTab rows={<DesktopGeneralStyled theme={theme} scaleState="open" scaleUp />} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS18: ({ theme }) => (
    <SettingsWindow tab="general">
      <SettingsPage>
        <GeneralTab rows={<DesktopGeneralStyled theme={theme} style="list" />} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP37: ({ theme }) => (
    <SettingsWindow advanced tab="general">
      <SettingsPage>
        <GeneralTab rows={<DesktopGeneralStyled theme={theme} mode="advanced" style="table" look="comet" />} />
      </SettingsPage>
    </SettingsWindow>
  ),
  // NS22 Window and startup switches (K49, K51): their block after the app's look, the page scrolled to its last blocks,
  // the pointer over Launch at sign-in.
  NS22: ({ theme }) => (
    <SettingsWindow tab="general">
      <SettingsPage scrolled={0}>
        <GeneralTab rows={<><DesktopGeneralStyled theme={theme} /><WindowSwitches hover="start" /></>} />
      </SettingsPage>
    </SettingsWindow>
  ),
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
  // A rule whose geo file is still coming (K16, #1001). NS37 Ads and trackers just turned on, Russia waiting for the same
  // file; NS38 the file is there: the lines are gone; NS39 it did not come. NP45 and
  // NP46 the same two rules in Advanced, on their way and failed.
  NS37: () => (
    <SettingsWindow tab="routing" connected>
      <SettingsPage>
        <StandardRouting entries={waitingEntries(ADS_FILE.downloading)} adsFile={ADS_FILE.downloading} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS38: () => (
    <SettingsWindow tab="routing" connected>
      <SettingsPage>
        <StandardRouting entries={waitingEntries()} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS39: () => (
    <SettingsWindow tab="routing" connected>
      <SettingsPage>
        <StandardRouting entries={waitingEntries(ADS_FILE.failed)} adsFile={ADS_FILE.failed} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP45: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab rows={waitingRules('downloading')} geoFiles={GEO_FILES_VALUE.downloading} />
    </SettingsWindow>
  ),
  NP46: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab rows={waitingRules('failed')} geoFiles={GEO_FILES_VALUE.missing} />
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
  NP63: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab {...DIRECT_ROUTING} rows={APP_RULES} filters={ruleFilters(APP_RULES)} />
    </SettingsWindow>
  ),
  NP3: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab selected="example-vpn-rules" rows={PROVIDER_RULES} />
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
    <SettingsWindow advanced tab="routing" drawer={<DnsDrawer group={groupById('example-vpn-rules')} />}>
      <AdvancedRoutingTab selected="example-vpn-rules" rows={PROVIDER_RULES} />
    </SettingsWindow>
  ),
  NP58: () => (
    <SettingsWindow advanced tab="routing" drawer={<DnsDrawer group={WORK_DNS} />}>
      <AdvancedRoutingTab selected="work" rows={WORK_RULES} filters={ruleFilters(WORK_RULES)} />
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
    <SettingsWindow advanced tab="routing" drawer={<NewGroup name="Example routes" nameState="filled" source="copy" from="example-vpn-rules" />}>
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
      <AdvancedRoutingTab selected="example-vpn-rules" rows={PROVIDER_RULES} profile={{ pending: true, omitted: 3 }} />
    </SettingsWindow>
  ),
  NP14: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab selected="example-vpn-rules" rows={PROVIDER_RULES} profile={{ omitted: 3 }} />
    </SettingsWindow>
  ),
  NP20: () => (
    <SettingsWindow advanced tab="routing">
      <AdvancedRoutingTab rows={NAMED_RULES} scrolled={0} />
    </SettingsWindow>
  ),
  NP21: () => (
    <SettingsWindow advanced tab="routing" drawer={<RouteTargetDrawer picked="Example VPN" />}>
      <AdvancedRoutingTab rows={NAMED_RULES} scrolled={0} />
    </SettingsWindow>
  ),
  NP22: () => (
    <SettingsWindow advanced tab="routing" drawer={<RouteTargetDrawer provider="Example VPN" picked="Amsterdam 1 Amsterdam 2" />}>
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

  // The Telegram group (K20, B-0687): About's last block holds «Telegram group» ↗ over Open-source licences ›;
  // NS23 simple, NP38 advanced, the same tab.
  NS23: () => (
    <SettingsWindow tab="about">
      <AboutPage />
    </SettingsWindow>
  ),
  NP38: () => (
    <SettingsWindow advanced tab="about">
      <AboutPage />
    </SettingsWindow>
  ),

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

  // The connection mode (K15, B-0030): simple's Connection tab holds it alone; advanced keeps its connection rows
  // under it; the phone's CONNECTION starts with it. In a proxy mode the Proxy row opens the proxy's panel: the F12
  // drawer on the desktop, the F6 sheet on the phone. In System proxy the panel is the port alone (NP35). The kill
  // switch off has no row, and simple's mode row carries its line (#34).
  NS12: () => (
    <SettingsWindow tab="connection">
      <SettingsPage>
        <ConnectionTab mode="proxy" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS13: () => (
    <SettingsWindow tab="connection" drawer={<ProxyDrawer copied="login" />}>
      <SettingsPage>
        <ConnectionTab mode="proxy" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS35: () => (
    <SettingsWindow tab="connection">
      <SettingsPage>
        <ConnectionTab mode="system" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP44: () => (
    <SettingsWindow advanced tab="connection">
      <SettingsPage>
        <ConnectionTab advanced mode="system" />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP35: () => (
    <SettingsWindow advanced tab="connection" drawer={<ProxyDrawer mode="system" />}>
      <SettingsPage>
        <ConnectionTab advanced mode="system" />
      </SettingsPage>
    </SettingsWindow>
  ),
  // The kill switch on in a proxy mode (#34): it lets out the VPN service alone, and the mode's row says so.
  NS30: () => (
    <SettingsWindow tab="connection">
      <SettingsPage>
        <ConnectionTab mode="proxy" killSwitch={{ on: true }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP43: () => (
    <SettingsWindow advanced tab="connection">
      <SettingsPage>
        <ConnectionTab advanced mode="system" killSwitch={{ on: true }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  // The port another app holds (#34), said on its row in the panel.
  NS31: () => (
    <SettingsWindow tab="connection" drawer={<ProxyDrawer portError={PROXY.portInUse} />}>
      <SettingsPage>
        <ConnectionTab mode="proxy" />
      </SettingsPage>
    </SettingsWindow>
  ),

  // The password left out what it cannot hold (K15, #828): «P@ssw0rd!» was typed.
  NS36: () => (
    <SettingsWindow tab="connection" drawer={<ProxyDrawer leftOut="password" />}>
      <SettingsPage>
        <ConnectionTab mode="proxy" />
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

  // The kill switch on Windows (K15, B-0186): in simple the connection block with it alone, under the mode's;
  // in advanced the connection block's first row. Turning it on asks once; it applies at once, connected or not.
  NS24: () => (
    <SettingsWindow tab="connection">
      <SettingsPage>
        <ConnectionTab killSwitch={{ state: 'hover' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS25: () => (
    <SettingsWindow tab="connection" dialog={<KillSwitchOnDialog />}>
      <SettingsPage>
        <ConnectionTab killSwitch={{}} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP39: () => (
    <SettingsWindow advanced tab="connection">
      <SettingsPage>
        <ConnectionTab advanced killSwitch={{ on: true }} />
      </SettingsPage>
    </SettingsWindow>
  ),
});

// Launch at sign-in turned off while the kill switch is on (K15, the person's q157 and q166; B-0186): the toast over
// General, then where its Show leads — Connection with the focus on the switch's row, its ring, simple and advanced.
const WithLaunchToast = ({ children }) => (
  <div style={FILL}>
    {children}
    <div style={DESKTOP_TOAST_BOX}>
      <Toast {...KILL_SWITCH_TOASTS.launch} />
    </div>
  </div>
);

Object.assign(XP.screens, {
  NS26: ({ theme }) => (
    <WithLaunchToast>
      <SettingsWindow tab="general">
        <SettingsPage scrolled={0}>
          <GeneralTab rows={<><DesktopGeneralStyled theme={theme} /><WindowSwitches start={false} hover="start" /></>} />
        </SettingsPage>
      </SettingsWindow>
    </WithLaunchToast>
  ),
  NS27: () => (
    <SettingsWindow tab="connection">
      <SettingsPage>
        <ConnectionTab killSwitch={{ on: true, state: 'focus' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NP40: ({ theme }) => (
    <WithLaunchToast>
      <SettingsWindow advanced tab="general">
        <SettingsPage scrolled={0}>
          <GeneralTab rows={<><DesktopGeneralStyled theme={theme} mode="advanced" style="table" look="comet" /><WindowSwitches start={false} hover="start" /></>} />
        </SettingsPage>
      </SettingsWindow>
    </WithLaunchToast>
  ),
  NP41: () => (
    <SettingsWindow advanced tab="connection">
      <SettingsPage>
        <ConnectionTab advanced killSwitch={{ on: true, state: 'focus' }} />
      </SettingsPage>
    </SettingsWindow>
  ),
});

// The HWID (K15, #1179): NP47 at rest, the pointer on copy; NP48 just copied; NP49 the change asks; NP50 just changed; NP51
// switching off asks; NP52 not shared.
const HwidDesktop = ({ dialog, ...hwid }) => (
  <SettingsWindow advanced tab="connection" dialog={dialog}>
    <SettingsPage>
      <ConnectionTab advanced killSwitch={{}} hwid={hwid} />
    </SettingsPage>
  </SettingsWindow>
);

Object.assign(XP.screens, {
  NP47: () => <HwidDesktop copy="hover" />,
  NP48: () => <HwidDesktop done="copied" />,
  NP49: () => <HwidDesktop dialog={<HwidChangeDialog desktop />} />,
  NP50: () => <HwidDesktop done="changed" value={HWID_SAMPLE.next} />,
  NP51: () => <HwidDesktop dialog={<HwidOffDialog desktop />} />,
  NP52: () => <HwidDesktop shared={false} />,
});

// The keep (K15, approved 2026-12-10 B-0701): Turn on in NS25 turns the block on at once and the same dialog becomes the second
// step, counting 15 s down over Connection with the switch on (NS28); with no answer the service puts the block back,
// the row reads off and the F8 warning toast says so (NS29, NP42).
const WithKillSwitchToast = ({ toast, children }) => (
  <div style={FILL}>
    {children}
    <div style={DESKTOP_TOAST_BOX}>
      <Toast {...toast} />
    </div>
  </div>
);

Object.assign(XP.screens, {
  NS28: () => (
    <SettingsWindow tab="connection" dialog={<KillSwitchKeepDialog />}>
      <SettingsPage>
        <ConnectionTab killSwitch={{ on: true }} />
      </SettingsPage>
    </SettingsWindow>
  ),
  NS29: () => (
    <WithKillSwitchToast toast={KILL_SWITCH_TOASTS.notKept}>
      <SettingsWindow tab="connection">
        <SettingsPage>
          <ConnectionTab killSwitch={{}} />
        </SettingsPage>
      </SettingsWindow>
    </WithKillSwitchToast>
  ),
  NP42: () => (
    <WithKillSwitchToast toast={KILL_SWITCH_TOASTS.notKept}>
      <SettingsWindow advanced tab="connection">
        <SettingsPage>
          <ConnectionTab advanced killSwitch={{}} />
        </SettingsPage>
      </SettingsWindow>
    </WithKillSwitchToast>
  ),
});
