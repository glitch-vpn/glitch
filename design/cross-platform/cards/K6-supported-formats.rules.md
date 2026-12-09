# K6 · Supported formats — rules under the card

## Collapsed

- One row, 24 high, and the whole row is the button: «Supported formats» (body-s, strong-muted) and, 4 on, a chevron 12 (small
  meta, like the text beside it) — keyboard_arrow_down, keyboard_arrow_up when open.
- One look at every width: the same component in the drawer (536, body 504) and in the sheet (390 − 32 = 358).

## Open

- 8 under the row — a card the full column width: radius 12, a bg fill and no stroke — one sign per container,
  padding 12, gap 12.
- Three groups. Each has an overline label (Tektur 500 12/16, +8%, uppercase, muted-fg), and 8 under it a wrapping row of chips,
  gap 4: Deep links — incy:// · happ:// · glitch://; Server links — vless:// · hysteria2:// · awg://;
  Config files — [Interface] … · { "outbound" }.
- A chip: code-s (JetBrains Mono 12/16), padding 4 / 8 — height 24, radius 4, surface2 fill; link schemes in accent-blue,
  file samples in fg.

## Documentation link

- Under the groups, once: «Read more on glitch-vpn.github.io/docs ↗» in the F1 link style (UI-kit) — body-s, accent-blue,
  an underline, an arrow_outward 12; the row is 24.
- glitch-vpn.github.io/docs is the only address the app hands to the browser; it opens on an explicit press,
  and the app itself never calls it.
