// Area: servers | K10 · Provider choice: a provider's row and its one fact, Favourites, the search and the head's actions, the
// list. Its rules: K10-provider-choice.rules.md.

const META_TONE = {
  muted: 'var(--muted-fg)',
  warning: 'var(--warning-fg)',
  danger: 'var(--danger-fg)',
};

const DANGER_DAYS = 4;
const SOON_DAYS = 7;
const WARNING_SHARE = 0.7;

// K10 — the provider's reply takes priority over the saved expiry, traffic and server count.
// `ended` refers to traffic in the samples. `expiresIn` counts days, or the hours or
// minutes `expiresUnit` names in the last day. A no-break space keeps the number with its unit, so a place too narrow
// for the line (`wraps`: this row, and Home's tile, K33) breaks it before the number. `fact` is a fact in another language's words.
function providerFact({ count, used, limit, ended, subscriptionState, expiresIn, expiresUnit = 'day', fact }) {
  if (fact) return fact;
  if (subscriptionState === 'paymentRequired') return { text: 'Payment required', tone: 'danger' };
  if (subscriptionState === 'ended' || (expiresIn != null && expiresIn <= 0)) return { text: 'Expired', tone: 'danger' };
  if (ended) return { text: 'traffic ended', tone: 'danger' };
  const expiry = `Expires in ${expiresIn}\u00a0${expiresUnit}${expiresIn === 1 ? '' : 's'}`;
  if (expiresIn != null && (expiresUnit !== 'day' || expiresIn < DANGER_DAYS)) return { text: expiry, tone: 'danger', wraps: true };
  if (expiresIn != null && expiresIn < SOON_DAYS) return { text: expiry, tone: 'warning', wraps: true };
  if (limit) return { text: `${used} of ${limit} GB`, tone: used / limit >= WARNING_SHARE ? 'warning' : 'muted' };
  return { text: count, tone: 'muted' };
}

function MetaLine({ style, ...provider }) {
  const fact = providerFact(provider);
  return <span style={{ ...ROW_META, color: META_TONE[fact.tone], ...style }}>{fact.text}</span>;
}

// K10 — a provider: ⋮ at the left (my-config options for My own servers), the name over the meta line,
// the provider's best ping, and the chevron 12 in 32 that opens its servers. `choice` is the row of a
// single choice among the providers (the diagnostics, K26): the F3 radio in the ⋮'s place, no ping or
// chevron, and no picked fill — the radio alone marks the choice.
// On the phone (`touch`) a rename takes the whole row: the ⋮, the ping and the chevron step aside for the
// field and its two 48 targets, which leave the field 238 of the sheet's 334.
function ProviderRow({ name, ping, mine = false, choice = false, state, selected = false, rename = false, touch = false, menuOpen = false, ...meta }) {
  if (choice) {
    return (
      <ChoiceListRow state={state}>
        <Radio on={selected} />
        <TwoLines title={name} sub={<MetaLine {...meta} />} />
      </ChoiceListRow>
    );
  }
  if (rename && touch) {
    return (
      <ChoiceListRow state={state} selected={selected}>
        <RowRename value={name} touch />
      </ChoiceListRow>
    );
  }
  return (
    <ChoiceListRow state={state} selected={selected}>
      <Menu items={mine ? MENUS.myConfig : MENUS.provider} open={menuOpen} />
      {rename ? <RowRename value={name} /> : <TwoLines title={name} sub={<MetaLine {...meta} />} />}
      <Ping ms={ping} />
      <TrailingSlot>
        <Icon name="arrow_forward_ios" size={12} />
      </TrailingSlot>
    </ChoiceListRow>
  );
}

// K10 — Favourites (B-0471), the row after Auto in Home's choice: `star` 16 centred in the lead column, as Auto's
// vpn_lock, «Favourites» over the count, the best ping and the chevron that opens them (K11). Favourites has an Auto
// like a provider's, over its servers: while that Auto is the choice the row is `selected`, as a provider's row is
// while its Auto is, and so it is while the choice is a server picked from the favourites.
const FAVOURITES_FACTS = { count: '4 servers', ping: 24 };

function FavouritesRow({ count = FAVOURITES_FACTS.count, ping = FAVOURITES_FACTS.ping, state, selected = false }) {
  return (
    <ChoiceListRow state={state} selected={selected}>
      <span style={{ width: 32, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="star" size={16} />
      </span>
      <TwoLines title="Favourites" sub={<span style={ROW_META}>{count}</span>} />
      <Ping ms={ping} />
      <TrailingSlot><Icon name="arrow_forward_ios" size={12} /></TrailingSlot>
    </ChoiceListRow>
  );
}

// The search stands 12 over the rows; the rows stand LIST_GAP apart (system/settings-shared.jsx): 8 on the
// phone, none in the desktop drawer, where the rows' own padding divides them.
const SEARCH_GAP = 12;

// The provider choice's two F1 ghost icon-btns (K10), the `actions` of its sheet or drawer: in the
// header row beside the title, before the close, 16 apart on the phone so the 48 hit areas meet and 8
// on the desktop. reset refreshes every subscription, pulse pings every server; the other stays. While the update
// runs reset shows the loader; while the ping runs pulse is F1's stop, its gauge at the run's share, which ends it.
// Tooltips: «Update all», «Ping all», and «Stop ping, 1,800 of 4,241» on the stop. `pingState` is the stop's own state
// (hover, focus).
function ListHeadActions({ refreshing = false, pinging = false, pingState = 'calm', gap = SUMMARY_ACTION_GAP }) {
  return (
    <div style={{ display: 'flex', gap }}>
      <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />
      <IconBtn icon="pulse" stop={pinging} state={pingState} />
    </div>
  );
}

// K10 — choose-provider: the search, 12, the Auto row and the providers. `selected` is the provider
// of the current selection (or 'Auto'); `menu` opens one provider's ⋮, `renaming` edits one. `auto`
// false leaves out Auto across all providers, which a routing rule's target cannot be (K16). The
// container's header carries the two icon-btns of `ListHeadActions`, only where the list is Home's.
// `favourites` draws the Favourites row after Auto, only in Home's list. `selected`
// 'Favourites' is its Auto chosen, or a server picked from them: the choice carries the group it was picked from.
function ProviderList({ providers = PROVIDERS, selected = 'Example VPN', menu = null, renaming = null, auto = true, touch = false, favourites = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: SEARCH_GAP, minWidth: 0 }}>
      <Field type="search" placeholder="Search by name, protocol or country" />
      <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
        {auto && <AutoRow selected={selected === 'Auto'} />}
        {favourites && <FavouritesRow selected={selected === FAVOURITES} />}
        {providers.map((p) => (
          <ProviderRow key={p.name} {...p} selected={selected === p.name} menuOpen={menu === p.name} rename={renaming === p.name} touch={touch} />
        ))}
      </div>
    </div>
  );
}

// The container's title row as the specimens draw it: the title and ListHeadActions. Ping all running is F1's stop
// (proposal #725): the run ends on a press, and the rows' own loaders show what is still waiting.
const ProviderHead = ({ gap, ...actions }) => (
  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
    <span style={{ ...T.title, flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>Choose a provider</span>
    <ListHeadActions {...actions} gap={gap} />
  </div>
);

const PING_ALL_HEAD_STATES = [
  ['Ping all · rest', {}],
  ['Ping all runs', { pinging: true }],
  ['runs · hover', { pinging: true, pingState: 'hover' }],
  ['runs · focus', { pinging: true, pingState: 'focus' }],
  ['Update runs', { refreshing: true }],
];

// One provider per priority level of the meta fact.
const META_SAMPLES = [
  ['payment required', { ...PROVIDERS[3], subscriptionState: 'paymentRequired' }],
  ['expired', { ...PROVIDERS[3], subscriptionState: 'ended' }],
  ['traffic ended', PROVIDERS[3]],
  ['under 4 days', { name: 'Example VPN', ping: 87, count: '30 servers', used: 5, limit: 20, expiresIn: 3 }],
  ['under a week', { name: 'Example VPN', ping: 87, count: '30 servers', used: 17, limit: 20, expiresIn: 6 }],
  ['70–100 %', PROVIDERS[1]],
  ['under 70%', PROVIDERS[2]],
  ['no subscription', PROVIDERS[0]],
];

XP.specs.K10 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={[`row in the drawer · ${DRAWER_BODY}`]}
        labelWidth={120}
        rows={[
          ...LIST_STATES.map((s) => specRow(`Auto · ${s}`, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow state={s} /></Stage>)),
          specRow('Auto · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow selected /></Stage>),
          ...LIST_STATES.map((s) => specRow(`Favourites · ${s}`, drawerStage(<FavouritesRow state={s} />))),
          specRow('Favourites · selected', drawerStage(<FavouritesRow selected />)),
          ...LIST_STATES.map((s) => specRow(`provider · ${s}`, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} state={s} /></Stage>)),
          specRow('provider · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} selected /></Stage>),
          specRow('selected · hover', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} selected state="hover" /></Stage>),
          specRow('selected · pressed', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} selected state="pressed" /></Stage>),
          specRow('rename', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[0]} rename /></Stage>),
          specRow('rename · phone', <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[0]} rename touch /></Stage>),
          specRow('choice', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[2]} choice /></Stage>),
          specRow('choice · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ProviderRow {...PROVIDERS[1]} choice selected /></Stage>),
        ]}
      />
      <SpecGrid
        columns={[`head · drawer ${DRAWER_BODY}`, `head · sheet ${SHEET_BODY}`]}
        labelWidth={120}
        rows={PING_ALL_HEAD_STATES.map(([label, props]) => ({ label, cells: [drawerStage(<ProviderHead {...props} gap={8} />), props.pingState === 'hover' ? null : sheetStage(<ProviderHead {...props} />)] }))}
      />
      <SpecGrid
        columns={[`meta · drawer ${DRAWER_BODY}`, `meta · sheet ${SHEET_BODY}`]}
        labelWidth={120}
        rows={META_SAMPLES.map(([label, p]) => ({ label, cells: [drawerStage(<ProviderRow {...p} />), sheetStage(<ProviderRow {...p} />)] }))}
      />
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`choose-provider · drawer body ${DRAWER_BODY} · Example VPN selected, Favourites after Auto`}>
        <Stage platform="desktop" width={DRAWER_BODY + 32} padding={16} style={SURFACE_STAGE}><ProviderList favourites="some" /></Stage>
      </Specimen>
      <Specimen caption={`choose-provider · sheet body ${SHEET_BODY} · ⋮ My own servers open`}>
        <Stage width={SHEET_BODY + 32} padding={16} height={448} style={SURFACE_STAGE}><ProviderList menu="My own servers" /></Stage>
      </Specimen>
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K10-provider-choice.rules.md')} />
  </Spec>
);

Object.assign(window, {
  META_TONE,
  providerFact,
  MetaLine,
  ProviderRow,
  FavouritesRow,
  ListHeadActions,
  ProviderList,
});
