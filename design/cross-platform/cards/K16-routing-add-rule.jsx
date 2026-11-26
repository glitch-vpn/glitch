// Area: settings | K16 · Routing, the «Add rule» wizard: its steps (type, text, country, app), its footer, the drawer on the
// desktop and the sheet on the phone, and the toasts after an edit.

// ── The «Add rule» wizard: the F12 drawer on desktop, the F6 sheet on the phone ──

const WIZARD_TYPES = [
  { id: 'site', label: 'Site' },
  { id: 'app', label: 'App' },
  { id: 'country', label: 'Country' },
  { id: 'ip', label: 'IP address' },
];

// The step indicator: one 4 segment per step, gap 8, sharing the width; the steps reached in accent-green,
// the rest surface3.
function StepSegments({ step = 1, steps = 2 }) {
  return (
    <div aria-label={`Step ${step} of ${steps}`} style={{ display: 'flex', gap: 8, flexShrink: 0 }}>
      {Array.from({ length: steps }, (_, i) => (
        <span key={i} style={{ flex: '1 1 0', height: 4, borderRadius: 999, background: i < step ? 'var(--accent-green)' : 'var(--surface3)' }} />
      ))}
    </div>
  );
}

// Step 1: the four kinds as choice rows with their marks; a tap goes to step 2.
function WizardTypeStep() {
  return <ChoiceList options={WIZARD_TYPES.map((t) => ({ ...t, lead: <Icon name={ENTRY_KIND[t.id].icon} size={16} color="var(--fg)" /> }))} selected={null} />;
}

// Site and IP address: the label over the F2 app-input; validation speaks in its message line.
const TEXT_STEP = {
  site: { label: 'Domain', placeholder: 'example.com' },
  ip: { label: 'IP address or range', placeholder: '192.168.0.0/16' },
};

function WizardTextStep({ type = 'site', value = '', state = 'default', message = '' }) {
  const { label, placeholder } = TEXT_STEP[type];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <span style={SET_LABEL}>{label}</span>
      <Field type="app-input" state={state} value={value} placeholder={placeholder} message={message} />
    </div>
  );
}

// Country: the F2 search over the countries as choice rows, each with its mark; one is picked.
function WizardCountryStep({ picked = null, countries = COUNTRIES }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <Field type="search" placeholder="Search" />
      <ChoiceList options={countries.map((c) => ({ id: c.name, label: c.name, lead: <CountryMark flag={c.flag} code={c.code} /> }))} selected={picked} />
    </div>
  );
}

const APP_BLOCK_NOTE = "Apps can't be blocked";

// The action and the button, pinned under step 2. The segmented row offers the main list's action (its
// default) and Block; an app cannot be blocked (VpnService), so for App Block is disabled and says so in
// the line under it. «Add» stays disabled until there is a valid value; with apps it counts them.
function WizardFooter({ mode = 'proxy', type = 'site', action = 'list', count = 0, valid = true }) {
  const app = type === 'app';
  const options = [
    { id: 'list', label: LIST_TITLE[mode] },
    { id: 'block', label: 'Block', disabled: app },
  ];
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
        <Segmented options={options} selected={action} fill itemWidth={0} />
        {app && <span style={{ ...SET_DESCRIPTION, height: 16 }}>{APP_BLOCK_NOTE}</span>}
      </div>
      <BtnSecondary label={app && count > 0 ? `Add ${count}` : 'Add'} icon="add" state={valid ? 'calm' : 'disabled'} block />
    </div>
  );
}

const WIZARD_SHEET_MAX = 675;

// The wizard in its container. step: type | site | app | country | ip. On step 2 ← goes back; the phone's
// sheet has no ×. `value` and `state` fill a text step, `picked` the country list, `apps` the picker.
function AddRuleWizard({ container = 'drawer', step = 'type', mode = 'proxy', value, state, picked, apps, action = 'list' }) {
  const second = step !== 'type';
  const platform = container === 'drawer' ? 'windows' : 'android';
  const count = (apps || []).filter((a) => a.checked).length;
  const valid = step === 'app' ? count > 0 : step === 'country' ? Boolean(picked) : state === 'filled';
  let content = <WizardTypeStep />;
  if (step === 'site' || step === 'ip') content = <WizardTextStep type={step} value={value} state={state} />;
  if (step === 'country') content = <WizardCountryStep picked={picked} />;
  if (step === 'app') content = <SplitTunnelingBody platform={platform} ruleType={null} apps={apps} />;
  const footer = second ? <WizardFooter mode={mode} type={step} action={action} count={count} valid={valid} /> : null;
  if (container === 'sheet') {
    return (
      <Sheet title="Add rule" back={second} close={false} maxHeight={WIZARD_SHEET_MAX} footer={footer}>
        <StepSegments step={second ? 2 : 1} />
        {content}
      </Sheet>
    );
  }
  return (
    <RightDrawer title="Add rule" back={second} footer={footer}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <StepSegments step={second ? 2 : 1} />
        {content}
      </div>
    </RightDrawer>
  );
}

// While connected, every change raises the warning; disconnected, nothing is shown. A removed rule is a
// success with Undo, and so is a row a phone list's Edit mode removes (a check address, a DNS record):
// `title` names what went. Both carry an action, so both hide after 5s.
const ReconnectToast = ({ remote = false }) => <Toast tone="warning" title="Applies on next connection" action="Reconnect" remote={remote} />;
const UndoToast = ({ title = 'Rule removed', width }) => <Toast tone="success" title={title} action="Undo" progress={30} width={width} />;

Object.assign(window, {
  StepSegments,
  WizardTypeStep,
  WizardTextStep,
  WizardCountryStep,
  WizardFooter,
  AddRuleWizard,
  ReconnectToast,
  UndoToast,
});
