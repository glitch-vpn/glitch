// Area: notify | TV136–TV138 · A notice's simple markdown and its links on the TV (K48, approved 2026-12-04 B-0651): the D-pad on a
// link inside an item of Settings › Notifications, its full address under it; the link's screen with the QR code and
// Close; the address held by the D-pad and scrolled down with ↓.

Object.assign(XP.screens, {
  TV136: () => (
    <TvPage active="settings" lead={<TvSectionList active="notifications" sections={TV_NOTICE_SECTIONS} />}>
      <TvHistoryBody items={LINK_HISTORY(withLinkState(MARKDOWN_SAMPLE.parts, 'focus'), { ...LINK_ADDRESSES.status, below: true })} />
    </TvPage>
  ),
  TV137: () => <TvLinkWarning />,
  TV138: () => <TvLinkWarning focus="address" scrollLines={1} />,
});
