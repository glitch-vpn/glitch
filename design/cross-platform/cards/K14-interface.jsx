// Area: settings | K14 · Interface: the segmented control, mode and engine, the selects, language and the balancer strategies, the
// General tab's rows; theme, scale, Reduce motion and Mimic to app are in K14-interface-appearance.jsx. Its rules:
// K14-interface.rules.md. A switch whose labels do not fit one row is in K14-segmented-forms.jsx.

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
// one checked. state: calm | hover | open | disabled. options: [label…]. `maxHeight` holds a long list's panel (a
// filter over twenty providers, K46): past it the panel scrolls inside under F6's 36 fade, here in surface2.
function SettingsSelect({ value, options = [], state = 'calm', width = '100%', height = 'var(--control)', up = false, maxHeight, style }) {
  const open = state === 'open';
  const { scroller, content, moreBelow, measure } = useMoreBelow();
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
            overflow: 'hidden',
          }}
        >
          <div ref={scroller} onScroll={measure} style={{ maxHeight, overflowY: maxHeight ? 'auto' : 'visible', scrollbarWidth: 'thin' }}>
            <div ref={content} style={{ display: 'flex', flexDirection: 'column' }}>
              {options.map((label) => (
                <MenuItem key={label} label={label} checked={label === value} />
              ))}
            </div>
          </div>
          {moreBelow && <div style={{ position: 'absolute', left: 4, right: 4, bottom: 4, height: 36, background: 'linear-gradient(to top, var(--surface2), transparent)', pointerEvents: 'none' }} />}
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
// the balancer strategy rows: Xray's and Mihomo's under Auto, the pinned engine's alone otherwise. `reduceMotion`: the Reduce
// motion row's toggle (K40) after the scale, off unless the frame shows it on. `playHome`: Home with Play's toggle (K42)
// after it, in Standard only; null leaves the row out of a frame that is not about it.
function GeneralRows({ advanced = false, mode, engine = 'auto', strategies = BALANCER_DEFAULTS, language = 'English', theme = 'dark', scale = '1', reduceMotion = false, playHome = null }) {
  return (
    <SettingsGroup>
      <ModeRow density="desktop" selected={mode || (advanced ? 'advanced' : 'standard')} />
      {advanced && <EngineDesktopRow selected={engine} />}
      {advanced && balancerEngines(engine).map((id) => <BalancerStrategyRow key={id} density="desktop" engine={id} value={strategies[id]} />)}
      <LanguageRow density="desktop" value={language} />
      <ThemeDesktopRow selected={theme} />
      <ScaleRow density="desktop" selected={scale} />
      <ReduceMotionRow density="desktop" on={reduceMotion} />
      {!advanced && playHome != null && <PlayHomeRow density="desktop" on={playHome} />}
    </SettingsGroup>
  );
}

XP.specs.K14 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Segments on an F19 group's fill (Priority on the phone) — a surface2 plate, no ring; surface3 under the pointer">
        {stageFor(280, (
          <div style={{ ...CARD, padding: 12, display: 'flex', flexDirection: 'column', gap: 12 }}>
            <Segmented options={PRIORITY_OPTIONS} selected="mine" itemWidth={96} plate />
            <Segmented options={PRIORITY_OPTIONS} selected="mine" hover="provider" itemWidth={96} plate />
          </div>
        ))}
      </Specimen>
      <Specimen caption="Engine · AUTO · XRAY-CORE · MIHOMO not in this build (0.4) · hover">
        {stageFor(400, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <EngineSegmented selected="auto" />
            <EngineSegmented selected="xray" />
            <EngineSegmented selected="auto" unavailable={['mihomo']} hover="xray" />
          </div>
        ))}
      </Specimen>
    </div>
    <SegmentedFormSpecimens />
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Mode · desktop — a value row with › opens an F12 drawer (NS9, NP24)">
        {desktopStageFor(STAGE_SIMPLE, <SettingsGroup><ModeRow density="desktop" /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="Mode · phone — INTERFACE's first row opens an F6 sheet (NM34); Advanced under the pointer">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup><ModeRow /><ModeRow selected="advanced" state="hover" /></SettingsGroup>)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Mode · the phone's F6 — K16 choice rows with a description, the current one marked by radio">
        {stageFor(PHONE_COLUMN + 32, <ModeChoices />)}
      </Specimen>
      <Specimen caption="Mode · F12 desktop — the same, desktop descriptions; Advanced chosen">
        {desktopStageFor(SET_DRAWER_BODY + 32, <ModeChoices selected="advanced" />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="language · desktop — the row opens an F12 drawer (NS8, NP18)">
        {desktopStageFor(STAGE_SIMPLE, <SettingsGroup><LanguageRow density="desktop" /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="language · phone — the group's row opens an F6 sheet (NM27)">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup><LanguageRow /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="language · F6 / F12 — the current language marked with a check">
        {stageFor(PHONE_COLUMN + 32, <LanguageChoices />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="theme picker · desktop 32 — Dark selected, Light Rose under the pointer">
        {desktopStageFor(CONTROL_COLUMN + 32, <ThemePicker selected="dark" hover="light-rose" />)}
      </Specimen>
      <Specimen caption="theme picker · phone 40 — Light Neutral selected">
        {stageFor(PHONE_COLUMN + 32, <ThemePicker selected="light-neutral" />)}
      </Specimen>
      <Specimen caption="interface scale · desktop 360 — 1 and 1.25">
        {desktopStageFor(CONTROL_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <ScaleSlider selected="1" />
            <ScaleSlider selected="1.25" />
          </div>
        ))}
      </Specimen>
      <Specimen caption="interface scale · keyboard focus — a ring around the dot: on the selected 1, on the 1.5 dot">
        {desktopStageFor(CONTROL_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            <ScaleSlider selected="1" focus="1" />
            <ScaleSlider selected="1" focus="1.5" />
          </div>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Balancer strategy · desktop — General rows under Engine: the strategy in force and › open an F12 drawer (NP30)">
        {desktopStageFor(STAGE_SIMPLE, (
          <SettingsGroup>
            {balancerEngines('auto').map((id) => <BalancerStrategyRow key={id} density="desktop" engine={id} />)}
          </SettingsGroup>
        ))}
      </Specimen>
      <Specimen caption="Balancer strategy · F12 desktop «Xray balancer» — K16 choice rows, Least ping in force marked by radio">
        {desktopStageFor(SET_DRAWER_BODY + 32, <BalancerStrategyChoices engine="xray" />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Engine · phone — a CONNECTION row in Advanced: the engine on a second line and › / under the pointer">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup><EngineRow /><EngineRow selected="mihomo" state="hover" /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="Engine · the phone's F6, no × — K16 choice rows, the current one marked by radio; Mihomo not in this build: 0.4 and «Not in this build»">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 260, overflow: 'hidden' }}>
          <EngineSheet unavailable={['mihomo']} />
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Engine and strategies · phone — its rows follow Engine, the strategy on a second line and ›: Auto — Xray balancer and Mihomo balancer, Mihomo under the pointer; Engine Mihomo — one Mihomo balancer">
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
      <Specimen caption="Balancer strategy · the phone's F6, no ×, «Mihomo balancer» — K16 choice rows, URL test in force marked by radio (NM40)">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 320, overflow: 'hidden' }}>
          <BalancerStrategySheet engine="mihomo" />
        </Stage>
      </Specimen>
    </div>
    <Specimen caption="General · desktop advanced, Auto — Mode, Engine, Xray and Mihomo balancer, Language, App theme, Interface scale, Reduce motion (off)">
      {desktopStageFor(STAGE_SIMPLE, <GeneralRows advanced />)}
    </Specimen>
    <Specimen caption="General · desktop advanced, Engine Mihomo — one row, Mihomo balancer">
      {desktopStageFor(STAGE_SIMPLE, <GeneralRows advanced engine="mihomo" />)}
    </Specimen>
    <Specimen caption="phone · INTERFACE — one F19 group: Mode, Language, App theme, Interface scale, Reduce motion (off), Mimic to app; on the right, Mode with Advanced on a second line">
      <Stage width={PHONE_COLUMN * 2 + 56} padding={16}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={{ width: PHONE_COLUMN }}><Section title="Interface"><InterfaceGroup /></Section></div>
          <div style={{ width: PHONE_COLUMN }}><Section title="Interface"><InterfaceGroup mode="advanced" scale="1.25" /></Section></div>
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Reduce motion · desktop — off, on, under the pointer (B-0579, approved 2026-11-30; NS16)">
        {desktopStageFor(STAGE_SIMPLE, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <SettingsGroup><ReduceMotionRow density="desktop" /></SettingsGroup>
            <SettingsGroup><ReduceMotionRow density="desktop" on /></SettingsGroup>
            <SettingsGroup><ReduceMotionRow density="desktop" on state="hover" /></SettingsGroup>
          </div>
        ))}
      </Specimen>
      <Specimen caption="Reduce motion · phone — a row of the INTERFACE group after Interface scale (NM51)">
        {stageFor(PHONE_COLUMN + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <SettingsGroup><ReduceMotionRow /></SettingsGroup>
            <SettingsGroup><ReduceMotionRow on /></SettingsGroup>
          </div>
        ))}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="phone · B-0628 — App theme, Interface scale and Mimic to app as value rows with › (NM52)">
        {stageFor(PHONE_COLUMN + 32, <SettingsGroup><ThemeValueRow /><ScaleValueRow /><MimicValueRow /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="App theme · F6, no × — K16 choice rows with a swatch; the choice closes the sheet (NM56)">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 320, overflow: 'hidden' }}>
          <ThemeSheet />
        </Stage>
      </Specimen>
      <Specimen caption="Interface scale · F6, no × — «Aa» at each scale's size; the choice closes the sheet, then the scale (NM57)">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 320, overflow: 'hidden' }}>
          <ScaleSheet />
        </Stage>
      </Specimen>
      <Specimen caption="Mimic to app · F6, no × — the line and tiles of 96 (NM59)">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 220, overflow: 'hidden' }}>
          <MimicSheet />
        </Stage>
      </Specimen>
      <Specimen caption="Interface scale · desktop — a dropdown of 160; the choice closes the list, then the scale (NS17, NS21)">
        {desktopStageFor(STAGE_SIMPLE, (
          <div style={{ height: 200 }}>
            <SettingsGroup style={{ overflow: 'visible' }}><ScaleSelectRow state="open" /></SettingsGroup>
          </div>
        ))}
      </Specimen>
    </div>
    <Specimen caption="Mimic to app · an F13 dialog before the look changes — the Fast Weather tile pressed (NM35)">
      <Stage width={390} padding={0} style={{ position: 'relative', height: 320, overflow: 'hidden' }}>
        <MimicDialog />
      </Stage>
    </Specimen>
    <SpecRules columns={3} rules={rulesFrom('cards/K14-interface.rules.md')} />
  </Spec>
);

Object.assign(window, {
  Segmented,
  MODES,
  ENGINE_OPTIONS,
  EngineSegmented,
  EngineRow,
  EngineDesktopRow,
  EngineChoices,
  EngineSheet,
  SELECT_RING,
  SettingsSelect,
  LANGUAGES,
  LanguageRow,
  LanguageChoices,
  LanguageSheet,
  LanguageDrawer,
  ModeRow,
  ModeChoices,
  ModeSheet,
  ModeDrawer,
  BALANCER_STRATEGIES,
  balancerEngines,
  BalancerStrategyRow,
  BalancerStrategyChoices,
  BalancerStrategySheet,
  BalancerStrategyDrawer,
  GeneralRows,
});
