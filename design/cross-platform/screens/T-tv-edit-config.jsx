// Area: tv | TV162–TV164 · Edit config on the TV (approved 2026-12-09 B-0691): Edit config in an own server's options (TV51) opens a screen
// under Home that waits for the new config from another device, as Receive from another device does (TV19), naming
// the server it will replace; what arrives is confirmed without its text, as the add flow's TV152 does, with Save in
// Add's place. The editor itself is not drawn here: a room sees the screen, so no key stands on it (B-0648), and a
// D-pad cannot type a config of sixteen lines.

const TV_EDITED_OWN = { ...TV_RECEIVED_AWG, settings: [['Address', '198.51.100.24:51820']] };
const TV_REPLACEMENT = { ...TV_RECEIVED_AWG, settings: [['Address', '203.0.113.42:51820']] };

// The server whose config the screen replaces: its name and its address now, the K34 payload card.
const EditedServerCard = () => <TvPayload icon="dns" name={TV_EDITED_OWN.name} facts={TV_EDITED_OWN.settings[0][1]} />;

// TV162 waiting: the code for the other device, the server named over the steps; the way up holds the focus.
XP.screens.TV162 = () => (
  <TvScreen back="Home" backFocus title={EDIT_CONFIG_TITLE}>
    <TvLinkText what={<EditedServerCard />} lines={TV_SEND_TO_TV} />
    <TvLinkCode />
  </TvScreen>
);

// TV163 the new config arrived: TV152's Server block without the text — the name stays the user's, the address is
// the new one — and Save at the band's end holding the focus. Back asks «Discard changes?».
XP.screens.TV163 = () => (
  <TvScreen back="Home" title={EDIT_CONFIG_TITLE} actions={<BtnSecondary label="Save" icon="check" state="focus" />} main>
    <LinkConfirm kind="server" server={TV_REPLACEMENT} height="auto" controls={false} fingerprint={false} action={false} />
  </TvScreen>
);

// TV164 what arrived cannot replace the server (here, three servers): the listener closes and a new code opens with a
// full two minutes, the reason in danger-fg under the steps, as TV49 says a file did not read; another send replaces it.
XP.screens.TV164 = () => (
  <TvScreen back="Home" backFocus title={EDIT_CONFIG_TITLE}>
    <TvLinkText what={<EditedServerCard />} lines={TV_SEND_TO_TV}>
      <span style={{ ...T.body, color: 'var(--danger-fg)' }}>3 servers found, keep one</span>
    </TvLinkText>
    <TvLinkCode left="2:00" link={{ ...TV_LINK, code: 'P3R-9TV' }} />
  </TvScreen>
);
