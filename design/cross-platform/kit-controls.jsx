// Cross-platform app — supported formats and the add-config stepper.
// The stepper's geometry is Figma's (add-config-stepper 109:19306); the supported-formats block is
// app-unique and redesigned (Max: "reinvent it"). The field, the buttons and the containers the
// stepper sits in — sheet F6 on the phone, drawer F12 on desktop — are the UI-kit's (system.jsx).

const SAMPLE_LINK = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';
const SAMPLE_HTTP_LINK = 'http://spellbox.io/sub/8f3ac91e2b7dasdpja';
// Made-up configs for the editor: every key is FAKE padded to base64's 44, every id zeros.
const FAKE_PRIVATE_KEY = 'FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=';
const FAKE_PUBLIC_KEY = 'FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0AAA=';
const FAKE_SHARED_KEY = 'FAKEPSK0FAKEPSK0FAKEPSK0FAKEPSK0FAKEPSK0AAA=';
const FAKE_UUID = '00000000-0000-4000-8000-000000000000';
// The AmneziaWG config step 2.1 shows pasted: the field grows to hold it whole.
const SAMPLE_INI = [
  '[Interface]',
  `PrivateKey = ${FAKE_PRIVATE_KEY}`,
  'Address = 10.8.0.2/32',
  'Jc = 4',
  'Jmin = 40',
  'Jmax = 70',
  'S1 = 52',
  'S2 = 16',
  'H1 = 1033759284',
  'H2 = 2047281937',
  'H3 = 3141592653',
  'H4 = 4123456789',
  '[Peer]',
  `PublicKey = ${FAKE_PUBLIC_KEY}`,
  'Endpoint = 203.0.113.7:51820',
  'AllowedIPs = 0.0.0.0/0, ::/0',
].join('\n');
const SAMPLE_WIREGUARD = [
  '# Home server',
  '[Interface]',
  `PrivateKey = ${FAKE_PRIVATE_KEY}`,
  'Address = 10.8.0.2/32, fd00::2/128',
  'DNS = 1.1.1.1',
  '',
  '[Peer]',
  `PublicKey = ${FAKE_PUBLIC_KEY}`,
  `PresharedKey = ${FAKE_SHARED_KEY}`,
  'Endpoint = 203.0.113.7:51820',
  'AllowedIPs = 0.0.0.0/0, ::/0',
].join('\n');
const SAMPLE_MIHOMO = [
  'proxies:',
  '  - name: glitch-ams',
  '    type: vless',
  '    server: 203.0.113.7',
  '    port: 443',
  `    uuid: ${FAKE_UUID}`,
  '    tls: true # reality below',
  'proxy-groups:',
  '  - name: Auto',
  '    type: url-test',
  '    proxies: [glitch-ams]',
  'rules:',
  '  - MATCH,Auto',
].join('\n');
const SAMPLE_XRAY = [
  '{',
  '  "outbounds": [',
  '    {',
  '      "protocol": "vless",',
  '      "settings": {',
  '        "address": "203.0.113.7",',
  '        "port": 443,',
  `        "id": "${FAKE_UUID}"`,
  '      },',
  '      "streamSettings": { "network": "tcp", "security": "reality" }',
  '    }',
  '  ]',
  '}',
].join('\n');
// A provider's mihomo profile of twelve servers, too long for any container: the field reaches the
// container's maximum height and scrolls.
const SAMPLE_LONG = [
  '# Spellbox VPN, 12 servers',
  'mixed-port: 7890',
  'proxies:',
  ...['ams', 'fra', 'waw', 'hel', 'sto', 'lon', 'par', 'mad', 'mil', 'vie', 'prg', 'ist'].flatMap((city, i) => [
    `  - name: spellbox-${city}`,
    '    type: vless',
    `    server: 203.0.113.${10 + i}`,
    '    port: 443',
    `    uuid: ${FAKE_UUID}`,
  ]),
  'rules:',
  '  - MATCH,spellbox-ams',
].join('\n');
const DOCS_HOST = 'glitch-vpn.github.io/docs';

// ── supported formats ──

const FORMAT_GROUPS = [
  { label: 'Deep links', chips: ['incy://', 'happ://', 'glitchvpn://'], color: 'var(--accent-blue-fg)' },
  { label: 'Server links', chips: ['vless://', 'hysteria2://', 'awg://'], color: 'var(--accent-blue-fg)' },
  { label: 'Config files', chips: ['[Interface] …', '{ "outbound" }'], color: 'var(--fg)' },
];

const FORMAT_OVERLINE = { ...T.overline, color: 'var(--muted-fg)' };
const FORMAT_CHIP = { ...T.codeS, padding: '4px 8px', borderRadius: 4, background: 'var(--surface2)', whiteSpace: 'nowrap' };

// UI-kit F1 link: body-s, accent-blue, underlined, in a 24 row with an outward arrow 12.
function DocsLink() {
  return (
    <div style={{ height: 24, display: 'inline-flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--accent-blue-fg)' }}>
      <span style={{ ...T.bodyS, whiteSpace: 'nowrap', textDecoration: 'underline', textUnderlineOffset: 3 }}>
        Read more on {DOCS_HOST}
      </span>
      <Icon name="arrow_outward" size={12} />
    </div>
  );
}

// The whole row is the button.
function FormatsToggle({ open }) {
  return (
    <div style={{ height: 24, display: 'inline-flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--strong-muted)' }}>
      <span style={{ ...T.bodyS, whiteSpace: 'nowrap' }}>Supported formats</span>
      <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={12} />
    </div>
  );
}

// The toggle's line, and at its right end what the stepper puts there (`trailing`: K38's «Send to TV»).
function FormatsLine({ open, trailing }) {
  if (!trailing) return <FormatsToggle open={open} />;
  return (
    <div style={{ width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 'var(--spacing-sm)' }}>
      <FormatsToggle open={open} />
      {trailing}
    </div>
  );
}

// One layout for every width: the drawer's 504 body and the sheet's 358 column wrap the chips alike.
function SupportedFormats({ open = false, trailing }) {
  if (!open) return <FormatsLine open={false} trailing={trailing} />;
  return (
    <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', alignItems: 'flex-start' }}>
      <FormatsLine open trailing={trailing} />
      <div
        style={{
          width: '100%',
          boxSizing: 'border-box',
          padding: 'var(--spacing-sm)',
          borderRadius: 'var(--round-card)',
          background: 'var(--bg)',
          display: 'flex',
          flexDirection: 'column',
          gap: 'var(--spacing-sm)',
          alignItems: 'flex-start',
        }}
      >
        {FORMAT_GROUPS.map((g) => (
          <div key={g.label} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', alignItems: 'flex-start' }}>
            <span style={FORMAT_OVERLINE}>{g.label}</span>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 'var(--spacing-2xs)' }}>
              {g.chips.map((c) => (
                <span key={c} style={{ ...FORMAT_CHIP, color: g.color }}>{c}</span>
              ))}
            </div>
          </div>
        ))}
        <DocsLink />
      </div>
    </div>
  );
}

// ── add-config-stepper (109:19306) ──

// The F2 config editor per step: a value that reads keeps the neutral ring, the http link rings yellow
// with its warning under the field, fetching disables it. The field reserves no message line: the line appears
// only in a state that has a message — the http warning, the unreadable error — and moves Paste down.
// It grows with its value until the stepper reaches its container's maximum height, then scrolls inside.
const MESSAGE_STATES = ['warning', 'error'];
const STEP_FIELD = {
  1: { state: 'default' },
  2.1: { state: 'filled', value: SAMPLE_INI },
  2.2: { state: 'filled', value: SAMPLE_LINK },
  2.3: { state: 'warning', value: SAMPLE_HTTP_LINK },
  3: { state: 'disabled', value: SAMPLE_LINK },
  3.1: { state: 'disabled', value: SAMPLE_LINK },
};

const SUBSCRIPTION_FACTS = [
  ['Servers', '15'],
  ['Traffic limit', '100 GB'],
  ['Limit resets', '12.09.2026'],
  ['Expires', '28.09.2026'],
];

// Paste stretches beside the phone's QR button and hugs its label on desktop, which has no QR.
function PasteRow({ qr, disabled }) {
  const state = disabled ? 'disabled' : 'calm';
  return (
    <div style={{ display: 'flex', gap: 'var(--spacing-sm)', alignItems: 'center', width: '100%' }}>
      <BtnSecondary label="Paste" icon="content_paste" state={state} style={qr ? { flex: '1 0 0', minWidth: 0 } : undefined} />
      {qr && <BtnSecondaryIcon icon="qr_scan" state={state} />}
    </div>
  );
}

function SubscriptionSummary() {
  return (
    <>
      <span style={{ ...T.title, color: 'var(--fg)' }}>Spellbox VPN</span>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 'var(--spacing-sm)', padding: 'var(--spacing-xs) 0', width: '100%' }}>
        {SUBSCRIPTION_FACTS.map(([label, value]) => (
          <div key={label} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)' }}>
            <span style={{ ...T.label, color: 'var(--muted-fg)' }}>{label}</span>
            <span style={{ ...T.title, color: 'var(--fg)' }}>{value}</span>
          </div>
        ))}
      </div>
    </>
  );
}

// Step 3.1: the first fetch still failed once the loader's retries ran out. In place of the loader: the
// title line, what failed in a few words in body-s danger (never the address), one body muted-fg note,
// and two F1 secondaries of equal width, gap 12 — Delete removes the subscription, Keep closes with it
// added and retried every hour.
function FetchFailure({ reason = 'Server unavailable (503)' }) {
  const half = { flex: '1 0 0', minWidth: 0 };
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', width: '100%' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-2xs)', padding: 'var(--spacing-xs) 0' }}>
        <span style={{ ...T.title, color: 'var(--fg)' }}>Couldn't fetch the subscription</span>
        <span style={{ ...T.bodyS, color: 'var(--danger-fg)' }}>{reason}</span>
        <span style={{ ...T.body, color: 'var(--muted-fg)' }}>Retried every hour if kept</span>
      </div>
      <div style={{ display: 'flex', gap: 'var(--spacing-sm)', width: '100%' }}>
        <BtnSecondary label="Delete" icon="delete_forever" style={half} />
        <BtnSecondary label="Keep" icon="check" style={half} />
      </div>
    </div>
  );
}

// step: '1' empty · '2.1' raw config, valid · '2.2' subscription link, valid · '2.3' http link,
//       a warning · '3' fetching · '3.1' the fetch failed · '4' added.
// qr: the square QR button beside Paste — the phone's sheet only; it opens the «Scan QR code» sheet (F20) a step deeper.
// formats: 'collapsed' | 'open' — the supported-formats block on steps 1 and 2.x.
// width / height: 358 wide and at least 308 tall in the mobile sheet; the drawer passes '100%'.
// maxHeight: the most the container gives the stepper — the phone's sheet body under its cap
//     (PHONE_SHEET_MAX less SHEET_CHROME), the drawer's whole body. The config editor grows until the
//     stepper reaches it, then scrolls inside. An open formats list, step 3.1 and step 4's details grow
//     the stepper past it instead (the container then scrolls its body).
// details: step 4's subscription details under the summary; the address moves into them, masked, so the
//     link line above the summary goes, and the stepper grows past its height.
// value: what the field shows in place of the step's sample — a link opened from outside reaches step 3
//     with its address masked past the host, never the raw link.
// TV (K34): `focusAction` rings the step's one button — Add, or Done at step 4 — as the one the D-pad holds; `paste`
// false leaves out the Paste button, since a TV has no clipboard to take from.
// sendToTv: K38's way to a TV, the F1 link · icon «Send to TV» at the right end of the formats line — step 1 only,
//     while the field is empty: once a value is in the field the person is adding it here.
function AddConfigStepper({ step = '1', qr = true, formats = 'collapsed', width = 358, height = 308, maxHeight, details = null, value, focusAction = false, paste = true, sendToTv = true }) {
  const failed = step === '3.1';
  const fetching = step === '3' || failed;
  const added = step === '4';
  const grows = failed || (added && Boolean(details)) || (formats === 'open' && typeof height === 'number' && !fetching && !added);
  const most = maxHeight ?? (typeof height === 'number' ? PHONE_SHEET_MAX - SHEET_CHROME : height);
  return (
    <div
      style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        width,
        height: grows || typeof height === 'number' ? 'auto' : height,
        minHeight: height,
        maxHeight: grows ? undefined : most,
        boxSizing: 'border-box',
        flexShrink: 0,
      }}
    >
      <div style={{ flex: '1 1 auto', minHeight: 0, width: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
        <div style={{ flex: '0 1 auto', minHeight: 0, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', alignItems: 'flex-start', width: '100%' }}>
          {added ? (
            !details && <div style={{ minHeight: 24, width: '100%', padding: '2px 0', display: 'flex', alignItems: 'center', borderBottom: '1px solid var(--border)', boxSizing: 'border-box' }}>
              <span style={{ ...T.code, color: 'var(--muted-fg)', ...TOKEN_WRAP, minWidth: 0 }}>{breakAtTokens(SAMPLE_LINK)}</span>
            </div>
          ) : (
            <>
              <Field type="config" {...STEP_FIELD[step]} {...(value !== undefined ? { value } : null)} editor messageLine={MESSAGE_STATES.includes(STEP_FIELD[step].state)} />
              {paste && <PasteRow qr={qr} disabled={fetching} />}
            </>
          )}
          {!added && !fetching && <SupportedFormats open={formats === 'open'} trailing={sendToTv && step === '1' ? <BtnLink icon="send" label="Send to TV" /> : null} />}
          {fetching && (
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', width: '100%', padding: 'var(--spacing-xs) 0', opacity: 0.4 }}>
              <span style={{ ...T.title, color: 'var(--fg)' }}>Config subscription</span>
              <span style={{ ...T.title, color: 'var(--accent-green-fg)' }}>valid</span>
            </div>
          )}
          {added && <SubscriptionSummary />}
          {added && details && <div style={{ width: '100%', marginTop: 'var(--spacing-xs)' }}>{details}</div>}
        </div>
        <div style={{ flex: '1 0 auto', width: '100%', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end', alignItems: 'center' }}>
          {failed ? (
            <FetchFailure />
          ) : fetching ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', width: '100%' }}>
              <span style={{ ...T.title, color: 'var(--fg)', padding: 'var(--spacing-xs) 0' }}>Fetching server configs...</span>
              <BtnSecondary state="loading" block />
            </div>
          ) : added ? (
            <BtnSecondary label="Done" icon="check" block state={focusAction ? 'focus' : 'calm'} />
          ) : (
            <BtnSecondary label="Add" icon="add" state={step === '1' ? 'disabled' : focusAction ? 'focus' : 'calm'} block />
          )}
        </div>
      </div>
    </div>
  );
}

// The confirm that closing a sheet or a drawer after useful but unfinished work opens. checked: step
// 2.2, the subscription read and not added. failed: step 3.1, the first fetch failed and neither Keep
// nor Delete pressed — closing deletes it.
const EXIT_COPY = {
  checked: { title: 'Stop adding?', body: 'Nothing will be saved.', verb: 'Stop' },
  failed: { title: 'Delete the subscription?', body: "It couldn't be fetched.", verb: 'Delete' },
};

function ExitDialog({ desktop = false, work = 'checked' }) {
  return <Dialog icon="playlist_remove" {...EXIT_COPY[work]} desktop={desktop} />;
}

// ── Spec cards ──

XP.specs.K6 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start' }}>
      <Specimen caption="collapsed — строка 24">
        <SupportedFormats />
      </Specimen>
      <Specimen caption="open — в дровере, тело 504">
        <div style={{ width: 504 }}><SupportedFormats open /></div>
      </Specimen>
      <Specimen caption="open — в шторке, 390 − 32 = 358">
        <div style={{ width: 358 }}><SupportedFormats open /></div>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Свёрнут',
          items: [
            'Одна строка высотой 24, и вся строка — кнопка: «Supported formats» (body-s, strong-muted) и через 4 шеврон 12 (мелкая мета, как текст рядом) — keyboard_arrow_down, в раскрытом виде keyboard_arrow_up.',
            'Один вид на все ширины: тот же компонент в дровере (536, тело 504) и в шторке (390 − 32 = 358).',
          ],
        },
        {
          t: 'Раскрыт',
          items: [
            'Под строкой через 8 — карточка во всю ширину колонки: радиус 12, заливка bg без обводки — один признак на контейнер, padding 12, gap 12.',
            'Три группы. В каждой подпись overline (Tektur 500 12/16, +8 %, верхний регистр, muted-fg), под ней через 8 ряд чипов с переносом, gap 4: Deep links — incy:// · happ:// · glitchvpn://; Server links — vless:// · hysteria2:// · awg://; Config files — [Interface] … · { "outbound" }.',
            'Чип: code-s (JetBrains Mono 12/16), padding 4 / 8 — высота 24, радиус 4, фон surface2; схемы ссылок — accent-blue, образцы файлов — fg.',
          ],
        },
        {
          t: 'Ссылка на документацию',
          items: [
            'Под группами, один раз: «Read more on glitch-vpn.github.io/docs ↗» в стиле ссылки F1 (UI-kit) — body-s, accent-blue, подчёркивание, стрелка arrow_outward 12; строка 24.',
            'glitch-vpn.github.io/docs — единственный адрес, который приложение отдаёт браузеру; открывается по явному нажатию, само приложение к нему не обращается.',
          ],
        },
      ]}
    />
  </Spec>
);

const STEP_CAPTIONS = {
  1: '1 · пусто — Add выключена',
  2.1: '2.1 · конфиг AmneziaWG — valid, поле выросло',
  2.2: '2.2 · подписка — valid',
  2.3: '2.3 · http-подписка — предупреждение',
  3: '3 · загрузка серверов',
  3.1: '3.1 · загрузка не удалась — Keep или Delete',
  4: '4 · подписка добавлена',
};

// The editor on its own in the sheet's 358 column, one value per known format and the plain link.
const EDITOR_SPECIMENS = [
  { value: SAMPLE_WIREGUARD, caption: 'WireGuard — секции, ключи, =, значения, комментарий' },
  { value: SAMPLE_MIHOMO, caption: 'mihomo YAML' },
  { value: SAMPLE_XRAY, caption: 'xray JSON' },
  { value: SAMPLE_XRAY, folded: [2], caption: 'xray JSON — массив outbounds свёрнут, номера пропускают скрытые строки' },
  { value: SAMPLE_MIHOMO, folded: [1], caption: 'mihomo YAML — блок proxies свёрнут' },
  { value: SAMPLE_MIHOMO, folded: [2], caption: 'mihomo YAML — элемент списка glitch-ams свёрнут вместе с полями' },
  { value: SAMPLE_LINK, caption: 'одна ссылка — без номеров и без подсветки' },
];

const K7_SURFACE = { background: 'var(--surface)', boxShadow: '0 0 0 1px var(--border)' };

XP.specs.K7 = () => (
  <Spec width={2712}>
    <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
      {['1', '2.1', '2.2', '2.3', '3', '3.1', '4'].map((s) => (
        <Specimen key={s} caption={STEP_CAPTIONS[s]}>
          <div style={K7_SURFACE}>
            <AddConfigStepper step={s} />
          </div>
        </Specimen>
      ))}
    </div>
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 24, alignItems: 'flex-start' }}>
      {EDITOR_SPECIMENS.map(({ value, folded, caption }) => (
        <Specimen key={caption} caption={caption}>
          <div style={{ ...K7_SURFACE, width: 358, padding: 'var(--spacing-md) 0', display: 'flex' }}>
            <Field type="config" editor state="filled" value={value} folded={folded} messageLine={false} />
          </div>
        </Specimen>
      ))}
      <Specimen caption="длинный профиль — степпер упёрся в 591 (шторка 675 без своей обвязки), поле прокручивается">
        <div style={K7_SURFACE}>
          <AddConfigStepper step="2.1" value={SAMPLE_LONG} />
        </div>
      </Specimen>
    </div>
    <SpecRules
      columns={7}
      rules={[
        {
          t: 'Каркас',
          items: [
            'Колонка 358 × 308 (мобильная шторка), внутри два блока через 12: верхний — колонка с зазором 16, нижний — занимает остаток и прижимает кнопку действия к низу.',
            'Контейнер — из UI-kit: на телефоне шторка F6 без ×, на десктопе в simple и в advanced один и тот же дровер F12 (536). В дровере степпер растягивается на тело, 504.',
            'Раскрытый список форматов увеличивает высоту; шторка тогда прокручивает тело.',
            'Поле — F2 config, кнопки — F1 (UI-kit); здесь только их расстановка и состояния по шагам.',
            'Заголовок контейнера — title (Tektur 400 16/24): переносится, не обрезается, до 2 строк. Бюджет — ширина заголовка ÷ средняя ширина знака Tektur 400 16, вниз до кратного 4; средняя — 9.26 px у кириллицы против 8.10 у латиницы (пять русских и пять английских заголовков с пробелами), счёт по кириллице, как в UI-kit F6, F12, F13. Дровер (468) — до 48 символов в строке, до 2 строк — 96 на заголовок; дровер с ← (432) — до 44 символов в строке, до 2 строк — 88 на заголовок; шторка телефона (318: с иконкой, без ×) — до 32 символов в строке, до 2 строк — 64 на заголовок; диалог на телефоне (310) — до 32 символов в строке, до 2 строк — 64 на заголовок; диалог на десктопе (352) — до 36 символов в строке, до 2 строк — 72 на заголовок. Локализованные заголовки подбираются под бюджет.',
          ],
        },
        {
          t: 'Шаги 1 – 2.3',
          items: [
            'Поле, под ним btn-secondary Paste (content_paste), затем Supported formats (K6).',
            'QR (secondary-icon qr_scan) — только на телефоне, и Paste тянется до него. Он открывает шторку «Scan QR code» (F20) шагом глубже, с ← обратно к полю (AM34): та же камера, что у QR верхней панели, и прочитанное идёт туда же, куда по ссылке извне, — подписка в подтверждение (AM10), код ТВ в Send to TV; поле сканер не заполняет. QR остаётся здесь, а не только в верхней панели: Paste и QR — строка ввода, и человек с QR в руках ищет камеру там, где вводит; шапка главной в это время под скримом шторки. На десктопе QR нет ни в simple, ни в advanced: Paste по ширине подписи.',
            'Шаг 1, пока поле пустое: в правом конце строки Supported formats — F1 ссылка с иконкой «Send to TV» (send 12): путь отправить свой конфиг на ТВ (K38). Ссылка, а не третья кнопка рядом с Paste и QR: Paste и QR вносят конфиг сюда, а эта уводит его отсюда, и строка кнопок остаётся строкой ввода. С значением в поле ссылки нет: человек добавляет его здесь.',
            'Шаг 1: поле пустое, Add — btn-secondary во всю ширину в disabled. 2.1 — вставлен конфиг AmneziaWG на 16 строк, 2.2 — ссылка подписки; оба прочитаны — рамка поля остаётся strong-muted (цвет у рамки только у предупреждения и ошибки), внутри поля статуса нет. Поле — редактор конфига (F2 config, см. «Редактор конфига»): набрано code 14/20 (JetBrains Mono) — и плейсхолдер, и значение; значение переносится на границе токена (/ . : ,), не посреди слова, и поле растёт строками по 20: 32, 52, 72 и дальше, сколько нужно значению.',
            '2.3 — ссылка по http: предупреждение — рамка accent-yellow, под полем «insecure http link» body-s warning-fg; Add остаётся доступной.',
            'Исключение из F2: строка сообщения не зарезервирована — зазор 4 и строка body-s 16 появляются только с сообщением (http-предупреждение, ошибка чтения) и сдвигают Paste вниз. Строка одна и не переносится: шторка телефона (358) — до 56 символов, дровер (504) — до 80; локализованный текст подбирается под бюджет.',
          ],
        },
        {
          t: 'Редактор конфига',
          items: [
            'Поле не сворачивается и не обрезает значение: оно растёт с содержимым, пока контейнер не дойдёт до своей максимальной высоты: шторка на телефоне — 80 % экрана (675, телу степпера остаётся 591), дровер на десктопе — до низа окна. Дальше поле прокручивается внутри, только по вертикали, с тонким бегунком: 4 в ширину, divider, радиус full, 4 от кольца. По горизонтали поле не прокручивается никогда. Под курсором оно не схлопывается по высоте и не раскрывается.',
            'Paste, Supported formats и Add остаются на месте: уступает только поле. Ниже трёх строк поле не сжимается — тогда прокручивается тело контейнера.',
            'Телефон с клавиатурой: шторка поднимается над клавиатурой и становится ниже, поэтому поле упирается в её максимум раньше и раньше начинает прокручиваться; Paste и Add остаются в шторке над клавиатурой.',
            'Номера строк — когда в значении больше одной строки: колонка слева, code-s muted-fg, вправо, шириной в самый длинный номер, через 12 от текста. Строка, перенесённая по ширине, номера не получает: продолжение стоит под текстом, не под колонкой. Одна ссылка подписки — без колонки.',
            'Подсветка — у WireGuard / AmneziaWG INI, mihomo YAML и xray JSON; ссылка и незнакомый текст не подсвечиваются. Секции ([Interface], [Peer]; ключ верхнего уровня без значения в YAML — proxies:, rules:) — --syntax-section, ключи — --syntax-key, = : , скобки — --syntax-punctuation, строки и значения — --syntax-string, числа, true / false / null — --syntax-number, комментарии — --syntax-comment. Цвета — в F2.',
            'Сворачивание — у подсвеченных JSON и YAML (INI и простой текст не сворачиваются): шеврон 12 muted-fg в колонке номеров, через 4 от номера, — у строки, которая открывает объект или массив JSON либо ключ YAML с блоком или списком под ним, либо элемент списка YAML с полями под ним («- name: glitch-ams» над «type:», «server:»); у остальных строк место пустое. Свёрнутая строка кончается muted «…», в JSON — и закрывающей скобкой («"outbounds": [ … ]»); скрытых строк нет, номера их пропускают. Подробно — в F2.',
            'Выше 2000 строк или 64 КБ подсветки нет: значение целиком простым текстом, без сообщения. Номера строк остаются.',
          ],
        },
        {
          t: 'Шаг 3',
          items: [
            'Поле, Paste и QR — disabled (40 %), строка Config subscription · valid — 40 %. Supported formats нет.',
            'Над кнопкой — Fetching server configs... (title, fg), под ним через 8 btn-secondary в loading: лоадер вместо подписи, ширина та же.',
            'Первая загрузка, упавшая временно — 5xx (503) или 429 с Retry-After в несколько секунд, — повторяется под тем же лоадером несколько секунд; 429, просящий минуты и дольше, не пережидается. Не вышло — шаг 3.1.',
            'Пришли по ссылке извне (AS15, AM17): в поле — адрес подписки, скрытый после хоста («https://spellbox.io/********»), как в подтверждении; сама ссылка не показывается никогда.',
          ],
        },
        {
          t: 'Шаг 3.1',
          items: [
            'Верх — как на шаге 3: поле, Paste и QR disabled, строка Config subscription · valid — 40 %. Меняется только низ: вместо лоадера — отказ и два действия.',
            'Couldn\'t fetch the subscription (title, fg); под ним через 4 — что не вышло, в несколько слов, body-s danger, без адреса: «Server unavailable (503)», «Too many requests (429)», «Timed out», «TLS handshake failed», «Not found (404)», «Rejected by the provider (403)» для прочих 4xx и «Couldn\'t be fetched» для всего остального; через 4 — «Retried every hour if kept» (body, muted-fg).',
            'Через 8 — две btn-secondary равной ширины через 12: Delete (delete_forever) слева, Keep (check) справа. Danger нет: это не подтверждение F13.',
            'Keep закрывает контейнер: подписка добавлена, пустая, и повторяется каждый час. Delete удаляет её и закрывает контейнер. Заголовок контейнера — Add configuration.',
            'Закрыть шаг 3.1 иначе — ×, Esc, скрим, свайп — значит не выбрать: открывается диалог F13 «Delete the subscription?» (AS16, AM18), Delete в нём удаляет подписку, Cancel возвращает на шаг.',
          ],
        },
        {
          t: 'Шаг 4',
          items: [
            'Поле и кнопки уходят: ссылка code muted-fg над линией border, видна целиком — переносится на границе токена (/ . : ,), обычная ссылка подписки укладывается в 2 строки; многоточия нет.',
            'Имя подписки (title), сетка 2 колонки через 12: Servers, Traffic limit, Limit resets, Expires — подпись label muted-fg над значением title.',
            'Done — btn-secondary с check во всю ширину. Заголовок контейнера — Subscription added на всех платформах.',
            'С деталями подписки (AS10, AM12): под сеткой через 24 — те же детали, что из меню провайдера (Details); адрес уходит в них, скрытый, и строка ссылки над именем не рисуется. Степпер растёт, тело контейнера прокручивается, Done — за деталями.',
          ],
        },
        {
          t: 'Закрытие',
          items: [
            'Закрытие шторки или дровера (×, Esc, скрим, свайп) после полезной, но незавершённой работы — ссылка проверена или серверы получены, а Add не нажата — открывает диалог F13 (UI-kit) «Stop adding?» (AS7, AM7).',
            'Текст: «Nothing will be saved.» Кнопки: Cancel (secondary, слева) · Stop (danger, справа).',
            'Шаг 3.1 закрывают так же через диалог: «Delete the subscription?», «It couldn\'t be fetched.» Кнопки: Cancel · Delete (danger) — Delete удаляет подписку (AS16, AM18).',
            'Без незавершённой работы контейнер закрывается сразу.',
            'Иконка диалога — playlist_remove.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  SupportedFormats,
  AddConfigStepper,
  ExitDialog,
});
