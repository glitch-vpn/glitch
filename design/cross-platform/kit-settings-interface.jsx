// Cross-platform app — K14, interface: the segmented control, mode and engine, the selects, language,
// theme, scale, Mimic to app and the balancer strategies.

// ── K14: interface ──

// The segmented control: one row of segments in a 1 px surface3 ring, radius 8, 32 tall on the phone and
// 28 on the desktop (--segment) — or, on a filled container (an F19 group, `plate`), a surface2 plate and
// no ring, since a container takes one cue; each segment
// padding 0 12 and at least `itemWidth`, its label one line in label-s, or label where the row is 40
// tall. `code` sets config identifiers (Domain Strategy's values) in code-s. The selected segment is the
// picked green — accent-bg-green with its label in accent-green — for every choice that is not an
// outbound (mode, engine, domain strategy); the rest are strong-muted on the container, surface2 under
// the pointer. A segment the build cannot offer is disabled at 0.4. options: [{ id, label, icon, disabled }].
// `tabs` is the desktop's tab strip (K13, the Info page's too): the same row with the segments sized as a
// tab — 32 tall (--tab), padding 0 12 hugging the label, the label in label with the option's `icon` 16
// before it, gap 8; the icon takes the label's colour. `iconsOnly` is the strip when its labels do not fit
// whole: the tabs keep their icons alone, 32 square with the label as `title` and aria-label.
// `hover` names a segment under the pointer; `fill` stretches the row and shares it equally. A numeric
// `height` of 40 matches the segmented row to the 40 buttons of a toolbar, in label; `var(--control)` to
// the 32 controls of a desktop toolbar.
function Segmented({ options, selected, itemWidth = 88, hover = null, fill = false, plate = false, disabled = false, height = 'var(--segment)', code = false, tabs = false, iconsOnly = false, style }) {
  const text = code ? T.codeS : tabs || (typeof height === 'number' && height >= 40) ? T.label : T.labelS;
  return (
    <div
      role={tabs ? 'tablist' : 'radiogroup'}
      data-ctl="segmented"
      style={{
        display: fill ? 'flex' : 'inline-flex',
        width: fill ? '100%' : undefined,
        alignSelf: fill ? 'stretch' : 'flex-start',
        boxSizing: 'border-box',
        borderRadius: 8,
        background: plate ? 'var(--surface2)' : undefined,
        boxShadow: plate ? 'none' : ring('var(--surface3)'),
        overflow: 'hidden',
        flexShrink: 0,
        maxWidth: '100%',
        opacity: disabled ? 0.4 : 1,
        ...style,
      }}
    >
      {options.map((option) => {
        const on = option.id === selected;
        return (
          <div
            key={option.id}
            role={tabs ? 'tab' : 'radio'}
            aria-checked={tabs ? undefined : on}
            aria-selected={tabs ? on : undefined}
            aria-disabled={option.disabled || undefined}
            title={option.disabled ? 'Not in this build' : tabs && iconsOnly ? option.label : undefined}
            aria-label={tabs && iconsOnly ? option.label : undefined}
            style={{
              height: tabs ? 'var(--tab)' : height,
              boxSizing: 'border-box',
              padding: tabs && iconsOnly ? 0 : '0 12px',
              width: tabs && iconsOnly ? 'var(--tab)' : undefined,
              gap: 8,
              minWidth: tabs ? 0 : itemWidth,
              flex: fill ? '1 1 0' : '0 0 auto',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              background: on ? PICKED.fill : option.id === hover ? (plate ? 'var(--surface3)' : 'var(--surface2)') : 'transparent',
              color: on ? PICKED.text : 'var(--strong-muted)',
              opacity: option.disabled ? 0.4 : 1,
            }}
          >
            {tabs && option.icon && <Icon name={option.icon} size={16} color={on ? PICKED.text : 'var(--strong-muted)'} />}
            {!(tabs && iconsOnly) && <span style={{ ...text, ...ONE_LINE }}>{option.label}</span>}
          </div>
        );
      })}
    </div>
  );
}

// The two modes and what each offers, one line each, the same on the phone and the desktop: on the desktop
// Mode also switches the home and the Connection tab, on the phone it sets Routing's depth and CONNECTION's
// rows (B-0368, B-0370).
const MODES = [
  { id: 'standard', label: 'Standard', description: 'Essential settings and simple route setup' },
  { id: 'advanced', label: 'Advanced', description: 'Full control over routing, DNS and connection' },
];
const modeLabel = (id) => MODES.find((mode) => mode.id === id).label;

// `label` is the desktop segment's, `name` the phone's choice row's: the engines' own names, as About and the
// record details write them; the phone's «Auto» is a draft.
const ENGINE_OPTIONS = [
  { id: 'auto', label: 'AUTO', name: 'Auto' },
  { id: 'xray', label: 'XRAY-CORE', name: 'Xray-Core' },
  { id: 'mihomo', label: 'MIHOMO', name: 'Mihomo' },
];
const ENGINE_UNAVAILABLE = 'Not in this build';
const engineName = (id) => ENGINE_OPTIONS.find((o) => o.id === id).name;

// `unavailable`: engine ids the loaded binary does not link (settings.engine.unavailable on hover).
function EngineSegmented({ selected = 'auto', unavailable = [], hover }) {
  return <Segmented options={ENGINE_OPTIONS.map((o) => ({ ...o, disabled: unavailable.includes(o.id) }))} selected={selected} hover={hover} />;
}

// The phone's Engine, as Mode: a row of the CONNECTION group in Advanced, the engine as its second line and ›;
// a tap opens the F6 sheet without × of the three engines as K16 choice rows, the radio marking the one in
// force. An engine the build does not link is 0.4 and says «Not in this build» at its end: the phone has no
// hover for the desktop's hint. A pick applies and closes the sheet.
function EngineRow({ selected = 'auto', state }) {
  return <SettingsGroupRow icon="build" label="Engine" value={engineName(selected)} trail="link" state={state} />;
}

// The desktop's Engine: the K14 segments are the row's control, 12 from the block's edge.
function EngineDesktopRow({ selected = 'auto' }) {
  return <SettingsGroupRow density="desktop" icon="build" label="Engine" control={<EngineSegmented selected={selected} />} />;
}

function EngineChoices({ selected = 'auto', unavailable = [] }) {
  return (
    <ChoiceList
      selected={selected}
      options={ENGINE_OPTIONS.map((o) => {
        const missing = unavailable.includes(o.id);
        return { id: o.id, label: o.name, disabled: missing, hint: missing ? ENGINE_UNAVAILABLE : undefined };
      })}
    />
  );
}

function EngineSheet({ selected = 'auto', unavailable = [] }) {
  return <Sheet title="Engine" icon="build" close={false} maxHeight={PHONE_SHEET_MAX}><EngineChoices selected={selected} unavailable={unavailable} /></Sheet>;
}

const SELECT_RING = { calm: ring('var(--strong-muted)'), hover: ring('var(--fg)'), open: ring('var(--fg)'), disabled: ring('var(--strong-muted)') };

// The dropdown, which the UI-kit lacks: the F2 field's box (bg, 1 px strong-muted ring, fg on hover
// and while open; radius 8, padding 0 12) with the value in body 14/20 and keyboard_arrow_down
// 12 in muted-fg. Its height is the control's, 40 on the phone and 32 on the desktop (--control); a rule
// row passes 32. Open, the F18 panel hangs 4 under it
// at its width (at least 160): surface2, border ring, radius 12, padding 4, F18 items 48 with the current
// one checked. state: calm | hover | open | disabled. options: [label…].
function SettingsSelect({ value, options = [], state = 'calm', width = '100%', height = 'var(--control)', up = false, style }) {
  const open = state === 'open';
  const panelOffset = typeof height === 'number' ? height + 4 : `calc(${height} + 4px)`;
  return (
    <div style={{ position: 'relative', width, flexShrink: 0, ...style }}>
      <div
        role="combobox"
        data-ctl="field"
        aria-expanded={open}
        style={{
          height,
          boxSizing: 'border-box',
          padding: '0 12px',
          borderRadius: 8,
          background: 'var(--bg)',
          boxShadow: SELECT_RING[state],
          display: 'flex',
          alignItems: 'center',
          gap: 8,
          color: 'var(--fg)',
          opacity: state === 'disabled' ? 0.4 : 1,
        }}
      >
        <span style={{ ...T.body, flex: 1, ...ONE_LINE }}>{value}</span>
        <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={12} color="var(--muted-fg)" />
      </div>
      {open && (
        <div
          role="listbox"
          style={{
            position: 'absolute',
            zIndex: 10,
            left: 0,
            [up ? 'bottom' : 'top']: panelOffset,
            width: '100%',
            minWidth: 160,
            boxSizing: 'border-box',
            padding: 4,
            borderRadius: 12,
            background: 'var(--surface2)',
            boxShadow: ring('var(--border)'),
            display: 'flex',
            flexDirection: 'column',
          }}
        >
          {options.map((label) => (
            <MenuItem key={label} label={label} checked={label === value} />
          ))}
        </div>
      )}
    </div>
  );
}

const LANGUAGES = ['English', 'Русский', 'Deutsch', 'Español', 'Türkçe', '中文'];

function LanguageRow({ value = 'English', state, density }) {
  return <SettingsGroupRow icon="language" label="Language" value={value} trail="link" state={state} density={density} />;
}

function LanguageChoices({ value = 'English' }) {
  return (
    <div role="menu" aria-label="Language" style={{ display: 'flex', flexDirection: 'column' }}>
      {LANGUAGES.map((label) => <MenuItem key={label} label={label} checked={label === value} />)}
    </div>
  );
}

function LanguageSheet({ value = 'English' }) {
  return <Sheet title="Language" icon="language" close={false} maxHeight={PHONE_SHEET_MAX}><LanguageChoices value={value} /></Sheet>;
}

function LanguageDrawer({ value = 'English' }) {
  return <RightDrawer title="Language"><LanguageChoices value={value} /></RightDrawer>;
}

// Mode, as Language: a row with the active mode and ›, opening the F6 sheet without × on the phone and the
// F12 drawer on the desktop. Its body is the two modes as K16 choice rows with their descriptions, the
// radio marking the active one; a pick applies and closes the container.
function ModeRow({ selected = 'standard', state, density }) {
  return <SettingsGroupRow icon="tune" label="Mode" value={modeLabel(selected)} trail="link" state={state} density={density} />;
}

function ModeChoices({ selected = 'standard' }) {
  return <ChoiceList selected={selected} options={MODES.map((mode) => ({ id: mode.id, label: mode.label, description: mode.description }))} />;
}

function ModeSheet({ selected = 'standard' }) {
  return <Sheet title="Mode" icon="tune" close={false} maxHeight={PHONE_SHEET_MAX}><ModeChoices selected={selected} /></Sheet>;
}

function ModeDrawer({ selected = 'standard' }) {
  return <RightDrawer title="Mode"><ModeChoices selected={selected} /></RightDrawer>;
}

// Each swatch is the theme's own colour, the same in every theme (the main-*-theme tokens), with its
// glyph in the opposite swatch colour so it reads on all four.
const THEMES = [
  { id: 'dark', name: 'Dark', swatch: 'var(--main-dark-theme)', icon: 'dark_mode', glyph: 'var(--main-light-theme)' },
  { id: 'light-neutral', name: 'Light Neutral', swatch: 'var(--main-light-theme)', icon: 'light_mode', glyph: 'var(--main-dark-theme)' },
  { id: 'light-rose', name: 'Light Rose', swatch: 'var(--main-rose-theme)', icon: 'light_mode', glyph: 'var(--main-dark-theme)' },
  { id: 'light-cyan', name: 'Light Cyan', swatch: 'var(--main-cyan-theme)', icon: 'light_mode', glyph: 'var(--main-dark-theme)' },
];

// theme-setting: four swatches at the control height — 40 on the phone, 32 on the desktop (--control) —
// radius 8, the glyph 16. The swatch is its own colour and carries no ring at rest: only the selected one
// is ringed, accent-green, and the one under the pointer fg. The name is the swatch's accessible label and
// its tooltip. `spread`: the phone row shares its width between them; desktop keeps gap 12.
function ThemePicker({ selected = 'dark', hover = null, spread = false }) {
  return (
    <div role="radiogroup" style={{ display: 'flex', gap: 12, justifyContent: spread ? 'space-between' : 'flex-start' }}>
      {THEMES.map((theme) => (
        <div
          key={theme.id}
          role="radio"
          aria-checked={theme.id === selected}
          aria-label={theme.name}
          title={theme.name}
          style={{
            width: 'var(--control)',
            height: 'var(--control)',
            boxSizing: 'border-box',
            borderRadius: 8,
            background: theme.swatch,
            boxShadow: theme.id === selected ? ring('var(--accent-green-fg)') : theme.id === hover ? ring('var(--fg)') : 'none',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            flexShrink: 0,
          }}
        >
          <Icon name={theme.icon} size={16} color={theme.glyph} />
        </div>
      ))}
    </div>
  );
}

// interface-scale-setting: a 4 px track in the four accents (blue → green → yellow → pink, Figma's
// stops), inset 12 at each end; a stop sits on it at each scale, growing 12 → 18 like the scale, bg with
// a ring of the accent under it. The selected stop is filled accent-green at 14, its value accent-green.
// The values sit under their stops in code 14/20. `focus`: the stop the keyboard is on — the F1 focus
// ring round its point alone, round, offset 2; the value under it is not ringed.
const SCALES = ['0.75', '1', '1.25', '1.5'];
const SCALE_STOPS = [
  { size: 12, color: 'var(--accent-blue)' },
  { size: 14, color: 'var(--accent-green)' },
  { size: 16, color: 'var(--accent-yellow)' },
  { size: 18, color: 'var(--accent-pink)' },
];
const SCALE_INSET = 12;

function ScaleSlider({ selected = '1', focus = null, width = CONTROL_COLUMN }) {
  const at = (i) => SCALE_INSET + (i / (SCALES.length - 1)) * (width - 2 * SCALE_INSET);
  return (
    <div role="slider" aria-valuetext={selected} style={{ position: 'relative', width, height: 52, flexShrink: 0 }}>
      <div
        style={{
          position: 'absolute',
          left: SCALE_INSET,
          right: SCALE_INSET,
          top: 10,
          height: 4,
          borderRadius: 999,
          background: 'linear-gradient(90deg, var(--accent-blue) 0%, var(--accent-green) 50%, var(--accent-yellow) 75%, var(--accent-pink) 100%)',
        }}
      />
      {SCALES.map((value, i) => {
        const on = value === selected;
        const stop = SCALE_STOPS[i];
        const size = on ? 14 : stop.size;
        return (
          <React.Fragment key={value}>
            <span
              style={{
                position: 'absolute',
                left: at(i) - size / 2,
                top: 12 - size / 2,
                width: size,
                height: size,
                boxSizing: 'border-box',
                borderRadius: 999,
                background: on ? 'var(--accent-green-fg)' : 'var(--bg)',
                boxShadow: ring(on ? 'var(--accent-green-fg)' : stop.color),
                ...(value === focus ? FOCUS_OUTLINE : null),
              }}
            />
            <span style={{ position: 'absolute', top: 32, left: at(i), transform: 'translateX(-50%)', ...T.code, color: on ? 'var(--accent-green-fg)' : 'var(--fg)', whiteSpace: 'nowrap' }}>{value}</span>
          </React.Fragment>
        );
      })}
    </div>
  );
}

// Mimic to app (phone): a taller row of the INTERFACE group — the label line with its description, the
// tiles 12 under it. Tiles 96 wide, radius 8, padding 8, gap 8 — the launcher icon the app takes (Figma's
// app-icons artwork, 32) over its name in label-s; the tiles are bare, and only the selected one carries a
// cue, the accent-green ring, as the selected theme swatch does.
const MIMIC_ART = './assets/images/mimic/';
const MIMICS = [
  { id: 'glitch', name: 'Glitch VPN', art: 'glitch-vpn.svg' },
  { id: 'weather', name: 'Fast Weather', art: 'fast-weather.svg' },
  { id: 'camera', name: 'Easy Cam', art: 'easy-cam.svg' },
];

function MimicRow({ selected = 'glitch' }) {
  return (
    <SettingsGroupRow icon="visibility_off" label="Mimic to app" description="Changes the app's name and icon">
      <div role="radiogroup" style={{ display: 'flex', gap: 12 }}>
        {MIMICS.map((app) => {
          const on = app.id === selected;
          return (
            <div
              key={app.id}
              role="radio"
              aria-checked={on}
              style={{
                width: 96,
                boxSizing: 'border-box',
                padding: 8,
                borderRadius: 8,
                background: 'transparent',
                boxShadow: on ? ring(PICKED.ring) : 'none',
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'center',
                justifyContent: 'center',
                gap: 8,
                minWidth: 0,
              }}
            >
              <img src={MIMIC_ART + app.art} alt="" width={32} height={32} style={{ display: 'block', flexShrink: 0 }} />
              <span style={{ ...T.labelS, color: 'var(--fg)', ...ONE_LINE, maxWidth: '100%' }}>{app.name}</span>
            </div>
          );
        })}
      </div>
    </SettingsGroupRow>
  );
}

function ThemeRow({ selected = 'dark' }) {
  return (
    <SettingsGroupRow icon="dark_mode" label="App theme">
      <ThemePicker selected={selected} spread />
    </SettingsGroupRow>
  );
}

// The desktop's App theme: the swatches are the row's control, 12 from the block's edge.
function ThemeDesktopRow({ selected = 'dark' }) {
  return <SettingsGroupRow density="desktop" icon="dark_mode" label="App theme" control={<ThemePicker selected={selected} />} />;
}

// A tap on a tile other than the active one asks first, since Android closes the app's window when the
// launcher identity changes; the tunnel's service lives on in the same process. The strings are drafts.
function MimicDialog({ to = 'weather' }) {
  const app = MIMICS.find((mimic) => mimic.id === to);
  return <Dialog tone="neutral" icon="visibility_off" title={`Switch to ${app.name}?`} body="The app closes. The VPN stays on." verb="Switch" />;
}

// A taller row's control spans the block's width less the row's padding 12 at each side.
const PHONE_ROW_INNER = PHONE_COLUMN - 24;

function ScaleRow({ selected = '1', density, width = density === 'desktop' ? SETTINGS_COLUMN - 24 : PHONE_ROW_INNER }) {
  return (
    <SettingsGroupRow icon="design_services" label="Interface scale" density={density}>
      <ScaleSlider selected={selected} width={width} />
    </SettingsGroupRow>
  );
}

// `column`: the block's width where it is wider than the phone's column — a tablet's 640 (K36). The swatches are then
// the App theme row's control at its end, as on the desktop, rather than spread across 600, and the scale's slider
// fills the row.
function InterfaceGroup({ mode = 'standard', language = 'English', theme = 'dark', scale = '1', mimic = 'glitch', column = null }) {
  return (
    <SettingsGroup>
      <ModeRow selected={mode} />
      <LanguageRow value={language} />
      {column ? <SettingsGroupRow icon="dark_mode" label="App theme" control={<ThemePicker selected={theme} />} /> : <ThemeRow selected={theme} />}
      <ScaleRow selected={scale} width={column ? column - 24 : undefined} />
      <MimicRow selected={mimic} />
    </SettingsGroup>
  );
}

// One balancer strategy per engine, for the pools that engine runs. Under Auto both are set, one row per
// engine; with an engine pinned, only that engine's row.
const BALANCER_STRATEGIES = {
  xray: ['Default', 'Least ping', 'Random', 'Round robin'],
  mihomo: ['URL test', 'Fallback', 'Load balance', 'Load balance (hash)'],
};
const balancerEngine = (engine) => (engine === 'mihomo' ? 'mihomo' : 'xray');
const strategiesFor = (engine) => BALANCER_STRATEGIES[balancerEngine(engine)];
const BALANCER_LABELS = { xray: 'Xray balancer', mihomo: 'Mihomo balancer' };
const BALANCER_DEFAULTS = { xray: 'Least ping', mihomo: 'URL test' };
// The strategy rows the engine setting shows: both under Auto, the pinned engine's alone otherwise.
const balancerEngines = (engine) => (engine === 'auto' ? ['xray', 'mihomo'] : [balancerEngine(engine)]);

// A balancer's strategy, as Mode and Engine: a row with the strategy in force and ›, titled with the engine's
// balancer, opening the F6 sheet without × on the phone and the F12 drawer on the desktop, titled the same.
// Its body is the engine's strategies as K16 choice rows, the radio marking the one in force; a pick applies
// and closes the container. The desktop row stands in General under Engine; the phone's follows Engine in
// the CONNECTION group.
function BalancerStrategyRow({ engine = 'xray', value = BALANCER_DEFAULTS[balancerEngine(engine)], state, density }) {
  return <SettingsGroupRow icon="vpn_lock" label={BALANCER_LABELS[balancerEngine(engine)]} value={value} trail="link" state={state} density={density} />;
}

function BalancerStrategyChoices({ engine = 'xray', value = BALANCER_DEFAULTS[balancerEngine(engine)] }) {
  return <ChoiceList selected={value} options={strategiesFor(engine).map((label) => ({ id: label, label }))} />;
}

function BalancerStrategySheet({ engine = 'xray', value }) {
  return (
    <Sheet title={BALANCER_LABELS[balancerEngine(engine)]} icon="vpn_lock" close={false} maxHeight={PHONE_SHEET_MAX}>
      <BalancerStrategyChoices engine={engine} value={value} />
    </Sheet>
  );
}

function BalancerStrategyDrawer({ engine = 'xray', value }) {
  return (
    <RightDrawer title={BALANCER_LABELS[balancerEngine(engine)]}>
      <BalancerStrategyChoices engine={engine} value={value} />
    </RightDrawer>
  );
}

// The General tab's rows, desktop: one F19 block, Mode first in both modes; on advanced Engine, and under it
// the balancer strategy rows: Xray's and Mihomo's under Auto, the pinned engine's alone otherwise.
function GeneralRows({ advanced = false, mode, engine = 'auto', strategies = BALANCER_DEFAULTS, language = 'English', theme = 'dark', scale = '1' }) {
  return (
    <SettingsGroup>
      <ModeRow density="desktop" selected={mode || (advanced ? 'advanced' : 'standard')} />
      {advanced && <EngineDesktopRow selected={engine} />}
      {advanced && balancerEngines(engine).map((id) => <BalancerStrategyRow key={id} density="desktop" engine={id} value={strategies[id]} />)}
      <LanguageRow density="desktop" value={language} />
      <ThemeDesktopRow selected={theme} />
      <ScaleRow density="desktop" selected={scale} />
    </SettingsGroup>
  );
}

XP.specs.K14 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Сегменты на заливке группы F19 (Priority на телефоне) — плашка surface2 без кольца; под курсором surface3">
        {stageFor(280, (
          <div style={{ ...CARD, padding: 12, display: 'flex', flexDirection: 'column', gap: 12 }}>
            <Segmented options={PRIORITY_OPTIONS} selected="mine" itemWidth={96} plate />
            <Segmented options={PRIORITY_OPTIONS} selected="mine" hover="provider" itemWidth={96} plate />
          </div>
        ))}
      </Specimen>
      <Specimen caption="Engine · AUTO · XRAY-CORE · MIHOMO нет в сборке (0.4) · hover">
        {stageFor(400, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <EngineSegmented selected="auto" />
            <EngineSegmented selected="xray" />
            <EngineSegmented selected="auto" unavailable={['mihomo']} hover="xray" />
          </div>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Mode · desktop — строка со значением и › открывает дровер F12 (NS9, NP24)">
        {desktopStageFor(STAGE_SIMPLE, <SettingsGroup><ModeRow density="desktop" /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="Mode · phone — первая строка INTERFACE открывает шторку F6 (NM34); Advanced под курсором">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup><ModeRow /><ModeRow selected="advanced" state="hover" /></SettingsGroup>)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Mode · F6 телефона — строки выбора K16 с описанием, текущий отмечен радио">
        {stageFor(PHONE_COLUMN + 32, <ModeChoices />)}
      </Specimen>
      <Specimen caption="Mode · F12 desktop — то же, описания desktop; выбран Advanced">
        {desktopStageFor(SET_DRAWER_BODY + 32, <ModeChoices selected="advanced" />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="language · desktop — строка открывает дровер F12 (NS8, NP18)">
        {desktopStageFor(STAGE_SIMPLE, <SettingsGroup><LanguageRow density="desktop" /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="language · phone — строка группы открывает шторку F6 (NM27)">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup><LanguageRow /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="language · F6 / F12 — текущий язык отмечен галочкой">
        {stageFor(PHONE_COLUMN + 32, <LanguageChoices />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="theme picker · desktop 32 — Dark выбрана, Light Rose под курсором">
        {desktopStageFor(CONTROL_COLUMN + 32, <ThemePicker selected="dark" hover="light-rose" />)}
      </Specimen>
      <Specimen caption="theme picker · телефон 40 — Light Neutral выбрана">
        {stageFor(PHONE_COLUMN + 32, <ThemePicker selected="light-neutral" spread />)}
      </Specimen>
      <Specimen caption="interface scale · desktop 360 — 1 и 1.25">
        {desktopStageFor(CONTROL_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <ScaleSlider selected="1" />
            <ScaleSlider selected="1.25" />
          </div>
        ))}
      </Specimen>
      <Specimen caption="interface scale · фокус клавиатуры — кольцо вокруг точки: на выбранной 1, на точке 1.5">
        {desktopStageFor(CONTROL_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <ScaleSlider selected="1" focus="1" />
            <ScaleSlider selected="1" focus="1.5" />
          </div>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Стратегия балансировщика · desktop — строки General под Engine: стратегия в силе и › открывают дровер F12 (NP30)">
        {desktopStageFor(STAGE_SIMPLE, (
          <SettingsGroup>
            {balancerEngines('auto').map((id) => <BalancerStrategyRow key={id} density="desktop" engine={id} />)}
          </SettingsGroup>
        ))}
      </Specimen>
      <Specimen caption="Стратегия балансировщика · F12 desktop «Xray balancer» — строки выбора K16, в силе Least ping отмечена радио">
        {desktopStageFor(SET_DRAWER_BODY + 32, <BalancerStrategyChoices engine="xray" />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Engine · phone — строка CONNECTION в Advanced: движок второй строкой и › / под курсором">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup><EngineRow /><EngineRow selected="mihomo" state="hover" /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="Engine · F6 телефона без × — строки выбора K16, текущий отмечен радио; Mihomo нет в сборке: 0.4 и «Not in this build»">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 260, overflow: 'hidden' }}>
          <EngineSheet unavailable={['mihomo']} />
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Engine и стратегии · phone — за Engine его строки, стратегия второй строкой и ›: Auto — Xray balancer и Mihomo balancer, Mihomo под курсором; Engine Mihomo — одна Mihomo balancer">
        {stageFor(PHONE_COLUMN * 2 + 56, (
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: PHONE_COLUMN }}>
              <SettingsGroup>
                <EngineRow />
                <BalancerStrategyRow engine="xray" />
                <BalancerStrategyRow engine="mihomo" state="hover" />
              </SettingsGroup>
            </div>
            <div style={{ width: PHONE_COLUMN }}>
              <SettingsGroup>
                <EngineRow selected="mihomo" />
                {balancerEngines('mihomo').map((id) => <BalancerStrategyRow key={id} engine={id} />)}
              </SettingsGroup>
            </div>
          </div>
        ))}
      </Specimen>
      <Specimen caption="Стратегия балансировщика · F6 телефона без × «Mihomo balancer» — строки выбора K16, в силе URL test отмечена радио (NM40)">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 320, overflow: 'hidden' }}>
          <BalancerStrategySheet engine="mihomo" />
        </Stage>
      </Specimen>
    </div>
    <Specimen caption="General · desktop advanced, Auto — Mode, Engine, Xray и Mihomo balancer, Language, App theme, Interface scale">
      {desktopStageFor(STAGE_SIMPLE, <GeneralRows advanced />)}
    </Specimen>
    <Specimen caption="General · desktop advanced, Engine Mihomo — одна строка, Mihomo balancer">
      {desktopStageFor(STAGE_SIMPLE, <GeneralRows advanced engine="mihomo" />)}
    </Specimen>
    <Specimen caption="phone · INTERFACE — одна группа F19: Mode, Language, App theme, Interface scale, Mimic to app; справа Mode — Advanced второй строкой">
      <Stage width={PHONE_COLUMN * 2 + 56} padding={16}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={{ width: PHONE_COLUMN }}><Section title="Interface"><InterfaceGroup /></Section></div>
          <div style={{ width: PHONE_COLUMN }}><Section title="Interface"><InterfaceGroup mode="advanced" scale="1.25" /></Section></div>
        </div>
      </Stage>
    </Specimen>
    <Specimen caption="Mimic to app · диалог F13 перед сменой облика — нажата плитка Fast Weather (NM35)">
      <Stage width={390} padding={0} style={{ position: 'relative', height: 320, overflow: 'hidden' }}>
        <MimicDialog />
      </Stage>
    </Specimen>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Сегменты',
          items: [
            'В UI-ките сегментов нет — эта карточка их задаёт. Ряд сегментов высотой 32 на телефоне и 28 на десктопе в кольце surface3 1px, радиус 8; на залитом контейнере (группа F19: Priority на телефоне) — плашка surface2 без кольца, под курсором сегмент surface3: у контейнера один признак; сегмент padding 0 12, ширина от 88, подпись в одну строку — label-s, в ряду высотой 40 — label. Слова и названия продуктов (Engine: AUTO, XRAY-CORE…) никогда не моно; code-s — только значения Domain Strategy, это идентификаторы конфига.',
            'Выбранный сегмент один для всех выборов, кроме выхода (Engine, Domain Strategy): заливка accent-bg-green, подпись accent-green. Остальные strong-muted на контейнере, под курсором surface2. Выбор выхода (K16) красится цветом своего выхода. Движок, которого нет в сборке, — 0.4 и подсказка «Not in this build».',
          ],
        },
        {
          t: 'Режим',
          items: [
            'Mode — первая строка General в обоих режимах desktop, там он переключает и главную, и вкладку Connection; на телефоне — первая строка группы INTERFACE, там он меняет глубину Routing (DNS — его часть) и строки CONNECTION (K15, B-0368). Строка, как Language: иконка tune, подпись и › 12; текущий режим — второй строкой под подписью (body-s muted-fg), на телефоне и на desktop: на desktop строка 48 в блоке F19 (B-0370).',
            'Нажатие на строку открывает шторку F6 без × на телефоне (NM34) и дровер F12 в обоих режимах desktop (NS9, NP24), заголовок Mode. В теле два режима строками выбора K16 с описанием: радио, название row-title, под ним строка body-s muted-fg — что режим показывает; строка 56 на телефоне и 48 на desktop, описание переносится, а не обрезается. Текущий отмечен радио, без заливки. Без футера и вложенной карточки.',
            'Описания одни на обе платформы: Standard «Essential settings and simple route setup», Advanced «Full control over routing, DNS and connection».',
            'Выбор сразу применяет режим и закрывает контейнер; выбор текущего просто закрывает. Закрытие без выбора оставляет режим: на телефоне свайп вниз, Back или скрим, на desktop ×, Escape или скрим.',
          ],
        },
        {
          t: 'Движок и стратегия балансировщика',
          items: [
            'Engine на телефоне (B-0411) — только Advanced, строка группы CONNECTION под Disable UDP (K15), как Mode: иконка build, подпись Engine, текущий движок второй строкой (Auto, Xray-Core, Mihomo — body-s muted-fg) и › 12. Нажатие поднимает шторку F6 без × «Engine» (иконка build): три строки выбора K16 48 через 8 — радио и название движка; текущий отмечен радио, без заливки; без футера и описаний. Движок, которого нет в сборке, — строка 0.4 и в её конце «Not in this build» body-s muted-fg: наведения на телефоне нет, поэтому подсказка десктопа стоит в строке. Выбор сразу применяет движок и закрывает шторку; выбор текущего просто закрывает; свайп вниз, Back или скрим закрывают без изменения. В Standard строки нет, а выбранный в Advanced движок остаётся в силе: выход из Advanced меняет только режим, на телефоне и на desktop. Названия движков — их собственные, как в About; «Auto» строки — черновик (у сегмента desktop — «AUTO»).',
            'Своя стратегия у каждого движка, для пулов, которые он ведёт: по всем провайдерам и внутри одного. Меню стратегии у строк Auto (K10–K12) нет; их подпись называет стратегию движка, на котором идёт пул: «Least ping across all providers».',
            'Строки General на десктопе — один блок F19 (K13): 40, со второй строкой 48; сегменты 28, темы 32. Desktop advanced: под Engine строка на движок, «Xray balancer» и «Mihomo balancer» (vpn_lock), подпись называет движок; стратегия в силе второй строкой (body-s muted-fg, строка 48) и › 12, как у Mode и Language. При Engine Auto стоят обе, друг под другом; при выбранном движке — только его строка. Simple своих строк не показывает, как и Engine: действуют выбранные в advanced.',
            'Телефон: строки стратегий идут сразу за строкой Engine группы CONNECTION, только в Advanced (B-0368), и следуют ему, как на desktop: при Auto две, Xray balancer, затем Mihomo balancer, при выбранном движке — только его строка; за ними TLS fingerprint (K15). Стратегия в силе второй строкой (body-s muted-fg) и › 12, как у Engine. В Standard строк нет, а стратегии, выбранные в Advanced, остаются в силе.',
            'Нажатие на строку стратегии (B-0425) открывает шторку F6 без × на телефоне (иконка vpn_lock; NM40) и дровер F12 на desktop advanced (NP30), заголовок — балансировщик движка этой строки: «Xray balancer» или «Mihomo balancer». В теле стратегии этого движка строками выбора K16 — радио и название; 48 через 8 в шторке, 40 без зазора в дровере; текущая отмечена радио, без заливки; без описаний, футера и вложенной карточки. Выбор сразу применяет стратегию и закрывает контейнер, как у Mode и Engine, — Save нет; выбор текущей просто закрывает; закрытие без выбора оставляет стратегию: на телефоне свайп вниз, Back или скрим, на desktop ×, Escape или скрим.',
            'Xray: Default, Least ping, Random, Round robin, по умолчанию «Least ping». Mihomo: URL test, Fallback, Load balance, Load balance (hash), по умолчанию «URL test» — стратегия самого движка. В шторке и дровере только стратегии движка этой строки.',
          ],
        },
        {
          t: 'Язык',
          items: [
            'Строка Language: текущее значение справа и › 12 muted-fg. Нажатие на строку открывает шторку F6 без × на телефоне (NM27), дровер F12 в обоих режимах desktop (NS8, NP18).',
            'Заголовок Language, шесть языков с собственными названиями: English, Русский, Deutsch, Español, Türkçe, 中文. Пункты F18 высотой 48 на телефоне и 32 на desktop, текущий отмечен check accent-green; список без вложенной карточки и без футера.',
            'Выбор сразу применяет язык, закрывает контейнер и обновляет значение строки. Нажатие на текущий язык просто закрывает контейнер. Закрытие без выбора сохраняет язык; на телефоне — свайп вниз, Back или скрим, на desktop — ×, Escape или скрим.',
          ],
        },
        {
          t: 'Тема, масштаб, Mimic',
          items: [
            'Темы: четыре образца высотой контрола — 32 на десктопе, 40 на телефоне (--control), радиус 8, глиф 16; на десктопе через 12, на телефоне делят ширину строки. В покое кольца нет: образец — свой цвет; кольцо только у выбранного, accent-green, под курсором — fg. Цвет образца — токены main-*-theme, одинаковые во всех темах; название — aria-label и подсказка.',
            'Масштаб: трек 4 в четырёх акцентах, отступ 12 с краёв, точки 12 → 18 с кольцом своего акцента; выбранная — заливка accent-green 14, её значение accent-green. Значения code 14/20 под точками. Фокус клавиатуры — на точке, а не на столбце точки со значением: кольцо F1 2px focus (strong-muted) с отступом 2 вокруг самой точки, круглое; значение под ней без кольца. Стрелки переносят выбор с точки на точку, фокус идёт с ним.',
            'Mimic to app (только телефон): плитки шириной 96, радиус 8, padding 8, gap 8; иконка приложения 32 — картинки app-icons из Figma (assets/images/mimic), под ней название label-s. Плитки без заливки и кольца; только выбранная — кольцо accent-green, как у выбранной темы.',
            'Смена облика спрашивает (B-0378): нажатие на плитку, кроме выбранной, открывает нейтральный диалог F13 над настройками (NM35) — смена облика ничего не разрушает: иконка visibility_off в fg на surface2, глагол Switch — F1 primary; заголовок «Switch to Fast Weather?», текст «The app closes. The VPN stays on.», Cancel и Switch. Пока диалог открыт, кольцо остаётся на прежней плитке; Cancel оставляет облик, Switch применяет его — окно приложения закрывается, туннель продолжает работать. Строки — ЧЕРНОВИКИ до копирайтера.',
            'На телефоне темы, масштаб и Mimic — высокие строки группы INTERFACE (F19): padding 12, строка подписи 24, контрол через 12 под ней во всю ширину строки 334. Своей карточки у них нет.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  Segmented,
  SELECT_RING,
  EngineSegmented,
  MODES,
  ENGINE_OPTIONS,
  EngineRow,
  EngineDesktopRow,
  ThemeDesktopRow,
  EngineChoices,
  EngineSheet,
  SettingsSelect,
  LANGUAGES,
  LanguageRow,
  LanguageChoices,
  LanguageSheet,
  LanguageDrawer,
  THEMES,
  ThemePicker,
  ModeRow,
  ModeChoices,
  ModeSheet,
  ModeDrawer,
  ThemeRow,
  ScaleSlider,
  ScaleRow,
  MimicRow,
  MimicDialog,
  InterfaceGroup,
  GeneralRows,
  BALANCER_STRATEGIES,
  balancerEngines,
  BalancerStrategyRow,
  BalancerStrategyChoices,
  BalancerStrategySheet,
  BalancerStrategyDrawer,
});
