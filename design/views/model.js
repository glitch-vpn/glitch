// Views · the model of the design's views: the areas read with the flows and the K-cards' labels, the addresses
// they answer to, the search over them, and how a view loads its files. Plain JavaScript, run before views/menu.jsx
// and views/viewer.jsx, which read it from window.DesignViews.

const PAGE = 'Cross-platform app.dc.html';
const PAGE_URL = encodeURI(PAGE);
const SOURCE = './cross-platform/';
const SIDE_WIDTH = 280;
const THEME_KEY = 'glitch-design-theme';
const ZOOM_KEY = 'glitch-design-zoom';
const STATUS_KEY = 'glitch-design-status';
const ZOOMS = [
  { id: '0.5', label: '50%' },
  { id: '0.75', label: '75%' },
  { id: '1', label: '100%' },
];
const RESULTS_LIMIT = 80;
const KIND_RANK = { card: 0, area: 1, step: 2, row: 3, frame: 4 };
const KIND_NAME = { card: 'карточка', area: 'раздел', step: 'шаг', row: 'ряд кадров', frame: 'кадр' };

// ── Status ─────────────────────────────────────────────────────────────────────────────────────────────────────

// A card's or a frame's status, as design/cross-platform/README.md, *Status*, writes it: `proposal [B-NNNN]`,
// `approved YYYY-MM-DD B-NNNN` or `built <golden>`. tool/design/design_index.py reads the same grammar. A status
// that does not read is unmarked, as no status is: neither ever reads as approved.
const STATUS_GRAMMAR = {
  proposal: /^proposal(?: (B-\d{4}))?$/,
  approved: /^approved (\d{4}-\d{2}-\d{2}) (B-\d{4})$/,
  built: /^built (\S.*)$/,
};
const STATUS_FILTERS = [
  { id: 'all', label: 'все' },
  { id: 'proposal', label: 'предложение' },
  { id: 'approved', label: 'одобрено' },
  { id: 'built', label: 'в коде' },
  { id: 'none', label: 'без статуса' },
];
const STATUS_NAME = Object.fromEntries(STATUS_FILTERS.map((filter) => [filter.id, filter.label]));

function parseStatus(text, owner) {
  if (text == null) return null;
  const value = String(text).trim();
  for (const kind of Object.keys(STATUS_GRAMMAR)) {
    const match = value.match(STATUS_GRAMMAR[kind]);
    if (!match) continue;
    if (kind === 'proposal') return { kind, card: match[1] || null, text: value };
    if (kind === 'approved') return { kind, date: match[1], card: match[2], text: value };
    return { kind, golden: match[1], text: value };
  }
  console.warn(`${owner}: status «${value}» does not read; shown as unmarked`);
  return null;
}

// A card's status is the `Status:` line under the title of the .rules.md beside the file that registers it.
function statusOfRules(text, owner) {
  for (const line of text.split(/\r?\n/)) {
    if (line.startsWith('## ')) break;
    const match = line.match(/^Status: (.*)$/);
    if (match) return parseStatus(match[1], owner);
  }
  return null;
}

const statusKind = (status) => (status ? status.kind : 'none');
const statusPasses = (filter, status) => filter === 'all' || statusKind(status) === filter;

// Browser storage holds only this viewer's own choices, the theme and the frames' scale; it may be missing.
const stored = {
  get(key) {
    try {
      return window.localStorage.getItem(key);
    } catch (error) {
      return null;
    }
  },
  set(key, value) {
    try {
      window.localStorage.setItem(key, value);
    } catch (error) {
      // A private window keeps no storage; the choice lasts until the page closes.
    }
  },
};

// ── Loading ────────────────────────────────────────────────────────────────────────────────────────────────────

async function fetchText(path) {
  const response = await fetch(path, { cache: 'no-store' });
  if (!response.ok) throw new Error(path + ': ' + response.status);
  return response.text();
}

// The file that registered each card, by id: its rules, and so its status, are in the .rules.md beside it.
const cardFiles = {};
const registeredCards = () => Object.keys((window.XP && window.XP.specs) || {});

// Each file runs in a scope of its own and publishes on window what others read, as the full page runs them.
function runFile(path, source) {
  const code = path.endsWith('.jsx') ? Babel.transform(source, { filename: path, presets: ['react', 'typescript'] }).code : source;
  const before = new Set(registeredCards());
  new Function('React', 'module', 'exports', 'require', code)(React, { exports: {} }, {}, () => ({}));
  registeredCards().forEach((id) => before.has(id) || (cardFiles[id] = path));
}

async function runFiles(paths) {
  const sources = await Promise.all(paths.map((path) => fetchText(SOURCE + path)));
  paths.forEach((path, index) => runFile(path, sources[index]));
}

// The statuses of the cards a view has run, read from their rules into model.statuses.
async function readCardStatuses(model, cards) {
  await Promise.all(cards.map(async (card) => {
    const file = cardFiles[card.id];
    if (!file) return;
    try {
      model.statuses[card.id] = statusOfRules(await fetchText(SOURCE + file.replace(/\.jsx$/, '.rules.md')), card.id);
    } catch (error) {
      model.statuses[card.id] = null;
    }
  }));
}

// What the views read from the full page: its token block, the K-cards' labels and the order its files load in.
function readPage(page) {
  const css = page.match(/<style>([\s\S]*?)<\/style>/)[1].replace(/html,body\{[^}]*\}/, '').replace(/a(:hover)?\{color:[^}]*\}/g, '');
  const labels = {};
  for (const match of page.matchAll(/\{ id: '(K\d+)', label: '((?:[^'\\]|\\.)*)'/g)) labels[match[1]] = match[2].replace(/\\'/g, "'");
  const order = page.match(/component-from-global-scope="XpScreen" from="([^"]+)"/)[1].trim().split(/\s+/).map((path) => path.replace(/^\.\/cross-platform\//, ''));
  return { css, labels, order };
}

// ── The model: areas, their sections and the search's entries ──────────────────────────────────────────────────

const cardNumber = (id) => +id.slice(1);
const wordsIn = (name, words) => [].concat(words).some((word) => name.includes(word));
const rowPicked = (pick, name) => (pick.with ? wordsIn(name, pick.with) : true) && (pick.without ? !wordsIn(name, pick.without) : true);
const capitalized = (text) => text.charAt(0).toUpperCase() + text.slice(1);
const shortLabel = (label) => capitalized(label.split(' — ')[0].replace(/^Android TV: /, ''));

function buildModel(labels) {
  const flows = (window.XP && window.XP.flows) || {};
  const allCards = Object.keys(labels).sort((a, b) => cardNumber(a) - cardNumber(b));
  const areas = window.DESIGN_AREAS.map((spec) => {
    const area = { ...spec, cards: (spec.cards === 'all' ? allCards : spec.cards).map((id) => ({ id, label: labels[id] || '' })) };
    area.rows = [];
    for (const pick of spec.rows) {
      const flow = flows[pick.flow];
      if (!flow) continue;
      flow.rows.forEach((row) => {
        if (!rowPicked(pick, row.name)) return;
        const title = pick.title || (pick.prefix || '') + capitalized(row.name.replace(area.name + ' · ', ''));
        area.rows.push({ id: `${area.id}-row-${area.rows.length + 1}`, flow, row, title });
      });
    }
    area.frames = area.rows.flatMap((entry) => entry.row.frames);
    // A flow's steps belong to the area that holds the flow whole, not a few of its rows.
    area.flows = spec.rows.filter((pick) => !pick.with && !pick.without && flows[pick.flow]).map((pick) => flows[pick.flow]);
    area.steps = area.flows.flatMap((flow) => flow.steps.map((step) => ({ id: `${flow.id}-${step.n}`, flow, step })));
    return area;
  });

  // The frames' statuses are their flow entries'; the cards' are added once a view has run its files.
  const statuses = {};
  areas.forEach((area) => area.frames.forEach((frame) => {
    statuses[frame.id] = parseStatus(frame.status, frame.id);
  }));

  const entries = [];
  const byId = {};
  const add = (entry) => {
    if (byId[entry.id]) return;
    byId[entry.id] = entry;
    entries.push(entry);
  };
  for (const area of areas) {
    add({ id: area.id, title: area.name, text: area.line, kind: 'area', area });
    area.cards.forEach((card) => add({ id: card.id, title: card.label, kind: 'card', area }));
    area.steps.forEach(({ id, flow, step }) => add({ id, title: `${flow.name}: ${step.name}`, text: step.rule, kind: 'step', area }));
    area.rows.forEach((entry) => add({ id: entry.id, title: entry.title, text: entry.row.note, kind: 'row', area }));
    area.frames.forEach((frame) => add({ id: frame.id, title: frame.label, kind: 'frame', area }));
    // The headings of a view's cards and steps are addresses too, though the search does not list them.
    [`${area.id}-cards`, ...area.flows.map((flow) => `${area.id}-steps-${flow.id}`)].forEach((id) => {
      byId[id] = byId[id] || { id, title: id, kind: 'section', area };
    });
  }
  return { areas, entries, byId, statuses, areaById: Object.fromEntries(areas.map((area) => [area.id, area])) };
}

const hrefOf = (entry) => '#' + entry.id;

function routeOf(hash, model) {
  const id = decodeURIComponent(hash.replace(/^#/, ''));
  if (!id) return { area: null, target: null };
  const entry = model.byId[id];
  if (!entry) return { area: null, target: null };
  return { area: entry.area, target: entry.kind === 'area' ? null : id, entry };
}

function search(query, entries) {
  const needle = query.trim().toLowerCase();
  if (!needle) return [];
  const found = [];
  entries.forEach((entry, order) => {
    const id = entry.id.toLowerCase();
    const score = id === needle ? 0 : id.startsWith(needle) ? 1 : entry.title.toLowerCase().includes(needle) ? 2 : (entry.text || '').toLowerCase().includes(needle) ? 3 : -1;
    if (score >= 0) found.push({ entry, score, order });
  });
  found.sort((a, b) => a.score - b.score || KIND_RANK[a.entry.kind] - KIND_RANK[b.entry.kind] || a.order - b.order);
  return found.slice(0, RESULTS_LIMIT).map((hit) => hit.entry);
}

// Ids as runs of one prefix: TV1–TV7, TV18, TV20–TV22.
function idRuns(ids) {
  const prefixes = [];
  const numbers = {};
  for (const id of ids) {
    const match = id.match(/^([A-Z]+)(\d+)$/);
    if (!match) continue;
    if (!numbers[match[1]]) {
      numbers[match[1]] = new Set();
      prefixes.push(match[1]);
    }
    numbers[match[1]].add(+match[2]);
  }
  const runs = [];
  for (const prefix of prefixes) {
    const sorted = [...numbers[prefix]].sort((a, b) => a - b);
    let start = sorted[0];
    sorted.forEach((n, i) => {
      if (sorted[i + 1] === n + 1) return;
      runs.push({ first: prefix + start, label: start === n ? prefix + n : `${prefix}${start}–${prefix}${n}` });
      start = sorted[i + 1];
    });
  }
  return runs;
}

window.DesignViews = {
  PAGE, PAGE_URL, SOURCE, SIDE_WIDTH, THEME_KEY, ZOOM_KEY, STATUS_KEY, ZOOMS, RESULTS_LIMIT, KIND_RANK, KIND_NAME,
  STATUS_FILTERS, STATUS_NAME, stored, parseStatus, statusOfRules, statusKind, statusPasses, fetchText, runFile,
  runFiles, readCardStatuses, readPage, cardNumber, wordsIn, rowPicked, capitalized, shortLabel, buildModel, hrefOf,
  routeOf, search, idRuns,
};
