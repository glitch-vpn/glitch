// Cross-platform app — K19, DNS: a routing group's DNS section (the servers through and bypassing the VPN,
// Domain Strategy, the default group's own records), and Standard's DNS server section, which is a section
// of Standard's Routing.

// ── K19: DNS ──

const DOMAIN_STRATEGIES = [
  { id: 'asis', label: 'AsIs' },
  { id: 'ifNonMatch', label: 'IpIfNonMatch' },
  { id: 'onDemand', label: 'IpOnDemand' },
];

const DOMAIN_STRATEGY_NOTE = 'Xray-Core only';
const DOMAIN_STRATEGY_WARNING = 'IpIfNonMatch and IpOnDemand can leak DNS';

const DNS_FORMATS = 'IP[:port], https://, quic://, tls://, tcp://';
const ENGINE_TAGS = ['DoT: Mihomo only'];

// The engines' limits on a server field, as tags: 24, padding 0 8, radius 8, surface3, body-s strong-muted.
function EngineTags() {
  return (
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
      {ENGINE_TAGS.map((t) => (
        <span key={t} style={{ height: 24, boxSizing: 'border-box', padding: '0 8px', borderRadius: 8, background: 'var(--surface3)', display: 'inline-flex', alignItems: 'center', ...T.bodyS, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>{t}</span>
      ))}
    </div>
  );
}

const DNS_SERVER_LABEL = { servers: 'DNS through VPN', direct: 'DNS bypassing VPN' };

// dns-server's body: an F2 field in code holding the servers, one per line, each wrapping at its tokens'
// edges and never cut; 4 under it the formats in body-s muted-fg, which is the field's message line — on
// error the danger message takes its place; then the engine tags, 8 under.
function DnsServerFields({ value, error }) {
  const state = error ? 'error' : 'default';
  return (
    <>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        <Field type="config" state={state} value={value} placeholder="1.1.1.1" messageLine={false} />
        <span style={error ? SET_DANGER : SET_DESCRIPTION}>{error || DNS_FORMATS}</span>
      </div>
      <EngineTags />
    </>
  );
}

// A server that does not read (a draft string).
const DNS_SERVER_ERROR = { value: 'https//dns.google/dns-query', message: 'Not a DNS server address' };

const SAMPLE_RECORDS = [
  { domain: 'example.com', addresses: ['168.0.1.23'] },
  { domain: 'internal.work', addresses: ['168.0.1.11', '168.0.1.12'] },
];

// A record that does not read: its address (a draft string).
const RECORD_ERROR = { domain: 'printer.home', addresses: ['192.168.1.300'], state: 'error', message: 'Not an IP address' };

// dns-hosts: the label, then the records, each a domain and its addresses; JSON comes and goes only
// through the group's Export and an import into a new group. Only the default group holds records.
const HOSTS_LABEL = 'Custom DNS records';

// One record: the domain in an F2 field in code, the icon-btn that removes the record on its first line
// (RemovableField); 4 under it the addresses in a second F2 field, one per line, ending where the domain's
// does. Both wrap at their tokens' edges and keep their message lines; an error rings its field and takes
// its line. Desktop: delete_forever, always. `phone`: both fields take the whole column (334); only the
// list's Edit mode (`editing`) shows ×, a dense ghost icon-btn with a 12 glyph in its 32 slot, both fields
// narrowing to 294 while it lasts.
function DnsRecordRow({ domain, addresses, state = 'default', message, phone = false, editing = false }) {
  const remove = !phone ? 'delete_forever' : editing ? 'close' : null;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <RemovableField remove={remove}>
        <Field type="config" value={domain} placeholder="Domain" />
      </RemovableField>
      <Field type="config" state={state} value={addresses.join('\n')} message={message} placeholder="IP address" style={{ width: 'auto', marginRight: remove ? 'calc(var(--icon-btn) + 8px)' : 0 }} />
    </div>
  );
}

// The records 8 apart, a 1 px border line between two, and the F1 link «Add record» with its icon.
// `phone` draws the phone's rows, `editing` its Edit mode.
function DnsRecords({ records = SAMPLE_RECORDS, phone = false, editing = false }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      {records.map((r, i) => (
        <React.Fragment key={r.domain}>
          {i > 0 && <div style={{ height: 1, background: 'var(--border)', flexShrink: 0 }} />}
          <DnsRecordRow {...r} phone={phone} editing={editing} />
        </React.Fragment>
      ))}
      <BtnLink label="Add record" icon="add" style={{ alignSelf: 'flex-start' }} />
    </div>
  );
}

// The records as a labelled setting of the panel: on the phone the label line carries the list's Edit
// (ListEditButton), `editing` its Edit mode.
function DnsRecordsField({ records = SAMPLE_RECORDS, phone = false, editing = false }) {
  return (
    <DnsPanelField label={HOSTS_LABEL} control={phone ? <ListEditButton editing={editing} /> : null}>
      <DnsRecords records={records} phone={phone} editing={editing} />
    </DnsPanelField>
  );
}

// A record removed in the Edit mode: the row is gone at once, the toast offers Undo (a draft string).
const RECORD_REMOVED = 'Record removed';

const DNS_SECTION = { icon: 'dns', title: 'DNS' };

// What a group's DNS section holds: every group's DNS is edited — a provider's, like its rules, until the
// subscription next updates (K16, the line under the group's header); only the default group has records.
const dnsOf = (group) => ({ dns: group.dns || {}, records: group.own === 'default' });

// What the DNS row holds: the servers through the VPN as the group sets them, one line.
const dnsValue = (group) => (dnsOf(group).dns.servers || '').split('\n').join(', ');

// The group's DNS: a row of the group's list beside Split tunneling and Geo files, the servers in force as
// its value before › 12 on the desktop and as its second line on the phone (`phone`, an F19 row). A group
// that sets none has no value. The settings open in a panel (DnsBody), as Geo files do (K17). Which group's
// DNS a connection uses is read in the preview of a server (K16, ServerPreview), not here.
function DnsSectionRow({ group, phone = false }) {
  const value = dnsValue(group) || undefined;
  if (phone) return <SettingsGroupRow icon={DNS_SECTION.icon} label={DNS_SECTION.title} value={value} trail="link" />;
  return <DisclosureRow icon={DNS_SECTION.icon} title={DNS_SECTION.title} kind="link" value={value} />;
}

const ROW_BODY = { display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 };

// One labelled setting of the panel: the label in row-title, 8 under it the control, across the body.
function DnsPanelField({ label, control, children }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <div style={{ minHeight: control ? 'var(--control-compact)' : undefined, display: 'flex', alignItems: 'center', gap: 12 }}>
        <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{label}</span>
        {control}
      </div>
      {children}
    </div>
  );
}

// The panel's body, 24 between the settings: the two servers (fields with their formats line and tags),
// Domain Strategy — the K14 segmented row, across the panel on the phone (`phone`), the
// engine note and the leak warning under it — and, in the default group alone, Custom DNS records.
// `locked`: the engine is not Xray.
function DnsBody({ group, phone = false, selected = 'asis', locked = false }) {
  const { dns, records } = dnsOf(group);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <DnsPanelField label={DNS_SERVER_LABEL.servers}>
        <div style={ROW_BODY}><DnsServerFields value={dns.servers} /></div>
      </DnsPanelField>
      <DnsPanelField label={DNS_SERVER_LABEL.direct}>
        <div style={ROW_BODY}><DnsServerFields value={dns.direct} /></div>
      </DnsPanelField>
      <DnsPanelField label="Domain Strategy">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
          {phone ? (
            <Segmented options={DOMAIN_STRATEGIES} selected={selected} fill itemWidth={0} plate disabled={locked} height="var(--control)" code />
          ) : (
            <Segmented options={DOMAIN_STRATEGIES} selected={selected} itemWidth={104} disabled={locked} height="var(--control)" code />
          )}
          <span style={locked ? SET_WARNING : SET_DESCRIPTION}>{DOMAIN_STRATEGY_NOTE}</span>
          <span style={SET_WARNING}>{DOMAIN_STRATEGY_WARNING}</span>
        </div>
      </DnsPanelField>
      {records && <DnsRecordsField phone={phone} />}
    </div>
  );
}

// The F6 sheet without × on the phone and the F12 drawer on the desktop, titled with the row's label. A
// field commits on losing focus, so the panel has no footer.
function DnsSheet(props) {
  return (
    <Sheet title={DNS_SECTION.title} icon={DNS_SECTION.icon} close={false} maxHeight={PHONE_SHEET_MAX}>
      <DnsBody {...props} phone />
    </Sheet>
  );
}

function DnsDrawer(props) {
  return (
    <RightDrawer title={DNS_SECTION.title}>
      <DnsBody {...props} />
    </RightDrawer>
  );
}

// The well-known resolvers stand in the list beside Automatic and Provider, each a choice of its own with
// its address at the end of the row.
const DNS_PRESETS = [
  { id: 'cloudflare', label: 'Cloudflare', server: '1.1.1.1' },
  { id: 'quad9', label: 'Quad9', server: '9.9.9.9' },
  { id: 'adguard', label: 'AdGuard', server: '94.140.14.14' },
  { id: 'google', label: 'Google', server: '8.8.8.8' },
];

const DNS_CHOICES = [
  { id: 'auto', label: 'Automatic' },
  { id: 'provider', label: 'Provider' },
  ...DNS_PRESETS.map((p) => ({ id: p.id, label: p.label, hint: p.server })),
  { id: 'custom', label: 'Custom' },
];

const DNS_SERVER_SECTION = 'DNS server';

// Standard's DNS: the last section of Standard's Routing, desktop tab and phone screen alike — «DNS server»,
// one F19 block of choice rows: Automatic, Provider, the four resolvers, Custom. Provider is disabled with «Not
// set by provider» when no provider sent a server. Only Custom opens the server fields of Advanced, 4 under
// its row: the F2 field, the formats line as its message line, the engine tags. The field keeps what was
// typed while another choice is picked, so going back to Custom brings the address back. `error`: the
// field's value does not read.
function DnsStandard({ selected = 'custom', custom = 'https://dns.nextdns.io/3f9a1c', providerSet = false, error }) {
  const options = DNS_CHOICES.map((c) => (c.id === 'provider' && !providerSet ? { ...c, disabled: true, hint: 'Not set by provider' } : c));
  return (
    <Section title={DNS_SERVER_SECTION}>
      <ChoiceList options={options} selected={selected} grouped />
      {selected === 'custom' && (
        <div style={{ paddingTop: 4, minWidth: 0 }}>
          <DnsServerFields value={error ? error.value : custom} error={error && error.message} />
        </div>
      )}
    </Section>
  );
}

XP.specs.K19 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Standard · секция DNS SERVER в Routing, desktop simple 640 — Custom со своим адресом; Provider не задан провайдером">
        {desktopStageFor(STAGE_SIMPLE, <DnsStandard />, 24)}
      </Specimen>
      <Specimen caption="Standard · телефон 358 — Google; провайдер прислал сервер">
        {stageFor(PHONE_COLUMN + 32, <DnsStandard selected="google" providerSet />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Advanced · строка DNS группы, desktop 752 — My rules: серверы в силе значением; группа провайдера; группа без DNS">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <DnsSectionRow group={groupById('mine')} />
            <DnsSectionRow group={groupById('glitch-vpn-rules')} />
            <DnsSectionRow group={groupById('work')} />
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="телефон — строки DNS того же блока F19: значение второй строкой; без DNS строка без значения">
        {stageFor(PHONE_COLUMN + 32, (
          <SettingsGroup>
            <DnsSectionRow group={groupById('mine')} phone />
            <DnsSectionRow group={groupById('work')} phone />
          </SettingsGroup>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="DNS · тело дровера 504 — My rules (группа по умолчанию): серверы, Domain Strategy, свои записи">
        {desktopStageFor(SET_DRAWER_BODY + 24, <DnsBody group={groupById('mine')} />, 12)}
      </Specimen>
      <Specimen caption="группа провайдера — DNS правится, как её правила (сбрасывается при обновлении подписки); записей нет">
        {desktopStageFor(SET_DRAWER_BODY + 24, <DnsBody group={groupById('glitch-vpn-rules')} />, 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон — My rules, тело шторки: Domain Strategy сегментами на всю ширину, заблокирована (движок не Xray)">
        {stageFor(PHONE_COLUMN + 32, <DnsBody group={groupById('mine')} phone locked />)}
      </Specimen>
      <Specimen caption="телефон — группа провайдера: DNS правится, записей нет">
        {stageFor(PHONE_COLUMN + 32, <DnsBody group={groupById('glitch-vpn-rules')} phone />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон · ошибки — сервер не читается: сообщение вместо строки форматов; запись: адрес не читается">
        {stageFor(PHONE_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <DnsPanelField label={DNS_SERVER_LABEL.servers}>
              <div style={ROW_BODY}><DnsServerFields value={DNS_SERVER_ERROR.value} error={DNS_SERVER_ERROR.message} /></div>
            </DnsPanelField>
            <DnsRecordsField records={[...SAMPLE_RECORDS, RECORD_ERROR]} phone />
          </div>
        ))}
      </Specimen>
      <Specimen caption="телефон · записи в режиме правки — internal.work только что удалена, тост">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'center' }}>
          <UndoToast title={RECORD_REMOVED} width={MOBILE_TOAST_WIDTH} />
          {stageFor(PHONE_COLUMN + 32, <DnsRecordsField records={[SAMPLE_RECORDS[0], RECORD_ERROR]} phone editing />)}
        </div>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Standard',
          items: [
            'Отдельной вкладки и экрана DNS нет: в Standard выбор DNS-сервера — последняя секция Routing «DNS SERVER» (overline и строки), под PROVIDER RULES и ссылкой «N more rules in Advanced mode»; на desktop — в колонке 640, на телефоне — на экране Routing. Standard не показывает вкладку Connection, поэтому выбор живёт здесь.',
            'Один блок F19 выбора, строки LIST_ROW — 48 на телефоне, 40 на десктопе — с радио F3: Automatic, Provider (0.4 и «Not set by provider», если провайдер не прислал сервер), Cloudflare, Quad9, AdGuard, Google (адрес — в конце строки), Custom. Только Custom открывает под строкой, через 4, поле F2; набранный адрес сохраняется, пока выбран другой вариант. Под полем через 4 строка форматов, через 8 тег движка «DoT: Mihomo only». Свои записи — только в Advanced.',
            'Поле сервера (F2, «Ширина и перенос»): один сервер на строку, адрес DoH переносится на границе токена, поле растёт строками по 20, ничего не режется. Строка форматов — строка сообщения поля: при ошибке её место занимает сообщение в danger, кольцо поля danger («Not a DNS server address» — черновик строки).',
          ],
        },
        {
          t: 'Advanced · DNS группы',
          items: [
            'DNS — часть группы маршрутизации, не своя вкладка. В правой колонке Routing это строка DNS (иконка dns) рядом со Split tunneling и Geo files: в конце значение — серверы «DNS through VPN» группы через запятую, одной строкой с многоточием, — и ›; у группы без DNS значения нет. Нажатие открывает панель «DNS» (иконка dns): дровер F12 на desktop, шторка F6 без × на телефоне; поля стоят одно под другим, подпись над полем (8), через 24: DNS through VPN, DNS bypassing VPN, Domain Strategy (сегменты K14 32, на телефоне на всю ширину панели; под ними «Xray-Core only» и предупреждение) и только в группе по умолчанию (My rules) — Custom DNS records. Футера нет: поле записывается, когда теряет фокус. Переключателя «Use provider DNS settings» нет (B-0314).',
            'Какой DNS используется: первая по порядку включённая группа, которая применяется к серверу и задаёт DNS. Это читается в просмотре «See what applies to a server» (K16): секция DNS — серверы, Domain Strategy и «From <группа>». В самой секции DNS группы строки «чей DNS» и затемнения нет.',
            'FakeIp — настройка вне групп: сверху колонки групп Routing вместе с Catch All (K16), не здесь.',
            'Custom DNS records — записи строками: поле F2 домена и icon-btn delete_forever на его первой строке (на телефоне — только в режиме правки), через 4 поле адресов (по одному на строку), кончается там же, где поле домена; у обоих полей строки сообщения. Записи через 8 с линией border между ними, внизу ссылка F1 с иконкой «Add record» (черновик). JSON — только через Export группы и импорт в новую группу. Ошибка записи — кольцо danger и сообщение в строке своего поля («Not an IP address» — черновик).',
          ],
        },
        {
          t: 'Телефон и группа провайдера',
          items: [
            'Телефон: DNS — строка того же блока F19, что Split tunneling и Geo files, значение второй строкой и ›; шторка F6 со всеми полями — два сервера, Domain Strategy (подпись, сегменты на всю ширину, «Xray-Core only», предупреждение) и Custom DNS records, у которых в строке подписи справа «Edit».',
            'Записи телефона: оба поля во всю колонку строки (334) со своими строками сообщения; в строке подписи справа «Edit» (черновик) — F1 secondary compact 32. В режиме правки у поля домена dense ghost icon-btn × (close) 24 с глифом 12 muted-fg в слоте 32, поля сужаются до 294, кнопка читается «Done». × убирает запись сразу: тост F8 success «Record removed» (черновик) с Undo, 5 с, 358 в ширину.',
            'Группа провайдера: её DNS правится, как и её правила, — те же поля со строками форматов и тегами; под шапкой группы строка «Changes are reset when the subscription updates» (K16) говорит, что обновление подписки вернёт значения провайдера. Записей у группы провайдера нет — они только в группе по умолчанию.',
            'Заблокированная Domain Strategy (движок не Xray): контрол 0.4, пометка «Xray-Core only» в warning-fg.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  DOMAIN_STRATEGIES,
  DNS_PRESETS,
  DNS_FORMATS,
  DNS_SERVER_ERROR,
  DnsStandard,
  EngineTags,
  DnsRecords,
  DnsRecordRow,
  DnsRecordsField,
  DnsSectionRow,
  DnsBody,
  DnsSheet,
  DnsDrawer,
  SAMPLE_RECORDS,
});
