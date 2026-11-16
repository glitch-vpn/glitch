// Cross-platform app — Android TV frames, adding a config without a keyboard (TV17–TV20). Built from kit-tv.jsx
// (K34). TV17 and TV18 draw «Receive from phone», a proposal that waits for the person's decision.

// TV17 the ways to add; the D-pad is on the first.
XP.screens.TV17 = () => (
  <TvAddPage>
    <TvAddWays focus="phone" />
  </TvAddPage>
);

// TV18 the TV waits for the phone: the code, the network, the time the door stays open.
XP.screens.TV18 = () => (
  <TvAddPage title="Receive from phone">
    <TvReceive />
  </TvAddPage>
);

// TV19 a link typed with the system keyboard.
XP.screens.TV19 = () => (
  <TvAddPage title="Type a link">
    <Field type="config" state="focused" value={TV_TYPED} placeholder="Paste config or subscription link" />
    <BtnSecondary label="Add" icon="add" block />
    <TvSystemKeyboard />
  </TvAddPage>
);

// TV20 the same K7 steps as everywhere, read: Add holds the ring.
XP.screens.TV20 = () => (
  <TvAddPage>
    <AddConfigStepper step="2.2" qr={false} paste={false} width={TV_ADD_COLUMN} focusAction />
  </TvAddPage>
);
