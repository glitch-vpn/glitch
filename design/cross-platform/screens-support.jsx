// Cross-platform app — the «Диагностика для поддержки» flow's frames (DS* simple, DP* advanced, DM* mobile).
// Settings › About › Support opens the wizard «Diagnostics» (K26–K28) over the About tab: the F12 drawer
// on the desktop in both modes, the F6 sheet without × over the phone's settings page, scrolled to its
// ABOUT section. Three steps — the provider and the check addresses, the run, the result.

function DesktopDiagnostics({ advanced = false, dialog, ...wizard }) {
  return (
    <SettingsWindow advanced={advanced} tab="about" drawer={<DiagnosticsWizard {...wizard} />} dialog={dialog}>
      <AboutPage />
    </SettingsWindow>
  );
}

// `toast`: an F8 toast over the sheet, where the phone's toast layer puts it (MOBILE_TOAST_BOX).
function PhoneDiagnostics({ toast, ...wizard }) {
  return (
    <div style={{ position: 'relative', width: '100%', height: '100%' }}>
      <MobileSettings scrollTo="about" sheet={<DiagnosticsWizard container="sheet" {...wizard} />} />
      {toast && <div style={MOBILE_TOAST_BOX}>{toast}</div>}
    </div>
  );
}

// Each row runs one provider: simple Glitch VPN, which set a support-url; advanced SecureNet VPN and the
// phone My own servers, which did not.
const SIMPLE_RUN = sampleRun({ count: 30, done: 12, failures: RUN_FAILURES, partial: RUN_PARTIAL });
const SIMPLE_DONE = sampleRun({ count: 30, done: 30, failures: RUN_FAILURES, partial: RUN_PARTIAL });
// Stopped at the twelfth server: × during the run led to step 3 with what was checked.
const SIMPLE_STOPPED = sampleRun({ count: 30, done: 12, failures: RUN_FAILURES, partial: RUN_PARTIAL });
const ADVANCED_FAILURES = { 3: 'Timed out', 8: 'TLS handshake failed', 27: 'Connection refused' };
const ADVANCED_RUN = sampleRun({ count: 50, done: 12, failures: ADVANCED_FAILURES, partial: RUN_PARTIAL });
const ADVANCED_DONE = sampleRun({ count: 50, done: 50, failures: ADVANCED_FAILURES, partial: RUN_PARTIAL });
const PHONE_FAILURES = { 5: 'Timed out' };
const PHONE_RUN = sampleRun({ count: 30, done: 12, failures: PHONE_FAILURES });
const PHONE_DONE = sampleRun({ count: 30, done: 30, failures: PHONE_FAILURES });

Object.assign(XP.screens, {
  DS1: () => <DesktopDiagnostics />,
  DS2: () => <DesktopDiagnostics addresses="expanded" />,
  DS3: () => <DesktopDiagnostics step="run" rows={SIMPLE_RUN} />,
  DS4: () => <DesktopDiagnostics step="done" rows={SIMPLE_DONE} supportUrl />,
  DS5: () => <DesktopDiagnostics step="done" rows={SIMPLE_STOPPED} supportUrl dialog={<DiscardReportDialog desktop />} />,

  DP1: () => <DesktopDiagnostics advanced provider="SecureNet VPN" />,
  DP2: () => <DesktopDiagnostics advanced provider="SecureNet VPN" step="run" rows={ADVANCED_RUN} />,
  DP3: () => <DesktopDiagnostics advanced provider="SecureNet VPN" step="done" rows={ADVANCED_DONE} />,

  DM1: () => <PhoneDiagnostics provider="My own servers" />,
  DM2: () => <PhoneDiagnostics provider="My own servers" addresses="expanded" />,
  DM5: () => <PhoneDiagnostics provider="My own servers" addresses="editing" toast={<UndoToast title={ADDRESS_REMOVED} width={MOBILE_TOAST_WIDTH} />} />,
  DM3: () => <PhoneDiagnostics provider="My own servers" step="run" rows={PHONE_RUN} />,
  DM4: () => <PhoneDiagnostics provider="My own servers" step="done" rows={PHONE_DONE} />,
});
