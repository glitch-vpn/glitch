// Cross-platform app — Android TV frames, the shell and Home (TV1, TV2, TV12–TV16). Built from kit-tv.jsx (K32).

// TV1 Home, not connected: the D-pad starts on the mascot, the one main action.
XP.screens.TV1 = () => <TvHome state="disconnected" focus="connect" />;

// TV2 the rail with the D-pad on it, open over Home.
XP.screens.TV2 = () => <TvHome state="disconnected" focus={null} rail="home" railOpen />;

// TV12 connecting: the mascot is the same, clicks are blocked, Back cancels.
XP.screens.TV12 = () => <TvHome state="connecting" focus="connect" />;

// TV13 connected: the focus is where it was.
XP.screens.TV13 = () => <TvHome state="connected" focus="connect" />;

// TV14 error: RETRY on the mascot.
XP.screens.TV14 = () => <TvHome state="error" focus="connect" />;

// TV15 no servers: the empty state's one button holds the focus.
XP.screens.TV15 = () => <TvHome empty />;

// TV16 Back on Home, connected: the F13 neutral dialog, Cancel focused.
XP.screens.TV16 = () => (
  <TvHome
    state="connected"
    focus="connect"
    overlay={<Dialog desktop tone="neutral" icon="logout" title="Exit Glitch VPN?" body="The VPN stays on." verb="Exit" focus="cancel" />}
  />
);
