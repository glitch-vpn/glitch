// Area: settings | K47 · App updates: the «new version» window the daily check opens once — the version, the release's
// own notes in the user's language, Update by the install's source and Later — and its security variant; About's
// row with Check now and its states; the TV's screen, with a QR where there is no browser. Its rules:
// K47-app-update.rules.md (proposal B-0149).

// ── The release, as release.json gives it ──

// The running version, as About's versions read it (VERSIONS).
const UPDATE_INSTALLED = '1.0.1';

// What the window says around the notes, by locale: drafts until the copywriter. «Update» is the action K46's notice
// carries; the line under the notes names where it leads, the consequence F13 asks a dialog to name.
const UPDATE_WORDS = {
  en: {
    installed: 'Installed',
    later: 'Later',
    update: 'Update',
    close: 'Close',
    security: 'This version fixes a security issue.',
    opens: { play: 'Opens Google Play.', release: 'Opens the release on GitHub.' },
    scan: "Scan with your phone's camera",
  },
  ru: {
    installed: 'Установлена',
    later: 'Позже',
    update: 'Обновить',
    close: 'Закрыть',
    security: 'Эта версия исправляет уязвимость.',
    opens: { play: 'Откроется Google Play.', release: 'Откроется выпуск на GitHub.' },
    scan: 'Наведите камеру телефона',
  },
  de: {
    installed: 'Installiert',
    later: 'Später',
    update: 'Aktualisieren',
    close: 'Schließen',
    security: 'Diese Version behebt eine Sicherheitslücke.',
    opens: { play: 'Öffnet Google Play.', release: 'Öffnet die Version auf GitHub.' },
    scan: 'Mit der Handykamera scannen',
  },
};

// The notes' budget per locale: the window is a dialog, whose height is its content's, so CI refuses a longer note
// and the app cuts one that came longer at the last word before it, with «…».
const UPDATE_NOTES_BUDGET = 400;

const PLAIN_NOTES = [
  'Auto picks the fastest server sooner after a network change.',
  'A slow subscription no longer holds up the update of the others.',
  'Split tunneling finds apps installed in a work profile.',
];

// The samples: an ordinary version, a security fix, a release with no notes, one at the budget in German, and one
// whose notes have no Russian, read in a Russian app (English is the fallback).
const RELEASES = {
  plain: { version: '1.4.0', notes: PLAIN_NOTES },
  security: {
    version: '1.4.1',
    security: true,
    notes: ['Subscriptions are read with stricter limits, so a crafted answer cannot reach files outside the app.', 'Auto picks the fastest server sooner after a network change.'],
  },
  empty: { version: '1.4.0', notes: [] },
  long: {
    version: '1.4.0',
    lang: 'de',
    notes: [
      'Auto wählt nach einem Netzwechsel schneller den schnellsten Server.',
      'Ein langsames Abonnement hält die Aktualisierung der anderen nicht mehr auf.',
      'Split Tunneling findet auch Apps, die in einem Arbeitsprofil installiert sind.',
      'Der Routing Inspector zeigt die Regel, die eine Verbindung gelenkt hat.',
      'Behoben: Nach dem Ruhezustand verband sich die App manchmal nicht neu.',
    ],
  },
  fallback: { version: '1.4.0', lang: 'ru', notesLang: 'en', notes: PLAIN_NOTES },
};

// Where Update leads, by the install's source: a Play install opens the app's page in Play (and is told only of a
// version release.json says Play offers); an APK from GitHub and the Windows installer open the release.
const UPDATE_TARGET = { play: 'play', apk: 'release', windows: 'release' };

// ── The window ──

// The installed version on one line: the label in label-s muted-fg, 8, the version in code-s strong-muted.
function InstalledLine({ words }) {
  return (
    <div style={{ display: 'flex', alignItems: 'baseline', gap: 8, minWidth: 0 }}>
      <span style={{ ...T.labelS, color: 'var(--muted-fg)' }}>{words.installed}</span>
      <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{UPDATE_INSTALLED}</span>
    </div>
  );
}

// The release's notes, a paragraph each in body strong-muted, 8 apart, wrapping in full: never a field, never cut.
function UpdateNotes({ notes, lang }) {
  if (!notes.length) return null;
  return (
    <div lang={lang} style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      {notes.map((note) => (
        <span key={note} style={{ ...T.body, color: 'var(--strong-muted)', overflowWrap: 'break-word' }}>
          {note}
        </span>
      ))}
    </div>
  );
}

// What the window carries under its title: the security fix's F5 warning, the installed version, the notes,
// and last, over the buttons, where Update leads in body-s muted-fg.
function UpdateContent({ release, source, words }) {
  return (
    <>
      {release.security && <ContentWarning text={words.security} />}
      <InstalledLine words={words} />
      <UpdateNotes notes={release.notes} lang={release.notesLang || release.lang} />
      {source && <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{words.opens[UPDATE_TARGET[source]]}</span>}
    </>
  );
}

// The «new version» window: F13's news kind (the title says what came, the verb F1 secondary), download on surface2;
// the security fix takes the warning tone — shield_lock in warning-mark on accent-bg-yellow — and F5's warning. Later is
// the way out at the left, Update at the right; the scrim, Esc and Back are Later too. `form`: phone, tablet, desktop.
function UpdateWindow({ release = RELEASES.plain, source = 'apk', form = 'phone', focus = null }) {
  const words = UPDATE_WORDS[release.lang || 'en'];
  return (
    <Dialog
      news
      tone={release.security ? 'warning' : 'neutral'}
      icon={release.security ? 'shield_lock' : 'download'}
      title={`Glitch VPN ${release.version}`}
      cancel={words.later}
      verb={words.update}
      desktop={form === 'desktop'}
      tablet={form === 'tablet'}
      focus={focus}
    >
      <UpdateContent release={release} source={source} words={words} />
    </Dialog>
  );
}

// ── The TV ──

// The QR's side on the TV, 200 (250 dp at the stage's 1.25): K34's code size, readable across a room.
const TV_UPDATE_QR = 200;
const TV_RELEASE_ADDRESS = 'github.com/glitch-vpn/glitch-client/releases/latest';

// The release page for a phone: K29's QR at the TV's size, under it the line K34 uses and the address in code-s,
// wrapping at its tokens, for a browser or an installer app that types it.
function TvReleaseQr({ words }) {
  return (
    <div style={{ width: TV_LEAD, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
      <div style={{ zoom: TV_UPDATE_QR / QR_SIDE }}>
        <QrCode seed={47} />
      </div>
      <span style={{ ...T.bodyS, color: 'var(--strong-muted)', textAlign: 'center' }}>{words.scan}</span>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', textAlign: 'center', ...TOKEN_WRAP }}>{breakAtTokens(TV_RELEASE_ADDRESS)}</span>
    </div>
  );
}

// The window's mark on the TV, at the head of the lead column where a phone's QR would stand: the dialog's icon at the
// mark's size of K44 and K45 — a plate 56, radius 12, the glyph 32 — in the window's tone.
function TvUpdateMark({ security = false }) {
  return (
    <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', justifyContent: 'center' }}>
      <span style={{ width: 56, height: 56, borderRadius: 12, background: security ? 'var(--accent-bg-yellow)' : 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name={security ? 'shield_lock' : 'download'} size={32} color={security ? 'var(--warning-mark)' : 'var(--fg)'} />
      </span>
    </div>
  );
}

// The window on the TV: a screen of its own over Home, as K45's disclosure stands (K32's band, Back to Home, which is
// Later); the lead column holds the window's mark. The main column carries the window's content and its buttons, the
// D-pad on Update. Installed from Play, Update opens Play, which Android TV has. An APK on a TV with no browser: the
// release's QR stands in the lead column in the mark's place, and the one button is Close.
function TvUpdateScreen({ release = RELEASES.plain, source = 'play', focus = 'verb' }) {
  const words = UPDATE_WORDS[release.lang || 'en'];
  const qr = source === 'apk';
  return (
    <TvScreen back="Home" title={`Glitch VPN ${release.version}`}>
      {qr ? <TvReleaseQr words={words} /> : <TvUpdateMark security={release.security} />}
      <div style={{ width: TV_MAIN, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>
        <UpdateContent release={release} source={qr ? null : 'play'} words={words} />
        <div style={{ display: 'flex', gap: 12 }}>
          {qr ? (
            <BtnSecondary label={words.close} state="focus" />
          ) : (
            <>
              <BtnSecondary label={words.update} state={focus === 'verb' ? 'focus' : 'calm'} />
              <BtnSecondary label={words.later} state={focus === 'cancel' ? 'focus' : 'calm'} />
            </>
          )}
        </div>
      </div>
    </TvScreen>
  );
}

// ── About's row ──

// The row's states: its second line and its control. Up to date and the failure read after a check, the daily one or
// a tap; Checking holds Check now disabled; a newer version reads its number, the security fix in warning-fg, and the
// control opens the window again; with the daily check off and no check since the app started, the row says so.
const UPDATE_ROW = {
  current: { line: 'Up to date', control: 'Check now' },
  checking: { line: 'Checking…', control: 'Check now', busy: true },
  available: { line: '1.4.0 is available', tone: 'var(--fg)', control: "What's new" },
  security: { line: '1.4.1 fixes a security issue', tone: 'var(--warning-fg)', control: "What's new" },
  failed: { line: "Couldn't reach GitHub", tone: 'var(--danger-fg)', control: 'Check now' },
  off: { line: 'Automatic checks off', control: 'Check now' },
};

// About's first block: one F19 row — download, «App updates», the state as its second line, and the control at the
// right: F1 secondary 32 on the desktop (the row 48), compact on the phone (the row 56). «App updates» is the name of
// the one switch in Settings › Notifications (K46), so the row and the switch read as one thing.
function UpdateRow({ state = 'current', density }) {
  const look = UPDATE_ROW[state];
  const phone = density !== 'desktop';
  return (
    <SettingsGroup>
      <SettingsGroupRow
        density={density}
        icon="download"
        label="App updates"
        description={look.line}
        tone={look.tone}
        control={<BtnSecondary label={look.control} size={phone ? 'compact' : undefined} state={look.busy ? 'disabled' : 'calm'} />}
      />
    </SettingsGroup>
  );
}

// The TV's row, first in About's plain list: a remote has no button in a row, so the row is the action — «Check for
// updates», OK checks, and with a newer version found OK opens the window's screen; the state is its second line.
function TvUpdateRow({ state = 'current', focus = false }) {
  const look = UPDATE_ROW[state];
  const opens = look.control === "What's new";
  return (
    <TvListRow on={focus}>
      <SettingsGroupRow density="desktop" icon="download" label="Check for updates" description={look.line} tone={look.tone} trail={opens ? 'link' : undefined} />
    </TvListRow>
  );
}

// ── K47: the specimens ──

const updateStage = (node, width = 390, height = 560) => (
  <Stage width={width} height={height}>
    {node}
  </Stage>
);

XP.specs.K47 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Окно «новая версия» — раз, когда ежедневная проверка нашла новее; Update по источнику установки, Later · proposal B-0149</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="APK с GitHub — Update открывает выпуск">{updateStage(<UpdateWindow />)}</Specimen>
      <Specimen caption="из Google Play — Update открывает страницу в Play">{updateStage(<UpdateWindow source="play" />)}</Specimen>
      <Specimen caption="исправление безопасности — тон warning, без primary">{updateStage(<UpdateWindow release={RELEASES.security} source="play" />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Строка About — первая, своим блоком; её состояния</span>
    <SpecGrid
      columns={['телефон', 'desktop']}
      labelWidth={150}
      align="start"
      rows={Object.keys(UPDATE_ROW).map((state) => ({
        label: state,
        cells: [
          <div style={{ width: 358 }}>
            <UpdateRow state={state} />
          </div>,
          <div data-platform="desktop" style={{ width: 480 }}>
            <UpdateRow state={state} density="desktop" />
          </div>,
        ],
      }))}
    />
    <span style={SPEC_HEAD}>Переключатель — один, в Settings › Notifications (K46)</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · секция K46 (UM9): App updates — первая строка">{updateStage(<div style={{ padding: 16 }}><NotificationsSection /></div>, 390, 212)}</Specimen>
      <Specimen caption="выключен — строка About говорит об этом">{updateStage(<div style={{ padding: 16 }}><UpdateRow state="off" /></div>, 390, 88)}</Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K47-app-update.rules.md')} />
  </Spec>
);

Object.assign(window, {
  UPDATE_INSTALLED,
  UPDATE_WORDS,
  UPDATE_NOTES_BUDGET,
  RELEASES,
  UPDATE_TARGET,
  InstalledLine,
  UpdateNotes,
  UpdateContent,
  UpdateWindow,
  TvReleaseQr,
  TvUpdateMark,
  TvUpdateScreen,
  UPDATE_ROW,
  UpdateRow,
  TvUpdateRow,
});
