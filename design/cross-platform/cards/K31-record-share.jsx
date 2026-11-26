// Area: info | K31 · Share logs and connections: the preview of what leaves, Hide app names, Copy and Share, in a drawer and a
// sheet; the same container shows what a TV sent (K38). Its rules: K31-record-share.rules.md.

// ── K31: Share — a preview of what leaves, with app names or without ──

// A sample record's text marks what RecordRedactor changes on the way out: {ip:…} leaves as <ip>, {server:…}
// — a stored server's host — as <server>, and {app:…} — an app's package or executable — as it is, or as
// <app> with «Hide app names» on. The screen shows every part as it is.
const REDACTED_PART = /\{(ip|server|app):([^}]*)\}/g;
const asShown = (text) => text.replace(REDACTED_PART, '$2');
const asShared = (text, hideApps) => text.replace(REDACTED_PART, (_, kind, part) => (kind === 'app' && !hideApps ? part : `<${kind}>`));

// What leaves carries the time in UTC; the samples' device is three hours ahead of it.
const sharedTime = (time) => `2026-11-14T${String(Number(time.slice(0, 2)) - 3).padStart(2, '0')}${time.slice(2)}Z`;

// A Mihomo session — the engine is the log's component and a connection's engine. In its log an app is
// named in brackets after the connection's source and in a process rule: Windows names the executable,
// Android the package.
const SHARE_ENGINE = 'mihomo';
const SHARE_LOGS = {
  windows: [
    { time: '12:47:04.448', level: 'info', text: '[TCP] {ip:10.0.14.23}:50097({app:telegram.exe}) --> api.telegram.org:443 match ProcessName({app:telegram.exe}) using proxy' },
    { time: '12:47:04.512', level: 'info', text: '[UDP] {ip:10.0.14.23}:51314({app:telegram.exe}) --> {ip:149.154.167.51}:443 match ProcessName({app:telegram.exe}) using proxy' },
    { time: '12:47:04.766', level: 'info', text: '[TCP] {ip:10.0.14.23}:50112({app:chrome.exe}) --> netflix.com:443 match DomainSuffix(netflix.com) using proxy' },
    { time: '12:47:04.892', level: 'info', text: '[TCP] {ip:192.168.1.42}:61003({app:chrome.exe}) --> {ip:192.168.1.1}:80 match GeoIP(private) using DIRECT' },
    { time: '12:47:05.131', level: 'warning', text: '[TCP] dial proxy (match DomainSuffix/discord.gg) {ip:10.0.14.23}:50233({app:discord.exe}) --> gateway.discord.gg:443 error: dial tcp {server:198.51.100.61}:443: i/o timeout' },
    { time: '12:47:05.244', level: 'info', text: '[TCP] {ip:10.0.14.23}:50240({app:steam.exe}) --> store.steampowered.com:443 match ProcessName({app:steam.exe}) using DIRECT' },
    { time: '12:47:05.390', level: 'info', text: '[TCP] {ip:10.0.14.23}:50318({app:chrome.exe}) --> youtube.com:443 match GeoSite(youtube) using proxy' },
    { time: '12:47:05.640', level: 'info', text: '[TCP] {ip:10.0.14.23}:50421({app:chrome.exe}) --> doubleclick.net:443 match GeoSite(ads) using REJECT' },
  ],
  android: [
    { time: '12:47:04.448', level: 'info', text: '[TCP] {ip:172.19.0.1}:41862({app:org.telegram.messenger}) --> api.telegram.org:443 match ProcessName({app:org.telegram.messenger}) using proxy' },
    { time: '12:47:04.766', level: 'info', text: '[TCP] {ip:172.19.0.1}:41870({app:com.android.chrome}) --> netflix.com:443 match DomainSuffix(netflix.com) using proxy' },
    { time: '12:47:05.131', level: 'warning', text: '[TCP] dial proxy (match GeoSite/youtube) {ip:172.19.0.1}:41902({app:com.google.android.youtube}) --> youtube.com:443 error: dial tcp {server:198.51.100.61}:443: i/o timeout' },
    { time: '12:47:05.244', level: 'info', text: '[TCP] {ip:172.19.0.1}:41915({app:com.weather.tracker}) --> api.weather.example:443 match ProcessName({app:com.weather.tracker}) using DIRECT' },
    { time: '12:47:05.390', level: 'info', text: '[TCP] {ip:172.19.0.1}:41933({app:com.google.android.youtube}) --> youtube.com:443 match GeoSite(youtube) using proxy' },
    { time: '12:47:05.640', level: 'info', text: '[TCP] {ip:172.19.0.1}:41940({app:com.android.chrome}) --> doubleclick.net:443 match GeoSite(ads) using REJECT' },
  ],
};

// A Mihomo session's connections; a process rule names the app.
const shareConnection = (time, network, host, source, outbound, rule) => ({ time, network, host, source, inbound: 'tun', outbound, rule, status: 'accepted' });
const SHARE_CONNECTIONS = {
  windows: [
    shareConnection('12:47:04.448', 'udp', 'api.telegram.org:443', '10.0.14.23:51314', 'proxy-2', 'ProcessName {app:telegram.exe}'),
    shareConnection('12:47:04.766', 'tcp', 'netflix.com:443', '10.0.14.23:50097', 'proxy', 'Domain netflix.com'),
    shareConnection('12:47:04.810', 'tcp', 'store.steampowered.com:443', '10.0.14.23:50112', 'proxy-2', 'ProcessName {app:steam.exe}'),
    shareConnection('12:47:04.892', 'tcp', '192.168.1.1:80', '192.168.1.42:61003', 'direct', 'GeoIP private'),
    shareConnection('12:47:04.955', 'tcp', 'gateway.discord.gg:443', '10.0.14.23:50140', 'proxy', 'ProcessName {app:discord.exe}'),
    shareConnection('12:47:05.018', 'tcp', 'twitter.com:443', '192.168.1.42:59330', 'proxy', 'GeoSite twitter'),
    shareConnection('12:47:05.244', 'tcp', 'registry.npmjs.org:443', '192.168.1.42:60477', 'direct', 'Domain npmjs.org'),
    shareConnection('12:47:05.390', 'tcp', 'youtube.com:443', '10.0.14.23:50318', 'proxy', 'GeoSite youtube'),
    shareConnection('12:47:05.640', 'tcp', 'doubleclick.net:443', '10.0.14.23:50421', 'block', 'GeoSite ads'),
    shareConnection('12:47:05.771', 'tcp', 'github.com:443', '192.168.1.42:60511', 'proxy', 'Match'),
  ],
  android: [
    shareConnection('12:47:04.448', 'udp', 'api.telegram.org:443', '172.19.0.1:52011', 'proxy-2', 'ProcessName {app:org.telegram.messenger}'),
    shareConnection('12:47:04.766', 'tcp', 'netflix.com:443', '172.19.0.1:41870', 'proxy', 'Domain netflix.com'),
    shareConnection('12:47:05.244', 'tcp', 'api.weather.example:443', '172.19.0.1:41915', 'direct', 'ProcessName {app:com.weather.tracker}'),
    shareConnection('12:47:05.390', 'tcp', 'youtube.com:443', '172.19.0.1:41933', 'proxy', 'ProcessName {app:com.google.android.youtube}'),
    shareConnection('12:47:05.640', 'tcp', 'doubleclick.net:443', '172.19.0.1:41940', 'block', 'GeoSite ads'),
    shareConnection('12:47:05.771', 'tcp', 'github.com:443', '172.19.0.1:41955', 'proxy', 'Match'),
  ],
};

// The rows as the Logs table and the Routing Inspector show them.
const logsOnScreen = (rows) => rows.map((r) => ({ time: r.time, level: r.level, component: SHARE_ENGINE, message: asShown(r.text) }));
const connectionsOnScreen = (rows) => rows.map((c) => ({ ...c, rule: asShown(c.rule) }));

// What leaves, as the app writes it, for either position of the switch: logs one line a record — the time in
// UTC, the level, the component and the message (the app's shareText); connections one line each — the time,
// status, engine, network, host and port, the inbound, the outbound as the core's tag and the rule in
// brackets, with no source (the app's connectionsShareText).
const logsShareText = (rows) => (hideApps) => rows.map((r) => `${sharedTime(r.time)} ${r.level} ${SHARE_ENGINE}: ${asShared(r.text, hideApps)}`).join('\n');
const connectionsShareText = (rows) => (hideApps) =>
  rows.map((c) => `${sharedTime(c.time)} ${c.status} ${SHARE_ENGINE} ${c.network} ${c.host} (${c.inbound}) -> ${c.outbound} [${asShared(c.rule, hideApps)}]`).join('\n');

// The title is K29's «Share»; «Hide app names» is a draft for the copywriter.
const RECORD_SHARE_TITLE = 'Share';
const HIDE_APP_NAMES = 'Hide app names';

// «Hide app names»: one F19 row — visibility_off, the label, the F3 toggler — that toggles from anywhere on
// it. Off when the container opens, never kept from the last share.
function HideAppNamesRow({ on = false, state = 'calm' }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow icon="visibility_off" label={HIDE_APP_NAMES} control={<Toggle on={on} state={state === 'hover' ? 'hover' : 'calm'} />} state={state} />
    </SettingsGroup>
  );
}

// The preview: K7's config editor holding exactly the text that leaves, read-only — the filled look, no
// caret and no message line.
function SharePreview({ text }) {
  return <Field type="config" editor state="filled" value={text} messageLine={false} />;
}

// Copy and Share: two F1 secondaries of equal width in the footer's row, gap 12. Copy confirms itself (F1
// «copied»), Share hands the text to the system's share sheet.
const SHARE_BUTTON = { flex: '1 0 0', minWidth: 0 };

function ShareActions({ copied = false }) {
  return (
    <>
      <BtnSecondary label="Copy" icon="copy" copied={copied} style={SHARE_BUTTON} />
      <BtnSecondary label="Share" icon="share" style={SHARE_BUTTON} />
    </>
  );
}

// What Share opens in Logs (K23) and the Routing Inspector (K24): the F12 drawer on the desktop, the F6 sheet
// without × on the phone, titled «Share». The body: «Hide app names» and, 12 under it, the preview, which
// follows the switch; the footer: Copy and Share. `textFor(hideApps)` is what leaves. In the sheet the body
// stops at what the 675 leaves under its chrome and the footer, so the preview gives way first; in the
// drawer at the window's bottom.
// What a TV sent (K38) opens in the same container: `title` names what came («Logs», «Routes») and `head`
// stands in the switch's place — the line naming the TV. The TV set Hide app names before it sent, so the row is not
// offered again here.
function RecordShare({ container = 'drawer', textFor, hideApps = false, copied = false, title = RECORD_SHARE_TITLE, head = <HideAppNamesRow on={hideApps} />, icon }) {
  const sheet = container === 'sheet';
  const body = (
    <div style={{ flex: '0 1 auto', minHeight: 0, maxHeight: sheet ? `calc(${PHONE_SHEET_MAX - SHEET_CHROME}px - ${SHEET_FOOTER})` : undefined, display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {head}
      <SharePreview text={textFor(hideApps)} />
    </div>
  );
  const footer = <ShareActions copied={copied} />;
  if (sheet) {
    return (
      <Sheet title={title} icon={icon} close={false} maxHeight={PHONE_SHEET_MAX} footer={footer}>
        {body}
      </Sheet>
    );
  }
  return (
    <RightDrawer title={title} footer={footer}>
      {body}
    </RightDrawer>
  );
}

const SHARE_DRAWER_STAGE = { width: 536, height: 640 };
const SHARE_SHEET_STAGE = { width: 390, height: 720 };

XP.specs.K31 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="дровер F12 · Logs, Mihomo на Windows — Hide app names выкл (по умолчанию): имена процессов уходят как на экране">
        <Stage platform="desktop" {...SHARE_DRAWER_STAGE}>
          <RecordShare textFor={logsShareText(SHARE_LOGS.windows)} />
        </Stage>
      </Specimen>
      <Specimen caption="то же · вкл — имена уходят как <app>, остальная редактура та же; Copy только что нажата: copy → check">
        <Stage platform="desktop" {...SHARE_DRAWER_STAGE}>
          <RecordShare textFor={logsShareText(SHARE_LOGS.windows)} hideApps copied />
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="шторка F6 без × · Routing Inspector, Mihomo на Android — выкл: пакет в правиле ProcessName">
        <Stage {...SHARE_SHEET_STAGE}>
          <RecordShare container="sheet" textFor={connectionsShareText(SHARE_CONNECTIONS.android)} />
        </Stage>
      </Specimen>
      <Specimen caption="то же · вкл — ProcessName <app>">
        <Stage {...SHARE_SHEET_STAGE}>
          <RecordShare container="sheet" textFor={connectionsShareText(SHARE_CONNECTIONS.android)} hideApps />
        </Stage>
      </Specimen>
      <Specimen caption="строка Hide app names (ЧЕРНОВИК) — выкл / вкл / под курсором">
        <Stage width={PHONE_COLUMN + 32} padding={16} style={{ background: 'var(--surface)' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <HideAppNamesRow />
            <HideAppNamesRow on />
            <HideAppNamesRow state="hover" />
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K31-record-share.rules.md')} />
  </Spec>
);

Object.assign(window, {
  SHARE_LOGS,
  SHARE_CONNECTIONS,
  logsOnScreen,
  connectionsOnScreen,
  logsShareText,
  connectionsShareText,
  HideAppNamesRow,
  SharePreview,
  ShareActions,
  RecordShare,
});
