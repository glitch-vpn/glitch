// Cross-platform app — Android TV frames, the device link (K34): adding a config without a keyboard (TV18–TV22, TV69,
// TV71) and sending the diagnostics report or the logs to another device of the user's (TV29, TV30, TV33, TV70, TV72). Built from
// kit-tv.jsx. Every screen's band names the page Back returns to (K32, TvBack).

// TV18 the ways to add, opened by the shelf's + or the empty Home; the D-pad on the first.
XP.screens.TV18 = () => (
  <TvScreen back="Home" title="Add configuration" main>
    <TvAddWays focus="phone" />
  </TvScreen>
);

// The typing device's step, then the condition for both; the phone's step stands under the QR (TvLinkCode).
const TV_SEND_TO_TV = ['In Glitch VPN on the other device, choose Send to TV and enter the address and code', 'Same network on both devices'];

// TV19 Receive from phone or computer: the TV waits with its code; the phone's camera or a computer's typed code reaches it.
// Nothing on the screen but the way up takes the D-pad, so it holds the focus: OK there closes the link.
XP.screens.TV19 = () => (
  <TvScreen back="Add configuration" backFocus title="Receive from phone or computer">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkCode />
  </TvScreen>
);

// TV71 a computer has proved the code and its config is coming: who it comes from in place of the countdown, the
// spent code at 0.4 where it stood; the way up keeps the focus (OK there closes the link and drops the transfer).
XP.screens.TV71 = () => (
  <TvScreen back="Add configuration" backFocus title="Receive from phone or computer">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkCode peer="DESKTOP-4F7K2QX" />
  </TvScreen>
);

// TV20 Type a link: the typing overlay (K34) over TV18, the safe area's width; a long vless link wraps at its tokens,
// the panel has grown up to the safe area's top and the field shows its end, where the caret stands. The rows under
// the scrim keep no ring: the one focus is the field's.
XP.screens.TV20 = () => (
  <TvScreen back="Home" title="Add configuration" main overlay={<TvTypingOverlay wide label={TV_LINK_LABEL} value={TV_TYPED} />}>
    <TvAddWays focus={null} />
  </TvScreen>
);

// TV49 a picked file did not read: back on TV18, the focus on Import from file, and the message as that row's second
// line in danger-fg.
XP.screens.TV49 = () => (
  <TvScreen back="Home" title="Add configuration" main>
    <TvAddWays focus="file" failed={{ way: 'file', message: TV_FILE_UNREADABLE }} />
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
  <TvScreen back="Add configuration" title="Receive from phone or computer">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkClosed />
  </TvScreen>
);

// TV69 the TV has no network address, so the code could not open: TV22's card with its own glyph and words, in the
// place of the QR; a new code holds the focus and tries again.
XP.screens.TV69 = () => (
  <TvScreen back="Add configuration" title="Receive from phone or computer">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkClosed {...TV_NO_NETWORK} />
  </TvScreen>
);

const TV_RECEIVE_FROM_TV = ['In Glitch VPN on the other device, choose Receive from TV and enter the address and code', 'Same network on both devices'];

// TV29 the diagnostics report leaves for another device: what goes, and the code; the way up holds the focus.
XP.screens.TV29 = () => (
  <TvScreen back="Diagnostics" backFocus title="Send to another device">
    <TvLinkText what={TV_REPORT_PAYLOAD} lines={TV_RECEIVE_FROM_TV} />
    <TvLinkCode />
  </TvScreen>
);

const TV_REPORT_PAYLOAD = <TvPayload icon="support_agent" name="Diagnostics report" facts="Glitch VPN, 28 of 30 servers answering" />;

// TV72 the phone has proved the code and the report is going: who it goes to in place of the countdown, the spent
// code at 0.4; TV30 follows.
XP.screens.TV72 = () => (
  <TvScreen back="Diagnostics" backFocus title="Send to another device">
    <TvLinkText what={TV_REPORT_PAYLOAD} lines={TV_RECEIVE_FROM_TV} />
    <TvLinkCode peer="Pixel 8" sending />
  </TvScreen>
);

// TV70 the TV has no network address when Send is pressed: the same card as TV69 in the QR's place, what goes stays
// at the left; New code holds the focus. The same on the logs' and the connections' sending screen (TV33, TV36).
XP.screens.TV70 = () => (
  <TvScreen back="Diagnostics" title="Send to another device">
    <TvLinkText what={TV_REPORT_PAYLOAD} lines={TV_RECEIVE_FROM_TV} />
    <TvLinkClosed {...TV_NO_NETWORK} />
  </TvScreen>
);

// TV30 sent: the device that took it is named, and the way up returns to the report.
XP.screens.TV30 = () => (
  <TvScreen back="Diagnostics" backFocus title="Send to another device">
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12, textAlign: 'center', paddingBottom: TV_BAND }}>
      <Icon name="check_circle" size={32} color="var(--accent-green-fg)" />
      <span style={T.headline}>Sent to Pixel 8</span>
      <span style={{ ...T.body, color: 'var(--muted-fg)' }}>Diagnostics report</span>
    </div>
  </TvScreen>
);

// TV33 the logs leave: «Hide app names» above, off each time, the D-pad on it first.
XP.screens.TV33 = () => (
  <TvScreen back="Logs" title="Send to another device">
    <TvLinkText what={<TvPayload icon="clarify" name="Logs" facts="1,204 records" />} lines={TV_RECEIVE_FROM_TV}>
      <TvGroup>
        <TvFocusRow on>
          <SettingsGroupRow density="desktop" icon="visibility_off" label="Hide app names" control={<Toggle on={false} />} />
        </TvFocusRow>
      </TvGroup>
    </TvLinkText>
    <TvLinkCode left="1:58" />
  </TvScreen>
);
