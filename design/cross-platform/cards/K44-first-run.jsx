// Area: onboarding | K44 · The first run: at most three steps, each skippable, shown once — Add servers (a link, a QR code,
// or on the TV the code another device sends to, K34), Home style as K43's pictures, and Settings mode (Standard or
// Advanced, K43's switch) — on the phone, the tablet, the desktop and the TV. Its rules: K44-first-run.rules.md.

// ── The steps ──

// Which steps a platform takes. The TV has one Home (the shelf) and no Advanced settings (K43), so only Add servers is
// left there. A launch through a provider's import link leaves Add servers out: the import is already under way.
const FIRST_RUN_STEPS = ['add', 'look', 'mode'];
const firstRunSteps = (platform, { imported = false } = {}) =>
  (platform === 'tv' ? ['add'] : FIRST_RUN_STEPS).filter((step) => !(imported && step === 'add'));

// The words, drafts until the copywriter.
const FIRST_RUN_COPY = {
  add: { title: 'Add servers', line: "Use your provider's subscription link or your own config." },
  look: { title: 'Home style', line: 'Change it any time in Settings.' },
  mode: { title: 'Settings mode', line: 'Change it any time in Settings.' },
};

// What a newcomer cannot read off the picture alone, one line under each Home's name.
const HOME_STYLE_CAPTIONS = { button: 'Large Connect button', list: 'Servers on Home', table: 'Servers in a table' };

// Standard or Advanced, as the two choices of K43's Advanced settings switch.
const SETTINGS_MODES = [
  { id: 'standard', label: 'Standard', description: 'Connect and choose servers' },
  { id: 'advanced', label: 'Advanced', description: ADVANCED_SETTINGS.description },
];

// A step's head, centred over the column: the title in display, under it one line in body muted-fg.
function FirstRunHead({ step }) {
  const { title, line } = FIRST_RUN_COPY[step];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8, textAlign: 'center' }}>
      <span style={{ ...T.display, color: 'var(--fg)' }}>{title}</span>
      <span style={{ ...T.body, color: 'var(--muted-fg)', maxWidth: 320, textWrap: 'balance' }}>{line}</span>
    </div>
  );
}

// Add servers: the ways in as F19 rows that open K7 — Paste link or config (step 1 with the clipboard read), and on a
// device with a camera Scan QR code (the F20 sheet, which reads a provider's code and another device's Share, K29).
// What was added stands above them in a block of its own, with the green check of a done thing; the ways stay, for a
// second provider.
const ADDED_SAMPLE = { name: 'Example VPN', servers: '19 servers' };

function AddServersBody({ camera = true, added = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {added && (
        <SettingsGroup>
          <SettingsGroupRow icon="vpn_lock" label={added.name} value={added.servers} description={added.waiting?.body} control={added.waiting ? <BtnSecondary label="Update" icon="reset" /> : <Icon name="check" size={16} color="var(--accent-green-fg)" />} />
        </SettingsGroup>
      )}
      <SettingsGroup>
        <SettingsGroupRow icon="content_paste" label="Paste link or config" trail="link" />
        {camera && <SettingsGroupRow icon="qr_scan" label="Scan QR code" description="From a provider or another device" trail="link" />}
      </SettingsGroup>
    </div>
  );
}

// Home style: K43's thumbnails drawn larger in the picker's large tiles, which share the column; Button is chosen
// until another is picked.
function HomeLookBody({ platform = 'phone', selected = 'button', hover = null, scale = 2 }) {
  return (
    <div role="radiogroup" style={{ display: 'flex', gap: 12, minWidth: 0 }}>
      {HOME_STYLES.filter((style) => platform === 'desktop' || !style.desktopOnly).map((style) => (
        <PickerTile key={style.id} grow label={style.label} caption={HOME_STYLE_CAPTIONS[style.id]} selected={style.id === selected} hover={style.id === hover}>
          <HomeStyleThumb style={style.id} platform={platform} scale={scale} />
        </PickerTile>
      ))}
    </div>
  );
}

// Settings mode: the two choices in one F19 block with their radios, Standard chosen.
function SettingsModeBody({ selected = 'standard' }) {
  return <ChoiceList grouped options={SETTINGS_MODES} selected={selected} />;
}

// The visual over the first step: the mascot at rest and not pressable, as on the empty Home (K3) it leads to.
function FirstRunMascot({ width = 168 }) {
  return (
    <div style={{ display: 'flex', justifyContent: 'center' }}>
      <ConnectBtn width={width} dimmed />
    </div>
  );
}

// The mark over a step that has no picture of its own: the step's glyph at 32 on a 56 plate of accent-bg-blue, the
// idle blue of Connect. Settings mode takes K43's tune; the VPN disclosure takes vpn_lock (K45).
function FirstRunMark({ icon }) {
  return (
    <div style={{ display: 'flex', justifyContent: 'center' }}>
      <span style={{ width: 56, height: 56, borderRadius: 12, background: 'var(--accent-bg-blue)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name={icon} size={32} color="var(--accent-blue-fg)" />
      </span>
    </div>
  );
}

// One step's content: the visual (the mascot on Add servers, the mark on Settings mode), the head, the body.
function FirstRunStep({ step, platform = 'phone', added = null, look = 'button', lookHover = null, mode = 'standard', mascot = 168, thumbScale }) {
  const body = {
    add: <AddServersBody camera={platform !== 'desktop'} added={added} />,
    look: <HomeLookBody platform={platform} selected={look} hover={lookHover} scale={thumbScale} />,
    mode: <SettingsModeBody selected={mode} />,
  }[step];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      {step === 'add' && mascot > 0 && <FirstRunMascot width={mascot} />}
      {step === 'mode' && <FirstRunMark icon={ADVANCED_SETTINGS.icon} />}
      <FirstRunHead step={step} />
      {body}
    </div>
  );
}

// The step's action. Add servers offers Skip until something is added, then Next; the other steps hold their default
// chosen, so Next keeps it and nothing else is needed to skip them; the last step's action is Done.
function firstRunAction(steps, index, added) {
  const step = steps[index];
  if (step === 'add' && !added) return { label: 'Skip', primary: false };
  return { label: index === steps.length - 1 ? 'Done' : 'Next', primary: true };
}

function FirstRunActionBtn({ steps, index, added, block = true }) {
  const action = firstRunAction(steps, index, added);
  return action.primary ? <BtnPrimary label={action.label} block={block} /> : <BtnSecondary label={action.label} block={block} />;
}

// ── The phone ──

// A page of its own, no top bar: the status bar on the page's bg; a 56 row with ← (from the second step) and the K16
// step indicator between two 32 slots; the step centred in the column; the action pinned at the bottom, 24 over the
// screen's edge.
function PhoneFirstRun({ step = 'add', imported = false, added = null, look, mode, width = 390 }) {
  const steps = firstRunSteps('phone', { imported });
  const index = steps.indexOf(step);
  return (
    <div style={FILL}>
      <IosStatusBar plate="var(--bg)" />
      <div style={{ height: 56, flexShrink: 0, boxSizing: 'border-box', padding: '0 16px', display: 'flex', alignItems: 'center', gap: 12 }}>
        <div style={{ width: 32, flexShrink: 0 }}>{index > 0 && <IconBtn icon="arrow_back_ios" />}</div>
        <div style={{ flex: 1, minWidth: 0 }}><StepSegments step={index + 1} steps={steps.length} /></div>
        <div style={{ width: 32, flexShrink: 0 }} />
      </div>
      <div style={{ flex: 1, minHeight: 0, boxSizing: 'border-box', padding: '0 16px', display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
        <FirstRunStep step={step} platform="phone" added={added} look={look} mode={mode} mascot={width < 390 ? 0 : 168} />
      </div>
      <div style={{ flexShrink: 0, padding: '16px 16px 24px', display: 'flex', flexDirection: 'column' }}>
        <FirstRunActionBtn steps={steps} index={index} added={added} />
      </div>
    </div>
  );
}

// ── The desktop ──

// In the window, under its header and without the rail: the app is not set up yet, so there is nowhere to go. A 560
// column centred in the body: the step indicator at its top, the step, the actions at its foot — Back at the left
// from the second step, the step's action at the right.
const DESKTOP_FIRST_RUN_COLUMN = 560;

function DesktopFirstRun({ step = 'add', added = null, look, lookHover, mode }) {
  const steps = firstRunSteps('desktop');
  const index = steps.indexOf(step);
  return (
    <div style={FILL}>
      <WinHeader rail={false} />
      <div style={{ flex: 1, minHeight: 0, display: 'flex', justifyContent: 'center', alignItems: 'center', padding: '24px' }}>
        <div style={{ width: DESKTOP_FIRST_RUN_COLUMN, display: 'flex', flexDirection: 'column', gap: 32 }}>
          <StepSegments step={index + 1} steps={steps.length} />
          <FirstRunStep step={step} platform="desktop" added={added} look={look} lookHover={lookHover} mode={mode} mascot={151.9} thumbScale={1.75} />
          <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
            {index > 0 && <BtnSecondary label="Back" icon="arrow_back" />}
            <span style={{ flex: 1 }} />
            <FirstRunActionBtn steps={steps} index={index} added={added} block={false} />
          </div>
        </div>
      </div>
    </div>
  );
}

// ── The tablet ──

// The phone's page in a 480 column centred on the screen, at a finger's density: ← and the indicator over the step,
// the action under it, the whole centred in the height.
const TABLET_FIRST_RUN_COLUMN = 480;

function TabletFirstRun({ step = 'add', added = null, look, mode }) {
  const steps = firstRunSteps('tablet');
  const index = steps.indexOf(step);
  return (
    <TabletStage>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', justifyContent: 'center', alignItems: 'center' }}>
        <div style={{ width: TABLET_FIRST_RUN_COLUMN, display: 'flex', flexDirection: 'column', gap: 32 }}>
          <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 12 }}>
            <div style={{ width: 32, flexShrink: 0 }}>{index > 0 && <IconBtn icon="arrow_back_ios" />}</div>
            <div style={{ flex: 1, minWidth: 0 }}><StepSegments step={index + 1} steps={steps.length} /></div>
            <div style={{ width: 32, flexShrink: 0 }} />
          </div>
          <FirstRunStep step={step} platform="phone" added={added} look={look} mode={mode} />
          <FirstRunActionBtn steps={steps} index={index} added={added} />
        </div>
      </div>
    </TabletStage>
  );
}

// ── The TV ──

// One step, so no indicator. The screen is the link screen (K34, TV19) with the band of a first screen: the logo where
// the way up stands, the title, and Skip at the band's end. At the left the typing device's step and «Other ways»,
// which opens Add configuration's ways (TV18); at the right the code, already listening. The focus opens on Other
// ways: someone with the phone in hand scans and needs no key at all.
// `subscriptions` are the ones in with no servers, a block over the step (TV180): kept after a failed first fetch, or
// come empty. Each reads «0 servers» and carries Update, the first of which holds the focus. The first server ends the
// first run, so none with servers is ever drawn here.
const TV_FIRST_RUN_LINES = ['In Glitch on the other device, choose Send to TV and enter the address and code', 'Same network on both devices'];

// waiting: why it has none, as proposed (NO_SERVERS): the title in the count's place and what helps under it.
function TvFirstRunSubscriptions({ subscriptions, focus, waiting }) {
  return (
    <SettingsGroup>
      {subscriptions.map((name) => (
        <SettingsGroupRow
          key={name}
          density="desktop"
          icon="vpn_lock"
          label={name}
          value={waiting ? waiting.title : '0 servers'}
          description={waiting?.body}
          control={<BtnSecondary label="Update" icon="reset" state={focus === 'update' ? 'focus' : 'calm'} />}
        />
      ))}
    </SettingsGroup>
  );
}

function TvFirstRun({ focus = 'ways', subscriptions = [], waiting }) {
  return (
    <TvStage>
      <div style={{ height: '100%', display: 'flex', flexDirection: 'column', gap: TV_BAND_GAP }}>
        <div style={{ height: TV_BAND, display: 'flex', alignItems: 'center', gap: TV_GUTTER, flexShrink: 0 }}>
          <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', alignItems: 'center' }}>
            <LogoText />
          </div>
          <span style={{ ...T.display, flex: 1, minWidth: 0 }}>{FIRST_RUN_COPY.add.title}</span>
          <BtnSecondary label="Skip" state={focus === 'skip' ? 'focus' : 'calm'} />
        </div>
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: TV_GUTTER, padding: FOCUS_ROOM, margin: -FOCUS_ROOM }}>
          <TvLinkText lines={TV_FIRST_RUN_LINES} what={subscriptions.length > 0 && <TvFirstRunSubscriptions subscriptions={subscriptions} focus={focus} waiting={waiting} />}>
            <div><BtnSecondary label="Other ways" icon="add" state={focus === 'ways' ? 'focus' : 'calm'} /></div>
          </TvLinkText>
          <TvLinkCode />
        </div>
      </div>
    </TvStage>
  );
}

// ── K44: the specimens ──

const firstRunStage = (node, width = 390, platform) => (
  <Stage width={width} padding={16} platform={platform}>
    {node}
  </Stage>
);

XP.specs.K44 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Three steps, each can be skipped; phone and tablet — step body in a 358 column, desktop — 560</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="Add servers · nothing added — action Skip">{firstRunStage(<FirstRunStep step="add" mascot={0} />)}</Specimen>
      <Specimen caption="Add servers · Example VPN added — action Next">{firstRunStage(<FirstRunStep step="add" mascot={0} added={ADDED_SAMPLE} />)}</Specimen>
      <Specimen caption="Home style · K43 thumbs ×2, Button picked">{firstRunStage(<FirstRunStep step="look" />)}</Specimen>
      <Specimen caption="Settings mode · Standard picked">{firstRunStage(<FirstRunStep step="mode" />)}</Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="desktop · Home style — three main, thumbs ×1.75, cursor on List">
        {firstRunStage(<FirstRunStep step="look" platform="desktop" lookHover="list" thumbScale={1.75} />, DESKTOP_FIRST_RUN_COLUMN + 32, 'desktop')}
      </Specimen>
      <Specimen caption="desktop · Add servers — no camera, one row">
        {firstRunStage(<FirstRunStep step="add" platform="desktop" mascot={0} />, DESKTOP_FIRST_RUN_COLUMN + 32, 'desktop')}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K44-first-run.rules.md')} />
  </Spec>
);

Object.assign(window, {
  FIRST_RUN_STEPS,
  firstRunSteps,
  FIRST_RUN_COPY,
  HOME_STYLE_CAPTIONS,
  SETTINGS_MODES,
  ADDED_SAMPLE,
  FirstRunHead,
  FirstRunMark,
  AddServersBody,
  HomeLookBody,
  SettingsModeBody,
  FirstRunStep,
  FirstRunActionBtn,
  PhoneFirstRun,
  DesktopFirstRun,
  TabletFirstRun,
  TvFirstRun,
  DESKTOP_FIRST_RUN_COLUMN,
  TABLET_FIRST_RUN_COLUMN,
});
