// Area: tablet | TB34, TB35 · Edit config on the tablet (approved 2026-12-09 B-0691): a long press on a server of the user's own opens its
// F18 options with Edit config after Rename (K11's ServerMenu, as TB6), and Edit config opens K7's editor filled with
// the server's config in the touch drawer on the right, as Add configuration does (TB15).

// The last row is held: its seven options fit only above it (F18 place). The menu is the system's popup over the
// page, so the list does not clip it.
const TABLET_HELD_OWN = 'Proxy at work';

// My own servers open under the shelf: the head with its count and Ping all, the pool's Auto, the servers with no
// countries column (K33). `pressed` holds one row under the finger with its options above it.
function TabletOwnList({ pressed = null }) {
  return (
    <>
      <TabletHead name="My own servers" update={null} facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>5 servers</span>} />
      <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        <TvAutoRow ping={61} />
        {TV_OWN_SERVERS.map((server) => (
          <TvServerRow
            key={server.name}
            {...server}
            state={server.name === pressed ? 'pressed' : 'calm'}
            menu={server.name === pressed ? <ServerMenu favourite={Boolean(server.favourite)} own up /> : null}
          />
        ))}
      </div>
    </>
  );
}

XP.screens.TB34 = () => (
  <TabletHome state="connected" open="My own servers">
    <TabletOwnList pressed={TABLET_HELD_OWN} />
  </TabletHome>
);

XP.screens.TB35 = () => (
  <TabletHome
    state="connected"
    open="My own servers"
    overlay={
      <RightDrawer touch title={EDIT_CONFIG_TITLE}>
        <EditConfigStepper result="edited" width="100%" height="100%" />
      </RightDrawer>
    }
  >
    <TabletOwnList />
  </TabletHome>
);
