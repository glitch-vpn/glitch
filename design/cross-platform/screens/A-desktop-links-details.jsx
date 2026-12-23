// Area: add | AS8–AS12, AS14, AS15, AS17–AS20, AS27, AP7–AP15 · Flow A on the desktop around the stepper (K7), in the F12 drawer: a
// glitch:// link opened from outside, a routing link that adds a rule group of the user's own, a subscription's
// details after step 4 and behind Details in the provider's menu, and a provider moving a subscription to another
// address. What these frames share with the phone's is system/add-shared.jsx.

const StepFourDrawer = () => (
  <RightDrawer title={ADDED_TITLE}>
    <AddConfigStepper step="4" qr={false} width="100%" height="100%" details={<SubscriptionDetails servers={false} />} />
  </RightDrawer>
);

const LinkedStepThreeDrawer = () => (
  <RightDrawer title={ADD_TITLE}>
    <AddConfigStepper step="3" qr={false} width="100%" height="100%" value={LINKED_FIELD} />
  </RightDrawer>
);

const ImportDrawer = () => (
  <RightDrawer title={IMPORT_TITLE} footer={<ImportAction />}>
    <RoutingImport />
  </RightDrawer>
);

const ConfirmDrawer = ({ kind, server, insecure }) => (
  <RightDrawer title={ADD_TITLE}>
    <LinkConfirm kind={kind} server={server} insecure={insecure} height="100%" />
  </RightDrawer>
);

const MoveDrawer = ({ refused, insecure }) => (
  <RightDrawer title={MOVE_TITLE}>
    <MoveConfirm refused={refused} insecure={insecure} height="100%" />
  </RightDrawer>
);

const ProviderMenuDrawer = () => (
  <RightDrawer title="Choose a provider" actions={<ListHeadActions gap={8} />}>
    <ProviderList selected="Example VPN" menu="SecureNet VPN" favourites="some" />
  </RightDrawer>
);

// From the menu: in simple and on the phone the details replace the provider list, with ←; in advanced
// the table's ⋮ opens them in a drawer of their own.
const DetailsDrawer = ({ back = false, ...details }) => (
  <RightDrawer title={DETAILS_TITLE} back={back}>
    <SubscriptionDetails subscription="securenet" {...details} />
  </RightDrawer>
);

const advancedGroups = (menuOpen) => TABLE_GROUPS.map((g) => (menuOpen && g.name === 'SecureNet Pro' ? { ...g, menuOpen: true } : g));

Object.assign(XP.screens, {
  AS8: () => <SimpleHome drawer={<ConfirmDrawer kind="subscription" />} />,
  AS9: () => <SimpleHome drawer={<ImportDrawer />} />,
  AS10: () => <SimpleHome drawer={<StepFourDrawer />} />,
  AS11: () => <SimpleServerHome drawer={<ProviderMenuDrawer />} />,
  AS12: () => <SimpleServerHome drawer={<DetailsDrawer back revealed copied />} />,
  AS14: () => <SimpleHome drawer={<ConfirmDrawer kind="server" />} />,
  AS27: () => <SimpleHome drawer={<ConfirmDrawer kind="server" server={LINKED_UNVERIFIED} />} />,
  AS17: () => <SimpleHome drawer={<ConfirmDrawer kind="subscription" insecure />} />,
  AS18: () => <SimpleServerHome drawer={<MoveDrawer />} />,
  AS19: () => <SimpleServerHome drawer={<MoveDrawer refused />} />,
  AS20: () => <SimpleServerHome drawer={<MoveDrawer insecure />} />,
  AS15: () => <SimpleHome drawer={<LinkedStepThreeDrawer />} />,

  AP7: () => <AdvancedHome drawer={<ConfirmDrawer kind="subscription" />} />,
  AP12: () => <AdvancedHome drawer={<ConfirmDrawer kind="subscription" insecure />} />,
  AP13: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<MoveDrawer />} />,
  AP14: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<MoveDrawer refused />} />,
  AP15: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<MoveDrawer insecure />} />,
  AP8: () => <AdvancedHome drawer={<ImportDrawer />} />,
  AP9: () => <AdvancedServerHome groups={advancedGroups(true)} />,
  AP10: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<DetailsDrawer />} />,
});
