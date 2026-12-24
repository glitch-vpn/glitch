// Area: servers | SS39–SS42, SP29, SP31, SP33, SM55, SM56 · Home in a proxy mode (K9, K15, #34), desktop simple and advanced and the phone:
// the proxy not running, and Connect refused — the port another app holds, the kill switch on Windows, and Windows
// refusing the system proxy — each with its cause under the state (K9).

Object.assign(XP.screens, {
  SS39: () => <SimpleServerHome mode="proxy" />,
  SP29: () => <AdvancedServerHome mode="proxy" />,
  // The details column at its tallest (K5, #828): System proxy connected, and not running while the kill switch holds, whose
  // line wraps under the state.
  SP31: () => <AdvancedServerHome connected inUse="StreamGuard VPN" mode="system" />,
  SP33: () => <AdvancedServerHome mode="system" killSwitch />,
  SM55: () => <MobileServerHome mode="proxy" />,

  SS40: () => <SimpleServerHome state="error" selection={SELECTION.disconnected} mode="proxy" cause="port" />,
  SM56: () => <MobileServerHome state="error" choice={SELECTION.disconnected} mode="proxy" cause="port" />,
  SS41: () => <SimpleServerHome state="error" selection={SELECTION.disconnected} mode="proxy" killSwitch cause="proxyBlocked" />,
  SS42: () => <SimpleServerHome state="error" selection={SELECTION.disconnected} mode="system" cause="proxyRefused" />,
});
