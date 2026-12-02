// Area: shell | K9 · The status under the mascot, desktop simple and mobile: the states with the lost link's Reconnecting, the
// server's name, the session on the phone, and in a proxy mode the mode's word and the proxy's address. Its rules: K9-mascot-status.rules.md.

const STATUS_WORD = { collecting: 'Collecting information', disconnected: 'Not connected', connecting: 'Connecting', connected: 'Connected', reconnecting: 'Reconnecting', error: 'Error' };

// The three dots after «Collecting information»: a slot of three dots' width, so the centred line never
// moves, the dots coming in one by one — none, one, two, three — over 1.2s, 0.3s a step, and again
// (st-dot1…3 on the page). With reduced motion all three stand still. The drawing starts the cycle at its
// last step, so a still frame shows all three.
const STATUS_DOTS_CYCLE = '1.2s';
const STATUS_DOTS_PHASE = '-0.9s';

function StatusDots() {
  return (
    <span aria-hidden="true" style={{ display: 'inline-flex' }}>
      {[1, 2, 3].map((n) => (
        <span key={n} style={{ animation: `st-dot${n} ${STATUS_DOTS_CYCLE} step-end ${STATUS_DOTS_PHASE} infinite` }}>.</span>
      ))}
    </span>
  );
}

// K9 — the status under the mascot, centred. Status in body-s (danger on error), the server's name in
// headline fg; under a balancer, the pool («Balancing across 30 servers») until the core names the node.
// Disconnected has no name: the line keeps its 28, empty. Mobile adds the session timer to the status
// line and keeps the traffic line's 16 in every state. `collecting` is the start, before the core's first
// status: «Collecting information» and its dots, the name and traffic lines empty.
// `mode` proxy or system (K15): the status line leads with the mode's word in strong-muted, and while connected the
// address apps reach takes the state word's place as an F1 link · code («Proxy 127.0.0.1:10808»): it opens the
// proxy's address and credentials (K22's drawer on the desktop, sheet on the phone). The link's 24 box sits on the
// line's 16 with 4 over and under, so the line does not grow when it connects. Connecting and an error keep their
// word after the mode's; disconnected is one phrase, «Proxy not running». Slots 8 apart, told apart by colour and
// face, no separator glyph. `linkState`: the link's F1 state.
// `reconnecting` is the link lost under a running session while the core calls it down and brings it back: the word of
// Home with Play (K42), the server still named, the phone's timer running on in muted-fg and no traffic line, since
// nothing passes until the link is back.
const PROXY_NOT_RUNNING = { proxy: 'Proxy not running', system: 'System proxy not running' };
const STATUS_LINK = { margin: '-4px 0' };

function ConnectionStatus({ layout = 'desktop', state = 'disconnected', location = 'Amsterdam 1', duration = '23m 58s', down = '4.2 MB', up = '429.1 KB', mode = 'vpn', address = '127.0.0.1:10808', linkState }) {
  const connected = state === 'connected';
  const mobile = layout === 'mobile';
  const reconnecting = state === 'reconnecting';
  const named = state === 'connecting' || connected || reconnecting || state === 'error';
  const proxy = mode !== 'vpn';
  const stopped = proxy && state === 'disconnected';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8, textAlign: 'center', flexShrink: 0 }}>
      <span style={{ ...T.bodyS, color: state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)', whiteSpace: 'nowrap', display: 'flex', alignItems: 'center', gap: 8 }}>
        {proxy && !stopped && <span style={{ color: 'var(--strong-muted)' }}>{connectionModeWord(mode)}</span>}
        {stopped ? (
          <span>{PROXY_NOT_RUNNING[mode]}</span>
        ) : proxy && connected ? (
          <BtnLink code label={address} state={linkState} style={STATUS_LINK} />
        ) : (
          <span>
            {STATUS_WORD[state]}
            {state === 'collecting' && <StatusDots />}
          </span>
        )}
        {mobile && (connected || reconnecting) && <span style={{ ...T.codeS, color: connected ? 'var(--accent-green-fg)' : 'var(--muted-fg)' }}>{duration}</span>}
      </span>
      <span style={{ ...T.headline, minHeight: 28, color: 'var(--fg)' }}>{named ? location : null}</span>
      {mobile && (
        <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 24, ...T.codeS, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>
          {connected && (
            <>
              <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <Icon name="arrow_downward" size={12} />
                {down}
              </span>
              <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <Icon name="arrow_upward" size={12} />
                {up}
              </span>
            </>
          )}
        </div>
      )}
    </div>
  );
}

const K9_STATES = ['collecting', 'disconnected', 'connecting', 'connected', 'reconnecting', 'error'];
const BALANCING = 'Balancing across 30 servers';

XP.specs.K9 = () => (
  <Spec>
    <SpecGrid
      columns={K9_STATES}
      labelWidth={96}
      align="start"
      gap="16px 24px"
      rows={[
        { label: 'desktop simple', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus state={s} /></Stage>) },
        { label: 'mobile', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus layout="mobile" state={s} /></Stage>) },
        { label: 'Auto, узел не назван', cells: K9_STATES.map((s) => (s === 'connecting' || s === 'connected' ? <Stage padding="16px 24px"><ConnectionStatus state={s} location={BALANCING} /></Stage> : null)) },
        { label: 'mobile, Proxy', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus layout="mobile" state={s} mode="proxy" /></Stage>) },
        { label: 'desktop, System proxy', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus state={s} mode="system" /></Stage>) },
      ]}
    />
    <SpecRules columns={3} rules={rulesFrom('cards/K9-mascot-status.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ConnectionStatus,
  STATUS_WORD,
  StatusDots,
});
