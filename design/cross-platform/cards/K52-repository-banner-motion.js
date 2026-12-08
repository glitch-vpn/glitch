// Area: shell | K52 · The repository's banner as motion (B-0685, a proposal): made-up config links running behind the
// wordmark, a veil of the theme's bg over them, and the wordmark playing a stretch of the app's own glitch on a loop. Drawn
// on a canvas in the kit's units; K52-repository-banner.jsx shows it, and the README's images are its frames.

(function () {
  // The canvas in kit units, shown at zoom 2: the README's 1280 × 400 and the link preview's 1280 × 640.
  const SIZE = { banner: { width: 640, height: 200 }, social: { width: 640, height: 320 } };
  // The wordmark's height on each: the top bar's 48 under zoom, so its slices keep the app's proportions.
  const WORDMARK = { banner: 56, social: 80 };
  const LOGO_ASPECT = 182 / 38;
  const LOOP_MS = 8000;
  const STEP_MS = 16.67;

  // The stretch of the wordmark's own glitch the loop plays: the logo preset from seed 3, as the top bar runs it, from its
  // step 28323 (7 min 52 s in) for 480 steps, 8 s. Six bursts of slices and three channel splits, against about three and
  // two in an average 8 s of the same run; quiet at both ends, so the loop closes on calm letters.
  const RUN = { seed: 3, from: 28323, steps: 480 };
  // The tear: one band of the wordmark rolling down through it in the quiet before the burst at 2.5 s, its offset
  // swinging as a slice's flicker does.
  const TEAR = { from: 1650, to: 2350, height: 0.12, swing: 7, turns: 2.5 };
  // Reduce motion's still wordmark (K40): the logo preset from seed 3 after 645 steps.
  const STILL_STEP = 645;

  // Made-up config links, one per row, the scheme in its protocol's colour (K8) and the rest muted. Hosts are example.*,
  // addresses from the documentation ranges, keys zeros and «example».
  const LINKS = [
    'vless://00000000-0000-4000-8000-00000000c0de@ams-1.example.net:443?type=xhttp&security=reality&sni=example.com#Amsterdam%201',
    'hysteria2://example-password@198.51.100.24:8443?sni=hy.example.org&obfs=salamander#Helsinki',
    'ss://Y2hhY2hhMjAtaWV0Zi1wb2x5MTMwNTpleGFtcGxl@203.0.113.7:8388#Frankfurt%202',
    'trojan://not-a-real-password@edge.example.org:443?type=ws&path=%2Fexample#London',
    'wireguard://AAAAexampleAAAAexampleAAAAexampleAAAAexample0=@192.0.2.44:51820?address=10.0.0.2%2F32#Warsaw',
    'tuic://00000000-0000-4000-8000-000000000001:example@192.0.2.10:443?congestion_control=bbr#Tokyo',
    'vmess://eyJhZGQiOiJleGFtcGxlLm5ldCIsInBvcnQiOjQ0MywiaWQiOiIwMDAwIn0=',
    'vless://00000000-0000-4000-8000-0000000000aa@203.0.113.80:8443?type=grpc&serviceName=example#Stockholm',
    'hysteria2://example@nl.example.net:443?insecure=0#Rotterdam',
  ];
  const SCHEME_COLOUR = { vless: 'accent-blue-fg', vmess: 'accent-blue-fg', trojan: 'accent-blue-fg', hysteria2: 'accent-green-fg', tuic: 'accent-green-fg', ss: 'strong-muted', wireguard: 'warning-fg' };
  const ROW = 20;
  const ROW_GAP = '      ';
  // The veil over the links: the theme's bg at this opacity across the whole banner. The links read as moving text and
  // their colours as protocols, and none of them comes near the wordmark's contrast.
  const VEIL = { dark: 0.66, light: 0.62 };
  // A torn row shifts by the wordmark slice's offset times this, so the tear reads across the row's small type.
  const ROW_TEAR = 2.4;

  const TAU = Math.PI * 2;
  const art = () => window.GlitchArt;

  // ── The glitch on a loop ──
  // The slices, the channel split and the drift come from the recorded run, step by step; the dance and the aberration,
  // which never rest, turn a whole number of times per loop at the preset's own speed, so the last frame meets the first.
  let recorded = null;
  function record() {
    if (recorded) return recorded;
    const fx = art().effectState('logo', RUN.seed);
    for (let k = 0; k < RUN.from; k++) fx.update(STEP_MS);
    recorded = [];
    for (let k = 0; k < RUN.steps; k++) {
      fx.update(STEP_MS);
      recorded.push({ activeSlices: fx.activeSlices.map((s) => ({ ...s })), splitRed: fx.splitRed, splitGreen: fx.splitGreen, splitBlue: fx.splitBlue, glitchOffsetX: fx.glitchOffsetX, glitchOffsetY: fx.glitchOffsetY });
    }
    return recorded;
  }
  let still = null;
  function stillState() {
    if (still) return still;
    const fx = art().effectState('logo', RUN.seed);
    for (let k = 0; k < STILL_STEP; k++) fx.update(STEP_MS);
    still = { activeSlices: fx.activeSlices, splitRed: fx.splitRed, splitGreen: fx.splitGreen, splitBlue: fx.splitBlue, glitchOffsetX: fx.glitchOffsetX, glitchOffsetY: fx.glitchOffsetY, danceX: fx.danceX, danceY: fx.danceY, aberrationX: fx.aberrationX, aberrationY: fx.aberrationY };
    return still;
  }
  // The logo preset's dance and aberration speeds and sizes (design/glitch-art.js, LOGO).
  const LOGO_MOTION = { danceAmplitude: 1.2, danceFrequencyMultiplier: 2.5, maxAberration: 2 };
  const PHASE = { dance: 1.7, aberration: 4.1 };
  function loopState(t) {
    const c = LOGO_MOTION, f = c.danceFrequencyMultiplier, sec = LOOP_MS / 1000, phase = TAU * t / LOOP_MS;
    const turns = (speed) => Math.max(1, Math.round(sec * speed / TAU));
    const step = recorded[Math.min(RUN.steps - 1, Math.floor(t / STEP_MS))];
    const st = {
      ...step,
      danceX: Math.sin(PHASE.dance + turns(0.5 + 0.5 * f) * phase) * c.danceAmplitude,
      danceY: Math.cos(PHASE.dance + turns(0.5 + 0.5 * f) * phase) * c.danceAmplitude,
      aberrationX: Math.sin(PHASE.aberration + turns(1.4 * f) * phase + 0.5) * c.maxAberration,
      aberrationY: Math.sin(PHASE.aberration + turns(1.1 * f) * phase - 0.2) * c.maxAberration,
    };
    if (t >= TEAR.from && t < TEAR.to) {
      const p = (t - TEAR.from) / (TEAR.to - TEAR.from);
      st.activeSlices = st.activeSlices.concat([{ y: -TEAR.height + p * (1 + TEAR.height), height: TEAR.height, offsetX: TEAR.swing * Math.sin(p * TAU * TEAR.turns) }]);
      st.aberrationX *= 2;
    }
    return st;
  }
  const moving = (st) => st.activeSlices.length || st.splitRed || st.splitGreen || st.splitBlue || st.aberrationX || st.aberrationY || st.danceX || st.danceY;

  // ── Canvases ──
  function canvas(w, h) { const c = document.createElement('canvas'); c.width = Math.max(1, Math.round(w)); c.height = Math.max(1, Math.round(h)); return c; }
  const buffers = new Map();
  function buffer(slot, w, h) {
    let c = buffers.get(slot);
    if (!c || c.width !== Math.round(w) || c.height !== Math.round(h)) { c = canvas(w, h); buffers.set(slot, c); }
    return c;
  }
  // The wordmark's vector, rastered at each device size it is drawn at, never scaled from another raster.
  let logoSource = null;
  const rasters = new Map(), pending = new Set();
  function logoAt(w, h) {
    w = Math.max(1, Math.round(w)); h = Math.max(1, Math.round(h));
    const key = w + 'x' + h;
    if (rasters.has(key)) return rasters.get(key);
    if (!logoSource) {
      if (!pending.has('source')) {
        pending.add('source');
        fetch(new URL('assets/images/logo_static.svg', document.baseURI)).then((r) => r.text()).then((text) => { logoSource = text; pending.delete('source'); });
      }
      return null;
    }
    if (!pending.has(key)) {
      pending.add(key);
      const sized = logoSource.replace(/<svg\b([^>]*)>/i, (_m, a) => '<svg' + a.replace(/\s(width|height)\s*=\s*"[^"]*"/gi, '') + ' width="' + w + '" height="' + h + '" preserveAspectRatio="none">');
      const img = new Image();
      img.onload = () => { const c = canvas(w, h); c.getContext('2d').drawImage(img, 0, 0, w, h); rasters.set(key, c); pending.delete(key); };
      img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(sized);
    }
    return null;
  }
  const tints = new WeakMap();
  function tint(src, colour) {
    let byColour = tints.get(src);
    if (!byColour) { byColour = new Map(); tints.set(src, byColour); }
    let c = byColour.get(colour);
    if (!c) {
      c = canvas(src.width, src.height); const x = c.getContext('2d');
      x.drawImage(src, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = colour; x.fillRect(0, 0, c.width, c.height);
      byColour.set(colour, c);
    }
    return c;
  }

  // ── The wordmark: glitch-art's layers — three channels and the base, each cut into the active slices ──
  // At (x, y) in kit units, h high; one effect pixel is h / 48 kit units, so the slices keep the top bar's proportions.
  function wordmark(ctx, S, pal, x, y, h, st) {
    const w = h * LOGO_ASPECT, src = logoAt(w * S, h * S);
    if (!src) return false;
    const zoom = h / 48, dpr = S * zoom, we = w / zoom, he = h / zoom;
    const ovx = 160, ovy = 24, fw = we + ovx * 2, fh = he + ovy * 2;
    const frame = buffer('frame', fw * dpr, fh * dpr), fctx = frame.getContext('2d');
    const sliced = buffer('sliced', fw * dpr, fh * dpr), sctx = sliced.getContext('2d');
    fctx.setTransform(1, 0, 0, 1, 0, 0); fctx.globalCompositeOperation = 'source-over'; fctx.clearRect(0, 0, frame.width, frame.height);
    fctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    const snap = (v) => Math.round(v * dpr) / dpr;
    const layer = (image, dx, dy, op) => {
      const ox = ovx + dx, oy = ovy + dy, slices = st.activeSlices;
      if (!slices.length) { fctx.globalCompositeOperation = op; fctx.drawImage(image, ox, oy, we, he); return; }
      sctx.setTransform(1, 0, 0, 1, 0, 0); sctx.globalCompositeOperation = 'source-over'; sctx.clearRect(0, 0, sliced.width, sliced.height);
      sctx.setTransform(dpr, 0, 0, dpr, 0, 0); sctx.drawImage(image, ox, oy, we, he);
      const bands = slices.map((s) => { const top = snap(oy + s.y * he), bottom = snap(oy + (s.y + s.height) * he); return { top, size: Math.max(bottom - top, 1 / dpr), offset: s.offsetX }; });
      sctx.globalCompositeOperation = 'destination-out'; sctx.fillStyle = '#000';
      for (const b of bands) sctx.fillRect(0, b.top, fw, b.size);
      sctx.globalCompositeOperation = 'source-over';
      for (const b of bands) { sctx.save(); sctx.beginPath(); sctx.rect(0, b.top, fw, b.size); sctx.clip(); sctx.drawImage(image, ox + b.offset, oy, we, he); sctx.restore(); }
      fctx.globalCompositeOperation = op; fctx.setTransform(1, 0, 0, 1, 0, 0); fctx.drawImage(sliced, 0, 0); fctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    };
    const gx = st.danceX + st.glitchOffsetX, gy = st.danceY + st.glitchOffsetY, op = pal.dark ? 'lighter' : 'multiply';
    if (moving(st)) {
      layer(tint(src, pal['brand-blue']), gx + st.aberrationY + st.splitBlue, gy - st.aberrationX, op);
      layer(tint(src, pal['brand-green']), gx - st.aberrationX + st.splitGreen, gy - st.aberrationY, op);
      layer(tint(src, pal['brand-pink']), gx + st.aberrationX + st.splitRed, gy + st.aberrationY, op);
    }
    layer(tint(src, pal.fg), 0, 0, 'source-over');
    fctx.setTransform(1, 0, 0, 1, 0, 0); fctx.globalCompositeOperation = 'source-over';
    ctx.drawImage(frame, (x - ovx * zoom) * S, (y - ovy * zoom) * S);
    return true;
  }

  // ── The links ──
  const widths = new Map();
  function measure(ctx, S, s) { const key = s + '|' + S; if (!widths.has(key)) widths.set(key, ctx.measureText(s).width / S); return widths.get(key); }
  function link(ctx, S, pal, s, x, y) {
    const cut = s.indexOf('://') + 3, scheme = s.slice(0, cut - 3);
    ctx.fillStyle = pal[SCHEME_COLOUR[scheme] || 'strong-muted']; ctx.fillText(s.slice(0, cut), x * S, y * S);
    ctx.fillStyle = pal['muted-fg']; ctx.fillText(s.slice(cut), (x + measure(ctx, S, s.slice(0, cut))) * S, y * S);
  }
  // A row inside a wordmark slice's band (widened by 6 above and below) tears with it, across the whole banner.
  function rowTear(st, wordmarkTop, h, y) {
    const zoom = h / 48;
    for (const s of st.activeSlices) {
      const top = wordmarkTop + s.y * h - 6, bottom = wordmarkTop + (s.y + s.height) * h + 6;
      if (y >= top && y < bottom) return s.offsetX * zoom * ROW_TEAR;
    }
    return 0;
  }
  function links(ctx, S, pal, size, t, st, wordmarkTop, h) {
    ctx.save(); ctx.font = `400 ${12 * S}px 'JetBrains Mono'`; ctx.textBaseline = 'middle';
    const split = st.splitRed || st.splitGreen || st.splitBlue;
    const rows = Math.ceil(size.height / ROW), top = (size.height - rows * ROW) / 2;
    for (let i = 0; i < rows; i++) {
      const s = LINKS[i % LINKS.length] + ROW_GAP, period = measure(ctx, S, s), y = top + i * ROW + ROW / 2;
      // A row moves in cuts, as a glitched signal does: eight jumps a turn with no tween, one or two turns a loop, the
      // rows out of step; between jumps it holds, which keeps the animated image small.
      const turns = i % 3 === 1 ? 2 : 1, steps = 8 * turns, local = (t + i * 137) % LOOP_MS;
      const shift = period * turns * Math.floor(local / (LOOP_MS / steps)) / steps;
      const tear = rowTear(st, wordmarkTop, h, y), x0 = -((i * 211.3 + shift) % period) + tear;
      for (let x = x0; x < size.width; x += period) {
        if (split && tear) {
          ctx.globalCompositeOperation = pal.dark ? 'lighter' : 'multiply'; ctx.globalAlpha = 0.5;
          ctx.fillStyle = pal['brand-pink']; ctx.fillText(s, (x - 3) * S, y * S);
          ctx.fillStyle = pal['brand-blue']; ctx.fillText(s, (x + 3) * S, y * S);
          ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = 1;
        }
        link(ctx, S, pal, s.trimEnd(), x, y);
      }
    }
    ctx.restore();
  }

  // The theme's tokens, read off the element that carries its data-theme.
  const NAMES = ['bg', 'fg', 'strong-muted', 'muted-fg', 'accent-blue-fg', 'accent-green-fg', 'warning-fg', 'brand-blue', 'brand-green', 'brand-pink'];
  function palette(el) {
    const cs = getComputedStyle(el), pal = {};
    for (const n of NAMES) pal[n] = cs.getPropertyValue('--' + n).trim();
    const channels = pal.bg.match(/[\d.]+/g);
    if (!channels) return null;
    const [r, g, b] = channels.map(Number);
    pal.dark = r * 0.299 + g * 0.587 + b * 0.114 < 128;
    return pal;
  }

  // One frame: `kind` banner or social, at time t of the loop (ms) or the still, S device pixels a kit unit, in the theme
  // `el` carries. False until the wordmark's raster and the code font are ready.
  function draw(ctx, { kind = 'banner', t = 0, still: isStill = false, S = 2, el }) {
    const size = SIZE[kind], h = WORDMARK[kind], w = h * LOGO_ASPECT, x = (size.width - w) / 2, y = (size.height - h) / 2;
    if (!art() || !document.fonts.check(`400 ${12 * S}px 'JetBrains Mono'`)) { document.fonts.load(`400 ${12 * S}px 'JetBrains Mono'`); return false; }
    const pal = palette(el);
    if (!pal) return false;
    record();
    const st = isStill ? stillState() : loopState(((t % LOOP_MS) + LOOP_MS) % LOOP_MS);
    if (!logoAt(w * S, h * S)) return false;
    ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalCompositeOperation = 'source-over'; ctx.globalAlpha = 1;
    ctx.fillStyle = pal.bg; ctx.fillRect(0, 0, size.width * S, size.height * S);
    links(ctx, S, pal, size, isStill ? 0 : t % LOOP_MS, st, y, h);
    ctx.globalAlpha = pal.dark ? VEIL.dark : VEIL.light; ctx.fillStyle = pal.bg; ctx.fillRect(0, 0, size.width * S, size.height * S); ctx.globalAlpha = 1;
    return wordmark(ctx, S, pal, x, y, h, st);
  }
  const ready = () => !pending.size;

  window.RepoBannerMotion = { SIZE, LOOP_MS, draw, ready };
})();
