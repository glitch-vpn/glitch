// Area: settings | K18 · Split tunneling: the rule type, an app's row, on Windows the running processes and a typed name, the
// picker's body in the drawer and the sheet. Its rules: K18-split-tunneling.rules.md.

// «Rule type»: which list the picked apps join, direct or proxy (never reject — VpnService cannot).
function RuleTypeRow({ selected = 'direct' }) {
  return (
    <div style={{ minHeight: 32, display: 'flex', alignItems: 'center', gap: 12 }}>
      <span style={{ ...SET_LABEL, flex: 1 }}>Rule type</span>
      <OutboundSelector options={APP_OUTBOUNDS} selected={selected} />
    </div>
  );
}

// routing-select-app's row, a list row: 56 on the phone and 48 on the desktop (LIST_ROW_TALL), padding
// 0 12, radius 8, no fill or ring at rest — hover surface2, pressed surface3: the app's icon, 32 (AppIcon),
// the name in row-title over the exe or package in code-s muted-fg, the F3 checkbox. Rows stand 8 apart on
// the phone and with no gap on the desktop. `conflict` names the opposite list that already holds the
// app: the row grows by one body-s line in warning-fg, «Moves from Through VPN»; checking it moves
// the app. `path` is a running process's (Windows): the whole path in place of the exe, on one line, cut
// at its start so the exe and its folder stay in view. With neither `id` nor `path` the row is a name the
// group holds that the open list has no row for — the name alone, one line (LIST_ROW).
function AppRow({ name, id, path, checked = false, conflict = null, state = 'default' }) {
  const detail = id || path;
  return (
    <div
      style={{
        boxSizing: 'border-box',
        padding: conflict ? '0 12px 8px' : '0 12px',
        borderRadius: 8,
        display: 'flex',
        flexDirection: 'column',
        minWidth: 0,
        flexShrink: 0,
        background: APP_ROW_TINT[state] || 'transparent',
      }}
    >
      <div style={{ height: detail ? LIST_ROW_TALL : LIST_ROW, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <AppIcon name={name} size={32} />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
          <span style={{ ...SET_LABEL, ...ONE_LINE }}>{name}</span>
          {id && <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...ONE_LINE }}>{id}</span>}
          {path && (
            <span style={PATH_LINE} title={path}>
              <bdi dir="ltr">{path}</bdi>
            </span>
          )}
        </div>
        <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Checkbox on={checked} />
        </span>
      </div>
      {conflict && <span style={{ ...SET_WARNING, ...ONE_LINE }}>{movesHere(conflict)}</span>}
    </div>
  );
}

const APP_ROW_TINT = { hover: 'var(--surface2)', pressed: 'var(--surface3)' };

// A path is cut at its start, not its end: the right-to-left box puts the ellipsis at the left, and the
// isolated left-to-right run keeps the path's own order.
const PATH_LINE = { ...T.codeS, color: 'var(--muted-fg)', ...ONE_LINE, direction: 'rtl', textAlign: 'left' };

// The search's offer of what was typed as a process (Windows), the last row of the list: a list row of one
// line (LIST_ROW), padding 0 12, radius 8, no fill at rest — hover surface2, pressed surface3; add 16 in
// the icon's 32 column, so the label lines up with the names, and «Use curl.exe» in row-title; no
// checkbox — it adds the name, which then stands first in the list, checked. DRAFT string.
function TypedProcessRow({ name, state = 'default' }) {
  return (
    <div
      style={{
        boxSizing: 'border-box',
        height: LIST_ROW,
        padding: '0 12px',
        borderRadius: 8,
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        minWidth: 0,
        flexShrink: 0,
        background: APP_ROW_TINT[state] || 'transparent',
      }}
    >
      <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="add" size={16} />
      </span>
      <span style={{ ...SET_LABEL, ...ONE_LINE, flex: 1 }}>{`Use ${name}`}</span>
    </div>
  );
}

// Where the Windows picker's rows come from: the installed apps, or what runs now. DRAFT strings.
const PROCESS_SOURCES = [
  { id: 'installed', label: 'Installed' },
  { id: 'running', label: 'Running' },
];

// The search's line on Windows: the F2 search across the rest, at least 200, and the K14 segmented
// «Installed | Running» raised to the line's 32, as the rules toolbar raises «Table | Text».
function ProcessSearchLine({ search, source }) {
  return (
    <div style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
      <Field type="search" placeholder="Search" value={search} state={search ? 'filled' : 'default'} style={{ flex: 1, minWidth: 200 }} />
      <Segmented options={PROCESS_SOURCES} selected={source} height="var(--control)" style={{ alignSelf: 'center' }} />
    </div>
  );
}

// The phone's search block: the F2 search across the full width, and under it, left-aligned with the
// field's edge, the F3 checkbox «Hide system apps» at the control's height (gap 12, as between the body's
// other children), on by default and not remembered. On, the list holds the apps a person can launch;
// off, every package.
function HideSystemAppsLine({ search, hideSystem = true }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <Field type="search" placeholder="Search" value={search} state={search ? 'filled' : 'default'} style={{ minWidth: 0 }} />
      <div style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', gap: 8 }}>
        <Checkbox on={hideSystem} />
        <span style={{ ...T.rowTitle, color: 'var(--fg)', whiteSpace: 'nowrap' }}>Hide system apps</span>
      </div>
    </div>
  );
}

// The picker's body, shared by the F12 drawer (Windows: «Choose processes») and the F6 sheet (Android:
// «Choose apps»): the rule type, the list's label, the search («Search»), the rows; gap 12, rows gap 8.
// `ruleType` null: the App step of Standard's «Add rule» — the search and the rows alone; the wizard's
// action picks the list. On Windows the search shares its line with «Installed | Running» (`source`), and
// `offer` is the typed name the list ends with, «Use curl.exe» (`offerState` its row's state). Android lists
// installed apps alone: no sources and no offer, and the search stands over «Hide system apps» (`hideSystem`).
function SplitTunnelingBody({ platform = 'windows', ruleType = 'direct', apps, search, source = 'installed', offer, offerState, hideSystem = true }) {
  const windows = platform === 'windows';
  const rows = apps || (windows ? (source === 'running' ? WINDOWS_RUNNING : WINDOWS_APPS) : ANDROID_APPS);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {ruleType && <RuleTypeRow selected={ruleType} />}
      {ruleType && <span style={SET_LABEL}>{windows ? 'Choose processes' : 'Choose apps'}</span>}
      {windows ? (
        <ProcessSearchLine search={search} source={source} />
      ) : (
        <HideSystemAppsLine search={search} hideSystem={hideSystem} />
      )}
      <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
        {rows.map((app) => (
          <AppRow key={app.path || app.id || app.name} {...app} />
        ))}
        {windows && offer && <TypedProcessRow name={offer} state={offerState} />}
      </div>
    </div>
  );
}

// The drawer's footer on Windows: «Browse…» opens the system's open-file dialog for programs (.exe), and
// the file's exe name joins the list as a typed one does. The phone sheet has none.
function SplitTunnelingFooter({ state = 'calm' }) {
  return (
    <div style={{ width: '100%', display: 'flex', justifyContent: 'center' }}>
      <BtnLink label="Browse…" state={state} />
    </div>
  );
}

XP.specs.K18 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="rule type — direct / proxy">
        {stageFor(PHONE_COLUMN + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <RuleTypeRow selected="direct" />
            <RuleTypeRow selected="proxy" />
          </div>
        ), 12, undefined)}
      </Specimen>
      <Specimen caption="app row · desktop — clear / checked / hover / already in Bypass VPN (rule type proxy)">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column' }}>
            <AppRow name="Telegram" id="telegram.exe" />
            <AppRow name="Google Chrome" id="chrome.exe" checked />
            <AppRow name="Steam" id="steam.exe" state="hover" />
            <AppRow name="Discord" id="discord.exe" conflict="direct" />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Windows — a running process (the path cut from the start) / a name the group holds / «Use curl.exe» and hover / Browse… and hover">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column' }}>
            <AppRow {...WINDOWS_RUNNING[4]} />
            <AppRow {...WINDOWS_RUNNING[1]} />
            <AppRow {...HELD_PROCESS} />
            <TypedProcessRow name="curl.exe" />
            <TypedProcessRow name="curl.exe" state="hover" />
            <div style={{ display: 'flex', gap: 24, padding: '12px 12px 0' }}>
              <BtnLink label="Browse…" />
              <BtnLink label="Browse…" state="hover" />
            </div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="the F12 drawer's body · Windows 504 — Choose processes, Installed, first a name the group holds; footer «Browse…»">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <SplitTunnelingBody apps={[HELD_PROCESS, ...WINDOWS_APPS]} />
            <SplitTunnelingFooter />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Windows · Running — what is running now">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <SplitTunnelingBody source="running" />
            <SplitTunnelingFooter />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Windows · curl.exe typed, nothing installed — «Use curl.exe»">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <SplitTunnelingBody search="curl.exe" apps={[]} offer="curl.exe" />
            <SplitTunnelingFooter />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="the F6 sheet's body · Android 358 — Choose apps, no footer">
        <Stage width={PHONE_COLUMN + 24} padding={12} style={SET_SURFACE}>
          <SplitTunnelingBody platform="android" />
        </Stage>
      </Specimen>
      <Specimen caption="phone · already in Bypass VPN — type proxy">
        <Stage width={PHONE_COLUMN + 24} padding={12} style={SET_SURFACE}>
          <SplitTunnelingBody
            platform="android"
            ruleType="proxy"
            apps={[ANDROID_APPS[0], { ...ANDROID_APPS[1], conflict: 'direct' }, ANDROID_APPS[2]]}
          />
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K18-split-tunneling.rules.md')} />
  </Spec>
);

Object.assign(window, {
  RuleTypeRow,
  AppRow,
  TypedProcessRow,
  PROCESS_SOURCES,
  ProcessSearchLine,
  HideSystemAppsLine,
  SplitTunnelingBody,
  SplitTunnelingFooter,
});
