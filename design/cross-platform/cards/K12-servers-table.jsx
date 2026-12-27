// Area: servers | K12 · The advanced servers table: a server line and its actions, the Auto line, the Automatic chip, a group's
// head, Favourites, a provider's group, the table's body. Its rules: K12-servers-table.rules.md.

// The desktop's 32 grid: a server line and Auto 32 (K39), a group's head 40.
const TABLE_ROW = 32;
const GROUP_HEAD = 40;

// The Server through Updated columns as one cell, for the rename field.
const RENAME_SPAN = SERVER_COLUMN + PING_COLUMN + PROTOCOL_COLUMN + UPDATED_COLUMN + 3 * TABLE_GAP;

// The actions cell of a server line (B-0471, B-0472), TABLE_ACTIONS wide on every line so the columns never move:
// the favourite, a dense F1 icon-btn · toggle 24, and 8 after it the ⋮ of the server's options (serverMenu). Both show
// while the line is lit — under the pointer, in keyboard focus, while its menu is open — and a favourite's filled star
// stays at rest. A right click on the line opens the same menu. Auto's cell is empty.
function TableActions({ favourite = false, own = false, lit = false, menuOpen = false }) {
  const shown = lit || menuOpen;
  return (
    <span style={{ width: TABLE_ACTIONS, flexShrink: 0, display: 'flex', alignItems: 'center', gap: 8 }}>
      {shown || favourite ? <IconBtnToggle dense on={favourite} lit={shown} /> : <span style={{ width: 'var(--icon-btn-dense)', flexShrink: 0 }} />}
      {shown && <Menu items={serverMenu({ favourite, own })} open={menuOpen} anchor={RIGHT_EDGE} />}
    </span>
  );
}

const EMPTY_ACTIONS = <span style={{ width: TABLE_ACTIONS, flexShrink: 0 }} />;

// One line of the servers table: padding 0 16 0 8, gap 24, radius 12, no ring at rest. Every column,
// the actions cell that every line keeps included, holds the head's width; the server cell gives way only
// where the head's does. `spanned` takes the Server through Updated columns in their place (rename).
// `pinging`: the one-server ping runs, the F1 loader at the ping column's right edge.
// `protocolWidth`: the Protocol column's width where a K8 specimen draws it wider than TABLE_COLUMNS (approved 2026-12-07, B-0675).
function TableLine({ height, state = 'default', selected = false, server, ping, pinging = false, protocol, protocolWidth = PROTOCOL_COLUMN, updated, spanned, actions = EMPTY_ACTIONS }) {
  if (spanned) {
    return (
      <div style={{ height, boxSizing: 'border-box', padding: '0 16px 0 8px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: TABLE_GAP, flexShrink: 0, color: 'var(--fg)', ...rowLook(state, selected, TABLE_TINT) }}>
        <div style={{ flex: `0 1 ${RENAME_SPAN}px`, minWidth: 0, display: 'flex', alignItems: 'center', gap: 8 }}>{spanned}</div>
        {actions}
      </div>
    );
  }
  return (
    <div
      style={{
        height,
        boxSizing: 'border-box',
        padding: '0 16px 0 8px',
        borderRadius: 12,
        display: 'flex',
        alignItems: 'center',
        gap: TABLE_GAP,
        flexShrink: 0,
        color: 'var(--fg)',
        ...rowLook(state, selected, TABLE_TINT),
      }}
    >
      <div style={{ flex: `0 1 ${SERVER_COLUMN}px`, minWidth: 0, display: 'flex', alignItems: 'center', gap: 8 }}>{server}</div>
      {pinging ? (
        <span style={{ width: PING_COLUMN, flexShrink: 0, display: 'flex', justifyContent: 'flex-end' }}>
          <Loader bars={3} />
        </span>
      ) : (
        <Ping ms={ping} unit={false} style={{ width: PING_COLUMN, textAlign: 'right' }} />
      )}
      <span style={{ width: protocolWidth, flexShrink: 0, display: 'flex', minWidth: 0 }}>
        <ProtocolLine {...protocol} compact />
      </span>
      <span style={{ ...T.codeS, width: UPDATED_COLUMN, flexShrink: 0, textAlign: 'right', color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{updated}</span>
      {actions}
    </div>
  );
}

// K12 — a server line, 32: flag 16, gap 8, the name in row-title, and at the end its actions (TableActions).
// `options` marks a server of the user's own, whose menu adds Rename and Share. `provider` follows the name, 8 after
// it in body-s muted-fg, in Favourites, which gathers several providers' servers; it gives way before the name.
// `rename`: the F2 rename field after the flag spans the Server through Updated columns, so a long name is never
// edited in the narrow Server column.
function TableRow({ flag = 'nl', name, provider, ping, protocol, protocolWidth, updated, state, selected, options = false, rename = false, menuOpen = false, favourite = false, pinging = false }) {
  const actions = <TableActions favourite={favourite} own={options} lit={state === 'hover' || state === 'pressed'} menuOpen={menuOpen} />;
  if (rename) {
    const spanned = (
      <>
        <Flag code={flag} />
        <RowRename value={name} />
      </>
    );
    return <TableLine height={TABLE_ROW} state={state} selected={selected} spanned={spanned} actions={actions} />;
  }
  const server = (
    <>
      <Flag code={flag} />
      <span style={ROW_TITLE}>{name}</span>
      {provider && <span style={{ ...ROW_META, flexShrink: 100 }}>{provider}</span>}
    </>
  );
  return <TableLine height={TABLE_ROW} state={state} selected={selected} server={server} ping={ping} pinging={pinging} protocol={protocol} protocolWidth={protocolWidth} updated={updated} actions={actions} />;
}

// Single-line Auto row (K39). The ping, protocol and action slots align with server rows.
function TableAutoRow({ ping = 1200, protocol = { transport: 'vless', network: 'xhttp' }, state, selected }) {
  const server = (
    <>
      <Icon name="vpn_lock" size={16} />
      <span style={ROW_TITLE}>Auto</span>
    </>
  );
  return <TableLine height={TABLE_ROW} state={state} selected={selected} server={server} ping={ping} protocol={protocol} updated="-" />;
}

const CHIP_LOOK = {
  default: { background: 'var(--bg)', boxShadow: ring('var(--strong-muted)'), color: 'var(--strong-muted)' },
  hover: { background: 'var(--surface)', boxShadow: ring('var(--strong-muted)'), color: 'var(--strong-muted)' },
  pressed: { background: PICKED.fill, boxShadow: ring('var(--strong-muted)'), color: 'var(--strong-muted)' },
  selected: { background: PICKED.fill, boxShadow: ring(PICKED.ring), color: PICKED.text },
};

// K12 — the «Automatic» chip: 24, radius 8, padding 0 8, label-s. selected: the tunnel follows this
// group's balancer.
function AutoChip({ state = 'default' }) {
  return (
    <span style={{ height: 24, boxSizing: 'border-box', padding: '0 8px', borderRadius: 8, display: 'inline-flex', alignItems: 'center', flexShrink: 0, ...T.labelS, whiteSpace: 'nowrap', ...CHIP_LOOK[state] }}>
      Automatic
    </span>
  );
}

// K12 — a group header, 40: the chevron 12 in 32, the name (label, strong-muted) and its count (body-s),
// a 1px border rule over the rest, reset (refresh the subscription now, a subscription's group only;
// the loader while the fetch runs) and pulse (measure the group's pings), F1 ghost icon-btns 28, the
// chip and ⋮; gap 12. `pinging`: the group's Ping all runs and pulse is F1's stop, the gauge at the group's share,
// tooltip «Stop ping, 1,800 of 4,241», which ends it (K8, proposal #725); `pingState` is the stop's own state.
// `geoFiles`: the provider's geo files are coming or did not come (K4's GeoFilesNote), in the count's place, a long
// name giving way to it. `waiting`: a subscription with no servers yet: `count` is when it was last tried, and there is
// nothing to ping or balance.
function GroupHeader({ name, count, expanded = true, chip = 'default', mine = false, menuOpen = false, refreshing = false, pinging = false, pingState = 'calm', geoFiles, waiting = false, held = false }) {
  return (
    <div style={{ height: GROUP_HEAD, boxSizing: 'border-box', padding: '0 16px 0 0', display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0, color: 'var(--fg)' }}>
      <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name={expanded ? 'keyboard_arrow_down' : 'arrow_forward_ios'} size={12} />
      </span>
      <span style={{ ...T.label, color: 'var(--strong-muted)', whiteSpace: 'nowrap', ...(geoFiles ? { minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis' } : null) }}>{name}</span>
      {geoFiles ? <GeoFilesNote state={geoFiles} /> : <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{count}</span>}
      <span style={{ flex: 1, minWidth: 0, height: 1, background: 'var(--border)' }} />
      {!mine && !held && <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />}
      {!waiting && <IconBtn icon="pulse" stop={pinging} state={pingState} />}
      {!waiting && <AutoChip state={chip} />}
      <Menu items={mine ? MENUS.myConfig : MENUS.provider} open={menuOpen} anchor={RIGHT_EDGE} />
    </div>
  );
}

// K12 — Favourites (B-0471), the group after Auto: the servers a user starred, each with its provider after the name,
// since they come from several. Its head is a group's without what belongs to a provider: no reset (nothing to
// refresh) and no ⋮; pulse pings them, tooltip «Ping all». Favourites has an Auto like a provider's, over its servers,
// and the table chooses a group's Auto by its Automatic chip, so the head carries the chip (`chip` 'selected' while
// the tunnel follows it). The ⋮'s slot stays empty, so its pulse and chip stand in the providers' columns. A line unstarred here (`unmarked`) keeps its place with the outline star until Home is left or the
// group is folded, so the lines under the pointer do not move and the same star undoes it.
function FavouritesGroup({ rows = FAVOURITE_TABLE_ROWS, expanded = true, chip = 'default', pinging = false }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <div style={{ height: GROUP_HEAD, boxSizing: 'border-box', padding: '0 16px 0 0', display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0, color: 'var(--fg)' }}>
        <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name={expanded ? 'keyboard_arrow_down' : 'arrow_forward_ios'} size={12} />
        </span>
        <span style={{ ...T.label, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>Favourites</span>
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{serverCount(rows.length)}</span>
        <span style={{ flex: 1, minWidth: 0, height: 1, background: 'var(--border)' }} />
        <IconBtn icon="pulse" stop={pinging} />
        <AutoChip state={chip} />
        <span style={{ width: MENU_ANCHOR_BOX, flexShrink: 0 }} />
      </div>
      {expanded && rows.map((r) => <TableRow key={r.name} {...r} favourite={!r.unmarked} />)}
    </div>
  );
}

// K12 — a provider group: the header and, expanded, its 32 lines. The group the connection runs
// through is told by its selected chip alone: the group itself takes no fill or ring. `waiting`: its Ping all runs —
// the header's stop, and the lines it names, not measured yet, keep the loader at the ping column's edge.
function TableGroup({ name, count, expanded = true, chip = 'default', mine = false, rows = [], menuOpen = false, refreshing = false, waiting = null, geoFiles }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <GroupHeader name={name} count={count} expanded={expanded} chip={chip} mine={mine} menuOpen={menuOpen} refreshing={refreshing} pinging={Boolean(waiting)} geoFiles={geoFiles} />
      {expanded && rows.map((r) => <TableRow key={r.name} options={mine} {...r} pinging={Boolean(r.pinging || (waiting && waiting.includes(r.name)))} />)}
    </div>
  );
}

const UNENCRYPTED_ROW = TABLE_GROUPS.flatMap((g) => g.rows).find((r) => r.protocol.unencrypted);

const GROUP_GAP = 8;

// K12 — the table under ServersTableHead: the Auto line, Favourites, then the groups, gap 8. `inUse` names the
// group the connection runs through, Favourites too; `collapsed` lists the groups drawn as their header only. `favourites`: the
// Favourites group's lines, null to leave it out of a specimen.
function ServersTableBody({ groups = TABLE_GROUPS, inUse = null, collapsed = [], autoSelected = false, favourites = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: GROUP_GAP, minWidth: 0 }}>
      <TableAutoRow selected={autoSelected} />
      {favourites && <FavouritesGroup rows={favourites} expanded={!collapsed.includes(FAVOURITES)} chip={inUse === FAVOURITES ? 'selected' : 'default'} />}
      {groups.map((g) => (
        <TableGroup key={g.name} {...g} chip={inUse === g.name ? 'selected' : 'default'} expanded={!collapsed.includes(g.name)} />
      ))}
    </div>
  );
}

// K12 — the body scrolled into a group: the group's head holds at the top on bg, right under the columns' names, and its lines
// run under it, `from` being the first one in sight. `pushed` is how far the next group's head has pushed it up, the
// groups' gap between the two. `folded`: the group folded from there — its head stays where it was, and what follows comes
// up to it. Auto and the groups before it are above, out of sight.
function PinnedTableBody({ groups, pinned, from = 0, pushed = 0, folded = false, inUse = null }) {
  const at = groups.findIndex((g) => g.name === pinned);
  const chip = (g) => (inUse === g.name ? 'selected' : 'default');
  const { rows, waiting, ...head } = groups[at];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: GROUP_GAP, minWidth: 0, marginTop: -pushed }}>
      <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
        <div style={{ background: 'var(--bg)' }}><GroupHeader {...head} expanded={!folded} chip={chip(groups[at])} /></div>
        {!folded && rows.slice(from).map((r) => <TableRow key={r.name} {...r} />)}
      </div>
      {groups.slice(at + 1).map((g) => <TableGroup key={g.name} {...g} chip={chip(g)} />)}
    </div>
  );
}

const TABLE_STATES = ['default', 'hover', 'pressed'];
const SAMPLE_ROW = { name: 'Amsterdam 1', ping: 1200, protocol: { transport: 'vless', network: 'xhttp' }, updated: '12.08.2026' };

XP.specs.K12 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="servers-table · 672 · after Auto — Favourites, then My own servers and the groups in the order they were added; StreamGuard is connected">
        <Stage platform="desktop" width={672} padding={12} style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <ServersToolbar />
          <ServersTableHead />
          <ServersTableBody groups={[OWN_TABLE_GROUP, ...TABLE_GROUPS]} inUse="StreamGuard VPN" collapsed={['PrivacyLink']} favourites={FAVOURITE_TABLE_ROWS} />
        </Stage>
      </Specimen>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <SpecGrid
          columns={['Automatic']}
          labelWidth={80}
          rows={['default', 'hover', 'pressed', 'selected'].map((s) => specRow(s, <Stage padding={12}><AutoChip state={s} /></Stage>))}
        />
        <SpecGrid
          columns={['group header · 648']}
          labelWidth={80}
          rows={[
            specRow('Favourites', serverTableStage(<FavouritesGroup expanded={false} />)),
            specRow('Favourites · in use', serverTableStage(<FavouritesGroup expanded={false} chip="selected" />)),
            specRow('Favourites · the server is selected here', serverTableStage(<FavouritesGroup rows={FAVOURITE_TABLE_ROWS.slice(0, 2).map((r, i) => (i === 1 ? { ...r, selected: true } : r))} />)),
            specRow('expanded', serverTableStage(<GroupHeader name="SecureNet Pro" count="30 servers" />)),
            specRow('collapsed', serverTableStage(<GroupHeader name="PrivacyLink" count="35 servers" expanded={false} />)),
            specRow('in use', serverTableStage(<GroupHeader name="StreamGuard VPN" count="50 servers" chip="selected" />)),
            specRow('refreshing', serverTableStage(<GroupHeader name="SecureNet Pro" count="30 servers" refreshing />)),
            specRow('Ping all runs', serverTableStage(<GroupHeader name="SecureNet Pro" count="30 servers" pinging />)),
            specRow('runs · hover', serverTableStage(<GroupHeader name="SecureNet Pro" count="30 servers" pinging pingState="hover" />)),
            specRow('runs · the lines', serverTableStage(<TableGroup {...TABLE_GROUPS[0]} waiting={TABLE_GROUPS[0].rows.slice(2).map((r) => r.name)} />)),
            specRow('my own servers', serverTableStage(<GroupHeader name="My own servers" count="2 servers" mine />)),
          ]}
        />
      </div>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['row · 32']}
        labelWidth={96}
        rows={[
          ...TABLE_STATES.map((s) => specRow(s, serverTableStage(<TableRow {...SAMPLE_ROW} state={s} />))),
          specRow('selected', serverTableStage(<TableRow {...SAMPLE_ROW} selected />)),
          specRow('favourite', serverTableStage(<TableRow {...SAMPLE_ROW} favourite />)),
          specRow('favourite · hover', serverTableStage(<TableRow {...SAMPLE_ROW} favourite state="hover" />)),
          specRow('Check ping', serverTableStage(<TableRow {...SAMPLE_ROW} pinging />)),
          specRow('in Favourites', serverTableStage(<TableRow {...FAVOURITE_TABLE_ROWS[0]} favourite />)),
          specRow('unencrypted', serverTableStage(<TableRow {...UNENCRYPTED_ROW} />)),
          specRow('rename', serverTableStage(<TableRow {...SAMPLE_ROW} options rename />)),
        ]}
      />
      <SpecGrid
        columns={['Auto · 32']}
        labelWidth={96}
        rows={[...TABLE_STATES.map((s) => specRow(s, serverTableStage(<TableAutoRow state={s} />))), specRow('selected', serverTableStage(<TableAutoRow selected />))]}
      />
    </div>
    <SpecGrid
      columns={['header · the edge handle']}
      labelWidth={96}
      rows={[
        specRow('rest', serverTableStage(<ServersTableHead />)),
        specRow('hover', serverTableStage(<ServersTableHead handle={{ column: 'Protocol', state: 'hover' }} />)),
        specRow('drag', serverTableStage(<ServersTableHead handle={{ column: 'Protocol', state: 'drag' }} />)),
      ]}
    />
    <SpecRules columns={4} rules={rulesFrom('cards/K12-servers-table.rules.md')} />
  </Spec>
);

Object.assign(window, {
  UNENCRYPTED_ROW,
  TableRow,
  TableAutoRow,
  AutoChip,
  GroupHeader,
  FavouritesGroup,
  TableGroup,
  ServersTableBody,
  PinnedTableBody,
});
