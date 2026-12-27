// Area: servers | LM70–LM75, LS30–LS32, LB10, SP50–SP53 · A long list scrolled: Back to top on Home in the List and the Table styles
// (K42, K12), floating over the list's foot or standing in its head; the table's provider holding at the top while its
// servers scroll, pushed out by the next one and folded from there (K12); the tree's open provider folded (K42).

// What the bottom bar leaves over the button: its container without the padding above the pill.
const OVER_BAR = MOBILE_NAV_AREA - 32;

// A phone's Home scrolled deep with the button over its bar.
const PhoneDeep = ({ head = false, ...page }) => (
  <div style={FILL}>
    <ToTopInHead.Provider value={head}>
      <PlayHomePhone state="connected" connected="Amsterdam 1" scrolled {...page} />
    </ToTopInHead.Provider>
    {!head && <ToTopFloat over={OVER_BAR} />}
  </div>
);

// A phone on its side, where nothing stands over the list but the top bar: the state, the provider's head and the countries have
// gone up with it.
const PhoneSideways = () => (
  <div style={FILL}>
    <MobileHeader />
    <TvDensity.Provider value={{ name: 'phone', main: 780 - 32, lead: 0, mascot: 0 }}>
      <div style={{ flex: 1, minHeight: 0, overflow: 'hidden', padding: '8px var(--spacing-md) 0' }}>
        <TvServerList countries={DEEP_COUNTRIES} selected="Amsterdam 1" connected="Amsterdam 1" />
      </div>
    </TvDensity.Provider>
    <PlayBar floating play="connected" />
    <ToTopFloat over={OVER_BAR} />
  </div>
);

// The tablet in portrait: the button is the servers' column's, 536 wide beside the countries' 200, and stands 24 over the bar,
// which is itself 24 higher than the phone's.
const TabletDeep = () => (
  <div style={FILL}>
    <PlayHomePortrait scrolled={DEEP_COUNTRIES} />
    <div style={{ position: 'absolute', top: 0, bottom: 0, left: TABLET_SIDE + 200 + 16, right: TABLET_SIDE, pointerEvents: 'none' }}>
      <ToTopFloat over={OVER_BAR + TABLET_SIDE} gap={24} />
    </div>
  </div>
);

const ListDeep = ({ head = false, ...page }) => (
  <ToTopInHead.Provider value={head}>
    <PlayHomeDesktop state="connected" connected="Amsterdam 1" scrolled={DEEP_COUNTRIES} toTop={head ? null : <ToTopFloat />} {...page} />
  </ToTopInHead.Provider>
);

const TableDeep = ({ head = false, toTop = !head && <ToTopFloat />, ...body }) => (
  <ToTopInHead.Provider value={head}>
    <AdvancedServerHome connected tableBody={<PinnedTableBody groups={DEEP_TABLE_GROUPS} pinned="StreamGuard VPN" inUse="StreamGuard VPN" {...body} />} toTop={toTop} />
  </ToTopInHead.Provider>
);

Object.assign(XP.screens, {
  LM70: () => <PhoneDeep width={360} />,
  LM71: () => <PhoneDeep width={360} head />,
  LM72: () => <SmallPhone textSize={1}><PhoneDeep width={360} sticks="provider" /></SmallPhone>,
  LM73: () => <PhoneDeep width={300} narrow />,
  LM74: () => <SmallPhone textSize={1}><PhoneSideways /></SmallPhone>,
  LM75: () => <SmallPhone textSize={1.5}><PhoneDeep width={320} narrow wraps sticks="provider" /></SmallPhone>,
  LS30: () => <ListDeep />,
  LS31: () => <ListDeep head />,
  LS32: () => <PlayHomeDesktop state="connected" connected="Amsterdam 1" folded tileHover="Example VPN" />,
  LB10: () => <TabletDeep />,
  SP50: () => <TableDeep from={3} />,
  SP51: () => <TableDeep from={3} head />,
  SP52: () => <TableDeep from={DEEP_TABLE_GROUPS[1].rows.length} pushed={16} />,
  SP53: () => <TableDeep folded />,
});
