// Area: tv | K33 · Android TV Home, the open provider: its head and facts, the options a long OK opens, and its Details.

// ── K33: the open tile's head ──

// What the open tile is, on two lines over its servers. The first: the name in the title role and, at the right,
// the two actions as labelled F1 secondaries, «Update» and «Ping all» — an icon alone says little from three
// metres. The name is the one place a provider's name is written whole: a tile cuts a long one, so here it wraps
// to a second line (about 26 characters a line beside the buttons) as a container's title does, and only past two
// lines takes an ellipsis. The second: the subscription in one line, its facts as slots 24 apart with no separators — the K4
// traffic scale with its figures, the expiry, the last update. It never wraps: a fact that does not fit is left
// out from the end, the way a K4 bar shortens. `focus`: update | ping; `busy`: update | ping.
// At touch density (K36) the buttons are the phone's 40 and hug their labels; `options` adds the provider's ⋮ after
// them and `menu` draws K10's F18 under it (Account, Support, Details, Delete). The TV has no ⋮ in the head: a
// provider's menu opens by a long OK on its tile, under the tile (TvShelf's `menu`).
function TvPaneHead({ name, facts, update = 'Update', ping = 'Ping all', focus = null, busy = null, disabled = [], options = false, menu = null, density }) {
  const d = useDensity(density);
  // A button that is busy keeps the ring: the loader replaces its label, not the focus.
  const state = (id) => (disabled.includes(id) ? 'disabled' : busy === id ? 'loading' : focus === id ? 'focus' : 'calm');
  const ring = (id) => (busy === id && focus === id ? TV_FOCUS : null);
  const width = (w) => (d.touch ? null : { width: w });
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, flexShrink: 0 }}>
      <div style={{ minHeight: 'var(--control)', display: 'flex', alignItems: 'flex-start', gap: 12, minWidth: 0 }}>
        <span style={{ ...T.title, flex: 1, minWidth: 0, paddingTop: 'calc((var(--control) - 24px) / 2)', overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden' }}>{name}</span>
        {update && <BtnSecondary label={update} icon="reset" state={state('update')} style={{ ...width(update === 'Update' ? 96 : 116), ...ring('update') }} />}
        {ping && <BtnSecondary label={ping} icon="pulse" state={state('ping')} style={{ ...width(104), ...ring('ping') }} />}
        {options && (
          <span style={{ position: 'relative', height: 'var(--control)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
            <IconBtn icon="more_vert" style={menu ? { color: 'var(--muted-fg)' } : undefined} />
            {menu}
          </span>
        )}
      </div>
      <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 24, overflow: 'hidden', whiteSpace: 'nowrap' }}>{facts}</div>
    </div>
  );
}

const FACT = { ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 };

function SubscriptionFacts({ used = 12.5, limit = 20, expires = '01.08.2026', updated = 'Updated at 13:04', updating = false }) {
  return (
    <>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
        <TrafficBar width={64} fill={`${(used / limit) * 100}%`} color="var(--accent-green)" />
        <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{`${used} / ${limit} GB`}</span>
      </span>
      <span style={FACT}>{`Expires: ${expires}`}</span>
      <span style={FACT}>{updating ? 'Updating…' : updated}</span>
    </>
  );
}

// ── K33: options and delete ──

// What the phone's options do that the row's ★ and ping do not, for a remote, behind a long OK (or the Menu key). A
// server of the user's own: Rename (the K34 typing overlay), Share (a screen under Home with K29's code, TV58) and
// Delete, last, in danger-fg. A provider: Details (the subscription's details as a screen under Home) and Delete. A
// subscription is never renamed: its name is the provider's (B-0204). Account and Support are left out: they open a
// browser, and a TV has none. Delete opens the F13 dialog with Cancel in focus: nothing is deleted from the menu
// itself.
const TV_OWN_SERVER_OPTIONS = [
  { icon: 'pencil', label: 'Rename' },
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
// TV42), with no choice per provider (the person, 2026-11-23).

const TV_UPDATE_FAILED = "Couldn't update — it will retry";

// A read-only block the D-pad stops on to read it: the hover fill and the ring outside it.
const TV_READING_STOP = { ...TV_FOCUS, background: 'var(--surface2)' };

// `focus` is what the D-pad holds: 'update', 'interval', 'routing' or 'dns'; `update` the button's state (calm,
// loading) or 'failed', which puts TV16's warning under the block and keeps the focus on the button; `scroll` how far
// the main column has moved up to hold the focused block whole.
function TvSubscriptionDetails({ subscription = TV_SPEEDY_SUBSCRIPTION, focus = 'update', interval = 'auto', update = 'calm', scroll = 0 }) {
  const s = subscription;
  const value = (text) => <AddressText>{breakAtTokens(text)}</AddressText>;
  const button = update === 'loading' ? 'loading' : focus === 'update' ? 'focus' : 'calm';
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
        </div>
        {focus !== 'dns' && <MoreBelow />}
      </div>
    </>
  );
}

// The F18 panel a long OK opens on the TV, at its row or tile, 4 from it: a row's under the row, right edge on its
// buttons (`up` above it where the screen ends first); a tile's under the tile, left edge on it (TvShelf places it).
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
  TV_OWN_SERVER_OPTIONS,
  TV_PROVIDER_OPTIONS,
  TvSubscriptionDetails,
  TvOptionsMenu,
});
