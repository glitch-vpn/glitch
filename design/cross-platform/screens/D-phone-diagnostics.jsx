// Area: link | DM1–DM5 · Diagnostics for a provider's support on the phone: Settings › About › Support opens the wizard
// «Diagnostics» (K26–K28) in the F6 sheet without × over the settings page, scrolled to its ABOUT section, in three
// steps — the provider and the check addresses, the run, the result.

// `toast`: an F8 toast over the sheet, where the phone's toast layer puts it (MOBILE_TOAST_BOX).
function PhoneDiagnostics({ toast, ...wizard }) {
  return (
    <div style={{ position: 'relative', width: '100%', height: '100%' }}>
      <MobileSettings {...ABOUT_CUT} sheet={<DiagnosticsWizard container="sheet" {...wizard} />} />
      {toast && <div style={MOBILE_TOAST_BOX}>{toast}</div>}
    </div>
  );
}

// The run is My own servers', which set no support-url.
const PHONE_FAILURES = { 5: 'Timed out' };
const PHONE_RUN = sampleRun({ count: 30, done: 12, failures: PHONE_FAILURES });
const PHONE_DONE = sampleRun({ count: 30, done: 30, failures: PHONE_FAILURES });

Object.assign(XP.screens, {
  DM1: () => <PhoneDiagnostics provider="My own servers" />,
  DM2: () => <PhoneDiagnostics provider="My own servers" addresses="expanded" />,
  DM5: () => <PhoneDiagnostics provider="My own servers" addresses="editing" toast={<UndoToast title={ADDRESS_REMOVED} width={MOBILE_TOAST_WIDTH} />} />,
  DM3: () => <PhoneDiagnostics provider="My own servers" step="run" rows={PHONE_RUN} left="1:20" />,
  DM4: () => <PhoneDiagnostics provider="My own servers" step="done" rows={PHONE_DONE} />,
});
