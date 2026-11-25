// Cross-platform app — K21, the phone's Routing screen: the link rows, the CONNECTION page, and Advanced
// routing with its groups, rule rows, bar and input.

// ── K21: the phone's Routing screen ──

// Settings main opens Routing as its own screen, and the Info screen opens Logs and the Routing Inspector
// (K23, K24): F19 rows with the icon, the label and › — one block per place.
const NAV_SETTINGS = {
  routing: { icon: 'route', label: 'Routing' },
  logs: { icon: 'clarify', label: 'Logs' },
  inspector: { icon: 'category_search', label: 'Routing Inspector' },
};

function NavRow({ id, state, value }) {
  const s = NAV_SETTINGS[id];
  return <SettingsGroupRow icon={s.icon} label={s.label} value={value} trail="link" state={state} />;
}

// ids: the rows of one block — routing under CONNECTION, logs and inspector on the Info screen. `values`: a
// row's second line by id — the Routing Inspector's while a recording runs (K24).
function NavGroup({ ids, hover = null, values = {} }) {
  return (
    <SettingsGroup>
      {ids.map((id) => (
        <NavRow key={id} id={id} value={values[id]} state={id === hover ? 'hover' : undefined} />
      ))}
    </SettingsGroup>
  );
}

// The phone's CONNECTION: the connection mode's block (K15; `mode` and `proxy`, ConnectionModeGroup's), 24 under it
// its settings' group, then 24 under that the block of Routing — the section's link, which opens a screen of its own;
// a group's DNS is part of Routing. The other props are ConnectionGroup's (K15).
function PhoneConnection({ advanced, values, updates, killSwitch, probe, mode = 'vpn', proxy = {} }) {
  return (
    <Sections>
      <Section title="Connection" gap={24}>
        <ConnectionModeGroup mode={mode} {...proxy} />
        <ConnectionGroup advanced={advanced} values={values} updates={updates} killSwitch={killSwitch} probe={probe} />
      </Section>
      <NavGroup ids={['routing']} />
    </Sections>
  );
}

const MOBILE_RULE_TYPE = 72;

// A rule on the phone's table: 40 tall, padding 4 12, radius 12, surface2, gap 8 — the type as the parsed-type
// tag in a 72 column, the value in code-s fg, the outbound in its accent at the end. A tap opens the rule's
// edit sheet (RuleSheet); a long press selects. The value is never cut: it wraps at its tokens' edges and the
// row grows by 16 lines, the rest staying on the first line. While rules are selected every row leads with
// the F3 checkbox and a checked row is SELECTED_ROW with no ring; at rest there are no checkboxes.
// `message`: the danger ring and the reason under the row in body-s danger, from the value's column, written
// to that column's budget and never cut. `unsupported`: the reason the rule is left out (RULE_LEFT_OUT) — the
// row's content at 0.4 and the reason under it in body-s muted-fg.
// A named outcome (route, its `target`) is written by RuleOutcome, at most 128 wide, a name cut with an
// ellipsis; a chain's hops stand one per 16 line.
const MOBILE_RULE_TARGET = 128;

function PhoneRuleRow({ type, value, outcome, target, message, unsupported = null, checked = false, selecting = false }) {
  const firstLine = { marginTop: 8, flexShrink: 0 };
  const dim = unsupported ? 0.4 : 1;
  const row = (
    <div
      style={{
        minHeight: 40,
        boxSizing: 'border-box',
        padding: '4px 12px',
        borderRadius: 12,
        display: 'flex',
        alignItems: 'flex-start',
        gap: 8,
        minWidth: 0,
        background: checked ? SELECTED_ROW : 'var(--surface2)',
        boxShadow: message ? ring('var(--danger)') : 'none',
      }}
    >
      {selecting && <Checkbox on={checked} style={firstLine} />}
      <span style={{ width: MOBILE_RULE_TYPE, flexShrink: 0, display: 'flex', marginTop: 4, opacity: dim }}>
        <KindChip kind={type} onSelected={checked} />
      </span>
      <RuleValue type={type} value={value} style={{ flex: 1, marginTop: 8, marginBottom: 8, opacity: dim }} />
      {outcome === 'route' ? (
        <span style={{ maxWidth: MOBILE_RULE_TARGET, minWidth: 0, display: 'flex', marginBottom: 8, ...firstLine }}>
          <RuleOutcome outcome={outcome} target={target} dim={dim} />
        </span>
      ) : (
        <span style={{ ...T.codeS, color: OUTBOUND[outcome].accent, whiteSpace: 'nowrap', opacity: dim, ...firstLine }}>{outcome}</span>
      )}
    </div>
  );
  const note = message || unsupported;
  if (!note) return row;
  const lead = 12 + (selecting ? 24 + 8 : 0) + MOBILE_RULE_TYPE + 8;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      {row}
      <span style={{ ...(message ? SET_DANGER : SET_DESCRIPTION), minHeight: 16, paddingLeft: lead }}>{note}</span>
    </div>
  );
}

// Above the phone's rows: at rest the F1 secondary «Add rule» across the column and under it the filter
// chips; with a selection, the count and «Cancel» (F1 secondary compact) on one line and under it the four
// actions, wrapping at the column's edge, gap 8. Cancel, or unchecking the last row, leaves selection.
function PhoneRulesBar({ filter = 'all', selected = 0 }) {
  if (selected > 0) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
          <span style={{ ...SET_LABEL, flex: 1, whiteSpace: 'nowrap' }}>{`${selected} selected`}</span>
          <BtnSecondary label="Cancel" size="compact" />
        </div>
        <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: 8, minWidth: 0 }}>
          {SELECTION_ACTIONS.map((a) => (
            <Chip key={a.label} label={a.label} tone={a.tone} />
          ))}
        </div>
      </div>
    );
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <BtnSecondary label="Add rule" icon="add" block />
      <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: 8, minWidth: 0 }}>
        {RULE_FILTERS.map((f) => <Chip key={f.id} label={f.label} count={f.count} selected={f.id === filter} />)}
      </div>
    </div>
  );
}

// The types a rule takes on the phone: the desktop's prefixes without `process`, which Android does not
// offer (`app` covers it), with `ip/cidr` and `app`.
const PHONE_RULE_TYPES = ['domain', 'full', 'keyword', 'regexp', 'geosite', 'geoip', 'ip/cidr', 'app'];
const RULE_VALUE_PLACEHOLDER = { domain: 'example.com', full: 'www.example.com', keyword: 'example', regexp: '^ads\\.', geosite: 'category-ads-all', geoip: 'cn', 'ip/cidr': '10.0.0.0/8', app: 'org.telegram.messenger', process: 'steam.exe' };

// One labelled field of the rule's form: the label in row-title, 8 under it the control.
function RuleFormField({ label, children }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <span style={SET_LABEL}>{label}</span>
      {children}
    </div>
  );
}

// The rule's form, the F6 sheet's body: Type (RuleTypeChoices: wrapping F1 secondaries 40, the chosen one
// green), Value (the F2 field in code with its message line, never cut) and Action (the rule-out-selector
// at 32; an app rule has no Block and no server), 24 apart. With «server» picked (`outcome` route) the rule's target (RouteTarget, 40) stands 8 under the
// selector across the column, `target` its choice: a tap replaces the sheet's content with the picker. `types` the
// offered Types: the phone's, or the desktop's (RuleDrawer).
function RuleForm({ type = 'domain', types = PHONE_RULE_TYPES, value = '', outcome = 'proxy', target = null, valueState, message }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <RuleFormField label="Type">
        <RuleTypeChoices selected={type} types={types} />
      </RuleFormField>
      <RuleFormField label="Value">
        <Field type="config" state={valueState || (message ? 'error' : value ? 'filled' : 'focused')} value={value} message={message} placeholder={RULE_VALUE_PLACEHOLDER[type]} />
      </RuleFormField>
      <RuleFormField label="Action">
        <div style={{ display: 'flex' }}>
          <OutboundSelector options={outcomesFor(type)} selected={outcome} height={32} />
        </div>
        {outcome === 'route' && <RouteTarget target={target} />}
      </RuleFormField>
    </div>
  );
}

// «Add rule» and a tap on a rule open this F6 sheet, without ×. Add: the F1 secondary «Add» across the footer,
// disabled until the value is there. Edit (`edit`): «Delete» (F1 danger) and «Save», side by side; Delete
// removes the rule with an undo toast and no dialog, as the table's Delete does.
function RuleSheet({ edit = false, ...rule }) {
  const valid = Boolean(rule.value) && !rule.message && (rule.outcome !== 'route' || Boolean(rule.target));
  const footer = edit ? (
    <>
      <BtnDanger label="Delete" style={{ flex: 1 }} />
      <BtnSecondary label="Save" state={valid ? 'calm' : 'disabled'} style={{ flex: 1 }} />
    </>
  ) : (
    <BtnSecondary label="Add" state={valid ? 'calm' : 'disabled'} block />
  );
  return (
    <Sheet title={edit ? 'Edit rule' : 'Add rule'} close={false} footer={footer}>
      <RuleForm {...rule} />
    </Sheet>
  );
}

const MOBILE_RULES = [
  { type: 'app', value: 'Telegram', outcome: 'proxy' },
  { type: 'geosite', value: 'category-ru', outcome: 'direct' },
  INVALID_RULE,
  { type: 'domain', value: 'youtube.com', outcome: 'proxy' },
  LONG_RULE,
];

// Two rules picked by a long press: every row shows its checkbox and the bar turns to the actions.
const MOBILE_RULES_SELECTED = [{ ...MOBILE_RULES[0], checked: true }, MOBILE_RULES[1], MOBILE_RULES[2], { ...MOBILE_RULES[3], checked: true }];

// The selected group's section on the phone: its header with ⋮ (`menu` opens it) — for a provider's group
// the reset line and its profile's state (`profile`), for a group of the user's own with no server group
// left the line that it applies nowhere — then one F19 block: Applies to, Split tunneling, Geo files and DNS,
// each with its value as the second line and › 12, and each opening a sheet (AppliesToSheet,
// Split tunneling's sheet, GeoFilesSheet, DnsSheet).
function PhoneGroupSection({ group, menu = null, profile }) {
  return (
    <section data-section={groupName(group)} style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <RoutingGroupHeader group={group} menu={menu} profile={profile} />
      <SettingsGroup>
        <AppliesToRow group={group} phone />
        <SplitTunnelingLink phone />
        <GeoFilesRow phone />
        <DnsSectionRow group={group} phone />
      </SettingsGroup>
    </section>
  );
}

// Advanced Routing on the phone's Routing screen, the desktop's columns stacked: the settings that belong
// to no group (Catch All, FakeIp) as one F19 block; the groups in their order with New group, the order note
// and the preview action; then the selected group's section (PhoneGroupSection), and its rules under
// «RULES» with «Table | Text» on the overline's line. Table: «Add rule» and the filter chips, or the
// selection bar, then the rows; adding and editing go through RuleSheet. Text: the editor. A long press
// selects.
function PhoneRoutingAdvanced({ view = 'table', rules = MOBILE_RULES, filter = 'all', groups = ROUTING_GROUPS, selected = 'mine', menu = null, profile }) {
  const picked = rules.filter((r) => r.checked).length;
  return (
    <Sections>
      <UngroupedSettings phone />
      <OrderedGroupsList groups={groups} selected={selected} phone />
      <PhoneGroupSection group={groupById(selected)} menu={menu} profile={profile} />
      <Section title="Rules" trailing={<ViewToggle view={view} />}>
        {view === 'text' ? (
          <RulesTextEditor />
        ) : (
          <>
            <PhoneRulesBar filter={filter} selected={picked} />
            {rules.map((r, i) => (
              <PhoneRuleRow key={i} {...r} selecting={picked > 0} />
            ))}
          </>
        )}
      </Section>
    </Sections>
  );
}

const phoneStage = (child) => <Stage width={PHONE_COLUMN + 32} padding={16}>{child}</Stage>;

XP.specs.K21 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="шапка экрана — статус-бар iOS, ← и заголовок">
        <Stage width={390}>
          <ScreenHeader title="Routing" />
        </Stage>
      </Specimen>
      <Specimen caption="CONNECTION · группа настроек, через 24 блок Routing › — переход на свой экран; под курсором">
        {phoneStage(
          <Sections>
            <Section title="Connection">
              <ConnectionGroup />
            </Section>
            <NavGroup ids={['routing']} hover="routing" />
          </Sections>,
        )}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="экран Routing · Advanced — My rules: настройки вне групп, группы, шапка группы, Table: Add rule, фильтры, строки">
        {phoneStage(<PhoneRoutingAdvanced />)}
      </Specimen>
      <Specimen caption="группа провайдера glitch-vpn-rules — строка о сбросе, Applies to заблокирован, DNS со значением; Text">
        {phoneStage(<PhoneRoutingAdvanced selected="glitch-vpn-rules" view="text" />)}
      </Specimen>
      <Specimen caption="своя группа Work — ⋮ открыт; Table · долгое нажатие — выбраны две строки: счётчик и Cancel, действия, чекбоксы">
        {phoneStage(<PhoneRoutingAdvanced selected="work" menu={{}} rules={MOBILE_RULES_SELECTED} />)}
      </Specimen>
      <Specimen caption="своя группа · строки со значениями / набор пуст — «Applies to no servers»">
        {phoneStage(
          <Sections>
            <PhoneGroupSection group={groupById('work')} />
            <PhoneGroupSection group={EMPTIED_GROUP} />
          </Sections>,
        )}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="rule · телефон — в покое / выбрана / при выборе снята / invalid / не применяется на Android / длинное значение переносится">
        {phoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <PhoneRuleRow type="app" value="Telegram" outcome="proxy" />
            <PhoneRuleRow type="domain" value="youtube.com" outcome="proxy" checked selecting />
            <PhoneRuleRow type="geosite" value="category-ru" outcome="direct" selecting />
            <PhoneRuleRow {...INVALID_RULE} />
            <PhoneRuleRow type="process" value="telegram.exe" outcome="proxy" unsupported={RULE_LEFT_OUT.android} />
            <PhoneRuleRow {...LONG_RULE} />
          </div>,
        )}
      </Specimen>
      <Specimen caption="шторка Add rule — пусто / заполнено; Edit rule — Delete и Save; выбранный Type — зелёный выбранного контрола, первым в строке и не срезан">
        <div style={{ display: 'flex', gap: 16 }}>
          {[<RuleSheet />, <RuleSheet type="geosite" value="category-ru" outcome="direct" />, <RuleSheet edit type="domain" value="youtube.com" outcome="proxy" />].map((sheet, i) => (
            <Stage key={i} width={390} padding={0} style={{ position: 'relative', height: 560, overflow: 'hidden' }}>{sheet}</Stage>
          ))}
        </div>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="rule · исход — сервер / группа / цепочка / цели нет / AmneziaWG; имя режется в 128">
        {phoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {NAMED_RULES.slice(0, 3).map((r, i) => <PhoneRuleRow key={i} {...r} />)}
            <PhoneRuleRow {...NAMED_RULES[4]} />
            <PhoneRuleRow {...NAMED_RULES[5]} />
            <PhoneRuleRow {...NAMED_RULES[0]} unsupported={RULE_LEFT_OUT.awg} />
          </div>,
        )}
      </Specimen>
      <Specimen caption="шторка Add rule · server, цель не выбрана — Add неактивна / Edit rule с группой; Route to — серверы провайдера с ←, его Auto — группа">
        <div style={{ display: 'flex', gap: 16 }}>
          {[<RuleSheet type="domain" value="twitch.tv" outcome="route" />, <RuleSheet edit type="geosite" value="openai" outcome="route" target={ROUTE_TARGETS.group} />, <RouteTargetSheet provider="Glitch VPN" picked="Auto" />].map((sheet, i) => (
            <Stage key={i} width={390} padding={0} style={{ position: 'relative', height: 560, overflow: 'hidden' }}>{sheet}</Stage>
          ))}
        </div>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Экраны',
          items: [
            'В CONNECTION главной настроек HWID, IPv6 и UDP — одна группа F19, под ней через 24 второй блок: строка-переход Routing (иконка 16, подпись, › 12 muted-fg у правого отступа, hover surface2), открывает свой экран. Экрана DNS нет: DNS — часть Routing (в Standard — секция DNS SERVER, в Advanced — секция DNS группы, K19).',
            'Экран: статус-бар iOS, шапка 56 surface — icon-btn F1 arrow_back_ios и заголовок в роли title; тело прокручивается с отступами 16; нижняя навигация остаётся, активны настройки.',
            'Mode в INTERFACE задаёт глубину экрана: Standard — те же секции, что на desktop (K16, последней DNS SERVER из K19), Advanced — ниже.',
          ],
        },
        {
          t: 'Advanced',
          items: [
            'Колонки desktop одна под другой: настройки вне групп — блок F19: Catch All 48, Enable FakeIp 56; все группы по порядку (ручка, номер, где применяется, тоглер; долгое нажатие перетаскивает), под ними F1 secondary «New group» во всю ширину (шторка F6), строка «The first group that applies wins» и через 24 пунктирное действие «See what applies to a server» (шторка F6 просмотра, K16) — все строки черновики.',
            'Секция выбранной группы: шапка — имя в роли title и ⋮ (F18: своя группа — Rename, Export, Delete; по умолчанию и провайдера — Export), у группы провайдера под шапкой строка body-s muted «Changes are reset when the subscription updates» и через 8 состояние профиля (K16: «Routing profile not applied» и Apply, «3 entries left out»); у своей группы с опустевшим набором — «Applies to no servers» body-s warning-fg; затем один блок F19: Applies to (vpn_lock), Split tunneling ›, Geo files › и DNS › — все открывают шторки F6 (K17, K19); затем секция RULES с «Table | Text» на строке overline.',
            'Applies to (K16, B-0398): у группы провайдера — строка 48 с заблокированным полем 32 справа («Glitch VPN servers» и lock 12). У своей группы — строка 56: подпись, второй строкой отмеченные группы серверов («All servers», через запятую или «No servers») и ›; нажатие поднимает шторку F6 «Applies to» без ×: строки выбора K16 48 через 8 — «All servers», «Selected servers» и под подписью выбранного «Selected servers» группы серверов строками с чекбоксом F3 — My own servers, затем каждый провайдер. Строки — черновики.',
            'Table: под overline F1 secondary «Add rule» во всю ширину, под ним через 12 чипы фильтров (All, Errors, Unsupported со счётчиками); строки через 8; строки ввода нет. Долгое нажатие на любое правило включает выбор: это правило отмечено, у всех строк чекбоксы, вместо Add rule и фильтров — «2 selected» и F1 secondary compact «Cancel» одной строкой, под ней Direct, Proxy, Block, Delete с переносом по краю колонки; Cancel или снятая последняя отметка выходят из выбора, чекбоксы прячутся. Text — тот же редактор, что на desktop.',
            'Добавление и правка — шторка F6 без ×: «Add rule» открывает пустую «Add rule», нажатие на правило — «Edit rule» с его значениями. Форма через 24: Type — кнопки F1 secondary 40 с одним выбором, перенос строк, промежутки 8; выбранный тип — зелёный выбранного контрола, как у выбранного чипа фильтра (PICKED: заливка accent-bg-green, кольцо 1px и подпись accent-green; кольцо внутреннее — край шторки ничего не срезает), остальные — F1 secondary как есть (domain, full, keyword, regexp, geosite, geoip, ip/cidr, app; process на Android не предлагается), Value — поле F2 в code со строкой сообщения (ошибка разбора — в danger), Action — выход 32 (reject, direct, proxy, server; у app — direct и proxy, у process — без server); с server через 8 под выходом цель 40 во всю колонку — коробка селекта с флагом и именем сервера, «Glitch VPN Auto» группы или серверами цепочки и ›; нажатие заменяет содержимое шторки выбором Route to с ← (K16), Add и Save неактивны, пока цели нет. Футер: Add — F1 secondary во всю ширину, неактивна без значения; в Edit rule — Delete (F1 danger) и Save рядом; Delete удаляет с тостом Undo, без диалога. Строки — ЧЕРНОВИКИ.',
            'Группы остаются своими строками; Split tunneling, Geo files и DNS — строки блока F19 со ›, открывают шторки; правила в RULES — редактор со своим выбором и ошибками, как таблица desktop, а не группа настроек. Delete — диалог F13, New group — шторка F6 без × (K16).',
            'Geo files открывает шторку F6 без ×: две geodat K17 через 24 без своих карточек. Карточек в карточках нет.',
          ],
        },
        {
          t: 'Правило',
          items: [
            'Строка правила: от 40, padding 4 12, радиус 12, surface2, gap 8 — тег типа в колонке 72, значение code-s — у правила app с иконкой приложения 16 на первой строке, через 8 перед ним, — выход code-s в своём accent в конце; ⋮ нет — нажатие открывает Edit rule. Чекбоксов в покое нет; в выборе у всех строк слева чекбокс F3, отмеченные — заливка surface3, на ступень выше surface2, без кольца.',
            'Значение не режется (F2, «Ширина и перенос»): переносится на границе токена, строка растёт строками по 16; тег и выход остаются на первой строке.',
            'Исход с сервером (K16, B-0182) в конце строки, не шире 128, имя цели в fg со знаком: флаг и имя code-s, многоточие по F7; группа — vpn_lock 12 и «Glitch VPN Auto»; цепочка — серверы по одному в строке 16 с номером muted, строка растёт. Цели нет — кольцо danger, warning 12 и имя в danger, под строкой причина body-s danger от колонки значения.',
            'Ошибка — кольцо danger, причина под строкой body-s danger от колонки значения; бюджет — по ширине этой колонки, ошибка не обрезается.',
            'Правило, которое не попадает в подключение (Unsupported), — содержимое строки 0.4, под строкой от колонки значения причина body-s muted: «Not supported on Android» у process-правила провайдера, «Geo file missing» у geo-правила без файла (черновики).',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  NavRow,
  NavGroup,
  PhoneConnection,
  PhoneRuleRow,
  PhoneRulesBar,
  RuleForm,
  RuleSheet,
  MOBILE_RULES_SELECTED,
  PhoneRoutingAdvanced,
});
