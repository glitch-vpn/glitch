// Cross-platform app — K16, routing: outbounds and the shared rows, Standard with its list sections and
// the Add rule wizard, Advanced with the ordered groups, and the rules table and its text view.

// ── K16: routing ──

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

// A rule's outbound on its own: one unselected segment, rounded 8 (the phone's rule card).
function OutboundChip({ outcome }) {
  return <OutboundSegment outcome={outcome} on={false} first last />;
}

// ── Named outcomes: a server, a group, a chain (B-0182) ──

// What a rule's named outcome may be (B-0177): a server — a provider's or the user's own; a group — a
// provider's balancer, its Auto; a chain of 2 to 3 servers, the last of which exits. A provider's own rule
// `proxy:<name>` names a server of that provider and reads as a server. A target that is gone blocks what
// the rule matches, and the rule says so (`missing`).
const ROUTE_TARGETS = {
  server: { kind: 'server', hops: [{ flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', provider: 'Glitch VPN', ping: 87 }] },
  group: { kind: 'group', provider: 'Glitch VPN' },
  chain: { kind: 'chain', hops: [{ flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', provider: 'Glitch VPN', ping: 87 }, { flag: 'de', name: 'Sindre Germany', provider: 'SecureNet VPN', ping: 320 }] },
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
          <SelectServerBtn variant={phone ? 'mobile' : 'desktop'} title={hop.name} flag={`${FLAG_DIR}${hop.flag}.png`} provider={hop.provider} ping={hop.ping} style={{ background: 'var(--surface2)' }} />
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

// ── Shared small pieces ──

// A section of a settings page: the overline title (and an optional control on its line), 12, then the
// rows `gap` apart (8; a desktop list passes LIST_GAP, 0). Sections stand 24 apart; nothing inside them
// is a further card.
function Section({ title, trailing, gap = 8, children, style }) {
  return (
    <section data-section={title} style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0, ...style }}>
      <div style={{ minHeight: 16, display: 'flex', alignItems: 'center', gap: 12 }}>
        <SectionOverline style={{ flex: 1, minWidth: 0 }}>{title}</SectionOverline>
        {trailing}
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap, minWidth: 0 }}>{children}</div>
    </section>
  );
}

// A page of sections, 24 apart.
function Sections({ children, style }) {
  return <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0, ...style }}>{children}</div>;
}

// A chip: the compact control's height — 32 on the phone, 24 on the desktop (--control-compact) — padding
// 0 12 (desktop 0 8), radius 8, the border ring, the label in label-s (the F1 compact secondary's look).
// `count` follows in code-s. Selected is the picked green; `tone` colours the label (the action bar's
// outbounds, Delete).
function Chip({ label, count, selected = false, tone }) {
  const color = selected ? PICKED.text : tone || 'var(--fg)';
  return (
    <span
      role="button"
      data-ctl="chip"
      aria-pressed={selected || undefined}
      style={{
        height: 'var(--control-compact)',
        boxSizing: 'border-box',
        padding: '0 var(--control-pad-compact)',
        borderRadius: 8,
        display: 'inline-flex',
        alignItems: 'center',
        gap: 8,
        flexShrink: 0,
        background: selected ? PICKED.fill : 'transparent',
        boxShadow: ring(selected ? PICKED.ring : 'var(--border)'),
        color,
      }}
    >
      <span style={{ ...T.labelS, whiteSpace: 'nowrap' }}>{label}</span>
      {count != null && <span style={{ ...T.codeS, color: selected ? PICKED.text : 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{count}</span>}
    </span>
  );
}

// One choice of a set, as a row: 48 on the phone and 40 on the desktop (LIST_ROW), padding 0 12, radius
// 12, no ring — a list row has a hover fill only; the F3 radio first, then an optional 24 lead (an icon, a
// flag), the label in the row-title role. The radio is what says the row is a choice to tap, since the row
// has no ring. The radio alone says which is picked: the selected row keeps the row's look, with no
// green fill, ring or label, so a choice does not shout louder than the setting it belongs to. A choice
// that cannot be taken is 0.4 and says why in body-s muted at its end.
// `description`: a second line under the label, body-s muted-fg, which makes the row LIST_ROW_TALL and
// wraps rather than cut. `mark` 'checkbox' leads with the F3 checkbox instead: one of several choices that
// are ticked together (where a group applies). `grouped`: a row of an F19 block — square, the block draws the
// fill and the lines.
function ChoiceRow({ label, description, lead, selected = false, disabled = false, hint, mark = 'radio', grouped = false }) {
  const text = <span style={{ ...SET_LABEL, color: 'var(--fg)', opacity: disabled ? 0.4 : 1, flex: 1, ...ONE_LINE }}>{label}</span>;
  const Mark = mark === 'checkbox' ? Checkbox : Radio;
  return (
    <div
      role={mark}
      aria-checked={selected}
      aria-disabled={disabled || undefined}
      style={{
        minHeight: description ? LIST_ROW_TALL : LIST_ROW,
        boxSizing: 'border-box',
        padding: description ? '8px 12px' : '0 12px',
        borderRadius: grouped ? 0 : 12,
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        minWidth: 0,
        flexShrink: 0,
        background: 'transparent',
      }}
    >
      <Mark on={selected} state={disabled ? 'disabled' : 'calm'} />
      {lead &&<span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, opacity: disabled ? 0.4 : 1 }}>{lead}</span>}
      {description ? (
        <span style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
          {text}
          <span style={{ ...SET_DESCRIPTION, opacity: disabled ? 0.4 : 1 }}>{description}</span>
        </span>
      ) : text}
      {hint && <span style={{ ...SET_DESCRIPTION, whiteSpace: 'nowrap' }}>{hint}</span>}
    </div>
  );
}

// options: [{ id, label, description, lead, disabled, hint }]. Rows 8 apart on the phone, 0 on the desktop;
// `grouped` puts them in one F19 block, divided by its lines.
function ChoiceList({ options, selected, grouped = false }) {
  if (grouped) {
    return (
      <SettingsGroup>
        {options.map((o) => (
          <ChoiceRow key={o.id} grouped label={o.label} description={o.description} lead={o.lead} selected={o.id === selected} disabled={o.disabled} hint={o.hint} />
        ))}
      </SettingsGroup>
    );
  }
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {options.map((o) => (
        <ChoiceRow key={o.id} label={o.label} description={o.description} lead={o.lead} selected={o.id === selected} disabled={o.disabled} hint={o.hint} />
      ))}
    </div>
  );
}

// A country's mark, 24 × 16: its flag, or with no flag in assets/images/flags its ISO code in micro on a
// surface3 plate of the same size.
function CountryMark({ flag, code }) {
  if (flag) return <Flag code={flag} width={24} />;
  return (
    <span style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <span style={{ ...T.micro, color: 'var(--fg)' }}>{code}</span>
    </span>
  );
}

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

// An entry's status line. downloading: «Downloading…» with a 4 bar and the size; ipOnly: the geo file has
// no category for the country, so only its addresses match; unsupported: the entry is left out of the
// connection, `reason` saying why (RULE_LEFT_OUT); overrides: a provider's rule disagrees and the priority lets this one win.
function EntryStatus({ status, reason, done = 12, total = 32 }) {
  if (status === 'downloading') {
    return (
      <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <span style={{ ...SET_DESCRIPTION, whiteSpace: 'nowrap' }}>Downloading…</span>
        <span style={{ flex: 1, minWidth: 24, maxWidth: 160, height: 4, borderRadius: 999, background: 'var(--surface3)', overflow: 'hidden' }}>
          <span style={{ display: 'block', width: `${(done / total) * 100}%`, height: '100%', borderRadius: 999, background: 'var(--accent-green)' }} />
        </span>
        <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{`${done} / ${total} MB`}</span>
      </div>
    );
  }
  const line = {
    ipOnly: { text: 'IP only', style: SET_WARNING },
    unsupported: { text: reason, style: SET_DESCRIPTION },
    overrides: { text: 'Overrides Glitch VPN rule', style: SET_WARNING },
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
const ROW_TINT = { hover: 'var(--surface2)', pressed: 'var(--surface3)' };

function ListRow({ lead, tall = false, grouped = false, state = 'calm', trailing, children, style }) {
  return (
    <div style={{ height: tall ? LIST_ROW_TALL : LIST_ROW, boxSizing: 'border-box', padding: '0 8px 0 12px', borderRadius: 8, background: ROW_TINT[state] || 'transparent', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, flexShrink: 0, ...(grouped ? GROUPED_ROW : null), ...style }}>
      {lead !== undefined && <span style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{lead}</span>}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>{children}</div>
      {trailing}
    </div>
  );
}

// The value and its tag on one line: the value in code-s (or the label role for a name), the tag in body-s
// muted after it.
function ValueLine({ value, tag, name = false, dim = 1 }) {
  return (
    <div style={{ display: 'flex', alignItems: 'baseline', gap: 8, minWidth: 0, opacity: dim }}>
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

function EntryRow({ kind, value, flag, code, status, state, ...progress }) {
  const dim = status === 'unsupported' ? 0.4 : 1;
  return (
    <ListRow tall={Boolean(status)} grouped state={state} lead={<span style={{ display: 'flex', opacity: dim }}><EntryMark kind={kind} value={value} flag={flag} code={code} /></span>} trailing={<RemoveSlot />}>
      <ValueLine value={value} tag={ENTRY_KIND[kind].tag} dim={dim} />
      {status && <EntryStatus status={status} {...progress} />}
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

function PresetRow({ on = true }) {
  return (
    <ListRow grouped lead={<Icon name="block" size={16} color="var(--fg)" />} trailing={<Toggle on={on} />}>
      <span style={{ ...SET_LABEL, ...ONE_LINE }}>{ADS_PRESET}</span>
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

const STANDARD_ENTRIES = [
  { kind: 'site', value: 'sberbank.ru' },
  { kind: 'app', value: 'Telegram' },
  { kind: 'country', value: 'Russia', code: 'RU', status: 'downloading' },
  { kind: 'site', value: 'youtube.com', status: 'overrides' },
  { kind: 'ip', value: '10.0.0.0/8' },
];

const BLOCK_ENTRIES = [{ kind: 'site', value: 'doubleclick.net' }];

const STANDARD_PROVIDERS = [
  {
    id: 'glitch',
    name: 'Glitch VPN',
    on: true,
    rules: [
      { kind: 'site', value: 'youtube.com', outcome: 'proxy' },
      { kind: 'app', value: 'YouTube', outcome: 'proxy' },
      { kind: 'country', value: 'Russia', code: 'RU', outcome: 'direct' },
      { kind: 'ip', value: '192.168.0.0/16', outcome: 'direct' },
    ],
  },
  { id: 'mug', name: 'Mug VPN', on: false, rules: [] },
];

// The toolbar over Standard's lists. Desktop: one row of 32 — «Add rule» at the left, the routing mode at
// the column's right edge, the segmented row raised to the button's 32 (--control); when both do not fit
// whole the segments drop under «Add rule», at the left, and the toolbar grows: neither is cut. Phone:
// «Add rule» across the column, the routing mode under it at full width.
function RoutingToolbar({ form = 'desktop', mode = 'proxy' }) {
  if (form === 'phone') {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <BtnSecondary label="Add rule" icon="add" block />
        <Segmented options={ROUTING_MODES} selected={mode} fill itemWidth={0} />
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

// Block's rows: the preset first, then the entries, in one F19 block.
function BlockRows({ ads = true, block = BLOCK_ENTRIES }) {
  return (
    <SettingsGroup>
      <PresetRow on={ads} />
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
function StandardRouting({ form = 'desktop', mode = 'proxy', entries = STANDARD_ENTRIES, block = BLOCK_ENTRIES, ads = true, providers = STANDARD_PROVIDERS, openProvider = 'glitch', priority = 'mine', more = 3, dns = {} }) {
  return (
    <Sections>
      <RoutingToolbar form={form} mode={mode} />
      <Section title={LIST_TITLE[mode]}>
        <EntryRows entries={entries} />
      </Section>
      <Section title="Block">
        <BlockRows ads={ads} block={block} />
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

// ── The «Add rule» wizard: the F12 drawer on desktop, the F6 sheet on the phone ──

const WIZARD_TYPES = [
  { id: 'site', label: 'Site' },
  { id: 'app', label: 'App' },
  { id: 'country', label: 'Country' },
  { id: 'ip', label: 'IP address' },
];

// The step indicator: one 4 segment per step, gap 8, sharing the width; the steps reached in accent-green,
// the rest surface3.
function StepSegments({ step = 1, steps = 2 }) {
  return (
    <div aria-label={`Step ${step} of ${steps}`} style={{ display: 'flex', gap: 8, flexShrink: 0 }}>
      {Array.from({ length: steps }, (_, i) => (
        <span key={i} style={{ flex: '1 1 0', height: 4, borderRadius: 999, background: i < step ? 'var(--accent-green)' : 'var(--surface3)' }} />
      ))}
    </div>
  );
}

// Step 1: the four kinds as choice rows with their marks; a tap goes to step 2.
function WizardTypeStep() {
  return <ChoiceList options={WIZARD_TYPES.map((t) => ({ ...t, lead: <Icon name={ENTRY_KIND[t.id].icon} size={16} color="var(--fg)" /> }))} selected={null} />;
}

// Site and IP address: the label over the F2 app-input; validation speaks in its message line.
const TEXT_STEP = {
  site: { label: 'Domain', placeholder: 'example.com' },
  ip: { label: 'IP address or range', placeholder: '192.168.0.0/16' },
};

function WizardTextStep({ type = 'site', value = '', state = 'default', message = '' }) {
  const { label, placeholder } = TEXT_STEP[type];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <span style={SET_LABEL}>{label}</span>
      <Field type="app-input" state={state} value={value} placeholder={placeholder} message={message} />
    </div>
  );
}

// The device's region first, then the countries that block most.
const COUNTRIES = [
  { name: 'Germany', flag: 'de' },
  { name: 'Russia', code: 'RU' },
  { name: 'China', code: 'CN' },
  { name: 'Iran', code: 'IR' },
  { name: 'Turkey', flag: 'tr' },
  { name: 'Belarus', code: 'BY' },
  { name: 'Kazakhstan', code: 'KZ' },
  { name: 'Uzbekistan', code: 'UZ' },
  { name: 'Turkmenistan', code: 'TM' },
  { name: 'UAE', code: 'AE' },
  { name: 'Saudi Arabia', code: 'SA' },
  { name: 'Pakistan', code: 'PK' },
  { name: 'Egypt', code: 'EG' },
  { name: 'Vietnam', code: 'VN' },
  { name: 'Myanmar', code: 'MM' },
];

// Country: the F2 search over the countries as choice rows, each with its mark; one is picked.
function WizardCountryStep({ picked = null, countries = COUNTRIES }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <Field type="search" placeholder="Search" />
      <ChoiceList options={countries.map((c) => ({ id: c.name, label: c.name, lead: <CountryMark flag={c.flag} code={c.code} /> }))} selected={picked} />
    </div>
  );
}

const APP_BLOCK_NOTE = "Apps can't be blocked";

// The action and the button, pinned under step 2. The segmented row offers the main list's action (its
// default) and Block; an app cannot be blocked (VpnService), so for App Block is disabled and says so in
// the line under it. «Add» stays disabled until there is a valid value; with apps it counts them.
function WizardFooter({ mode = 'proxy', type = 'site', action = 'list', count = 0, valid = true }) {
  const app = type === 'app';
  const options = [
    { id: 'list', label: LIST_TITLE[mode] },
    { id: 'block', label: 'Block', disabled: app },
  ];
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
        <Segmented options={options} selected={action} fill itemWidth={0} />
        {app && <span style={{ ...SET_DESCRIPTION, height: 16 }}>{APP_BLOCK_NOTE}</span>}
      </div>
      <BtnSecondary label={app && count > 0 ? `Add ${count}` : 'Add'} icon="add" state={valid ? 'calm' : 'disabled'} block />
    </div>
  );
}

const WIZARD_SHEET_MAX = 675;

// The wizard in its container. step: type | site | app | country | ip. On step 2 ← goes back; the phone's
// sheet has no ×. `value` and `state` fill a text step, `picked` the country list, `apps` the picker.
function AddRuleWizard({ container = 'drawer', step = 'type', mode = 'proxy', value, state, picked, apps, action = 'list' }) {
  const second = step !== 'type';
  const platform = container === 'drawer' ? 'windows' : 'android';
  const count = (apps || []).filter((a) => a.checked).length;
  const valid = step === 'app' ? count > 0 : step === 'country' ? Boolean(picked) : state === 'filled';
  let content = <WizardTypeStep />;
  if (step === 'site' || step === 'ip') content = <WizardTextStep type={step} value={value} state={state} />;
  if (step === 'country') content = <WizardCountryStep picked={picked} />;
  if (step === 'app') content = <SplitTunnelingBody platform={platform} ruleType={null} apps={apps} />;
  const footer = second ? <WizardFooter mode={mode} type={step} action={action} count={count} valid={valid} /> : null;
  if (container === 'sheet') {
    return (
      <Sheet title="Add rule" back={second} close={false} maxHeight={WIZARD_SHEET_MAX} footer={footer}>
        <StepSegments step={second ? 2 : 1} />
        {content}
      </Sheet>
    );
  }
  return (
    <RightDrawer title="Add rule" back={second} footer={footer}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <StepSegments step={second ? 2 : 1} />
        {content}
      </div>
    </RightDrawer>
  );
}

// While connected, every change raises the warning; disconnected, nothing is shown. A removed rule is a
// success with Undo, and so is a row a phone list's Edit mode removes (a check address, a DNS record):
// `title` names what went. Both carry an action, so both hide after 5s.
const ReconnectToast = ({ remote = false }) => <Toast tone="warning" title="Applies on next connection" action="Reconnect" remote={remote} />;
const UndoToast = ({ title = 'Rule removed', width }) => <Toast tone="success" title={title} action="Undo" progress={30} width={width} />;

// ── Routing · Advanced ──

// The server groups as the servers table names them: the user's own servers, and each provider.
const MY_OWN_SERVERS = 'My own servers';

// The groups as one ordered list, the core's tier order. `own` 'default' is My rules, the default group:
// it holds the DNS records and is neither renamed nor deleted. `own` true is a group the user made. Any
// other is a provider's group, which applies on its provider's servers and nowhere else. A group of the
// user's own applies on all servers, or with `servers` on the server groups the user ticked — MY_OWN_SERVERS
// and providers' names; a provider deleted leaves the set, and a set left empty applies nowhere. `dns` is
// what the group sets; a group that sets none has no `dns`.
const ROUTING_GROUPS = [
  { id: 'mine', name: 'My rules', own: 'default', on: true, dns: { servers: 'https://cloudflare-dns.com/dns-query\n1.1.1.1', direct: '1.1.1.1' } },
  { id: 'glitch-vpn-rules', provider: 'Glitch VPN', on: true, dns: { servers: '10.8.0.1', direct: '77.88.8.8' } },
  { id: 'not-a-vpn-rules', provider: 'NotAVPN', on: true, dns: { servers: '9.9.9.9', direct: '77.88.8.8' } },
  { id: 'work', name: 'Work', own: true, on: true, servers: [MY_OWN_SERVERS, 'Glitch VPN'] },
  { id: 'anonch-vpn-rules', provider: 'Anonch VPN', on: false },
  { id: 'surfshark-rules', provider: 'Surfshark', on: false },
];

// A group of the user's own whose only provider was deleted: its set is empty, so it applies nowhere.
const EMPTIED_GROUP = { id: 'streaming', name: 'Streaming', own: true, on: true, servers: [] };

const groupById = (id) => ROUTING_GROUPS.find((g) => g.id === id);
const groupName = (group) => group.name || group.id;
const appliesEverywhere = (group) => Boolean(group.own) && !group.servers;
const groupApplies = (group, server) => {
  if (appliesEverywhere(group)) return true;
  if (server.auto) return false;
  return group.provider ? group.provider === server.provider : group.servers.includes(server.provider);
};

// What a group of the user's own can be pointed at: the user's own servers first, then each provider.
const SERVER_GROUPS = [MY_OWN_SERVERS, ...ROUTING_GROUPS.filter((g) => g.provider).map((g) => g.provider)];

const ALL_SERVERS = 'All servers';
const NO_SERVERS = 'No servers';
const providerServers = (provider) => `${provider} servers`;
const serverGroupLabel = (name) => (name === MY_OWN_SERVERS ? name : providerServers(name));

// A group's second line: where it applies.
function groupScope(group) {
  if (group.provider) return providerServers(group.provider);
  if (!group.servers) return ALL_SERVERS;
  return group.servers.length ? group.servers.map(serverGroupLabel).join(', ') : NO_SERVERS;
}

// The groups column: 256 of list between the page's 24 paddings, a border line at its right; the content
// column takes the rest with the same 24.
const ORDERED_GROUPS_COLUMN = 256;
const ROUTING_RIGHT_ADVANCED = DESKTOP_ADVANCED_BODY + 32 - (ORDERED_GROUPS_COLUMN + 48) - 48;

const FAKE_IP = { label: 'Enable FakeIp', description: 'Shows domains in Routing Inspector' };

// The settings that belong to no group, at the top of the groups column over a divider. Desktop: rows of
// the column's 256, padding 0 12 so their controls end where the groups' toggles do — Catch All 40 with
// direct | proxy, FakeIp with its description under the label (it wraps, never cut) and the checkbox.
// Phone: one F19 block — Catch All 48, FakeIp 56.
function UngroupedSettings({ phone = false }) {
  if (phone) {
    return (
      <SettingsGroup>
        <SettingsGroupRow label={CATCH_ALL} control={<OutboundSelector options={APP_OUTBOUNDS} selected="proxy" />} />
        <SettingsGroupRow label={FAKE_IP.label} description={FAKE_IP.description} control={<Checkbox on />} />
      </SettingsGroup>
    );
  }
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <div style={{ height: LIST_ROW, boxSizing: 'border-box', padding: '0 12px', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{CATCH_ALL}</span>
        <OutboundSelector options={APP_OUTBOUNDS} selected="proxy" />
      </div>
      <div style={{ minHeight: LIST_ROW, boxSizing: 'border-box', padding: '8px 12px', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <span style={{ ...SET_LABEL, ...ONE_LINE }}>{FAKE_IP.label}</span>
          <span style={SET_DESCRIPTION}>{FAKE_IP.description}</span>
        </div>
        <Checkbox on />
      </div>
    </div>
  );
}

// A group row: 48 (a list row with its second line), padding 0 12 0 4, radius 12 — the drag handle
// (drag_indicator 16 muted in 24), the order number in code-s muted, the name in body over where the
// group applies, the toggle. Under the pointer surface; selected SELECTED_ROW, no ring.
function OrderedGroupRow({ order, name, sub, on, selected = false, hover = false }) {
  return (
    <div role="tab" aria-selected={selected} title={name} style={{ height: 48, boxSizing: 'border-box', padding: '0 12px 0 4px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, flexShrink: 0, background: selected ? SELECTED_ROW : hover ? 'var(--surface)' : 'transparent' }}>
      <span aria-label="Drag to reorder" style={{ width: 24, height: 24, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, cursor: 'grab' }}>
        <Icon name="drag_indicator" size={16} color="var(--muted-fg)" />
      </span>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', width: 12, textAlign: 'right', flexShrink: 0 }}>{order}</span>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
        <span style={{ ...T.body, color: 'var(--fg)', ...ONE_LINE }}>{name}</span>
        {sub && <span style={{ ...SET_DESCRIPTION, ...ONE_LINE }}>{sub}</span>}
      </div>
      <Toggle on={on} />
    </div>
  );
}

// Under the list, one line on how the order works (a draft string).
const ORDER_NOTE = 'The first group that applies wins';

const PREVIEW = { icon: 'visibility', label: 'See what applies to a server' };

// The way into the preview of one server's routing: not a setting, so it does not look like a row or a
// button of the list — the whole column's width, the control's height, radius 8, a 1 px dashed
// strong-muted border and no fill, the visibility icon 16 and the label in label-s, centred. It stands at
// the column's foot, 24 under the order note, out of the settings' way (a draft string).
function PreviewAction({ state = 'calm' }) {
  return (
    <div role="button" style={{ height: 'var(--control)', boxSizing: 'border-box', borderRadius: 8, border: '1px dashed var(--strong-muted)', background: state === 'hover' ? 'var(--surface)' : 'transparent', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 8, color: 'var(--fg)', minWidth: 0, flexShrink: 0 }}>
      <Icon name={PREVIEW.icon} size={16} />
      <span style={{ ...T.labelS, ...ONE_LINE }}>{PREVIEW.label}</span>
    </div>
  );
}

// The groups column: the settings that belong to no group, a 1 px border divider 12 above and under it,
// then every group in one ordered list — the user's and the providers' together, each saying where it
// applies — then 8 under it «New group» (F1 secondary, 32 on the desktop, across the column on the phone),
// which opens the New group drawer or sheet, 8 under that the order note, and 24 under it the preview
// action. The phone draws the settings as a block of their own over the list (`top` false).
function OrderedGroupsList({ groups = ROUTING_GROUPS, selected = 'mine', hover = null, phone = false, top = !phone }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {top && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, paddingBottom: 12, minWidth: 0 }}>
          <UngroupedSettings />
          <div style={{ height: 1, background: 'var(--border)', flexShrink: 0 }} />
        </div>
      )}
      {groups.map((g, i) => (
        <OrderedGroupRow key={g.id} order={i + 1} name={groupName(g)} sub={groupScope(g)} on={g.on} selected={selected === g.id} hover={hover === g.id} />
      ))}
      <div style={{ paddingTop: 8, display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <BtnSecondary label="New group" icon="add" block={phone} style={phone ? undefined : { alignSelf: 'flex-start' }} />
        <span style={{ ...SET_DESCRIPTION, padding: phone ? 0 : '0 12px' }}>{ORDER_NOTE}</span>
      </div>
      <div style={{ paddingTop: 24, display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        <PreviewAction />
      </div>
    </div>
  );
}

// The ⋮ of the selected group: a group of the user's own is renamed, exported and deleted; the default
// group and a provider's are only exported. Delete opens the F13 confirmation.
const GROUP_MENUS = {
  own: [
    { icon: 'pencil', label: 'Rename' },
    { icon: 'upload', label: 'Export' },
    { icon: 'delete_forever', label: 'Delete', danger: true },
  ],
  fixed: [{ icon: 'upload', label: 'Export' }],
};

const groupMenu = (group) => (group.own === true ? GROUP_MENUS.own : GROUP_MENUS.fixed);

// A provider's group is the subscription's: its rules stay editable, and the next update of the
// subscription puts them back (a draft string).
const PROVIDER_RESET = 'Changes are reset when the subscription updates';

// A routing profile that came on a subscription over http is not applied until the user says so: the
// status in body-s warning-fg, the app's warning tone for http, as text alone — the column gets no ring
// — and 8 under it the F1 secondary «Apply», which applies it; then both are gone. The entries the
// provider's profile left out are counted in one body-s muted line: alone when nothing waits, 8 under Apply
// when both (draft strings).
const PROFILE_PENDING = 'Routing profile not applied';
const leftOut = (n) => `${n} ${n === 1 ? 'entry' : 'entries'} left out`;

function ProviderProfileState({ pending = false, omitted = 0 }) {
  if (!pending && !omitted) return null;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, alignItems: 'flex-start', minWidth: 0 }}>
      {pending && <span style={SET_WARNING}>{PROFILE_PENDING}</span>}
      {pending && <BtnSecondary label="Apply" />}
      {omitted > 0 && <span style={SET_DESCRIPTION}>{leftOut(omitted)}</span>}
    </div>
  );
}

// A group of the user's own whose set of server groups is empty is in force nowhere (a draft string).
const APPLIES_NOWHERE = 'Applies to no servers';

// The selected group's header: its name in the title role and its ⋮ (F18) at the column's edge, the menu
// right-aligned under it; a provider's group carries the reset line under it in body-s muted, and 8 under
// that its profile's state (`profile`: { pending, omitted }). A group of the user's own left with no server
// group says, 4 under its name in body-s warning-fg, that it applies nowhere. `menu` opens the ⋮, with
// an item's state ({ Delete: 'hover' }).
function RoutingGroupHeader({ group, menu = null, profile = {} }) {
  const items = groupMenu(group).map((item) => ({ ...item, state: (menu && menu[item.label]) || 'calm' }));
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <div style={{ minHeight: 'var(--control)', display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <span style={{ ...SET_TITLE, flex: 1, ...ONE_LINE }}>{groupName(group)}</span>
        <Menu items={items} open={Boolean(menu)} anchor={{ end: true }} />
      </div>
      {group.servers && !group.servers.length && <span style={SET_WARNING}>{APPLIES_NOWHERE}</span>}
      {group.provider && <span style={SET_DESCRIPTION}>{PROVIDER_RESET}</span>}
      {group.provider && (
        <div style={{ paddingTop: 4, minWidth: 0 }}>
          <ProviderProfileState {...profile} />
        </div>
      )}
    </div>
  );
}

const APPLIES_TO = { icon: 'vpn_lock', title: 'Applies to' };
const SELECTED_SERVERS = 'Selected servers';

// A value the group cannot change, drawn as a locked field: the F2 field's box (bg, radius 8, 32 on both
// platforms, padding 0 12), its ring a step quieter than an editable field's (border), the value in body
// strong-muted and lock 12 muted-fg at its end. Nothing opens it: no hover, no focus.
function LockedField({ value }) {
  return (
    <div aria-readonly="true" style={{ height: 32, boxSizing: 'border-box', padding: '0 12px', borderRadius: 8, background: 'var(--bg)', boxShadow: ring('var(--border)'), display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, flexShrink: 0 }}>
      <span style={{ ...T.body, color: 'var(--strong-muted)', ...ONE_LINE }}>{value}</span>
      <Icon name="lock" size={12} color="var(--muted-fg)" />
    </div>
  );
}

// The radio 16 and its gap 12: a checkbox row this far in, by its own padding, puts its mark under the
// label of the choice it belongs to.
const UNDER_CHOICE_LABEL = 28;

// Where a group of the user's own applies, open under its row: «All servers» (the default), or «Selected
// servers» and, under its label, the server groups as checkbox rows — the user's own servers, then each
// provider. Any set may be ticked; a set left empty applies nowhere, never on all servers. Rows 8 apart on
// the phone, 0 on the desktop (draft strings).
function AppliesToChoice({ group }) {
  const all = !group.servers;
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      <ChoiceRow label={ALL_SERVERS} selected={all} />
      <ChoiceRow label={SELECTED_SERVERS} selected={!all} />
      {!all && (
        <div role="group" style={{ paddingLeft: UNDER_CHOICE_LABEL, display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
          {SERVER_GROUPS.map((name) => (
            <ChoiceRow key={name} mark="checkbox" label={serverGroupLabel(name)} selected={group.servers.includes(name)} />
          ))}
        </div>
      )}
    </div>
  );
}

// Every group says where it applies, as the first row of its head. A provider's group applies on its
// provider's servers alone: they stand in a locked field. A group of the user's own carries the server
// groups it applies to as the row's value and › 12; a tap opens its choice in a drawer (desktop) or a
// sheet (phone), AppliesToDrawer and AppliesToSheet. Desktop: a DisclosureRow. Phone: a row of the group's
// F19 block, the value as its second line.
function AppliesToRow({ group, phone = false, state }) {
  if (group.provider) {
    const field = <LockedField value={providerServers(group.provider)} />;
    if (phone) return <SettingsGroupRow icon={APPLIES_TO.icon} label={APPLIES_TO.title} control={field} />;
    return <DisclosureRow icon={APPLIES_TO.icon} title={APPLIES_TO.title} kind={null} control={field} />;
  }
  const value = groupScope(group);
  if (phone) return <SettingsGroupRow icon={APPLIES_TO.icon} label={APPLIES_TO.title} value={value} trail="link" state={state} />;
  return <DisclosureRow icon={APPLIES_TO.icon} title={APPLIES_TO.title} kind="link" value={value} state={state} />;
}

// «Applies to» of a group of the user's own: the choice as the body of the F6 sheet without × on the phone
// and of the F12 drawer on the desktop, titled with the row's label. A tap changes it at once and the panel
// stays open, so a set of server groups is ticked in one visit; closing keeps what is set.
function AppliesToSheet({ group }) {
  return (
    <Sheet title={APPLIES_TO.title} icon={APPLIES_TO.icon} close={false} maxHeight={PHONE_SHEET_MAX}>
      <AppliesToChoice group={group} />
    </Sheet>
  );
}

function AppliesToDrawer({ group }) {
  return (
    <RightDrawer title={APPLIES_TO.title}>
      <AppliesToChoice group={group} />
    </RightDrawer>
  );
}

// The confirmation Delete opens (F13): the title names the group, the body says its rules go with it
// (draft strings).
function DeleteGroupDialog({ group = groupById('work'), desktop = false }) {
  return <Dialog icon="delete_forever" title={`Delete "${groupName(group)}"?`} body="Its rules are deleted with it." verb="Delete" desktop={desktop} />;
}

// What a new group starts from: nothing, a copy of another group's rules, or rules imported from a file
// or a link.
const NEW_GROUP_SOURCES = [
  { id: 'empty', label: 'Empty' },
  { id: 'copy', label: 'Copy rules from another group' },
  { id: 'file', label: 'Import from file' },
  { id: 'link', label: 'Import from link' },
];

// The New group form, the F12 drawer's body on the desktop and the F6 sheet's on the phone: «Name» over the
// F2 app-input, then the source as choice rows. Copy rules from another group opens, 4 under its row, the
// K14 select of the group to copy (`from`, any group, a provider's included): its rules are copied once, on
// Create, and the new group is the user's — it does not follow the provider's later updates. Import from
// link opens the app-input for the address 4 under its row, Import from file picks the file on Create. A new
// group applies to all servers until its Applies to is changed. Footer: the F1 secondary «Create» across
// the width, disabled until the group has a name (draft strings).
function NewGroupForm({ name = '', source = 'empty', link = '', from = 'glitch-vpn-rules', nameState = 'focused' }) {
  const held = {
    copy: <SettingsSelect value={groupName(groupById(from))} />,
    link: <Field type="app-input" state={link ? 'filled' : 'default'} value={link} placeholder="https://" />,
  };
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={SET_LABEL}>Name</span>
        <Field type="app-input" state={nameState} value={name} placeholder="Group name" />
      </div>
      <Section title="Rules">
        <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
          {NEW_GROUP_SOURCES.map((o) => (
            <div key={o.id} style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <ChoiceRow label={o.label} selected={o.id === source} />
              {o.id === source && held[o.id]}
            </div>
          ))}
        </div>
      </Section>
    </div>
  );
}

function NewGroupFooter({ valid = false }) {
  return <BtnSecondary label="Create" state={valid ? 'calm' : 'disabled'} block />;
}

function NewGroup({ container = 'drawer', ...form }) {
  const footer = <NewGroupFooter valid={Boolean(form.name)} />;
  if (container === 'sheet') {
    return (
      <Sheet title="New group" close={false} footer={footer}>
        <NewGroupForm {...form} />
      </Sheet>
    );
  }
  return (
    <RightDrawer title="New group" footer={footer}>
      <NewGroupForm {...form} />
    </RightDrawer>
  );
}

// ── What applies to a server: a read-only preview ──

// The servers the preview is opened for: the one selected on Home by default, picked again the way Home
// picks one (provider, then server), or Auto across providers. A server names its provider; Auto names
// none, so with it only the groups that apply to every server are in.
// `flag` is the artwork's path, as the select-server-btn takes it (the folder is FLAG_DIR, system/servers-shared.jsx).
const ROUTING_SERVERS = {
  glitch: { title: 'Amsterdam 1', flag: './assets/images/flags/nl.png', provider: 'Glitch VPN', ping: 42 },
  auto: { title: 'Auto', auto: true, balancing: true, provider: 'All providers', ping: 58 },
};

// The group whose DNS a connection to `server` uses: the first in order that is on, applies to it and sets
// DNS.
const dnsSource = (server, groups = ROUTING_GROUPS) => groups.find((g) => g.on && g.dns && groupApplies(g, server));

// The rules a connection to Amsterdam 1 ends up with, after the groups' order has settled every match: a
// rule an earlier group already decides is gone. `group` is the group it comes from; a rule that routes to
// a server, group or chain carries its `target`, a provider's `proxy:<name>` among them.
const APPLIED_RULES = [
  { type: 'process', value: 'steam.exe', outcome: 'reject', group: 'mine' },
  { type: 'geosite', value: 'category-ads-all', outcome: 'reject', group: 'glitch-vpn-rules' },
  { type: 'geosite', value: 'category-ru', outcome: 'direct', group: 'mine' },
  { type: 'ip/cidr', value: '192.168.0.0/16', outcome: 'direct', group: 'mine' },
  { type: 'domain', value: 'sberbank.ru', outcome: 'direct', group: 'glitch-vpn-rules' },
  { type: 'process', value: 'slack.exe', outcome: 'direct', group: 'work' },
  { type: 'ip/cidr', value: '10.20.0.0/16', outcome: 'direct', group: 'work' },
  { type: 'domain', value: 'netflix.com', outcome: 'route', target: ROUTE_TARGETS.server, group: 'mine' },
  { type: 'domain', value: 'bank.example.com', outcome: 'route', target: ROUTE_TARGETS.chain, group: 'mine' },
  { type: 'domain', value: 'chatgpt.com', outcome: 'route', target: { kind: 'server', hops: [{ flag: 'nl', name: 'Amsterdam' }] }, group: 'glitch-vpn-rules' },
  { type: 'geosite', value: 'twitch', outcome: 'route', target: ROUTE_TARGETS.group, group: 'work' },
  { type: 'domain', value: 'youtube.com', outcome: 'proxy', group: 'mine' },
  { type: 'process', value: 'telegram.exe', outcome: 'proxy', group: 'glitch-vpn-rules' },
];

// In the order the core applies them: block, then direct, then the routes to a server, group or chain, then
// proxy.
const OUTCOME_SECTIONS = [
  { outcome: 'reject', title: 'Block' },
  { outcome: 'direct', title: 'Direct' },
  { outcome: 'route', title: 'Route to' },
  { outcome: 'proxy', title: 'Proxy' },
];

// An outcome's word in its outbound's accent, as a rule's outcome is written.
const OutcomeWord = ({ outcome }) => <span style={{ ...T.codeS, color: OUTBOUND[outcome].accent, whiteSpace: 'nowrap' }}>{OUTCOME_SECTIONS.find((s) => s.outcome === outcome).title}</span>;

// One applied rule, read-only: the parsed type as the input row's chip in a 96 column, the value in
// code-s (wrapping at its tokens, never cut), and at the end the group it comes from in body-s muted.
// Rows 32 with no gap, the chip, value and group on the first line's centre. A rule with a `target` names
// it 4 under the value, across the value's and the group's columns: arrow_forward 12 muted, then the target
// as the rules table writes it (RuleOutcome) — the row grows by that line, and by a line per further hop of
// a chain.
function AppliedRuleRow({ type, value, group, target }) {
  return (
    <div style={{ minHeight: 32, boxSizing: 'border-box', padding: '4px 0', display: 'grid', gridTemplateColumns: '96px minmax(0, 1fr) auto', columnGap: 12, alignItems: 'start' }}>
      <KindChip kind={type} />
      <span style={{ ...RULE_VALUE, paddingTop: 4 }}>{breakAtTokens(value)}</span>
      <span style={{ ...SET_DESCRIPTION, whiteSpace: 'nowrap', paddingTop: 4 }}>{groupName(groupById(group))}</span>
      {target && (
        <span style={{ gridColumn: '2 / 4', display: 'flex', alignItems: 'flex-start', gap: 4, minWidth: 0, paddingTop: 4 }}>
          <span style={{ height: 16, display: 'flex', alignItems: 'center', flexShrink: 0 }}>
            <Icon name="arrow_forward" size={12} color="var(--muted-fg)" />
          </span>
          <RuleOutcome outcome="route" target={target} />
        </span>
      )}
    </div>
  );
}

// A section's count after its overline, in code-s muted.
const SectionCount = ({ n }) => <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{n}</span>;

// The preview's body, the F12 drawer's on the desktop and the F6 sheet's on the phone. At the top the
// server, as Home shows it (select-server-btn, its fill one step up on the container): tapping it picks a
// provider, then a server, Auto across providers among them. Below, read-only sections 24 apart: GROUPS —
// the groups in force for that server, in order, each its number, name and where it applies; DNS — the
// servers and Domain Strategy in use and, on the overline's line, the group they come from; then BLOCK,
// DIRECT, ROUTE TO and PROXY, in the order the core applies them, each with its count, the rules in it; last
// the Catch All line, «Everything else» and its outcome (draft strings).
function ServerPreview({ server = ROUTING_SERVERS.glitch, phone = false, rules = APPLIED_RULES, catchAll = 'proxy' }) {
  const groups = ROUTING_GROUPS.filter((g) => g.on && groupApplies(g, server));
  const source = dnsSource(server);
  const dnsRows = [
    ['Through the VPN', source.dns.servers],
    ['Bypassing the VPN', source.dns.direct],
    ['Domain Strategy', 'AsIs'],
  ];
  return (
    <Sections>
      <SelectServerBtn variant={phone ? 'mobile' : 'desktop'} title={server.title} flag={server.flag} balancing={server.balancing} provider={server.provider} ping={server.ping} style={{ background: 'var(--surface2)' }} />
      <Section title="Groups" gap={0}>
        {groups.map((g, i) => (
          <div key={g.id} style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
            <span style={{ ...T.codeS, color: 'var(--muted-fg)', width: 12, textAlign: 'right', flexShrink: 0 }}>{i + 1}</span>
            <span style={{ ...T.body, color: 'var(--fg)', ...ONE_LINE, flexShrink: 0 }}>{groupName(g)}</span>
            <span style={{ ...SET_DESCRIPTION, ...ONE_LINE }}>{groupScope(g)}</span>
          </div>
        ))}
      </Section>
      <Section title="DNS" trailing={<span style={{ ...SET_DESCRIPTION, whiteSpace: 'nowrap' }}>{`From ${groupName(source)}`}</span>} gap={0}>
        {dnsRows.map(([label, value]) => (
          <div key={label} style={{ minHeight: 32, boxSizing: 'border-box', padding: '6px 0', display: 'grid', gridTemplateColumns: `${phone ? 128 : 160}px minmax(0, 1fr)`, columnGap: 12, alignItems: 'start' }}>
            <span style={SET_DESCRIPTION}>{label}</span>
            <span style={{ ...RULE_VALUE }}>{breakAtTokens(value)}</span>
          </div>
        ))}
      </Section>
      {OUTCOME_SECTIONS.map((s) => {
        const list = rules.filter((r) => r.outcome === s.outcome);
        return (
          <Section key={s.outcome} title={s.title} trailing={<SectionCount n={list.length} />} gap={0}>
            {list.map((r) => (
              <AppliedRuleRow key={r.value} {...r} />
            ))}
          </Section>
        );
      })}
      <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <span style={{ ...SET_LABEL, flex: 1 }}>Everything else</span>
        <Icon name="arrow_forward" size={16} color="var(--muted-fg)" />
        <OutcomeWord outcome={catchAll} />
      </div>
    </Sections>
  );
}

const PREVIEW_TITLE = 'What applies';

function ServerPreviewContainer({ container = 'drawer', server }) {
  if (container === 'sheet') {
    return (
      <Sheet title={PREVIEW_TITLE} close={false}>
        <ServerPreview server={server} phone />
      </Sheet>
    );
  }
  return (
    <RightDrawer title={PREVIEW_TITLE}>
      <ServerPreview server={server} />
    </RightDrawer>
  );
}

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
// in muted-fg. A named outcome (`outcome` route, its `target`) is written by RuleOutcome; a target that is
// gone comes with its ROUTE_MISSING `message`.
function RuleRow({ type, value, outcome, target, state = 'default', message, checked = false, unsupported = null }) {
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
  const note = message || unsupported;
  if (!note) return row;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
      {row}
      <span style={{ ...(message ? SET_DANGER : SET_DESCRIPTION), minHeight: 16, padding: '0 8px 0 40px' }}>{note}</span>
    </div>
  );
}

// A value long enough to wrap in the value column, on the desktop and on the phone.
const LONG_RULE = { type: 'domain', value: 'origin-collector.telemetry.example-analytics.com', outcome: 'reject' };

const SAMPLE_RULES = [
  { type: 'domain', value: 'youtube.com', outcome: 'proxy' },
  { type: 'geosite', value: 'category-ru', outcome: 'direct' },
  { type: 'app', value: 'Telegram', outcome: 'direct' },
  { type: 'ip/cidr', value: '192.168.0.0/16', outcome: 'direct' },
  { type: 'process', value: 'steam.exe', outcome: 'reject' },
];

const INVALID_RULE = { type: 'geosite', value: 'category-tr', outcome: 'proxy', message: 'Category not found in the geosite file' };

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

function RulesTable({ rows = SAMPLE_RULES }) {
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
function RulesToolbar({ view = 'table', filter = 'all', selected = 0 }) {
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
            RULE_FILTERS.map((f) => <Chip key={f.id} label={f.label} count={f.count} selected={f.id === filter} />)
          )}
        </div>
      )}
    </div>
  );
}

// One rule per line, `<outbound> <matcher>`; the text is also the export format.
const TEXT_RULES = ['direct domain:sberbank.ru', 'direct geosite:category-ru', 'proxy geosite:youtube', 'block keyword:ads', 'prxy domain:ok.ru', 'direct 192.168.0.0/16', 'block process:steam.exe', 'proxy full:api.telegram.org', 'proxy domain:openai.com'];
const TEXT_ERRORS = { 4: '"prxy" is not a rule type' };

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

const NP3_RULES = [
  { ...SAMPLE_RULES[0], checked: true },
  { ...SAMPLE_RULES[1], checked: true },
  INVALID_RULE,
  { ...SAMPLE_RULES[3], checked: true },
  SAMPLE_RULES[4],
  LONG_RULE,
];

// The «Rules» section of Advanced, not a card: the rows lie on the page, as every list of the tab does.
// The head line, then 12 under it the table, or the text editor.
function RulesCard({ view = 'table', rows = SAMPLE_RULES, selected = 0 }) {
  return (
    <section data-section="Rules" style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <RulesToolbar view={view} selected={selected} />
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
// `menu`: the ⋮ menu open, `profile` a provider's profile state (RoutingGroupHeader).
function AdvancedGroupHead({ group = groupById('mine'), menu = null, profile }) {
  return (
    <>
      <RoutingGroupHeader group={group} menu={menu} profile={profile} />
      <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        <AppliesToRow group={group} />
        <SplitTunnelingLink />
        <GeoFilesRow />
        <DnsSectionRow group={group} />
      </div>
    </>
  );
}

XP.specs.K16 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Standard · desktop simple — колонка 640: тулбар, BYPASS VPN, BLOCK, PROVIDER RULES, ссылка">
        {desktopStageFor(STAGE_SIMPLE, <StandardRouting />, 24)}
      </Specimen>
      <Specimen caption="Standard · телефон 358 — Selected only, свой список THROUGH VPN; пустой Block">
        {stageFor(PHONE_COLUMN + 32, <StandardRouting form="phone" mode="direct" entries={[{ kind: 'site', value: 'chatgpt.com' }, { kind: 'app', value: 'Instagram' }]} block={[]} ads={false} openProvider={null} more={0} />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="строки записей · телефон, одна группа F19 · сайт, приложение, страна с флагом и кодом, IP; статусы">
        {stageFor(PHONE_COLUMN + 32, (
          <EntryRows
            entries={[
              { kind: 'site', value: 'sberbank.ru' },
              { kind: 'app', value: 'Telegram' },
              { kind: 'country', value: 'Turkey', flag: 'tr' },
              { kind: 'ip', value: '10.0.0.0/8' },
              { kind: 'country', value: 'Russia', code: 'RU', status: 'downloading' },
              { kind: 'country', value: 'Iran', code: 'IR', status: 'ipOnly' },
              { kind: 'country', value: 'China', code: 'CN', status: 'unsupported', reason: RULE_LEFT_OUT.geoFile },
              { kind: 'site', value: 'youtube.com', status: 'overrides' },
            ]}
          />
        ))}
      </Specimen>
      <Specimen caption="тулбар · «Add rule» и сегменты не помещаются в строку (simple с открытой панелью, колонка 370) — сегменты уходят под кнопку, влево">
        {stageFor(370 + 32, <RoutingToolbar />)}
      </Specimen>
      <Specimen caption="Priority · подпись и сегменты не помещаются в строку — сегменты уходят под подпись, влево">
        {stageFor(260 + 32, (
          <SettingsGroup>
            <PriorityRow />
          </SettingsGroup>
        ))}
      </Specimen>
      <Specimen caption="телефон · пустой список · пресет выключен · провайдер раскрыт / свёрнут · Priority">
        {stageFor(PHONE_COLUMN + 32, (
          <Sections>
            <Section title={LIST_TITLE.proxy}>
              <EntryRows entries={[]} />
            </Section>
            <Section title="Block">
              <BlockRows ads={false} block={[]} />
            </Section>
            <Section title="Provider rules">
              <ProviderRuleGroup {...STANDARD_PROVIDERS[0]} open />
              <ProviderRuleGroup {...STANDARD_PROVIDERS[1]} />
              <SettingsGroup>
                <PriorityRow />
              </SettingsGroup>
            </Section>
          </Sections>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Add rule · шаг 1 — тип, дровер desktop: строки 40 без зазора">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <StepSegments step={1} />
            <WizardTypeStep />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="шаг 2 · Site — sberbank.ru прочитан / ошибка / уже в Through VPN · IP address — пусто">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <StepSegments step={2} />
            <WizardTextStep type="site" value="sberbank.ru" state="filled" />
            <WizardTextStep type="site" value="sberbank" state="error" message="Not a domain" />
            <WizardTextStep type="site" value="youtube.com" state="warning" message={movesHere('proxy')} />
            <WizardTextStep type="ip" />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="шаг 2 · Country — поиск, регион устройства первым, Russia выбрана">
        {stageFor(PHONE_COLUMN + 24, <WizardCountryStep picked="Russia" countries={COUNTRIES.slice(0, 6)} />, 12)}
      </Specimen>
      <Specimen caption="действие и кнопка — Bypass VPN по умолчанию / Through VPN / App: Block недоступен, Add 2">
        {stageFor(PHONE_COLUMN + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <WizardFooter />
            <WizardFooter mode="direct" action="block" />
            <WizardFooter type="app" count={2} />
            <WizardFooter type="site" valid={false} />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="тост F8 — при подключении после правки / после ×">
        {stageFor(360, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <ReconnectToast />
            <UndoToast />
          </div>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Advanced · колонка групп 256 — Catch All и FakeIp, разделитель, группы одним списком (второй строкой — где применяется), New group, строка о порядке, внизу пунктирное «See what applies to a server»">
        {desktopStageFor(ORDERED_GROUPS_COLUMN + 48, <OrderedGroupsList selected="glitch-vpn-rules" hover="work" />, 24)}
      </Specimen>
      <Specimen caption="просмотр «What applies» · тело дровера 504 — сервер как на главной, группы в силе, DNS и откуда он, правила по исходу со счётом и группой — Block, Direct, Route to с целью, Proxy, Everything else">
        {desktopStageFor(SET_DRAWER_BODY + 24, <ServerPreview />, 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Advanced · шапка выбранной группы провайдера 752 — имя и ⋮, строка о сбросе при обновлении подписки, Applies to — заблокированное поле «Glitch VPN servers», строки Split tunneling, Geo files и DNS">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <AdvancedGroupHead group={groupById('glitch-vpn-rules')} />
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="группа провайдера · профиль по http не применён — статус warning-fg и Apply; под ними счёт оставленных записей / только счёт">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RoutingGroupHeader group={groupById('glitch-vpn-rules')} profile={{ pending: true, omitted: 3 }} />
            <RoutingGroupHeader group={groupById('glitch-vpn-rules')} profile={{ omitted: 3 }} />
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="своя группа пользователя — ⋮ открыт: Rename, Export, Delete; у группы по умолчанию и у группы провайдера — только Export; Applies to свёрнут — значением отмеченные группы серверов">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12, paddingBottom: 72 }}>
            <AdvancedGroupHead group={groupById('work')} menu={{ Delete: 'hover' }} />
          </div>
        ), 24)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="своя группа · строка Applies to со значением — отмеченные группы серверов / All servers / провайдер группы удалён, набор пуст — в шапке «Applies to no servers», значение «No servers»">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <RoutingGroupHeader group={groupById('work')} />
              <AppliesToRow group={groupById('work')} state="hover" />
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <RoutingGroupHeader group={groupById('mine')} />
              <AppliesToRow group={groupById('mine')} />
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <RoutingGroupHeader group={EMPTIED_GROUP} />
              <AppliesToRow group={EMPTIED_GROUP} />
            </div>
          </div>
        ), 24)}
      </Specimen>
      <Specimen caption="Applies to · тело дровера 504 — Selected servers, отмечены My own servers и Glitch VPN servers / All servers">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <AppliesToChoice group={groupById('work')} />
            <AppliesToChoice group={groupById('mine')} />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="New group · тело дровера 504 — имя, источник: пусто / копия правил группы провайдера / по ссылке; Create неактивна без имени">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <NewGroupForm />
            <NewGroupForm name="Glitch routes" source="copy" from="glitch-vpn-rules" nameState="filled" />
            <NewGroupForm name="Work" source="link" link="https://example.com/rules/work.json" nameState="filled" />
            <NewGroupFooter valid />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="Delete · F13 — заголовок называет группу, тело — что её правила уходят с ней">
        <div style={{ position: 'relative', width: 448, height: 280 }}>
          <DeleteGroupDialog desktop />
        </div>
      </Specimen>
    </div>
    <Specimen caption="Advanced · секция Rules, таблица — фильтры, строка под курсором, ошибка, правило не применяется (нет geo-файла), кнопка Add rule">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesCard rows={[SAMPLE_RULES[0], { ...SAMPLE_RULES[1], state: 'hover' }, INVALID_RULE, { type: 'geoip', value: 'cn', outcome: 'direct', unsupported: RULE_LEFT_OUT.geoFile }, LONG_RULE]} />
      ), 24)}
    </Specimen>
    <Specimen caption="Type · выбранный тип — зелёный выбранного контрола (PICKED, как выбранный чип фильтра): domain в начале строки, geosite в середине, process в конце; остальные — F1 secondary">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <RuleTypeChoices selected="domain" />
          <RuleTypeChoices selected="geosite" />
          <RuleTypeChoices selected="process" />
        </div>
      ), 24)}
    </Specimen>
    <Specimen caption="выбрано 3 — панель действий вместо Add rule и фильтров; Text">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <RulesToolbar selected={3} />
            <RulesTable rows={NP3_RULES.slice(0, 2)} />
          </div>
          <RulesCard view="text" />
        </div>
      ), 24)}
    </Specimen>
    <Specimen caption="outbound selector · правило — с server / process — без server / Catch All и app / 32 рядом с полем">
      {stageFor(280, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="reject" />
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="route" />
          <OutboundSelector selected="proxy" />
          <OutboundSelector options={APP_OUTBOUNDS} selected="proxy" />
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="direct" height={32} />
          <div style={{ display: 'flex', gap: 8 }}>
            {RULE_OUTBOUNDS.map((o) => <OutboundChip key={o} outcome={o} />)}
          </div>
        </div>
      ))}
    </Specimen>
    <Specimen caption="outbound selector · фокус клавиатуры — кольцо F1 снаружи сегмента, поверх соседей: на выбранном direct, на выбранном proxy, на block рядом с выбранным direct; 32 рядом с полем">
      {desktopStageFor(280, (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <OutboundSelector selected="direct" focus="direct" />
          <OutboundSelector selected="proxy" focus="proxy" />
          <OutboundSelector selected="direct" focus="reject" />
          <OutboundSelector options={NAMED_RULE_OUTBOUNDS} selected="direct" focus="direct" height={32} />
        </div>
      ))}
    </Specimen>
    <Specimen caption="исход — сервер, группа провайдера (его Auto), цепочка; правило провайдера proxy:Amsterdam; цели нет — блок и причина; AmneziaWG — не применяется; цепочка, которую движок не несёт — «Chain not supported by Xray-Core»">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesTable
          rows={[
            ...NAMED_RULES.slice(0, 3),
            { type: 'domain', value: 'sberbank.ru', outcome: 'route', target: { kind: 'server', hops: [{ flag: 'nl', name: 'Amsterdam' }] } },
            NAMED_RULES[4],
            NAMED_RULES[5],
            { ...NAMED_RULES[0], unsupported: RULE_LEFT_OUT.awg },
            { type: 'domain', value: 'bank.example.com', outcome: 'route', target: ROUTE_TARGETS.chain, unsupported: RULE_LEFT_OUT.chain },
          ]}
        />
      ), 24)}
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="форма дровера Add rule · пусто / server, цель не выбрана — Add неактивна / группа / цепочка / process без server (тело дровера 504; рамка дровера — NP31, NP32)">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RuleForm types={DESKTOP_RULE_TYPES} />
            <RuleForm types={DESKTOP_RULE_TYPES} value="twitch.tv" outcome="route" />
            <RuleForm types={DESKTOP_RULE_TYPES} type="geosite" value="openai" outcome="route" target={ROUTE_TARGETS.group} />
            <RuleForm types={DESKTOP_RULE_TYPES} value="bank.example.com" outcome="route" target={ROUTE_TARGETS.chain} />
            <RuleForm types={DESKTOP_RULE_TYPES} type="process" value="steam.exe" outcome="reject" />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <Specimen caption="Text — правила с сервером в Text не попадают">
      {desktopStageFor(ROUTING_RIGHT_ADVANCED + 48, (
        <RulesTextEditor lines={TEXT_RULES.filter((line) => !line.startsWith('prxy'))} errors={{}} state="calm" named={3} />
      ), 24)}
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Route to · тело дровера 504 — Server: провайдеры без Auto across providers; серверы провайдера: его Auto — группа">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RouteTargetBody picked="Glitch VPN" />
            <RouteTargetBody provider="Glitch VPN" picked="Auto" />
          </div>
        ), 12)}
      </Specimen>
      <Specimen caption="Chain · пусто (второй сервер не выбран, × недоступен, Done неактивна) / три сервера — предел, Add server нет">
        {desktopStageFor(SET_DRAWER_BODY + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <RouteTargetBody tab="chain" hops={[ROUTE_TARGETS.chain.hops[0], null]} />
            <BtnSecondary label="Done" block state="disabled" />
            <ChainEditor hops={[...ROUTE_TARGETS.chain.hops, { flag: 'fi', name: 'Ragadas Helsinki 4', provider: 'Glitch VPN', ping: 720 }]} />
          </div>
        ), 12)}
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Модель и раскладка',
          items: [
            'Оба режима правят одни данные: упорядоченный список групп правил (My rules — группа по умолчанию, свои группы пользователя и группа каждого провайдера), у каждой группы — её правила, Split tunneling, Geo files и DNS (K19); вне групп — Catch All и FakeIp. Standard — проекция: то, что он не может показать (keyword, regexp, full, process провайдера), не удаляется и считается одной ссылкой F1 «3 more rules in Advanced mode».',
            'Где применяется группа (B-0398): группа провайдера — только на серверах своего провайдера, это не меняется; своя группа пользователя (и My rules) — на всех серверах («All servers», по умолчанию) или на любом наборе групп серверов, отмеченных чекбоксами: свои серверы пользователя (My own servers) и любые провайдеры. Удалён провайдер из набора — он уходит из набора; набор опустел — группа не применяется нигде и говорит об этом в шапке, на все серверы она не расширяется. Пример: 1 My rules на всех, 2 Glitch VPN, 3 NotAVPN, 4 Work на My own servers и Glitch VPN servers — на своём сервере пользователя в силе 1 и 4, на сервере NotAVPN 1 и 3, на сервере Glitch VPN 1, 2 и 4. При Auto across providers — только группы для всех серверов. Тоглер у каждой группы — вкл/выкл. Первая по порядку применяющаяся группа выигрывает (и для правил process тоже); DNS — первой применяющейся группы, которая его задаёт. Список групп не зависит от сервера: что в силе для сервера, показывает просмотр «See what applies to a server».',
            'Страница — секции, а не карточки: overline и строки. Между секциями 24, от заголовка до строк 12, строки списка — один блок F19, как на телефоне, без зазора (на desktop 40, со второй строкой 48; на телефоне 48 и 56); основные секции не сворачиваются, сворачивается только список правил провайдера. В строке все контролы одной высоты и на одной оси.',
            'Селектор выхода: сегменты бок о бок, 24 (32 рядом с полем 32), padding 0 8, label 14/20, ряд скруглён 8; невыбранный — подложка accent-bg своего выхода, текст fg; выбранный — заливка его accent, текст bg. Фокус клавиатуры — кольцо F1 2px focus (strong-muted) с отступом 2 снаружи сегмента, поверх соседей, зазор 2 между кольцом и сегментом закрашен bg — поэтому кольцо отделено и от залитого выбранного сегмента, и от тонированного соседа. Цвет нейтральный, не accent-blue-fg: синее кольцо на выбранном direct, залитом тем же синим, держалось только на зазоре. Стрелки переносят выбор с сегмента на сегмент, фокус идёт с ним.',
            'Правки применяются при следующем подключении: при подключении тост F8 «Applies on next connection» (внимание, accent-yellow) с «Reconnect»; × у записи — тост «Rule removed» (успех, accent-green) с «Undo», без диалога.',
          ],
        },
        {
          t: 'Standard',
          items: [
            'Тулбар: на desktop одна строка 32 — F1 secondary «Add rule» слева, Routing mode «All through VPN | Selected only» у правого края колонки (сегменты подняты до 32, высоты кнопки). На телефоне «Add rule» во всю ширину, под ним через 8 сегменты во всю ширину.',
            'Список режима — overline BYPASS VPN или THROUGH VPN; пустой — одна строка «No rules». BLOCK: первой строкой пресет «Ads and trackers» с тоглером, дальше записи. PROVIDER RULES: группа провайдера — блок surface без кольца (радиус 8 на desktop, 12 на телефоне) со строкой-шапкой (шеврон, имя, тег «Its servers only» — черновик, тоглер; раскрытая — правила только для чтения в том же блоке), затем строка «Priority: My rules | Provider rules». Тоглер строки провайдера кончается на отступе 12, как у остальных строк колонки. Подпись «Priority» и сегменты стоят в одной строке, пока помещаются целиком; когда не помещаются (длинный перевод, узкая колонка), сегменты уходят под подпись, влево, строка растёт — ни подпись, ни сегмент не обрезаются. В Standard группа провайдера применяется только к своим серверам, правила пользователя — ко всем; «Applies to» нет, и набор серверов, отмеченный своей группе в Advanced, здесь не действует.',
            'Последняя секция — DNS SERVER (K19, DnsStandard): Standard не показывает вкладку Connection, а своей вкладки и экрана DNS нет.',
            'Строка записи — строка одного блока F19, на desktop и на телефоне: на desktop 40, со статусом 48 (на телефоне 48 и 56); padding 0 12, линии border с отступом 12 между строками; hover surface2 по строке. Колонка 24 (public, иконка приложения 24, флаг или код на плашке 24×16, lan), значение code-s и тег body-s muted (Site, App, Country, IP address), статус «Downloading…» с полосой, «IP only», причина, по которой запись не применяется, в muted с самой строкой в 0.4 — «Geo file missing», «Not supported on Android» (черновики), «Overrides Glitch VPN rule», × 12 в слоте 32.',
            'Правило app — и в списке Standard, и в строках правил провайдера — несёт иконку приложения 24 в колонке 24; в таблице Advanced (RuleRow) иконка 16 стоит на первой строке значения, через 8 перед ним. Иконка приложения — его собственная, установленного, обрезанная по кругу; одна и та же во всех темах. Пока не пришла, у приложения без иконки или не установленного — заглушка: диск surface3 с кольцом border и grid_view (глиф типа App) muted-fg — 16 в 32, 12 в 24, без глифа в 16. Рисунки на страницах — выдуманные заглушки, не логотипы.',
            'Телефон: строки одного списка — один блок, группа настроек F19: строка 48, со статусом 56, padding 0 12, линии border с отступом 12 между строками; × 12 кончается на отступе строки, как шеврон. BLOCK — пресет и записи в одном блоке. В PROVIDER RULES группы провайдеров остаются своими блоками surface — у группы своё содержимое; Priority под ними — блок из одной строки, сегменты в нём — плашка surface2 без кольца.',
          ],
        },
        {
          t: 'Add rule',
          items: [
            'Дровер F12 на desktop, шторка F6 без × на телефоне. Заголовок «Add rule»; индикатор шагов — две полосы 4 через 8, пройденные accent-green. Строки выбора — 40 без зазора в дровере, 48 через 8 в шторке. Шаг 1 — четыре строки выбора: Site (public), App (grid_view), Country (language), IP address (lan); нажатие ведёт на шаг 2, где ← возвращает.',
            'Шаг 2: Site — app-input «Domain» с примером example.com, проверка в строке сообщения; домен из противоположного списка — предупреждение «Moves from Through VPN» в той же строке, Add доступна и переносит его; App — тело K18: поиск и строки с чекбоксами, можно несколько; Country — поиск и страны строками выбора с флагом или кодом, регион устройства первым, одна выбрана; IP address — app-input «IP address or range» (192.168.0.0/16).',
            'Внизу, закреплены: сегменты «Bypass VPN | Block» (или «Through VPN | Block») — по умолчанию действие основного списка; у App Block недоступен и под ним «Apps can\'t be blocked». F1 secondary «Add» во всю ширину (с приложениями «Add 2»), неактивна до верного значения. После Add контейнер закрывается, запись — в своём списке.',
          ],
        },
        {
          t: 'Advanced',
          items: [
            'Колонка групп 256 между отступами 24, справа линия border. Сверху — настройки вне групп, строками колонки с padding 0 12 (контролы кончаются там же, где тоглеры групп): Catch All 40 с direct | proxy, Enable FakeIp — подпись, под ней описание (переносится, не режется), чекбокс. Через 12 разделитель border 1px, через 12 группы.',
            'Все группы одним упорядоченным списком: ручка, номер, имя, второй строкой — где группа применяется («All servers», «Glitch VPN servers», отмеченные группы серверов через запятую или «No servers»; счёта правил нет), тоглер. Под списком через 8 F1 secondary «New group» (+), через 8 строка body-s muted «The first group that applies wins». Через 24, внизу колонки — «See what applies to a server»: не настройка и не кнопка списка, поэтому свой вид — во всю ширину колонки, высота контрола, радиус 8, пунктир 1px strong-muted без заливки (hover surface), иконка visibility 16 и label-s по центру. Строки — черновики.',
            'Колонка содержимого с отступом 24 прокручивается целиком и в кадре показана с начала: шапка группы — имя в роли title и ⋮ (F18, меню у правого края): у своей группы пользователя Rename, Export, Delete (danger, открывает F13), у группы по умолчанию и у группы провайдера — только Export. У группы провайдера под шапкой через 4 строка body-s muted «Changes are reset when the subscription updates» (черновик): её правила и DNS правятся, обновление подписки их возвращает; свои DNS-записи — только в группе по умолчанию. Через 8 под ней — состояние профиля провайдера: профиль, пришедший по подписке http, не применён до нажатия — строка body-s warning-fg «Routing profile not applied» (тон предупреждения http, только текст, без кольца у колонки) и через 8 F1 secondary «Apply»; после Apply обе исчезают. Записи, которые профиль провайдера оставил за бортом, — одна строка body-s muted «3 entries left out»: одна, если ничего не ждёт, или через 8 под Apply. Строки — черновики. Импорта в группу нет: импорт — это New group из файла или по ссылке.',
            'Под шапкой строки 40 без зазора: Applies to, Split tunneling ›, Geo files › и DNS › (иконка 16, row-title, значение body muted-fg и глиф 12 muted-fg в конце; hover surface2), затем секция Rules. Строка ничего не раскрывает: значение стоит в ней одной строкой с многоточием, а настройки открываются в дровере F12 на desktop и в шторке F6 без × на телефоне, по одной панели за раз (B-0438; K17, K19). Что открывается из панели — шаг той же панели, не вторая.',
            'Applies to (vpn_lock) — у каждой группы, только в Advanced. Группа провайдера: у края заблокированное поле — коробка поля F2 32, кольцо border (на ступень тише, чем у правимого поля), «Glitch VPN servers» body strong-muted и lock 12 muted-fg в конце; без глифа, hover и фокуса — не открывается. Своя группа пользователя: значение body muted-fg у края — «All servers» или отмеченные группы серверов через запятую, «No servers» у пустого набора — и ›; нажатие открывает панель «Applies to» (vpn_lock): строки выбора K16 «All servers» и «Selected servers», под подписью выбранного «Selected servers» — группы серверов строками с чекбоксом F3: My own servers, затем каждый провайдер («Glitch VPN servers»). Выбор применяется сразу и панель остаётся открытой, закрытие оставляет набор как есть. Отметить можно любой набор; пустой набор не значит «все серверы». Набор опустел — в шапке группы через 4 под именем строка body-s warning-fg «Applies to no servers». Строки — черновики.',
            'New group: дровер F12 на desktop, шторка F6 без × на телефоне, «New group»: «Name» и app-input, секция RULES — строки выбора Empty, Copy rules from another group, Import from file, Import from link. Copy rules from another group открывает под строкой селект K14 с группой, чьи правила копируются, — любой, и группы провайдера тоже: копия одноразовая, при Create; новая группа — своя, обновлений провайдера она не получает и куда применяется, выбирает её Applies to (по умолчанию All servers). По ссылке — под строкой app-input адреса. Внизу F1 secondary «Create» во всю ширину, неактивна без имени. Delete: F13 «Delete "Work"?», «Its rules are deleted with it.», Cancel и Delete. Все строки — черновики.',
            'Просмотр «What applies» (дровер F12 на desktop, шторка F6 на телефоне), только чтение: сверху сервер — select-server-btn, как на главной (заливка surface2 на surface; Change на desktop, › на телефоне), выбирается как на главной — провайдер, затем сервер, Auto across providers среди вариантов; по умолчанию — сервер с главной. Ниже секции через 24: GROUPS — группы в силе по порядку (номер, имя, где применяется); DNS — серверы и Domain Strategy в силе, на строке overline «From My rules»; BLOCK, DIRECT, ROUTE TO, PROXY — в порядке, в котором их применяет ядро (block > direct > маршруты на сервер, группу или цепочку > proxy), со счётом на строке overline, правило — чип типа в колонке 96, значение code-s (переносится), группа body-s muted в конце; в ROUTE TO через 4 под значением, по колонкам значения и группы, — arrow_forward 12 muted и цель, как её пишет таблица правил: сервер флагом и именем, группа vpn_lock 12 и «<Провайдер> Auto», цепочка серверами по одному в строке 16 с номерами; правило провайдера proxy:<имя> — сервер; правило, которое решает более ранняя группа, не показано; последней строкой «Everything else → Proxy» — исход Catch All в цвете выхода. Строки — черновики.',
            'Rules — секция, не карточка: строка 32 — overline RULES, поиск F2 compact фиксированной ширины 240, «Table | Text» поднят до 32; все контролы 32 по центру строки; шеврона нет — основная секция не сворачивается. Под ней через 8 чипы фильтров или «3 selected» с Direct, Proxy, Block, Delete — compact 24, с переносом по краю колонки: поиск им ширину не отдаёт.',
            'Строки правил лежат на странице: заливки в покое нет, hover surface2, отмеченная — заливка surface3 без кольца, под курсором не меняется, чекбокс F3 как есть; радиус 8, строки через 4, чтобы две отмеченные не сливались в одну заливку. Чип типа — заливка surface3, без кольца.',
            'Значение правила не режется (F2, «Ширина и перенос»): оно переносится на границе токена (/ . : ,), строка растёт строками по 16, чекбокс, тип, выход и действия остаются на первой строке. Ошибка под строкой — от колонки типа, бюджет по ширине строки, не обрезается.',
            'Добавление и правка на desktop — дровер F12 с формой телефона (K21, NM24–NM26): F1 secondary «Add rule» с + во всю ширину под строкой заголовка Rules (в выборе его нет) открывает пустую «Add rule», карандаш в строке правила — «Edit rule» с его значениями. Type — F1 secondary 32 (контролы дровера desktop — 32, F12) с одним выбором, перенос строк, выбранный — зелёный выбранного контрола (PICKED); типы — domain, full, keyword, regexp, geosite, geoip, ip/cidr, app, process; Value — поле F2 в code со строкой сообщения; Action — выход 32, с server через 8 под ним цель 32 во всю колонку. Футер: Add — F1 secondary во всю ширину, неактивна без значения; в Edit rule — Delete (F1 danger) и Save рядом. Нажатие на цель заменяет содержимое дровера выбором Route to с ←, Add и Save неактивны, пока цели нет. Дровер закрывается после Add, Save и Delete.',
            'Text — редактор с номерами строк, строка переносится на границе токена, ошибка с меткой и сообщением на всю ширину колонки текста, не обрезается; Save неактивна рядом с Cancel.',
          ],
        },
        {
          t: 'Исход — сервер, группа, цепочка (B-0182)',
          items: [
            'Кроме reject, direct и proxy правило может назвать, куда идёт его трафик: сервер (провайдера или свой), группу — балансировщик провайдера, его Auto, — или цепочку из 2–3 серверов, где последний выпускает трафик (B-0177). Auto across providers, группы в цепочке и сервер дважды — нельзя. Правила app: и process: такого исхода не берут: у app — direct | proxy, у process — reject | direct | proxy. Только в Advanced: Standard такие правила не показывает и считает в «N more rules in Advanced mode».',
            'Выход: четвёртый сегмент «server» (ЧЕРНОВИК) в цветах proxy — трафик всё равно идёт через VPN. Выбран — через 8 под выходом цель: коробка селекта K14 (bg, кольцо strong-muted, fg под курсором) во всю ширину колонки: флаг 16×12 и имя body, у группы vpn_lock 16 и «Glitch VPN Auto», у цепочки серверы через arrow_forward 12 muted; имена режутся многоточием (F7); в конце arrow_forward_ios 12 muted. Пустая — «Choose a server» в muted, Add неактивна.',
            'В таблице исход в колонке RULE — имя цели в fg со знаком, как везде, где цель названа (K24, What applies); цвет proxy остаётся только у сегмента «server» селектора: сервер — флаг и имя code-s; группа — vpn_lock 12 и «<Провайдер> Auto»; цепочка — серверы по одному в строке 16, перед каждым номер code-s muted, строка правила растёт на строку за каждый следующий сервер. Правило провайдера proxy:<имя> — сервер этого провайдера с таким именем (несколько с одним именем — группа), пишется как сервер.',
            'Цели нет — сервер удалён, провайдер его убрал, у цепочки пропал сервер, у сервера сменились ключ или адрес: правило блокирует то, что совпало, — не proxy и не direct, цепочка не укорачивается. Строка — кольцо danger, на месте флага пропавшего сервера warning 12, имя в danger, под строкой причина body-s danger: «Server not found, traffic blocked», «Chain server not found, traffic blocked» (черновики); считается в Errors. Движок сессии не может собрать цель (Xray-Core сцепляет только vless, vmess, ss, trojan) — так же. Причина строки 0.4 под ней называет цепочку и движок: «Chain not supported by Xray-Core» (черновик). При закреплённом AmneziaWG правила не применяются: строка 0.4 и «Not supported by AmneziaWG».',
            'Route to (ЧЕРНОВИК): нажатие на цель открывает выбор — содержимое дровера F12 на desktop и шторки F6 на телефоне с ← (шаг глубже, второго контейнера нет). Сверху сегменты K14 «Server | Chain» во всю ширину. Server — выбор с главной (K10) без Auto across providers: провайдер ведёт к своим серверам (K11, ← и имя провайдера, без сводки подписки), его Auto — группа; выбор строки сразу возвращает к правилу.',
            'Chain: серверы по порядку через 8 — номер code-s muted в колонке 12, сервер кнопкой главной select-server-btn на плашке surface2 (Change на desktop, › на телефоне; выбирается как на главной, только серверы, уже взятый — 0.4), × — ghost icon-btn, недоступна, пока серверов два; пустой — та же плашка с «Choose a server». Под ними, пока серверов меньше трёх, F1 link «Add server» (add), строка body-s muted «Traffic goes through each server in order and exits at the last». Футер — F1 secondary «Done» во всю ширину, неактивна, пока не выбраны два сервера. Строки — черновики.',
            'Text не показывает правил с сервером и Save их не трогает: под редактором строка body-s muted «3 rules that route to a server are in Table» (черновик).',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  RULE_LEFT_OUT,
  OUTBOUND,
  RULE_OUTBOUNDS,
  NAMED_RULE_OUTBOUNDS,
  outcomesFor,
  ROUTE_TARGETS,
  ROUTE_MISSING,
  NAMED_RULES,
  RuleOutcome,
  TargetLine,
  RouteTarget,
  ChainHop,
  ChainEditor,
  RouteTargetBody,
  RouteTargetDrawer,
  RouteTargetSheet,
  APP_OUTBOUNDS,
  OutboundSelector,
  OutboundChip,
  CatchAllRow,
  DisclosureRow,
  SplitTunnelingLink,
  Section,
  Sections,
  Chip,
  ChoiceRow,
  PRIORITY_OPTIONS,
  ChoiceList,
  CountryMark,
  ROUTING_MODES,
  LIST_TITLE,
  ListRow,
  BlockRows,
  EntryRow,
  EntryRows,
  MoreRulesLine,
  PresetRow,
  ProviderRuleGroup,
  PriorityRow,
  STANDARD_ENTRIES,
  STANDARD_PROVIDERS,
  RoutingToolbar,
  StandardRouting,
  StepSegments,
  WizardTypeStep,
  WizardTextStep,
  WizardCountryStep,
  WizardFooter,
  AddRuleWizard,
  COUNTRIES,
  ReconnectToast,
  UndoToast,
  ROUTING_SERVERS,
  ROUTING_GROUPS,
  groupById,
  groupName,
  ORDERED_GROUPS_COLUMN,
  ROUTING_RIGHT_ADVANCED,
  UngroupedSettings,
  OrderedGroupsList,
  PreviewAction,
  ServerPreview,
  ServerPreviewContainer,
  RoutingGroupHeader,
  ProviderProfileState,
  AppliesToRow,
  AppliesToSheet,
  AppliesToDrawer,
  EMPTIED_GROUP,
  DeleteGroupDialog,
  NewGroupForm,
  NewGroupFooter,
  NewGroup,
  RulesTableHead,
  RuleRow,
  RulesTable,
  KindChip,
  RuleDrawer,
  RuleTypeChoices,
  RulesToolbar,
  ViewToggle,
  RulesTextEditor,
  RulesCard,
  AdvancedGroupHead,
  NP3_RULES,
  LONG_RULE,
  SAMPLE_RULES,
  INVALID_RULE,
});
