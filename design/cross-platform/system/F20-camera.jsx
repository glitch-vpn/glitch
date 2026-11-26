// Area: shared | F20 · The QR scanner's camera view and the «Scan QR code» sheet, the phone's only — the replica of the UI-kit's F20.

// ── F20 camera view ──

// UI-kit F20 — the camera view of the QR scanner, the phone's only: a square across the column, radius 12,
// the border ring, the feed under it on bg. scanning: the framing square, 240, a 1px accent-blue ring,
// radius 12, centred. denied: no feed — qr_scan 32 muted-fg and «Camera access is off» body strong-muted
// 12 apart, then 24 under them the F1 secondary «Allow access», laid out as the K3 empty state. It asks
// again; a permission refused for good opens the system's settings from the same button. unavailable: no
// camera, or another app holds it — the same without the button, «Camera is unavailable». children: what a
// read led to, in the camera's place — a link connecting, or one that failed with «Scan again» (K38) — laid out
// as denied; the square keeps its size, so the sheet does not move.
const FRAMING_SQUARE = 240;

function CameraView({ state = 'scanning', width = '100%', style, children }) {
  return (
    <div
      data-ctl="camera"
      style={{
        width,
        aspectRatio: '1 / 1',
        boxSizing: 'border-box',
        borderRadius: 12,
        background: 'var(--bg)',
        boxShadow: ring('var(--border)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        ...style,
      }}
    >
      {children ? (
        children
      ) : state === 'unavailable' ? (
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
          <Icon name="qr_scan" size={32} color="var(--muted-fg)" />
          <span style={{ ...T.body, color: 'var(--strong-muted)' }}>Camera is unavailable</span>
        </div>
      ) : state === 'denied' ? (
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 24 }}>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
            <Icon name="qr_scan" size={32} color="var(--muted-fg)" />
            <span style={{ ...T.body, color: 'var(--strong-muted)' }}>Camera access is off</span>
          </div>
          <BtnSecondary label="Allow access" />
        </div>
      ) : (
        <div style={{ width: FRAMING_SQUARE, maxWidth: '67%', aspectRatio: '1 / 1', borderRadius: 12, boxShadow: ring('var(--accent-blue)') }} />
      )}
    </div>
  );
}

// F20 — the «Scan QR code» sheet, the phone's one scanner: the top bar's QR opens it (AM8), and so do K7's QR
// beside Paste and the «Scan QR code» link of Send to TV and Receive from TV, as a step deeper with ← back to where
// it was opened (AM34). The camera across the column and, 8 under it, one body-s line, centred and always reserved:
// empty while the camera reads, «Not a Glitch code» in danger-fg when it read a code that is none of the app's (the
// camera keeps reading, AM32). No footer and no other action: the scanner stores and sends nothing, it hands what it
// read to the container that takes it.
const SCAN_TITLE = 'Scan QR code';
const SCAN_MESSAGE = { ...T.bodyS, color: 'var(--danger-fg)', textAlign: 'center', minHeight: 16 };

function QrScanner({ camera = 'scanning', message = '', children }) {
  return (
    <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)' }}>
      <CameraView state={camera}>{children}</CameraView>
      <span style={SCAN_MESSAGE}>{message}</span>
    </div>
  );
}

function QrScanSheet({ back = false, ...scanner }) {
  return (
    <Sheet title={SCAN_TITLE} icon={back ? undefined : 'qr_scan'} back={back} close={false}>
      <QrScanner {...scanner} />
    </Sheet>
  );
}

Object.assign(window, {
  CameraView,
  QrScanner,
  QrScanSheet,
  SCAN_TITLE,
});
