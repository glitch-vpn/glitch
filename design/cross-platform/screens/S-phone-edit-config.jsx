// Area: servers | SM47–SM53 · Edit config on the phone (approved 2026-12-09 B-0691): an own server's options open K7's editor filled with
// its config in the F6 sheet without ×, replacing My own servers' list with ← as Share does (SM5); what a Save
// refuses, the toast when the edited server is the one connected, and the dialog that closing with an unsaved change
// opens. The home is system/servers-homes.jsx, the editor and its words cards/K7-add-stepper.jsx.

const EditConfigSheet = ({ result = 'opened' }) => (
  <Sheet title={EDIT_CONFIG_TITLE} back close={false} maxHeight={PHONE_SHEET_MAX}>
    <EditConfigStepper result={result} width="100%" />
  </Sheet>
);

const EditConfigHome = ({ result }) => <MobileServerHome subscription={false} sheet={<EditConfigSheet result={result} />} />;

// SM52: Save replaced the server the tunnel runs on: the sheet has closed, and K16's toast says the change waits for the
// next connection, with Reconnect.
const AppliedOnReconnect = () => (
  <div style={FILL}>
    <MobileServerHome state="connected" subscription={false} />
    <div style={MOBILE_TOAST_BOX}>
      <Toast tone="warning" title="Applies on next connection" action="Reconnect" width={MOBILE_TOAST_WIDTH} />
    </div>
  </div>
);

// SM53: the sheet closed with the Endpoint typed over and not saved: F13 over the sheet.
const DiscardEdits = () => (
  <div style={FILL}>
    <EditConfigHome result="edited" />
    <div style={MOBILE_OVERLAY_BOX}>
      <ExitDialog work="edited" />
    </div>
  </div>
);

Object.assign(XP.screens, {
  SM47: () => <EditConfigHome result="opened" />,
  SM48: () => <EditConfigHome result="edited" />,
  SM49: () => <EditConfigHome result="unreadable" />,
  SM50: () => <EditConfigHome result="several" />,
  SM51: () => <EditConfigHome result="duplicate" />,
  SM52: () => <AppliedOnReconnect />,
  SM53: () => <DiscardEdits />,
});
