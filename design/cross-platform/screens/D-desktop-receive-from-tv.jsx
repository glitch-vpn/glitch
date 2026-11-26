// Area: link | DS6–DS8, DP4 · Receive from TV on the desktop (K38, B-0473): Settings › About opens it in the F12 drawer over the
// About tab — the address and the code, then what came: a diagnostics report, connections, logs. The TV's end is
// TV29, TV30, TV33 (K34).

function DesktopReceive({ advanced = false, ...receive }) {
  return (
    <SettingsWindow advanced={advanced} tab="about" drawer={<ReceiveFromTv {...receive} />}>
      <AboutPage />
    </SettingsWindow>
  );
}

Object.assign(XP.screens, {
  DS6: () => <DesktopReceive step="form" form={{ focus: 'code' }} />,
  DS7: () => <DesktopReceive step="report" />,
  DS8: () => <DesktopReceive step="connections" />,

  DP4: () => <DesktopReceive advanced step="logs" />,
});
