// Area: tv | K35 · Android TV, Settings and Info for a remote: the sections, the bodies of each section, the choice screens,
// split tunnelling, the toast, About and the licences, and the card's specimens. Its rules: K35-tv-settings.rules.md.

// ── K35: Settings and Info for a remote ──

// Settings stand on the TV's grid: the sections in the lead column, the one under the D-pad in the main column as
// the F19 blocks every other shell draws. ↑↓ walk the sections and the main column follows at once; → goes into it,
// ← and Back come back. A row that opens a choice opens it as a screen (TvScreen, «Settings» as its way up) with the
// list in the main column; a pick applies and returns to the row.
const TV_SECTIONS = [
  { id: 'interface', icon: 'palette', label: 'Interface' },
  { id: 'connection', icon: 'globe', label: 'Connection' },
  { id: 'routing', icon: 'route', label: 'Routing' },
  { id: 'notifications', icon: 'notifications', label: 'Announcements' },
  { id: 'about', icon: 'info', label: 'About' },
];

// The sections: rows of 40 with a 16 icon and the label, 4 apart, no block — the shown one surface3, the one under the
// D-pad surface2 and the ring.
// At touch density (K36) the rows are the phone's 48, 8 apart, radius 12, and `sections` are the phone's own.
function TvSectionList({ active, focus = null, sections = TV_SECTIONS, density }) {
  const d = useDensity(density);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: d.section.gap, padding: FOCUS_ROOM, margin: -FOCUS_ROOM }}>
      {sections.map((s) => {
        const focused = focus === s.id;
        return (
          <div
            key={s.id}
            style={{
              height: d.section.row,
              boxSizing: 'border-box',
              padding: '0 12px',
              borderRadius: d.section.radius,
              display: 'flex',
              alignItems: 'center',
              gap: 12,
              background: focused ? 'var(--surface2)' : active === s.id ? SELECTED_ROW : 'transparent',
              color: focused || active === s.id ? 'var(--fg)' : 'var(--strong-muted)',
              ...(focused ? TV_FOCUS : null),
            }}
          >
            <Icon name={s.icon} size={16} />
            <span style={{ ...T.rowTitle }}>{s.label}</span>
          </div>
        );
      })}
    </div>
  );
}

function TvSettingsPage({ active = 'interface', focus = null, navFocus = null, children }) {
  return (
    <TvPage active="settings" navFocus={navFocus} lead={<TvSectionList active={active} focus={focus} />}>
      {children}
    </TvPage>
  );
}

// An F19 block whose rows a D-pad walks: the block lets the ring out (`TvGroup`), and the row with the D-pad on it
// takes the hover fill, rounded to the block's radius, and the ring outside it, over the block's edge or the line to
// the next row.
function TvGroup({ children }) {
  return <SettingsGroup style={{ overflow: 'visible' }}>{children}</SettingsGroup>;
}

function TvFocusRow({ on, children }) {
  return <div style={on ? { ...TV_FOCUS, borderRadius: 'var(--round-card)', overflow: 'hidden', position: 'relative', zIndex: 2 } : undefined}>{React.cloneElement(children, { state: on ? 'hover' : 'calm' })}</div>;
}

// A single choice a D-pad walks (a setting's own screen: the DNS server): K16's choice rows in one F19 block, the
// radio alone marking the one in force; the row under the D-pad takes the hover fill and the ring outside it.
function TvChoiceGroup({ options, selected, focus }) {
  return (
    <TvGroup>
      {options.map((o) => (
        <div key={o.id} style={o.id === focus ? { ...TV_FOCUS, borderRadius: 'var(--round-card)', background: 'var(--surface2)', position: 'relative', zIndex: 2 } : undefined}>
          <ChoiceRow grouped label={o.label} description={o.description} lead={o.lead} selected={o.id === selected} disabled={o.disabled} hint={o.hint} />
        </div>
      ))}
    </TvGroup>
  );
}

// The ring on one tab of a segmented control (K14), which clips its own segments: drawn over the control, on the
// tab's box, `index` tabs of `width` from its start.
function TvSegmentFocus({ index, width, height = 32, children }) {
  return (
    <div style={{ position: 'relative', display: 'inline-flex', alignSelf: 'flex-start' }}>
      {children}
      <span aria-hidden="true" style={{ position: 'absolute', top: 0, left: index * width, width, height, borderRadius: 8, ...TV_FOCUS }} />
    </div>
  );
}

// `reduceMotion`: the Reduce motion row's toggle (K40) after App theme; left out, no row.
function TvInterfaceBody({ focus = null, reduceMotion }) {
  return (
    <TvGroup>
      <TvFocusRow on={focus === 'language'}>
        <LanguageRow density="desktop" value="English" />
      </TvFocusRow>
      <TvFocusRow on={focus === 'theme'}>
        <SettingsGroupRow density="desktop" icon="dark_mode" label="App theme" control={<ThemePicker selected="dark" />} />
      </TvFocusRow>
      {reduceMotion != null && (
        <TvFocusRow on={focus === 'reduceMotion'}>
          <ReduceMotionRow density="desktop" on={reduceMotion} />
        </TvFocusRow>
      )}
    </TvGroup>
  );
}

function TvRoutingBody({ focus = null, ads = true, apps = '3 apps' }) {
  return (
    <>
      <TvGroup>
        <TvFocusRow on={focus === 'mode'}>
          <SettingsGroupRow density="desktop" icon="route" label="Routing mode" control={<Segmented options={ROUTING_MODES} selected="proxy" itemWidth={112} />} />
        </TvFocusRow>
      </TvGroup>
      <Section title="Block">
        <div style={focus === 'ads' ? { ...TV_FOCUS, borderRadius: 8 } : undefined}>
          <SettingsGroup><PresetRow on={ads} /></SettingsGroup>
        </div>
      </Section>
      <TvGroup>
        <TvFocusRow on={focus === 'split'}>
          <SettingsGroupRow density="desktop" icon="category_search" label="Split tunneling" value={apps} trail="link" />
        </TvFocusRow>
        <TvFocusRow on={focus === 'dns'}>
          <SettingsGroupRow density="desktop" icon="dns" label="DNS server" value="Automatic" trail="link" />
        </TvFocusRow>
      </TvGroup>
    </>
  );
}

// Split tunneling on the TV (K18 for a remote): a screen under Settings, from Routing's row. The lead holds what shapes
// the list and stays in view while it scrolls: «Hide system apps», the phone's F3 checkbox, on by default and not
// remembered — on, the list is what a person can launch from the TV's home (a Leanback launcher entry), preinstalled
// apps such as YouTube among them; off, every package — and under it the rule type, the list the ticked apps join,
// named as Standard's lists name them: «Bypass VPN» or «Through VPN» (the person, 2026-11-23). The rule type is K16's
// choice rows in one F19 block: ↑↓ walk them and change nothing, OK picks, the radio alone marks the one in force. The
// screen opens on the list the routing mode makes the useful one — in «All through VPN» Bypass VPN, in «Selected
// only» Through VPN — and does not remember a pick. The main column is the apps as K18 rows in one F19 block the D-pad
// walks a row at a time, by name, none lifted: OK ticks the row's checkbox and the row stays where it is. A row is
// ticked when the app is in the chosen list; an app of the other list says so and moves when ticked. There is no
// search: typing goes through K34's overlay, and a TV's launchable apps are a screen or two.
const TV_RULE_TYPES = ['direct', 'proxy'];
const tvRuleTypeFor = (mode) => (mode === 'direct' ? 'proxy' : 'direct');

// The overline's line and its 12 to the block (K16's Section): the lead's row stands level with the list's block.
const TV_OVERLINE_LINE = 28;

// `ruleType` is the list in force; `focus` what the D-pad holds in the lead: 'hide' or a rule type.
function TvSplitTunnelingLead({ hideSystem = true, ruleType = 'direct', focus = null }) {
  return (
    <div style={{ paddingTop: TV_OVERLINE_LINE, display: 'flex', flexDirection: 'column', gap: 24 }}>
      <TvGroup>
        <TvFocusRow on={focus === 'hide'}>
          <SettingsGroupRow density="desktop" label="Hide system apps" control={<Checkbox on={hideSystem} />} />
        </TvFocusRow>
      </TvGroup>
      <Section title="Rule type">
        <TvChoiceGroup options={TV_RULE_TYPES.map((id) => ({ id, label: OUTCOME_TAG[id] }))} selected={ruleType} focus={focus} />
      </Section>
    </div>
  );
}

// `ruleType` is the list the ticked apps are in; `focus` the app the D-pad holds.
function TvSplitTunnelingList({ ruleType = 'direct', apps = TV_APPS, focus = null }) {
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
      <Section title="Choose apps">
        <TvGroup>
          {apps.map(({ list, ...app }) => (
            <TvFocusRow key={app.id} on={app.name === focus}>
              <AppRow {...app} checked={list === ruleType} conflict={list && list !== ruleType ? list : null} />
            </TvFocusRow>
          ))}
        </TvGroup>
      </Section>
      <MoreBelow />
    </div>
  );
}

// A toast on the TV (F8 `remote`): at the foot of the safe area, on the main column's left edge, under the rows that
// raise it, so the row and its new value stay in view. It takes the D-pad on its action at once and stays until OK
// or Back (K35); `overlay` of a TvPage, in the canvas's own units.
const TV_TOAST_BOX = {
  position: 'absolute',
  left: TV_SAFE.x / TV_SCALE + TV_LEAD + TV_GUTTER,
  width: TV_MAIN,
  bottom: TV_SAFE.y / TV_SCALE,
  display: 'flex',
};

function TvToastLayer({ children }) {
  return <div style={TV_TOAST_BOX}>{children}</div>;
}

// Connection on a TV holds the connection mode (K15): VPN and Proxy, Android's two, and in Proxy the Proxy row with
// what is in force and ›; OK on it opens the proxy's panel as a screen of its own, «Settings» its way up (K32). Under
// that block, TLS fingerprint in a block of its own, since it holds in either mode: its value as the second
// line and ›, a row that opens the names as a screen, as Language does (TvFingerprintChoices).
const TV_NEW_PASSWORD = 'New password';

function TvConnectionBody({ mode = 'proxy', fingerprint = FROM_SERVER, focus = null }) {
  return (
    <>
      <TvGroup>
        <TvFocusRow on={focus === 'mode'}>
          <SettingsGroupRow density="desktop" icon={CONNECTION_MODE.icon} label={CONNECTION_MODE.label} control={<Segmented options={connectionModes('android')} selected={mode} plate />} />
        </TvFocusRow>
        {mode !== 'vpn' && (
          <TvFocusRow on={focus === 'proxy'}>
            <ProxyRow density="desktop" />
          </TvFocusRow>
        )}
      </TvGroup>
      <TvGroup>
        <TvFocusRow on={focus === 'fingerprint'}>
          <FingerprintRow density="desktop" value={fingerprint} />
        </TvFocusRow>
      </TvGroup>
    </>
  );
}

// The proxy's panel on a TV: K15's content in two columns across the safe area, since the screen is wide and not
// tall — at the left the block of Port, Auth, Login and Password, at the right LISTEN ON. A remote has no clipboard,
// so the port, the login and the password are values to read, another device's app is set by them; the password's
// row carries «New password», an F1 secondary compact with reset, a word beside the glyph as everything a remote
// reaches (K32). A TV is Standard, so LISTEN ON keeps simple's lines. The two blocks start on one line: the left one
// stands as far down as LISTEN ON's overline and its 12 take. `focus`: 'auth', 'password' or a choice's id.
const TV_OVERLINE_ROOM = 16 + 12;

function TvProxyBody({ listen = 'localhost', focus = null }) {
  const value = (v) => <span style={{ ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP }}>{v}</span>;
  const locked = listen !== 'localhost';
  const options = listenOptions('tv').map((id) => ({ id, label: LISTEN_ON[id].label, description: LISTEN_ON[id].describe, hint: <span style={T.codeS}>{LISTEN_ON[id].address}</span> }));
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', gap: TV_GUTTER, alignItems: 'flex-start' }}>
      <div style={{ flex: 1, minWidth: 0, paddingTop: TV_OVERLINE_ROOM }}>
        <TvGroup>
          <SettingsGroupValueRow label={PROXY.port}>{value(PROXY_SAMPLE.port)}</SettingsGroupValueRow>
          <TvFocusRow on={focus === 'auth'}>
            <SettingsGroupRow density="desktop" label={PROXY.auth.label} description={locked ? PROXY.auth.required : undefined} control={<Toggle on state={locked ? 'disabled' : 'calm'} />} />
          </TvFocusRow>
          <SettingsGroupValueRow label={PROXY.login}>{value(PROXY_SAMPLE.login)}</SettingsGroupValueRow>
          <SettingsGroupValueRow label={PROXY.password} actions={<div style={focus === 'password' ? { ...TV_FOCUS, borderRadius: 8 } : undefined}><BtnSecondary label={TV_NEW_PASSWORD} icon="reset" size="compact" /></div>}>
            {value(PROXY_SAMPLE.password)}
          </SettingsGroupValueRow>
        </TvGroup>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <Section title={PROXY.listenOn}>
          <TvChoiceGroup options={options} selected={listen} focus={focus} />
        </Section>
      </div>
    </div>
  );
}

function TvNotificationsBody({ focus = null, providers = ANNOUNCEMENT_SWITCHES }) {
  return (
    <TvGroup>
      {providers.map((p) => (
        <TvFocusRow key={p.name} on={focus === p.name}>
          <SettingsGroupRow density="desktop" label={p.name} control={<Toggle on={p.on} />} />
        </TvFocusRow>
      ))}
    </TvGroup>
  );
}

// A setting's choice on a screen of its own (Language, TLS fingerprint): the values as F18 items, the current one
// marked, the one under the D-pad ringed; the screen opens with the D-pad on the current one, and a pick applies and
// returns to the row. A list taller than the column runs under its foot into a fade and scrolls with the D-pad.
function TvMenuChoices({ items, current, focus = current }) {
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
      <div style={{ background: 'var(--surface)', borderRadius: 'var(--round-card)', padding: 4, display: 'flex', flexDirection: 'column', gap: 4 }}>
        {items.map((label) => (
          <div key={label} style={focus === label ? { ...TV_FOCUS, borderRadius: 8 } : undefined}>
            <MenuItem label={label} checked={label === current} state={focus === label ? 'hover' : 'calm'} />
          </div>
        ))}
      </div>
      <MoreBelow />
    </div>
  );
}

function TvLanguageChoices({ focus = 'English' }) {
  return <TvMenuChoices items={LANGUAGES} current="English" focus={focus} />;
}

// TLS fingerprint on the TV is the general setting alone (the person, 2026-11-23): no provider sets its own here.
// The TV has no Engine row, so the names are K15's under Engine Auto, after «From the server».
function TvFingerprintChoices({ current = FROM_SERVER, focus = current }) {
  return <TvMenuChoices items={[FROM_SERVER, ...tlsFingerprintsFor('auto')]} current={current} focus={focus} />;
}

// About: the versions with no copy buttons (nothing to paste them into), then Support with «Collect diagnostics», then
// the licences' row (K20), which opens their screen under Settings (TvLicencesList).
function TvAboutBody({ focus = null }) {
  return (
    <>
      <VersionsList copyable={false} />
      <SettingsGroup>
        <SettingsGroupRow density="desktop" icon="support_agent" label="Support" control={<BtnSecondary label="Collect diagnostics" state={focus === 'diagnostics' ? 'focus' : 'calm'} />} />
      </SettingsGroup>
      <TvGroup>
        <TvFocusRow on={focus === 'licences'}>
          <SettingsGroupRow density="desktop" icon="description" label="Open-source licences" trail="link" />
        </TvFocusRow>
      </TvGroup>
    </>
  );
}

// The licences on a screen of their own (K20): the note with the source's address written out, the groups as F19
// blocks the D-pad walks; the row under the D-pad takes the hover fill and the ring outside it.
function TvLicencesList({ focus = null }) {
  return (
    <LicencesList
      density="desktop"
      tv
      group={(children) => <TvGroup>{children}</TvGroup>}
      row={(item, node) => <TvFocusRow on={item.name === focus}>{node}</TvFocusRow>}
    />
  );
}

// One licence's text on a screen under the licences: the text in a surface block the D-pad holds — the hover fill
// and the ring outside it — ↑↓ scrolling it; the block's end fades where the text goes on.
function TvLicenceText() {
  return (
    <div style={{ ...TV_FOCUS, position: 'relative', flex: 1, minHeight: 0, borderRadius: 'var(--round-card)', background: 'var(--surface2)', padding: 12, overflow: 'hidden' }}>
      <LicenceText />
      <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 36, background: 'linear-gradient(to bottom, transparent, var(--surface2))' }} />
    </div>
  );
}

// Info: the two record screens as F19 link rows in the lead, under the navigation, where Settings keeps its
// sections; the K22 card stands in the main column. The logs and the connections are read on the TV and sent from
// it (K34). The rows are the Info page's own entries (INFO_TABS, the phone's NavGroup too): one role, one glyph on
// every shell.
// `values`: a row's second line by id — the Routing Inspector's while a recording runs (K24).
function TvInfoLinks({ focus = null, values = {} }) {
  return (
    <TvGroup>
      {INFO_TABS.map((tab) => (
        <TvFocusRow key={tab.id} on={focus === tab.id}>
          <SettingsGroupRow density="desktop" icon={tab.icon} label={tab.label} value={values[tab.id]} trail="link" />
        </TvFocusRow>
      ))}
    </TvGroup>
  );
}

const tvSettingsCell = (label, node, width = 420) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8, display: 'flex', flexDirection: 'column', gap: 16 }}>{node}</div></TvZoom>] });

XP.specs.K35 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['разделы и строки · TV']}
        labelWidth={150}
        align="start"
        rows={[
          tvSettingsCell('sections', <TvSectionList active="routing" focus="interface" />, 216),
          tvSettingsCell('interface · focus language', <TvInterfaceBody focus="language" />),
          tvSettingsCell('connection · Proxy, focus proxy', <TvConnectionBody focus="proxy" />),
          tvSettingsCell('connection · focus TLS fingerprint', <TvConnectionBody mode="vpn" focus="fingerprint" />),
          tvSettingsCell('split tunneling · lead, focus Through VPN', <TvSplitTunnelingLead ruleType="direct" focus="proxy" />, 260),
          tvSettingsCell('proxy screen · focus Wi-Fi', <TvProxyBody focus="wifi" />, 720),
          tvSettingsCell('about · focus diagnostics', <TvAboutBody focus="diagnostics" />),
          tvSettingsCell('info · focus logs', <TvInfoLinks focus="logs" />),
          tvSettingsCell('тост K16 · focus Reconnect', <ReconnectToast remote />),
        ]}
      />
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K35-tv-settings.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TvSectionList,
  TvSettingsPage,
  TvGroup,
  TvFocusRow,
  TvChoiceGroup,
  TvSegmentFocus,
  TvInterfaceBody,
  TvRoutingBody,
  tvRuleTypeFor,
  TvSplitTunnelingLead,
  TvSplitTunnelingList,
  TV_TOAST_BOX,
  TvToastLayer,
  TvConnectionBody,
  TvProxyBody,
  TvNotificationsBody,
  TvMenuChoices,
  TvLanguageChoices,
  TvFingerprintChoices,
  TvAboutBody,
  TvLicencesList,
  TvLicenceText,
  TvInfoLinks,
});
