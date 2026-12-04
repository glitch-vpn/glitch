// Area: tv | TV140–TV143 · App updates on Android TV (K47, proposal B-0149): the window as a screen of its own over Home —
// installed from Play, the D-pad on Update; an APK on a TV with no browser, the release's QR; the security fix; About
// with «Check for updates» first, a newer version found.

Object.assign(XP.screens, {
  TV140: () => <TvUpdateScreen source="play" />,
  TV141: () => <TvUpdateScreen source="apk" />,
  TV142: () => <TvUpdateScreen release={RELEASES.security} source="play" />,
  TV143: () => (
    <TvSettingsPage active="about">
      <TvAboutBody update={<TvUpdateRow state="available" focus />} />
    </TvSettingsPage>
  ),
});
