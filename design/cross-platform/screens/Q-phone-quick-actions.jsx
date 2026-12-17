// Area: shell | QM1–QM2 · The quick actions on Android (approved 2026-12-17 #35): the Quick Settings tile in the open shade, and the
// shortcut over the app's icon on the phone's home screen. The pieces are K53's (cards/K53-quick-actions.jsx).

Object.assign(XP.screens, {
  // QM1 The shade pulled down while connected: the tile lit, a long server name fading at the tile's edge, the tunnel's
  // notification under the tiles.
  QM1: () => <TileShade state="connected" />,
  // QM2 A long press on the app's icon while not connected: Connect over Android's own App info.
  QM2: () => <LauncherHome shortcut="Connect" />,
});
