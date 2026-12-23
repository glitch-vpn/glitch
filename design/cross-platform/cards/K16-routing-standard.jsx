// Area: settings | K16 · Routing, Standard: the routing mode, the list sections and their entry rows, the ads preset, the
// providers' rules, Priority, the toolbar and the whole Standard column.

// ── Routing · Standard ──

const ROUTING_MODES = [
  { id: 'proxy', label: 'All through VPN' },
  { id: 'direct', label: 'Selected only' },
];

// Each mode keeps its own list: proxy-all lists what bypasses the VPN, direct-all what goes through it.
const LIST_TITLE = { proxy: 'Bypass VPN', direct: 'Through VPN' };

// The four kinds Standard adds, each with its 24 mark and its tag. The user never picks a matcher.
const ENTRY_KIND = {
  site: { icon: 'public', tag: 'Site' },
  app: { icon: 'grid_view', tag: 'App' },
  country: { icon: 'language', tag: 'Country' },
  ip: { icon: 'lan', tag: 'IP address' },
};

function EntryMark({ kind, value, flag, code }) {
  if (kind === 'country') return <CountryMark flag={flag} code={code} />;
  if (kind === 'app') return <AppIcon name={value} size={24} />;
  return <Icon name={ENTRY_KIND[kind].icon} size={16} color="var(--fg)" />;
}

// What a rule says of the geo file it waits for, K17's words for a file: downloading — it is coming; missing — it is
// not there and nothing brings it; failed — the last download gave nothing, the reason from geo.refresh.*. A rule whose
// file is there says nothing.
const GEO_FILE_STATE = {
  downloading: { text: 'Downloading…', style: SET_DESCRIPTION },
  missing: { text: 'Not downloaded yet', style: SET_DESCRIPTION },
  failed: { text: 'The geo database could not be downloaded', style: SET_DANGER },
};
const FILE_TO_FETCH = ['missing', 'failed'];

// An entry's status line. downloading: «Downloading…» with a 4 bar and the size, the words alone until the size is known
// (`total` null); missing, failed: GEO_FILE_STATE, wrapping, never cut; ipOnly: the geo file has
// no category for the country, so only its addresses match; unsupported: the entry is left out of the
// connection, `reason` saying why (RULE_LEFT_OUT); overrides: a provider's rule disagrees and the priority lets this one win.
// `under`: the words, a bar of 24 and the size do not fit one line, so the bar and the size go under the words; nothing
// is cut.
function EntryStatus({ status, reason, done = 12, total = 32, under = false }) {
  if (status === 'downloading' && total !== null) {
    return (
      <div style={{ minHeight: 16, display: 'flex', alignItems: 'center', gap: under ? '4px 8px' : 8, flexWrap: under ? 'wrap' : undefined, minWidth: 0 }}>
        <span style={{ ...SET_DESCRIPTION, ...(under ? { width: '100%' } : { whiteSpace: 'nowrap' }) }}>Downloading…</span>
        <span style={{ flex: 1, minWidth: 24, maxWidth: 160, height: 4, borderRadius: 999, background: 'var(--surface3)', overflow: 'hidden' }}>
          <span style={{ display: 'block', width: `${(done / total) * 100}%`, height: '100%', borderRadius: 999, background: 'var(--accent-green)' }} />
        </span>
        <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{`${done} / ${total} MB`}</span>
      </div>
    );
  }
  if (GEO_FILE_STATE[status]) return <span style={{ ...GEO_FILE_STATE[status].style, minWidth: 0, overflowWrap: 'break-word' }}>{GEO_FILE_STATE[status].text}</span>;
  const line = {
    ipOnly: { text: 'IP only', style: SET_WARNING },
    unsupported: { text: reason, style: SET_DESCRIPTION },
    overrides: { text: 'Overrides Example VPN rule', style: SET_WARNING },
  }[status];
  return <span style={{ ...line.style, ...ONE_LINE }}>{line.text}</span>;
}

// The row every Standard list is made of: a list row, 40 on the desktop and 48 on the phone, 8 taller
// with a second line (LIST_ROW, LIST_ROW_TALL); padding 0 8 0 12, radius 8, gap 12; no fill or ring at
// rest, hover surface2, pressed surface3. A 24 lead column, the content, the trailing control; everything
// sits on the row's centre line. `dim` takes the lead and the first line to 0.4 (an entry left out of the
// connection). `grouped`: the phone's row of an F19 group — padding 0 12, square; the block draws the fill
// and the lines.
const GROUPED_ROW = { padding: '0 12px', borderRadius: 0 };
// A row whose second line may wrap: the room a two-line row has above and below, kept as it grows.
const WRAPPING_ROW = { padding: 'calc((var(--control) - 24px) / 2) 12px' };
const ROW_TINT = { hover: 'var(--surface2)', pressed: 'var(--surface3)' };

function ListRow({ lead, tall = false, grouped = false, state = 'calm', trailing, children, style }) {
  return (
    <div style={{ minHeight: tall ? LIST_ROW_TALL : LIST_ROW, boxSizing: 'border-box', padding: '0 8px 0 12px', borderRadius: 8, background: ROW_TINT[state] || 'transparent', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, flexShrink: 0, ...(grouped ? GROUPED_ROW : null), ...style }}>
      {lead !== undefined && <span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{lead}</span>}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>{children}</div>
      {trailing}
    </div>
  );
}

// The value and its tag on one line: the value in code-s (or the label role for a name), the tag in body-s
// muted after it; `under`: where the two do not fit, the tag goes under the value.
function ValueLine({ value, tag, name = false, dim = 1, under = false }) {
  return (
    <div style={{ display: 'flex', alignItems: 'baseline', gap: under ? '4px 8px' : 8, flexWrap: under ? 'wrap' : undefined, minWidth: 0, opacity: dim }}>
      <span style={{ ...(name ? SET_LABEL : { ...T.codeS, color: 'var(--fg)' }), ...ONE_LINE }}>{value}</span>
      {tag && <span style={{ ...SET_DESCRIPTION, whiteSpace: 'nowrap', flexShrink: 0 }}>{tag}</span>}
    </div>
  );
}

// × 12 in the 32 trailing slot: removes, with an undo toast and no dialog. The slot reaches into the F19
// row's padding, so the glyph ends on the padding like the group's other trailing glyphs.
function RemoveSlot() {
  return (
    <span aria-label="Remove" style={{ width: 32, height: 32, marginRight: -10, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <Icon name="close" size={12} color="var(--muted-fg)" />
    </span>
  );
}

// Refresh, K17's glyph and act, before the row's own control: a row whose file is not there fetches it again. Standard
// has no Geo files row, so the row that needs the file is where a person asks for it.
function RefreshSlot({ status, state }) {
  return FILE_TO_FETCH.includes(status) ? <IconBtn icon="reset" state={state} /> : null;
}

// `refresh`: the state of the row's Refresh.
function EntryRow({ kind, value, flag, code, status, state, under, refresh, ...progress }) {
  const dim = status === 'unsupported' ? 0.4 : 1;
  return (
    <ListRow tall={Boolean(status)} grouped state={state} lead={<span style={{ display: 'flex', opacity: dim }}><EntryMark kind={kind} value={value} flag={flag} code={code} /></span>} trailing={<><RefreshSlot status={status} state={refresh} /><RemoveSlot /></>} style={under ? { padding: '8px 12px' } : status === 'failed' ? WRAPPING_ROW : undefined}>
      <ValueLine value={value} tag={ENTRY_KIND[kind].tag} dim={dim} under={under} />
      {status && <EntryStatus status={status} under={under} {...progress} />}
    </ListRow>
  );
}

const EMPTY_LIST = 'No rules';

// A list's entries are the rows of one F19 block, on the desktop and the phone alike.
function EntryRows({ entries }) {
  if (!entries.length) return <span style={{ ...SET_DESCRIPTION, height: 16 }}>{EMPTY_LIST}</span>;
  return <SettingsGroup>{entries.map((e) => <EntryRow key={`${e.kind}:${e.value}`} {...e} />)}</SettingsGroup>;
}

// The rules a mode cannot show stay untouched; one F1 link to the Mode setting counts them.
function MoreRulesLine({ count = 3 }) {
  return <BtnLink label={`${count} more rules in Advanced mode`} style={{ alignSelf: 'flex-start' }} />;
}

const ADS_PRESET = 'Ads and trackers';

// The preset waits for a geo file as a country does: `status` is GEO_FILE_STATE's, the second line under its label.
function PresetRow({ on = true, status, refresh, ...progress }) {
  return (
    <ListRow tall={Boolean(status)} grouped lead={<Icon name="block" size={16} color="var(--fg)" />} trailing={<><RefreshSlot status={status} state={refresh} /><Toggle on={on} /></>} style={status === 'failed' ? WRAPPING_ROW : undefined}>
      <span style={{ ...SET_LABEL, minWidth: 0, overflowWrap: 'break-word' }}>{ADS_PRESET}</span>
      {status && <EntryStatus status={status} {...progress} />}
    </ListRow>
  );
}

// A provider's rule, read-only: 32 tall on the provider row's columns — the mark, the value and its tag,
// the outcome in its outbound's accent at the end.
function ProviderRuleLine({ kind, value, outcome, flag, code }) {
  return (
    <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
      <span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <EntryMark kind={kind} value={value} flag={flag} code={code} />
      </span>
      <div style={{ flex: 1, minWidth: 0 }}>
        <ValueLine value={value} tag={ENTRY_KIND[kind].tag} />
      </div>
      <span style={{ ...T.bodyS, color: OUTBOUND[outcome].accent, whiteSpace: 'nowrap' }}>{OUTCOME_TAG[outcome]}</span>
    </div>
  );
}

// A provider's group, a thing with its own content: a surface block (one cue, the fill), radius 12 on the
// phone and 8 on the desktop; its head is a list row (the chevron › or ⌄ in the lead column, the name and
// where it applies, the toggle); opened, its rules follow inside the same block, read-only, padding 0 8 8
// 12. In Standard a provider's group applies on its provider's servers alone, so the tag is the same for
// every group (a draft string).
const OWN_SERVERS = 'Its servers only';

function ProviderRuleGroup({ name, on, open = false, rules = [] }) {
  return (
    <div title={name} style={{ borderRadius: 'var(--round-card)', background: 'var(--surface)', display: 'flex', flexDirection: 'column', minWidth: 0, flexShrink: 0 }}>
      <ListRow lead={<Icon name={open ? 'keyboard_arrow_down' : 'arrow_forward_ios'} size={12} color="var(--fg)" />} trailing={<Toggle on={on} />} style={{ paddingRight: 12 }}>
        <ValueLine value={name} tag={OWN_SERVERS} name />
      </ListRow>
      {open && rules.length > 0 && (
        <div style={{ padding: '0 8px 8px 12px', display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          {rules.map((r) => (
            <ProviderRuleLine key={r.value} {...r} />
          ))}
        </div>
      )}
    </div>
  );
}

const PRIORITY_OPTIONS = [
  { id: 'mine', label: 'My rules' },
  { id: 'provider', label: 'Provider rules' },
];

// «Priority»: the position of My rules in the group order, first or last. On the phone's F19 block the
// segmented row is a plate with no ring. The label and the segments share a line while both fit whole;
// when they do not, the segments drop under the label, at the left, and the row grows: neither is cut.
function PriorityRow({ selected = 'mine' }) {
  return (
    <div style={{ boxSizing: 'border-box', minHeight: LIST_ROW, padding: 'calc((var(--control) + 8px - var(--segment)) / 2) 12px', display: 'flex', flexWrap: 'wrap', alignItems: 'center', justifyContent: 'space-between', gap: '8px 12px', minWidth: 0, flexShrink: 0 }}>
      <span style={{ ...SET_LABEL, ...ONE_LINE }}>Priority</span>
      <Segmented options={PRIORITY_OPTIONS} selected={selected} itemWidth={96} plate />
    </div>
  );
}

// The toolbar over Standard's lists. Desktop: one row of 32 — «Add rule» at the left, the routing mode at
// the column's right edge, the segmented row raised to the button's 32 (--control); when both do not fit
// whole the segments drop under «Add rule», at the left, and the toolbar grows: neither is cut. Phone:
// «Add rule» across the column, the routing mode under it at full width; `modeForm` is K14's form where its labels do
// not fit one row.
function RoutingToolbar({ form = 'desktop', mode = 'proxy', modeForm }) {
  if (form === 'phone') {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <BtnSecondary label="Add rule" icon="add" block />
        {modeForm ? <SegmentedForm options={ROUTING_MODES} selected={mode} form={modeForm} /> : <Segmented options={ROUTING_MODES} selected={mode} fill itemWidth={0} />}
      </div>
    );
  }
  return (
    <div style={{ minHeight: 'var(--control)', display: 'flex', flexWrap: 'wrap', alignItems: 'center', justifyContent: 'space-between', gap: '8px 12px', minWidth: 0 }}>
      <BtnSecondary label="Add rule" icon="add" />
      <Segmented options={ROUTING_MODES} selected={mode} itemWidth={128} height="var(--control)" style={{ alignSelf: 'center' }} />
    </div>
  );
}

// Block's rows: the preset first, then the entries, in one F19 block. `adsFile`: PresetRow's status and progress.
function BlockRows({ ads = true, adsFile, block = BLOCK_ENTRIES }) {
  return (
    <SettingsGroup>
      <PresetRow on={ads} {...adsFile} />
      {block.map((e) => <EntryRow key={e.value} {...e} />)}
    </SettingsGroup>
  );
}

// Routing in Standard, desktop tab and phone screen alike: the toolbar, the mode's list, Block (the preset
// first), Provider rules (a row per provider, then Priority), the «more rules» line, and last the DNS
// server (K19's DnsStandard) — Standard has no Connection tab and no DNS of its own. Each list is one
// F19 block, on the desktop as on the phone, and Priority a block of its own under the providers' groups, which keep their own
// surface: a group is a thing with its own content. A provider's group applies on its provider's servers
// alone and the user's rules on all servers; a stored «All servers» is not shown here. `dns`: DnsStandard's
// props.
function StandardRouting({ form = 'desktop', mode = 'proxy', entries = STANDARD_ENTRIES, block = BLOCK_ENTRIES, ads = true, adsFile, providers = STANDARD_PROVIDERS, openProvider = 'glitch', priority = 'mine', more = 3, dns = {}, modeForm }) {
  return (
    <Sections>
      <RoutingToolbar form={form} mode={mode} modeForm={modeForm} />
      <Section title={LIST_TITLE[mode]}>
        <EntryRows entries={entries} />
      </Section>
      <Section title="Block">
        <BlockRows ads={ads} adsFile={adsFile} block={block} />
      </Section>
      <Section title="Provider rules">
        {providers.map((p) => (
          <ProviderRuleGroup key={p.id} {...p} open={openProvider === p.id} />
        ))}
        <SettingsGroup>
          <PriorityRow selected={priority} />
        </SettingsGroup>
      </Section>
      {more > 0 && <MoreRulesLine count={more} />}
      <DnsStandard {...dns} />
    </Sections>
  );
}

Object.assign(window, {
  ROUTING_MODES,
  LIST_TITLE,
  ADS_PRESET,
  ENTRY_KIND,
  GEO_FILE_STATE,
  EntryStatus,
  ROW_TINT,
  ListRow,
  EntryRow,
  EntryRows,
  MoreRulesLine,
  PresetRow,
  ProviderRuleGroup,
  PRIORITY_OPTIONS,
  PriorityRow,
  RoutingToolbar,
  BlockRows,
  StandardRouting,
});
