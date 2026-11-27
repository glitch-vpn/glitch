// Area: servers | K39 · Auto as a single-line choice on each app surface.

XP.specs.K39 = () => (
  <Spec>
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: 'var(--spacing-md)' }}>
      <Specimen caption="Телефон · выбор провайдера K10">
        {sheetStage(<><AutoRow selected /><LeftOut /></>)}
      </Specimen>
      <Specimen caption="Компьютер · simple · серверы провайдера K11">
        {drawerStage(<AutoRow lead={16} trailing={false} selected />)}
      </Specimen>
    </div>
    <Specimen caption="Компьютер · advanced · таблица K12">
      {serverTableStage(
        <>
          <ServersTableHead />
          <TableAutoRow selected />
          <LeftOut variant="table" />
        </>,
      )}
    </Specimen>
    <Specimen caption="Планшет · закреплённый Auto группы K36">
      <Stage width={tabletGeometry().main} style={SURFACE_STAGE}>
        <TvAutoRow density="touch" selected />
      </Stage>
    </Specimen>
    <SpecRules rules={rulesFrom('cards/K39-auto-choice.rules.md')} />
  </Spec>
);
