// Area: servers | SM79–SM86, SS57–SS59, SS67, SP37–SP39, SP56, LM44–LM46, LS22, LS23, LS35, TB52, TV191–TV194, OM26, OS4 · Every Home, and the first run, while a
// subscription is in and has brought no servers (K3 «A subscription with no servers»): why, the one step from there, and the
// subscription itself with Details and Delete. SM85 is the other answer, everything in one card.

const PhoneWaiting = ({ reason = NO_SERVERS.offline, message, loading, menu, ...props }) => (
  <MobileHome waiting={<WaitingState layout="mobile" reason={reason} message={message} loading={loading} />} row={<WaitingSubscriptionRow tried={triedAt(reason)} loading={loading} menu={menu} />} {...props} />
);

const WindowWaiting = ({ reason, message }) => (
  <SimpleHome waiting={<WaitingState reason={reason} message={message} />} row={<WaitingSubscriptionRow tried={triedAt(reason)} />} />
);

const Tried = ({ children = LAST_TRY }) => <span style={{ ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 }}>{children}</span>;

// The head of the List homes, the tablet and the TV: the subscription's name with ⋮, the last try in the facts' place (`tried` null leaves it out on a phone under 340). Update is the
// state's own button, and there is nothing to ping.
const WaitingHead = ({ name = WAITING_HOST, options = true, tried }) => <TvPaneHead name={name} update={null} ping={null} options={options} facts={tried !== null && <Tried>{tried}</Tried>} />;

const ListPhone = ({ reason = NO_SERVERS.offline, loading, words, tried = triedAt(reason), ...props }) => (
  <PlayHomePhone empty {...props} page={<WaitingHead name={<ProviderPickName name={WAITING_HOST} />} tried={loading ? 'Updating…' : tried} />} waiting={<WaitingState layout="mobile" reason={reason} loading={loading} words={words} />} />
);

const ListWindow = ({ reason }) => <PlayHomeDesktop empty page={<WaitingHead tried={triedAt(reason)} />} waiting={<WaitingState reason={reason} />} />;

const Middle = ({ children }) => <div style={{ flex: 1, minHeight: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{children}</div>;

const WAITING_TILES = [{ id: WAITING_HOST, name: WAITING_HOST, count: '0 servers', waiting: true }];

// The TV's head has no ⋮, and a long OK on the tile is not something a new person knows: Delete stands beside Update.
const TvWaiting = ({ reason = NO_SERVERS.unreachable, loading, focus = true, message, support }) => (
  <TvHome waiting tiles={WAITING_TILES} open={WAITING_HOST} selected={null}>
    <WaitingHead options={false} tried={loading ? 'Updating…' : undefined} />
    <Middle><WaitingState layout="advanced" reason={reason} loading={loading} focus={focus} message={message} support={support} second="Delete" /></Middle>
  </TvHome>
);

// ── The other answer: one card holds the name, why, and both buttons ──

function WaitingCard({ reason = NO_SERVERS.unreachable }) {
  return (
    <div style={{ width: 361, maxWidth: '100%', boxSizing: 'border-box', padding: 12, borderRadius: 'var(--round-card)', background: 'var(--surface)', display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
        <span style={T.title}>{WAITING_HOST}</span>
        <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{[reason.title, reason.body].filter(Boolean).join(', ')}</span>
        <Tried />
      </div>
      <div style={{ display: 'flex', gap: 12 }}>
        <BtnSecondary label="Delete" icon="delete_forever" style={{ flex: '1 1 0' }} />
        <BtnSecondary label="Update" icon="reset" style={{ flex: '1 1 0' }} />
      </div>
    </div>
  );
}

// ── One of several ──

// The other providers have servers and Home is as usual: a provider opened in the choice says why it has none in its list's place.
const WaitingSheet = () => (
  <Sheet title={WAITING_HOST} back close={false} maxHeight={PHONE_SHEET_MAX}>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 32, paddingBottom: 32 }}>
      <Tried />
      <div style={{ display: 'flex', justifyContent: 'center' }}><WaitingState layout="mobile" reason={NO_SERVERS.refused} /></div>
    </div>
  </Sheet>
);

const TableWaiting = () => (
  <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column' }}>
    <GroupHeader waiting name={WAITING_HOST} count={LAST_TRY} />
    <Middle><WaitingState layout="advanced" reason={NO_SERVERS.unreachable} /></Middle>
  </div>
);

const WorkingGroup = () => (
  <>
      <GroupHeader name="Example VPN" count="2 servers" />
      <TableRow name="Amsterdam 1" ping={42} protocol={{ transport: 'vless', network: 'tls' }} updated="-" />
      <TableRow flag="de" name="Berlin 1" ping={57} protocol={{ transport: 'vless', network: 'tls' }} updated="-" />
  </>
);

// One of several: the group's reason, its step at the line's end.
const TableHeld = ({ reason = KILL_SWITCH_DOWNLOAD.ask }) => (
  <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column' }}>
    <WorkingGroup />
    <GroupHeader waiting held name={WAITING_HOST} count={triedAt(reason)} />
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, paddingLeft: 44 }}>
      <span style={{ ...T.bodyS, color: 'var(--fg)', flexShrink: 0 }}>{reason.title}</span>
      {reason.body && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{reason.body}</span>}
      <BtnSecondary label={NO_SERVERS_ACTION[reason.action]} size="compact" style={{ flexShrink: 0 }} />
    </div>
  </div>
);

const LOADED_TOAST = '15 servers loaded';

// K4's row of the subscription with no servers, and of the one beside it that is well.
const waitingFooterRow = (reason) => ({ name: WAITING_HOST, state: reason.title });
const WORKING_FOOTER_ROW = { name: 'Example VPN', fill: '36%', color: 'var(--accent-green)', traffic: '7.2 GB / 20 GB', trafficColor: 'var(--accent-green-fg)', note: 'refill 12.08', noteColor: 'var(--muted-fg)' };

Object.assign(XP.screens, {
  SM79: () => <PhoneWaiting />,
  SM80: () => <PhoneWaiting loading />,
  SM81: () => (
    <div style={FILL}>
      <MobileServerHome choice={{ title: 'Auto', balancing: true, auto: true, provider: 'All providers', ping: 87 }} statusBar={false} />
      <div style={MOBILE_TOAST_BOX}><Toast tone="success" title={LOADED_TOAST} width={MOBILE_TOAST_WIDTH} /></div>
    </div>
  ),
  SM82: () => <PhoneWaiting reason={NO_SERVERS.devices} message={PROVIDER_SAID} mascot={151.9} />,
  SM83: () => <PhoneWaiting reason={NO_SERVERS.unreachable} menu />,
  SM84: () => (
    <SmallPhone>
      <MobileHome mascot={false} scrolls waiting={<WaitingState layout="mobile" {...GERMAN_UNREACHABLE} />} row={<WaitingSubscriptionRow tried={GERMAN_UNREACHABLE.tried} />} />
    </SmallPhone>
  ),
  SM85: () => <MobileHome waiting={<span />} row={<WaitingCard />} />,
  SM86: () => <MobileServerHome sheet={<WaitingSheet />} />,

  SS57: () => <WindowWaiting reason={NO_SERVERS.unreachable} />,
  SS58: () => <WindowWaiting reason={KILL_SWITCH_DOWNLOAD.ask} />,
  SS67: () => <WindowWaiting reason={KILL_SWITCH_DOWNLOAD.held} />,
  SS59: () => <WindowWaiting reason={NO_SERVERS.devices} message={PROVIDER_SAID} />,

  SP37: () => <AdvancedHome waiting={<TableWaiting />} rows={[waitingFooterRow(NO_SERVERS.unreachable)]} />,

  SP38: () => <AdvancedHome waiting={<TableHeld />} rows={[waitingFooterRow(KILL_SWITCH_DOWNLOAD.ask), WORKING_FOOTER_ROW]} />,
  SP56: () => <AdvancedHome waiting={<TableHeld reason={KILL_SWITCH_DOWNLOAD.held} />} rows={[waitingFooterRow(KILL_SWITCH_DOWNLOAD.held), WORKING_FOOTER_ROW]} />,
  SP39: () => (
    <div style={FILL}>
      <AdvancedHome waiting={<div style={{ flex: 1 }}><WorkingGroup /></div>} subscriptions="1" />
      <div style={DESKTOP_TOAST_BOX}>
        <Toast title={<>{KILL_SWITCH_DOWNLOAD.ask.title}<br />{KILL_SWITCH_DOWNLOAD.ask.body}</>} action={NO_SERVERS_ACTION.allow} />
      </div>
    </div>
  ),

  LM44: () => <ListPhone />,
  LM45: () => <ListPhone loading />,
  LM46: () => <SmallPhone><ListPhone width={320} narrow {...GERMAN_UNREACHABLE} tried={null} /></SmallPhone>,
  LS22: () => <ListWindow reason={NO_SERVERS.unreachable} />,
  LS23: () => <ListWindow reason={KILL_SWITCH_DOWNLOAD.ask} />,
  LS35: () => <ListWindow reason={KILL_SWITCH_DOWNLOAD.held} />,

  TB52: () => (
    <TabletHome waiting tiles={WAITING_TILES} open={WAITING_HOST} selected={null}>
      <WaitingHead />
      <Middle><WaitingState reason={NO_SERVERS.unreachable} /></Middle>
    </TabletHome>
  ),

  TV191: () => <TvWaiting />,
  TV192: () => <TvWaiting loading />,
  TV193: () => <TvWaiting reason={{ ...NO_SERVERS.devices, action: 'update' }} message={PROVIDER_SAID} support={PROVIDER_SUPPORT} />,

  TV194: () => <TvFirstRun focus="update" subscriptions={[WAITING_HOST]} waiting={{ title: NO_SERVERS.unreachable.title }} />,
  OM26: () => <PhoneFirstRun step="add" added={{ name: WAITING_HOST, servers: NO_SERVERS.offline.title, waiting: NO_SERVERS.offline }} />,
  OS4: () => <DesktopFirstRun step="add" added={{ name: WAITING_HOST, servers: NO_SERVERS.unreachable.title, waiting: NO_SERVERS.unreachable }} />,
});
