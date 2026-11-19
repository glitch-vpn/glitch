// Cross-platform app — the «Диагностика для поддержки» flow's pieces (K26–K28): the wizard «Diagnostics»
// that Settings › About › Support opens — the provider and the check addresses, the run over the
// provider's servers, the result with Save and Share. The F12 drawer, the F6 sheet, the buttons, the
// fields, the loader and the ping are the system.jsx replicas; the provider rows are K10's choice rows,
// the step indicator is Add rule's (K16), the addresses a section: an overline with a disclosure over the
// fields, no card.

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

// ── K26: step 1, the provider and the check addresses ──

// K10's providers, My own included.
const DIAGNOSTICS_PROVIDERS = PROVIDERS;

// The default check addresses: the no-content pages of Google, Cloudflare, Microsoft and Apple, and the
// exit's IPv4 and IPv6 echo — the core's own echo hosts.
const CHECK_ADDRESSES = [
  'https://www.google.com/generate_204',
  'https://cp.cloudflare.com/generate_204',
  'http://www.msftconnecttest.com/connecttest.txt',
  'http://captive.apple.com/hotspot-detect.html',
  'https://api.ipify.org',
  'https://api6.ipify.org',
];

// One provider is picked: K10's choice rows, LIST_GAP apart — 8 on the phone, none in the drawer.
function DiagnosticsProviderList({ providers = DIAGNOSTICS_PROVIDERS, selected = 'Glitch VPN' }) {
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {providers.map((p) => (
        <ProviderRow key={p.name} {...p} choice selected={p.name === selected} />
      ))}
    </div>
  );
}

// One address: the F2 config field, wrapping at the URL's tokens and growing by 20 lines, with its message
// line, and the icon-btn that removes it on the field's first line (RemovableField). Desktop: delete_forever,
// always. Phone (`compact`): the field takes the sheet's whole 358; only the list's Edit mode (`editing`)
// shows ×, the field narrowing to 318 while it lasts. `removable` false: the TV's row, which has no remove button —
// an address emptied in the typing overlay (K34) leaves the list.
function CheckAddressRow({ url, state = 'default', message, compact = false, editing = false, removable = true }) {
  const remove = !removable ? null : !compact ? 'delete_forever' : editing ? 'close' : null;
  return (
    <RemovableField remove={remove}>
      <Field type="config" state={state} value={url} message={message} />
    </RemovableField>
  );
}

// «Check addresses», a section with no card: a 32 line with the overline and, at its right, the disclosure
// glyph in its 32 slot — ⌄ collapsed (the default), ⌃ expanded. Expanded, 12 under the line, the addresses
// 4 apart (each field's reserved message line keeps them 24 apart) and «Add address», the F1 link with its
// icon. On the phone (`compact`) the expanded line carries the Edit button (ListEditButton) before ⌃, and `editing` draws
// the mode, «Done» on the line and × on every address. `invalid` is an address that does not read, with its
// error in the field's message line.
function CheckAddressesSection({ expanded = false, compact = false, editing = false, removable = true, addresses = CHECK_ADDRESSES, invalid }) {
  return (
    <section data-section="Check addresses" style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <SectionOverline style={{ flex: 1, minWidth: 0 }}>Check addresses</SectionOverline>
        {compact && expanded && <ListEditButton editing={editing} />}
        <SettingsChevron kind={expanded ? 'expanded' : 'collapsed'} />
      </div>
      {expanded && (
        <>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
            {addresses.map((url) => (
              <CheckAddressRow key={url} url={url} compact={compact} editing={editing} removable={removable} />
            ))}
            {invalid && <CheckAddressRow url={invalid.url} state="error" message={invalid.message} compact={compact} editing={editing} removable={removable} />}
          </div>
          <BtnLink label="Add address" icon="add" />
        </>
      )}
    </section>
  );
}

// An address that does not read: its error in the field's own message line (url.schemeUnsupported).
const INVALID_CHECK_ADDRESS = { url: 'htps://example.com/ping', message: 'Only http and https addresses are supported' };

// Edit mode on the phone, a moment after × on Microsoft's address: the row is gone, the toast offers Undo.
const REMOVED_CHECK_ADDRESS = CHECK_ADDRESSES[2];
const CHECK_ADDRESSES_AFTER_REMOVAL = CHECK_ADDRESSES.filter((url) => url !== REMOVED_CHECK_ADDRESS);
const ADDRESS_REMOVED = 'Address removed';

// Step 1: the providers and, 24 under them, the addresses' section; «Run» is the footer. addresses:
// collapsed | expanded | editing (the phone's Edit mode, a row just removed).
function DiagnosticsProviderStep({ selected = 'Glitch VPN', addresses = 'collapsed', compact = false }) {
  const editing = addresses === 'editing';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <DiagnosticsProviderList selected={selected} />
      <CheckAddressesSection
        expanded={addresses !== 'collapsed'}
        compact={compact}
        editing={editing}
        addresses={editing ? CHECK_ADDRESSES_AFTER_REMOVAL : CHECK_ADDRESSES}
      />
    </div>
  );
}

// ── K27: step 2, the run ──

// The columns right of the server: ping, connect — the time to the first check's response through the
// server, its handshake included — and checks passed; a state that is not a result takes all three, from
// their right edge.
const RESULT_COLUMNS = [
  { id: 'ping', label: 'Ping', width: 56 },
  { id: 'connect', label: 'Connect', width: 72 },
  { id: 'checks', label: 'Checks', width: 56 },
];
const RESULT_GAP = 12;
const STATE_SPAN = RESULT_COLUMNS.reduce((sum, c) => sum + c.width, 0) + RESULT_GAP * (RESULT_COLUMNS.length - 1);
const RESULT_ROW = 32;

const CELL = { flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'flex-end' };

// A number in code-s with «ms» in muted-fg, as K8 writes the ping.
function Millis({ ms }) {
  return (
    <span style={{ ...T.codeS, color: 'var(--fg)', whiteSpace: 'nowrap' }}>
      {ms}
      <span style={{ color: 'var(--muted-fg)' }}>ms</span>
    </span>
  );
}

// «6/6»: every check passed in accent-green, some in accent-yellow.
function ChecksPassed({ passed, total }) {
  return <span style={{ ...T.codeS, color: passed === total ? 'var(--accent-green-fg)' : 'var(--warning-fg)', whiteSpace: 'nowrap' }}>{`${passed}/${total}`}</span>;
}

// One server of the run, 32, padding 0 12, radius 12, no ring: flag 16, the name in body, then its state.
// state: waiting — «Waiting» body-s muted-fg; checking — the F1 loader; done — ping (K8), connect time and
// checks passed in code-s, each in its column; failed — the failure in the app's words
// (diagnostics.failure.*, a timeout addConfig.failure.timeout), body-s danger.
function DiagnosticServerRow({ flag = 'nl', name, state = 'waiting', ping, connect, passed, total = CHECK_ADDRESSES.length, failure }) {
  let result;
  if (state === 'done') {
    result = (
      <>
        <span style={{ ...CELL, width: RESULT_COLUMNS[0].width }}><Ping ms={ping} /></span>
        <span style={{ ...CELL, width: RESULT_COLUMNS[1].width }}><Millis ms={connect} /></span>
        <span style={{ ...CELL, width: RESULT_COLUMNS[2].width }}><ChecksPassed passed={passed} total={total} /></span>
      </>
    );
  } else {
    const word = {
      waiting: <span style={{ ...SUPPORT_MUTED, ...SUPPORT_ONE_LINE }}>Waiting</span>,
      checking: <Loader />,
      failed: <span style={{ ...T.bodyS, color: 'var(--danger-fg)', ...SUPPORT_ONE_LINE }}>{failure}</span>,
    }[state];
    result = <span style={{ ...CELL, width: STATE_SPAN, minWidth: 0 }}>{word}</span>;
  }
  return (
    <div data-state={state} style={{ height: RESULT_ROW, boxSizing: 'border-box', padding: '0 12px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: RESULT_GAP, minWidth: 0, flexShrink: 0 }}>
      <span style={{ flex: 1, minWidth: 0, display: 'flex', alignItems: 'center', gap: 8 }}>
        <Flag code={flag} />
        <span style={{ ...T.body, color: 'var(--fg)', ...SUPPORT_ONE_LINE }}>{name}</span>
      </span>
      {result}
    </div>
  );
}

// The head over the rows: 24, overline muted-fg, a border line under it, the rows' padding and columns.
function DiagnosticsListHead() {
  const head = { ...T.overline, color: 'var(--muted-fg)', whiteSpace: 'nowrap' };
  return (
    <div style={{ height: 24, boxSizing: 'border-box', padding: '0 12px', display: 'flex', alignItems: 'center', gap: RESULT_GAP, boxShadow: 'inset 0 -1px 0 0 var(--border)', flexShrink: 0 }}>
      <span style={{ ...head, flex: 1, minWidth: 0 }}>Server</span>
      {RESULT_COLUMNS.map((c) => (
        <span key={c.id} style={{ ...head, width: c.width, flexShrink: 0, textAlign: 'right' }}>{c.label}</span>
      ))}
    </div>
  );
}

// «12 of 30 servers», one body-s muted-fg line: the step indicator above is the only bar.
function DiagnosticsProgress({ done, total }) {
  return <span style={{ ...SUPPORT_MUTED, flexShrink: 0 }}>{`${done} of ${total} servers`}</span>;
}

// The primary's 3 px aberration stays inside the column: a full-width primary is inset 3 at each side,
// one at the right of a pair 3 at its right.
const PRIMARY_INSET = 3;
const FULL_PRIMARY = { width: `calc(100% - ${2 * PRIMARY_INSET}px)`, margin: `0 ${PRIMARY_INSET}px` };

const CITIES = [
  { flag: 'nl', name: 'Amsterdam' },
  { flag: 'de', name: 'Frankfurt' },
  { flag: 'fi', name: 'Helsinki' },
  { flag: 'gb', name: 'London' },
  { flag: 'us', name: 'New York' },
  { flag: 'tr', name: 'Istanbul' },
];

// A provider's servers in a run: the first `done` have a result, the next is being checked, the rest
// wait. `failures` maps a row to its failure, `partial` a row to the checks it passed.
function sampleRun({ count = 30, done = 12, failures = {}, partial = {} }) {
  const total = CHECK_ADDRESSES.length;
  return Array.from({ length: count }, (_, i) => {
    const city = CITIES[i % CITIES.length];
    const server = { flag: city.flag, name: `${city.name} ${Math.floor(i / CITIES.length) + 1}` };
    if (i > done) return { ...server, state: 'waiting' };
    if (i === done) return { ...server, state: 'checking' };
    if (failures[i]) return { ...server, state: 'failed', failure: failures[i] };
    const ping = 48 + ((i * 53) % 420);
    return { ...server, state: 'done', ping, connect: ping * 2 + 140 + ((i * 31) % 90), passed: partial[i] ?? total, total };
  });
}

const RUN_FAILURES = { 3: 'Timed out', 8: 'TLS handshake failed' };
const RUN_PARTIAL = { 6: 4 };

// The rows under their head; `height` fixes the list's own scroller (the phone's sheet), else it takes
// what its column leaves (the drawer). `follow` keeps the row being checked in view; a following list
// is a whole number of rows tall, so both its cuts fall between rows.
function DiagnosticsList({ rows, height, follow = false }) {
  const scroller = React.useRef(null);
  const [fitted, setFitted] = React.useState(null);
  React.useLayoutEffect(() => {
    const el = scroller.current;
    if (!follow || height || !el) return;
    setFitted(Math.floor(el.clientHeight / RESULT_ROW) * RESULT_ROW);
  }, [follow, height]);
  const fixed = height ?? fitted ?? undefined;
  React.useLayoutEffect(() => {
    const el = scroller.current;
    if (!follow || !el) return undefined;
    const apply = () => {
      const checking = rows.findIndex((r) => r.state === 'checking');
      const wanted = (checking + 3) * RESULT_ROW - el.clientHeight;
      el.scrollTop = Math.max(0, Math.ceil(wanted / RESULT_ROW) * RESULT_ROW);
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  }, [follow, rows, fixed]);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: 0, flex: height ? 'none' : '1 1 0' }}>
      <DiagnosticsListHead />
      <div ref={scroller} style={{ height: fixed, flex: fixed ? 'none' : '1 1 0', minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>
        {rows.map((r, i) => (
          <DiagnosticServerRow key={i} {...r} />
        ))}
      </div>
    </div>
  );
}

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

// ── The wizard in its container ──

// step: provider | run | done. container: drawer (desktop, both modes) or sheet (the phone, no ×).
// `rows` is the run; `addresses` the card's state on step 1 (editing shows the body scrolled down to the
// addresses, both cuts between rows: the top one above the third provider, the bottom one above «Add
// address»); `supportUrl` whether the provider set one.
// A run stopped part-way reaches step 3 with the servers it checked; the rest are not listed.
function DiagnosticsWizard({ container = 'drawer', step = 'provider', provider = 'Glitch VPN', addresses = 'collapsed', rows = sampleRun({}), supportUrl = false }) {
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
        <DiagnosticsProgress done={finished} total={rows.length} />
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

// ── Spec cards ──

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

const SAMPLE_ROWS = {
  waiting: { flag: 'us', name: 'New York 2', state: 'waiting' },
  checking: { flag: 'fi', name: 'Helsinki 3', state: 'checking' },
  done: { flag: 'nl', name: 'Amsterdam 1', state: 'done', ping: 87, connect: 412, passed: 6 },
  partial: { flag: 'de', name: 'Frankfurt 2', state: 'done', ping: 320, connect: 790, passed: 4 },
  slow: { flag: 'gb', name: 'London 4', state: 'done', ping: 1200, connect: 2610, passed: 6 },
  failed: { flag: 'tr', name: 'Istanbul 1', state: 'failed', failure: 'TLS handshake failed' },
};
const ROW_CAPTION = { waiting: 'ждёт', checking: 'проверяется', done: 'готов', partial: 'часть проверок', slow: 'высокий пинг', failed: 'не подключился' };

XP.specs.K26 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`шаг 1 · тело drawer ${DRAWER_INNER} · выбран Glitch VPN, адреса свёрнуты`}>
        {desktopSupportStage(DRAWER_INNER + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <StepSegments step={1} steps={DIAGNOSTICS_STEPS} />
            <DiagnosticsProviderStep />
            <BtnPrimary label="Run" icon="play_arrow" block style={FULL_PRIMARY} />
          </div>
        ))}
      </Specimen>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <Specimen caption={`Check addresses · раскрыта · drawer ${DRAWER_INNER}`}>
          {desktopSupportStage(DRAWER_INNER + 32, <CheckAddressesSection expanded />)}
        </Specimen>
        <Specimen caption={`Check addresses · свёрнута · шторка ${SHEET_INNER}`}>
          {supportStage(SHEET_INNER + 32, <CheckAddressesSection compact />)}
        </Specimen>
      </div>
      <Specimen caption={`Check addresses · раскрыта · шторка ${SHEET_INNER} · адрес с ошибкой`}>
        {supportStage(SHEET_INNER + 32, <CheckAddressesSection expanded compact invalid={INVALID_CHECK_ADDRESS} />)}
      </Specimen>
      <Specimen caption={`Check addresses · правка · шторка ${SHEET_INNER} · адрес Microsoft только что удалён, тост`}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'center' }}>
          <UndoToast title={ADDRESS_REMOVED} width={MOBILE_TOAST_WIDTH} />
          {supportStage(SHEET_INNER + 32, <CheckAddressesSection expanded compact editing addresses={CHECK_ADDRESSES_AFTER_REMOVAL} invalid={INVALID_CHECK_ADDRESS} />)}
        </div>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Провайдер',
          items: [
            'Мастер «Diagnostics» открывает «Collect diagnostics» в Settings › About › Support (K20): дровер F12 на desktop в обоих режимах, шторка F6 без × на телефоне. Индикатор шагов — тот же, что у Add rule (K16), три полосы.',
            'Провайдеры — строки K10 в варианте choice, без кольца: на телефоне через 8, в дровере без зазора; My own servers тоже: выбирается один, выбор отмечает радио F3, без заливки. Мета — тот же один факт K10. Провайдера без серверов в списке нет: проверять нечего.',
            'Прогон запускает только «Run» — F1 primary во всю ширину внизу, футер дровера и шторки; кнопка отступает на 3 с боков, чтобы аберрация осталась в колонке. Пока список адресов проверки пуст, «Run» выключена (disabled F1). Сам по себе прогон не начинается никогда.',
          ],
        },
        {
          t: 'Адреса проверки',
          items: [
            '«Check addresses» — секция без карточки, через 24 под провайдерами: строка 32 с overline и справа глифом раскрытия в слоте 32. По умолчанию свёрнута (⌄); раскрытая (⌃) через 12 показывает адреса через 4, под ними ссылка F1 с иконкой «Add address». Desktop: поле F2 config и ghost icon-btn delete_forever на его первой строке, всегда.',
            'Телефон: обычно строка — только поле во всю колонку шторки (358) со своей строкой сообщения, без удаления. В строке overline раскрытой секции перед ⌃ — «Edit», F1 secondary compact 32: кнопка переключает режим, а не ведёт куда-то, поэтому не ссылка. Она открывает режим правки, в нём у каждого поля на первой строке dense ghost icon-btn × (close) 24 с глифом 12 в muted-fg, как × тоста, по центру слота 32 (зона нажатия 48 остаётся), через 8, и поле на время режима сужается до 318; кнопка читается «Done» и закрывает режим.',
            '× убирает адрес сразу, без диалога: тост F8 success «Address removed» с Undo, тот же, что у удалённого правила K16, 5 с. Тост телефона — над шторкой, 16 под строкой состояния, 358 в ширину (DM5).',
            'Адрес виден целиком (F2, «Ширина и перенос»): поле переносит его на границе токена (/ . : ,) и растёт строками по 20, не прокручивается и не режет. У каждого поля своя строка сообщения, зарезервирована всегда — поэтому адреса через 4, а видно их через 24. Адрес, который не читается, — кольцо danger и в строке сообщения «Only http and https addresses are supported» (url.schemeUnsupported; бюджет — по ширине поля: на телефоне 358 → 56 знаков, в режиме правки 318 → 52).',
            'По умолчанию шесть адресов: страницы без содержимого Google и Cloudflare (generate_204), Microsoft (connecttest.txt), Apple (captive) и эхо адреса выхода IPv4 и IPv6 — те же хосты, что у ядра. Список виден и правится, как адреса geo.',
            'Каждый адрес запрашивается только через проверяемый сервер, напрямую — никогда: адрес пользователя ни один адрес проверки не видит.',
          ],
        },
        {
          t: 'Подключение',
          items: [
            'Прогон не трогает подключение пользователя: каждый сервер проверяется через relay на этом сервере, а подключение остаётся как есть — до, во время и после прогона.',
          ],
        },
      ]}
    />
  </Spec>
);

XP.specs.K27 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={[`строка · drawer ${DRAWER_INNER}`, `строка · шторка ${SHEET_INNER}`]}
        labelWidth={120}
        rows={[
          { label: 'шапка', cells: [desktopSupportStage(DRAWER_INNER + 24, <DiagnosticsListHead />, 12), supportStage(SHEET_INNER + 24, <DiagnosticsListHead />, 12)] },
          ...Object.keys(SAMPLE_ROWS).map((k) => ({
            label: ROW_CAPTION[k],
            cells: [desktopSupportStage(DRAWER_INNER + 24, <DiagnosticServerRow {...SAMPLE_ROWS[k]} />, 12), supportStage(SHEET_INNER + 24, <DiagnosticServerRow {...SAMPLE_ROWS[k]} />, 12)],
          })),
          { label: 'прогресс', cells: [desktopSupportStage(DRAWER_INNER + 24, <DiagnosticsProgress done={12} total={30} />, 12), supportStage(SHEET_INNER + 24, <DiagnosticsProgress done={12} total={30} />, 12)] },
        ]}
      />
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Прогон',
          items: [
            'Шаг 2: под индикатором строка прогресса «12 of 30 servers» body-s muted-fg — без своей полосы, полоса здесь только у индикатора шагов. Ниже шапка и серверы провайдера, по одной строке; список прокручивается сам, прогресс стоит.',
            'Серверы проверяются по очереди: у каждого пинг без подключения (measurePings), затем через relay на этом сервере (openRelay) — каждый адрес проверки. Подключение пользователя остаётся как есть: прогон его не трогает. Список держит в виду сервер, который проверяется; срез сверху — между строками.',
            'Внизу F1 secondary «Stop» во всю ширину: прогон кончается сразу, relay закрывается, мастер переходит на шаг 3 с тем, что собрано. × и Esc во время прогона (на телефоне — свайп и «назад», × у шторки нет) делают то же: останавливают прогон и ведут на шаг 3, мастер не закрывается — собранное не теряется. В фоне прогон не идёт.',
          ],
        },
        {
          t: 'Строка',
          items: [
            'Строка 32 — сетка 32 десктопа, padding 0 12, радиус 12, без кольца и зебры: флаг 16, через 8 имя body fg в одну строку с многоточием, затем состояние.',
            'Шапка 24: overline muted-fg SERVER, PING, CONNECT, CHECKS, линия border снизу; колонки 56, 72, 56 через 12, числа по правому краю.',
            'CONNECT — время до ответа на первую проверку через сервер: первое соединение через него, рукопожатие включено.',
            'Waiting — body-s muted-fg. Проверяется — лоадер F1. Готов — пинг K8 в цвете уровня, Connect code-s с ms в muted-fg, пройденные проверки «6/6» — все в accent-green, часть («4/6») в accent-yellow. Не подключился — причина body-s danger словами приложения: diagnostics.failure.* («TLS handshake failed», «Connection refused»), тайм-аут — addConfig.failure.timeout («Timed out»). Не-результат занимает все три колонки от правого края.',
            'Пинг не измерился, а проверки через сервер ответили: сервер готов, под PING «n/a» в danger (ping.unavailable), как K8 пишет неизмеренный пинг; Connect и проверки — как у любого готового. В сводке K28 он среди отвечающих.',
          ],
        },
        {
          t: 'Что уходит наружу',
          items: [
            'Проверки идут только через проверяемый сервер: напрямую ни один адрес не запрашивается.',
            'Результаты копятся в отчёте на устройстве; наружу его отправляет только сам пользователь — Save или Share на шаге 3.',
          ],
        },
      ]}
    />
  </Spec>
);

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
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Итог',
          items: [
            'Шаг 3: под индикатором сводка — «28 of 30 servers answering» в роли title, под ней отказы по видам: вид label-s muted-fg, через 8 число code-s danger, виды через 24. Без отказов строки нет.',
            'Ниже те же строки серверов K27 с результатами, с начала списка; Connect — время до ответа на первую проверку через сервер, рукопожатие включено.',
            'Остановленный прогон: под сводкой строка body-s muted-fg «Stopped at 12 of 30 servers» — проверено из всех серверов провайдера; в списке только проверенные.',
            'Закрыть шаг 3 (×, Esc, скрим; на телефоне свайп и «назад»), пока отчёт не сохранён и не отправлен, — диалог F13 «Discard the report?» с «Cancel» и «Discard» (danger). После Save или Share × закрывает сразу, без диалога (DS5).',
          ],
        },
        {
          t: 'Действия',
          items: [
            'Внизу две кнопки F1 равной ширины через 12, главная справа. Desktop: Share — secondary, Save — primary (диалог сохранения файла). Телефон: Save — secondary, Share — primary (системное «Поделиться»).',
            '«Open provider support» — ссылка F1 во внешней форме (arrow_outward 12) над кнопками, только когда провайдер задал support-url: открывает браузер по нажатию. У My own servers её не бывает.',
            'До Save или Share отчёт не покидает устройство.',
          ],
        },
        {
          t: 'Отчёт',
          items: [
            'Один файл JSON: версии приложения, ядра и движка, ОС, режим маршрутизации, имя провайдера; для каждого сервера — имя, протокол и хост, пинг, connect (время до ответа на первую проверку или тип и код отказа), статус и время каждой проверки, адрес выхода; лог ядра на уровне Debug — по каждому серверу только строки, где названы хост этого сервера или хост адреса проверки, последние 300; очищенный по построению.',
            'В нём нет ключей, UUID, паролей и адреса подписки, нет других провайдеров и нет HWID.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  DIAGNOSTICS_PROVIDERS,
  CHECK_ADDRESSES,
  ADDRESS_REMOVED,
  INVALID_CHECK_ADDRESS,
  DiagnosticsProviderList,
  CheckAddressRow,
  CheckAddressesSection,
  DiagnosticsProviderStep,
  DiagnosticServerRow,
  DiagnosticsListHead,
  DiagnosticsProgress,
  DiagnosticsList,
  sampleRun,
  RUN_FAILURES,
  RUN_PARTIAL,
  DiagnosticsSummary,
  failureCounts,
  DiagnosticsActions,
  DiagnosticsWizard,
  DiscardReportDialog,
});
