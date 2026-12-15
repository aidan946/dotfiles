{ pkgs, ... }:

{
  programs.tmux = {
    enable = true;
    prefix = "C-s";
    mouse = true;
    terminal = "tmux-256color";
    focusEvents = true;
    baseIndex = 1;
    escapeTime = 0;
    historyLimit = 1000000;
    keyMode = "vi";

    plugins = with pkgs.tmuxPlugins; [
      sensible
      pain-control
      vim-tmux-navigator
    ];

    extraConfig = ''
      set -as terminal-features ',xterm-kitty:RGB,xterm-ghostty:RGB'
      set -g status-position top
      set -g set-clipboard on
      set -g detach-on-destroy off
      set -g renumber-windows on
      set -g status-left ""
      set -g status-right-length 100
      set -g status-right " #{pane_current_command} | #S "

      bind -n S-left prev
      bind -n S-right next
      bind -n S-down new-window

      bind '"' split-window -v -c "#{pane_current_path}"
      bind '-' split-window -v -c "#{pane_current_path}"
      bind % split-window -h -c "#{pane_current_path}"
      bind '|' split-window -h -c "#{pane_current_path}"

    '';
  };
}
