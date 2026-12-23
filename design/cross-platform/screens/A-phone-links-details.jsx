// Area: add | AM10–AM14, AM16, AM17, AM20–AM23, AM36 · Flow A on the phone around the stepper (K7), in the F6 sheet without ×: a
// glitch:// link opened from outside, a routing link that adds a rule group of the user's own, a subscription's
// details after step 4 and behind Details in the provider's menu, and a provider moving a subscription to another
// address. What these frames share with the desktop's is system/add-shared.jsx.

const sheetOn = (sheetProps, body) => (
  <Sheet close={false} maxHeight={PHONE_SHEET_MAX} {...sheetProps}>
    {body}
  </Sheet>
);

const AddSheet = ({ children }) => sheetOn({ title: ADD_TITLE, icon: 'vpn_lock' }, children);

const StepFourSheet = () =>
  sheetOn({ title: ADDED_TITLE, icon: 'vpn_lock' }, <AddConfigStepper step="4" width="100%" details={<SubscriptionDetails servers={false} />} />);

const LinkedStepThreeSheet = () => sheetOn({ title: ADD_TITLE, icon: 'vpn_lock' }, <AddConfigStepper step="3" width="100%" value={LINKED_FIELD} />);

const ImportSheet = () => sheetOn({ title: IMPORT_TITLE, icon: 'route', footer: <ImportAction /> }, <RoutingImport />);

const MoveSheet = ({ refused, insecure }) =>
  sheetOn({ title: MOVE_TITLE, icon: 'vpn_lock' }, <MoveConfirm refused={refused} insecure={insecure} height="auto" />);

// On the phone the menu opens on Example VPN: its five items (Send to TV among them, B-0559) fit under that row before
// the sheet's end, as they would not under SecureNet VPN's.
const ProviderMenuSheet = () =>
  sheetOn({ title: 'Choose a provider', actions: <ListHeadActions /> }, <ProviderList providers={[...PROVIDERS, ...MORE_PROVIDERS]} selected="Example VPN" menu="Example VPN" favourites="some" />);

// The details scrolled to their end (ScrolledToEnd), so the open select at their bottom is in view.
const DetailsSheet = (details) =>
  sheetOn(
    { title: DETAILS_TITLE, back: true },
    <ScrolledToEnd>
      <SubscriptionDetails subscription="securenet" {...details} />
    </ScrolledToEnd>,
  );

Object.assign(XP.screens, {
  AM10: () => <MobileHome sheet={<AddSheet><LinkConfirm kind="subscription" /></AddSheet>} />,
  AM11: () => <MobileHome sheet={<ImportSheet />} />,
  AM12: () => <MobileHome sheet={<StepFourSheet />} />,
  AM13: () => <MobileServerHome sheet={<ProviderMenuSheet />} />,
  AM14: () => <MobileServerHome sheet={<DetailsSheet select="open" />} />,
  AM20: () => <MobileHome sheet={<AddSheet><LinkConfirm kind="subscription" insecure /></AddSheet>} />,
  AM16: () => <MobileHome sheet={<AddSheet><LinkConfirm kind="server" /></AddSheet>} />,
  AM36: () => <MobileHome sheet={<AddSheet><LinkConfirm kind="server" server={LINKED_UNVERIFIED} /></AddSheet>} />,
  AM21: () => <MobileServerHome sheet={<MoveSheet />} />,
  AM22: () => <MobileServerHome sheet={<MoveSheet refused />} />,
  AM23: () => <MobileServerHome sheet={<MoveSheet insecure />} />,
  AM17: () => <MobileHome sheet={<LinkedStepThreeSheet />} />,
});
