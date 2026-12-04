// Area: notify | K48 · A notice's simple markdown and its guarded links (approved 2026-12-04 B-0651): italic, bold and links in a
// provider's text in the notification centre (K46's items); a link's full address before it opens — a long press on a
// touch screen, the pointer's rest on the desktop, the D-pad's focus on the TV; the warning that opens it, with the host
// on a line of its own over the whole address, which wraps up to 2.5 lines and scrolls down on every shell — on the TV
// beside a QR code, scrolled with ↑ ↓; the plain text Android's shade shows. Its rules: K48-notice-links.rules.md.

// ── The warning ──

// A sample address as the bubble and the scope take it: an http address carries K8's unencrypted mark after its host.
const linkProps = ({ insecure, ...link }) => ({ ...link, mark: insecure ? <UnencryptedMark /> : null });

// The F13 dialog's neutral tone with an address for its scope: arrow_outward, the app's mark for what leaves it, on
// surface2; the title a question, as F13 asks of a confirmation, and the line — the copywriter's draft
// (linkWarning.title, .line); Cancel and Open, both F1 secondary, since Open leads out of the app (F13's address).
// Back, Esc and Cancel close it; a tap on the scrim does nothing (F13).
const LINK_WARNING = { icon: 'arrow_outward', title: 'Open this link?', line: 'Not a Glitch VPN link. Open at your own risk.' };

function LinkWarning({ link, desktop = false, scroll = 0 }) {
  return (
    <Dialog
      tone="neutral"
      icon={LINK_WARNING.icon}
      title={LINK_WARNING.title}
      body={LINK_WARNING.line}
      address={{ ...linkProps(link), scroll }}
      verb="Open"
      desktop={desktop}
    />
  );
}

// The TV's: a screen of its own, opened from the centre (K32's band, Back to Notifications), since many TVs have no
// browser — the address goes to the phone. The lead column holds the address's QR code, 200, with K34's line under it;
// the main column the warning's line, the address's scope — the D-pad lands on it with ↑ from Close when it scrolls,
// and ↑ ↓ scroll it a line at a time — and Close, where the D-pad stands when the screen opens. Close and Back return
// to the item.
const TV_QR = 200;

function TvLinkWarning({ link = LINK_ADDRESSES.lookalike, focus = 'close', scrollLines = 0 }) {
  return (
    <TvScreen back="Notifications" title={LINK_WARNING.title}>
      <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
        <div style={{ zoom: TV_QR / 240 }}>
          <QrCode seed={53} />
        </div>
        <span style={{ ...T.body, color: 'var(--strong-muted)', textAlign: 'center' }}>{TV_SCAN_WITH_PHONE}</span>
      </div>
      <div style={{ width: TV_MAIN, flexShrink: 0, display: 'flex', flexDirection: 'column', gap: 16, minWidth: 0 }}>
        <span style={{ ...T.title, color: 'var(--fg)' }}>{LINK_WARNING.line}</span>
        <AddressScope {...linkProps(link)} scrollLines={scrollLines} focus={focus === 'address'} />
        <div style={{ display: 'flex' }}>
          <BtnSecondary label="Close" state={focus === 'close' ? 'focus' : 'calm'} />
        </div>
      </div>
    </TvScreen>
  );
}

// ── The shade ──

// A provider's text as Android's shade draws it: bold and italic kept as spans, a link as its text alone — no colour,
// no underline, no address —, since the shade can neither warn nor show where a link goes; a tap opens the centre,
// where the link is.
function ShadeSpans({ parts }) {
  return parts.map((part, i) => {
    if (typeof part === 'string') return <React.Fragment key={i}>{part}</React.Fragment>;
    return (
      <span key={i} style={{ fontWeight: part.bold ? 500 : undefined, color: part.bold ? 'var(--fg)' : undefined, fontStyle: part.italic ? 'italic' : undefined }}>
        {part.text}
      </span>
    );
  });
}

// The shade with one provider's announcement that had markdown, expanded (BigTextStyle) under the tunnel's
// notification.
const MarkdownShade = () => (
  <AndroidShade>
    <AndroidNotification title={SHADE_MARKDOWN.title} time={SHADE_MARKDOWN.time} text={<ShadeSpans parts={SHADE_MARKDOWN.parts} />} expanded />
  </AndroidShade>
);

// ── K48: the specimens ──

const linkStage = (node, width = PHONE_COLUMN + 32, height) => stageFor(width, <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>{node}</div>, 16, height);
const dialogStage = (node, width, height, desktop = false) => (
  <Stage width={width} height={height} platform={desktop ? 'desktop' : undefined} style={{ position: 'relative' }}>
    {node}
  </Stage>
);

XP.specs.K48 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Простая разметка в тексте провайдера — курсив, полужирный, ссылка; ссылкой становится только https и http</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="курсив · полужирный · ссылка, текст которой не адрес">{linkStage(<NoticeCard item={LINK_HISTORY()[0]} />)}</Specimen>
      <Specimen caption="ссылка выдаёт себя за другой сайт · tg: — просто текст «our support»">{linkStage(<NoticeCard item={LINK_HISTORY()[1]} />)}</Specimen>
      <Specimen caption="что прислал провайдер — сырой текст с разметкой, 300 знаков считаются по нему">
        {linkStage(
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <span style={{ ...T.codeS, color: 'var(--strong-muted)', overflowWrap: 'anywhere' }}>{MARKDOWN_SAMPLE.raw}</span>
            <span style={{ ...T.codeS, color: 'var(--strong-muted)', overflowWrap: 'anywhere' }}>{SCHEME_SAMPLE.raw}</span>
          </div>,
        )}
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Полный адрес до открытия — долгое нажатие (телефон, планшет), указатель (desktop), фокус D-pad (TV)</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · долгое нажатие — подложка на ссылке, пузырь над ней">
        {linkStage(<div style={{ paddingTop: 72 }}><NoticeCard item={LINK_HISTORY(withLinkState(MARKDOWN_SAMPLE.parts, 'pressed'), LINK_ADDRESSES.status)[0]} /></div>)}
      </Specimen>
      <Specimen caption="desktop · указатель на ссылке — подчёркивание 2, пузырь под ней через 500 ms">
        {desktopStageFor(DRAWER_BODY + 32, <div style={{ paddingBottom: 72 }}><InboxCard title="SecureNet VPN" unread time="12 min ago" body={withLinkState(MARKDOWN_SAMPLE.parts, 'hover')} peek={{ ...LINK_ADDRESSES.status, below: true }} /></div>)}
      </Specimen>
      <Specimen caption="http — знак unencrypted после хоста">{linkStage(<LinkPeek {...linkProps(LINK_ADDRESSES.plain)} />)}</Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="TV · фокус D-pad на ссылке внутри пункта, пузырь под ней">
        <TvZoom width={TV_MAIN + 16}>
          <div style={{ padding: '8px 8px 96px' }}>
            <NoticeCard item={LINK_HISTORY(withLinkState(MARKDOWN_SAMPLE.parts, 'focus'), { ...LINK_ADDRESSES.status, below: true })[0]} remote />
          </div>
        </TvZoom>
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Предупреждение — нейтральный F13 «Open this link?»: хост своей строкой над полным адресом; Cancel и Open, обе обычные</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · помещается — одна строка">{dialogStage(<LinkWarning link={LINK_ADDRESSES.short} />, 390, 420)}</Specimen>
      <Specimen caption="телефон · длиннее — 2.5 строки, прокрутка вниз, ползунок">{dialogStage(<LinkWarning link={LINK_ADDRESSES.lookalike} />, 390, 420)}</Specimen>
      <Specimen caption="телефон · http — знак unencrypted после хоста">{dialogStage(<LinkWarning link={LINK_ADDRESSES.plain} />, 390, 420)}</Specimen>
    </div>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="desktop · помещается — одна строка">{dialogStage(<LinkWarning link={LINK_ADDRESSES.short} desktop />, 448, 360, true)}</Specimen>
      <Specimen caption="desktop · две строки">{dialogStage(<LinkWarning link={LINK_ADDRESSES.twoLines} desktop />, 448, 360, true)}</Specimen>
      <Specimen caption="desktop · длиннее — 2.5 строки, прокрутка вниз, ползунок">{dialogStage(<LinkWarning link={LINK_ADDRESSES.lookalike} desktop scroll={0.5} />, 448, 400, true)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Шторка Android — текст простой: полужирный и курсив остаются, ссылка — только своим текстом</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="объявление с разметкой · развёрнуто">
        {stageFor(390, <AndroidNotification title={SHADE_MARKDOWN.title} time={SHADE_MARKDOWN.time} text={<ShadeSpans parts={SHADE_MARKDOWN.parts} />} expanded />)}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K48-notice-links.rules.md')} />
  </Spec>
);

Object.assign(window, { LINK_WARNING, LinkWarning, TvLinkWarning, ShadeSpans, MarkdownShade });
