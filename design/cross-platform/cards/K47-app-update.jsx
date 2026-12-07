// Area: settings | K47 · App updates: the «new version» window the daily check opens once — the version, the release's
// own notes in the user's language, Update by the install's source and Later — and its security variant; About's
// row with Check now and its states; the TV's screen. The GitHub build on Android updates itself: Update downloads the
// release's APK and hands it to Android's installer, after Android's leave to install from the app the first time
// (approved 2026-12-04, B-0149, as is the rest). Its rules: K47-app-update.rules.md.

// ── The release, as release.json gives it ──

// The running version, as About's versions read it (VERSIONS).
const UPDATE_INSTALLED = '1.0.1';

// What the window says around the notes, by locale: drafts until the copywriter. «Update» is the action K46's notice
// carries; the line under the notes names where it leads, the consequence F13 asks a dialog to name, and while the
// GitHub build updates itself the same line is the download's state.
const UPDATE_WORDS = {
  en: {
    installed: 'Installed',
    later: 'Later',
    update: 'Update',
    close: 'Close',
    security: 'This version fixes a security issue.',
    opens: { play: 'Opens Google Play.', release: 'Opens the release on GitHub.', download: (size) => `Downloads ${size} MB, then Android asks to install it.` },
    scan: "Scan with your phone's camera",
    cancel: 'Cancel',
    install: 'Install',
    tryAgain: 'Try again',
    openRelease: 'Open release',
    openSettings: 'Open settings',
    disconnects: 'The VPN pauses during the install and reconnects by itself.',
    failed: { network: 'No connection. The download stopped.', damaged: 'The file arrived damaged and was deleted.', refused: "Android didn't install the update." },
    allow: { title: 'Allow installs from Glitch VPN', line: 'Android asks once. Turn on Allow from this source, then come back.' },
    tvAllow: { line: 'Android installs updates only from apps you allow.', steps: 'Open settings, turn on Glitch VPN, then press Back.', where: 'If settings do not open', path: 'Settings › Device Preferences › Security & restrictions › Unknown sources' },
  },
  ru: {
    installed: 'Установлена',
    later: 'Позже',
    update: 'Обновить',
    close: 'Закрыть',
    security: 'Эта версия исправляет уязвимость.',
    opens: { play: 'Откроется Google Play.', release: 'Откроется выпуск на GitHub.', download: (size) => `Скачает ${size} МБ, затем Android предложит установить.` },
    scan: 'Наведите камеру телефона',
  },
  de: {
    installed: 'Installiert',
    later: 'Später',
    update: 'Aktualisieren',
    close: 'Schließen',
    security: 'Diese Version behebt eine Sicherheitslücke.',
    opens: { play: 'Öffnet Google Play.', release: 'Öffnet die Version auf GitHub.', download: (size) => `Lädt ${size} MB, dann fragt Android, ob installiert wird.` },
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
// whose notes have no Russian, read in a Russian app (English is the fallback). `size`: the APK's, in MB, which
// release.json gives beside its SHA-256 for the GitHub build's download.
const RELEASES = {
  plain: { version: '1.4.0', size: 31, notes: PLAIN_NOTES },
  security: {
    version: '1.4.1',
    size: 31,
    security: true,
    notes: ['Subscriptions are read with stricter limits, so a crafted answer cannot reach files outside the app.', 'Auto picks the fastest server sooner after a network change.'],
  },
  empty: { version: '1.4.0', size: 31, notes: [] },
  long: {
    version: '1.4.0',
    size: 31,
    lang: 'de',
    notes: [
      'Auto wählt nach einem Netzwechsel schneller den schnellsten Server.',
      'Ein langsames Abonnement hält die Aktualisierung der anderen nicht mehr auf.',
      'Split Tunneling findet auch Apps, die in einem Arbeitsprofil installiert sind.',
      'Der Routing Inspector zeigt die Regel, die eine Verbindung gelenkt hat.',
      'Behoben: Nach dem Ruhezustand verband sich die App manchmal nicht neu.',
    ],
  },
  fallback: { version: '1.4.0', size: 31, lang: 'ru', notesLang: 'en', notes: PLAIN_NOTES },
};

// Where Update leads, by the install's source: a Play install opens the app's page in Play (and is told only of a
// version release.json says Play offers); the GitHub build on Android downloads the release's APK and hands it to
// Android's installer; the Windows installer opens the release.
const UPDATE_TARGET = { play: 'play', apk: 'download', windows: 'release' };

// The window's steps while the GitHub build updates itself. The window keeps its place and its
// notes: only the line over the buttons, the way out and the verb change. offer: the version as found; downloading:
// K17's bar in that line, Later becomes Cancel and Update waits disabled; install: the APK is downloaded and its hash
// checked, Android's installer is up over the window, and Install opens it again if it was dismissed; the failures:
// the line in danger-fg, and the verb tries again — or, where Android refused the APK, opens the release instead.
const UPDATE_STEPS = {
  offer: { cancel: 'later', verb: 'update' },
  downloading: { cancel: 'cancel', verb: 'update', verbState: 'disabled' },
  install: { cancel: 'later', verb: 'install' },
  network: { cancel: 'later', verb: 'tryAgain', failure: 'network' },
  damaged: { cancel: 'later', verb: 'tryAgain', failure: 'damaged' },
  refused: { cancel: 'later', verb: 'openRelease', failure: 'refused' },
};

// How far the sample download has come, in MB.
const UPDATE_DOWNLOADED = 12;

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

// The line over the buttons: where Update leads in body-s muted-fg; while the GitHub build updates itself, the
// download's state there — K17's bar with the megabytes, while connected the install's pause and the app's own
// reconnection after it, a failure in danger-fg.
function UpdateStatusLine({ release, source, step, connected, words }) {
  const muted = { ...T.bodyS, color: 'var(--muted-fg)' };
  const look = UPDATE_STEPS[step];
  if (look.failure) return <span style={{ ...T.bodyS, color: 'var(--danger-fg)' }}>{words.failed[look.failure]}</span>;
  if (step === 'downloading') return <GeodatStatus state="downloading" done={UPDATE_DOWNLOADED} total={release.size} />;
  if (step === 'install') return connected ? <span style={muted}>{words.disconnects}</span> : null;
  if (!source) return null;
  const opens = words.opens[UPDATE_TARGET[source]];
  return <span style={muted}>{typeof opens === 'function' ? opens(release.size) : opens}</span>;
}

// What the window carries under its title: the security fix's F5 warning, the installed version, the notes,
// and last, over the buttons, the status line — or `status` in its place (K51's line while the tunnel will not come
// back by itself, B-0672, a proposal).
function UpdateContent({ release, source, step = 'offer', connected = false, status, words }) {
  return (
    <>
      {release.security && <ContentWarning text={words.security} />}
      <InstalledLine words={words} />
      <UpdateNotes notes={release.notes} lang={release.notesLang || release.lang} />
      {status || <UpdateStatusLine release={release} source={source} step={step} connected={connected} words={words} />}
    </>
  );
}

// The «new version» window: F13's news kind (the title says what came, the verb F1 secondary), download on surface2;
// the security fix takes the warning tone — shield_lock in warning-mark on accent-bg-yellow — and F5's warning. Later is
// the way out at the left, Update at the right; the scrim, Esc and Back are Later too — Cancel while it downloads.
// `form`: phone, tablet, desktop. `step`: the GitHub build's self-update (UPDATE_STEPS).
function UpdateWindow({ release = RELEASES.plain, source = 'apk', form = 'phone', focus = null, step = 'offer', connected = false, status }) {
  const words = UPDATE_WORDS[release.lang || 'en'];
  const look = UPDATE_STEPS[step];
  return (
    <Dialog
      news
      tone={release.security ? 'warning' : 'neutral'}
      icon={release.security ? 'shield_lock' : 'download'}
      title={`Glitch VPN ${release.version}`}
      cancel={words[look.cancel]}
      verb={words[look.verb]}
      verbState={look.verbState}
      desktop={form === 'desktop'}
      tablet={form === 'tablet'}
      focus={focus}
    >
      <UpdateContent release={release} source={source} step={step} connected={connected} status={status} words={words} />
    </Dialog>
  );
}

// The first update the GitHub build installs: Android installs an APK only from an app the user allowed, so the
// window turns to this step before the download, and Open settings opens Android's page for the app (Install unknown
// apps). Back from there with the leave given, the download starts by itself; without it, the window is back at its
// Update and says nothing more. F13's news kind, neutral: settings on surface2, the verb F1 secondary as Update's.
function UpdateAllowWindow({ form = 'phone' }) {
  const words = UPDATE_WORDS.en;
  return (
    <Dialog news tone="neutral" icon="settings" title={words.allow.title} cancel={words.cancel} verb={words.openSettings} tablet={form === 'tablet'}>
      <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{words.allow.line}</span>
    </Dialog>
  );
}

// ── Android's own screens for the install ──

// The system's chrome, not the app's, as K45 draws Android's dialogs: Android's geometry and type on the theme's
// tokens only, so the frame reads in each theme. Its words are Android's (AOSP, Android 10–15).

// The app's mark as Android lists it: the launcher icon, the glitch mark on the dark plate.
function AndroidAppMark({ size = 40 }) {
  return (
    <span style={{ width: size, height: size, borderRadius: 999, background: 'var(--main-dark-theme)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
      <Icon name="glitch_icon" size={Math.round(size * 0.5)} color="var(--accent-green)" />
    </span>
  );
}

// Material's switch, Android's own: a 52 × 32 track, the thumb 24 when on, 16 when off.
function AndroidSwitch({ on = true }) {
  return (
    <span
      style={{
        width: 52,
        height: 32,
        boxSizing: 'border-box',
        borderRadius: 999,
        flexShrink: 0,
        background: on ? 'var(--accent-blue-fg)' : 'var(--surface3)',
        boxShadow: on ? 'none' : ring('var(--muted-fg)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: on ? 'flex-end' : 'flex-start',
        padding: on ? 4 : 8,
      }}
    >
      <span style={{ width: on ? 24 : 16, height: on ? 24 : 16, borderRadius: 999, background: on ? 'var(--bg)' : 'var(--muted-fg)' }} />
    </span>
  );
}

// Settings › Apps › Glitch VPN › Install unknown apps, where Open settings lands: the switch turned on.
function AndroidInstallUnknownApps({ on = true }) {
  return (
    <div style={{ ...FILL, fontFamily: ANDROID_FONT }}>
      <IosStatusBar />
      <div style={{ height: 64, flexShrink: 0, display: 'flex', alignItems: 'center', padding: '0 16px' }}>
        <Icon name="arrow_back" size={24} color="var(--fg)" />
      </div>
      <span style={{ padding: '8px 24px 24px', fontSize: 32, lineHeight: '40px' }}>Install unknown apps</span>
      <div style={{ display: 'flex', alignItems: 'center', gap: 16, padding: '8px 24px 24px' }}>
        <AndroidAppMark />
        <div style={{ display: 'flex', flexDirection: 'column' }}>
          <span style={{ fontSize: 18, lineHeight: '24px' }}>Glitch VPN</span>
          <span style={{ fontSize: 14, lineHeight: '20px', color: 'var(--muted-fg)' }}>{UPDATE_INSTALLED}</span>
        </div>
      </div>
      <div style={{ margin: '0 16px', padding: '16px 16px 16px 24px', borderRadius: 999, background: 'var(--surface2)', display: 'flex', alignItems: 'center', gap: 16 }}>
        <span style={{ flex: 1, fontSize: 18, lineHeight: '24px' }}>Allow from this source</span>
        <AndroidSwitch on={on} />
      </div>
      <div style={{ display: 'flex', gap: 16, padding: '24px 24px 0' }}>
        <Icon name="info" size={20} color="var(--muted-fg)" style={{ flexShrink: 0 }} />
        <span style={{ fontSize: 14, lineHeight: '20px', color: 'var(--muted-fg)' }}>
          Your phone and personal data are more vulnerable to attack by unknown apps. By installing apps from this source, you agree that you are responsible for any damage to your phone or loss of data that may result from their use.
        </span>
      </div>
    </div>
  );
}

// Android's installer, over the window at its Install step: the app's mark and name, the question, Cancel and Update.
function AndroidUpdatePrompt() {
  return (
    <AndroidDialog
      title="Glitch VPN"
      note={
        <span style={{ display: 'flex', alignItems: 'center', gap: 12, fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' }}>
          <AndroidAppMark size={32} />
          Do you want to update this app?
        </span>
      }
      actions={['Cancel', 'Update']}
    />
  );
}

// ── The TV ──

// The QR's side on the TV, 200 (250 dp at the stage's 1.25): K34's code size, readable across a room. It stands where
// Android refused the APK (another key signed the installed app): a TV has no browser to open the release in.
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
// D-pad on Update. Installed from Play, Update opens Play, which Android TV has; the GitHub build downloads and installs
// as on the phone, through the same steps. Where Android refused the APK, the release's QR stands
// in the lead column in the mark's place, for a phone, and the one button is Close.
function TvUpdateScreen({ release = RELEASES.plain, source = 'play', step = 'offer', focus = 'verb', connected = false, status }) {
  const words = UPDATE_WORDS[release.lang || 'en'];
  const look = UPDATE_STEPS[step];
  const qr = step === 'refused';
  return (
    <TvScreen back="Home" title={`Glitch VPN ${release.version}`}>
      {qr ? <TvReleaseQr words={words} /> : <TvUpdateMark security={release.security} />}
      <div style={{ width: TV_MAIN, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>
        <UpdateContent release={release} source={source} step={step} connected={connected} status={status} words={words} />
        <div style={{ display: 'flex', gap: 12 }}>
          {qr ? (
            <BtnSecondary label={words.close} state="focus" />
          ) : (
            <>
              <BtnSecondary label={words[look.verb]} state={focus === 'verb' ? 'focus' : look.verbState || 'calm'} />
              <BtnSecondary label={words[look.cancel]} state={focus === 'cancel' ? 'focus' : 'calm'} />
            </>
          )}
        </div>
      </div>
    </TvScreen>
  );
}

// The TV's first update from the GitHub build: the leave to install, a screen of its own in the window's place, the
// settings mark in the lead column. Open settings opens Android TV's page for the app; a TV's settings are deep and
// differ by maker, so the path stays on the screen under the steps, in code-s, for the TV whose settings do not open
// on the page. Back from there with the leave given, the download starts by itself.
function TvAllowInstalls({ focus = 'verb', overlay }) {
  const words = UPDATE_WORDS.en;
  return (
    <TvScreen back="Home" title={words.allow.title} overlay={overlay}>
      <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', justifyContent: 'center' }}>
        <span style={{ width: 56, height: 56, borderRadius: 12, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name="settings" size={32} color="var(--fg)" />
        </span>
      </div>
      <div style={{ width: TV_MAIN, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>
        <span style={{ ...T.title, color: 'var(--fg)' }}>{words.tvAllow.line}</span>
        <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{words.tvAllow.steps}</span>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
          <span style={{ ...T.labelS, color: 'var(--muted-fg)' }}>{words.tvAllow.where}</span>
          <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{words.tvAllow.path}</span>
        </div>
        <div style={{ display: 'flex', gap: 12 }}>
          <BtnSecondary label={words.openSettings} state={focus === 'verb' ? 'focus' : 'calm'} />
          <BtnSecondary label={words.cancel} state={focus === 'cancel' ? 'focus' : 'calm'} />
        </div>
      </div>
    </TvScreen>
  );
}

// Android TV's own page for it, the side panel its settings open in over the app: Unknown sources, the apps that may
// install, the D-pad on Glitch VPN, turned on. The system's chrome on the theme's tokens, Android's words.
const TV_UNKNOWN_SOURCES = [
  { name: 'Glitch VPN', on: true, focus: true },
  { name: 'TV Bro', on: false },
  { name: 'Files', on: false },
];

function TvUnknownSourcesPanel() {
  return (
    <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', fontFamily: ANDROID_FONT }}>
      <div
        style={{
          position: 'absolute',
          top: 0,
          right: 0,
          bottom: 0,
          width: 300,
          boxSizing: 'border-box',
          padding: '40px 0',
          background: 'var(--surface2)',
          color: 'var(--fg)',
          display: 'flex',
          flexDirection: 'column',
          gap: 4,
        }}
      >
        <span style={{ padding: '0 24px 4px', fontSize: 12, lineHeight: '16px', color: 'var(--muted-fg)' }}>Security & restrictions</span>
        <span style={{ padding: '0 24px 20px', fontSize: 22, lineHeight: '28px' }}>Unknown sources</span>
        {TV_UNKNOWN_SOURCES.map(({ name, on, focus }) => (
          <div
            key={name}
            style={{ margin: '0 12px', padding: '10px 12px', borderRadius: 8, background: focus ? 'var(--fg)' : 'transparent', color: focus ? 'var(--bg)' : 'var(--fg)', display: 'flex', alignItems: 'center', gap: 12 }}
          >
            {name === 'Glitch VPN' ? <AndroidAppMark size={24} /> : <AppIcon name={name} size={24} />}
            <span style={{ flex: 1, fontSize: 14, lineHeight: '20px' }}>{name}</span>
            <span
              style={{
                width: 32,
                height: 16,
                boxSizing: 'border-box',
                padding: 2,
                borderRadius: 999,
                background: on ? 'var(--accent-blue-fg)' : 'var(--muted-fg)',
                display: 'flex',
                alignItems: 'center',
                justifyContent: on ? 'flex-end' : 'flex-start',
              }}
            >
              <span style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--surface)' }} />
            </span>
          </div>
        ))}
      </div>
    </div>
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
    <span style={SPEC_HEAD}>Окно «новая версия» — раз, когда ежедневная проверка нашла новее; Update по источнику установки, Later · approved 2026-12-04 B-0149</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="из Google Play — Update открывает страницу в Play">{updateStage(<UpdateWindow source="play" />)}</Specimen>
      <Specimen caption="установщик Windows — Update открывает выпуск">{updateStage(<UpdateWindow source="windows" />)}</Specimen>
      <Specimen caption="исправление безопасности — тон warning, без primary">{updateStage(<UpdateWindow release={RELEASES.security} source="play" />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Сборка GitHub на Android обновляется сама — строка над кнопками держит состояние · approved 2026-12-04 B-0149</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="Update скачивает, затем установщик Android">{updateStage(<UpdateWindow />)}</Specimen>
      <Specimen caption="в первый раз — разрешение Android ставить из приложения">{updateStage(<UpdateAllowWindow />)}</Specimen>
      <Specimen caption="загрузка — полоса K17, Cancel, Update disabled">{updateStage(<UpdateWindow step="downloading" />)}</Specimen>
      <Specimen caption="скачано и проверено — установщик Android поверх, Install открывает его снова">{updateStage(<UpdateWindow step="install" connected />)}</Specimen>
      <Specimen caption="сбой — строка в danger-fg, Try again">{updateStage(<UpdateWindow step="damaged" />)}</Specimen>
      <Specimen caption="Android отказал — Open release">{updateStage(<UpdateWindow step="refused" />)}</Specimen>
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
  UPDATE_STEPS,
  UPDATE_DOWNLOADED,
  InstalledLine,
  UpdateNotes,
  UpdateStatusLine,
  UpdateContent,
  UpdateWindow,
  UpdateAllowWindow,
  AndroidAppMark,
  AndroidSwitch,
  AndroidInstallUnknownApps,
  AndroidUpdatePrompt,
  TvReleaseQr,
  TvUpdateMark,
  TvUpdateScreen,
  TvAllowInstalls,
  TV_UNKNOWN_SOURCES,
  TvUnknownSourcesPanel,
  UPDATE_ROW,
  UpdateRow,
  TvUpdateRow,
});
