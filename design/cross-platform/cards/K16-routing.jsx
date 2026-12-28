// Area: settings | K16 · Routing: the card's specimens, drawn with the parts in the K16-routing-*.jsx beside it — the outcomes,
// Standard, the Add rule wizard, Advanced's groups, the preview of what applies, the rules table and its text
// view. Its rules: K16-routing.rules.md.

XP.specs.K16 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Standard · desktop simple — column 640: toolbar, BYPASS VPN, BLOCK, PROVIDER RULES, link">
        {desktopStageFor(STAGE_SIMPLE, <StandardRouting />, 24)}
      </Specimen>
      <Specimen caption="Standard · phone 358 — Selected only, one's own THROUGH VPN list; an empty Block">
        {stageFor(PHONE_COLUMN + 32, <StandardRouting form="phone" mode="direct" entries={[{ kind: 'site', value: 'chatgpt.com' }, { kind: 'app', value: 'Instagram' }]} block={[]} ads={false} openProvider={null} more={0} />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="record rows · phone, one F19 group · site, app, country with a flag and a code, IP; statuses">
        {stageFor(PHONE_COLUMN + 32, (
          <EntryRows
            entries={[
              { kind: 'site', value: 'sberbank.ru' },
              { kind: 'app', value: 'Telegram' },
              { kind: 'country', value: 'Turkey', flag: 'tr' },
              { kind: 'ip', value: '10.0.0.0/8' },
              { kind: 'country', value: 'Russia', code: 'RU', status: 'downloading' },
              { kind: 'country', value: 'Iran', code: 'IR', status: 'ipOnly' },
              { kind: 'country', value: 'China', code: 'CN', status: 'unsupported', reason: RULE_LEFT_OUT.geoFile },
              { kind: 'site', value: 'youtube.com', status: 'overrides' },
            ]}
          />
        ))}
      </Specimen>
      <Specimen caption="a rule and its geo file · phone, desktop — started / coming / not there / did not come">
        {[stageFor, desktopStageFor].map((stage, i) => (
          <React.Fragment key={i}>
            {stage(PHONE_COLUMN + 32, (
              <SettingsGroup>
                <PresetRow status="downloading" total={null} />
                <PresetRow {...ADS_FILE.downloading} />
                <PresetRow status="missing" />
                <PresetRow {...ADS_FILE.failed} refresh={i ? 'hover' : undefined} />
                <EntryRow kind="country" value="Turkey" flag="tr" {...ADS_FILE.failed} />
              </SettingsGroup>
            ))}
          </React.Fragment>
        ))}
      </Specimen>
      <Specimen caption="toolbar · «Add rule» and the segments overflow (simple, panel open, column 370) — they drop under the button, left">
        {stageFor(370 + 32, <RoutingToolbar />)}
      </Specimen>
      <Specimen caption="Priority · label and segments overflow the row — segments drop under the label, left">
        {stageFor(260 + 32, (
          <SettingsGroup>
            <PriorityRow />
          </SettingsGroup>
        ))}
      </Specimen>
      <Specimen caption="phone · an empty list · the preset off · a provider open / collapsed · Priority">
        {stageFor(PHONE_COLUMN + 32, (
          <Sections>
            <Section title={LIST_TITLE.proxy}>
              <EntryRows entries={[]} />
            </Section>
            <Section title="Block">
              <BlockRows ads={false} block={[]} />
            </Section>
            <Section title="Provider rules">
              <ProviderRuleGroup {...STANDARD_PROVIDERS[0]} open />
              <ProviderRuleGroup {...STANDARD_PROVIDERS[1]} />
              <SettingsGroup>
                <PriorityRow />
              </SettingsGroup>
            </Section>
          </Sections>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Add rule · step 1 — type, desktop drawer: rows of 40, no gap">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <StepSegments step={1} />
            <WizardTypeStep />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="step 2 · Site — sberbank.ru read / an error / already in Through VPN · IP address — empty">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <StepSegments step={2} />
            <WizardTextStep type="site" value="sberbank.ru" state="filled" />
            <WizardTextStep type="site" value="sberbank" state="error" message="Not a domain" />
            <WizardTextStep type="site" value="youtube.com" state="warning" message={movesHere('proxy')} />
            <WizardTextStep type="ip" />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="step 2 · Country — search, device region first, Russia chosen">
        {stageFor(PHONE_COLUMN + 24, <WizardCountryStep picked="Russia" countries={COUNTRIES.slice(0, 6)} />, 12)}
      </Specimen>
      <Specimen caption="action and button — Bypass VPN by default / Through VPN / App: Block off, Add 2">
        {stageFor(PHONE_COLUMN + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <WizardFooter />
            <WizardFooter mode="direct" action="block" />
            <WizardFooter type="app" count={2} />
            <WizardFooter type="site" valid={false} />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="F8 toast, desktop — after ×">
        {desktopStageFor(TOAST_MAX_WIDTH.desktop + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <UndoToast />
          </div>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Advanced · groups column 256 — Catch All, FakeIp, a separator, groups in one list (where it applies, line 2), New group, the order line, a dashed «See what applies to a server»">
        {desktopStageFor(ORDERED_GROUPS_COLUMN + 48, <OrderedGroupsList selected="example-vpn-rules" hover="work" />, 24)}
      </Specimen>
      <Specimen caption="«What applies» · drawer body 504 — the server as on Home, groups in force, DNS and its source, rules by outcome with the count and group — Block, Direct, Route to, Proxy, Everything else">
        {desktopStageFor(SET_DRAWER_BODY + 24, <ServerPreview />, 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Advanced · provider group header 752 — name and ⋮, the reset line on a subscription update, Applies to locked «Example VPN servers», Split tunneling, Geo files, DNS">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <AdvancedGroupHead group={groupById('example-vpn-rules')} />
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="provider group · http profile not applied — warning-fg and Apply; under it the count left out / the count alone">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RoutingGroupHeader group={groupById('example-vpn-rules')} profile={{ pending: true, omitted: 3 }} />
            <RoutingGroupHeader group={groupById('example-vpn-rules')} profile={{ omitted: 3 }} />
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="a group of the person's own — ⋮ open: Rename, Export, Delete; the default group and a provider's group — Export only; Applies to collapsed — the marked server groups as the value">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12, paddingBottom: 72 }}>
            <AdvancedGroupHead group={groupById('work')} menu={{ Delete: 'hover' }} />
          </div>
        ), 24)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="one's own group · Applies to with its value — marked groups / All servers / the provider deleted, set empty — «Applies to no servers», value «No servers»">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <RoutingGroupHeader group={groupById('work')} />
              <AppliesToRow group={groupById('work')} state="hover" />
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <RoutingGroupHeader group={groupById('mine')} />
              <AppliesToRow group={groupById('mine')} />
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <RoutingGroupHeader group={EMPTIED_GROUP} />
              <AppliesToRow group={EMPTIED_GROUP} />
            </div>
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="Applies to · the drawer body 504 — Selected servers, My own servers and Example VPN servers marked / All servers">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <AppliesToChoice group={groupById('work')} />
            <AppliesToChoice group={groupById('mine')} />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="New group · body 504 — name, source: empty / copy of a provider group's rules / a link; Create off, no name">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <NewGroupForm />
            <NewGroupForm name="Example routes" source="copy" from="example-vpn-rules" nameState="filled" />
            <NewGroupForm name="Work" source="link" link="https://example.com/rules/work.json" nameState="filled" />
            <NewGroupFooter valid />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="Import from file · what Create will keep, addresses and omissions in place">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <NewGroupForm name={FILE_PROFILE.name} source="file" file={FILE_PROFILE} nameState="filled" />
            <NewGroupFooter valid />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="Export · F13 before saving a partial group, F8 alone when no file can be saved">
        <div style={{ position: 'relative', width: 448, height: 280 }}>
          <ExportGroupDialog desktop count={4} />
        </div>
        {desktopStageFor(TOAST_MAX_WIDTH.desktop + 32, <Toast title={EXPORT_OMISSIONS} />, 16)}
      </Specimen>
      <Specimen caption="Delete · F13 — the title names the group, the body says its rules go with it">
        <div style={{ position: 'relative', width: 448, height: 280 }}>
          <DeleteGroupDialog desktop />
        </div>
      </Specimen>
    </div>
    <Specimen caption="Advanced · Rules, the table — filters, a row under the pointer, an error, a rule that does not apply (no geo file), Add rule">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesCard rows={[SAMPLE_RULES[0], { ...SAMPLE_RULES[1], state: 'hover' }, INVALID_RULE, { type: 'geoip', value: 'cn', outcome: 'direct', unsupported: RULE_LEFT_OUT.geoFile }, LONG_RULE]} />
      ), 24)}
    </Specimen>
    <Specimen caption="Type · chosen type is the green of a chosen control (PICKED, as a chosen filter chip): domain first, geosite mid-row, process last; the rest F1 secondary">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <RuleTypeChoices selected="domain" />
          <RuleTypeChoices selected="geosite" />
          <RuleTypeChoices selected="process" />
        </div>
      ), 24)}
    </Specimen>
    <Specimen caption="3 selected — actions replace Add rule and filters; Text">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <RulesToolbar selected={3} />
            <RulesTable rows={NP3_RULES.slice(0, 2)} />
          </div>
          <RulesCard view="text" />
        </div>
      ), 24)}
    </Specimen>
    <Specimen caption="outbound selector · rule — server / process — no server / Catch All and app / 32 by the field">
      {stageFor(280, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="reject" />
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="route" />
          <OutboundSelector selected="proxy" />
          <OutboundSelector options={APP_OUTBOUNDS} selected="proxy" />
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="direct" height={32} />
          <div style={{ display: 'flex', gap: 8 }}>
            {RULE_OUTBOUNDS.map((o) => <OutboundChip key={o} outcome={o} />)}
          </div>
        </div>
      ))}
    </Specimen>
    <Specimen caption="outbound selector · keyboard focus — an F1 ring outside the segment, over its neighbours: selected direct, selected proxy, block beside selected direct; 32 by the field">
      {desktopStageFor(280, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <OutboundSelector selected="direct" focus="direct" />
          <OutboundSelector selected="proxy" focus="proxy" />
          <OutboundSelector selected="direct" focus="reject" />
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="direct" focus="direct" height={32} />
        </div>
      ))}
    </Specimen>
    <OutboundFormSpecimens />
    <Specimen caption="outcome — a server, a provider's group (its Auto), a chain; provider rule proxy:Amsterdam; no target — block and reason; AmneziaWG does not apply; a chain the engine cannot carry — «Chain not supported by Xray-Core»">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesTable
          rows={[
            ...NAMED_RULES.slice(0, 3),
            { type: 'domain', value: 'sberbank.ru', outcome: 'route', target: { kind: 'server', hops: [{ flag: 'nl', name: 'Amsterdam' }] } },
            NAMED_RULES[4],
            NAMED_RULES[5],
            { ...NAMED_RULES[0], unsupported: RULE_LEFT_OUT.awg },
            { type: 'domain', value: 'bank.example.com', outcome: 'route', target: ROUTE_TARGETS.chain, unsupported: RULE_LEFT_OUT.chain },
          ]}
        />
      ), 24)}
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Add rule drawer · empty / server, no target — Add inactive / a group / a chain / process, no server (drawer body 504; frame NP31, NP32)">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RuleForm types={DESKTOP_RULE_TYPES} />
            <RuleForm types={DESKTOP_RULE_TYPES} value="twitch.tv" outcome="route" />
            <RuleForm types={DESKTOP_RULE_TYPES} type="geosite" value="openai" outcome="route" target={ROUTE_TARGETS.group} />
            <RuleForm types={DESKTOP_RULE_TYPES} value="bank.example.com" outcome="route" target={ROUTE_TARGETS.chain} />
            <RuleForm types={DESKTOP_RULE_TYPES} type="process" value="steam.exe" outcome="reject" />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <Specimen caption="Text — rules with a server do not appear in Text">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesTextEditor lines={TEXT_RULES.filter((line) => !line.startsWith('prxy'))} errors={{}} state="calm" named={3} />
      ), 24)}
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Route to · drawer body 504 — Server: providers, no Auto across providers; a provider's servers, its Auto a group">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RouteTargetBody picked="Example VPN" />
            <RouteTargetBody provider="Example VPN" picked="Auto" />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="Chain · empty (no second server, × off, Done inactive) / three servers — the limit, no Add server">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RouteTargetBody tab="chain" hops={[ROUTE_TARGETS.chain.hops[0], null]} />
            <BtnSecondary label="Done" block state="disabled" />
            <ChainEditor hops={[...ROUTE_TARGETS.chain.hops, { flag: 'fi', name: 'Ragadas Helsinki 4', provider: 'Example VPN', ping: 720 }]} />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K16-routing.rules.md')} />
  </Spec>
);
