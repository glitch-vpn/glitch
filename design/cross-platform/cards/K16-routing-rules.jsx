// Area: settings | K16 · Routing, the rules: the table and its rows, a rule's types and its drawer, the toolbar, the text view,
// the Rules section of a group.

// ── The rules table ──

const RULE_COLUMNS = '16px 112px minmax(0, 1fr) 176px 56px';
const RULE_GAP = 16;
const RULE_GRID = { display: 'grid', gridTemplateColumns: RULE_COLUMNS, gap: RULE_GAP, alignItems: 'center' };

function RulesTableHead() {
  return (
    <div style={{ ...RULE_GRID, height: 32, padding: '0 8px', boxShadow: 'inset 0 -1px 0 0 var(--border)' }}>
      {['', 'type', 'value', 'rule', 'actions'].map((h, i) => (
        <span key={i} style={{ ...SET_OVERLINE, textAlign: i === 4 ? 'right' : 'left' }}>{h}</span>
      ))}
    </div>
  );
}

function RuleActions() {
  return (
    <div style={{ display: 'flex', gap: 8, justifyContent: 'flex-end', margin: '-4px 0' }}>
      <span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="delete_forever" size={16} color="var(--danger-fg)" />
      </span>
      <span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="pencil" size={16} color="var(--fg)" />
      </span>
    </div>
  );
}

// Why a rule is left out of the connection (the app's RuleSupportState): the platform has no equivalent
// (notCarried) — a `process:` rule on Android — or its geo file is missing (geoFileMissing). Drafts.
// With AmneziaWG pinned no rule reaches the engine, a named outcome among them (awg). A chain the session's engine
// cannot carry names the chain and the engine (chain; Xray-Core dials a chain over vless, vmess, ss and trojan hops only).
// Drafts.
const RULE_LEFT_OUT = { android: 'Not supported on Android', geoFile: 'Geo file missing', awg: 'Not supported by AmneziaWG', chain: 'Chain not supported by Xray-Core' };

// A rule: 32 tall, padding 8, radius 8, a list row of the Rules section — no fill or ring at rest, surface2
// under the pointer; rows 4 apart, so two checked rows stay two fills. The F3 checkbox, type and
// value in code-s fg, the outcome in its outbound's accent. The value is never cut: it wraps at its
// tokens' edges and the row grows by 16 lines, every other cell staying on the first line. A checked row
// is SELECTED_ROW with no ring, under the pointer too. `message` marks it invalid: a danger ring, and the reason under the row in body-s
// danger, F2's reserved line, written to the budget of the row's width past the checkbox and never cut.
// `unsupported`, the reason a rule is left out (RULE_LEFT_OUT), dims the row to 0.4 and says it under the row
// in muted-fg. `file`, the state of the geo file the rule waits for (GEO_FILE_STATE), stands there in its own words, the
// row neither dimmed nor ringed: the rule is right, its file is not here yet. A named outcome (`outcome` route, its `target`) is written by RuleOutcome; a target that is
// gone comes with its ROUTE_MISSING `message`.
function RuleRow({ type, value, outcome, target, state = 'default', message, checked = false, unsupported = null, file = null }) {
  const row = (
    <div
      style={{
        ...RULE_GRID,
        alignItems: 'start',
        minHeight: 32,
        boxSizing: 'border-box',
        padding: 8,
        borderRadius: 8,
        background: checked ? SELECTED_ROW : ROW_TINT[state] || 'transparent',
        boxShadow: message ? ring('var(--danger)') : 'none',
      }}
    >
      <Checkbox on={checked} />
      <span style={{ ...RULE_CELL, opacity: unsupported ? 0.4 : 1 }}>{type}</span>
      <RuleValue type={type} value={value} style={{ opacity: unsupported ? 0.4 : 1 }} />
      <span style={{ minWidth: 0, display: 'flex' }}>
        <RuleOutcome outcome={outcome} target={target} dim={unsupported ? 0.4 : 1} />
      </span>
      <RuleActions />
    </div>
  );
  const note = message || unsupported || GEO_FILE_STATE[file]?.text;
  if (!note) return row;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
      {row}
      <span style={{ ...(message ? SET_DANGER : file ? GEO_FILE_STATE[file].style : SET_DESCRIPTION), minHeight: 16, padding: '0 8px 0 40px' }}>{note}</span>
    </div>
  );
}

// Rules whose outcome names a server, a provider's group or a chain, among ordinary ones; two targets are
// gone, so their rules block and say so.
const NAMED_RULES = [
  { type: 'domain', value: 'netflix.com', outcome: 'route', target: ROUTE_TARGETS.server },
  { type: 'geosite', value: 'openai', outcome: 'route', target: ROUTE_TARGETS.group },
  { type: 'domain', value: 'bank.example.com', outcome: 'route', target: ROUTE_TARGETS.chain },
  SAMPLE_RULES[0],
  { type: 'domain', value: 'claude.ai', outcome: 'route', target: ROUTE_TARGETS.missing, message: ROUTE_MISSING.server },
  { type: 'ip/cidr', value: '203.0.113.0/24', outcome: 'route', target: ROUTE_TARGETS.chainMissing, message: ROUTE_MISSING.chain },
  SAMPLE_RULES[4],
];

function NoRules() {
  return <span style={{ ...SET_DESCRIPTION, padding: '8px 0' }}>No rules</span>;
}

function RulesTable({ rows = SAMPLE_RULES }) {
  if (!rows.length) return <NoRules />;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <RulesTableHead />
      {rows.map((r, i) => (
        <RuleRow key={i} {...r} />
      ))}
    </div>
  );
}

// The parsed type as the field reads it: 24, padding 0 8, radius 8, code-s; one cue, the surface3 fill,
// no ring. On a selected row, which is surface3 itself (SELECTED_ROW), the chip steps up to border.
function KindChip({ kind, onSelected = false }) {
  return <span style={{ alignSelf: 'center', justifySelf: 'start', height: 24, boxSizing: 'border-box', padding: '0 8px', borderRadius: 8, background: onSelected ? 'var(--border)' : 'var(--surface3)', display: 'inline-flex', alignItems: 'center', ...T.codeS, color: 'var(--fg)', whiteSpace: 'nowrap' }}>{kind}</span>;
}

// The chosen rule type: the F1 secondary's box in the picked green of a control, as a selected filter chip
// (Chip) — accent-bg-green, its ring and its label in accent-green. The ring is inset, so nothing of the
// chosen type stands outside its box for a container's edge to cut.
const PICKED_TYPE = { background: PICKED.fill, boxShadow: ring(PICKED.ring), color: PICKED.text };

// K16 and K21: single-select wrapping F1 secondaries, 8 apart; the chosen one in the picked green (PICKED_TYPE).
function RuleTypeChoices({ selected = 'domain', types = ['domain', 'full', 'keyword', 'regexp', 'geosite', 'geoip', 'ip/cidr', 'process'] }) {
  return (
    <div role="group" aria-label="Type" style={{ display: 'flex', flexWrap: 'wrap', gap: 8, minWidth: 0 }}>
      {types.map((type) => (
        <BtnSecondary key={type} label={type} style={type === selected ? PICKED_TYPE : undefined} />
      ))}
    </div>
  );
}

// «Add rule» and a rule's pencil on the desktop open the F12 drawer holding the phone's form (RuleForm, K21):
// Type, Value and Action, the footer's Add, or Delete and Save for an edit. Route to replaces the drawer's
// content with ← (RouteTargetDrawer), never a second drawer. Closes after Add, Save and Delete.
const DESKTOP_RULE_TYPES = ['domain', 'full', 'keyword', 'regexp', 'geosite', 'geoip', 'ip/cidr', 'app', 'process'];

function RuleDrawer({ edit = false, ...rule }) {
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
    <RightDrawer title={edit ? 'Edit rule' : 'Add rule'} footer={footer}>
      <RuleForm types={DESKTOP_RULE_TYPES} {...rule} />
    </RightDrawer>
  );
}

const VIEW_OPTIONS = [
  { id: 'table', label: 'Table' },
  { id: 'text', label: 'Text' },
];

// `height`: var(--control) on the desktop's Rules toolbar, where every control is 32.
function ViewToggle({ view = 'table', height }) {
  return <Segmented options={VIEW_OPTIONS} selected={view} itemWidth={56} height={height} style={{ alignSelf: 'center' }} />;
}

const RULES_SEARCH_WIDTH = 240;

// The search of the rules toolbar: the F2 search, compact, so every control on the line shares one height;
// a fixed 240 that never gives way.
function ToolbarSearch() {
  return <Field type="search" size="compact" placeholder="Search" style={{ width: RULES_SEARCH_WIDTH, flexShrink: 0 }} />;
}

// The Rules section's head: one 32 line — the overline «Rules», the search, «Table | Text», every control
// 32 (--control) on the line's centre; a primary section, so no chevron. In the table, 8 under it, the F1
// secondary «Add rule» across the column, 8 under it the filter chips or with a selection (no Add rule) «3 selected» and the four actions (each in its outbound's accent,
// Delete in danger), compact at 24, wrapping at the column's edge.
function RulesToolbar({ view = 'table', filter = 'all', selected = 0, filters = RULE_FILTERS }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <div style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <SectionOverline style={{ flex: 1, minWidth: 0 }}>Rules</SectionOverline>
        {view === 'table' && <ToolbarSearch />}
        <ViewToggle view={view} height="var(--control)" />
      </div>
      {view === 'table' && selected === 0 && <BtnSecondary label="Add rule" icon="add" block />}
      {view === 'table' && (
        <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', gap: 8, minWidth: 0 }}>
          {selected > 0 ? (
            <>
              <span style={{ ...SET_LABEL, whiteSpace: 'nowrap' }}>{`${selected} selected`}</span>
              {SELECTION_ACTIONS.map((a) => (
                <Chip key={a.label} label={a.label} tone={a.tone} />
              ))}
            </>
          ) : (
            filters.map((f) => <Chip key={f.id} label={f.label} count={f.count} selected={f.id === filter} />)
          )}
        </div>
      )}
    </div>
  );
}

// The text view: an F2-boxed editor in code 14/20 with a 32 gutter of line numbers in muted-fg; a line
// wraps at its tokens' edges. An erroneous line turns its number danger behind a 2 px danger mark and
// carries its message under it in body-s danger (settings.routing.textView.*), written to the budget of
// the text column and never cut. Cancel and Save follow; Save is disabled while any error stands. Rules with
// a named outcome have no line of text and Save leaves them as they are: `named`, their count, is one body-s
// muted line under the editor (a draft).
const namedInTable = (n) => `${n} ${n === 1 ? 'rule that routes to a server is' : 'rules that route to a server are'} in Table`;

function RulesTextEditor({ lines = TEXT_RULES, errors = TEXT_ERRORS, state = 'focused', named = 0 }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <div style={{ boxSizing: 'border-box', padding: '6px 12px 6px 0', borderRadius: 8, background: 'var(--bg)', boxShadow: ring(state === 'focused' ? 'var(--fg)' : 'var(--strong-muted)'), display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        {lines.map((line, i) => {
          const error = errors[i];
          return (
            <div key={i} style={{ display: 'grid', gridTemplateColumns: '32px minmax(0, 1fr)', columnGap: 8 }}>
              <span style={{ ...T.code, letterSpacing: 0, textAlign: 'right', color: error ? 'var(--danger-fg)' : 'var(--muted-fg)', boxShadow: error ? 'inset 2px 0 0 0 var(--danger)' : 'none', gridRow: error ? 'span 2' : 'auto' }}>{i + 1}</span>
              <span style={{ ...T.code, color: 'var(--fg)', ...TOKEN_WRAP }}>
                {breakAtTokens(line)}
                {state === 'focused' && i === 4 && <Caret />}
              </span>
              {error && <span style={{ ...SET_DANGER, paddingBottom: 4 }}>{error}</span>}
            </div>
          );
        })}
      </div>
      {named > 0 && <span style={SET_DESCRIPTION}>{namedInTable(named)}</span>}
      <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 12 }}>
        <BtnSecondary label="Cancel" />
        <BtnPrimary label="Save" state={Object.keys(errors).length ? 'disabled' : 'calm'} />
      </div>
    </div>
  );
}

// The «Rules» section of Advanced, not a card: the rows lie on the page, as every list of the tab does.
// The head line, then 12 under it the table, or the text editor.
function RulesCard({ view = 'table', rows = SAMPLE_RULES, selected = 0, filters }) {
  return (
    <section data-section="Rules" style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <RulesToolbar view={view} selected={selected} filters={filters} />
      {view === 'text' ? (
        <RulesTextEditor />
      ) : (
        <RulesTable rows={rows} />
      )}
    </section>
  );
}

// The selected group's head over its rules: its header with ⋮, then Applies to, Split tunneling, Geo files
// and DNS as rows of one list with no gap between them. Each shows its value and opens a drawer, so the
// page never grows under a row: Applies to (AppliesToDrawer), Split tunneling (SplitTunnelingDrawer), Geo
// files (GeoFilesDrawer) and DNS (DnsDrawer).
// `menu`: the ⋮ menu open, `profile` a provider's profile state (RoutingGroupHeader), `geoFiles` the Geo files row's value.
function AdvancedGroupHead({ group = groupById('mine'), menu = null, profile, geoFiles }) {
  return (
    <>
      <RoutingGroupHeader group={group} menu={menu} profile={profile} />
      <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        <AppliesToRow group={group} />
        <SplitTunnelingLink />
        <GeoFilesRow value={geoFiles} />
        <DnsSectionRow group={group} />
      </div>
    </>
  );
}

Object.assign(window, {
  NoRules,
  RulesTableHead,
  RULE_LEFT_OUT,
  RuleRow,
  NAMED_RULES,
  RulesTable,
  KindChip,
  RuleTypeChoices,
  DESKTOP_RULE_TYPES,
  RuleDrawer,
  ViewToggle,
  RulesToolbar,
  RulesTextEditor,
  RulesCard,
  AdvancedGroupHead,
});
