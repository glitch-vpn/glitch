// Area: settings | VM1–VM12 · App updates on the phone (K47, proposal B-0149): the «new version» window over Home by the
// install's source and its security variant; About's row in its states, the window raised by Check now; the notes'
// corner cases — none, at the budget in German, none in the app's language.

// The window over Home, where the daily check finds the version: the F13 dialog under the system's status bar.
const WindowOverHome = (props) => (
  <div style={FILL}>
    <MobileServerHome />
    <div style={MOBILE_OVERLAY_BOX}>
      <UpdateWindow {...props} />
    </div>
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
  VM10: () => <WindowOverHome release={RELEASES.empty} source="apk" />,
  VM11: () => <WindowOverHome release={RELEASES.long} source="apk" />,
  VM12: () => <WindowOverHome release={RELEASES.fallback} source="play" />,
});
