// Area: shared | F1 · Buttons: the loader, primary, secondary, danger, the icon buttons and their toggle, the link — replicas of
// the UI-kit's F1 the app's frames use. Structure, sizes and type are the kit's, every colour its token.

const ring = (color) => `inset 0 0 0 1px ${color}`;

// UI-kit F1 — loader: bars 4 wide with gap 4 in a 14-tall box, in Figma's order.
const LOADER_BARS = [
  { height: 5, color: 'var(--accent-yellow)', delay: 0 },
  { height: 14, color: 'var(--accent-pink)', delay: 0.15 },
  { height: 10, color: 'var(--accent-blue)', delay: 0.3 },
  { height: 7, color: 'var(--accent-green)', delay: 0.45 },
];

// bars: 4, or 3 in the square buttons, where four run into the edges; 3 drops the yellow bar and
// the rest keep their heights and delays.
function Loader({ bars = 4 }) {
  return (
    <div style={{ display: 'flex', gap: 4, alignItems: 'flex-end', height: 14, flexShrink: 0 }}>
      {LOADER_BARS.slice(LOADER_BARS.length - bars).map((bar) => (
        <div
          key={bar.color}
          style={{
            width: 4,
            height: bar.height,
            borderRadius: 999,
            background: bar.color,
            transformOrigin: 'bottom',
            animation: `gl-bar 0.9s ease-in-out ${bar.delay}s infinite`,
          }}
        />
      ))}
    </div>
  );
}

// UI-kit F1 — buttons. Chromatic aberration in accent colours: zero-blur shadows, N px.
const aberration = (n) =>
  `${n}px ${n}px 0 0 var(--accent-green), 0 ${-n}px 0 0 var(--accent-blue), ${-n}px 0 0 0 var(--accent-pink)`;

// The keyboard and D-pad ring, in the kit's `focus` token (strong-muted in every theme): neutral, so it stands off
// every accent fill and every visor state alike, and a tone lighter than the text it rings. Its width is --focus-width, 2px on every shell, the TV's too (K32).
// It stands --focus-offset clear of the element, 2px on every shell; the TV's stage sets it to 0, flush (K32).
const FOCUS_OUTLINE = { outline: 'var(--focus-width, 2px) solid var(--focus)', outlineOffset: 'var(--focus-offset, 2px)' };
const MUTED_LABEL = { color: 'var(--muted-fg)' };
const DISABLED = { opacity: 0.4, ...MUTED_LABEL };

const PRIMARY_LOOK = {
  calm: { background: 'var(--bg)', boxShadow: aberration(3) },
  hover: { background: 'var(--surface2)', boxShadow: aberration(5) },
  pressed: { background: 'var(--bg)', boxShadow: aberration(1) },
  focus: { background: 'var(--bg)', boxShadow: aberration(3), ...FOCUS_OUTLINE },
  loading: { background: 'var(--bg)', boxShadow: aberration(1) },
  disabled: { background: 'var(--bg)', boxShadow: aberration(1), ...DISABLED },
};

const SECONDARY_HOVER =
  '1px 0 0 0 var(--accent-pink), -1px 0 0 0 var(--accent-green), 0 1px 0 0 var(--accent-blue), 0 -1px 0 0 var(--accent-yellow)';

const SECONDARY_LOOK = {
  calm: { background: 'transparent', boxShadow: ring('var(--border)') },
  hover: { background: 'var(--surface)', boxShadow: SECONDARY_HOVER },
  pressed: { background: 'var(--surface2)', boxShadow: ring('var(--border)'), ...MUTED_LABEL },
  focus: { background: 'transparent', boxShadow: ring('var(--border)'), ...FOCUS_OUTLINE },
  loading: { background: 'transparent', boxShadow: ring('var(--border)') },
  disabled: { background: 'transparent', boxShadow: ring('var(--border)'), ...DISABLED },
};

// The heights and paddings are the page's per-platform tokens: the phone and the popup 40 (padding 0 16)
// and compact 32 (0 12); the desktop, inside a [data-platform="desktop"] scope, 32 (0 12) and compact 24 (0 8).
const BUTTON_SIZE = {
  regular: { height: 'var(--control)', side: 'var(--control-pad)', label: { ...T.label, whiteSpace: 'nowrap' } },
  compact: { height: 'var(--control-compact)', side: 'var(--control-pad-compact)', label: { ...T.labelS, whiteSpace: 'nowrap' } },
};

// UI-kit F1 — stop: a run the button started is going, and a press stops it (Ping all, proposal #725). The button keeps
// its look and every state of its resting self, since it is pressable, unlike `loading`. In the icon's 16 slot stands
// the gauge: a ring 16 across (stroke 2, its track in border) with the stop square 6 inside, both in the button's text
// colour; its arc is the share of the run done, `run.measured` of `run.total`, from the top. It eases forward 300 ms as
// results land and the arc turns a lap in 2 s, so the waits between the dead servers' waves never look stuck; before
// the first result a short arc of 8 % stands, so the turn shows from the start. `still` (Reduce motion): the arc stands
// from the top, grows in steps and does not turn. A labelled button reads «Stop» and holds the width of the wider of
// its two faces, so nothing beside it moves when the run starts or ends. The name and tooltip carry the count,
// `stopPingName`. The frames draw the run at PING_RUN, about 40 %.
const STOP_LABEL = 'Stop';
const PING_RUN = { measured: 1800, total: 4241 };
const GAUGE_FIRST_ARC = 0.08;
const stopPingName = ({ measured, total }) => `Stop ping, ${measured.toLocaleString('en-US')} of ${total.toLocaleString('en-US')}`;

function PingGauge({ run = PING_RUN, still = false }) {
  const share = Math.max(run.measured / run.total, GAUGE_FIRST_ARC);
  return (
    <svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" style={{ display: 'block', flexShrink: 0 }}>
      <circle cx="8" cy="8" r="7" fill="none" stroke="var(--border)" strokeWidth="2" />
      <g transform="rotate(-90 8 8)">
        <g style={still ? undefined : { transformOrigin: '8px 8px', animation: 'gl-turn 2s linear infinite' }}>
          <circle cx="8" cy="8" r="7" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" pathLength="100" strokeDasharray={`${(share * 100).toFixed(1)} 100`} />
        </g>
      </g>
      <rect x="5" y="5" width="6" height="6" rx="1" fill="currentColor" />
    </svg>
  );
}

// One face of a button, icon and label; two faces share one grid cell where a button holds the wider one's width.
// `glyph`: what stands in the icon's 16 slot in place of the icon (the gauge).
const ButtonFace = ({ icon, glyph, label, labelStyle, hidden = false }) => (
  <span aria-hidden={hidden || undefined} style={{ gridArea: '1 / 1', display: 'inline-flex', alignItems: 'center', justifyContent: 'center', gap: 8, visibility: hidden ? 'hidden' : undefined }}>
    {(icon || glyph) && (
      <span style={{ width: 16, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        {glyph || <Icon name={icon} size={16} />}
      </span>
    )}
    {label && <span style={labelStyle}>{label}</span>}
  </span>
);

// Radius 8, gap 8, icon 16. size: regular — label (Tektur 500 14/20); compact — label-s (Tektur 500
// 12/16), the CTAs of toasts and the inbox (F8). Heights by platform, BUTTON_SIZE.
// state: calm | hover | pressed | focus | loading | disabled. `block` stretches to the parent width, and a label that does
// not fit it goes onto further lines, centred. The label keeps 4 clear of the button's edge above and below: grown text or
// a second line makes the button taller, and the label is never cut (F1, «A label that does not fit»).
// `copied`: for 1s after a copy the icon is check in accent-green and the label stays. `stop`: the run it started is
// going (PingGauge above, at `run`), in any state but loading and disabled.
function ButtonBox({ look, label, icon, state, square, block, size = 'regular', copied = false, stop = false, run = PING_RUN, style }) {
  const metrics = BUTTON_SIZE[size];
  const labelStyle = block ? { ...metrics.label, whiteSpace: 'normal', textAlign: 'center' } : metrics.label;
  return (
    <div
      data-ctl="button"
      aria-label={stop ? stopPingName(run) : undefined}
      title={stop ? stopPingName(run) : undefined}
      style={{
        height: square ? metrics.height : 'fit-content',
        minHeight: metrics.height,
        width: square ? metrics.height : block ? '100%' : undefined,
        padding: square ? 0 : `4px ${metrics.side}`,
        boxSizing: 'border-box',
        borderRadius: 8,
        display: 'inline-flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: 8,
        flexShrink: 0,
        color: 'var(--fg)',
        ...look[copied ? 'calm' : state],
        ...style,
      }}
    >
      {state === 'loading' && !copied ? (
        <Loader bars={square ? 3 : 4} />
      ) : stop ? (
        <span style={{ display: 'inline-grid' }}>
          <ButtonFace icon={icon} label={label} labelStyle={metrics.label} hidden />
          <ButtonFace glyph={<PingGauge run={run} />} label={label && STOP_LABEL} labelStyle={metrics.label} />
        </span>
      ) : (
        <>
          {icon && <Icon name={copied ? 'check' : icon} size={16} color={copied ? COPIED.color : undefined} />}
          {label && <span style={labelStyle}>{label}</span>}
        </>
      )}
    </div>
  );
}

// UI-kit F1 — btn-primary.
function BtnPrimary({ label, icon, state = 'calm', block = false, size, style }) {
  return <ButtonBox look={PRIMARY_LOOK} label={label} icon={icon} state={state} block={block} size={size} style={style} />;
}

const COPIED = { color: 'var(--accent-green-fg)' };

// UI-kit F1 — btn-secondary. `copied` on a button with copy: the confirmation in place of a toast. `stop`: the run it
// started is going and a press stops it, `run` how far it is; `label` and `icon` stay its resting face, whose width it
// holds.
function BtnSecondary({ label, icon, state = 'calm', block = false, size, copied = false, stop = false, run, style }) {
  return <ButtonBox look={SECONDARY_LOOK} label={label} icon={icon} state={state} block={block} size={size} copied={copied} stop={stop} run={run} style={style} />;
}

// UI-kit F1 — secondary-icon: the square secondary at the control height (40 on the phone, 32 on the
// desktop), icon only. `copied`: for 1s after a copy the
// icon is check in accent-green, the confirmation in place of a toast.
function BtnSecondaryIcon({ icon = 'qr_scan', state = 'calm', copied = false, style }) {
  return <ButtonBox look={SECONDARY_LOOK} icon={icon} state={state} square copied={copied} style={style} />;
}

const DANGER_CALM = { background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', color: 'var(--accent-pink-fg)' };

const DANGER_LOOK = {
  calm: DANGER_CALM,
  hover: { background: 'var(--danger)', boxShadow: '0 0 0 1px var(--danger)', color: 'var(--on-danger)' },
  pressed: { background: 'var(--danger)', boxShadow: 'inset 0 0 0 2px var(--bg)', color: 'var(--on-danger)' },
  focus: { ...DANGER_CALM, ...FOCUS_OUTLINE },
  loading: DANGER_CALM,
  disabled: { ...DANGER_CALM, ...DISABLED },
};

// UI-kit F1 — btn-danger: the irreversible verb, only inside a confirmation dialog (F13).
function BtnDanger({ label, icon, state = 'calm', block = false, size, style }) {
  return <ButtonBox look={DANGER_LOOK} label={label} icon={icon} state={state} block={block} size={size} style={style} />;
}

// Ghost: no fill until hover or press, and never a ring — the focus ring only.
const ICON_BTN_LOOK = {
  calm: { background: 'transparent' },
  hover: { background: 'var(--surface2)' },
  pressed: { background: 'var(--surface3)' },
  focus: { background: 'transparent', ...FOCUS_OUTLINE },
  loading: { background: 'transparent' },
  disabled: { background: 'transparent', opacity: 0.4 },
};

// Tonal: a plate with no ring, for a control floating over content or imagery (the banner ×) or a
// single standalone action.
const ICON_BTN_TONAL_LOOK = {
  calm: { background: 'var(--surface2)' },
  hover: { background: 'var(--surface3)' },
  pressed: { background: 'var(--border)' },
  focus: { background: 'var(--surface2)', ...FOCUS_OUTLINE },
  loading: { background: 'var(--surface2)' },
  disabled: { background: 'var(--surface2)', opacity: 0.4 },
};

// On the desktop window's header (K1): the ghost button on the shell's surface, where surface2 cannot be told from the
// ground, so the pointer and the press are a step brighter, and the glyph rests in strong-muted beside the wordmark.
const ICON_BTN_HEADER_LOOK = {
  calm: { background: 'transparent', color: 'var(--strong-muted)' },
  hover: { background: 'var(--surface3)' },
  pressed: { background: 'var(--border)' },
  focus: { background: 'transparent', color: 'var(--strong-muted)', ...FOCUS_OUTLINE },
  loading: { background: 'transparent' },
  disabled: { background: 'transparent', color: 'var(--strong-muted)', opacity: 0.4 },
};

// The box by kind and platform (the page's tokens): ghost 32 on the phone, its hit area 48 round the
// visual, and 28 on the desktop; `dense` 24, inside a table row or a field; tonal 32 everywhere.
const ICON_BTN_BOX = { ghost: 'var(--icon-btn)', dense: 'var(--icon-btn-dense)', tonal: 'var(--icon-btn-tonal)' };

// UI-kit F1 — icon-btn, radius 8, icon 16: ghost by default — every header action (window, phone and
// screen headers, the sheet's and the drawer's ← and ×), a row's actions, a toolbar's. `tonal` for the
// one that floats over content or stands alone; `dense` inside a table row or a field; `header` on the desktop window's header.
// state: calm | hover | pressed | focus | loading | disabled. `copied`: for 1s after a copy the icon is
// check in accent-green, the confirmation in place of a toast. `stop`: the run it started is going and a press stops
// it — PingGauge at `run` in the icon's place, named and tipped with the count, in any state but loading and disabled.
function IconBtn({ icon, state = 'calm', copied = false, stop = false, run = PING_RUN, tonal = false, dense = false, header = false, glyph = 16, style }) {
  const box = ICON_BTN_BOX[tonal ? 'tonal' : dense ? 'dense' : 'ghost'];
  const look = tonal ? ICON_BTN_TONAL_LOOK : header ? ICON_BTN_HEADER_LOOK : ICON_BTN_LOOK;
  return (
    <div
      data-ctl="button"
      aria-label={stop ? stopPingName(run) : undefined}
      title={stop ? stopPingName(run) : undefined}
      style={{
        width: box,
        height: box,
        boxSizing: 'border-box',
        borderRadius: 8,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        color: 'var(--fg)',
        ...look[copied ? 'calm' : state],
        ...(copied ? COPIED : null),
        ...style,
      }}
    >
      {state === 'loading' && !copied ? <Loader bars={3} /> : stop ? <PingGauge run={run} /> : <Icon name={copied ? 'check' : icon} size={glyph} />}
    </div>
  );
}

// UI-kit F1 — icon-btn · toggle: an action with two positions, a server's favourite. The glyph is the position,
// the outline off and the fill on, so colour does not carry it: on is fg; off is muted-fg, so a column of them stays
// quiet beside the names, and fg where its row is lit — under the pointer, in keyboard or D-pad focus (`lit`) — and
// under the pointer or in focus itself.
const TOGGLE_GLYPHS = { star: { off: 'star_outline', on: 'star' } };

function IconBtnToggle({ on = false, glyph = 'star', state = 'calm', lit = false, dense = false, style }) {
  const quiet = !on && !lit && (state === 'calm' || state === 'disabled');
  return <IconBtn icon={TOGGLE_GLYPHS[glyph][on ? 'on' : 'off']} state={state} dense={dense} style={{ ...(quiet ? { color: 'var(--muted-fg)' } : null), ...style }} />;
}

// ── F1 link ──

const LINK_COLOR = { calm: 'var(--accent-blue-fg)', hover: 'var(--fg)', pressed: 'var(--muted-fg)', focus: 'var(--accent-blue-fg)', disabled: 'var(--accent-blue-fg)' };

// UI-kit F1 — link: body-s in accent-blue, 24 tall, gap 4, underlined 1px at offset 3 so the line
// clears the descenders. `external` opens the browser and ends in arrow_outward 12; an in-app action
// (Browse…) has no arrow. `icon` is the leading-icon form: a 12 icon before the label, the size of the
// text it leads, in the label's colour. `code` is the link · code form: a value as the link's text (an address),
// set in code-s, the rest as the link.
// state: calm | hover | pressed | focus | disabled.
const LINK_LABEL = { ...T.bodyS, textDecoration: 'underline', textDecorationThickness: '1px', textUnderlineOffset: '3px', whiteSpace: 'nowrap' };

function BtnLink({ label, icon, external = false, code = false, state = 'calm', style }) {
  return (
    <span
      style={{
        height: 24,
        display: 'inline-flex',
        alignItems: 'center',
        gap: 4,
        flexShrink: 0,
        color: LINK_COLOR[state],
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...(state === 'disabled' ? { opacity: 0.4 } : null),
        ...style,
      }}
    >
      {icon && <Icon name={icon} size={12} />}
      <span style={code ? { ...LINK_LABEL, ...T.codeS } : LINK_LABEL}>{label}</span>
      {external && <Icon name="arrow_outward" size={12} />}
    </span>
  );
}

Object.assign(window, {
  ring,
  Loader,
  PingGauge,
  PING_RUN,
  stopPingName,
  BtnPrimary,
  BtnSecondary,
  BtnSecondaryIcon,
  BtnDanger,
  BtnLink,
  IconBtn,
  IconBtnToggle,
  FOCUS_OUTLINE,
});
