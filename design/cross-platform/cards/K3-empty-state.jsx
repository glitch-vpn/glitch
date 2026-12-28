// Area: shell | K3 · The empty state, No servers, and the same place while a subscription is in and has brought none.
// Its rules: K3-empty-state.rules.md.

// ── Empty state "No servers" ──
// layout: desktop (simple body) · advanced (servers-table, text-to-button gap 16) · mobile (full-width button).
// actions=false hides the button under an open drawer but keeps its room, so the home does not shift.
// TV (K33): `focus` draws the button as the one the D-pad holds; `title` and `body` are the words of an empty
// provider's list, which is the same state with another cause and no button of its own.
function EmptyState({ layout = 'desktop', actions = true, focus = false, title = 'No servers', body = 'Add your VPN subscription or your own config' }) {
  const mobile = layout === 'mobile';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: layout === 'advanced' ? 'var(--spacing-md)' : 'var(--spacing-lg)', width: mobile ? 300 : undefined, maxWidth: '100%' }}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-sm)', width: 300, maxWidth: '100%', color: 'var(--strong-muted)', textAlign: 'center' }}>
        <span style={T.headline}>{title}</span>
        {body && <span style={{ ...T.body, textWrap: 'balance' }}>{body}</span>}
      </div>
      <div style={{ display: 'flex', width: mobile ? '100%' : undefined, visibility: actions ? 'visible' : 'hidden' }}>
        <BtnPrimary label="Add configuration" block={mobile} state={focus ? 'focus' : 'calm'} />
      </div>
    </div>
  );
}

// ── The same place, a subscription in and no servers ──

// What the provider's answer said, in the body's place: a card with the provider's words, their link the only thing to press.
// `raised`: on a sheet or a drawer, itself surface, the card is surface2. `support` adds the support address in text where nothing opens a browser (the TV).
function ProviderSaid({ text = PROVIDER_SAID, support, words = 'From the provider', raised = false }) {
  return (
    <div style={{ width: '100%', boxSizing: 'border-box', padding: 12, borderRadius: 'var(--round-card)', background: raised ? 'var(--surface2)' : 'var(--surface)', display: 'flex', flexDirection: 'column', gap: 4, textAlign: 'left' }}>
      <span style={{ ...T.labelS, color: 'var(--muted-fg)' }}>{words}</span>
      <span style={{ ...T.body, color: 'var(--fg)', overflowWrap: 'break-word' }}>{text}</span>
      {support && <span style={{ ...T.codeS, color: 'var(--strong-muted)', overflowWrap: 'anywhere' }}>{support}</span>}
    </div>
  );
}

// reason: an entry of NO_SERVERS or KILL_SWITCH_DOWNLOAD. message: ProviderSaid's text, in the body's place. loading: the fetch runs, started by the
// person or by the app itself: the title says so, the action holds its place and width with the F1 loader. second: a quieter
// button beside the action — Update where the action is another one (not under the kill switch, whose button is the only step),
// Delete on the TV, whose head has no ⋮; null for none.
// words: the actions in another language than the pages'. The body keeps its line
// while loading, so nothing moves.
function WaitingState({ reason = NO_SERVERS.offline, layout = 'desktop', message, support, loading = false, focus = false, second = ['update', 'allow', 'again', 'setting'].includes(reason.action) ? null : NO_SERVERS_ACTION.update, words = {} }) {
  const mobile = layout === 'mobile';
  const label = words[reason.action] || NO_SERVERS_ACTION[reason.action];
  const primary = label && <BtnPrimary label={label} block={mobile} state={loading ? 'loading' : focus ? 'focus' : 'calm'} style={mobile ? undefined : { minWidth: 120 }} />;
  const other = second && !loading && <BtnSecondary label={second} block={mobile} style={mobile ? undefined : { minWidth: 88 }} />;
  return (
    <div role="status" style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: layout === 'advanced' ? 'var(--spacing-md)' : 'var(--spacing-lg)', width: mobile ? 300 : 340, maxWidth: '100%' }}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-sm)', width: '100%', color: 'var(--strong-muted)', textAlign: 'center' }}>
        <span style={{ ...T.headline, color: 'var(--fg)', textWrap: 'balance', overflowWrap: 'anywhere' }}>{loading ? LOADING_SERVERS : reason.title}</span>
        {message && !loading ? <ProviderSaid text={message} support={support} /> : reason.body && <span style={{ ...T.body, textWrap: 'balance', visibility: loading ? 'hidden' : undefined }}>{reason.body}</span>}
      </div>
      {(primary || other) && <div style={{ display: 'flex', flexDirection: mobile ? 'column' : 'row', justifyContent: 'center', gap: 'var(--spacing-sm)', width: mobile ? '100%' : undefined }}>
        {mobile ? <>{primary}{other}</> : <>{other}{primary}</>}
      </div>}
    </div>
  );
}

// The subscription itself where Home has no head for it (Button): in the select-server button's place, F19's row with its name, when
// it was last tried and ⋮ with Details and Delete.
const WAITING_MENU = [{ icon: 'info', label: 'Details' }, { icon: 'delete_forever', label: 'Delete', danger: true }];

function WaitingSubscriptionRow({ name = WAITING_HOST, tried = LAST_TRY, loading = false, menu = false }) {
  return (
    <SettingsGroup style={{ width: 361, maxWidth: '100%', ...(menu ? { overflow: 'visible' } : null) }}>
      <SettingsGroupRow icon="vpn_lock" label={name} value={loading ? 'Updating…' : tried} control={<Menu items={WAITING_MENU} open={menu} anchor={{ up: true, end: true }} />} />
    </SettingsGroup>
  );
}

const WAITING_CAPTIONS = {
  offline: 'no internet',
  unreachable: "the provider's address does not open: no answer, a closed host, a failed handshake",
  down: 'the provider answers 5xx or 429',
  devices: 'the device limit',
  ended: 'ended or not paid: 402, an expiry in the past',
  refused: 'any other 4xx',
  empty: 'an answer with nothing in it',
  unreadable: 'servers no engine of the app carries',
  spent: 'the traffic is spent',
};

// Windows alone (approved 2026-12-24, #1059).
const HELD_CAPTIONS = {
  ask: 'the kill switch holds the download',
  held: 'the same where Update itself asks (proposal #1355)',
  redirect: 'the provider redirects to a host that was not named',
  notLetThrough: 'the service did not let it through',
  noPass: 'it cannot be let through',
  noService: 'the service does not start',
};

XP.specs.K3 = () => (
  <Spec>
    <SpecGrid
      columns={['simple', 'advanced', 'mobile']}
      labelWidth={40}
      align="start"
      gap="16px 32px"
      rows={[
        {
          label: '',
          cells: [
            <Stage padding={24}><EmptyState layout="desktop" /></Stage>,
            <Stage padding={24}><EmptyState layout="advanced" /></Stage>,
            <Stage padding={24}><EmptyState layout="mobile" /></Stage>,
          ],
        },
      ]}
    />
    <span style={SPEC_HEAD}>A subscription is in and has no servers — why, and the one step from there (approved 2026-12-24, #1060)</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      {Object.entries(WAITING_CAPTIONS).map(([id, caption]) => (
        <Specimen key={id} caption={caption}><Stage padding={24}><WaitingState layout="mobile" reason={NO_SERVERS[id]} /></Stage></Specimen>
      ))}
      {Object.entries(HELD_CAPTIONS).map(([id, caption]) => (
        <Specimen key={id} caption={caption}><Stage platform="desktop" padding={24}><WaitingState reason={KILL_SWITCH_DOWNLOAD[id]} /></Stage></Specimen>
      ))}
      <Specimen caption="the provider said something: its words in the body's place"><Stage padding={24}><WaitingState layout="mobile" reason={NO_SERVERS.devices} message={PROVIDER_SAID} /></Stage></Specimen>
      <Specimen caption="a fetch runs, the person's or the app's own"><Stage padding={24}><WaitingState layout="mobile" loading /></Stage></Specimen>
      <Specimen caption="desktop and tablet: the buttons side by side"><Stage platform="desktop" padding={24}><WaitingState reason={NO_SERVERS.devices} /></Stage></Specimen>
      <Specimen caption="the subscription on the Button Home"><Stage padding={16}><div style={{ width: 361 }}><WaitingSubscriptionRow /></div></Stage></Specimen>
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K3-empty-state.rules.md')} />
  </Spec>
);

Object.assign(window, {
  EmptyState,
  ProviderSaid,
  WaitingState,
  WaitingSubscriptionRow,
  WAITING_MENU,
});
