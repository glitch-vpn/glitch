// Area: servers | SS33–SS35, SP26, SP27 · Edit config on the desktop (approved 2026-12-09 B-0691): an own server's options open K7's
// editor filled with its config in the F12 drawer — in simple replacing My own servers' list with ← as Share does
// (SS5), in advanced a drawer of its own over the table (SP3); a refused Save, and the toast when the edited server is
// the one connected. The homes are system/servers-homes.jsx, the editor and its words cards/K7-add-stepper.jsx.

const EditConfigDrawer = ({ result = 'opened', back = false }) => (
  <RightDrawer title={EDIT_CONFIG_TITLE} back={back}>
    <EditConfigStepper result={result} width="100%" height="100%" />
  </RightDrawer>
);

// The server the tunnel runs on is one of the user's own: the button names it with no provider's subscription.
const OWN_CONNECTED = { ...SELECTION.connected, ...OWN_SERVER };
const OWN_FIRST_GROUPS = [OWN_TABLE_GROUP, ...TABLE_GROUPS];

// Save replaced the server the tunnel runs on: the drawer has closed, and K16's toast waits over the window.
const WithReconnectToast = ({ children }) => (
  <div style={FILL}>
    {children}
    <div style={DESKTOP_TOAST_BOX}>
      <Toast tone="warning" title="Applies on next connection" action="Reconnect" />
    </div>
  </div>
);

Object.assign(XP.screens, {
  SS33: () => <SimpleServerHome selection={{ ...SELECTION.disconnected, ...OWN_SERVER }} drawer={<EditConfigDrawer result="edited" back />} />,
  SS34: () => <SimpleServerHome selection={{ ...SELECTION.disconnected, ...OWN_SERVER }} drawer={<EditConfigDrawer result="unreadable" back />} />,
  SS35: () => (
    <WithReconnectToast>
      <SimpleServerHome state="connected" selection={OWN_CONNECTED} />
    </WithReconnectToast>
  ),
  SP26: () => <AdvancedServerHome groups={OWN_FIRST_GROUPS} drawer={<EditConfigDrawer result="edited" />} />,
  SP27: () => (
    <WithReconnectToast>
      <AdvancedServerHome groups={OWN_FIRST_GROUPS} connected inUse={OWN_TABLE_GROUP.name} />
    </WithReconnectToast>
  ),
});
