{ config, ... }:

{
  programs.zsh = {
    enable = true;
    dotDir = "${config.xdg.configHome}/zsh";
    enableCompletion = true;
    setOptions = [ "CORRECT" ];
    shellAliases.ls = "eza";

    autosuggestion.enable = true;

    syntaxHighlighting = {
      enable = true;
      highlighters = [
        "brackets"
        "pattern"
        "cursor"
      ];
    };

    initContent = ''

      eval "$(mise activate zsh)"

      if [[ -f "$HOME/.opam/config" ]]; then
        eval "$(opam env --shell zsh)"
      fi

      unsetopt PROMPT_SUBST
      autoload -Uz add-zsh-hook

      __dotfiles_prompt_precmd() {
        local branch

        PROMPT=$'\n'
        if [[ -n $SSH_CONNECTION || -n $SSH_TTY ]] || (( EUID == 0 )); then
          PROMPT+='%n@%m '
        fi
        PROMPT+='%F{blue}%~%f'
        if branch=$(command git symbolic-ref --quiet --short HEAD 2>/dev/null); then
          PROMPT+=" %F{8}''${branch//\%/%%}%f"
        fi
        PROMPT+=$'\n%(?.%F{magenta}.%F{red})❯%f '
      }

      add-zsh-hook precmd __dotfiles_prompt_precmd
    '';
  };
}
