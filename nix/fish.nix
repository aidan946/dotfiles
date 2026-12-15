{ pkgs, ... }:

{
  programs.fish = {
    enable = true;
    shellAliases = {
      cd = "z";
      ls = "eza";
    };
    interactiveShellInit = ''
      set -g fish_greeting
      fish_add_path --global --path $HOME/.config/emacs/bin

      ${
        if pkgs.stdenv.hostPlatform.isLinux then
          ''
            if test -r ~/.config/noctalia/generated/terminal.json
              set -g fish_color_normal normal
              set -g fish_color_command blue
              set -g fish_color_keyword magenta
              set -g fish_color_param brmagenta
              set -g fish_color_option brblue
              set -g fish_color_quote green
              set -g fish_color_escape brred
              set -g fish_color_redirection cyan
              set -g fish_color_operator cyan
              set -g fish_color_end bryellow
              set -g fish_color_comment brblack --italics
              set -g fish_color_error red
              set -g fish_color_valid_path --underline
              set -g fish_color_autosuggestion brblack
              set -g fish_color_cancel red
              set -g fish_color_search_match --background=black
              set -g fish_color_selection --background=black
              set -g fish_color_history_current --bold
              set -g fish_color_cwd blue
              set -g fish_color_cwd_root red
              set -g fish_color_user cyan
              set -g fish_color_host blue
              set -g fish_color_host_remote yellow
              set -g fish_color_status red
              set -g fish_pager_color_completion normal
              set -g fish_pager_color_prefix magenta --bold
              set -g fish_pager_color_description brblack
              set -g fish_pager_color_progress brblack
              set -g fish_pager_color_selected_background --background=black
            else
              fish_config theme choose catppuccin-mocha --color-theme=dark
            end
            test -r ~/.config/fzf/themes/noctalia.fish; and source ~/.config/fzf/themes/noctalia.fish
          ''
        else
          "fish_config theme choose catppuccin-mocha --color-theme=dark"
      }

      zoxide init fish | source
      mise activate fish | source
      opam env --shell fish | source

      # Our prompt handles both the leading newline and vi mode.
      functions -e _pure_prompt_new_line fish_mode_prompt

      function fish_prompt
        set -l last_status $status

        printf '\n'
        if set -q SSH_CONNECTION; or set -q SSH_TTY; or fish_is_root_user
          printf '%s@%s ' "$USER" (prompt_hostname)
        end

        printf '%s%s' (set_color blue) (prompt_pwd -d 0)
        if set -l branch (command git symbolic-ref --quiet --short HEAD 2>/dev/null)
          printf ' %s%s' (set_color brblack) "$branch"
        end
        if test "$CMD_DURATION" -ge 2000
          printf ' %s%ss' (set_color yellow) (math --scale=0 "$CMD_DURATION / 1000")
        end
        printf '\n'

        if contains -- "$fish_key_bindings" fish_vi_key_bindings fish_hybrid_key_bindings fish_helix_key_bindings
          and test "$fish_bind_mode" = default
          printf '%s❮' (set_color green)
        else if test $last_status -ne 0
          printf '%s❯' (set_color red)
        else
          printf '%s❯' (set_color magenta)
        end
        printf '%s ' (set_color normal)
      end
    '';
  };

  home.sessionVariables = {
    EDITOR = "nvim";
  };

  home.sessionPath = [
    "/opt/homebrew/opt/llvm/bin"
    "$HOME/.nix-profile/bin"
    "$HOME/.nix-profile/etc/bin"
    "$HOME/.local/bin"
    "$HOME/.config/emacs/bin"
    "$HOME/.local/share/mise/shims"
    "$HOME/.opam/default/bin"
  ];
}
