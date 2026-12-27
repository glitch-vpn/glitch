// Area: tv | K33 · Android TV Home, the open provider: its head and facts, the options a long OK opens, and its Details.

// ── K33: the open tile's head ──

// The name occupies up to two lines above a single line of subscription facts.
// At touch density K36 places its actions and provider menu beside the name. In a phone's column (K42) they are icon
// buttons 16 apart, as the phone header's, so their 48 areas meet: two labelled buttons and ⋮ leave a name no room in 358.
// `busy`: the action that runs — Update shows the loader; Ping all is F1's stop, «Stop» in words and a press ends the
// run (K8, proposal #725).
function TvPaneHead({ name, facts, update = 'Update', ping = 'Ping all', busy = null, options = false, menu = null, density }) {
  const d = useDensity(density);
  const toTop = React.useContext(ToTopInHead) && !d.phone;
  const stop = (id) => busy === id && id === 'ping';
  const state = (id) => (busy === id && !stop(id) ? 'loading' : 'calm');
  const action = (label, icon, id) =>
    d.phone ? <IconBtn icon={icon} stop={stop(id)} state={state(id)} /> : <BtnSecondary label={label} icon={icon} stop={stop(id)} state={state(id)} />;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, flexShrink: 0 }}>
      <div style={{ minHeight: 'var(--control)', display: 'flex', alignItems: 'flex-start', gap: d.phone ? PHONE_ACTION_GAP : 12, minWidth: 0 }}>
        <span style={{ ...T.title, flex: 1, minWidth: 0, paddingTop: 'calc((var(--control) - 24px) / 2)', overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden' }}>{name}</span>
        {d.touch && update && <span style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>{action(update, 'reset', 'update')}</span>}
        {d.touch && ping && <span style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>{action(ping, 'pulse', 'ping')}</span>}
        {toTop && <span style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', flexShrink: 0 }}><IconBtn icon="arrow_upward" /></span>}
        {options && (
          <span style={{ position: 'relative', height: 'var(--control)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
            <IconBtn icon="more_vert" style={menu ? { color: 'var(--muted-fg)' } : undefined} />
            {menu}
          </span>
        )}
      </div>
      <div style={{ minHeight: 16, display: 'flex', alignItems: 'center', gap: 24, padding: '4px 0', margin: '-4px 0', overflow: 'hidden', whiteSpace: 'nowrap' }}>{facts}</div>
    </div>
  );
}

const FACT = { ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 };

// geoFiles: the provider's geo files are coming or did not come (K4's GeoFilesNote): the note stands in the dates' place. Its
// Refresh is the provider's Update, which every pane with this head has. `ending` is the tile's fact near the end (K10): the
// count stands in the date's place, in its colour; where the line is short, the update's time goes first (`updated` null).
function SubscriptionFacts({ used = 12.5, limit = 20, expires = '01.08.2026', ending, updated = 'Updated at 13:04', updating = false, geoFiles }) {
  return (
    <>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
        <TrafficBar width={64} fill={`${(used / limit) * 100}%`} color="var(--accent-green)" />
        <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{`${used} / ${limit} GB`}</span>
      </span>
      {geoFiles ? (
        <GeoFilesNote state={geoFiles} />
      ) : (
        <>
          {ending ? <span style={{ ...FACT, color: META_TONE[ending.tone] }}>{ending.text}</span> : <span style={FACT}>{`Expires: ${expires}`}</span>}
          {(updating || updated) && <span style={FACT}>{updating ? 'Updating…' : updated}</span>}
        </>
      )}
    </>
  );
}

// The facts of a head with no provider of its own — Auto, Favourites, My own servers: how many servers the pool holds, and, while
// the provider in use waits for its geo files (`geoFiles`), K4's note led by its name. `refresh` puts Refresh in the note where the
// head has no Update. `alone`: the two do not fit, the count is gone, and the state goes under the name if it must.
function PoolFacts({ count, geoFiles, provider = 'Example VPN', refresh = false, alone = false, words }) {
  return (
    <>
      {!alone && <span style={FACT}>{count}</span>}
      {geoFiles && <GeoFilesNote state={geoFiles} name={provider} refresh={refresh} wraps={alone} words={words} />}
    </>
  );
}

// ── K33: options and delete ──

// What the phone's options do that the row's ★ and ping do not, for a remote, behind a long OK (or the Menu key). A
// server of the user's own: Rename (the K34 typing overlay), Edit config (approved 2026-12-09 B-0691: K7's editor filled with the
// server's config as a screen under Home, TV158), Share (a screen under Home with K29's code, TV58) and Delete, last,
// in danger-fg. A provider: Details (the subscription's details as a screen under Home) and Delete. A
// subscription is never renamed: its name is the provider's (B-0204). Account and Support are left out: they open a
// browser, and a TV has none. Delete opens the F13 dialog with Cancel in focus: nothing is deleted from the menu
// itself.
const TV_OWN_SERVER_OPTIONS = [
  { icon: 'pencil', label: 'Rename' },
  { icon: 'edit_note', label: 'Edit config' },
  { icon: 'share', label: 'Share' },
  { icon: 'delete_forever', label: 'Delete', danger: true },
];

const TV_PROVIDER_OPTIONS = [
  { icon: 'info', label: 'Details' },
  { icon: 'delete_forever', label: 'Delete', danger: true },
];

// A subscription's details on the TV: a screen under Home that Details in a provider tile's options opens (TV55),
// titled with the provider's name, as a licence's screen is titled with its component (TV41); Back and «Home» return
// to the tile. The content is AS12's, in the TV's two columns. The lead holds what the subscription is, short and
// always in view: its address masked, with no show and no copy (a TV is a screen across a room, and nothing on it
// takes a copy), and the number of its servers; nothing there takes the D-pad. The main column scrolls, and on the TV
// what acts comes first, since a TV screen opens with the D-pad at its top: UPDATES — «Update», an F1 secondary with
// its word (K32), and Interval, K14's segments, ←→ picking at once as on the phone — then the routing profile with its
// geo files, then the DNS. Those two are read and changed nowhere, and their addresses wrap at their tokens and are
// never cut, so their length is the provider's: each block is one D-pad stop, a reading stop with the hover fill and
// the ring outside it, as the licence's text (TV41), and the column scrolls to hold it whole. OK on it does nothing.
// CONNECTION's TLS fingerprint is left out: on the TV it is the general setting alone, in Settings › Connection (K35,
// TV158), with no choice per provider (the person, 2026-11-23).

const TV_UPDATE_FAILED = "Couldn't update — it will retry";

// A read-only block the D-pad stops on to read it: the hover fill and the ring outside it.
const TV_READING_STOP = { ...TV_FOCUS, background: 'var(--surface2)' };

// Updates, Routing profile and DNS blocks shared by Details (TV63–TV65) and step 4 of the add flow (TV84).
function TvSubscriptionBlocks({ subscription = TV_SPEEDY_SUBSCRIPTION, focus = null, interval = 'auto', update = 'calm' }) {
  const s = subscription;
  const value = (text) => <AddressText>{breakAtTokens(text)}</AddressText>;
  const button = update === 'loading' ? 'loading' : focus === 'update' ? 'focus' : 'calm';
  return (
    <>
      <Section title="Updates">
        <TvGroup>
          <SettingsGroupRow density="desktop" label="Updated" value={s.updated} control={<BtnSecondary label="Update" icon="reset" state={button} />} />
          <TvFocusRow on={focus === 'interval'}>
            <SettingsGroupRow density="desktop" label="Interval" control={<Segmented options={REFRESH_INTERVALS} selected={interval} plate itemWidth={52} />} />
          </TvFocusRow>
        </TvGroup>
        {update === 'failed' && <ContentWarning text={TV_UPDATE_FAILED} />}
      </Section>
      <DetailsSection title="Routing profile" groupStyle={focus === 'routing' ? TV_READING_STOP : undefined}>
        <SettingsGroupValueRow label="Address">{value(s.routing)}</SettingsGroupValueRow>
        <SettingsGroupValueRow label="Geoip.dat">{value(s.geoip)}</SettingsGroupValueRow>
        <SettingsGroupValueRow label="Geosite.dat">{value(s.geosite)}</SettingsGroupValueRow>
      </DetailsSection>
      <DetailsSection title="DNS" groupStyle={focus === 'dns' ? TV_READING_STOP : undefined}>
        <SettingsGroupValueRow label="Through VPN">{value(s.dns)}</SettingsGroupValueRow>
        <SettingsGroupValueRow label="Bypass VPN">{value(s.directDns)}</SettingsGroupValueRow>
      </DetailsSection>
    </>
  );
}

// `focus` is what the D-pad holds: 'update', 'interval', 'routing' or 'dns'; `update` the button's state (calm,
// loading) or 'failed', which puts TV16's warning under the block and keeps the focus on the button; `scroll` how far
// the main column has moved up to hold the focused block whole.
function TvSubscriptionDetails({ subscription = TV_SPEEDY_SUBSCRIPTION, focus = 'update', interval = 'auto', update = 'calm', scroll = 0 }) {
  const s = subscription;
  return (
    <>
      <div style={{ width: TV_LEAD, flexShrink: 0, minWidth: 0 }}>
        <DetailsSection title="Subscription">
          <SubscriptionAddressRow label="Address" host={s.host} controls={false} />
          <SettingsGroupValueRow label="Servers">
            <span style={{ ...T.codeS, color: 'var(--fg)' }}>{s.servers}</span>
          </SettingsGroupValueRow>
        </DetailsSection>
      </div>
      <div style={{ position: 'relative', width: TV_MAIN + 2 * FOCUS_ROOM, flexShrink: 0, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
        <div style={{ marginTop: -scroll, display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
          <TvSubscriptionBlocks subscription={s} focus={focus} interval={interval} update={update} />
        </div>
        {focus !== 'dns' && <MoreBelow />}
      </div>
    </>
  );
}

// Step 4 of the TV add flow (B-0574, TV84): two columns like TV63. The lead holds K7's summary and the masked
// address without show or copy (no Servers row, since the summary already shows it), always in view; main scrolls
// TV63's Updates, Routing profile and DNS blocks. Done stands at the band's right end and holds the opening focus.
function TvAddedSubscriptionDetails({ subscription = SUBSCRIPTIONS.spellbox, focus = null, interval = 'auto', update = 'calm', scroll = 0 }) {
  return (
    <>
      <div style={{ width: TV_LEAD, flexShrink: 0, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <AddedSubscriptionSummary />
        </div>
        <DetailsSection title="Subscription">
          <SubscriptionAddressRow label="Address" host={subscription.host} controls={false} />
        </DetailsSection>
      </div>
      <div style={{ position: 'relative', width: TV_MAIN + 2 * FOCUS_ROOM, flexShrink: 0, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
        <div style={{ marginTop: -scroll, display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
          <TvSubscriptionBlocks subscription={subscription} focus={focus} interval={interval} update={update} />
        </div>
        {focus !== 'dns' && <MoreBelow />}
      </div>
    </>
  );
}

// The F18 panel a long OK opens on the TV, at its row or tile, 4 from it: a row's under the row, 8 from its right
// edge (`up` above it where the screen ends first); a tile's under the tile, left edge on it (TvShelf places it).
// The item the D-pad is on lifts its fill one step over the panel's surface2 and takes the ring, as a focused row
// does (K32). ↑↓ walk the items, OK chooses, Back closes it; the ring goes back to the row or the tile.
function TvOptionsMenu({ items, focus = null, up = false, right = 8, left = null }) {
  return (
    <MenuPanel style={{ position: 'absolute', zIndex: 10, ...(left == null ? { right } : { left }), ...(up ? { bottom: 'calc(100% + 4px)' } : { top: 'calc(100% + 4px)' }), gap: 4 }}>
      {items.map((item) => (
        <div key={item.label} style={{ borderRadius: 8, background: focus === item.label ? 'var(--surface3)' : 'transparent' }}>
          <MenuItem {...item} state={focus === item.label ? 'focus' : 'calm'} />
        </div>
      ))}
    </MenuPanel>
  );
}

Object.assign(window, {
  TvPaneHead,
  SubscriptionFacts,
  PoolFacts,
  TV_OWN_SERVER_OPTIONS,
  TV_PROVIDER_OPTIONS,
  TvSubscriptionDetails,
  TvAddedSubscriptionDetails,
  TvOptionsMenu,
});
