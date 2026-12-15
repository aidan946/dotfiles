{ ... }:

{
  xdg.configFile."kitty/tab_bar.py".source = ../kitty/kitty-tab-bar.py;

  programs.kitty = {
    enable = true;
    package = null;
    settings = {
      font_family = "Maple Mono";
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";
      font_size = 16.0;
      # font_features = "Maple Mono +cv31 +cv32 +cv33 +cv34 +cv35 +cv36 +cv37 +cv38 +cv66 +ss03 +ss10 +ss11";

      touch_scroll_multiplier = 3.0;
      sync_to_monitor = false;
      scrollback_lines = 10000;
      focus_follows_mouse = true;
      repaint_delay = 8;
      input_delay = 2;
      window_padding_width = 8;
      hide_window_decorations = true;
      enabled_layouts = "splits,stack";

      tab_bar_edge = "top";
      tab_bar_margin_width = 8;
      tab_bar_margin_height = "8 0";
      tab_bar_style = "custom";
      tab_bar_min_tabs = 1;
      tab_separator = ''""'';
      tab_title_template = "{title if len(title) <= 24 else title[:23] + chr(8230)}";

      wayland_titlebar_color = "system";
      macos_titlebar_color = "system";
    };
    keybindings = {
      "shift+enter" = "send_text all \\n";
      "ctrl+shift+t" = "new_tab_with_cwd";
      "ctrl+shift+n" = "new_os_window_with_cwd";
      "ctrl+shift+o" = "launch --location=vsplit --cwd=current";
      "ctrl+shift+e" = "launch --location=hsplit --cwd=current";
      "ctrl+shift+enter" = "toggle_layout stack";
      "ctrl+alt+left" = "neighboring_window left";
      "ctrl+alt+right" = "neighboring_window right";
      "ctrl+alt+up" = "neighboring_window up";
      "ctrl+alt+down" = "neighboring_window down";
      "ctrl+enter" = "toggle_fullscreen";
      "alt+1" = "goto_tab 1";
      "alt+2" = "goto_tab 2";
      "alt+3" = "goto_tab 3";
      "alt+4" = "goto_tab 4";
      "alt+5" = "goto_tab 5";
      "alt+6" = "goto_tab 6";
      "alt+7" = "goto_tab 7";
      "alt+8" = "goto_tab 8";
    };
  };
}
