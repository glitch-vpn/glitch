// Area: link | DS1–DS5, DP1–DP3 · Diagnostics for a provider's support on the desktop, simple and advanced: Settings › About ›
// Support opens the wizard «Diagnostics» (K26–K28) over the About tab in the F12 drawer, in three steps — the provider
// and the check addresses, the run, the result.

function DesktopDiagnostics({ advanced = false, dialog, ...wizard }) {
  return (
    <SettingsWindow advanced={advanced} tab="about" drawer={<DiagnosticsWizard {...wizard} />} dialog={dialog}>
      <AboutPage />
    </SettingsWindow>
  );
}

// Each row runs one provider: simple Example VPN, which set a support-url; advanced SecureNet VPN, which did not.
const SIMPLE_RUN = sampleRun({ count: 30, done: 12, failures: RUN_FAILURES, partial: RUN_PARTIAL });
const SIMPLE_DONE = sampleRun({ count: 30, done: 30, failures: RUN_FAILURES, partial: RUN_PARTIAL });
// Stopped at the twelfth server: × during the run led to step 3 with what was checked.
const SIMPLE_STOPPED = sampleRun({ count: 30, done: 12, failures: RUN_FAILURES, partial: RUN_PARTIAL });
const ADVANCED_FAILURES = { 3: 'Timed out', 8: 'TLS handshake failed', 27: 'Connection refused' };
const ADVANCED_RUN = sampleRun({ count: 50, done: 12, failures: ADVANCED_FAILURES, partial: RUN_PARTIAL });
const ADVANCED_DONE = sampleRun({ count: 50, done: 50, failures: ADVANCED_FAILURES, partial: RUN_PARTIAL });

Object.assign(XP.screens, {
  DS1: () => <DesktopDiagnostics />,
  DS2: () => <DesktopDiagnostics addresses="expanded" />,
  DS3: () => <DesktopDiagnostics step="run" rows={SIMPLE_RUN} left="1:20" />,
  DS4: () => <DesktopDiagnostics step="done" rows={SIMPLE_DONE} supportUrl />,
  DS5: () => <DesktopDiagnostics step="done" rows={SIMPLE_STOPPED} supportUrl dialog={<DiscardReportDialog desktop />} />,

  DP1: () => <DesktopDiagnostics advanced provider="SecureNet VPN" />,
  DP2: () => <DesktopDiagnostics advanced provider="SecureNet VPN" step="run" rows={ADVANCED_RUN} left="2:45" />,
  DP3: () => <DesktopDiagnostics advanced provider="SecureNet VPN" step="done" rows={ADVANCED_DONE} />,
});
