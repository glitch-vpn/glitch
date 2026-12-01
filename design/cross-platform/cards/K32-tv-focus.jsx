// Area: tv | K32 · Android TV, the record of the focus language (B-0592): the look the person chose beside the three
// rejected, on a tile, a list row, a button and the Reduce motion power button, and what a scale does at the main
// column's edges. K32's specimens draw it under their grid; its rules are K32's (K32-tv-shell.rules.md).

// ── K32: the looks compared ──

// Each look is what a TV stage carries down (TvFocusLook, system/tv-stage.jsx): the ring's width and its offset from
// the element, the offset round a round element, a focused tile's scale; `scaleAll` is the scale C put on every
// focused element, drawn here by a wrapper, since only the tile reads a scale from the stage. B is the stage's own.
const TV_FOCUS_LOOKS = {
  flush: { label: 'B · вплотную, 2, плитка 1.04 — выбрано', look: TV_FOCUS_LOOK, scaleAll: 1 },
  today: { label: 'A · было: 3 в 2 от края — отвергнуто', look: { width: 3, offset: 2, roundOffset: 2, tileScale: 1 }, scaleAll: 1 },
  grow: { label: 'C · вплотную, 3, всё 1.04 — отвергнуто', look: { width: 3, offset: 0, roundOffset: 0, tileScale: 1.04 }, scaleAll: 1.04 },
  thin: { label: 'D · вплотную, 2, без масштаба — отвергнуто', look: { width: 2, offset: 0, roundOffset: 0, tileScale: 1 }, scaleAll: 1 },
};

// A specimen stands on the TV's own background, so a tile at rest shows its surface fill.
const TV_FOCUS_PLATE = { background: 'var(--bg)', borderRadius: 8 };

function TvFocusScaled({ scale, children }) {
  if (scale === 1) return children;
  return <div style={{ transform: `scale(${scale})`, position: 'relative', zIndex: 1 }}>{children}</div>;
}

const focusRow = (props) => ({ flag: 'nl', protocol: { transport: 'vless', network: 'xhttp' }, ...props });

function TvFocusCells({ option }) {
  const { look, scaleAll } = TV_FOCUS_LOOKS[option];
  const cell = (width, node) => (
    <TvFocusLook.Provider value={look}>
      <TvZoom width={width} style={TV_FOCUS_PLATE}>
        <div style={{ padding: 12 }}>{node}</div>
      </TvZoom>
    </TvFocusLook.Provider>
  );
  return [
    cell(
      560,
      <div style={{ display: 'flex', gap: 12 }}>
        <TvTile tile={TV_TILES[3]} />
        <TvTile tile={TV_TILES[2]} look="focused" selected />
        <TvTile tile={TV_TILES[4]} />
      </div>,
    ),
    cell(
      372,
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <TvServerRow {...focusRow({ name: 'Amsterdam 1', ping: 87 })} />
        <TvFocusScaled scale={scaleAll}>
          <TvServerRow {...focusRow({ name: 'Amsterdam 2', ping: 94, favourite: true, focus: 'row' })} />
        </TvFocusScaled>
        <TvServerRow {...focusRow({ name: 'Amsterdam 3', ping: 112 })} />
      </div>,
    ),
    cell(
      260,
      <div style={{ display: 'flex', gap: 8 }}>
        <BtnSecondary label="Update" icon="reset" />
        <TvFocusScaled scale={scaleAll}>
          <BtnSecondary label="Ping all" icon="pulse" state="focus" />
        </TvFocusScaled>
      </div>,
    ),
    cell(
      150,
      <TvFocusScaled scale={scaleAll}>
        <PowerBtn state="connected" size="medium" focus />
      </TvFocusScaled>,
    ),
  ];
}

// ── K32: the edges ──

// The shelf's gap between tiles; the shelf's own is K33's TILE.gap (K33-tv-home-shelf.jsx), a second copy of the number.
const TV_TILE_GAP = 12;

// A strip of the shelf at the main column's left edge: the lead's last 40 at the left, the gutter, the main column's
// clip (FOCUS_ROOM outside its edge, as the shelf's own scroller) and the first tile focused at `scale` with the
// look `look`. The dashed lines are annotation: the lead's edge and the main column's.
function TvFocusEdge({ look, scale, caption }) {
  const lead = 40;
  const mainWidth = 400;
  return (
    <Specimen caption={caption}>
      <TvFocusLook.Provider value={{ ...look, tileScale: scale }}>
        <TvZoom width={lead + TV_GUTTER + mainWidth + 8} style={TV_FOCUS_PLATE}>
          <div style={{ position: 'relative', display: 'flex', padding: '12px 0' }}>
            <div style={{ width: lead, flexShrink: 0, background: 'var(--surface)', borderRadius: '0 8px 8px 0' }} />
            <div style={{ width: TV_GUTTER, flexShrink: 0 }} />
            <div style={{ width: mainWidth, position: 'relative' }}>
              <div style={{ margin: -FOCUS_ROOM, padding: FOCUS_ROOM, overflow: 'hidden' }}>
                <div style={{ display: 'flex', gap: TV_TILE_GAP }}>
                  <TvTile tile={TV_TILES[0]} look="focused" />
                  <TvTile tile={TV_TILES[1]} />
                  <TvTile tile={TV_TILES[2]} selected />
                </div>
              </div>
            </div>
            <span aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: lead + TV_GUTTER - 0.5, borderLeft: '1px dashed var(--accent-blue-fg)' }} />
            <span aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: lead + TV_GUTTER - FOCUS_ROOM - 0.5, borderLeft: '1px dotted var(--accent-pink-fg)' }} />
          </div>
        </TvZoom>
      </TvFocusLook.Provider>
    </Specimen>
  );
}

// A list row across the main column at C's 1.04: the row grows past the column's clip at both ends.
function TvFocusRowEdge() {
  const look = TV_FOCUS_LOOKS.grow.look;
  return (
    <Specimen caption="C — отвергнуто: строка во всю колонку main (423) при 1.04 растёт на 8.5 с каждой стороны, с кольцом 3 — на 11.5; клип колонки (6) режет кольцо с обоих концов">
      <TvFocusLook.Provider value={look}>
        <TvZoom width={TV_MAIN + 48} style={TV_FOCUS_PLATE}>
          <div style={{ position: 'relative', padding: '16px 24px' }}>
            <div style={{ margin: -FOCUS_ROOM, padding: FOCUS_ROOM, overflow: 'hidden' }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <TvServerRow {...focusRow({ name: 'Amsterdam 1', ping: 87 })} />
                <TvFocusScaled scale={1.04}>
                  <TvServerRow {...focusRow({ name: 'Amsterdam 2', ping: 94, favourite: true, focus: 'row' })} />
                </TvFocusScaled>
                <TvServerRow {...focusRow({ name: 'Amsterdam 3', ping: 112 })} />
              </div>
            </div>
            <span aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: 24 - 0.5, borderLeft: '1px dashed var(--accent-blue-fg)' }} />
            <span aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, right: 24 - 0.5, borderLeft: '1px dashed var(--accent-blue-fg)' }} />
          </div>
        </TvZoom>
      </TvFocusLook.Provider>
    </Specimen>
  );
}

// The shelf's end at the main column's right edge: the row stopped, Add (the last tile) focused on the column's edge,
// and the row's clip running on past it by the bleed to the screen's edge (K33), so nothing there cuts the ring.
function TvFocusEdgeEnd({ caption }) {
  const mainWidth = 400;
  const bleed = TV_SAFE.x / TV_SCALE;
  return (
    <Specimen caption={caption}>
      <TvZoom width={mainWidth + bleed + 8} style={TV_FOCUS_PLATE}>
        <div style={{ position: 'relative', display: 'flex', padding: '12px 0' }}>
          <div style={{ width: mainWidth, position: 'relative' }}>
            <div style={{ margin: -FOCUS_ROOM, marginRight: -bleed, padding: FOCUS_ROOM, overflow: 'hidden' }}>
              <div style={{ display: 'flex', gap: TV_TILE_GAP, justifyContent: 'flex-end', width: mainWidth }}>
                <TvTile tile={TV_TILES[4]} />
                <TvTile tile={TV_TILES[5]} />
                <TvAddTile focused />
              </div>
            </div>
          </div>
          <span aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: mainWidth - 0.5, borderLeft: '1px dashed var(--accent-blue-fg)' }} />
        </div>
      </TvZoom>
    </Specimen>
  );
}

// The record under K32's grid: the four looks side by side, then the edges.
function TvFocusRecord() {
  return (
    <>
      <SpecGrid
        columns={['плитка · соседи в покое', 'строка списка', 'кнопка', 'кнопка питания · Reduce motion (K40)']}
        labelWidth={150}
        rows={Object.keys(TV_FOCUS_LOOKS).map((option) => ({ label: TV_FOCUS_LOOKS[option].label, cells: TvFocusCells({ option }) }))}
      />
      <div style={{ display: 'flex', gap: 32, flexWrap: 'wrap', alignItems: 'flex-start' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <TvFocusEdge look={TV_FOCUS_LOOK} scale={1.04} caption="B, 1.04 — выбрано: первая плитка у края main выходит на 3.4 и кольцо 2, 5.4 — в клип 6 входит, кольцо целое (TV104); до соседа 6.6" />
          <TvFocusEdgeEnd caption="B, 1.04 — выбрано: последняя плитка, Add, у правого края main (пунктир) — клип ряда уходит за него к краю экрана, кольцо целое (TV105)" />
          <TvFocusEdge look={TV_FOCUS_LOOK} scale={1.06} caption="1.06 — отвергнуто: 5.2 и кольцо 2, 7.2 — клип 6 срезает кольцо слева (нужен FOCUS_ROOM 8); до соседа 4.8" />
          <TvFocusEdge look={TV_FOCUS_LOOK} scale={1.1} caption="1.1, как у карточки Google TV — отвергнуто: 8.6 и кольцо 2, 10.6 — кольцо срезано, до соседа 1.4: плитки почти касаются" />
        </div>
        <TvFocusRowEdge />
      </div>
    </>
  );
}

Object.assign(window, {
  TV_FOCUS_LOOKS,
  TvFocusRecord,
});
