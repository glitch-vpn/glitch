// UI-kit — what the card files share. A card is UIKIT.cards.F<n> (or S<n>, a section of the system) = () => …,
// its whole frame: the box with its width and the specimens and rules in it. ui-kit/registry.json lists the cards
// with their labels and the scripts in their order; the views render each through UiKitCard; every file
// publishes on window.

const UIKIT = window.UIKIT || (window.UIKIT = { cards: {} });

// Keyed by theme: <glitch-art> reads its colour token once, so a theme switch remounts the card.
function UiKitCard({ card, theme }) {
  const render = UIKIT.cards[card];
  return (
    <React.Fragment key={theme}>
      {render ? render() : <div style={{ padding: 16, font: "400 12px/1.4 'JetBrains Mono', monospace", color: 'var(--danger-fg)' }}>{card} — нет файла карточки</div>}
    </React.Fragment>
  );
}

Object.assign(window, { UIKIT, UiKitCard });
