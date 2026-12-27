// Area: servers | K42 · Home with Play: the round Play button beside the bottom navigation, the connection's status and the
// chosen server at the top of the page, the countries as a strip, the provider chosen in the phone's head through a sheet
// (q44, C) and the desktop's providers as a tree (q45, A), the search (q49), and the Settings row that switches this Home
// on. Its rules: K42-play-home.rules.md. The page built from these parts is K42-play-home-pages.jsx.

// ── K42: the bar ──

// The phone's bottom bar with Play: the F5 pill and the button 12 apart, the two centred together in the 120 container,
// on every tab — the pill stands in one place whichever tab is open. `narrow` is a screen where the pill, the 12 and the
// button do not fit between the 16 sides: the pill keeps the bar's centre alone and the button floats over the page at
// the bar's right end, 16 from the screen's edge and 16 over the pill's top (the person's sketch). The app measures the
// pill, whose width the language and the font scale set; in English at 100 % the row needs 310, so the button floats only
// on a narrower screen, in a longer language (Turkish needs 336) or at a large font scale.
// `floating` lays the bar over the bottom of the scrolling page, as MobileNav does.
const PLAY_BAR_GAP = 12;
const PLAY_FLOAT_GAP = 16;

function PlayBar({ active = 'home', play = 'disconnected', disabled = false, narrow = false, floating = false, pressed = false }) {
  const button = <PlayBtn state={play} disabled={disabled} pressed={pressed} />;
  return (
    <div
      style={{
        position: floating ? 'absolute' : 'relative',
        left: 0,
        bottom: 0,
        width: '100%',
        height: MOBILE_NAV_AREA,
        boxSizing: 'border-box',
        padding: 'var(--spacing-xl) var(--spacing-md)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: PLAY_BAR_GAP,
        flexShrink: 0,
        zIndex: 5,
      }}
    >
      <BottomNav active={active} />
      {narrow ? <div style={{ position: 'absolute', right: 'var(--spacing-md)', top: `calc(var(--spacing-xl) - ${PLAY_FLOAT_GAP + PLAY}px)` }}>{button}</div> : button}
    </div>
  );
}

// ── K42: the status at the top ──

// What Play acts on, at the very top of the page under the top bar: the status in body-s (danger after an error), the
// session's timer in code-s green while connected and, at the line's right end, the traffic as K9 writes it; under it the
// chosen server — the flag 24 × 16 and the name in headline, one line with an ellipsis (F7). Unlike K9 the name stands in
// every state, idle too: the select-server button that named the choice is gone, and Play needs to say what it connects.
// Under Auto, before the core names the node, the flag's slot holds vpn_lock 16 and the line is the pool («Balancing across
// 30 servers»). On a phone and a tablet the block is a band on surface under the header, a line of its own
// under it (`look` band, #1241); `card` is the look weighed against it and `plain` the desktop's, on the page. `layout` desktop puts Play at the left of the two lines (the desktop has no bottom bar) and leaves the timer
// to the K4 bar, as K9 does there. Reconnecting — the link dropped and the core is bringing it back — keeps the session's
// timer in muted-fg, not green: the session goes on, but nothing passes until the link is back. `traffic` false leaves the
// traffic out on a phone under 340, where it would run into the side padding; Info has it. `mode` proxy or system (K15):
// K9's words, and on the phone the address takes the traffic's room too. `wraps`: the status and the time do not fit one
// line, so the time goes under the status, at the left edge, and neither is cut; the traffic has already left.
// `killSwitch`: the kill switch holds traffic (K15). Not connected or after an error its line stands on the status line, 16
// after the state, as in the K5 details, in room that is empty whenever nothing is connected; where the two do not fit it goes
// under the state. `cause`: why there is no VPN (K9-status-cause.jsx): its title in the server's name's line, the name
// after the state, the step at the block's right end, or under the title where the block `wraps`. `server` false is a page with no servers, which has the block only for that line.
// The band's upper line is the top bar's own, which the pages' MobileHeader leaves out.
const STATUS_LOOK = {
  plain: {},
  band: { background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border), inset 0 -1px 0 0 var(--border)' },
  card: { background: 'var(--surface)', borderRadius: 'var(--round-card)', margin: '12px var(--spacing-md)' },
};
const PLAY_STATUS_WORD = { ...STATUS_WORD, disconnecting: 'Disconnecting' };

function PlayStatusHead({ layout = 'phone', state = 'disconnected', flag = 'nl', name = 'Amsterdam 1', balancing = false, duration = '23m 58s', down = '4.2 MB', up = '429.1 KB', traffic = true, play, padding, mode = 'vpn', wraps = false, killSwitch = false, server = true, cause, word, look = layout === 'desktop' ? 'plain' : 'band' }) {
  const why = causeOf(cause);
  const holds = killSwitch && (state === 'disconnected' || state === 'error');
  const desktop = layout === 'desktop';
  const connected = state === 'connected' || state === 'switching';
  const showsTraffic = connected && !desktop && traffic && !wraps && mode === 'vpn';
  const lines = (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
      <div style={{ minHeight: 16, display: 'flex', alignItems: 'center', gap: holds ? '4px 16px' : '4px 8px', ...(wraps || holds ? { flexWrap: 'wrap' } : { whiteSpace: 'nowrap' }) }}>
        <span style={{ ...T.bodyS, color: state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)', display: 'flex', alignItems: 'center', gap: '4px 8px', flexWrap: wraps ? 'wrap' : undefined }}>
          <StatusWords state={state} mode={mode} word={word || causeWord(state, cause) || PLAY_STATUS_WORD[state]} />
        </span>
        {(connected || (state === 'reconnecting' && !why)) && !desktop && <span style={{ ...T.codeS, color: connected ? 'var(--accent-green-fg)' : 'var(--muted-fg)' }}>{duration}</span>}
        {holds && <KillSwitchNote wraps />}
        {why && !holds && !wraps && (<span style={{ ...T.bodyS, marginLeft: 8, color: 'var(--strong-muted)', minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis' }}>{name}</span>)}
        {!wraps && !holds && <span style={{ flex: 1 }} />}
        {showsTraffic && (
          <span style={{ display: 'flex', alignItems: 'center', gap: 16, ...T.codeS, color: 'var(--strong-muted)' }}>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_downward" size={12} />
              {down}
            </span>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_upward" size={12} />
              {up}
            </span>
          </span>
        )}
      </div>
      {why && <div style={{ minHeight: 28, display: 'flex', alignItems: 'center' }}><CauseTitle cause={why} /></div>}
      {why && wraps && why.step && !why.listed && <div style={{ paddingTop: 4, display: 'flex' }}><CauseStep cause={why} size={desktop ? undefined : 'compact'} /></div>}
      {!why && server && <div style={{ height: 28, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        {balancing ? (
          <span style={{ width: 24, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
            <Icon name="vpn_lock" size={16} />
          </span>
        ) : (
          <Flag code={flag} width={24} />
        )}
        <span style={{ ...T.headline, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{balancing === true ? 'Balancing across 30 servers' : balancing || name}</span>
      </div>}
    </div>
  );
  return (
    <div style={{ ...STATUS_LOOK[look], boxSizing: 'border-box', padding: padding ?? (desktop ? 0 : look === 'card' ? 'var(--spacing-sm)' : '12px var(--spacing-md)'), display: 'flex', alignItems: 'center', gap: 'var(--spacing-md)', flexShrink: 0, minWidth: 0 }}>
      {desktop && play && <PlayBtn {...play} />}
      {lines}
      {why && why.step && !why.listed && !wraps && <CauseStep cause={why} size={desktop ? undefined : 'compact'} />}
    </div>
  );
}

// ── K42: the countries as a strip ──

// The TV's countries column (K33) turned on its side for a phone's column: a strip of the provider's countries under the
// pinned Auto, by best ping as the list is, each a flag 16 × 12 and the name in body in a 32 tab, 8 apart so the 48 areas
// of two tabs meet over and under them. The country in view is the selected row's surface3 with its name in fg, the others
// surface and strong-muted — the TV's shelf strip's look (TvShelfStrip), one language for a strip of tabs. A tap scrolls
// the list to the country; scrolling the list moves the mark, and the strip brings the marked tab into view. It runs past
// the column to the screen's edge into a fade, the cut tab saying there is more. A provider in one country has
// no strip, as it has no column.
const COUNTRY_TAB = { height: 32, gap: 8 };

function CountryStrip({ countries = [...TV_COUNTRIES, ...TV_MORE_COUNTRIES], inView = 'Netherlands', offset = 0, density }) {
  const d = useDensity(density);
  const toTop = React.useContext(ToTopInHead);
  return (
    <div style={{ position: 'relative', flexShrink: 0, marginRight: -d.bleed, overflow: 'hidden' }}>
      <div style={{ display: 'flex', gap: COUNTRY_TAB.gap, transform: `translateX(${-offset}px)` }}>
        {countries.map((c) => {
          const here = inView === c.name;
          return (
            <span
              key={c.name}
              style={{
                height: COUNTRY_TAB.height,
                boxSizing: 'border-box',
                padding: '0 12px',
                borderRadius: 8,
                display: 'flex',
                alignItems: 'center',
                gap: 8,
                flexShrink: 0,
                background: here ? SELECTED_ROW : 'var(--surface)',
                color: here ? 'var(--fg)' : 'var(--strong-muted)',
              }}
            >
              <Flag code={c.code} />
              <span style={{ ...T.body, whiteSpace: 'nowrap' }}>{c.name}</span>
            </span>
          );
        })}
      </div>
      {offset > 0 && <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: 0, width: SHELF_FADE, background: 'linear-gradient(to left, transparent, var(--bg))' }} />}
      <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, right: toTop ? d.bleed + 32 + 8 : 0, width: SHELF_FADE, background: 'linear-gradient(to right, transparent, var(--bg))' }} />
      {toTop && (
        <div style={{ position: 'absolute', top: 0, bottom: 0, right: 0, width: d.bleed + 32 + 8, paddingLeft: 8, boxSizing: 'border-box', background: 'var(--bg)' }}>
          <IconBtn icon="arrow_upward" tonal />
        </div>
      )}
    </div>
  );
}

// ── K42: the provider as a choice in the phone's head (q44, C) ──

// The open provider's name in its head with keyboard_arrow_down 12 after it, the two one button: a tap opens the
// providers' sheet; the arrow turns up while it is open.
// The name keeps the head's two lines and is never cut in the middle of a word.
function ProviderPickName({ name = 'Example VPN', open = false }) {
  return (
    <>
      {name}
      <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={12} style={{ marginLeft: 8, verticalAlign: '-2px' }} />
    </>
  );
}

// The providers in the phone's sheet: K10's choice rows (K26's), one radio for Auto across all providers, Favourites and
// each provider, the meta under the name in its K4 colour. The radio marks the provider the page shows; a tap shows
// another and closes the sheet. Rejected: K10's own rows, whose chevron says «opens its servers here» — on this Home the
// servers open on the page — and whose ⋮ repeats the head's.
const PROVIDER_CHOICES = TV_TILES.map((t) => ({ name: t.name, count: t.count, used: t.used, limit: t.limit, ended: t.ended, expiresIn: t.expiresIn }));

// K10's search across every server stands over the providers, 12 above them, as K10 has it. While it holds text the
// providers give way to the results (SearchResults); a tap on a result picks that server, shows its provider on the
// page and closes the sheet.
function ProviderChoiceSheet({ open = 'Example VPN', query = null }) {
  return (
    <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
        <Field type="search" state={query ? 'filled' : 'default'} value={query || undefined} />
        {query ? (
          <TvDensity.Provider value={{ name: 'phone', main: 358, lead: 0, mascot: 0 }}>
            <SearchResults countries={ALL_RESULTS} />
          </TvDensity.Provider>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
            {PROVIDER_CHOICES.map((p) => (
              <ProviderRow key={p.name} choice {...p} selected={p.name === open} />
            ))}
          </div>
        )}
      </div>
    </Sheet>
  );
}

// ── K42: search ──

// Two scopes, each where its scope reads. On the phone the field under the open provider's head searches that provider
// alone, as K11's «Search in Example VPN» does: a field under one provider's head that found another's servers would
// say the wrong thing (the person). While it holds text, Auto and the countries strip give way to the results as K11
// lists them: one flat list by ping, each row K11's (the flag, the name over its protocol, the ★); Auto is no match for a
// query, and the countries strip has nothing to cross in a short list. The search across every server is K10's, at
// the top of the providers' sheet. On the desktop it is the field at the top of the providers' column (the tree), across
// every server: Ctrl+F puts the caret in it, Esc clears it; while it holds text the results take the servers' place on
// the right and the open provider's branch folds, since the results are not one provider's. A result row is K33's as in
// Favourites: the provider's name and then the protocol line in the second line (B-0646), and the country in the head
// over its rows (overline and count), as the list already crosses countries — so every row names its country and its
// provider.
// `query` is the text; with no match the place shows K3's empty state with its title alone, as the TV's empty provider
// does. The words are drafts until the copywriter.
const PROVIDER_RESULTS = {
  query: 'Amst',
  rows: [
    { flag: 'nl', name: 'Amsterdam 1', ping: 87, protocol: { transport: 'vless', network: 'xhttp' } },
    { flag: 'nl', name: 'Amsterdam 2', ping: 94, protocol: { transport: 'vless', network: 'xhttp' }, favourite: true },
    { flag: 'nl', name: 'Amsterdam 3', ping: 112, protocol: { transport: 'vless', network: 'xhttp' } },
    { flag: 'nl', name: 'Amsterdam 4', ping: 118, protocol: { transport: 'hysteria2' } },
    { flag: 'nl', name: 'Amsterdam 5', ping: 126, protocol: { transport: 'hysteria2' } },
    { flag: 'nl', name: 'Amsterdam 6', ping: 139, protocol: { transport: 'trojan', network: 'ws' } },
    { flag: 'nl', name: 'Amsterdam 7', ping: 157, protocol: { transport: 'trojan', network: 'ws' } },
  ],
};

// «United» across every server: two countries by name, each provider's servers in it by ping.
const ALL_RESULTS_QUERY = 'United';
const ALL_RESULTS = [
  { code: 'gb', name: 'United Kingdom', count: 4, rows: [
    { name: 'London 1', ping: 64, provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'London 4', ping: 71, provider: 'SecureNet VPN', protocol: { transport: 'trojan', network: 'ws' }, favourite: true },
    { name: 'London 2', ping: 83, provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Manchester 1', ping: 102, provider: 'SecureNet VPN', protocol: { transport: 'hysteria2' } },
  ] },
  { code: 'us', name: 'United States', count: 3, rows: [
    { name: 'New York 1', ping: 142, provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'New York 3', ping: 156, provider: 'SecureNet VPN', protocol: { transport: 'hysteria2' } },
    { name: 'Dallas 1', ping: 188, provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' } },
  ] },
];

const NO_RESULTS_QUERY = 'Tokyo';

// The search inside the open provider, the phone's field under the head (F2 search, 40).
function ProviderSearch({ provider = 'Example VPN', query = null }) {
  return <Field type="search" state={query ? 'filled' : 'default'} value={query || undefined} placeholder={`Search in ${provider}`} />;
}

// The results: `rows` a flat list by ping (inside one provider), or `countries` under their heads (across every server).
function SearchResults({ rows = null, countries = null, selected = null, hover = null }) {
  if (rows) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        {rows.map((r) => (
          <TvServerRow key={r.name} {...r} selected={selected === r.name} />
        ))}
      </div>
    );
  }
  return <TvServerList countries={countries} selected={selected} focus={hover ? { row: hover, part: 'menu' } : null} />;
}

// No match: K3's empty state, its title alone, in the middle of the place the results would take.
function NoServersFound() {
  return (
    <div style={{ flex: 1, minHeight: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <EmptyState layout="advanced" title="No servers found" body={null} actions={false} />
    </div>
  );
}

// ── K42: the providers as a tree on the desktop (q45, A) ──

// The desktop's left column holds the providers, and the open provider's countries under it, one level in: a mail
// client's folders. A provider's row is a desktop list row, 40, padding 0 12, radius 8: its lead slot 16 holds the
// disclosure — keyboard_arrow_down while open, arrow_forward_ios 12 closed — or Auto's and Favourites' glyph, which open
// no countries; the name in row-title, fg while open and strong-muted closed; the check 16 of the choice in force at its
// end. The countries stand under the open provider as the countries column does (K33 at the remote's density): 32, 4
// apart, the flag in line with the providers' names, the country in view surface3; a provider in one country lists none.
// ↑↓ walk the whole column, → enters the servers; the pointer lights a row surface2. A press on the open provider folds its
// countries away (`folded`) and the next brings them back; its servers stay at the right, so its name stays fg.
const TREE_WIDTH = 176;
const TREE_INDENT = 16 + 8;

function ProviderTree({ tiles = TV_TILES, open = 'Example VPN', selected = 'Example VPN', inView = 'Netherlands', hover = null, folded = false, countries = [...TV_COUNTRIES, ...TV_MORE_COUNTRIES] }) {
  const row = (t) => {
    const isOpen = t.id === open;
    const unfolded = isOpen && !folded;
    const lead = t.icon ? <Icon name={t.icon} size={16} /> : <Icon name={unfolded ? 'keyboard_arrow_down' : 'arrow_forward_ios'} size={unfolded ? 16 : 12} />;
    return (
      <div key={t.id} style={{ height: LIST_ROW, boxSizing: 'border-box', padding: '0 12px', borderRadius: 8, display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0, background: hover === t.id ? 'var(--surface2)' : 'transparent', color: isOpen ? 'var(--fg)' : 'var(--strong-muted)' }}>
        <span style={{ width: 16, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>{lead}</span>
        <span style={{ ...ROW_TEXT, color: 'inherit', flex: 1 }}>{t.name}</span>
        {selected === t.id && <Icon name="check" size={16} color="var(--accent-green-fg)" />}
      </div>
    );
  };
  return (
    <div style={{ width: TREE_WIDTH, flexShrink: 0, display: 'flex', flexDirection: 'column' }}>
      {tiles.map((t) => (
        <React.Fragment key={t.id}>
          {row(t)}
          {t.id === open && !t.icon && !folded && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 4, padding: `0 0 8px ${TREE_INDENT}px` }}>
              {countries.map((c) => (
                <div key={c.name} style={{ height: 32, boxSizing: 'border-box', padding: '0 12px', borderRadius: 8, display: 'flex', alignItems: 'center', gap: 8, background: inView === c.name ? SELECTED_ROW : 'transparent' }}>
                  <Flag code={c.code} />
                  <span style={{ ...T.body, color: inView === c.name ? 'var(--fg)' : 'var(--strong-muted)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{c.name}</span>
                </div>
              ))}
            </div>
          )}
        </React.Fragment>
      ))}
    </div>
  );
}

// ── K42: the specimens ──

const playCell = (node, platform, padding = 16) => (
  <Stage platform={platform} padding={padding}>
    {node}
  </Stage>
);

function PlayBarSpecimen({ width, height = MOBILE_NAV_AREA, play, narrow, disabled, caption }) {
  return (
    <Specimen caption={caption}>
      <Stage width={width} height={height}>
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
          <PlayBar play={play} narrow={narrow} disabled={disabled} />
        </div>
      </Stage>
    </Specimen>
  );
}

// A desktop page's column at the remote's density in a mouse's hands, for the tree's specimen.
function PointerCell({ width = 640, height, children }) {
  return (
    <Stage platform="desktop" width={width + 48} height={height} padding="16px 24px">
      <TvDensity.Provider value={{ name: 'pointer', main: width, lead: 0, mascot: 0 }}>{children}</TvDensity.Provider>
    </Stage>
  );
}

function PhoneCell({ width = 390, children }) {
  return (
    <Stage width={width}>
      <TvDensity.Provider value={{ name: 'phone', main: width - 32, lead: 0, mascot: 0 }}>{children}</TvDensity.Provider>
    </Stage>
  );
}

XP.specs.K42 = () => (
  <Spec>
    <PlayButtonSpecimens />
    <span style={SPEC_HEAD}>Bottom bar — F5 pill and Play centred as a pair; on a narrow screen Play above the bar at the right</span>
    <div style={{ display: 'flex', gap: 24, alignItems: 'flex-end', flexWrap: 'wrap' }}>
      <PlayBarSpecimen width={390} play="disconnected" caption="390 · not connected" />
      <PlayBarSpecimen width={390} play="connected" caption="390 · connected" />
      <PlayBarSpecimen width={300} height={192} play="disconnected" narrow caption="300 · narrow: row cannot fit the 16 pads" />
    </div>
    <span style={SPEC_HEAD}>State and chosen server at the top — under the header, in every named state</span>
    <SpecGrid
      columns={['phone · 390']}
      labelWidth={128}
      gap="12px 24px"
      rows={[
        { label: 'collecting', cells: [<PhoneCell><PlayStatusHead state="collecting" /></PhoneCell>] },
        { label: 'idle', cells: [<PhoneCell><PlayStatusHead state="disconnected" /></PhoneCell>] },
        { label: 'connecting', cells: [<PhoneCell><PlayStatusHead state="connecting" /></PhoneCell>] },
        { label: 'connected', cells: [<PhoneCell><PlayStatusHead state="connected" /></PhoneCell>] },
        { label: 'Auto, node not named yet', cells: [<PhoneCell><PlayStatusHead state="connecting" balancing /></PhoneCell>] },
        { label: 'error', cells: [<PhoneCell><PlayStatusHead state="error" /></PhoneCell>] },
      ]}
    />
    <span style={SPEC_HEAD}>The state apart from the provider under it (#1241) — A the band, proposed; B a card</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      {[['A · band', 'band'], ['B · card', 'card']].map(([caption, look]) => (
        <Specimen key={look} caption={caption}>
          <PhoneCell>
            <PlayStatusHead state="connected" look={look} />
            <div style={{ padding: '4px 16px 16px', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <TvPaneHead name={<ProviderPickName />} options facts={<span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>12.5 / 20 GB</span>} />
              <ProviderSearch />
            </div>
          </PhoneCell>
        </Specimen>
      ))}
    </div>
    <span style={SPEC_HEAD}>Desktop Standard — Play left of two lines, timer in K4 strip</span>
    {playCell(<div style={{ width: 640 }}><PlayStatusHead layout="desktop" state="connected" play={{ state: 'connected' }} /></div>, 'desktop', '16px 24px')}
    <span style={SPEC_HEAD}>The kill switch holds traffic (K15) — its line 16 after the state; under it where the two do not fit</span>
    <SpecGrid
      columns={['phone · 390', 'phone · 360', 'desktop Standard']}
      labelWidth={128}
      gap="12px 24px"
      rows={[['not connected', {}], ['error', { state: 'error' }], ['Proxy, not running', { mode: 'proxy' }]].map(([label, props]) => ({
        label,
        cells: [
          <PhoneCell><PlayStatusHead killSwitch {...props} /></PhoneCell>,
          <PhoneCell width={360}><PlayStatusHead killSwitch {...props} /></PhoneCell>,
          playCell(<div style={{ width: 400 }}><PlayStatusHead layout="desktop" killSwitch play={{ state: props.state || 'disconnected' }} {...props} /></div>, 'desktop'),
        ],
      }))}
    />
    <span style={SPEC_HEAD}>Countries in a row — TV country column turned for the phone</span>
    <PhoneCell>
      <div style={{ padding: '12px 16px' }}>
        <CountryStrip />
      </div>
    </PhoneCell>
    <span style={SPEC_HEAD}>Phone provider — name in the head with an arrow opens F6 sheet «Choose a provider»; under it, search in that provider (q44, C) — LM1, LM14, LM15</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="head · sheet closed">
        <PhoneCell width={360}>
          <div style={{ padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
            <TvPaneHead name={<ProviderPickName />} options facts={<span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>12.5 / 20 GB</span>} />
            <ProviderSearch />
          </div>
        </PhoneCell>
      </Specimen>
      <Specimen caption="head · sheet open">
        <PhoneCell width={360}>
          <div style={{ padding: 16 }}>
            <TvPaneHead name={<ProviderPickName open />} options facts={<span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>12.5 / 20 GB</span>} />
          </div>
        </PhoneCell>
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Desktop providers — tree in left column, countries of open one under it, search all servers up top (q45, A) — LS1, LS4, LS8</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="cursor on SecureNet VPN">
        <PointerCell width={176}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
            <Field type="search" placeholder="Search all servers" style={{ width: 176 }} />
            <ProviderTree hover="SecureNet VPN" />
          </div>
        </PointerCell>
      </Specimen>
      <Specimen caption="open provider folded, its servers still at the right">
        <PointerCell width={176}>
          <ProviderTree folded />
        </PointerCell>
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Row in Settings › Interface — placeholder words until copy</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="phone · off">
        <Stage width={390} padding={16}>
          <SettingsGroup>
            <PlayHomeRow />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="phone · on">
        <Stage width={390} padding={16}>
          <SettingsGroup>
            <PlayHomeRow on />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Back to top — over the foot of a list scrolled deep (A), or in the head that stands over it (B)</span>
    <SpecGrid
      columns={['phone, tablet · 40', 'desktop · 32']}
      labelWidth={128}
      gap="12px 24px"
      rows={['calm', 'hover', 'pressed', 'focus'].map((state) => ({ label: state, cells: [playCell(<ToTopBtn state={state} />), playCell(<ToTopBtn state={state} />, 'desktop')] }))}
    />
    <Specimen caption="B · phone, the strip's end">
      <PhoneCell width={360}>
        <div style={{ padding: 16 }}>
          <ToTopInHead.Provider value>
            <CountryStrip inView="Germany" />
          </ToTopInHead.Provider>
        </div>
      </PhoneCell>
    </Specimen>
    <SpecRules columns={3} rules={rulesFrom('cards/K42-play-home.rules.md')} />
    <SpecRules columns={3} rules={rulesFrom('cards/K42-to-top.rules.md')} />
  </Spec>
);

Object.assign(window, {
  PlayBar,
  PlayStatusHead,
  CountryStrip,
  ProviderPickName,
  ProviderChoiceSheet,
  ProviderTree,
  TREE_WIDTH,
  ProviderSearch,
  SearchResults,
  NoServersFound,
  PROVIDER_RESULTS,
  ALL_RESULTS,
  ALL_RESULTS_QUERY,
  NO_RESULTS_QUERY,
});
