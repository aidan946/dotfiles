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
      tab_title_template = "{fmt.bg._1e1e2e}{fmt.fg._9399b2}{fmt.fg._11111b}{fmt.bg._9399b2}{index} {fmt.fg._cdd6f4}{fmt.bg._313244} {title if len(title) <= 24 else title[:23] + chr(8230)}{fmt.fg._313244}{fmt.bg._1e1e2e} {fmt.fg.default}";
      active_tab_title_template = "{fmt.bg._1e1e2e}{fmt.fg._cba6f7}{fmt.fg._11111b}{fmt.bg._cba6f7}{index} {fmt.fg._cdd6f4}{fmt.bg._45475a} {title if len(title) <= 24 else title[:23] + chr(8230)}{fmt.fg._45475a}{fmt.bg._1e1e2e} {fmt.fg.default}";

      foreground = "#CDD6F4";
      background = "#1E1E2E";
      selection_foreground = "#1E1E2E";
      selection_background = "#F5E0DC";
      cursor = "#F5E0DC";
      cursor_text_color = "#1E1E2E";
      url_color = "#F5E0DC";
      active_border_color = "#B4BEFE";
      inactive_border_color = "#6C7086";
      bell_border_color = "#F9E2AF";
      wayland_titlebar_color = "system";
      macos_titlebar_color = "system";
      active_tab_foreground = "#11111B";
      active_tab_background = "#CBA6F7";
      inactive_tab_foreground = "#CDD6F4";
      inactive_tab_background = "#1E1E2E";
      tab_bar_background = "#1E1E2E";
      mark1_foreground = "#1E1E2E";
      mark1_background = "#B4BEFE";
      mark2_foreground = "#1E1E2E";
      mark2_background = "#CBA6F7";
      mark3_foreground = "#1E1E2E";
      mark3_background = "#74C7EC";
      color0 = "#45475A";
      color1 = "#F38BA8";
      color2 = "#A6E3A1";
      color3 = "#F9E2AF";
      color4 = "#89B4FA";
      color5 = "#F5C2E7";
      color6 = "#94E2D5";
      color7 = "#BAC2DE";
      color8 = "#585B70";
      color9 = "#F38BA8";
      color10 = "#A6E3A1";
      color11 = "#F9E2AF";
      color12 = "#89B4FA";
      color13 = "#F5C2E7";
      color14 = "#94E2D5";
      color15 = "#A6ADC8";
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
