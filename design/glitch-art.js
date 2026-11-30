// <glitch-art> — port of the extension's GlitchRenderer (src/popup/glitch/*).
// Rasterises an SVG once and composites chromatic aberration, dance, slicing and
// channel split per frame on a canvas.
// Attributes: art="dog|logo" (preset src/aspect/config) | src, aspect, config;
// width | height; seed; color (base fill or CSS var name, default --fg → #fefef1);
// light (multiply channels; auto when the base colour is dark); animate="false" (settled still); time="<sec>" (deterministic, driven externally;
// renders into an <img> so frame exporters capture it); frame="<step>" (a still: the effect's state after that many
// 16.67 ms steps from the seed, never animated and unaffected by the pause; the light look's wordmark, K40).
// Instances with identical looks share one renderer and one global ticker. An instance under CSS `zoom` rasterises at
// the zoomed size, so a magnified still stays sharp with its shifts in proportion.
// window.GlitchArt.effectState(preset, seed) is the effect alone, stepped by update(16.67): the still picker
// (logo-stills.html) reads each step's slices and offsets from it.
(function () {
  if (customElements.get('glitch-art')) return;
  const BASE = (document.currentScript && document.currentScript.src) ? new URL('.', document.currentScript.src).href : document.baseURI;
  const REF = 16.67;
  const MASCOT = { maxAberration: 5, aberrationEasing: 0.2, danceAmplitude: 2, danceFrequencyMultiplier: 2, maxSlices: 40, maxSliceOffset: 120, sliceDurationMs: 400, sliceTriggerChance: 0.008, sliceCooldownMs: 100, minSliceHeight: 1, maxSliceHeight: 24, extraOffsetChance: 0.5, maxExtraOffset: 50, flickerChancePerSlice: 0.1, splitTriggerChance: 0.005, maxSplitOffset: 25, splitDurationMs: 300, splitRatio: 0.3, splitJerkiness: 0.4, splitReturnEasing: 0.04, glitchTriggerChance: 0.02, maxGlitchOffset: 5, glitchDurationMs: 2000, glitchEasing: 0.2 };
  const LOGO = Object.assign({}, MASCOT, { maxAberration: 2, danceAmplitude: 1.2, danceFrequencyMultiplier: 2.5, maxSlices: 6, maxSliceOffset: 12, sliceDurationMs: 380, sliceCooldownMs: 120, minSliceHeight: 30, maxSliceHeight: 60, extraOffsetChance: 0.35, maxExtraOffset: 6, splitTriggerChance: 0.004, maxSplitOffset: 6, maxGlitchOffset: 2 });
  const PRESETS = { mascot: MASCOT, logo: LOGO };
  const ARTS = {
    dog: { src: 'assets/images/dog.svg', aspect: 535.69 / 608.94, config: 'mascot' },
    logo: { src: 'assets/images/logo_static.svg', aspect: 182 / 38, config: 'logo' },
  };
  const CH = { blue: '#27C8F7', green: '#54FB43', pink: '#F941A4' };

  function overflowOf(c) {
    const drift = c.danceAmplitude + c.maxGlitchOffset + c.maxAberration;
    const split = c.maxSplitOffset * (1 + c.splitJerkiness * 1.1);
    return { x: Math.ceil(drift + split + c.maxSliceOffset / 2 + c.maxExtraOffset), y: Math.ceil(drift) };
  }
  function rng(seed) {
    if (seed == null || isNaN(seed)) return Math.random;
    let s = seed >>> 0;
    return () => { s = (s + 0x6d2b79f5) >>> 0; let t = s; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
  }
  function effectState(cfg, seed) {
    const r = rng(seed), TP = Math.PI * 2;
    let dX = r() * TP, dY = r() * TP, aX = r() * TP, aY = r() * TP;
    let sliceRem = 0, sliceCd = 0, splitOn = false, splitEl = 0, tgX = 0, tgY = 0, gRem = 0;
    const st = { aberrationX: 0, aberrationY: 0, danceX: 0, danceY: 0, activeSlices: [], splitRed: 0, splitGreen: 0, splitBlue: 0, glitchOffsetX: 0, glitchOffsetY: 0, update };
    function update(dt) {
      if (!(dt > 0) || dt > 200) return;
      const sec = dt / 1000, f = cfg.danceFrequencyMultiplier, fs = dt / REF;
      dX += sec * (0.5 + 0.5 * f); dY += sec * (0.5 + 0.5 * f);
      st.danceX = Math.sin(dX) * cfg.danceAmplitude; st.danceY = Math.cos(dY) * cfg.danceAmplitude;
      aX += sec * 1.4 * f; aY += sec * 1.1 * f;
      st.aberrationX = Math.sin(aX + 0.5) * cfg.maxAberration; st.aberrationY = Math.sin(aY - 0.2) * cfg.maxAberration;
      // slicing
      if (sliceCd > 0) sliceCd -= dt;
      if (sliceRem > 0) {
        sliceRem -= dt;
        for (const s of st.activeSlices) if (s.shouldFlicker) s.offsetX *= Math.pow(cfg.flickerChancePerSlice + r(), fs);
        if (sliceRem <= 0) { st.activeSlices = []; sliceCd = cfg.sliceCooldownMs; }
      } else if (!(sliceCd > 0) && r() < cfg.sliceTriggerChance * fs) {
        const out = [], occ = [];
        for (let i = 0; i < cfg.maxSlices; i++) {
          const h = (cfg.minSliceHeight + Math.floor(r() * (cfg.maxSliceHeight - cfg.minSliceHeight + 1))) / 400;
          const y = r() * (1 - h), e = y + h;
          if (occ.some(([a, b]) => y < b && e > a)) continue;
          let ox = (r() - 0.5) * cfg.maxSliceOffset;
          if (r() < cfg.extraOffsetChance) ox += (r() - 0.5) * cfg.maxExtraOffset * 2;
          out.push({ y, height: h, offsetX: ox, shouldFlicker: r() < cfg.flickerChancePerSlice }); occ.push([y, e]);
        }
        st.activeSlices = out; sliceRem = cfg.sliceDurationMs;
      }
      // channel split
      if (splitOn) {
        splitEl += dt;
        const end = cfg.splitDurationMs * cfg.splitRatio;
        if (splitEl < end) {
          const b = cfg.maxSplitOffset, j = cfg.splitJerkiness * b;
          st.splitRed = -b + (r() - 0.5) * 2 * j; st.splitGreen = b + (r() - 0.5) * 2 * j * 0.9; st.splitBlue = b + (r() - 0.5) * 2 * j * 1.1;
        } else if (splitEl < cfg.splitDurationMs) {
          const k = 1 - Math.pow(1 - cfg.splitReturnEasing, fs);
          st.splitRed -= st.splitRed * k; st.splitGreen -= st.splitGreen * k; st.splitBlue -= st.splitBlue * k;
        } else { splitOn = false; st.splitRed = st.splitGreen = st.splitBlue = 0; }
      } else if (r() < cfg.splitTriggerChance * fs) { splitOn = true; splitEl = 0; }
      if (gRem > 0) {
        gRem -= dt;
        const k = 1 - Math.pow(1 - cfg.glitchEasing, fs);
        st.glitchOffsetX += (tgX - st.glitchOffsetX) * k; st.glitchOffsetY += (tgY - st.glitchOffsetY) * k;
        if (gRem <= 0) { tgX = 0; tgY = 0; }
        return;
      }
      if (Math.abs(st.glitchOffsetX) > 0.01 || Math.abs(st.glitchOffsetY) > 0.01) { const d = Math.pow(0.9, fs); st.glitchOffsetX *= d; st.glitchOffsetY *= d; }
      else { st.glitchOffsetX = 0; st.glitchOffsetY = 0; }
      if (r() < cfg.glitchTriggerChance * fs) { tgX = (r() - 0.5) * cfg.maxGlitchOffset * 2; tgY = (r() - 0.5) * cfg.maxGlitchOffset * 2; gRem = cfg.glitchDurationMs; }
    }
    return st;
  }

  const svgCache = new Map();
  function loadSvg(url) {
    if (!svgCache.has(url)) svgCache.set(url, fetch(url).then((r) => { if (!r.ok) throw new Error('glitch-art: ' + r.status); return r.text(); }));
    return svgCache.get(url);
  }
  const rasterCache = new Map();
  function raster(url, w, h) {
    const key = url + '|' + w + 'x' + h;
    if (!rasterCache.has(key)) rasterCache.set(key, loadSvg(url).then((txt) => new Promise((res, rej) => {
      const svg = txt.replace(/<svg\b([^>]*)>/i, (_m, a) => '<svg' + a.replace(/\s(width|height)\s*=\s*"[^"]*"/gi, '') + ' width="' + w + '" height="' + h + '">');
      const img = new Image();
      img.onload = () => { const c = mk(w, h); c.getContext('2d').drawImage(img, 0, 0, w, h); res(c); };
      img.onerror = () => rej(new Error('glitch-art: decode failed'));
      img.src = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
    })));
    return rasterCache.get(key);
  }
  function mk(w, h) { const c = document.createElement('canvas'); c.width = w; c.height = h; return c; }
  function tint(src, color) {
    const c = mk(src.width, src.height), x = c.getContext('2d');
    x.drawImage(src, 0, 0); x.globalCompositeOperation = 'source-in'; x.fillStyle = color; x.fillRect(0, 0, c.width, c.height);
    return c;
  }

  // One renderer per unique look (art, size, colour, seed). Every <glitch-art> with the
  // same look subscribes to it and blits the shared frame; one global ticker drives
  // only renderers that have at least one visible subscriber.
  function makeRenderer(o, dpr, brain) {
    const ov = overflowOf(o.cfg), fw = o.w + ov.x * 2, fh = o.h + ov.y * 2;
    const R = { o, ov, dpr, fw, fh, pw: Math.round(fw * dpr), ph: Math.round(fh * dpr), subs: new Set(), ready: false, brain: brain || { fx: effectState(o.cfg, o.seed) } };
    Object.defineProperty(R, 'fx', { get: () => R.brain.fx, set: (v) => { R.brain.fx = v; } });
    R.canvas = mk(R.pw, R.ph); R.ctx = R.canvas.getContext('2d');
    R.scratch = mk(R.pw, R.ph); R.sctx = R.scratch.getContext('2d');
    R.loaded = raster(o.src, Math.max(1, Math.round(o.w * dpr)), Math.max(1, Math.round(o.h * dpr))).then((r) => {
      R.ch = { blue: tint(r, CH.blue), green: tint(r, CH.green), pink: tint(r, CH.pink) };
      R.base = tint(r, o.color); R.ready = true;
      if (!o.animate && !brain) for (let k = 0, n = o.frame != null ? o.frame : 90; k < n; k++) R.fx.update(REF);
      drawFrame(R);
      return R;
    });
    return R;
  }
  function layer(R, image, dx, dy, op) {
    const { ctx, dpr, ov, fx, fw } = R, w = R.o.w, h = R.o.h;
    const ox = ov.x + dx, oy = ov.y + dy, slices = fx.activeSlices;
    if (!slices.length) { ctx.globalCompositeOperation = op; ctx.drawImage(image, ox, oy, w, h); return; }
    const sc = R.sctx, snap = (v) => Math.round(v * dpr) / dpr;
    sc.setTransform(1, 0, 0, 1, 0, 0); sc.globalCompositeOperation = 'source-over'; sc.clearRect(0, 0, R.pw, R.ph);
    sc.setTransform(dpr, 0, 0, dpr, 0, 0); sc.drawImage(image, ox, oy, w, h);
    const bands = slices.map((s) => { const t = snap(oy + s.y * h), b = snap(oy + (s.y + s.height) * h); return { t, sz: Math.max(b - t, 1 / dpr), off: s.offsetX }; });
    sc.globalCompositeOperation = 'destination-out'; sc.fillStyle = '#000';
    for (const b of bands) sc.fillRect(0, b.t, fw, b.sz);
    sc.globalCompositeOperation = 'source-over';
    for (const b of bands) { sc.save(); sc.beginPath(); sc.rect(0, b.t, fw, b.sz); sc.clip(); sc.drawImage(image, ox + b.off, oy, w, h); sc.restore(); }
    ctx.globalCompositeOperation = op; ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(R.scratch, 0, 0); ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }
  function drawFrame(R) {
    const { ctx, fx, dpr } = R;
    ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.globalCompositeOperation = 'source-over'; ctx.clearRect(0, 0, R.pw, R.ph);
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    const x = fx.danceX + fx.glitchOffsetX, y = fx.danceY + fx.glitchOffsetY, op = R.o.light ? 'multiply' : 'lighter';
    layer(R, R.ch.blue, x + fx.aberrationY + fx.splitBlue, y - fx.aberrationX, op);
    layer(R, R.ch.green, x - fx.aberrationX + fx.splitGreen, y - fx.aberrationY, op);
    layer(R, R.ch.pink, x + fx.aberrationX + fx.splitRed, y + fx.aberrationY, op);
    layer(R, R.base, 0, 0, 'source-over');
    ctx.globalCompositeOperation = 'source-over';
    for (const el of R.subs) if (el._visible) el._blit(R);
  }

  const shared = new Map();
  let raf = 0, last = 0;
  const PAUSE_KEY = 'glitch-art:paused';
  // Off by default: every instance shows its first frame until the user hits play.
  let paused = true;
  try { paused = localStorage.getItem(PAUSE_KEY) !== '0'; } catch (e) {}
  function loop(t) {
    raf = 0;
    if (paused) { last = 0; return; }
    const dt = last ? t - last : REF; last = t;
    let any = false;
    for (const B of brains.values()) {
      const live = [];
      for (const R of B.looks) { if (!R.ready) continue; for (const el of R.subs) if (el._visible) { live.push(R); break; } }
      if (!live.length) continue;
      any = true; B.fx.update(dt);
      for (const R of live) drawFrame(R);
    }
    if (any) raf = requestAnimationFrame(loop); else last = 0;
  }
  function wake() { if (!raf && !paused) raf = requestAnimationFrame(loop); }
  // One effect "brain" per (preset, seed): every colour/size variant of the same art
  // moves in lockstep — slices are normalised, so one state drives all sizes.
  const brains = new Map();
  function acquire(key, o, dpr) {
    let R = shared.get(key);
    if (!R) {
      const bk = (o.cfg === LOGO ? 'logo' : 'mascot') + '|' + o.seed;
      let B = brains.get(bk);
      if (!B) { B = { key: bk, fx: effectState(o.cfg, o.seed), looks: new Set() }; B.fx.update(REF); brains.set(bk, B); }
      R = makeRenderer(o, dpr, B); R.brainKey = bk; B.looks.add(R); shared.set(key, R);
    }
    return R;
  }
  function release(key, R, el) {
    R.subs.delete(el);
    if (R.subs.size) return;
    shared.delete(key);
    const B = brains.get(R.brainKey);
    if (B) { B.looks.delete(R); if (!B.looks.size) brains.delete(B.key); }
  }

  class GlitchArt extends HTMLElement {
    static get observedAttributes() { return ['art', 'src', 'aspect', 'config', 'width', 'height', 'seed', 'color', 'light', 'animate', 'time', 'frame']; }
    connectedCallback() {
      this._alive = true;
      if (!this._io) this._io = new IntersectionObserver((es) => {
        this._visible = es[es.length - 1].isIntersecting;
        if (this._visible && this._R && this._R.ready) { this._blit(this._R); wake(); }
      });
      this._io.observe(this);
      this._setup();
    }
    disconnectedCallback() { this._alive = false; this._io && this._io.disconnect(); this._detach(); this._key = null; }
    attributeChangedCallback(name) {
      if (!this._alive) return;
      if (name === 'time' && this._timed && this._R && this._R.ready) { this._seek(); return; }
      this._setup();
    }
    _detach() { if (this._R && this._R.brainKey) release(this._key, this._R, this); this._R = null; }
    _opts() {
      const a = ARTS[this.getAttribute('art')] || {};
      const src = new URL(this.getAttribute('src') || a.src || ARTS.dog.src, BASE).href;
      const aspect = +this.getAttribute('aspect') || a.aspect || 1;
      const cfg = PRESETS[this.getAttribute('config') || a.config || 'mascot'] || MASCOT;
      let w = +this.getAttribute('width') || 0, h = +this.getAttribute('height') || 0;
      if (!w && !h) w = 168;
      if (!w) w = h * aspect; if (!h) h = w / aspect;
      const timed = this.hasAttribute('time');
      const seedAttr = this.getAttribute('seed');
      const frameAttr = this.getAttribute('frame');
      const frame = frameAttr != null ? Math.max(0, Math.round(+frameAttr) || 0) : null;
      const seed = seedAttr != null ? +seedAttr : (timed || frame != null) ? 1 : null;
      let color = this.getAttribute('color') || '--fg';
      if (color.startsWith('--')) color = getComputedStyle(this).getPropertyValue(color).trim() || '#fefef1';
      const probe = mk(1, 1).getContext('2d', { willReadFrequently: true }); probe.fillStyle = color; probe.fillRect(0, 0, 1, 1);
      const px = probe.getImageData(0, 0, 1, 1).data, lum = (0.2126 * px[0] + 0.7152 * px[1] + 0.0722 * px[2]) / 255;
      const light = this.hasAttribute('light') ? this.getAttribute('light') !== 'false' : lum < 0.5;
      return { src, cfg, w, h, seed, timed, frame, color, light, animate: frame == null && this.getAttribute('animate') !== 'false' };
    }
    _setup() {
      const o = this._opts();
      const dpr = o.timed ? 1 : Math.min(3, window.devicePixelRatio || 1) * (this.currentCSSZoom || 1);
      const key = JSON.stringify([o.src, o.cfg === LOGO, o.w, o.h, o.seed, o.frame, o.color, o.light, o.animate, dpr]);
      if (key === this._key && this._R) return;
      this._detach();
      this._key = key; this._timed = o.timed;
      // timed instances own a private renderer (their clock is external); live ones share
      const R = this._R = (o.timed || !o.animate) ? makeRenderer(o, dpr) : acquire(key, o, dpr);
      R.subs.add(this);
      // A cloned element (a page template's copy, a screenshot's) arrives with its original's box and a
      // blank canvas in it. Hide that box rather than remove it — the template engine still owns the node —
      // so the clone does not stack two boxes.
      if (this._box) this._box.remove();
      this.querySelectorAll(':scope > [data-glitch-art-box]').forEach((n) => { n.style.display = 'none'; });
      const box = this._box = document.createElement('span');
      box.setAttribute('data-glitch-art-box', '');
      const s = box.style;
      s.cssText = 'position:relative;display:block;pointer-events:none;width:' + o.w + 'px;height:' + o.h + 'px;';
      this.style.display = this.style.display || 'inline-block'; this.style.flexShrink = '0'; this.style.lineHeight = '0';
      s.backgroundColor = o.color; s.webkitMaskImage = s.maskImage = 'url("' + o.src + '")';
      s.webkitMaskSize = s.maskSize = '100% 100%'; s.webkitMaskRepeat = s.maskRepeat = 'no-repeat';
      const out = this._out = document.createElement(o.timed ? 'img' : 'canvas');
      out.style.cssText = 'position:absolute;display:block;pointer-events:none;left:' + -R.ov.x + 'px;top:' + -R.ov.y + 'px;width:' + R.fw + 'px;height:' + R.fh + 'px;';
      if (o.timed) out.alt = ''; else { out.width = R.pw; out.height = R.ph; this._octx = out.getContext('2d'); }
      box.appendChild(out); this.appendChild(box);
      R.loaded.then(() => {
        if (!this._alive || this._R !== R) return;
        s.backgroundColor = ''; s.webkitMaskImage = s.maskImage = 'none';
        if (o.timed) { this._shown = -1; this._t = 0; this._seek(); return; }
        this._blit(R); if (o.animate) wake();
      }).catch((e) => console.warn('[glitch-art] static fallback:', e));
    }
    _blit(R) {
      if (!this._octx) return;
      this._octx.clearRect(0, 0, R.pw, R.ph);
      this._octx.drawImage(R.canvas, 0, 0);
    }
    _seek() {
      const R = this._R, target = Math.max(0, (+this.getAttribute('time') || 0) * 1000);
      if (target === this._shown || (paused && this._shown >= 0)) return;
      this._shown = target;
      if (paused) { R.fx = effectState(R.o.cfg, R.o.seed); R.fx.update(REF); this._t = 0; drawFrame(R); this._out.src = R.canvas.toDataURL('image/png'); return; }
      if (target < this._t) { R.fx = effectState(R.o.cfg, R.o.seed); this._t = 0; }
      while (this._t + REF <= target) { R.fx.update(REF); this._t += REF; }
      drawFrame(R);
      this._out.src = R.canvas.toDataURL('image/png');
    }
  }
  customElements.define('glitch-art', GlitchArt);
  // A theme switch changes what a colour token resolves to; instances re-read it (unchanged looks keep their key and return early).
  new MutationObserver(() => {
    document.querySelectorAll('glitch-art').forEach((el) => { if (el._alive && (el.getAttribute('color') || '--fg').startsWith('--')) el._setup(); });
  }).observe(document.documentElement, { attributes: true, subtree: true, attributeFilter: ['data-theme'] });

  function setPaused(v) {
    paused = !!v;
    try { localStorage.setItem(PAUSE_KEY, paused ? '1' : '0'); } catch (e) {}
    if (!paused) { last = 0; wake(); document.querySelectorAll('glitch-art[time]').forEach((el) => el._R && el._R.ready && el._seek()); }
    syncBtn();
  }
  window.GlitchArt = {
    pause: () => setPaused(true), play: () => setPaused(false), toggle: () => setPaused(!paused), get paused() { return paused; },
    effectState: (preset, seed) => effectState(PRESETS[preset] || MASCOT, seed), STEP_MS: REF,
  };

  let btn = null;
  function syncBtn() {
    if (!btn) return;
    btn.querySelector('[data-dot]').style.background = paused ? 'rgb(129,129,129)' : 'rgb(84,251,67)';
    btn.querySelector('[data-dot]').style.boxShadow = paused ? 'none' : '0 0 8px rgba(84,251,67,0.7)';
    btn.querySelector('[data-label]').textContent = paused ? 'Glitch: пауза' : 'Glitch: live';
    btn.title = paused ? 'Запустить все glitch-рендеры' : 'Поставить все glitch-рендеры на паузу';
    btn.setAttribute('aria-pressed', paused ? 'true' : 'false');
  }
  function mountBtn() {
    if (btn || !document.body) return;
    btn = document.createElement('button');
    btn.type = 'button';
    btn.setAttribute('data-glitch-pause', '');
    btn.style.cssText = 'position:fixed;top:12px;right:12px;z-index:2147483000;display:flex;align-items:center;gap:8px;height:32px;padding:0 12px 0 10px;border-radius:16px;border:none;background:rgb(28,28,28);box-shadow:0 0 0 1px rgb(58,58,58),0 4px 14px rgba(0,0,0,0.35);color:rgb(254,254,241);font:500 12px/1 "JetBrains Mono","Kode Mono",ui-monospace,monospace;letter-spacing:0.02em;cursor:pointer;user-select:none;';
    btn.innerHTML = '<span data-dot style="width:8px;height:8px;border-radius:50%;flex-shrink:0;"></span><span data-label></span>';
    btn.addEventListener('click', (e) => { e.stopPropagation(); setPaused(!paused); });
    btn.addEventListener('mouseenter', () => { btn.style.background = 'rgb(45,45,45)'; });
    btn.addEventListener('mouseleave', () => { btn.style.background = 'rgb(28,28,28)'; });
    document.body.appendChild(btn);
    syncBtn();
  }
  const ps = document.createElement('style');
  ps.textContent = '@media print{[data-glitch-pause]{display:none!important}}';
  document.head.appendChild(ps);
  if (document.body) mountBtn(); else document.addEventListener('DOMContentLoaded', mountBtn);
})();
