// Area: tv | TV109–TV113 · Android TV, flow U's TV row: the app's own toasts read whole on the TV, as B-0608 proposes (F8
// `wrap`): over Settings › Routing, where a routing write raises them, and a board per locale on the stage.

// TV109 a routing write failed: the error alone, in Russian, at the foot of the main column where K35's toast stands
// (TvToastLayer); no ×, since nothing on a remote reaches it, and the timer runs. TV110 the K16 toast in German, the
// D-pad on «Neu verbinden» at once.
XP.screens.TV109 = () => (
  <TvPage
    active="settings"
    lead={<TvSectionList active="routing" />}
    overlay={
      <TvToastLayer>
        <Toast {...TOAST_SAMPLES.ru.notSaved} remote wrap />
      </TvToastLayer>
    }
  >
    <TvRoutingBody />
  </TvPage>
);

XP.screens.TV110 = () => (
  <TvPage
    active="settings"
    lead={<TvSectionList active="routing" />}
    overlay={
      <TvToastLayer>
        <Toast {...TOAST_SAMPLES.de.reconnect} remote wrap />
      </TvToastLayer>
    }
  >
    <TvRoutingBody ads={false} />
  </TvPage>
);

// A locale's toasts one under another in the main column, each as it stands alone: one with an action holds the
// D-pad on it, one without runs its timer.
function TvToastBoard({ locale }) {
  return (
    <TvStage>
      <div style={{ marginLeft: TV_LEAD + TV_GUTTER, width: TV_MAIN, display: 'flex', flexDirection: 'column', alignItems: 'flex-start', gap: 16 }}>
        {TOAST_BOARD.map((kind) => (
          <Toast key={kind} {...TOAST_SAMPLES[locale][kind]} remote wrap />
        ))}
      </div>
    </TvStage>
  );
}

XP.screens.TV111 = () => <TvToastBoard locale="en" />;
XP.screens.TV112 = () => <TvToastBoard locale="ru" />;
XP.screens.TV113 = () => <TvToastBoard locale="de" />;
