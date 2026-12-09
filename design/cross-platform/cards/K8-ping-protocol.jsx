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

// K8 — `protocol security transport` in code-s: the protocol and its security in the protocol's colour, one
// space between the words, the transport in muted-fg; security and transport are optional. `security` (proposal
// B-0675) is the link's TLS layer where the link chooses one — `reality` or `tls` for vless, vmess and trojan — and is
// absent where the protocol fixes it (hysteria2, tuic, anytls, https) or has none (wg, awg, ss, socks, http, a vless
// or vmess link without TLS). The line is never cut: the rows that carry it give it the room (K11's and K33's ping on
// the name's line, TwoLinesPingAbove; the advanced table's Protocol column of 160), and the transport's ellipsis is
// only a guard for a surface narrower than the ones measured on the card.
// `unencrypted` adds the mark in a slot of its own, 8 after the line; `compact` is the advanced table's Protocol
// column, where the word does not fit in every locale: the glyph alone, the word in its tooltip.
function ProtocolLine({ transport, security, network, unencrypted = false, compact = false, style }) {
  const line = (
    <span style={{ ...T.codeS, display: 'inline-flex', maxWidth: '100%', minWidth: 0, color: PROTOCOL_COLOR[transport], whiteSpace: 'nowrap', ...(unencrypted ? null : style) }}>
      <span style={{ flexShrink: 0, maxWidth: '100%', overflow: 'hidden', textOverflow: 'ellipsis' }}>{security ? `${transport} ${security}` : transport}</span>
      {network && <span style={{ color: 'var(--muted-fg)', whiteSpace: 'pre', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 }}> {network}</span>}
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

// ── B-0675, proposal: the link's security on the line ──

// The surfaces the line is measured on, at their real widths: the phone's Home list on a 320 phone (K11's sheet body
// there) and on a 390 one, the advanced table's Protocol column as proposed — 160 holds 22 code-s characters, the
// longest line «trojan tls httpupgrade» — and the TV's server list beside the country column, folded to its flags while
// the D-pad is in the list (40) and open while it is in the countries (148), 16 from the list.
const SECURITY_PHONE_BODY = 288;
const SECURITY_TABLE_PROTOCOL = 160;
const securityTvList = (column) => TV_MAIN - column - 16;

// The longest real cases: the longest line with tls, the longest with reality, a VLESS link with neither TLS nor VLESS
// encryption and its mark, a four-figure ping, a long server name, and a Favourites row with its provider.
const SECURITY_SERVERS = [
  { flag: 'nl', name: 'Amsterdam 1 Amsterdam Premium 2', protocol: { transport: 'vless', security: 'reality', network: 'xhttp' }, ping: 87 },
  { flag: 'de', name: 'Sindre Germany', protocol: { transport: 'trojan', security: 'tls', network: 'httpupgrade' }, ping: 320 },
  { flag: 'fi', name: 'Ragadas Helsinki 4', protocol: { transport: 'vless', network: 'tcp', unencrypted: true }, ping: 1200 },
  { flag: 'tr', name: 'Mira Istanbul', protocol: { transport: 'vmess', security: 'tls', network: 'grpc' }, ping: 140 },
  { flag: 'us', name: 'Chicago 3', protocol: { transport: 'hysteria2' }, ping: 96 },
];
const SECURITY_FAVOURITE = { flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', provider: 'Example VPN', protocol: { transport: 'vless', security: 'reality', network: 'tcp' }, ping: 87 };
const SECURITY_TABLE_ROWS = [
  { flag: 'nl', name: 'Amsterdam 1 Amsterdam Premium 2', ping: 87, protocol: { transport: 'vless', security: 'reality', network: 'xhttp' }, updated: '01.11.2026' },
  { flag: 'de', name: 'Sindre Germany', ping: 320, protocol: { transport: 'trojan', security: 'tls', network: 'httpupgrade' }, updated: '12.01.2027' },
  { flag: 'fi', name: 'Ragadas Helsinki 4', ping: 1200, protocol: { transport: 'vless', network: 'tcp', unencrypted: true }, updated: '22.04.2026' },
  { flag: 'tr', name: 'Mira Istanbul', ping: 140, protocol: { transport: 'vmess', security: 'tls', network: 'grpc' }, updated: '15.03.2026' },
];

// The looks the proposal set aside, drawn beside the chosen one so the person compares them on one line.
function RejectedSecurityLook({ securityColor }) {
  return (
    <span style={{ ...T.codeS, color: PROTOCOL_COLOR.vless, whiteSpace: 'nowrap' }}>
      vless <span style={{ color: securityColor }}>reality</span>
      <span style={{ color: 'var(--muted-fg)' }}> xhttp</span>
    </span>
  );
}

// `pingAbove` false draws the row with the ping in a column of its own beside both lines: the rejected first proposal's
// row, where the line gives way.
const securityRows = (body, pingAbove = true) => (
  <Stage width={body + 24} padding={12} style={{ ...SURFACE_STAGE, display: 'flex', flexDirection: 'column', gap: 8 }}>
    {SECURITY_SERVERS.map((s) => (
      <ServerRow key={s.name} {...s} home pingAbove={pingAbove} />
    ))}
    <ServerRow {...SECURITY_FAVOURITE} home pingAbove={pingAbove} />
  </Stage>
);

// The D-pad in the list (the column folded) holds every row's button slots; in the countries (the column open) it
// does not, and a row keeps only its star's slot.
const securityTvRows = (column, focused, pingAbove = true) => (
  <TvZoom width={securityTvList(column)} style={{ background: 'var(--bg)', padding: 12, boxSizing: 'content-box' }}>
    <TvListHeld.Provider value={focused != null}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        {SECURITY_SERVERS.map((s, i) => (
          <TvServerRow key={s.name} {...s} favourite={i === 3} focus={i === focused ? 'row' : null} pingAbove={pingAbove} />
        ))}
      </div>
    </TvListHeld.Provider>
  </TvZoom>
);

const SECURITY_ROW = { display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' };

function SecuritySpecimens() {
  return (
    <>
      <div style={SECURITY_ROW}>
        <Specimen caption="B-0675 proposal · a line with the security word">
          <Stage padding={16}>
            <SpecGrid
              columns={['protocol line']}
              labelWidth={216}
              colWidth={240}
              rows={[
                specRow('vless · reality', <ProtocolLine transport="vless" security="reality" network="tcp" />),
                specRow('vless · reality', <ProtocolLine transport="vless" security="reality" network="xhttp" />),
                specRow('vless · tls', <ProtocolLine transport="vless" security="tls" network="ws" />),
                specRow('vmess · tls', <ProtocolLine transport="vmess" security="tls" network="grpc" />),
                specRow('trojan · tls, always', <ProtocolLine transport="trojan" security="tls" network="tcp" />),
                specRow('trojan · reality', <ProtocolLine transport="trojan" security="reality" network="tcp" />),
                specRow('the longest · 22 characters', <ProtocolLine transport="trojan" security="tls" network="httpupgrade" />),
                specRow('vmess · no TLS', <ProtocolLine transport="vmess" network="ws" />),
                specRow('vless · no TLS, with encryption', <ProtocolLine transport="vless" network="xhttp" />),
                specRow('vless · no TLS and no encryption', <ProtocolLine transport="vless" network="tcp" unencrypted />),
                specRow('hysteria2, tuic, anytls, https', <ProtocolLine transport="hysteria2" />),
                specRow('wg, awg, ss', <ProtocolLine transport="awg" />),
              ]}
            />
          </Stage>
        </Specimen>
        <Specimen caption="rejected · the security word's colour">
          <Stage padding={16}>
            <SpecGrid
              columns={['vless reality xhttp']}
              labelWidth={200}
              colWidth={160}
              rows={[
                specRow('chosen · the protocol’s colour', <ProtocolLine transport="vless" security="reality" network="xhttp" />),
                specRow('fg', <RejectedSecurityLook securityColor="var(--fg)" />),
                specRow('strong-muted', <RejectedSecurityLook securityColor="var(--strong-muted)" />),
                specRow('muted-fg, like the transport', <RejectedSecurityLook securityColor="var(--muted-fg)" />),
              ]}
            />
          </Stage>
        </Specimen>
      </div>
      <div style={SECURITY_ROW}>
        <Specimen caption={`B-0675 · K11 on Home, phone 320 (${SECURITY_PHONE_BODY}): ping in the name row, 192 on the protocol line up to the star`}>{securityRows(SECURITY_PHONE_BODY)}</Specimen>
        <Specimen caption={`B-0675 · K11 on Home, phone 390 (${SHEET_BODY}): the same, 262 on the protocol line`}>{securityRows(SHEET_BODY)}</Specimen>
      </div>
      <div style={SECURITY_ROW}>
        <Specimen caption="B-0675 · K33 on TV: D-pad in the list, country column collapsed (40), the line up to the buttons">{securityTvRows(40, 1)}</Specimen>
        <Specimen caption="B-0675 · K33 on TV: country column open (148), 167 on the line up to the star slot">{securityTvRows(148, null)}</Specimen>
      </div>
      <div style={SECURITY_ROW}>
        <Specimen caption={`B-0675 · K12 rows (${TABLE_INNER}): Protocol ${SECURITY_TABLE_PROTOCOL}, Server yields 40`}>
          {serverTableStage(
            <div style={{ display: 'flex', flexDirection: 'column' }}>
              {SECURITY_TABLE_ROWS.map((r) => (
                <TableRow key={r.name} {...r} protocolWidth={SECURITY_TABLE_PROTOCOL} />
              ))}
            </div>,
          )}
        </Specimen>
        <Specimen caption={`rejected · Protocol as it is, ${PROTOCOL_COLUMN}: the line is cut`}>{serverTableStage(<TableRow {...SECURITY_TABLE_ROWS[0]} />)}</Specimen>
      </div>
      <div style={SECURITY_ROW}>
        <Specimen caption={`rejected · the first proposal, 320 (${SECURITY_PHONE_BODY}): the ping in its own column, the line cut`}>{securityRows(SECURITY_PHONE_BODY, false)}</Specimen>
        <Specimen caption="rejected · the first proposal on TV, country column open: the protocol is cut too">{securityTvRows(148, null, false)}</Specimen>
      </div>
    </>
  );
}

XP.specs.K8 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Stage padding={16}>
        <SpecGrid
          columns={['in the row', 'in the table']}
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
      <Specimen caption="unencrypted · a K11 list row (phone, 358)">
        <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}>
          <ServerRow {...UNENCRYPTED_SERVER} />
        </Stage>
      </Specimen>
      <Specimen caption={`unencrypted · a K12 table row (${TABLE_INNER}): the glyph with no word, the word in the tip`}>
        {serverTableStage(<TableRow {...UNENCRYPTED_ROW} />)}
      </Specimen>
      <Specimen caption="unencrypted · the details: a K22 row and an F19 value row">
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
    <SecuritySpecimens />
    <SpecRules columns={2} rules={rulesFrom('cards/K8-ping-protocol.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ProtocolLine,
  UnencryptedMark,
});
