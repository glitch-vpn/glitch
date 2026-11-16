# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from desk import *

# The drawer header's title: its body less × and the gap beside it, and less ← as well in replaced content.
TITLE_WIDTH = DRAWER_BODY - (DESK_ICON_BTN + HEADER_GAP)
TITLE_WIDTH_WITH_BACK = TITLE_WIDTH - (DESK_ICON_BTN + HEADER_GAP)


def anatomy_simple():
    window = scaled(simple_window(), SIMPLE_WINDOW, 730, 0.5, 24, 24)
    zones = zone(136, 50, 252, 24) + zone(136, 74, 252, 289)
    marks = callouts([
        (362, 34, 28, 'хром окна', 'top-bar 40 и rail 56 — вне скрима · drawer во всю высоту: от top-bar до status bar'),
        (390, 100, 80, 'panel', '536, фиксированная · surface · слева 1 border · без радиуса и тени · padding 12 16'),
        (380, 62, 146, 'close', 'F1 ghost icon-btn 28 · close'),
        (388, 74, 186, 'header', 'от 48 · title 16/24 слева, до 2 строк · ← arrow_back в заменённом контенте'),
        (388, 220, 236, 'body', 'заполняет остаток, скролл внутри · скроллбар тонкий: на hover и при скролле'),
        (90, 290, 284, 'scrim', 'overlay, плоский, без blur · 152 = 744 − 56 − 536 · главная под ним, сдвинута влево'),
        (388, 349, 344, 'footer', 'только при действиях кроме закрытия; в степпере — secondary во всю ширину внизу тела'),
        (391, 379, 410, 'status bar', 'bottom-status-bar — вне скрима'),
    ], 428, 256, 552)
    stage = (f'<div style="position:relative;width:698px;height:552px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{window}{zones}{marks}</div>')
    return section('Анатомия · Cross-platform AS2, окно simple 744 × 730, масштаб 0.5', stage)


def anatomy_advanced():
    window = scaled(advanced_window(add_config_body(scrollbar=False)), 1180, 730, 0.4, 24, 24)
    zones = zone(288, 64, 201.6, 244)
    marks = callouts([
        (483, 55, 44, 'header', 'тот же: title 16 слева, close 28 справа'),
        (494, 140, 100, 'drawer', 'тот же drawer 536 · бокс — тело справа от rail: left 56, top 0, right 0, bottom 0'),
        (200, 200, 164, 'скрим над таблицей', 'overlay над таблицей серверов · клик по нему закрывает'),
        (494, 290, 228, 'после Done', 'drawer закрывается — возвращается главная advanced'),
    ], 528, 236, 340)
    stage = (f'<div style="position:relative;width:776px;height:340px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{window}{zones}{marks}</div>')
    return section('Тот же drawer в advanced · Cross-platform AP2, окно 1180 × 730, масштаб 0.4', stage)


def constraints():
    return section('Ограничения', ctable([
        ('when', ['Всё, что на телефоне делает шторка (F6): чтение, форма, выбор, шаги. Деструктивное → диалог (F13).']),
        ('width', ['536, максимум по ширине доступной области — с окном не растёт. В окне simple 744 скриму остаётся 152; главная не сужается — сдвигается влево вместе с дровером, что не уместилось, лежит под панелью. Центр уведомлений K30 использует этот дровер и на телефоне: ширина min(536, ширина области), в кадре 390 — во всю ширину.']),
        ('title', ['Переносится, до 2 строк, никогда не обрезается; шапка от 48 — две строки по 24.',
                   f'Заголовок {TITLE_WIDTH} = {DRAWER} − 2 × 16 − (× {DESK_ICON_BTN} + зазор {HEADER_GAP}): {budget_text(TITLE_WIDTH)}.',
                   f'С ← в заменённом контенте {TITLE_WIDTH_WITH_BACK} = {TITLE_WIDTH} − (← {DESK_ICON_BTN} + зазор {HEADER_GAP}): {budget_text(TITLE_WIDTH_WITH_BACK)}.',
                   'Локализованные заголовки подбираются под бюджет.']),
        ('close', ['×, Esc, клик по скриму. × и ← — ghost icon-btn 28: без заливки до hover, без кольца.',
                   'После полезной незавершённой работы — ссылка вставлена и проверена, серверы получены, «Add» не нажат — любое закрытие открывает F13 «Прервать добавление?». Без такой работы drawer закрывается сразу.']),
        ('back', ['В заменённом контенте ← возвращает к предыдущему. Кнопку «Отмена» не добавляем.']),
        ('stacking', ['Drawer никогда не открывает другой drawer.',
                      'Поверх может открыться диалог (F13); drawer остаётся под его скримом.',
                      'Хром окна — top-bar, rail, status bar — вне скрима drawer.']),
        ('body', ['Скроллится внутри; скроллбар тонкий, виден на hover и при скролле. Шапка и футер на месте.']),
        ('touch', ['Планшет в альбомной ориентации (ширина от 840 и высота от 480, Cross-platform K36): drawer заменяет каждую шторку F6 — в мобильном охвате токенов: контролы 40, ← и × — icon-btn 32 с зоной 48, строки 48. Ширина 536, от статус-бара системы до низа экрана; закрытие — ×, тап по скриму, системный back.']),
        ('advanced', ['Тот же drawer, отдельного вида нет: выезжает поверх тела справа от rail, скрим — над таблицей серверов. Бокс — тело справа от rail во всю высоту: left 56, top 0, right 0, bottom 0.',
                      'После Done drawer закрывается, и возвращается главная advanced.']),
        ('motion', ['См. F14.']),
    ], key_width=80))


def platforms():
    return section('Платформы', ptable(
        ['', 'попап расширения 360×600', 'мобильное 390×844', 'десктоп simple 744×730', 'десктоп advanced 1180×730', 'планшет, альбомный 1280×800'],
        [
            ['чтение, форма, шаги', 'sheet (F6)', 'sheet (F6)', 'drawer (F12)', 'drawer (F12)', 'drawer (F12) · touch'],
            ['выбор и меню', 'sheet (F6)', 'sheet (F6)', 'по контенту: dropdown или drawer', 'по контенту: dropdown или drawer', 'drawer (F12) · touch; меню ⋮ и долгого нажатия — F18'],
            ['деструктивное действие или уход из приложения', 'dialog (F13)', 'dialog (F13)', 'dialog (F13) · top-bar вне скрима', 'dialog (F13) · top-bar вне скрима', 'dialog (F13), 358'],
            ['промо при открытии', 'баннер (вид F13, G9)', '—', '—', '—', '—'],
        ],
        '208px repeat(5,minmax(0,1fr))'))


def mini_window(body, panel=''):
    rail_items = ('<div style="width:12px;height:12px;border-radius:4px;background:var(--accent-blue);"></div>'
                  + ''.join('<div style="width:8px;height:8px;border-radius:4px;background:var(--surface3);"></div>' for _ in range(2)))
    drawer = ''
    if panel:
        drawer = (f'<div style="position:absolute;left:20px;top:12px;right:0;bottom:12px;{SCRIM}"></div>'
                  f'<div style="position:absolute;top:12px;right:0;bottom:12px;width:144px;box-sizing:border-box;background:var(--surface);box-shadow:inset 1px 0 0 0 var(--border);padding:4px 8px;display:flex;flex-direction:column;gap:8px;">'
                  f'{panel}</div>')
    return (f'<div style="position:relative;width:240px;height:196px;border-radius:8px;overflow:hidden;background:var(--bg);box-shadow:0 0 0 1px var(--border);">'
            f'<div style="height:12px;background:var(--surface);box-shadow:inset 0 -1px 0 0 var(--border);display:flex;justify-content:flex-end;align-items:center;gap:4px;padding:0 4px;">'
            f'{bar("3px", 3, "var(--fg)")}{bar("3px", 3, "var(--fg)")}</div>'
            f'<div style="position:absolute;left:0;top:12px;bottom:12px;width:20px;display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:4px;background:var(--surface);">{rail_items}</div>'
            f'<div style="position:absolute;left:24px;right:0;top:12px;bottom:12px;">{body}</div>'
            f'<div style="position:absolute;left:0;right:0;bottom:0;height:12px;background:var(--surface);box-shadow:inset 0 1px 0 0 var(--border);display:flex;align-items:center;gap:8px;padding:0 4px;">'
            f'{bar("16px", 3, "var(--accent-green)")}{bar("24px", 3)}</div>{drawer}</div>')


def mini_header(back=False):
    lead = icon_btn('arrow_back', 12, 12, 4) if back else ''
    return (f'<div style="display:flex;align-items:center;gap:4px;flex-shrink:0;min-height:12px;">{lead}{bar("52px", 6, "var(--divider)")}'
            f'<div style="flex:1;"></div>{icon_btn("close", 12, 12, 4)}</div>')


def mini_home():
    return ('<div style="position:absolute;left:12px;top:24px;width:48px;height:48px;border-radius:999px;background:var(--accent-bg-blue);"></div>'
            f'<div style="position:absolute;left:8px;top:84px;display:flex;flex-direction:column;gap:4px;align-items:center;width:56px;">{bar("40px", 4)}{bar("52px", 4)}</div>')


def mini_steps(gap=4):
    return (f'<div style="display:flex;gap:{gap}px;">'
            + ''.join(f'<div style="flex:1;height:2px;border-radius:999px;background:{"var(--accent-blue)" if i < 2 else "var(--surface3)"};"></div>' for i in range(4))
            + '</div>')


def kinds():
    form = mini_window(mini_home(), panel=(
        mini_header() + mini_steps()
        + f'<div style="height:44px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);padding:4px;display:flex;flex-direction:column;gap:4px;">'
          f'{bar("50%", 3)}{bar("70%", 3)}{bar("40%", 3)}</div>{bar("60%", 3)}<div style="flex:1;"></div>'
        + secondary(bar('32px', 3, 'var(--divider)'), height=16, radius=4)))
    rows = ''.join(f'<div style="height:16px;border-radius:4px;box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:4px;padding:0 4px;">'
                   f'{bar("8px", 6, "var(--surface3)")}{bar("40%", 3)}</div>' for _ in range(3))
    info = mini_window(mini_home(), panel=(
        mini_header() + f'<div style="display:flex;align-items:center;gap:4px;">{glyph("check_circle", 12, "var(--accent-green-fg)")}{bar("60%", 4)}</div>'
        + bar('80%', 3) + rows + '<div style="flex:1;"></div>' + secondary(bar('24px', 3, 'var(--divider)'), height=16, radius=4)))
    replaced = mini_window(mini_home(), panel=(
        mini_header(back=True) + ''.join(f'<div style="height:16px;border-radius:4px;background:{SELECTED_ROW if i == 1 else "transparent"};'
                                         f'box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:4px;padding:0 4px;">'
                                         f'{bar("6px", 6, SELECTED_ROW_PLACEHOLDER if i == 1 else "var(--surface3)")}'
                                         f'{bar("46%", 3, SELECTED_ROW_PLACEHOLDER if i == 1 else "var(--surface3)")}</div>' for i in range(5))))
    adv_rows = ''.join(f'<div style="height:8px;border-radius:4px;box-shadow:inset 0 0 0 1px var(--surface3);'
                       f'background:{SELECTED_ROW if i == 2 else "transparent"};"></div>' for i in range(11))
    advanced = (f'<div style="position:relative;width:240px;height:148px;border-radius:8px;overflow:hidden;background:var(--bg);box-shadow:0 0 0 1px var(--border);">'
                f'<div style="height:8px;background:var(--surface);box-shadow:inset 0 -1px 0 0 var(--border);"></div>'
                f'<div style="position:absolute;left:0;top:8px;bottom:0;width:16px;background:var(--surface);display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:4px;">'
                f'<div style="width:8px;height:8px;border-radius:4px;background:var(--accent-blue);"></div>{bar("6px", 6, "var(--surface3)")}{bar("6px", 6, "var(--surface3)")}</div>'
                f'<div style="position:absolute;left:20px;top:8px;bottom:0;width:136px;box-shadow:inset -1px 0 0 0 var(--border);padding:4px;display:flex;flex-direction:column;gap:4px;">'
                f'<div style="height:8px;border-radius:4px;background:var(--surface2);box-shadow:inset 0 0 0 1px var(--border);"></div>{adv_rows}</div>'
                f'<div style="position:absolute;left:156px;right:0;top:8px;bottom:0;display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:12px;">'
                f'<div style="width:32px;height:32px;border-radius:999px;background:var(--accent-bg-blue);"></div>{bar("40px", 3)}</div>'
                f'<div style="position:absolute;left:16px;top:8px;right:0;bottom:0;{SCRIM}"></div>'
                f'<div style="position:absolute;top:8px;right:0;bottom:0;display:flex;">'
                f'<div style="width:108px;flex-shrink:0;background:var(--surface);box-shadow:inset 1px 0 0 0 var(--border);padding:4px 8px;display:flex;flex-direction:column;gap:4px;">'
                f'{mini_header()}{mini_steps(4)}'
                f'<div style="height:32px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);padding:4px;display:flex;flex-direction:column;gap:4px;">'
                f'{bar("60%", 3)}{bar("80%", 3)}</div><div style="flex:1;"></div>{secondary(bar("24px", 3, "var(--divider)"), height=12, radius=4)}</div></div></div>')
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(form, 'Форма / степпер', 'Cross-platform AS1–AS5', 240)
            + kind(info, 'Инфо / чтение', 'Cross-platform AS6 · Subscription added', 240)
            + kind(replaced, 'Заменённый контент · ← назад', 'Cross-platform SS4, SS5, AS12', 240)
            + kind(advanced, 'Тот же drawer в advanced', 'Cross-platform AP1–AP6 · скрим над таблицей', 240)
            + '</div>')
    return section('Виды', grid)


def build():
    left = f'<div style="display:flex;flex-direction:column;gap:24px;flex-shrink:0;">{anatomy_simple()}{anatomy_advanced()}</div>'
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{left}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    titles = title_band([
        ('drawer 536 · ×', 536, 16, '0', None, True, 'Добавить конфигурацию из ссылки подписки, файла конфигурации или QR-кода с другого устройства'),
        ('drawer 536 · ← и ×', 536, 16, '0', 'arrow_back', True, 'Добавить конфигурацию из ссылки подписки, файла или QR-кода с другого устройства'),
    ], button_size=DESK_ICON_BTN)
    body = (top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{platforms()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{titles}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
