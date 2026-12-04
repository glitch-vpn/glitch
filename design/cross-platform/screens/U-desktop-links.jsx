// Area: notify | US14–US16 · A notice's simple markdown and its links on the desktop (K48, approved 2026-12-04 B-0651): the pointer on a link
// in the centre's drawer showing its full address; the warning that opens it, an address on one line and one past two
// lines, 2.5 lines scrolling down.

Object.assign(XP.screens, {
  US14: () => <SimpleServerHome unread drawer={<HistoryDrawer items={LINK_HISTORY(withLinkState(MARKDOWN_SAMPLE.parts, 'hover'), { ...LINK_ADDRESSES.status, below: true })} />} />,
  US15: () => <SimpleServerHome unread drawer={<HistoryDrawer items={LINK_HISTORY()} />} dialog={<LinkWarning link={LINK_ADDRESSES.status} desktop />} />,
  US16: () => <SimpleServerHome unread drawer={<HistoryDrawer items={LINK_HISTORY()} />} dialog={<LinkWarning link={LINK_ADDRESSES.lookalike} desktop />} />,
});
