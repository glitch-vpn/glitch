// Area: servers | SM92–SM94, SM96, SM97, SM99, SM100–SM102, SS61, SS62, SS65, SS66, SS69, SP40–SP42, LM51–LM53, LS26, TB56, TV200, TV202, TV203, WS9–WS14 · Why there is
// no VPN, on every Home, in the tray and in Android's shade (K9 «The cause under the state»), and deleting the provider the session stands on.

const PHONE_CALM = { fill: '36%', barColor: 'var(--accent-green)', trafficColor: 'var(--muted-fg)', traffic: '7.2 GB / 20 GB', note: 'refill 12.08', noteColor: 'var(--muted-fg)' };
const WINDOW_CALM = { ...PHONE_CALM, name: 'Example VPN', note: 'resets on: 12.08.2026 22:30' };
const CAUSE_SERVER = { ...SELECTION.disconnected, auto: false, ping: 87 };
const german = (id) => ({ ...CONNECT_CAUSES[id], ...GERMAN_CAUSES[id] });

const CausePhone = (props) => <MobileServerHome choice={CAUSE_SERVER} allowance={PHONE_CALM} {...props} />;
const CauseWindow = (props) => <SimpleServerHome selection={CAUSE_SERVER} allowance={WINDOW_CALM} {...props} />;

const DeleteInUse = (props) => (
  <Dialog icon="delete_forever" title={DELETE_IN_USE.title} body={DELETE_IN_USE.body} scope="Example VPN" verb="Delete" {...props} />
);

const CauseTablet = ({ state, cause, facts }) => (
  <TabletHome state={state} cause={cause}>
    <TabletHead name="Example VPN" facts={facts} />
    <ProviderSearch />
    <TvListArea>
      <TvServerList />
    </TvListArea>
  </TabletHome>
);

const CauseTv = ({ state, cause, focus = 'mascot', facts = <SubscriptionFacts />, overlay }) => (
  <TvHome state={state} cause={cause} focus={overlay ? null : focus} overlay={overlay}>
    <TvPoolPane name="Example VPN" facts={facts}>
      <TvServerList />
    </TvPoolPane>
  </TvHome>
);

const shade = (cause, text, actions, time) => (
  <AndroidShade status={{ title: CONNECT_CAUSES[cause].title, text, actions, time, expanded: true }}>
    <AndroidGroup notices={['announcement', 'version']} />
  </AndroidShade>
);

Object.assign(XP.screens, {
  SM92: () => <CausePhone state="reconnecting" cause="offline" />,
  SM93: () => <CausePhone state="error" cause="server" />,
  SM94: () => <CausePhone state="error" cause="permission" />,
  SM96: () => <CausePhone state="connected" dialog={<DeleteInUse />} />,
  SM97: () => shade('offline', CONNECT_CAUSES.offline.waits, ['Disconnect']),
  SM99: () => shade('alwaysOn', 'Connection failed', [], 'now'),
  SM100: () => <CausePhone state="error" cause={german('server')} mascot={176} status={{ word: GERMAN_CAUSES.server.state }} />,
  SM101: () => <CausePhone state="reconnecting" cause={german('offline')} status={{ word: GERMAN_CAUSES.offline.state }} />,
  SM102: () => <SmallPhone><CausePhone state="error" mascot={151.9} statusFirst cause={german('server')} status={{ word: GERMAN_CAUSES.server.state }} /></SmallPhone>,

  SS69: () => <CauseWindow state="reconnecting" tunnelGone />,
  SP42: () => <AdvancedServerHome state="reconnecting" tunnelGone inUse="StreamGuard VPN" />,
  WS13: () => <TrayCorner state="connecting" lit above={<TrayTooltip state="tunnelGone" />} />,
  WS14: () => <TrayCorner state="connecting" lit above={<TrayMenu state="tunnelGone" hover="Disconnect" />} />,

  SS61: () => <CauseWindow state="reconnecting" cause="offline" />,
  SS62: () => <CauseWindow state="error" cause="server" />,
  SS65: () => <CauseWindow state="connected" dialog={<DeleteInUse desktop />} />,
  SS66: () => <CauseWindow state="error" cause="installedCopy" />,

  SP40: () => <AdvancedServerHome state="reconnecting" inUse="StreamGuard VPN" cause="offline" />,
  SP41: () => <AdvancedServerHome state="error" cause="app" killSwitch rows={[{ name: WAITING_HOST, state: KILL_SWITCH_DOWNLOAD.noPass.title }, ...SUBSCRIPTION_ROWS.slice(0, 2)]} />,

  LM51: () => <PlayHomePhone state="reconnecting" cause="offline" />,
  LM52: () => <PlayHomePhone width={360} state="error" cause={german('port')} word={GERMAN_CAUSES.port.state} />,
  LM53: () => <SmallPhone><PlayHomePhone width={320} narrow wraps state="error" cause={german('port')} word={GERMAN_CAUSES.port.state} /></SmallPhone>,
  LS26: () => <PlayHomeDesktop state="error" cause="server" allowance={WINDOW_CALM} />,

  TB56: () => <CauseTablet state="reconnecting" cause="offline" facts={<SubscriptionFacts />} />,

  TV200: () => <CauseTv state="reconnecting" cause="offline" />,
  TV202: () => <CauseTv state="error" cause="app" />,
  TV203: () => <CauseTv state="connected" overlay={<DeleteInUse desktop focus="cancel" />} />,

  WS9: () => <TrayCorner state="disconnected" notice={<WindowsNotice state="disconnected" title={SIGN_IN_NOTICE.title} body={SIGN_IN_NOTICE.body} />} />,
  WS10: () => <TrayCorner state="error" lit above={<TrayMenu state="error" cause="port" hover="Change port" />} />,
  WS11: () => <TrayCorner state="connecting" lit above={<TrayTooltip state="reconnecting" cause="offline" />} />,
  WS12: () => <TrayCorner state="error" notice={<WindowsNotice state="error" title={CONNECT_CAUSES.server.title} body="Connection failed" />} />,
});
