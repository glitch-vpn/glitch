// Area: servers | K39 · Auto as a single-line choice on each app surface.

XP.specs.K39 = () => (
  <Spec>
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 'var(--spacing-md)' }}>
      <Specimen caption="Phone · choosing a provider, K10">
        {sheetStage(<><AutoRow selected /><LeftOut /></>)}
      </Specimen>
      <Specimen caption="Desktop · simple · a provider's servers, K11">
        {drawerStage(<AutoRow lead={16} trailing={false} selected />)}
      </Specimen>
    </div>
      <Specimen caption="Desktop · advanced · the K12 table">
      {serverTableStage(
        <>
          <ServersTableHead />
          <TableAutoRow selected />
          <LeftOut variant="table" />
        </>,
      )}
    </Specimen>
      <Specimen caption="Tablet · a group's pinned Auto, K36">
      <Stage width={tabletGeometry().main} style={SURFACE_STAGE}>
        <TvAutoRow density="touch" selected />
      </Stage>
    </Specimen>
    <SpecRules rules={rulesFrom('cards/K39-auto-choice.rules.md')} />
  </Spec>
);
