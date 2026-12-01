// Area: notify | US1–US7, UP1 · Notifications on the desktop, simple and advanced: the header's bell opens the notification centre
// (K30) over the home, the viewport-bounded F12 right drawer. The bell keeps its dot while the centre is open: what it
// shows is read when it closes. The providers' switches stand in Settings, frames NS1 and NP1. US3–US7 are the app's
// own toasts read whole, as B-0608 proposes (F8 `wrap`): over the home, and a board per locale.

Object.assign(XP.screens, {
  US1: () => <SimpleServerHome unread drawer={<NotificationsDrawer announcements={CENTRE} />} />,
  US2: () => <SimpleServerHome unread drawer={<NotificationsDrawer announcements={CENTRE_AT_BUDGET} />} />,
  UP1: () => <AdvancedServerHome unread groups={TABLE_GROUPS.slice(0, 3)} drawer={<NotificationsDrawer announcements={TABLE_CENTRE} />} />,
});

// Where the desktop's toast stands: 16 under the window's header, centred, 16 clear of each edge, above every
// drawer and dialog.
const DESKTOP_TOAST_BOX = { position: 'absolute', top: 'calc(var(--win-header) + var(--spacing-md))', left: 'var(--spacing-md)', right: 'var(--spacing-md)', display: 'flex', justifyContent: 'center', zIndex: 25 };

function ToastOverHome({ toast }) {
  return (
    <div style={FILL}>
      <SimpleServerHome />
      <div style={DESKTOP_TOAST_BOX}>
        <Toast {...toast} wrap />
      </div>
    </div>
  );
}

// A locale's toasts one under another on the window's background, the short first, the longest last.
function DesktopToastBoard({ locale }) {
  return (
    <div style={{ ...FILL, padding: 'var(--spacing-md)', gap: 'var(--spacing-md)', alignItems: 'flex-start' }}>
      {TOAST_BOARD.map((kind) => (
        <Toast key={kind} {...TOAST_SAMPLES[locale][kind]} wrap />
      ))}
    </div>
  );
}

// US3, US4 the longest toast the app has, an error alone, over the home in Russian and in German: three lines at
// the 420 cap. US5–US7 a board per locale, English first to show the short ones keep their one line.
Object.assign(XP.screens, {
  US3: () => <ToastOverHome toast={TOAST_SAMPLES.ru.keychain} />,
  US4: () => <ToastOverHome toast={TOAST_SAMPLES.de.keychain} />,
  US5: () => <DesktopToastBoard locale="en" />,
  US6: () => <DesktopToastBoard locale="ru" />,
  US7: () => <DesktopToastBoard locale="de" />,
});
