// Area: notify | TV130–TV135 · The notification centre on the TV (K46, approved 2026-12-04, B-0651): Settings' Notifications section
// with the head and the history, the dot on Settings in the navigation and on the section; a long history scrolled to its
// middle; the filter's choices in place; Notification settings opened in place with Clear all, and the providers'
// announcements as a level under it; the push toast of a notice arriving while the app is on screen.

Object.assign(XP.screens, {
  TV130: () => (
    <TvPage active="settings" navDot="settings" lead={<TvSectionList active="notifications" sections={TV_NOTICE_SECTIONS} dot="notifications" />}>
      <TvHistoryBody focus={0} />
    </TvPage>
  ),
  TV131: () => <TvNoticeSettings focus="announcements" />,
  TV132: () => <TvAnnouncementSwitches />,
  TV134: () => (
    <TvPage active="settings" lead={<TvSectionList active="notifications" sections={TV_NOTICE_SECTIONS} />}>
      <TvHistoryBody items={[...HISTORY.slice(0, 6), ...LONG_HISTORY]} focus={12} scrolledTo={11} at={LONG_HISTORY_AT} />
    </TvPage>
  ),
  TV135: () => <TvProviderFilter />,
  TV133: () => (
    <TvHome
      navDot="settings"
      focus="mascot"
      overlay={
        <TvToastLayer>
          <PushToast {...ARRIVING_TOASTS.announcement} remote />
        </TvToastLayer>
      }
    >
      <TvHomeList />
    </TvHome>
  ),
});
