// Views · the design's start view and one view per area, and the page that chooses between them by address (#TV19).
// Run by design/index.html after views/model.js and views/menu.jsx; the areas and what each view loads are
// views/areas.js.
//
// One page, one view at a time, chosen by location.hash: empty is the start view, an area's id (#tv) its view, and
// a card's, frame's or section's id (#K34, #TV19, #tv-row-2) the view that holds it, scrolled to it. A hash that
// leads to another area reloads the page, so a view runs only its own files; an area with no view yet sends the
// address on to the full page. The token block is the full page's, read from it, so a colour lives in one place.

const { useState, useEffect, useRef } = React;
const {
  PAGE_URL, SIDE_WIDTH, THEME_KEY, ZOOM_KEY, ZOOMS, stored, fetchText, runFile, runFiles, readPage, buildModel,
  hrefOf, routeOf, idRuns, useHover, overline, IdChip, RenderGuard, Side,
} = window.DesignViews;

// ── The start view ─────────────────────────────────────────────────────────────────────────────────────────────

function IdLine({ caption, runs, hrefFor }) {
  if (!runs.length) return null;
  return (
    <div style={{ display: 'flex', gap: 12, alignItems: 'flex-start' }}>
      <span style={{ ...overline(), width: 72, flexShrink: 0, lineHeight: '24px' }}>{caption}</span>
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4, minWidth: 0 }}>
        {runs.map((run) => (
          <IdChip key={run.label} label={run.label} href={hrefFor(run.first)} />
        ))}
      </div>
    </div>
  );
}

function AreaBlock({ area, model }) {
  const [hover, hoverOn] = useHover();
  const areaHref = area.view ? '#' + area.id : PAGE_URL + '#' + area.pageAnchor;
  const hrefFor = (id) => hrefOf(model.byId[id]);
  return (
    <div style={{ background: 'var(--surface)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12 }}>
        <a href={areaHref} style={{ ...T.title, color: 'var(--fg)' }}>{area.name}</a>
        <a href={areaHref} {...hoverOn} style={{ flexShrink: 0 }}>
          <BtnLink label={area.view ? 'Открыть' : 'Общая страница'} external={!area.view} state={hover ? 'hover' : 'calm'} />
        </a>
      </div>
      <p style={{ ...T.body, color: 'var(--strong-muted)', margin: 0 }}>{area.line}</p>
      <IdLine caption="Карточки" runs={idRuns(area.cards.map((card) => card.id))} hrefFor={hrefFor} />
      <IdLine caption="Кадры" runs={idRuns(area.frames.map((frame) => frame.id))} hrefFor={hrefFor} />
    </div>
  );
}

function StartView({ model }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 48 }}>
      <header style={{ display: 'flex', flexDirection: 'column', gap: 8, maxWidth: 760 }}>
        <span style={overline()}>Glitch VPN</span>
        <h1 style={{ ...T.display, margin: 0 }}>Дизайн приложения</h1>
        <p style={{ ...T.body, color: 'var(--strong-muted)', margin: 0 }}>
          Приложение для Android, Windows, Android TV и планшета по разделам: в каждом его карточки K и кадры флоу. Кадр или карточку находит поиск слева — по id или названию, клавиша «/»; адрес с id, как …#TV19, открывает раздел сразу на нём. Свой вид пока у Android TV; остальные разделы открываются на общей странице.
        </p>
      </header>
      <Section id="areas" title="Разделы" line="Что в каждом разделе и его карточки и кадры по id.">
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(400px, 1fr))', gap: 16, maxWidth: 1400 }}>
          {model.areas.map((area) => (
            <AreaBlock key={area.id} area={area} model={model} />
          ))}
        </div>
      </Section>
      <Section id="pages" title="Другие страницы" line="Страницы дизайна, которые пока открываются целиком.">
        <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(400px, 1fr))', gap: 16, maxWidth: 1400 }}>
          {window.DESIGN_PAGES.map((page) => (
            <a key={page.href} href={encodeURI(page.href)} style={{ background: 'var(--surface)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 8, color: 'var(--fg)' }}>
              <span style={{ display: 'flex', alignItems: 'center', gap: 8, ...T.title }}>
                {page.name}
                <Icon name="arrow_outward" size={12} color="var(--muted-fg)" />
              </span>
              <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{page.line}</span>
            </a>
          ))}
        </div>
      </Section>
    </div>
  );
}

// ── An area's view ─────────────────────────────────────────────────────────────────────────────────────────────

function Section({ id, title, line, meta, children }) {
  return (
    <section id={id} style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, maxWidth: 760 }}>
        <h2 style={{ ...T.headline, margin: 0 }}>{title}</h2>
        {line && <p style={{ ...T.body, color: 'var(--muted-fg)', margin: 0 }}>{line}</p>}
        {meta}
      </div>
      {children}
    </section>
  );
}

// A card's or frame's id and title over it, as on the full page.
function ItemTitle({ id, label, width }) {
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, maxWidth: width }}>
      <IdChip id={id} href={'#' + id} title={'Ссылка на ' + id} plate="var(--surface3)" />
      <span style={{ ...T.bodyS, color: 'var(--strong-muted)', paddingTop: 4 }}>{label}</span>
    </div>
  );
}

const TARGET_RING = { outline: '2px solid var(--focus)', outlineOffset: 4 };

// A card's height is rounded up to a whole pixel: its rules wrap to a fractional height, and every card and frame
// below it would otherwise stand between pixels and draw its edges unlike the full page.
function Card({ card, theme, zoom, target }) {
  const body = useRef(null);
  const [height, setHeight] = useState(null);
  useEffect(() => {
    const watch = new ResizeObserver(() => setHeight(Math.ceil(body.current.getBoundingClientRect().height)));
    watch.observe(body.current);
    return () => watch.disconnect();
  }, []);
  return (
    <div id={card.id} style={{ height: height || undefined, maxWidth: '100%' }}>
      <div ref={body} style={{ display: 'flex', flexDirection: 'column', gap: 8, alignItems: 'flex-start' }}>
        <ItemTitle id={card.id} label={card.label} width={960} />
        <div style={{ maxWidth: '100%', overflowX: 'auto', padding: 6, margin: -6 }}>
          <div style={{ zoom: +zoom, borderRadius: 10, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: '22px 24px', ...(target ? TARGET_RING : null) }}>
            <RenderGuard id={card.id}>
              <XpSpec spec={card.id} theme={theme} />
            </RenderGuard>
          </div>
        </div>
      </div>
    </div>
  );
}

// A frame draws once it nears the screen and stays drawn: its box keeps its size, so nothing below it moves. Its id
// and title stand under it, so the frames of one line of a row stand level whatever the length of their titles.
function Frame({ frame, row, theme, zoom, target }) {
  const holder = useRef(null);
  const [near, setNear] = useState(false);
  useEffect(() => {
    if (near) return undefined;
    const watch = new IntersectionObserver((seen) => seen.some((item) => item.isIntersecting) && setNear(true), { root: document.getElementById('view'), rootMargin: '1200px 0px' });
    watch.observe(holder.current);
    return () => watch.disconnect();
  }, [near]);
  const width = parseFloat(row.w);
  const height = parseFloat(row.h);
  const radius = parseFloat(row.r) || 0;
  const scale = +zoom;
  return (
    <div id={frame.id} data-screen-label={`${frame.id} ${frame.label}`} style={{ display: 'flex', flexDirection: 'column', gap: 12, width: width * scale }}>
      <div ref={holder} style={{ position: 'relative', width: width * scale, height: height * scale, borderRadius: radius * scale, boxShadow: '0 0 0 1px var(--border)', ...(target ? TARGET_RING : null) }}>
        <div data-frame={frame.id} style={{ position: 'absolute', left: 0, top: 0, width, height, overflow: 'hidden', borderRadius: row.r, background: 'var(--bg)', transform: scale === 1 ? undefined : `scale(${scale})`, transformOrigin: '0 0' }}>
          {near && (
            <RenderGuard id={frame.id}>
              <XpScreen screen={frame.id} theme={theme} />
            </RenderGuard>
          )}
        </div>
      </div>
      <ItemTitle id={frame.id} label={frame.label} width={width * scale} />
    </div>
  );
}

function AreaView({ area, theme, zoom, target }) {
  const runs = idRuns([...area.cards.map((card) => card.id), ...area.frames.map((frame) => frame.id)]);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 64 }}>
      <header id={area.id} style={{ display: 'flex', flexDirection: 'column', gap: 8, maxWidth: 760 }}>
        <span style={overline()}>Раздел</span>
        <h1 style={{ ...T.display, margin: 0 }}>{area.name}</h1>
        <p style={{ ...T.body, color: 'var(--strong-muted)', margin: 0 }}>{area.line}</p>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4, paddingTop: 4 }}>
          {runs.map((run) => (
            <IdChip key={run.label} label={run.label} href={'#' + run.first} plate="var(--surface3)" />
          ))}
        </div>
      </header>
      <Section id={`${area.id}-cards`} title="Карточки" line={area.view.cardsLine}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 48 }}>
          {area.cards.map((card) => (
            <Card key={card.id} card={card} theme={theme} zoom={zoom} target={target === card.id} />
          ))}
        </div>
      </Section>
      {area.flows.map((flow) => (
        <Section key={flow.id} id={`${area.id}-steps-${flow.id}`} title={`Шаги флоу ${flow.id}, ${flow.name}`} line={area.view.stepsLine}>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(320px, 1fr))', gap: '24px 24px', maxWidth: 1400 }}>
            {area.steps.filter((step) => step.flow === flow).map(({ id, step }) => (
              <div key={id} id={id} style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingTop: 12, boxShadow: 'inset 0 1px 0 var(--surface3)', ...(target === id ? TARGET_RING : null) }}>
                <span style={{ display: 'flex', gap: 8, alignItems: 'baseline' }}>
                  <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{step.n}</span>
                  <span style={{ ...T.label, color: 'var(--fg)' }}>{step.name}</span>
                </span>
                <span style={{ ...T.bodyS, color: 'var(--strong-muted)' }}>{step.rule}</span>
              </div>
            ))}
          </div>
        </Section>
      ))}
      {area.rows.map((entry) => (
        <Section
          key={entry.id}
          id={entry.id}
          title={entry.title}
          line={entry.row.note}
          meta={
            <span style={{ display: 'flex', gap: 12, paddingTop: 4 }}>
              <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{entry.row.size}</span>
              <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>флоу {entry.flow.id}, кадров: {entry.row.frames.length}</span>
            </span>
          }
        >
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: '40px 24px', alignItems: 'flex-start' }}>
            {entry.row.frames.map((frame) => (
              <Frame key={frame.id} frame={frame} row={entry.row} theme={theme} zoom={zoom} target={target === frame.id} />
            ))}
          </div>
        </Section>
      ))}
    </div>
  );
}

// ── The page ───────────────────────────────────────────────────────────────────────────────────────────────────

// The menu's entry the reader is in: the last section, card or step whose top has passed the top of the screen.
function useCurrent(area) {
  const [current, setCurrent] = useState(null);
  useEffect(() => {
    if (!area) return undefined;
    const ids = [...area.cards.map((card) => card.id), ...area.steps.map((step) => step.id), ...area.rows.map((row) => row.id)];
    let frame = 0;
    const measure = () => {
      frame = 0;
      let found = null;
      let top = -Infinity;
      for (const id of ids) {
        const element = document.getElementById(id);
        const y = element && element.getBoundingClientRect().top;
        if (element && y <= 120 && y > top) {
          top = y;
          found = id;
        }
      }
      setCurrent(found);
    };
    const onScroll = () => frame || (frame = requestAnimationFrame(measure));
    const pane = document.getElementById('view');
    pane.addEventListener('scroll', onScroll, { passive: true });
    measure();
    return () => pane.removeEventListener('scroll', onScroll);
  }, [area]);
  return current;
}

function App({ model, start }) {
  const [theme, setThemeState] = useState(start.theme);
  const [zoom, setZoomState] = useState(start.zoom);
  const [target, setTarget] = useState(start.route.target);
  const area = start.route.area;
  const current = useCurrent(area);
  const setTheme = (next) => {
    stored.set(THEME_KEY, next);
    setThemeState(next);
  };
  const setZoom = (next) => {
    stored.set(ZOOM_KEY, next);
    setZoomState(next);
  };

  useEffect(() => {
    const onHash = () => {
      const route = routeOf(location.hash, model);
      if (route.area !== area) {
        location.reload();
        return;
      }
      setTarget(route.target);
      scrollToTarget(route.target);
    };
    window.addEventListener('hashchange', onHash);
    return () => window.removeEventListener('hashchange', onHash);
  }, [model, area]);

  useEffect(() => {
    document.title = area ? `${area.name} · дизайн Glitch VPN` : 'Дизайн Glitch VPN';
    if (start.route.target) document.fonts.ready.then(() => scrollToTarget(start.route.target));
  }, []);

  useEffect(() => {
    if (target) scrollToTarget(target);
  }, [zoom]);

  return (
    <div data-theme={theme} style={{ height: '100vh', background: 'var(--surface2)', color: 'var(--fg)', fontFamily: FONT.fira }}>
      <Side model={model} area={area} current={current} theme={theme} setTheme={setTheme} zoom={zoom} setZoom={setZoom} />
      <main id="view" style={{ marginLeft: SIDE_WIDTH, height: '100vh', boxSizing: 'border-box', overflow: 'auto', padding: '40px 40px 120px' }}>
        {area ? <AreaView area={area} theme={theme} zoom={zoom} target={target} /> : <StartView model={model} />}
      </main>
    </div>
  );
}

// Cards above the target finish drawing after the first jump and move it, so for a few seconds the jump repeats
// whenever the view's content changes size, until the reader scrolls on their own.
function scrollToTarget(id) {
  if (!id) return;
  const pane = document.getElementById('view');
  const jump = () => {
    const element = document.getElementById(id);
    if (element) element.scrollIntoView({ block: 'start' });
  };
  const watch = new ResizeObserver(jump);
  const stop = () => {
    watch.disconnect();
    ['wheel', 'touchstart', 'keydown', 'mousedown'].forEach((type) => pane.removeEventListener(type, stop));
  };
  ['wheel', 'touchstart', 'keydown', 'mousedown'].forEach((type) => pane.addEventListener(type, stop, { passive: true }));
  watch.observe(pane.firstElementChild);
  jump();
  setTimeout(stop, 4000);
}

// The Glitch pause/live pill from glitch-art.js also freezes the frames' CSS animations, as on the full page.
function followPause() {
  const sync = () => document.documentElement.classList.toggle('xp-paused', !window.GlitchArt || window.GlitchArt.paused);
  document.addEventListener('click', (event) => event.target.closest && event.target.closest('[data-glitch-pause]') && setTimeout(sync, 0), true);
  sync();
}

async function boot() {
  const root = document.getElementById('root');
  // The address decides where a view opens; a reload must not put back the scroll it had before.
  history.scrollRestoration = 'manual';
  try {
    const page = readPage(await fetchText(PAGE_URL));
    document.getElementById('tokens').textContent = page.css;
    runFile('views/areas.js', await fetchText('views/areas.js'));
    const inOrder = (paths) => page.order.filter((path) => paths.includes(path));
    // The flows come first: the address decides the area, and the area which files run next.
    const flowsFirst = inOrder(window.DESIGN_VIEW_BASE).filter((path) => path === 'base.jsx' || path.startsWith('flows/'));
    await runFiles(flowsFirst);
    const model = buildModel(page.labels);
    const route = routeOf(location.hash, model);
    if (route.area && !route.area.view) {
      location.replace(PAGE_URL + '#' + (route.target || route.area.pageAnchor));
      return;
    }
    const wanted = [...window.DESIGN_VIEW_BASE, ...(route.area ? route.area.view.files : [])];
    await runFiles(inOrder(wanted).filter((path) => !flowsFirst.includes(path)));
    await Promise.all(['400 16px Tektur', '500 16px Tektur', '400 16px "Fira Sans"', '500 16px "Fira Sans"', '400 16px "JetBrains Mono"', '500 16px "JetBrains Mono"', '16px "Glitch Icons"'].map((font) => document.fonts.load(font)));
    const query = new URLSearchParams(location.search);
    const theme = query.get('theme') || stored.get(THEME_KEY) || 'dark';
    const zoom = query.get('zoom') || stored.get(ZOOM_KEY) || '1';
    followPause();
    ReactDOM.createRoot(root).render(<App model={model} start={{ route, theme, zoom: ZOOMS.some((item) => item.id === zoom) ? zoom : '1' }} />);
    document.body.setAttribute('data-ready', '1');
  } catch (error) {
    root.textContent = String((error && error.stack) || error);
    root.style.cssText = 'padding:24px;font:12px monospace;color:#b00;white-space:pre-wrap';
    document.body.setAttribute('data-ready', '1');
  }
}

boot();
