// Area: settings | VS1–VS4 · App updates on the desktop (K47, approved 2026-12-04, B-0149): the «new version» window over the simple
// home, from the Windows installer, and its security variant; the About tab with K47's row first.

Object.assign(XP.screens, {
  VS1: () => <SimpleServerHome dialog={<UpdateWindow source="windows" form="desktop" />} />,
  VS2: () => <SimpleServerHome dialog={<UpdateWindow release={RELEASES.security} source="windows" form="desktop" />} />,
  VS3: () => (
    <SettingsWindow tab="about">
      <AboutPage update={<UpdateRow density="desktop" />} />
    </SettingsWindow>
  ),
  VS4: () => (
    <SettingsWindow tab="about">
      <AboutPage update={<UpdateRow state="security" density="desktop" />} />
    </SettingsWindow>
  ),
});
