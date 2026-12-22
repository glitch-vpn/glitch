// Area: info | K24 · Routing Inspector: a connection's outcome, its colour and the outcome tabs, the toolbar, the table and its
// row, the phone's list. Its rules: K24-inspector.rules.md; the recording is K24-inspector-recording.jsx.

// ── K24: the Routing Inspector ──

// Which outcome a connection had: block and a rejected connection are reject, direct is direct, and
// whatever leaves through a server is proxy — the tags proxy and proxy-N, and a named server, group or chain
// (a rule's «server» outcome, K16), which carries its `target`. The core's own plumbing (dns-out, exitecho)
// has no outcome: no tab but All shows it.
function outcomeOf({ outbound, target }) {
  if (target) return 'proxy';
  if (outbound === 'direct') return 'direct';
  if (outbound === 'block' || outbound === 'reject' || outbound === 'rejected') return 'reject';
  if (/^proxy(-\d+)?$/.test(outbound)) return 'proxy';
  return null;
}

// The core's outbound tag in its K16 colour: proxy and proxy-N accent-green, direct accent-blue, block and
// a rejected connection accent-pink, the core's own plumbing strong-muted. A connection that took a named
// server, group or chain is not coloured: it carries its `target`, written by NamedOutbound.
const outcomeColor = (outbound) => OUTBOUND[outcomeOf({ outbound })]?.accent ?? 'var(--strong-muted)';

// The outcome filter's tabs: the outcome words as the engine writes them, lower case, and «All» before them,
// capitalised — it is the product's word, translated, as the rules filter's «All» is.
const OUTCOME_FILTERS = [
  { id: 'all', label: 'All' },
  { id: 'direct', label: 'direct' },
  { id: 'proxy', label: 'proxy' },
  { id: 'reject', label: 'reject' },
];

const byOutcome = (rows, filter) => (filter === 'all' ? rows : rows.filter((row) => outcomeOf(row) === filter));

// K14's segmented control, one colour, as the log level is: the selected tab is the picked green, the others
// strong-muted, and the outcomes keep their colours on the records under it. It stands at the toolbar's
// control height, 32 on both platforms, its four tabs one width — 72 holds the longest word; on the phone it
// fills its line. `lang` translates «All» alone: the outcomes are the engine's words.
function OutcomeFilter({ selected = 'all', hover = null, fill = false, disabled = false, lang = 'en' }) {
  const options = OUTCOME_FILTERS.map((option) => (option.id === 'all' ? { ...option, label: INSPECTOR_WORDS[lang].all } : option));
  return <Segmented options={options} selected={selected} hover={hover} itemWidth={72} fill={fill} disabled={disabled} height={TOOLBAR_CONTROL} style={{ alignSelf: 'center', flex: fill ? '1 1 0' : undefined }} />;
}

// The Routing Inspector's toolbar: no level — the level drives logs, not the inspector — and the outcome
// filter in the level's place, before the search. The recording (K24, B-0577) takes the place pause held in
// the logs' toolbar, so Clear and Share stand where they stand in Logs: `recording` idle | recording |
// stopped, `time` the time left, `count` what the buffer holds. Before the first recording (idle) Start
// recording already stands in its place, beside how long a recording runs, and the filter, the search, Clear and
// Share, which have nothing to act on, are disabled; the list under them is the plain empty line. The phone
// puts the recording on a line of its own over the filter, the filter on its own line over the search, which
// has its line to itself; Clear and Share are in the screen's header (PhoneInspectorActions).
//
// The desktop's line is the Info page's body, over the table and the details column alike: opening a record's
// details narrows the table, never the toolbar (B-0577). Where the line is short anyway — the interface scale at
// 1.25 or 1.5, a larger system text — `wrap` gives it two lines of 48 (INSPECTOR_SEARCH_MINIMUM says when): the tabs,
// the recording, Clear and Share on the first, at their places at the line's two ends; the search alone across the
// second, over the table it narrows. `clearIcon`, where even the first line is short: Clear keeps its glyph and gives
// up its word, an icon-btn as Share beside it. `lang` en | ru | de: the words, INSPECTOR_WORDS.
function InspectorToolbar({ filter = 'all', filterHover = null, query, phone = false, recording = 'stopped', time, count = SAMPLE_CONNECTIONS.length, lang = 'en', wrap = false, clearIcon = false }) {
  const idle = recording === 'idle';
  const words = INSPECTOR_WORDS[lang];
  const search = <ToolbarSearch placeholder={words.search} value={query} disabled={idle} />;
  const outcomes = <OutcomeFilter selected={filter} hover={filterHover} fill={phone} disabled={idle} lang={lang} />;
  if (phone) {
    return (
      <ToolbarStrip phone>
        <PhoneRecordingLine state={recording} time={time} count={count} />
        <ToolbarLine>{outcomes}</ToolbarLine>
        <ToolbarLine>{search}</ToolbarLine>
      </ToolbarStrip>
    );
  }
  const actionState = idle ? 'disabled' : 'calm';
  const recordingAndActions = (
    <>
      <RecordingControl state={recording} time={time} count={count} lang={lang} />
      {clearIcon ? <IconBtn icon="delete_forever" style={TOOLBAR_ICON_BTN} state={actionState} /> : <BtnSecondary icon="delete_forever" label={words.clear} state={actionState} />}
      <IconBtn icon="share" style={TOOLBAR_ICON_BTN} state={actionState} />
    </>
  );
  if (wrap) {
    return (
      <ToolbarStrip wrap>
        <ToolbarLine>
          {outcomes}
          <span style={{ flex: '1 1 0' }} />
          {recordingAndActions}
        </ToolbarLine>
        <ToolbarLine>{search}</ToolbarLine>
      </ToolbarStrip>
    );
  }
  return (
    <ToolbarStrip>
      {outcomes}
      {search}
      {recordingAndActions}
    </ToolbarStrip>
  );
}

// The search's least width on the desktop's one line: F2's 200 of text (its «Width and wrapping») and the field's 48
// around it — the padding 12 at each end, the glyph 16 and its gap 8. Below it the toolbar takes its second line.
const INSPECTOR_SEARCH_MINIMUM = 248;

// The Inspector lists routes (the person, 2026-11-25). An empty buffer — before the first recording, or just
// cleared — reads «Nothing recorded»; a tab or a search that leaves no route of a buffer that has some reads «No
// routes».
const INSPECTOR_EMPTY = { buffer: 'Nothing recorded', filtered: 'No routes' };

// A list with nothing to show: one line in body muted-fg on the rows' text inset, no illustration, as an empty
// list reads elsewhere (K16 «No rules», K30 «No notifications»). The table's head stays over it. `buffer`: the
// buffer itself is empty, not only what the tab and the search leave.
function NoConnections({ phone = false, buffer = false }) {
  return (
    <div style={{ height: phone ? 48 : 32, boxSizing: 'border-box', padding: phone ? '0 12px' : `0 ${RECORD_PAD}`, display: 'flex', alignItems: 'center', flexShrink: 0 }}>
      <span style={{ ...T.body, color: 'var(--muted-fg)', ...INFO_ONE_LINE }}>{INSPECTOR_EMPTY[buffer ? 'buffer' : 'filtered']}</span>
    </div>
  );
}

// The default widths, before the person drags an edge. The rule is a column only while the engine reports one
// (Mihomo), and it takes the rest, at least 120; without it Host takes the rest. The outbound's 160 holds a server's
// name after its flag («Amsterdam 1 Amsterdam 2», 150; B-0632, a proposal). Beside the details column (780) Host, Source
// and Outbound give way, Host and Source down to 120 and Outbound down to 128, before the rule does.
const INSPECTOR_TEMPLATE = {
  rule: '88px 32px minmax(120px, 152px) minmax(120px, 136px) 64px minmax(128px, 160px) minmax(120px, 1fr)',
  noRule: '88px 32px minmax(120px, 1fr) minmax(120px, 136px) 64px 160px',
};
// `compact` (B-0632, a proposal): the table of the simple window's 688 keeps the phone row's fields — the time, the
// network, the host and the outbound — and the rule where the engine reports one; Source and Inbound are read in the
// record's details (K25). At 688 Host 168, Outbound 160, Rule the rest (160); without the rule Host takes the rest.
const INSPECTOR_COMPACT_TEMPLATE = {
  rule: '88px 32px minmax(120px, 168px) minmax(80px, 160px) minmax(120px, 1fr)',
  noRule: '88px 32px minmax(120px, 1fr) 160px',
};
const INSPECTOR_GAP = 8;
const inspectorTemplate = (rule, compact) => (compact ? INSPECTOR_COMPACT_TEMPLATE : INSPECTOR_TEMPLATE)[rule ? 'rule' : 'noRule'];

// The person sets a column's width by dragging its edge in the head, as in the servers table (K5, K12): K5's handle —
// a 1 × 12 hairline in a 24 hit zone, border at rest, muted-fg under the pointer, fg while dragged — in every gap right
// of Host. The column that takes the rest (Rule, or Host without a rule) has no edge of its own and gives the width;
// Time and Net hold their content's width and have none. The widths are kept on the device between launches, one set
// for both windows, in layout pixels. Least widths: Host, Source and Rule 120, Inbound 64, Outbound 80. The TV draws
// no edges (`resizable` false): the D-pad cannot drag them.
const INSPECTOR_COLUMN_MINIMUMS = { Host: 120, Source: 120, Inbound: 64, Outbound: 80, Rule: 120 };

// `handle` draws one edge in a state, to show it: { column: 'Outbound', state: 'hover' } — the edge before that column.
function InspectorTableHead({ rule = true, compact = false, resizable = true, handle = null }) {
  const shown = compact ? ['Time', 'Net', 'Host', 'Outbound'] : ['Time', 'Net', 'Host', 'Source', 'Inbound', 'Outbound'];
  const columns = rule ? [...shown, 'Rule'] : shown;
  const edged = columns.slice(columns.indexOf('Host') + 1);
  return (
    <div style={{ height: 24, boxSizing: 'border-box', padding: `0 ${RECORD_PAD}`, display: 'grid', gridTemplateColumns: inspectorTemplate(rule, compact), gap: INSPECTOR_GAP, alignItems: 'center', boxShadow: STRIP_LINE, flexShrink: 0 }}>
      {columns.map((label) => (
        <span key={label} style={{ ...INFO_OVERLINE, position: 'relative', alignSelf: 'stretch', display: 'flex', alignItems: 'center', minWidth: 0 }}>
          <span style={INFO_ONE_LINE}>{label}</span>
          {resizable && edged.includes(label) && <ColumnHandle gap={INSPECTOR_GAP} state={handle && handle.column === label ? handle.state : 'rest'} />}
        </span>
      ))}
    </div>
  );
}

// The outbound of a connection that took a named server, group or chain (a rule's «server» outcome, K16):
// the target's name in fg with the glyph the Route to picker gives it — a server its flag, a group vpn_lock
// and its provider's Auto, a chain its servers with arrow_forward 12 muted between, three as «first → … →
// exit» — on one line, cut with an ellipsis; never the proxy, direct or block colours. `text` is the role:
// code-s in a row, code in K25. `stacked` (K25) writes a chain whole, as K16 does: a hop per line, each after
// its number in muted-fg, so the server traffic leaves through is always read.
function NamedOutbound({ target, text = T.codeS, stacked = false }) {
  if (stacked && target.kind === 'chain') {
    return (
      <span style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        {target.hops.map((hop, i) => (
          <span key={i} style={{ minHeight: 20, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
            <span style={{ ...text, color: 'var(--muted-fg)', width: 12, flexShrink: 0 }}>{i + 1}</span>
            <TargetLine target={{ kind: 'server', hops: [hop] }} text={text} dense />
          </span>
        ))}
      </span>
    );
  }
  return (
    <span style={{ display: 'flex', minWidth: 0, overflow: 'hidden' }}>
      <TargetLine target={target} text={text} dense />
    </span>
  );
}

// A connection: 32, padding 0 8, gap 8, radius 12, code-s: the time and network in muted-fg, host:port in
// strong-muted, source and inbound in fg, the outbound tag in its colour — or a named target — the rule in fg.
function InspectorRow({ time, network, host, source, inbound, outbound, target, rule, state = 'default', showRule = true, compact = false }) {
  const cell = (text, color = 'var(--fg)') => <span style={{ ...T.codeS, color, ...INFO_ONE_LINE }}>{text}</span>;
  return (
    <div style={{ height: 32, boxSizing: 'border-box', padding: `0 ${RECORD_PAD}`, borderRadius: 12, display: 'grid', gridTemplateColumns: inspectorTemplate(showRule, compact), gap: INSPECTOR_GAP, alignItems: 'center', flexShrink: 0, ...RECORD_LOOK[state] }}>
      {cell(time, 'var(--muted-fg)')}
      {cell(network, 'var(--muted-fg)')}
      {cell(host, 'var(--strong-muted)')}
      {!compact && cell(source)}
      {!compact && cell(inbound)}
      {target ? <NamedOutbound target={target} /> : cell(outbound, outcomeColor(outbound))}
      {showRule && cell(rule)}
    </div>
  );
}

// `filter`: the outcome tab; `selected` and `hover` count the rows it leaves.
function InspectorTable({ rows = SAMPLE_CONNECTIONS, filter = 'all', selected = null, hover = null, rule = true, compact = false, resizable = true }) {
  const shown = byOutcome(rows, filter);
  return (
    <RecordTable head={<InspectorTableHead rule={rule} compact={compact} resizable={resizable} />}>
      {shown.length ? shown.map((r, i) => <InspectorRow key={i} {...r} showRule={rule} compact={compact} state={rowState(i, selected, hover)} />) : <NoConnections buffer={!rows.length} />}
    </RecordTable>
  );
}

// The phone's list of connections under the outcome tab.
function PhoneInspectorList({ rows = SAMPLE_CONNECTIONS, filter = 'all', selected = null, hover = null }) {
  const shown = byOutcome(rows, filter);
  return (
    <PhoneRecordList>
      {shown.length ? shown.map((r, i) => <PhoneInspectorRow key={i} {...r} state={rowState(i, selected, hover)} />) : <NoConnections phone buffer={!rows.length} />}
    </PhoneRecordList>
  );
}

// The phone's connection: host:port in fg over the time, the network and the outbound in their colours, or
// the named target, which gives way first.
function PhoneInspectorRow({ time, network, host, outbound, target, state = 'default' }) {
  return (
    <PhoneRecord
      state={state}
      top={<span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{host}</span>}
      bottom={
        <>
          <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{time}</span>
          <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{network}</span>
          {target ? <NamedOutbound target={target} /> : <span style={{ ...T.codeS, color: outcomeColor(outbound), whiteSpace: 'nowrap' }}>{outbound}</span>}
        </>
      }
    />
  );
}

// A session in which nothing was rejected: the reject tab has no record to show.
const NOTHING_REJECTED = SAMPLE_CONNECTIONS.filter((connection) => outcomeOf(connection) !== 'reject');
const tableHeight = (rows) => 8 + 24 + 8 + 32 * rows + 8;

XP.specs.K24 = () => (
  <Spec>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="the Routing Inspector toolbar, advanced — the outcome tabs in the log level's place, all (the default); the recording stopped, and in the pause's place the record count and Start recording">
        <Stage platform="desktop" width={ADVANCED_BODY}><InspectorToolbar /></Stage>
      </Specimen>
      <Specimen caption="the toolbar — proxy selected (K14 green), reject under the pointer, the search filled">
        <Stage platform="desktop" width={ADVANCED_BODY}><InspectorToolbar filter="proxy" filterHover="reject" query="telegram" /></Stage>
      </Specimen>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="the table 780 · Mihomo — the Rule column; hover, selected; the outcome — a server, a group, a chain: the target's name in fg with its mark">
          {tableStage(NARROW_TABLE, tableHeight(10), <InspectorTable rows={SAMPLE_CONNECTIONS.slice(0, 10)} hover={3} selected={0} />)}
        </Specimen>
        <Specimen caption="the table 780 · Xray-Core — no rule, and no Rule column">
          {tableStage(NARROW_TABLE, tableHeight(10), <InspectorTable rows={SAMPLE_CONNECTIONS.slice(0, 10)} rule={false} />)}
        </Specimen>
        <Specimen caption="the proxy tab — proxy, proxy-2 and the routes to a named server, group and chain: everything that left through a server">
          {tableStage(NARROW_TABLE, tableHeight(10), <InspectorTable rows={SAMPLE_CONNECTIONS.slice(0, 16)} filter="proxy" />)}
        </Specimen>
        <Specimen caption="the reject tab, no records — the head stays, and under it «No routes» (DRAFT)">
          {tableStage(NARROW_TABLE, tableHeight(1), <InspectorTable rows={NOTHING_REJECTED} filter="reject" />)}
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="the simple window, 688 · the head, the column edges (K5, K12): a hairline in every gap to the right of Host — rest, the Outbound edge under the pointer, the Host edge being dragged (proposal B-0632)">
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            {[null, { column: 'Rule', state: 'hover' }, { column: 'Outbound', state: 'drag' }].map((handle, i) => (
              <Stage key={i} platform="desktop" width={SIMPLE_BODY} padding="8px 16px 0">
                <InspectorTableHead compact handle={handle} />
              </Stage>
            ))}
          </div>
        </Specimen>
        <Specimen caption="688 · Xray-Core — no rule, Host takes the rest; Outbound 160 holds the server's name whole">
          {tableStage(SIMPLE_BODY, tableHeight(6), <InspectorTable rows={SAMPLE_CONNECTIONS.slice(0, 6)} rule={false} compact />)}
        </Specimen>
      </div>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="phone — the header with Clear and Share; the recording's row, the tabs above the search, 358">
        <Stage width={INFO_PHONE_COLUMN + 32}>
          <ScreenHeader title="Routing Inspector" actions={<PhoneInspectorActions />} />
          <InspectorToolbar phone />
        </Stage>
      </Specimen>
      <Specimen caption="the phone's row — calm, hover, selected; the outcome in K16's colour, or the target's name with its mark">
        {infoPhoneStage(
          <PhoneRecordList>
            {SAMPLE_CONNECTIONS.slice(0, 10).map((r, i) => (
              <PhoneInspectorRow key={i} {...r} state={i === 0 ? 'selected' : i === 1 ? 'hover' : 'default'} />
            ))}
          </PhoneRecordList>,
        )}
      </Specimen>
      <Specimen caption="phone — reject with no records: «No routes»">
        <Stage width={INFO_PHONE_COLUMN + 32}>
          <ScreenHeader title="Routing Inspector" actions={<PhoneInspectorActions />} />
          <InspectorToolbar phone filter="reject" />
          <div style={{ padding: '8px 16px' }}>
            <PhoneInspectorList rows={NOTHING_REJECTED} filter="reject" />
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={2} rules={rulesFrom('cards/K24-inspector.rules.md')} />
    <InspectorRecordingSpecimens />
    <SpecRules columns={3} rules={rulesFrom('cards/K24-inspector-recording.rules.md')} />
  </Spec>
);

Object.assign(window, {
  outcomeOf,
  outcomeColor,
  OUTCOME_FILTERS,
  OutcomeFilter,
  InspectorToolbar,
  INSPECTOR_SEARCH_MINIMUM,
  NoConnections,
  InspectorTableHead,
  NamedOutbound,
  InspectorRow,
  InspectorTable,
  PhoneInspectorList,
  PhoneInspectorRow,
});
