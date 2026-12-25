// Area: servers | SS33, SS34, SP26 · Edit config on the desktop (approved 2026-12-09 B-0691): an own server's options open K7's
// editor filled with its config in the F12 drawer — in simple replacing My own servers' list with ← as Share does
// (SS5), in advanced a drawer of its own over the table (SP3); a refused Save. The homes are system/servers-homes.jsx, the editor and its words cards/K7-add-stepper.jsx.

const EditConfigDrawer = ({ result = 'opened', back = false }) => (
  <RightDrawer title={EDIT_CONFIG_TITLE} back={back}>
    <EditConfigStepper result={result} width="100%" height="100%" />
  </RightDrawer>
);

const OWN_FIRST_GROUPS = [OWN_TABLE_GROUP, ...TABLE_GROUPS];

Object.assign(XP.screens, {
  SS33: () => <SimpleServerHome selection={{ ...SELECTION.disconnected, ...OWN_SERVER }} drawer={<EditConfigDrawer result="edited" back />} />,
  SS34: () => <SimpleServerHome selection={{ ...SELECTION.disconnected, ...OWN_SERVER }} drawer={<EditConfigDrawer result="unreadable" back />} />,
  SP26: () => <AdvancedServerHome groups={OWN_FIRST_GROUPS} drawer={<EditConfigDrawer result="edited" />} />,
});
