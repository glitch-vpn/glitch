// Area: settings | K15 · Connection: the HWID (#1179) — the switch that shares it, the number with its copy and change, the two
// dialogs, on the desktop, the phone and the TV. Its rules: K15-connection.rules.md, «HWID».

const HWID_SHARE = { icon: 'person_alert', label: 'Share HWID with providers', description: HWID_DESCRIPTION };

// `old` is a number made before the app wrote it without dashes: 36 characters.
const HWID_SAMPLE = {
  current: '7f3a9c1e5b2d48609ae4c7f1038bd652',
  next: 'c40e8b7d19f2463ab58d6e0a7c93f1b4',
  old: '7f3a9c1e-5b2d-4860-9ae4-c7f1038bd652',
};

const HwidNumber = ({ value, muted = false }) => <span style={{ ...T.codeS, color: muted ? 'var(--muted-fg)' : 'var(--fg)', ...TOKEN_WRAP, minWidth: 0 }}>{breakAtTokens(value)}</span>;

// Change, then copy, as the proxy's password has them (ProxySettings). `done`: 'copied' or 'changed', the button that
// confirms itself for a second (F1 «copied»); `reset` and `copy`: a button's state.
function HwidActions({ done = null, reset = 'calm', copy = 'calm' }) {
  return (
    <>
      <IconBtn icon="reset" state={reset} copied={done === 'changed'} />
      <IconBtn icon="copy" state={copy} copied={done === 'copied'} />
    </>
  );
}

// How far the number's line is set in: level with the row's text (the icon 16 and the gap 12) where the number, the gap and the two
// buttons fit beside that inset on one line, else 0, from the icon's edge. A character of code-s is 7.2 wide; two icon-btns and
// the 8 between them are 72 on the phone and 64 on the desktop.
const TEXT_INSET = 16 + 12;
const numberInset = (value, density) => {
  const needed = TEXT_INSET + value.length * 7.2 + 12 + (density === 'desktop' ? 64 : 72);
  return `clamp(0px, calc((100% - ${needed}px) * 999), ${TEXT_INSET}px)`;
};

// The HWID in the connection's block, as a list: SettingsGroup divides the rows it gets. One tall F19 row: the switch on its
// line, 12 under it the number with its buttons. The number stays while the switch is off, in muted-fg. `words`: the row's in
// another language; `toggle`: the toggle's state.
function hwidRows({ density, words, shared = true, value = HWID_SAMPLE.current, toggle, ...actions } = {}) {
  return [
    <SettingsGroupRow key="hwid" density={density} {...HWID_SHARE} {...words} control={<Toggle on={shared} state={toggle} />}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, paddingLeft: numberInset(value, density) }}>
        <span style={{ flex: 1, minWidth: 0, display: 'flex' }}><HwidNumber value={value} muted={!shared} /></span>
        <div style={{ display: 'flex', gap: 8, flexShrink: 0 }}><HwidActions {...actions} /></div>
      </div>
    </SettingsGroupRow>,
  ];
}

// The TV's rows: the switch, and «Change HWID» with the number in force as its second line; OK asks. There is no copy:
// a TV has nothing to paste it into, the number is read off the screen.
function TvHwidRows({ focus = null, shared = true, value = HWID_SAMPLE.current }) {
  return (
    <>
      <TvListRow on={focus === 'hwid'}>
        <SettingsGroupRow density="desktop" {...HWID_SHARE} control={<Toggle on={shared} />} />
      </TvListRow>
      <TvListRow on={focus === 'hwidChange'}>
        <SettingsGroupRow density="desktop" icon="reset" label="Change HWID" value={<HwidNumber value={value} muted />} />
      </TvListRow>
    </>
  );
}

// A new number cannot be taken back and may leave a subscription without servers: F13's destructive. Switching off is the
// neutral one: it switches back with the same number.
const HWID_CHANGE = {
  icon: 'reset',
  title: 'Change HWID?',
  body: 'Providers will count one more device; at the device limit, remove the old one from your account to keep getting servers.',
  verb: 'Change',
};
const HWID_OFF = {
  icon: 'person_alert',
  title: 'Turn off HWID sharing?',
  body: 'Providers with a device limit will send a notice instead of servers.',
  verb: 'Turn off',
};
const HwidChangeDialog = (props) => <Dialog {...HWID_CHANGE} {...props} />;
const HwidOffDialog = (props) => <Dialog tone="neutral" {...HWID_OFF} {...props} />;

// The states HWID_STATES names, one under another.
const HWID_STATES = 'at rest / the pointer on copy / the keyboard on change / copied / changed / not shared / 36 characters';
const HwidStates = ({ density }) => (
  <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
    {[{}, { copy: 'hover' }, { reset: 'focus' }, { done: 'copied' }, { done: 'changed', value: HWID_SAMPLE.next }, { shared: false }, { value: HWID_SAMPLE.old }].map((props, i) => (
      <SettingsGroup key={i}>{hwidRows({ density, ...props })}</SettingsGroup>
    ))}
  </div>
);

function HwidSpecimens() {
  return (
    <>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption={`HWID · desktop — ${HWID_STATES}`}>
          <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}><HwidStates density="desktop" /></Stage>
        </Specimen>
        <Specimen caption="HWID · phone of 390 — the number from the icon's edge">
          <Stage width={PHONE_COLUMN + 32} padding={16}><HwidStates /></Stage>
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="HWID · a phone of 412 — level with the text; 36 characters still from the icon's edge">
          <Stage width={412} padding={16}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              {[HWID_SAMPLE.current, HWID_SAMPLE.old].map((value) => <SettingsGroup key={value}>{hwidRows({ value })}</SettingsGroup>)}
            </div>
          </Stage>
        </Specimen>
        <Specimen caption="HWID · a phone of 320, the longest label (es)">
          <Stage width={320} padding={16}>
            <SettingsGroup>
              {hwidRows({ value: HWID_SAMPLE.old, words: { label: 'Compartir HWID con proveedores', description: 'Para el límite de dispositivos' } })}
            </SettingsGroup>
          </Stage>
        </Specimen>
        <Specimen caption="HWID · the dialogs, F13: changing it / switching off">
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            {[HwidChangeDialog, HwidOffDialog].map((Ask, i) => (
              <Stage key={i} width={390} padding={0} style={{ position: 'relative', height: 300, overflow: 'hidden' }}><Ask /></Stage>
            ))}
          </div>
        </Specimen>
      </div>
    </>
  );
}

Object.assign(window, { HWID_SHARE, HWID_SAMPLE, hwidRows, TvHwidRows, HwidChangeDialog, HwidOffDialog, HwidSpecimens });
