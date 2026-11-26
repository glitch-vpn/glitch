// Area: link | K28 · Diagnostics, step 3: the summary, the failures by kind, Save and Share, and the provider's support link. Its
// rules: K28-diagnostics-result.rules.md.

// ── K28: step 3, the result ──

// «28 of 30 servers answering» in the title role; a stopped run says so under it in body-s muted-fg,
// with the servers checked out of the provider's total (`total`); then each kind of failure with its
// count, label-s muted-fg and code-s danger 8 apart, the kinds 24 apart.
function DiagnosticsSummary({ answering, checked, total, failures = [] }) {
  const stopped = total != null && total > checked;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, flexShrink: 0, minWidth: 0 }}>
      <span style={{ ...T.title, color: 'var(--fg)' }}>{`${answering} of ${checked} servers answering`}</span>
      {stopped && <span style={SUPPORT_MUTED}>{`Stopped at ${checked} of ${total} servers`}</span>}
      {failures.length > 0 && (
        <div style={{ minHeight: 16, display: 'flex', flexWrap: 'wrap', gap: '8px 24px' }}>
          {failures.map((f) => (
            <span key={f.kind} style={{ display: 'flex', alignItems: 'center', gap: 8, whiteSpace: 'nowrap' }}>
              <span style={{ ...T.labelS, color: 'var(--muted-fg)' }}>{f.kind}</span>
              <span style={{ ...T.codeS, color: 'var(--danger-fg)' }}>{f.count}</span>
            </span>
          ))}
        </div>
      )}
    </div>
  );
}

// The failures of a finished run, counted by kind.
function failureCounts(rows) {
  const counts = {};
  rows.filter((r) => r.state === 'failed').forEach((r) => {
    counts[r.failure] = (counts[r.failure] || 0) + 1;
  });
  return Object.entries(counts).map(([kind, count]) => ({ kind, count }));
}

// The footer of step 3: «Open provider support», the F1 link in its external form, only when the provider
// set a support-url; then two F1 buttons of equal width, gap 12, the main one at the right. desktop —
// Share and Save, Save primary; phone — Save and Share, Share primary.
function DiagnosticsActions({ form = 'desktop', supportUrl = false }) {
  const phone = form === 'phone';
  const save = phone ? <BtnSecondary label="Save" icon="download" block /> : <BtnPrimary label="Save" icon="download" block />;
  const share = phone ? <BtnPrimary label="Share" icon="share" block /> : <BtnSecondary label="Share" icon="share" block />;
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
      {supportUrl && <BtnLink label="Open provider support" external />}
      <div style={{ display: 'flex', gap: 12 }}>
        <div style={{ flex: '1 1 0', minWidth: 0, display: 'flex' }}>{phone ? save : share}</div>
        <div style={{ flex: '1 1 0', minWidth: 0, display: 'flex', paddingRight: PRIMARY_INSET }}>{phone ? share : save}</div>
      </div>
    </div>
  );
}

const DONE_ROWS = sampleRun({ count: 30, done: 30, failures: RUN_FAILURES, partial: RUN_PARTIAL });

XP.specs.K28 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <Specimen caption={`сводка · drawer ${DRAWER_INNER}`}>
          {desktopSupportStage(DRAWER_INNER + 32, <DiagnosticsSummary answering={28} checked={30} failures={failureCounts(DONE_ROWS)} />)}
        </Specimen>
        <Specimen caption="сводка · без отказов">
          {desktopSupportStage(DRAWER_INNER + 32, <DiagnosticsSummary answering={30} checked={30} />)}
        </Specimen>
        <Specimen caption="сводка · прогон остановлен на 12 из 30">
          {desktopSupportStage(DRAWER_INNER + 32, <DiagnosticsSummary answering={11} checked={12} total={30} failures={[{ kind: 'Timed out', count: 1 }]} />)}
        </Specimen>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <Specimen caption={`действия · desktop ${DRAWER_INNER} · провайдер задал support-url`}>
          {desktopSupportStage(DRAWER_INNER + 32, <DiagnosticsActions supportUrl />)}
        </Specimen>
        <Specimen caption={`действия · desktop ${DRAWER_INNER} · без support-url`}>
          {desktopSupportStage(DRAWER_INNER + 32, <DiagnosticsActions />)}
        </Specimen>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <Specimen caption={`действия · телефон ${SHEET_INNER} · с support-url`}>
          {supportStage(SHEET_INNER + 32, <DiagnosticsActions form="phone" supportUrl />)}
        </Specimen>
        <Specimen caption={`действия · телефон ${SHEET_INNER}`}>
          {supportStage(SHEET_INNER + 32, <DiagnosticsActions form="phone" />)}
        </Specimen>
      </div>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K28-diagnostics-result.rules.md')} />
  </Spec>
);

Object.assign(window, {
  DiagnosticsSummary,
  failureCounts,
  DiagnosticsActions,
});
