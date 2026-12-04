// Area: tv | TV140–TV147 · App updates on Android TV (K47, approved 2026-12-04, B-0149): the window as a screen of its own
// over Home — installed from Play, the D-pad on Update; the security fix; About with «Check for updates» first, a newer
// version found. The GitHub build updating itself: Update, Android's leave to install from the app
// with the settings' path, Android TV's Unknown sources panel, the download, and Android's refusal with the release's QR.

Object.assign(XP.screens, {
  TV140: () => <TvUpdateScreen source="play" />,
  TV141: () => <TvUpdateScreen source="apk" />,
  TV144: () => <TvAllowInstalls />,
  TV145: () => <TvAllowInstalls overlay={<TvUnknownSourcesPanel />} />,
  TV146: () => <TvUpdateScreen source="apk" step="downloading" focus="cancel" />,
  TV147: () => <TvUpdateScreen source="apk" step="refused" />,
  TV142: () => <TvUpdateScreen release={RELEASES.security} source="play" />,
  TV143: () => (
    <TvSettingsPage active="about">
      <TvAboutBody update={<TvUpdateRow state="available" focus />} />
    </TvSettingsPage>
  ),
});
