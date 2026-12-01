// Area: shared | F8 · Notifications: the app toast, its timer and stack, and the inbox card of the notification centre — replicas
// of the UI-kit's F8.

// ── F8 toast ──

// UI-kit F8 — the app toast: surface, a 1 px ring with an 8 left edge in the kind's colour, radius 8, a
// 2 px timer in divider along the bottom; the title in label, the × a dense ghost icon-btn 24 with a 12
// glyph in muted-fg — the action is what the toast offers, the × only dismisses it, so it stays the
// smaller. It hides after 3s, or 5s when it has an action. tone: success | warning | error, and no other
// kind. `width` is the phone's column (358) and draws the phone's toast: padding 12 8 12 12, the title
// wrapping in full up to TOAST_LINES lines, the last of them ending in «…» past that, the × on the first
// line, and the action under the text, 8 below it, an F1 secondary compact at the left; at least 48
// (--control + 8), so a one-line toast with no action stays 48. Left out, it is the desktop's toast, one
// line 40 tall that hugs its content from 328: padding 0 8 0 12, the title, then the action and the ×.
// `remote` is the toast on a TV (K35): the desktop's line, its action holding the D-pad (the F1 ring), and no ×
// and no timer — it stays until OK presses the action or Back dismisses it, and the remote's Back is its ×. Its
// padding is 0 12, so the ring (flush and 2 wide on the TV) keeps air inside the toast's edge.
// `wrap` is the desktop's and the TV's toast as B-0608 proposes it: it hugs its text from 328 up to TOAST_MAX_WIDTH
// (512 on the desktop, 420 on the TV), and past that the text wraps, up to TOAST_LINES lines like the phone's, instead
// of ending in «…» on one line. One
// line stays 40; padding 8 above and below, so each further line adds 20. The action and the × stay at the right, on
// the text block's centre line. A `remote` toast with no action keeps its timer and has no ×: nothing on a remote
// reaches the ×, and it leaves by itself.
const TOAST_TONE = { success: 'var(--accent-green-fg)', warning: 'var(--warning-mark)', error: 'var(--danger-fg)' };
const TOAST_HEIGHT = 'calc(var(--control) + 8px)';
const TOAST_MIN_WIDTH = 328;
// The desktop's cap keeps a line near 60 characters and K16's toast on one line in Russian; the TV's toast stands in
// its main column, 423 wide.
const TOAST_MAX_WIDTH = { desktop: 512, tv: 420 };
// Six lines of label 14/20: 146 with no action, 186 with one — under a quarter of the phone's height.
const TOAST_LINES = 6;

function ToastTimer({ progress }) {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
      <div style={{ height: '100%', width: `${progress}%`, background: 'var(--divider)' }} />
    </div>
  );
}

function Toast({ title, action, tone = 'warning', progress = 60, width, remote = false, wrap = false, style }) {
  const box = { position: 'relative', boxSizing: 'border-box', background: 'var(--surface)', border: `1px solid ${TOAST_TONE[tone]}`, borderLeftWidth: 8, borderRadius: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' };
  if (width) {
    return (
      <div role="status" style={{ ...box, width, maxWidth: '100%', minHeight: TOAST_HEIGHT, padding: '12px 8px 12px 12px', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 8, ...style }}>
        <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, minWidth: 0 }}>
          <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: TOAST_LINES, overflow: 'hidden' }}>{title}</span>
          <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)', margin: '-2px 0' }} />
        </div>
        {action && <BtnSecondary label={action} size="compact" style={{ alignSelf: 'flex-start', flexShrink: 0 }} />}
        <ToastTimer progress={progress} />
      </div>
    );
  }
  if (wrap) {
    return (
      <div role="status" style={{ ...box, width: 'max-content', minWidth: TOAST_MIN_WIDTH, maxWidth: `min(100%, ${remote ? TOAST_MAX_WIDTH.tv : TOAST_MAX_WIDTH.desktop}px)`, minHeight: TOAST_HEIGHT, padding: remote ? '8px 12px' : '8px 8px 8px 12px', display: 'flex', alignItems: 'center', gap: 8, ...style }}>
        <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: TOAST_LINES, overflow: 'hidden' }}>{title}</span>
        {action && <BtnSecondary label={action} size="compact" state={remote ? 'focus' : 'calm'} style={{ flexShrink: 0 }} />}
        {!remote && <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)', flexShrink: 0 }} />}
        {!(remote && action) && <ToastTimer progress={progress} />}
      </div>
    );
  }
  return (
    <div role="status" style={{ ...box, width: 'max-content', minWidth: TOAST_MIN_WIDTH, maxWidth: '100%', height: TOAST_HEIGHT, padding: remote ? '0 12px' : '0 8px 0 12px', display: 'flex', alignItems: 'center', gap: 8, ...style }}>
      <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
      {action && <BtnSecondary label={action} size="compact" state={remote ? 'focus' : 'calm'} style={{ flexShrink: 0 }} />}
      {!remote && <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)' }} />}
      {!remote && <ToastTimer progress={progress} />}
    </div>
  );
}

// The phone's toast stack: the newest in front at its own height, and up to two older ones behind it,
// cut to the front one's height with their content hidden, each peeking 8 more under its bottom edge at
// scale .95 and .9 — so the stack hangs from the front toast whatever its height. `toasts` are the Toast
// props, the newest first.
const TOAST_STACK_DEPTH = 3;
const TOAST_PEEK = 8;

function ToastStack({ toasts, width }) {
  const [front, ...behind] = toasts.slice(0, TOAST_STACK_DEPTH);
  const peek = behind.length * TOAST_PEEK;
  return (
    <div style={{ position: 'relative', width, paddingBottom: peek }}>
      {behind
        .map((t, i) => (
          <div
            key={i}
            aria-hidden="true"
            style={{
              position: 'absolute',
              left: 0,
              right: 0,
              top: 0,
              bottom: peek,
              boxSizing: 'border-box',
              background: 'var(--surface)',
              border: `1px solid ${TOAST_TONE[t.tone || 'warning']}`,
              borderLeftWidth: 8,
              borderRadius: 8,
              boxShadow: '0 8px 20px var(--overlay-inv)',
              transformOrigin: 'bottom center',
              transform: `translateY(${(i + 1) * TOAST_PEEK}px) scale(${1 - (i + 1) * 0.05})`,
            }}
          />
        ))
        .reverse()}
      <Toast {...front} width={width} />
    </div>
  );
}

// UI-kit F8 — the inbox card, as the app's notification centre draws it: radius 12, padding 12, gap 8,
// across its container's column (the phone's sheet 358, the desktop's drawer 504). The head: the title in
// label 14/20 on one line with an ellipsis, then the 16 dot slot and the × — a dense ghost icon-btn 24 with
// a 12 glyph in muted-fg, as the app toast's — 8 apart on one centre line. The body in body 14/20
// strong-muted wraps in full and is never cut or scrolled inside; a surface3 line under it. The footer: the
// time in code-s muted-fg, an action at the right as an F1 secondary compact; the footer keeps the compact
// button's line with or without one. Unread: surface2 and a border ring, the accent-pink 8 dot in its 12
// ring at 50 %; read: surface and a surface3 ring, the dot's slot kept, so the head does not move. `body`
// is a string or a list of parts, each a string or { link, live }: a live link is the body's own size in
// accent-blue, underlined 1 px at offset 3 (the F1 link's look), and opens the browser; a link that is not
// live is the body's plain text.
const INBOX_LINK = { color: 'var(--accent-blue-fg)', textDecoration: 'underline', textDecorationThickness: 1, textUnderlineOffset: 3 };

function InboxText({ body }) {
  const parts = Array.isArray(body) ? body : [body];
  return (
    <span style={{ ...T.body, color: 'var(--strong-muted)', overflowWrap: 'break-word', minWidth: 0 }}>
      {parts.map((part, i) => {
        if (typeof part === 'string') return <React.Fragment key={i}>{part}</React.Fragment>;
        return part.live ? <span key={i} style={INBOX_LINK}>{part.link}</span> : <React.Fragment key={i}>{part.link}</React.Fragment>;
      })}
    </span>
  );
}

// F8's inbox card. An unread card's dot, 8 in a 12 ring of accent-pink at 50 %, pulses twice when its
// container opens (F11: the ring scales 1 → 1.6 and fades .5 → .15 over 0.9s), then stands.
function InboxCard({ title, body, time, action, unread = false, width = '100%', style }) {
  return (
    <div
      style={{
        width,
        boxSizing: 'border-box',
        borderRadius: 12,
        padding: 12,
        display: 'flex',
        flexDirection: 'column',
        gap: 8,
        background: unread ? 'var(--surface2)' : 'var(--surface)',
        boxShadow: ring(unread ? 'var(--border)' : 'var(--surface3)'),
        color: 'var(--fg)',
        flexShrink: 0,
        ...style,
      }}
    >
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, boxShadow: 'inset 0 -1px 0 0 var(--surface3)' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
          <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
          <span aria-hidden="true" style={{ position: 'relative', width: 16, height: 16, flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            {unread && <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 999, background: 'var(--accent-pink)', opacity: 0.5, animation: 'nt-pulse 0.9s ease-in-out 2' }} />}
            {unread && <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)' }} />}
          </span>
          <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)' }} />
        </div>
        {body && <InboxText body={body} />}
      </div>
      <div style={{ minHeight: 'var(--control-compact)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8 }}>
        <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{time}</span>
        {action && <BtnSecondary label={action} size="compact" style={{ flexShrink: 0 }} />}
      </div>
    </div>
  );
}

Object.assign(window, {
  Toast,
  ToastStack,
  TOAST_LINES,
  TOAST_MAX_WIDTH,
  InboxCard,
});
