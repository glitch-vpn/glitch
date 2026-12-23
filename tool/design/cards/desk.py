# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

SCRIM = 'background:var(--overlay);'


def win_header(blocked=False):
    """The app's window header (K1): the wordmark over the middle of the page, 56 in for the rail; at the end add, notifications,
    24, and Windows' minimise and close, 46 wide with a glyph of 10. Blocked: a dialog is open."""
    dim = 'opacity:0.4;' if blocked else ''
    apps = ''.join(f'<div style="width:{DESK_ICON_BTN}px;height:{DESK_ICON_BTN}px;display:flex;align-items:center;justify-content:center;">'
                   f'{glyph(name, 16, "var(--strong-muted)")}</div>' for name in ('add', 'notifications'))
    controls = ''.join(f'<div style="width:46px;height:{WIN_HEADER}px;display:flex;align-items:center;justify-content:center;">'
                       f'<svg width="10" height="10" viewBox="0 0 10 10" style="display:block;color:var(--fg);">'
                       f'<path d="{path}" stroke="currentColor" fill="none"></path></svg></div>'
                       for path in ('M0 4.5h10', 'M.5 .5l9 9M9.5 .5l-9 9'))
    return (f'<div style="position:relative;height:{WIN_HEADER}px;flex-shrink:0;background:var(--surface);'
            f'display:flex;align-items:center;justify-content:flex-end;">'
            f'<div style="position:absolute;left:{RAIL}px;right:0;top:0;bottom:0;display:flex;align-items:center;justify-content:center;">'
            f'{bar("72px", 12, "var(--strong-muted)")}</div>'
            f'<div style="display:flex;gap:8px;margin-right:24px;{dim}">{apps}</div>{controls}</div>')


def rail():
    items = ''.join(
        f'<div style="width:{RAIL_ITEM}px;height:{RAIL_ITEM}px;border-radius:8px;display:flex;align-items:center;justify-content:center;flex-shrink:0;'
        f'background:{"var(--surface2)" if i == 0 else "transparent"};">'
        f'{glyph(n, 24, "var(--accent-green)" if i == 0 else "var(--fg)")}</div>'
        for i, n in enumerate(('home', 'info', 'settings')))
    return (f'<div style="position:absolute;left:0;top:0;bottom:0;width:{RAIL}px;box-sizing:border-box;padding:8px;background:var(--surface);'
            f'display:flex;flex-direction:column;align-items:center;gap:8px;">{items}</div>')


def status_bar():
    return (f'<div style="height:40px;flex-shrink:0;background:var(--surface);'
            f'display:flex;align-items:center;justify-content:space-between;padding:0 16px;">'
            f'<div style="display:flex;align-items:center;gap:24px;">{bar("52px", 8, "var(--accent-green)")}{bar("72px", 8)}{bar("88px", 8)}</div>'
            f'{bar("112px", 8)}</div>')


def content_panel(content, footed=False):
    """The content's bg panel on the shell's surface (K2): its corner is rounded where the header meets the rail, and over
    a status bar (footed) where the bar does."""
    return (f'<div style="position:absolute;left:{RAIL}px;top:0;right:0;bottom:0;overflow:hidden;background:var(--bg);'
            f'border-radius:16px 0 0 {"16px" if footed else 0};">{content}</div>')


def home_simple(slid):
    """slid: under the drawer the body keeps its width and slides left, its content centred in the scrim's strip."""
    shift = f'transform:translateX(-{SIMPLE_SLIDE:g}px);' if slid else ''
    return (f'<div style="position:absolute;left:0;top:0;bottom:0;width:{SIMPLE_WINDOW - RAIL}px;{shift}display:flex;flex-direction:column;align-items:center;padding-top:80px;gap:24px;">'
            f'<div style="width:180px;height:180px;border-radius:999px;background:var(--accent-bg-blue);box-shadow:0 0 0 1px var(--border);"></div>'
            f'{bar("120px", 10)}{bar(f"{SELECT_BUTTON}px", 12)}{bar("152px", 8)}</div>')


# A value that reads keeps the neutral strong-muted ring. The add stepper's field reserves no message line, and this one has no message.
def config_field(subscription=False):
    if subscription:
        field = (f'<div style="min-height:32px;border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--strong-muted);padding:8px 12px;'
                 f'display:flex;align-items:center;font:400 14px/20px {MONO};letter-spacing:0.03em;color:var(--fg);">'
                 f'<span>https://spellbox.io/sub/8f3ac91e</span></div>')
    else:
        lines = ''.join(f'<span>{t}</span>' for t in ('[Interface]', 'PrivateKey = qL9c', 'Address = 10.8.0.2/32', '[Peer]', '...'))
        field = (f'<div style="border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--strong-muted);padding:8px 12px;'
                 f'display:flex;flex-direction:column;font:400 14px/20px {MONO};letter-spacing:0.03em;color:var(--fg);">{lines}</div>')
    return f'<div style="flex-shrink:0;">{field}</div>'


def stepper(active=2, total=4):
    return ('<div style="display:flex;gap:4px;flex-shrink:0;">'
            + ''.join(f'<div style="flex:1;height:4px;border-radius:999px;background:{"var(--accent-blue)" if i < active else "var(--surface3)"};"></div>' for i in range(total))
            + '</div>')


def formats_row():
    return (f'<div style="height:24px;display:flex;align-items:center;gap:4px;flex-shrink:0;">'
            f'<span style="font:400 12px/16px {FIRA};color:var(--strong-muted);">Supported formats</span>{glyph("keyboard_arrow_down", 12, "var(--strong-muted)")}</div>')


def server_preview(count=4):
    rows = ''.join(f'<div style="height:40px;border-radius:12px;display:flex;align-items:center;gap:12px;padding:0 12px;flex-shrink:0;">'
                   f'{flag()}{bar(f"{4 * ((140 + (i * 37) % 90) // 4)}px", 8)}<div style="flex:1;"></div>{bar("32px", 8, "var(--accent-green)")}</div>'
                   for i in range(count))
    return f'<div style="display:flex;flex-direction:column;gap:8px;">{rows}</div>'


def add_config_body(scrollbar=True, subscription=False):
    sb = ('<div style="position:absolute;right:-8px;top:4px;width:4px;height:120px;border-radius:999px;background:var(--divider);opacity:0.6;"></div>'
          if scrollbar else '')
    hint = 'Subscription checked, 24 servers ready to add' if subscription else 'Paste a config or a subscription link'
    extra = server_preview() if subscription else formats_row()
    return (f'<div style="flex:1;min-height:0;position:relative;display:flex;flex-direction:column;gap:12px;padding-top:4px;">'
            f'{stepper(3 if subscription else 2)}<span style="font:400 12px/16px {FIRA};color:var(--muted-fg);">{hint}</span>'
            f'{config_field(subscription)}{extra}'
            f'<div style="flex:1;"></div>{secondary("Add", icon="add", height=DESK_CONTROL)}{sb}</div>')


def drawer_panel(title, body, back=False, footed=False):
    foot = ',inset 0 -1px 0 0 var(--border)' if footed else ''
    lead = icon_btn('arrow_back', DESK_ICON_BTN) if back else ''
    return (f'<div style="width:{DRAWER}px;flex-shrink:0;height:100%;background:var(--surface);box-shadow:inset 1px 1px 0 0 var(--border){foot};padding:12px 16px;display:flex;flex-direction:column;">'
            f'<div style="min-height:48px;display:flex;align-items:center;gap:8px;flex-shrink:0;">{lead}'
            f'<span style="flex:1;min-width:0;font:400 16px/24px {TEK};color:var(--fg);">{title}</span>{icon_btn("close", DESK_ICON_BTN)}</div>'
            f'{body}</div>')


def drawer_box(panel):
    """The drawer fills the content's panel, whose corner cuts the scrim; the scrim covers what the 536 leave."""
    return (f'<div style="position:absolute;inset:0;display:flex;">'
            f'<div style="flex:1;min-width:0;{SCRIM}"></div>{panel}</div>')


def window(width, header, body, footer=''):
    return (f'<div style="position:relative;width:{width}px;height:730px;border-radius:16px;overflow:hidden;background:var(--bg);'
            f'box-shadow:inset 0 0 0 1px var(--border);display:flex;flex-direction:column;">{header}'
            f'<div style="position:relative;flex:1;min-height:0;background:var(--surface);">{body}</div>{footer}</div>')


def dialog_layer(dialog):
    """A dialog over a desktop window: the top bar stays outside the scrim, everything under it is covered."""
    return (f'<div style="position:absolute;left:0;right:0;top:{WIN_HEADER}px;bottom:0;{SCRIM}display:flex;align-items:center;justify-content:center;">'
            f'{dialog}</div>')


def simple_window(drawer=True, dialog=None, subscription=False):
    content = home_simple(slid=drawer)
    if drawer:
        content += drawer_box(drawer_panel('Add configuration', add_config_body(subscription=subscription), footed=True))
    body = rail() + content_panel(content, footed=True)
    html = window(SIMPLE_WINDOW, win_header(blocked=bool(dialog)), body, status_bar())
    if dialog:
        html = html[:-len('</div>')] + dialog_layer(dialog) + '</div>'
    return html


def server_rows(count, selected=1):
    rows = ''
    for i in range(count):
        sel = i == selected
        placeholder = SELECTED_ROW_PLACEHOLDER if sel else 'var(--surface3)'
        rows += (f'<div style="height:40px;border-radius:12px;display:flex;align-items:center;gap:12px;padding:0 12px;flex-shrink:0;'
                 f'background:{SELECTED_ROW if sel else "transparent"};box-shadow:none;">'
                 f'{flag(placeholder)}{bar(f"{4 * ((180 + (i * 37) % 120) // 4)}px", 8, placeholder)}<div style="flex:1;"></div>'
                 f'{bar("32px", 8, "var(--accent-green)" if i % 3 else "var(--accent-yellow)")}{bar("48px", 8, placeholder)}</div>')
    return rows


def advanced_window(drawer_body=None, title='Add configuration'):
    table = (f'<div style="width:680px;flex-shrink:0;padding:16px;display:flex;flex-direction:column;gap:16px;box-shadow:inset -1px 0 0 0 var(--border);">'
             f'<div style="height:{DESK_CONTROL}px;border-radius:8px;background:var(--surface2);display:flex;align-items:center;gap:8px;padding:0 12px;flex-shrink:0;">'
             f'{glyph("search", 16, "var(--muted-fg)")}{bar("140px", 8)}</div>'
             f'<div style="display:flex;gap:12px;padding:0 12px;">{bar("60px", 6, "var(--divider)")}<div style="flex:1;"></div>{bar("40px", 6, "var(--divider)")}{bar("48px", 6, "var(--divider)")}</div>'
             f'<div style="display:flex;flex-direction:column;gap:8px;">{server_rows(11)}</div></div>')
    footer = (f'<div style="height:64px;flex-shrink:0;padding:0 16px;box-shadow:inset 0 1px 0 0 var(--border);display:flex;align-items:center;gap:12px;">'
              f'{bar("24px", 24, "var(--surface3)")}<div style="flex:1;display:flex;flex-direction:column;gap:8px;">{bar("120px", 8)}{bar("200px", 6)}</div></div>')
    connect = (f'<div style="flex:1;min-height:0;padding:16px;display:flex;flex-direction:column;align-items:center;gap:24px;padding-top:48px;">'
               f'<div style="width:152px;height:152px;border-radius:999px;background:var(--accent-bg-blue);box-shadow:0 0 0 1px var(--border);"></div>'
               f'{bar("120px", 10)}{bar("200px", 12)}</div>')
    right = f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;">{connect}{footer}</div>'
    content = f'<div style="position:absolute;inset:0;display:flex;">{table}{right}</div>'
    if drawer_body is not None:
        content += drawer_box(drawer_panel(title, drawer_body))
    return window(1180, win_header(), rail() + content_panel(content))


def scaled(html, width, height, scale, left, top):
    return (f'<div style="position:absolute;left:{left}px;top:{top}px;width:{width * scale:g}px;height:{height * scale:g}px;">'
            f'<div style="width:{width}px;height:{height}px;transform:scale({scale});transform-origin:0 0;">{html}</div></div>')


# The icon box by the dialog's tone: destructive accent-pink on accent-bg-pink; neutral fg on surface2, no hue; warning
# (a fix that should not wait: the security update, Cross-platform K47) warning-mark on accent-bg-yellow.
DIALOG_ICON = {
    'destructive': ('var(--accent-bg-pink)', 'var(--accent-pink)'),
    'neutral': ('var(--surface2)', 'var(--fg)'),
    'warning': ('var(--accent-bg-yellow)', 'var(--warning-mark)'),
}


def dialog_card(icon_name, title, text, cancel, verb, verb_kind='danger', width='100%', scope=None, focus=True, button_height=40, tone='destructive', content='', head=''):
    """button_height: the phone's and the popup's default; DESK_CONTROL on the desktop. tone: destructive
    (the danger verb), neutral (the primary verb, an icon with no hue) or warning (the security update's plate).
    verb_kind secondary: the app's news with a way out of the app (K47), where the verb is no heavier than Later.
    content: what the news carries, under the body (K47's notes). head: what stands over the icon — the step
    indicator of a confirmation that takes two steps."""
    scope_html = ''
    if scope:
        s_icon, s_name, s_meta = scope
        scope_html = (f'<div style="display:flex;align-items:flex-start;gap:8px;padding:12px;border-radius:12px;background:var(--bg);'
                      f'box-shadow:inset 0 0 0 1px var(--border);min-width:0;">{glyph(s_icon, 16, "var(--muted-fg)", "margin-top:2px;")}'
                      f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:4px;">'
                      f'<span style="font:400 14px/20px {FIRA};color:var(--fg);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">{s_name}</span>'
                      f'<span style="font:400 12px/16px {FIRA};color:var(--muted-fg);display:-webkit-box;-webkit-box-orient:vertical;-webkit-line-clamp:2;overflow:hidden;">{s_meta}</span></div></div>')
    cancel_btn = secondary(cancel, height=button_height)
    if focus:
        cancel_btn = f'<div style="border-radius:8px;outline:2px solid var(--focus);outline-offset:2px;">{cancel_btn}</div>'
    verb_btn = {'danger': danger, 'primary': primary, 'secondary': secondary}[verb_kind](verb, height=button_height)
    plate, ink = DIALOG_ICON[tone]
    return (f'<div style="width:{width};border-radius:16px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);padding:24px;'
            f'display:flex;flex-direction:column;gap:16px;text-align:left;">{head}'
            f'<div style="width:40px;height:40px;border-radius:8px;background:{plate};display:flex;align-items:center;justify-content:center;">'
            f'{glyph(icon_name, 24, ink)}</div>'
            f'<span style="font:400 16px/24px {TEK};color:var(--fg);">{title}</span>'
            + (f'<span style="font:400 14px/20px {FIRA};color:var(--muted-fg);">{text}</span>' if text else '')
            + f'{scope_html}{content}'
            f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">{cancel_btn}{verb_btn}</div></div>')
