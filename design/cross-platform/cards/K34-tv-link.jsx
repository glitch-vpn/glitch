// Area: tv | K34 · Android TV, the device link and adding a config without a keyboard: the link's code and its states, the
// ways to add, the typing overlay, and the card's specimens. Its rules: K34-tv-link.rules.md and
// K34-tv-link-typing.rules.md.

// ── K34: the device link ──

// One mechanism in both directions: the TV, which has no camera, shows the code; the other device's Glitch VPN — a
// phone's or a computer's — takes the address and the code typed in, and a phone also reads the QR with its camera. Then the config travels to the
// TV (Receive from another device) or the report, the logs or the connections travel from it (Send to another device).

// The code: K29's QR at 200 (250 dp on the TV, read across a room) carrying a `glitchvpn://link/…` link — the
// direction, the address, the port and the code — and 8 under it what the phone does with it, «Scan with your
// phone's camera» (body strong-muted); under that, for a device that types them, the address and the code in code
// 14/20, each after its label-s muted-fg label on a line of its own, centred under the QR. The typing device's step is
// the screen's own line at the left (TvLinkText), «In Glitch VPN on the other device, choose …»: a phone types the
// address and the code too, so the line does not say «on a computer». `left` is the time the listener stays open, under them.
const TV_SCAN_WITH_PHONE = "Scan with your phone's camera";

const TV_PEER_LINE = { ...T.body, color: 'var(--strong-muted)', textAlign: 'center', textWrap: 'balance', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 3, overflow: 'hidden', overflowWrap: 'anywhere', maxWidth: '100%' };

// `peer` is the phone or the computer that has proved the code and is being served (B-0553): the listener pauses
// its lifetime while it serves, so the countdown would jump back to a fresh 2:00 at the very moment the TV is busy.
// In the QR's 200 square stands who the TV is receiving from or sending to: a `surface` card, radius 12, as TV22's
// card stands in the same place, with the F1 loader and, 12 under it, «Receiving from <name>» or «Sending to <name>»
// in body strong-muted, centred and balanced, as K38's receiving state on the phone. The name wraps and is cut with
// an ellipsis only after the third line. The line under the QR and the address and code stay where they stand, at
// 0.4: the code is spent — the listener takes one connection at a time. The countdown's line keeps its height with
// nothing in it. So nothing in the column moves, and the one live thing on the screen is the card. `sending` picks
// the verb. A peer that sends no name (`peer` empty) reads «another device» in the name's place: «Receiving from
// another device», «Sending to another device».
const TV_PEER_UNNAMED = 'another device';

function TvLinkPeer({ peer, sending = false }) {
  const name = peer || TV_PEER_UNNAMED;
  return (
    <div style={{ width: 200, height: 200, boxSizing: 'border-box', padding: 16, borderRadius: 12, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12 }}>
      <Loader />
      <span style={TV_PEER_LINE}>{sending ? `Sending to ${name}` : `Receiving from ${name}`}</span>
    </div>
  );
}

function TvLinkCode({ left = '1:42', link = TV_LINK, peer = null, sending = false }) {
  const serving = peer !== null;
  const spent = serving ? { opacity: 0.4 } : null;
  return (
    <div style={{ width: 232, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
        {serving ? (
          <TvLinkPeer peer={peer} sending={sending} />
        ) : (
          <div style={{ zoom: 200 / 240 }}>
            <QrCode seed={41} />
          </div>
        )}
        <span style={{ ...T.body, color: 'var(--strong-muted)', textAlign: 'center', ...spent }}>{TV_SCAN_WITH_PHONE}</span>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: 'auto auto', columnGap: 12, rowGap: 4, alignItems: 'baseline', ...spent }}>
        {[['Address', link.address], ['Code', link.code]].map(([label, value]) => (
          <React.Fragment key={label}>
            <span style={{ ...T.labelS, color: 'var(--muted-fg)', textAlign: 'right' }}>{label}</span>
            <span style={{ ...T.code, color: 'var(--fg)', whiteSpace: 'nowrap' }}>{value}</span>
          </React.Fragment>
        ))}
      </div>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', visibility: peer ? 'hidden' : 'visible' }}>{`Closes in ${left}`}</span>
    </div>
  );
}

// The TV has no address on its Wi-Fi or Ethernet, so the code has nothing to listen on (B-0551): the reason names the
// one thing the person can fix, and the hint says how.
const TV_NO_NETWORK = { glyph: 'wifi_off', reason: 'No network connection', hint: 'Connect the TV to Wi-Fi or Ethernet' };

// The code once it has closed, or when it could not open: no QR, the glyph and the reason in its place, `hint` in
// body muted-fg 4 under the reason, and one button for a new code, which holds the focus. Closed — the time ran out,
// or three wrong codes were tried (`timer_off`, «Code expired»); could not open — `TV_NO_NETWORK`. New code tries
// again; nothing listens until it is pressed (K34: the listener opens only on the person's action).
function TvLinkClosed({ glyph = 'timer_off', reason = 'Code expired', hint = null }) {
  return (
    <div style={{ width: 232, height: 300, flexShrink: 0, boxSizing: 'border-box', padding: '0 16px', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12, borderRadius: 12, background: 'var(--surface)' }}>
      <Icon name={glyph} size={32} color="var(--muted-fg)" />
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, textAlign: 'center' }}>
        <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{reason}</span>
        {hint && <span style={{ ...T.body, color: 'var(--muted-fg)', textWrap: 'balance' }}>{hint}</span>}
      </div>
      <div style={{ marginTop: 12 }}>
        <BtnSecondary label="New code" icon="reset" state="focus" />
      </div>
    </div>
  );
}

// The left of a link screen: what goes where, in a few lines, then what the user can still change (the Hide app
// names row for logs). The band's way up closes the link, as Back does.
function TvLinkText({ lines, what, children }) {
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>
      {what}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        {lines.map((l, i) => (
          <span key={i} style={i === 0 ? { ...T.title, color: 'var(--fg)', textWrap: 'balance' } : { ...T.body, color: 'var(--muted-fg)' }}>{l}</span>
        ))}
      </div>
      {children}
    </div>
  );
}

// What leaves the TV, as a card: an icon, the name in label and its size and facts in body-s muted-fg.
function TvPayload({ icon, name, facts }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, borderRadius: 12, background: 'var(--surface)' }}>
      <span style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name={icon} size={24} />
      </span>
      <span style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        <span style={T.label}>{name}</span>
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{facts}</span>
      </span>
    </div>
  );
}

// The ways to add a config on a box with no keyboard: rows of an F19 group, each label naming its way whole, so no
// row needs a description. Receive from phone or computer is first: it is the quickest.
const TV_ADD_WAYS = [
  { id: 'phone', icon: 'smartphone', label: 'Receive from phone or computer' },
  { id: 'file', icon: 'hard_drive', label: 'Import from file' },
  { id: 'type', icon: 'edit_note', label: 'Type a link' },
];

// `failed` is the message of a way that did not work, on its own row as the row's second line in danger-fg: a picked
// file that does not read («This file could not be read», a draft). The focus comes back to that row, so the message
// stands where the D-pad is; the next OK on the row, or another way, clears it.
const TV_FILE_UNREADABLE = 'This file could not be read';

function TvAddWays({ focus = 'phone', failed = null }) {
  return (
    <TvGroup>
      {TV_ADD_WAYS.map((w) => (
        <TvFocusRow key={w.id} on={focus === w.id}>
          <SettingsGroupRow density="desktop" icon={w.icon} label={w.label} trail="link" description={failed && failed.way === w.id ? failed.message : undefined} tone="var(--danger-fg)" />
        </TvFocusRow>
      ))}
    </TvGroup>
  );
}

// The system keyboard over the lower half of the screen. It is Android TV's own (Gboard or a D-pad keyboard), a
// system surface that the pages do not draw: this is its place, nothing more. Its height is the canvas's half, so
// what types above it — the typing overlay's panel — keeps the upper half.
const TV_KEYBOARD = TV_CANVAS.height / TV_SCALE / 2;

function TvSystemKeyboard() {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: TV_KEYBOARD, background: 'var(--surface2)', borderTop: '1px solid var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', ...SPEC_CAPTION }}>
      системная клавиатура Android TV, нижняя половина экрана
    </div>
  );
}

// ── K34: the typing overlay ──

// A text field on the TV is typed in an overlay, never in its row: OK on the row dims the screen with the `overlay`
// scrim and stands the field with its label over the system keyboard. The panel is F13's card — surface, a border
// ring, radius 16, padding 24, no shadow — 560 wide (700 dp), so an address of about 55 characters stands on one
// line; a link or a config (TV20) takes the safe area's width, about 70 a line. Its title is the field's label
// (title role), 12 above the F2 config field with its caret and its own message line.
// The panel stands on the keyboard, its bottom 16 above the keyboard's top, and grows upward by the field's 20
// lines up to the safe area's top, never past it; there the field gives way and scrolls inside, as the config
// editor at its container's limit, showing its end, where the caret is.
// Two Backs: the first hides the keyboard only (the system's IME takes it); the panel stays with what was typed
// and, 12 under the field, F13's pair Cancel and Save, which the D-pad reaches, the focus on Save. The panel keeps
// its top: the row of buttons takes the place the keyboard left. OK on the field brings the keyboard back; a
// second Back, or Cancel, closes the overlay and the stored value stays as it was. The keyboard's Done and Save
// write alike.
const TV_TYPING_WIDTH = 560;
const TV_TYPING_WIDE = TV_BOX.width;
const TV_TYPING_KEYBOARD_GAP = 16;

// The panel alone. `state` is the F2 field's: focused while typing (a value, or empty with the placeholder), filled
// once the keyboard is hidden, error after Done or Save met a value that does not read. `keyboard` false draws the
// panel the first Back leaves, with Cancel and Save; `focus` names the button the D-pad holds there.
function TvTypingPanel({ label, value, state = 'focused', message, placeholder, width = TV_TYPING_WIDTH, keyboard = true, focus = 'save', style }) {
  const panel = React.useRef(null);
  // Once the field scrolls inside, it shows its end, where the caret stands.
  React.useLayoutEffect(() => {
    const show = () => {
      const scroller = panel.current && panel.current.querySelector('[data-ctl="field"] > div');
      if (scroller) scroller.scrollTop = scroller.scrollHeight;
    };
    show();
    const timer = setTimeout(show, 200);
    return () => clearTimeout(timer);
  });
  return (
    <div ref={panel} style={{ width, maxWidth: '100%', minHeight: 0, boxSizing: 'border-box', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 'var(--round-dialog)', padding: 24, display: 'flex', flexDirection: 'column', gap: 12, ...style }}>
      <span style={{ ...T.title, color: 'var(--fg)', flexShrink: 0 }}>{label}</span>
      <Field type="config" editor state={state} value={value} placeholder={placeholder ?? ''} message={message} />
      {!keyboard && (
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, flexShrink: 0 }}>
          <BtnSecondary label="Cancel" block state={focus === 'cancel' ? 'focus' : 'calm'} />
          <BtnPrimary label="Save" block state={focus === 'save' ? 'focus' : 'calm'} />
        </div>
      )}
    </div>
  );
}

// The overlay over a whole frame (TvStage's `overlay`, the canvas at TV_SCALE): the scrim, the panel standing on the
// keyboard, the keyboard over the lower half. Without the keyboard the panel's bottom moves down by the buttons' row,
// so its top stays where it was; the screen under the scrim shows where the keyboard stood.
const TV_TYPING_BUTTONS = 12 + 32;

function TvTypingOverlay({ keyboard = true, wide = false, ...panel }) {
  const height = TV_CANVAS.height / TV_SCALE;
  const top = TV_SAFE.y / TV_SCALE;
  const bottom = height - TV_KEYBOARD - TV_TYPING_KEYBOARD_GAP + (keyboard ? 0 : TV_TYPING_BUTTONS);
  return (
    <>
      <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
      <div style={{ position: 'absolute', left: 0, right: 0, top, height: bottom - top, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'flex-end' }}>
        <TvTypingPanel width={wide ? TV_TYPING_WIDE : TV_TYPING_WIDTH} keyboard={keyboard} style={{ maxHeight: '100%' }} {...panel} />
      </div>
      {keyboard && <TvSystemKeyboard />}
    </>
  );
}

// The overlay's samples: a check address being typed over the stored one (TV45, TV48), an own DNS server not typed
// yet (TV46), one Done refused (TV47), and a link to add (TV20) — a made-up vless link, long enough to wrap.
const TV_TYPING_ADDRESS = 'https://connectivitycheck.gstatic.com/gen';
const TV_CHECK_ADDRESS_LABEL = 'Check addresses';
const TV_DNS_LABEL = 'DNS server';
const TV_LINK_LABEL = 'Config or subscription link';

const TV_TYPED =
  'vless://3f1c9a2e-7b4d-4e8a-9c61-5d2f0b7a8e13@fra1.spellbox.io:443?type=xhttp&security=reality&sni=www.microsoft.com&fp=chrome&pbk=Zq7Kx2mW9rT4vB8nY3cL6pF1hD5sJ0gA2eU7iO4kM9w&sid=6ba85179e30d4fc2&path=%2Fapi%2Fv2&mode=auto#Amsterdam 1%20Frankfurt%201';

const tvLinkCell = (label, node, width = 560) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8, display: 'flex', gap: 24 }}>{node}</div></TvZoom>] });

XP.specs.K34 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['связь с устройством · TV']}
        labelWidth={130}
        align="start"
        rows={[
          tvLinkCell('код · ждёт', <TvLinkCode />, 280),
          tvLinkCell('код · закрыт', <TvLinkClosed />, 280),
          tvLinkCell('код · нет сети', <TvLinkClosed {...TV_NO_NETWORK} />, 280),
          tvLinkCell('код · приём', <TvLinkCode peer="Pixel 8" />, 280),
          tvLinkCell('что уходит', <div style={{ width: 300 }}><TvPayload icon="support_agent" name="Diagnostics report" facts="28 of 30 servers answering" /></div>, 330),
          { label: 'способы добавить', cells: [<TvZoom width={420}><div style={{ padding: 8 }}><TvAddWays focus="phone" /></div></TvZoom>] },
        ]}
      />
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K34-tv-link.rules.md')} />
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['оверлей набора · TV, панель 560 (700 dp) на клавиатуре; ссылка — во всю безопасную зону']}
        labelWidth={130}
        align="start"
        rows={[
          { label: 'набор', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel label={TV_CHECK_ADDRESS_LABEL} value={TV_TYPING_ADDRESS} /></div></TvZoom>] },
          { label: 'пусто', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel label={TV_DNS_LABEL} value="" placeholder="1.1.1.1" message={DNS_FORMATS} /></div></TvZoom>] },
          { label: 'неверно · Done или Save', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel label={TV_CHECK_ADDRESS_LABEL} state="error" value={INVALID_CHECK_ADDRESS.url} message={INVALID_CHECK_ADDRESS.message} /></div></TvZoom>] },
          { label: 'первый Back · клавиатура спрятана', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel keyboard={false} state="filled" label={TV_CHECK_ADDRESS_LABEL} value={TV_TYPING_ADDRESS} /></div></TvZoom>] },
          { label: 'ссылка · строки', cells: [<TvZoom width={TV_TYPING_WIDE + 16}><div style={{ padding: 8 }}><TvTypingPanel width={TV_TYPING_WIDE} label={TV_LINK_LABEL} value={TV_TYPED} /></div></TvZoom>] },
        ]}
      />
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K34-tv-link-typing.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TV_SCAN_WITH_PHONE,
  TvLinkCode,
  TV_NO_NETWORK,
  TvLinkClosed,
  TvLinkText,
  TvPayload,
  TV_FILE_UNREADABLE,
  TvAddWays,
  TV_KEYBOARD,
  TvSystemKeyboard,
  TV_TYPING_WIDTH,
  TV_TYPING_WIDE,
  TvTypingPanel,
  TvTypingOverlay,
  TV_TYPING_ADDRESS,
  TV_CHECK_ADDRESS_LABEL,
  TV_DNS_LABEL,
  TV_LINK_LABEL,
  TV_TYPED,
});
