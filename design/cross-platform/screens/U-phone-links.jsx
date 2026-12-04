// Area: notify | UM20–UM24 · A notice's simple markdown and its links on the phone (K48, approved 2026-12-04 B-0651): the centre with
// italic, bold and links in a provider's text; a long press on a link showing its full address; the warning that opens
// it, an address on two lines and one past them at 2.5 lines scrolling down; Android's shade with an announcement that
// had markdown.

// The home with the centre open under its top bar, as UM5 stands.
const LinksCentre = ({ items }) => (
  <div style={FILL}>
    <MobileServerHome unread />
    <PhoneCentre>
      <HistoryDrawer items={items} />
    </PhoneCentre>
  </div>
);

// The centre with the link warning over the whole screen under the status bar.
const WarningOverCentre = ({ link, scroll }) => (
  <div style={FILL}>
    <LinksCentre items={LINK_HISTORY()} />
    <div style={MOBILE_OVERLAY_BOX}>
      <LinkWarning link={link} scroll={scroll} />
    </div>
  </div>
);

// The history with the second item's link — the one that names another site — held down, its address over it.
const pressedLookalike = () => {
  const items = LINK_HISTORY();
  items[1] = { ...items[1], body: withLinkState(SCHEME_SAMPLE.parts, 'pressed'), peek: LINK_ADDRESSES.lookalike };
  return items;
};

Object.assign(XP.screens, {
  UM20: () => <LinksCentre items={LINK_HISTORY()} />,
  UM21: () => <LinksCentre items={pressedLookalike()} />,
  UM22: () => <WarningOverCentre link={LINK_ADDRESSES.status} />,
  UM23: () => <WarningOverCentre link={LINK_ADDRESSES.lookalike} />,
  UM24: () => <MarkdownShade />,
});
