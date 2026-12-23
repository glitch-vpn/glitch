// Area: info | K22 · Connection info: the advanced connection strip, the phone's connection card, and reaching the proxy in a
// proxy mode. Its rules: K22-connection-info.rules.md.

// ── K22: the connection strip and the phone's connection card ──

const CONNECTION_STATE = {
  connected: { word: 'Connected', color: 'var(--accent-green-fg)' },
  connecting: { word: 'Connecting', color: 'var(--warning-fg)' },
  disconnecting: { word: 'Disconnecting', color: 'var(--warning-fg)' },
  disconnected: { word: 'Disconnected', color: 'var(--muted-fg)' },
  error: { word: 'Error', color: 'var(--danger-fg)' },
};

// connectionInfo.address.*: what a family's slot says when the core reports no address for it.
const ADDRESS_STATES = {
  pending: 'Not reported yet',
  unsupported: 'Not available on this engine',
  disabled: 'Off for this session',
  failed: 'Could not be checked',
};

const LONG_SERVER_NAME = 'Amsterdam 1 · Amsterdam · AMS-04 · VLESS Reality XHTTP · 10 Gbit/s · unlimited traffic · no logs · streaming and torrents allowed · backup route through Frankfurt';

// An address in code-s fg, or the family's phrase in body-s muted-fg.
function AddressValue({ value, state }) {
  if (state) return <span style={{ ...INFO_NOTE, ...INFO_ONE_LINE }}>{ADDRESS_STATES[state]}</span>;
  return <span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{value}</span>;
}

function StatusWord({ state, word = CONNECTION_STATE[state].word, style }) {
  const look = CONNECTION_STATE[state];
  return <span style={{ ...T.labelS, color: look.color, whiteSpace: 'nowrap', ...style }}>{word}</span>;
}

// A slot of the strip: its parts 8 apart (an icon 12 and its value 4 apart), on the strip's centre line.
// `grow` takes all the strip's free width, the one slot that does; the others keep their own.
function StripSlot({ gap = 8, grow = false, children }) {
  return <div style={{ display: 'flex', alignItems: 'center', gap, flex: grow ? '1 1 0' : '0 0 auto', minWidth: 0 }}>{children}</div>;
}

// advanced, under the window header across the body: 48, padding 0 16, slots 24
// apart, a 1 px border line under it. Values are drawn only while connected; otherwise «-» in muted-fg. `selected` false writes
// connectionInfo.notSelected in the server slot. `ipv4State` / `ipv6State` put a family's phrase in place of
// its address.
// The server's name is the strip's one growing slot: it ends in an ellipsis where it does not fit, shows whole in a
// tooltip on hover (`title`) and is copied whole.
// `proxy` ({ mode }, a proxy mode, K15): while connected the status at the strip's end is a slot like IPv4's — «Proxy»
// in label-s muted-fg for both modes, the shortest word, since the server's name gives way to it — and 8 after it the
// address as K9 writes it, the link that opens the proxy's drawer.
// `twoLines` (B-0632, a proposal): where the one line does not hold every slot whole — the simple window's 688 — the
// strip is two lines of 24 (padding 12 16, 72 in all): the server, the time, the protocol, the traffic and the status
// on the first, in the one line's order; IPv4 and IPv6 alone on the second, whole, from the strip's left edge.
function ConnectionStrip({ state = 'connected', connection = CONNECTION_SAMPLE, selected = true, ipv4State, ipv6State, proxy, twoLines = false }) {
  const c = connection;
  const live = state === 'connected';
  const server = (
    <StripSlot grow>
      {selected ? (
        <>
          <Flag code={c.flag} />
          <span title={c.server} style={{ ...T.bodyS, color: 'var(--fg)', ...INFO_ONE_LINE }}>{c.server}</span>
          <span style={{ ...T.bodyS, color: 'var(--muted-fg)', ...INFO_ONE_LINE }}>{c.country}</span>
        </>
      ) : (
        <span style={{ ...INFO_NOTE, ...INFO_ONE_LINE }}>Server not selected</span>
      )}
    </StripSlot>
  );
  const time = (
    <StripSlot gap={4}>
      <Icon name="avg_time" size={12} color="var(--muted-fg)" />
      {live ? <span style={INFO_CODE}>{c.duration}</span> : NO_VALUE}
    </StripSlot>
  );
  const addresses = (
    <>
      <StripSlot>
        <span style={INFO_LABEL}>IPv4</span>
        {live ? <AddressValue value={c.ipv4} state={ipv4State} /> : NO_VALUE}
      </StripSlot>
      <StripSlot>
        <span style={INFO_LABEL}>IPv6</span>
        {live ? <AddressValue value={c.ipv6} state={ipv6State} /> : NO_VALUE}
      </StripSlot>
    </>
  );
  const rest = (
    <>
      {selected && (
        <StripSlot>
          <ProtocolLine transport={c.transport} network={c.network} unverified={c.unverified} />
        </StripSlot>
      )}
      <StripSlot gap={4}>
        <Icon name="arrow_downward" size={12} color="var(--muted-fg)" />
        {live ? <span style={INFO_CODE}>{c.downloaded}</span> : NO_VALUE}
      </StripSlot>
      <StripSlot gap={4}>
        <Icon name="arrow_upward" size={12} color="var(--muted-fg)" />
        {live ? <span style={INFO_CODE}>{c.uploaded}</span> : NO_VALUE}
      </StripSlot>
      {proxy && live ? (
        <StripSlot>
          <span style={INFO_LABEL}>{PROXY.row.label}</span>
          <ProxyAddressLink />
        </StripSlot>
      ) : (
        <StatusWord state={state} />
      )}
    </>
  );
  if (twoLines) {
    const line = { height: 24, display: 'flex', alignItems: 'center', gap: 24, minWidth: 0 };
    return (
      <div style={{ height: STRIP_TWO_LINES, boxSizing: 'border-box', padding: '12px 16px', display: 'flex', flexDirection: 'column', boxShadow: STRIP_LINE, flexShrink: 0, minWidth: 0 }}>
        <div style={line}>
          {server}
          {time}
          {rest}
        </div>
        <div style={line}>{addresses}</div>
      </div>
    );
  }
  return (
    <div style={{ height: STRIP_HEIGHT, boxSizing: 'border-box', padding: '0 16px', display: 'flex', alignItems: 'center', gap: 24, boxShadow: STRIP_LINE, flexShrink: 0, minWidth: 0 }}>
      {server}
      {time}
      {addresses}
      {rest}
    </div>
  );
}

// ── K22: reaching the proxy, in a proxy mode (K15, B-0030) ──

// What an app needs to reach the proxy: the address, and where the port asks for them (proxyAsksLogin) the login and the
// password.
const PROXY_ACCESS = { address: 'Address', url: 'Copy as URL' };
const proxyAccessValues = (auth) => [
  { id: 'address', label: PROXY_ACCESS.address, value: PROXY_ADDRESS },
  ...(auth ? [{ id: 'login', label: PROXY.login, value: PROXY_SAMPLE.login }, { id: 'password', label: PROXY.password, value: PROXY_SAMPLE.password }] : []),
];
// What «Copy as URL» copies: http://login:password@host:port, or http://host:port without Auth.
const proxyUrl = (auth = true) => `http://${auth ? `${PROXY_SAMPLE.login}:${PROXY_SAMPLE.password}@` : ''}${PROXY_ADDRESS}`;

// The address where a status names it — under the mascot (K9), at the strip's end, in the phone's card, beside the
// advanced home's mode chip (K4): an F1 link · code that opens the panel below.
function ProxyAddressLink({ state, style }) {
  return <BtnLink code label={PROXY_ADDRESS} state={state} style={style} />;
}

// The panel's body, one content in the drawer and the sheet: one F19 block of value rows — Address, Login, Password —
// each its value in code-s fg, wrapping at its tokens, and copy at the end of its label's line, which confirms itself
// (F1 «copied»). Nothing is edited here: the values are set in Settings › Connection › Proxy (K15). `copied`: the
// value just copied, or 'url'.
function ProxyAccessBody({ auth = true, copied = null }) {
  return (
    <SettingsGroup>
      {proxyAccessValues(auth).map((v) => (
        <SettingsGroupValueRow key={v.id} label={v.label} actions={<IconBtn icon="copy" copied={copied === v.id} />}>
          <span style={{ ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP }}>{v.value}</span>
        </SettingsGroupValueRow>
      ))}
    </SettingsGroup>
  );
}

// The footer: «Copy as URL», an F1 secondary across the width with copy — the one string an app that takes a proxy URL
// needs (proxyUrl); it confirms itself, the label stays.
const ProxyAccessFooter = ({ copied = null }) => <BtnSecondary label={PROXY_ACCESS.url} icon="copy" copied={copied === 'url'} block />;

// The desktop: the F12 drawer titled with the mode's word; ×, Esc and the scrim close it. `touch` is a tablet's
// (K36).
function ProxyAccessDrawer({ mode = 'proxy', auth = true, touch = false, ...access }) {
  return (
    <RightDrawer title={connectionModeWord(mode)} touch={touch} footer={<ProxyAccessFooter copied={access.copied} />}>
      <ProxyAccessBody auth={proxyAsksLogin(mode, auth)} {...access} />
    </RightDrawer>
  );
}

// The phone: the F6 sheet without ×, with the mode row's lan; swipe, Back and the scrim close it.
function ProxyAccessSheet({ mode = 'proxy', auth = true, ...access }) {
  return (
    <Sheet title={connectionModeWord(mode)} icon={CONNECTION_MODE.icon} close={false} maxHeight={PHONE_SHEET_MAX} footer={<ProxyAccessFooter copied={access.copied} />}>
      <ProxyAccessBody auth={proxyAsksLogin(mode, auth)} {...access} />
    </Sheet>
  );
}

const SUMMARY_NAME = { ...T.bodyS, color: 'var(--fg)', ...INFO_ONE_LINE };

// The phone's Info screen: K13's setting card with mobiledata_arrows and the status word in its colour;
// under the header the rows, no fill. The session rows — addresses, traffic and duration — read «-» in
// muted-fg without a connection, as the strip does. `selected` false: connectionInfo.notSelected instead of the rows.
// `balancing` names the pool's size in place of one server and its country.
// `proxy` ({ mode }, a proxy mode, K15): the mode's word takes «Connected»'s place in the header, in its green, and not
// running reads K9's phrase; the first row is «Address», the address as K9 writes it, the link that opens the proxy's
// sheet, «-» while the proxy is not running.
function ConnectionSummaryCard({ state = 'connected', connection = CONNECTION_SAMPLE, selected = true, balancing, ipv4State, ipv6State, proxy }) {
  const c = connection;
  const live = state === 'connected';
  const word = proxy ? { connected: connectionModeWord(proxy.mode), disconnected: PROXY_NOT_RUNNING[proxy.mode] }[state] : undefined;
  return (
    <SettingCard icon="mobiledata_arrows" title={<StatusWord state={state} word={word} style={T.label} />}>
      {selected ? (
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          {proxy && <SummaryRow label={PROXY_ACCESS.address}>{live ? <ProxyAddressLink /> : NO_VALUE}</SummaryRow>}
          <SummaryRow label="Provider">
            <span style={SUMMARY_NAME}>{c.provider}</span>
          </SummaryRow>
          <SummaryRow label="Server Name">
            <span style={SUMMARY_NAME}>{balancing ? `Balancing across ${balancing} servers` : c.server}</span>
          </SummaryRow>
          {!balancing && (
            <SummaryRow label="Country">
              <Flag code={c.flag} />
              <span style={SUMMARY_NAME}>{c.country}</span>
            </SummaryRow>
          )}
          <SummaryRow label="Protocol">
            <ProtocolLine transport={c.transport} network={c.network} unverified={c.unverified} />
          </SummaryRow>
          <SummaryRow label="IPv4">{live ? <AddressValue value={c.ipv4} state={ipv4State} /> : NO_VALUE}</SummaryRow>
          <SummaryRow label="IPv6">{live ? <AddressValue value={c.ipv6} state={ipv6State} /> : NO_VALUE}</SummaryRow>
          <SummaryRow label="Downloaded">{live ? <span style={INFO_CODE}>{c.downloaded}</span> : NO_VALUE}</SummaryRow>
          <SummaryRow label="Uploaded">{live ? <span style={INFO_CODE}>{c.uploaded}</span> : NO_VALUE}</SummaryRow>
          <SummaryRow label="Duration">{live ? <span style={INFO_CODE}>{c.duration}</span> : NO_VALUE}</SummaryRow>
        </div>
      ) : (
        <span style={{ ...T.body, color: 'var(--muted-fg)' }}>Server not selected</span>
      )}
    </SettingCard>
  );
}

XP.specs.K22 = () => (
  <Spec>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="the advanced strip — connected, 40 · body 1124">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip /></Stage>
      </Specimen>
      <Specimen caption="connected — a long server name takes all the free width, then an ellipsis">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip connection={{ ...CONNECTION_SAMPLE, server: LONG_SERVER_NAME }} /></Stage>
      </Specimen>
      <Specimen caption="connected — the core reported no IPv6: the phrase connectionInfo.address.unsupported">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip ipv6State="unsupported" /></Stage>
      </Specimen>
      <Specimen caption="the simple window, 688 — the strip on two lines of 24 (64): the addresses whole on the second (proposal B-0632; IS1, IS2)">
        <Stage platform="desktop" width={SIMPLE_BODY}><ConnectionStrip twoLines /></Stage>
      </Specimen>
      <Specimen caption="688 — the longest IPv6, eight groups of four: the address line has room, and nothing is cut">
        <Stage platform="desktop" width={SIMPLE_BODY}><ConnectionStrip twoLines connection={{ ...CONNECTION_SAMPLE, ipv4: '194.171.126.243', ipv6: '2a03:0f80:0381:76cb:1d4e:9a02:7c3f:e001' }} /></Stage>
      </Specimen>
      <Specimen caption="connecting — the session values «-», the status accent-yellow">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip state="connecting" /></Stage>
      </Specimen>
      <Specimen caption="not connected — a server chosen">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip state="disconnected" /></Stage>
      </Specimen>
      <Specimen caption="no server chosen — connectionInfo.notSelected">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip state="disconnected" selected={false} /></Stage>
      </Specimen>
      <Specimen caption="the status — label-s in the state's colour, connectionInfo.state">
        <Stage platform="desktop" width={ADVANCED_BODY} padding="12px 16px" style={{ display: 'flex', gap: 24 }}>
          {Object.keys(CONNECTION_STATE).map((s) => (
            <StatusWord key={s} state={s} />
          ))}
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="the phone's card — connected, 358">{infoPhoneStage(<ConnectionSummaryCard />)}</Specimen>
      <Specimen caption="connected — a balancer pool, IPv6 not reported">{infoPhoneStage(<ConnectionSummaryCard balancing={4} ipv6State="pending" />)}</Specimen>
      <Specimen caption="not connected — the session values «-»">{infoPhoneStage(<ConnectionSummaryCard state="disconnected" />)}</Specimen>
      <Specimen caption="no server chosen">{infoPhoneStage(<ConnectionSummaryCard state="disconnected" selected={false} />)}</Specimen>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="System proxy mode — at the strip's right edge, in place of «Connected», a «Proxy» slot and the address as a link: it opens the drawer with the address and the credentials">
        <Stage platform="desktop" width={ADVANCED_BODY}><ConnectionStrip proxy={{ mode: 'system' }} /></Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="phone, Proxy mode, running — the mode's word in «Connected»'s place, the address as a link on its own row">{infoPhoneStage(<ConnectionSummaryCard proxy={{ mode: 'proxy' }} />)}</Specimen>
      <Specimen caption="phone, Proxy mode, not running — K9's phrase in «Disconnected»'s place">{infoPhoneStage(<ConnectionSummaryCard state="disconnected" proxy={{ mode: 'proxy' }} />)}</Specimen>
      <Specimen caption="the address and the credentials · phone — the sheet's body: Address, Login, Password with copy, Copy as URL at the bottom; the password just copied">
        {infoPhoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <ProxyAccessBody copied="password" />
            <ProxyAccessFooter />
          </div>,
        )}
      </Specimen>
      <Specimen caption="No auth, and System proxy — the address only; Copy as URL with no login, copied">
        {infoPhoneStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <ProxyAccessBody auth={false} />
            <ProxyAccessFooter copied="url" />
          </div>,
        )}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K22-connection-info.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ADDRESS_STATES,
  ConnectionStrip,
  PROXY_ACCESS,
  proxyUrl,
  ProxyAddressLink,
  ProxyAccessBody,
  ProxyAccessFooter,
  ProxyAccessDrawer,
  ProxyAccessSheet,
  ConnectionSummaryCard,
});
