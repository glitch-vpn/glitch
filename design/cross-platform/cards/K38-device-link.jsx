// Area: link | K38 · The device link on the phone and the desktop (B-0473), the other end of K34: Send to TV and Receive from TV —
// the address and the code, the link to the scanner, what to send, sent, receiving, the failures — and their
// containers. Its rules: K38-device-link.rules.md.
//
// The TV listens and shows its code; the phone and the desktop type the address and the code it shows, and the phone
// also reads its QR in the one «Scan QR code» sheet (F20, AM8), which opens the flow the code names. Along the link a
// config goes to the TV («Send to TV», from the add-config sheet or drawer, K7), and diagnostics report, logs or
// connections come back («Receive from TV», Settings › About, K20) to open in K28's Save and Share or K31's preview.
// The phone and the desktop never listen.

const LINK_UNNAMED = 'TV';
const tvName = (tv) => tv.name || LINK_UNNAMED;

const LINK_TITLE = { send: 'Send to TV', receive: 'Receive from TV' };
const LINK_MUTED = { ...T.body, color: 'var(--muted-fg)' };
const LINK_STATE_TITLE = { ...T.title, color: 'var(--fg)' };
const LINK_LINE = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };
// A state in the container's body — sent, receiving — laid out as K3's empty state: centred, 48 above and
// below at the least; in the drawer, whose body is the window's height, in the middle of it.
const LINK_STATE = { flex: '1 0 auto', padding: 'var(--spacing-2xl) var(--spacing-md)', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 'var(--spacing-sm)', textAlign: 'center' };

// One labelled field of the form: the label in label, 8, the F2 config field on one line (code 14/20: an address and
// a code are values typed from the TV's screen) with its message line.
function LinkField({ label, value, state, message }) {
  const filled = value !== '';
  const fieldState = state ?? (filled ? 'filled' : 'default');
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', minWidth: 0 }}>
      <span style={{ ...T.label, color: 'var(--fg)' }}>{label}</span>
      <Field type="config" singleLine state={fieldState} value={value} placeholder="" message={message ?? ''} />
    </div>
  );
}

// The two fields Send to TV and Receive from TV open on, on the phone and the desktop alike: Address and Code, as the
// TV labels them under its QR (K34), 16 apart. One line under the title says where they come from. A failure stands
// on the field it is about, in its message line: a wrong code and an expired one on Code, a TV not reached on Address,
// with the notes under the fields saying what to check (body muted-fg, no fill or icon — notes in the content, F5).
// scan (the phone): at the right end of that line the F1 link with an icon «Scan QR code» (qr_scan 12), which opens
// the «Scan QR code» sheet as a step deeper (AM34); where the line and the link do not both fit whole, the link drops
// under the line, at the left, and neither is cut. The desktop has no camera and no link.
// address, code: what is typed. codeError / addressError: the message on that field.
function LinkCodeForm({ address = LINKED_TV.address, code = LINKED_TV.code, addressError, codeError, focus = null, notes = [], scan = false }) {
  const tone = (error, id) => (error ? 'error' : focus === id ? 'focused' : undefined);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', minWidth: 0 }}>
      <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', justifyContent: 'space-between', columnGap: 'var(--spacing-sm)', rowGap: 'var(--spacing-2xs)' }}>
        <span style={LINK_MUTED}>Shown on the TV under the QR code</span>
        {scan && <BtnLink icon="qr_scan" label={SCAN_TITLE} />}
      </div>
      <LinkField label="Address" value={address} state={tone(addressError, 'address')} message={addressError} />
      <LinkField label="Code" value={code} state={tone(codeError, 'code')} message={codeError} />
      {notes.length > 0 && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-2xs)' }}>
          {notes.map((n) => <span key={n} style={LINK_MUTED}>{n}</span>)}
        </div>
      )}
    </div>
  );
}

const LINK_ERROR = {
  wrongCode: 'Wrong code, 2 tries left',
  expired: 'Code expired. Press New code on the TV',
  unreached: 'TV not reached',
};
const LINK_NOTES = {
  network: 'Same network on both devices',
};

// A link that did not open after the «Scan QR code» sheet read the code, in the camera's place (F20 children), laid
// out as the camera's denied state: the glyph 32 muted-fg, 12, what happened in title, 4, what to do in body
// muted-fg, centred and balanced, then 24 under them the F1 secondary «Scan again», which brings the camera back.
// expired: the TV's listener has closed (the time ran out, or three wrong codes); unreached: nothing answered at the
// address.
const LINK_FAILURE = {
  expired: { icon: 'timer_off', title: 'Code expired', lines: ['Press New code on the TV'] },
  unreached: { icon: 'lan', title: 'TV not reached', lines: [LINK_NOTES.network] },
};

const LINK_IN_CAMERA = { display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-lg)', padding: '0 var(--spacing-lg)', textAlign: 'center' };

function LinkFailure({ kind = 'expired' }) {
  const f = LINK_FAILURE[kind];
  return (
    <div style={LINK_IN_CAMERA}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-sm)' }}>
        <Icon name={f.icon} size={32} color="var(--muted-fg)" />
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-2xs)', maxWidth: 300 }}>
          <span style={LINK_STATE_TITLE}>{f.title}</span>
          {f.lines.map((l) => <span key={l} style={{ ...LINK_MUTED, textWrap: 'balance' }}>{l}</span>)}
        </div>
      </div>
      <BtnSecondary label="Scan again" icon="qr_scan" />
    </div>
  );
}

// The link opening after a scan, in the camera's place: the code read is a TV's, and the sheet connects to it at
// once — the scan is the person's action, there is nothing to confirm. The F1 loader, 12, «Connecting» in body
// strong-muted and 4 under it the host the code named, in code-s muted-fg: the TV has not named itself yet, so the
// address alone says where. Then the sheet hands over to Send to TV's choice (AM25) or Receive from TV's receiving
// (DM7); a failure stays in the camera's place (AM27, AM28).
function LinkConnecting({ tv = LINKED_TV }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-sm)' }}>
      <Loader />
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-2xs)' }}>
        <span style={{ ...T.body, color: 'var(--strong-muted)' }}>Connecting</span>
        <LinkPeerAddress tv={tv} />
      </div>
    </div>
  );
}

// The TV's address under its name, wherever the name is shown: the name is what the other device says of itself, and
// anybody can say «Mi TV Stick», so the address it was reached at always stands with it — after a scan as after a link
// from outside, one look. The host alone, no port: code-s muted-fg, 4 under the name, never cut — a value checked by
// eye wraps at its tokens (F2). A full IPv6 address, 39 characters of code-s, is about 281 and fits the sheet's 358.
const LINK_ADDRESS = { ...T.codeS, color: 'var(--muted-fg)', ...TOKEN_WRAP };

function LinkPeerAddress({ tv = LINKED_TV }) {
  return <span style={LINK_ADDRESS}>{breakAtTokens(tv.host)}</span>;
}

// The TV at the other end, once the link is open, at the top of what follows: «To <TV>» while a config is chosen to
// go, «From <TV>» over what came — body muted-fg, one line, an ellipsis for a long name — and 4 under it the address.
// Both ends say who they are linked with before anything goes; and what came is the TV's, not this device's.
// line: the whole first line, for the Russian specimen.
function LinkPeer({ direction = 'from', tv = LINKED_TV, line = `${direction === 'to' ? 'To' : 'From'} ${tvName(tv)}` }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-2xs)', minWidth: 0, flexShrink: 0 }}>
      <span style={{ ...LINK_MUTED, ...LINK_LINE }}>{line}</span>
      <LinkPeerAddress tv={tv} />
    </div>
  );
}

// What may go to the TV: one config, a subscription or a server of the user's own, as K16 choice rows under their
// overlines — the radio alone marks the one picked. A subscription's second line is its server count, a server's its
// K8 protocol; no flag, so the names of both sections stand on one edge. Nothing is picked when the list opens, so
// Send waits for a choice.
const LINK_SUBSCRIPTIONS = [
  { id: 'glitch', label: 'Example VPN', description: '30 servers' },
  { id: 'mug', label: 'Mug VPN', description: '12 servers' },
];
const LINK_OWN = [
  { id: 'router', label: 'Home router', description: <ProtocolLine transport="awg" /> },
  { id: 'office', label: 'Office Frankfurt', description: <ProtocolLine transport="vless" network="tcp" /> },
];

function LinkConfigChoice({ selected = null, tv = LINKED_TV }) {
  return (
    <Sections>
      <LinkPeer direction="to" tv={tv} />
      <Section title="Subscriptions">
        <ChoiceList options={LINK_SUBSCRIPTIONS} selected={selected} />
      </Section>
      <Section title="My own servers">
        <ChoiceList options={LINK_OWN} selected={selected} />
      </Section>
    </Sections>
  );
}

// The config already chosen, when Send to TV opens from its own options (B-0559: «Send to TV» in a server's of the
// user's own or a subscription's F18 options): at the top of the body, before the form and then before «To <TV>», the
// same text its choice row has — the name in row-title fg, 4 under it the subscription's server count in body-s
// muted-fg or the server's K8 protocol — with no radio, fill or ring, and no label: under the title «Send to TV» the
// name reads as what goes, as the item at the top of a phone's share sheet does. It stays in its place through the
// steps, so after Connect only what is under it changes: the form gives way to the TV.
const LINK_CHOSEN_NAME = { ...T.rowTitle, color: 'var(--fg)', ...LINK_LINE };
const LINK_CHOSEN_META = { ...T.bodyS, color: 'var(--muted-fg)', ...LINK_LINE };

function LinkChosenConfig({ config }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-2xs)', minWidth: 0, flexShrink: 0 }}>
      <span style={LINK_CHOSEN_NAME}>{config.label}</span>
      {typeof config.description === 'string' ? <span style={LINK_CHOSEN_META}>{config.description}</span> : config.description}
    </div>
  );
}

// The configs a frame opens Send to TV from: a subscription, and the server of the user's own SM23 holds.
const CHOSEN_SUBSCRIPTION = LINK_SUBSCRIPTIONS[0];
const CHOSEN_OWN = { id: 'new-york', label: 'Abred New York', description: <ProtocolLine transport="awg" /> };

// Sent: check_circle 32 in accent-green-fg, «Sent to <TV>» in title, what went and what the TV asks next in body
// muted-fg — the config waits at the TV's K7 step 2.2 until Add there (TV21; approved 2026-12-06, B-0648: a confirmation with no
// config text, TV152–TV154), so nothing is stored before it.
function LinkSent({ tv = LINKED_TV, what = 'Example VPN' }) {
  return (
    <div style={LINK_STATE}>
      <Icon name="check_circle" size={32} color="var(--accent-green-fg)" />
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-2xs)' }}>
        <span style={LINK_STATE_TITLE}>{`Sent to ${tvName(tv)}`}</span>
        <span style={LINK_MUTED}>{what}</span>
        <span style={LINK_MUTED}>Press Add on the TV</span>
      </div>
    </div>
  );
}

// Receiving: the link is open and the TV is sending — the F1 loader and the TV's name, centred, and 4 under the name
// its address, as in LinkPeer. It takes a moment; closing the container drops the link and keeps nothing.
function LinkReceiving({ tv = LINKED_TV, line = `Receiving from ${tvName(tv)}` }) {
  return (
    <div style={LINK_STATE}>
      <Loader />
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-2xs)', maxWidth: '100%' }}>
        <span style={{ ...T.body, color: 'var(--strong-muted)', ...LINK_LINE, maxWidth: '100%' }}>{line}</span>
        <LinkPeerAddress tv={tv} />
      </div>
    </div>
  );
}

// ── The containers ──

// The phone's sheet (F6, no ×) and the desktop's drawer (F12). Send to TV is a step of the add-config container, so
// ← returns to its step 1; Receive from TV opens from Settings › About in a container of its own.
function LinkContainer({ container, direction, back = direction === 'send', title = LINK_TITLE[direction], icon = direction === 'send' ? 'send' : 'devices', footer, children }) {
  const body = <div style={{ flex: '1 0 auto', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', minWidth: 0 }}>{children}</div>;
  if (container === 'sheet') {
    return (
      <Sheet title={title} icon={back ? undefined : icon} back={back} close={false} maxHeight={PHONE_SHEET_MAX} footer={footer}>
        {body}
      </Sheet>
    );
  }
  return (
    <RightDrawer title={title} back={back} footer={footer}>
      {body}
    </RightDrawer>
  );
}

const linkAction = (label, state = 'calm', icon) => <BtnSecondary label={label} icon={icon} state={state} block />;

// Send to TV, step by step. form — the two fields and Connect, disabled until both hold a value, loading while the
// link opens, with «Scan QR code» on the phone; choose — the TV and the configs, Send disabled until one is picked,
// loading while it goes; sent. A scan's connecting and failures are the «Scan QR code» sheet's (AM33, AM27, AM28).
// form: LinkCodeForm's props; connect / send: the button's state.
// chosen (B-0559): the config whose options opened Send to TV — it stands over the form and then over «To <TV>»
// (LinkChosenConfig), the list of configs is not shown and Send is enabled at once. back: false where the container
// opened at once, with nothing to go back to (the advanced table's ⋮); elsewhere ← returns to where it was opened from.
function SendToTv({ container = 'drawer', step = 'form', form = {}, selected = null, chosen = null, connect = 'calm', send = 'calm', what = chosen?.label, tv = LINKED_TV, back = true }) {
  const withChosen = (body) => (chosen ? <Sections><LinkChosenConfig config={chosen} />{body}</Sections> : body);
  const steps = {
    form: { body: withChosen(<LinkCodeForm scan={container === 'sheet'} {...form} />), footer: linkAction('Connect', connect) },
    choose: chosen
      ? { body: withChosen(<LinkPeer direction="to" tv={tv} />), footer: linkAction('Send', send, 'send') }
      : { body: <LinkConfigChoice selected={selected} tv={tv} />, footer: linkAction('Send', selected ? send : 'disabled', 'send') },
    sent: { body: <LinkSent what={what} tv={tv} />, footer: linkAction('Done', 'calm', 'check') },
  };
  const { body, footer } = steps[step];
  return (
    <LinkContainer container={container} direction="send" back={back} footer={footer}>
      {body}
    </LinkContainer>
  );
}

// Receive from TV. form (with «Scan QR code» on the phone), then receiving, then what came in its own container's look:
// report — K28's step 3, «Diagnostics report», its Save and Share (desktop Save primary, phone Share primary), and
// K28's «Discard the report?» on closing before either; logs, connections — K31's preview, titled by what came, with
// Copy and Share, where the TV's Hide app names already acted. Nothing is written to the device before Save, Copy or
// Share; closing drops it, and the TV still holds it to send again.
const RECEIVED_RUN = sampleRun({ count: 30, done: 30, failures: RUN_FAILURES });

function ReceiveFromTv({ container = 'drawer', step = 'form', form = {}, connect = 'calm', tv = LINKED_TV }) {
  const phone = container === 'sheet';
  if (step === 'report') {
    const checked = RECEIVED_RUN;
    const summary = (
      <>
        <LinkPeer tv={tv} />
        <DiagnosticsSummary answering={checked.filter((r) => r.state === 'done').length} checked={checked.length} failures={failureCounts(checked)} />
        <DiagnosticsList rows={checked} height={phone ? 'auto' : undefined} />
      </>
    );
    const footer = <DiagnosticsActions form={phone ? 'phone' : 'desktop'} />;
    if (phone) {
      return (
        <Sheet title="Diagnostics report" icon="support_agent" close={false} maxHeight={PHONE_SHEET_MAX} footer={footer}>
          {summary}
        </Sheet>
      );
    }
    return (
      <RightDrawer title="Diagnostics report" footer={footer}>
        <div style={{ flex: '1 1 0', minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>{summary}</div>
      </RightDrawer>
    );
  }
  if (step === 'logs') {
    return <RecordShare container={container} title="Logs" icon="clarify" head={<LinkPeer tv={tv} />} textFor={logsShareText(SHARE_LOGS.android)} />;
  }
  if (step === 'connections') {
    return <RecordShare container={container} title="Routes" icon="category_search" head={<LinkPeer tv={tv} />} textFor={connectionsShareText(SHARE_CONNECTIONS.windows)} hideApps />;
  }
  const steps = {
    form: { body: <LinkCodeForm scan={phone} {...form} />, footer: linkAction('Connect', connect) },
    receiving: { body: <LinkReceiving tv={tv} /> },
  };
  const { body, footer } = steps[step];
  return (
    <LinkContainer container={container} direction="receive" footer={footer}>
      {body}
    </LinkContainer>
  );
}

// A TV that names itself in Russian, 25 characters, and one whose name runs past the line and whose address is IPv6.
const LINK_RU_TV = { name: 'Телевизор Sony в гостиной', host: '192.168.1.24' };
const LINK_LONG_TV = { name: 'Living room Sony Bravia XR 65 by the window', host: 'fd12:3456:789a:1::24' };

// The specimens stand on the containers' surface, as in the sheet and the drawer.
const linkSheetStage = (child) => <Stage width={PHONE_COLUMN + 32} padding={16} style={SET_SURFACE}>{child}</Stage>;
const linkDrawerStage = (child) => <Stage platform="desktop" width={SET_DRAWER_BODY + 32} padding={16} style={SET_SURFACE}>{child}</Stage>;

XP.specs.K38 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="телефон · адрес и код, в конце строки источника ссылка «Scan QR code»">{linkSheetStage(<LinkCodeForm scan address="" code="" focus="address" />)}</Specimen>
      <Specimen caption="desktop · адрес и код, как их подписывает ТВ">{linkDrawerStage(<LinkCodeForm />)}</Specimen>
      <Specimen caption="неверный код — ошибка на поле Code, сколько попыток осталось">{linkDrawerStage(<LinkCodeForm code="K7Q-M2B" codeError={LINK_ERROR.wrongCode} />)}</Specimen>
      <Specimen caption="код истёк — на поле Code">{linkDrawerStage(<LinkCodeForm codeError={LINK_ERROR.expired} />)}</Specimen>
      <Specimen caption="ТВ не ответил — на поле Address, под полями что проверить">{linkDrawerStage(<LinkCodeForm addressError={LINK_ERROR.unreached} notes={[LINK_NOTES.network]} />)}</Specimen>
      <Specimen caption="шторка «Scan QR code» прочла код ТВ · связь открывается на месте камеры">{linkSheetStage(<QrScanner><LinkConnecting /></QrScanner>)}</Specimen>
      <Specimen caption="после скана · код истёк — на месте камеры, «Scan again»">{linkSheetStage(<QrScanner><LinkFailure kind="expired" /></QrScanner>)}</Specimen>
      <Specimen caption="после скана · ТВ не ответил">{linkSheetStage(<QrScanner><LinkFailure kind="unreached" /></QrScanner>)}</Specimen>
      <Specimen caption="связь открыта · что отправить">{linkSheetStage(<LinkConfigChoice selected="glitch" />)}</Specimen>
      <Specimen caption="из опций конфига · он выбран, над формой (B-0559)">{linkSheetStage(<Sections><LinkChosenConfig config={CHOSEN_SUBSCRIPTION} /><LinkCodeForm scan address="" code="" /></Sections>)}</Specimen>
      <Specimen caption="из опций конфига · связь открыта, списка нет">{linkSheetStage(<Sections><LinkChosenConfig config={CHOSEN_OWN} /><LinkPeer direction="to" /></Sections>)}</Specimen>
      <Specimen caption="отправлено">{linkSheetStage(<LinkSent />)}</Specimen>
      <Specimen caption="приём">{linkSheetStage(<LinkReceiving />)}</Specimen>
      <Specimen caption="RU · имя ТВ в 25 знаков и адрес — в колонке шторки 358">
        {linkSheetStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <LinkPeer tv={LINK_RU_TV} line={`Кому: ${LINK_RU_TV.name}`} />
            <LinkPeer tv={LINK_RU_TV} line={`От: ${LINK_RU_TV.name}`} />
            <LinkReceiving tv={LINK_RU_TV} line={`Получение с ${LINK_RU_TV.name}`} />
          </div>,
        )}
      </Specimen>
      <Specimen caption="ТВ без имени — «TV» на месте имени, адрес под ним один раз">
        {linkSheetStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <LinkPeer direction="to" tv={NAMELESS_TV} />
            <LinkPeer tv={NAMELESS_TV} />
            <LinkReceiving tv={NAMELESS_TV} />
          </div>,
        )}
      </Specimen>
      <Specimen caption="длинное имя — многоточие; адрес IPv6 — целиком">
        {linkSheetStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <LinkPeer direction="to" tv={LINK_LONG_TV} />
            <LinkReceiving tv={LINK_LONG_TV} />
          </div>,
        )}
      </Specimen>
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K38-device-link.rules.md')} />
  </Spec>
);

Object.assign(window, {
  LinkCodeForm,
  LINK_ERROR,
  LINK_NOTES,
  LinkFailure,
  LinkConnecting,
  LinkPeerAddress,
  LinkPeer,
  LinkConfigChoice,
  LinkChosenConfig,
  CHOSEN_SUBSCRIPTION,
  CHOSEN_OWN,
  LinkSent,
  LinkReceiving,
  SendToTv,
  ReceiveFromTv,
});
