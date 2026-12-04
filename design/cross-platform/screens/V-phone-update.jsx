// Area: settings | VM1–VM19 · App updates on the phone (K47, approved 2026-12-04, B-0149): the «new version» window over
// Home by the install's source and its security variant; About's row in its states, the window raised by Check now; the
// notes' corner cases — none, at the budget in German, none in the app's language. The GitHub build updating itself
// (approved too): Update, Android's leave to install from the app the first time, the download, Android's
// installer, and the failures.

// The window over Home, where the daily check finds the version: the F13 dialog under the system's status bar.
// `connected` stands Home connected under it.

const WindowOverHome = ({ connected = false, children, ...props }) => (
  <div style={FILL}>
    <MobileServerHome state={connected ? 'connected' : 'disconnected'} />
    <div style={MOBILE_OVERLAY_BOX}>{children || <UpdateWindow connected={connected} {...props} />}</div>
  </div>
);

// Settings at ABOUT with K47's row first in it, in `state`; `dialog` the window over it.
const AboutWithUpdate = ({ state = 'current', dialog }) => <MobileSettings {...ABOUT_CUT} appUpdate={<UpdateRow state={state} />} dialog={dialog} />;

Object.assign(XP.screens, {
  VM1: () => <WindowOverHome source="apk" />,
  VM2: () => <WindowOverHome source="play" />,
  VM3: () => <WindowOverHome release={RELEASES.security} source="play" />,
  VM4: () => <AboutWithUpdate />,
  VM5: () => <AboutWithUpdate state="checking" />,
  VM6: () => <AboutWithUpdate state="available" dialog={<UpdateWindow source="play" />} />,
  VM7: () => <AboutWithUpdate state="available" />,
  VM8: () => <AboutWithUpdate state="failed" />,
  VM9: () => <AboutWithUpdate state="off" />,
  VM10: () => <WindowOverHome release={RELEASES.empty} source="play" />,
  VM11: () => <WindowOverHome release={RELEASES.long} source="play" />,
  VM12: () => <WindowOverHome release={RELEASES.fallback} source="play" />,
  VM13: () => (
    <WindowOverHome>
      <UpdateAllowWindow />
    </WindowOverHome>
  ),
  VM14: () => <AndroidInstallUnknownApps />,
  VM15: () => <WindowOverHome step="downloading" />,
  VM16: () => (
    <div style={FILL}>
      <WindowOverHome step="install" connected />
      <AndroidUpdatePrompt />
    </div>
  ),
  VM17: () => <WindowOverHome step="network" />,
  VM18: () => <WindowOverHome step="damaged" />,
  VM19: () => <WindowOverHome step="refused" />,
});
