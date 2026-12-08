// Area: settings | K16 · Routing: the card's specimens, drawn with the parts in the K16-routing-*.jsx beside it — the outcomes,
// Standard, the Add rule wizard, Advanced's groups, the preview of what applies, the rules table and its text
// view. Its rules: K16-routing.rules.md.

XP.specs.K16 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Standard · desktop simple — колонка 640: тулбар, BYPASS VPN, BLOCK, PROVIDER RULES, ссылка">
        {desktopStageFor(STAGE_SIMPLE, <StandardRouting />, 24)}
      </Specimen>
      <Specimen caption="Standard · телефон 358 — Selected only, свой список THROUGH VPN; пустой Block">
        {stageFor(PHONE_COLUMN + 32, <StandardRouting form="phone" mode="direct" entries={[{ kind: 'site', value: 'chatgpt.com' }, { kind: 'app', value: 'Instagram' }]} block={[]} ads={false} openProvider={null} more={0} />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="строки записей · телефон, одна группа F19 · сайт, приложение, страна с флагом и кодом, IP; статусы">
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
      <Specimen caption="тулбар · «Add rule» и сегменты не помещаются в строку (simple с открытой панелью, колонка 370) — сегменты уходят под кнопку, влево">
        {stageFor(370 + 32, <RoutingToolbar />)}
      </Specimen>
      <Specimen caption="Priority · подпись и сегменты не помещаются в строку — сегменты уходят под подпись, влево">
        {stageFor(260 + 32, (
          <SettingsGroup>
            <PriorityRow />
          </SettingsGroup>
        ))}
      </Specimen>
      <Specimen caption="телефон · пустой список · пресет выключен · провайдер раскрыт / свёрнут · Priority">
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
      <Specimen caption="Add rule · шаг 1 — тип, дровер desktop: строки 40 без зазора">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <StepSegments step={1} />
            <WizardTypeStep />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="шаг 2 · Site — sberbank.ru прочитан / ошибка / уже в Through VPN · IP address — пусто">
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
      <Specimen caption="шаг 2 · Country — поиск, регион устройства первым, Russia выбрана">
        {stageFor(PHONE_COLUMN + 24, <WizardCountryStep picked="Russia" countries={COUNTRIES.slice(0, 6)} />, 12)}
      </Specimen>
      <Specimen caption="действие и кнопка — Bypass VPN по умолчанию / Through VPN / App: Block недоступен, Add 2">
        {stageFor(PHONE_COLUMN + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <WizardFooter />
            <WizardFooter mode="direct" action="block" />
            <WizardFooter type="app" count={2} />
            <WizardFooter type="site" valid={false} />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="тост F8 desktop — при подключении после правки / после ×">
        {desktopStageFor(TOAST_MAX_WIDTH.desktop + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <ReconnectToast />
            <UndoToast />
          </div>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Advanced · колонка групп 256 — Catch All и FakeIp, разделитель, группы одним списком (второй строкой — где применяется), New group, строка о порядке, внизу пунктирное «See what applies to a server»">
        {desktopStageFor(ORDERED_GROUPS_COLUMN + 48, <OrderedGroupsList selected="example-vpn-rules" hover="work" />, 24)}
      </Specimen>
      <Specimen caption="просмотр «What applies» · тело дровера 504 — сервер как на главной, группы в силе, DNS и откуда он, правила по исходу со счётом и группой — Block, Direct, Route to с целью, Proxy, Everything else">
        {desktopStageFor(SET_DRAWER_BODY + 24, <ServerPreview />, 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Advanced · шапка выбранной группы провайдера 752 — имя и ⋮, строка о сбросе при обновлении подписки, Applies to — заблокированное поле «Example VPN servers», строки Split tunneling, Geo files и DNS">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <AdvancedGroupHead group={groupById('example-vpn-rules')} />
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="группа провайдера · профиль по http не применён — статус warning-fg и Apply; под ними счёт оставленных записей / только счёт">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RoutingGroupHeader group={groupById('example-vpn-rules')} profile={{ pending: true, omitted: 3 }} />
            <RoutingGroupHeader group={groupById('example-vpn-rules')} profile={{ omitted: 3 }} />
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="своя группа пользователя — ⋮ открыт: Rename, Export, Delete; у группы по умолчанию и у группы провайдера — только Export; Applies to свёрнут — значением отмеченные группы серверов">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12, paddingBottom: 72 }}>
            <AdvancedGroupHead group={groupById('work')} menu={{ Delete: 'hover' }} />
          </div>
        ), 24)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="своя группа · строка Applies to со значением — отмеченные группы серверов / All servers / провайдер группы удалён, набор пуст — в шапке «Applies to no servers», значение «No servers»">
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
      <Specimen caption="Applies to · тело дровера 504 — Selected servers, отмечены My own servers и Example VPN servers / All servers">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <AppliesToChoice group={groupById('work')} />
            <AppliesToChoice group={groupById('mine')} />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="New group · тело дровера 504 — имя, источник: пусто / копия правил группы провайдера / по ссылке; Create неактивна без имени">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <NewGroupForm />
            <NewGroupForm name="Example routes" source="copy" from="example-vpn-rules" nameState="filled" />
            <NewGroupForm name="Work" source="link" link="https://example.com/rules/work.json" nameState="filled" />
            <NewGroupFooter valid />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="Delete · F13 — заголовок называет группу, тело — что её правила уходят с ней">
        <div style={{ position: 'relative', width: 448, height: 280 }}>
          <DeleteGroupDialog desktop />
        </div>
      </Specimen>
    </div>
    <Specimen caption="Advanced · секция Rules, таблица — фильтры, строка под курсором, ошибка, правило не применяется (нет geo-файла), кнопка Add rule">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesCard rows={[SAMPLE_RULES[0], { ...SAMPLE_RULES[1], state: 'hover' }, INVALID_RULE, { type: 'geoip', value: 'cn', outcome: 'direct', unsupported: RULE_LEFT_OUT.geoFile }, LONG_RULE]} />
      ), 24)}
    </Specimen>
    <Specimen caption="Type · выбранный тип — зелёный выбранного контрола (PICKED, как выбранный чип фильтра): domain в начале строки, geosite в середине, process в конце; остальные — F1 secondary">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <RuleTypeChoices selected="domain" />
          <RuleTypeChoices selected="geosite" />
          <RuleTypeChoices selected="process" />
        </div>
      ), 24)}
    </Specimen>
    <Specimen caption="выбрано 3 — панель действий вместо Add rule и фильтров; Text">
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
    <Specimen caption="outbound selector · правило — с server / process — без server / Catch All и app / 32 рядом с полем">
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
    <Specimen caption="outbound selector · фокус клавиатуры — кольцо F1 снаружи сегмента, поверх соседей: на выбранном direct, на выбранном proxy, на block рядом с выбранным direct; 32 рядом с полем">
      {desktopStageFor(280, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <OutboundSelector selected="direct" focus="direct" />
          <OutboundSelector selected="proxy" focus="proxy" />
          <OutboundSelector selected="direct" focus="reject" />
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="direct" focus="direct" height={32} />
        </div>
      ))}
    </Specimen>
    <Specimen caption="исход — сервер, группа провайдера (его Auto), цепочка; правило провайдера proxy:Amsterdam; цели нет — блок и причина; AmneziaWG — не применяется; цепочка, которую движок не несёт — «Chain not supported by Xray-Core»">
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
      <Specimen caption="форма дровера Add rule · пусто / server, цель не выбрана — Add неактивна / группа / цепочка / process без server (тело дровера 504; рамка дровера — NP31, NP32)">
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
    <Specimen caption="Text — правила с сервером в Text не попадают">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesTextEditor lines={TEXT_RULES.filter((line) => !line.startsWith('prxy'))} errors={{}} state="calm" named={3} />
      ), 24)}
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Route to · тело дровера 504 — Server: провайдеры без Auto across providers; серверы провайдера: его Auto — группа">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RouteTargetBody picked="Example VPN" />
            <RouteTargetBody provider="Example VPN" picked="Auto" />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="Chain · пусто (второй сервер не выбран, × недоступен, Done неактивна) / три сервера — предел, Add server нет">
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
