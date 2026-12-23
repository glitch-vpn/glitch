// Area: settings | K17 · Geo files: the Geo files row that expands in place and a geodat's states. Its rules:
// K17-geo-files.rules.md.

const GEO_FILES = {
  geoip: { name: 'Geoip.dat', url: 'https://github.com/v2fly/geoip/releases/latest/download/geoip.dat' },
  geosite: { name: 'Geosite.dat', url: 'https://github.com/v2fly/domain-list-community/releases/latest/download/dlc.dat' },
};

const META_LINE = { display: 'flex', alignItems: 'center', gap: 12, minHeight: 16 };

// The line under the URL: what the file is doing on the left in body-s, its size on the right in code-s.
// state: missing | loaded | downloading | failed.
// The bar's 4 line is reserved in every state, so the status line does not move when a download starts
// or ends.
function GeodatStatus({ state, updated = '02.08.2026 14:01', size = '32 MB', done = 12, total = 32 }) {
  const text = {
    missing: GEO_FILE_STATE.missing,
    loaded: { text: `Updated ${updated}`, style: SET_DESCRIPTION },
    downloading: GEO_FILE_STATE.downloading,
    failed: GEO_FILE_STATE.failed,
  }[state];
  const amount = { loaded: size, downloading: `${done} MB / ${total} MB` }[state];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      <div style={{ height: 4, borderRadius: 999, background: state === 'downloading' ? 'var(--surface3)' : 'transparent', overflow: 'hidden' }}>
        {state === 'downloading' && (
          <div style={{ width: `${(done / total) * 100}%`, height: '100%', borderRadius: 999, background: 'var(--accent-green)' }} />
        )}
      </div>
      <div style={META_LINE}>
        <span style={{ ...text.style, flex: 1, ...ONE_LINE }}>{text.text}</span>
        {amount && <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{amount}</span>}
      </div>
    </div>
  );
}

// geodat-settings, with no card of its own: a header line — the file's name in row-title and the refresh,
// an F1 ghost icon-btn (reset; 28 on the desktop, 32 on the phone) at the right edge that turns into its
// loader while the file downloads; 8 under it the URL in the F2 config field across the full width,
// wrapping over as many 20 lines as the address needs and never cut (no message line, the status takes
// its place); then the status line. It stands in the Geo files row's opened content, on the desktop page
// and in the phone's F19 row alike. `builtIn`: no address was set — the user's group with its field
// emptied, or a provider's group whose profile names none — so the file comes from the built-in address:
// the field is empty and shows that address as its placeholder, muted-fg, wrapped at its tokens like a
// value.
function Geodat({ file = 'geoip', state = 'missing', builtIn = false, ...status }) {
  const { name, url } = GEO_FILES[file];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <div style={{ minHeight: 'var(--icon-btn)', display: 'flex', alignItems: 'center', gap: 12 }}>
        <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{name}</span>
        <span title="Refresh" style={{ display: 'flex' }}>
          <IconBtn icon="reset" state={state === 'downloading' ? 'loading' : 'calm'} />
        </span>
      </div>
      {builtIn ? (
        <Field type="config" value="" placeholder={breakAtTokens(url)} messageLine={false} />
      ) : (
        <Field type="config" value={url} messageLine={false} />
      )}
      <GeodatStatus state={state} {...status} />
    </div>
  );
}

const GEO_FILES_ROW = { icon: 'public', title: 'Geo files' };

// What the row holds: «Downloading…» while either file is coming, «Not downloaded yet» while either is missing, else
// «Updated» with the older of the two dates.
const GEO_FILES_VALUE = { downloading: GEO_FILE_STATE.downloading.text, missing: GEO_FILE_STATE.missing.text, loaded: 'Updated 02.08.2026 14:01' };

// Geo files (advanced and the phone): a row of the selected group's section that opens its panel. Desktop:
// K16's DisclosureRow with the value before › 12. Phone (`phone`): an F19 row of the group's block, the
// value as its second line. The two geodats stand in the panel (GeoFilesBody).
function GeoFilesRow({ phone = false, value = GEO_FILES_VALUE.loaded }) {
  if (phone) return <SettingsGroupRow icon={GEO_FILES_ROW.icon} label={GEO_FILES_ROW.title} value={value} trail="link" />;
  return <DisclosureRow icon={GEO_FILES_ROW.icon} title={GEO_FILES_ROW.title} kind="link" value={value} />;
}

// The panel's body: geoip over geosite 24 apart, each a header, the field and the status.
function GeoFilesBody({ geoip = 'loaded', geosite = 'downloading' }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <Geodat file="geoip" state={geoip} />
      <Geodat file="geosite" state={geosite} />
    </div>
  );
}

// The F6 sheet without × on the phone and the F12 drawer on the desktop, titled with the row's label. A
// field commits on losing focus and the refresh acts at once, so the panel has no footer.
function GeoFilesSheet(props) {
  return (
    <Sheet title={GEO_FILES_ROW.title} icon={GEO_FILES_ROW.icon} close={false} maxHeight={PHONE_SHEET_MAX}>
      <GeoFilesBody {...props} />
    </Sheet>
  );
}

function GeoFilesDrawer(props) {
  return (
    <RightDrawer title={GEO_FILES_ROW.title}>
      <GeoFilesBody {...props} />
    </RightDrawer>
  );
}

const GEO_STATES = ['missing', 'loaded', 'downloading', 'failed'];
const GEO_CAPTION = { missing: 'not downloaded', loaded: 'loaded', downloading: 'downloading', failed: 'did not download' };

XP.specs.K17 = () => (
  <Spec>
    <SpecGrid
      columns={GEO_STATES.map((s) => GEO_CAPTION[s])}
      labelWidth={96}
      align="start"
      gap="16px 24px"
      rows={[
        { label: 'desktop', cells: GEO_STATES.map((s) => <Stage platform="desktop" width={360} padding={16}><Geodat state={s} /></Stage>) },
        { label: 'phone', cells: GEO_STATES.map((s) => <Stage width={360} padding={12} style={SET_SURFACE}><Geodat state={s} /></Stage>) },
        {
          label: 'built-in address · desktop',
          cells: GEO_STATES.map((s) => <Stage platform="desktop" width={360} padding={16}><Geodat state={s} builtIn /></Stage>),
        },
      ]}
    />
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Geo files, desktop advanced — a row with a value; Split tunneling under the pointer">
        {desktopStageFor(ROUTING_RIGHT_ADVANCED + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <SplitTunnelingLink />
            <GeoFilesRow />
            <GeoFilesRow value={GEO_FILES_VALUE.missing} />
            <GeoFilesRow value={GEO_FILES_VALUE.downloading} />
          </div>
        ))}
      </Specimen>
      <Specimen caption="Geo files, phone — F19 block rows: Split tunneling, Geo files with the value on a second line">
        {stageFor(PHONE_COLUMN + 32, (
          <SettingsGroup>
            <SplitTunnelingLink phone />
            <GeoFilesRow phone />
          </SettingsGroup>
        ))}
      </Specimen>
      <Specimen caption="Geo files · the panel's body — geoip loaded, geosite downloading; a drawer of 504 on the desktop and a sheet on the phone, no card">
        {desktopStageFor(SET_DRAWER_BODY + 24, <GeoFilesBody />, 12)}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K17-geo-files.rules.md')} />
  </Spec>
);

Object.assign(window, {
  GEO_FILES,
  GeodatStatus,
  Geodat,
  GEO_FILES_VALUE,
  GeoFilesRow,
  GeoFilesSheet,
  GeoFilesDrawer,
});
