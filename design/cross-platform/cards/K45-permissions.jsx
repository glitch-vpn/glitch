// Area: onboarding | K45 · The permission screens, each asked where it is needed and never as a step of the first run:
// the VPN disclosure right before Android's VPN consent at the first Connect (phone, tablet, TV; Google Play's
// VpnService rule) and at Kill switch's row (phone, tablet; #892), and the notifications' rationale before Android's notification prompt, with its shape after a
// refusal and the Settings row that stays; the VPN refused by Android or taken by another app, Battery usage after a stop
// by the system, Xiaomi's Autostart and the system's state at the head of Connection (approved 2026-12-09 B-0151). Android's and
// MIUI's own screens are drawn as the system's chrome. Its rules: K45-permissions.rules.md.

// ── The permission screens ──

// One shape for both, a screen of its own over Home with no top bar, as the first run's pages stand (K44): the mark,
// the title and the line centred, what the screen is about, what Android asks next in body-s muted-fg, and the actions
// pinned at the bottom.
function PermissionBody({ icon, title, line, next, children }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 16, textAlign: 'center' }}>
        <FirstRunMark icon={icon} />
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
          <span style={{ ...T.display, color: 'var(--fg)' }}>{title}</span>
          <span style={{ ...T.body, color: 'var(--muted-fg)', textWrap: 'balance' }}>{line}</span>
        </div>
      </div>
      {children}
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)', textAlign: 'center', textWrap: 'balance' }}>{next}</span>
    </div>
  );
}

// The two ways: Continue, the one consent, leads to Android's dialog; the way out returns to Home with nothing asked.
// Stacked full width on the phone and the tablet.
function ConsentActions({ verb = 'Continue', out = 'Not now', focus = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      <BtnPrimary label={verb} block state={focus === 'verb' ? 'focus' : 'calm'} />
      <BtnSecondary label={out} block state={focus === 'out' ? 'focus' : 'calm'} />
    </div>
  );
}

// `scrolls`: on a short screen or at a large text size what the screen says scrolls above its two answers.
function PhonePermissionScreen({ out, verb, scrolls = false, children, ...words }) {
  return (
    <div style={FILL}>
      <IosStatusBar plate="var(--bg)" />
      <div style={{ flex: 1, minHeight: 0, boxSizing: 'border-box', padding: scrolls ? '16px 16px 0' : '0 16px', display: 'flex', flexDirection: 'column', justifyContent: scrolls ? 'flex-start' : 'center', overflowY: scrolls ? 'auto' : undefined, scrollbarWidth: 'none' }}>
        <PermissionBody {...words}>{children}</PermissionBody>
      </div>
      <div style={{ flexShrink: 0, padding: '16px 16px 24px' }}>
        <ConsentActions verb={verb} out={out} />
      </div>
    </div>
  );
}

// The tablet's: the phone's screen in the first run's 480 column, centred on the screen.
function TabletPermissionScreen({ out, children, ...words }) {
  return (
    <TabletStage>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', justifyContent: 'center', alignItems: 'center' }}>
        <div style={{ width: TABLET_FIRST_RUN_COLUMN, display: 'flex', flexDirection: 'column', gap: 32 }}>
          <PermissionBody {...words}>{children}</PermissionBody>
          <ConsentActions out={out} />
        </div>
      </div>
    </TabletStage>
  );
}

// ── The VPN disclosure ──

// The words as built (onboarding.vpnDisclosure.*), and only for the app: Glitch is a client, not a provider, so it speaks
// for what it does and leaves the server's side to the provider. Why the app needs the VPN service and how it uses
// it, then what comes next: Google Play asks for a disclosure of its own that says what the service does with the
// traffic and that is consented to by an explicit action; Back, Home and Not now are not consent.
const VPN_DISCLOSURE = {
  icon: 'vpn_lock',
  title: 'VPN connection',
  line: "Glitch connects through Android's VPN service.",
  facts: [
    { icon: 'route', label: 'Traffic goes through the server you chose', description: 'Your routing rules decide which traffic.' },
    { icon: 'shield_lock', label: 'No telemetry', description: 'Glitch reports nothing about you. Whoever runs the server sees the traffic it carries.' },
  ],
  next: 'Android asks you to allow the connection next.',
};

// The two facts as F19 rows with their glyphs: a reader takes in a row each, where a paragraph is skipped.
function VpnFacts({ density }) {
  return (
    <SettingsGroup>
      {VPN_DISCLOSURE.facts.map((fact) => (
        <SettingsGroupRow key={fact.icon} icon={fact.icon} label={fact.label} description={fact.description} density={density} />
      ))}
    </SettingsGroup>
  );
}

const vpnDisclosureWords = { icon: VPN_DISCLOSURE.icon, title: VPN_DISCLOSURE.title, line: VPN_DISCLOSURE.line, next: VPN_DISCLOSURE.next };

// The same screen opened by Kill switch's row (approved 2026-12-22, #892): nothing connects after it, so the line adds why the
// row leads here, and the last line names the page that opens after Android's dialog. The rest is Connect's.
const killSwitchDisclosureWords = {
  ...vpnDisclosureWords,
  line: `${VPN_DISCLOSURE.line} Kill switch works only for apps allowed to use it.`,
  next: 'Android asks you to allow the connection next, then its VPN settings open.',
};

function VpnDisclosureBody({ words = vpnDisclosureWords }) {
  return (
    <PermissionBody {...words}>
      <VpnFacts />
    </PermissionBody>
  );
}

function PhoneVpnDisclosure({ words = vpnDisclosureWords }) {
  return (
    <PhonePermissionScreen {...words} out="Not now">
      <VpnFacts />
    </PhonePermissionScreen>
  );
}

function TabletVpnDisclosure() {
  return (
    <TabletPermissionScreen {...vpnDisclosureWords} out="Not now">
      <VpnFacts />
    </TabletPermissionScreen>
  );
}

// The TV's: a screen opened from Home (K32's band, Back to Home, which is Not now); the line, the facts and what comes
// next in the main column, Continue and Not now under them, the focus on Continue.
function TvVpnDisclosure({ focus = 'verb' }) {
  return (
    <TvScreen back="Home" title={VPN_DISCLOSURE.title} main>
      <span style={{ ...T.title, color: 'var(--fg)' }}>{VPN_DISCLOSURE.line}</span>
      <VpnFacts density="desktop" />
      <span style={{ ...T.body, color: 'var(--muted-fg)' }}>{VPN_DISCLOSURE.next}</span>
      <div style={{ display: 'flex', gap: 12 }}>
        <BtnPrimary label="Continue" state={focus === 'verb' ? 'focus' : 'calm'} />
        <BtnSecondary label="Not now" state={focus === 'out' ? 'focus' : 'calm'} />
      </div>
    </TvScreen>
  );
}

// ── Android's own dialogs ──

// The system's chrome, not the app's: Android's dialog at its own geometry (radius 28, padding 24, its type), drawn on
// the theme's tokens only so the frame reads in each theme. Its words are Android's.
const ANDROID_FONT = 'Roboto, "Segoe UI", system-ui, sans-serif';

function AndroidDialog({ icon, title, body, note, actions, stacked = false }) {
  return (
    <div style={{ position: 'absolute', inset: 0, zIndex: 30, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: '0 24px', background: 'var(--overlay)', fontFamily: ANDROID_FONT }}>
      <div role="alertdialog" style={{ width: '100%', maxWidth: 312, boxSizing: 'border-box', padding: 24, borderRadius: 28, background: 'var(--surface2)', color: 'var(--fg)', display: 'flex', flexDirection: 'column', gap: 16 }}>
        {icon && <div style={{ display: 'flex', justifyContent: 'center' }}><Icon name={icon} size={24} color="var(--accent-blue-fg)" /></div>}
        <span style={{ fontSize: 24, lineHeight: '32px', textAlign: stacked ? 'center' : 'left' }}>{title}</span>
        {body && <span style={{ fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' }}>{body}</span>}
        {note}
        {stacked ? (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, marginTop: 8 }}>
            {actions.map((action) => (
              <span key={action} style={{ height: 40, borderRadius: 999, background: 'var(--surface3)', display: 'flex', alignItems: 'center', justifyContent: 'center', fontSize: 14, fontWeight: 500 }}>{action}</span>
            ))}
          </div>
        ) : (
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8, marginTop: 8 }}>
            {actions.map((action) => (
              <span key={action} style={{ height: 40, padding: '0 12px', display: 'flex', alignItems: 'center', fontSize: 14, fontWeight: 500, color: 'var(--accent-blue-fg)' }}>{action}</span>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

// VpnService.prepare's dialog, as Android 10–15 words it.
function AndroidVpnConsent() {
  return (
    <AndroidDialog
      title="Connection request"
      body="Glitch wants to set up a VPN connection that allows it to monitor network traffic. Only accept if you trust the source."
      note={
        <span style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 14, lineHeight: '20px', color: 'var(--strong-muted)' }}>
          <Icon name="key" size={16} color="var(--strong-muted)" />
          appears at the top of your screen when VPN is active.
        </span>
      }
      actions={['Cancel', 'OK']}
    />
  );
}

// POST_NOTIFICATIONS's prompt, Android 13 and later.
function AndroidNotificationPrompt() {
  return <AndroidDialog stacked icon="notifications" title="Allow Glitch to send you notifications?" actions={['Allow', "Don't allow"]} />;
}

// ── The notifications' rationale ──

// What the app notifies about (approved 2026-12-04 B-0651): the tunnel's status and K46's notices — providers'
// announcements, an app update. The words are the copywriter's draft
// (onboarding.notifications.title, .line).
const NOTIFY_RATIONALE = {
  icon: 'notifications',
  title: 'Notifications',
  line: 'Connection status, announcements and app updates.',
  next: 'Android asks you to allow notifications next.',
};

// The app's mark and name, the head of every notification in the miniature; `count` is a group's number of notices.
function PreviewHead({ count }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
      <span style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-blue)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="glitch_icon" size={12} color="var(--accent-blue-fg)" />
      </span>
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)', flex: 1 }}>Glitch</span>
      {count && <span style={{ ...T.micro, minWidth: 20, height: 16, padding: '0 4px', boxSizing: 'border-box', borderRadius: 999, background: 'var(--surface3)', color: 'var(--fg)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{count}</span>}
    </div>
  );
}

// The notification as Android draws it, in miniature on the screen: the app's mark and name, Connected, the traffic
// down and up in their own slots, the Disconnect action. It shows what is asked for better than a sentence does.
function StatusNotificationPreview() {
  return (
    <div aria-hidden="true" style={{ boxSizing: 'border-box', padding: 16, borderRadius: 16, background: 'var(--surface2)', display: 'flex', flexDirection: 'column', gap: 8 }}>
      <PreviewHead />
      <span style={{ ...T.rowTitle, color: 'var(--fg)' }}>Connected</span>
      <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
        {[['arrow_downward', '12.4 MB'], ['arrow_upward', '1.1 MB']].map(([glyph, value]) => (
          <span key={glyph} style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
            <Icon name={glyph} size={12} color="var(--muted-fg)" />
            <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{value}</span>
          </span>
        ))}
      </div>
      <span style={{ ...T.labelS, color: 'var(--accent-blue-fg)' }}>Disconnect</span>
    </div>
  );
}

// K46's group of the app's notices under the status (approved 2026-12-04 B-0651), as the shade draws it collapsed (UM10): the
// count, then a line per notice — its title, then its text cut to the line —, one of each kind the line names: a
// provider's announcement, an app update. The status and one group show the three kinds in
// two miniatures, where four notifications would push the actions off a small screen.
const PREVIEW_NOTICES = [
  ['SecureNet VPN', 'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC.'],
  ['New version', 'Glitch 1.4.0 is available'],
];

function NoticeGroupPreview() {
  return (
    <div aria-hidden="true" style={{ boxSizing: 'border-box', padding: 16, borderRadius: 16, background: 'var(--surface2)', display: 'flex', flexDirection: 'column', gap: 8 }}>
      <PreviewHead count={PREVIEW_NOTICES.length} />
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        {PREVIEW_NOTICES.map(([title, text]) => (
          <span key={title} style={{ display: 'flex', gap: 8, minWidth: 0 }}>
            <span style={{ ...T.rowTitle, color: 'var(--fg)', flexShrink: 0 }}>{title}</span>
            <span style={{ ...T.body, color: 'var(--strong-muted)', minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{text}</span>
          </span>
        ))}
      </div>
    </div>
  );
}

// The miniature of the shade: the status first, then the app's group, 8 apart.
function NotificationsPreview() {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
      <StatusNotificationPreview />
      <NoticeGroupPreview />
    </div>
  );
}

// The rationale as a screen of its own in the VPN disclosure's shape, at the first Connected. Continue leads to
// Android's prompt; Not now closes. Asked again once, at the first Connected of a later session, if it was refused:
// then the way out is Don't ask again, and after it the app never asks on its own — the Settings row stays.
const notifyRationaleWords = { icon: NOTIFY_RATIONALE.icon, title: NOTIFY_RATIONALE.title, line: NOTIFY_RATIONALE.line, next: NOTIFY_RATIONALE.next };
const notifyWayOut = (again) => (again ? "Don't ask again" : 'Not now');

function NotifyRationaleBody() {
  return (
    <PermissionBody {...notifyRationaleWords}>
      <NotificationsPreview />
    </PermissionBody>
  );
}

function PhoneNotifyRationale({ again = false }) {
  return (
    <PhonePermissionScreen {...notifyRationaleWords} out={notifyWayOut(again)}>
      <NotificationsPreview />
    </PhonePermissionScreen>
  );
}

function TabletNotifyRationale({ again = false }) {
  return (
    <TabletPermissionScreen {...notifyRationaleWords} out={notifyWayOut(again)}>
      <NotificationsPreview />
    </TabletPermissionScreen>
  );
}

// The row that stays, first in Settings › Connection: VPN status, the state Android holds as its value, and
// ↗ — the permission is Android's, so the row opens the app's notification settings there, on or off.
function StatusNotificationGroup({ on = false }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow icon="notifications" label="VPN status" value={on ? 'On' : 'Off'} trail="external" />
    </SettingsGroup>
  );
}

// ── When Android refuses the VPN or takes it away (approved 2026-12-09 B-0151) ──

// The toasts of the VPN consent's two other ends, drafts for the copywriter. A Cancel the user pressed in Android's
// dialog shows nothing: Home stands as it was, which is what they chose. Android refusing with no dialog at all —
// another app holds Always-on VPN, and the system closes the consent before it is drawn — says why and leads to
// Android's VPN settings, where Always-on is changed. Another VPN app connecting takes the tunnel (onRevoke): Home
// falls to Disconnected and says why once, with no action, since the user started the other app.
const ALWAYS_ON_ELSEWHERE_TOAST = { tone: 'warning', title: 'Another app is set as always-on VPN', action: 'VPN settings' };
const VPN_TAKEN_TOAST = { tone: 'warning', title: 'Another VPN app took over the connection' };

// ── Battery usage and the system's own stops (approved 2026-12-09 B-0151) ──

// Asked only where there is a reason: on the next open after the system stopped a tunnel that was up with no Disconnect,
// no revoke and no error — the process was killed in the background. The action names what it opens: Android's
// exemption request while the app is Optimized, the app's own battery page while it is Restricted (the request cannot
// lift a restriction), and on a Xiaomi already Unrestricted MIUI's App info, for its Battery row. Elsewhere,
// Unrestricted and still stopped, nothing is left to offer, and no toast is shown.
const SYSTEM_STOPPED_TOAST = { tone: 'warning', title: 'The system stopped the VPN in the background', action: 'Battery usage' };

// REQUEST_IGNORE_BATTERY_OPTIMIZATIONS's dialog, as Android 12–15 words it. A TV has none: the intent resolves to a
// stub on Android TV (measured on the Mi TV Stick, Android TV 10: com.android.tv.settings/.EmptyStubActivity).
function AndroidBatteryRequest() {
  return (
    <AndroidDialog
      title="Let app always run in background?"
      body={
        <>
          Allowing Glitch to always run in the background may reduce battery life.
          <br />
          <br />
          You can change this later from Settings &gt; Apps.
        </>
      }
      actions={['Deny', 'Allow']}
    />
  );
}

// What the system holds for the app, read on every return to it, as rows at the head of Settings › Connection: the
// status notification (OM13's row), Battery usage, and on a Xiaomi (MIUI, HyperOS) MIUI's Autostart. Each row's value
// is the system's state and its ↗ opens where it is changed, granted or not: the app's notification settings, the
// exemption request (Optimized) or the app's battery page (Unrestricted, Restricted), MIUI's list of autostart (OM20).
// The value is muted-fg — a choice, not a fault — until something needs it: a state that keeps the system from
// starting or keeping the tunnel while the user asked it to (`need`) reads warning-fg, as K51's rows do.
// The words are the built strings of K51 (settings.autostart.*).
const SYSTEM_STATE_ROWS = {
  notifications: { icon: 'notifications', label: 'VPN status' },
  battery: { icon: 'bolt', label: 'Battery usage' },
  miui: { icon: 'smartphone', label: 'Autostart' },
};

function SystemStateGroup({ phone = false, xiaomi = false, values = {}, need = [], density }) {
  const ids = [...(phone ? [] : ['notifications']), 'battery', ...(xiaomi ? ['miui'] : [])];
  return (
    <SettingsGroup>
      {ids.map((id) => (
        <SettingsGroupRow
          key={id}
          density={density}
          icon={SYSTEM_STATE_ROWS[id].icon}
          label={SYSTEM_STATE_ROWS[id].label}
          description={values[id]}
          tone={need.includes(id) ? 'var(--warning-fg)' : undefined}
          trail="external"
        />
      ))}
    </SettingsGroup>
  );
}

const SYSTEM_STATE_SAMPLES = {
  stock: { notifications: 'On', battery: 'Optimized' },
  xiaomi: { notifications: 'On', battery: 'Optimized', miui: "Can't be checked" },
};

// MIUI's list «Background autostart» in its Security app, where the Autostart row's ↗ leads (OM20): the system's chrome,
// not the app's, drawn on the theme's tokens so the frame reads in each theme. Laid out as the Redmi shows it (MIUI
// V140): the title, Search and the menu; the apps allowed to start, then the ones that are not, each with a switch. The
// other apps' names and marks are made up.
const MIUI_AUTOSTART_APPS = {
  allowed: [['Daily Notes', 'edit_note'], ['Mail Desk', 'mail'], ['Parcel Post', 'box'], ['Podcast Box', 'play_arrow']],
  denied: [['Budget Book', 'receipt_long'], ['City Transit', 'route'], ['Glitch'], ['Market Basket', 'cart'], ['Recipe Shelf', 'bookmark'], ['Step Chart', 'chart']],
};

function MiuiSwitch({ on }) {
  return (
    <span style={{ width: 48, height: 28, borderRadius: 999, background: on ? 'var(--accent-blue)' : 'var(--surface3)', position: 'relative', flexShrink: 0 }}>
      <span style={{ position: 'absolute', top: 4, left: on ? 24 : 4, width: 20, height: 20, borderRadius: 999, background: 'var(--bg)' }} />
    </span>
  );
}

function MiuiAppRow({ name, glyph, on }) {
  return (
    <div style={{ height: 60, padding: '0 24px', display: 'flex', alignItems: 'center', gap: 16 }}>
      <span style={{ width: 36, height: 36, borderRadius: 8, overflow: 'hidden', background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        {glyph ? <Icon name={glyph} size={16} color="var(--muted-fg)" /> : <img alt="" src="./assets/images/mimic/glitch-vpn.svg" width="36" height="36" style={{ display: 'block' }} />}
      </span>
      <span style={{ flex: 1, fontSize: 16, lineHeight: '24px', fontWeight: 500, color: 'var(--fg)' }}>{name}</span>
      <MiuiSwitch on={on} />
    </div>
  );
}

function MiuiAppGroup({ caption, apps, on }) {
  return (
    <div>
      <div style={{ padding: '0 24px 8px', fontSize: 14, lineHeight: '20px', fontWeight: 500, color: 'var(--muted-fg)' }}>{caption}</div>
      {apps.map(([name, glyph]) => <MiuiAppRow key={name} name={name} glyph={glyph} on={on} />)}
    </div>
  );
}

function MiuiAutostartList() {
  return (
    <div style={{ ...FILL, background: 'var(--bg)', fontFamily: ANDROID_FONT }}>
      <IosStatusBar plate="var(--bg)" />
      <div style={{ height: 56, padding: '0 24px', display: 'flex', alignItems: 'center', gap: 24 }}>
        <Icon name="arrow_back" size={24} color="var(--fg)" />
        <span style={{ flex: 1 }} />
        <Icon name="search" size={24} color="var(--fg)" />
        <Icon name="more_vert" size={24} color="var(--fg)" />
      </div>
      <div style={{ padding: '8px 24px 16px', fontSize: 32, lineHeight: '40px', fontWeight: 300, color: 'var(--fg)' }}>Background autostart</div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <MiuiAppGroup caption="4 apps can start in the background" apps={MIUI_AUTOSTART_APPS.allowed} on />
        <MiuiAppGroup caption="25 apps can't start in the background" apps={MIUI_AUTOSTART_APPS.denied} on={false} />
      </div>
    </div>
  );
}

// Android's VPN page (ACTION_VPN_SETTINGS), where Kill switch's row leads (OM23): the system's chrome on the theme's
// tokens, laid out as the Redmi shows it (MIUI V140). It lists only the apps that hold the VPN consent; Glitch's row opens
// Always-on VPN and «Block connections without VPN». The other apps' names and marks are made up.
const ANDROID_VPN_APPS = [['Cedar Tunnel', 'shield_lock'], ['Glitch'], ['Harbor VPN', 'key'], ['Office Gateway', 'public']];

function AndroidVpnAppRow({ name, glyph, connected }) {
  return (
    <div style={{ height: 68, padding: '0 28px', display: 'flex', alignItems: 'center', gap: 20 }}>
      <span style={{ width: 48, height: 48, borderRadius: 12, overflow: 'hidden', background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        {glyph ? <Icon name={glyph} size={24} color="var(--muted-fg)" /> : <img alt="" src="./assets/images/mimic/glitch-vpn.svg" width="48" height="48" style={{ display: 'block' }} />}
      </span>
      <span style={{ flex: 1, fontSize: 18, lineHeight: '24px', fontWeight: 500, color: 'var(--fg)' }}>
        {name}
        {connected && <span style={{ display: 'block', fontSize: 14, lineHeight: '20px', color: 'var(--muted-fg)' }}>Connected</span>}
      </span>
      <span style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />
      </span>
    </div>
  );
}

function AndroidVpnSettings({ session, details = false }) {
  return (
    <div style={{ ...FILL, background: 'var(--bg)', fontFamily: ANDROID_FONT }}>
      <IosStatusBar plate="var(--bg)" />
      <div style={{ height: 56, flexShrink: 0, padding: '0 28px', display: 'flex', alignItems: 'center' }}>
        <Icon name="arrow_back" size={24} color="var(--fg)" />
      </div>
      <div style={{ padding: '16px 28px 24px', fontSize: 32, lineHeight: '40px', fontWeight: 300, color: 'var(--fg)' }}>VPN</div>
      <div style={{ margin: '0 28px', padding: '16px 0 32px', borderBottom: '1px solid var(--surface3)', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
        <span style={{ fontSize: 18, lineHeight: '24px', fontWeight: 500, color: 'var(--fg)' }}>VPN</span>
        <MiuiSwitch on={Boolean(session)} />
      </div>
      <div style={{ padding: '32px 28px 12px', fontSize: 14, lineHeight: '20px', color: 'var(--muted-fg)' }}>SETTINGS</div>
      <div style={{ flex: 1, minHeight: 0 }}>
        {ANDROID_VPN_APPS.map(([name, glyph]) => <AndroidVpnAppRow key={name} name={name} glyph={glyph} connected={session && name === 'Glitch'} />)}
      </div>
      <div style={{ flexShrink: 0, padding: '16px 0 32px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
        <Icon name="add" size={24} color="var(--fg)" />
        <span style={{ fontSize: 12, lineHeight: '16px', color: 'var(--fg)' }}>New VPN network</span>
      </div>
      {session && details && (
        <AndroidDialog title="VPN connected" actions={['Cancel', 'Disconnect']} note={
          <div style={{ display: 'grid', gridTemplateColumns: 'auto 1fr', gap: '8px 16px', fontSize: 14, lineHeight: '20px' }}>
            <span style={{ color: 'var(--muted-fg)' }}>Session</span><span>{session}</span>
            <span style={{ color: 'var(--muted-fg)' }}>Duration</span><span>00:23:58</span>
          </div>
        } />
      )}
    </div>
  );
}

// ── K45: the specimens ──

const permissionStage = (node, width = 390, height) => (
  <Stage width={width} height={height} padding={height ? 0 : 16}>
    {node}
  </Stage>
);

const permissionSpecimen = (body, out) =>
  permissionStage(
    <div style={{ display: 'flex', flexDirection: 'column', gap: 32 }}>
      {body}
      <ConsentActions out={out} />
    </div>,
  );

XP.specs.K45 = () => (
  <Spec>
    <span style={SPEC_HEAD}>VPN disclosure — its own screen before the system dialog on first Connect; Continue is the only consent, Not now leaves with none</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="screen contents">{permissionSpecimen(<VpnDisclosureBody />, 'Not now')}</Specimen>
      <Specimen caption="system Android dialog — VpnService.prepare">{permissionStage(<AndroidVpnConsent />, 390, 420)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Opened by Kill switch’s row (approved 2026-12-22, #892) — the same screen when the consent is missing; the line says why, the last line names the page that opens</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="screen contents, from Kill switch">{permissionSpecimen(<VpnDisclosureBody words={killSwitchDisclosureWords} />, 'Not now')}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Notifications — same-kind screen before the Android prompt on first Connected; after refusal — once more and Settings row</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="first time — Not now">{permissionSpecimen(<NotifyRationaleBody />, notifyWayOut(false))}</Specimen>
      <Specimen caption="on refusal — Don't ask again">{permissionSpecimen(<NotifyRationaleBody />, notifyWayOut(true))}</Specimen>
      <Specimen caption="system prompt Android 13+">{permissionStage(<AndroidNotificationPrompt />, 390, 420)}</Specimen>
      <Specimen caption="Settings › Connection · the row that stays">{permissionStage(<StatusNotificationGroup />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Refused or taken (approved 2026-12-09 B-0151) — a Cancel shows nothing; Android refusing with no dialog, and another VPN taking the tunnel, say why once</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="the consent closed by Android — another app is always-on">{permissionStage(<Toast {...ALWAYS_ON_ELSEWHERE_TOAST} width={MOBILE_TOAST_WIDTH} />)}</Specimen>
      <Specimen caption="onRevoke — another VPN app connected">{permissionStage(<Toast {...VPN_TAKEN_TOAST} width={MOBILE_TOAST_WIDTH} />)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Battery usage (approved 2026-12-09 B-0151) — asked after the system stopped the tunnel, never at first run or first Connect; the state stays at the head of Connection</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="next open after a stop by the system">{permissionStage(<Toast {...SYSTEM_STOPPED_TOAST} width={MOBILE_TOAST_WIDTH} />)}</Specimen>
      <Specimen caption="system Android dialog — the exemption request">{permissionStage(<AndroidBatteryRequest />, 390, 420)}</Specimen>
      <Specimen caption="Settings › Connection · stock Android">{permissionStage(<SystemStateGroup values={SYSTEM_STATE_SAMPLES.stock} />)}</Specimen>
      <Specimen caption="Settings › Connection · Xiaomi, Start automatically on">{permissionStage(<SystemStateGroup xiaomi values={SYSTEM_STATE_SAMPLES.xiaomi} need={['battery', 'miui']} />)}</Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K45-permissions.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ANDROID_FONT,
  VPN_DISCLOSURE,
  killSwitchDisclosureWords,
  NOTIFY_RATIONALE,
  PermissionBody,
  ConsentActions,
  PhonePermissionScreen,
  TabletPermissionScreen,
  VpnFacts,
  VpnDisclosureBody,
  PhoneVpnDisclosure,
  TabletVpnDisclosure,
  TvVpnDisclosure,
  ANDROID_FONT,
  AndroidDialog,
  AndroidVpnConsent,
  AndroidNotificationPrompt,
  StatusNotificationPreview,
  NoticeGroupPreview,
  NotificationsPreview,
  NotifyRationaleBody,
  PhoneNotifyRationale,
  TabletNotifyRationale,
  StatusNotificationGroup,
  ALWAYS_ON_ELSEWHERE_TOAST,
  VPN_TAKEN_TOAST,
  SYSTEM_STOPPED_TOAST,
  AndroidBatteryRequest,
  SystemStateGroup,
  SYSTEM_STATE_SAMPLES,
  MiuiAutostartList,
  AndroidVpnSettings,
});
