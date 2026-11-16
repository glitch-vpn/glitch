// Cross-platform app — Android TV frames, the device link (K34): adding a config without a keyboard (TV18–TV22)
// and sending the diagnostics report or the logs to the user's phone or computer (TV29, TV30, TV33). Built from
// kit-tv.jsx. Every screen's band names the page Back returns to (K32, TvBack).

// TV18 the ways to add, opened by the shelf's + or the empty Home; the D-pad on the first.
XP.screens.TV18 = () => (
  <TvScreen back="Home" title="Add configuration" main>
    <TvAddWays focus="phone" />
  </TvScreen>
);

const TV_SEND_TO_TV = ['On your phone or computer, open Glitch VPN and choose Send to TV', 'Both devices must be on the same network'];

// TV19 Receive from phone: the TV waits with its code; the phone's camera or a computer's typed code reaches it.
// Nothing on the screen but the way up takes the D-pad, so it holds the focus: OK there closes the link.
XP.screens.TV19 = () => (
  <TvScreen back="Add configuration" backFocus title="Receive from phone">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkCode />
  </TvScreen>
);

// TV20 Type a link: the field holds the focus and the system keyboard stands over the lower half.
XP.screens.TV20 = () => (
  <TvScreen back="Add configuration" title="Type a link" main overlay={<TvSystemKeyboard />}>
    <Field type="config" state="focused" value={TV_TYPED} placeholder="Paste config or subscription link" />
  </TvScreen>
);

// TV21 the config has arrived: the same K7 step as everywhere, read; Add holds the ring, nothing is stored before it.
// Leaving now ends the adding, so the way up leads Home, through «Stop adding?».
XP.screens.TV21 = () => (
  <TvScreen back="Home" title="Add configuration" main>
    <AddConfigStepper step="2.2" qr={false} paste={false} width={TV_MAIN} focusAction />
  </TvScreen>
);

// TV22 the code closed: the time ran out; a new code holds the focus.
XP.screens.TV22 = () => (
  <TvScreen back="Add configuration" title="Receive from phone">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkClosed />
  </TvScreen>
);

const TV_RECEIVE_FROM_TV = ['On your phone or computer, open Glitch VPN and choose Receive from TV', 'Both devices must be on the same network'];

// TV29 the diagnostics report leaves for another device: what goes, and the code; the way up holds the focus.
XP.screens.TV29 = () => (
  <TvScreen back="Diagnostics" backFocus title="Send to phone or computer">
    <TvLinkText what={<TvPayload icon="support_agent" name="Diagnostics report" facts="Glitch VPN, 28 of 30 servers answering" />} lines={TV_RECEIVE_FROM_TV} />
    <TvLinkCode />
  </TvScreen>
);

// TV30 sent: the device that took it is named, and the way up returns to the report.
XP.screens.TV30 = () => (
  <TvScreen back="Diagnostics" backFocus title="Send to phone or computer">
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12, textAlign: 'center', paddingBottom: TV_BAND }}>
      <Icon name="check_circle" size={32} color="var(--accent-green-fg)" />
      <span style={T.headline}>Sent to Pixel 8</span>
      <span style={{ ...T.body, color: 'var(--muted-fg)' }}>Diagnostics report</span>
    </div>
  </TvScreen>
);

// TV33 the logs leave: «Hide app names» above, off each time, the D-pad on it first.
XP.screens.TV33 = () => (
  <TvScreen back="Logs" title="Send to phone or computer">
    <TvLinkText what={<TvPayload icon="receipt_long" name="Logs" facts="1 204 records" />} lines={TV_RECEIVE_FROM_TV}>
      <TvGroup>
        <TvFocusRow on>
          <SettingsGroupRow density="desktop" icon="visibility_off" label="Hide app names" control={<Toggle on={false} />} />
        </TvFocusRow>
      </TvGroup>
    </TvLinkText>
    <TvLinkCode left="1:58" />
  </TvScreen>
);
