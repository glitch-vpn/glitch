# K3 · Empty state — rules under the card

## Text

- The title «No servers» is headline (Tektur 20/28); 12 under it, a body explanation (Fira Sans 14/20) up to 300 wide,
  lines balanced (text-wrap: balance); both centred, strong-muted.

## Actions

- One button — btn-primary F1 (UI-kit) «Add configuration», no icon. Import Config stays hidden.
- Mobile: the button fills the 300 column.
- From the text to the button: 24 on simple and mobile, 16 on advanced.

## On the screens

- Above the text — connect-btn F4 (UI-kit) at disconnected, opacity 0.6: there is nothing to connect.
- The button is the UI-kit's, with no fill of its own. Older Figma frames filled it surface2; the system's value is the one.
- While a drawer is open on simple, the body does not narrow: it shifts left with the drawer by SIMPLE_SLIDE — enough that
  the content centres in the visible part under the scrim, and no closer than 16 to the body's edge. What does not fit sits under
  the panel; nothing in the body reflows.
