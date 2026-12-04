// F13. Written by tool/design/cards/apply.py from f13.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F13 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · Extension New E3b, попап 360 × 600</span>
        <div style={{ position: 'relative', width: 720, height: 648, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ position: 'absolute', left: 32, top: 24, width: 360, height: 600, borderRadius: 16, overflow: 'hidden', background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)' }}>
            <div style={{ height: 48, background: 'var(--surface)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 16px' }}>
              <glitch-icon name="arrow_back" size="24" style={{ color: 'var(--fg)' }} />
              <div style={{ width: 112, height: 10, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ width: 28, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            </div>
            <div style={{ position: 'absolute', left: 16, right: 16, top: 64, display: 'flex', flexDirection: 'column', gap: 8 }}>
              <div style={{ height: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px' }}>
                <glitch-icon name="extension" size="16" style={{ color: 'var(--strong-muted)' }} />
                <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 152, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <glitch-icon name="more_vert" size="16" style={{ color: 'var(--muted-fg)' }} />
              </div>
              <div style={{ height: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px' }}>
                <glitch-icon name="smartphone" size="16" style={{ color: 'var(--strong-muted)' }} />
                <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 152, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <glitch-icon name="more_vert" size="16" style={{ color: 'var(--muted-fg)' }} />
              </div>
              <div style={{ height: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px' }}>
                <glitch-icon name="send" size="16" style={{ color: 'var(--strong-muted)' }} />
                <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 152, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <glitch-icon name="more_vert" size="16" style={{ color: 'var(--muted-fg)' }} />
              </div>
            </div>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 16, display: 'flex', justifyContent: 'center' }}>
              <div style={{ height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, borderRadius: 999, background: 'var(--accent-blue-fg)', display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center' }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--bg)' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--bg)' }}>Главная</span>
                </div>
                <div style={{ height: 40, padding: '0 12px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)' }} />
                </div>
                <div style={{ height: 40, padding: '0 12px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)' }} />
                </div>
                <div style={{ height: 40, padding: '0 12px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 16 }}>
              <div style={{ width: '100%', borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="delete_forever" size="24" style={{ color: 'var(--accent-pink)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Удалить устройство?</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Устройство выйдет из аккаунта, его слот освободится.</span>
                <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, padding: 12, borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', minWidth: 0 }}>
                  <glitch-icon name="smartphone" size="16" style={{ color: 'var(--muted-fg)', marginTop: 2 }} />
                  <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>Телефон мамы</span>
                    <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: '2', overflow: 'hidden' }}>Samsung Galaxy S24 Ultra Enterprise Edition, Android 14</span>
                  </div>
                </div>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                  <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                    <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Отмена</div>
                  </div>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Удалить</div>
                </div>
              </div>
            </div>
          </div>
          <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
            <line x1="332" y1="84" x2="432" y2="60" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="332" cy="84" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="376" y1="168" x2="432" y2="132" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="376" cy="168" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="112" y1="196" x2="432" y2="224" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="112" cy="196" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="240" y1="248" x2="432" y2="300" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="240" cy="248" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="362" y1="286" x2="432" y2="360" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="362" cy="286" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="364" y1="360" x2="432" y2="420" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="364" cy="360" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="364" y1="440" x2="432" y2="512" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="364" cy="440" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="137" y1="462" x2="432" y2="588" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="137" cy="462" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
          </svg>
          <div style={{ position: 'absolute', left: 440, top: 52, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scrim</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay, плоский, без blur · тап ничего не делает</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 124, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>card</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>по центру · радиус 16 · surface · ring 1 border · без тени · padding 24 · gap 16 · ширина колонки − 16 с каждой стороны</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 216, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>icon</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>бокс 40 r8 · глиф 24 · деструктив: accent-bg-pink + accent-pink · нейтральный: surface2 + fg</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 292, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>title</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>title 16/24 · вопрос с глаголом · до 2 строк, не обрезается</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 352, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>body</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>body 14/20 · muted-fg · последствие, никогда не «Вы уверены?»</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 412, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scope</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>необязательно · имя fg в одну строку, ниже модель muted-fg до 2 строк · иконка 16 · bg, ring border, радиус 12, padding 12</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 504, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>actions</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>две F1 равной ширины, gap 12 · «Отмена» слева, глагол справа (danger; у нейтрального — primary)</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 580, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>focus</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>на «Отмена»: Enter нажимает Отмену · Tab и стрелки заперты в диалоге</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 24 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Ограничения</span>
          <div style={{ display: 'grid', gridTemplateColumns: '80px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Деструктивное: необратимое действие или потеря сделанной работы — иконка accent-pink на accent-bg-pink, глагол — кнопка danger.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Нейтральное подтверждение: действие не разрушает, но его последствие пользователь принимает заранее — смена облика закрывает приложение (NM35). Иконка без цвета — fg на surface2, глагол — F1 primary. Остальное как у деструктивного.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Новость приложения со ссылкой наружу (approved 2026-12-04 B-0149, Cross-platform K47): пришла новая версия. Иконка download — fg на surface2; исправление безопасности — тон warning: shield_lock в warning-mark на accent-bg-yellow и предупреждение F5 первым в содержимом. Заголовок — что пришло, не вопрос («Glitch VPN 1.4.0»); под ним установленная версия, заметки выпуска до 400 знаков и строка, куда ведёт глагол (body-s muted-fg). Глагол Update — F1 secondary, открывает Google Play или страницу выпуска: не тяжелее «Later», primary не берётся (B-0654). Сборка GitHub на Android (approved 2026-12-04 B-0149) скачивает выпуск сама: строка над кнопками — место состояния: во время загрузки полоса K17 с мегабайтами, «Later» становится «Cancel», глагол disabled до конца; сбой — строка в danger-fg и Try again.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Всё остальное — sheet (F6) или drawer (F12).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>title</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Вопрос с глаголом: «Выйти из аккаунта?», «Удалить устройство?», «Прервать добавление?».</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Тело называет последствие — никогда не «Вы уверены?».</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Переносится, до 2 строк, никогда не обрезается.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Диалог в попапе, заголовок 280 = 328 − 2 × 24: до 28 символов в строке, до 2 строк — 56 на заголовок.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Диалог на телефоне, заголовок 310 = 358 − 2 × 24: до 32 символов в строке, до 2 строк — 64 на заголовок.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Диалог на десктопе, заголовок 352 = 400 − 2 × 24: до 36 символов в строке, до 2 строк — 72 на заголовок.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Локализованные заголовки подбираются под бюджет.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>exit</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Закрытие sheet или drawer — ×, Esc, скрим, свайп — после полезной незавершённой работы (ссылка вставлена и проверена, серверы получены, «Add» не нажат) открывает «Прервать добавление?». Без такой работы закрытие мгновенное.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>EN: «Stop adding?» · «Nothing will be saved.» · Cancel · Stop (danger).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>address</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Ссылка наружу (approved 2026-12-04 B-0651, Cross-platform K48): нейтральный «Open this link?» перед открытием ссылки из текста провайдера — иконка arrow_outward; scope — хост своей строкой, row-title fg, переносится по точкам и не обрезается, под ним полный адрес code-s strong-muted.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>На всех оболочках адрес переносится по токенам — 1 строка, 2, дальше 2.5 строки с прокруткой вниз и ползунком 4 divider. Прокручивается адрес, не диалог.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Open — F1 secondary, как Update новости: уводит из приложения и не тяжелее «Cancel». http — знак unencrypted K8 после хоста. TV — не диалог, а свой экран с QR (K48).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>actions</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Две кнопки равной ширины: «Отмена» слева, глагол справа — на всех ОС; глагол danger, у нейтрального — primary; глагол, уводящий из приложения (новость, ссылка наружу), — secondary. Без третьей кнопки и без ×.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>dismiss</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>«Отмена», Esc, системный back. Тап по скриму ничего не делает.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>focus</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>На «Отмена»: Enter нажимает «Отмену». Tab и стрелки заперты в диалоге.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>size</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Попап и телефон: ширина колонки минус 16 с каждой стороны.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Десктоп: 400 при любой ширине окна. Top-bar окна — вне скрима: add и уведомления disabled 0.4, кнопки окна живые. Rail, тело, status bar и открытый drawer — под скримом.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Высота по контенту, без внутреннего скролла. Не помещается — значит, это не диалог. Заметки новой версии поэтому держатся бюджета 400 знаков.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>look</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Скрим — плоский overlay, без blur. У карточки нет тени: хватает кольца.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>stacking</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Диалог никогда не открывается поверх диалога. Поверх sheet или drawer — можно.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>after</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Фокус возвращается на элемент, который открыл диалог.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>motion</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>См. F14.</span>
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Платформы</span>
          <div style={{ display: 'grid', gridTemplateColumns: '152px minmax(0,1fr) 136px', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>где</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>ширина</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>по центру</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>попап 360×600</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>328 = 360 − 2 × 16</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>попапа</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>мобильное 390×844</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>358 = 390 − 2 × 16</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>экрана</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>десктоп 744 / 1180</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>400</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>области под top-bar</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>планшет, обе ориентации</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>358, как на телефоне</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>экрана</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Десктоп · Cross-platform AS7, окно simple 744 × 730, масштаб 0.5</span>
          <div style={{ position: 'relative', width: 642, height: 416, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
            <div style={{ position: 'absolute', left: 24, top: 24, width: 372, height: 365 }}>
              <div style={{ width: 744, height: 730, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <div style={{ position: 'relative', width: 744, height: 730, borderRadius: 16, overflow: 'hidden', background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column' }}>
                  <div style={{ height: 40, flexShrink: '0', background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 48 }}>
                    <div style={{ flex: '1', minWidth: 0, padding: '0 16px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                      <div style={{ width: 72, height: 12, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                      <div style={{ display: 'flex', gap: 8, opacity: '0.4' }}>
                        <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                          <glitch-icon name="add" size="16" style={{ color: 'var(--fg)' }} />
                        </div>
                        <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                          <glitch-icon name="notifications" size="16" style={{ color: 'var(--fg)' }} />
                        </div>
                      </div>
                    </div>
                    <div style={{ display: 'flex' }}>
                      <div style={{ width: 48, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="remove" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                      <div style={{ width: 48, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                    </div>
                  </div>
                  <div style={{ position: 'relative', flex: '1', minHeight: 0 }}>
                    <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: 56, boxSizing: 'border-box', padding: 8, background: 'var(--surface)', boxShadow: 'inset -1px 0 0 0 var(--border)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'var(--surface2)' }}>
                        <glitch-icon name="home" size="24" style={{ color: 'var(--accent-green)' }} />
                      </div>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'transparent' }}>
                        <glitch-icon name="info" size="24" style={{ color: 'var(--fg)' }} />
                      </div>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'transparent' }}>
                        <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)' }} />
                      </div>
                    </div>
                    <div style={{ position: 'absolute', left: 64, top: 0, bottom: 0, width: 680, transform: 'translateX(-147.5px)', display: 'flex', flexDirection: 'column', alignItems: 'center', paddingTop: 80, gap: 24 }}>
                      <div style={{ width: 180, height: 180, borderRadius: 999, background: 'var(--accent-bg-blue)', boxShadow: '0 0 0 1px var(--border)' }} />
                      <div style={{ width: 120, height: 10, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: 361, height: 12, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: 152, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                    <div style={{ position: 'absolute', left: 56, top: 0, right: 0, bottom: 0, display: 'flex' }}>
                      <div style={{ flex: '1', minWidth: 0, background: 'var(--overlay)' }} />
                      <div style={{ width: 536, flexShrink: '0', height: '100%', background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '12px 16px', display: 'flex', flexDirection: 'column' }}>
                        <div style={{ minHeight: 48, display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0' }}>
                          <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Add configuration</span>
                          <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                            <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                          </div>
                        </div>
                        <div style={{ flex: '1', minHeight: 0, position: 'relative', display: 'flex', flexDirection: 'column', gap: 12, paddingTop: 4 }}>
                          <div style={{ display: 'flex', gap: 4, flexShrink: '0' }}>
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                          </div>
                          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Subscription checked, 24 servers ready to add</span>
                          <div style={{ flexShrink: '0' }}>
                            <div style={{ minHeight: 32, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--strong-muted)', padding: '8px 12px', display: 'flex', alignItems: 'center', font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)' }}>
                              <span>https://spellbox.io/sub/8f3ac91e</span>
                            </div>
                          </div>
                          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                            <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                              <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ width: 140, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ flex: '1' }} />
                              <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            </div>
                            <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                              <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ width: 176, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ flex: '1' }} />
                              <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            </div>
                            <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                              <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ width: 212, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ flex: '1' }} />
                              <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            </div>
                            <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                              <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ width: 160, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                              <div style={{ flex: '1' }} />
                              <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            </div>
                          </div>
                          <div style={{ flex: '1' }} />
                          <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                            <glitch-icon name="add" size="16" style={{ color: 'var(--fg)' }} />
                            Add
                          </div>
                          <div style={{ position: 'absolute', right: -8, top: 4, width: 4, height: 120, borderRadius: 999, background: 'var(--divider)', opacity: '0.6' }} />
                        </div>
                      </div>
                    </div>
                  </div>
                  <div style={{ height: 40, flexShrink: '0', background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 16px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 24 }}>
                      <div style={{ width: 52, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                      <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                    <div style={{ width: 112, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ position: 'absolute', left: 0, right: 0, top: 40, bottom: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
                      <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="playlist_remove" size="24" style={{ color: 'var(--accent-pink)' }} />
                      </div>
                      <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Stop adding?</span>
                      <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Nothing will be saved.</span>
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                        <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                          <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                        </div>
                        <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Stop</div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
              <line x1="340" y1="34" x2="420" y2="36" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="340" cy="34" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="370" y1="120" x2="420" y2="112" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="370" cy="120" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="310" y1="214" x2="420" y2="176" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="310" cy="214" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="48" y1="300" x2="420" y2="260" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="48" cy="300" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            </svg>
            <div style={{ position: 'absolute', left: 428, top: 28, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>top-bar вне скрима</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>add и уведомления заблокированы — 0.4 · кнопки окна живые</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 104, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer под скримом</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F12 после полезной работы · остаётся открытым</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 168, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>dialog 400</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>по центру области под top-bar · при любой ширине окна</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 252, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>скрим</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay, плоский · rail, тело, status bar и drawer — под ним</span>
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Прервать добавление? · выход после полезной работы</span>
          <div style={{ position: 'relative', width: 448, height: 416, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
            <div style={{ position: 'relative' }}>
              <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="playlist_remove" size="24" style={{ color: 'var(--accent-pink)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Stop adding?</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Nothing will be saved.</span>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                  <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                    <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                  </div>
                  <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Stop</div>
                </div>
              </div>
            </div>
            <span style={{ position: 'absolute', left: 16, top: 16, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1 : 1 · 400</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Нейтральное подтверждение · Cross-platform NM35, смена облика</span>
        <div style={{ position: 'relative', width: 406, height: 360, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
          <div style={{ position: 'relative' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="visibility_off" size="24" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Switch to Fast Weather?</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>The app closes. The VPN stays on.</span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                </div>
                <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Switch</div>
              </div>
            </div>
          </div>
          <span style={{ position: 'absolute', left: 16, top: 16, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1 : 1 · 358</span>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Новость со ссылкой наружу · Cross-platform K47, новая версия и исправление безопасности · approved 2026-12-04 B-0149</span>
        <div style={{ position: 'relative', width: 812, height: 440, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 32 }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
          <div style={{ position: 'relative' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="download" size="24" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Glitch VPN 1.4.0</span>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)' }}>Installed</span>
                <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>1.0.1</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Auto picks the fastest server sooner after a network change.</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>A slow subscription no longer holds up the update of the others.</span>
              </div>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Opens Google Play.</span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Later</div>
                </div>
                <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Update</div>
              </div>
            </div>
          </div>
          <div style={{ position: 'relative' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-yellow)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="shield_lock" size="24" style={{ color: 'var(--warning-mark)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Glitch VPN 1.4.1</span>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, padding: 12, borderRadius: 12, background: 'var(--accent-bg-yellow)', boxShadow: 'inset 0 0 0 1px var(--warning-mark)' }}>
                <glitch-icon name="warning" size="16" style={{ color: 'var(--warning-mark)' }} />
                <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--warning-fg)' }}>This version fixes a security issue.</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)' }}>Installed</span>
                <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>1.0.1</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Auto picks the fastest server sooner after a network change.</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>A slow subscription no longer holds up the update of the others.</span>
              </div>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Opens the release on GitHub.</span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Later</div>
                </div>
                <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Update</div>
              </div>
            </div>
          </div>
          <span style={{ position: 'absolute', left: 16, top: 16, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1 : 1 · 358</span>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Заголовок — перенос и бюджет символов</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Заголовок переносится, до 2 строк, и никогда не обрезается. Бюджет = ширина заголовка ÷ средняя ширина знака Tektur 400 16, вниз до кратного 4. Средняя — замер пяти русских и пяти английских заголовков с пробелами: общая ширина ÷ число знаков, 9.26 px у кириллицы против 8.10 у латиницы, поэтому счёт по кириллице. Локализованные заголовки подбираются под бюджет — перефразируем строку, кегль не уменьшаем.</span>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start', flexWrap: 'wrap' }}>
          <div style={{ width: 328, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 328, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 24px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Удалить устройство «Телефон мамы» из этого аккаунта?</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>диалог в попапе 328 · заголовок 280</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>до 28 символов в строке, до 2 строк — 56 на заголовок. Пример — 52 знака, 2 строки.</span>
          </div>
          <div style={{ width: 358, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 24px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Удалить подписку «Spellbox Premium» вместе с её серверами?</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>диалог на телефоне 358 · заголовок 310</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>до 32 символов в строке, до 2 строк — 64 на заголовок. Пример — 58 знаков, 2 строки.</span>
          </div>
          <div style={{ width: 400, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 24px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Закрыть без добавления подписки и всех её проверенных серверов?</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>диалог на десктопе 400 · заголовок 352</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>до 36 символов в строке, до 2 строк — 72 на заголовок. Пример — 63 знака, 2 строки.</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Виды</span>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="logout" size="16" style={{ color: 'var(--accent-pink)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Деструктивный</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New E2 · выход</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="delete_forever" size="16" style={{ color: 'var(--accent-pink)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'flex-start', gap: 4, padding: 8 }}>
                    <glitch-icon name="smartphone" size="12" style={{ color: 'var(--muted-fg)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <div style={{ width: '44%', height: 4, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                      <div style={{ width: '90%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '60%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Деструктивный + scope</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New E3b · удаление устройства</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 24, display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 12px' }}>
                <div style={{ width: 20, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 28, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 232, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 8px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center' }} />
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, minHeight: 20 }}>
                  <glitch-icon name="vpn_lock" size="12" style={{ color: 'var(--fg)' }} />
                  <div style={{ width: 80, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
                <div style={{ display: 'flex', gap: 4 }}>
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                </div>
                <div style={{ height: 24, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', padding: '0 8px' }}>
                  <div style={{ width: '70%', height: 4, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 20, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 20, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 20, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="playlist_remove" size="16" style={{ color: 'var(--accent-pink)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Выход после полезной работы</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AS7 (drawer), AM7 (шторка) · «Stop adding?»</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="visibility_off" size="16" style={{ color: 'var(--fg)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Нейтральное подтверждение</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform NM35 · смена облика · иконка без цвета, глагол primary</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 188, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', display: 'flex', flexDirection: 'column', position: 'relative' }}>
                  <div style={{ aspectRatio: '16/9', background: 'repeating-linear-gradient(135deg,var(--surface2) 0 4px,var(--surface3) 4px 8px)' }} />
                  <div style={{ position: 'absolute', top: 8, right: 8 }}>
                    <div style={{ width: 20, height: 20, borderRadius: 4, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                    </div>
                  </div>
                  <div style={{ padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                    <div style={{ width: '74%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '64%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                    <div style={{ margin: '4px 4px 0' }}>
                      <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                        <div style={{ width: 60, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Баннер · промо — исключение</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New G9 · × tonal icon-btn 32 в углу — подложка поверх картинки, Esc и клик по скриму · картинка сверху · без тени</span>
          </div>
        </div>
      </div>
    </div>
  </div>
);
