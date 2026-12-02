// Area: settings | K14 · Interface, the appearance: the theme swatches, the scale slider, the Reduce motion switch (K40), Mimic to app and its dialog, the
// INTERFACE group of the phone.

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

Object.assign(window, {
  THEMES,
  ThemePicker,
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
