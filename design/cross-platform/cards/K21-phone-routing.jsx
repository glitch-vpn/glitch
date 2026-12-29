// Area: settings | K21 · The phone's Routing screen: the link rows, the CONNECTION page, and Advanced routing with its groups,
// rule rows, bar and form. Its rules: K21-phone-routing.rules.md.

// Settings opens its four sections, and the Info screen opens Logs and the Routing Inspector
// (K23, K24): F19 rows with the icon, the label and › — one block per place.
const NAV_SETTINGS = {
  interface: { icon: 'palette', label: 'Interface' },
  notifications: { icon: 'notifications', label: 'Notifications' },
  connection: { icon: 'lan', label: 'Connection' },
  routing: { icon: 'route', label: 'Routing' },
  logs: { icon: 'clarify', label: 'Logs' },
  inspector: { icon: 'category_search', label: 'Routing Inspector' },
};

function NavRow({ id, state, value }) {
  const s = NAV_SETTINGS[id];
  return <SettingsGroupRow icon={s.icon} label={s.label} value={value} trail="link" state={state} />;
}

// ids: the rows of one block — the sections in Settings, logs and inspector on the Info screen. `values`: a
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

const PHONE_SECTIONS = ['interface', 'notifications', 'connection', 'routing'];

function PhoneConnection({ advanced, values, updates, killSwitch, probe, mode = 'vpn', proxy = {}, lead, ownTraffic, autostart, hwid }) {
  return (
    <Sections>
      {lead}
      <ConnectionModeGroup mode={mode} advanced={advanced} {...proxy} />
      {autostart}
      <ConnectionGroup advanced={advanced} values={values} updates={updates} killSwitch={killSwitch} probe={probe} mode={mode} blocked={proxy.blocked} ownTraffic={ownTraffic} hwid={hwid} />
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
// row's content at 0.4 and the reason under it in body-s muted-fg. `file`: the state of the geo file the rule waits
// for (GEO_FILE_STATE), in the same place, the row at full strength.
// A named outcome (route, its `target`) is written by RuleOutcome, at most 128 wide, a name cut with an
// ellipsis; a chain's hops stand one per 16 line.
const MOBILE_RULE_TARGET = 128;

function PhoneRuleRow({ type, value, outcome, target, message, unsupported = null, file = null, checked = false, selecting = false }) {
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
  const note = message || unsupported || GEO_FILE_STATE[file]?.text;
  if (!note) return row;
  const lead = 12 + (selecting ? 24 + 8 : 0) + MOBILE_RULE_TYPE + 8;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      {row}
      <span style={{ ...(message ? SET_DANGER : file ? GEO_FILE_STATE[file].style : SET_DESCRIPTION), minHeight: 16, paddingLeft: lead }}>{note}</span>
    </div>
  );
}

// Above the phone's rows: at rest the F1 secondary «Add rule» across the column and under it the filter
// chips; with a selection, the count and «Cancel» (F1 secondary compact) on one line and under it the four
// actions, wrapping at the column's edge, gap 8. Cancel, or unchecking the last row, leaves selection.
function PhoneRulesBar({ filter = 'all', selected = 0, filters = RULE_FILTERS }) {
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
        {filters.map((f) => <Chip key={f.id} label={f.label} count={f.count} selected={f.id === filter} />)}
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

// The selected group's section on the phone: its header with ⋮ (`menu` opens it) — for a provider's group
// the reset line and its profile's state (`profile`), for a group of the user's own with no server group
// left the line that it applies nowhere — then one F19 block: Applies to, Split tunneling, Geo files and DNS,
// each with its value as the second line and › 12, and each opening a sheet (AppliesToSheet,
// Split tunneling's sheet, GeoFilesSheet, DnsSheet).
function PhoneGroupSection({ group, menu = null, profile, geoFiles }) {
  return (
    <section data-section={groupName(group)} style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <RoutingGroupHeader group={group} menu={menu} profile={profile} />
      <SettingsGroup>
        <AppliesToRow group={group} phone />
        <SplitTunnelingLink phone />
        <GeoFilesRow phone value={geoFiles} />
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
function PhoneRoutingAdvanced({ catchAll, fakeIp, view = 'table', rules = MOBILE_RULES, filter = 'all', filters, groups = ROUTING_GROUPS, selected = 'mine', menu = null, profile, geoFiles }) {
  const picked = rules.filter((r) => r.checked).length;
  return (
    <Sections>
      <UngroupedSettings phone catchAll={catchAll} fakeIp={fakeIp} />
      <OrderedGroupsList groups={groups} selected={selected} phone />
      <PhoneGroupSection group={groupById(selected)} menu={menu} profile={profile} geoFiles={geoFiles} />
      <Section title="Rules" trailing={<ViewToggle view={view} />}>
        {view === 'text' ? (
          <RulesTextEditor />
        ) : (
          <>
            <PhoneRulesBar filter={filter} selected={picked} filters={filters} />
            {!rules.length && <NoRules />}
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
      <Specimen caption="the screen's header — the iOS status bar, ← and the title">
        <Stage width={390}>
          <ScreenHeader title="Routing" />
        </Stage>
      </Specimen>
      <Specimen caption="Settings · Routing under the pointer">
        {phoneStage(<NavGroup ids={PHONE_SECTIONS} hover="routing" />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="the Routing screen · Advanced — My rules: the settings outside the groups, the groups, a group's header, Table: Add rule, the filters, the rows">
        {phoneStage(<PhoneRoutingAdvanced />)}
      </Specimen>
      <Specimen caption="the provider group example-vpn-rules — the reset line, Applies to locked, DNS with its value; Text">
        {phoneStage(<PhoneRoutingAdvanced selected="example-vpn-rules" view="text" />)}
      </Specimen>
      <Specimen caption="one's own group Work — ⋮ open; Table · a long press — two rows selected: the count and Cancel, the actions, the checkboxes">
        {phoneStage(<PhoneRoutingAdvanced selected="work" menu={{}} rules={MOBILE_RULES_SELECTED} />)}
      </Specimen>
      <Specimen caption="one's own group · the rows with their values / the set empty — «Applies to no servers»">
        {phoneStage(
          <Sections>
            <PhoneGroupSection group={groupById('work')} />
            <PhoneGroupSection group={EMPTIED_GROUP} />
          </Sections>,
        )}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="rule · phone — at rest / selected / cleared during a selection / invalid / does not apply on Android / a long value wraps / its geo file is coming / did not come">
        {phoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <PhoneRuleRow type="app" value="Telegram" outcome="proxy" />
            <PhoneRuleRow type="domain" value="youtube.com" outcome="proxy" checked selecting />
            <PhoneRuleRow type="geosite" value="category-ru" outcome="direct" selecting />
            <PhoneRuleRow {...INVALID_RULE} />
            <PhoneRuleRow type="process" value="telegram.exe" outcome="proxy" unsupported={RULE_LEFT_OUT.android} />
            <PhoneRuleRow {...LONG_RULE} />
            <PhoneRuleRow type="geosite" value="category-ads-all" outcome="reject" file="downloading" />
            <PhoneRuleRow type="geosite" value="category-ads-all" outcome="reject" file="failed" />
          </div>,
        )}
      </Specimen>
      <Specimen caption="the Add rule sheet — empty / filled; Edit rule — Delete and Save; the chosen Type — the green of a chosen control, first on the row and not clipped">
        <div style={{ display: 'flex', gap: 16 }}>
          {[<RuleSheet />, <RuleSheet type="geosite" value="category-ru" outcome="direct" />, <RuleSheet edit type="domain" value="youtube.com" outcome="proxy" />].map((sheet, i) => (
            <Stage key={i} width={390} padding={0} style={{ position: 'relative', height: 560, overflow: 'hidden' }}>{sheet}</Stage>
          ))}
        </div>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="rule · the outcome — a server / a group / a chain / no target / AmneziaWG; the name is cut at 128">
        {phoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            {NAMED_RULES.slice(0, 3).map((r, i) => <PhoneRuleRow key={i} {...r} />)}
            <PhoneRuleRow {...NAMED_RULES[4]} />
            <PhoneRuleRow {...NAMED_RULES[5]} />
            <PhoneRuleRow {...NAMED_RULES[0]} unsupported={RULE_LEFT_OUT.awg} />
          </div>,
        )}
      </Specimen>
      <Specimen caption="the Add rule sheet · server, no target chosen — Add inactive / Edit rule with a group; Route to — the provider's servers with ←, its Auto is a group">
        <div style={{ display: 'flex', gap: 16 }}>
          {[<RuleSheet type="domain" value="twitch.tv" outcome="route" />, <RuleSheet edit type="geosite" value="openai" outcome="route" target={ROUTE_TARGETS.group} />, <RouteTargetSheet provider="Example VPN" picked="Auto" />].map((sheet, i) => (
            <Stage key={i} width={390} padding={0} style={{ position: 'relative', height: 560, overflow: 'hidden' }}>{sheet}</Stage>
          ))}
        </div>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K21-phone-routing.rules.md')} />
  </Spec>
);

Object.assign(window, {
  NavRow,
  NavGroup,
  PHONE_SECTIONS,
  PhoneConnection,
  PhoneRuleRow,
  PhoneRulesBar,
  RuleForm,
  RuleSheet,
  PhoneRoutingAdvanced,
});
