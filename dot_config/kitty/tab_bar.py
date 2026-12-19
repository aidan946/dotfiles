"""Kitty tabs plus right-hand modules using the current terminal theme."""

import os

from kitty.fast_data_types import get_boss, wcswidth
from kitty.tab_bar import as_rgb, draw_tab_with_separator

APPLICATION_ICON = "\ue795\u0020"
SESSION_ICON = "\uf1ae\u0020"


def _modules(os_window_id):
    manager = get_boss().os_window_map.get(os_window_id)
    tab = manager and manager.active_tab
    if not tab:
        return []
    app = os.path.basename(tab.get_exe_of_active_window() or "")
    # Kitty only has a session name when launched from a session file.
    session = tab.active_session_name or os.path.basename(
        tab.get_cwd_of_active_window() or ""
    )
    return [(APPLICATION_ICON, app), (SESSION_ICON, session)]


def _draw_status(screen, os_window_id, tabs_end, colors):
    base = int(colors.default_bg)
    accent, on_accent = int(colors.active_bg), int(colors.active_fg)
    panel, text_color = int(colors.inactive_bg), int(colors.inactive_fg)
    modules = _modules(os_window_id)
    # Per module: two caps, the icon, and the text with a space either side of it.
    # Plus one space between modules.
    width = sum(4 + wcswidth(icon) + wcswidth(text) for icon, text in modules)
    width += max(0, len(modules) - 1)
    start = screen.columns - width
    if not modules or start <= tabs_end:
        return
    screen.cursor.x = start
    for i, (icon, text) in enumerate(modules):
        for fg, bg, chunk in (
            (accent, base, ""),
            (on_accent, accent, icon),
            (text_color, panel, f" {text} "),
            (panel, base, ""),
        ):
            screen.cursor.fg, screen.cursor.bg = as_rgb(fg), as_rgb(bg)
            screen.draw(chunk)
        if i < len(modules) - 1:
            screen.cursor.fg, screen.cursor.bg = as_rgb(text_color), as_rgb(base)
            screen.draw(" ")
    screen.cursor.fg = screen.cursor.bg = 0


def draw_tab(
    draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data
):
    # Kitty supplies the current palette on every redraw, including theme reloads.
    bg = int(draw_data.default_bg)
    badge = int(draw_data.active_bg if tab.is_active else draw_data.inactive_fg)
    label = int(draw_data.active_fg if tab.is_active else draw_data.inactive_bg)
    panel, text = int(draw_data.inactive_bg), int(draw_data.inactive_fg)
    title = (
        f"{{fmt.bg._{bg:06x}}}{{fmt.fg._{badge:06x}}}"
        f"{{fmt.fg._{label:06x}}}{{fmt.bg._{badge:06x}}}{{index}} "
        f"{{fmt.fg._{text:06x}}}{{fmt.bg._{panel:06x}}} {draw_data.title_template}"
        f"{{fmt.fg._{panel:06x}}}{{fmt.bg._{bg:06x}}} {{fmt.fg.default}}"
    )
    draw_data = draw_data._replace(title_template=title, active_title_template=title)
    end = draw_tab_with_separator(
        draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data
    )
    if is_last and not extra_data.for_layout:
        _draw_status(screen, tab.os_window_id, end, draw_data)
    return end
