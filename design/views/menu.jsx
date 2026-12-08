// Views · the side menu: the logo, the way back to the start, the F2 search and its results, a view's sections, and
// the K14 theme and scale switches; with the small parts the views share. Run after views/model.js; publishes on
// window.DesignViews what views/viewer.jsx draws with.

const { useState, useEffect, useRef, useMemo } = React;
const {
  SIDE_WIDTH, ZOOMS, RESULTS_LIMIT, KIND_NAME, STATUS_FILTERS, STATUS_NAME, shortLabel, cardGroups, hrefOf, search,
  idRuns, statusKind, statusPasses,
} = window.DesignViews;

// ── Small parts ────────────────────────────────────────────────────────────────────────────────────────────────

function useHover() {
  const [hover, setHover] = useState(false);
  return [hover, { onMouseEnter: () => setHover(true), onMouseLeave: () => setHover(false) }];
}

// T comes from base.jsx, which runs after this file has loaded.
const overline = () => ({ ...T.overline, color: 'var(--muted-fg)' });
const ONE_LINE_TEXT = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };

// An id as a chip: code-s, 24 tall, radius 4.
function IdChip({ id, label = id, href, title, plate = 'var(--surface2)' }) {
  const [hover, hoverOn] = useHover();
  const look = { ...T.codeS, height: 24, padding: '0 8px', borderRadius: 4, display: 'inline-flex', alignItems: 'center', flexShrink: 0, color: 'var(--fg)', background: href && hover ? 'var(--surface3)' : plate };
  return href ? <a href={href} title={title} style={look} {...hoverOn}>{label}</a> : <span title={title} style={look}>{label}</span>;
}

// The colour of a status's word on its chip: a proposal in the warning's words, since it binds nothing yet; approved
// in the success green; built in the info blue.
const STATUS_TONE = { proposal: 'var(--warning-fg)', approved: 'var(--accent-green-fg)', built: 'var(--accent-blue-fg)' };

function statusTitle(status) {
  if (status.kind === 'approved') return `Одобрено человеком ${status.date}, записано в ${status.card}`;
  if (status.kind === 'proposal') return 'Предложение: нарисовано, чтобы человек посмотрел; код по нему не строят' + (status.card ? `, ${status.card}` : '');
  return `В коде, эталонный снимок ${status.golden}`;
}

// A card's or a frame's status as a chip of the desktop's size, 24: the word in its tone, an approval's date or a
// proposal's card after it in code-s. A click shows only the ids of that status. An id with no status draws none.
function StatusChip({ status, setFilter }) {
  const [hover, hoverOn] = useHover();
  if (!status) return null;
  return (
    <span data-platform="desktop" data-status={status.kind} title={statusTitle(status)} onClick={() => setFilter(status.kind)} {...hoverOn} style={{ display: 'inline-flex', flexShrink: 0, cursor: 'pointer' }}>
      <Chip label={STATUS_NAME[status.kind]} count={status.date || status.card || undefined} tone={STATUS_TONE[status.kind]} hover={hover} />
    </span>
  );
}

// The status filter: one chip per status with the count of the view's cards and frames that carry it, the chosen
// one in the picked green.
function StatusFilter({ counts, filter, setFilter }) {
  const [hover, setHover] = useState(null);
  return (
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 4, padding: '0 12px' }} onMouseLeave={() => setHover(null)}>
      {STATUS_FILTERS.map((option) => (
        <span key={option.id} data-status-filter={option.id} onClick={() => setFilter(option.id)} onMouseEnter={() => setHover(option.id)} style={{ display: 'inline-flex', cursor: 'pointer' }}>
          <Chip label={option.label} count={counts[option.id]} selected={filter === option.id} hover={hover === option.id} />
        </span>
      ))}
    </div>
  );
}

// A row of the side menu: the F18 item's height and padding, a list row's fills — surface2 under the pointer, the
// current one surface3, the selected row's neutral fill.
function NavRow({ href, id, label, title, current, trailing, twoLine, onClick }) {
  const [hover, hoverOn] = useHover();
  const row = useRef(null);
  // The current row stays in sight as the view scrolls or the arrows move through the results.
  useEffect(() => {
    if (current) row.current.scrollIntoView({ block: 'nearest' });
  }, [current]);
  return (
    <a
      ref={row}
      href={href}
      title={title || label}
      onClick={onClick}
      {...hoverOn}
      style={{ display: 'flex', alignItems: twoLine ? 'flex-start' : 'center', gap: 8, minHeight: MENU_ITEM_HEIGHT, padding: twoLine ? '8px 12px' : '0 12px', boxSizing: 'border-box', borderRadius: 8, color: 'var(--fg)', background: current ? SELECTED_ROW : hover ? 'var(--surface2)' : 'transparent' }}
    >
      {id && <span style={{ ...T.codeS, color: 'var(--muted-fg)', width: 40, flexShrink: 0, ...(twoLine ? { paddingTop: 2 } : null) }}>{id}</span>}
      <span style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
        <span style={{ ...T.body, ...ONE_LINE_TEXT }}>{label}</span>
        {twoLine && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', ...ONE_LINE_TEXT }}>{twoLine}</span>}
      </span>
      {trailing}
    </a>
  );
}

function NavGroupTitle({ children }) {
  return <div style={{ ...overline(), padding: '16px 12px 8px' }}>{children}</div>;
}

// The F2 search, live: surface2, surface3 under the pointer, the fg ring and the focus outline while typing.
function SearchBox({ query, setQuery, onKeyDown, inputRef }) {
  const [hover, hoverOn] = useHover();
  const [focused, setFocused] = useState(false);
  const state = focused ? 'focused' : hover ? 'hover' : 'default';
  return (
    <label {...hoverOn} style={{ display: 'flex', alignItems: 'center', gap: 8, height: 'var(--search)', padding: '0 12px', boxSizing: 'border-box', borderRadius: 8, color: 'var(--fg)', cursor: 'text', ...SEARCH_LOOK[state], ...(focused ? FOCUS_OUTLINE : null) }}>
      <Icon name="search" size={16} />
      <input
        ref={inputRef}
        className="dv-search"
        value={query}
        placeholder="TV19, K34 или название"
        aria-label="Поиск по id и названию"
        spellCheck={false}
        onChange={(event) => setQuery(event.target.value)}
        onKeyDown={onKeyDown}
        onFocus={() => setFocused(true)}
        onBlur={() => setFocused(false)}
        style={{ flex: 1, minWidth: 0, border: 0, outline: 0, padding: 0, margin: 0, background: 'transparent', color: 'var(--fg)', ...FIELD_TEXT.text }}
      />
      {query && (
        <span role="button" aria-label="Очистить" title="Очистить" onMouseDown={(event) => event.preventDefault()} onClick={() => setQuery('')} style={{ display: 'flex', margin: '0 -4px', cursor: 'pointer' }}>
          <IconBtn icon="close" dense glyph={12} />
        </span>
      )}
    </label>
  );
}

// The K14 theme swatches, choosing the theme of the whole page.
function ThemeSwitch({ theme, setTheme }) {
  const [hover, setHover] = useState(null);
  const themeAt = (event) => {
    const swatch = event.target.closest('[role="radio"]');
    const found = swatch && THEMES.find((item) => item.name === swatch.getAttribute('aria-label'));
    return found ? found.id : null;
  };
  return (
    <div style={{ cursor: 'pointer' }} onMouseMove={(event) => setHover(themeAt(event))} onMouseLeave={() => setHover(null)} onClick={(event) => themeAt(event) && setTheme(themeAt(event))}>
      <ThemePicker selected={theme} hover={hover} spread />
    </div>
  );
}

// The K14 segmented control, choosing the frames' scale.
function ZoomSwitch({ zoom, setZoom }) {
  const [hover, setHover] = useState(null);
  const zoomAt = (event) => {
    const item = event.target.closest('[role="radio"]');
    return item ? ZOOMS[[...item.parentNode.children].indexOf(item)].id : null;
  };
  return (
    <div style={{ cursor: 'pointer' }} onMouseMove={(event) => setHover(zoomAt(event))} onMouseLeave={() => setHover(null)} onClick={(event) => zoomAt(event) && setZoom(zoomAt(event))}>
      <Segmented options={ZOOMS} selected={zoom} hover={hover} fill itemWidth={0} />
    </div>
  );
}

class RenderGuard extends React.Component {
  constructor(props) {
    super(props);
    this.state = { error: null };
  }
  static getDerivedStateFromError(error) {
    return { error };
  }
  render() {
    if (!this.state.error) return this.props.children;
    return (
      <div data-render-error={this.props.id} style={{ padding: 16, ...T.codeS, color: 'var(--danger-fg)', whiteSpace: 'pre-wrap' }}>
        {this.props.id}: {String(this.state.error && this.state.error.message)}
      </div>
    );
  }
}

// ── The side menu ──────────────────────────────────────────────────────────────────────────────────────────────

function Side({ model, area, current, theme, setTheme, zoom, setZoom, filter, setFilter }) {
  const [query, setQuery] = useState('');
  const [picked, setPicked] = useState(0);
  const inputRef = useRef(null);
  const results = useMemo(() => search(query, model.entries), [query, model]);
  useEffect(() => setPicked(0), [query]);
  useEffect(() => {
    const focusSearch = (event) => {
      const typing = /^(INPUT|TEXTAREA)$/.test(document.activeElement && document.activeElement.tagName);
      if ((event.key === '/' && !typing) || (event.key.toLowerCase() === 'k' && (event.ctrlKey || event.metaKey))) {
        event.preventDefault();
        inputRef.current.focus();
        inputRef.current.select();
      }
    };
    window.addEventListener('keydown', focusSearch);
    return () => window.removeEventListener('keydown', focusSearch);
  }, []);
  const open = (entry) => {
    const href = hrefOf(entry);
    if (href === location.hash) window.dispatchEvent(new HashChangeEvent('hashchange'));
    else location.href = href;
  };
  const onKeyDown = (event) => {
    if (event.key === 'ArrowDown') setPicked((index) => Math.min(index + 1, results.length - 1));
    else if (event.key === 'ArrowUp') setPicked((index) => Math.max(index - 1, 0));
    else if (event.key === 'Enter' && results[picked]) open(results[picked]);
    else if (event.key === 'Escape') setQuery('');
    else return;
    event.preventDefault();
  };
  const [backHover, backHoverOn] = useHover();

  return (
    <aside data-platform="desktop" style={{ position: 'fixed', left: 0, top: 0, bottom: 0, width: SIDE_WIDTH, display: 'flex', flexDirection: 'column', background: 'var(--surface)', boxShadow: 'inset -1px 0 0 var(--surface3)', zIndex: 2 }}>
      <div style={{ padding: '16px 16px 8px', display: 'flex', flexDirection: 'column', gap: 12 }}>
        <a href="#" title="Все разделы" style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', height: 32 }}>
          <glitch-art key={theme} art="logo" seed="3" height="16.4" animate="false" />
          <span style={overline()}>Дизайн</span>
        </a>
        {area && (
          <a href="#" {...backHoverOn}>
            <BtnSecondary label="Все разделы" icon="arrow_back" state={backHover ? 'hover' : 'calm'} block />
          </a>
        )}
        <SearchBox query={query} setQuery={setQuery} onKeyDown={onKeyDown} inputRef={inputRef} />
      </div>
      <nav style={{ flex: 1, overflowY: 'auto', padding: '0 8px 16px' }}>
        {query ? (
          <SearchResults results={results} picked={picked} area={area} open={open} />
        ) : area ? (
          <AreaMenu area={area} current={current} statuses={model.statuses} filter={filter} setFilter={setFilter} />
        ) : (
          <StartMenu model={model} />
        )}
      </nav>
      <div style={{ padding: 16, display: 'flex', flexDirection: 'column', gap: 12, boxShadow: 'inset 0 1px 0 var(--surface3)' }}>
        {area && (
          <React.Fragment>
            <span style={overline()}>Масштаб кадров</span>
            <ZoomSwitch zoom={zoom} setZoom={setZoom} />
          </React.Fragment>
        )}
        <span style={overline()}>Тема</span>
        <ThemeSwitch theme={theme} setTheme={setTheme} />
      </div>
    </aside>
  );
}

function SearchResults({ results, picked, area, open }) {
  if (!results.length) return <div style={{ ...T.body, color: 'var(--muted-fg)', padding: '16px 12px' }}>Ничего не нашлось</div>;
  return (
    <React.Fragment>
      <NavGroupTitle>Найдено{results.length === RESULTS_LIMIT ? ', первые ' + RESULTS_LIMIT : ': ' + results.length}</NavGroupTitle>
      {results.map((entry, index) => {
        const where = entry.area === area ? KIND_NAME[entry.kind] : `${KIND_NAME[entry.kind]}, ${entry.area.name}`;
        return (
          <NavRow
            key={entry.id}
            href={hrefOf(entry)}
            id={entry.kind === 'area' || entry.kind === 'row' ? null : entry.id}
            label={entry.title}
            title={entry.title}
            twoLine={where}
            current={index === picked}
            onClick={(event) => {
              event.preventDefault();
              open(entry);
            }}
          />
        );
      })}
    </React.Fragment>
  );
}

function StartMenu({ model }) {
  return (
    <React.Fragment>
      <NavGroupTitle>Разделы</NavGroupTitle>
      {model.areas.map((area) => (
        <NavRow
          key={area.id}
          href={'#' + area.id}
          label={area.name}
          trailing={<Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />}
        />
      ))}
      <NavGroupTitle>Страницы</NavGroupTitle>
      {window.DESIGN_PAGES.map((page) => (
        <NavRow key={page.href} href={encodeURI(page.href)} label={page.name} title={page.line} trailing={<Icon name="arrow_outward" size={12} color="var(--muted-fg)" />} />
      ))}
    </React.Fragment>
  );
}

function AreaMenu({ area, current, statuses, filter, setFilter }) {
  const ids = [...area.cards.map((card) => card.id), ...area.frames.map((frame) => frame.id)];
  const counts = { all: ids.length };
  ids.forEach((id) => {
    const kind = statusKind(statuses[id]);
    counts[kind] = (counts[kind] || 0) + 1;
  });
  STATUS_FILTERS.forEach((option) => (counts[option.id] = counts[option.id] || 0));
  const shown = (id) => statusPasses(filter, statuses[id]);
  const groups = cardGroups(area).map((group) => ({ ...group, cards: group.cards.filter((card) => shown(card.id)) }));
  return (
    <React.Fragment>
      <NavGroupTitle>Статус</NavGroupTitle>
      <StatusFilter counts={counts} filter={filter} setFilter={setFilter} />
      {groups.filter((group) => group.cards.length).map((group) => (
        <React.Fragment key={group.id}>
          <NavGroupTitle>{shortLabel(group.title)}</NavGroupTitle>
          {group.cards.map((card) => (
            <NavRow key={card.id} href={'#' + card.id} id={card.id} label={shortLabel(card.label)} title={card.label} current={current === card.id} />
          ))}
        </React.Fragment>
      ))}
      {filter === 'all' && area.flows.map((flow) => (
        <React.Fragment key={flow.id}>
          <NavGroupTitle>Шаги флоу {flow.id}</NavGroupTitle>
          {area.steps.filter((step) => step.flow === flow).map(({ id, step }) => (
            <NavRow key={id} href={'#' + id} id={step.n} label={step.name} current={current === id} />
          ))}
        </React.Fragment>
      ))}
      {area.rows.some((entry) => entry.row.frames.some((frame) => shown(frame.id))) && <NavGroupTitle>Кадры</NavGroupTitle>}
      {area.rows.map((entry) => {
        const runs = idRuns(entry.row.frames.filter((frame) => shown(frame.id)).map((frame) => frame.id));
        if (!runs.length) return null;
        return (
          <NavRow
            key={entry.id}
            href={'#' + entry.id}
            label={entry.title}
            title={`${entry.title}: ${runs.map((run) => run.label).join(', ')}`}
            twoLine={runs.map((run) => run.label).join(', ')}
            current={current === entry.id}
          />
        );
      })}
    </React.Fragment>
  );
}

Object.assign(window.DesignViews, {
  useHover, overline, IdChip, StatusChip, RenderGuard, Side,
});
