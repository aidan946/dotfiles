{ lib, ... }:

{
  xdg.configFile."kitty/tab_bar.py".source = ../kitty/kitty-tab-bar.py;

  programs.kitty = {
    enable = true;
    package = null;
    settings = {
      font_family = "CommitMono";
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";
      font_size = 16.0;

      touch_scroll_multiplier = 3.0;
      sync_to_monitor = false;
      scrollback_lines = 10000;
      focus_follows_mouse = true;
      repaint_delay = 8;
      input_delay = 2;
      window_padding_width = 12;
      hide_window_decorations = true;
      enabled_layouts = "splits,stack";

      tab_bar_edge = "top";
      tab_bar_margin_width = 8;
      tab_bar_margin_height = "8 0";
      tab_bar_style = "custom";
      tab_bar_min_tabs = 2;
      # Radon's italics overhang their cell and get clipped.
      active_tab_font_style = "bold";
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
    }
    // lib.genAttrs' (lib.range 1 8) (
      n: lib.nameValuePair "alt+${toString n}" "goto_tab ${toString n}"
    );
  };
}
