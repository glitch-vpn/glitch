// Area: link | K26–K28 · The wizard «Diagnostics» that Settings › About › Support opens, in its container — the F12 drawer on the
// desktop, the F6 sheet without × on the phone — and what its three steps share: the type, the measures, the
// full-width primary, the discard dialog and the cards' stages. The steps are K26–K28; the drawer, the sheet, the
// buttons, the fields, the loader and the ping are the UI-kit's replicas (system/F*.jsx), the step indicator is Add rule's (K16).

const SUPPORT_LABEL = { ...T.label, color: 'var(--fg)' };
const SUPPORT_MUTED = { ...T.bodyS, color: 'var(--muted-fg)' };
const SUPPORT_ONE_LINE = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };

const DIAGNOSTICS_TITLE = 'Diagnostics';
const DIAGNOSTICS_STEPS = 3;
const DRAWER_INNER = 504;
const SHEET_INNER = 358;
const DIAGNOSTICS_SHEET_MAX = 675;
// The run's list in the phone's sheet: whole rows, as tall as the sheet's 675 leaves under the progress.
const PHONE_RUN_ROWS = 14;

// The primary's 3 px aberration stays inside the column: a full-width primary is inset 3 at each side,
// one at the right of a pair 3 at its right.
const PRIMARY_INSET = 3;
const FULL_PRIMARY = { width: `calc(100% - ${2 * PRIMARY_INSET}px)`, margin: `0 ${PRIMARY_INSET}px` };

// ── The wizard in its container ──

// step: provider | run | done. container: drawer (desktop, both modes) or sheet (the phone, no ×).
// `rows` is the run, `left` its time left; `addresses` the card's state on step 1 (editing shows the body scrolled down to the
// addresses, both cuts between rows: the top one above the third provider, the bottom one above «Add
// address»); `supportUrl` whether the provider set one.
// A run stopped part-way reaches step 3 with the servers it checked; the rest are not listed.
function DiagnosticsWizard({ container = 'drawer', step = 'provider', provider = 'Example VPN', addresses = 'collapsed', rows = sampleRun({}), left, supportUrl = false }) {
  const sheet = container === 'sheet';
  const index = { provider: 1, run: 2, done: 3 }[step];
  const finished = rows.filter((r) => r.state === 'done' || r.state === 'failed').length;
  let body;
  let footer;
  if (step === 'provider') {
    body = <DiagnosticsProviderStep selected={provider} addresses={addresses} compact={sheet} />;
    if (addresses === 'editing') body = <ScrolledToEnd short={26}>{body}</ScrolledToEnd>;
    footer = <BtnPrimary label="Run" icon="play_arrow" block style={FULL_PRIMARY} />;
  } else if (step === 'run') {
    body = (
      <>
        <DiagnosticsProgress done={finished} total={rows.length} left={left} />
        <DiagnosticsList rows={rows} follow height={sheet ? PHONE_RUN_ROWS * RESULT_ROW : undefined} />
      </>
    );
    footer = <BtnSecondary label="Stop" block />;
  } else {
    const checked = rows.filter((r) => r.state === 'done' || r.state === 'failed');
    body = (
      <>
        <DiagnosticsSummary answering={rows.filter((r) => r.state === 'done').length} checked={checked.length} total={rows.length} failures={failureCounts(rows)} />
        <DiagnosticsList rows={checked} height={sheet ? 'auto' : undefined} />
      </>
    );
    footer = <DiagnosticsActions form={sheet ? 'phone' : 'desktop'} supportUrl={supportUrl} />;
  }
  if (sheet) {
    return (
      <Sheet title={DIAGNOSTICS_TITLE} close={false} maxHeight={DIAGNOSTICS_SHEET_MAX} footer={footer}>
        <StepSegments step={index} steps={DIAGNOSTICS_STEPS} />
        {body}
      </Sheet>
    );
  }
  return (
    <RightDrawer title={DIAGNOSTICS_TITLE} footer={footer}>
      <div style={{ flex: step === 'provider' ? 'none' : '1 1 0', minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <StepSegments step={index} steps={DIAGNOSTICS_STEPS} />
        {body}
      </div>
    </RightDrawer>
  );
}

// Closing step 3 before the report was saved or shared: the F13 dialog. Once it was, × closes at once.
function DiscardReportDialog({ desktop = false }) {
  return <Dialog icon="delete_forever" title="Discard the report?" body="It is not saved or shared yet." verb="Discard" desktop={desktop} />;
}

const supportStage = (width, child, padding = 16) => (
  <Stage width={width} padding={padding} style={{ background: 'var(--surface)' }}>
    {child}
  </Stage>
);

// The drawer's specimens, in the desktop scope of the tokens.
const desktopSupportStage = (width, child, padding = 16) => (
  <Stage platform="desktop" width={width} padding={padding} style={{ background: 'var(--surface)' }}>
    {child}
  </Stage>
);

Object.assign(window, {
  SUPPORT_MUTED,
  DIAGNOSTICS_STEPS,
  DRAWER_INNER,
  SHEET_INNER,
  PRIMARY_INSET,
  FULL_PRIMARY,
  DiagnosticsWizard,
  DiscardReportDialog,
  supportStage,
  desktopSupportStage,
  SUPPORT_ONE_LINE,
});
