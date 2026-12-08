// Views · the design's start view and one view per area, and the page that chooses between them by address (#TV19).
// Run by design/index.html after views/model.js and views/menu.jsx.
//
// One page, one view at a time, chosen by location.hash: empty is the start view, an area's id (#tv) its view, and
// a card's, frame's or section's id (#K34, #TV19, #tv-row-2) the view that holds it, scrolled to it. A hash that
// leads to another area reloads the page, so a view runs only its own files. The token block is design/tokens.css,
// which index.html loads, so a colour lives in one place.

const { useState, useEffect, useRef } = React;
const {
  REGISTRY, SIDE_WIDTH, THEME_KEY, ZOOM_KEY, STATUS_KEY, ZOOMS, STATUS_FILTERS, stored, fetchText, runFile, runFiles,
  readCardStatuses, labelsOf, cardGroups, buildModel, hrefOf, routeOf, idRuns, statusPasses, useHover, overline, IdChip,
  StatusChip, RenderGuard, Side,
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
  const areaHref = '#' + area.id;
  const hrefFor = (id) => hrefOf(model.byId[id]);
  return (
    <div style={{ background: 'var(--surface)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12 }}>
        <a href={areaHref} style={{ ...T.title, color: 'var(--fg)' }}>{area.name}</a>
        <a href={areaHref} {...hoverOn} style={{ flexShrink: 0 }}>
          <BtnLink label="Открыть" state={hover ? 'hover' : 'calm'} />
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
        <span style={overline()}>Glitch</span>
        <h1 style={{ ...T.display, margin: 0 }}>Дизайн приложения</h1>
        <p style={{ ...T.body, color: 'var(--strong-muted)', margin: 0 }}>
          Приложение для Android, Windows, Android TV и планшета по разделам: в каждом его карточки K и кадры флоу, в разделе UI-kit — система и её карточки F. Кадр или карточку находит поиск слева — по id или названию, клавиша «/»; адрес с id, как …#TV19, открывает раздел сразу на нём.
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

// A card's or frame's id, its status and its title.
function ItemTitle({ id, label, width, status, setFilter }) {
  return (
    <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, maxWidth: width }}>
      <IdChip id={id} href={'#' + id} title={'Ссылка на ' + id} plate="var(--surface3)" />
      <StatusChip status={status} setFilter={setFilter} />
      <span style={{ ...T.bodyS, color: 'var(--strong-muted)', paddingTop: 4 }}>{label}</span>
    </div>
  );
}

const TARGET_RING = { outline: '2px solid var(--focus)', outlineOffset: 4 };
// The face the UI-kit's cards were drawn on, which their text and line boxes inherit where a card sets none.
const KIT_FONT = 'system-ui,sans-serif';

// A card's height is rounded up to a whole pixel: its rules wrap to a fractional height, and every card and frame
// below it would otherwise stand between pixels and draw its edges blurred. A K-card stands in the
// card box; a UI-kit card draws its own box, so it stands bare.
function Card({ card, kit, theme, zoom, target, status, setFilter }) {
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
        <ItemTitle id={card.id} label={card.label} width={960} status={status} setFilter={setFilter} />
        <div style={{ maxWidth: '100%', overflowX: 'auto', padding: 6, margin: -6 }}>
          {kit ? (
            <div data-card-body={card.id} style={{ zoom: +zoom, width: 'max-content', fontFamily: KIT_FONT, ...(target ? TARGET_RING : null) }}>
              <RenderGuard id={card.id}>
                <UiKitCard card={card.id} theme={theme} />
              </RenderGuard>
            </div>
          ) : (
            <div style={{ zoom: +zoom, borderRadius: 10, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: '22px 24px', ...(target ? TARGET_RING : null) }}>
              <RenderGuard id={card.id}>
                <XpSpec spec={card.id} theme={theme} />
              </RenderGuard>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

function FrameGoldens({ id, images, aspectRatio }) {
  const caption = { ...T.bodyS, color: 'var(--muted-fg)' };
  if (!images) return <div style={caption}>Нет эталонного снимка</div>;
  return (
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: 8 }}>
      {Object.entries({ dark: 'Тёмная тема', light: 'Светлая тема' }).map(([theme, label]) => {
        const image = images[theme];
        const url = image && (location.protocol === 'file:' ? '../' + image : 'goldens/' + image.split('/').pop());
        return (
          <figure key={theme} style={{ margin: 0 }}>
            {url && (
              <a href={url} target="_blank" rel="noopener">
                <img src={url} alt={`Приложение, ${id}, ${label.toLowerCase()}`} loading="lazy" decoding="async"
                  style={{ display: 'block', width: '100%', aspectRatio, objectFit: 'contain', borderRadius: 'var(--round-card)' }} />
              </a>
            )}
            <figcaption style={{ ...caption, marginTop: url ? 4 : 0 }}>{url ? label : `${label}: нет эталонного снимка`}</figcaption>
          </figure>
        );
      })}
    </div>
  );
}

// A frame draws once it nears the screen and stays drawn: its box keeps its size, so nothing below it moves. Its id
// and title stand under it, so the frames of one line of a row stand level whatever the length of their titles.
function Frame({ frame, row, theme, zoom, target, status, setFilter, goldens }) {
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
      <ItemTitle id={frame.id} label={frame.label} width={width * scale} status={status} setFilter={setFilter} />
      <FrameGoldens id={frame.id} images={goldens} aspectRatio={width / height} />
    </div>
  );
}

// The status filter keeps the cards and frames of one status, and the rows that hold one; the flows' steps carry no
// status, so they stand only when nothing is filtered.
function AreaView({ area, theme, zoom, target, statuses, goldens, filter, setFilter }) {
  const shown = (id) => statusPasses(filter, statuses[id]);
  const groups = cardGroups(area).map((group) => ({ ...group, cards: group.cards.filter((card) => shown(card.id)) }));
  const cards = groups.flatMap((group) => group.cards);
  const rows = area.rows.map((entry) => ({ entry, frames: entry.row.frames.filter((frame) => shown(frame.id)) })).filter(({ frames }) => frames.length);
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
      {groups.filter((group) => group.cards.length).map((group) => (
        <Section key={group.id} id={group.id} title={group.title} line={group.line}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 48 }}>
            {group.cards.map((card) => (
              <Card key={card.id} card={card} kit={area.kit} theme={theme} zoom={zoom} target={target === card.id} status={statuses[card.id]} setFilter={setFilter} />
            ))}
          </div>
        </Section>
      ))}
      {!cards.length && !rows.length && (
        <p style={{ ...T.body, color: 'var(--muted-fg)', margin: 0 }}>В разделе нет карточек и кадров с этим статусом.</p>
      )}
      {filter === 'all' && area.flows.map((flow) => (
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
      {rows.map(({ entry, frames }) => (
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
            {frames.map((frame) => (
              <Frame key={frame.id} frame={frame} row={entry.row} theme={theme} zoom={zoom} target={target === frame.id} status={statuses[frame.id]} setFilter={setFilter} goldens={goldens[frame.id]?.images} />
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

// Whether an address's target stands in the view under a filter: a card or frame of that status, a row holding one,
// the cards' heading while a card does; the steps only unfiltered.
function shownUnder(filter, id, model) {
  const entry = id && model.byId[id];
  if (!entry || filter === 'all') return true;
  const passes = (itemId) => statusPasses(filter, model.statuses[itemId]);
  if (entry.kind === 'card' || entry.kind === 'frame') return passes(id);
  if (entry.kind === 'row') return entry.area.rows.some((row) => row.id === id && row.row.frames.some((frame) => passes(frame.id)));
  const group = cardGroups(entry.area).find((item) => item.id === id);
  if (group) return group.cards.some((card) => passes(card.id));
  return false;
}

function App({ model, start }) {
  const [theme, setThemeState] = useState(start.theme);
  const [zoom, setZoomState] = useState(start.zoom);
  const [filter, setFilterState] = useState(shownUnder(start.filter, start.route.target, model) ? start.filter : 'all');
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
  const setFilter = (next) => {
    stored.set(STATUS_KEY, next);
    setFilterState(next);
  };
  const filterNow = useRef(filter);
  filterNow.current = filter;

  useEffect(() => {
    const onHash = () => {
      const route = routeOf(location.hash, model);
      if (route.area !== area) {
        location.reload();
        return;
      }
      // An address names what the reader wants to see: a filter that hides it gives way.
      if (!shownUnder(filterNow.current, route.target, model)) setFilter('all');
      setTarget(route.target);
      scrollToTarget(route.target);
    };
    window.addEventListener('hashchange', onHash);
    return () => window.removeEventListener('hashchange', onHash);
  }, [model, area]);

  useEffect(() => {
    document.title = area ? `${area.name} · дизайн Glitch` : 'Дизайн Glitch';
    if (start.route.target) document.fonts.ready.then(() => scrollToTarget(start.route.target));
  }, []);

  useEffect(() => {
    if (target) scrollToTarget(target);
  }, [zoom]);

  return (
    <div data-theme={theme} style={{ height: '100vh', background: 'var(--surface2)', color: 'var(--fg)', fontFamily: FONT.fira }}>
      <Side model={model} area={area} current={current} theme={theme} setTheme={setTheme} zoom={zoom} setZoom={setZoom} filter={filter} setFilter={setFilter} />
      <main id="view" style={{ marginLeft: SIDE_WIDTH, height: '100vh', boxSizing: 'border-box', overflow: 'auto', padding: '40px 40px 120px' }}>
        {area ? <AreaView area={area} theme={theme} zoom={zoom} target={target} statuses={model.statuses} goldens={model.goldens} filter={filter} setFilter={setFilter} /> : <StartView model={model} />}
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

// The Glitch pause/live pill from glitch-art.js also freezes the frames' CSS animations.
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
    const [appText, kitText, areasText, indexText] = await Promise.all([
      fetchText(REGISTRY.app), fetchText(REGISTRY.kit), fetchText('views/areas.js'), fetchText('views/index.json'),
    ]);
    const app = JSON.parse(appText);
    const kit = JSON.parse(kitText);
    const index = JSON.parse(indexText);
    runFile('views/areas.js', areasText);
    await runFiles(index.foundation);
    const areaCards = Object.fromEntries(Object.entries(index.areas).map(([id, area]) => [id, area.cards]));
    window.DESIGN_AREAS.filter((area) => area.kit).forEach((area) => (areaCards[area.id] = kit.cards.map((card) => card.id)));
    const model = buildModel(labelsOf(app, kit), areaCards, index.goldens);
    const route = routeOf(location.hash, model);
    await runFiles(index.areas[route.area?.id]?.files || index.menu);
    // The UI-kit's view runs the kit's scripts after the menu's: the app's replicas its cards draw with, then its cards.
    if (route.area?.kit) await runFiles(kit.scripts, './');
    if (route.area) await readCardStatuses(model, route.area.cards);
    await Promise.all(['400 16px Tektur', '500 16px Tektur', '400 16px "Fira Sans"', '500 16px "Fira Sans"', '400 16px "JetBrains Mono"', '500 16px "JetBrains Mono"', '16px "Glitch Icons"'].map((font) => document.fonts.load(font)));
    const query = new URLSearchParams(location.search);
    const theme = query.get('theme') || stored.get(THEME_KEY) || 'dark';
    const zoom = query.get('zoom') || stored.get(ZOOM_KEY) || '1';
    const filter = query.get('status') || stored.get(STATUS_KEY) || 'all';
    followPause();
    ReactDOM.createRoot(root).render(<App model={model} start={{ route, theme, zoom: ZOOMS.some((item) => item.id === zoom) ? zoom : '1', filter: STATUS_FILTERS.some((item) => item.id === filter) ? filter : 'all' }} />);
    document.body.setAttribute('data-ready', '1');
  } catch (error) {
    root.textContent = String((error && error.stack) || error);
    root.style.cssText = 'padding:24px;font:12px monospace;color:#b00;white-space:pre-wrap';
    document.body.setAttribute('data-ready', '1');
  }
}

boot();
