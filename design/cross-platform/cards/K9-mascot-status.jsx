// Area: shell | K9 · The status under the mascot, desktop simple and mobile: the states with the lost link's Reconnecting, the
// server's name, the session on the phone, and in a proxy mode the mode's word and the proxy's address; Connect on every look
// taking the pointer, a press and the focus while it connects, and what a screen reader hears (B-0610). Its rules:
// K9-mascot-status.rules.md. The cause under the state is K9-status-cause.jsx.

const STATUS_WORD = { collecting: 'Collecting information', disconnected: 'Not connected', connecting: 'Connecting', connected: 'Connected', reconnecting: 'Reconnecting', switching: 'Switching', error: 'Error' };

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
// `switching` (#840) is a session whose server is being changed while it stays up: the word, with everything
// connected shows left as it is — the timer in green and the traffic, which both go on — and the new server named.
// `cause`: why there is no VPN (K9-status-cause.jsx): its title takes the server's name's line, its line or step what follows, and a
// kill switch that holds goes to the status line, 16 after the state. `word`: the state in another language.
// `killSwitch`: the kill switch holds traffic (K15, B-0186). Not connected or after an error its line takes the
// first empty line under the status — not connected the name line, after an error the phone's traffic line, and on the
// desktop a 16 line of its own 8 under the server.
const PROXY_NOT_RUNNING = { proxy: 'Proxy not running', system: 'System proxy not running' };
// The running proxy in one line of text, where Windows or Android draws it (the tray K49, the notification K46).
const proxyRunning = (mode = 'proxy') => `${connectionModeWord(mode)} ${PROXY_ADDRESS}`;
const STATUS_LINK = { margin: '-4px 0' };

// The status line's words, in every Home's line (K9, the TV's and the tablet's hero K33, Home with Play K42): the state's word, and in a
// proxy mode what stands in its place.
function StatusWords({ state, mode = 'vpn', word = STATUS_WORD[state], linkState }) {
  const proxy = mode !== 'vpn';
  if (proxy && state === 'disconnected') return <span>{PROXY_NOT_RUNNING[mode]}</span>;
  return (
    <>
      {proxy && <span style={{ color: 'var(--strong-muted)' }}>{connectionModeWord(mode)}</span>}
      {proxy && state === 'connected' ? (
        <BtnLink code label={PROXY_ADDRESS} state={linkState} style={STATUS_LINK} />
      ) : (
        <span>
          {word}
          {state === 'collecting' && <StatusDots />}
        </span>
      )}
    </>
  );
}

// Windows only. The retry continues while traffic can leave outside the tunnel.
const TUNNEL_GONE = 'VPN is off, connecting';

function TunnelGoneStatus({ advanced = false }) {
  return (
    <span role="status" style={{ ...(advanced ? T.title : T.bodyS), display: 'flex', alignItems: 'center', gap: 8, maxWidth: '100%', color: 'var(--warning-fg)' }}>
      <Icon name="warning" size={16} color="var(--warning-mark)" />
      <span style={{ textWrap: 'balance' }}>{TUNNEL_GONE}</span>
    </span>
  );
}

function ConnectionStatus({ tunnelGone = false, layout = 'desktop', state = 'disconnected', location = 'Amsterdam 1', duration = '23m 58s', down = '4.2 MB', up = '429.1 KB', mode = 'vpn', linkState, killSwitch = false, cause, word }) {
  const why = causeOf(cause);
  const connected = state === 'connected' || state === 'switching';
  const mobile = layout === 'mobile';
  const reconnecting = state === 'reconnecting';
  const named = state === 'connecting' || connected || reconnecting || state === 'error';
  const holds = killSwitch && (state === 'disconnected' || state === 'error');
  const nameLine = holds && !named ? { display: 'flex', alignItems: 'center', justifyContent: 'center' } : undefined;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8, textAlign: 'center', flexShrink: 0, ...(tunnelGone ? { maxWidth: '100%' } : null), ...(why && mobile ? { boxSizing: 'border-box', maxWidth: '100%', minHeight: 76, padding: '0 var(--spacing-md)' } : null) }}>
      {tunnelGone ? <TunnelGoneStatus /> : (
        <span style={{ ...T.bodyS, color: state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)', whiteSpace: 'nowrap', display: 'flex', alignItems: 'center', gap: 8 }}>
          <StatusWords state={state} mode={mode} linkState={linkState} word={word || causeWord(state, cause)} />
          {mobile && (connected || (reconnecting && !why)) && <span style={{ ...T.codeS, color: connected ? 'var(--accent-green-fg)' : 'var(--muted-fg)' }}>{duration}</span>}
          {why && holds && <span style={{ marginLeft: 8, display: 'flex' }}><KillSwitchNote /></span>}
        </span>
      )}
      {why && <CentredCause cause={why} />}
      {!why && <span style={{ ...T.headline, minHeight: 28, color: 'var(--fg)', ...nameLine }}>{named ? location : holds ? <KillSwitchNote /> : null}</span>}
      {!why && !mobile && holds && named && (
        <div style={{ height: 16, display: 'flex', alignItems: 'center' }}>
          <KillSwitchNote />
        </div>
      )}
      {!why && mobile && (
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
          {holds && named && <KillSwitchNote />}
        </div>
      )}
    </div>
  );
}

const K9_STATES = ['collecting', 'disconnected', 'connecting', 'connected', 'switching', 'reconnecting', 'error'];

// ── K9: Connect while it connects (B-0610) ──

// Connect, on every look, taking the pointer, a press and the focus while it connects, with K9 under it: a tap there
// stops the attempt. Each look answers as it does in its other states; the mascot keeps its loader under F4's hover.
const STOP_COLUMNS = ['at rest', 'pointer · desktop', 'press · phone', 'keyboard focus · desktop', 'D-pad focus · TV'];
const STOP_ROWS = [
  { label: 'Glitch Dog', state: 'connecting' },
  { label: 'Glitch Dog · Reduce motion', state: 'connecting', still: true },
  { label: 'Glitch Dog · reconnecting', state: 'reconnecting' },
  { label: 'Power Comet', state: 'connecting', comet: true },
  { label: 'Power Comet · Reduce motion', state: 'connecting', comet: true, still: true },
];

function StopLook({ row, children }) {
  const looked = row.comet ? <ConnectLookOn>{children}</ConnectLookOn> : children;
  return row.still ? <ReduceMotionOn>{looked}</ReduceMotionOn> : looked;
}

function StopCell({ row, column }) {
  const status = (layout) => <ConnectionStatus layout={layout} state={row.state} location="Amsterdam 1" />;
  const stack = (button, under, gap = 'var(--spacing-lg)') => (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap }}>
      {button}
      {under}
    </div>
  );
  if (column === 4) {
    return (
      <StopLook row={row}>
        <TvZoom>
          <div style={{ width: TV_LEAD, padding: '0 0 12px', background: 'var(--bg)', borderRadius: 8 }}>
            {stack(<HomeConnect state={row.state} width={140} focus focusWidth={TV_FOCUS_PX} focusHover />, <TvHeroStatus state={row.state} />, 4)}
          </div>
        </TvZoom>
      </StopLook>
    );
  }
  const desktop = column !== 2;
  const props = column === 1 || column === 2 ? { hover: true } : column === 3 ? { focus: true } : {};
  return (
    <StopLook row={row}>
      <Stage platform={desktop ? 'desktop' : undefined} padding="8px 16px">
        {stack(<HomeConnect state={row.state} {...props} />, status(desktop ? undefined : 'mobile'))}
      </Stage>
    </StopLook>
  );
}

// Play (K42) on the same columns: it has no TV.
function PlayStopRow() {
  const cell = (props, platform) => (
    <Stage platform={platform} padding="16px">
      <div style={{ display: 'flex', justifyContent: 'center' }}>
        <PlayBtn state="connecting" {...props} />
      </div>
    </Stage>
  );
  return [cell({}, 'desktop'), cell({ hover: true }, 'desktop'), cell({ pressed: true }), cell({ focus: true }, 'desktop'), null];
}

// What a screen reader hears for Connect while it connects, on every look, and what the visor or the glyph shows under
// the pointer, a press or the focus. The label is the action, as in the other states; the status line, a polite live region, says the state.
const STOP_SPEECH = [
  ['Glitch Dog', 'connecting', 'loader, F4 hover: the frame shifts colour', 'Cancel connection', 'Отменить подключение'],
  ['Glitch Dog', 'reconnecting', 'loader, F4 hover: the frame shifts colour', 'Disconnect', 'Отключить'],
  ['Power Comet', 'connecting', 'the power glyph, the outline 2 wider', 'Cancel connection', 'Отменить подключение'],
  ['Power Comet', 'reconnecting', 'the power glyph, the outline 2 wider', 'Disconnect', 'Отключить'],
  ['Play', 'connecting', 'stop, the outline 1 wider (pointer) or 2 (press)', 'Cancel connection', 'Отменить подключение'],
  ['Play', 'reconnecting', 'stop', 'Disconnect', 'Отключить'],
  ['every look', 'disconnecting', 'a press connects once the stop is done; only the focus ring shows', 'Connect', 'Подключить'],
];

function StopSpeechTable() {
  const word = { font: "400 12px/16px 'JetBrains Mono', monospace", color: 'var(--fg)' };
  const note = { font: "400 12px/16px 'Fira Sans', sans-serif", color: 'var(--strong-muted)' };
  return (
    <div style={{ display: 'grid', gridTemplateColumns: '120px 112px 320px 224px 224px', gap: '8px 24px', alignItems: 'baseline' }}>
      {['look', 'state', 'under pointer, press, focus', 'EN label (and the pointer tip)', 'RU label'].map((h) => (
        <span key={h} style={SPEC_HEAD}>
          {h}
        </span>
      ))}
      {STOP_SPEECH.map((r) => (
        <React.Fragment key={r[0] + r[1]}>
          <span style={SPEC_ROW}>{r[0]}</span>
          <span style={word}>{r[1]}</span>
          <span style={note}>{r[2]}</span>
          <span style={word}>{r[3]}</span>
          <span style={word}>{r[4]}</span>
        </React.Fragment>
      ))}
    </div>
  );
}

function ConnectStopsSpecimens() {
  return (
    <>
      <span style={SPEC_HEAD}>Connect while connecting — pointer, press and focus on every look; a tap (OK on TV) stops the attempt (B-0610, approved 2026-12-03)</span>
      <SpecGrid
        columns={STOP_COLUMNS}
        labelWidth={128}
        align="start"
        gap="16px 16px"
        rows={[
          ...STOP_ROWS.map((row) => ({ label: row.label, cells: STOP_COLUMNS.map((_, i) => <StopCell row={row} column={i} />) })),
          { label: 'Play (K42)', cells: PlayStopRow() },
        ]}
      />
      <span style={SPEC_HEAD}>What the screen reader hears — the Connect label while connecting</span>
      <StopSpeechTable />
    </>
  );
}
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
        { label: 'Auto, no node named', cells: K9_STATES.map((s) => (s === 'connecting' || s === 'connected' ? <Stage padding="16px 24px"><ConnectionStatus state={s} location={BALANCING} /></Stage> : null)) },
        { label: 'mobile, Proxy', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus layout="mobile" state={s} mode="proxy" /></Stage>) },
        { label: 'desktop, System proxy', cells: K9_STATES.map((s) => <Stage padding="16px 24px"><ConnectionStatus state={s} mode="system" /></Stage>) },
      ]}
    />
    <ConnectStopsSpecimens />
    <CauseSpecimens />
    <SpecRules columns={3} rules={rulesFrom('cards/K9-mascot-status.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TUNNEL_GONE,
  TunnelGoneStatus,
  ConnectionStatus,
  StatusWords,
  PROXY_NOT_RUNNING,
  proxyRunning,
  STATUS_WORD,
  StatusDots,
});
