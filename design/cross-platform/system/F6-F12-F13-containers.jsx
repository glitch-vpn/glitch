// Area: shared | F6, F12, F13 · The containers: the sheet, the right drawer and the dialog, with the heading and the fade they share —
// replicas of the UI-kit's F6, F12 and F13.

// ── Containers: F6 sheet, F12 drawer, F13 dialog ──

// The heading of every container, in the title role: it wraps and never runs past two lines, so a
// header grows from one line to two and localized titles are chosen to fit the budget.
const CONTAINER_TITLE = { ...T.title, color: 'var(--fg)', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden' };
const TITLE_IN_ROW = { ...CONTAINER_TITLE, flex: 1, minWidth: 0 };

// Tracks whether a scrolling body still hides content below its fold. The content sits in its own
// box so that growth past the max height, which no longer resizes the scroller, is still seen.
function useMoreBelow() {
  const scroller = React.useRef(null);
  const content = React.useRef(null);
  const [moreBelow, setMoreBelow] = React.useState(false);
  const measure = React.useCallback(() => {
    const el = scroller.current;
    if (el) setMoreBelow(el.scrollHeight - el.scrollTop - el.clientHeight > 1);
  }, []);
  React.useLayoutEffect(() => {
    measure();
    if (typeof ResizeObserver === 'undefined') return undefined;
    const observer = new ResizeObserver(measure);
    [scroller.current, content.current].forEach((el) => el && observer.observe(el));
    return () => observer.disconnect();
  }, [measure]);
  return { scroller, content, moreBelow, measure };
}

// ── F6 ──

// UI-kit F6 — sheet. The scrim (flat overlay) covers the box it is placed in; the panel, at most
// 500 wide, hugs its content up to `maxHeight` and then scrolls its body under a 36 px surface fade.
// The handle sits 8 from the top, so the panel pads 8 there and 16 elsewhere.
// close: the × — on a desktop or in a browser always, on a phone never (swipe, back or the scrim).
// back: a step into replaced content (a provider's servers) puts the ← icon-btn before the title, in
// the icon's place, as the F12 drawer does.
// footer: actions pinned under a scrolling body; a stepper keeps its own inside the body.
// actions: the content's own F1 ghost icon-btns in the header row, between the title and the close.
// What the panel takes around its body, so a body that must fit the cap can be held to it: padding 8,
// the handle 4, gap 12, the header 32, gap 12, padding 16.
// short: the body under a pinned header would keep less than 144 — a small phone with the keyboard up —, so the header
// scrolls away with the body and the handle alone stays, with no fade, which would dim the row in hand; `scrolled` shows it gone, the body's first line under the handle.
const SHEET_CHROME = 8 + 4 + 12 + 32 + 12 + 16;
// What a footer of one row of F1 buttons adds to it: the panel's gap 12 and the button's --control.
const SHEET_FOOTER = 'calc(12px + var(--control))';

function Sheet({ title, icon, iconColor = 'var(--fg)', back = false, close = true, maxHeight = '80%', short = false, scrolled = false, footer, actions, children }) {
  const { scroller, content, moreBelow, measure } = useMoreBelow();
  const header = React.useRef(null);
  React.useLayoutEffect(() => {
    if (!scrolled) return undefined;
    const apply = () => {
      scroller.current.scrollTop = header.current.offsetHeight + 12;
      measure();
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  });
  const heading = (
    <div ref={header} style={{ minHeight: 32, display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
      {back && <IconBtn icon="arrow_back" />}
      {icon && !back && (
        <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name={icon} size={16} color={iconColor} />
        </div>
      )}
      <span style={TITLE_IN_ROW}>{title}</span>
      {actions}
      {close && <IconBtn icon="close" />}
    </div>
  );
  return (
    <div
      style={{
        position: 'absolute',
        inset: 0,
        zIndex: 20,
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'flex-end',
        alignItems: 'center',
        background: 'var(--overlay)',
        overflow: 'hidden',
      }}
    >
      <div
        style={{
          width: '100%',
          maxWidth: 500,
          maxHeight,
          boxSizing: 'border-box',
          padding: '8px 16px 16px',
          borderRadius: '24px 24px 0 0',
          background: 'var(--surface)',
          boxShadow: `${ring('var(--border)')}, inset 0 1px 0 0 var(--divider)`,
          display: 'flex',
          flexDirection: 'column',
          gap: 12,
          color: 'var(--fg)',
        }}
      >
        <div style={{ alignSelf: 'center', width: 48, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: 0.8, flexShrink: 0 }} />
        {!short && heading}
        {/* The scroller clips to its box, so it is 4 larger each side (the focus ring's 2px and its offset 2) and inset by the same: a focused field's ring is not cut and nothing moves. */}
        <div style={{ position: 'relative', flex: '0 1 auto', minHeight: 0, display: 'flex', flexDirection: 'column' }}>
          <div ref={scroller} onScroll={measure} style={{ flex: '0 1 auto', minHeight: 0, margin: '-4px', padding: '4px', overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'thin' }}>
            <div ref={content} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              {short && heading}
              {children}
            </div>
          </div>
          {moreBelow && !short && (
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 36, background: 'linear-gradient(to top, var(--surface), transparent)', pointerEvents: 'none' }} />
          )}
        </div>
        {footer && <div style={{ display: 'flex', gap: 12, flexShrink: 0 }}>{footer}</div>}
      </div>
    </div>
  );
}

// ── F12 ──

const DRAWER_WIDTH = 536;
// Its left line, and the ones the desktop's shell asks for along the edges they share.
const DRAWER_LINE = 'inset 1px var(--drawer-top-line, 0px) 0 0 var(--border), inset 0 calc(-1 * var(--drawer-foot-line, 0px)) 0 0 var(--border)';

// The body's scrollbar is thin and shows only under the pointer.
function DrawerBody({ children }) {
  const [hovered, setHovered] = React.useState(false);
  return (
    <div
      onMouseEnter={() => setHovered(true)}
      onMouseLeave={() => setHovered(false)}
      style={{
        flex: '1 1 0',
        minHeight: 0,
        width: '100%',
        display: 'flex',
        flexDirection: 'column',
        overflowX: 'hidden',
        overflowY: 'auto',
        scrollbarWidth: 'thin',
        scrollbarColor: hovered ? 'var(--surface3) transparent' : 'transparent transparent',
      }}
    >
      {children}
    </div>
  );
}

// UI-kit F12 — drawer for both desktop modes and K30 notifications on the phone. It fills the box it is placed in
// (the window body right of the rail, its full height): the flat overlay scrim takes what
// the 536 panel leaves — 152 in the 744 window (SIMPLE_WINDOW), the servers table's side in the 1180 one. The panel
// is 504 of body + 2 × 16 padding; its 1 px left border is an inset ring that takes no width, and
// the desktop's shell, whose surface is the drawer's own, has it go on along the edges they share (DesktopBody): header 48 (← when `back`, the title in
// up to two lines, ×, both ghost icon-btns), a body that fills the rest and scrolls, and an optional footer. It is the
// desktop scope of the page's tokens; K30 constrains its width to the phone viewport. `touch` keeps the scope it
// stands in — on a tablet in landscape (K36) the drawer takes the place of every F6 sheet, at the phone's sizes:
// controls 40, icon-btns 32 with their 48 hit areas, rows 48.
function RightDrawer({ title = 'Add configuration', back = false, footer, actions, touch = false, children }) {
  return (
    <div data-platform={touch ? undefined : 'desktop'} style={{ position: 'absolute', inset: 0, zIndex: 20, display: 'flex', alignItems: 'stretch', overflow: 'hidden' }}>
      <div style={{ flex: '1 0 0', minWidth: 0, background: 'var(--overlay)' }} />
      <div
        style={{
          width: DRAWER_WIDTH,
          maxWidth: '100%',
          flexShrink: 0,
          height: '100%',
          boxSizing: 'border-box',
          padding: 'var(--spacing-sm) var(--spacing-md)',
          display: 'flex',
          flexDirection: 'column',
          background: 'var(--surface)',
          boxShadow: DRAWER_LINE,
          color: 'var(--fg)',
        }}
      >
        <div style={{ minHeight: 48, flexShrink: 0, display: 'flex', alignItems: 'center', gap: 8 }}>
          {back && <IconBtn icon="arrow_back" />}
          <span style={TITLE_IN_ROW}>{title}</span>
          {actions}
          <IconBtn icon="close" />
        </div>
        <DrawerBody>{children}</DrawerBody>
        {footer && <div style={{ flexShrink: 0, paddingTop: 12, display: 'flex', gap: 12 }}>{footer}</div>}
      </div>
    </div>
  );
}

// ── F13 ──

const DIALOG_BODY = { ...T.body, color: 'var(--muted-fg)' };
const SCOPE_NAME = { ...T.body, color: 'var(--fg)' };
const SCOPE_DETAIL = { ...T.bodyS, color: 'var(--muted-fg)' };

// The affected object as a two-line card: the name in one line, the detail under it in at most two;
// the icon sits on the first line. A string is the name alone.
function DialogScope({ scope }) {
  const { icon, name, detail } = typeof scope === 'string' ? { name: scope } : scope;
  return (
    <div
      style={{
        boxSizing: 'border-box',
        padding: 12,
        borderRadius: 12,
        background: 'var(--bg)',
        boxShadow: ring('var(--border)'),
        display: 'flex',
        alignItems: 'flex-start',
        gap: 8,
        minWidth: 0,
        flexShrink: 0,
      }}
    >
      {icon && <Icon name={icon} size={16} color="var(--muted-fg)" style={{ marginTop: 2 }} />}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
        <span style={{ ...SCOPE_NAME, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{name}</span>
        {detail && (
          <span style={{ ...SCOPE_DETAIL, display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden' }}>{detail}</span>
        )}
      </div>
    </div>
  );
}

// The scope of a link about to open (approved 2026-12-04 B-0651, K48): DialogScope's box with the host on a line of its
// own in row-title fg — wrapping at its dots and never cut, so `glitch-vpn.github.io.example-login.net` shows where it
// ends —, then the whole address in code-s strong-muted, on every shell alike: it wraps at its tokens' edges, one line if
// it fits, two if two, past that 2.5 lines tall — the half line says there is more — scrolling down inside, with F2's
// thumb, 4 wide in divider. `scroll` is how far it is scrolled, 0 to 1, or `scrollLines` by whole lines, as the D-pad's
// ↑ ↓ move it on the TV; `focus` the D-pad's ring on the box; `mark` stands after the host: K8's unencrypted mark for an http address.
const ADDRESS_LINE = 16;
const ADDRESS_LINES_MAX = 2.5;
const ADDRESS_THUMB = 4;

function useScrollRange() {
  const box = React.useRef(null);
  const [range, setRange] = React.useState({ hidden: 0, visible: 1, whole: 1 });
  React.useLayoutEffect(() => {
    const apply = () => {
      const el = box.current;
      if (!el) return;
      setRange({ hidden: Math.max(0, el.scrollHeight - el.clientHeight), visible: el.clientHeight, whole: el.scrollHeight });
    };
    apply();
    if (document.fonts) document.fonts.ready.then(apply);
  }, []);
  return [box, range];
}

function AddressWrap({ address, scroll, scrollLines }) {
  const [box, range] = useScrollRange();
  const max = ADDRESS_LINE * ADDRESS_LINES_MAX;
  const scrolls = range.hidden > 0;
  const thumb = scrolls ? Math.max(12, (range.visible / range.whole) * range.visible) : 0;
  const offset = scrollLines == null ? range.hidden * scroll : Math.min(range.hidden, scrollLines * ADDRESS_LINE);
  const travel = scrolls ? offset / range.hidden : 0;
  return (
    <div style={{ position: 'relative', minWidth: 0 }}>
      <div ref={box} style={{ ...T.codeS, color: 'var(--strong-muted)', overflowWrap: 'anywhere', maxHeight: max, overflow: 'hidden', paddingRight: scrolls ? ADDRESS_THUMB + 8 : 0 }}>
        <div style={{ transform: `translateY(-${offset}px)` }}>{breakAtTokens(address)}</div>
      </div>
      {scrolls && <span aria-hidden="true" style={{ position: 'absolute', right: 0, top: (range.visible - thumb) * travel, width: ADDRESS_THUMB, height: thumb, borderRadius: 999, background: 'var(--divider)' }} />}
    </div>
  );
}

function AddressScope({ host, address, mark, scroll = 0, scrollLines, focus = false, fill = 'var(--bg)', style }) {
  return (
    <div
      style={{
        boxSizing: 'border-box',
        padding: 12,
        borderRadius: 12,
        background: fill,
        boxShadow: ring('var(--border)'),
        display: 'flex',
        flexDirection: 'column',
        gap: 4,
        minWidth: 0,
        flexShrink: 0,
        ...(focus ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexWrap: 'wrap', minWidth: 0 }}>
        <span style={{ ...T.rowTitle, color: 'var(--fg)', overflowWrap: 'anywhere', minWidth: 0 }}>{breakAtTokens(host)}</span>
        {mark}
      </span>
      <AddressWrap address={address} scroll={scroll} scrollLines={scrollLines} />
    </div>
  );
}

// UI-kit F13 — dialog. The scrim (flat overlay) covers the box it is placed in and a tap on it does
// nothing; the card has the ring and no shadow, is 400 wide on desktop and the column minus 16 a
// side elsewhere, and its height is its content's. On desktop the box is the window under its top
// bar: the bar stays outside the scrim with its app buttons disabled (WinHeader `blocked`), and the
// dialog opens the desktop scope of the page's tokens.
// tone destructive: the icon sits on accent-bg-pink in accent-pink and the verb is the danger button;
// neutral, a confirmation of a step that destroys nothing but has a consequence to accept first (the
// disguise closes the app): the icon in fg on surface2, with no hue, and the verb the primary button.
// warning, the app's news that should not wait (the security update, K47): the icon in warning-mark on accent-bg-yellow.
// scope: the affected object, as { icon, name, detail } or a name alone.
const DIALOG_TONE = {
  destructive: { plate: 'var(--accent-bg-pink)', ink: 'var(--accent-pink)', Verb: BtnDanger },
  neutral: { plate: 'var(--surface2)', ink: 'var(--fg)', Verb: BtnPrimary },
  warning: { plate: 'var(--accent-bg-yellow)', ink: 'var(--warning-mark)', Verb: BtnSecondary },
};

// `focus` names the button a D-pad holds: 'cancel' or 'verb' (the TV's Back from Home, K32). `tablet`: the card 358, as on the
// phone, centred on the tablet's screen in both orientations.
// `news`: the app's news with a way out of the app (K47, a newer version) — the title says what came, not a question;
// `children` carry it under the body; the verb is F1 secondary, no heavier than the way out (B-0654). `verbState`
// 'disabled' holds the verb while what it started runs in the content (K47's download, approved 2026-12-04, B-0149).
// `address`: the scope of a link about to open, AddressScope's props (K48), in the place of `scope`; its verb opens the
// browser, a way out of the app as the news's is, and is F1 secondary too (approved 2026-12-04 B-0651).
// `head` stands over the icon: the step indicator (K16's StepSegments, the first run's) of a confirmation that takes two
// steps, the second replacing the first in the same card (F13 «steps», approved 2026-12-10 B-0701).
// `stacked`: one of the two labels does not fit its half, so the answers stand one above the other, the verb first, as
// K45's Continue and Not now (F1, «A label that does not fit»). On a short screen what the card says scrolls above them.
function Dialog({ icon, title, body, scope, address, cancel = 'Cancel', verb, verbState = 'calm', tone = 'destructive', news = false, desktop = false, tablet = false, focus = null, head, stacked = false, children }) {
  const look = DIALOG_TONE[tone];
  const Verb = news || address ? BtnSecondary : look.Verb;
  const says = (
    <>
      {head}
      {icon && (
        <div style={{ width: 40, height: 40, borderRadius: 8, background: look.plate, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name={icon} size={24} color={look.ink} />
        </div>
      )}
      <span style={{ ...CONTAINER_TITLE, flexShrink: 0 }}>{title}</span>
      {body && <span style={DIALOG_BODY}>{body}</span>}
      {scope && <DialogScope scope={scope} />}
      {address && <AddressScope {...address} />}
      {children}
    </>
  );
  const cancelAnswer = <BtnSecondary label={cancel} block state={focus === 'cancel' ? 'focus' : 'calm'} />;
  const verbAnswer = <Verb label={verb} block state={focus === 'verb' ? 'focus' : verbState} />;
  return (
    <div
      data-platform={desktop ? 'desktop' : undefined}
      style={{
        position: 'absolute',
        inset: 0,
        zIndex: 30,
        boxSizing: 'border-box',
        padding: desktop ? 0 : '0 16px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        background: 'var(--overlay)',
      }}
    >
      <div
        role="alertdialog"
        style={{
          width: desktop ? 400 : tablet ? 358 : '100%',
          boxSizing: 'border-box',
          padding: 24,
          borderRadius: 16,
          background: 'var(--surface)',
          boxShadow: ring('var(--border)'),
          display: 'flex',
          flexDirection: 'column',
          gap: 16,
          color: 'var(--fg)',
          maxHeight: stacked ? '100%' : undefined,
        }}
      >
        {stacked ? (
          <div style={{ flex: '0 1 auto', minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>{says}</div>
        ) : (
          says
        )}
        {stacked ? (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, flexShrink: 0 }}>
            {verbAnswer}
            {cancelAnswer}
          </div>
        ) : (
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
            {cancelAnswer}
            {verbAnswer}
          </div>
        )}
      </div>
    </div>
  );
}

Object.assign(window, {
  Sheet,
  SHEET_CHROME,
  SHEET_FOOTER,
  RightDrawer,
  DRAWER_LINE,
  Dialog,
  AddressScope,
  useMoreBelow,
});
