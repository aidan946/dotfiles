"""Kitty tabs plus right-hand modules mimicking the catppuccin tmux status line."""

import os

from kitty.fast_data_types import get_boss, wcswidth
from kitty.tab_bar import as_rgb, draw_tab_with_separator

BASE, CRUST, TEXT, SURFACE0 = 0x1E1E2E, 0x11111B, 0xCDD6F4, 0x313244
MAROON, GREEN = 0xEBA0AC, 0xA6E3A1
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
    return [(GREEN, APPLICATION_ICON, app), (MAROON, SESSION_ICON, session)]


def _draw_status(screen, os_window_id, tabs_end):
    modules = _modules(os_window_id)
    # Per module: two caps, the icon, and the text with a space either side of it.
    # Plus one space between modules.
    width = sum(4 + wcswidth(icon) + wcswidth(text) for _, icon, text in modules)
    width += max(0, len(modules) - 1)
    start = screen.columns - width
    if not modules or start <= tabs_end:
        return
    screen.cursor.x = start
    for i, (color, icon, text) in enumerate(modules):
        for fg, bg, chunk in (
            (color, BASE, ""),
            (CRUST, color, icon),
            (TEXT, SURFACE0, f" {text} "),
            (SURFACE0, BASE, ""),
        ):
            screen.cursor.fg, screen.cursor.bg = as_rgb(fg), as_rgb(bg)
            screen.draw(chunk)
        if i < len(modules) - 1:
            screen.cursor.fg, screen.cursor.bg = as_rgb(TEXT), as_rgb(BASE)
            screen.draw(" ")
    screen.cursor.fg = screen.cursor.bg = 0


def draw_tab(
    draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data
):
    end = draw_tab_with_separator(
        draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data
    )
    if is_last and not extra_data.for_layout:
        _draw_status(screen, tab.os_window_id, end)
    return end
