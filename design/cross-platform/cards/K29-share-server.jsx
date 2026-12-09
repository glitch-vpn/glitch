// Area: servers | K29 · Share a server of the user's own: its QR code, the link or the config with Copy, the system Share. Its
// rules: K29-share-server.rules.md.

// A server as one F19 value row: its name in body-s fg and its K8 protocol, 8 apart.
function ServerNameRow({ label = 'Server', name, protocol }) {
  return (
    <SettingsGroupValueRow label={label}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)', minWidth: 0 }}>
        <span style={{ ...T.bodyS, color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 }}>{name}</span>
        <ProtocolLine {...protocol} />
      </div>
    </SettingsGroupValueRow>
  );
}

const QR_SIDE = 240;
const QR_MODULES = 25;
const QR_QUIET = 20;
const QR_FINDERS = [[0, 0], [QR_MODULES - 7, 0], [0, QR_MODULES - 7]];

// A version-2 code's fixed patterns — three finders, their separators, the timing lines, the alignment
// square — over modules drawn from `seed`: a stand-in for the link's code, never a real one.
function qrModules(seed) {
  const dark = Array.from({ length: QR_MODULES }, () => Array(QR_MODULES).fill(false));
  const fixed = Array.from({ length: QR_MODULES }, () => Array(QR_MODULES).fill(false));
  const square = (x0, y0, size, ring) => {
    for (let y = 0; y < size; y += 1) {
      for (let x = 0; x < size; x += 1) {
        const edge = Math.min(x, y, size - 1 - x, size - 1 - y);
        dark[y0 + y][x0 + x] = ring(edge);
        fixed[y0 + y][x0 + x] = true;
      }
    }
  };
  QR_FINDERS.forEach(([x, y]) => {
    square(Math.max(0, x - 1), Math.max(0, y - 1), 8, () => false);
    square(x, y, 7, (edge) => edge !== 1);
  });
  square(16, 16, 5, (edge) => edge !== 1);
  for (let i = 8; i < QR_MODULES - 8; i += 1) {
    dark[6][i] = dark[i][6] = i % 2 === 0;
    fixed[6][i] = fixed[i][6] = true;
  }
  let state = seed;
  for (let y = 0; y < QR_MODULES; y += 1) {
    for (let x = 0; x < QR_MODULES; x += 1) {
      state = (state * 1103515245 + 12345) % 2147483648;
      if (!fixed[y][x]) dark[y][x] = state % 7 < 3;
    }
  }
  return dark;
}

// The link's QR code, 240: the ink on its paper — dark on light in every theme (--qr-ink, --qr-paper) —
// with a 20 quiet zone, radius 12 and a border ring.
function QrCode({ seed = 29 }) {
  const path = qrModules(seed)
    .flatMap((line, y) => line.map((on, x) => (on ? `M${x} ${y}h1v1h-1z` : '')))
    .join('');
  return (
    <div style={{ width: QR_SIDE, height: QR_SIDE, boxSizing: 'border-box', padding: QR_QUIET, borderRadius: 'var(--round-card)', background: 'var(--qr-paper)', boxShadow: ring('var(--border)'), flexShrink: 0 }}>
      <svg viewBox={`0 0 ${QR_MODULES} ${QR_MODULES}`} width={QR_SIDE - 2 * QR_QUIET} height={QR_SIDE - 2 * QR_QUIET} shapeRendering="crispEdges" style={{ display: 'block' }}>
        <path d={path} fill="var(--qr-ink)" />
      </svg>
    </div>
  );
}

// Share — a server of the user's own: its QR code centred, 24 under it one F19 block — the server by
// name and protocol, and the text it was added from in full in code-s, wrapping at its tokens: «Link» for
// a link, «Config» for a config (its lines kept). Copy (F1 «copied») and share, which hands the text to the
// system's share sheet, stand at the right end of that row's label line, so the text takes the row's whole
// width. The same content in the F12 drawer and the F6 sheet.
function ShareServer({ server = SHARED_SERVER, copied = false }) {
  const text = server.config ?? server.link;
  const actions = (
    <>
      <IconBtn icon="copy" copied={copied} />
      <IconBtn icon="share" />
    </>
  );
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-lg)', minWidth: 0 }}>
      <QrCode />
      <SettingsGroup style={{ alignSelf: 'stretch' }}>
        <ServerNameRow name={server.name} protocol={server.protocol} />
        <SettingsGroupValueRow label={server.config ? 'Config' : 'Link'} actions={actions}>
          <span style={{ ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP }}>{breakAtTokens(text)}</span>
        </SettingsGroupValueRow>
      </SettingsGroup>
    </div>
  );
}

XP.specs.K29 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`Share · drawer body ${DRAWER_BODY}`}>
        <Stage platform="desktop" width={DRAWER_BODY + 32} padding={16} style={SURFACE_STAGE}><ShareServer /></Stage>
      </Specimen>
      <Specimen caption={`Share · sheet body ${SHEET_BODY} · the link copied`}>
        <Stage width={SHEET_BODY + 32} padding={16} style={SURFACE_STAGE}><ShareServer copied /></Stage>
      </Specimen>
      <Specimen caption={`Share · sheet body ${SHEET_BODY} · an AmneziaWG server from a config — the «Config» row`}>
        <Stage width={SHEET_BODY + 32} padding={16} style={SURFACE_STAGE}><ShareServer server={SHARED_CONFIG_SERVER} /></Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K29-share-server.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ServerNameRow,
  QR_SIDE,
  QrCode,
  ShareServer,
});
