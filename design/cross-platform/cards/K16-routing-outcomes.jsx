// Area: settings | K16 · Routing, the outcomes: the outbounds and their selector and chip, a rule's named outcome — a server, a
// provider's group, a chain — and the picker it opens, Catch All, the disclosure row, the Split tunneling link.

// Each outbound's colours (rule-out, 1:2233): its accent fills the selected segment, its accent-bg tints
// it otherwise; the table writes the outcome in the accent.
const OUTBOUND = {
  proxy: { accent: 'var(--accent-green-fg)', tint: 'var(--accent-bg-green)' },
  direct: { accent: 'var(--accent-blue-fg)', tint: 'var(--accent-bg-blue)' },
  reject: { accent: 'var(--accent-pink-fg)', tint: 'var(--accent-bg-pink)' },
  // The «server» segment: a named outcome still goes through the VPN, so the selector gives it proxy's
  // colours. The target itself is written in fg with its glyph (TargetName, TargetLine).
  route: { accent: 'var(--accent-green-fg)', tint: 'var(--accent-bg-green)' },
};

// The word a segment shows where it is not the outbound's own id. Draft.
const OUTCOME_WORD = { route: 'server' };

const RULE_OUTBOUNDS = ['reject', 'direct', 'proxy'];
const APP_OUTBOUNDS = ['direct', 'proxy'];
// A rule that matches traffic may name its server, group or chain; an `app:` or `process:` rule may not.
const NAMED_RULE_OUTBOUNDS = [...RULE_OUTBOUNDS, 'route'];
const outcomesFor = (kind) => (kind === 'app' ? APP_OUTBOUNDS : kind === 'process' ? RULE_OUTBOUNDS : NAMED_RULE_OUTBOUNDS);

// `focus`: the keyboard is on this segment — the F1 ring outside it, 2px accent-blue at offset 2, drawn over
// its neighbours with its 2px gap painted bg, so the ring stands apart from a fill of the same blue: the
// selected direct's own, or a neighbour's.
function OutboundSegment({ outcome, on, first, last, height = 24, focus = false }) {
  const look = OUTBOUND[outcome];
  return (
    <span
      role="radio"
      aria-checked={on}
      style={{
        position: 'relative',
        zIndex: focus ? 1 : 0,
        ...(focus ? { ...FOCUS_OUTLINE, boxShadow: '0 0 0 2px var(--bg)' } : null),
        height,
        boxSizing: 'border-box',
        padding: '0 8px',
        display: 'flex',
        alignItems: 'center',
        background: on ? look.accent : look.tint,
        color: on ? 'var(--bg)' : 'var(--fg)',
        borderRadius: `${first ? 8 : 0}px ${last ? 8 : 0}px ${last ? 8 : 0}px ${first ? 8 : 0}px`,
        ...T.label,
        whiteSpace: 'nowrap',
      }}
    >
      {OUTCOME_WORD[outcome] || outcome}
    </span>
  );
}

// rule-out-selector: the outbounds side by side, 24 tall, padding 0 8, label 14/20, the row rounded 8.
// Unselected segments are tinted their outbound's accent-bg with fg text (Figma's binding); the selected
// one is filled with its accent and set in bg. options: reject / direct / proxy for a rule, direct / proxy
// for Catch All, the split-tunneling rule type and every app rule (routingRules.appCannotReject).
// `height` 32 beside a 32 field, so the row keeps one height. `focus`: the outcome the keyboard is on.
function OutboundSelector({ options = RULE_OUTBOUNDS, selected = null, height = 24, focus = null }) {
  return (
    <div role="radiogroup" data-ctl="segmented" style={{ display: 'inline-flex', alignSelf: 'center', flexShrink: 0 }}>
      {options.map((o, i) => (
        <OutboundSegment key={o} outcome={o} on={o === selected} first={i === 0} last={i === options.length - 1} height={height} focus={o === focus} />
      ))}
    </div>
  );
}

// The selector whose labels do not fit one row, in even rows or a column (K14, SegmentedForm), in the outbounds' colours.
function OutboundForm({ form, options, selected = 'direct', height = 32, ...props }) {
  const look = (option, on) => ({ background: on ? OUTBOUND[option.id].accent : OUTBOUND[option.id].tint, color: on ? 'var(--bg)' : 'var(--fg)' });
  return <SegmentedForm outbound form={form} options={options} selected={selected} height={height} look={look} {...props} />;
}

// The Russian labels of a rule's Action, the longest of the six languages, and the English ones.
const ACTION_RU = [{ id: 'reject', label: 'Блокировка' }, { id: 'direct', label: 'Напрямую' }, { id: 'proxy', label: 'Прокси' }, { id: 'route', label: 'Сервер' }];
const ACTION_EN = [{ id: 'reject', label: 'Block' }, { id: 'direct', label: 'Direct' }, { id: 'proxy', label: 'Proxy' }, { id: 'route', label: 'Server' }];

function OutboundFormSpecimens() {
  const onSheet = (width, child) => stageFor(width + 24, <div style={{ ...CARD, padding: 12 }}>{child}</div>, 0);
  return (
    <React.Fragment>
      <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Action whose labels do not fit · 1.4, Russian — even rows, 2 and 2: 81">{onSheet(328, <OutboundForm form="rows" options={ACTION_RU} textSize={1.4} />)}</Specimen>
        <Specimen caption="2.0, English — even rows: 105">{onSheet(328, <OutboundForm form="rows" options={ACTION_EN} textSize={2} />)}</Specimen>
        <Specimen caption="2.0, Russian — «Блокировка» passes its cell, the column: 243">{onSheet(328, <OutboundForm form="column" options={ACTION_RU} textSize={2} />)}</Specimen>
        <Specimen caption="1.4 in a column of 260, Russian — the column: 195">{onSheet(260, <OutboundForm form="column" options={ACTION_RU} textSize={1.4} />)}</Specimen>
      </div>
      <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Proxy pressed — the fill holds, as in one row">{onSheet(328, <OutboundForm form="rows" options={ACTION_RU} textSize={1.4} press="proxy" />)}</Specimen>
        <Specimen caption="Direct focused — the one row's ring, over the neighbours">{onSheet(328, <OutboundForm form="rows" options={ACTION_RU} textSize={1.4} focus="direct" />)}</Specimen>
        <Specimen caption="Disabled, 0.4 — no screen disables it today">{onSheet(328, <OutboundForm form="rows" options={ACTION_RU} textSize={1.4} disabled />)}</Specimen>
      </div>
    </React.Fragment>
  );
}

// A rule's outbound on its own: one unselected segment, rounded 8 (the phone's rule card).
function OutboundChip({ outcome }) {
  return <OutboundSegment outcome={outcome} on={false} first last />;
}

// ── Named outcomes: a server, a group, a chain (B-0182) ──

// What a rule's named outcome may be (B-0177): a server — a provider's or the user's own; a group — a
// provider's balancer, its Auto; a chain of 2 to 3 servers, the last of which exits. A provider's
// profile names its own servers in `routes`, and each reads as a server. A target that is gone blocks what
// the rule matches, and the rule says so (`missing`).
const ROUTE_TARGETS = {
  server: { kind: 'server', hops: [{ flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', provider: 'Example VPN', ping: 87 }] },
  group: { kind: 'group', provider: 'Example VPN' },
  chain: { kind: 'chain', hops: [{ flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', provider: 'Example VPN', ping: 87 }, { flag: 'de', name: 'Sindre Germany', provider: 'SecureNet VPN', ping: 320 }] },
  missing: { kind: 'server', hops: [{ name: 'Ragadas Helsinki 4', missing: true }] },
  chainMissing: { kind: 'chain', hops: [{ flag: 'nl', name: 'Amsterdam 1 Amsterdam 2' }, { name: 'Abred New York', missing: true }] },
};
// The reason under a rule whose target is gone: it blocks until the target returns or the rule changes.
// Drafts.
const ROUTE_MISSING = { server: 'Server not found, traffic blocked', chain: 'Chain server not found, traffic blocked' };
const CHAIN_MAX = 3;
const groupLabel = (target) => `${target.provider} Auto`;

// One hop or server as a rule writes it: the flag 16 × 12 and the name in code-s fg, one line with an
// ellipsis (F7); a server that is gone takes warning 12 in the flag's place and danger.
function TargetName({ hop }) {
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap: 4, minWidth: 0, height: 16 }}>
      {hop.missing ? (
        <span style={{ width: 16, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name="warning" size={12} color="var(--danger-fg)" />
        </span>
      ) : (
        <Flag code={hop.flag} />
      )}
      <span style={{ ...T.codeS, color: hop.missing ? 'var(--danger-fg)' : 'var(--fg)', ...ONE_LINE }}>{hop.name}</span>
    </span>
  );
}

// A rule's outcome, as the table and the phone's row write it: an outbound's word in its accent; a named
// outcome in fg with its glyph, as everywhere a target is named — a server by its flag and name, a group as
// its provider's Auto after vpn_lock 12, a chain as its hops one per 16 line, each after its number in
// code-s muted, so the row grows by a line per hop past the first.
function RuleOutcome({ outcome, target, dim = 1 }) {
  if (outcome !== 'route') return <span style={{ ...RULE_CELL, color: OUTBOUND[outcome].accent, opacity: dim }}>{outcome}</span>;
  if (target.kind === 'group') {
    return (
      <span style={{ display: 'flex', alignItems: 'center', gap: 4, minWidth: 0, height: 16, opacity: dim }}>
        <span style={{ width: 16, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name="vpn_lock" size={12} color="var(--fg)" />
        </span>
        <span style={{ ...T.codeS, color: 'var(--fg)', ...ONE_LINE }}>{groupLabel(target)}</span>
      </span>
    );
  }
  if (target.kind === 'chain') {
    return (
      <span style={{ display: 'flex', flexDirection: 'column', minWidth: 0, opacity: dim }}>
        {target.hops.map((hop, i) => (
          <span key={i} style={{ display: 'flex', alignItems: 'center', gap: 4, minWidth: 0 }}>
            <span style={{ ...T.codeS, color: 'var(--muted-fg)', width: 8, flexShrink: 0 }}>{i + 1}</span>
            <TargetName hop={hop} />
          </span>
        ))}
      </span>
    );
  }
  return (
    <span style={{ display: 'flex', minWidth: 0, opacity: dim }}>
      <TargetName hop={target.hops[0]} />
    </span>
  );
}

// The named outcome inside a control, on one line: a server by its flag and name, a group as its
// provider's Auto, a chain's hops with arrow_forward 12 muted between them; names in fg, cut with an
// ellipsis (F7). `text` is the names' role, body in a control; `dense` sets it in a table's cell or a
// record's line (K24) — vpn_lock 12 in the flag's 16 slot, the parts 4 apart, and a chain of three as its
// first and last servers with «…» in muted-fg between them.
function TargetLine({ target, text = T.body, dense = false }) {
  const gap = dense ? 4 : 8;
  const name = (label) => <span style={{ ...text, color: 'var(--fg)', ...ONE_LINE }}>{label}</span>;
  const hops = dense && target.hops && target.hops.length > 2 ? [target.hops[0], null, target.hops[target.hops.length - 1]] : target.hops;
  if (target.kind === 'group') {
    return (
      <span style={{ display: 'flex', alignItems: 'center', gap, minWidth: 0 }}>
        {dense ? (
          <span style={{ width: 16, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
            <Icon name="vpn_lock" size={12} />
          </span>
        ) : (
          <Icon name="vpn_lock" size={16} />
        )}
        {name(groupLabel(target))}
      </span>
    );
  }
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap, minWidth: 0, overflow: 'hidden' }}>
      {hops.map((hop, i) => (
        <React.Fragment key={i}>
          {i > 0 && <Icon name="arrow_forward" size={12} color="var(--muted-fg)" />}
          {hop ? (
            <span style={{ display: 'flex', alignItems: 'center', gap, minWidth: 0 }}>
              <Flag code={hop.flag} />
              {name(hop.name)}
            </span>
          ) : (
            <span style={{ ...text, color: 'var(--muted-fg)', flexShrink: 0 }}>…</span>
          )}
        </React.Fragment>
      ))}
    </span>
  );
}

// The rule's target, once its outcome is «server»: the K14 select's box (bg, the strong-muted ring, fg under
// the pointer), the control's height — 32 on the desktop, 40 on the phone — the target on one line and
// arrow_forward_ios 12 muted: it opens the picker (Route to), in a drawer on the desktop and in place of the
// rule's sheet on the phone. Empty, «Choose a server» in muted-fg, and the rule cannot be added yet.
function RouteTarget({ target = null, state = 'calm', style }) {
  return (
    <div
      role="button"
      data-ctl="field"
      style={{
        height: 'var(--control)',
        boxSizing: 'border-box',
        padding: '0 12px',
        borderRadius: 8,
        background: 'var(--bg)',
        boxShadow: SELECT_RING[state] || SELECT_RING.calm,
        display: 'flex',
        alignItems: 'center',
        gap: 8,
        minWidth: 0,
        ...style,
      }}
    >
      <span style={{ flex: 1, minWidth: 0, display: 'flex' }}>
        {target ? <TargetLine target={target} /> : <span style={{ ...T.body, color: 'var(--muted-fg)', ...ONE_LINE }}>Choose a server</span>}
      </span>
      <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />
    </div>
  );
}

// One hop of a chain: its number in code-s muted in a 12 column, the server as the home's select-server-btn
// on a surface2 plate (Change on the desktop, › on the phone; a tap picks it as Home picks one, servers only,
// a server already in the chain at 0.4), and × — an F1 ghost icon-btn — that removes it, disabled while the
// chain holds only its two. An empty hop is the same plate with «Choose a server» in muted-fg.
function ChainHop({ index, hop, removable = true, phone = false }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', width: 12, textAlign: 'right', flexShrink: 0 }}>{index}</span>
      <div style={{ flex: 1, minWidth: 0 }}>
        {hop ? (
          <SelectServerBtn variant={phone ? 'mobile' : 'desktop'} title={hop.name} flag={`${FLAG_DIR}${hop.flag}.png`} provider={hop.provider} hasPing={hop.ping !== undefined} style={{ background: 'var(--surface2)' }} />
        ) : (
          <div style={{ height: 56, boxSizing: 'border-box', padding: '8px 12px', borderRadius: 'var(--round-card)', background: 'var(--surface2)', display: 'flex', alignItems: 'center', gap: 12 }}>
            <span style={{ ...T.body, color: 'var(--muted-fg)', flex: 1 }}>Choose a server</span>
            {phone ? (
              <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />
              </span>
            ) : (
              <BtnSecondary label="Choose" />
            )}
          </div>
        )}
      </div>
      <IconBtn icon="close" state={removable ? 'calm' : 'disabled'} />
    </div>
  );
}

// The chain: its hops 8 apart, in the order traffic takes them; under them, while it holds fewer than three,
// the F1 link «Add server»; then one body-s muted line saying that traffic passes through the servers in order and exits at the last. Drafts.
function ChainEditor({ hops = ROUTE_TARGETS.chain.hops, phone = false }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        {hops.map((hop, i) => (
          <ChainHop key={i} index={i + 1} hop={hop} removable={hops.length > 2} phone={phone} />
        ))}
      </div>
      {hops.length < CHAIN_MAX && <BtnLink label="Add server" icon="add" style={{ alignSelf: 'flex-start', marginLeft: 20 }} />}
      <span style={{ ...SET_DESCRIPTION, paddingLeft: 20 }}>Traffic goes through each server in order and exits at the last</span>
    </div>
  );
}

const TARGET_TABS = [
  { id: 'server', label: 'Server' },
  { id: 'chain', label: 'Chain' },
];
const ROUTE_TO = 'Route to';

// The picker's body. `tab` server: the K14 segments «Server | Chain» across the width, 12 under them the
// home's choose-provider (K10) without Auto across all providers, which a route cannot name; a provider
// leads on to its servers (`provider`), where its Auto is the group and each server a server, as Home's
// second step, with no subscription summary. `tab` chain: the segments and the chain.
function RouteTargetBody({ tab = 'server', provider = null, picked = null, hops, phone = false }) {
  if (tab === 'server' && provider) {
    return <ServerList provider={provider} summary={null} selected={picked} />;
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <Segmented options={TARGET_TABS} selected={tab} fill />
      {tab === 'chain' ? <ChainEditor hops={hops} phone={phone} /> : <ProviderList auto={false} selected={picked} />}
    </div>
  );
}

// A chain is confirmed by Done (F1 secondary across the footer, disabled until two hops are set); a server or
// a group is taken on the tap that picks it, and the container goes back to the rule.
const chainFooter = (hops = ROUTE_TARGETS.chain.hops) => <BtnSecondary label="Done" block state={hops.filter(Boolean).length >= 2 ? 'calm' : 'disabled'} />;

// The rule drawer's Route to step on the desktop, opened from the form's target: ← back to the form; a
// provider's servers replace the providers under ← and the provider's name.
function RouteTargetDrawer({ tab = 'server', provider = null, picked = null, hops }) {
  return (
    <RightDrawer title={provider || ROUTE_TO} back footer={tab === 'chain' ? chainFooter(hops) : null}>
      <RouteTargetBody tab={tab} provider={provider} picked={picked} hops={hops} />
    </RightDrawer>
  );
}

// The phone: the picker replaces the rule's sheet content under ←, which goes back to the rule (F6, a step
// deeper); a provider's servers replace the providers the same way.
function RouteTargetSheet({ tab = 'server', provider = null, picked = null, hops }) {
  return (
    <Sheet title={provider || ROUTE_TO} back close={false} maxHeight={PHONE_SHEET_MAX} footer={tab === 'chain' ? chainFooter(hops) : null}>
      <RouteTargetBody tab={tab} provider={provider} picked={picked} hops={hops} phone />
    </Sheet>
  );
}

const CATCH_ALL = 'Catch All';

// Catch All over Advanced Routing's columns: 40, the label, the selector at the column's edge. The phone
// draws it as a row of the block over the groups (UngroupedSettings).
function CatchAllRow({ selected = 'proxy' }) {
  return (
    <div style={{ height: 40, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
      <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{CATCH_ALL}</span>
      <OutboundSelector options={APP_OUTBOUNDS} selected={selected} />
    </div>
  );
}

// The F19 trailing glyph of a desktop row: 12 in muted-fg, ending on the row's padding.
const DISCLOSURE_GLYPH = { link: 'arrow_forward_ios', collapsed: 'keyboard_arrow_down', expanded: 'keyboard_arrow_up' };

// A desktop row that opens elsewhere or expands in place (Split tunneling, Geo files): 40 (LIST_ROW),
// padding 0 12, radius 8, no fill or ring at rest — hover surface2, pressed surface3; the lead icon 16
// in a 24 slot, the label in row-title, the trailing glyph. The rows of one section stand with no gap.
// kind: link | collapsed | expanded. The phone draws the same entry as an F19 group row.
// `value`: what the row holds, in body muted-fg before the glyph (Applies to). `control`: a row that
// neither opens nor expands carries its control in the glyph's place, `kind` null (a locked field).
function DisclosureRow({ icon, title, kind = 'link', value, control, state = 'calm' }) {
  return (
    <div style={{ height: LIST_ROW, boxSizing: 'border-box', padding: '0 12px', borderRadius: 8, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, flexShrink: 0, background: ROW_TINT[state] || 'transparent' }}>
      <span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name={icon} size={16} color="var(--fg)" />
      </span>
      <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{title}</span>
      {value && <span style={{ ...T.body, color: 'var(--muted-fg)', ...ONE_LINE, minWidth: 0 }}>{value}</span>}
      {control}
      {kind && <Icon name={DISCLOSURE_GLYPH[kind]} size={12} color="var(--muted-fg)" />}
    </div>
  );
}

const SPLIT_TUNNELING = { icon: 'category_search', title: 'Split tunneling' };

// Split tunneling opens its drawer (desktop) or sheet (phone): a row of the group's section. `phone`: an
// F19 group row, for the block that holds it.
function SplitTunnelingLink({ phone = false, state }) {
  if (phone) return <SettingsGroupRow icon={SPLIT_TUNNELING.icon} label={SPLIT_TUNNELING.title} trail="link" state={state} />;
  return <DisclosureRow icon={SPLIT_TUNNELING.icon} title={SPLIT_TUNNELING.title} state={state} />;
}

Object.assign(window, {
  OUTBOUND,
  RULE_OUTBOUNDS,
  APP_OUTBOUNDS,
  NAMED_RULE_OUTBOUNDS,
  outcomesFor,
  OutboundSelector,
  OutboundForm,
  OutboundFormSpecimens,
  OutboundChip,
  ROUTE_TARGETS,
  ROUTE_MISSING,
  RuleOutcome,
  TargetLine,
  RouteTarget,
  ChainHop,
  ChainEditor,
  RouteTargetBody,
  chainFooter,
  RouteTargetDrawer,
  RouteTargetSheet,
  CATCH_ALL,
  CatchAllRow,
  DisclosureRow,
  SplitTunnelingLink,
});
