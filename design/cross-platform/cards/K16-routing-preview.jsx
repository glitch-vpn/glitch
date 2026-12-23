// Area: settings | K16 · Routing, what applies to a server: the read-only preview of the rules a connection ends up with, in its
// drawer or sheet.

// ── What applies to a server: a read-only preview ──

// The group whose DNS a connection to `server` uses: the first in order that is on, applies to it and sets
// DNS.
const dnsSource = (server, groups = ROUTING_GROUPS) => groups.find((g) => g.on && g.dns && groupApplies(g, server));

// The rules a connection to Amsterdam 1 ends up with, after the groups' order has settled every match: a
// rule an earlier group already decides is gone. `group` is the group it comes from; a rule that routes to
// a server, group or chain carries its `target`, those of a provider's `routes` among them.
const APPLIED_RULES = [
  { type: 'process', value: 'steam.exe', outcome: 'reject', group: 'mine' },
  { type: 'geosite', value: 'category-ads-all', outcome: 'reject', group: 'example-vpn-rules' },
  { type: 'geosite', value: 'category-ru', outcome: 'direct', group: 'mine' },
  { type: 'ip/cidr', value: '192.168.0.0/16', outcome: 'direct', group: 'mine' },
  { type: 'domain', value: 'sberbank.ru', outcome: 'direct', group: 'example-vpn-rules' },
  { type: 'process', value: 'slack.exe', outcome: 'direct', group: 'work' },
  { type: 'ip/cidr', value: '10.20.0.0/16', outcome: 'direct', group: 'work' },
  { type: 'domain', value: 'netflix.com', outcome: 'route', target: ROUTE_TARGETS.server, group: 'mine' },
  { type: 'domain', value: 'bank.example.com', outcome: 'route', target: ROUTE_TARGETS.chain, group: 'mine' },
  { type: 'domain', value: 'chatgpt.com', outcome: 'route', target: { kind: 'server', hops: [{ flag: 'nl', name: 'Amsterdam' }] }, group: 'example-vpn-rules' },
  { type: 'geosite', value: 'twitch', outcome: 'route', target: ROUTE_TARGETS.group, group: 'work' },
  { type: 'domain', value: 'youtube.com', outcome: 'proxy', group: 'mine' },
  { type: 'process', value: 'telegram.exe', outcome: 'proxy', group: 'example-vpn-rules' },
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

Object.assign(window, {
  ServerPreview,
  ServerPreviewContainer,
});
