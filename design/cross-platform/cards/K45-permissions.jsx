// Area: onboarding | K45 · The permission screens, each asked where it is needed and never as a step of the first run:
// the VPN disclosure right before Android's VPN consent at the first Connect (phone, tablet, TV; Google Play's
// VpnService rule), and the notifications' rationale before Android's notification prompt, with its shape after a
// refusal and the Settings row that stays. Android's own dialogs are drawn as the system's chrome. Its rules:
// K45-permissions.rules.md.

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
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)', textAlign: 'center' }}>{next}</span>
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

function PhonePermissionScreen({ out, children, ...words }) {
  return (
    <div style={FILL}>
      <IosStatusBar plate="var(--bg)" />
      <div style={{ flex: 1, minHeight: 0, boxSizing: 'border-box', padding: '0 16px', display: 'flex', flexDirection: 'column', justifyContent: 'center' }}>
        <PermissionBody {...words}>{children}</PermissionBody>
      </div>
      <div style={{ flexShrink: 0, padding: '16px 16px 24px' }}>
        <ConsentActions out={out} />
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

// The words, drafts until the copywriter, and only for the app: Glitch VPN is a client, not a provider, so it speaks
// for what it does and leaves the server's side to the provider. Why the app needs the VPN service and how it uses
// it, then what comes next: Google Play asks for a disclosure of its own that says what the service does with the
// traffic and that is consented to by an explicit action; Back, Home and Not now are not consent.
const VPN_DISCLOSURE = {
  icon: 'vpn_lock',
  title: 'VPN connection',
  line: "To connect, Glitch VPN uses Android's VPN service.",
  facts: [
    { icon: 'route', label: 'Traffic goes through your server', description: "The VPN service carries this device's traffic to the server you chose, as your routing rules say." },
    { icon: 'shield_lock', label: 'No telemetry', description: 'Glitch VPN reports nothing about you. What the server sees is up to your provider.' },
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

function VpnDisclosureBody() {
  return (
    <PermissionBody {...vpnDisclosureWords}>
      <VpnFacts />
    </PermissionBody>
  );
}

function PhoneVpnDisclosure() {
  return (
    <PhonePermissionScreen {...vpnDisclosureWords} out="Not now">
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
      body="Glitch VPN wants to set up a VPN connection that allows it to monitor network traffic. Only accept if you trust the source."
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
  return <AndroidDialog stacked icon="notifications" title="Allow Glitch VPN to send you notifications?" actions={['Allow', "Don't allow"]} />;
}

// ── The notifications' rationale ──

// What the app notifies about (approved 2026-12-04 B-0651): the tunnel's status and K46's notices — providers'
// announcements, a subscription about to end or ended, an app update. The words are the copywriter's draft
// (onboarding.notifications.title, .line).
const NOTIFY_RATIONALE = {
  icon: 'notifications',
  title: 'Notifications',
  line: 'Connection status, announcements, subscription endings and app updates.',
  next: 'Android asks you to allow notifications next.',
};

// The app's mark and name, the head of every notification in the miniature; `count` is a group's number of notices.
function PreviewHead({ count }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
      <span style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-blue)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="glitch_icon" size={12} color="var(--accent-blue-fg)" />
      </span>
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)', flex: 1 }}>Glitch VPN</span>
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
// provider's announcement, a subscription ending, an app update. The status and one group show the four kinds in
// two miniatures, where four notifications would push the actions off a small screen.
const PREVIEW_NOTICES = [
  ['SecureNet VPN', 'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC.'],
  ['SpeedyVPN', 'This subscription ends in a day, on 4 December'],
  ['New version', 'Glitch VPN 1.4.0 is available'],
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

// The row that stays, first in Settings › Connection: Status notification, the state Android holds as its value, and
// ↗ — the permission is Android's, so the row opens the app's notification settings there, on or off.
function StatusNotificationGroup({ on = false }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow icon="notifications" label="Status notification" value={on ? 'On' : 'Off'} trail="external" />
    </SettingsGroup>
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
    <span style={SPEC_HEAD}>Раскрытие VPN — свой экран перед системным диалогом при первом Connect; Continue — единственное согласие, Not now — выход без согласия</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="содержимое экрана">{permissionSpecimen(<VpnDisclosureBody />, 'Not now')}</Specimen>
      <Specimen caption="системный диалог Android — VpnService.prepare">{permissionStage(<AndroidVpnConsent />, 390, 420)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Уведомления — экран того же вида перед запросом Android при первом Connected; после отказа — один раз ещё и строка в Settings</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="первый раз — Not now">{permissionSpecimen(<NotifyRationaleBody />, notifyWayOut(false))}</Specimen>
      <Specimen caption="после отказа — Don't ask again">{permissionSpecimen(<NotifyRationaleBody />, notifyWayOut(true))}</Specimen>
      <Specimen caption="системный запрос Android 13+">{permissionStage(<AndroidNotificationPrompt />, 390, 420)}</Specimen>
      <Specimen caption="Settings › Connection · строка, что остаётся">{permissionStage(<StatusNotificationGroup />)}</Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K45-permissions.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ANDROID_FONT,
  VPN_DISCLOSURE,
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
});
