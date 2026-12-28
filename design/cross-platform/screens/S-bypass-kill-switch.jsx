// Area: servers | SP54, SP55, LS33, LS34, AS37, AS38 · The question a press on Update, Update all or Add asks while the kill switch
// holds on Windows (K15's BypassKillSwitchDialog, K3's rules): over Home as Table and as List, and over the add drawer.

const AskedTable = (question) => (
  <AdvancedServerHome killSwitch dialog={<BypassKillSwitchDialog {...question} />} />
);

const AskedList = ({ question, ...home }) => (
  <PlayHomeDesktop killSwitch dialog={<BypassKillSwitchDialog {...question} />} {...home} />
);

// The drawer stays at the step whose Add was pressed, the link in its field: Cancel is back there.
const AskedDrawer = ({ step, ...question }) => (
  <SimpleHome
    drawer={
      <RightDrawer title={ADD_TITLE}>
        <AddConfigStepper step={step} qr={false} width="100%" height="100%" />
      </RightDrawer>
    }
    dialog={<BypassKillSwitchDialog ask="link" host={WAITING_HOST} {...question} />}
  />
);

const AutoPage = () => (
  <>
    <TvPaneHead name="Auto" facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>Balancing across 142 servers</span>} />
    <TvListArea columns={false} auto={{ selected: true }} actions={{ update: 'Update all', ping: true }} end />
  </>
);

Object.assign(XP.screens, {
  SP54: () => <AskedTable name="StreamGuard VPN" host="sub.streamguard.example" />,
  SP55: () => <AskedTable ask="all" />,
  LS33: () => <AskedList question={{ name: 'Example VPN', host: 'sub.example.com' }} />,
  LS34: () => <AskedList question={{ ask: 'all' }} balancing="Auto" provider="auto" page={<AutoPage />} />,
  AS37: () => <AskedDrawer step="2.2" />,
  AS38: () => <AskedDrawer step="2.3" plain />,
});
