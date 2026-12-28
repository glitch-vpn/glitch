// Area: servers | K11 · Server choice: a server's row and its actions, the subscription summary, the count head of My own servers
// and Favourites, the list. Its rules: K11-server-choice.rules.md.

// K11 — a server's actions in Home's choice (B-0471, B-0472): the favourite, an F1 icon-btn · toggle (`star_outline`
// off, `star` on), and the ⋮ of the server's options (serverMenu), so a server is starred or unstarred in one step.
// The phone shows the star always, since a finger has no hover: on every row, muted-fg until it is on. It has no ⋮,
// not even on a server of the user's own: every server's options open by a long press on its row (ServerMenu), as on
// the tablet, so the rows keep their width for the names and Auto's caption. The desktop keeps both slots on every
// row, 8 apart, and fills them while the row is lit — under the pointer, in keyboard focus, while its menu is open; a
// favourite's filled star stays at rest. A right click opens the menu too.
const ROW_ACTION_GAP = 8;
const MENU_ANCHOR_BOX = 32;

// The width a list's rows give their actions, so that Auto's empty slot holds the pings at the servers' edge: the
// desktop's star 28 and ⋮ 32 (the F18 anchor); the phone's star 32.
const rowActionsWidth = (desktop) => (desktop ? 28 + ROW_ACTION_GAP + MENU_ANCHOR_BOX : 32);

function RowActions({ favourite = false, own = false, desktop = false, lit = false, menuOpen = false, menuUp = false }) {
  const shown = !desktop || lit || menuOpen;
  const empty = (size) => <span style={{ width: size, height: size, flexShrink: 0 }} />;
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap: ROW_ACTION_GAP, flexShrink: 0 }}>
      {shown || favourite ? <IconBtnToggle on={favourite} lit={desktop && (lit || menuOpen)} /> : empty('var(--icon-btn)')}
      {desktop && (shown ? <Menu items={serverMenu({ favourite, own })} open={menuOpen} anchor={menuUp ? { ...RIGHT_EDGE, up: true } : RIGHT_EDGE} /> : empty(MENU_ANCHOR_BOX))}
    </span>
  );
}

const PROVIDER_PROTOCOL_GAP = 8;

// K11 — the second line of a server in a list that gathers several providers' servers (Favourites; the search across
// every server, K42): the provider in body-s muted-fg, then 8 after it the K8 protocol line with its unencrypted mark.
// Where the line is short the provider gives way first, down to its ellipsis; the protocol line never shrinks
// (B-0646, the person, 2026-12-03).
function ProviderProtocolLine({ provider, protocol }) {
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap: PROVIDER_PROTOCOL_GAP, minWidth: 0 }}>
      <span style={ROW_META}>{provider}</span>
      {protocol && <ProtocolLine {...protocol} style={{ flexShrink: 0 }} />}
    </span>
  );
}

// K11 — a server: flag 16, the name over its protocol line, the ping. Outside Home's choice (the Route to choice,
// K16) ⋮ only on my own servers, and no trailing slot on a provider's, where no row has one; in Home's choice
// (`home`) every row ends in its actions (RowActions).
// On the phone (`touch`) a rename keeps the flag and takes the rest of the row: the ping and the actions step aside.
// `provider`: the row stands in a list that gathers several providers' servers (Favourites, the search across every
// server), and its second line names the provider before the protocol line (ProviderProtocolLine). `pinging`:
// the one-server ping chosen from the options runs, and the F1 loader holds the ping's slot until its number comes.
// `longPress`: the phone's long press, the row pressed and the server's options under it; `menuUp` opens the options
// above the row where the container ends sooner (F18 place).
// `pingAbove` (approved 2026-12-07, B-0675): the ping on the name's line (TwoLinesPingAbove), so the protocol line runs to the actions.
function ServerRow({ flag, name, protocol, provider, ping, mine = false, state, selected = false, rename = false, touch = false, menuOpen = false, menuUp = false, home = false, desktop = false, favourite = false, pinging = false, longPress = false, pingAbove = false }) {
  if (rename && touch) {
    return (
      <ChoiceListRow state={state} selected={selected}>
        <Flag code={flag} />
        <RowRename value={name} touch />
      </ChoiceListRow>
    );
  }
  const sub = provider ? <ProviderProtocolLine provider={provider} protocol={protocol} /> : <ProtocolLine {...protocol} />;
  const pingSlot = pinging ? <Loader bars={3} /> : <Ping ms={ping} />;
  return (
    <ChoiceListRow state={longPress ? 'pressed' : state} selected={selected}>
      <Flag code={flag} />
      {rename ? <RowRename value={name} /> : pingAbove ? <TwoLinesPingAbove title={name} ping={pingSlot} sub={sub} /> : <TwoLines title={name} sub={sub} />}
      {(rename || !pingAbove) && pingSlot}
      {home ? (
        <RowActions favourite={favourite} own={mine} desktop={desktop} lit={state === 'hover' || state === 'pressed'} menuOpen={menuOpen} menuUp={menuUp} />
      ) : (
        mine && <Menu items={MENUS.myConfig} open={menuOpen} anchor={RIGHT_EDGE} />
      )}
      {longPress && <ServerMenu favourite={favourite} own={mine} up={menuUp} />}
    </ChoiceListRow>
  );
}

// The K11 card's specimens by what they show. NARROW_SHEET_BODY is the sheet's body on a 320 phone, where a Favourites
// row's provider gives way to its protocol line.
const NARROW_SHEET_BODY = 288;
const UNMEASURED_SERVER = SERVERS.find((s) => s.ping === null);
const UNENCRYPTED_SERVER = SERVERS.find((s) => s.protocol.unencrypted);

const SUMMARY_TEXT = (color) => ({ ...T.bodyS, color, whiteSpace: 'nowrap' });

// The states of Figma's Subscription Header (1:1297). bar: the K4 traffic bar and its code-s value;
// status / refill: the row under it, left and right; line: a single message in place of both.
const SUMMARY = {
  refused: {},
  normal: { bar: { fill: '62.5%', color: 'var(--accent-green)', value: '12.5 GB / 20 GB', valueColor: 'var(--muted-fg)' }, refill: { text: 'Expires: 01.08.2026', color: 'var(--muted-fg)' } },
  unlimited: { refill: { text: 'Expires: 01.08.2026', color: 'var(--muted-fg)' } },
  reached: { bar: { fill: '100%', color: 'var(--danger)', value: '20 GB / 20 GB', valueColor: 'var(--danger-fg)' }, status: { text: 'Limit (reached)', color: 'var(--danger-fg)' }, refill: { text: 'Expired', color: 'var(--danger-fg)' } },
  refill: { bar: { fill: '100%', color: 'var(--danger)', value: '20 GB / 20 GB', valueColor: 'var(--danger-fg)' }, status: { text: 'Expired', color: 'var(--danger-fg)' }, refill: { text: 'refill 12.08', color: 'var(--warning-fg)' } },
  payment: { line: { text: 'Payment required. Contact the provider', color: 'var(--danger-fg)' } },
  insecure: { warning: true, bar: { fill: '62.5%', color: 'var(--accent-green)', value: '12.5 GB / 20 GB', valueColor: 'var(--muted-fg)' }, refill: { text: 'Expires: 01.08.2026', color: 'var(--muted-fg)' } },
};

function UpdateRefusal({ text, raised = false }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, flexShrink: 0 }}>
      <span style={{ ...T.bodyS, color: 'var(--danger-fg)' }}>The provider rejected the update</span>
      {text && <ProviderSaid text={text} words={null} raised={raised} />}
    </div>
  );
}

// The summary's actions are F1 ghost icon-btns, 16 apart so the phone's 48 hit areas meet.
const SUMMARY_ACTION_GAP = 16;

// K11 — the subscription summary at the top of choose-server, gap 8: [insecure warning] · traffic bar
// and value · status and refill · F1 ghost icon-btns (Account, Support | refresh, ping) · the server count
// at the left and «Updated at …» at the right. The icon-btns at the right are reset (refresh now; the
// loader while the fetch runs) and pulse (measure ping; while the run goes, `pinging`, F1's stop at `run`, which ends
// it: K8, proposal #725). state: normal | unlimited | reached | refill | payment | insecure | refused.
function SubscriptionSummary({ state = 'refill', refusal, count = '30 servers', updated = 'Updated at 13:04 26.08', refreshing = false, pinging = false, run }) {
  const s = SUMMARY[state];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, flexShrink: 0 }}>
      {s.warning && <span style={SUMMARY_TEXT('var(--warning-fg)')}>Warning: the provider uses an insecure connection (http)</span>}
      {s.bar && (
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
          <TrafficBar grow fill={s.bar.fill} color={s.bar.color} />
          <span style={{ ...T.codeS, color: s.bar.valueColor, whiteSpace: 'nowrap' }}>{s.bar.value}</span>
        </div>
      )}
      {(s.status || s.refill) && (
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, minWidth: 0 }}>
          <span style={SUMMARY_TEXT(s.status ? s.status.color : 'var(--muted-fg)')}>{s.status && s.status.text}</span>
          {s.refill && <span style={SUMMARY_TEXT(s.refill.color)}>{s.refill.text}</span>}
        </div>
      )}
      {state === 'refused' && <UpdateRefusal text={refusal} raised />}
      {s.line && <span style={SUMMARY_TEXT(s.line.color)}>{s.line.text}</span>}
      <div style={{ display: 'flex', justifyContent: 'space-between', gap: SUMMARY_ACTION_GAP }}>
        <div style={{ display: 'flex', gap: SUMMARY_ACTION_GAP }}>
          <IconBtn icon="account_circle" />
          <IconBtn icon="help_center" />
        </div>
        <div style={{ display: 'flex', gap: SUMMARY_ACTION_GAP }}>
          <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />
          <IconBtn icon="pulse" stop={pinging} run={run} />
        </div>
      </div>
      <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
        <span style={SUMMARY_TEXT('var(--muted-fg)')}>{count}</span>
        <span style={SUMMARY_TEXT('var(--muted-fg)')}>{updated}</span>
      </div>
    </div>
  );
}

// K11 — the head of My own servers and of Favourites, in the summary's place: they have no subscription, so only its
// last facts stay — the server count in body-s muted-fg at the left and pulse (measure ping; Ping all for Favourites)
// at the right, an F1 ghost icon-btn (32 on the phone, 28 in the drawer) on the line's centre; `pinging`, F1's stop at
// `run`.
function ServerCountHead({ count = '5 servers', pinging = false, run }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, minWidth: 0, flexShrink: 0 }}>
      <span style={SUMMARY_TEXT('var(--muted-fg)')}>{count}</span>
      <IconBtn icon="pulse" stop={pinging} run={run} />
    </div>
  );
}

const FAVOURITE_NAMES = FAVOURITE_SERVERS.map((s) => s.name);
const serverCount = (n) => `${n} ${n === 1 ? 'server' : 'servers'}`;
const FAVOURITES = 'Favourites';

// K11 — choose-server, sorted by ping: the summary (My own servers and Favourites have their count head in its place;
// none where a server is picked for something other than Home: `summary` null), the search, then the Auto row and the
// servers, LIST_GAP apart; the three blocks gap 12. `home`: Home's choice, where every row carries its actions — the
// favourite and the options (RowActions) — always on the phone, under the pointer on the `desktop`; `favourites` names
// the starred servers. The Favourites list (`provider` 'Favourites') starts with its single-line Auto (K39), as a
// provider's list does. A row unstarred in it (`unmarked`) keeps its place with the outline star until the list is left, so the rows under the
// finger do not move and the same star undoes it. `hover`, `pinging` and `longPress` name the row in that state;
// `menuUp` opens that row's options above it. `waiting`: Ping all runs (proposal #725) — the head's pulse is F1's stop,
// its gauge at the rows measured of the list, and the rows it names, not measured yet, keep the loader in their ping slot; the order holds until the list is left.
function ServerList({ provider = 'Example VPN', summary = 'refill', refusal, count, updated, autoPing, servers = SERVERS, mine = false, selected = null, menu = null, menuUp = false, renaming = null, touch = false, home = false, desktop = false, favourites = FAVOURITE_NAMES, hover = null, pinging = null, waiting = null, longPress = null }) {
  const favouriteList = provider === FAVOURITES;
  const own = (s) => mine || Boolean(s.own);
  const pingAll = Boolean(waiting);
  const run = pingAll ? { measured: servers.length - waiting.length, total: servers.length } : undefined;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {summary && (mine || favouriteList ? <ServerCountHead count={serverCount(servers.length)} pinging={pingAll} run={run} /> : <SubscriptionSummary state={summary} refusal={refusal} count={count} updated={updated} pinging={pingAll} run={run} />)}
      <Field type="search" placeholder={`Search in ${provider}`} />
      <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
        <AutoRow ping={favouriteList ? Math.min(...servers.map((s) => s.ping ?? Infinity)) : autoPing} lead={16} trailing={home ? rowActionsWidth(desktop) : mine} selected={selected === 'Auto'} />
        {servers.map((s) => (
          <ServerRow
            key={s.name}
            {...s}
            mine={own(s)}
            state={hover === s.name ? 'hover' : s.state}
            selected={selected === s.name}
            menuOpen={menu === s.name}
            menuUp={menuUp}
            rename={renaming === s.name}
            touch={touch}
            home={home}
            desktop={desktop}
            favourite={home && (favouriteList ? !s.unmarked : favourites.includes(s.name))}
            pinging={pinging === s.name || (pingAll && waiting.includes(s.name))}
            longPress={longPress === s.name}
          />
        ))}
      </div>
    </div>
  );
}

const SUMMARY_STATES = [
  ['normal', 'normal'],
  ['unlimited', 'unlimited'],
  ['limit reached', 'reached'],
  ['… with refill', 'refill'],
  ['payment required', 'payment'],
  ['insecure', 'insecure'],
  ['refreshing', 'normal', true],
  ['Ping all runs', 'normal', false, true],
];

XP.specs.K11 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={[`subscription summary · ${DRAWER_BODY}`]}
        labelWidth={120}
        align="start"
        rows={SUMMARY_STATES.map(([label, s, refreshing, pinging]) => specRow(label, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><SubscriptionSummary state={s} refreshing={refreshing} pinging={pinging} /></Stage>))}
      />
      <SpecGrid
        columns={[`server row · ${DRAWER_BODY}`]}
        labelWidth={120}
        rows={[
          ...LIST_STATES.map((s) => specRow(`server · ${s}`, <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} state={s} /></Stage>)),
          specRow('server · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} selected /></Stage>),
          specRow('n/a · awg', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...UNMEASURED_SERVER} /></Stage>),
          specRow('unencrypted · socks', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...UNENCRYPTED_SERVER} /></Stage>),
          specRow('my server', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} mine /></Stage>),
          specRow('my · no country', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} flag={null} name="Home router" mine /></Stage>),
          specRow('my · rename', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} mine rename /></Stage>),
          specRow('my · rename · phone', <Stage width={SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...SERVERS[0]} mine rename touch /></Stage>),
          specRow('Auto · selected', <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><AutoRow lead={16} trailing={false} selected /></Stage>),
        ]}
      />
      <SpecGrid
        columns={[`Home · phone ${SHEET_BODY}`, `Home · desktop ${DRAWER_BODY}`]}
        labelWidth={120}
        rows={[
          { label: 'rest', cells: [sheetStage(<ServerRow {...SERVERS[1]} home />), drawerStage(<ServerRow {...SERVERS[1]} home desktop />)] },
          { label: 'favourite', cells: [sheetStage(<ServerRow {...SERVERS[0]} home favourite />), drawerStage(<ServerRow {...SERVERS[0]} home desktop favourite />)] },
          { label: 'hover', cells: [null, drawerStage(<ServerRow {...SERVERS[1]} home desktop state="hover" />)] },
          { label: 'favourite · hover', cells: [null, drawerStage(<ServerRow {...SERVERS[0]} home desktop favourite state="hover" />)] },
          { label: 'own', cells: [sheetStage(<ServerRow {...SERVERS[1]} home mine />), drawerStage(<ServerRow {...SERVERS[1]} home desktop mine state="hover" />)] },
          { label: 'Check ping', cells: [sheetStage(<ServerRow {...SERVERS[1]} home pinging />), drawerStage(<ServerRow {...SERVERS[1]} home desktop pinging />)] },
          { label: 'Favourites', cells: [sheetStage(<ServerRow {...FAVOURITE_SERVERS[1]} home favourite />), drawerStage(<ServerRow {...FAVOURITE_SERVERS[1]} home desktop favourite />)] },
          { label: 'cleared in Favourites', cells: [sheetStage(<ServerRow {...FAVOURITE_SERVERS[1]} home />), drawerStage(<ServerRow {...FAVOURITE_SERVERS[1]} home desktop state="hover" />)] },
          { label: 'Favourites · narrow', cells: [<Stage width={NARROW_SHEET_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerRow {...FAVOURITE_SERVERS[2]} home /></Stage>, null] },
        ]}
      />
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`choose-server · drawer body ${DRAWER_BODY} · limit reached with refill, Amsterdam 1 and Amsterdam 2 selected, Sindre Germany under the pointer`}>
        <Stage platform="desktop" width={DRAWER_BODY + 32} padding={16} style={SURFACE_STAGE}><ServerList selected="Amsterdam 1 Amsterdam 2" home desktop hover="Sindre Germany" /></Stage>
      </Specimen>
      <Specimen caption={`choose-server · sheet body ${SHEET_BODY} · My own servers, a long press on Sindre Germany`}>
        <Stage width={SHEET_BODY + 32} padding={16} height={608} style={SURFACE_STAGE}><ServerList provider="My own servers" mine longPress="Sindre Germany" home favourites={['Abred New York']} /></Stage>
      </Specimen>
      <Specimen caption={`Favourites · sheet body ${SHEET_BODY} · the favourites' Auto, provider and protocol on the second line`}>
        <Stage width={SHEET_BODY + 32} padding={16} style={SURFACE_STAGE}><ServerList provider="Favourites" servers={FAVOURITE_SERVERS} home /></Stage>
      </Specimen>
      <Specimen caption={`the header of one's own servers and of Favourites · drawer body ${DRAWER_BODY} · in the summary's place`}>
        <Stage platform="desktop" width={DRAWER_BODY + 24} padding={12} style={SURFACE_STAGE}><ServerCountHead /></Stage>
      </Specimen>
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K11-server-choice.rules.md')} />
  </Spec>
);

Object.assign(window, {
  MENU_ANCHOR_BOX,
  ProviderProtocolLine,
  ServerRow,
  UNENCRYPTED_SERVER,
  SUMMARY_ACTION_GAP,
  SubscriptionSummary,
  UpdateRefusal,
  serverCount,
  FAVOURITES,
  ServerList,
});
