// Area: settings | K14 · Interface, the appearance: the theme swatches, the scale slider, the Reduce motion switch (K40), Mimic to app and its dialog, the
// picture picker's tile, the INTERFACE group of the phone, and the phone's value rows for App theme, Interface scale and Mimic to app
// with their sheets (B-0628).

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
// its tooltip. They stand together, 12 apart, on every shell: on the phone from the start of the row under its label,
// never spread across it.
function ThemePicker({ selected = 'dark', hover = null }) {
  return (
    <div role="radiogroup" style={{ display: 'flex', gap: 12 }}>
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

// A tile of a picture picker, Mimic to app's and K43's Home style and Connect button: 96 wide, padding 8, radius 8,
// the picture over its name in label-s; bare at rest, surface2 under the pointer, and only the chosen one carries a
// cue — the picked ring, as the selected theme swatch does. The tiles stand from the column's left edge, 12 apart, and
// wrap onto further lines.
// The first run's Home style (K44) takes the large tile: `grow` shares the column's width among a fixed set of tiles,
// padding 12, and `caption` puts one line under the name in body-s muted-fg, where a newcomer cannot yet read the
// picture alone.
// `row`: a name of the set does not fit its tile on one line, so the whole set stands as a column, one choice a row: the
// picture at the left, the name beside it on as many lines as it takes (K14, «Tiles whose names do not fit»).
const PICKER_TILE = 96;

function PickerTile({ label, caption, selected = false, hover = false, grow = false, row = false, children }) {
  return (
    <div
      role="radio"
      aria-checked={selected}
      aria-label={label}
      style={{
        width: row ? '100%' : grow ? undefined : PICKER_TILE,
        flex: grow && !row ? '1 1 0' : undefined,
        boxSizing: 'border-box',
        padding: grow && !row ? 12 : 8,
        borderRadius: 8,
        background: hover && !selected ? 'var(--surface2)' : 'transparent',
        boxShadow: selected ? ring(PICKED.ring) : 'none',
        display: 'flex',
        flexDirection: row ? 'row' : 'column',
        alignItems: 'center',
        gap: row ? 12 : 8,
        minWidth: 0,
        flexShrink: 0,
      }}
    >
      {children}
      <span style={{ display: 'flex', flexDirection: 'column', alignItems: row ? 'flex-start' : 'center', gap: 4, maxWidth: '100%', minWidth: 0 }}>
        <span style={{ ...T.labelS, color: 'var(--fg)', ...(row ? null : ONE_LINE), maxWidth: '100%' }}>{label}</span>
        {caption && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', textAlign: row ? 'left' : 'center', textWrap: 'balance' }}>{caption}</span>}
      </span>
    </div>
  );
}

function PickerTiles({ column = false, children }) {
  return (
    <div role="radiogroup" style={{ display: 'flex', flexWrap: 'wrap', gap: column ? 8 : 12 }}>
      {children}
    </div>
  );
}

// Mimic to app (phone): the launcher identity the app takes — its icon (Figma's app-icons artwork, 32) over its name,
// on the picker's tiles.
const MIMIC_ART = './assets/images/mimic/';
const MIMICS = [
  { id: 'glitch', name: 'Glitch', art: 'glitch-vpn.svg' },
  { id: 'weather', name: 'Fast Weather', art: 'fast-weather.svg' },
  { id: 'camera', name: 'Easy Cam', art: 'easy-cam.svg' },
];
const MIMIC = { icon: 'visibility_off', label: 'Mimic to app', description: "Changes the app's name and icon" };

function MimicChoices({ selected = 'glitch', column = false }) {
  return (
    <PickerTiles column={column}>
      {MIMICS.map((app) => (
        <PickerTile key={app.id} label={app.name} selected={app.id === selected} row={column}>
          <img src={MIMIC_ART + app.art} alt="" width={32} height={32} style={{ display: 'block', flexShrink: 0 }} />
        </PickerTile>
      ))}
    </PickerTiles>
  );
}

// The inline row: the label line with its description, the tiles 12 under it.
function MimicRow({ selected = 'glitch' }) {
  return (
    <SettingsGroupRow icon={MIMIC.icon} label={MIMIC.label} description={MIMIC.description}>
      <MimicChoices selected={selected} />
    </SettingsGroupRow>
  );
}

function ThemeRow({ selected = 'dark' }) {
  return (
    <SettingsGroupRow icon="dark_mode" label="App theme">
      <ThemePicker selected={selected} />
    </SettingsGroupRow>
  );
}

// The desktop's App theme: the swatches are the row's control, 12 from the block's edge.
function ThemeDesktopRow({ selected = 'dark' }) {
  return <SettingsGroupRow density="desktop" icon="dark_mode" label="App theme" control={<ThemePicker selected={selected} />} />;
}

// A tap on a tile other than the active one asks first, since Android closes the app's window when the
// launcher identity changes; the tunnel's service lives on in the same process. The strings are drafts.
function MimicDialog({ to = 'weather', stacked = false }) {
  const app = MIMICS.find((mimic) => mimic.id === to);
  return <Dialog tone="neutral" icon="visibility_off" title={`Switch to ${app.name}?`} body="The app closes. The VPN stays on." verb="Switch" stacked={stacked} />;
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

// Reduce motion's switch (K40, B-0579): an F3 toggle with one line under the label. The toggle shows the look in
// force: until the person touches it, the device's verdict; once touched, the person's choice. Strings are lib/i18n's
// settings.reduceMotion.
const REDUCE_MOTION = { icon: 'speed', label: 'Reduce motion', description: 'Still logo, power button instead of the mascot' };

// `description`: a draft in place of lib/i18n's line, where a proposal's frame needs one (K43).
function ReduceMotionRow({ on = false, density, state, description = REDUCE_MOTION.description }) {
  return <SettingsGroupRow icon={REDUCE_MOTION.icon} label={REDUCE_MOTION.label} description={description} control={<Toggle on={on} />} density={density} state={state} />;
}

// The switch of Home with Play (K42, approved 2026-12-01 B-0605): an F3 toggle row after Reduce motion, on the phone, the tablet and
// the desktop's Standard mode (Advanced lists every server in its table already, so the row is not offered there). The
// words are placeholders until the copywriter writes them; they are not in lib/i18n.
const PLAY_HOME = { icon: 'rows_view', label: 'Server list on Home' };

function PlayHomeRow({ on = false, density, state }) {
  return <SettingsGroupRow icon={PLAY_HOME.icon} label={PLAY_HOME.label} control={<Toggle on={on} />} density={density} state={state} />;
}

// `column`: the block's width where it is wider than the phone's column — a tablet's 640 (K36). The swatches are then
// the App theme row's control at its end, as on the desktop, rather than under its label, and the scale's slider
// fills the row. `reduceMotion`: the Reduce motion row's toggle, after the scale, off unless the frame shows it on.
// `playHome`: Home with Play's toggle (K42) after it; null leaves the row out of a frame that is not about it.
function InterfaceGroup({ mode = 'standard', language = 'English', theme = 'dark', scale = '1', mimic = 'glitch', column = null, reduceMotion = false, playHome = null }) {
  return (
    <SettingsGroup>
      <ModeRow selected={mode} />
      <LanguageRow value={language} />
      {column ? <SettingsGroupRow icon="dark_mode" label="App theme" control={<ThemePicker selected={theme} />} /> : <ThemeRow selected={theme} />}
      <ScaleRow selected={scale} width={column ? column - 24 : undefined} />
      <ReduceMotionRow on={reduceMotion} />
      {playHome != null && <PlayHomeRow on={playHome} />}
      <MimicRow selected={mimic} />
    </SettingsGroup>
  );
}

// ── The phone: App theme, Interface scale and Mimic to app as value rows, each opening its control in an F6 sheet ──
// (B-0628, the person, 2026-12-02). The row shows the value in force under its label and › at its end, as Language
// does. The input decides, not the width: the touch shells, the phone and the tablet, open these choices in a sheet;
// the desktop, with a mouse, keeps the swatches inline (ThemeDesktopRow), and its Interface scale is a select
// (ScaleSelectRow). Mimic to app is the phone's alone.
const themeName = (id) => THEMES.find((theme) => theme.id === id).name;
const mimicName = (id) => MIMICS.find((app) => app.id === id).name;

function ThemeValueRow({ selected = 'dark', state }) {
  return <SettingsGroupRow icon="dark_mode" label="App theme" value={themeName(selected)} trail="link" state={state} />;
}

function ScaleValueRow({ selected = '1', state }) {
  return <SettingsGroupRow icon="design_services" label="Interface scale" value={selected} trail="link" state={state} />;
}

function MimicValueRow({ selected = 'glitch', state }) {
  return <SettingsGroupRow icon={MIMIC.icon} label={MIMIC.label} value={mimicName(selected)} trail="link" state={state} />;
}

// The theme's swatch at a choice row's 24 lead: its own colour, radius 4, its glyph 12 in the opposite swatch colour.
function ThemeSwatchMark({ theme }) {
  return (
    <span style={{ width: 24, height: 24, boxSizing: 'border-box', borderRadius: 4, background: theme.swatch, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <Icon name={theme.icon} size={12} color={theme.glyph} />
    </span>
  );
}

// App theme's sheet: the four themes as K16 choice rows — the radio, the swatch, the name — the one in force marked by
// the radio. A pick repaints the app at once and closes the sheet, as Language's does.
function ThemeChoices({ selected = 'dark' }) {
  return <ChoiceList selected={selected} options={THEMES.map((theme) => ({ id: theme.id, label: theme.name, lead: <ThemeSwatchMark theme={theme} /> }))} />;
}

function ThemeSheet({ selected = 'dark' }) {
  return <Sheet title="App theme" icon="dark_mode" close={false} maxHeight={PHONE_SHEET_MAX}><ThemeChoices selected={selected} /></Sheet>;
}

// Interface scale is chosen in a container that closes before the app rescales, so nothing reflows under the finger or
// the pointer while it is being changed: on the phone a sheet of the four scales, on the desktop a select. A pick
// closes the sheet or the select's list, and the app takes the new scale once it is gone; the scale is set once, and
// the whole app is its preview. Each scale leads with «Aa» at the row title's size at that scale — 14 × the scale —
// so the four can be told apart before a pick, as the slider's points grew 12 → 18.
const SCALE_SAMPLE = 'Aa';

function ScaleSampleMark({ value }) {
  return <span style={{ fontFamily: FONT.fira, fontWeight: 500, fontSize: 14 * Number(value), lineHeight: '24px', color: 'var(--fg)', whiteSpace: 'nowrap' }}>{SCALE_SAMPLE}</span>;
}

function ScaleChoices({ selected = '1' }) {
  return <ChoiceList selected={selected} options={SCALES.map((value) => ({ id: value, label: value, lead: <ScaleSampleMark value={value} /> }))} />;
}

function ScaleSheet({ selected = '1' }) {
  return <Sheet title="Interface scale" icon="design_services" close={false} maxHeight={PHONE_SHEET_MAX}><ScaleChoices selected={selected} /></Sheet>;
}

// The desktop's Interface scale: the K14 select at the row's end, its list the four scales, the one in force checked.
// `state` `open` draws the list open, under the box or, with `up`, over it where the window has no room below.
const SCALE_SELECT_WIDTH = 160;

function ScaleSelectRow({ selected = '1', state = 'calm', up = false }) {
  return <SettingsGroupRow density="desktop" icon="design_services" label="Interface scale" control={<SettingsSelect value={selected} options={SCALES} state={state} up={up} width={SCALE_SELECT_WIDTH} />} />;
}

// Mimic to app's sheet: its one line, then the tiles. A tap on another app asks first (MimicDialog, over the sheet); a
// tap on the one in use closes the sheet. `maxHeight`: the cap on a screen that is not the pages' 844.
function MimicSheet({ selected = 'glitch', column = false, maxHeight = PHONE_SHEET_MAX }) {
  return (
    <Sheet title={MIMIC.label} icon={MIMIC.icon} close={false} maxHeight={maxHeight}>
      <span style={SET_DESCRIPTION}>{MIMIC.description}</span>
      <MimicChoices selected={selected} column={column} />
    </Sheet>
  );
}

// The phone's whole frame at an interface scale other than 1: the system's status bar keeps its size, and what the app
// draws under it is zoomed — its header, page, navigation and sheet. `children` is a phone frame that draws its own
// status bar; it is laid out on the screen's width divided by the scale, and its status bar is cut off under the
// system's.
const PHONE_SCREEN = { width: 390, height: 844, statusBar: 44 };

function AtInterfaceScale({ scale, children }) {
  const below = PHONE_SCREEN.height - PHONE_SCREEN.statusBar;
  return (
    <div style={FILL}>
      <IosStatusBar />
      <div style={{ position: 'relative', flex: 1, overflow: 'hidden' }}>
        <div style={{ position: 'absolute', left: 0, top: -PHONE_SCREEN.statusBar * scale, width: PHONE_SCREEN.width, height: below + PHONE_SCREEN.statusBar * scale }}>
          <div style={{ zoom: scale, width: PHONE_SCREEN.width / scale, height: below / scale + PHONE_SCREEN.statusBar }}>{children}</div>
        </div>
      </div>
    </div>
  );
}

Object.assign(window, {
  THEMES,
  ThemePicker,
  PICKER_TILE,
  PickerTile,
  PickerTiles,
  MIMICS,
  MIMIC,
  MimicChoices,
  themeName,
  ThemeValueRow,
  ScaleValueRow,
  MimicValueRow,
  ThemeChoices,
  ThemeSheet,
  ScaleChoices,
  ScaleSheet,
  ScaleSelectRow,
  MimicSheet,
  PHONE_SCREEN,
  AtInterfaceScale,
  ScaleSlider,
  MimicRow,
  ThemeRow,
  ThemeDesktopRow,
  MimicDialog,
  ScaleRow,
  REDUCE_MOTION,
  ReduceMotionRow,
  PLAY_HOME,
  PlayHomeRow,
  InterfaceGroup,
});
