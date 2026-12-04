// Area: servers | K8 · Ping and protocol: the protocol's colour by transport family, the protocol line, the mark of a server that
// sends in the clear. Its rules: K8-ping-protocol.rules.md.

// Colour by transport family: TLS-based blue, QUIC-based green, WireGuard-based yellow; shadowsocks and
// the plain proxies (socks, http), which have no family of their own, strong-muted. An https proxy is a
// proxy over TLS: it reads `https` and takes the TLS blue. The keys are the words the line prints.
const PROTOCOL_COLOR = {
  vless: 'var(--accent-blue-fg)',
  vmess: 'var(--accent-blue-fg)',
  trojan: 'var(--accent-blue-fg)',
  anytls: 'var(--accent-blue-fg)',
  https: 'var(--accent-blue-fg)',
  hysteria2: 'var(--accent-green-fg)',
  tuic: 'var(--accent-green-fg)',
  wg: 'var(--warning-fg)',
  awg: 'var(--warning-fg)',
  ss: 'var(--strong-muted)',
  socks: 'var(--strong-muted)',
  http: 'var(--strong-muted)',
};

// The mark of a server that sends its login and every destination in the clear (a socks or a plain http
// proxy): warning 12 in warning-mark and, 4 after it, the word in warning-fg — the colours of every
// insecure-transport warning (the http link of F2, the http subscription of K11). Draft copy, pending
// the copywriter.
const UNENCRYPTED = 'unencrypted';

function UnencryptedMark({ compact = false }) {
  return (
    <span title={compact ? UNENCRYPTED : undefined} style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: 0 }}>
      <Icon name="warning" size={12} color="var(--warning-mark)" />
      {!compact && <span style={{ ...T.bodyS, color: 'var(--warning-fg)', whiteSpace: 'nowrap' }}>{UNENCRYPTED}</span>}
    </span>
  );
}

// K8 — `protocol transport` in code-s: the protocol in its colour, one space, the transport in muted-fg;
// the transport is optional. `unencrypted` adds the mark in a slot of its own, 8 after the line; `compact`
// is the advanced table's Protocol column (120), where the word does not fit in every locale: the glyph
// alone, the word in its tooltip.
function ProtocolLine({ transport, network, unencrypted = false, compact = false, style }) {
  const line = (
    <span style={{ ...T.codeS, color: PROTOCOL_COLOR[transport], whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0, ...(unencrypted ? null : style) }}>
      {transport}
      {network && <span style={{ color: 'var(--muted-fg)' }}> {network}</span>}
    </span>
  );
  if (!unencrypted) return line;
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, ...style }}>
      {line}
      <UnencryptedMark compact={compact} />
    </span>
  );
}

XP.specs.K8 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Stage padding={16}>
        <SpecGrid
          columns={['в строке', 'в таблице']}
          labelWidth={136}
          colWidth={96}
          rows={[
            { label: 'low · ≤ 150', cells: [<Ping ms={87} />, <Ping ms={87} unit={false} />] },
            { label: 'medium · ≤ 500', cells: [<Ping ms={320} />, <Ping ms={320} unit={false} />] },
            { label: 'high · > 500', cells: [<Ping ms={1200} />, <Ping ms={1200} unit={false} />] },
            { label: 'unavailable', cells: [<Ping ms={null} />, <Ping ms={null} unit={false} />] },
          ]}
        />
      </Stage>
      <Stage padding={16}>
        <SpecGrid
          columns={['protocol line']}
          labelWidth={136}
          colWidth={160}
          rows={[
            specRow('vless', <ProtocolLine transport="vless" network="xhttp" />),
            specRow('vmess', <ProtocolLine transport="vmess" network="ws" />),
            specRow('trojan', <ProtocolLine transport="trojan" network="tcp" />),
            specRow('anytls', <ProtocolLine transport="anytls" network="tcp" />),
            specRow('hysteria2', <ProtocolLine transport="hysteria2" />),
            specRow('tuic', <ProtocolLine transport="tuic" />),
            specRow('wg', <ProtocolLine transport="wg" />),
            specRow('awg', <ProtocolLine transport="awg" />),
            specRow('ss', <ProtocolLine transport="ss" />),
            specRow('socks', <ProtocolLine transport="socks" unencrypted />),
            specRow('http', <ProtocolLine transport="http" unencrypted />),
            specRow('https', <ProtocolLine transport="https" />),
          ]}
        />
      </Stage>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="незашифрованный · строка списка K11 (телефон, 358)">
        <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}>
          <ServerRow {...UNENCRYPTED_SERVER} />
        </Stage>
      </Specimen>
      <Specimen caption={`незашифрованный · строка таблицы K12 (${TABLE_INNER}): знак без слова, слово в подсказке`}>
        {serverTableStage(<TableRow {...UNENCRYPTED_ROW} />)}
      </Specimen>
      <Specimen caption="незашифрованный · сведения: строка K22 и строка значения F19">
        <Stage width={SHEET_BODY + 24} padding={12} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <SummaryRow label="Protocol">
            <ProtocolLine {...UNENCRYPTED_SERVER.protocol} />
          </SummaryRow>
          <SettingsGroup>
            <ServerNameRow name={UNENCRYPTED_SERVER.name} protocol={UNENCRYPTED_SERVER.protocol} />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={2} rules={rulesFrom('cards/K8-ping-protocol.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ProtocolLine,
  UnencryptedMark,
});
