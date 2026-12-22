// Area: servers | SS39–SS42, SP29, SP31, SP33, SM55, SM56 · Home in a proxy mode (K9, K15, #34), desktop simple and advanced and the phone:
// the proxy not running, and Connect refused — the port another app holds, the kill switch on Windows, and Windows
// refusing the system proxy — each with the toast every refused Connect raises.

// A toast over Home where the shell's toast layer puts it.
const RefusedHome = ({ phone = false, refusal, children }) => (
  <div style={FILL}>
    {children}
    <div style={phone ? MOBILE_TOAST_BOX : DESKTOP_TOAST_BOX}>
      <Toast {...refusal} width={phone ? MOBILE_TOAST_WIDTH : undefined} />
    </div>
  </div>
);

Object.assign(XP.screens, {
  SS39: () => <SimpleServerHome mode="proxy" />,
  SP29: () => <AdvancedServerHome mode="proxy" />,
  // The details column at its tallest (K5, #828): System proxy connected, and not running while the kill switch holds, whose
  // line wraps under the state.
  SP31: () => <AdvancedServerHome connected inUse="StreamGuard VPN" mode="system" />,
  SP33: () => <AdvancedServerHome mode="system" killSwitch />,
  SM55: () => <MobileServerHome mode="proxy" />,

  // The port is taken: the engine tried it and failed, so Home stands at the error with Retry.
  SS40: () => (
    <RefusedHome refusal={PROXY_REFUSALS.port}>
      <SimpleServerHome state="error" selection={SELECTION.disconnected} mode="proxy" />
    </RefusedHome>
  ),
  SM56: () => (
    <RefusedHome phone refusal={PROXY_REFUSALS.port}>
      <MobileServerHome state="error" choice={SELECTION.disconnected} mode="proxy" />
    </RefusedHome>
  ),
  // Nothing was started: the kill switch holds, which K9's own line says under the status too.
  SS41: () => (
    <RefusedHome refusal={PROXY_REFUSALS.killSwitch}>
      <SimpleServerHome mode="proxy" killSwitch />
    </RefusedHome>
  ),
  // Nothing was started: Windows does not let the app write its proxy settings.
  SS42: () => (
    <RefusedHome refusal={PROXY_REFUSALS.system}>
      <SimpleServerHome mode="system" />
    </RefusedHome>
  ),
});
