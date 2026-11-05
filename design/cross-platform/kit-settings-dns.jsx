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

// dns-domain-strategy-setting on the desktop: a field row — the label in the 240 column, the strategies as
// the K14 segmented row at 32, 4 under it the engine note and the leak warning. The phone's row
// (PhoneDnsRows) takes the dropdown, Figma's mobile form. `locked`: the engine is not Xray — the control
// is disabled and the note turns accent-yellow.
function DomainStrategyRow({ selected = 'asis', locked = false }) {
  return (
    <FieldRow label="Domain Strategy">
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        <Segmented options={DOMAIN_STRATEGIES} selected={selected} itemWidth={104} disabled={locked} height="var(--control)" code />
        <span style={locked ? SET_WARNING : SET_DESCRIPTION}>{DOMAIN_STRATEGY_NOTE}</span>
        <span style={SET_WARNING}>{DOMAIN_STRATEGY_WARNING}</span>
      </div>
    </FieldRow>
  );
}

const DNS_FORMATS = 'IP[:port], https://, quic://, tls://, tcp://';
const ENGINE_TAGS = ['DoT: mihomo only'];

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

const DNS_SERVER_LABEL = { servers: 'DNS for traffic through the VPN', direct: 'DNS for traffic bypassing the VPN' };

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

// dns-server on the desktop: a field row — the label in the 240 column, its fields across the rest.
function DnsServerRow({ kind = 'servers', value = '1.1.1.1', error }) {
  return (
    <FieldRow label={DNS_SERVER_LABEL[kind]}>
      <DnsServerFields value={value} error={error} />
    </FieldRow>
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

// dns-hosts on the desktop: a field row — the label in the 240 column, the records across the rest.
function DnsHostsRow({ records = SAMPLE_RECORDS }) {
  return (
    <FieldRow label={HOSTS_LABEL}>
      <DnsRecords records={records} />
    </FieldRow>
  );
}

// The phone's records: a tall F19 row, its label line carrying the list's Edit (ListEditButton).
function PhoneDnsHostsRow({ records = SAMPLE_RECORDS, editing = false, style }) {
  return (
    <SettingsGroupRow label={HOSTS_LABEL} control={<ListEditButton editing={editing} />} style={style}>
      <DnsRecords records={records} phone editing={editing} />
    </SettingsGroupRow>
  );
}

// A record removed in the Edit mode: the row is gone at once, the toast offers Undo (a draft string).
const RECORD_REMOVED = 'Record removed';

const DNS_SECTION = { icon: 'dns', title: 'DNS' };

// What a group's DNS section holds: every group's DNS is edited — a provider's, like its rules, until the
// subscription next updates (K16, the line under the group's header); only the default group has records.
const dnsOf = (group) => ({ dns: group.dns || {}, records: group.own === 'default' });

// The group's DNS on the desktop: a row of the group's list beside Split tunneling and Geo files, which
// expands in place like Geo files (K17) — opened, its content follows under it with no card, inset to the
// label (44): the servers through and bypassing the VPN, Domain Strategy, and in the default group alone
// Custom DNS records, as field rows. Which group's DNS a connection uses is read in the preview of a
// server (K16, ServerPreview), not here.
function DnsSectionRow({ group, kind = 'collapsed' }) {
  const open = kind === 'expanded';
  const { dns, records } = dnsOf(group);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <DisclosureRow icon={DNS_SECTION.icon} title={DNS_SECTION.title} kind={kind} />
      {open && (
        <div style={{ padding: '8px 12px 8px 44px', display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <DnsServerRow kind="servers" value={dns.servers} />
          <DnsServerRow kind="direct" value={dns.direct} />
          <DomainStrategyRow />
          {records && <DnsHostsRow />}
        </div>
      )}
    </div>
  );
}

const ROW_BODY = { display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 };

// The group's DNS on the phone: rows of the block that holds Split tunneling and Geo files. The DNS row
// expands in place (⌄, ⌃ opened); opened, the settings follow as the block's next rows — the two servers,
// Domain Strategy as the dropdown, the default group's records.
function PhoneDnsRows({ group, kind = 'collapsed', selected = 'asis', locked = false }) {
  const open = kind === 'expanded';
  const { dns, records } = dnsOf(group);
  const head = <SettingsGroupRow key="dns" icon={DNS_SECTION.icon} label={DNS_SECTION.title} trail={open ? 'expanded' : 'collapsed'} />;
  if (!open) return [head];
  return [
    head,
    <SettingsGroupRow key="servers" label={DNS_SERVER_LABEL.servers}>
      <div style={ROW_BODY}><DnsServerFields value={dns.servers} /></div>
    </SettingsGroupRow>,
    <SettingsGroupRow key="direct" label={DNS_SERVER_LABEL.direct}>
      <div style={ROW_BODY}><DnsServerFields value={dns.direct} /></div>
    </SettingsGroupRow>,
    <SettingsGroupRow key="strategy" label="Domain Strategy" description={DOMAIN_STRATEGY_NOTE} tone={locked ? 'var(--accent-yellow)' : undefined}>
      <div style={ROW_BODY}>
        <SettingsSelect value={DOMAIN_STRATEGIES.find((s) => s.id === selected).label} options={DOMAIN_STRATEGIES.map((s) => s.label)} state={locked ? 'disabled' : 'calm'} />
        <span style={SET_WARNING}>{DOMAIN_STRATEGY_WARNING}</span>
      </div>
    </SettingsGroupRow>,
    records && <PhoneDnsHostsRow key="records" />,
  ].filter(Boolean);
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
// one list of choice rows: Automatic, Provider, the four resolvers, Custom. Provider is disabled with «Not
// set by provider» when no provider sent a server. Only Custom opens the server fields of Advanced, 4 under
// its row: the F2 field, the formats line as its message line, the engine tags. The field keeps what was
// typed while another choice is picked, so going back to Custom brings the address back. `error`: the
// field's value does not read.
function DnsStandard({ selected = 'custom', custom = 'https://dns.nextdns.io/3f9a1c', providerSet = false, error }) {
  const options = DNS_CHOICES.map((c) => (c.id === 'provider' && !providerSet ? { ...c, disabled: true, hint: 'Not set by provider' } : c));
  return (
    <Section title={DNS_SERVER_SECTION}>
      <ChoiceList options={options} selected={selected} />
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
      <Specimen caption="Advanced · секция DNS группы, desktop 752 — My rules (группа по умолчанию): серверы, Domain Strategy, свои записи">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, <DnsSectionRow group={groupById('mine')} kind="expanded" />, 24)}
      </Specimen>
      <Specimen caption="группа провайдера — DNS правится, как её правила (сбрасывается при обновлении подписки); записей нет; свёрнутая строка">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <DnsSectionRow group={groupById('glitch-vpn-rules')} kind="expanded" />
            <DnsSectionRow group={groupById('glitch-vpn-rules')} />
          </div>
        ), 24)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон — My rules, DNS раскрыт: строки того же блока F19; Domain Strategy выпадающим списком, заблокирована (движок не Xray)">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup>{PhoneDnsRows({ group: groupById('mine'), kind: 'expanded', locked: true })}</SettingsGroup>)}
      </Specimen>
      <Specimen caption="телефон — группа провайдера: DNS правится, записей нет">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup>{PhoneDnsRows({ group: groupById('glitch-vpn-rules'), kind: 'expanded' })}</SettingsGroup>)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон · ошибки — сервер не читается: сообщение вместо строки форматов; запись: адрес не читается">
        {stageFor(PHONE_COLUMN + 32, (
          <SettingsGroup>
            <SettingsGroupRow label={DNS_SERVER_LABEL.servers}>
              <div style={ROW_BODY}><DnsServerFields value={DNS_SERVER_ERROR.value} error={DNS_SERVER_ERROR.message} /></div>
            </SettingsGroupRow>
            <PhoneDnsHostsRow records={[...SAMPLE_RECORDS, RECORD_ERROR]} />
          </SettingsGroup>
        ))}
      </Specimen>
      <Specimen caption="телефон · записи в режиме правки — internal.work только что удалена, тост">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'center' }}>
          <UndoToast title={RECORD_REMOVED} width={MOBILE_TOAST_WIDTH} />
          {stageFor(PHONE_COLUMN + 32, (
            <SettingsGroup>
              <PhoneDnsHostsRow records={[SAMPLE_RECORDS[0], RECORD_ERROR]} editing />
            </SettingsGroup>
          ))}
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
            'Один список выбора, строки LIST_ROW — 48 на телефоне, 40 на десктопе — с радио F3: Automatic, Provider (0.4 и «Not set by provider», если провайдер не прислал сервер), Cloudflare, Quad9, AdGuard, Google (адрес — в конце строки), Custom. Только Custom открывает под строкой, через 4, поле F2; набранный адрес сохраняется, пока выбран другой вариант. Под полем через 4 строка форматов, через 8 тег движка «DoT: mihomo only». Свои записи — только в Advanced.',
            'Поле сервера (F2, «Ширина и перенос»): один сервер на строку, адрес DoH переносится на границе токена, поле растёт строками по 20, ничего не режется. Строка форматов — строка сообщения поля: при ошибке её место занимает сообщение в danger, кольцо поля danger («Not a DNS server address» — черновик строки).',
          ],
        },
        {
          t: 'Advanced · DNS группы',
          items: [
            'DNS — часть группы маршрутизации, не своя вкладка. В правой колонке Routing это строка DNS (иконка dns) рядом со Split tunneling и Geo files, раскрывается на месте, как Geo files (K17): под строкой без карточки, с отступом до подписи (44), строки с полем — подпись в колонке 240, поле на остаток: DNS for traffic through the VPN, DNS for traffic bypassing the VPN, Domain Strategy (сегменты K14 32, под ними «Xray-Core only» и предупреждение), и только в группе по умолчанию (My rules) — Custom DNS records. Переключателя «Use provider DNS settings» нет (B-0314).',
            'Какой DNS используется: первая по порядку включённая группа, которая применяется к серверу и задаёт DNS. Это читается в просмотре «See what applies to a server» (K16): секция DNS — серверы, Domain Strategy и «From <группа>». В самой секции DNS группы строки «чей DNS» и затемнения нет.',
            'FakeIp — настройка вне групп: сверху колонки групп Routing вместе с Catch All (K16), не здесь.',
            'Custom DNS records — записи строками: поле F2 домена и icon-btn delete_forever на его первой строке (на телефоне — только в режиме правки), через 4 поле адресов (по одному на строку), кончается там же, где поле домена; у обоих полей строки сообщения. Записи через 8 с линией border между ними, внизу ссылка F1 с иконкой «Add record» (черновик). JSON — только через Export группы и импорт в новую группу. Ошибка записи — кольцо danger и сообщение в строке своего поля («Not an IP address» — черновик).',
          ],
        },
        {
          t: 'Телефон и группа провайдера',
          items: [
            'Телефон: DNS — строка того же блока F19, что Split tunneling и Geo files, с ⌄; раскрытая (⌃) — строки DNS идут следующими строками блока: два сервера и Custom DNS records высокими строками (подпись, под ней через 12 поле с форматами и тегами), Domain Strategy — подпись, «Xray-Core only», выпадающий список и предупреждение.',
            'Записи телефона: оба поля во всю колонку строки (334) со своими строками сообщения; в строке подписи справа «Edit» (черновик) — F1 secondary compact 32. В режиме правки у поля домена dense ghost icon-btn × (close) 24 с глифом 12 muted-fg в слоте 32, поля сужаются до 294, кнопка читается «Done». × убирает запись сразу: тост F8 success «Record removed» (черновик) с Undo, 5 с, 358 в ширину.',
            'Группа провайдера: её DNS правится, как и её правила, — те же поля со строками форматов и тегами; под шапкой группы строка «Changes are reset when the subscription updates» (K16) говорит, что обновление подписки вернёт значения провайдера. Записей у группы провайдера нет — они только в группе по умолчанию.',
            'Заблокированная Domain Strategy (движок не Xray): контрол 0.4, пометка «Xray-Core only» в accent-yellow.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  DOMAIN_STRATEGIES,
  DomainStrategyRow,
  DnsServerRow,
  DnsHostsRow,
  DnsStandard,
  EngineTags,
  DnsRecords,
  DnsRecordRow,
  PhoneDnsHostsRow,
  DnsSectionRow,
  PhoneDnsRows,
  SAMPLE_RECORDS,
});
