// Area: shell | K3 · The empty state, No servers. Its rules: K3-empty-state.rules.md.

// ── Empty state "No servers" ──
// layout: desktop (simple body) · advanced (servers-table, text-to-button gap 16) · mobile (full-width button).
// actions=false hides the button under an open drawer but keeps its room, so the home does not shift.
// TV (K33): `focus` draws the button as the one the D-pad holds; `title` and `body` are the words of an empty
// provider's list, which is the same state with another cause and no button of its own.
function EmptyState({ layout = 'desktop', actions = true, focus = false, title = 'No servers', body = 'Add your VPN subscription or your own config' }) {
  const mobile = layout === 'mobile';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: layout === 'advanced' ? 'var(--spacing-md)' : 'var(--spacing-lg)', width: mobile ? 300 : undefined, maxWidth: '100%' }}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-sm)', width: 300, maxWidth: '100%', color: 'var(--strong-muted)', textAlign: 'center' }}>
        <span style={T.headline}>{title}</span>
        {body && <span style={{ ...T.body, textWrap: 'balance' }}>{body}</span>}
      </div>
      <div style={{ display: 'flex', width: mobile ? '100%' : undefined, visibility: actions ? 'visible' : 'hidden' }}>
        <BtnPrimary label="Add configuration" block={mobile} state={focus ? 'focus' : 'calm'} />
      </div>
    </div>
  );
}

XP.specs.K3 = () => (
  <Spec>
    <SpecGrid
      columns={['simple', 'advanced', 'mobile']}
      labelWidth={40}
      align="start"
      gap="16px 32px"
      rows={[
        {
          label: '',
          cells: [
            <Stage padding={24}><EmptyState layout="desktop" /></Stage>,
            <Stage padding={24}><EmptyState layout="advanced" /></Stage>,
            <Stage padding={24}><EmptyState layout="mobile" /></Stage>,
          ],
        },
      ]}
    />
    <SpecRules columns={3} rules={rulesFrom('cards/K3-empty-state.rules.md')} />
  </Spec>
);

Object.assign(window, {
  EmptyState,
});
