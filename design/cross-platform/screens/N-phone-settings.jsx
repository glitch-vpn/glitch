// Area: settings | NM1–NM46, NM48–NM82 · Settings on the phone: Settings main and its sheets, the Routing screen in Standard and Advanced,
// a rule's sheet, the connection mode and the proxy, the licences, the Telegram group. The page and the pushed screen are
// system/settings-pages.jsx.

Object.assign(XP.screens, {
  NM27: () => <MobileSettings sheet={<LanguageSheet />} />,
  NM34: () => <MobileSettings sheet={<ModeSheet />} />,
  NM35: () => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled />} dialog={<MimicDialog />} />,
  NM1: () => <MobileSettings />,
  NM69: () => <MobileSettings advanced />,
  // NM51 Reduce motion's switch on (K40, B-0579): INTERFACE's Reduce motion row after Interface scale.
  NM51: () => <ReduceMotionOn><MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled reduceMotion />} /></ReduceMotionOn>,
  NM2: () => <MobileSettings section="Connection" />,
  // NM52 K43's layout (B-0618): Interface with Home style's value row
  // (Button) and Connect button's (Glitch Dog, the default). NM53 List chosen: Play is the Connect, so Connect button's
  // row is not shown. NM54 a tap on Home style: its thumbnails in the F6 sheet without ×; NM55 Connect button's.
  // App theme, Interface scale and Mimic to app are value rows there too (B-0628), the theme the frame is drawn in.
  NM52: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} />} />,
  NM53: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled style="list" theme={theme} />} />,
  NM54: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} />} sheet={<HomeStyleSheet />} />,
  NM55: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} />} sheet={<ConnectButtonSheet />} />,
  // B-0628: a tap on App theme, Interface scale or Mimic to app opens its control in the F6 sheet without ×, over K43's
  // layout scrolled to the Interface section. NM56 App theme: the four themes, the one the frame is drawn in marked.
  // NM57 Interface scale: the four scales, 1 in force. NM58 after a pick of 1.25: the sheet has closed and the app,
  // under the system's status bar, is at 1.25. NM59 Mimic to app: its line and the three tiles, Glitch in use.
  // NM60 a tap on Fast Weather: K14's dialog over the sheet, the ring still on Glitch.
  NM56: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} />} sheet={<ThemeSheet selected={theme} />} />,
  NM57: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} />} sheet={<ScaleSheet />} />,
  NM58: ({ theme }) => (
    <AtInterfaceScale scale={1.25}>
      <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} scale="1.25" />} />
    </AtInterfaceScale>
  ),
  NM59: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} />} sheet={<MimicSheet />} />,
  NM60: ({ theme }) => <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled theme={theme} />} sheet={<MimicSheet />} dialog={<MimicDialog />} />,

  // Open-source licences (K20): the list in the drawer over About, and one licence's text in its place with ←;
  // on the phone the sheet over the settings' end, the list scrolled into the Flutter packages, then the text.
  NM44: () => <MobileSettings {...ABOUT_CUT} sheet={<LicencesSheet />} />,
  NM45: () => <MobileSettings {...ABOUT_CUT} sheet={<LicencesSheet scrolledTo="flutter" />} />,
  NM46: () => <MobileSettings {...ABOUT_CUT} sheet={<LicencesSheet open="Mihomo" />} />,
  // NM61 the Telegram group (K20, B-0687): ABOUT's last block, «Telegram group» ↗ over Open-source licences ›;
  // the page scrolled to ABOUT's overline, so the block clears the bottom navigation.
  NM61: () => <MobileSettings section="About" />,
  NM33: () => <MobileSettings section="Connection" advanced killSwitch />,
  NM3: () => <PhoneRouting />,
  // A rule whose geo file is still coming (K16, #1001): NM70 on its way, Russia waiting for the same file; NM71 there; NM72 it did not come. NM73 and NM74 two geosite rules in Advanced, on their way and failed.
  NM70: () => <PhoneRouting entries={waitingEntries(ADS_FILE.downloading)} adsFile={ADS_FILE.downloading} />,
  NM71: () => <PhoneRouting entries={waitingEntries()} />,
  NM72: () => <PhoneRouting entries={waitingEntries(ADS_FILE.failed)} adsFile={ADS_FILE.failed} />,
  NM73: () => <PhoneAdvanced rules={waitingRules('downloading')} geoFiles={GEO_FILES_VALUE.downloading} />,
  NM74: () => <PhoneAdvanced rules={waitingRules('failed')} geoFiles={GEO_FILES_VALUE.missing} />,
  NM4: () => <PhoneRouting sheet={<AddRuleWizard container="sheet" />} />,
  NM5: () => <PhoneRouting sheet={<AddRuleWizard container="sheet" step="app" apps={SHEET_APPS} />} />,
  NM6: () => <PhoneRouting scrolled={24} />,
  NM7: () => <PhoneAdvanced scrolled view="text" />,
  NM8: () => <PhoneAdvanced rules={MOBILE_RULES_SELECTED} />,
  NM9: () => <PhoneAdvanced selected="example-vpn-rules" rules={PHONE_PROVIDER_RULES} />,
  NM10: () => <PhoneAdvanced sheet={<DnsSheet group={groupById('mine')} />} />,
  NM41: () => <PhoneAdvanced selected="work" rules={WORK_RULES} sheet={<AppliesToSheet group={groupById('work')} />} />,
  NM42: () => <PhoneAdvanced selected="example-vpn-rules" rules={PHONE_PROVIDER_RULES} sheet={<DnsSheet group={groupById('example-vpn-rules')} />} />,
  NM43: () => <PhoneAdvanced sheet={<GeoFilesSheet />} />,
  NM11: () => <PhoneAdvanced selected="work" rules={WORK_RULES} menu={{}} />,
  NM12: () => <PhoneAdvanced selected="work" rules={WORK_RULES} dialog={<DeleteGroupDialog />} />,
  NM13: () => <PhoneAdvanced sheet={<NewGroup container="sheet" />} />,
  NM15: () => <PhoneAdvanced selected="example-vpn-rules" rules={PHONE_PROVIDER_RULES} profile={{ pending: true, omitted: 3 }} />,
  NM16: () => <PhoneAdvanced selected="example-vpn-rules" rules={PHONE_PROVIDER_RULES} profile={{ omitted: 3 }} />,
  NM14: () => <PhoneAdvanced scrolled={PREVIEW_CUT} view="text" sheet={<ServerPreviewContainer container="sheet" />} />,
  NM23: () => <PhoneAdvanced />,
  NM24: () => <PhoneAdvanced sheet={<RuleSheet />} />,
  NM25: () => <PhoneAdvanced sheet={<RuleSheet type="geosite" value="category-ru" outcome="direct" />} />,
  NM26: () => <PhoneAdvanced sheet={<RuleSheet edit type="domain" value="youtube.com" outcome="proxy" />} />,
  NM29: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} />,
  NM30: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} sheet={<RuleSheet type="domain" value="twitch.tv" outcome="route" target={ROUTE_TARGETS.server} />} />,
  NM31: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} sheet={<RouteTargetSheet picked="Example VPN" />} />,
  NM32: () => <PhoneAdvanced rules={PHONE_NAMED_RULES} sheet={<RouteTargetSheet tab="chain" />} />,
  NM36: () => <MobileSettings section="Connection" advanced sheet={<EngineSheet />} />,
  NM40: () => <MobileSettings section="Connection" advanced killSwitch sheet={<BalancerStrategySheet engine="mihomo" />} />,
  NM37: () => <MobileSettings {...CONNECTION_END} advanced killSwitch sheet={<ProbeAddressSheet />} />,
  NM38: () => <MobileSettings {...CONNECTION_END} advanced killSwitch probe={PROBE_SAMPLES.own} sheet={<ProbeAddressSheet custom={PROBE_SAMPLES.own} />} />,
  NM39: () => <MobileSettings {...CONNECTION_END} advanced killSwitch sheet={<ProbeAddressSheet custom={PROBE_SAMPLES.unreadable} error />} />,
  NM28: () => <MobileSettings {...CONNECTION_END} advanced sheet={<FingerprintSheet value="chrome" />} />,
  NM17: () => <MobileSettings {...CONNECTION_END} advanced sheet={<UpdatesSheet />} />,
  NM18: () => <MobileSettings {...CONNECTION_END} advanced updates="proxy" sheet={<UpdatesSheet route="proxy" />} />,
  NM19: () => <MobileSettings {...CONNECTION_END} advanced updates="server" sheet={<UpdatesSheet route="server" />} />,
  NM20: () => <MobileSettings {...CONNECTION_END} advanced updates="server" sheet={<UpdatesSheet route="server" picker />} />,
  NM21: () => <MobileSettings {...CONNECTION_END} advanced updates="server" toast={<Toast tone="warning" title={UPDATES_RESET.provider} width={MOBILE_TOAST_WIDTH} />} />,
  NM22: () => <MobileSettings {...CONNECTION_END} advanced toast={<Toast tone="warning" title={UPDATES_RESET.own} width={MOBILE_TOAST_WIDTH} />} />,

  // The connection mode (K15, B-0030): simple's Connection tab holds it alone; advanced keeps its connection rows
  // under it; the phone's CONNECTION starts with it. In a proxy mode the Proxy row opens the proxy's panel: the F12
  // drawer on the desktop, the F6 sheet on the phone. The kill switch's row stands only while Android blocks (NM50, #34).
  NM64: () => <MobileSettings section="Connection" mode="proxy" />,
  NM49: () => <MobileSettings section="Connection" mode="proxy" sheet={<ProxySheet copied="password" />} />,
  NM48: () => <MobileSettings section="Connection" mode="proxy" sheet={<ProxySheet />} dialog={<AuthOffDialog />} />,
  // NM63: the port another app holds, said on its row in the panel (#34).
  NM63: () => <MobileSettings section="Connection" mode="proxy" sheet={<ProxySheet portError={PROXY.portInUse} />} />,
  // NM65: the password left out what it cannot hold (#828).
  NM65: () => <MobileSettings section="Connection" mode="proxy" sheet={<ProxySheet leftOut="password" />} />,
  NM50: () => <MobileSettings section="Connection" mode="proxy" proxy={{ blocked: true }} killSwitch />,
  // NM62: not connected — Android tells the app nothing about lockdown, so the kill switch row has no value (K15, B-0186).
  NM62: () => <MobileSettings section="Connection" killSwitch={null} />,

  // The HWID (K15, #1179), Advanced: NM75 at rest, NM76 the change asks, NM77 just changed, NM78 switching off asks, NM79 not
  // shared, NM80 the other way to lay it out, two rows; NM81 a small phone with a number of 36 and NM82 the change there.
  NM75: () => <MobileSettings section="Connection" advanced />,
  NM76: () => <MobileSettings section="Connection" advanced dialog={<HwidChangeDialog />} />,
  NM77: () => <MobileSettings section="Connection" advanced hwid={{ done: 'changed', value: HWID_SAMPLE.next }} />,
  NM78: () => <MobileSettings section="Connection" advanced dialog={<HwidOffDialog />} />,
  NM79: () => <MobileSettings section="Connection" advanced hwid={{ shared: false }} />,
  NM80: () => <MobileSettings section="Connection" advanced hwid={{ layout: 'two' }} />,
  NM81: () => (
    <SmallPhone>
      <MobileScreen title="Connection" scrolled><SettingsGroup>{hwidRows({ value: HWID_SAMPLE.old })}</SettingsGroup></MobileScreen>
    </SmallPhone>
  ),
  NM82: () => (
    <SmallPhone>
      <MobileScreen title="Connection" dialog={<HwidChangeDialog stacked />}><SettingsGroup>{hwidRows({ value: HWID_SAMPLE.old })}</SettingsGroup></MobileScreen>
    </SmallPhone>
  ),

  // A small phone at text size 2.0 (#909): NM66 the dialog's answers one above the other (F13), NM67 Mimic's tiles as a
  // column (K14), NM68 a geo file's download in two lines (K16).
  NM66: () => (
    <SmallPhone>
      <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled />} sheet={<MimicSheet column maxHeight={SMALL_PHONE_SHEET_MAX} />} dialog={<MimicDialog stacked />} />
    </SmallPhone>
  ),
  NM67: () => (
    <SmallPhone>
      <MobileSettings section="Interface" interfaceGroup={<PhoneInterfaceStyled />} sheet={<MimicSheet column maxHeight={SMALL_PHONE_SHEET_MAX} />} />
    </SmallPhone>
  ),
  NM68: () => (
    <SmallPhone>
      <MobileScreen title="Routing" section={LIST_TITLE.proxy}>
        <StandardRouting form="phone" modeForm="column" entries={[STANDARD_ENTRIES[0], STANDARD_ENTRIES[2], STANDARD_ENTRIES[4]].map((entry) => ({ ...entry, under: true }))} />
      </MobileScreen>
    </SmallPhone>
  ),
});
