// Area: shared | F8 · Notifications: the app toast, its timer and stack, the inbox card of the notification centre and the push toast — replicas
// of the UI-kit's F8.

// ── F8 toast ──

// UI-kit F8 — the app toast: surface, a 1 px ring with an 8 left edge in the kind's colour, radius 8, a
// 2 px timer in divider along the bottom; the title in label, the × a dense ghost icon-btn 24 with a 12
// glyph in muted-fg — the action is what the toast offers, the × only dismisses it, so it stays the
// smaller. tone: info | success | warning | error, and no other kind: info is news that asks nothing. On every platform the title wraps in full,
// up to TOAST_LINES lines, the last of them ending in «…» past that; it is never cut on one line.
// `width` is the phone's column (358) and draws the phone's toast: padding 12 8 12 12, the × on the first
// line, and the action under the text, 8 below it, an F1 secondary compact at the left; at least 48
// (--control + 8), so a one-line toast with no action stays 48. It hides after 3s, or 5s when it has an
// action, whatever its lines.
// Left out, it is the desktop's toast: it hugs its text from 328 up to TOAST_MAX_WIDTH.desktop (512), and
// past that the text wraps. One line is 40; padding 0 8 0 12, the title 8 clear of the ring above and below,
// so each further line adds 20 (58, 78); the action and the × stay at the right, on the text block's centre
// line, and do not add to the height. It hides after 3s with no action or 5s with
// one, plus 2s for every line after the first.
// The time counts only while the window is in front: raised while it is behind another window, minimised or in the
// tray, a toast waits with its timer still until the person comes back (q175).
// On the desktop no toast lies on the window's header: it stands 16 under it (DESKTOP_TOAST_BOX), where it may cover a
// screen's own head, its tabs included. A click on the toast is the toast's, and a click beside its card is not: what
// it covers comes back with its × or its 3s (the person, 2026-12-14, B-0717).
// `remote` is the toast on a TV (K35): the desktop's toast up to TOAST_MAX_WIDTH.tv (420, the main column),
// with no ×, since nothing on a remote reaches it, and padding 0 12, so the ring (flush and 2 wide on the TV)
// keeps air inside the toast's edge. One with an action holds the D-pad on it (the F1 ring) and has no timer:
// it stays until OK presses the action or Back dismisses it. One with no action runs the desktop's timer,
// 3s plus 2s a further line, and leaves by itself.
const TOAST_TONE = { info: 'var(--accent-blue-fg)', success: 'var(--accent-green-fg)', warning: 'var(--warning-mark)', error: 'var(--danger-fg)' };
const TOAST_HEIGHT = 'calc(var(--control) + 8px)';
const TOAST_MIN_WIDTH = 328;
// The desktop's cap keeps a line near 64 characters and K16's toast on one line in Russian; the TV's toast stands in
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

function Toast({ title, action, tone = 'warning', progress = 60, width, remote = false, style }) {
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
  return (
    <div role="status" style={{ ...box, width: 'max-content', minWidth: TOAST_MIN_WIDTH, maxWidth: `min(100%, ${remote ? TOAST_MAX_WIDTH.tv : TOAST_MAX_WIDTH.desktop}px)`, minHeight: TOAST_HEIGHT, padding: remote ? '0 12px' : '0 8px 0 12px', display: 'flex', alignItems: 'center', gap: 8, ...style }}>
      <div style={{ flex: 1, minWidth: 0, padding: '8px 0' }}>
        <span style={{ ...T.label, color: 'var(--fg)', overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: TOAST_LINES, overflow: 'hidden' }}>{title}</span>
      </div>
      {action && <BtnSecondary label={action} size="compact" state={remote ? 'focus' : 'calm'} style={{ flexShrink: 0 }} />}
      {!remote && <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)', flexShrink: 0 }} />}
      {!(remote && action) && <ToastTimer progress={progress} />}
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
// A provider's simple markdown (approved 2026-12-04 B-0651, K48) is a list of parts { text, bold, italic, href }: bold is
// weight 500 in fg, a step over the body's strong-muted, so the provider's emphasis reads in a 400/500 family;
// italic is Fira Sans Italic, the face itself and not a slant the renderer makes up; `href` an https or http
// address, which makes the part a link in the look above. A link's `state`: pressed (a long press on a touch
// screen: a surface3 plate, radius 4, on every line the link takes), hover (the pointer: the underline 2 thick)
// or focus (a key or the D-pad: F1's focus ring, radius 4, around every line of it — flush on the TV, as its
// rings are). `peek` marks the
// link the card's address bubble stands over (LinkPeek).
const INBOX_LINK = { color: 'var(--accent-blue-fg)', textDecoration: 'underline', textDecorationThickness: 1, textUnderlineOffset: 3 };
const LINK_RUN = { borderRadius: 4, WebkitBoxDecorationBreak: 'clone', boxDecorationBreak: 'clone' };
const LINK_STATE = {
  pressed: { ...LINK_RUN, background: 'var(--surface3)', boxShadow: '0 0 0 2px var(--surface3)' },
  hover: { textDecorationThickness: 2 },
  focus: { ...LINK_RUN, ...FOCUS_OUTLINE },
};

function InboxPart({ part }) {
  if (typeof part === 'string') return part;
  if (part.link !== undefined) return part.live ? <span style={INBOX_LINK}>{part.link}</span> : part.link;
  const style = {};
  if (part.bold) Object.assign(style, { fontWeight: 500, color: 'var(--fg)' });
  if (part.italic) style.fontStyle = 'italic';
  if (part.href) Object.assign(style, INBOX_LINK, part.state ? LINK_STATE[part.state] : null);
  return (
    <span data-peek-anchor={part.peek ? '' : undefined} style={style}>
      {part.text}
    </span>
  );
}

function InboxText({ body, style }) {
  const parts = Array.isArray(body) ? body : [body];
  return (
    <span style={{ ...T.body, color: 'var(--strong-muted)', overflowWrap: 'break-word', minWidth: 0, ...style }}>
      {parts.map((part, i) => (
        <InboxPart key={i} part={part} />
      ))}
    </span>
  );
}

// A link's full address before it is opened (approved 2026-12-04 B-0651, K48): a long press on a touch screen, the pointer's rest
// on the desktop, the D-pad's focus on the TV. The box the warning's scope is (AddressScope) — bg, a 1 px border ring,
// radius 12, no shadow —, so it stands off the card's surface or surface2 under it and is the box the address will be
// in again before it opens; padding 8 12, gap 4: the host on a line of its own in row-title fg, then the whole address in code-s strong-muted,
// both wrapping at their tokens' edges and never cut, so a long host cannot hide where it really goes. It spans the
// card's text column: on a touch screen 8 over the link's first line, clear of the finger (under its last line where the
// top is too near), on the desktop and the TV 8 under its last line, as a tooltip stands (`below`).
// `mark` stands after the host: K8's unencrypted mark for an http address.
const PEEK_GAP = 8;

function LinkPeek({ host, address, mark, style }) {
  return (
    <div
      role="tooltip"
      style={{
        boxSizing: 'border-box',
        padding: '8px 12px',
        borderRadius: 12,
        background: 'var(--bg)',
        boxShadow: ring('var(--border)'),
        display: 'flex',
        flexDirection: 'column',
        gap: 4,
        minWidth: 0,
        ...style,
      }}
    >
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap', minWidth: 0 }}>
        <span style={{ ...T.rowTitle, color: 'var(--fg)', overflowWrap: 'anywhere', minWidth: 0 }}>{breakAtTokens(host)}</span>
        {mark}
      </span>
      <span style={{ ...T.codeS, color: 'var(--strong-muted)', overflowWrap: 'anywhere', minWidth: 0 }}>{breakAtTokens(address)}</span>
    </div>
  );
}

// The bubble placed over the card's link marked `peek`: measured once the text is laid out, the TV's zoom divided out.
function PeekLayer({ peek, inset }) {
  const mark = React.useRef(null);
  const [top, setTop] = React.useState(null);
  React.useLayoutEffect(() => {
    const card = mark.current && mark.current.parentElement;
    if (!card) return undefined;
    const apply = () => {
      const anchor = card.querySelector('[data-peek-anchor]');
      const bubble = mark.current.firstChild;
      if (!anchor || !bubble) return;
      const box = card.getBoundingClientRect();
      const scale = box.height / card.offsetHeight || 1;
      const lines = anchor.getClientRects();
      const line = peek.below ? lines[lines.length - 1] : lines[0];
      const lineTop = (line.top - box.top) / scale;
      const lineBottom = (line.bottom - box.top) / scale;
      setTop(peek.below ? lineBottom + PEEK_GAP : lineTop - PEEK_GAP - bubble.offsetHeight);
    };
    apply();
    if (document.fonts) document.fonts.ready.then(apply);
    return undefined;
  }, [peek.host, peek.address, peek.below]);
  return (
    <div ref={mark} style={{ position: 'absolute', left: inset, right: inset, top: top ?? 0, zIndex: 5, visibility: top == null ? 'hidden' : 'visible' }}>
      <LinkPeek host={peek.host} address={peek.address} mark={peek.mark} />
    </div>
  );
}

// F8's inbox card. An unread card's dot, 8 in a 12 ring of accent-pink at 50 %, pulses twice when its
// container opens (F11: the ring scales 1 → 1.6 and fades .5 → .15 over 0.9s), then stands.
// `icon` marks a notice the app writes itself (approved 2026-12-04, B-0651): a 16 glyph before the title, 8 from it, in
// `iconColor`, the tone of the fact it states; a provider's announcement never carries one, so its text can never
// pass for the app's. `remote` is the card on a TV (K46): no ×, which nothing on a remote reaches, and `focus` the
// D-pad's ring flush on its edge. `tone` warning is a notice that asks to be acted on before anything else — an update
// that fixes a security issue (K46): the content warning's accent-bg-yellow and a warning-mark ring, read or not, until
// it is acted on; its action stays the F1 secondary compact every other item's is, since the fill already marks it.
// `detail` is a line the app adds under the body, in body-s
// muted-fg: a refusal's status code and the answer's text (K46).
// `peek` is the address bubble over the link of `body` marked `peek` (K48): { host, address, mark, below }.
function InboxCard({ title, body, detail, time, action, unread = false, tone, icon, iconColor = 'var(--muted-fg)', remote = false, focus = false, peek, width = '100%', style }) {
  const warning = tone === 'warning';
  return (
    <div
      style={{
        position: peek ? 'relative' : undefined,
        width,
        boxSizing: 'border-box',
        borderRadius: 12,
        padding: 12,
        display: 'flex',
        flexDirection: 'column',
        gap: 8,
        background: warning ? 'var(--accent-bg-yellow)' : unread ? 'var(--surface2)' : 'var(--surface)',
        boxShadow: ring(warning ? 'var(--warning-mark)' : unread ? 'var(--border)' : 'var(--surface3)'),
        color: 'var(--fg)',
        flexShrink: 0,
        ...(focus ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, boxShadow: `inset 0 -1px 0 0 ${warning ? 'var(--border)' : 'var(--surface3)'}` }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0, minHeight: remote ? 24 : undefined }}>
          {icon && <Icon name={icon} size={16} color={iconColor} />}
          <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
          <span aria-hidden="true" style={{ position: 'relative', width: 16, height: 16, flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            {unread && <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 999, background: 'var(--accent-pink)', opacity: 0.5, animation: 'nt-pulse 0.9s ease-in-out 2' }} />}
            {unread && <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)' }} />}
          </span>
          {!remote && <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)' }} />}
        </div>
        {body && <InboxText body={body} />}
        {detail && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>{detail}</span>}
      </div>
      <div style={{ minHeight: 'var(--control-compact)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8 }}>
        <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{time}</span>
        {action && <BtnSecondary label={action} size="compact" style={{ flexShrink: 0 }} />}
      </div>
      {peek && <PeekLayer peek={peek} inset={12} />}
    </div>
  );
}

// ── F8 push toast ──

// UI-kit F8 — the push toast, as the app raises it for a notice that arrives while the app is on screen (K46,
// approved 2026-12-04, B-0651): in place of a system notification. surface, a 1 px ring with an 8 left edge in the colour of what it says (`tone`, the app
// toast's kinds): info for a provider's announcement, a new version and several notices at once, warning for a security fix,
// error for a refused update; radius 8,
// the toasts' shadow, padding 12, gap 8; the head — the kind's 16 glyph where the notice is the app's own, the title in
// label 14/20 on one line with an ellipsis, the × as the app toast's; the body in body-s strong-muted, at most two
// lines, «…» past them, links as plain text; the action under it at the left, an F1 secondary compact; the timer along the bottom. `width` is the phone's column (358); left out it is the desktop's,
// hugging its text from 328 up to PUSH_TOAST_MAX. `remote` is the TV's: no × and no action — a remote does not reach
// it and it does not take the D-pad from what the user is doing — and the timer runs.
const PUSH_TOAST_MAX = 400;
const PUSH_TOAST_LINES = 2;

function PushToast({ title, body, action, tone = 'info', icon, iconColor = 'var(--muted-fg)', progress = 60, width, remote = false, style }) {
  return (
    <div
      role="status"
      style={{
        position: 'relative',
        boxSizing: 'border-box',
        width: width || 'max-content',
        minWidth: width ? undefined : TOAST_MIN_WIDTH,
        maxWidth: width ? '100%' : `min(100%, ${PUSH_TOAST_MAX}px)`,
        background: 'var(--surface)',
        border: `1px solid ${TOAST_TONE[tone]}`,
        borderLeftWidth: 8,
        borderRadius: 8,
        padding: remote ? '12px 12px 14px' : '12px 8px 14px 12px',
        display: 'flex',
        flexDirection: 'column',
        gap: 8,
        overflow: 'hidden',
        boxShadow: '0 8px 20px var(--overlay-inv)',
        ...style,
      }}
    >
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        {icon && <Icon name={icon} size={16} color={iconColor} />}
        <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
        {!remote && <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)', margin: '-2px 0' }} />}
      </div>
      {body && (
        <span style={{ ...T.bodyS, color: 'var(--strong-muted)', overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: PUSH_TOAST_LINES, overflow: 'hidden' }}>{body}</span>
      )}
      {action && !remote && <BtnSecondary label={action} size="compact" style={{ alignSelf: 'flex-start', flexShrink: 0 }} />}
      <ToastTimer progress={progress} />
    </div>
  );
}

Object.assign(window, {
  Toast,
  ToastStack,
  PushToast,
  InboxText,
  LinkPeek,
  TOAST_LINES,
  TOAST_MAX_WIDTH,
  InboxCard,
});
