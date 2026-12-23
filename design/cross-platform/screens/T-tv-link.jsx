// Area: tv | TV18–TV22, TV29, TV30, TV33, TV49, TV69–TV72, TV84–TV86, TV152–TV157, TV173 · Android TV, the device link (K34): adding a config without a
// keyboard, and sending the diagnostics report or the logs to another device of the user's. Every screen's band
// names the page Back returns to (K32, TvBack).

// TV18 the ways to add, opened by the shelf's + or the empty Home; the D-pad on the first.
XP.screens.TV18 = () => (
  <TvScreen back="Home" title="Add configuration" main>
    <TvAddWays focus="phone" />
  </TvScreen>
);

// The typing device's step, then the condition for both; the phone's step stands under the QR (TvLinkCode).
const TV_SEND_TO_TV = ['In Glitch on the other device, choose Send to TV and enter the address and code', 'Same network on both devices'];

// TV19 Receive from another device: the TV waits with its code; the phone's camera or a computer's typed code reaches it.
// Nothing on the screen but the way up takes the D-pad, so it holds the focus: OK there closes the link.
XP.screens.TV19 = () => (
  <TvScreen back="Add configuration" backFocus title="Receive from another device">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkCode />
  </TvScreen>
);

// TV71 a computer has proved the code and its config is coming: who it comes from in place of the countdown, the
// spent code at 0.4 where it stood; the way up keeps the focus (OK there closes the link and drops the transfer).
XP.screens.TV71 = () => (
  <TvScreen back="Add configuration" backFocus title="Receive from another device">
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

// TV152–TV154 the config Send to TV delivered, without its text (approved 2026-12-06, B-0648): the TV's confirmation of a link
// opened from outside (TV85, TV86) in TV21's place — Add at the band's right holding the focus, in main a server's
// Server block with no Connection, or the subscription masked with neither show nor copy. A room sees the screen, so
// no key, UUID or password stands on it. The way up keeps TV21's: the link has closed, so leaving asks «Stop adding?».
const ReceivedConfirm = ({ kind, server }) => (
  <TvScreen back="Home" title={ADD_TITLE} actions={<BtnSecondary label="Add" icon="add" state="focus" />} main>
    <LinkConfirm kind={kind} server={server} height="auto" controls={false} fingerprint={false} action={false} />
  </TvScreen>
);

// TV152 an AmneziaWG config of the user's own: no link, so its name, protocol and endpoint.
XP.screens.TV152 = () => <ReceivedConfirm kind="server" server={TV_RECEIVED_AWG} />;

// TV153 a server's link: TV86's Server block, its address, security and SNI.
XP.screens.TV153 = () => <ReceivedConfirm kind="server" server={TV_RECEIVED_LINK} />;

// TV154 a subscription: TV85's masked address; Add fetches it into step 3, then step 4 (TV84).
XP.screens.TV154 = () => <ReceivedConfirm kind="subscription" />;

// TV155, TV156 (approved 2026-12-06, B-0670) a sent config's text holds several server links: the same confirmation, its Server block
// become a list. The count, K10's «N servers», is the list's overline and stays at main's top while the list scrolls
// under it; each server is an F19 row of the block — its name over its K8 protocol line (the unencrypted mark with it),
// its address at the right in code-s, wrapping at its tokens and never cut. No key, UUID, password or link text: the
// room sees the screen. Each row is a stop for reading, as TV63's blocks: the hover fill and the ring, OK does nothing;
// ↓ from Add enters the first row, the list scrolls to hold the focused row clear of the fade, which goes at the end.
// Scrolled, the list is cut flush under the overline: the room the ring keeps above it is covered, so no sliver of a
// hidden row shows there, and the focused row's ring stands over the cover.
// `focus` the row the D-pad holds (null: Add holds it), `scroll` how far the list has moved up, `end` the last row in view.
function ReceivedServers({ servers, focus = null, scroll = 0, end = false }) {
  return (
    <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
      <SectionOverline>{`${servers.length} servers`}</SectionOverline>
      <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
        <div style={{ marginTop: -scroll }}>
          <TvGroup>
            {servers.map((server, i) => (
              <TvFocusRow key={server.name} on={i === focus}>
                <SettingsGroupRow
                  density="desktop"
                  label={server.name}
                  value={<ProtocolLine {...server.protocol} />}
                  control={<span style={{ ...T.codeS, color: 'var(--strong-muted)', maxWidth: '50%', textAlign: 'right', overflowWrap: 'anywhere', flexShrink: 0 }}>{server.address}</span>}
                />
              </TvFocusRow>
            ))}
          </TvGroup>
        </div>
        {scroll > 0 && <span aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, top: 0, height: FOCUS_ROOM, background: 'var(--bg)', zIndex: 1 }} />}
        {!end && <MoreBelow />}
      </div>
    </div>
  );
}

const ReceivedServersConfirm = ({ servers = TV_RECEIVED_SERVERS, focus = null, scroll = 0, end = false }) => (
  <TvScreen back="Home" title={ADD_TITLE} actions={<BtnSecondary label="Add" icon="add" state={focus == null ? 'focus' : 'calm'} />} main>
    <ReceivedServers servers={servers} focus={focus} scroll={scroll} end={end} />
  </TvScreen>
);

// TV155 seven servers arrive: Add holds the focus, the list from its top, the fade over the rows below.
XP.screens.TV155 = () => <ReceivedServersConfirm />;

// TV156 the D-pad has walked the list to its last server: the list stands at its end, the fade gone, the count still over it.
XP.screens.TV156 = () => <ReceivedServersConfirm focus={TV_RECEIVED_SERVERS.length - 1} scroll={TV156_SCROLL} end />;

const TV156_SCROLL = 48;

// TV157 (approved 2026-12-07, B-0675) TV155 with the link's security on each K8 line, at the longest real cases: «vless reality
// xhttp», «trojan tls httpupgrade», a long name — the security word in the protocol's colour, the transport muted — and a
// plain VLESS link with the unencrypted mark, no word. Every line stands whole beside its address.
XP.screens.TV157 = () => <ReceivedServersConfirm servers={TV_RECEIVED_SERVERS_SECURITY} />;

// TV84 step 4 on the TV (B-0574): the subscription has been fetched and added; two columns like TV63 — K7's summary
// and masked address (without show or copy) stay in view in lead, while main holds TV63's Updates, Routing profile
// and DNS blocks. Done stands in the band at the right and holds the opening focus (as Send on TV28).
XP.screens.TV84 = () => (
  <TvScreen back="Home" title={ADDED_TITLE} actions={<BtnSecondary label="Done" icon="check" state="focus" />}>
    <TvAddedSubscriptionDetails />
  </TvScreen>
);

// TV85 an outside subscription link on the TV (B-0574): K7's confirmation adapted for TV — the masked subscription row
// in main without show or copy (as TV63), and Add at the band's right holding the focus once the input hold clears.
XP.screens.TV85 = () => (
  <TvScreen back="Home" title={ADD_TITLE} actions={<BtnSecondary label="Add" icon="add" state="focus" />} main>
    <LinkConfirm kind="subscription" height="auto" controls={false} action={false} />
  </TvScreen>
);

// TV86 an outside server link on the TV (B-0574): K7's server confirmation adapted for TV — Server facts in main
// without Connection's TLS fingerprint (general setting only on TV, TV66), as a reading stop when longer than the
// column, and Add at the band's right holding the focus once the input hold clears.
XP.screens.TV86 = () => (
  <TvScreen back="Home" title={ADD_TITLE} actions={<BtnSecondary label="Add" icon="add" state="focus" />} main>
    <LinkConfirm kind="server" height="auto" fingerprint={false} action={false} />
  </TvScreen>
);

// TV173 (#933) TV86 with a link that turns the certificate check off: K8's mark after the protocol.
XP.screens.TV173 = () => <ReceivedConfirm kind="server" server={LINKED_UNVERIFIED} />;

// TV22 the code closed: the time ran out; a new code holds the focus.
XP.screens.TV22 = () => (
  <TvScreen back="Add configuration" title="Receive from another device">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkClosed />
  </TvScreen>
);

// TV69 the TV has no network address, so the code could not open: TV22's card with its own glyph and words, in the
// place of the QR; a new code holds the focus and tries again.
XP.screens.TV69 = () => (
  <TvScreen back="Add configuration" title="Receive from another device">
    <TvLinkText lines={TV_SEND_TO_TV} />
    <TvLinkClosed {...TV_NO_NETWORK} />
  </TvScreen>
);

const TV_RECEIVE_FROM_TV = ['In Glitch on the other device, choose Receive from TV and enter the address and code', 'Same network on both devices'];

// TV29 the diagnostics report leaves for another device: what goes, and the code; the way up holds the focus.
XP.screens.TV29 = () => (
  <TvScreen back="Diagnostics" backFocus title="Send to another device">
    <TvLinkText what={TV_REPORT_PAYLOAD} lines={TV_RECEIVE_FROM_TV} />
    <TvLinkCode />
  </TvScreen>
);

const TV_REPORT_PAYLOAD = <TvPayload icon="support_agent" name="Diagnostics report" facts="Example VPN, 28 of 30 servers answering" />;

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

Object.assign(window, {
  TV_SEND_TO_TV,
});
