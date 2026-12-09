// Area: tv | K35 · Android TV, Settings and Info for a remote: the sections, each section's plain list, a choice opened in
// place, split tunnelling, the toast, About and the licences, and the card's specimens. Its rules: K35-tv-settings.rules.md.

// ── K35: Settings and Info for a remote ──

// Settings stand on the TV's grid, full screen: the sections in the lead column, the one under the D-pad in the main
// column as a plain list of rows, with no blocks and no overlines, as Google TV lists its settings. ↑↓ walk the
// sections and the main column follows at once; → goes into it, ← and Back come back. A row does one thing on OK: a
// switch toggles in place; a row with its value and › opens what it sets — a choice opens in place, in the main column,
// under the section's name and the setting's title, while the lead keeps the sections; a pick applies and returns to
// the row. What is more than a choice (split tunnelling, the proxy, the licences, the diagnostics) opens as a screen.
const TV_SECTIONS = [
  { id: 'interface', icon: 'palette', label: 'Interface' },
  { id: 'connection', icon: 'globe', label: 'Connection' },
  { id: 'routing', icon: 'route', label: 'Routing' },
  { id: 'notifications', icon: 'notifications', label: 'Announcements' },
  { id: 'about', icon: 'info', label: 'About' },
];

// The sections: rows of 40 with a 16 icon and the label, 4 apart, no block — the shown one surface3, the one under the
// D-pad surface2 and the ring.
// At touch density (K36) the rows are the phone's 48, 8 apart, radius 12, and `sections` are the phone's own. `dot`: the
// section with something unread, F8's dot 8 in accent-pink after its label (K46).
function TvSectionList({ active, focus = null, sections = TV_SECTIONS, density, dot = null }) {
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
            {s.id === dot && <span aria-hidden="true" style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: 0 }} />}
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

// A section's list: the rows straight on the page, TV_LIST_GAP apart, each its own fill only under the D-pad — the
// hover fill and K32's flush ring, rounded as a list row. The main column is the list, as Google TV's, so no F19 block
// holds the rows and no overline divides them.
const TV_LIST_GAP = 4;

function TvList({ children }) {
  return <div style={{ display: 'flex', flexDirection: 'column', gap: TV_LIST_GAP, minWidth: 0 }}>{children}</div>;
}

function TvListRow({ on = false, children }) {
  return (
    <div style={{ borderRadius: 'var(--round-card)', overflow: 'hidden', flexShrink: 0, ...(on ? { ...TV_FOCUS, position: 'relative', zIndex: 2 } : null) }}>
      {React.cloneElement(children, { state: on ? 'hover' : 'calm' })}
    </div>
  );
}

const tvRow = (props) => <SettingsGroupRow density="desktop" {...props} />;

// A choice opened in place: the main column shows, over the choices, the section's name in body-s muted-fg — where
// Back and ← return, to the row — and the setting's title in display; the lead keeps the sections with this one
// shown. The choices are K16's choice rows, the radio alone marking the one in force; the level opens with the D-pad
// on it. A level taller than the column runs under its foot into a fade and scrolls with the D-pad.
function TvSettingsChoice({ section, title, options, selected, focus = selected, overlay }) {
  const sectionLabel = TV_SECTIONS.find((s) => s.id === section).label;
  return (
    <TvPage active="settings" lead={<TvSectionList active={section} />} overlay={overlay}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, flexShrink: 0 }}>
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{sectionLabel}</span>
        <span style={{ ...T.display, color: 'var(--fg)' }}>{title}</span>
      </div>
      <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
        <TvChoices options={options} selected={selected} focus={focus} />
        <MoreBelowIfTall />
      </div>
    </TvPage>
  );
}

function TvChoices({ options, selected, focus = selected }) {
  return (
    <TvList>
      {options.map((o) => (
        <div key={o.id} style={{ borderRadius: 'var(--round-card)', flexShrink: 0, ...(o.id === focus ? { ...TV_FOCUS, background: 'var(--surface2)', position: 'relative', zIndex: 2 } : null) }}>
          <ChoiceRow label={o.label} description={o.description} lead={o.lead} hint={o.hint} selected={o.id === selected} />
        </div>
      ))}
    </TvList>
  );
}

// The fade under a level taller than the column, measured: a short level shows none.
function MoreBelowIfTall() {
  const mark = React.useRef(null);
  const [tall, setTall] = React.useState(false);
  React.useLayoutEffect(() => {
    const box = mark.current && mark.current.parentElement;
    if (box) setTall(box.scrollHeight > box.clientHeight + 1);
  });
  return <span ref={mark} style={{ display: 'contents' }}>{tall && <MoreBelow />}</span>;
}

// The choices each setting opens. App theme's lead is the theme's swatch (K14's colour, 24, radius 4, no ring, as K14's),
// so the four themes still read as colours; the language, the modes and TLS fingerprint are words alone.
const TV_LANGUAGE_CHOICES = LANGUAGES.map((label) => ({ id: label, label }));
const TV_THEME_CHOICES = THEMES.map((t) => ({ id: t.id, label: t.name, lead: <span style={{ width: 24, height: 24, borderRadius: 4, background: t.swatch }} /> }));
const TV_CONNECTION_MODE_CHOICES = connectionModes('android').map((m) => ({ id: m.id, label: m.label }));
const TV_ROUTING_MODE_CHOICES = ROUTING_MODES.map((m) => ({ id: m.id, label: m.label }));
const TV_FINGERPRINT_CHOICES = [FROM_SERVER, ...tlsFingerprintsFor('auto')].map((label) => ({ id: label, label }));

// The DNS server: K19's choices, Custom last. Custom is typed in the typing overlay (K34): its row shows the address
// saved there as its second line, in code-s, wrapping at its tokens; with none saved, the label alone.
const TV_DNS_CUSTOM = 'https://dns.nextdns.io/3f9a1c';

const tvDnsChoices = (custom) => [
  { id: 'auto', label: 'Automatic' },
  { id: 'provider', label: 'Provider' },
  ...DNS_PRESETS.map((p) => ({ id: p.id, label: p.label, hint: p.server })),
  { id: 'custom', label: 'Custom', description: custom ? <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...TOKEN_WRAP }}>{breakAtTokens(custom)}</span> : undefined },
];

// `reduceMotion`: the Reduce motion row's toggle (K40) after App theme, off unless the frame shows it on.
// `connectLook`: K43's Connect button row with that look's name after App theme (B-0618, a proposal); null leaves it out.
function TvInterfaceBody({ focus = null, reduceMotion = false, theme = 'Dark', connectLook = null }) {
  return (
    <TvList>
      <TvListRow on={focus === 'language'}>
        <LanguageRow density="desktop" value="English" />
      </TvListRow>
      <TvListRow on={focus === 'theme'}>{tvRow({ icon: 'dark_mode', label: 'App theme', value: theme, trail: 'link' })}</TvListRow>
      {connectLook && <TvListRow on={focus === 'connectLook'}>{tvRow({ icon: 'power_settings_new', label: 'Connect button', value: CONNECT_LOOKS.find((look) => look.id === connectLook).label, trail: 'link' })}</TvListRow>}
      <TvListRow on={focus === 'reduceMotion'}>
        <ReduceMotionRow density="desktop" on={reduceMotion} description={connectLook ? REDUCE_MOTION_DRAFT : undefined} />
      </TvListRow>
    </TvList>
  );
}

function TvRoutingBody({ focus = null, mode = 'proxy', ads = true, apps = '3 apps', dns = 'Automatic' }) {
  return (
    <TvList>
      <TvListRow on={focus === 'mode'}>{tvRow({ icon: 'route', label: 'Routing mode', value: ROUTING_MODES.find((m) => m.id === mode).label, trail: 'link' })}</TvListRow>
      <TvListRow on={focus === 'ads'}>{tvRow({ icon: 'block', label: ADS_PRESET, control: <Toggle on={ads} /> })}</TvListRow>
      <TvListRow on={focus === 'split'}>{tvRow({ icon: 'category_search', label: 'Split tunneling', value: apps, trail: 'link' })}</TvListRow>
      <TvListRow on={focus === 'dns'}>{tvRow({ icon: 'dns', label: 'DNS server', value: dns, trail: 'link' })}</TvListRow>
    </TvList>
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

// Connection on a TV holds the connection mode (K15): VPN and Proxy, Android's two, a row with the mode in force and ›
// whose choice opens in place; in Proxy the Proxy row under it, with what is in force and ›, which opens the proxy's
// panel as a screen of its own, «Settings» its way up (K32). Then TLS fingerprint, which holds in either mode: its value
// as the second line and ›, a choice opened in place, as Language's.
const TV_NEW_PASSWORD = 'New password';

// `ownTraffic`: K50's row, last (B-0460, a proposal); its focus is `focus` ownTraffic. `autostart`: K51's rows after the
// mode's (B-0672, a proposal), which carry their own focus.
function TvConnectionBody({ mode = 'proxy', fingerprint = FROM_SERVER, focus = null, ownTraffic, autostart }) {
  return (
    <TvList>
      <TvListRow on={focus === 'mode'}>{tvRow({ icon: CONNECTION_MODE.icon, label: CONNECTION_MODE.label, value: connectionModeWord(mode), trail: 'link' })}</TvListRow>
      {mode !== 'vpn' && (
        <TvListRow on={focus === 'proxy'}>
          <ProxyRow density="desktop" />
        </TvListRow>
      )}
      {autostart}
      <TvListRow on={focus === 'fingerprint'}>
        <FingerprintRow density="desktop" value={fingerprint} />
      </TvListRow>
      {ownTraffic && <TvListRow on={focus === 'ownTraffic'}>{ownTraffic}</TvListRow>}
    </TvList>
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
    <TvList>
      {providers.map((p) => (
        <TvListRow key={p.name} on={focus === p.name}>
          {tvRow({ label: p.name, control: <Toggle on={p.on} /> })}
        </TvListRow>
      ))}
    </TvList>
  );
}

// About: the versions to read, with no copy buttons (nothing to paste them into) and no focus, then Collect diagnostics,
// which opens the wizard's screens, and the licences' row (K20), which opens their screen under Settings
// (TvLicencesList).
// `update`: K47's app update row, first in the list (approved 2026-12-04, B-0149). `community`: the Telegram group's
// address to read, after the versions (K20's CommunityAddressRow; B-0687, a proposal).
function TvAboutBody({ focus = null, update, community = false }) {
  return (
    <TvList>
      {update}
      {VERSIONS.map((v) => (
        <VersionRow key={v.name} {...v} copyable={false} />
      ))}
      {community && <CommunityAddressRow />}
      <TvListRow on={focus === 'diagnostics'}>{tvRow({ icon: 'support_agent', label: 'Collect diagnostics', trail: 'link' })}</TvListRow>
      <TvListRow on={focus === 'licences'}>{tvRow({ icon: 'description', label: 'Open-source licences', trail: 'link' })}</TvListRow>
    </TvList>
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
        columns={['sections, lists · TV']}
        labelWidth={150}
        align="start"
        rows={[
          tvSettingsCell('sections', <TvSectionList active="routing" focus="interface" />, 216),
          tvSettingsCell('interface · focus language', <TvInterfaceBody focus="language" />),
          tvSettingsCell('connection · Proxy, focus proxy', <TvConnectionBody focus="proxy" />),
          tvSettingsCell('connection · VPN, focus TLS fingerprint', <TvConnectionBody mode="vpn" focus="fingerprint" />),
          tvSettingsCell('routing · focus DNS server', <TvRoutingBody focus="dns" />),
          tvSettingsCell('announcements · focus SecureNet VPN', <TvNotificationsBody focus="SecureNet VPN" />),
          tvSettingsCell('about · focus diagnostics', <TvAboutBody focus="diagnostics" />),
          tvSettingsCell('info · focus logs', <TvInfoLinks focus="logs" />),
          tvSettingsCell('toast K16: focus Reconnect', <ReconnectToast remote />),
        ]}
      />
      <SpecGrid
        columns={['inplace choice · TV']}
        labelWidth={150}
        align="start"
        rows={[
          tvSettingsCell('App theme · sample at row start', <TvChoices options={TV_THEME_CHOICES} selected="dark" focus="light-rose" />),
          tvSettingsCell('Connection mode', <TvChoices options={TV_CONNECTION_MODE_CHOICES} selected="proxy" />),
          tvSettingsCell('Routing mode', <TvChoices options={TV_ROUTING_MODE_CHOICES} selected="proxy" focus="direct" />),
          tvSettingsCell('Language', <TvChoices options={TV_LANGUAGE_CHOICES} selected="English" />),
          tvSettingsCell('split tunneling · lead, focus Through VPN', <TvSplitTunnelingLead ruleType="direct" focus="proxy" />, 260),
          tvSettingsCell('proxy screen · focus Wi-Fi', <TvProxyBody focus="wifi" />, 720),
        ]}
      />
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K35-tv-settings.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TV_SECTIONS,
  tvRow,
  TvSectionList,
  TvSettingsPage,
  TvGroup,
  TvFocusRow,
  TvChoiceGroup,
  TvSegmentFocus,
  TvList,
  TvListRow,
  TvSettingsChoice,
  MoreBelowIfTall,
  TvChoices,
  TV_LANGUAGE_CHOICES,
  TV_THEME_CHOICES,
  TV_CONNECTION_MODE_CHOICES,
  TV_ROUTING_MODE_CHOICES,
  TV_FINGERPRINT_CHOICES,
  TV_DNS_CUSTOM,
  tvDnsChoices,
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
  TvAboutBody,
  TvLicencesList,
  TvLicenceText,
  TvInfoLinks,
});
