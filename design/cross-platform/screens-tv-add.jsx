// Cross-platform app — Android TV frames, the device link (K34): adding a config without a keyboard (TV18–TV22)
// and sending the diagnostics report or the logs to the user's phone or computer (TV29, TV30, TV33). Built from
// kit-tv.jsx.

// TV18 the ways to add, opened by the shelf's + or the empty Home; the D-pad on the first.
XP.screens.TV18 = () => (
  <TvScreen title="Add configuration">
    <div style={{ width: TV_MAIN }}>
      <TvAddWays focus="phone" />
    </div>
  </TvScreen>
);

// TV19 Receive from phone: the TV waits with its code; the phone's camera or a computer's typed code reaches it.
XP.screens.TV19 = () => (
  <TvScreen title="Receive from phone">
    <TvLinkText lines={['On your phone or computer, open Glitch VPN and choose Send to TV', 'Both devices must be on the same network']} />
    <TvLinkCode />
  </TvScreen>
);

// TV20 Type a link: the field holds the focus and the system keyboard stands over the lower half.
XP.screens.TV20 = () => (
  <TvStage>
    <div style={{ height: '100%', display: 'flex', flexDirection: 'column', gap: 16 }}>
      <div style={{ height: 40, display: 'flex', alignItems: 'center' }}>
        <span style={T.display}>Type a link</span>
      </div>
      <div style={{ width: TV_MAIN, display: 'flex', flexDirection: 'column', gap: 12 }}>
        <Field type="config" state="focused" value={TV_TYPED} placeholder="Paste config or subscription link" />
      </div>
    </div>
    <TvSystemKeyboard />
  </TvStage>
);

// TV21 the config has arrived: the same K7 step as everywhere, read; Add holds the ring, nothing is stored before it.
XP.screens.TV21 = () => (
  <TvScreen title="Add configuration">
    <AddConfigStepper step="2.2" qr={false} paste={false} width={TV_MAIN} focusAction />
  </TvScreen>
);

// TV22 the code closed: the time ran out; a new code holds the focus.
XP.screens.TV22 = () => (
  <TvScreen title="Receive from phone">
    <TvLinkText cancelFocus={false} lines={['On your phone or computer, open Glitch VPN and choose Send to TV', 'Both devices must be on the same network']} />
    <TvLinkClosed />
  </TvScreen>
);

const TV_RECEIVE_FROM_TV = ['On your phone or computer, open Glitch VPN and choose Receive from TV', 'Both devices must be on the same network'];

// TV29 the diagnostics report leaves for another device: what goes, and the code.
XP.screens.TV29 = () => (
  <TvScreen title="Send to phone or computer">
    <TvLinkText what={<TvPayload icon="support_agent" name="Diagnostics report" facts="Glitch VPN, 28 of 30 servers answering" />} lines={TV_RECEIVE_FROM_TV} />
    <TvLinkCode />
  </TvScreen>
);

// TV30 sent: the device that took it is named, and Done returns to the report.
XP.screens.TV30 = () => (
  <TvScreen title="Send to phone or computer">
    <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12, textAlign: 'center' }}>
      <Icon name="check_circle" size={32} color="var(--accent-green-fg)" />
      <span style={T.headline}>Sent to Pixel 8</span>
      <span style={{ ...T.body, color: 'var(--muted-fg)' }}>Diagnostics report</span>
      <div style={{ marginTop: 12 }}>
        <BtnSecondary label="Done" icon="check" state="focus" />
      </div>
    </div>
  </TvScreen>
);

// TV33 the logs leave: «Hide app names» above, off each time, the D-pad on it first.
XP.screens.TV33 = () => (
  <TvScreen title="Send to phone or computer">
    <TvLinkText
      cancelFocus={false}
      what={<TvPayload icon="receipt_long" name="Logs" facts="1 204 records" />}
      lines={TV_RECEIVE_FROM_TV}
    >
      <TvGroup>
        <TvFocusRow on>
          <SettingsGroupRow density="desktop" icon="visibility_off" label="Hide app names" control={<Toggle on={false} />} />
        </TvFocusRow>
      </TvGroup>
    </TvLinkText>
    <TvLinkCode left="1:58" />
  </TvScreen>
);
