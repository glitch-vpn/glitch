# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from desk import *
from f6 import PANEL, nav_pill


def devices_screen():
    """Extension New E3b under the scrim: back bar, three device cards, bottom nav."""
    cards = ''
    for icon_name in ['extension', 'smartphone', 'send']:
        cards += (f'<div style="height:56px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);'
                  f'display:flex;align-items:center;gap:12px;padding:0 12px;">{glyph(icon_name, 16, "var(--strong-muted)")}'
                  f'<div style="flex:1;display:flex;flex-direction:column;gap:8px;">{bar("88px", 8)}{bar("152px", 6)}</div>{glyph("more_vert", 16, "var(--muted-fg)")}</div>')
    return (f'<div style="height:48px;background:var(--surface);display:flex;align-items:center;gap:8px;padding:0 16px;">'
            f'{glyph("arrow_back", 24)}{bar("112px", 10)}<div style="flex:1;"></div>{bar("28px", 8)}</div>'
            f'<div style="position:absolute;left:16px;right:16px;top:64px;display:flex;flex-direction:column;gap:8px;">{cards}</div>{nav_pill()}')


E3B = ('delete_forever', 'Удалить устройство?', 'Устройство выйдет из аккаунта, его слот освободится.', 'Отмена', 'Удалить')
EXIT = ('playlist_remove', 'Stop adding?',
        'Nothing will be saved.', 'Cancel', 'Stop')
DISGUISE = ('visibility_off', 'Switch to Fast Weather?', 'The app closes. The VPN stays on.', 'Cancel', 'Switch')


def anatomy():
    dialog = dialog_card(*E3B, scope=('smartphone', 'Телефон мамы', 'Samsung Galaxy S24 Ultra Enterprise Edition, Android 14'))
    frame = (f'<div style="position:absolute;left:32px;top:24px;width:360px;height:600px;border-radius:16px;overflow:hidden;'
             f'background:var(--bg);box-shadow:0 0 0 1px var(--border);">{devices_screen()}'
             f'<div style="position:absolute;inset:0;{SCRIM}display:flex;align-items:center;justify-content:center;padding:16px;">{dialog}</div></div>')
    marks = callouts([
        (332, 84, 60, 'scrim', 'overlay, плоский, без blur · тап ничего не делает'),
        (376, 168, 132, 'card', 'по центру · радиус 16 · surface · ring 1 border · без тени · padding 24 · gap 16 · ширина колонки − 16 с каждой стороны'),
        (112, 196, 204, 'icon', 'бокс 40 r8 · глиф 24 · деструктив: accent-bg-pink + accent-pink · нейтральный: surface2 + fg'),
        (240, 248, 256, 'title', 'title 16/24 · вопрос с глаголом · до 2 строк, не обрезается'),
        (362, 286, 304, 'body', 'body 14/20 · muted-fg · последствие, никогда не «Вы уверены?»'),
        (364, 360, 360, 'scope', 'необязательно · имя fg в одну строку, ниже модель muted-fg до 2 строк · иконка 16 · bg, ring border, радиус 12, padding 12'),
        (364, 440, 428, 'actions', 'две F1 равной ширины, gap 12 · «Отмена» слева, глагол справа (danger; у нейтрального — primary)'),
        (137, 462, 492, 'focus', 'на «Отмена»: Enter нажимает Отмену · Tab и стрелки заперты в диалоге'),
    ], 440, 264, 648)
    stage = (f'<div style="position:relative;width:720px;height:648px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{frame}{marks}</div>')
    return section('Анатомия · Extension New E3b, попап 360 × 600', stage)


def desktop():
    dialog = dialog_card(*EXIT, width='400px', button_height=DESK_CONTROL)
    window = scaled(simple_window(dialog=dialog, subscription=True), SIMPLE_WINDOW, 730, 0.5, 24, 24)
    marks = callouts([
        (340, 34, 36, 'top-bar вне скрима', 'add и уведомления заблокированы — 0.4 · кнопки окна живые'),
        (370, 120, 104, 'drawer под скримом', 'F12 после полезной работы · остаётся открытым'),
        (310, 214, 176, 'dialog 400', 'по центру области под top-bar · при любой ширине окна'),
        (48, 300, 260, 'скрим', 'overlay, плоский · rail, тело, status bar и drawer — под ним'),
    ], 428, 200, 416)
    stage = (f'<div style="position:relative;width:642px;height:416px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{window}{marks}</div>')
    return section('Десктоп · Cross-platform AS7, окно simple 744 × 730, масштаб 0.5', stage)


def exit_specimen():
    dialog = dialog_card(*EXIT, width='400px', button_height=DESK_CONTROL)
    stage = (f'<div style="position:relative;width:448px;height:416px;border-radius:8px;background:var(--bg);overflow:hidden;'
             f'display:flex;align-items:center;justify-content:center;">'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div><div style="position:relative;">{dialog}</div>'
             f'<span style="position:absolute;left:16px;top:16px;font:400 12px/16px {MONO};color:var(--muted-fg);">1 : 1 · 400</span></div>')
    return section('Прервать добавление? · выход после полезной работы', stage)


def neutral_specimen():
    dialog = dialog_card(*DISGUISE, verb_kind='primary', width='358px', tone='neutral')
    stage = (f'<div style="position:relative;width:406px;height:360px;border-radius:8px;background:var(--bg);overflow:hidden;'
             f'display:flex;align-items:center;justify-content:center;">'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div><div style="position:relative;">{dialog}</div>'
             f'<span style="position:absolute;left:16px;top:16px;font:400 12px/16px {MONO};color:var(--muted-fg);">1 : 1 · 358</span></div>')
    return section('Нейтральное подтверждение · Cross-platform NM35, смена облика', stage)


# The app's news with a way out of it: a newer version (Cross-platform K47, B-0149). Its notes are the release's own,
# in the user's language; the verb opens the place the app was installed from.
RELEASE_NOTES = [
    'Auto picks the fastest server sooner after a network change.',
    'A slow subscription no longer holds up the update of the others.',
]


def release_content(security=False):
    warning = (f'<div style="display:flex;align-items:center;gap:8px;padding:12px;border-radius:12px;background:var(--accent-bg-yellow);'
               f'box-shadow:inset 0 0 0 1px var(--warning-mark);">{glyph("warning", 16, "var(--warning-mark)")}'
               f'<span style="font:400 12px/16px {FIRA};color:var(--warning-fg);">This version fixes a security issue.</span></div>'
               if security else '')
    installed = (f'<div style="display:flex;align-items:baseline;gap:8px;">'
                 f'<span style="font:500 12px/16px {TEK};color:var(--muted-fg);">Installed</span>'
                 f'<span style="font:400 12px/16px {MONO};color:var(--strong-muted);">1.0.1</span></div>')
    notes = ''.join(f'<span style="font:400 14px/20px {FIRA};color:var(--strong-muted);">{n}</span>' for n in RELEASE_NOTES)
    opens = f'<span style="font:400 12px/16px {FIRA};color:var(--muted-fg);">{"Opens the release on GitHub." if security else "Opens Google Play."}</span>'
    return f'{warning}{installed}<div style="display:flex;flex-direction:column;gap:8px;">{notes}</div>{opens}'


def release_specimen():
    plain = dialog_card('download', 'Glitch VPN 1.4.0', '', 'Later', 'Update', verb_kind='secondary', width='358px',
                        tone='neutral', content=release_content())
    security = dialog_card('shield_lock', 'Glitch VPN 1.4.1', '', 'Later', 'Update', verb_kind='secondary', width='358px',
                           tone='warning', content=release_content(security=True))
    stage = (f'<div style="position:relative;width:812px;height:440px;border-radius:8px;background:var(--bg);overflow:hidden;'
             f'display:flex;align-items:center;justify-content:center;gap:32px;">'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div><div style="position:relative;">{plain}</div>'
             f'<div style="position:relative;">{security}</div>'
             f'<span style="position:absolute;left:16px;top:16px;font:400 12px/16px {MONO};color:var(--muted-fg);">1 : 1 · 358</span></div>')
    return section('Новость со ссылкой наружу · Cross-platform K47, новая версия и исправление безопасности · approved 2026-12-04 B-0149', stage)


def constraints():
    table = ctable([
        ('when', ['Деструктивное: необратимое действие или потеря сделанной работы — иконка accent-pink на accent-bg-pink, глагол — кнопка danger.',
                  'Нейтральное подтверждение: действие не разрушает, но его последствие пользователь принимает заранее — смена облика закрывает приложение (NM35). Иконка без цвета — fg на surface2, глагол — F1 primary. Остальное как у деструктивного.',
                  'Новость приложения со ссылкой наружу (approved 2026-12-04 B-0149, Cross-platform K47): пришла новая версия. Иконка download — fg на surface2; исправление безопасности — тон warning: shield_lock в warning-mark на accent-bg-yellow и предупреждение F5 первым в содержимом. Заголовок — что пришло, не вопрос («Glitch VPN 1.4.0»); под ним установленная версия, заметки выпуска до 400 знаков и строка, куда ведёт глагол (body-s muted-fg). Глагол Update — F1 secondary, открывает Google Play или страницу выпуска: не тяжелее «Later», primary не берётся (B-0654). Сборка GitHub на Android (approved 2026-12-04 B-0149) скачивает выпуск сама: строка над кнопками — место состояния: во время загрузки полоса K17 с мегабайтами, «Later» становится «Cancel», глагол disabled до конца; сбой — строка в danger-fg и Try again.',
                  'Всё остальное — sheet (F6) или drawer (F12).']),
        ('title', ['Вопрос с глаголом: «Выйти из аккаунта?», «Удалить устройство?», «Прервать добавление?».',
                   'Тело называет последствие — никогда не «Вы уверены?».',
                   'Переносится, до 2 строк, никогда не обрезается.',
                   f'Диалог в попапе, заголовок 280 = 328 − 2 × 24: {budget_text(280)}.',
                   f'Диалог на телефоне, заголовок 310 = 358 − 2 × 24: {budget_text(310)}.',
                   f'Диалог на десктопе, заголовок 352 = 400 − 2 × 24: {budget_text(352)}.',
                   'Локализованные заголовки подбираются под бюджет.']),
        ('exit', ['Закрытие sheet или drawer — ×, Esc, скрим, свайп — после полезной незавершённой работы (ссылка вставлена и проверена, серверы получены, «Add» не нажат) открывает «Прервать добавление?». Без такой работы закрытие мгновенное.',
                  'EN: «Stop adding?» · «Nothing will be saved.» · Cancel · Stop (danger).']),
        ('address', ['Ссылка наружу (approved 2026-12-04 B-0651, Cross-platform K48): нейтральный «Open this link?» перед открытием ссылки из текста провайдера — иконка arrow_outward; scope — хост своей строкой, row-title fg, переносится по точкам и не обрезается, под ним полный адрес code-s strong-muted.',
                     'На всех оболочках адрес переносится по токенам — 1 строка, 2, дальше 2.5 строки с прокруткой вниз и ползунком 4 divider. Прокручивается адрес, не диалог.',
                     'Open — F1 secondary, как Update новости: уводит из приложения и не тяжелее «Cancel». http — знак unencrypted K8 после хоста. TV — не диалог, а свой экран с QR (K48).']),
        ('actions', ['Две кнопки равной ширины: «Отмена» слева, глагол справа — на всех ОС; глагол danger, у нейтрального — primary; глагол, уводящий из приложения (новость, ссылка наружу), — secondary. Без третьей кнопки и без ×.']),
        ('dismiss', ['«Отмена», Esc, системный back. Тап по скриму ничего не делает.']),
        ('focus', ['На «Отмена»: Enter нажимает «Отмену». Tab и стрелки заперты в диалоге.']),
        ('size', ['Попап и телефон: ширина колонки минус 16 с каждой стороны.',
                  'Десктоп: 400 при любой ширине окна. Top-bar окна — вне скрима: add и уведомления disabled 0.4, кнопки окна живые. Rail, тело, status bar и открытый drawer — под скримом.',
                  'Высота по контенту, без внутреннего скролла. Не помещается — значит, это не диалог. Заметки новой версии поэтому держатся бюджета 400 знаков.']),
        ('look', ['Скрим — плоский overlay, без blur. У карточки нет тени: хватает кольца.']),
        ('stacking', ['Диалог никогда не открывается поверх диалога. Поверх sheet или drawer — можно.']),
        ('after', ['Фокус возвращается на элемент, который открыл диалог.']),
        ('motion', ['См. F14.']),
    ], key_width=80)
    platforms = ptable(['где', 'ширина', 'по центру'], [
        ['попап 360×600', '328 = 360 − 2 × 16', 'попапа'],
        ['мобильное 390×844', '358 = 390 − 2 × 16', 'экрана'],
        ['десктоп 744 / 1180', '400', 'области под top-bar'],
        ['планшет, обе ориентации', '358, как на телефоне', 'экрана'],
    ], '152px minmax(0,1fr) 136px')
    return (f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:24px;">'
            f'{section("Ограничения", table)}{section("Платформы", platforms)}</div>')


def mini_dialog(icon_name, scope=False, width=196, neutral=False):
    scope_html = ''
    if scope:
        scope_html = (f'<div style="border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:flex-start;gap:4px;padding:8px;">'
                      f'{glyph("smartphone", 12, "var(--muted-fg)")}<div style="flex:1;display:flex;flex-direction:column;gap:4px;">{bar("44%", 4, "var(--strong-muted)")}{bar("90%", 4)}{bar("60%", 4)}</div></div>')
    verb_btn = (primary(bar('28px', 4, 'var(--divider)'), height=24, n=2, radius=4) if neutral
                else danger(bar('28px', 4, 'var(--accent-pink)'), height=24, radius=4))
    plate, ink = DIALOG_ICON['neutral' if neutral else 'destructive']
    return (f'<div style="width:{width}px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);padding:12px;'
            f'display:flex;flex-direction:column;gap:8px;">'
            f'<div style="width:24px;height:24px;border-radius:8px;background:{plate};display:flex;align-items:center;justify-content:center;">'
            f'{glyph(icon_name, 16, ink)}</div>{bar("62%", 8, "var(--divider)")}'
            f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("70%", 5)}</div>{scope_html}'
            f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">{secondary(bar("28px", 4, "var(--divider)"), height=24, radius=4)}{verb_btn}</div></div>')


def thumb(under, over):
    return (f'<div style="position:relative;width:220px;height:300px;border-radius:8px;background:var(--bg);overflow:hidden;box-shadow:0 0 0 1px var(--border);">'
            f'{under}<div style="position:absolute;inset:0;{SCRIM}display:flex;align-items:center;justify-content:center;">{over}</div></div>')


def thumb_home():
    return (f'<div style="height:32px;background:var(--surface);display:flex;align-items:center;justify-content:space-between;padding:0 8px;">'
            f'{bar("56px", 8)}<div style="width:12px;height:12px;border-radius:999px;background:var(--accent-bg-green);"></div></div>'
            f'<div style="position:absolute;left:8px;right:8px;top:40px;display:flex;flex-direction:column;gap:8px;">'
            + ''.join(f'<div style="height:32px;border-radius:8px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);"></div>' for _ in range(3))
            + '</div><div style="position:absolute;left:0;right:0;bottom:8px;display:flex;justify-content:center;">'
              '<div style="height:32px;width:152px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div></div>')


def phone_sheet_under():
    """Cross-platform AM7 under the dialog: the phone add sheet with a checked subscription, no ×."""
    top = (f'<div style="height:24px;display:flex;align-items:center;justify-content:space-between;padding:0 12px;">{bar("20px", 5)}{bar("28px", 5)}</div>'
           f'<div style="height:32px;display:flex;align-items:center;justify-content:center;">{bar("72px", 8)}</div>')
    steps = ''.join(f'<div style="flex:1;height:4px;border-radius:999px;background:{"var(--accent-blue)" if i < 3 else "var(--surface3)"};"></div>' for i in range(4))
    sheet = (f'<div style="position:absolute;left:0;right:0;bottom:0;height:232px;border-radius:16px 16px 0 0;{PANEL}padding:4px 8px 8px;display:flex;flex-direction:column;gap:8px;">'
             f'<div style="width:32px;height:4px;border-radius:999px;background:var(--divider);opacity:0.8;align-self:center;"></div>'
             f'<div style="display:flex;align-items:center;gap:8px;min-height:20px;">{glyph("vpn_lock", 12)}{bar("80px", 8, "var(--divider)")}</div>'
             f'<div style="display:flex;gap:4px;">{steps}</div>'
             f'<div style="height:24px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;padding:0 8px;">{bar("70%", 4, "var(--strong-muted)")}</div>'
             + ''.join(f'<div style="height:20px;border-radius:4px;box-shadow:inset 0 0 0 1px var(--surface3);display:flex;align-items:center;gap:4px;padding:0 4px;">{bar("12px", 8, "var(--surface3)")}{bar("40%", 4)}</div>' for _ in range(3))
             + '</div>')
    return top + f'<div style="position:absolute;inset:0;{SCRIM}"></div>{sheet}'


def kinds():
    e2 = thumb(thumb_home(), mini_dialog('logout'))
    e3b = thumb(thumb_home(), mini_dialog('delete_forever', scope=True))
    exit_kind = thumb(phone_sheet_under(), mini_dialog('playlist_remove'))
    banner_card = (f'<div style="width:188px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);overflow:hidden;display:flex;flex-direction:column;position:relative;">'
                   f'<div style="aspect-ratio:16/9;background:repeating-linear-gradient(135deg,var(--surface2) 0 4px,var(--surface3) 4px 8px);"></div>'
                   f'<div style="position:absolute;top:8px;right:8px;">{icon_btn("close", 20, 12, 4, tonal=True)}</div>'
                   f'<div style="padding:12px;display:flex;flex-direction:column;gap:8px;">{bar("74%", 8, "var(--divider)")}'
                   f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("64%", 5)}</div>'
                   f'<div style="margin:4px 4px 0;">{primary(bar("60px", 4, "var(--divider)"), height=24, n=2, radius=4)}</div></div></div>')
    banner = thumb(thumb_home(), banner_card)
    neutral = thumb(thumb_home(), mini_dialog('visibility_off', neutral=True))
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(e2, 'Деструктивный', 'Extension New E2 · выход', 224)
            + kind(e3b, 'Деструктивный + scope', 'Extension New E3b · удаление устройства', 224)
            + kind(exit_kind, 'Выход после полезной работы', 'Cross-platform AS7 (drawer), AM7 (шторка) · «Stop adding?»', 224)
            + kind(neutral, 'Нейтральное подтверждение', 'Cross-platform NM35 · смена облика · иконка без цвета, глагол primary', 224)
            + kind(banner, 'Баннер · промо — исключение', 'Extension New G9 · × tonal icon-btn 32 в углу — подложка поверх картинки, Esc и клик по скриму · картинка сверху · без тени', 224)
            + '</div>')
    return section('Виды', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}{constraints()}</div>'
    mid = f'<div style="display:flex;gap:24px;align-items:flex-start;">{desktop()}{exit_specimen()}</div>'
    titles = title_band([
        ('диалог в попапе 328', 328, 24, '16px', None, False, 'Удалить устройство «Телефон мамы» из этого аккаунта?'),
        ('диалог на телефоне 358', 358, 24, '16px', None, False, 'Удалить подписку «Spellbox Premium» вместе с её серверами?'),
        ('диалог на десктопе 400', 400, 24, '16px', None, False, 'Закрыть без добавления подписки и всех её проверенных серверов?'),
    ])
    body = (top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{mid}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{neutral_specimen()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{release_specimen()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{titles}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
