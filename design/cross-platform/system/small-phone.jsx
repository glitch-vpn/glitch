// Area: shared | A small phone at a large text size (#909): the stage of 320 × 480 with Android's bars and its keyboard,
// and the text of any phone frame grown as the system's text size grows it.

// Text grows by `size` in every line of the frame it holds; icons, paddings and radii do not. A box whose grown text no
// longer fits its height grows with it, as the app's rows and buttons do, and a container's title takes the lines it needs (F6). The bottom bar keeps its text, as in the app.
const TEXT_KEEPS_SIZE = '[data-text-keeps-size], glitch-icon, glitch-art';

function growText(root, size) {
  const elements = [...root.querySelectorAll('*')].filter((el) => el.style && !el.closest(TEXT_KEEPS_SIZE));
  for (const el of elements) {
    if (el.style.fontSize && !el.dataset.textGrown) {
      el.style.fontSize = `${parseFloat(el.style.fontSize) * size}px`;
      el.style.lineHeight = `${parseFloat(el.style.lineHeight) * size}px`;
      el.style.letterSpacing = `${(parseFloat(el.style.letterSpacing) || 0) * size}px`;
      if (el.style.webkitLineClamp) el.style.webkitLineClamp = 'none';
      el.dataset.textGrown = size;
    }
  }
  for (const el of elements.reverse()) {
    if (el.style.height && !el.style.height.endsWith('%') && el.style.overflowY !== 'auto' && el.scrollHeight > el.clientHeight + 1) {
      el.style.minHeight = el.style.height;
      el.style.height = 'auto';
    }
  }
  // A square that takes its height from the row: a flex row stretches the height alone.
  for (const el of elements) if (el.style.aspectRatio) el.style.width = `${el.offsetHeight}px`;
}

function LargeText({ size, children }) {
  const root = React.useRef(null);
  React.useLayoutEffect(() => {
    const apply = () => root.current && growText(root.current, size);
    apply();
    if (document.fonts) document.fonts.ready.then(apply);
  });
  return <div ref={root} style={{ position: 'absolute', inset: 0 }}>{children}</div>;
}

// Android's bars on a small phone, 24 above and 48 below with its three buttons, and a keyboard of about 216 that takes
// the lower one's place: the system's own surfaces, not the app's.
const SMALL_PHONE = { status: 24, buttons: 48, gesture: 24, keyboard: 216 };
// A sheet's cap on it: 80 % of the screen's 480.
const SMALL_PHONE_SHEET_MAX = 384;

function AndroidButtons() {
  return (
    <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: SMALL_PHONE.buttons, background: 'var(--bg)', display: 'flex', alignItems: 'center', justifyContent: 'space-around', padding: '0 32px', color: 'var(--divider)' }}>
      <span style={{ width: 12, height: 12, borderRight: '2px solid', borderLeft: '2px solid', boxSizing: 'border-box' }} />
      <span style={{ width: 14, height: 14, borderRadius: 4, border: '2px solid', boxSizing: 'border-box' }} />
      <span style={{ width: 10, height: 10, borderLeft: '2px solid', borderBottom: '2px solid', transform: 'rotate(45deg)', boxSizing: 'border-box' }} />
    </div>
  );
}

function PhoneKeyboard() {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: SMALL_PHONE.keyboard, background: 'var(--surface2)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', ...SPEC_CAPTION }}>
      Android system keyboard, about 216 dp
    </div>
  );
}

// `children` is a phone frame that draws the pages' status bar of 44: it stands 20 higher, so its app starts under
// Android's 24, which covers the rest. `plate`: the fill under the status bar, the frame's own.
function SmallPhone({ textSize = 2, keyboard = false, plate = 'var(--surface)', children }) {
  return (
    <div style={FILL}>
      <div style={{ position: 'absolute', left: 0, right: 0, top: SMALL_PHONE.status - 44, bottom: keyboard ? SMALL_PHONE.keyboard : SMALL_PHONE.buttons }}>
        <LargeText size={textSize}>{children}</LargeText>
      </div>
      <div style={{ position: 'absolute', left: 0, right: 0, top: 0 }}>
        <TabletStatusBar plate={plate} />
      </div>
      {keyboard ? <PhoneKeyboard /> : <AndroidButtons />}
    </div>
  );
}

// Android's bars on a phone of any size with gesture navigation: 24 above, and the gesture handle's 24 below.
function AndroidPhone({ textSize = 1, keyboard = false, children }) {
  return (
    <div style={FILL}>
      <div style={{ position: 'absolute', left: 0, right: 0, top: SMALL_PHONE.status - 44, bottom: keyboard ? SMALL_PHONE.keyboard : SMALL_PHONE.gesture }}>
        <LargeText size={textSize}>{children}</LargeText>
      </div>
      <div style={{ position: 'absolute', left: 0, right: 0, top: 0 }}>
        <TabletStatusBar plate="var(--surface)" />
      </div>
      {keyboard ? <PhoneKeyboard /> : (
        <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: SMALL_PHONE.gesture, background: 'var(--bg)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <span style={{ width: 108, height: 4, borderRadius: 999, background: 'var(--divider)' }} />
        </div>
      )}
    </div>
  );
}

Object.assign(window, { LargeText, SmallPhone, AndroidPhone, SMALL_PHONE_SHEET_MAX });
