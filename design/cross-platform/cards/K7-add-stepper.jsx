// Area: add | K7 · add-config-stepper, the seven add steps (1, 2.1–2.3, 3, 3.1, 4): the F2 config editor per step, Paste and
// QR, the fetch and its failure, the added subscription, and the confirm that closing opens; Edit config, the same editor
// filled with an own server's config (B-0691). The geometry is
// Figma's (add-config-stepper 109:19306); the field, the buttons and the containers the stepper sits in — sheet F6
// on the phone, drawer F12 on desktop — are the UI-kit's (system/F6-F12-F13-containers.jsx). Its rules: K7-add-stepper.rules.md.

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
  2.4: { state: 'error', value: HAPP_LINK, message: 'This link is for Happ only. Ask the provider for a regular subscription link' },
  2.5: { state: 'error', value: TWO_SUBSCRIPTION_LINKS, message: '2 links found, keep one' },
  3: { state: 'disabled', value: SAMPLE_LINK },
  3.1: { state: 'disabled', value: SAMPLE_LINK },
};

const SUBSCRIPTION_FACTS = [
  ['Servers', '15'],
  ['Traffic limit', '100 GB'],
  ['Limit resets', '12.09.2026'],
  ['Expires', '28.09.2026'],
];

// Paste stretches beside the phone's QR button, a square of its height, and hugs its label on desktop, which has no QR.
function PasteRow({ qr, disabled }) {
  const state = disabled ? 'disabled' : 'calm';
  return (
    <div style={{ display: 'flex', gap: 'var(--spacing-sm)', alignItems: 'stretch', width: '100%' }}>
      <BtnSecondary label="Paste" icon="content_paste" state={state} style={qr ? { flex: '1 0 0', minWidth: 0 } : undefined} />
      {qr && <BtnSecondaryIcon icon="qr_scan" state={state} style={{ height: 'auto', width: 'auto', aspectRatio: '1' }} />}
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
function FetchFailure({ reason = 'Server unavailable (503)', focusKeep = false }) {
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
        <BtnSecondary label="Keep" icon="check" state={focusKeep ? 'focus' : 'calm'} style={half} />
      </div>
    </div>
  );
}

// Step 3.1 as proposed: `reason` (NO_SERVERS) says what happened in plain words, then what helps, then the technical reason in
// muted-fg. Later closes with the subscription kept on Home; the action takes the rest of the row and holds the TV's focus.
// A `reason` whose link is not stored (`stored: false`) has no Later: closing would drop the link, and asks first.
// stacked: the two do not fit one line, so the action stands over Later.
function NoServersFailure({ reason, message, support, focusAction = false, words = {}, stacked = false }) {
  const again = reason.action === 'update';
  const label = again ? words.again || 'Try again' : NO_SERVERS_ACTION[reason.action];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)', width: '100%' }}>
      <div role="status" style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-2xs)' }}>
        <span style={{ ...T.title, color: 'var(--fg)', overflowWrap: 'anywhere' }}>{reason.title}</span>
        {!message && reason.body && <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{reason.body}</span>}
        {reason.note && <span style={{ ...T.bodyS, color: 'var(--warning-fg)' }}>{reason.note}</span>}
        {reason.detail && <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{reason.detail}</span>}
      </div>
      {message && <ProviderSaid text={message} support={support} raised />}
      <div style={{ display: 'flex', flexDirection: stacked ? 'column-reverse' : undefined, gap: 'var(--spacing-sm)', width: '100%' }}>
        {reason.stored !== false && <BtnSecondary label={words.later || 'Later'} block={stacked} />}
        <BtnSecondary label={label} icon={NO_SERVERS_ICON[reason.action]} block state={focusAction ? 'focus' : 'calm'} style={stacked ? undefined : { flex: '1 1 0', width: 'auto', minWidth: 0 }} />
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
// typing: the caret is in the field.
// reason: step 3.1 as proposed (NoServersFailure), with `message` and `support` of the provider and `words` in another language: the
//     field, Paste and QR stay live over it, and the «valid» line goes. A masked address (a link from outside) keeps its field disabled.
function AddConfigStepper({ step = '1', qr = true, formats = 'collapsed', width = 358, height = 308, maxHeight, details = null, value, focusAction = false, paste = true, sendToTv = true, typing = false, reason, message, support, words, stacked }) {
  const failed = step === '3.1';
  const fetching = step === '3' || (failed && !reason);
  const live = reason && !value?.includes('***') ? { state: 'filled' } : null;
  // The drawer is as tall as its window: the words stand under the field they speak of, not at the far end.
  const besideField = reason && typeof height !== 'number';
  const pastes = reason?.action === 'paste';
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
              <Field type="config" {...STEP_FIELD[step]} {...live} {...(value !== undefined ? { value } : null)} {...(typing ? { state: 'focused' } : null)} editor messageLine={MESSAGE_STATES.includes(STEP_FIELD[step].state)} />
              {paste && !pastes && <PasteRow qr={qr} disabled={fetching} />}
            </>
          )}
          {!added && !fetching && !failed && <SupportedFormats open={formats === 'open'} trailing={sendToTv && step === '1' ? <BtnLink icon="send" label="Send to TV" /> : null} />}
          {fetching && (
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', width: '100%', padding: 'var(--spacing-xs) 0', opacity: 0.4 }}>
              <span style={{ ...T.title, color: 'var(--fg)' }}>Config subscription</span>
              <span style={{ ...T.title, color: 'var(--accent-green-fg)' }}>valid</span>
            </div>
          )}
          {added && <SubscriptionSummary />}
          {added && details && <div style={{ width: '100%', marginTop: 'var(--spacing-xs)' }}>{details}</div>}
        </div>
        <div style={{ flex: '1 0 auto', width: '100%', display: 'flex', flexDirection: 'column', justifyContent: besideField ? 'flex-start' : 'flex-end', paddingTop: besideField ? 'var(--spacing-xs)' : 0, alignItems: 'center' }}>
          {reason ? (
            <NoServersFailure reason={reason} message={message} support={support} focusAction={focusAction} words={words} stacked={stacked} />
          ) : failed ? (
            <FetchFailure focusKeep={focusAction} />
          ) : fetching ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', width: '100%' }}>
              <span style={{ ...T.title, color: 'var(--fg)', padding: 'var(--spacing-xs) 0' }}>Fetching server configs...</span>
              <BtnSecondary state="loading" block />
            </div>
          ) : added ? (
            <BtnSecondary label="Done" icon="check" block state={focusAction ? 'focus' : 'calm'} />
          ) : (
            <BtnSecondary label="Add" icon="add" state={['1', '2.4', '2.5'].includes(step) ? 'disabled' : focusAction ? 'focus' : 'calm'} block />
          )}
        </div>
      </div>
    </div>
  );
}

// ── K7: Edit config (approved 2026-12-09 B-0691) ──

// A server of the user's own opens its config here from its options' Edit config: the same editor, filled with what
// the server holds, titled Edit config, with Save where Add stands. The name is not in the text: it stays the user's
// (Rename is its own option), so the editor never renames. No QR, no Supported formats and no Send to TV: the field
// already holds a config, and Paste stays to put the provider's new one in its place. Save reads the text as Add does
// and replaces the server where it stands — its name, its star, its place and what points at it stay. A text Save
// refuses keeps the editor open and says why under the field, in the add flow's way (body-s danger-fg, the ring
// danger): «unsupported format» as the add flow says it, and two words of the edit's own, for more than one server
// and for a config another server of My own servers already holds.
const EDIT_CONFIG_TITLE = 'Edit config';
const EDIT_FIELD = {
  opened: { state: 'filled', value: SAMPLE_INI },
  edited: { state: 'filled', value: SAMPLE_INI_MOVED },
  unreadable: { state: 'error', value: SAMPLE_BARE_ENDPOINT, message: 'unsupported format' },
  several: { state: 'error', value: SAMPLE_THREE_LINKS, message: '3 servers found, keep one' },
  duplicate: { state: 'error', value: SAMPLE_DUPLICATE_LINK, message: 'Already in My own servers' },
};

// result: 'opened' the stored config, Save off until the text changes · 'edited' the Endpoint typed over, Save on ·
//     'unreadable' | 'several' | 'duplicate' a refused Save: the field in error with its words, Save on, since the
//     next change is the person's.
// width / height / maxHeight: as AddConfigStepper's. The TV has no editor (TV162–TV164, the K7 rules).
function EditConfigStepper({ result = 'opened', width = 358, height = 308, maxHeight }) {
  const field = EDIT_FIELD[result];
  const refused = field.state === 'error';
  const most = maxHeight ?? (typeof height === 'number' ? PHONE_SHEET_MAX - SHEET_CHROME : height);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', width, height: typeof height === 'number' ? 'auto' : height, minHeight: height, maxHeight: most, boxSizing: 'border-box', flexShrink: 0 }}>
      <div style={{ flex: '1 1 auto', minHeight: 0, width: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
        <div style={{ flex: '0 1 auto', minHeight: 0, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', width: '100%' }}>
          <Field type="config" editor {...field} messageLine={refused} />
          <PasteRow qr={false} />
        </div>
        <div style={{ flex: '1 0 auto', width: '100%', display: 'flex', flexDirection: 'column', justifyContent: 'flex-end' }}>
          <BtnSecondary label="Save" icon="check" state={result === 'opened' ? 'disabled' : 'calm'} block />
        </div>
      </div>
    </div>
  );
}

// The confirm that closing a sheet or a drawer after useful but unfinished work opens. checked: step
// 2.2, the subscription read and not added. failed: step 3.1, the first fetch failed and neither Keep
// nor Delete pressed — closing deletes it.
// edited: Edit config closed with a changed text not saved (approved 2026-12-09 B-0691) — the server keeps the config it had.
const EXIT_COPY = {
  checked: { title: 'Stop adding?', body: 'Nothing will be saved.', verb: 'Stop' },
  failed: { title: 'Delete the subscription?', body: "It couldn't be fetched.", verb: 'Delete' },
  edited: { title: 'Discard changes?', body: 'The server keeps its config.', verb: 'Discard' },
};

function ExitDialog({ desktop = false, work = 'checked' }) {
  return <Dialog icon={work === 'edited' ? 'edit_note' : 'playlist_remove'} {...EXIT_COPY[work]} desktop={desktop} />;
}

const STEP_CAPTIONS = {
  1: '1 · empty — Add off',
  2.1: '2.1 · AmneziaWG config — valid, the field grew',
  2.2: '2.2 · subscription — valid',
  2.3: '2.3 · http subscription — a warning',
  3: '3 · fetching servers',
  3.1: '3.1 · the fetch failed — Keep or Delete',
  4: '4 · subscription added',
};

const FAILURE_SPECIMENS = [
  ['unreachable', 'approved · 3.1 · the address does not open'],
  ['down', 'approved · 3.1 · the provider answers 503'],
  ['devices', 'approved · 3.1 · the device limit, with the provider\'s words', { message: PROVIDER_SAID }],
  ['refused', 'approved · 3.1 · refused for good: the action is Paste, so the row over it goes'],
  ['unreadable', 'approved · 3.1 · servers the app cannot read'],
];

// The editor on its own in the sheet's 358 column, one value per known format and the plain link.
const EDITOR_SPECIMENS = [
  { value: SAMPLE_WIREGUARD, caption: 'WireGuard — sections, keys, =, values, a comment' },
  { value: SAMPLE_MIHOMO, caption: 'mihomo YAML' },
  { value: SAMPLE_XRAY, caption: 'xray JSON' },
  { value: SAMPLE_XRAY, folded: [2], caption: 'xray JSON — the outbounds array folded, numbers skip hidden lines' },
  { value: SAMPLE_MIHOMO, folded: [1], caption: 'mihomo YAML — the proxies block folded' },
  { value: SAMPLE_MIHOMO, folded: [2], caption: 'mihomo YAML — the glitch-ams list item folded with its fields' },
  { value: SAMPLE_LINK, caption: 'one link — no numbers, no highlight' },
];

const K7_SURFACE = { background: 'var(--surface)', boxShadow: '0 0 0 1px var(--border)' };

const EDIT_CAPTIONS = {
  opened: 'Edit config · approved 2026-12-09 B-0691 — opened on the server\'s config, Save off',
  edited: 'Edit config · the Endpoint typed over, Save on',
  unreadable: 'Edit config · a bare address — unsupported format',
  several: 'Edit config · three links — one server only',
  duplicate: 'Edit config · another own server\'s link',
};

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
      <Specimen caption="a long profile — the stepper hit 591 (sheet 675 without its chrome), the field scrolls">
        <div style={K7_SURFACE}>
          <AddConfigStepper step="2.1" value={SAMPLE_LONG} />
        </div>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
      {FAILURE_SPECIMENS.map(([id, caption, props]) => (
        <Specimen key={id} caption={caption}>
          <div style={K7_SURFACE}>
            <AddConfigStepper step="3.1" reason={NO_SERVERS[id]} {...props} />
          </div>
        </Specimen>
      ))}
      <Specimen caption="approved · 2.4 · a link for another app">
        <div style={K7_SURFACE}><AddConfigStepper step="2.4" /></div>
      </Specimen>
      <Specimen caption="approved · 2.5 · two links in the text">
        <div style={K7_SURFACE}><AddConfigStepper step="2.5" /></div>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
      {Object.entries(EDIT_CAPTIONS).map(([result, caption]) => (
        <Specimen key={result} caption={caption}>
          <div style={K7_SURFACE}>
            <EditConfigStepper result={result} />
          </div>
        </Specimen>
      ))}
    </div>
    <SpecRules columns={8} rules={rulesFrom('cards/K7-add-stepper.rules.md')} />
  </Spec>
);

Object.assign(window, {
  AddedSubscriptionSummary: SubscriptionSummary,
  AddConfigStepper,
  EditConfigStepper,
  EDIT_CONFIG_TITLE,
  ExitDialog,
});
