# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

SCRIM = 'background:var(--overlay);'
PANEL = 'background:var(--surface);box-shadow:inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider);'


def nav_pill():
    tabs = [('home', True, 'Главная'), ('hard_drive', False, ''), ('settings', False, ''), ('account_circle', False, '')]
    items = ''
    for name, active, label in tabs:
        if active:
            items += (f'<div style="height:40px;border-radius:999px;background:var(--accent-blue-fg);display:flex;gap:8px;padding:0 12px;align-items:center;">'
                      f'{glyph(name, 24, "var(--bg)")}<span style="font:500 12px/16px {TEK};color:var(--bg);">{label}</span></div>')
        else:
            items += f'<div style="height:40px;padding:0 12px;display:flex;align-items:center;justify-content:center;">{glyph(name, 24)}</div>'
    return (f'<div style="position:absolute;left:0;right:0;bottom:16px;display:flex;justify-content:center;">'
            f'<div style="height:56px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv);'
            f'display:flex;gap:12px;padding:8px;align-items:center;">{items}</div></div>')


def popup_home():
    """The extension home under the scrim, sketched: top bar, mascot, server card, bottom nav."""
    return (
        f'<div style="height:48px;background:var(--surface);display:flex;align-items:center;justify-content:space-between;padding:0 16px;">'
        f'{bar("96px", 12)}<div style="width:24px;height:24px;border-radius:999px;background:var(--accent-bg-green);"></div></div>'
        f'<div style="position:absolute;left:110px;top:96px;width:140px;height:140px;border-radius:999px;background:var(--accent-bg-blue);box-shadow:0 0 0 1px var(--border);"></div>'
        f'<div style="position:absolute;left:0;right:0;top:260px;display:flex;flex-direction:column;align-items:center;gap:8px;">{bar("80px", 8)}{bar("160px", 10)}</div>'
        f'<div style="position:absolute;left:16px;right:16px;top:328px;height:56px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--surface3);'
        f'display:flex;align-items:center;gap:12px;padding:0 12px;">{flag()}'
        f'<div style="flex:1;display:flex;flex-direction:column;gap:8px;">{bar("88px", 8)}{bar("60px", 6)}</div></div>'
        + nav_pill())


def anatomy():
    rows = ''
    for icon_name, width in [('public', '62%'), ('dns', '48%'), ('devices', '55%'), ('playlist_add_check', '40%'), ('support_agent', '58%'), ('speed', '44%')]:
        rows += (f'<div style="min-height:56px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);'
                 f'display:flex;align-items:center;gap:12px;padding:0 12px;flex-shrink:0;">{glyph(icon_name, 16, "var(--strong-muted)")}'
                 f'<div style="flex:1;display:flex;flex-direction:column;gap:8px;">{bar(width, 8)}{bar("30%", 6)}</div></div>')
    sheet = (
        f'<div style="position:absolute;left:0;right:0;bottom:0;height:480px;border-radius:24px 24px 0 0;{PANEL}'
        f'padding:8px 16px 16px;display:flex;flex-direction:column;gap:12px;">'
        f'<div style="width:48px;height:4px;border-radius:999px;background:var(--divider);opacity:0.8;align-self:center;flex-shrink:0;"></div>'
        f'<div style="min-height:32px;display:flex;align-items:center;gap:8px;flex-shrink:0;">'
        f'<div style="width:32px;height:32px;display:flex;align-items:center;justify-content:center;flex-shrink:0;">{glyph("timer_off", 16, "var(--warning-mark)")}</div>'
        f'<span style="flex:1;min-width:0;font:400 16px/24px {TEK};color:var(--fg);">Пробный период закончился</span>{icon_btn()}</div>'
        f'<div style="flex:1;min-height:0;position:relative;overflow:hidden;">'
        f'<div style="display:flex;flex-direction:column;gap:8px;">'
        f'<span style="font:400 14px/20px {FIRA};color:var(--muted-fg);">Оформите подписку, чтобы продолжить пользоваться премиум-функциями: все серверы, белый список, до 5 устройств.</span>'
        f'{rows}</div>'
        f'<div style="position:absolute;left:0;right:0;bottom:0;height:36px;background:linear-gradient(to top,var(--surface),transparent);"></div></div>'
        f'{primary("Смотреть тарифные планы")}'
        f'</div>')
    frame = (f'<div style="position:absolute;left:32px;top:24px;width:360px;height:600px;border-radius:16px;overflow:hidden;'
             f'background:var(--bg);box-shadow:0 0 0 1px var(--border);">{popup_home()}'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div>{sheet}</div>')
    zones = zone(45, 166, 334, 38) + zone(45, 210, 334, 349) + zone(45, 565, 334, 46)
    marks = callouts([
        (328, 54, 44, 'scrim', 'overlay, плоский, без blur · нижняя навигация уходит под него'),
        (236, 154, 92, 'handle', '48×4 · радиус full · divider 80% · 8 от верха, по центру'),
        (212, 176, 140, 'title', 'title 16/24 · fg · переносится, до 2 строк, не обрезается'),
        (376, 185, 186, 'close', 'F1 ghost icon-btn 32 · close · без заливки и кольца · в браузере и на десктопе всегда, на телефоне нет'),
        (379, 204, 236, 'header', 'min-height 32 · иконка 16 в боксе 32, цвет по смыслу'),
        (392, 290, 296, 'panel', 'surface · радиус 24 сверху · ring 1 border + inset 1 divider сверху · без тени · padding 8 16 16 · gap 12 · max 80%: 480 из 600'),
        (379, 384, 396, 'body', 'по контенту; больше max — скролл внутри, шапка на месте, снизу fade 36 в surface'),
        (379, 588, 588, 'footer', 'действия — последнее в контенте; при скролле закреплены внизу · ширина = внутренняя ширина панели'),
    ], 440, 264, 648)
    stage = (f'<div style="position:relative;width:720px;height:648px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{frame}{zones}{marks}</div>')
    return section('Анатомия · Extension New C3, попап 360 × 600', stage)


def constraints():
    table = ctable([
        ('when', ['Всё, кроме подтверждений: чтение, форма, выбор, шаги. Деструктивное действие или подтверждение ухода из приложения → диалог (F13, нейтральный вариант).']),
        ('height', ['По контенту. Максимум 80% экрана: попап 480 из 600, телефон 675 из 844.']),
        ('width', ['Во всю ширину колонки приложения: 360 в попапе, 390 на телефоне. Панель не шире 500.']),
        ('title', ['Переносится, до 2 строк, никогда не обрезается.',
                   f'Попап 360, шапка с иконкой и ×, заголовок 248 = 360 − 2 × 16 − иконка 40 − × 40: {budget_text(248)}.',
                   f'Телефон 390, шапка с иконкой без ×, заголовок 318 = 390 − 2 × 16 − иконка 40: {budget_text(318)}.',
                   'Локализованные заголовки подбираются под бюджет.']),
        ('close', ['Тап по скриму, Esc, свайп вниз за ручку больше 30% высоты.',
                   '× — по платформе: в браузере и на десктопе шторка всегда с ×, поэтому попап расширения его держит. На телефоне × нет — свайп, back или скрим. Мобильный UI, запущенный на десктопе, тоже получает ×.']),
        ('exit', ['Закрытие после полезной незавершённой работы — ссылка вставлена и проверена, серверы получены, «Add» не нажат — любым способом открывает F13 «Прервать добавление?». Без такой работы шторка закрывается сразу.']),
        ('stacking', ['Одна шторка за раз; новая заменяет текущую.',
                      'Степпер меняет контент внутри той же шторки; высота анимируется.',
                      'Шаг вглубь (провайдер → его серверы, Cross-platform K11) тоже меняет контент той же шторки: перед заголовком встаёт ← — F1 icon-btn arrow_back, как в F12, на месте иконки, если она была; ← возвращает прежний контент.',
                      'Поверх шторки может открыться диалог (F13); шторка остаётся под его скримом.']),
        ('focus', ['На первое поле, иначе на главную кнопку. Tab не выходит за шторку.']),
        ('motion', ['См. F14.']),
    ])
    platforms = ptable(['где', 'ширина', 'максимум', '×'], [
        ['попап 360×600', '360', '480 (80%)', 'есть'],
        ['мобильное 390×844', '390', '675 (80%)', 'нет'],
        ['десктоп 744 / 1180', 'шторки нет → drawer (F12)', '—', '—'],
        ['планшет, альбомный', 'шторки нет → drawer (F12) touch', '—', '—'],
        ['планшет, портрет', '500, по центру экрана', '80%', 'нет'],
    ], '152px minmax(0,1fr) 96px 56px')
    return (f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:24px;">'
            f'{section("Ограничения", table)}{section("Платформы", platforms)}</div>')


def thumb(sheet_h, inner, phone=False):
    top = (f'<div style="height:32px;background:var(--surface);display:flex;align-items:center;justify-content:space-between;padding:0 8px;">'
           f'{bar("56px", 8)}<div style="width:12px;height:12px;border-radius:999px;background:var(--accent-bg-green);"></div></div>'
           f'<div style="position:absolute;left:76px;top:48px;width:68px;height:68px;border-radius:999px;background:var(--accent-bg-blue);"></div>'
           f'<div style="position:absolute;left:8px;right:8px;top:128px;display:flex;flex-direction:column;align-items:center;gap:8px;">{bar("60px", 6)}{bar("112px", 6)}</div>')
    nav = ('<div style="position:absolute;left:0;right:0;bottom:8px;display:flex;justify-content:center;">'
           '<div style="height:32px;width:152px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div></div>')
    if phone:
        top = (f'<div style="height:24px;display:flex;align-items:center;justify-content:space-between;padding:0 12px;">{bar("20px", 5)}{bar("28px", 5)}</div>'
               f'<div style="height:32px;display:flex;align-items:center;justify-content:center;">{bar("72px", 8)}</div>'
               f'<div style="position:absolute;left:72px;top:76px;width:76px;height:76px;border-radius:999px;background:var(--accent-bg-blue);"></div>')
        nav = ('<div style="position:absolute;left:0;right:0;bottom:8px;display:flex;justify-content:center;">'
               '<div style="height:32px;width:168px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div></div>')
    return (f'<div style="position:relative;width:220px;height:300px;border-radius:8px;background:var(--bg);overflow:hidden;box-shadow:0 0 0 1px var(--border);">'
            f'{top}{nav}<div style="position:absolute;inset:0;{SCRIM}"></div>'
            f'<div style="position:absolute;left:0;right:0;bottom:0;height:{sheet_h}px;border-radius:16px 16px 0 0;{PANEL}'
            f'padding:4px 8px 8px;display:flex;flex-direction:column;gap:8px;">'
            f'<div style="width:32px;height:4px;border-radius:999px;background:var(--divider);opacity:0.8;align-self:center;flex-shrink:0;"></div>'
            f'{inner}</div></div>')


def thumb_header(icon_name, color, title_w, close=True):
    tail = icon_btn("close", 20, 12, 4) if close else ''
    return (f'<div style="display:flex;align-items:center;gap:8px;flex-shrink:0;min-height:20px;">{glyph(icon_name, 12, color)}'
            f'{bar(title_w, 8, "var(--divider)")}<div style="flex:1;"></div>{tail}</div>')


def kinds():
    row = lambda: (f'<div style="height:24px;border-radius:8px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:8px;padding:0 8px;">'
                   f'{bar("12px", 8, "var(--surface3)")}{bar("50%", 5)}</div>')
    info = thumb(176, thumb_header('timer_off', 'var(--accent-yellow)', '96px')
                 + f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("92%", 5)}{bar("60%", 5)}</div>'
                 + row() + row()
                 + f'<div style="flex:1;"></div>{primary(bar("72px", 5, "var(--divider)"), height=24, n=2, radius=4)}')
    swatch = lambda token: f'<div style="width:12px;height:12px;border-radius:999px;background:var({token});box-shadow:0 0 0 1px var(--border);"></div>'
    options = ''
    for i, token in enumerate(['--main-dark-theme', '--main-light-theme', '--main-light-theme', '--main-light-theme']):
        selected = i == 0
        options += (f'<div style="height:24px;border-radius:8px;background:{SELECTED_ROW if selected else "var(--surface)"};'
                    f'box-shadow:{"none" if selected else "inset 0 0 0 1px var(--border)"};display:flex;align-items:center;gap:8px;padding:0 8px;">'
                    f'{swatch(token)}{bar("44%", 5, SELECTED_ROW_PLACEHOLDER if selected else "var(--surface3)")}<div style="flex:1;"></div>'
                    f'{glyph("check_circle", 12, "var(--accent-green-fg)") if selected else ""}</div>')
    choice = thumb(176, thumb_header('palette', 'var(--fg)', '40px') + f'<div style="display:flex;flex-direction:column;gap:4px;">{options}</div>')
    code = ''.join(f'<div style="width:24px;height:28px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px {"var(--fg)" if i == 2 else "var(--border)"};'
                   f'{"outline:2px solid var(--accent-blue-fg);outline-offset:2px;" if i == 2 else ""}"></div>' for i in range(6))
    form = thumb(176, thumb_header('shield_lock', 'var(--fg)', '72px')
                 + f'<div style="height:24px;border-radius:8px;background:var(--accent-bg-yellow);box-shadow:inset 0 0 0 1px var(--warning-mark);display:flex;align-items:center;gap:8px;padding:0 8px;">'
                   f'{glyph("warning", 12, "var(--warning-mark)")}{bar("70%", 5, "var(--accent-yellow)", "opacity:0.5;")}</div>'
                 + bar('46%', 5)
                 + f'<div style="display:flex;gap:4px;">{code}</div>'
                 + bar('62%', 5, 'var(--accent-blue)', 'opacity:0.6;'))
    steps = ''.join(f'<div style="flex:1;height:4px;border-radius:999px;background:{"var(--accent-blue)" if i < 2 else "var(--surface3)"};"></div>' for i in range(4))
    stepper = thumb(236, thumb_header('vpn_lock', 'var(--fg)', '80px', close=False)
                    + f'<div style="display:flex;gap:4px;">{steps}</div>'
                    + f'<div style="height:64px;border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);padding:8px;display:flex;flex-direction:column;gap:4px;">'
                      f'{bar("60%", 5)}{bar("80%", 5)}{bar("44%", 5)}</div>'
                    + f'<div style="display:flex;gap:8px;">{bar("30%", 5)}{bar("24%", 5)}</div>'
                    + f'<div style="flex:1;"></div>{secondary(bar("52px", 5, "var(--divider)"), height=24, radius=4)}', phone=True)
    stars = ''.join(glyph('star', 16, 'var(--warning-mark)') for _ in range(5))
    store = ''.join(f'<div style="height:24px;border-radius:8px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:8px;padding:0 8px;">'
                    f'<div style="width:12px;height:12px;border-radius:4px;background:var(--surface3);"></div>{bar("46%", 5)}</div>' for _ in range(2))
    review = thumb(208, thumb_header('reviews', 'var(--accent-yellow)', '88px')
                   + f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("70%", 5)}</div>'
                   + f'<div style="display:flex;gap:4px;justify-content:center;">{stars}</div>{store}'
                   + f'<div style="display:flex;justify-content:center;">{bar("40%", 5, "var(--muted-fg)")}</div>')
    grid = (f'<div style="display:flex;justify-content:space-between;">'
            + kind(info, 'Инфо / промо', 'Extension New C1, C2, C3, C4')
            + kind(choice, 'Выбор', 'Extension New D6 · тема')
            + kind(form, 'Форма', 'Extension New D5 · отключение 2FA')
            + kind(stepper, 'Степпер · телефон, без ×', 'Cross-platform AM1–AM6')
            + kind(review, 'Отзыв', 'Extension New C5 · звёзды и магазины')
            + '</div>')
    return section('Виды', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}{constraints()}</div>'
    titles = title_band([
        ('попап 360 · шторка с иконкой и ×', 360, 16, '24px 24px 0 0', ('icon', 'timer_off'), True, 'Пробный период закончился — оформите подписку'),
        ('телефон 390 · шторка с иконкой без ×', 390, 16, '24px 24px 0 0', ('icon', 'vpn_lock'), False, 'Подписка добавлена: серверы появятся в списке после обновления'),
    ])
    body = (top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{titles}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
