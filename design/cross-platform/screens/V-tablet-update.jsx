// Area: settings | VB1, VB2 · App updates on the tablet (K47, approved 2026-12-04, B-0149): the window, 358 as on the phone, centred
// over Home; Settings › About with K47's row first, a newer version found.

Object.assign(XP.screens, {
  VB1: () => <TabletHome state="disconnected" overlay={<UpdateWindow source="play" form="tablet" />} />,
  VB2: () => (
    <TabletSettings section="about">
      <AboutPhone update={<UpdateRow state="available" />} />
    </TabletSettings>
  ),
});
