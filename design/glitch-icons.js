// <glitch-icon name="home" size="16"> — the icon font Glitch VPN ships (GlitchIcons.otf, generated
// from the app's assets/icons_src vectors). `size` is the length of the artwork's longest side, the way the design
// measures icons; the font fits that side into part of its em box, so the glyph is set at
// size × 240/169, the app's GlitchMetrics.iconEmScale. The element's own box stays size × size.
// A name the font does not carry falls back to Material Symbols Rounded and is marked
// data-missing, so a gap in the set shows on the page instead of breaking it.
(function () {
  if (customElements.get('glitch-icon')) return;
  const BASE = (document.currentScript && document.currentScript.src) ? new URL('.', document.currentScript.src).href : document.baseURI;
  const EM = 240 / 169;
  const GLYPHS = {
    account_circle: 0xe000, action_key: 0xe001, add: 0xe002, add_card: 0xe003, android: 0xe004,
    arrow_back: 0xe005, arrow_back_ios: 0xe006, arrow_downward: 0xe007, arrow_forward: 0xe008,
    arrow_forward_ios: 0xe009, arrow_outward: 0xe00a, arrow_upward: 0xe00b, attach_money: 0xe00c,
    avg_time: 0xe00d, bitcoin: 0xe00e, block: 0xe00f, bolt: 0xe010, bookmark: 0xe011, box: 0xe012,
    build: 0xe013, burger: 0xe014, cart: 0xe015, category_search: 0xe016, celebration: 0xe017,
    chart: 0xe018, check: 0xe019, check_circle: 0xe01a, clarify: 0xe01b, close: 0xe01c,
    content_paste: 0xe01d, copy: 0xe01e, credit_card: 0xe01f, credit_card_heart: 0xe020,
    currency_exchange: 0xe021, currency_ruble: 0xe022, dark_mode: 0xe023, data_object: 0xe024,
    delete_forever: 0xe025, description: 0xe026, design_services: 0xe027, devices: 0xe028, dns: 0xe029,
    download: 0xe02a, drag_indicator: 0xe02b, edit_note: 0xe02c, extension: 0xe02d, favorite: 0xe02e,
    flag: 0xe02f, gift: 0xe030, glitch_icon: 0xe031, globe: 0xe032, globe_2_question: 0xe033,
    grid_view: 0xe034, group: 0xe035, groups: 0xe036, group_add: 0xe037, group_remove: 0xe038,
    hard_drive: 0xe039, help_center: 0xe03a, home: 0xe03b, info: 0xe03c, keep: 0xe03d, key: 0xe03e,
    keyboard_arrow_down: 0xe03f, keyboard_arrow_up: 0xe040, lan: 0xe041, language: 0xe042,
    light_mode: 0xe043, lock: 0xe044, logout: 0xe045, loyalty: 0xe046, mail: 0xe047,
    mark_all_as_read: 0xe048, mobiledata_arrows: 0xe049, more_vert: 0xe04a, notifications: 0xe04b,
    notifications_unread: 0xe04c, palette: 0xe04d, pause: 0xe04e, pencil: 0xe04f, person_alert: 0xe050,
    phone_cancel: 0xe051, playlist_add_check: 0xe052, playlist_remove: 0xe053, play_arrow: 0xe054,
    power_settings_circle: 0xe055, power_settings_new: 0xe056, public: 0xe057, pulse: 0xe058,
    qr_code: 0xe059, qr_scan: 0xe05a, queue_play_next: 0xe05b, receipt_long: 0xe05c, redeem: 0xe05d,
    remove: 0xe05e, reset: 0xe05f, reviews: 0xe060, route: 0xe061, rows_view: 0xe062, search: 0xe063,
    send: 0xe064, settings: 0xe065, share: 0xe066, shield_lock: 0xe067, smartphone: 0xe068,
    speed: 0xe069, star: 0xe06a, star_outline: 0xe06b, stop: 0xe06c, support_agent: 0xe06d,
    telegram: 0xe06e, timer_off: 0xe06f, tune: 0xe070, upload: 0xe071, visibility: 0xe072,
    visibility_off: 0xe073, vpn_lock: 0xe074, warning: 0xe075, wifi_off: 0xe076, wifi_tethering: 0xe077,
    workspace_premium: 0xe078, zoom_out: 0xe079,
  };

  const face = document.createElement('style');
  face.textContent = `@font-face{font-family:'Glitch Icons';src:url('${BASE}assets/fonts/glitch-icons/GlitchIcons.otf') format('opentype');font-display:block}`;
  document.head.appendChild(face);

  class GlitchIcon extends HTMLElement {
    static get observedAttributes() { return ['name', 'size']; }
    connectedCallback() { this._render(); }
    attributeChangedCallback() { if (this.isConnected) this._render(); }
    _render() {
      const name = this.getAttribute('name') || '';
      const size = +this.getAttribute('size') || 16;
      const s = this.style;
      s.display = s.display || 'inline-flex';
      s.alignItems = 'center';
      s.justifyContent = 'center';
      s.width = `${size}px`;
      s.height = `${size}px`;
      s.flexShrink = '0';
      s.lineHeight = '0';
      const cp = GLYPHS[name];
      if (cp) {
        this.removeAttribute('data-missing');
        this.innerHTML = `<span aria-hidden="true" style="font-family:'Glitch Icons';font-size:${size * EM}px;line-height:1;font-style:normal;font-weight:400;">&#x${cp.toString(16)};</span>`;
      } else {
        this.setAttribute('data-missing', '');
        this.innerHTML = `<span aria-hidden="true" style="font-family:'Material Symbols Rounded';font-variation-settings:'FILL' 1;font-size:${size}px;line-height:1;">${name}</span>`;
      }
    }
  }
  customElements.define('glitch-icon', GlitchIcon);
  window.GlitchIcons = { names: Object.keys(GLYPHS), has: (n) => n in GLYPHS };
})();
